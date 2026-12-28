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
    warn("[LPT Hub] Vui Lòng Chạy KeyUI.")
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
        Name = "BloxFruits",
        Folder = "Blox Fruits",
        GameId = 994732206,
        Tabs = "BloxFruits/",
        Modules = {
            {"TrangThai", "Trạng thái"},
            {"Shop", "Cửa hàng"},
            {"KyNang", "Kỹ năng"},
            {"Settings Farm", "Cài đặt farm"},
            {"Farm", "Farming"},
            {"FarmKetHop", "Farm kết hợp"},
            {"Other Farm", "Farm khác"},
            {"Sea Event", "Sự kiện biển"},
            {"NuiLua", "Núi lửa"},
            {"NangCapToc", "Nâng cấp tộc"},
            {"TraiRaid", "Trái & Raid"},
            {"VatPham", "Vật phẩm"},
            {"PvP", "PvP"},
            {"ESP", "ESP"},
            {"NhanVat", "Nhân vật"},
            {"Webhook", "Webhook"},
            {"Settings", "Cài đặt"}
        }
    }
}

local UNIVERSAL_SCRIPT = "Script%20Supports%20All%20Games.lua"

local FOLDER = "LPT Hub"
local GAME_FOLDER = FOLDER
local FILE_NAME = "Universal_Config.json"

for _, g in ipairs(Games) do
    local match = g.GameId == game.GameId
    for _, id in ipairs(g.PlaceIds or {}) do
        if tonumber(id) == game.PlaceId then match = true end
    end
    if match then
        GAME_FOLDER = FOLDER .. "/" .. (g.Folder or g.Name)
        FILE_NAME = player.Name .. "_Config.json"
        break
    end
end

local FILE = GAME_FOLDER .. "/" .. FILE_NAME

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
        if not isfolder(GAME_FOLDER) then makefolder(GAME_FOLDER) end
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
    BackgroundTransparency = 1,
    Active = true
}, gui)

local uiScale = make("UIScale", {}, holder)

local function fitScale()
    local view = camera and camera.ViewportSize or viewport
    uiScale.Scale = math.min(1, (view.X - 20) / W, (view.Y - 20) / H)
end

fitScale()
if camera then
    track(camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale))
end

local main = make("Frame", {
    Name = "MainWindow",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = C.Background,
    BackgroundTransparency = .06,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Active = true
}, holder)
local NORMAL_RADIUS = 8
local PILL_RADIUS = 23

local mainCorner = corner(main, NORMAL_RADIUS)

local rim = make("Frame", {
    Name = "Rim",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    ZIndex = 50
}, holder)
local rimCorner = corner(rim, NORMAL_RADIUS)

local topCorner = nil
local topMask = nil

local function applyRadius(pill)
    local r = pill and PILL_RADIUS or NORMAL_RADIUS
    tween(mainCorner, {CornerRadius = UDim.new(0, r)}, .28)
    tween(rimCorner, {CornerRadius = UDim.new(0, r)}, .28)
    if topCorner then
        tween(topCorner, {CornerRadius = UDim.new(0, r)}, .28)
    end
    if topMask then
        topMask.Visible = not pill
    end
end

local topBar = make("Frame", {
    Name = "TopBar",
    Size = UDim2.new(1, 0, 0, TOP_H),
    BackgroundColor3 = C.Surface,
    BorderSizePixel = 0,
    Active = true
}, main)
topCorner = corner(topBar, NORMAL_RADIUS)
topMask = make("Frame", {
    Position = UDim2.new(0, 0, 1, -NORMAL_RADIUS),
    Size = UDim2.new(1, 0, 0, NORMAL_RADIUS),
    BackgroundColor3 = C.Surface,
    BorderSizePixel = 0
}, topBar)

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
    Size = UDim2.fromOffset(100, TOP_H),
    Text = "LPT Hub",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    ZIndex = 3
})

