return function(P,Ctx)
	local Players=game:GetService("Players")
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local RunService=game:GetService("RunService")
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

	local function netRemote(name)
		local modules=ReplicatedStorage:FindFirstChild("Modules")
		local net=modules and modules:FindFirstChild("Net")
		return net and net:FindFirstChild(name)
	end

	P:Section("Thuyền và ra khơi")

	P:Dropdown({
		Name="Chọn thuyền",
		Key="SelectedBoat",
		G="SelectedBoat",
		Options={
			"Dinghy","PirateSloop","PirateBrigade","PirateGrandBrigade","MarineSloop",
			"MarineBrigade","MarineGrandBrigade","Beast Hunter","Lantern","Guardian",
			"Grand Brigade","Sloop","The Sentinel"
		},
		Default="Beast Hunter"
	})

	P:Button({Name="Mua thuyền",Callback=function()
		comm("BuyBoat",Ctx.Config.SelectedBoat or "Beast Hunter")
	end})

	P:Dropdown({
		Name="Chọn cấp độ biển",
		Key="DangerSc",
		G="DangerSc",
		Options={"Level 1","Level 2","Level 3","Level 4","Level 5","Level 6","Infinite"},
		Default="Level 6"
	})

	flag("Auto lái thuyền ra khơi","ZenSea_SailBoats")
	flag("Auto lái thuyền về Hydra Island","ZenSea_SailBoat_Hydra")

	local speedEnabled=false
	local speedValue=300

	P:Toggle({Name="Tăng tốc thuyền",Key="SpeedBoat",G="SpeedBoat",Default=false,Callback=function(enabled)
		speedEnabled=enabled
	end})

	P:Slider({Name="Tốc độ thuyền",Key="SetSpeedBoat",Min=0,Max=1000,Default=300,Callback=function(value)
		speedValue=value
	end})

	local speedConnection=RunService.RenderStepped:Connect(function()
		if not speedEnabled then
			return
		end

		local character=player.Character
		local humanoid=character and character:FindFirstChild("Humanoid")
		local boats=workspace:FindFirstChild("Boats")

		if humanoid and humanoid.Sit and boats then
			for _,boat in ipairs(boats:GetChildren()) do
				local seat=boat:FindFirstChildWhichIsA("VehicleSeat")

				if seat then
					seat.MaxSpeed=speedValue
				end
			end
		end
	end)

	Ctx.Track(speedConnection)

	flag("Tự nhấn W khi lái","AutoPressW")
	flag("Xuyên tường khi lái thuyền","NoClipShip")

	P:Button({Name="Xóa hiệu ứng ánh sáng biển",Callback=function()
		pcall(function()
			Lighting.BaseAtmosphere:Destroy()
		end)
	end})

	P:Section("Chế tạo")

	local crafts={
		"SharkTooth","TerrorJaw","SharkAnchor","LeviathanCrown",
		"LeviathanShield","LeviathanBoat","LegendaryScroll","MythicalScroll"
	}

	for _,item in ipairs(crafts) do
		P:Button({Name="Chế tạo "..item,Callback=function()
			comm("CraftItem","Craft",item)
		end})
	end

	P:Section("Sinh vật và tàu trên biển")

	flag("Auto đánh Shark","ZenSea_Shark")
	flag("Auto đánh Piranha","ZenSea_Piranha")
	flag("Auto đánh Terror Shark","ZenSea_TerrorShark")
	flag("Auto đánh Fish Crew Member","ZenSea_MobCrew")
	flag("Auto đánh Haunted Crew Member","ZenSea_HCM")
	flag("Auto đánh Pirate Grand Brigade","ZenSea_PGB")
	flag("Auto đánh Fish Boat","ZenSea_FishBoat")
	flag("Auto đánh Sea Beast","ZenSea_SeaBeast1")

	P:Section("Đảo Kitsune")

	local kitsune=P:Paragraph({Name="Kitsune Island",Content=""})

	task.spawn(function()
		while alive do
			pcall(function()
				local map=workspace:FindFirstChild("Map")
				local origin=workspace:FindFirstChild("_WorldOrigin")
				local places=origin and origin:FindFirstChild("Locations")
				local exists=(map and map:FindFirstChild("KitsuneIsland")) or (places and places:FindFirstChild("Kitsune Island"))
				kitsune:Set(exists and "Đã xuất hiện ✅" or "Chưa xuất hiện ❌")
			end)

			task.wait(1)
		end
	end)

	flag("Auto tìm đảo Kitsune","ZenSea_AutofindKitIs")
	flag("Auto tới Shrine đã kích hoạt","ZenSea_tweenShrine")
	flag("Auto nhặt Azure Ember","ZenSea_Collect_Ember")
	flag("Auto đổi Azure Ember","ZenSea_Trade_Ember")

	P:Button({Name="Đổi vật phẩm Azure",Callback=function()
		local remote=netRemote("RF/KitsuneStatuePray")
		if remote then
			pcall(function()
				remote:InvokeServer()
			end)
		end
	end})

	P:Button({Name="Nói chuyện với tượng Kitsune",Callback=function()
		local remote=netRemote("RE/TouchKitsuneStatue")
		if remote then
			pcall(function()
				remote:FireServer()
			end)
		end
	end})

	P:Section("Frozen Dimension và Leviathan")

	local frozen=P:Paragraph({Name="Frozen Dimension",Content=""})
	local spy=P:Paragraph({Name="Spy Leviathan",Content=""})

	task.spawn(function()
		while alive do
			pcall(function()
				local origin=workspace:FindFirstChild("_WorldOrigin")
				local places=origin and origin:FindFirstChild("Locations")
				frozen:Set(places and places:FindFirstChild("Frozen Dimension") and "Đã xuất hiện ✅" or "Chưa xuất hiện ❌")

				local info=comm("InfoLeviathan","1")
				local number=type(info)=="string" and string.match(info,"%d+")

				if number then
					spy:Set(tonumber(number)==5 and "Đã hoàn thành" or number)
				end
			end)

			task.wait(2)
		end
	end)

	P:Button({Name="Mua Spy",Callback=function()
		comm("InfoLeviathan","2")
	end})

	flag("Auto tới Frozen Dimension","ZenSea_FrozenTP")
	flag("Auto đánh Leviathan","ZenSea_Leviathan1")
end
