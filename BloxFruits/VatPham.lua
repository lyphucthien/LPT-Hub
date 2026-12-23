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

	local function group(title,items)
		P:Section(title)

		for _,item in ipairs(items) do
			flag(item[1],item[2])
		end
	end

	group("Nhiệm vụ Sea",{
		{"Auto nhiệm vụ Sea 2","TravelDres"},
		{"Auto nhiệm vụ Sea 3","AutoZou"}
	})

	group("Tushita và Yama",{
		{"Auto Tushita","ZenAutoTushita"},
		{"Auto Yama","ZenAutoYama"}
	})

	group("Skull Guitar",{
		{"Auto Skull Guitar","Auto_Soul_Guitar"},
		{"Auto farm nguyên liệu Skull Guitar","AutoMatSoul"}
	})

	group("Cursed Dual Katana",{
		{"Auto lấy CDK (nhiệm vụ cuối)","ZenCDK"},
		{"Auto Yama CDK","ZenCDK_YM"},
		{"Auto Tushita CDK","ZenCDK_TS"}
	})

	P:Section("True Triple Katana")

	P:Button({Name="Mua Legendary Sword",Callback=function()
		comm("LegendarySwordDealer","1")
		comm("LegendarySwordDealer","2")
		comm("LegendarySwordDealer","3")
	end})

	P:Button({Name="Mua True Triple Katana",Callback=function()
		comm("MysteriousMan","2")
	end})

	flag("Tới Legendary Sword Dealer","Tp_LgS")

	group("Pole và kiếm khác",{
		{"Auto Pole V1","AutoPole"},
		{"Auto Pole V2 [Beta]","AutoPoleV2"},
		{"Auto Saw Sword","AutoSaw"},
		{"Auto Saber","AutoSaber"},
		{"Auto Cyborg","AutoColShad"},
		{"Auto Usoap's Hat","AutoGetUsoap"},
		{"Auto Bisento V2","Greybeard"},
		{"Auto Warden Sword","WardenBoss"},
		{"Auto Marine Coat","MarinesCoat"},
		{"Auto Swan Coat","SwanCoat"}
	})

	group("Rengoku và vũ khí Sea 2",{
		{"Auto Rengoku","IceBossRen"},
		{"Auto Key Rengoku","KeysRen"},
		{"Auto Dragon Trident","AutoTridentW2"},
		{"Auto Long Sword","LongsWord"},
		{"Auto Black Spikey","BlackSpikey"},
		{"Auto Dark Blade V3","DarkBladev3"},
		{"Auto Midnight Blade","AutoEcBoss"},
		{"Auto Darkbeard","Auto_Def_DarkCoat"},
		{"Auto mở khóa Don Swan","Auto_DonAcces"},
		{"Auto Swan Glasses","Auto_SwanGG"}
	})

	group("Cavendish, Twin Hooks và Big Mom",{
		{"Auto Big Mom","AutoBigmom"},
		{"Auto Cavendish","Auto_Cavender"},
		{"Auto Twin Hooks","TwinHook"},
		{"Auto Serpent Bow","AutoSerpentBow"},
		{"Auto Lei","AutoKilo"}
	})

	P:Section("Màu Haki")

	flag("Tới Barista Cousin","Tp_MasterA")

	P:Button({Name="Mua màu Buso",Callback=function()
		comm("ColorsDealer","2")
	end})

	flag("Auto màu Rainbow","Auto_Rainbow_Haki")
	flag("Nhận nhiệm vụ Rainbow nhanh","GetQFast")

	group("Observation và nhiệm vụ phụ",{
		{"Auto farm Observation","obsFarm"},
		{"Auto Observation V2","AutoKenVTWO"},
		{"Auto nhiệm vụ Bartilo","Bartilo_Quest"},
		{"Auto nhiệm vụ Citizen","CitizenQuest"},
		{"Auto Training Dummy","DummyMan"}
	})

	group("Võ",{
		{"Auto Superhuman","Auto_SuperHuman"},
		{"Auto Death Step","AutoDeathStep"},
		{"Auto Sharkman Karate","Auto_SharkMan_Karate"},
		{"Auto Electric Claw","Auto_Electric_Claw"},
		{"Auto Dragon Talon","AutoDragonTalon"},
		{"Auto Godhuman","Auto_God_Human"},
		{"Auto Sanguine Art","Snaguine"}
	})
end
