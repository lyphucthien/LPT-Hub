local Config = getgenv().Config or {}
getgenv().Config = Config

local function option(name, default)
    if Config[name] == nil then return default end
    return Config[name]
end

local C = {
    Team = "Pirates",
    MaxLevel = option("Max Level", 2800),
    Speed = 220,
    Height = 25,
    AttackDelay = option("Attack Delay", 0.06),
    MeleeMastery = 400,
    SwordMastery = 350,
    FileName = "KaitunBF.lua",
    FixLag = option("Auto Fix Lag", false),
    Rejoin = true,
    Haki = true,
    Submerged = true,
    Webhook = option("Webhook", {})
}

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Run = game:GetService("RunService")
local Http = game:GetService("HttpService")
local TP = game:GetService("TeleportService")
local VU = game:GetService("VirtualUser")
local Gui = game:GetService("StarterGui")
local LP = Players.LocalPlayer
local CommF = RS:WaitForChild("Remotes"):WaitForChild("CommF_")

local function comm(...)
    local args = {...}
    local ok, res = pcall(function() return CommF:InvokeServer(unpack(args)) end)
    if ok then return res end
end

local function note(text)
    pcall(Gui.SetCore, Gui, "SendNotification", {Title = "Kaitun", Text = text, Duration = 8})
end

if not LP.Team then comm("SetTeam", C.Team) end
repeat task.wait(1) until LP:FindFirstChild("Data") and LP.Character

local saveName = "Kaitun_" .. LP.UserId .. ".json"
local save = {done = {}, visited = {}}
pcall(function()
    if isfile(saveName) then save = Http:JSONDecode(readfile(saveName)) end
end)
local function store()
    pcall(writefile, saveName, Http:JSONEncode(save))
end

local queue = queue_on_teleport or (syn and syn.queue_on_teleport)
if queue then
    LP.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started then
            pcall(function()
                local json = Http:JSONEncode(Config)
                queue("getgenv().Config = game:GetService('HttpService'):JSONDecode([==[" .. json .. "]==]) loadstring(readfile('" .. C.FileName .. "'))()")
            end)
        end
    end)
end

LP.Idled:Connect(function()
    VU:CaptureController()
    VU:ClickButton2(Vector2.new())
end)

local function level() return LP.Data.Level.Value end

if C.Rejoin then
    task.spawn(function()
        local ok, err = pcall(function()
            local overlay = game:GetService("CoreGui"):WaitForChild("RobloxPromptGui"):WaitForChild("promptOverlay")
            local busy = false
            local function rejoin(child)
                if busy or child.Name ~= "ErrorPrompt" then return end
                busy = true
                while task.wait(8) do
                    pcall(function() TP:Teleport(game.PlaceId, LP) end)
                end
            end
            overlay.ChildAdded:Connect(rejoin)
            local shown = overlay:FindFirstChild("ErrorPrompt")
            if shown then task.spawn(rejoin, shown) end
        end)
        if not ok then warn("[Kaitun] rejoin: " .. tostring(err)) end
    end)
end

local function fixLag()
    local Lighting = game:GetService("Lighting")
    local function strip(o)
        if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Smoke") or o:IsA("Fire") or o:IsA("Sparkles") then
            o.Enabled = false
        elseif o:IsA("Decal") then
            o.Transparency = 1
        elseif o:IsA("BasePart") then
            o.Material = Enum.Material.SmoothPlastic
            o.Reflectance = 0
            o.CastShadow = false
        elseif o:IsA("PostEffect") then
            o.Enabled = false
        end
    end
    pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
    Lighting.GlobalShadows = false
    for _, o in ipairs(Lighting:GetDescendants()) do pcall(strip, o) end
    for i, o in ipairs(workspace:GetDescendants()) do
        pcall(strip, o)
        if i % 2000 == 0 then task.wait() end
    end
    workspace.DescendantAdded:Connect(function(o) pcall(strip, o) end)
end
if C.FixLag then task.spawn(fixLag) end

local send = request or http_request or (syn and syn.request)
local hook = type(C.Webhook) == "table" and C.Webhook or {}
if hook.Enabled and hook.Url and hook.Url ~= "" and send then
    task.spawn(function()
        while true do
            local ok, err = pcall(function()
                local data = LP.Data
                local text = string.format("**%s** | Level %d | Beli %d | Fragments %d", LP.Name, data.Level.Value, data.Beli.Value, data.Fragments.Value)
                send({Url = hook.Url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = Http:JSONEncode({content = text})})
            end)
            if not ok then warn("[Kaitun] webhook: " .. tostring(err)) end
            task.wait(math.max(tonumber(hook.Minutes) or 10, 1) * 60)
        end
    end)
end

local function sea()
    local map = workspace:GetAttribute("MAP")
    if map then return tonumber(tostring(map):match("%d")) end
    local ids = {[2753915549] = 1, [4442272183] = 2, [7449423635] = 3}
    return ids[game.PlaceId] or 1
end

local function char()
    local c = LP.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    local root = c and c:FindFirstChild("HumanoidRootPart")
    if hum and root and hum.Health > 0 then return c, hum, root end
end

