local PVPModule=(function()
	local Players=game:GetService("Players")
	local RunService=game:GetService("RunService")

	local player=Players.LocalPlayer

	local PVPModule={}

	local PVP={
		WalkSpeed=16,
		JumpPower=50,

		ChangeWalkSpeed=false,
		ChangeJumpPower=false,

		WalkOnWater=false
	}

	local Connections={}
	local CreatedObjects={}

	local function disconnect(connection)

		if connection then

			pcall(function()
				connection:Disconnect()
			end)

		end

	end

	local function disconnectAll()

		for i=#Connections,1,-1 do

			local connection=Connections[i]

			disconnect(connection)

			Connections[i]=nil

		end

		table.clear(Connections)

	end

	local function destroyObject(object)

		if object then

			pcall(function()
				object:Destroy()
			end)

		end

	end

	local function destroyCreatedObjects()

		for i=#CreatedObjects,1,-1 do

			local object=CreatedObjects[i]

			destroyObject(object)

			CreatedObjects[i]=nil

		end

		table.clear(CreatedObjects)

	end

	local function getCharacter()

		return player.Character

	end

	local function getHumanoid()

		local character=getCharacter()

		if not character then
			return nil
		end

		return character:FindFirstChildOfClass("Humanoid")

	end

	local function getRoot()

		local character=getCharacter()

		if not character then
			return nil
		end

		return character:FindFirstChild("HumanoidRootPart")

	end

	local function getWalkSpeed()

		return math.clamp(
			tonumber(PVP.WalkSpeed) or 16,
			0,
			500
		)

	end

	local function getJumpPower()

		return math.clamp(
			tonumber(PVP.JumpPower) or 50,
			0,
			500
		)

	end

	local function toBoolean(value)

		if typeof(value)=="boolean" then
			return value
		end

		if typeof(value)=="number" then
			return value~=0
		end

		if typeof(value)=="string" then

			value=value:lower()

			return
				value=="true"
				or value=="1"
				or value=="yes"

		end

		return false

	end

	local movementConnection=nil
	local walkSpeedChangedConnection=nil
	local jumpPowerChangedConnection=nil

	local function applyWalkSpeed()

		local humanoid=getHumanoid()

		if not humanoid then
			return
		end

		if PVP.ChangeWalkSpeed then

			humanoid.WalkSpeed=getWalkSpeed()

		else

			humanoid.WalkSpeed=16

		end

	end

	local function resetWalkSpeed()

		local humanoid=getHumanoid()

		if not humanoid then
			return
		end

		humanoid.WalkSpeed=16

	end

	local function applyJumpPower()

		local humanoid=getHumanoid()

		if not humanoid then
			return
		end

		humanoid.UseJumpPower=true

		if PVP.ChangeJumpPower then

			humanoid.JumpPower=getJumpPower()

		else

			humanoid.JumpPower=50

		end

	end

	local function resetJumpPower()

		local humanoid=getHumanoid()

		if not humanoid then
			return
		end

		humanoid.UseJumpPower=true
		humanoid.JumpPower=50

	end

	local function applyMovement()

		applyWalkSpeed()
		applyJumpPower()

	end

	local function disconnectHumanoidConnections()

		if walkSpeedChangedConnection then

			disconnect(
				walkSpeedChangedConnection
			)

			walkSpeedChangedConnection=nil

		end

		if jumpPowerChangedConnection then

			disconnect(
				jumpPowerChangedConnection
			)

			jumpPowerChangedConnection=nil

		end

	end

	local function connectHumanoid(humanoid)

		disconnectHumanoidConnections()

		if not humanoid then
			return
		end

		walkSpeedChangedConnection=
			humanoid:GetPropertyChangedSignal(
				"WalkSpeed"
			):Connect(function()

				if not PVP.ChangeWalkSpeed then
					return
				end

				local target=getWalkSpeed()

				if humanoid.WalkSpeed~=target then

					humanoid.WalkSpeed=target

				end

			end)

		table.insert(
			Connections,
			walkSpeedChangedConnection
		)

		jumpPowerChangedConnection=
			humanoid:GetPropertyChangedSignal(
				"JumpPower"
			):Connect(function()

				if not PVP.ChangeJumpPower then
					return
				end

				humanoid.UseJumpPower=true

				local target=getJumpPower()

				if humanoid.JumpPower~=target then

					humanoid.JumpPower=target

				end

			end)

		table.insert(
			Connections,
			jumpPowerChangedConnection
		)

		applyMovement()

	end

	movementConnection=
		RunService.RenderStepped:Connect(function()

			local humanoid=getHumanoid()

			if not humanoid then
				return
			end

			if PVP.ChangeWalkSpeed then

				local target=getWalkSpeed()

				if humanoid.WalkSpeed~=target then

					humanoid.WalkSpeed=target

				end

			end

			if PVP.ChangeJumpPower then

				humanoid.UseJumpPower=true

				local target=getJumpPower()

				if humanoid.JumpPower~=target then

					humanoid.JumpPower=target

				end

			end

		end)

	table.insert(
		Connections,
		movementConnection
	)

	local characterConnection=

		player.CharacterAdded:Connect(function(character)

			disconnectHumanoidConnections()

			local humanoid=
				character:WaitForChild(
					"Humanoid",
					10
				)

			if not humanoid then
				return
			end

			task.wait(0.15)

			connectHumanoid(humanoid)

			if PVP.WalkOnWater then

				setupWaterWalk()

			end

		end)

	table.insert(
		Connections,
		characterConnection
	)

	task.spawn(function()

		local character=player.Character

		if not character then
			return
		end

		local humanoid=
			character:FindFirstChildOfClass(
				"Humanoid"
			)

		if not humanoid then

			humanoid=
				character:WaitForChild(
					"Humanoid",
					10
				)

		end

		if humanoid then

			connectHumanoid(humanoid)

		end

	end)

	local waterConnection=nil
	local waterPlatform=nil

	local WATER_SIZE=Vector3.new(30,1,30)
	local WATER_SURFACE_OFFSET=0.08

	local setupWaterWalk

	local function findWaterBase()

		local map=workspace:FindFirstChild("Map")

		if not map then
			return nil
		end

		local waterBase=map:FindFirstChild("WaterBase-Plane")

		if waterBase and waterBase:IsA("BasePart") then
			return waterBase
		end

		return nil

	end

	local function getWaterTop()

		local waterBase=findWaterBase()

		if not waterBase then
			return nil
		end

		return waterBase.Position.Y + (waterBase.Size.Y/2)

	end

	local function isInsideWater(root,waterBase)

		if not root or not waterBase then
			return false
		end

		local localPosition=
			waterBase.CFrame:PointToObjectSpace(
				root.Position
			)

		local halfX=
			waterBase.Size.X/2

		local halfZ=
			waterBase.Size.Z/2

		return
			math.abs(localPosition.X)<=halfX
			and
			math.abs(localPosition.Z)<=halfZ

	end

	local function removeWaterPlatform()

		if waterPlatform then

			local old=waterPlatform

			waterPlatform=nil

			pcall(function()
				old:Destroy()
			end)

		end

	end

	local function createWaterPlatform()

		removeWaterPlatform()

		local root=getRoot()

		if not root then
			return nil
		end

		local part=Instance.new("Part")

		part.Name="LPT_WaterWalk"
		part.Size=WATER_SIZE

		part.Anchored=true
		part.CanCollide=true
		part.CanTouch=false
		part.CanQuery=false

		part.Transparency=1

		part.CastShadow=false

		part.Parent=workspace

		waterPlatform=part

		return part

	end

	local function updateWaterPlatform()

		if not PVP.WalkOnWater then

			removeWaterPlatform()

			return

		end

		local root=getRoot()
		local humanoid=getHumanoid()

		if not root or not humanoid then

			removeWaterPlatform()

			return

		end

		local waterBase=findWaterBase()

		if not waterBase then

			removeWaterPlatform()

			return

		end

		if not isInsideWater(root,waterBase) then

			removeWaterPlatform()

			return

		end

		if not waterPlatform
			or not waterPlatform.Parent then

			waterPlatform=createWaterPlatform()

		end

		if not waterPlatform then
			return
		end

		local waterTop=getWaterTop()

		if not waterTop then
			return
		end

		local platformY=
			waterTop
			- (waterPlatform.Size.Y/2)
			+ WATER_SURFACE_OFFSET

		waterPlatform.CFrame=
			CFrame.new(
				root.Position.X,
				platformY,
				root.Position.Z
			)

		local state=humanoid:GetState()

		if state==Enum.HumanoidStateType.Swimming then

			humanoid:ChangeState(
				Enum.HumanoidStateType.Running
			)

		end

	end

	setupWaterWalk=function()

		disconnect(waterConnection)

		waterConnection=nil

		removeWaterPlatform()

		if not PVP.WalkOnWater then
			return
		end

		waterConnection=
			RunService.RenderStepped:Connect(
				function()

					updateWaterPlatform()

				end
			)

		table.insert(Connections,waterConnection)

	end

	local function setupWaterWalk()

		disconnect(waterConnection)

		waterConnection=nil

		removeWaterPlatform()

		if not PVP.WalkOnWater then
			return
		end

		waterConnection=RunService.RenderStepped:Connect(function()

					updateWaterPlatform()

				end
			)

		table.insert(Connections,waterConnection)

	end

	function PVPModule:Set(name,value)

		if name=="WalkSpeed" then

			local number=
				tonumber(value)

			if not number then
				return false
			end

			PVP.WalkSpeed=
				math.clamp(
					number,
					0,
					500
				)

			if PVP.ChangeWalkSpeed then

				applyWalkSpeed()

			end

			return true

		elseif name=="JumpPower" then

			local number=
				tonumber(value)

			if not number then
				return false
			end

			PVP.JumpPower=
				math.clamp(
					number,
					0,
					500
				)

			if PVP.ChangeJumpPower then

				applyJumpPower()

			end

			return true

		elseif name=="ChangeWalkSpeed" then

			PVP.ChangeWalkSpeed=
				toBoolean(value)

			if PVP.ChangeWalkSpeed then

				applyWalkSpeed()

			else

				resetWalkSpeed()

			end

			return true

		elseif name=="ChangeJumpPower" then

			PVP.ChangeJumpPower=
				toBoolean(value)

			if PVP.ChangeJumpPower then

				applyJumpPower()

			else

				resetJumpPower()

			end

			return true

		elseif name=="WalkOnWater" then

			PVP.WalkOnWater=
				toBoolean(value)

			setupWaterWalk()

			return true

		end

		warn(
			"[LPT PVP] Unknown setting:",
			name
		)

		return false

	end

	function PVPModule:Get(name)

		if PVP[name]~=nil then

			return PVP[name]

		end

		return false

	end

	function PVPModule:GetAll()

		local result={}

		for name,value in pairs(PVP) do

			result[name]=value

		end

		return result

	end

	function PVPModule:Destroy()

		PVP.WalkSpeed=16
		PVP.JumpPower=50

		PVP.ChangeWalkSpeed=false
		PVP.ChangeJumpPower=false
		PVP.WalkOnWater=false

		disconnectHumanoidConnections()

		disconnectAll()

		movementConnection=nil
		waterConnection=nil

		removeWaterPlatform()

		local humanoid=
			getHumanoid()

		if humanoid then

			humanoid.WalkSpeed=16

			humanoid.UseJumpPower=true
			humanoid.JumpPower=50

		end

		destroyCreatedObjects()

	end

	return PVPModule
end)()

