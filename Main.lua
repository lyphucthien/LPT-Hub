local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Stats = game:GetService("Stats")

local function getEnv()
    local ok, env = pcall(function()
        return getgenv()
    end)
    if ok and type(env) == "table" then
        return env
    end
    return _G
end

local auth = getEnv().LPTHubAuth
if type(auth) ~= "table" or auth.Verified ~= true then
    warn("LPT Hub: hãy chạy KeyUI để xác thực key trước khi mở Main.")
    return
end

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("LPTHub")
if oldGui then oldGui:Destroy() end

local C = {
    Background = Color3.fromRGB(12, 13, 16),
    Surface = Color3.fromRGB(16, 17, 21),
    Side = Color3.fromRGB(15, 16, 20),
    Card = Color3.fromRGB(20, 22, 27),
    CardHover = Color3.fromRGB(25, 27, 33),
    CardOn = Color3.fromRGB(29, 32, 39),
    Chip = Color3.fromRGB(30, 33, 40),
    Line = Color3.fromRGB(35, 38, 46),
    Text = Color3.fromRGB(244, 245, 247),
    Dim = Color3.fromRGB(138, 144, 156),
    Mute = Color3.fromRGB(69, 74, 87),
    White = Color3.fromRGB(255, 255, 255),
    Green = Color3.fromRGB(74, 222, 128),
    Yellow = Color3.fromRGB(250, 204, 21),
    Danger = Color3.fromRGB(255, 92, 108)
}

local pages = {}
local pageByName = {}

local RAW_LINK = "https://raw.githubusercontent.com/lyphucthien/LPT-Hub/main/"

local Games = {
    {
        Name = "Build an Ant Empire",
        PlaceIds = {},
        Tabs = "Games/BuildAnAntEmpire/Main.lua"
    }
}

local UNIVERSAL_SCRIPT = "Script%20Supports%20All%20Games.lua"

local FOLDER = "LPT Hub"
local FILE = FOLDER .. "/Config.json"
local hasFs = type(writefile) == "function"
    and type(readfile) == "function"
    and type(isfile) == "function"
    and type(isfolder) == "function"
    and type(makefolder) == "function"

local config = {}

local function loadConfig()
    if not hasFs then return end
    local ok, data = pcall(function()
        if isfile(FILE) then
            return HttpService:JSONDecode(readfile(FILE))
        end
    end)
    if ok and type(data) == "table" then config = data end
end

local function saveConfig()
    if not hasFs then return end
    pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        writefile(FILE, HttpService:JSONEncode(config))
    end)
end

loadConfig()

local Hub = {}

local function make(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    return make("UICorner", {CornerRadius = UDim.new(0, r)}, o)
end

local function stroke(o, color, transparency, thickness)
    return make("UIStroke", {
        Color = color,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, o)
end

local function pad(o, t, r, b, l)
    return make("UIPadding", {
        PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r),
        PaddingBottom = UDim.new(0, b),
        PaddingLeft = UDim.new(0, l)
    }, o)
end

local function text(parent, props)
    local d = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Font = Enum.Font.Gotham,
        TextColor3 = C.Text,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Text = ""
    }
    for k, v in pairs(props) do d[k] = v end
    return make("TextLabel", d, parent)
end

local function button(parent, props)
    local d = {
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextColor3 = C.Text,
        TextSize = 13,
        Text = ""
    }
    for k, v in pairs(props) do d[k] = v end
    return make("TextButton", d, parent)
end