Run.Stepped:Connect(function()
    local c = LP.Character
    if not c then return end
    for _, p in ipairs(c:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
    local root = c:FindFirstChild("HumanoidRootPart")
    if root and not root:FindFirstChild("KaitunHold") then
        local hold = Instance.new("BodyVelocity")
        hold.Name = "KaitunHold"
        hold.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        hold.Velocity = Vector3.zero
        hold.Parent = root
    end
end)

local portals = {
    {Vector3.new(-4607.8, 872.5, -1667.6), Vector3.new(-7894.6, 5547.1, -380.3), Vector3.new(61163.9, 11.7, 1819.8), Vector3.new(3864.7, 6.7, -1926.2)},
    {Vector3.new(-288.5, 306.1, 598), Vector3.new(2284.9, 15.2, 905.5), Vector3.new(923.2, 126.9, 32852.8), Vector3.new(-6508.6, 89, -132.8)},
    {Vector3.new(-5075.5, 314.5, -3150), Vector3.new(-12471.2, 374.9, -7551.7), Vector3.new(5753.5, 610.8, -278.8)}
}
local portalBlocked = {}

local function usePortal(target)
    local _, _, root = char()
    if not root then return end
    local direct = (target - root.Position).Magnitude
    if direct < 3000 then return end
    local best, bestDistance = nil, direct - 1000
    for _, point in ipairs(portals[sea()] or {}) do
        local distance = (target - point).Magnitude
        if distance < bestDistance and os.clock() > (portalBlocked[point] or 0) then
            best, bestDistance = point, distance
        end
    end
    if not best then return end
    local before = root.Position
    comm("requestEntrance", best)
    task.wait(0.7)
    local _, _, now = char()
    if now and (now.Position - before).Magnitude < 500 then
        portalBlocked[best] = os.clock() + 60
    end
end

local function inSubmerged(position)
    return sea() == 3 and position.Y < -1000
end

local function goTo(cf)
    local _, hum, body = char()
    if body and inSubmerged(body.Position) and not inSubmerged(cf.Position) then
        hum.Health = 0
        task.wait(7)
        return false
    end
    usePortal(cf.Position)
    while true do
        local _, _, root = char()
        if not root then return false end
        local delta = cf.Position - root.Position
        local step = C.Speed * Run.Heartbeat:Wait()
        root.AssemblyLinearVelocity = Vector3.zero
        if delta.Magnitude <= math.max(step, 5) then
            root.CFrame = cf
            return true
        end
        root.CFrame = CFrame.new(root.Position + delta.Unit * step)
    end
end

local function findTool(name)
    local c = LP.Character
    return (c and c:FindFirstChild(name)) or LP.Backpack:FindFirstChild(name)
end

local function meleeTool()
    local c = LP.Character
    for _, box in ipairs({c, LP.Backpack}) do
        for _, t in ipairs(box:GetChildren()) do
            if t:IsA("Tool") and t.ToolTip == "Melee" then return t end
        end
    end
end

local weapon = nil

local function equip()
    local _, hum = char()
    if not hum then return end
    local t = weapon and findTool(weapon) or meleeTool()
    if t and t.Parent == LP.Backpack then hum:EquipTool(t) end
    return t
end

local Net = RS:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")

local sessionWarned = false
local function sessionId()
    local id
    pcall(function()
        local send = getrenv()._G.SendHitsToServer
        local thread = (getupvalues or debug.getupvalues)(send)[1]
        id = tostring(LP.UserId):sub(2, 4) .. tostring(thread):sub(11, 15)
    end)
    if not id and not sessionWarned then
        sessionWarned = true
        warn("[Kaitun] Không lấy được mã đánh, executor thiếu getrenv hoặc getupvalues")
    end
    return id
end

local idValue, idTime = nil, -10
local function cachedId()
    if os.clock() - idTime > 1 then
        idValue, idTime = sessionId(), os.clock()
    end
    return idValue
end

local function aura(origin)
    local targets = {}
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        local hum = m:FindFirstChildOfClass("Humanoid")
        local root = m:FindFirstChild("HumanoidRootPart")
        if hum and root and hum.Health > 0 then
            local distance = (root.Position - origin).Magnitude
            if distance <= 60 then
                table.insert(targets, {m, m:FindFirstChild("Head") or root, distance})
            end
        end
    end
    if #targets == 0 then return end
    table.sort(targets, function(a, b) return a[3] < b[3] end)
    local others = {}
    for i = 2, #targets do
        table.insert(others, {targets[i][1], targets[i][2]})
    end
    local health = 0
    for _, t in ipairs(targets) do
        local hum = t[1]:FindFirstChildOfClass("Humanoid")
        health = health + (hum and hum.Health or 0)
    end
    RegisterAttack:FireServer(0)
    RegisterHit:FireServer(targets[1][2], others, nil, cachedId())
    return health, targets[1][1]
end

local lastAttack = 0

local delayNow, nextHit = C.AttackDelay, 0
local lastHealth, lastTarget, lastDamage = 0, nil, os.clock()

Run.Heartbeat:Connect(function()
    local now = os.clock()
    if now < nextHit or now - lastAttack > 1 then return end
    nextHit = now + delayNow
    local _, _, root = char()
    if not root then return end
    local ok, health, target = pcall(function()
        if not equip() then return end
        return aura(root.Position)
    end)
    if not ok then
        nextHit = now + 3
        warn("[Kaitun] aura: " .. tostring(health))
        return
    end
    if not health then return end
    if target ~= lastTarget or health < lastHealth then
        if target == lastTarget then delayNow = math.max(C.AttackDelay, delayNow * 0.92) end
        lastDamage = now
    elseif now - lastDamage > 1.5 then
        delayNow = math.min(0.25, delayNow * 1.4)
        lastDamage = now
    end
    lastHealth, lastTarget = health, target
end)

local function attack()
    local c = char()
    if not c then return end
    if not c:FindFirstChild("HasBuso") then comm("Buso") end
    local t = equip()
    if not t then return end
    lastAttack = os.clock()
    if not cachedId() then
        t:Activate()
        VU:CaptureController()
        VU:Button1Down(Vector2.new(1280, 672))
        VU:Button1Up(Vector2.new(1280, 672))
    end
end

local function alive(m)
    local h = m and m:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0 and m:FindFirstChild("HumanoidRootPart")
end

local function findEnemy(names, includeStored)
    local boxes = {workspace.Enemies}
    if includeStored then table.insert(boxes, RS) end
    for _, box in ipairs(boxes) do
        for _, m in ipairs(box:GetChildren()) do
            if table.find(names, m.Name) and alive(m) then return m end
        end
    end
end

local function pull(name, anchor)
    pcall(function()
        sethiddenproperty(LP, "SimulationRadius", math.huge)
    end)
    for _, m in ipairs(workspace.Enemies:GetChildren()) do
        if m.Name == name and alive(m) then
            local root = m.HumanoidRootPart
            if (root.Position - anchor.Position).Magnitude < 300 then
                local hum = m:FindFirstChildOfClass("Humanoid")
                hum.WalkSpeed = 0
                hum.JumpPower = 0
                root.CanCollide = false
                root.CFrame = anchor
                root.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end
end

local tracked = {}

local function kill(mob, bring)
    local limit = os.clock() + 180
    local anchor = alive(mob) and CFrame.new(mob.HumanoidRootPart.Position)
    local lastHealth, lastHit = math.huge, os.clock()
    while alive(mob) and char() and os.clock() < limit do
        local health = mob:FindFirstChildOfClass("Humanoid").Health
        if health < lastHealth then
            lastHealth, lastHit = health, os.clock()
        end
        local stuck = os.clock() - lastHit
        if stuck > 12 then return end
        if bring and stuck < 4 then
            pull(mob.Name, anchor)
            goTo(anchor * CFrame.new(0, C.Height, 0))
        else
            goTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, C.Height - 5, 0))
        end
        local _, _, me = char()
        if me then
            for _, other in ipairs(workspace.Enemies:GetChildren()) do
                if other.Name == mob.Name and alive(other) and (other.HumanoidRootPart.Position - me.Position).Magnitude <= 70 then
                    tracked[other:FindFirstChildOfClass("Humanoid")] = other.Name
                end
            end
        end
        attack()
        task.wait(0.1)
    end
end

local function spawnOf(names)
    local folder = workspace:FindFirstChild("_WorldOrigin")
    folder = folder and folder:FindFirstChild("EnemySpawns")
    if not folder then return end
    for _, p in ipairs(folder:GetChildren()) do
        local clean = p.Name:gsub("%s*%[.-%]", "")
        if table.find(names, clean) then return p.CFrame * CFrame.new(0, C.Height, 0) end
    end
end

local lastSpot = {}
local patrolStep = 0

