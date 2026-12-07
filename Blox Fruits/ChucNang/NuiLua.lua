return function(P,Ctx)
	local Players=game:GetService("Players")
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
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

	P:Section("Đảo tiền sử")

	local island=P:Paragraph({Name="Prehistoric Island",Content=""})

	task.spawn(function()
		while alive do
			pcall(function()
				local map=workspace:FindFirstChild("Map")
				local origin=workspace:FindFirstChild("_WorldOrigin")
				local places=origin and origin:FindFirstChild("Locations")
				local exists=(map and map:FindFirstChild("PrehistoricIsland")) or (places and places:FindFirstChild("Prehistoric Island"))
				island:Set(exists and "Đã xuất hiện ✅" or "Chưa xuất hiện ❌")
			end)

			task.wait(1)
		end
	end)

	flag("Auto tìm đảo tiền sử","ZenSea_Prehis_Find")
	flag("Auto bắt đầu sự kiện","AutoStartPrehistoric")
	flag("Auto vá sự kiện","Prehis_Skills")
	flag("Kill Aura","KillAuraFull")
	flag("Auto nhặt Dino Bones","Prehis_DB")
	flag("Auto nhặt Dragon Eggs","Prehis_DE")
	flag("Tự reset khi hoàn thành núi lửa","ResetPH")

	P:Section("Chế tạo")

	P:Button({Name="Chế tạo Volcanic Magnet",Callback=function()
		pcall(function()
			ReplicatedStorage.Modules.Net["RF/Craft"]:InvokeServer("PossibleHardcode","Volcanic Magnet")
		end)
	end})

	flag("Auto chế tạo Volcanic Magnet","AutoCraftVolcanic")

	local crafts={
		{"Chế tạo Dragonheart","Dragonheart"},
		{"Chế tạo Dragonstorm","Dragonstorm"},
		{"Chế tạo Dino Hood","DinoHood"},
		{"Chế tạo T-Rex Skull","TRexSkull"}
	}

	for _,item in ipairs(crafts) do
		P:Button({Name=item[1],Callback=function()
			comm("CraftItem","Craft",item[2])
		end})
	end

	P:Section("Dojo")

	P:Button({Name="Tới Dragon Dojo",Callback=function()
		comm("requestEntrance",Vector3.new(5661.5322265625,1013.0907592773438,-334.9649963378906))

		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")

		if root then
			root.CFrame=CFrame.new(5814.42724609375,1208.3267822265625,884.5785522460938)
		end
	end})

	flag("Auto Dojo Trainer","Dojoo")
	flag("Auto Dragon Hunter","FarmBlazeEM")

	P:Section("Thử thách Draco")

	flag("Tới nơi nâng cấp Draco Trial","UPGDrago")
	flag("Auto Draco V1","DragoV1")
	flag("Auto Draco V2","AutoFireFlowers")
	flag("Auto Draco V3","DragoV3")
	flag("Auto Relic Draco Trial [Beta]","Relic123")
	flag("Auto luyện Draco V4","TrainDrago")
	flag("Tới Draco Trials","TpDrago_Prehis")
	flag("Đổi tộc Draco","BuyDrago")
	flag("Nâng cấp Dragon Talon với Uzoth","DT_Uzoth")
end
