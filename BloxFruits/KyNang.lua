return function(P,Ctx)
	local Players=game:GetService("Players")
	local VirtualInputManager=game:GetService("VirtualInputManager")
	local player=Players.LocalPlayer

	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function currentKinds()
		return Ctx.Config.ChooseWP or "Melee"
	end

	local function equipKind(kind)
		local character=player.Character
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")

		if not humanoid then
			return
		end

		for _,container in ipairs({character,player.Backpack}) do
			for _,tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") and tool.ToolTip==kind then
					if tool.Parent~=character then
						pcall(function()
							humanoid:EquipTool(tool)
						end)
					end
					return
				end
			end
		end
	end

	local function press(keyName,holdTime)
		local keyCode=Enum.KeyCode[keyName]

		if not keyCode then
			return
		end

		pcall(function()
			VirtualInputManager:SendKeyEvent(true,keyCode,false,game)
		end)

		task.wait(holdTime)

		pcall(function()
			VirtualInputManager:SendKeyEvent(false,keyCode,false,game)
		end)
	end

	P:Section("Chọn kỹ năng")

	P:Dropdown({
		Name="Chọn kỹ năng sử dụng",
		Key="SelectedMasterySkills",
		G="SelectedMasterySkills",
		Options={"Z","X","C","V","F","Y"},
		Default={"Z","X","C","V","F"},
		Multi=true
	})

	P:Slider({
		Name="% máu quái để chuyển sang kỹ năng",
		Key="MasteryHealthPct",
		G="MasteryHealthPct",
		Min=10,
		Max=95,
		Default=70
	})

	P:Section("Giữ kỹ năng")

	local holdTime=0.3
	local interval=0.5

	P:Slider({Name="Thời gian giữ phím (giây)",Key="SkillHoldTime",Min=0.05,Max=5,Step=0.05,Default=0.3,Callback=function(value)
		holdTime=value
	end})

	P:Slider({Name="Nghỉ giữa các kỹ năng (giây)",Key="SkillInterval",Min=0.05,Max=5,Step=0.05,Default=0.5,Callback=function(value)
		interval=value
	end})

	P:Toggle({Name="Tự giữ kỹ năng đã chọn",Key="AutoHoldSkills",G="AutoHoldSkills",Default=false,Callback=function(enabled)
		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.AutoHoldSkills do
				local selected=Ctx.Config.SelectedMasterySkills

				if type(selected)=="table" and #selected>0 then
					equipKind(currentKinds())

					for _,keyName in ipairs(selected) do
						if not alive or not Ctx.Config.AutoHoldSkills then
							break
						end

						press(keyName,holdTime)
						task.wait(interval)
					end
				else
					task.wait(1)
				end

				task.wait()
			end
		end)
	end})
end