local function tween(obj, props, time, style, direction)
    if not obj or not obj.Parent then return end
    local t = TweenService:Create(
        obj,
        TweenInfo.new(time or .18, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

local connections = {}
local function track(conn)
    table.insert(connections, conn)
    return conn
end

local touchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
local W = math.clamp(viewport.X - 40, 520, 780)
local H = math.clamp(viewport.Y - 40, 340, 500)
local SIDE_W = W < 640 and 140 or 176
local TOP_H = 46

local gui = make("ScreenGui", {
    Name = "LPTHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 2147483647,
    IgnoreGuiInset = true
}, playerGui)

local holder = make("Frame", {
    Name = "Holder",
    AnchorPoint = Vector2.new(.5, .5),
    Position = UDim2.new(.5, 0, .5, 0),
    Size = UDim2.fromOffset(W, H),
    BackgroundTransparency = 1
}, gui)

local glowFar = make("Frame", {
    Name = "GlowFar",
    Position = UDim2.fromOffset(-8, -8),
    Size = UDim2.new(1, 16, 1, 16),
    BackgroundTransparency = 1
}, holder)
local glowFarCorner = corner(glowFar, 30)
stroke(glowFar, C.White, .965, 12)

local glowNear = make("Frame", {
    Name = "GlowNear",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1
}, holder)
local glowNearCorner = corner(glowNear, 22)
stroke(glowNear, C.White, .93, 8)

local shell = make("Frame", {
    Name = "Shell",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = .4,
    BorderSizePixel = 0
}, holder)
local shellCorner = corner(shell, 22)
stroke(shell, C.White, .82, 1)

local main = make("Frame", {
    Name = "MainWindow",
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.new(1, -16, 1, -16),
    BackgroundColor3 = C.Background,
    BackgroundTransparency = .08,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, shell)
local mainCorner = corner(main, 14)
stroke(main, C.White, .9, 1)

local function applyRadius(r)
    tween(mainCorner, {CornerRadius = UDim.new(0, r)}, .28)
    tween(shellCorner, {CornerRadius = UDim.new(0, r + 8)}, .28)
    tween(glowNearCorner, {CornerRadius = UDim.new(0, r + 8)}, .28)
    tween(glowFarCorner, {CornerRadius = UDim.new(0, r + 16)}, .28)
end

local topBar = make("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, TOP_H),
    BackgroundColor3 = C.Surface,
    BorderSizePixel = 0
}, main)

local pillHit = button(topBar, {
    Name = "PillHit",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 1
})

local topLine = make("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    ZIndex = 2
}, topBar)

local dot = make("Frame", {
    Size = UDim2.fromOffset(8, 8),
    Position = UDim2.new(0, 18, .5, -4),
    BackgroundColor3 = C.Green,
    BorderSizePixel = 0,
    ZIndex = 3
}, topBar)
corner(dot, 4)

local dotPulse = make("Frame", {
    Size = UDim2.fromOffset(8, 8),
    Position = UDim2.new(.5, -4, .5, -4),
    BackgroundColor3 = C.Green,
    BackgroundTransparency = .3,
    BorderSizePixel = 0
}, dot)
corner(dotPulse, 11)

task.spawn(function()
    while dotPulse.Parent do
        dotPulse.Size = UDim2.fromOffset(8, 8)
        dotPulse.Position = UDim2.new(.5, -4, .5, -4)
        dotPulse.BackgroundTransparency = .3
        tween(dotPulse, {
            Size = UDim2.fromOffset(22, 22),
            Position = UDim2.new(.5, -11, .5, -11),
            BackgroundTransparency = 1
        }, 1.1)
        task.wait(1.1)
    end
end)

local title = text(topBar, {
    Position = UDim2.fromOffset(36, 0),
    Size = UDim2.fromOffset(76, TOP_H),
    Text = "LPT Hub",
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    ZIndex = 3
})

local author = text(topBar, {
    Position = UDim2.fromOffset(114, 0),
    Size = UDim2.fromOffset(130, TOP_H),
    Text = "by Ly Phuc Thien",
    TextColor3 = C.Dim,
    TextSize = 11,
    ZIndex = 3
})

local fpsPill = make("Frame", {
    Name = "FPSPill",
    AnchorPoint = Vector2.new(1, .5),
    Position = UDim2.new(1, -84, .5, 0),
    Size = UDim2.fromOffset(72, 24),
    BackgroundColor3 = Color3.fromRGB(20, 36, 27),
    BorderSizePixel = 0,
    ZIndex = 3
}, topBar)
corner(fpsPill, 12)

local fpsLabel = text(fpsPill, {
    Size = UDim2.new(1, 0, 1, 0),
    Text = "FPS --",
    TextColor3 = C.Green,
    TextSize = 12,
    Font = Enum.Font.GothamMedium,
    TextXAlignment = Enum.TextXAlignment.Center,
    ZIndex = 4
})

local function topButton(name, x, label, size)
    local b = button(topBar, {
        Name = name,
        AnchorPoint = Vector2.new(1, .5),
        Position = UDim2.new(1, x, .5, 0),
        Size = UDim2.fromOffset(30, 28),
        BackgroundColor3 = Color3.fromRGB(27, 29, 35),
        Text = label,
        TextColor3 = C.Dim,
        TextSize = size,
        ZIndex = 5
    })
    corner(b, 8)
    return b
end

local minBtn = topButton("MinimizeButton", -46, "—", 13)
local closeBtn = topButton("CloseButton", -10, "×", 18)

minBtn.MouseEnter:Connect(function()
    tween(minBtn, {TextColor3 = C.Text, BackgroundColor3 = Color3.fromRGB(38, 41, 49)}, .15)
end)
minBtn.MouseLeave:Connect(function()
    tween(minBtn, {TextColor3 = C.Dim, BackgroundColor3 = Color3.fromRGB(27, 29, 35)}, .15)
end)
closeBtn.MouseEnter:Connect(function()
    tween(closeBtn, {TextColor3 = C.White, BackgroundColor3 = C.Danger}, .15)
end)
closeBtn.MouseLeave:Connect(function()
    tween(closeBtn, {TextColor3 = C.Dim, BackgroundColor3 = Color3.fromRGB(27, 29, 35)}, .15)
end)

local sidebar = make("Frame", {
    Name = "Sidebar",
    Position = UDim2.fromOffset(0, TOP_H),
    Size = UDim2.new(0, SIDE_W, 1, -TOP_H),
    BackgroundColor3 = C.Side,
    BorderSizePixel = 0
}, main)

make("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    ZIndex = 2
}, sidebar)

local tabList = make("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -64),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, sidebar)
pad(tabList, 14, 10, 0, 10)
make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)

local content = make("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(SIDE_W, TOP_H),
    Size = UDim2.new(1, -SIDE_W, 1, -TOP_H),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, main)

local toastId = 0
local toast = make("CanvasGroup", {
    AnchorPoint = Vector2.new(.5, 1),
    Position = UDim2.new(.5, 0, 1, -16),
    AutomaticSize = Enum.AutomaticSize.X,
    Size = UDim2.fromOffset(0, 34),
    BackgroundColor3 = Color3.fromRGB(32, 35, 43),
    BorderSizePixel = 0,
    GroupTransparency = 1,
    ZIndex = 30
}, content)
corner(toast, 17)
stroke(toast, C.White, .85, 1)
local toastLabel = text(toast, {
    AutomaticSize = Enum.AutomaticSize.X,
    Size = UDim2.new(0, 0, 1, 0),
    TextSize = 12,
    ZIndex = 31
})
pad(toastLabel, 0, 16, 0, 16)

local function notify(message)
    toastId = toastId + 1
    local id = toastId
    toastLabel.Text = message
    tween(toast, {GroupTransparency = 0}, .15)
    task.delay(2.2, function()
        if id == toastId then tween(toast, {GroupTransparency = 1}, .25) end
    end)
