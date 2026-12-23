return function(P,Ctx)
	local Players=game:GetService("Players")
	local player=Players.LocalPlayer

	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function flag(name,g)
		P:Toggle({Name=name,Key=g,G=g,Default=false})
	end

	local function character()
		local char=player.Character

		if not char then
			char=player.CharacterAdded:Wait()
		end

		return char
	end

	P:Section("Farm rương")

	flag("Auto Farm Chest","AutoFarmChest")

	local chestCache=nil

	local function nearestChest()
		if not chestCache then
			chestCache={}

			for _,descendant in ipairs(game:GetDescendants()) do
				if descendant:IsA("Part") and descendant.Name:find("Chest") then
					table.insert(chestCache,descendant)
				end
			end
		end

		local root=character():FindFirstChild("HumanoidRootPart")

		if not root then
			return nil
		end

		local best=nil
		local bestDistance=math.huge

		for _,chest in ipairs(chestCache) do
			if chest.Parent and chest:FindFirstChild("TouchInterest") then
				local distance=(chest.Position-root.Position).Magnitude

				if distance<bestDistance then
					best=chest
					bestDistance=distance
				end
			end
		end

		return best
	end

	P:Toggle({Name="Nhặt rương nhanh (Chest Bypass)",Key="AutoChestBP",G="AutoChestBP",Default=false,Callback=function(enabled)
		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.AutoChestBP do
				pcall(function()
					local chest=nearestChest()
					local root=character():FindFirstChild("HumanoidRootPart")

					if chest and root then
						root.CFrame=chest.CFrame
					end
				end)

				task.wait(0.1)
			end
		end)
	end})

	flag("Dừng khi nhặt được vật phẩm hiếm","StopWhenChalice")

	P:Section("Farm Berry")

	flag("Auto Farm Berry","AutoBerry")

	P:Section("Farm Elite Hunter")

	flag("Auto Farm Elite","FarmEliteHunt")

	P:Section("Farm Rip Indra")

	flag("Auto đánh Rip Indra","AutoRipIngay")
	flag("Auto mở khóa Haki","AutoUnHaki")

	P:Section("Farm Cake Prince")

	flag("Auto Farm Cake Prince","Auto_Cake_Prince")
	flag("Nhận nhiệm vụ Cake","AcceptQuestC")
	flag("Tự triệu hồi Cake Prince","AutoSpawnCP")
	flag("Auto Farm Dough King","AutoAttackDoughKing")

	P:Section("Farm Bone")

	flag("Auto Farm Bone","AutoFarm_Bone")
	flag("Nhận nhiệm vụ Bone","AcceptQuestB")
	flag("Auto Soul Reaper","AutoHytHallow")
	flag("Auto Random Bones","Auto_Random_Bone")
	flag("Auto Try Luck Gravestone","TryLucky")
	flag("Auto Pray Gravestone","Praying")

	P:Section("Tyrant of the Skies")

	flag("Auto Farm Boss TOTS","FarmTyrant")
	flag("Auto triệu hồi Boss","FarmPhaBinh")

	P:Section("Farm nguyên liệu")

	P:Dropdown({
		Name="Chọn nguyên liệu",
		Key="SelectMaterial",
		G="SelectMaterial",
		Options={"Angel Wings","Leather","Scrap Metal","Magma Ore","Fish Tail","Yeti Fur"}
	})
	flag("Auto Farm nguyên liệu","AutoMaterial")

	P:Section("Farm Boss")

	P:Dropdown({
		Name="Chọn Boss",
		Key="FindBoss",
		G="FindBoss",
		Options={
			"The Gorilla King","The Saw","Yeti","Mob Boss","Vice Admiral","Saber Expert",
			"Warden","Magma General","Fishman Lord","Sky Warlord","Lightning God","Cyborg",
			"Ice Admiral","Diamond","Jeremy","Orbitus","Don Swan","Smoke Admiral",
			"Awakened Ice Admiral","Tide Keeper","rip_indra","Stone","Hydra Leader",
			"Kilo Admiral","Captain Elephant","Beautiful Pirate","Longma","Cake Queen",
			"Greybeard","Darkbeard","Order","Cursed Captain"
		}
	})
	flag("Auto Farm Boss","FarmBoss")
	flag("Nhận nhiệm vụ Boss","AcceptQuestBoss")

	P:Section("Raid thường")

	flag("Auto Farm Ectoplasm","AutoEctoplasm")
	flag("Auto Factory Raid","AutoFactory")
	flag("Auto Pirate Raid","AutoRaidCastle")
end
