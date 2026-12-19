return function(Hub)
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local Lighting = game:GetService("Lighting")

    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")

    local alive = true
    local connections = {}

    local State = {
        WalkSpeed = 16,
        JumpPower = 50,
        FlySpeed = 90,
        AimFOV = 360,
        WalkSpeedOn = false,
        JumpPowerOn = false,
        NoClip = false,
        Fly = false,
        ESP = false,
        Aim = false,
        TeamCheck = false,
        VisibleCheck = false
    }

    local function bind(connection)
        table.insert(connections, connection)
        return connection
    end

    local function getCharacter()
        return player.Character
    end

    local function getHumanoid()
        local character = getCharacter()
        return character and character:FindFirstChildOfClass("Humanoid")
    end

    local function getRoot()
        local character = getCharacter()
        return character and character:FindFirstChild("HumanoidRootPart")
    end

    local function getTargetPart(character)
        if not character then
            return nil
        end
        for _, name in ipairs({"HumanoidRootPart", "Head", "UpperTorso", "Torso", "LowerTorso"}) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                return part
            end
        end
        for _, object in ipairs(character:GetChildren()) do
            if object:IsA("BasePart") then
                return object
            end
        end
        return nil
    end

    local function isTeammate(other)
        return player.Team ~= nil and other.Team == player.Team
    end

    local original = {}

    local function applyMovement()
        local humanoid = getHumanoid()
        if not humanoid then
            return
        end
        pcall(function()
            if State.WalkSpeedOn then
                humanoid.WalkSpeed = State.WalkSpeed
            elseif original.WalkSpeed then
                humanoid.WalkSpeed = original.WalkSpeed
            end
            if State.JumpPowerOn then
                humanoid.UseJumpPower = true
                humanoid.JumpPower = State.JumpPower
            elseif original.JumpPower then
                humanoid.JumpPower = original.JumpPower
            end
        end)
    end

    local function captureOriginal()
        local humanoid = getHumanoid()
        if not humanoid then
            return
        end
        if original.WalkSpeed == nil and not State.WalkSpeedOn then
            original.WalkSpeed = humanoid.WalkSpeed
        end
        if original.JumpPower == nil and not State.JumpPowerOn then
            original.JumpPower = humanoid.JumpPower
        end
    end

    bind(RunService.Heartbeat:Connect(function()
        local humanoid = getHumanoid()
        if not humanoid then
            return
        end
        if State.WalkSpeedOn and humanoid.WalkSpeed ~= State.WalkSpeed then
            pcall(function()
                humanoid.WalkSpeed = State.WalkSpeed
            end)
        end
        if State.JumpPowerOn and humanoid.JumpPower ~= State.JumpPower then
            pcall(function()
                humanoid.UseJumpPower = true
                humanoid.JumpPower = State.JumpPower
            end)
        end
    end))

    local originalCollision = {}

    local function restoreCollision()
        for part, canCollide in pairs(originalCollision) do
            if part and part.Parent then
                pcall(function()
                    part.CanCollide = canCollide
                end)
            end
        end
        table.clear(originalCollision)
    end

    bind(RunService.Stepped:Connect(function()
        if not State.NoClip then
            return
        end
        local character = getCharacter()
        if not character then
            return
        end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                if originalCollision[part] == nil then
                    originalCollision[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end))

    local flyConnection = nil

    local function stopFly()
        if flyConnection then
            flyConnection:Disconnect()
            flyConnection = nil
        end
        local humanoid = getHumanoid()
        local root = getRoot()
        if humanoid then
            humanoid.PlatformStand = false
            humanoid.AutoRotate = true
        end
        if root then
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
        end
    end

    local function startFly()
        stopFly()
        local locked = nil

        flyConnection = RunService.Heartbeat:Connect(function()
            if not State.Fly then
                return
            end

            local root = getRoot()
            local humanoid = getHumanoid()
            local camera = workspace.CurrentCamera
            if not root or not humanoid or not camera then
                return
            end

            humanoid.PlatformStand = true
            humanoid.AutoRotate = false

            if not locked then
                locked = root.Position
            end

            local look = camera.CFrame.LookVector
            local right = camera.CFrame.RightVector
            local direction = Vector3.zero

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                direction = direction + look
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                direction = direction - look
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                direction = direction + right
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                direction = direction - right
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                direction = direction + Vector3.yAxis
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                direction = direction - Vector3.yAxis
            end

            local flatLook = Vector3.new(look.X, 0, look.Z)
            local flatRight = Vector3.new(right.X, 0, right.Z)

            if direction.Magnitude == 0 and flatLook.Magnitude > 0.001 and flatRight.Magnitude > 0.001 then
                local move = humanoid.MoveDirection
                if move.Magnitude > 0 then
                    direction = look * move:Dot(flatLook.Unit) + right * move:Dot(flatRight.Unit)
                end
            end

            if direction.Magnitude > 0 then
                root.AssemblyLinearVelocity = direction.Unit * State.FlySpeed
                root.AssemblyAngularVelocity = Vector3.zero
                locked = root.Position
                if flatLook.Magnitude > 0.001 then
                    root.CFrame = CFrame.lookAt(root.Position, root.Position + flatLook.Unit)
                end
            else
                root.AssemblyLinearVelocity = Vector3.zero
                root.AssemblyAngularVelocity = Vector3.zero
                if flatLook.Magnitude > 0.001 then
                    root.CFrame = CFrame.lookAt(locked, locked + flatLook.Unit)
                else
                    root.CFrame = CFrame.new(locked) * root.CFrame.Rotation
                end
            end
        end)
    end

    bind(player.CharacterAdded:Connect(function(character)
        table.clear(original)
        table.clear(originalCollision)
        local humanoid = character:WaitForChild("Humanoid", 10)
        if not humanoid then
            return
        end
        task.wait(0.15)
        captureOriginal()
        applyMovement()
        if State.Fly then
            startFly()
        end
    end))

    local espObjects = {}

    local function removeESP(target)
        local data = espObjects[target]
        if data then
            if data.Highlight then
                pcall(function()
                    data.Highlight:Destroy()
                end)
            end
            if data.Billboard then
                pcall(function()
                    data.Billboard:Destroy()
                end)
            end
        end
        espObjects[target] = nil
    end

    local function clearAllESP()
        for target in pairs(espObjects) do
            removeESP(target)
        end
    end

    local function createESP(target, character, part)
        removeESP(target)

        local highlight = Instance.new("Highlight")
        highlight.Name = "LPT_ESP_Highlight"
        highlight.Adornee = character
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        highlight.FillColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.7
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.OutlineTransparency = 0
        highlight.Parent = workspace

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "LPT_ESP_Info"
        billboard.Adornee = part
        billboard.Size = UDim2.fromOffset(200, 44)
        billboard.StudsOffset = Vector3.new(0, 3.2, 0)
        billboard.AlwaysOnTop = true
        billboard.MaxDistance = 100000
        billboard.LightInfluence = 0
        billboard.ResetOnSpawn = false
        billboard.Parent = playerGui

        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, 0, 0, 24)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = target.DisplayName
        nameLabel.TextColor3 = Color3.new(1, 1, 1)
        nameLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        nameLabel.TextStrokeTransparency = 0.2
        nameLabel.TextSize = 16
        nameLabel.Font = Enum.Font.GothamBold
        nameLabel.Parent = billboard

        local distanceLabel = Instance.new("TextLabel")
        distanceLabel.Size = UDim2.new(1, 0, 0, 18)
        distanceLabel.Position = UDim2.fromOffset(0, 24)
        distanceLabel.BackgroundTransparency = 1
        distanceLabel.Text = "0 m"
        distanceLabel.TextColor3 = Color3.fromRGB(200, 200, 205)
        distanceLabel.TextStrokeColor3 = Color3.new(0, 0, 0)
        distanceLabel.TextStrokeTransparency = 0.2
        distanceLabel.TextSize = 13
        distanceLabel.Font = Enum.Font.GothamMedium
        distanceLabel.Parent = billboard

        local data = {
            Character = character,
            Part = part,
            Highlight = highlight,
            Billboard = billboard,
            NameLabel = nameLabel,
            DistanceLabel = distanceLabel
        }
        espObjects[target] = data
        return data
    end

    local function refreshESP()
        local seen = {}
        local myRoot = getRoot()

        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= player then
                seen[target] = true

                local character = target.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local part = character and getTargetPart(character)
                local skip = State.TeamCheck and isTeammate(target)

                if skip or not character or not character.Parent or not humanoid or humanoid.Health <= 0 or not part then
                    removeESP(target)
                else
                    local data = espObjects[target]
                    if not data or data.Character ~= character or not data.Highlight.Parent or not data.Billboard.Parent then
                        data = createESP(target, character, part)
                    elseif data.Part ~= part then
                        data.Part = part
                        data.Billboard.Adornee = part
                    end

                    data.NameLabel.Text = target.DisplayName
                    if myRoot then
                        local distance = (myRoot.Position - part.Position).Magnitude
                        data.DistanceLabel.Text = string.format("%d m", math.floor(distance + 0.5))
                    end
                end
            end
        end

        for target in pairs(espObjects) do
            if not seen[target] then
                removeESP(target)
            end
        end
    end

    local espToken = 0

    local function setESP(enabled)
        State.ESP = enabled
        espToken = espToken + 1
        local token = espToken
        if enabled then
            task.spawn(function()
                while alive and State.ESP and token == espToken do
                    pcall(refreshESP)
                    task.wait(0.2)
                end
            end)
        else
            clearAllESP()
        end
    end

    local aimCircle = nil

    local function getAimCircle()
        if aimCircle and aimCircle.Parent then
            return aimCircle
        end
        local circle = Instance.new("Frame")
        circle.Name = "AimFOVCircle"
        circle.AnchorPoint = Vector2.new(.5, .5)
        circle.Position = UDim2.fromScale(.5, .5)
        circle.Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2)
        circle.BackgroundTransparency = 1
        circle.Visible = false
        circle.ZIndex = 0
        circle.Parent = Hub.Gui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = circle

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Thickness = 1.5
        stroke.Transparency = 0.4
        stroke.Parent = circle

        aimCircle = circle
        return circle
    end

    local function getAimTarget()
        local camera = workspace.CurrentCamera
        if not camera then
            return nil
        end

        local viewport = camera.ViewportSize
        local center = Vector2.new(viewport.X / 2, viewport.Y / 2)
        local bestPart = nil
        local bestDistance = State.AimFOV

        for _, target in ipairs(Players:GetPlayers()) do
            if target ~= player and not (State.TeamCheck and isTeammate(target)) then
                local character = target.Character
                local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                local part = character and getTargetPart(character)

                if humanoid and humanoid.Health > 0 and part then
                    local screenPosition, onScreen = camera:WorldToViewportPoint(part.Position)

                    if onScreen then
                        local visible = true

                        if State.VisibleCheck then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            params.FilterDescendantsInstances = {player.Character}
                            params.IgnoreWater = true

                            local origin = camera.CFrame.Position
                            local result = workspace:Raycast(origin, part.Position - origin, params)
                            if result and not result.Instance:IsDescendantOf(character) then
                                visible = false
                            end
                        end

                        if visible then
                            local distance = (Vector2.new(screenPosition.X, screenPosition.Y) - center).Magnitude
                            if distance < bestDistance then
                                bestDistance = distance
                                bestPart = part
                            end
                        end
                    end
                end
            end
        end

        return bestPart
    end

    bind(RunService.RenderStepped:Connect(function()
        if not State.Aim then
            if aimCircle and aimCircle.Visible then
                aimCircle.Visible = false
            end
            return
        end

        local circle = getAimCircle()
        circle.Visible = true
        circle.Size = UDim2.fromOffset(State.AimFOV * 2, State.AimFOV * 2)

        local camera = workspace.CurrentCamera
        if not camera then
            return
        end

        local target = getAimTarget()
        if target then
            camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target.Position)
        end
    end))

    local fixingLag = false

    local function fixLag()
        if fixingLag then
            return
        end
        fixingLag = true
        Hub:Notify("Đang giảm lag...")

        local parts = 0
        local effects = 0
        local textures = 0

        pcall(function()
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 1
                terrain.Decoration = false
            end
        end)

        pcall(function()
            Lighting.GlobalShadows = false
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
            Lighting.Brightness = 1
            for _, object in ipairs(Lighting:GetDescendants()) do
                if object:IsA("PostEffect") then
                    object.Enabled = false
                    effects = effects + 1
                elseif object:IsA("Atmosphere") then
                    object.Density = 0
                    object.Haze = 0
                    object.Glare = 0
                    effects = effects + 1
                end
            end
        end)

        local descendants = workspace:GetDescendants()
        for index, object in ipairs(descendants) do
            pcall(function()
                if object:IsA("BasePart") then
                    parts = parts + 1
                    object.Material = Enum.Material.SmoothPlastic
                    object.Reflectance = 0
                    object.CastShadow = false
                    if object:IsA("MeshPart") then
                        object.RenderFidelity = Enum.RenderFidelity.Performance
                    end
                elseif object:IsA("Decal") or object:IsA("Texture") then
                    textures = textures + 1
                    object.Transparency = 1
                elseif object:IsA("SurfaceAppearance") then
                    textures = textures + 1
                    object:Destroy()
                elseif object:IsA("ParticleEmitter") then
                    effects = effects + 1
                    object.Enabled = false
                    object.Rate = 0
                elseif object:IsA("Trail") or object:IsA("Beam") or object:IsA("Smoke") or object:IsA("Fire") or object:IsA("Sparkles") then
                    effects = effects + 1
                    object.Enabled = false
                elseif object:IsA("PointLight") or object:IsA("SpotLight") or object:IsA("SurfaceLight") then
                    effects = effects + 1
                    object.Enabled = false
                elseif object:IsA("Highlight") and object.Name ~= "LPT_ESP_Highlight" then
                    effects = effects + 1
                    object.Enabled = false
                end
            end)
            if index % 300 == 0 then
                task.wait()
            end
        end

        Hub:Notify(string.format("Đã giảm lag: %d part · %d hiệu ứng · %d texture", parts, effects, textures))
        fixingLag = false
    end

    Hub:AddTab({
        Name = "Settings",
        Sub = "Tinh chỉnh thông số",
        Order = 3,
        Build = function(page)
            page:Slider({
                Name = "Walk Speed",
                Min = 1,
                Max = 500,
                Default = 16,
                Callback = function(value)
                    State.WalkSpeed = value
                    applyMovement()
                end
            })
            page:Slider({
                Name = "Jump Power",
                Min = 1,
                Max = 500,
                Default = 50,
                Callback = function(value)
                    State.JumpPower = value
                    applyMovement()
                end
            })
            page:Slider({
                Name = "Fly Speed",
                Min = 1,
                Max = 500,
                Default = 90,
                Callback = function(value)
                    State.FlySpeed = value
                end
            })
            page:Slider({
                Name = "Aim FOV",
                Min = 20,
                Max = 800,
                Default = 360,
                Callback = function(value)
                    State.AimFOV = value
                end
            })
            page:Button({
                Name = "Fix Lag",
                Note = "Giảm đồ hoạ để game mượt hơn",
                Callback = fixLag
            })
            page:Button({
                Name = "Copy PlaceId",
                Note = "Sao chép PlaceId để đăng ký game",
                Callback = function()
                    local info = tostring(game.PlaceId)
                    if setclipboard then
                        setclipboard(info)
                        Hub:Notify("Đã sao chép PlaceId: " .. info)
                    else
                        Hub:Notify("PlaceId: " .. info)
                    end
                end
            })
        end
    })

    Hub:AddTab({
        Name = "Main",
        Sub = "Di chuyển",
        Order = 1,
        Build = function(page)
            page:Toggle({
                Name = "Walk Speed",
                Note = "Chạy nhanh theo giá trị ở tab Settings",
                Callback = function(on)
                    if on then
                        captureOriginal()
                    end
                    State.WalkSpeedOn = on
                    applyMovement()
                end
            })
            page:Toggle({
                Name = "Jump Power",
                Note = "Nhảy cao theo giá trị ở tab Settings",
                Callback = function(on)
                    if on then
                        captureOriginal()
                    end
                    State.JumpPowerOn = on
                    applyMovement()
                end
            })
            page:Toggle({
                Name = "No Clip",
                Note = "Đi xuyên tường",
                Callback = function(on)
                    State.NoClip = on
                    if not on then
                        restoreCollision()
                    end
                end
            })
            page:Toggle({
                Name = "Fly",
                Note = "Bay: W A S D, Space lên, Ctrl xuống",
                Callback = function(on)
                    State.Fly = on
                    if on then
                        startFly()
                    else
                        stopFly()
                    end
                end
            })
        end
    })

    Hub:AddTab({
        Name = "Aim",
        Sub = "Ngắm và nhìn xuyên tường",
        Order = 2,
        Build = function(page)
            page:Toggle({
                Name = "ESP Player",
                Note = "Hiện khung, tên và khoảng cách người chơi",
                Callback = function(on)
                    setESP(on)
                end
            })
            page:Toggle({
                Name = "Aim Bot",
                Note = "Tự xoay camera về người gần tâm màn hình",
                Callback = function(on)
                    State.Aim = on
                    if on then
                        getAimCircle().Visible = true
                    end
                end
            })
            page:Toggle({
                Name = "Team Check",
                Note = "Bỏ qua đồng đội (áp dụng cho ESP và Aim)",
                Callback = function(on)
                    State.TeamCheck = on
                end
            })
            page:Toggle({
                Name = "Visible Check",
                Note = "Chỉ ngắm người không bị che khuất",
                Callback = function(on)
                    State.VisibleCheck = on
                end
            })
        end
    })

    Hub.Gui.Destroying:Connect(function()
        alive = false
        State.Fly = false
        State.NoClip = false
        State.Aim = false
        State.ESP = false
        stopFly()
        restoreCollision()
        clearAllESP()
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end
        table.clear(connections)
    end)
end