end

local function safeCall(fn, ...)
    if type(fn) ~= "function" then return end
    local args = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(fn, table.unpack(args, 1, args.n))
        if not ok then warn("LPT Hub: " .. tostring(err)) end
    end)
end

function Hub:Notify(message)
    notify(tostring(message))
end

function Hub:Get(key, default)
    local v = config[key]
    if v == nil then return default end
    return v
end

function Hub:Set(key, value)
    config[key] = value
    saveConfig()
end

local PageApi = {}
PageApi.__index = PageApi

local function refreshCounter(page)
    local on = 0
    for _, key in ipairs(page.toggleKeys) do
        if config[key] then on = on + 1 end
    end
    if #page.toggleKeys > 0 then
        page.counter.Text = "Đang bật " .. on .. "/" .. #page.toggleKeys
    else
        page.counter.Text = page.itemCount .. " mục"
    end
end

local function newRow(page, name, note)
    page.itemCount = page.itemCount + 1
    page.order = page.order + 1
    local row = button(page.frame, {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = C.Card,
        LayoutOrder = page.order
    })
    corner(row, 12)
    local rowStroke = stroke(row, C.Line, 0, 1)
    text(row, {
        Position = UDim2.fromOffset(16, note and 10 or 0),
        Size = UDim2.new(1, -60, 0, note and 18 or 58),
        Text = name,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    if note then
        text(row, {
            Position = UDim2.fromOffset(16, 30),
            Size = UDim2.new(1, -60, 0, 16),
            Text = note,
            TextColor3 = C.Dim,
            TextSize = 11,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
    end
    return row, rowStroke
end

function PageApi:Section(title)
    local page = self.page
    page.order = page.order + 1
    text(page.frame, {
        Size = UDim2.new(1, 0, 0, 22),
        Text = title,
        TextColor3 = C.Dim,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        LayoutOrder = page.order
    })
end

function PageApi:Toggle(opt)
    local page = self.page
    local key = page.name .. "/" .. (opt.Key or opt.Name)
    if config[key] == nil then config[key] = opt.Default == true end
    table.insert(page.toggleKeys, key)

    local row, rowStroke = newRow(page, opt.Name, opt.Note)
    local box = make("Frame", {
        AnchorPoint = Vector2.new(1, .5),
        Position = UDim2.new(1, -16, .5, 0),
        Size = UDim2.fromOffset(24, 24),
        BackgroundColor3 = Color3.fromRGB(20, 20, 25),
        BorderSizePixel = 0
    }, row)
    corner(box, 4)
    local boxStroke = stroke(box, C.White, 0, 2.5)
    local fill = make("Frame", {
        AnchorPoint = Vector2.new(.5, .5),
        Position = UDim2.fromScale(.5, .5),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0,
        ZIndex = 2
    }, box)
    corner(fill, 2)

    local function apply(on)
        tween(row, {BackgroundColor3 = on and C.CardOn or C.Card}, .18)
        tween(rowStroke, {Color = on and Color3.fromRGB(125, 131, 144) or C.Line}, .18)
        tween(fill, {Size = on and UDim2.new(1, -4.8, 1, -4.8) or UDim2.fromOffset(0, 0)}, .18)
    end

    local function set(value)
        config[key] = value and true or false
        apply(config[key])
        refreshCounter(page)
        saveConfig()
        safeCall(opt.Callback, config[key])
    end

    apply(config[key] == true)
    row.MouseEnter:Connect(function()
        tween(boxStroke, {Thickness = 3}, .12)
        if not config[key] then tween(row, {BackgroundColor3 = C.CardHover}, .15) end
    end)
    row.MouseLeave:Connect(function()
        tween(boxStroke, {Thickness = 2.5}, .12)
        if not config[key] then tween(row, {BackgroundColor3 = C.Card}, .15) end
    end)
    row.Activated:Connect(function() set(not config[key]) end)
    if config[key] then safeCall(opt.Callback, true) end
    refreshCounter(page)

    return {
        Set = function(_, value) set(value) end,
        Get = function() return config[key] == true end
    }
end

function PageApi:Button(opt)
    local page = self.page
    local row, rowStroke = newRow(page, opt.Name, opt.Note)
    text(row, {
        AnchorPoint = Vector2.new(1, .5),
        Position = UDim2.new(1, -16, .5, -1),
        Size = UDim2.fromOffset(20, 24),
        Text = "›",
        Font = Enum.Font.GothamBold,
        TextSize = 24,
        TextColor3 = C.Dim,
        TextXAlignment = Enum.TextXAlignment.Center
    })
    row.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = C.CardHover}, .15)
        tween(rowStroke, {Color = Color3.fromRGB(90, 96, 108)}, .15)
    end)
    row.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = C.Card}, .15)
        tween(rowStroke, {Color = C.Line}, .15)
    end)
    row.Activated:Connect(function()
        row.BackgroundColor3 = C.CardOn
        tween(row, {BackgroundColor3 = C.Card}, .35)
        safeCall(opt.Callback)
    end)
    refreshCounter(page)
end