return function(P,Ctx)
	local Players=game:GetService("Players")
	local RunService=game:GetService("RunService")
	local VirtualUser=game:GetService("VirtualUser")
	local StarterGui=game:GetService("StarterGui")
	local Lighting=game:GetService("Lighting")

	local player=Players.LocalPlayer
	local PVP=PVPModule

	local function setPVP(name,value)
		if PVP then
			PVP:Set(name,value)
		end
	end

	P:Section("Tốc độ và nhảy")

	P:Slider({Name="WalkSpeed",Key="WalkSpeed",Min=0,Max=500,Default=16,Callback=function(value)
		setPVP("WalkSpeed",value)
	end})

	P:Slider({Name="JumpPower",Key="JumpPower",Min=0,Max=500,Default=50,Callback=function(value)
		setPVP("JumpPower",value)
	end})

	P:Toggle({Name="Đổi WalkSpeed",Key="ChangeWalkSpeed",Default=false,Callback=function(value)
		setPVP("ChangeWalkSpeed",value)
	end})

	P:Toggle({Name="Đổi JumpPower",Key="ChangeJumpPower",Default=false,Callback=function(value)
		setPVP("ChangeJumpPower",value)
	end})

	P:Toggle({Name="Đi trên nước",Key="WalkOnWater",Default=false,Callback=function(value)
		setPVP("WalkOnWater",value)
	end})

	P:Section("Bay và xuyên tường")

	local flySpeed=50
	local flying=false
	local flyConnection=nil
	local flyVelocity=nil
	local flyGyro=nil

	local function stopFly()
		flying=false

		if flyConnection then
			flyConnection:Disconnect()
			flyConnection=nil
		end

		if flyVelocity then
			flyVelocity:Destroy()
			flyVelocity=nil
		end

		if flyGyro then
			flyGyro:Destroy()
			flyGyro=nil
		end

		local character=player.Character
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")

		if humanoid then
			humanoid.PlatformStand=false
		end
	end

	local function startFly()
		stopFly()

		local character=player.Character
		local root=character and character:FindFirstChild("HumanoidRootPart")
		local humanoid=character and character:FindFirstChildOfClass("Humanoid")

		if not root or not humanoid then
			return
		end

		flying=true
		humanoid.PlatformStand=true

		flyVelocity=Instance.new("BodyVelocity")
		flyVelocity.MaxForce=Vector3.new(1e9,1e9,1e9)
		flyVelocity.Velocity=Vector3.zero
		flyVelocity.Parent=root

		flyGyro=Instance.new("BodyGyro")
		flyGyro.MaxTorque=Vector3.new(1e9,1e9,1e9)
		flyGyro.P=9000
		flyGyro.CFrame=root.CFrame
		flyGyro.Parent=root

		flyConnection=RunService.RenderStepped:Connect(function()
			local camera=workspace.CurrentCamera

			if not flying or not camera or not root.Parent then
				return
			end

			local move=camera.CFrame:VectorToObjectSpace(humanoid.MoveDirection)
			local direction=camera.CFrame.LookVector*(-move.Z)+camera.CFrame.RightVector*move.X

			flyVelocity.Velocity=direction*flySpeed
			flyGyro.CFrame=camera.CFrame
		end)
	end

	P:Slider({Name="Tốc độ bay",Key="FlySpeed",Min=10,Max=300,Default=50,Callback=function(value)
		flySpeed=value
	end})

	P:Toggle({Name="Bật bay (Fly)",Callback=function(enabled)
		if enabled then
			startFly()
		else
			stopFly()
		end
	end})

	local noclipConnection=nil

	P:Toggle({Name="Xuyên tường (No Clip)",Key="NoClip",Default=false,Callback=function(enabled)
		if noclipConnection then
			noclipConnection:Disconnect()
			noclipConnection=nil
		end

		if enabled then
			noclipConnection=RunService.Stepped:Connect(function()
				local character=player.Character

				if not character then
					return
				end

				for _,part in ipairs(character:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide=false
					end
				end
			end)
		end
	end})

	Ctx.OnClose(function()
		stopFly()

		if noclipConnection then
			noclipConnection:Disconnect()
		end
	end)

	P:Section("Hệ thống")

	local afkConnection=nil

	P:Toggle({Name="Chống AFK",Key="AntiAFK",Default=true,Callback=function(enabled)
		if afkConnection then
			afkConnection:Disconnect()
			afkConnection=nil
		end

		if enabled then
			afkConnection=player.Idled:Connect(function()
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.zero)
				end)
			end)
		end
	end})

	Ctx.OnClose(function()
		if afkConnection then
			afkConnection:Disconnect()
		end
	end)

	P:Toggle({Name="Tắt khung chat",Key="DisableChat",Default=false,Callback=function(enabled)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Chat,not enabled)
		end)
	end})

	P:Toggle({Name="Tắt bảng người chơi",Key="DisableLeaderboard",Default=false,Callback=function(enabled)
		pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,not enabled)
		end)
	end})

	P:Section("Giao diện game")

	P:Button({Name="Mở bảng Awakenings",Callback=function()
		pcall(function()
			player.PlayerGui.Main.AwakeningToggler.Visible=true
		end)
	end})

	P:Button({Name="Mở bảng chọn danh hiệu",Callback=function()
		pcall(function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("getTitles",true)
			player.PlayerGui.Main.Titles.Visible=true
		end)
	end})

	local savedLighting=nil

	P:Toggle({Name="Sáng toàn bản đồ (Full Bright)",Key="FullBright",Default=false,Callback=function(enabled)
		if enabled then
			savedLighting=savedLighting or {
				Lighting.Ambient,
				Lighting.ColorShift_Bottom,
				Lighting.ColorShift_Top
			}

			Lighting.Ambient=Color3.new(1,1,1)
			Lighting.ColorShift_Bottom=Color3.new(1,1,1)
			Lighting.ColorShift_Top=Color3.new(1,1,1)
		elseif savedLighting then
			Lighting.Ambient=savedLighting[1]
			Lighting.ColorShift_Bottom=savedLighting[2]
			Lighting.ColorShift_Top=savedLighting[3]
		end
	end})
end
