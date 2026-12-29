local FarmingModule=(function()
	local Players = game:GetService("Players")
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local RunService = game:GetService("RunService")
	local VirtualUser = game:GetService("VirtualUser")

	local player = Players.LocalPlayer
	local FLY_SPEED = 172
	local running = false
	local runToken = 0

	local function R(sea, minLevel, maxLevel, questName, questNumber, mobName,
	    qx, qy, qz, mx, my, mz)
	    return {
	        Sea = sea,
	        Min = minLevel,
	        Max = maxLevel,
	        QuestName = questName,
	        QuestNumber = questNumber,
	        MobName = mobName,
	        QuestPos = Vector3.new(qx, qy, qz),
	        MobPos = Vector3.new(mx, my, mz),
	    }
	end

	local Routes = {
	    R(1, 1, 9, "BanditQuest1", 1, "Bandit", 1059.37, 15.45, 1550.42, 1045.96, 27.00, 1560.82),
	    R(1, 10, 14, "JungleQuest", 1, "Monkey", -1598.09, 35.55, 153.38, -1448.52, 67.85, 11.47),
	    R(1, 15, 29, "JungleQuest", 2, "Gorilla", -1598.09, 35.55, 153.38, -1129.88, 40.46, -525.42),
	    R(1, 30, 39, "BuggyQuest1", 1, "Pirate", -1141.07, 4.10, 3831.55, -1201.08, 40.63, 3857.60),
	    R(1, 40, 59, "BuggyQuest1", 2, "Brute", -1141.07, 4.10, 3831.55, -1146.50, 96.09, 4312.14),
	    R(1, 60, 74, "DesertQuest", 1, "Desert Bandit", 894.49, 5.14, 4392.43, 924.80, 6.45, 4481.59),
	    R(1, 75, 89, "DesertQuest", 2, "Desert Officer", 894.49, 5.14, 4392.43, 1547.15, 14.45, 4381.80),
	    R(1, 90, 99, "SnowQuest", 1, "Snow Bandit", 1389.74, 88.15, -1298.91, 1354.35, 87.27, -1393.95),
	    R(1, 100, 119, "SnowQuest", 2, "Snowman", 1389.74, 88.15, -1298.91, 1201.64, 144.58, -1550.07),
	    R(1, 120, 149, "MarineQuest2", 1, "Chief Petty Officer", -5039.59, 27.35, 4324.68, -4881.23, 22.65, 4273.75),
	    R(1, 150, 174, "SkyQuest", 1, "Sky Bandit", -4839.53, 716.37, -2619.44, -4953.21, 295.74, -2899.23),
	    R(1, 175, 189, "SkyQuest", 2, "Dark Master", -4839.53, 716.37, -2619.44, -5259.84, 391.40, -2229.04),
	    R(1, 190, 209, "PrisonerQuest", 1, "Prisoner", 5308.93, 1.66, 475.12, 5098.97, -0.32, 474.24),
	    R(1, 210, 249, "PrisonerQuest", 2, "Dangerous Prisoner", 5308.93, 1.66, 475.12, 5654.56, 15.63, 866.30),
	    R(1, 250, 274, "ColosseumQuest", 1, "Toga Warrior", -1580.05, 6.35, -2986.48, -1820.21, 51.68, -2740.67),
	    R(1, 275, 299, "ColosseumQuest", 2, "Gladiator", -1580.05, 6.35, -2986.48, -1292.84, 56.38, -3339.03),
	    R(1, 300, 324, "MagmaQuest", 1, "Military Soldier", -5313.37, 10.95, 8515.29, -5411.16, 11.08, 8454.29),
	    R(1, 325, 374, "MagmaQuest", 2, "Military Spy", -5313.37, 10.95, 8515.29, -5802.87, 86.26, 8828.86),
	    R(1, 375, 399, "FishmanQuest", 1, "Fishman Warrior", 61122.65, 18.50, 1569.40, 60878.30, 18.48, 1543.76),
	    R(1, 400, 449, "FishmanQuest", 2, "Fishman Commando", 61122.65, 18.50, 1569.40, 61922.63, 18.48, 1493.93),
	    R(1, 450, 474, "SkyExp1Quest", 1, "God's Guard", -4721.89, 843.87, -1949.97, -4710.04, 845.28, -1927.31),
	    R(1, 475, 524, "SkyExp1Quest", 2, "Shanda", -4721.89, 843.87, -1949.97, -5185.32, 913.12, -1583.77),
	    R(1, 525, 549, "SkyExp2Quest", 1, "Royal Squad", 7952.00, 5546.33, -2037.50, 7620.27, 5545.87, -1567.83),
	    R(1, 550, 624, "SkyExp2Quest", 2, "Royal Soldier", 7952.00, 5546.33, -2037.50, 7614.73, 5606.96, -1455.26),
	    R(1, 625, 649, "FountainQuest", 1, "Galley Pirate", 5259.82, 37.35, 4050.03, 5551.02, 78.90, 3930.41),
	    R(1, 650, 699, "FountainQuest", 2, "Galley Captain", 5259.82, 37.35, 4050.03, 5441.95, 42.50, 4950.09),

	    R(2, 700, 724, "Area1Quest", 1, "Raider", -429.54, 71.77, 1836.18, -728.33, 52.78, 2345.77),
	    R(2, 725, 774, "Area1Quest", 2, "Mercenary", -429.54, 71.77, 1836.18, -1004.32, 80.16, 1424.62),
	    R(2, 775, 799, "Area2Quest", 1, "Swan Pirate", 638.44, 71.77, 918.28, 1065.37, 137.64, 1324.38),
	    R(2, 800, 874, "Area2Quest", 2, "Factory Staff", 638.44, 71.77, 918.28, 296.79, 72.99, -57.15),
	    R(2, 875, 899, "MarineQuest3", 1, "Marine Lieutenant", -2440.80, 71.71, -3216.07, -2821.37, 75.90, -3070.09),
	    R(2, 900, 949, "MarineQuest3", 2, "Marine Captain", -2440.80, 71.71, -3216.07, -1861.24, 80.17, -3254.67),
	    R(2, 950, 974, "ZombieQuest", 1, "Zombie", -5497.06, 47.59, -795.24, -5657.78, 78.97, -928.69),
	    R(2, 975, 999, "ZombieQuest", 2, "Vampire", -5497.06, 47.59, -795.24, -6037.67, 32.18, -1340.66),
	    R(2, 1000, 1049, "SnowMountainQuest", 1, "Snow Trooper", 609.86, 400.12, -5372.26, 549.15, 427.39, -5563.70),
	    R(2, 1050, 1099, "SnowMountainQuest", 2, "Winter Warrior", 609.86, 400.12, -5372.26, 1142.75, 475.67, -5199.42),
	    R(2, 1100, 1124, "IceSideQuest", 1, "Lab Subordinate", -6064.07, 15.24, -4902.98, -5707.47, 56.66, -4517.42),
	    R(2, 1125, 1174, "IceSideQuest", 2, "Horned Warrior", -6064.07, 15.24, -4902.98, -6298.24, 84.00, -5575.93),
	    R(2, 1175, 1199, "FireSideQuest", 1, "Magma Ninja", -5428.03, 15.06, -5299.43, -5466.91, 75.15, -5856.29),
	    R(2, 1200, 1249, "FireSideQuest", 2, "Lava Pirate", -5428.03, 15.06, -5299.43, -5251.19, 51.28, -4774.41),
	    R(2, 1250, 1274, "ShipQuest1", 1, "Ship Deckhand", 1037.80, 125.09, 32911.60, 1212.01, 150.79, 33059.25),
	    R(2, 1275, 1299, "ShipQuest1", 2, "Ship Engineer", 1037.80, 125.09, 32911.60, 919.48, 43.54, 32779.97),
	    R(2, 1300, 1324, "ShipQuest2", 1, "Ship Steward", 968.81, 125.09, 33244.13, 919.44, 129.56, 33436.04),
	    R(2, 1325, 1349, "ShipQuest2", 2, "Ship Officer", 968.81, 125.09, 33244.13, 1036.02, 181.44, 33315.73),
	    R(2, 1350, 1374, "FrostQuest", 1, "Arctic Warrior", 5667.66, 26.80, -6486.09, 5966.25, 62.97, -6179.38),
	    R(2, 1375, 1424, "FrostQuest", 2, "Snow Lurker", 5667.66, 26.80, -6486.09, 5407.07, 69.19, -6880.88),
	    R(2, 1425, 1449, "ForgottenQuest", 1, "Sea Soldier", -3054.44, 235.54, -10142.82, -3185.51, 58.79, -9663.63),
	    R(2, 1450, 1499, "ForgottenQuest", 2, "Water Fighter", -3054.44, 235.54, -10142.82, -3262.93, 298.69, -10551.58),

	    R(3, 1500, 1524, "PiratePortQuest", 1, "Pirate Millionaire", -290.07, 42.90, 5581.59, 81.17, 43.76, 5724.70),
	    R(3, 1525, 1574, "PiratePortQuest", 2, "Pistol Billionaire", -290.07, 42.90, 5581.59, 81.17, 43.76, 5724.70),
	    R(3, 1575, 1599, "AmazonQuest", 1, "Dragon Crew Warrior", 5832.84, 51.68, -1101.52, 6302.00, 104.77, -1082.61),
	    R(3, 1600, 1624, "AmazonQuest", 2, "Dragon Crew Archer", 5832.84, 51.68, -1101.52, 6831.12, 483.07, 514.79),
	    R(3, 1625, 1649, "HydraQuest", 1, "Hydra Enforcer", 5229.54, 604.08, 345.17, 4840.00, 1005.00, 742.00),
	    R(3, 1650, 1699, "HydraQuest", 2, "Venomous Assailant", 5229.54, 604.08, 345.17, 4631.00, 1005.00, 1328.00),
	    R(3, 1700, 1724, "MarineTreeIsland", 1, "Marine Commodore", 2180.54, 27.82, -6741.55, 2490.08, 190.42, -7160.05),
	    R(3, 1725, 1774, "MarineTreeIsland", 2, "Marine Rear Admiral", 2180.54, 27.82, -6741.55, 3951.39, 227.11, -6912.05),
	    R(3, 1775, 1799, "DeepForestIsland3", 1, "Fishman Raider", -10581.66, 330.87, -8761.19, -10407.53, 331.76, -8368.60),
	    R(3, 1800, 1824, "DeepForestIsland3", 2, "Fishman Captain", -10581.66, 330.87, -8761.19, -10994.70, 352.38, -9002.11),
	    R(3, 1825, 1849, "DeepForestIsland", 1, "Forest Pirate", -13234.04, 331.49, -7625.40, -13225.02, 428.19, -7753.47),
	    R(3, 1850, 1899, "DeepForestIsland", 2, "Mythological Pirate", -13234.04, 331.49, -7625.40, -13869.17, 564.81, -7086.05),
	    R(3, 1900, 1924, "DeepForestIsland2", 1, "Jungle Pirate", -12680.38, 389.97, -9902.02, -12262.89, 430.27, -10393.49),
	    R(3, 1925, 1974, "DeepForestIsland2", 2, "Musketeer Pirate", -12680.38, 389.97, -9902.02, -13283.89, 524.39, -9975.61),
	    R(3, 1975, 1999, "HauntedQuest1", 1, "Reborn Skeleton", -9479.22, 141.22, 5566.09, -8761.32, 164.86, 6161.16),
	    R(3, 2000, 2024, "HauntedQuest1", 2, "Living Zombie", -9479.22, 141.22, 5566.09, -10144.13, 138.63, 6243.35),
	    R(3, 2025, 2049, "HauntedQuest2", 1, "Demonic Soul", -9515.75, 174.85, 6079.41, -9506.40, 176.09, 6172.26),
	    R(3, 2050, 2074, "HauntedQuest2", 2, "Possessed Mummy", -9515.75, 174.85, 6079.41, -9582.15, 6.18, 6188.42),
	    R(3, 2075, 2099, "NutsIslandQuest", 1, "Peanut Scout", -2104.17, 38.13, -10194.42, -2150.41, 120.12, -10353.00),
	    R(3, 2100, 2124, "NutsIslandQuest", 2, "Peanut President", -2104.17, 38.13, -10194.42, -2150.41, 120.12, -10353.00),
	    R(3, 2125, 2149, "IceCreamIslandQuest", 1, "Ice Cream Chef", -820.65, 65.82, -10965.80, -857.37, 117.31, -11037.85),
	    R(3, 2150, 2199, "IceCreamIslandQuest", 2, "Ice Cream Commander", -820.65, 65.82, -10965.80, -857.37, 117.31, -11037.85),
	    R(3, 2200, 2224, "CakeQuest1", 1, "Cookie Crafter", -2021.32, 37.80, -12028.73, -2322.06, 37.80, -12150.91),
	    R(3, 2225, 2249, "CakeQuest1", 2, "Cake Guard", -2021.32, 37.80, -12028.73, -1418.11, 37.80, -12255.73),
	    R(3, 2250, 2274, "CakeQuest2", 1, "Baking Staff", -1927.92, 37.80, -12842.54, -1837.28, 77.61, -12896.55),
	    R(3, 2275, 2299, "CakeQuest2", 2, "Head Baker", -1927.92, 37.80, -12842.54, -2203.30, 70.92, -12903.39),
	    R(3, 2300, 2324, "ChocQuest1", 1, "Cocoa Warrior", 233.23, 29.88, -12201.23, 137.83, 82.42, -12396.80),
	    R(3, 2325, 2349, "ChocQuest1", 2, "Chocolate Bar Battler", 233.23, 29.88, -12201.23, 721.72, 82.42, -12596.18),
	    R(3, 2350, 2374, "ChocQuest2", 1, "Sweet Thief", 150.51, 30.69, -12774.50, 128.25, 82.42, -12860.88),
	    R(3, 2375, 2399, "ChocQuest2", 2, "Candy Rebel", 150.51, 30.69, -12774.50, 128.25, 82.42, -12860.88),
	    R(3, 2400, 2424, "CandyQuest", 1, "Candy Pirate", -1150.04, 20.38, -14446.34, -1310.50, 26.02, -14562.40),
	    R(3, 2425, 2449, "CandyQuest", 2, "Snow Demon", -1150.04, 20.38, -14446.34, -887.18, 82.42, -14525.98),
	    R(3, 2450, 2474, "TikiQuest1", 1, "Isle Outlaw", -16547.75, 61.14, -173.41, -16448.92, 116.14, -277.71),
	    R(3, 2475, 2499, "TikiQuest1", 2, "Island Boy", -16547.75, 61.14, -173.41, -16901.26, 84.07, -192.89),
	    R(3, 2500, 2524, "TikiQuest2", 1, "Sun-kissed Warrior", -16540.78, 55.73, 1051.24, -16604.36, 130.40, 1086.55),
	    R(3, 2525, 2549, "TikiQuest2", 2, "Isle Champion", -16540.78, 55.73, 1051.24, -16492.31, 148.75, 1556.75),
	    R(3, 2550, 2574, "TikiQuest3", 1, "Serpent Hunter", -16665.40, 105.28, 1579.89, -16492.31, 148.75, 1556.75),
	    R(3, 2575, 2599, "TikiQuest3", 2, "Skull Slayer", -16665.40, 105.28, 1579.89, -16765.23, 180.88, 1526.66),
	    R(3, 2600, 2624, "SubmergedQuest1", 1, "Reef Bandit", 10882.26, -2086.32, 10034.23, 10736.62, -2087.84, 9338.49),
	    R(3, 2625, 2649, "SubmergedQuest1", 2, "Coral Pirate", 10882.26, -2086.32, 10034.23, 10965.10, -2158.88, 9177.26),
	    R(3, 2650, 2674, "SubmergedQuest2", 1, "Sea Chanter", 10880.69, -2086.20, 10032.62, 10671.27, -2057.59, 10047.26),
	    R(3, 2675, 2699, "SubmergedQuest2", 2, "Ocean Prophet", 10880.69, -2086.20, 10032.62, 11008.52, -2007.73, 10223.08),
	    R(3, 2700, 2724, "SubmergedQuest3", 1, "High Disciple", 9640.09, -1992.45, 9613.65, 9750.42, -1966.94, 9753.36),
	    R(3, 2725, 9999, "SubmergedQuest3", 2, "Grand Devotee", 9640.09, -1992.45, 9613.65, 9611.71, -1993.47, 9882.69),
	}

	local playerGui = player:WaitForChild("PlayerGui")
	local FarmingModule = {}
	local statusCallback = nil

	local function setStatus(message)
	    local text = tostring(message)
	    if statusCallback then
	        pcall(statusCallback, text)
	    end
	    print("[LPT Auto Farm] " .. text)
	end

	local function isCancelled(token)
	    return not running or token ~= runToken
	end

	local function getRoot()
	    local character = player.Character
	    return character and character:FindFirstChild("HumanoidRootPart")
	end

	local function getLevel()
	    local data = player:FindFirstChild("Data")
	    local level = data and data:FindFirstChild("Level")
	    if level and (level:IsA("IntValue") or level:IsA("NumberValue")) then
	        return math.floor(level.Value)
	    end
	    return nil
	end

	local function getSeaForCurrentPlace(level)
	    if game.PlaceId == 2753915549 then
	        return 1
	    elseif game.PlaceId == 4442272183 then
	        return 2
	    elseif game.PlaceId == 7449423635 then
	        return 3
	    end

	    if level < 700 then
	        return 1
	    elseif level < 1500 then
	        return 2
	    end
	    return 3
	end

	local function getRoute(level, sea)
	    local firstForSea = nil
	    local lastForSea = nil

	    for _, route in ipairs(Routes) do
	        if route.Sea == sea then
	            firstForSea = firstForSea or route
	            lastForSea = route
	            if level >= route.Min and level <= route.Max then
	                return route
	            end
	        end
	    end

	    if not firstForSea then
	        return nil
	    end

	    if level > lastForSea.Max then
	        return lastForSea
	    end

	    if level < firstForSea.Min then
	        return firstForSea
	    end

	    return nil
	end

	local function moveTo(destination, label, token, tolerance, interruptWhen)
	    if typeof(destination) ~= "Vector3" or isCancelled(token) then
	        return false
	    end

	    local character = player.Character
	    local root = character and character:FindFirstChild("HumanoidRootPart")
	    local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	    if not root or not humanoid or humanoid.Health <= 0 then
	        setStatus("Không thể bay: nhân vật chưa sẵn sàng.")
	        return false
	    end

	    tolerance = tolerance or 8
	    local initialDistance = (root.Position - destination).Magnitude
	    if initialDistance <= tolerance then
	        return true
	    end

	    local deadline = os.clock() + math.max(initialDistance / FLY_SPEED * 2.5, 20)
	    setStatus(string.format("Đang bay tới %s • %.0f studs", label, initialDistance))

	    while not isCancelled(token) and os.clock() < deadline do
	        if interruptWhen and interruptWhen() then
	            return false
	        end
	        if player.Character ~= character or not root.Parent or humanoid.Health <= 0 then
	            return false
	        end

	        local delta = destination - root.Position
	        local distance = delta.Magnitude
	        if distance <= tolerance then
	            return true
	        end

	        local dt = RunService.Heartbeat:Wait()
	        if isCancelled(token) then
	            return false
	        end
	        if interruptWhen and interruptWhen() then
	            return false
	        end
	        if not dt or dt <= 0 then
	            dt = 1 / 60
	        end

	        local step = math.min(distance, FLY_SPEED * dt)
	        root.CFrame = CFrame.new(root.Position + delta.Unit * step) * root.CFrame.Rotation
	        root.AssemblyLinearVelocity = Vector3.zero
	    end

	    if not isCancelled(token) then
	        setStatus("Hết thời gian bay tới " .. label .. ".")
	    end

	    return not isCancelled(token)
	        and player.Character == character
	        and root.Parent ~= nil
	        and (root.Position - destination).Magnitude <= tolerance
	end

	local function getCommF()
	    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	    local remote = remotes and (remotes:FindFirstChild("CommF_") or remotes:FindFirstChild("CommF"))
	    if remote and remote:IsA("RemoteFunction") then
	        return remote
	    end
	    return nil
	end

	local UNDERWATER_CITY = Vector3.new(61163.85, 11.68, 1819.78)
	local WHIRLPOOL_CENTER = Vector3.new(3935, 5, -1926)

	local function isInUnderwaterCity()
	    local root = getRoot()
	    return root ~= nil and (root.Position - UNDERWATER_CITY).Magnitude <= 3200
	end

	local function ensureUnderwaterCity(token)
	    if isInUnderwaterCity() then
	        return true
	    end

	    local startRoot = getRoot()
	    if not startRoot then
	        return false
	    end

	    setStatus("Cần vào Underwater City; đang bay tới Whirlpool.")
	    moveTo(WHIRLPOOL_CENTER, "Whirlpool", token, 8, isInUnderwaterCity)
	    if isCancelled(token) then
	        return false
	    end
	    if isInUnderwaterCity() then
	        setStatus("Đã vào Underwater City; tiếp tục tới Quest Giver.")
	        return true
	    end

	    local deadline = os.clock() + 5
	    repeat
	        if isCancelled(token) then
	            return false
	        end
	        if isInUnderwaterCity() then
	            setStatus("Đã vào Underwater City.")
	            return true
	        end
	        task.wait(0.1)
	    until os.clock() >= deadline

	    local commF = getCommF()
	    if commF then
	        local ok, err = pcall(function()
	            commF:InvokeServer("requestEntrance", UNDERWATER_CITY)
	        end)
	        if not ok then
	            warn("[LPT Auto Farm] requestEntrance: " .. tostring(err))
	        end
	    end

	    deadline = os.clock() + 6
	    repeat
	        if isCancelled(token) then
	            return false
	        end
	        if isInUnderwaterCity() then
	            setStatus("Đã vào Underwater City.")
	            return true
	        end
	        task.wait(0.1)
	    until os.clock() >= deadline

	    setStatus("Không vào được Underwater City. Dừng để tránh bay thẳng sai bản đồ.")
	    return false
	end

	local function findSubmarineWorker()
	    for _, obj in ipairs(workspace:GetDescendants()) do
	        if obj:IsA("Model") then
	            local name = string.lower(obj.Name):gsub("[%p_]+", " ")
	            if string.find(name, "submarine worker", 1, true) then
	                local root = obj:FindFirstChild("HumanoidRootPart", true) or obj.PrimaryPart
	                if root and root:IsA("BasePart") then
	                    return obj, root.Position
	                end
	            end
	        end
	    end
	    return nil, Vector3.new(-16269.70, 25.23, 1373.66)
	end

	local function ensureSubmergedIsland(token)
	    local root = getRoot()
	    if not root then
	        return false
	    end

	    local submergedCenter = Vector3.new(10800, -2050, 10000)
	    if root.Position.Y < -1000 and (root.Position - submergedCenter).Magnitude < 9000 then
	        return true
	    end

	    local worker, workerPosition = findSubmarineWorker()
	    if not moveTo(workerPosition + Vector3.new(0, 3, 0), "Submarine Worker tại Tiki Outpost", token) then
	        return false
	    end
	    if isCancelled(token) then
	        return false
	    end

	    local modules = ReplicatedStorage:FindFirstChild("Modules")
	    local net = modules and modules:FindFirstChild("Net")
	    local remote = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")

	    if not remote then
	        setStatus("Không tìm thấy remote Submarine Worker. Kiểm tra quyền vào Submerged Island.")
	        return false
	    end

	    setStatus("Đang yêu cầu Submarine Worker đưa vào Submerged Island...")
	    local ok, err = pcall(function()
	        if remote:IsA("RemoteFunction") then
	            remote:InvokeServer("TravelToSubmergedIsland")
	        elseif remote:IsA("RemoteEvent") then
	            remote:FireServer("TravelToSubmergedIsland")
	        else
	            error("Remote không phải RemoteFunction/RemoteEvent")
	        end
	    end)

	    if not ok then
	        setStatus("Không gọi được Submarine Worker: " .. tostring(err))
	        return false
	    end

	    local deadline = os.clock() + 9
	    repeat
	        if isCancelled(token) then
	            return false
	        end

	        root = getRoot()
	        if root and root.Position.Y < -1000 and (root.Position - submergedCenter).Magnitude < 9000 then
	            setStatus("Đã vào Submerged Island.")
	            return true
	        end
	        task.wait(0.15)
	    until os.clock() >= deadline

	    setStatus("Chưa được dịch chuyển vào Submerged Island. Có thể chưa mở khóa lối vào.")
	    return false
	end

	local function getQuestFrame()
	    local pg = player:FindFirstChildOfClass("PlayerGui")
	    local main = pg and pg:FindFirstChild("Main")
	    if not main then
	        return nil
	    end

	    local direct = main:FindFirstChild("Quest")
	    if direct and direct:IsA("GuiObject") then
	        local ok, visible = pcall(function() return direct.Visible end)
	        if ok and visible then
	            return direct
	        end
	    end

	    for _, object in ipairs(main:GetDescendants()) do
	        if object.Name == "Quest" and object:IsA("GuiObject") then
	            local ok, visible = pcall(function() return object.Visible end)
	            if ok and visible then
	                return object
	            end
	        end
	    end
	    return nil
	end

	local function getQuestTexts()
	    local questFrame = getQuestFrame()
	    if not questFrame then
	        return {}
	    end

	    local texts = {}
	    for _, object in ipairs(questFrame:GetDescendants()) do
	        if object:IsA("TextLabel") or object:IsA("TextButton") then
	            local value = tostring(object.Text or "")
	            value = string.gsub(value, "^%s+", "")
	            value = string.gsub(value, "%s+$", "")
	            if value ~= "" then
	                table.insert(texts, value)
	            end
	    end
	    end
	    return texts
	end

	local function getQuestTitle()
	    local questFrame = getQuestFrame()
	    if not questFrame then
	        return nil
	    end

	    local questTitle = questFrame:FindFirstChild("QuestTitle", true)
	    if questTitle then
	        local titleLabel = questTitle:FindFirstChild("Title", true)
	        if titleLabel and (titleLabel:IsA("TextLabel") or titleLabel:IsA("TextButton")) then
	            local value = tostring(titleLabel.Text or "")
	            if value ~= "" then return value end
	        end
	    end

	    local texts = getQuestTexts()
	    for _, value in ipairs(texts) do
	        if not string.find(value, "%d+/%d+") then
	            return value
	        end
	    end
	    return texts[1]
	end

	local function getQuestProgress(route)
	    local questFrame = getQuestFrame()
	    if not questFrame then
	        return nil, nil
	    end

	    local mobText = string.lower(route.MobName)
	    local foundMobLabel = false
	    local currentCount, totalCount = nil, nil

	    for _, object in ipairs(questFrame:GetDescendants()) do
	        if object:IsA("TextLabel") or object:IsA("TextButton") then
	            local text = tostring(object.Text or "")
	            local lowerText = string.lower(text)

	            if string.find(lowerText, mobText, 1, true) then
	                foundMobLabel = true
	            end

	            local current, total = string.match(text, "%((%d+)%s*/%s*(%d+)%)")
	            if not current then
	                current, total = string.match(text, "(%d+)%s*/%s*(%d+)")
	            end

	            if current and total then
	                currentCount = tonumber(current)
	                totalCount = tonumber(total)
	            end
	        end
	    end

	    if foundMobLabel and currentCount and totalCount then
	        return currentCount, totalCount
	    end

	    return nil, nil
	end

	local function isQuestComplete(route)
	    local current, total = getQuestProgress(route)
	    return current ~= nil and total ~= nil and total > 0 and current >= total
	end

	local function questMatches(route)
	    local texts = getQuestTexts()
	    if #texts == 0 or isQuestComplete(route) then
	        return false
	    end

	    local wanted = string.lower(route.MobName)
	    for _, value in ipairs(texts) do
	        local candidate = string.lower(value)
	        if string.find(candidate, wanted, 1, true) then
	            return true
	        end
	    end
	    return false
	end

	local function acceptQuest(route, token)
	    if questMatches(route) then
	        setStatus("Đang có nhiệm vụ đúng: " .. route.MobName .. ".")
	        return true
	    end

	    local commF = getCommF()
	    if not commF then
	        setStatus("Không tìm thấy Remotes.CommF_. Không thể nhận nhiệm vụ.")
	        return false
	    end

	    if getQuestFrame() then
	        pcall(function()
	            commF:InvokeServer("AbandonQuest")
	        end)
	        task.wait(0.35)
	    end

	    if isCancelled(token) then
	        return false
	    end

	    setStatus(string.format("Đang nhận nhiệm vụ %s (%d)...", route.MobName, route.QuestNumber))
	    local ok, result = pcall(function()
	        return commF:InvokeServer("StartQuest", route.QuestName, route.QuestNumber)
	    end)

	    if not ok then
	        setStatus("Lỗi khi nhận quest: " .. tostring(result))
	        return false
	    end

	    local deadline = os.clock() + 9
	    repeat
	        if isCancelled(token) then
	            return false
	        end
	        if questMatches(route) then
	            setStatus("Đã xác nhận nhiệm vụ: " .. route.MobName .. ".")
	            return true
	        end
	        task.wait(0.2)
	    until os.clock() >= deadline

	    local texts = getQuestTexts()
	    if #texts > 0 then
	        setStatus("Quest đang hiện nhưng chưa khớp mục tiêu. Nội dung: " .. table.concat(texts, " | "))
	    else
	        setStatus("Lệnh nhận quest đã gửi nhưng không thấy bảng nhiệm vụ. Hãy đứng gần Quest Giver và kiểm tra điều kiện nhận.")
	    end
	    return false
	end

	local function getMobRoot(model)
	    return model and (
	        model:FindFirstChild("HumanoidRootPart", true)
	        or model.PrimaryPart
	    )
	end

	local function isAliveMob(model)
	    if not model or not model.Parent or not model:IsA("Model") then
	        return false
	    end

	    local humanoid = model:FindFirstChildWhichIsA("Humanoid", true)
	    local root = getMobRoot(model)
	    return humanoid ~= nil and humanoid.Health > 0 and root ~= nil
	end

	local function findRouteMob(route)
	    local enemiesFolder = workspace:FindFirstChild("Enemies")
	    local scanRoot = enemiesFolder or workspace
	    local wanted = string.lower(route.MobName)
	    local bestMob = nil
	    local bestScore = math.huge

	    -- Enemies are normally direct children; avoid scanning the whole workspace.
	    local candidates = enemiesFolder and enemiesFolder:GetChildren() or scanRoot:GetChildren()
	    for _, object in ipairs(candidates) do
	        if object:IsA("Model") and isAliveMob(object) then
	            local name = string.lower(object.Name)
	            if string.find(name, wanted, 1, true) then
	                local mobRoot = getMobRoot(object)
	                if mobRoot then
	                    local fromSpawn = (mobRoot.Position - route.MobPos).Magnitude
	                    if fromSpawn <= 2200 then
	                        local playerRoot = getRoot()
	                        local fromPlayer = playerRoot
	                            and (mobRoot.Position - playerRoot.Position).Magnitude
	                            or fromSpawn
	                        local score = fromSpawn * 0.7 + fromPlayer * 0.3

	                        if score < bestScore then
	                            bestScore = score
	                            bestMob = object
	                        end
	                    end
	                end
	            end
	        end
	    end

	    return bestMob
	end

	local function equipAttackTool()
	    local character = player.Character
	    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	    if not character or not humanoid then
	        return nil
	    end

	    local equipped = character:FindFirstChildOfClass("Tool")
	    if equipped then
	        return equipped
	    end

	    local backpack = player:FindFirstChildOfClass("Backpack")
	    if not backpack then
	        return nil
	    end

	    for _, object in ipairs(backpack:GetChildren()) do
	        if object:IsA("Tool") then
	            local ok = pcall(function()
	                humanoid:EquipTool(object)
	            end)
	            if ok then
	                task.wait(0.1)
	                return character:FindFirstChildOfClass("Tool") or object
	            end
	        end
	    end

	    return nil
	end

	local function attackOnce()
	    local tool = equipAttackTool()
	    local activated = false

	    if tool and tool.Parent then
	        local ok = pcall(function()
	            tool:Activate()
	        end)
	        activated = ok
	    end

	    if not activated then
	        local camera = workspace.CurrentCamera
	        if not camera then
	            return false
	        end

	        local screenPosition = camera.ViewportSize / 2
	        local ok = pcall(function()
	            VirtualUser:CaptureController()
	            VirtualUser:ClickButton1(screenPosition, camera.CFrame)
	        end)

	        if not ok then
	            return false
	        end
	    end

	    return true
	end

	local function getAttackPosition(mobRoot)
	    return mobRoot.Position
	        - mobRoot.CFrame.LookVector * 4
	        + Vector3.new(0, 2, 0)
	end

	local function attackMob(route, mob, token)
	    if not isAliveMob(mob) then
	        return "target_lost"
	    end

	    local mobRoot = getMobRoot(mob)
	    if not mobRoot then
	        return "target_lost"
	    end

	    local initialPosition = getAttackPosition(mobRoot)
	    moveTo(initialPosition, "quái " .. route.MobName, token, 7, function()
	        return not isAliveMob(mob) or isQuestComplete(route)
	    end)

	    if isCancelled(token) then
	        return "stopped"
	    end

	    if isQuestComplete(route) then
	        return "complete"
	    end

	    local character = player.Character
	    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	    if not character or not humanoid or humanoid.Health <= 0 then
	        task.wait(0.5)
	        return "retry"
	    end

	    equipAttackTool()
	    setStatus("Đang đánh " .. route.MobName .. "...")

	    local lastClick = 0
	    while not isCancelled(token) do
	        if isQuestComplete(route) then
	            setStatus("Đã hoàn thành quest " .. route.MobName .. ".")
	            return "complete"
	        end

	        if not questMatches(route) then
	            return "quest_lost"
	        end

	        if not isAliveMob(mob) then
	            return "target_lost"
	        end

	        mobRoot = getMobRoot(mob)
	        character = player.Character
	        local playerRoot = character and character:FindFirstChild("HumanoidRootPart")
	        humanoid = character and character:FindFirstChildOfClass("Humanoid")

	        if not playerRoot or not humanoid or humanoid.Health <= 0 then
	            task.wait(0.5)
	        elseif mobRoot then
	            local targetPosition = getAttackPosition(mobRoot)
	            if (playerRoot.Position - targetPosition).Magnitude > 6 then
	                playerRoot.CFrame = CFrame.lookAt(targetPosition, mobRoot.Position)
	                playerRoot.AssemblyLinearVelocity = Vector3.zero
	            else
	                playerRoot.CFrame = CFrame.lookAt(playerRoot.Position, mobRoot.Position)
	            end

	            local attackDistance = (playerRoot.Position - mobRoot.Position).Magnitude
	            if attackDistance <= 9 then
	                if os.clock() - lastClick >= 0.28 then
	                    local attacked = attackOnce()
	                    lastClick = os.clock()
	                    if not attacked then
	                        setStatus("Không kích hoạt được vũ khí; hãy trang bị kiếm hoặc fighting style.")
	                    end
	                end
	            else
	                setStatus("Đang áp sát mục tiêu để đánh trong tầm hợp lệ...")
	            end

	            task.wait(0.08)
	        else
	            return "target_lost"
	        end
	    end

	    return "stopped"
	end

	local function farmQuest(route, token)
	    local noMobSince = nil

	    if not moveTo(route.MobPos, "bãi quái - " .. route.MobName, token, 10) then
	        if isCancelled(token) then
	            return "stopped"
	        end
	    end

	    while not isCancelled(token) do
	        local level = getLevel()
	        local currentSea = level and getSeaForCurrentPlace(level) or route.Sea
	        local currentRoute = level and getRoute(level, currentSea) or nil

	        if currentRoute and currentRoute.MobName ~= route.MobName then
	            setStatus("Level đã đổi tuyến; chuyển sang " .. currentRoute.MobName .. ".")
	            return "level_changed"
	        end

	        if isQuestComplete(route) then
	            setStatus("Đã hoàn thành quest " .. route.MobName .. "; chuẩn bị nhận quest tiếp theo.")
	            return "complete"
	        end

	        if not questMatches(route) then
	            return "quest_lost"
	        end

	        local mob = findRouteMob(route)
	        if mob then
	            noMobSince = nil
	            local result = attackMob(route, mob, token)
	            if result == "stopped" then
	                return result
	            elseif result == "complete" or result == "quest_lost" then
	                return result
	            end
	        else
	            noMobSince = noMobSince or os.clock()
	            if os.clock() - noMobSince >= 18 then
	                setStatus("Không thấy quái " .. route.MobName .. " trong vùng; kiểm tra lại quest và bãi quái.")
	                return "no_mob"
	            end
	            setStatus("Đang tìm quái " .. route.MobName .. "...")
	            task.wait(0.35)
	        end
	    end

	    return "stopped"
	end

	local function waitForLivingCharacter(token, timeout)
	    local deadline = os.clock() + (timeout or 20)

	    while not isCancelled(token) and os.clock() < deadline do
	        local character = player.Character
	        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	        local root = character and character:FindFirstChild("HumanoidRootPart")

	        if humanoid and root and humanoid.Health > 0 then
	            return true
	        end

	        task.wait(0.25)
	    end

	    return false
	end

	local function runAutoFarm(token)
	    while not isCancelled(token) do
	        while not isCancelled(token) and not waitForLivingCharacter(token, 25) do
	            setStatus("Nhân vật chưa hồi sinh hoặc chưa sẵn sàng; đang chờ.")
	            task.wait(1)
	        end

	        if isCancelled(token) then
	            return
	        end
	        local level = getLevel()
	        if not level then
	            setStatus("Không tìm thấy Data.Level của người chơi.")
	            running = false
	            return
	        end

	        local sea = getSeaForCurrentPlace(level)
	        local route = getRoute(level, sea)
	        if not route then
	            setStatus("Không tìm thấy tuyến quest cho level " .. level .. ".")
	            running = false
	            return
	        end

	        setStatus(string.format(
	            "Level %d • Sea %d • Quest: %s (%d-%d)",
	            level, sea, route.MobName, route.Min, route.Max
	        ))

	        if route.QuestPos.Y < -1000 or route.MobPos.Y < -1000 then
	            if not ensureSubmergedIsland(token) then
	                running = false
	                return
	            end
	        elseif route.QuestPos.X > 50000 then
	            if not ensureUnderwaterCity(token) then
	                running = false
	                return
	            end
	        end

	        if isCancelled(token) then
	            return
	        end

	        -- Move to the correct Quest Giver before requesting a new quest.
	        -- If the matching quest is already active, skip this trip.
	        if not questMatches(route) then
	            local questDestination = route.QuestPos + Vector3.new(0, 3, 0)
	            local arrived = moveTo(
	                questDestination,
	                "Quest Giver cho " .. route.MobName,
	                token,
	                10
	            )

	            if isCancelled(token) then
	                return
	            end

	            if not arrived then
	                setStatus("Chưa đến được Quest Giver. Sẽ thử lại sau 2 giây...")
	                task.wait(2)
	                continue
	            end
	        end

	        if not acceptQuest(route, token) then
	            if isCancelled(token) then
	                return
	            end
	            setStatus("Không nhận được quest; thử lại sau 2 giây...")
	            task.wait(2)
	        else
	            if isCancelled(token) then
	                return
	            end

	            local result = farmQuest(route, token)
	            if result == "stopped" or isCancelled(token) then
	                return
	            elseif result == "no_mob" then
	                task.wait(1)
	            else
	                task.wait(0.25)
	            end
	        end
	    end
	end

	function FarmingModule:SetStatusCallback(callback)
	    statusCallback = callback
	end

	function FarmingModule:IsRunning()
	    return running
	end

	function FarmingModule:Start()
	    if running then
	        return false
	    end

	    runToken += 1
	    local token = runToken
	    running = true

	    task.spawn(function()
	        local ok, err = pcall(function()
	            runAutoFarm(token)
	        end)
	        if not ok then
	            setStatus("Lỗi script: " .. tostring(err))
	            running = false
	        end
	    end)

	    return true
	end

	function FarmingModule:Stop()
	    running = false
	    runToken += 1
	    setStatus("Đã dừng farm.")
	end

	function FarmingModule:Destroy()
	    running = false
	    runToken += 1
	    statusCallback = nil
	end

	return FarmingModule
end)()