function PageApi:Slider(opt)
    local page = self.page
    local key = page.name .. "/" .. (opt.Key or opt.Name)
    local minV = opt.Min or 0
    local maxV = opt.Max or 100
    local value = tonumber(config[key])
    if value == nil then value = opt.Default or minV end
    value = math.clamp(math.floor(value + .5), minV, maxV)
    config[key] = value

    page.itemCount = page.itemCount + 1
    page.order = page.order + 1

    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 74),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = page.order
    }, page.frame)
    corner(row, 12)
    stroke(row, C.Line, 0, 1)

    text(row, {
        Position = UDim2.fromOffset(16, 10),
        Size = UDim2.new(1, -90, 0, 18),
        Text = opt.Name,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
    local valueLabel = text(row, {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 10),
        Size = UDim2.fromOffset(60, 18),
        Text = tostring(value),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Right
    })

    local bar = make("Frame", {
        Position = UDim2.fromOffset(16, 48),
        Size = UDim2.new(1, -32, 0, 6),
        BackgroundColor3 = Color3.fromRGB(45, 49, 60),
        BorderSizePixel = 0,
        Active = true
    }, row)
    corner(bar, 3)
    local fill = make("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0
    }, bar)
    corner(fill, 3)
    local knob = make("Frame", {
        AnchorPoint = Vector2.new(.5, .5),
        Size = UDim2.fromOffset(16, 16),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 2
    }, bar)
    corner(knob, 8)
    stroke(knob, C.Background, 0, 2)

    local function render(v)
        local f = (v - minV) / math.max(maxV - minV, 1)
        fill.Size = UDim2.new(f, 0, 1, 0)
        knob.Position = UDim2.new(f, 0, .5, 0)
        valueLabel.Text = tostring(v)
    end

    local function setValue(v, fire)
        v = math.clamp(math.floor(v + .5), minV, maxV)
        value = v
        config[key] = v
        render(v)
        if fire then safeCall(opt.Callback, v) end
    end

    local function fromInput(input)
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end
        local f = math.clamp((input.Position.X - bar.AbsolutePosition.X) / w, 0, 1)
        setValue(minV + f * (maxV - minV), true)
    end

    local dragging = false
    local function begin(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            fromInput(input)
        end
    end
    bar.InputBegan:Connect(begin)
    knob.InputBegan:Connect(begin)

    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromInput(input)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            saveConfig()
        end
    end))

    render(value)
    safeCall(opt.Callback, value)
    refreshCounter(page)

    return {
        Set = function(_, v) setValue(v, true) saveConfig() end,
        Get = function() return value end
    }
end

local function fpsColor(v)
    if v >= 50 then return C.Green end
    if v >= 30 then return C.Yellow end
    return C.Danger
end

local function getExecutor()
    local ok, a, b = pcall(function()
        if identifyexecutor then return identifyexecutor() end
    end)
    if ok and a then
        if b then return tostring(a) .. " " .. tostring(b) end
        return tostring(a)
    end
    return "Không xác định"
end

local function getClient()
    local uis = UserInputService
    if uis.GamepadEnabled and not uis.KeyboardEnabled and not uis.TouchEnabled then return "Console" end
    if uis.TouchEnabled and not uis.KeyboardEnabled then return "Mobile" end
    return "PC"
end

local function getPing()
    local ok, v = pcall(function()
        return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
    end)
    if ok and v then return math.floor(v + .5) end
    return nil
end

local function getMemory()
    local ok, v = pcall(function() return Stats:GetTotalMemoryUsageMb() end)
    if ok and v then return math.floor(v + .5) end
    return nil
end

local function formatTime(sec)
    sec = math.floor(sec)
    return string.format("%02d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
end

local executorName = getExecutor()
local clientName = getClient()
local startClock = os.clock()

local playerCard = button(sidebar, {
    Name = "PlayerCard",
    AnchorPoint = Vector2.new(0, 1),
    Position = UDim2.new(0, 0, 1, 0),
    Size = UDim2.new(1, -1, 0, 64),
    BackgroundColor3 = Color3.fromRGB(21, 23, 28),
    ZIndex = 3
})
local cardLine = make("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    BackgroundColor3 = C.Line,
    BorderSizePixel = 0,
    ZIndex = 4
}, playerCard)

local avatarSmall = make("ImageLabel", {
    AnchorPoint = Vector2.new(0, .5),
    Position = UDim2.new(0, 14, .5, 0),
    Size = UDim2.fromOffset(38, 38),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0,
    ZIndex = 4
}, playerCard)
corner(avatarSmall, 19)
stroke(avatarSmall, C.Line, 0, 3)

local onlineDot = make("Frame", {
    AnchorPoint = Vector2.new(1, 1),
    Position = UDim2.new(1, 2, 1, 2),
    Size = UDim2.fromOffset(11, 11),
    BackgroundColor3 = C.Green,
    BorderSizePixel = 0,
    ZIndex = 6
}, avatarSmall)
corner(onlineDot, 6)
stroke(onlineDot, Color3.fromRGB(21, 23, 28), 0, 2)

text(playerCard, {
    Position = UDim2.fromOffset(62, 14),
    Size = UDim2.new(1, -70, 0, 18),
    Text = player.DisplayName,
    Font = Enum.Font.GothamBold,
    TextSize = 12.5,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 4
})
text(playerCard, {
    Position = UDim2.fromOffset(62, 33),
    Size = UDim2.new(1, -70, 0, 16),
    Text = "Executor: " .. executorName,
    TextColor3 = C.Dim,
    TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 4
})

local detail = make("CanvasGroup", {
    Name = "Detail",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = C.Background,
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    GroupTransparency = 1,
    Visible = false,
    ZIndex = 10
}, content)

local detailScroll = make("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = C.Mute,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, detail)
pad(detailScroll, 18, 22, 18, 22)
make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, detailScroll)