local function patrol(names)
    local points = {}
    local folder = workspace:FindFirstChild("_WorldOrigin")
    folder = folder and folder:FindFirstChild("EnemySpawns")
    if folder then
        for _, p in ipairs(folder:GetChildren()) do
            local clean = p.Name:gsub("%s*%[.-%]", "")
            if table.find(names, clean) then table.insert(points, p.Position) end
        end
    end
    if #points == 0 and lastSpot[names[1]] then points = {lastSpot[names[1]]} end
    if #points == 0 then return task.wait(1) end
    patrolStep = patrolStep + 1
    local target = points[patrolStep % #points + 1]
    if #points == 1 then
        local angle = patrolStep * math.pi / 3
        target = target + Vector3.new(math.cos(angle) * 60, 0, math.sin(angle) * 60)
    end
    goTo(CFrame.new(target + Vector3.new(0, C.Height + 10, 0)))
    task.wait(0.3)
end

local function hunt(names)
    local mob = findEnemy(names, false)
    if mob then
        lastSpot[names[1]] = mob.HumanoidRootPart.Position
        return kill(mob, true)
    end
    patrol(names)
end

local Quests = require(RS:WaitForChild("Quests"))
local Guide = require(RS:WaitForChild("GuideModule"))
local skipQuest = {MarineQuest = true, BartiloQuest = true, CitizenQuest = true}

local subBlocked = 0

local function pickQuest()
    local lv, s = level(), sea()
    local low = ({0, 700, 1500})[s]
    local high = math.min(lv, ({699, 1499, 100000})[s])
    if s == 3 and (not C.Submerged or os.clock() < subBlocked) then high = math.min(high, 2599) end
    local best
    for qName, list in pairs(Quests) do
        if not skipQuest[qName] then
            for i, q in ipairs(list) do
                for mob, count in pairs(q.Task) do
                    if count > 1 and q.LevelReq <= high and q.LevelReq >= low
                        and (not best or q.LevelReq > best.req) then
                        best = {name = qName, index = i, mob = mob, req = q.LevelReq}
                    end
                end
            end
        end
    end
    return best
end

local function giverOf(req)
    for npc, info in pairs(Guide.Data.NPCList) do
        if info.Levels and table.find(info.Levels, req) and typeof(npc) == "Instance" then
            return npc:IsA("Model") and npc:GetPivot() or npc.CFrame
        end
    end
end

local activeQuest = nil

local function questVisible()
    local main = LP.PlayerGui:FindFirstChild("Main")
    local q = main and main:FindFirstChild("Quest")
    if q and q.Visible then
        return q.Container.QuestTitle.Title.Text
    end
end

local function enterSubmerged()
    local tyrant = findEnemy({"Tyrant of the Skies"}, true)
    if tyrant then
        goTo(tyrant.HumanoidRootPart.CFrame * CFrame.new(0, C.Height, 0))
        return kill(tyrant, false)
    end
    goTo(CFrame.new(-16269.7, 25.2, 1373.7))
    task.wait(1)
    local ok, err = pcall(function()
        RS.Modules.Net["RF/SubmarineWorkerSpeak"]:InvokeServer("TravelToSubmergedIsland")
    end)
    task.wait(8)
    local _, _, root = char()
    if not ok or not root or not inSubmerged(root.Position) then
        subBlocked = os.clock() + 600
        note("Chưa xuống được Submerged, cần hạ Tyrant of the Skies")
        if not ok then warn("[Kaitun] submerged: " .. tostring(err)) end
    end
end

local current = nil

local function countKills()
    if not current then return end
    for hum, name in pairs(tracked) do
        if hum.Health <= 0 then
            if name == current.mob then current.kills = current.kills + 1 end
            tracked[hum] = nil
        elseif not hum.Parent then
            tracked[hum] = nil
        end
    end
end

local function questDone()
    if not current or activeQuest ~= current.key or current.sea ~= sea() then return true end
    if questVisible() then
        current.seen = true
        return false
    end
    if current.seen then
        task.wait(1)
        return not questVisible()
    end
    return current.kills >= current.need
end

local function farmLevel()
    countKills()
    if questDone() then
        local q = pickQuest()
        if not q then return task.wait(2) end
        if sea() == 3 and q.req >= 2600 then
            local _, _, root = char()
            if root and not inSubmerged(root.Position) then return enterSubmerged() end
        end
        if questVisible() then comm("AbandonQuest") end
        local function start()
            comm("StartQuest", q.name, q.index)
            local limit = os.clock() + 1.5
            repeat task.wait(0.2) until questVisible() or os.clock() > limit
            return questVisible()
        end
        local seen = start()
        if not seen then
            local cf = giverOf(q.req)
            if cf then goTo(cf * CFrame.new(0, 3, 4)) end
            seen = start()
        end
        local need = Quests[q.name][q.index].Task[q.mob]
        current = {key = q.name .. q.index, mob = q.mob, need = need, kills = 0, seen = seen and true or false, sea = sea()}
        activeQuest = current.key
        tracked = {}
    end
    hunt({current.mob})
end

local styles = {
    {"Black Leg", {"BuyBlackLeg"}},
    {"Electro", {"BuyElectro"}},
    {"Fishman Karate", {"BuyFishmanKarate"}},
    {"Dragon Claw", {"BlackbeardReward", "DragonClaw", "2"}},
    {"Superhuman", {"BuySuperhuman"}},
    {"Death Step", {"BuyDeathStep"}},
    {"Sharkman Karate", {"BuySharkmanKarate"}},
    {"Electric Claw", {"BuyElectricClaw"}},
    {"Dragon Talon", {"BuyDragonTalon"}}
}

local aliases = {["Dark Step"] = "Black Leg", ["Electric"] = "Electro", ["Water Kung Fu"] = "Fishman Karate"}

local function findStyle(name)
    local tool = findTool(name)
    for new, original in pairs(aliases) do
        if not tool and original == name then tool = findTool(new) end
    end
    return tool
end

local shops = {
    ["Black Leg"] = {150000, 0, {"Dark Step Teacher", "Black Leg Teacher"}, Vector3.new(-983, 14, 3990)},
    ["Electro"] = {500000, 0, {"Mad Scientist"}},
    ["Fishman Karate"] = {750000, 0, {"Water Kung-fu Teacher", "Water Kung Fu Teacher"}},
    ["Dragon Claw"] = {0, 1500, {"Sabi"}},
    ["Superhuman"] = {3000000, 0, {"Martial Arts Master"}},
    ["Death Step"] = {2500000, 5000, {"Phoeyu, the Reformed"}},
    ["Sharkman Karate"] = {2500000, 5000, {"Sharkman Teacher"}},
    ["Electric Claw"] = {3000000, 5000, {"Previous Hero"}},
    ["Dragon Talon"] = {3000000, 5000, {"Uzoth"}}
}

local function findNpc(names)
    for _, folder in ipairs({workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs")}) do
        for _, name in ipairs(names) do
            local npc = folder:FindFirstChild(name)
            if npc then return npc:GetPivot() end
        end
    end
end

local function buyStyle(s)
    local shop = shops[s[1]]
    if LP.Data.Beli.Value < shop[1] or LP.Data.Fragments.Value < shop[2] then return false end
    local spot = findNpc(shop[3]) or (shop[4] and CFrame.new(shop[4]))
    if spot then
        note("Đi mua " .. s[1])
        goTo(spot * CFrame.new(0, 0, 4))
        task.wait(0.5)
    end
    local result = comm(unpack(s[2]))
    task.wait(1)
    if findStyle(s[1]) then return true end
    warn("[Kaitun] chưa mua được " .. s[1] .. ", server trả về: " .. tostring(result))
    return false
end

local lastBuy = 0
local function manageMelee()
    local tool = meleeTool()
    if tool and tool:FindFirstChild("Level") and tool.Level.Value >= C.MeleeMastery and not save.done[tool.Name] then
        save.done[tool.Name] = true
        if aliases[tool.Name] then save.done[aliases[tool.Name]] = true end
        store()
        lastBuy = 0
    end
    if tool and not save.done[tool.Name] and tool.Name ~= "Combat" then return end
    if os.clock() - lastBuy < 60 then return end
    for _, s in ipairs(styles) do
        local shop = shops[s[1]]
        if not save.done[s[1]] and LP.Data.Beli.Value >= shop[1] and LP.Data.Fragments.Value >= shop[2] then
            lastBuy = os.clock()
            if buyStyle(s) then return end
        end
    end
end

local function inventory()
    local map = {}
    for _, item in ipairs(comm("getInventory") or {}) do
        map[item.Name] = item
    end
    return map
end

local function travel(n)
    if sea() == n then return true end
    comm(({"TravelMain", "TravelDressrosa", "TravelZou"})[n])
    task.wait(15)
    return false
end

local function materials(inv, list)
    for _, m in ipairs(list) do
        local have = inv[m[1]] and inv[m[1]].Count or 0
        if have < m[2] then
            note(m[1] .. " " .. have .. "/" .. m[2])
            if travel(m[3]) then
                if m[5] then comm("requestEntrance", m[5]) end
                for _ = 1, 10 do hunt(m[4]) end
            end
            return false
        end
    end
    return true
end

local godMats = {
    {"Fish Tail", 20, 3, {"Fishman Raider", "Fishman Captain"}},
    {"Magma Ore", 20, 2, {"Magma Ninja", "Lava Pirate"}},
    {"Mystic Droplet", 10, 2, {"Water Fighter"}},
    {"Dragon Scale", 10, 3, {"Dragon Crew Warrior", "Dragon Crew Archer"}}
}
local guitarMats = {
    {"Bones", 500, 3, {"Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy"}},
    {"Ectoplasm", 250, 2, {"Ship Deckhand", "Ship Engineer", "Ship Steward", "Ship Officer"}, Vector3.new(923.2, 126.9, 32852.8)}
}

local function tryGodhuman(inv)
    if save.godhuman or sea() < 2 then return false end
    for _, s in ipairs(styles) do
        if not save.done[s[1]] then return false end
    end
    if not materials(inv, godMats) then return true end
    if not travel(3) then return true end
    local d = LP.Data
    if d.Beli.Value < 5000000 then return false end
    if d.Fragments.Value < 5000 then
        save.needFrag = true
        return false
    end
    comm("BuyGodhuman")
    task.wait(1)
    if findTool("Godhuman") then
        save.godhuman = true
        store()
    end
    return false
end

local elites = {"Diablo", "Deandre", "Urban"}
local eliteCount, eliteCheck = 0, 0

local function doElite()
    if os.clock() - eliteCheck > 30 then
        eliteCount = tonumber(comm("EliteHunter", "Progress")) or eliteCount
        eliteCheck = os.clock()
    end
    local mob = findEnemy(elites, true)
    if not mob then return false end
    if not questVisible() or activeQuest ~= mob.Name then
        comm("AbandonQuest")
        comm("EliteHunter")
        task.wait(1)
        activeQuest = mob.Name
    end
    goTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, C.Height, 0))
    kill(mob, false)
    eliteCheck = 0
    return true
end

local function hop()
    note("Đang đổi server")
    local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&excludeFullGames=true&limit=100"
    local ok, data = pcall(function() return Http:JSONDecode(game:HttpGet(url)) end)
    if not ok or not data.data then return task.wait(20) end
    for _, server in ipairs(data.data) do
        if server.id ~= game.JobId and not table.find(save.visited, server.id) then
            table.insert(save.visited, server.id)
            if #save.visited > 200 then table.remove(save.visited, 1) end
            store()
            TP:TeleportToPlaceInstance(game.PlaceId, server.id, LP)
            return task.wait(15)
        end
    end
    save.visited = {}
    store()
    task.wait(20)
end

local function path(...)
    local node = workspace
    for _, name in ipairs({...}) do
        node = node and node:FindFirstChild(name)
    end
    return node
end

local function getYama()
    local handle = path("Map", "Waterfall", "SealedKatana", "Handle")
    local click = handle and handle:FindFirstChildOfClass("ClickDetector")
    if not click then
        goTo(CFrame.new(5251, 16, 452))
        return task.wait(2)
    end
    goTo(handle.CFrame)
    fireclickdetector(click)
    task.wait(1)
end

local status = {torches = 0}

local function getTushita()
    if findEnemy({"Longma"}, true) then
        local mob = findEnemy({"Longma"}, true)
        goTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, C.Height, 0))
        return kill(mob, false)
    end
    if not findEnemy({"rip_indra True Form"}, true) then return hop() end
    local door = path("Map", "Waterfall", "SecretRoom", "Room", "Door", "Door", "Hitbox")
    if not findTool("Holy Torch") and door then
        goTo(door.CFrame)
        task.wait(1)
    end
    local _, hum = char()
    local torch = findTool("Holy Torch")
    if hum and torch then
        hum:EquipTool(torch)
        for i = 1, 5 do
            local t = path("Map", "Turtle", "QuestTorches", "Torch" .. i)
            if t then
                goTo(t:IsA("Model") and t:GetPivot() or t.CFrame)
                task.wait(1.5)
                status.torches = i
            end
        end
    else
        note("Chưa lấy được Holy Torch")
        task.wait(5)
    end
