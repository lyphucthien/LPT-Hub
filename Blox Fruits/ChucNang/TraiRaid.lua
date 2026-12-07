return function(P,Ctx)
	local ReplicatedStorage=game:GetService("ReplicatedStorage")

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

	P:Section("Trái ác quỷ")

	flag("Auto Random Fruit","Random_Auto")
	flag("Auto thả trái","DropFruit")
	flag("Auto cất trái vào kho","StoreF")
	flag("Auto bay tới trái","TwFruits")
	flag("Auto nhặt trái","InstanceF")

	P:Dropdown({
		Name="Chọn trái cần mua",
		Key="SelectFruit",
		G="SelectFruit",
		Options={
			"Rocket-Rocket","Spin-Spin","Blade-Blade","Spring-Spring","Bomb-Bomb","Smoke-Smoke",
			"Spike-Spike","Flame-Flame","Ice-Ice","Sand-Sand","Dark-Dark","Eagle-Eagle",
			"Diamond-Diamond","Light-Light","Rubber-Rubber","Ghost-Ghost","Magma-Magma",
			"Quake-Quake","Buddha-Buddha","Love-Love","Creation-Creation","Spider-Spider",
			"Sound-Sound","Phoenix-Phoenix","Portal-Portal","Lightning-Lightning","Pain-Pain",
			"Blizzard-Blizzard","Gravity-Gravity","T-Rex-T-Rex","Mammoth-Mammoth","Dough-Dough",
			"Shadow-Shadow","Venom-Venom","Gas-Gas","Control-Control","Spirit-Spirit",
			"Leopard-Leopard","Yeti-Yeti","Kitsune-Kitsune","Dragon-Dragon"
		}
	})

	flag("Auto mua trái trong shop","AutoBuyFruitSniper")

	P:Section("Chip Raid")

	local chips={"Flame","Ice","Quake","Light","Dark","String","Rumble","Magma","Human: Buddha","Sand","Bird: Phoenix","Dough"}

	P:Dropdown({Name="Chọn chip",Key="SelectChip",G="SelectChip",Options=chips,Default="Flame"})

	P:Button({Name="Mua chip bằng Beli",Callback=function()
		comm("RaidsNpc","Select",Ctx.Config.SelectChip or "Flame")
		Ctx.Notify("Đã gửi yêu cầu mua chip")
	end})

	flag("Auto chọn chip Dungeon","AutoSelectDungeon")
	flag("Auto mua chip bằng Beli","AutoChipBeli")
	flag("Auto mua chip bằng trái","AutoChipFruit")
	flag("Lấy trái trong kho dưới 1M","AutoGetFruit")

	P:Section("Raid / Dungeon")

	flag("Auto bắt đầu Raid","Auto_StartRaid")
	flag("Auto Raid + sang đảo tiếp theo","Raiding")
	flag("Kill Aura (đảo 4 và 5)","KillAuraRaid")
	flag("Auto Awakening","Auto_Awakener")
	flag("Auto tới Lab","TpLab")
	flag("Auto Farm Dungeon","AutoFarmDungeon")

	P:Section("Thoát Dungeon")

	flag("Thoát tầng 1","TPFloor1")
	flag("Thoát tầng 2","TPFloor2")
	flag("Thoát tầng 3","TPFloor3")
	flag("Thoát tầng 4","TPFloor4")

	P:Section("Law / Order")

	P:Button({Name="Mua Microchip Law",Callback=function()
		comm("BlackbeardReward","Microchip","2")
	end})

	P:Button({Name="Bắt đầu Law Raid",Callback=function()
		pcall(function()
			fireclickdetector(workspace.Map.CircleIsland.RaidSummon.Button.Main.ClickDetector)
		end)
	end})

	flag("Auto mua Microchip Law","AutoBuyMicrochipLaw")
	flag("Auto bắt đầu Law Raid","AutoStartLawRaids")
	flag("Auto đánh Law","AutoLawKak")
end