local detailHeader = make("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    LayoutOrder = 1
}, detailScroll)
local backBtn = button(detailHeader, {
    Size = UDim2.fromOffset(92, 30),
    Position = UDim2.fromOffset(0, 2),
    BackgroundColor3 = C.Card,
    Text = "‹  Quay lại",
    TextColor3 = C.Dim,
    TextSize = 12
})
corner(backBtn, 8)
stroke(backBtn, C.Line, 0, 1)
text(detailHeader, {
    Position = UDim2.fromOffset(106, 0),
    Size = UDim2.new(1, -106, 1, 0),
    Text = "Chi tiết người chơi",
    Font = Enum.Font.GothamBold,
    TextSize = 18
})

local profile = make("Frame", {
    Size = UDim2.new(1, 0, 0, 88),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0,
    LayoutOrder = 2
}, detailScroll)
corner(profile, 12)
stroke(profile, C.Line, 0, 1)

local avatarBig = make("ImageLabel", {
    Position = UDim2.fromOffset(14, 14),
    Size = UDim2.fromOffset(60, 60),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0
}, profile)
corner(avatarBig, 30)
stroke(avatarBig, Color3.fromRGB(42, 45, 54), 0, 3)

text(profile, {
    Position = UDim2.fromOffset(88, 14),
    Size = UDim2.new(1, -100, 0, 22),
    Text = player.DisplayName,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextTruncate = Enum.TextTruncate.AtEnd
})
text(profile, {
    Position = UDim2.fromOffset(88, 36),
    Size = UDim2.new(1, -100, 0, 16),
    Text = "@" .. player.Name .. "  ·  ID " .. player.UserId,
    TextColor3 = C.Dim,
    TextSize = 11,
    TextTruncate = Enum.TextTruncate.AtEnd
})

local chips = make("Frame", {
    Position = UDim2.fromOffset(88, 56),
    Size = UDim2.new(1, -100, 0, 22),
    BackgroundTransparency = 1
}, profile)
make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, chips)

local function chip(label, order)
    local l = text(chips, {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundTransparency = 0,
        BackgroundColor3 = C.Chip,
        Text = label,
        TextColor3 = Color3.fromRGB(197, 201, 210),
        TextSize = 11,
        LayoutOrder = order
    })
    corner(l, 11)
    pad(l, 0, 10, 0, 10)
    return l
end

chip("Executor: " .. executorName, 1)
chip("Client: " .. clientName, 2)

task.spawn(function()
    local ok, img = pcall(function()
        return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and img then
        avatarSmall.Image = img
        avatarBig.Image = img
    end
end)

local statsGrid = make("Frame", {
    Size = UDim2.new(1, 0, 0, 118),
    BackgroundTransparency = 1,
    LayoutOrder = 3
}, detailScroll)
make("UIGridLayout", {
    CellSize = UDim2.new(1 / 3, -6, 0, 54),
    CellPadding = UDim2.fromOffset(9, 10),
    SortOrder = Enum.SortOrder.LayoutOrder
}, statsGrid)

local statValues = {}
local function statCard(key, label, order)
    local f = make("Frame", {
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = order
    }, statsGrid)
    corner(f, 10)
    stroke(f, C.Line, 0, 1)
    text(f, {
        Position = UDim2.fromOffset(12, 9),
        Size = UDim2.new(1, -24, 0, 14),
        Text = label,
        TextColor3 = C.Dim,
        TextSize = 11
    })
    statValues[key] = text(f, {
        Position = UDim2.fromOffset(12, 26),
        Size = UDim2.new(1, -24, 0, 20),
        Text = "--",
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextTruncate = Enum.TextTruncate.AtEnd
    })
end

statCard("Ping", "Ping", 1)
statCard("Memory", "Bộ nhớ", 2)
statCard("Players", "Người trong server", 3)
statCard("Played", "Thời gian chơi", 4)
statCard("Age", "Tuổi tài khoản", 5)
statCard("Game", "Game", 6)

local chartCard = make("Frame", {
    Size = UDim2.new(1, 0, 0, 122),
    BackgroundColor3 = C.Card,
    BorderSizePixel = 0,
    LayoutOrder = 4
}, detailScroll)
corner(chartCard, 12)
stroke(chartCard, C.Line, 0, 1)

text(chartCard, {
    Position = UDim2.fromOffset(14, 12),
    Size = UDim2.fromOffset(130, 16),
    Text = "Biểu đồ FPS",
    Font = Enum.Font.GothamBold,
    TextSize = 13
})
local summaryLabel = text(chartCard, {
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 12),
    Size = UDim2.fromOffset(240, 16),
    Text = "Min -- · TB -- · Max --",
    TextColor3 = C.Dim,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Right
})

local plot = make("Frame", {
    Position = UDim2.fromOffset(14, 40),
    Size = UDim2.new(1, -28, 1, -54),
    BackgroundTransparency = 1,
    ClipsDescendants = true
}, chartCard)

for _, y in ipairs({0, .25, .5, .75}) do
    make("Frame", {
        Position = UDim2.new(0, 0, y, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.Line,
        BackgroundTransparency = .3,
        BorderSizePixel = 0
    }, plot)
end

local maxLabel = text(plot, {
    Position = UDim2.fromOffset(2, 2),
    Size = UDim2.fromOffset(40, 12),
    Text = "60",
    TextColor3 = C.Mute,
    TextSize = 9,
    ZIndex = 5
})

local BAR_COUNT = 60
local bars = {}
for i = 1, BAR_COUNT do
    local b = make("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new((i - 1) / BAR_COUNT, 1, 1, 0),
        Size = UDim2.new(1 / BAR_COUNT, -2, 0, 0),
        BackgroundColor3 = C.Green,
        BorderSizePixel = 0,
        Visible = false
    }, plot)
    corner(b, 2)
    bars[i] = b
end