local keyBtn = button(topBar, {
    Name = "KeybindButton",
    AnchorPoint = Vector2.new(1, .5),
    Position = UDim2.new(1, -84, .5, 0),
    Size = UDim2.fromOffset(72, 24),
    BackgroundColor3 = Color3.fromRGB(27, 29, 35),
    TextSize = 12,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 5
})
corner(keyBtn, 12)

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
corner(sidebar, NORMAL_RADIUS)
make("Frame", {
    Size = UDim2.new(1, 0, 0, NORMAL_RADIUS),
    BackgroundColor3 = C.Side,
    BorderSizePixel = 0
}, sidebar)
make("Frame", {
    Position = UDim2.new(1, -NORMAL_RADIUS, 0, 0),
    Size = UDim2.new(0, NORMAL_RADIUS, 1, 0),
    BackgroundColor3 = C.Side,
    BorderSizePixel = 0
}, sidebar)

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

local toggles = {}
local closed = false
local closers = {}
local renderActive = function() end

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
    renderActive()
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
    for _, t in ipairs(toggles) do
        if t.key == key then return t.api end
    end
    if config[key] == nil then config[key] = opt.Default == true end
    table.insert(page.toggleKeys, key)

    local item = {key = key, page = page.name, name = opt.Name, token = 0, busy = false}
    table.insert(toggles, item)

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

    local function run(on)
        item.token = item.token + 1
        local token = item.token
        safeCall(opt.Callback, on)
        if not on or type(opt.Loop) ~= "function" then return end
        task.spawn(function()
            while item.token == token and not closed do
                if not item.busy then
                    item.busy = true
                    local ok, err = pcall(opt.Loop)
                    item.busy = false
                    if not ok then
                        warn("LPT Hub [" .. opt.Name .. "]: " .. tostring(err))
                        task.wait(2)
                    end
                end
                task.wait(math.max(opt.Interval or .5, .05))
            end
        end)
    end

    local function set(value)
        value = value and true or false
        if closed or value == config[key] then return end
        config[key] = value
        apply(value)
        refreshCounter(page)
        saveConfig()
        run(value)
    end

    item.stop = function()
        if config[key] then run(false) end
    end
    item.api = {
        Set = function(_, value) set(value) end,
        Get = function() return config[key] == true end
    }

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
    if config[key] then run(true) end
    refreshCounter(page)

    return item.api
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
    local step = opt.Step or 1
    local function snap(v)
        v = math.floor(v / step + .5) * step
        return math.clamp(math.floor(v * 1000 + .5) / 1000, minV, maxV)
    end
    value = snap(value)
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
        v = snap(v)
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

