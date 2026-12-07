return function(P,Ctx)
	local Players=game:GetService("Players")
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local Lighting=game:GetService("Lighting")
	local player=Players.LocalPlayer

	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function comm(...)
		local args=table.pack(...)
		local ok,result=pcall(function()
			local remote=ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
			return remote:InvokeServer(table.unpack(args,1,args.n))
		end)
		if ok then
			return result
		end
		return nil
	end

	local function flag(name,g)
		P:Toggle({Name=name,Key=g,G=g,Default=false})
	end

	local function rootPart()
		local character=player.Character
		return character and character:FindFirstChild("HumanoidRootPart")
	end

	local function revealTemple()
		local map=workspace:FindFirstChild("Map")

		if map and not map:FindFirstChild("Temple of Time") then
			local stash=ReplicatedStorage:FindFirstChild("MapStash")
			local temple=stash and stash:FindFirstChild("Temple of Time")

			if temple then
				temple.Parent=map
			end
		end
	end

	P:Section("Mirage Island và trăng")

	local moon=P:Paragraph({Name="Trăng",Content=""})
	local mirage=P:Paragraph({Name="Mirage Island",Content=""})

	local phases={
		["http://www.roblox.com/asset/?id=9709135895"]="0 / 8",
		["http://www.roblox.com/asset/?id=9709139597"]="1 / 8",
		["http://www.roblox.com/asset/?id=9709143733"]="2 / 8",
		["http://www.roblox.com/asset/?id=9709149052"]="3 / 8 [đêm kế tiếp]",
		["http://www.roblox.com/asset/?id=9709149431"]="4 / 8 [trăng tròn]",
		["http://www.roblox.com/asset/?id=9709149680"]="5 / 8 [đêm cuối]",
		["http://www.roblox.com/asset/?id=9709150086"]="6 / 8",
		["http://www.roblox.com/asset/?id=9709150401"]="7 / 8"
	}

	task.spawn(function()
		while alive do
			pcall(function()
				local sky=Lighting:FindFirstChild("Sky")
				moon:Set(sky and phases[sky.MoonTextureId] or "Không rõ")

				local map=workspace:FindFirstChild("Map")
				local origin=workspace:FindFirstChild("_WorldOrigin")
				local places=origin and origin:FindFirstChild("Locations")
				local exists=(map and map:FindFirstChild("MysticIsland")) or (places and places:FindFirstChild("Mirage Island"))
				mirage:Set(exists and "Đã xuất hiện ✅" or "Chưa xuất hiện ❌")
			end)

			task.wait(1)
		end
	end)

	flag("Auto tìm Mirage Island","ZenSea_FindMirage")
	flag("Auto tới Mirage Island","AutoMysticIsland")
	flag("Auto tới điểm cao nhất","HighestMirage")
	flag("Auto nhặt Gear","TPGEAR")
	flag("Đổi độ trong suốt để nhìn thấy","can")
	flag("Auto tới Advanced Fruit Dealer","Addealer")
	flag("Auto nhặt rương Mirage","FarmChestM")
	flag("Tự nhìn trăng","LookM")
	flag("Nhìn trăng + tự bật V3","LookMV3")

	P:Button({Name="Nói chuyện với Stone",Callback=function()
		comm("RaceV4Progress","Begin")
		comm("RaceV4Progress","Check")
		comm("RaceV4Progress","Teleport")
		comm("RaceV4Progress","Continue")
	end})

	P:Section("Nâng cấp tộc V2 và V3")

	flag("Auto nâng cấp Mink","Auto_Mink")
	flag("Auto nâng cấp Human","Auto_Human")
	flag("Auto nâng cấp Angel","Auto_Skypiea")
	flag("Auto nâng cấp Fishman","Auto_Fish")

	P:Section("Thử thách tộc V4")

	local tier=P:Paragraph({Name="Cấp V4",Content=""})

	task.spawn(function()
		while alive do
			pcall(function()
				tier:Set(tostring(player.Data.Race.C.Value))
			end)

			task.wait(1)
		end
	end)

	flag("Auto kéo cần gạt","Lver")
	flag("Auto luyện V4","AcientOne")
	flag("Auto tới cửa tộc","TPDoor")
	flag("Auto hoàn thành thử thách","Complete_Trials")
	flag("Auto giết người chơi sau thử thách","Defeating")

	P:Button({Name="Tới Temple of Time",Callback=function()
		local root=rootPart()

		if root then
			root.CFrame=CFrame.new(28286.35546875,14895.3017578125,102.62469482421875)
		end

		revealTemple()
	end})

	P:Button({Name="Tới Ancient One",Callback=function()
		local root=rootPart()

		if root then
			root.CFrame=CFrame.new(28286.35546875,14895.3017578125,102.62469482421875)
		end

		revealTemple()
		task.wait(2)

		root=rootPart()

		if root then
			root.CFrame=CFrame.new(28981.552734375,14888.4267578125,-120.245849609375)
		end
	end})

	P:Button({Name="Tới Ancient Clock",Callback=function()
		local root=rootPart()

		if root then
			root.CFrame=CFrame.new(28286.35546875,14895.3017578125,102.62469482421875)
		end

		revealTemple()
		task.wait(2)

		root=rootPart()

		if root then
			root.CFrame=CFrame.new(29549,15069,-88)
		end
	end})
end