local history = {}
local currentFps = 0
local function drawChart()
    local count = #history
    if count == 0 then return end
    local peak, low, sum = 0, math.huge, 0
    for _, v in ipairs(history) do
        peak = math.max(peak, v)
        low = math.min(low, v)
        sum = sum + v
    end
    local scale = math.max(60, math.ceil(peak / 30) * 30)
    maxLabel.Text = tostring(scale)
    for i = 1, BAR_COUNT do
        local v = history[count - BAR_COUNT + i]
        local b = bars[i]
        if v then
            b.Visible = true
            b.Size = UDim2.new(1 / BAR_COUNT, -2, math.clamp(v / scale, 0, 1), 0)
            b.BackgroundColor3 = fpsColor(v)
        else
            b.Visible = false
        end
    end
    summaryLabel.Text = string.format("Min %d · TB %d · Max %d", low, math.floor(sum / count + .5), peak)
end

local function updateStats()
    local ping = getPing()
    local mem = getMemory()
    statValues.Ping.Text = ping and (ping .. " ms") or "--"
    statValues.Memory.Text = mem and (mem .. " MB") or "--"
    statValues.Players.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers
    statValues.Played.Text = formatTime(os.clock() - startClock)
    statValues.Age.Text = player.AccountAge .. " ngày"
end

local detailOpen = false
local currentTab = nil
local tabButtons = {}

local function setTabVisual(name, active)
    local b = tabButtons[name]
    if not b then return end
    tween(b, {
        BackgroundTransparency = active and .12 or 1,
        TextColor3 = active and C.Text or C.Dim
    }, .16)
end

local indicator = make("Frame", {
    Name = "ActiveIndicator",
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.fromOffset(4, 28),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0,
    ZIndex = 10,
    Visible = false
}, sidebar)
corner(indicator, 2)

local indicatorPlaced = false
local indicatorToken = 0
local layoutDirty = false

local function markLayoutDirty()
    layoutDirty = true
    task.delay(.1, function()
        layoutDirty = false
    end)
end

local function placeIndicator(name, animate)
    local b = tabButtons[name]
    if not b or not b.Parent then return end
    local y = b.AbsolutePosition.Y - sidebar.AbsolutePosition.Y + b.AbsoluteSize.Y / 2 - 14
    indicator.Visible = true
    if animate then
        tween(indicator, {Position = UDim2.fromOffset(10, y)}, .28, Enum.EasingStyle.Quint)
    else
        indicator.Position = UDim2.fromOffset(10, y)
    end
    indicatorPlaced = true
end

local function moveIndicator(name)
    indicatorToken = indicatorToken + 1
    local token = indicatorToken
    if layoutDirty or not indicatorPlaced then
        task.spawn(function()
            RunService.Heartbeat:Wait()
            if token == indicatorToken then
                placeIndicator(name, indicatorPlaced)
            end
        end)
    else
        placeIndicator(name, true)
    end
end

local function showIndicator(visible)
    tween(indicator, {BackgroundTransparency = visible and 0 or 1}, .18)
end

local function setCardActive(active)
    tween(playerCard, {BackgroundColor3 = active and Color3.fromRGB(28, 30, 37) or Color3.fromRGB(21, 23, 28)}, .18)
    tween(cardLine, {BackgroundColor3 = active and C.White or C.Line}, .18)
end

local function closeDetail()
    if not detailOpen then return end
    detailOpen = false
    setCardActive(false)
    showIndicator(true)
    if currentTab then setTabVisual(currentTab, true) end
    local t = tween(detail, {GroupTransparency = 1}, .18)
    task.delay(.2, function()
        if not detailOpen and detail.Parent then detail.Visible = false end
    end)
    return t
end

local function openDetail()
    if detailOpen then return end
    detailOpen = true
    for _, page in ipairs(pages) do setTabVisual(page.name, false) end
    showIndicator(false)
    setCardActive(true)
    updateStats()
    drawChart()
    detail.Visible = true
    detailScroll.CanvasPosition = Vector2.new(0, 0)
    tween(detail, {GroupTransparency = 0}, .2)
end

local function selectTab(name)
    if detailOpen then
        detailOpen = false
        setCardActive(false)
        tween(detail, {GroupTransparency = 1}, .18)
        task.delay(.2, function()
            if not detailOpen and detail.Parent then detail.Visible = false end
        end)
    end
    currentTab = name
    for _, page in ipairs(pages) do
        page.frame.Visible = page.name == name
        setTabVisual(page.name, page.name == name)
    end
    showIndicator(true)
    moveIndicator(name)
end

local emptyLabel = text(content, {
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.fromOffset(30, 0),
    Text = "Đang tải các tab...",
    TextColor3 = C.Dim,
    TextSize = 13,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Center
})

local userPicked = false