local moduleConfig = {}
do
    local baseToggle, baseSlider = PageApi.Toggle, PageApi.Slider

    local function wrap(opt)
        local copy = {}
        for k, v in pairs(opt) do copy[k] = v end
        local name = opt.G or opt.Key or opt.Name
        copy.Callback = function(value)
            moduleConfig[name] = value
            if opt.Callback then opt.Callback(value) end
        end
        return copy, name
    end

    function PageApi:Toggle(opt)
        local copy, name = wrap(opt)
        if moduleConfig[name] == nil then moduleConfig[name] = false end
        return baseToggle(self, copy)
    end

    function PageApi:Slider(opt)
        return baseSlider(self, (wrap(opt)))
    end

    local function box(page, height)
        page.order = page.order + 1
        local row = make("Frame", {
            Size = UDim2.new(1, 0, 0, height),
            BackgroundColor3 = C.Card,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            LayoutOrder = page.order
        }, page.frame)
        corner(row, 12)
        stroke(row, C.Line, 0, 1)
        return row
    end

    function PageApi:Paragraph(opt)
        local row = box(self.page, 0)
        row.AutomaticSize = Enum.AutomaticSize.Y
        pad(row, 10, 16, 10, 16)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, row)
        text(row, {Size = UDim2.new(1, 0, 0, 18), Text = opt.Name, Font = Enum.Font.GothamBold, TextSize = 14, LayoutOrder = 1})
        local body = text(row, {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = tostring(opt.Content or ""),
            TextColor3 = C.Dim,
            TextSize = 12,
            TextWrapped = true,
            LayoutOrder = 2
        })
        return {Set = function(_, value) body.Text = tostring(value) end}
    end

    function PageApi:Input(opt)
        local page = self.page
        local key = page.name .. "/" .. (opt.Key or opt.Name)
        local name = opt.G or opt.Key or opt.Name
        local row = box(page, 74)
        page.itemCount = page.itemCount + 1
        text(row, {Position = UDim2.fromOffset(16, 10), Size = UDim2.new(1, -32, 0, 18), Text = opt.Name, Font = Enum.Font.GothamBold, TextSize = 14})
        local input = make("TextBox", {
            Position = UDim2.fromOffset(16, 36),
            Size = UDim2.new(1, -32, 0, 28),
            BackgroundColor3 = C.Chip,
            BorderSizePixel = 0,
            Font = Enum.Font.Gotham,
            TextColor3 = C.Text,
            TextSize = 12,
            ClearTextOnFocus = false,
            ClipsDescendants = true,
            PlaceholderText = opt.Placeholder or "",
            Text = tostring(config[key] or opt.Default or "")
        }, row)
        corner(input, 8)
        local function commit()
            config[key] = input.Text
            moduleConfig[name] = input.Text
            saveConfig()
            safeCall(opt.Callback, input.Text)
        end
        input.FocusLost:Connect(commit)
        if input.Text ~= "" then commit() end
        refreshCounter(page)
        return {
            Set = function(_, value) input.Text = tostring(value) commit() end,
            Get = function() return input.Text end
        }
    end

    function PageApi:Dropdown(opt)
        local page = self.page
        local key = page.name .. "/" .. (opt.Key or opt.Name)
        local name = opt.G or opt.Key or opt.Name
        local multi = opt.Multi == true
        local options = opt.Options or {}
        local value = config[key]
        if value == nil then value = opt.Default end
        if multi then
            local copy = {}
            for _, v in ipairs(type(value) == "table" and value or {}) do table.insert(copy, v) end
            value = copy
        end

        local row = box(page, 58)
        row.ClipsDescendants = false
        page.itemCount = page.itemCount + 1
        text(row, {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -190, 0, 58), Text = opt.Name, Font = Enum.Font.GothamBold, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd})

        local shell = button(row, {Position = UDim2.new(1, -166, 0, 13), Size = UDim2.fromOffset(150, 32), BackgroundColor3 = C.Chip, ClipsDescendants = true})
        corner(shell, 8)
        stroke(shell, C.Mute, 0, 1)

        local head = button(shell, {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1})
        local shown = text(head, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -40, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd})
        local arrowWrap = make("CanvasGroup", {Position = UDim2.new(1, -28, 0, 6), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1}, head)
        local arrow = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1}, arrowWrap)
        local strokes = {}
        for i, data in ipairs({{7, 45}, {13, -45}}) do
            strokes[i] = make("Frame", {
                AnchorPoint = Vector2.new(.5, .5),
                Position = UDim2.fromOffset(10, data[1]),
                Size = UDim2.fromOffset(9, 2),
                Rotation = data[2],
                BackgroundColor3 = C.Dim,
                BorderSizePixel = 0
            }, arrow)
            corner(strokes[i], 1)
        end

        local list = make("ScrollingFrame", {
            Position = UDim2.fromOffset(4, 36),
            Size = UDim2.new(1, -8, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y
        }, shell)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, list)

        local open = false
        local items = {}

        local function selected(v)
            if multi then return table.find(value, v) ~= nil end
            return value == v
        end

        local function render()
            local label = multi and table.concat(value, ", ") or tostring(value or "")
            shown.Text = label ~= "" and label or "Chưa chọn"
            for v, b in pairs(items) do
                b.BackgroundTransparency = 1
                b.TextColor3 = selected(v) and C.White or C.Dim
            end
        end

        local function apply()
            config[key] = value
            moduleConfig[name] = value
            saveConfig()
            render()
            safeCall(opt.Callback, value)
        end

        local function setOpen(state)
            if state then
                if PageApi.openDrop and PageApi.openDrop ~= setOpen then PageApi.openDrop(false) end
                PageApi.openDrop = setOpen
                row.ZIndex = 5
            elseif PageApi.openDrop == setOpen then
                PageApi.openDrop = nil
            end
            open = state
            local height = math.clamp(#options * 34 - 4, 0, 150)
            list.Size = UDim2.new(1, -8, 0, height)
            tween(shell, {Size = UDim2.fromOffset(150, open and height + 40 or 32)}, .25)
            tween(arrow, {Rotation = open and 90 or 0}, .4, Enum.EasingStyle.Back)
            for _, line in ipairs(strokes) do
                tween(line, {BackgroundColor3 = open and C.White or C.Dim}, .25)
            end
            if not open then
                task.delay(.25, function()
                    if not open then row.ZIndex = 1 end
                end)
            end
        end

        local function build()
            for _, b in pairs(items) do b:Destroy() end
            items = {}
            for index, v in ipairs(options) do
                local b = button(list, {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.Mute, BackgroundTransparency = 1, Text = tostring(v), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = index})
                corner(b, 6)
                pad(b, 0, 8, 0, 8)
                items[v] = b
                b.MouseEnter:Connect(function()
                    if not selected(v) then tween(b, {BackgroundTransparency = .6}, .15) end
                end)
                b.MouseLeave:Connect(function()
                    tween(b, {BackgroundTransparency = 1}, .15)
                end)
                b.Activated:Connect(function()
                    if multi then
                        local at = table.find(value, v)
                        if at then table.remove(value, at) else table.insert(value, v) end
                    else
                        value = v
                        setOpen(false)
                    end
                    apply()
                end)
            end
            render()
            if open then setOpen(true) end
        end

        head.Activated:Connect(function() setOpen(not open) end)
        build()
        moduleConfig[name] = value
        if value ~= nil then safeCall(opt.Callback, value) end
        refreshCounter(page)

        return {
            Set = function(_, v) value = v apply() end,
            Get = function() return value end,
            SetOptions = function(_, newOptions) options = newOptions or {} build() end
        }
    end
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

corner(playerCard, NORMAL_RADIUS)
local cardMasks = {
    make("Frame", {
        Size = UDim2.new(1, 0, 0, NORMAL_RADIUS),
        BackgroundColor3 = playerCard.BackgroundColor3,
        BorderSizePixel = 0,
        ZIndex = 3
    }, playerCard),
    make("Frame", {
        Position = UDim2.new(1, -NORMAL_RADIUS, 0, 0),
        Size = UDim2.new(0, NORMAL_RADIUS, 1, 0),
        BackgroundColor3 = playerCard.BackgroundColor3,
        BorderSizePixel = 0,
        ZIndex = 3
    }, playerCard)
}
playerCard:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
    for _, m in ipairs(cardMasks) do
        m.BackgroundColor3 = playerCard.BackgroundColor3
    end
end)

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

