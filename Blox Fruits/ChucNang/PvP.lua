return function(P,Ctx)
	local Players=game:GetService("Players")
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local player=Players.LocalPlayer

	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function flag(name,g)
		P:Toggle({Name=name,Key=g,G=g,Default=false})
	end

	local function names()
		local list={}

		for _,other in ipairs(Players:GetPlayers()) do
			if other~=player then
				table.insert(list,other.Name)
			end
		end

		table.sort(list)
		return list
	end

	local selected=nil

	P:Section("Chọn người chơi")

	local dropdown=P:Dropdown({Name="Người chơi",Options=names(),Callback=function(value)
		selected=value
		_G.PlayersList=value
	end})

	P:Button({Name="Làm mới danh sách người chơi",Callback=function()
		dropdown:SetOptions(names())
	end})

	local function targetRoot()
		local target=selected and Players:FindFirstChild(selected)
		local character=target and target.Character
		return character and character:FindFirstChild("HumanoidRootPart"),character
	end

	P:Toggle({Name="Dịch chuyển tới người chơi đã chọn",Callback=function(enabled)
		_G.LPT_TpPlayerToken=(_G.LPT_TpPlayerToken or 0)+1
		local token=_G.LPT_TpPlayerToken

		if not enabled then
			return
		end

		task.spawn(function()
			while alive and _G.LPT_TpPlayerToken==token do
				local root=targetRoot()
				local character=player.Character
				local mine=character and character:FindFirstChild("HumanoidRootPart")

				if root and mine then
					mine.CFrame=root.CFrame*CFrame.new(0,0,4)
				end

				task.wait(0.1)
			end
		end)
	end})

	P:Toggle({Name="Theo dõi camera người chơi đã chọn",Callback=function(enabled)
		local camera=workspace.CurrentCamera

		if enabled then
			local _,character=targetRoot()
			local humanoid=character and character:FindFirstChildOfClass("Humanoid")

			if humanoid and camera then
				camera.CameraSubject=humanoid
			end
		elseif camera then
			local character=player.Character
			local humanoid=character and character:FindFirstChildOfClass("Humanoid")

			if humanoid then
				camera.CameraSubject=humanoid
			end
		end
	end})

	P:Section("Aimbot")

	P:Dropdown({Name="Cách nhắm",Key="ABmethod",G="ABmethod",Options={"Aim Player","Nearest Aim"},Default="Aim Player"})

	flag("Aimbot kỹ năng","AimMethod")
	flag("Aimbot camera người gần nhất","AimCam")
	flag("Bỏ qua cùng đội","NoAimTeam")
	flag("Tự chấp nhận liên minh","AcceptAlly")

	P:Section("Nhiệm vụ săn người")

	P:Button({Name="Nhận nhiệm vụ săn người",Callback=function()
		pcall(function()
			ReplicatedStorage.Remotes.CommF_:InvokeServer("PlayerHunter")
		end)
	end})

	flag("Auto nhận nhiệm vụ săn người","AutoReceivePlayerQuest")
	flag("Auto giết mục tiêu nhiệm vụ","AutoPlayerHunter")
	flag("Auto bật PvP","AutoPvP")
	flag("Auto Safe Mode","SafeMode")
end