function Hub:AddTab(def)
    if type(def) ~= "table" then error("Hub:AddTab cần một bảng cấu hình") end
    local name = def.Name or ("Tab " .. (#pages + 1))
    if pageByName[name] then return pageByName[name].api end
    emptyLabel.Visible = false

    local scroll = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Mute,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, content)
    pad(scroll, 20, 22, 18, 22)
    make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)

    local header = make("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 1,
        LayoutOrder = 0
    }, scroll)
    text(header, {
        Size = UDim2.new(1, -120, 0, 28),
        Text = name,
        Font = Enum.Font.GothamBold,
        TextSize = 22
    })
    text(header, {
        Position = UDim2.fromOffset(0, 28),
        Size = UDim2.new(1, -120, 0, 16),
        Text = def.Sub or "",
        TextColor3 = C.Dim,
        TextSize = 11
    })
    local counterWrap = make("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 4),
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        BackgroundColor3 = Color3.fromRGB(27, 29, 35),
        BorderSizePixel = 0
    }, header)
    corner(counterWrap, 12)
    local counter = text(counterWrap, {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
        TextColor3 = Color3.fromRGB(197, 201, 210),
        TextSize = 11
    })
    pad(counter, 0, 12, 0, 12)

    local page = {
        name = name,
        frame = scroll,
        counter = counter,
        toggleKeys = {},
        itemCount = 0,
        order = 0,
        tabOrder = def.Order or 100
    }
    page.api = setmetatable({page = page}, PageApi)
    table.insert(pages, page)
    pageByName[name] = page

    local b = button(tabList, {
        Name = name,
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(40, 44, 58),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.Dim,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        LayoutOrder = page.tabOrder
    })
    corner(b, 10)
    pad(b, 0, 8, 0, 16)
    tabButtons[name] = b
    markLayoutDirty()
    b.MouseEnter:Connect(function()
        if currentTab ~= name or detailOpen then
            tween(b, {BackgroundTransparency = .72, TextColor3 = C.Text}, .15)
        end
    end)
    b.MouseLeave:Connect(function()
        if currentTab ~= name or detailOpen then
            tween(b, {BackgroundTransparency = 1, TextColor3 = C.Dim}, .15)
        end
    end)
    b.Activated:Connect(function()
        userPicked = true
        selectTab(name)
    end)

    if type(def.Build) == "function" then
        local ok, err = pcall(def.Build, page.api)
        if not ok then warn("LPT Hub [" .. name .. "]: " .. tostring(err)) end
    end
    refreshCounter(page)
    if not currentTab then selectTab(name) end
    return page.api
end

local function selectFirstTab()
    if userPicked or #pages == 0 then return end
    local best = pages[1]
    for _, page in ipairs(pages) do
        if page.tabOrder < best.tabOrder then best = page end
    end
    selectTab(best.name)
end

playerCard.MouseEnter:Connect(function()
    if not detailOpen then tween(playerCard, {BackgroundColor3 = Color3.fromRGB(25, 27, 33)}, .15) end
end)
playerCard.MouseLeave:Connect(function()
    if not detailOpen then tween(playerCard, {BackgroundColor3 = Color3.fromRGB(21, 23, 28)}, .15) end
end)
playerCard.Activated:Connect(function()
    if detailOpen then closeDetail() else openDetail() end
end)
backBtn.Activated:Connect(closeDetail)
backBtn.MouseEnter:Connect(function() tween(backBtn, {TextColor3 = C.Text}, .15) end)
backBtn.MouseLeave:Connect(function() tween(backBtn, {TextColor3 = C.Dim}, .15) end)

local minimized = false
local hoverMini = false
local savedPosition = nil
local normalSize = UDim2.fromOffset(W, H)
local normalPosition = UDim2.new(.5, 0, .5, 0)
local miniSize = UDim2.fromOffset(316, 62)
local miniPosition = UDim2.new(.5, 0, 0, 45)

local function refreshTop()
    author.Visible = not minimized
    minBtn.Visible = not minimized
    topLine.Visible = not minimized
    pillHit.Visible = minimized
    closeBtn.Visible = (not minimized) or hoverMini or touchOnly
    local x = -84
    if minimized then x = closeBtn.Visible and -52 or -16 end
    tween(fpsPill, {Position = UDim2.new(1, x, .5, 0)}, .18)
end

local function minimize()
    if minimized then return end
    if detailOpen then
        detailOpen = false
        setCardActive(false)
        detail.Visible = false
        detail.GroupTransparency = 1
        showIndicator(true)
        if currentTab then setTabVisual(currentTab, true) end
    end
    savedPosition = holder.Position
    minimized = true
    hoverMini = false
    sidebar.Visible = false
    content.Visible = false
    refreshTop()
    applyRadius(23)
    tween(holder, {Size = miniSize, Position = miniPosition}, .28, Enum.EasingStyle.Quint)
end

local function restore()
    if not minimized then return end
    minimized = false
    hoverMini = false
    sidebar.Visible = true
    content.Visible = true
    refreshTop()
    applyRadius(14)
    tween(holder, {Size = normalSize, Position = savedPosition or normalPosition}, .28, Enum.EasingStyle.Quint)
end

minBtn.Activated:Connect(minimize)
pillHit.Activated:Connect(restore)
closeBtn.Activated:Connect(function()
    if gui and gui.Parent then gui:Destroy() end
end)

local dragging = false
local dragStart = nil
local startPosition = nil

topBar.InputBegan:Connect(function(input)
    if minimized then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = holder.Position
    end
end)

track(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

local function mouseInsideHolder()
    local m = UserInputService:GetMouseLocation()
    local p = holder.AbsolutePosition
    local s = holder.AbsoluteSize
    return m.X >= p.X and m.X <= p.X + s.X and m.Y >= p.Y and m.Y <= p.Y + s.Y
end

track(UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement and minimized then
        local inside = mouseInsideHolder()
        if inside ~= hoverMini then
            hoverMini = inside
            refreshTop()
        end
    end
    if not dragging or minimized then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
    if not dragStart or not startPosition then return end
    local delta = input.Position - dragStart
    holder.Position = UDim2.new(
        startPosition.X.Scale, startPosition.X.Offset + delta.X,
        startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
    )
end))