end

local function swordStep(inv, name)
    local sword = inv[name]
    if not sword or (sword.Mastery or 0) >= C.SwordMastery then return false end
    weapon = name
    if not findTool(name) then comm("LoadItem", name) end
    if level() >= 1500 and travel(3) then farmLevel() end
    return true
end

local function cfOf(o)
    if o:IsA("Model") then return o:GetPivot() end
    return o.CFrame
end

local function hasItem(name)
    return findTool(name) ~= nil
end

local function hold(name)
    weapon = name
    if not findTool(name) then comm("LoadItem", name) end
    equip()
end

local function boss(names, hopIfMissing)
    local mob = findEnemy(names, true)
    if mob then
        goTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, C.Height, 0))
        kill(mob, false)
        return true
    end
    if hopIfMissing then hop() end
    return false
end

local function clickOn(part)
    local cd = part and part:FindFirstChildWhichIsA("ClickDetector", true)
    if cd then
        fireclickdetector(cd)
        task.wait(0.4)
    end
end

local function openSea2()
    local door = path("Map", "Ice", "Door")
    if door and door.CanCollide then
        comm("DressrosaQuestProgress", "Detective")
        task.wait(1)
        local key = findTool("Key")
        local _, hum = char()
        if key and hum then hum:EquipTool(key) end
        goTo(CFrame.new(1347.7, 37.4, -1325.6))
        task.wait(1)
        return
    end
    if not boss({"Ice Admiral"}) then
        goTo(CFrame.new(1347.7, 37.4, -1325.6))
        task.wait(2)
    end
    comm("TravelDressrosa")
    task.wait(5)
end

local function heldFruits()
    local list = {}
    for _, box in ipairs({LP.Backpack, LP.Character}) do
        for _, t in ipairs(box:GetChildren()) do
            if t:IsA("Tool") and t:GetAttribute("OriginalName") then table.insert(list, t) end
        end
    end
    return list
end

local function talkTrevor()
    for i = 1, 3 do
        comm("TalkTrevor", tostring(i))
        task.wait(0.5)
    end
end

local function groundFruit()
    for _, o in ipairs(workspace:GetChildren()) do
        if (o:IsA("Tool") or o:IsA("Model")) and o.Name:find("Fruit") then
            local handle = o:FindFirstChild("Handle")
            if handle then return o, handle end
        end
    end
end

local function flamingoAccess()
    local unlock = comm("GetUnlockables")
    if unlock and unlock.FlamingoAccess then return true end
    local price = {}
    for _, f in ipairs(comm("GetFruits") or {}) do price[f.Name] = f.Price end
    if not next(price) then return false end
    for _, t in ipairs(heldFruits()) do
        local original = t:GetAttribute("OriginalName")
        if (price[original] or 0) >= 1000000 then
            talkTrevor()
            return false
        end
        comm("StoreFruit", original, t)
    end
    for _, f in ipairs(comm("getInventoryFruits") or {}) do
        if (price[f.Name] or 0) >= 1000000 then
            comm("LoadFruit", f.Name)
            task.wait(1)
            talkTrevor()
            return false
        end
    end
    local fruit, handle = groundFruit()
    if fruit then
        note("Đang nhặt " .. fruit.Name)
        goTo(handle.CFrame)
        local _, _, root = char()
        if root and firetouchinterest then
            firetouchinterest(root, handle, 0)
            firetouchinterest(root, handle, 1)
        end
        task.wait(1.5)
    else
        hop()
    end
    return false
end

local function openSea3()
    local b = comm("BartiloQuestProgress", "Bartilo")
    if b == 0 then
        if not questVisible() or activeQuest ~= "Bartilo" then
            comm("AbandonQuest")
            goTo(CFrame.new(-461.5, 72.3, 300.3))
            comm("StartQuest", "BartiloQuest", 1)
            task.wait(1)
            activeQuest = "Bartilo"
        end
        return hunt({"Swan Pirate"})
    elseif b == 1 then
        return boss({"Jeremy"}, true)
    elseif b == 2 then
        goTo(CFrame.new(-1836, 11, 1714))
        local plates = path("Map", "Dressrosa", "BartiloPlates")
        local _, _, root = char()
        if plates and root then
            for i = 1, 8 do
                local p = plates:FindFirstChild("Plate" .. i)
                if p then
                    root.CFrame = p.CFrame
                    task.wait(0.7)
                end
            end
        end
        return
    end
    if not flamingoAccess() then return end
    local z = comm("ZQuestProgress", "Check")
    if z == 1 then
        comm("TravelZou")
        task.wait(10)
    elseif z == 0 then
        comm("ZQuestProgress", "Begin")
        task.wait(3)
        boss({"rip_indra"})
        comm("TravelZou")
        task.wait(10)
    else
        boss({"Don Swan"}, true)
    end
end

local function raid()
    if level() < 1100 or not travel(2) then return farmLevel() end
    local function island()
        local locations = path("_WorldOrigin", "Locations")
        local _, _, root = char()
        if not locations or not root then return end
        for i = 5, 1, -1 do
            local p = locations:FindFirstChild("Island " .. i)
            if p and (p.Position - root.Position).Magnitude < 4500 then return p end
        end
    end
    if not island() then
        if not findTool("Special Microchip") then
            comm("RaidsNpc", "Select", "Flame")
            task.wait(1)
        end
        local button = path("Map", "CircleIsland", "RaidSummon2", "Button", "Main")
        if findTool("Special Microchip") and button then
            goTo(button.CFrame)
            clickOn(button)
            task.wait(20)
        else
            farmLevel()
        end
        return
    end
    local limit = os.clock() + 400
    while island() and os.clock() < limit do
        local here = island()
        local target
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if alive(m) and (m.HumanoidRootPart.Position - here.Position).Magnitude < 1500 then target = m end
        end
        if target then
            kill(target, false)
        else
            goTo(here.CFrame * CFrame.new(0, 60, 0))
            task.wait(1)
        end
    end