corner(detail, NORMAL_RADIUS)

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

do
    local card = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        LayoutOrder = 3
    }, detailScroll)
    corner(card, 12)
    stroke(card, C.Line, 0, 1)
    pad(card, 12, 14, 12, 14)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, card)

    local head = text(card, {
        Size = UDim2.new(1, 0, 0, 18),
        Font = Enum.Font.GothamBold,
        LayoutOrder = 1
    })
    local list = text(card, {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        TextColor3 = C.Dim,
        TextSize = 12,
        TextWrapped = true,
        LayoutOrder = 2
    })

    renderActive = function()
        local lines = {}
        for _, t in ipairs(toggles) do
            if config[t.key] then
                table.insert(lines, "• " .. t.page .. ": " .. t.name)
            end
        end
        head.Text = "Đang bật " .. #lines .. "/" .. #toggles .. " chức năng"
        list.Text = #lines > 0 and table.concat(lines, "\n") or "Chưa bật chức năng nào"
    end
    renderActive()
end

local statsGrid = make("Frame", {
    Size = UDim2.new(1, 0, 0, 118),
    BackgroundTransparency = 1,
    LayoutOrder = 4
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
    LayoutOrder = 5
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
    local center = b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2
    local top = tabList.AbsolutePosition.Y
    local bottom = top + tabList.AbsoluteSize.Y
    local s = uiScale.Scale
    local y = (center - sidebar.AbsolutePosition.Y) / s - 14
    indicator.Visible = center - 14 * s >= top and center + 14 * s <= bottom
    if animate then
        tween(indicator, {Position = UDim2.fromOffset(10, y)}, .28, Enum.EasingStyle.Quint)
    else
        indicator.Position = UDim2.fromOffset(10, y)
    end
    indicatorPlaced = true
end

local function followScroll()
    if currentTab then placeIndicator(currentTab, false) end
end

tabList:GetPropertyChangedSignal("CanvasPosition"):Connect(followScroll)
tabList:GetPropertyChangedSignal("AbsoluteSize"):Connect(followScroll)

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
local miniSize = UDim2.fromOffset(touchOnly and 300 or 240, 46)
local miniPosition = UDim2.new(.5, 0, 0, 44)

local function refreshTop()
    minBtn.Visible = not minimized
    keyBtn.Visible = not minimized
    topLine.Visible = not minimized
    pillHit.Visible = minimized
    closeBtn.Visible = (not minimized) or hoverMini or touchOnly
    local x = -84
    if minimized then x = closeBtn.Visible and -52 or -16 end
    tween(keyBtn, {Position = UDim2.new(1, x, .5, 0)}, .18)
    local black = Color3.new(0, 0, 0)
    tween(main, {BackgroundColor3 = minimized and black or C.Background, BackgroundTransparency = minimized and 0 or .06}, .25)
    tween(topBar, {BackgroundColor3 = minimized and black or C.Surface}, .25)
    tween(title, {TextSize = minimized and 19 or 22}, .25)
    if minimized then
        local width = closeBtn.Visible and 300 or 240
        tween(holder, {Size = UDim2.fromOffset(width, 46), Position = miniPosition}, .35, Enum.EasingStyle.Back)
    end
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
    applyRadius(true)
    tween(holder, {Size = miniSize, Position = miniPosition}, .25, Enum.EasingStyle.Quint)
end

local function restore()
    if not minimized then return end
    minimized = false
    hoverMini = false
    sidebar.Visible = true
    content.Visible = true
    refreshTop()
    applyRadius(false)
    tween(holder, {Size = normalSize, Position = savedPosition or normalPosition}, .35, Enum.EasingStyle.Quint)
end

minBtn.Activated:Connect(minimize)
pillHit.Activated:Connect(restore)
closeBtn.Activated:Connect(function()
    if gui and gui.Parent then gui:Destroy() end
end)

do
    local toggleKey = config.ToggleKey or "RightControl"
    local binding = false

    local function showKey()
        keyBtn.Text = (toggleKey:gsub("Control", "Ctrl"):gsub("Right", "R"):gsub("Left", "L"))
    end

    keyBtn.Activated:Connect(function()
        binding = true
        keyBtn.Text = "..."
    end)

    track(UserInputService.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if binding then
            binding = false
            if input.KeyCode ~= Enum.KeyCode.Escape then
                toggleKey = input.KeyCode.Name
                config.ToggleKey = toggleKey
                saveConfig()
            end
            showKey()
            return
        end
        if UserInputService:GetFocusedTextBox() or input.KeyCode.Name ~= toggleKey then return end
        if minimized then
            restore()
        else
            minimize()
        end
    end))

    showKey()
end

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
    closed = true
    for _, fn in ipairs(closers) do pcall(fn) end
    for _, t in ipairs(toggles) do t.stop() end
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
        return MarketplaceService:GetProductInfoAsync(placeId)
    end)

    if ok and type(product) == "table" and product.Name then
        info.Name = product.Name
    end

    for _, g in ipairs(Games) do
        if type(g) == "table" then
            if g.GameId == game.GameId then
                return g, info
            end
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