local frames = 0
local elapsed = 0
local statsTimer = 0
track(RunService.RenderStepped:Connect(function(dt)
    if not gui.Parent then return end
    frames = frames + 1
    elapsed = elapsed + dt
    statsTimer = statsTimer + dt
    if elapsed >= .5 then
        local fps = math.floor(frames / elapsed + .5)
        currentFps = fps
        fpsLabel.Text = "FPS " .. fps
        local color = fpsColor(fps)
        fpsLabel.TextColor3 = color
        fpsPill.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), .86)
        table.insert(history, fps)
        if #history > 120 then table.remove(history, 1) end
        frames = 0
        elapsed = 0
        if detailOpen then drawChart() end
    end
    if statsTimer >= 1 then
        statsTimer = 0
        if detailOpen then updateStats() end
    end
end))

gui.Destroying:Connect(function()
    for _, c in ipairs(connections) do c:Disconnect() end
end)

Hub.Player = player
Hub.Gui = gui
getEnv().LPTHub = Hub

if hasFs then
    pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
    end)
end

local function detectGame()
    local placeId = tonumber(game.PlaceId)

    local info = {
        GameId = game.GameId,
        PlaceId = placeId,
        Name = "Không rõ"
    }

    local ok, product = pcall(function()
        return MarketplaceService:GetProductInfo(placeId)
    end)

    if ok and type(product) == "table" and product.Name then
        info.Name = product.Name
    end

    for _, g in ipairs(Games) do
        if type(g) == "table" then
            for _, id in ipairs(g.PlaceIds or {}) do
                if tonumber(id) == placeId then
                    return g, info
                end
            end
        end
    end

    return nil, info
end

local function trim(value)
    return (value:gsub("^%s*(.-)%s*$", "%1"))
end

local function makeRawUrl(path)
    if type(path) ~= "string" then
        error("Đường dẫn script không phải chuỗi")
    end
    path = trim(path)
    if path == "" then error("Đường dẫn script đang trống") end

    if path:match("^https?://") then return path end

    if type(RAW_LINK) ~= "string" or trim(RAW_LINK) == "" then
        error("Chưa điền RAW_LINK ở phần cấu hình đầu file")
    end

    local base = trim(RAW_LINK)
    if base:sub(-1) ~= "/" then base = base .. "/" end
    path = path:gsub("^/+", ""):gsub(" ", "%%20")
    return base .. path
end

local function fetchTab(path)
    local url = makeRawUrl(path)
    local code = game:HttpGet(url)
    if type(code) ~= "string" or code == "" then
        error("GitHub Raw trả về nội dung rỗng")
    end
    if code:match("^%s*<!DOCTYPE html") or code:match("^%s*<html") then
        error("URL trả về HTML; hãy kiểm tra đường dẫn hoặc quyền truy cập repository")
    end
    return code
end

local function runSource(label, code)
    if type(loadstring) ~= "function" then
        return false, "Môi trường hiện tại không hỗ trợ loadstring"
    end
    local fn, compileError = loadstring(code)
    if not fn then
        return false, "Lỗi biên dịch: " .. tostring(compileError)
    end
    local ok, result = pcall(fn)
    if not ok then
        return false, "Lỗi thực thi: " .. tostring(result)
    end
    if type(result) == "function" then
        local moduleOk, moduleError = pcall(result, Hub)
        if not moduleOk then
            return false, "Lỗi module: " .. tostring(moduleError)
        end
    end
    return true
end

local function appendScripts(queue, source, ownerName)
    if type(source) == "string" then
        if source:match("%S") then
            table.insert(queue, source)
        else
            warn("LPT Hub [" .. tostring(ownerName) .. "]: bỏ qua đường dẫn trống")
        end
        return
    end
    if type(source) ~= "table" then
        if source ~= nil then
            warn("LPT Hub [" .. tostring(ownerName) .. "]: Tabs phải là string hoặc table")
        end
        return
    end
    for index, path in ipairs(source) do
        if type(path) == "string" and path:match("%S") then
            table.insert(queue, path)
        else
            warn("LPT Hub [" .. tostring(ownerName) .. "]: bỏ qua đường dẫn không hợp lệ ở vị trí " .. tostring(index))
        end
    end
end

task.spawn(function()
    local found, info = detectGame()
    if found and found.Name then info.Name = found.Name end
    info.Supported = found ~= nil
    Hub.Game = info
    statValues.Game.Text = info.Name

    local queue = {}

    if found then
        Hub:Notify("Đã nhận diện: " .. tostring(found.Name))
        appendScripts(queue, found.Tabs, found.Name or info.Name)
    else
        Hub:Notify("Game chưa hỗ trợ. Đang tải Universal...")
        appendScripts(queue, UNIVERSAL_SCRIPT, "Universal")
    end

    local loadedCount = 0
    local failedCount = 0
    local totalCount = #queue

    for index, path in ipairs(queue) do
        local fetchOk, code = pcall(fetchTab, path)
        if not fetchOk then
            failedCount = failedCount + 1
            warn(string.format(
                "LPT Hub [%s] (%d/%d) — lỗi tải: %s",
                tostring(path), index, totalCount, tostring(code)
            ))
        else
            local runOk, runError = runSource(path, code)
            if runOk then
                loadedCount = loadedCount + 1
            else
                failedCount = failedCount + 1
                warn(string.format(
                    "LPT Hub [%s] (%d/%d) — %s",
                    tostring(path), index, totalCount, tostring(runError)
                ))
            end
        end
        if index < totalCount then task.wait(0.1) end
    end

    if totalCount > 0 then
        Hub:Notify(string.format("Đã tải %d/%d file · Lỗi %d", loadedCount, totalCount, failedCount))
    end

    if #pages == 0 then
        emptyLabel.Text = "Chưa có tab nào cho game này.\nGameId: " .. tostring(info.GameId)
            .. "  ·  PlaceId: " .. tostring(info.PlaceId)
        emptyLabel.Visible = true
    else
        selectFirstTab()
    end
end)

refreshTop()