end

local cakeMobs = {"Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker"}
local function fragments()
    if sea() < 3 then return raid() end
    if findEnemy({"Cake Prince", "Dough King"}, true) then
        local mirror = path("Map", "CakeLoaf", "BigMirror", "Main")
        if mirror and not findEnemy({"Cake Prince", "Dough King"}, false) then
            goTo(mirror.CFrame)
            task.wait(2)
        end
        return boss({"Cake Prince", "Dough King"})
    end
    local left = tonumber(tostring(comm("CakePrinceSpawner")):match("%d+"))
    if left and left <= 150 then return hunt(cakeMobs) end
    hop()
end

local function needFragments(n)
    if LP.Data.Fragments.Value < n then
        fragments()
        return true
    end
    return false
end

local function keyFrom(key, bossName)
    if hasItem(key) then return true end
    if travel(2) then boss({bossName}, true) end
    return false
end

local function unlockStyle()
    local current = meleeTool()
    if current and not save.done[current.Name] and current.Name ~= "Combat" then return false end
    for _, s in ipairs(styles) do
        local name = s[1]
        if not save.done[name] then
            if level() < 1100 then return false end
            if LP.Data.Beli.Value < 3000000 then return false end
            if name ~= "Superhuman" and needFragments(5000) then return true end
            if name == "Death Step" then
                if keyFrom("Library Key", "Awakened Ice Admiral") and travel(2) then
                    local _, hum = char()
                    local key = findTool("Library Key")
                    if hum and key then hum:EquipTool(key) end
                    goTo(CFrame.new(6371.2, 296.6, -6841.1))
                    task.wait(2)
                    comm("BuyDeathStep")
                end
                return true
            elseif name == "Sharkman Karate" then
                if keyFrom("Water Key", "Tide Keeper") then
                    comm("BuySharkmanKarate", true)
                    comm("BuySharkmanKarate")
                end
                return true
            elseif name == "Electric Claw" then
                if not travel(3) then return true end
                comm("BuyElectricClaw", "Start")
                goTo(CFrame.new(-12548, 337, -7481))
                task.wait(1)
                comm("BuyElectricClaw")
                return true
            elseif name == "Dragon Talon" then
                if not travel(3) then return true end
                if hasItem("Fire Essence") then
                    comm("BuyDragonTalon", true)
                    comm("BuyDragonTalon")
                else
                    local bones = inventory().Bones
                    if bones and bones.Count >= 50 then
                        comm("Bones", "Buy", 1, 1)
                        task.wait(1)
                    else
                        hunt(guitarMats[1][4])
                    end
                end
                return true
            end
            return false
        end
    end
    return false
end

local function cdkState()
    local p = comm("CDKQuest", "Progress") or {}
    return tonumber(p.Good) or 0, tonumber(p.Evil) or 0
end

local function dimension(name)
    local dim = path("Map", name)
    local _, _, root = char()
    if not dim or not root then return false end
    if (dim:GetPivot().Position - root.Position).Magnitude > 3000 then return false end
    for i = 1, 3 do
        local torch = dim:FindFirstChild("Torch" .. i)
        if torch then
            goTo(cfOf(torch))
            for _, d in ipairs(dim:GetDescendants()) do
                if d:IsA("ProximityPrompt") then fireproximityprompt(d) end
            end
            task.wait(2)
            for _, m in ipairs(workspace.Enemies:GetChildren()) do
                if alive(m) and (m.HumanoidRootPart.Position - torch:GetPivot().Position).Magnitude < 600 then
                    kill(m, false)
                end
            end
        end
    end
    local exit = dim:FindFirstChild("Exit")
    if exit then
        goTo(cfOf(exit))
        task.wait(2)
    end
    return true
end