return function(P,Ctx)
	local Farming=FarmingModule
	local placeId=game.PlaceId

	local status=P:Paragraph({Name="Trạng thái farm",Content="Chưa chạy"})

	if Farming then
		Farming:SetStatusCallback(function(text)
			status:Set(text)
		end)
	end

	P:Section("Cài đặt farm")

	P:Dropdown({
		Name="Chọn kiểu farm",
		Key="FarmMethod",
		Options={"Level Farm","Katakuri Farm","Bone Farm","Tyrant Farm"},
		Default="Level Farm"
	})

	P:Slider({Name="Khoảng cách farm",Key="FarmDistance",Min=0,Max=1000,Default=300})

	P:Toggle({Name="Bỏ qua tấn công Katakuri",Key="IgnoreAttackKatakuri",Default=false})
	P:Toggle({Name="Tự nhận nhiệm vụ",Key="AutoQuestKatakuriBoneTyrant",Default=true})
	P:Toggle({Name="Tìm Katakuri bằng đổi máy chủ",Key="HopFindKatakuri",Default=false})

	P:Section("Bắt đầu farm")

	P:Toggle({Name="Bắt đầu farm",Key="StartFarm",Default=false,Callback=function(enabled)
		if not Farming then
			return
		end

		if not enabled then
			Farming:Stop()
			return
		end

		if Ctx.Config.FarmMethod~="Level Farm" then
			status:Set("Kiểu farm "..tostring(Ctx.Config.FarmMethod).." chưa có logic, chỉ Level Farm chạy được")
			return
		end

		Farming:Start()
	end})

	P:Toggle({Name="Farm quái gần nhất",Key="AutoFarmNear",G="AutoFarmNear",Default=false})

	P:Section("Farm theo quái")

	local mobs

	if placeId==2753915549 then
		mobs={
			"Bandit","Monkey","Gorilla","Pirate","Brute","Desert Bandit","Desert Officer",
			"Snow Bandit","Snowman","Chief Petty Officer","Sky Bandit","Dark Master",
			"Toga Warrior","Gladiator","Military Soldier","Military Spy","Fishman Warrior",
			"Fishman Commando","God's Guard","Shanda","Royal Squad","Royal Soldier",
			"Galley Pirate","Galley Captain"
		}
	elseif placeId==4442272183 then
		mobs={
			"Raider","Mercenary","Swan Pirate","Factory Staff","Marine Lieutenant",
			"Marine Captain","Zombie","Vampire","Snow Trooper","Winter Warrior",
			"Lab Subordinate","Horned Warrior","Magma Ninja","Lava Pirate","Ship Deckhand",
			"Ship Engineer","Ship Steward","Ship Officer","Arctic Warrior","Snow Lurker",
			"Sea Soldier","Water Fighter"
		}
	else
		mobs={
			"Pirate Millionaire","Dragon Crew Warrior","Dragon Crew Archer","Female Islander",
			"Giant Islander","Marine Commodore","Marine Rear Admiral","Fishman Raider",
			"Fishman Captain","Forest Pirate","Mythological Pirate","Jungle Pirate",
			"Musketeer Pirate","Reborn Skeleton","Living Zombie","Demonic Soul",
			"Posessed Mummy","Peanut Scout","Peanut President","Ice Cream Chef",
			"Ice Cream Commander","Cookie Crafter","Cake Guard","Baking Staff","Head Baker",
			"Cocoa Warrior","Chocolate Bar Battler","Sweet Thief","Candy Rebel","Candy Pirate",
			"Snow Demon","Isle Outlaw","Island Boy","Sun-kissed Warrior","Isle Champion"
		}
	end

	P:Dropdown({Name="Chọn quái",Key="SelectMob",G="SelectMob",Options=mobs})
	P:Toggle({Name="Tự đánh quái đã chọn",Key="AutoKillMob",G="AutoKillMob",Default=false})
end