local shared = {}
local Ctx = {
    Config = moduleConfig,
    Notify = function(message) Hub:Notify(message) end,
    OnClose = function(fn) table.insert(closers, fn) end,
    Track = track,
    Provide = function(name, value) shared[name] = value end,
    Wait = function(name)
        local started = os.clock()
        while shared[name] == nil and os.clock() - started < 5 do task.wait(0.1) end
        return shared[name]
    end
}

local function createLoader()
    holder.Visible = false
    local card = make("CanvasGroup", {
        AnchorPoint = Vector2.new(.5, 0),
        Position = UDim2.new(.5, 0, 0, 10),
        Size = UDim2.fromOffset(320, 160),
        BackgroundColor3 = C.Background,
        BorderSizePixel = 0,
        Active = true
    }, gui)
    corner(card, 16)
    stroke(card, C.Line, 0, 1)

    local icon = make("ImageLabel", {
        Position = UDim2.fromOffset(16, 16),
        Size = UDim2.fromOffset(76, 76),
        BackgroundColor3 = C.Card,
        BorderSizePixel = 0,
        Image = "rbxthumb://type=GameIcon&id=" .. game.GameId .. "&w=150&h=150"
    }, card)
    corner(icon, 14)

    local function line(y, height, value, size, color)
        return text(card, {
            Position = UDim2.fromOffset(106, y),
            Size = UDim2.new(1, -122, 0, height),
            Text = value,
            TextSize = size,
            TextColor3 = color,
            RichText = true,
            TextTruncate = Enum.TextTruncate.AtEnd
        })
    end

    local nameLabel = line(18, 28, "Detecting game...", 22, C.Text)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.RichText = false
    local stateLabel = line(50, 16, "Status: ...", 12, C.Dim)
    local executor = executorName == "Không xác định" and "Unknown" or executorName
    line(72, 16, "LPT Hub · " .. executor, 12, C.Dim)

    local bar = make("Frame", {
        Position = UDim2.fromOffset(16, 110),
        Size = UDim2.new(1, -78, 0, 6),
        BackgroundColor3 = C.Chip,
        BorderSizePixel = 0
    }, card)
    corner(bar, 3)
    local fill = make("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = C.White,
        BorderSizePixel = 0
    }, bar)
    corner(fill, 3)
    local percent = text(card, {
        Position = UDim2.new(1, -54, 0, 104),
        Size = UDim2.fromOffset(38, 18),
        Text = "0%",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right
    })
    fill:GetPropertyChangedSignal("Size"):Connect(function()
        percent.Text = math.floor(fill.Size.X.Scale * 100 + .5) .. "%"
    end)

    local status = text(card, {
        Position = UDim2.fromOffset(34, 124),
        Size = UDim2.new(1, -50, 0, 26),
        Text = "Starting...",
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd
    })

    local spin = make("Frame", {
        Position = UDim2.fromOffset(17, 132),
        Size = UDim2.fromOffset(10, 10),
        BackgroundTransparency = 1
    }, card)
    corner(spin, 5)
    local ring = stroke(spin, C.White, 0, 2)
    local fade = make("UIGradient", {Transparency = NumberSequence.new(0, 1)}, ring)
    TweenService:Create(
        fade,
        TweenInfo.new(.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
        {Rotation = 360}
    ):Play()

    local function action(label, x, width)
        local b = button(card, {
            Position = UDim2.new(1, x, 0, 124),
            Size = UDim2.fromOffset(width, 26),
            BackgroundColor3 = C.Chip,
            Text = label,
            TextSize = 11,
            Visible = false
        })
        corner(b, 8)
        return b
    end

    local loader = {
        copy = action("Copy log", -148, 68),
        again = action("Retry", -74, 58)
    }

    function loader.name(value)
        nameLabel.Text = value
    end

    function loader.state(value, color)
        stateLabel.Text = 'Status: <font color="#' .. color:ToHex() .. '">' .. value .. '</font>'
    end

    function loader.set(message, color)
        status.Text = message
        status.TextColor3 = color
        percent.TextColor3 = color
        fill.BackgroundColor3 = color
        ring.Color = color
        spin.Visible = color ~= C.Green and color ~= C.Danger
        status.Position = UDim2.fromOffset(spin.Visible and 34 or 16, 124)
    end

    function loader.progress(value)
        tween(fill, {Size = UDim2.fromScale(value, 1)}, .25, Enum.EasingStyle.Linear)
    end

    function loader.errorButtons(show, canRetry)
        loader.copy.Text = "Copy log"
        loader.copy.Visible = show
        loader.again.Visible = show and canRetry
        status.Size = UDim2.new(1, show and -170 or -50, 0, 26)
    end

    function loader.finish()
        tween(card, {GroupTransparency = 1}, .25)
        task.wait(.25)
        card:Destroy()
        if closed then return end
        local target = uiScale.Scale
        uiScale.Scale = target * .85
        holder.Visible = true
        tween(uiScale, {Scale = target}, .35, Enum.EasingStyle.Back)
        if #pages == 0 then
            emptyLabel.Text = "Chưa có tab nào cho game này."
            emptyLabel.Visible = true
        else
            markLayoutDirty()
            selectFirstTab()
        end
    end

    local from = auth.From
    if from then
        auth.From = nil
        local sine, inOut = Enum.EasingStyle.Sine, Enum.EasingDirection.InOut
        local quint = Enum.EasingStyle.Quint
        local cardCorner = card:FindFirstChildOfClass("UICorner")
        local x = from.X.Offset + 178.5
        card.Size = UDim2.fromOffset(357, 310)
        card.Position = UDim2.new(from.X.Scale, x, from.Y.Scale, from.Y.Offset)
        cardCorner.CornerRadius = UDim.new(0, 7)

        local cover = make("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = C.Background,
            BorderSizePixel = 0,
            ZIndex = 100
        }, card)
        local mark = make("ImageLabel", {
            AnchorPoint = Vector2.new(.5, .5),
            Position = UDim2.fromScale(.5, .5),
            Size = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            Image = "rbxassetid://86498268964550",
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Fit
        }, cover)
        local halo = make("Frame", {
            AnchorPoint = Vector2.new(.5, .5),
            Position = UDim2.fromScale(.5, .5),
            Size = UDim2.fromOffset(56, 56),
            BackgroundTransparency = 1
        }, cover)
        corner(halo, 28)
        local haloStroke = stroke(halo, C.White, 1, 2)
        local haloFade = make("UIGradient", {Transparency = NumberSequence.new(0, 1)}, haloStroke)
        TweenService:Create(haloFade, TweenInfo.new(.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), {Rotation = 360}):Play()

        local items = {}
        for _, child in ipairs(card:GetChildren()) do
            if child:IsA("GuiObject") and child ~= cover and child.Visible then
                local fades = {}
                local list = child:GetDescendants()
                table.insert(list, child)
                for _, o in ipairs(list) do
                    local props = {}
                    if o:IsA("GuiObject") then props.BackgroundTransparency = o.BackgroundTransparency end
                    if o:IsA("TextLabel") or o:IsA("TextButton") then props.TextTransparency = o.TextTransparency end
                    if o:IsA("ImageLabel") then props.ImageTransparency = o.ImageTransparency end
                    if o:IsA("UIStroke") then props.Transparency = o.Transparency end
                    if next(props) then
                        for name in pairs(props) do o[name] = 1 end
                        table.insert(fades, {o, props})
                    end
                end
                table.insert(items, {child, child.Position, fades})
                child.Position = child.Position + UDim2.fromOffset(0, 8)
            end
        end

        task.wait(.1)
        tween(card, {Size = UDim2.fromOffset(64, 64), Position = UDim2.new(from.X.Scale, x, from.Y.Scale, from.Y.Offset + 123)}, .28, sine, inOut)
        tween(cardCorner, {CornerRadius = UDim.new(0, 32)}, .28, sine, inOut)
        task.wait(.17)

        tween(mark, {Size = UDim2.fromOffset(40, 40), ImageTransparency = 0}, .26, Enum.EasingStyle.Back)
        tween(haloStroke, {Transparency = 0}, .15)
        task.wait(.13)

        tween(card, {Position = UDim2.new(.5, 0, 0, 10)}, .32, sine, inOut)
        task.wait(.24)

        tween(mark, {ImageTransparency = 1}, .12)
        tween(haloStroke, {Transparency = 1}, .12)
        tween(card, {Size = UDim2.fromOffset(320, 160), Position = UDim2.new(.5, 0, 0, 10)}, .36, quint)
        tween(cardCorner, {CornerRadius = UDim.new(0, 16)}, .36, quint)
        task.wait(.17)

        cover:Destroy()
        for i, item in ipairs(items) do
            task.delay((i - 1) * .045, function()
                tween(item[1], {Position = item[2]}, .26, quint)
                for _, f in ipairs(item[3]) do
                    tween(f[1], f[2], .26)
                end
            end)
        end
        task.wait(#items * .045 + .26)
    end

    return loader
end

task.spawn(function()
    local loader = createLoader()
    local found, info = detectGame()
    if info.Name == "Không rõ" and found then info.Name = found.Name end

    local okName, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId)))
    end)
    if okName and type(result) == "table" and result.data and result.data[1] then
        info.Name = result.data[1].sourceName or info.Name
    end

    info.Supported = found ~= nil
    Hub.Game = info
    statValues.Game.Text = info.Name
    loader.name(info.Name == "Không rõ" and "Unknown game" or info.Name)

    if not found then
        loader.state("Unsupported", C.Danger)
    elseif found.Updating then
        loader.state("Updating", C.Yellow)
    else
        loader.state("Supported", C.Green)
    end

    local jobs = {}
    if found and found.Modules then
        for index, entry in ipairs(found.Modules) do
            local file, title = entry[1], entry[2]
            table.insert(jobs, {label = file .. ".lua", get = function()
                local setup = assert(loadstring(fetchTab(found.Tabs .. file .. ".lua")))()
                assert(type(setup) == "function", "Module did not return a function")
                return function() setup(Hub:AddTab({Name = title, Order = index}), Ctx) end
            end})
        end
    else
        local paths = found and found.Tabs or UNIVERSAL_SCRIPT
        if type(paths) == "string" then paths = {paths} end
        for _, path in ipairs(paths or {}) do
            table.insert(jobs, {label = (path:match("[^/]+$") or path):gsub("%%20", " "), get = function()
                local fn = assert(loadstring(fetchTab(path)))
                return function()
                    local module = fn()
                    if type(module) == "function" then module(Hub) end
                end
            end})
        end
    end

    local total = #jobs
    local done = 0
    local logs = {}
    local broken = nil
    local pending = jobs

    local function record(label, err)
        table.insert(logs, "LPT Hub [" .. label .. "]: " .. tostring(err))
        warn(logs[#logs])
    end

    local function download(job)
        for try = 0, 3 do
            if try > 0 then
                loader.set("Retrying " .. try .. "/3...", C.Yellow)
                task.wait(1)
            end
            local ok, runner = pcall(job.get)
            if ok then return runner end
            record(job.label, runner)
        end
    end

    local function load()
        local failed = {}
        loader.errorButtons(false)
        for _, job in ipairs(pending) do
            if closed then return end
            loader.set("Loading: " .. job.label, C.White)
            local runner = download(job)
            if runner then
                local ok, err = pcall(runner)
                if not ok then
                    record(job.label, err)
                    broken = job.label
                end
                done = done + 1
                loader.progress(done / total)
            else
                table.insert(failed, job)
            end
        end
        pending = failed

        if #failed == 0 and not broken then
            loader.progress(1)
            loader.set("Done!", C.Green)
            task.wait(.6)
            loader.finish()
        else
            loader.set("Error: " .. (failed[1] and failed[1].label or broken), C.Danger)
            loader.errorButtons(true, #failed > 0)
        end
    end

    loader.copy.Activated:Connect(function()
        local copy = setclipboard or toclipboard
        local ok = copy and pcall(copy, table.concat(logs, "\n"))
        loader.copy.Text = ok and "Copied" or "Copy failed"
    end)
    loader.again.Activated:Connect(load)

    load()
end)

refreshTop()