local function yamaTrial(stage)
    if stage == -3 then
        local mob = findEnemy({"Forest Pirate"}, false)
        if mob then
            goTo(mob.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
        else
            local cf = spawnOf({"Forest Pirate"})
            if cf then goTo(cf * CFrame.new(0, -C.Height, 0)) end
        end
        task.wait(1)
    elseif stage == -4 then
        local haze = LP:FindFirstChild("QuestHaze")
        if haze then
            for _, v in ipairs(haze:GetChildren()) do
                if v.Value > 0 then return hunt({v.Name}) end
            end
        end
        task.wait(2)
    elseif stage == -5 then
        if dimension("HellDimension") then return end
        local reaper = findEnemy({"Soul Reaper"}, true)
        if reaper then
            goTo(reaper.HumanoidRootPart.CFrame)
            task.wait(3)
        elseif hasItem("Hallow Essence") then
            local _, hum = char()
            hum:EquipTool(findTool("Hallow Essence"))
            goTo(CFrame.new(-8932.3, 146.8, 6062.6))
            task.wait(2)
        else
            local bones = inventory().Bones
            if bones and bones.Count >= 50 then
                comm("Bones", "Buy", 1, 1)
                task.wait(1)
            else
                hunt(guitarMats[1][4])
            end
        end
    end
end

local function tushitaTrial(stage)
    if stage == -3 then
        for _, folder in ipairs({workspace:FindFirstChild("NPCs"), RS:FindFirstChild("NPCs")}) do
            for _, npc in ipairs(folder:GetChildren()) do
                if npc.Name == "Luxury Boat Dealer" then
                    goTo(cfOf(npc))
                    local live = path("NPCs", "Luxury Boat Dealer") or npc
                    comm("CDKQuest", "BoatQuest", live, "Check")
                    task.wait(0.5)
                    comm("CDKQuest", "BoatQuest", live)
                    task.wait(1)
                end
            end
        end
    elseif stage == -4 then
        local castle = CFrame.new(-5539.3, 343.8, -2972.4)
        goTo(castle)
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if alive(m) and (m.HumanoidRootPart.Position - castle.Position).Magnitude < 2000 then
                return kill(m, true)
            end
        end
        task.wait(5)
    elseif stage == -5 then
        if dimension("HeavenlyDimension") then return end
        local queen = findEnemy({"Cake Queen"}, true)
        if queen then boss({"Cake Queen"}) task.wait(5) else hop() end
    end
end

local function doCDK()
    comm("CDKQuest", "OpenDoor")
    comm("CDKQuest", "OpenDoor", true)
    local good, evil = cdkState()
    if evil ~= 3 then
        hold("Yama")
        if evil < 0 then return yamaTrial(evil) end
        comm("CDKQuest", "StartTrial", "Evil")
        task.wait(2)
    elseif good ~= 3 then
        hold("Tushita")
        if good < 0 then return tushitaTrial(good) end
        comm("CDKQuest", "StartTrial", "Good")
        task.wait(2)
    else
        hold("Yama")
        comm("CDKQuest", "StartTrial", "Boss")
        if not boss({"Cursed Skeleton Boss"}) then
            goTo(CFrame.new(-12341.7, 603.3, -6550.6))
            task.wait(3)
        end
    end
end

local function doGuitar()
    if not travel(3) then return end
    local state = comm("GuitarPuzzleProgress", "Check")
    local castle = path("Map", "Haunted Castle")
    if not state then
        local Lighting = game:GetService("Lighting")
        local sky = Lighting:FindFirstChildOfClass("Sky")
        local full = sky and sky.MoonTextureId:find("9709149431")
        local night = Lighting.ClockTime >= 18 or Lighting.ClockTime < 5
        if not full then return hop() end
        if not night then return farmLevel() end
        goTo(CFrame.new(-8655, 141, 6160))
        comm("gravestoneEvent", 2)
        comm("gravestoneEvent", 2, true)
        task.wait(3)
    elseif not state.Swamp then
        local spot = CFrame.new(-10152, 139, 5933)
        goTo(spot * CFrame.new(0, C.Height, 0))
        local mobs = {}
        for _, m in ipairs(workspace.Enemies:GetChildren()) do
            if m.Name == "Living Zombie" and alive(m) then table.insert(mobs, m) end
        end
        if #mobs >= 6 then
            for _, m in ipairs(mobs) do m.HumanoidRootPart.CFrame = spot end
            kill(mobs[1], true)
        else
            task.wait(3)
        end
    elseif not state.Gravestones and castle then
        local sides = {"Right", "Right", "Left", "Right", "Left", "Left", "Left"}
        for i, side in ipairs(sides) do
            local placard = castle:FindFirstChild("Placard" .. i)
            local part = placard and placard:FindFirstChild(side)
            if part then
                goTo(cfOf(part))
                clickOn(part)
            end
        end
    elseif not state.Ghost then
        goTo(CFrame.new(-9756, 6, 6193))
        comm("GuitarPuzzleProgress", "Ghost")
        task.wait(1)
        comm("GuitarPuzzleProgress", "Ghost", true)
    elseif not state.Trophies and castle then
        local tablet = castle:FindFirstChild("Tablet")
        local trophies = castle:FindFirstChild("Trophies")
        trophies = trophies and trophies:FindFirstChild("Quest")
        if not tablet or not trophies then return end
        goTo(cfOf(tablet))
        local match = {[1] = 1, [3] = 2, [4] = 3, [7] = 4, [10] = 5}
        for i = 1, 10 do
            local segment = tablet:FindFirstChild("Segment" .. i)
            if segment and segment:FindFirstChild("Line") then
                local want = 0
                local trophy = match[i] and trophies:FindFirstChild("Trophy" .. match[i])
                if trophy then want = trophy.Handle.Rotation.Z end
                for _ = 1, 12 do
                    if math.abs(math.abs(segment.Line.Rotation.Z) - math.abs(want)) < 2 then break end
                    clickOn(segment)
                end
            end
        end
    elseif not state.Pipes and castle then
        local lab = castle:FindFirstChild("Lab Puzzle")
        local model = lab and lab:FindFirstChild("ColorFloor")
        model = model and model:FindFirstChild("Model")
        if not model then return end
        for index, times in pairs({[3] = 1, [4] = 3, [6] = 2, [8] = 1, [10] = 3}) do
            local part = model:FindFirstChild("Part" .. index)
            if part then
                goTo(part.CFrame)
                for _ = 1, times do clickOn(part) end
            end
        end
    else
        comm("soulGuitarBuy", true)
        comm("soulGuitarBuy")
        task.wait(5)
    end
end

local statPlan = {
    {{"Melee"}, 2000},
    {{"Defense"}, 1000},
    {{"Sword", "Gun"}, 2000},
    {{"Defense"}, 2000},
    {{"Demon Fruit"}, 2000}
}

local hakiCheck = -100
local function buyHaki()
    if not C.Haki or os.clock() - hakiCheck < 60 then return end
    hakiCheck = os.clock()
    local c = char()
    if not c then return end
    local tags = game:GetService("CollectionService")
    local function buy(name, price)
        if not tags:HasTag(c, name) and LP.Data.Beli.Value >= price then comm("BuyHaki", name) end
    end
    buy("Buso", 25000)
    if sea() >= 2 then
        buy("Geppo", 10000)
        buy("Soru", 100000)
        if not save.ken and level() >= 300 and LP.Data.Beli.Value >= 750000 then
            local before = LP.Data.Beli.Value
            comm("KenTalk", "Buy")
            task.wait(1)
            if before - LP.Data.Beli.Value >= 700000 then
                save.ken = true
                store()
            end
        end
    end
end

local function addStats()
    local points = LP.Data:FindFirstChild("Points")
    local stats = LP.Data:FindFirstChild("Stats")
    if not points or not stats or points.Value < 1 then return end
    for _, stage in ipairs(statPlan) do
        local need = {}
        for _, name in ipairs(stage[1]) do
            local stat = stats:FindFirstChild(name)
            if stat and stat.Level.Value < stage[2] then
                table.insert(need, {name, stage[2] - stat.Level.Value})
            end
        end
        if #need > 0 then
            local free = points.Value
            for i, entry in ipairs(need) do
                local amount = math.min(entry[2], math.ceil(free / (#need - i + 1)))
                if amount > 0 then
                    comm("AddPoint", entry[1], amount)
                    free = free - amount
                end
            end
            return
        end
    end
end

local inv, invTime = {}, 0

local function step()
    if not char() then return task.wait(2) end
    addStats()
    buyHaki()
    weapon = nil
    manageMelee()
    if os.clock() - invTime > 20 then
        inv, invTime = inventory(), os.clock()
    end
    local lv, s = level(), sea()

    if lv >= 700 and s == 1 then return openSea2() end
    if s == 3 and not save.sea3 then
        save.sea3 = true
        store()
    end
    if lv >= 1500 and s == 2 and not save.sea3 then
        if travel(3) or sea() == 3 then return end
        return openSea3()
    end
    if unlockStyle() then return end
    if save.sea3 and sea() == 2 and lv < C.MaxLevel then
        travel(3)
        return
    end

    if sea() == 3 and not inv.Yama and doElite() then return end
    if lv < C.MaxLevel then return farmLevel() end
    if tryGodhuman(inv) then return end
    if save.needFrag and not save.godhuman and needFragments(5000) then return end

    if not inv.Yama then
        if not travel(3) then return end
        if eliteCount < 30 then return hop() end
        invTime = 0
        return getYama()
    end
    if swordStep(inv, "Yama") then return end
    if not inv.Tushita then
        if not travel(3) then return end
        invTime = 0
        return getTushita()
    end
    if swordStep(inv, "Tushita") then return end

    if not inv["Cursed Dual Katana"] then
        if not travel(3) then return end
        invTime = 0
        return doCDK()
    end

    if not inv["Skull Guitar"] then
        if not materials(inv, guitarMats) then return end
        if not inv["Dark Fragment"] then
            if travel(2) then
                if not boss({"Darkbeard"}) then
                    if hasItem("Fist of Darkness") then
                        local _, hum = char()
                        hum:EquipTool(findTool("Fist of Darkness"))
                        goTo(CFrame.new(3677, 62.8, -3144.8))
                        task.wait(3)
                    else
                        hop()
                    end
                end
                invTime = 0
            end
            return
        end
        invTime = 0
        return doGuitar()
    end

    farmLevel()
end

local function startIsland()
    local Tween = game:GetService("TweenService")
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local old = parent:FindFirstChild("KaitunIsland")
    if old then old:Destroy() end

    local white = Color3.fromRGB(255, 255, 255)
    local gray = Color3.fromRGB(154, 163, 173)
    local green = Color3.fromRGB(74, 222, 128)
    local red = Color3.fromRGB(255, 107, 107)
    local track = Color3.fromRGB(38, 42, 49)
    local card = Color3.fromRGB(23, 25, 29)

    local function new(class, props, holder)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = holder
        return o
    end
    local function round(o, r)
        new("UICorner", {CornerRadius = UDim.new(0, r)}, o)
        return o
    end
    local function box(holder, x, y, w, h, color, r)
        local f = new("Frame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color, BorderSizePixel = 0}, holder)
        if r then round(f, r) end
        return f
    end
    local function text(holder, x, y, w, h, size, color, align, bold)
        return new("TextLabel", {
            Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1,
            TextSize = size, TextColor3 = color, TextXAlignment = Enum.TextXAlignment[align or "Left"],
            Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham, Text = ""
        }, holder)
    end
    local function tween(o, time, goal, style)
        Tween:Create(o, TweenInfo.new(time, style or Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal):Play()
    end

    local gui = new("ScreenGui", {Name = "KaitunIsland", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 999}, parent)
    local island = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(300, 56), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ClipsDescendants = true}, gui)
    round(island, 28)
    local scale = new("UIScale", {}, island)
    local camera = workspace.CurrentCamera
    local base = math.clamp(camera.ViewportSize.Y / 720, 0.6, 1)
    scale.Scale = base

    local bar = new("TextButton", {Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, island)
    local holder = new("Frame", {Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1}, bar)
    local function circle(parentFrame, x, color)
        local f = new("Frame", {Position = UDim2.fromOffset(x, 5), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1}, parentFrame)
        round(f, 15)
        local stroke = new("UIStroke", {Thickness = 4, Color = color}, f)
        return stroke
    end
    circle(holder, 5, track)
    local function half(x, inner)
        local clip = new("Frame", {Position = UDim2.fromOffset(x, 0), Size = UDim2.fromOffset(20, 40), BackgroundTransparency = 1, ClipsDescendants = true}, holder)
        local stroke = circle(clip, inner, white)
        return new("UIGradient", {
            Color = ColorSequence.new(Color3.fromRGB(34, 197, 94), Color3.fromRGB(134, 239, 172)),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0),
                NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1)
            })
        }, stroke)
    end
    local rightHalf = half(20, -15)
    local leftHalf = half(0, 5)
    local function dot()
        local d = box(holder, 0, 0, 4, 4, green, 2)
        d.AnchorPoint = Vector2.new(0.5, 0.5)
        return d
    end
    local startDot, endDot = dot(), dot()
    startDot.Position = UDim2.fromOffset(20, 3)
    local percentText = text(holder, 0, 0, 40, 40, 10, white, "Center", true)
    local progress = new("NumberValue", {}, holder)
    local function paint(v)
        local angle = math.clamp(v, 0, 1) * 360
        rightHalf.Rotation = math.clamp(angle, 0, 180)
        leftHalf.Rotation = math.clamp(angle, 180, 360)
        local rad = math.rad(angle - 90)
        endDot.Position = UDim2.fromOffset(20 + math.cos(rad) * 17, 20 + math.sin(rad) * 17)
        startDot.Visible = angle > 1
        endDot.Visible = angle > 1
        percentText.Text = math.floor(angle / 3.6 + 0.5) .. "%"
    end
    progress.Changed:Connect(paint)
    paint(0)
    local title = text(bar, 62, 0, 150, 56, 14, white, "Left", true)
    local value = text(bar, 0, 0, 84, 56, 17, white, "Right", true)
    value.AnchorPoint = Vector2.new(1, 0)
    value.Position = UDim2.new(1, -18, 0, 0)
    title.Size = UDim2.new(1, -170, 0, 56)
    title.TextTruncate = Enum.TextTruncate.AtEnd

    local drop = new("CanvasGroup", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 56), Size = UDim2.fromOffset(408, 320), BackgroundTransparency = 1, GroupTransparency = 1, Visible = false}, island)

    local levelPage = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, drop)
    local bigLevel = text(levelPage, 18, 4, 240, 38, 30, white, "Left", true)
    local gained = text(levelPage, 240, 12, 150, 20, 13, green, "Right")
    local levelTrack = box(levelPage, 18, 46, 372, 8, track, 4)
    local levelFill = box(levelTrack, 0, 0, 0, 8, white, 4)
    local goal = text(levelPage, 18, 58, 372, 16, 12, gray, "Right")
    local stats = {}
    for i, name in ipairs({"Elite", "Beli", "Fragments"}) do
        local c = box(levelPage, 18 + (i - 1) * 127, 82, 118, 48, card, 14)
        stats[i] = text(c, 0, 6, 118, 20, 16, white, "Center", true)
        text(c, 0, 26, 118, 16, 12, gray, "Center").Text = name
    end

    local function rows(holder, top, count)
        local list = {}
        for i = 1, count do
            local y = top + (i - 1) * 28
            local r = {
                name = text(holder, 18, y, 150, 18, 13, white),
                track = box(holder, 172, y + 6, 134, 6, track, 3),
                value = text(holder, 312, y, 78, 18, 13, white, "Right", true)
            }
            r.fill = box(r.track, 0, 0, 0, 6, white, 3)
            list[i] = r
        end
        return list
    end

    local godTitle = text(levelPage, 18, 140, 200, 22, 16, white, "Left", true)
    godTitle.Text = "Godhuman"
    local godNote = text(levelPage, 220, 142, 170, 18, 12, gray, "Right")
    local godRows = rows(levelPage, 170, 4)

    local listPage = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false}, drop)
    local listTitle = text(listPage, 18, 4, 230, 24, 16, white, "Left", true)
    local listNote = text(listPage, 200, 7, 190, 18, 12, gray, "Right")
    local listRows = rows(listPage, 38, 7)

    local colors = {ok = green, no = red, run = white, wait = gray}
    local function fill(list, data)
        for i, r in ipairs(list) do
            local d = data[i]
            r.name.Visible, r.track.Visible, r.value.Visible = d ~= nil, d ~= nil, d ~= nil
            if d then
                r.name.Text = d[1]
                r.value.Text = d[2]
                r.value.TextColor3 = colors[d[4]]
                r.fill.BackgroundColor3 = colors[d[4]]
                tween(r.fill, 0.5, {Size = UDim2.fromOffset(134 * math.clamp(d[3], 0, 1), 6)})
            end
        end
    end

    local function count(name, need, inv)
        local have = inv[name] and inv[name].Count or 0
        local shown = math.min(have, need)
        return {name, shown .. "/" .. need, shown / need, have >= need and "ok" or "run"}
    end
    local function mastery(label, item)
        local m = item and item.Mastery or 0
        local done = m >= C.SwordMastery
        return {label, math.min(m, C.SwordMastery) .. "/" .. C.SwordMastery, m / C.SwordMastery, done and "ok" or (item and "run" or "wait")}
    end
    local function flag(label, done, running)
        if done then return {label, "✓", 1, "ok"} end
        if running then return {label, "Đang làm", 0.5, "run"} end
        return {label, "Chờ", 0, "wait"}
    end
    local function short(n)
        if n >= 1000000 then return string.format("%.1fM", n / 1000000) end
        if n >= 1000 then return string.format("%.1fK", n / 1000) end
        return tostring(n)
    end

    local open = false
    local height = 320
    local turn = 0
    local applied = ""
    island.BackgroundColor3 = white
    new("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(24, 27, 33), Color3.fromRGB(4, 5, 7))}, island)
    local corner = island:FindFirstChildOfClass("UICorner")
    local target, size, speed = Vector2.new(300, 56), Vector2.new(300, 56), Vector2.new(0, 0)
    local motion
    motion = Run.RenderStepped:Connect(function(delta)
        if not gui.Parent then
            motion:Disconnect()
            return
        end
        local dt = math.min(delta, 1 / 30)
        speed = speed + ((target - size) * 260 - speed * 25) * dt
        size = size + speed * dt
        island.Size = UDim2.fromOffset(size.X, size.Y)
        corner.CornerRadius = UDim.new(0, math.min(30, size.Y / 2))
    end)
    local function resize()
        target = Vector2.new(open and 408 or 300, open and 56 + height or 56)
    end

    local origins = {}
    local function stagger()
        for _, list in ipairs({godRows, listRows}) do
            for i, r in ipairs(list) do
                for _, o in ipairs({r.name, r.track, r.value}) do
                    origins[o] = origins[o] or o.Position
                    o.Position = origins[o] + UDim2.fromOffset(0, 16)
                    task.delay(0.05 + i * 0.035, function()
                        tween(o, 0.4, {Position = origins[o]}, Enum.EasingStyle.Quint)
                    end)
                end
            end
        end
    end

    local function animateText(label)
        local home = label.Position
        label:GetPropertyChangedSignal("Text"):Connect(function()
            label.Position = home + UDim2.fromOffset(0, 7)
            label.TextTransparency = 1
            tween(label, 0.3, {Position = home, TextTransparency = 0})
        end)
    end
    title.TextSize = 17
    title.Position = UDim2.fromOffset(62, 0)
    title.Size = UDim2.new(1, -164, 0, 56)
    animateText(title)
    animateText(value)

    local UIS = game:GetService("UserInputService")
    local pinned, hovered = false, false
    local function setOpen(state)
        if state == open then return end
        open = state
        turn = turn + 1
        local mine = turn
        if open then
            drop.Visible = true
            resize()
            stagger()
            task.delay(0.08, function()
                if mine == turn then tween(drop, 0.25, {GroupTransparency = 0}) end
            end)
        else
            tween(drop, 0.1, {GroupTransparency = 1})
            task.delay(0.1, function()
                if mine == turn then
                    drop.Visible = false
                    resize()
                end
            end)
        end
    end
    local hoverTurn = 0
    island.MouseEnter:Connect(function()
        if not UIS.MouseEnabled then return end
        hoverTurn = hoverTurn + 1
        hovered = true
        setOpen(true)
    end)
    island.MouseLeave:Connect(function()
        if not UIS.MouseEnabled then return end
        hoverTurn = hoverTurn + 1
        local mine = hoverTurn
        tween(scale, 0.2, {Scale = base})
        task.delay(0.25, function()
            if mine == hoverTurn then
                hovered = false
                setOpen(pinned)
            end
        end)
    end)
    bar.MouseButton1Down:Connect(function() tween(scale, 0.1, {Scale = base * 0.97}) end)
    bar.MouseButton1Up:Connect(function() tween(scale, 0.2, {Scale = base}) end)
    bar.Activated:Connect(function()
        pinned = not pinned
        setOpen(pinned)
    end)

    local startLevel = level()
    local shownPhase
    local inv, elite, good, evil, puzzle, lastFetch = {}, 0, 0, 0, nil, -100

    local function phaseNow()
        if level() < C.MaxLevel then return "Level" end
        if not save.godhuman then
            local all = true
            for _, s in ipairs(styles) do
                if not save.done[s[1]] then all = false end
            end
            if all then return "Level" end
        end
        if not inv.Yama or (inv.Yama.Mastery or 0) < C.SwordMastery then return "Yama" end
        if not inv.Tushita or (inv.Tushita.Mastery or 0) < C.SwordMastery then return "Tushita" end
        if not inv["Cursed Dual Katana"] then return "Cdk" end
        if not inv["Skull Guitar"] then return "Guitar" end
        return "Done"
    end

    local function refresh()
        if os.clock() - lastFetch > 8 then
            lastFetch = os.clock()
            inv = inventory()
            elite = tonumber(comm("EliteHunter", "Progress")) or elite
        end
        local phase = phaseNow()
        local percent, rowsData, head, note = 0, {}, "", ""
        local lv = level()

        if phase == "Level" then
            title.Text = "Đang Farm Level"
            value.Text = tostring(lv)
            percent = lv / C.MaxLevel
            bigLevel.Text = "Lv. " .. lv
            gained.Text = "+" .. (lv - startLevel) .. " lượt này"
            goal.Text = "Mục tiêu " .. C.MaxLevel
            tween(levelFill, 0.5, {Size = UDim2.fromOffset(372 * math.clamp(percent, 0, 1), 8)})
            stats[1].Text = math.min(elite, 30) .. "/30"
            stats[2].Text = short(LP.Data.Beli.Value)
            stats[3].Text = short(LP.Data.Fragments.Value)
            local data, ready = {}, 0
            for i, m in ipairs(godMats) do
                data[i] = save.godhuman and {m[1], "✓", 1, "ok"} or count(m[1], m[2], inv)
                if data[i][4] == "ok" then ready = ready + 1 end
            end
            godNote.Text = save.godhuman and "Đã mua" or (ready .. "/4 nguyên liệu")
            fill(godRows, data)
        elseif phase == "Yama" then
            local owned = inv.Yama ~= nil
            head = "Lấy Yama"
            note = owned and "Đang cày mastery" or "Đang săn Elite"
            rowsData = {
                {"Elite Hunter", math.min(elite, 30) .. "/30", elite / 30, (owned or elite >= 30) and "ok" or "run"},
                flag("Rút Yama", owned, elite >= 30),
                mastery("Mastery Yama", inv.Yama)
            }
            title.Text = note
            value.Text = owned and rowsData[3][2] or rowsData[1][2]
            percent = owned and rowsData[3][3] or elite / 30
        elseif phase == "Tushita" then
            local owned = inv.Tushita ~= nil
            local indra = findEnemy({"rip_indra True Form"}, true) ~= nil
            local longma = findEnemy({"Longma"}, true) ~= nil
            head = "Lấy Tushita"
            note = owned and "Đang cày mastery" or (indra and "Đã gặp rip_indra" or "Đang tìm rip_indra")
            rowsData = {
                flag("Gặp rip_indra", owned or indra or longma, true),
                flag("Holy Torch", owned or longma or hasItem("Holy Torch"), indra),
                {"Đốt đuốc", ((owned or longma) and 5 or status.torches) .. "/5", ((owned or longma) and 5 or status.torches) / 5, (owned or longma) and "ok" or "run"},
                flag("Đánh Longma", owned, longma),
                mastery("Mastery Tushita", inv.Tushita)
            }
            title.Text = owned and "Đang cày Tushita" or note
            value.Text = owned and rowsData[5][2] or (indra and (status.torches .. "/5") or "Hop")
            percent = owned and rowsData[5][3] or status.torches / 5
        elseif phase == "Cdk" then
            good, evil = cdkState()
            local function side(v)
                if v < 0 then return math.max(-v - 3, 0), math.max(-v - 2, 1) end
                return v, nil
            end
            local yDone, yNow = side(evil)
            local tDone, tNow = side(good)
            local names = {"Yama 1: chịu đòn", "Yama 2: Haze", "Yama 3: Hell", "Tushita 1: thuyền", "Tushita 2: raid", "Tushita 3: Heaven"}
            for i = 1, 6 do
                local n = i > 3 and i - 3 or i
                local done, current = i > 3 and tDone or yDone, i > 3 and tNow or yNow
                rowsData[i] = flag(names[i], n <= done, n == current)
            end
            local total = math.min(yDone, 3) + math.min(tDone, 3)
            rowsData[7] = flag("Skeleton Boss", false, total >= 6)
            head, note = "Cursed Dual Katana", "Thử thách " .. total .. "/6"
            title.Text, value.Text, percent = "Đang làm CDK", total .. "/6", total / 6
        elseif phase == "Guitar" then
            local bones, ecto = count("Bones", 500, inv), count("Ectoplasm", 250, inv)
            local dark = count("Dark Fragment", 1, inv)
            if dark[4] ~= "ok" then dark[4] = "no" end
            puzzle = sea() == 3 and comm("GuitarPuzzleProgress", "Check") or puzzle
            local steps = {{"Swamp", "Đầm lầy"}, {"Gravestones", "Bia mộ"}, {"Ghost", "Hồn ma"}, {"Trophies", "Cúp"}, {"Pipes", "Ống"}}
            local index, label = 1, "Đầm lầy"
            if puzzle then
                index, label = 5, "Ống"
                for i, s in ipairs(steps) do
                    if not puzzle[s[1]] then
                        index, label = i, s[2]
                        break
                    end
                end
            end
            rowsData = {bones, ecto, dark, {"Puzzle: " .. label .. " (" .. index .. "/5)", puzzle and "Đang Làm" or "Chờ", puzzle and index / 5 or 0, puzzle and "run" or "wait"}}
            head, note = "Skull Guitar", puzzle and "Đang Giải Puzzle" or "Đang Gom Nguyên Liệu"
            local current = bones[4] ~= "ok" and bones or (ecto[4] ~= "ok" and ecto or (dark[4] ~= "ok" and dark or nil))
            title.Text = current and ("Đang Farm " .. current[1]) or ("Puzzle: " .. label)
            value.Text = current and current[2] or (index .. "/5")
            percent = current and current[3] or index / 5
        else
            head, note = "Hoàn Tất", ""
            title.Text, value.Text, percent = "Đã xong Kaitun", "✓", 1
        end

        levelPage.Visible = phase == "Level"
        listPage.Visible = phase ~= "Level"
        if phase ~= "Level" then
            listTitle.Text = head
            listNote.Text = note
            fill(listRows, rowsData)
        end
        height = phase == "Level" and 290 or 46 + #rowsData * 28
        tween(progress, 0.6, {Value = math.clamp(percent, 0, 1)})

        if phase ~= shownPhase then
            shownPhase = phase
            if open then
                drop.GroupTransparency = 1
                tween(drop, 0.3, {GroupTransparency = 0})
            end
        end
        if open then resize() end
    end

    task.spawn(function()
        while gui.Parent do
            local ok, err = pcall(refresh)
            if not ok then warn("[Kaitun UI] " .. tostring(err)) end
            task.wait(1)
        end
    end)
end

local uiOk, uiErr = pcall(startIsland)
if not uiOk then warn("[Kaitun UI] " .. tostring(uiErr)) end

task.wait(8)

while task.wait(0.2) do
    local ok, err = pcall(step)
    if not ok then
        warn("[Kaitun] " .. tostring(err))
        task.wait(2)
    end
end
