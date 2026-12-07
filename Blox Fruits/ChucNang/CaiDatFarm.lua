return function(P,Ctx)
	local Players=game:GetService("Players")
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local Server=Ctx.Wait("Server")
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

	local function hasBuso()
		local character=player.Character
		if not character then
			return false
		end
		return character:FindFirstChild("HasBuso")~=nil or character:FindFirstChild("_BusoLayer1",true)~=nil
	end

	P:Section("Vũ khí và tấn công")

	P:Dropdown({Name="Chọn vũ khí",Key="ChooseWP",G="ChooseWP",Options={"Melee","Sword","Blox Fruit","Gun"},Default="Melee"})

	P:Toggle({Name="Đánh nhanh (Fast Attack)",Key="Seriality",G="Seriality",Default=true})
	P:Toggle({Name="Gom quái (Bring Mobs)",Key="BringMobs",G="_B",Default=true})
	P:Toggle({Name="Chế độ an toàn (Safe Mode)",Key="Safemode",G="Safemode",Default=false})
	P:Toggle({Name="Xoay vòng quanh quái",Key="RandomCFrame",G="RandomCFrame",Default=false})

	P:Section("Haki và tộc tự bật")

	P:Toggle({Name="Tự bật Buso Haki",Key="AutoBuso",Default=true,Callback=function(enabled)
		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.AutoBuso do
				if not hasBuso() then
					comm("Buso")
				end
				task.wait(1)
			end
		end)
	end})

	P:Toggle({Name="Tự bật Observation Haki",Key="Observation",G="Observation",Default=false})

	P:Toggle({Name="Tự bật Race V3",Key="RaceClickAutov3",G="RaceClickAutov3",Default=false,Callback=function(enabled)
		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.RaceClickAutov3 do
				local character=player.Character
				local transformed=character and character:FindFirstChild("RaceTransformed")

				if transformed and not transformed.Value then
					pcall(function()
						ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility")
					end)
				end

				task.wait(1)
			end
		end)
	end})

	P:Toggle({Name="Tự bật Race V4",Key="RaceClickAutov4",G="RaceClickAutov4",Default=false,Callback=function(enabled)
		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.RaceClickAutov4 do
				local character=player.Character
				local energy=character and character:FindFirstChild("RaceEnergy")
				local transformed=character and character:FindFirstChild("RaceTransformed")

				if energy and transformed and energy.Value>=1 and not transformed.Value then
					local awakening=character:FindFirstChild("Awakening") or player.Backpack:FindFirstChild("Awakening")

					if awakening and awakening:FindFirstChild("RemoteFunction") then
						pcall(function()
							awakening.RemoteFunction:InvokeServer(true)
						end)
					end
				end

				task.wait(1)
			end
		end)
	end})

	P:Section("Hiệu ứng")

	local vfxConnection=nil
	local vfxNames={SlashHit=true,CurvedRing=true,SwordSlash=true,SlashTail=true}

	P:Toggle({Name="Xóa hiệu ứng đánh (Remove Hit VFX)",Key="DestroyHit",G="DestroyHit",Default=false,Callback=function(enabled)
		if vfxConnection then
			vfxConnection:Disconnect()
			vfxConnection=nil
		end

		if enabled then
			vfxConnection=workspace.DescendantAdded:Connect(function(object)
				if vfxNames[object.Name] then
					task.defer(function()
						pcall(function()
							object:Destroy()
						end)
					end)
				end
			end)
		end
	end})

	Ctx.OnClose(function()
		if vfxConnection then
			vfxConnection:Disconnect()
		end
	end)

	P:Toggle({Name="Xóa hiệu ứng chết và hồi sinh",Key="RDeath",G="RDeath",Default=false})

	P:Section("Điểm hồi sinh và đổi máy chủ")

	P:Toggle({Name="Tự đặt điểm hồi sinh",Key="AutoSetSpawn",Default=false,Callback=function(enabled)
		if enabled then
			comm("SetSpawnPoint")
		end
	end})

	local hopStart=os.clock()
	local hopDelay=30*60

	P:Toggle({Name="Tự đổi máy chủ theo thời gian",Key="AutoHopServer",G="AutoHopServer",Default=false,Callback=function(enabled)
		hopStart=os.clock()

		if not enabled then
			return
		end

		task.spawn(function()
			while alive and Ctx.Config.AutoHopServer do
				if os.clock()-hopStart>=hopDelay and Server then
					hopStart=os.clock()
					Server:Hop()
				end
				task.wait(1)
			end
		end)
	end})

	P:Slider({Name="Thời gian đổi máy chủ (phút)",Key="HopDelayMinutes",Min=5,Max=120,Default=30,Callback=function(value)
		hopDelay=value*60
		_G.HopDelay=hopDelay
	end})

	P:Toggle({Name="Tự đổi máy chủ khi có Admin",Key="HopServerAdmin",G="HopServerAdmin",Default=true})
end
