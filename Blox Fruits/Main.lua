local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local StarterGui = game:GetService("StarterGui")

local BASE_URL = "https://raw.githubusercontent.com/lyphucthien/LPT-Hub/refs/heads/main/Blox%20Fruits/ChucNang/"

local HttpService = game:GetService("HttpService")

local CONFIG_FOLDER = "LPT Hub"

local function ensureLPTFolder()
	if type(isfolder)~="function" or type(makefolder)~="function" then
		return false
	end

	local success,exists=pcall(function()
		return isfolder(CONFIG_FOLDER)
	end)

	if not success then
		return false
	end

	if not exists then
		pcall(function()
			makefolder(CONFIG_FOLDER)
		end)
	end

	local checkSuccess,folderExists=pcall(function()
		return isfolder(CONFIG_FOLDER)
	end)

	return checkSuccess and folderExists
end

ensureLPTFolder()

local function sanitizeFileName(name)
	return tostring(name or "Unknown")
		:gsub("[\\/:*?\"<>|]","_")
		:gsub("[\r\n]","")
		:gsub("%s+","_")
end

local playerName = sanitizeFileName(player.Name)
local safeGameName = "BloxFruits"
local CONFIG_FILE = CONFIG_FOLDER .."/" ..playerName .."-" ..safeGameName ..".json"

local DefaultConfig={
    FarmMethod = "Level Farm",
    FarmDistance = 300,
    IgnoreAttackKatakuri = false,
    HopFindKatakuri = false,
    AutoQuestKatakuriBoneTyrant = true,
    StartFarm = false,

	Island = false,
	Fruit = false,
	Player = false,

	WalkSpeed = 16,
	JumpPower = 50,
	ChangeWalkSpeed = false,
	ChangeJumpPower = false,
	WalkOnWater = false,

	WhiteScreen = false,
	BlackScreen = false,
	RemoveNotifications = false,
	AutoLoadScript = false,
	BoostFPS = false,

	WebhookURL = "",
	WebhookPing = "",
	WebhookPingEnabled = false,
	WebhookNotiProfile = false,
	WebhookStoreFruit = false,
	WebhookFindPrehistoricIsland = false,
	WebhookFindLeviathan = false,
	WebhookDestroyIDK = false,
	WebhookFindMirage = false,
	WebhookRarity = "Common"
}

local Config={}

local function deepCopy(tbl)
	local result = {}

	for key,value in pairs(tbl) do
		if type(value) == "table" then
			result[key] = deepCopy(value)
		else
			result[key] = value
		end
	end

	return result
end

Config = deepCopy(DefaultConfig)

local function loadConfig()

	ensureLPTFolder()

	if type(isfile) ~= "function" then
		return
	end

	local exists = 	false

	local checkSuccess,checkResult=pcall(function()
		return isfile(CONFIG_FILE)
	end)

	if checkSuccess then
		exists=checkResult
	end

	if not exists then
		return
	end

	local success,data=pcall(function()
		return readfile(CONFIG_FILE)
	end)

	if not success
		or type(data) ~= "string"
		or data == "" then

		return
	end

	local decodeSuccess,decoded=pcall(function()
		return HttpService:JSONDecode(data)
	end)

	if not decodeSuccess
		or type(decoded) ~= "table" then

		return
	end

	for key,value in pairs(decoded) do
		if type(key)=="string" and value~=nil then
			Config[key]=value
		end
	end
end

local saveQueued = false

local function saveConfig()

	if saveQueued then
		return
	end

	saveQueued=true

	task.delay(.1,function()

		saveQueued=false

		ensureLPTFolder()

		if type(writefile) ~= "function" then
			return
		end

		local success,json=pcall(function()
			return HttpService:JSONEncode(Config)
		end)

		if not success then
			warn("[LPT Hub] Config encode failed:",json)

			return
		end

		local writeSuccess,writeError=pcall(function()
			writefile(CONFIG_FILE,json)
		end)

		if not writeSuccess then
			warn("[LPT Hub] Config save failed:",writeError)
		end
	end)
end

loadConfig()

local oldGui=playerGui:FindFirstChild("LPTHub")
if oldGui then oldGui:Destroy() end

local COLORS = {
	Background=Color3.fromRGB(10,11,16),
	Surface=Color3.fromRGB(14,15,21),
	SurfaceLight=Color3.fromRGB(40,44,58),
	Card=Color3.fromRGB(34,38,50),
	CardHover=Color3.fromRGB(40,44,58),
	Accent=Color3.fromRGB(168,105,245),
	AccentB=Color3.fromRGB(236,72,153),
	Text=Color3.fromRGB(240,241,245),
	TextDim=Color3.fromRGB(150,157,170),
	Border=Color3.fromRGB(52,56,70),
	Success=Color3.fromRGB(74,222,128),
	Danger=Color3.fromRGB(255,92,108),
	Info=Color3.fromRGB(96,165,250)
}

local SIDEBAR_ACCENT = Color3.fromRGB(96,165,250)

local function tween(obj,props,time,style,direction)
	if not obj or not obj.Parent then return end

	local t = TweenService:Create(
		obj,
		TweenInfo.new(time or .18,style or Enum.EasingStyle.Quad,direction or Enum.EasingDirection.Out),
		props
	)

	t:Play()
	return t
end

local function gradient(obj,a,b,rotation)
	local g = Instance.new("UIGradient")
	g.Color = ColorSequence.new(a,b)
	g.Rotation = rotation or 45
	g.Parent = obj
	return g
end

local function createCorner(obj,radius)
	local c=Instance.new("UICorner")
	c.CornerRadius = UDim.new(0,radius or 10)
	c.Parent = obj
	return c
end

local function createStroke(obj,color,transparency,thickness)
	local s=Instance.new("UIStroke")
	s.Color=color or COLORS.Border
	s.Transparency=transparency or 0
	s.Thickness=thickness or 1
	s.Parent=obj
	return s
end

local function createLabel(parent,text,size,position,font,textSize,color,alignment)
	local label=Instance.new("TextLabel")
	label.Size=size
	label.Position=position
	label.BackgroundTransparency=1
	label.Text=text
	label.Font=font or Enum.Font.Gotham
	label.TextSize=textSize or 14
	label.TextColor3=color or COLORS.Text
	label.TextXAlignment=alignment or Enum.TextXAlignment.Left
	label.TextYAlignment=Enum.TextYAlignment.Center
	label.Parent=parent
	return label
end

local gui=Instance.new("ScreenGui")
gui.Name="LPTHub"
gui.ResetOnSpawn=false
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.DisplayOrder=2147483647
gui.Parent=playerGui

local main=Instance.new("Frame")
main.Name="MainWindow"
main.Size=UDim2.fromOffset(780,500)
main.Position=UDim2.new(.5,-390,.5,-250)
main.BackgroundColor3=COLORS.Background
main.BorderSizePixel=0
main.ClipsDescendants=true
main.Parent=gui

createCorner(main,8)

local mainStroke=createStroke(main,COLORS.Border,.1,2)
gradient(mainStroke,COLORS.Accent,COLORS.AccentB,45)

local topBar=Instance.new("Frame")
topBar.Name="TopBar"
topBar.Size=UDim2.new(1,0,0,38)
topBar.BackgroundColor3=COLORS.Surface
topBar.BorderSizePixel=0
topBar.Parent=main

createCorner(topBar,20)

local topMask=Instance.new("Frame")
topMask.Size=UDim2.new(1,0,0,20)
topMask.Position=UDim2.new(0,0,1,-20)
topMask.BackgroundColor3=COLORS.Surface
topMask.BorderSizePixel=0
topMask.Parent=topBar

local dot=Instance.new("Frame")
dot.Size=UDim2.fromOffset(8,8)
dot.Position=UDim2.new(0,20,.5,-4)
dot.BackgroundColor3=COLORS.Success
dot.BorderSizePixel=0
dot.ZIndex=2
dot.Parent=topBar

createCorner(dot,50)

local dotPulse=Instance.new("Frame")
dotPulse.Size=UDim2.fromOffset(8,8)
dotPulse.Position=UDim2.new(.5,-4,.5,-4)
dotPulse.BackgroundColor3=COLORS.Success
dotPulse.BackgroundTransparency=.3
dotPulse.BorderSizePixel=0
dotPulse.Parent=dot

createCorner(dotPulse,50)

task.spawn(function()
	while dotPulse.Parent do
		dotPulse.Size=UDim2.fromOffset(8,8)
		dotPulse.Position=UDim2.new(.5,-4,.5,-4)
		dotPulse.BackgroundTransparency=.3

		tween(dotPulse,{
			Size=UDim2.fromOffset(22,22),
			Position=UDim2.new(.5,-11,.5,-11),
			BackgroundTransparency=1},1.1)

		task.wait(1.1)
	end
end)

local title=createLabel(
	topBar,"LPT Hub",
	UDim2.fromOffset(105,38),UDim2.fromOffset(36,0),
	Enum.Font.GothamBold,18.5,COLORS.Text
)

gradient(title,COLORS.Accent,COLORS.AccentB,0)

local author=createLabel(
	topBar,"by Ly Phuc Thien",
	UDim2.fromOffset(170,38),UDim2.fromOffset(113,0),
	Enum.Font.Gotham,11,COLORS.TextDim
)

local separator=Instance.new("Frame")
separator.Size=UDim2.new(1,0,0,1)
separator.Position=UDim2.new(0,0,1,-1)
separator.BackgroundColor3=COLORS.Border
separator.BorderSizePixel=0
separator.Parent=topBar

local function topButton(name,x,text,size)
	local b = Instance.new("TextButton")
	b.Name = name
	b.Size=UDim2.fromOffset(30,26)
	b.Position=UDim2.new(1,x,.5,-13)
	b.BackgroundColor3=COLORS.SurfaceLight
	b.BackgroundTransparency=1
	b.BorderSizePixel=0
	b.Text=text
	b.TextColor3=COLORS.TextDim
	b.TextSize=size
	b.Font=Enum.Font.GothamMedium
	b.AutoButtonColor=false
	b.Parent = topBar

	createCorner(b,10)

	return b
end

local minimize=topButton("MinimizeButton",-110,"—",13)
local maximize=topButton("MaximizeButton",-76,"",0)
local close=topButton("CloseButton",-40,"×",17)

local maxIcon=Instance.new("Frame")
maxIcon.Size=UDim2.fromOffset(20,20)
maxIcon.Position=UDim2.new(.5,-10,.5,-10)
maxIcon.BackgroundTransparency=1
maxIcon.Parent=maximize

local normalIcon=Instance.new("Frame")
normalIcon.Size=UDim2.fromOffset(13,13)
normalIcon.Position=UDim2.new(.5,-6,.5,-6)
normalIcon.BackgroundTransparency=1
normalIcon.Parent=maxIcon

createCorner(normalIcon,3)

local normalStroke=createStroke(
	normalIcon,
	COLORS.TextDim,
	0,
	1.5
)

local restoreBack=Instance.new("Frame")
restoreBack.Size=UDim2.fromOffset(11,11)
restoreBack.Position=UDim2.fromOffset(6,2)
restoreBack.BackgroundTransparency=1
restoreBack.Visible=false
restoreBack.Parent=maxIcon

createCorner(restoreBack,2)

local restoreBackStroke=createStroke(
	restoreBack,
	COLORS.TextDim,
	0,
	1.5
)

local restoreFront=Instance.new("Frame")
restoreFront.Size=UDim2.fromOffset(11,11)
restoreFront.Position=UDim2.fromOffset(2,6)
restoreFront.BackgroundColor3=COLORS.Surface
restoreFront.BorderSizePixel=0
restoreFront.Visible=false
restoreFront.Parent=maxIcon

createCorner(restoreFront,2)

local restoreFrontStroke=createStroke(
	restoreFront,
	COLORS.TextDim,
	0,
	1.5
)

local function setupTopButton(button,color,bg)
	button.MouseEnter:Connect(function()
		tween(button,{
			TextColor3=color,
			BackgroundTransparency=0,
			BackgroundColor3=bg or COLORS.SurfaceLight
		},.15)
	end)

	button.MouseLeave:Connect(function()
		tween(button,{
			TextColor3=COLORS.TextDim,
			BackgroundTransparency=1
		},.15)
	end)
end

setupTopButton(minimize,COLORS.Text)
setupTopButton(close,Color3.new(1,1,1),COLORS.Danger)

maximize.MouseEnter:Connect(function()
	tween(maximize,{BackgroundTransparency=0},.15)
	tween(normalStroke,{Color=COLORS.Text},.15)
	tween(restoreBackStroke,{Color=COLORS.Text},.15)
	tween(restoreFrontStroke,{Color=COLORS.Text},.15)
end)

maximize.MouseLeave:Connect(function()
	tween(maximize,{BackgroundTransparency=1},.15)
	tween(normalStroke,{Color=COLORS.TextDim},.15)
	tween(restoreBackStroke,{Color=COLORS.TextDim},.15)
	tween(restoreFrontStroke,{Color=COLORS.TextDim},.15)
end)

local sidebar=Instance.new("Frame")
sidebar.Name="Sidebar"
sidebar.Size=UDim2.new(0,220,1,-38)
sidebar.Position=UDim2.fromOffset(0,38)
sidebar.BackgroundColor3=COLORS.Surface
sidebar.BorderSizePixel=0
sidebar.ClipsDescendants=true
sidebar.Parent=main

createCorner(sidebar,20)

local sidebarMask=Instance.new("Frame")
sidebarMask.Size=UDim2.new(1,0,0,20)
sidebarMask.BackgroundColor3=COLORS.Surface
sidebarMask.BorderSizePixel=0
sidebarMask.Parent=sidebar

local sideLine=Instance.new("Frame")
sideLine.Size=UDim2.new(0,1,1,0)
sideLine.Position=UDim2.new(1,-1,0,0)
sideLine.BackgroundColor3=COLORS.Border
sideLine.BorderSizePixel=0
sideLine.Parent=sidebar

local sidebarContainer=Instance.new("ScrollingFrame")
sidebarContainer.Name="SidebarButtons"
sidebarContainer.Size=UDim2.new(1,-2,1,-8)
sidebarContainer.Position=UDim2.fromOffset(0,4)
sidebarContainer.BackgroundTransparency=1
sidebarContainer.BorderSizePixel=0
sidebarContainer.ScrollBarThickness=3
sidebarContainer.ScrollBarImageColor3=SIDEBAR_ACCENT
sidebarContainer.ScrollBarImageTransparency=.2
sidebarContainer.CanvasSize=UDim2.fromOffset(0,0)
sidebarContainer.Parent=sidebar

local content=Instance.new("Frame")
content.Name="Content"
content.Size=UDim2.new(1,-220,1,-38)
content.Position=UDim2.fromOffset(220,38)
content.BackgroundTransparency=1
content.Parent=main

local pages={}

local function createRightShopButton(parent, callback)
    local button = Instance.new("TextButton")
    button.Name = "RightShopButton"
    button.Size = UDim2.fromOffset(20, 20)
    button.Position = UDim2.new(1, -36, 0.5, -10)
    button.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    button.BorderSizePixel = 0
    button.Text = ""
    button.AutoButtonColor = false
    button.ZIndex = 10
    button.Parent = parent

    createCorner(button, 4)

    local stroke = Instance.new("UIStroke")
    stroke.Color = SIDEBAR_ACCENT
    stroke.Thickness = 2
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    stroke.Parent = button

    button.MouseEnter:Connect(function()
        tween(stroke, {Thickness = 2.6}, 0.12)
    end)

    button.MouseLeave:Connect(function()
        tween(stroke, {Thickness = 2}, 0.12)
    end)

    button.MouseButton1Click:Connect(function()
        if callback then
            callback()
        end
    end)

    return button
end

local function createToggleUI(parent,default,callback)

	local toggleFrame=Instance.new("Frame")
	toggleFrame.Name="ToggleButton"
	toggleFrame.Size=UDim2.fromOffset(20,20)
	toggleFrame.Position=UDim2.new(1,-36,.5,-10)
	toggleFrame.BackgroundColor3=Color3.fromRGB(20,20,25)
	toggleFrame.BorderSizePixel=0
	toggleFrame.Parent=parent

	createCorner(toggleFrame,4)

	local stroke=Instance.new("UIStroke")
	stroke.Color=SIDEBAR_ACCENT
	stroke.Thickness=2
	stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	stroke.Parent=toggleFrame

	local fill=Instance.new("Frame")
	fill.Name="Fill"
	fill.AnchorPoint=Vector2.new(.5,.5)
	fill.Position=UDim2.new(.5,0,.5,0)
	fill.Size=UDim2.fromOffset(0,0)
	fill.BackgroundColor3=SIDEBAR_ACCENT
	fill.BorderSizePixel=0
	fill.ZIndex=2
	fill.Parent=toggleFrame

	createCorner(fill,2)

	local clickButton=Instance.new("TextButton")
	clickButton.Name="ClickButton"
	clickButton.Size=UDim2.fromScale(1,1)
	clickButton.BackgroundTransparency=1
	clickButton.BorderSizePixel=0
	clickButton.AutoButtonColor=false
	clickButton.Text=""
	clickButton.ZIndex=3
	clickButton.Parent=toggleFrame

	local enabled=default==true

	local function updateVisual()

		local goalSize=
			enabled
			and UDim2.new(1,-4,1,-4)
			or UDim2.fromOffset(0,0)

		tween(
			fill,
			{Size=goalSize},
			.18,
			Enum.EasingStyle.Quad
		)

	end

	local function setEnabled(value,fire)

		enabled=value==true

		updateVisual()

		if fire~=false and callback then
			callback(enabled)
		end

	end

	clickButton.MouseButton1Click:Connect(function()

		setEnabled(
			not enabled,
			true
		)

	end)

	clickButton.MouseEnter:Connect(function()

		tween(
			stroke,
			{Thickness=2.6},
			.12
		)

	end)

	clickButton.MouseLeave:Connect(function()

		tween(
			stroke,
			{Thickness=2},
			.12
		)

	end)

	setEnabled(enabled,false)

	return setEnabled
end

local GFlags={}
local Connections={}
local CloseHandlers={}
local ModuleCache={}
local TabBuilders={}

local function track(connection)
	table.insert(Connections,connection)
	return connection
end

local function setGlobal(name,value)
	_G[name]=value
	GFlags[name]=true
end

local function notify(text,duration)
	pcall(function()
		StarterGui:SetCore("SendNotification",{
			Title="LPT Hub",
			Text=tostring(text),
			Duration=duration or 4
		})
	end)
end

local function fetchChunk(name)
	local source=game:HttpGet(BASE_URL..name..".lua")
	local chunk,err=loadstring(source)

	if type(chunk)~="function" then
		error(err or "loadstring failed")
	end

	return chunk()
end

local function waitModule(name,timeout)
	local deadline=os.clock()+(timeout or 20)

	while not ModuleCache[name] and os.clock()<deadline do
		task.wait(0.1)
	end

	return ModuleCache[name]
end

local Ctx={
	Config=Config,
	Save=saveConfig,
	Provide=function(name,module)
		ModuleCache[name]=module
	end,
	Wait=waitModule,
	Notify=notify,
	Colors=COLORS,
	Track=track,
	SetGlobal=setGlobal,
	OnClose=function(callback)
		table.insert(CloseHandlers,callback)
	end
}

local function roundValue(value,step)
	step=step or 1
	local snapped=math.floor(value/step+.5)*step
	return math.floor(snapped*1000+.5)/1000
end

local function safeCall(callback,...)
	if type(callback)~="function" then
		return
	end

	local ok,err=pcall(callback,...)

	if not ok then
		warn("[LPT Hub] "..tostring(err))
	end
end

local function createPage(name,titleText)
	local page=Instance.new("ScrollingFrame")
	page.Name=name
	page.Size=UDim2.fromScale(1,1)
	page.BackgroundTransparency=1
	page.BorderSizePixel=0
	page.ScrollBarThickness=3
	page.ScrollBarImageColor3=SIDEBAR_ACCENT
	page.ScrollBarImageTransparency=.2
	page.CanvasSize=UDim2.fromOffset(0,0)
	page.AutomaticCanvasSize=Enum.AutomaticSize.Y
	page.Visible=false
	page.Parent=content

	local layout=Instance.new("UIListLayout")
	layout.SortOrder=Enum.SortOrder.LayoutOrder
	layout.Padding=UDim.new(0,8)
	layout.Parent=page

	local padding=Instance.new("UIPadding")
	padding.PaddingLeft=UDim.new(0,28)
	padding.PaddingRight=UDim.new(0,28)
	padding.PaddingTop=UDim.new(0,10)
	padding.PaddingBottom=UDim.new(0,28)
	padding.Parent=page

	pages[name]=page

	local order=0

	local function nextOrder()
		order=order+1
		return order
	end

	local api={Page=page}

	local function newFrame(height,transparent)
		local frame=Instance.new("Frame")
		frame.Size=UDim2.new(1,0,0,height)
		frame.BackgroundColor3=COLORS.Card
		frame.BackgroundTransparency=transparent and 1 or 0
		frame.BorderSizePixel=0
		frame.LayoutOrder=nextOrder()
		frame.Parent=page
		return frame
	end

	local function newCard(height,text)
		local frame=newFrame(height)

		createCorner(frame,10)
		createStroke(frame,COLORS.Border,.15,1)

		local label=nil

		if text then
			label=createLabel(
				frame,text,
				UDim2.new(1,-64,1,0),UDim2.fromOffset(16,0),
				Enum.Font.GothamMedium,13,COLORS.Text
			)
			label.TextWrapped=true
		end

		frame.MouseEnter:Connect(function()
			tween(frame,{BackgroundColor3=COLORS.CardHover},.15)
		end)

		frame.MouseLeave:Connect(function()
			tween(frame,{BackgroundColor3=COLORS.Card},.15)
		end)

		return frame,label
	end

	local function bindKey(options,fallback)
		local key=options.Key or options.G
		local value=options.Default

		if value==nil then
			value=fallback
		end

		if key then
			if Config[key]==nil then
				Config[key]=value
			end

			value=Config[key]
		end

		return key,value
	end

	local function publish(options,key,value)
		if key then
			Config[key]=value
			saveConfig()
		end

		if options.G then
			setGlobal(options.G,value)
		end

		safeCall(options.Callback,value)
	end

	local function applyInitial(options,key,value)
		if key then
			task.defer(function()
				if options.G then
					setGlobal(options.G,value)
				end

				safeCall(options.Callback,value)
			end)
		end
	end

	function api:Title(text)
		local label=createLabel(
			page,text,
			UDim2.new(1,0,0,32),UDim2.new(),
			Enum.Font.GothamBold,20,COLORS.Text
		)
		label.LayoutOrder=nextOrder()
		return label
	end

	function api:Section(text)
		local frame=newFrame(42,true)

		createLabel(
			frame,text,
			UDim2.new(1,0,0,30),UDim2.fromOffset(0,6),
			Enum.Font.GothamBold,18,COLORS.Text,
			Enum.TextXAlignment.Center
		)

		local line=Instance.new("Frame")
		line.Size=UDim2.new(1,0,0,1)
		line.Position=UDim2.new(0,0,1,-1)
		line.BackgroundColor3=COLORS.Border
		line.BorderSizePixel=0
		line.Parent=frame

		return frame
	end

	function api:Paragraph(options)
		options=options or {}

		local frame=Instance.new("Frame")
		frame.Size=UDim2.new(1,0,0,44)
		frame.AutomaticSize=Enum.AutomaticSize.Y
		frame.BackgroundColor3=COLORS.Card
		frame.BorderSizePixel=0
		frame.LayoutOrder=nextOrder()
		frame.Parent=page

		createCorner(frame,10)
		createStroke(frame,COLORS.Border,.15,1)

		local padding2=Instance.new("UIPadding")
		padding2.PaddingLeft=UDim.new(0,16)
		padding2.PaddingRight=UDim.new(0,16)
		padding2.PaddingTop=UDim.new(0,8)
		padding2.PaddingBottom=UDim.new(0,8)
		padding2.Parent=frame

		local list=Instance.new("UIListLayout")
		list.SortOrder=Enum.SortOrder.LayoutOrder
		list.Padding=UDim.new(0,2)
		list.Parent=frame

		local titleLabel=createLabel(
			frame,tostring(options.Name or ""),
			UDim2.new(1,0,0,18),UDim2.new(),
			Enum.Font.GothamMedium,13,COLORS.Text
		)
		titleLabel.LayoutOrder=1

		local bodyLabel=createLabel(
			frame,tostring(options.Content or ""),
			UDim2.new(1,0,0,0),UDim2.new(),
			Enum.Font.Gotham,12,COLORS.TextDim
		)
		bodyLabel.AutomaticSize=Enum.AutomaticSize.Y
		bodyLabel.TextWrapped=true
		bodyLabel.TextYAlignment=Enum.TextYAlignment.Top
		bodyLabel.LayoutOrder=2
		bodyLabel.Visible=options.Content~=nil

		local object={Frame=frame}

		function object:Set(text)
			bodyLabel.Visible=true
			bodyLabel.Text=tostring(text)
		end

		object.SetDesc=object.Set

		function object:SetTitle(text)
			titleLabel.Text=tostring(text)
		end

		function object:Destroy()
			frame:Destroy()
		end

		return object
	end

	function api:Toggle(options)
		local key,value=bindKey(options,false)
		local hasDesc=options.Desc~=nil
		local card,label=newCard(hasDesc and 56 or 44,options.Name)

		if hasDesc then
			label.Size=UDim2.new(1,-64,0,22)
			label.Position=UDim2.fromOffset(16,8)

			local desc=createLabel(
				card,options.Desc,
				UDim2.new(1,-64,0,18),UDim2.fromOffset(16,30),
				Enum.Font.Gotham,11,COLORS.TextDim
			)
			desc.TextWrapped=true
		end

		local setEnabled=createToggleUI(card,value==true,function(enabled)
			publish(options,key,enabled)
		end)

		applyInitial(options,key,value==true)

		local object={}

		function object:Set(newValue,fire)
			setEnabled(newValue==true,fire~=false)
		end

		return object
	end

	function api:Button(options)
		local card=newCard(44,options.Name)

		local function run()
			safeCall(options.Callback)
		end

		createRightShopButton(card,run)

		local area=Instance.new("TextButton")
		area.Size=UDim2.new(1,-60,1,0)
		area.BackgroundTransparency=1
		area.BorderSizePixel=0
		area.Text=""
		area.AutoButtonColor=false
		area.ZIndex=5
		area.Parent=card
		area.MouseButton1Click:Connect(run)

		return card
	end

	function api:Input(options)
		local key,value=bindKey(options,"")
		local card=newCard(62)

		createLabel(
			card,options.Name,
			UDim2.new(1,-32,0,20),UDim2.fromOffset(16,5),
			Enum.Font.GothamMedium,13,COLORS.Text
		)

		local input=Instance.new("TextBox")
		input.Size=UDim2.new(1,-32,0,26)
		input.Position=UDim2.fromOffset(16,28)
		input.BackgroundColor3=Color3.fromRGB(29,30,38)
		input.BorderSizePixel=0
		input.Text=tostring(value or "")
		input.PlaceholderText=options.Placeholder or "Nhập tại đây"
		input.PlaceholderColor3=COLORS.TextDim
		input.TextColor3=COLORS.Text
		input.TextSize=12
		input.Font=Enum.Font.Gotham
		input.ClearTextOnFocus=false
		input.TextXAlignment=Enum.TextXAlignment.Left
		input.Parent=card

		createCorner(input,6)
		createStroke(input,COLORS.Border,.3,1)

		input.FocusLost:Connect(function()
			publish(options,key,input.Text)
		end)

		applyInitial(options,key,tostring(value or ""))

		local object={}

		function object:Set(text)
			input.Text=tostring(text)
		end

		return object
	end

	function api:Slider(options)
		local minValue=options.Min or 0
		local maxValue=options.Max or 100
		local step=options.Step or 1
		local key,value=bindKey(options,minValue)
		value=math.clamp(tonumber(value) or minValue,minValue,maxValue)

		local card=newCard(70)

		createLabel(
			card,options.Name,
			UDim2.new(1,-100,0,22),UDim2.fromOffset(16,6),
			Enum.Font.GothamMedium,13,COLORS.Text
		)

		local valueBox=Instance.new("TextBox")
		valueBox.Size=UDim2.fromOffset(64,24)
		valueBox.Position=UDim2.new(1,-80,0,6)
		valueBox.BackgroundColor3=Color3.fromRGB(29,30,38)
		valueBox.BorderSizePixel=0
		valueBox.Text=tostring(value)
		valueBox.TextColor3=COLORS.Text
		valueBox.TextSize=12
		valueBox.Font=Enum.Font.GothamBold
		valueBox.ClearTextOnFocus=false
		valueBox.TextXAlignment=Enum.TextXAlignment.Center
		valueBox.Parent=card

		createCorner(valueBox,7)
		createStroke(valueBox,COLORS.Border,.25,1)

		local slider=Instance.new("Frame")
		slider.Size=UDim2.new(1,-32,0,6)
		slider.Position=UDim2.fromOffset(16,48)
		slider.BackgroundColor3=Color3.fromRGB(24,26,34)
		slider.BorderSizePixel=0
		slider.Parent=card

		createCorner(slider,20)

		local fill=Instance.new("Frame")
		fill.Size=UDim2.fromScale(0,1)
		fill.BackgroundColor3=SIDEBAR_ACCENT
		fill.BorderSizePixel=0
		fill.Parent=slider

		createCorner(fill,20)

		local knob=Instance.new("Frame")
		knob.Size=UDim2.fromOffset(12,12)
		knob.AnchorPoint=Vector2.new(.5,.5)
		knob.Position=UDim2.new(0,0,.5,0)
		knob.BackgroundColor3=SIDEBAR_ACCENT
		knob.BorderSizePixel=0
		knob.Parent=slider

		createCorner(knob,50)

		local dragButton=Instance.new("TextButton")
		dragButton.Size=UDim2.new(1,20,1,20)
		dragButton.Position=UDim2.fromOffset(-10,-10)
		dragButton.BackgroundTransparency=1
		dragButton.BorderSizePixel=0
		dragButton.Text=""
		dragButton.AutoButtonColor=false
		dragButton.Parent=slider

		local dragging=false

		local function updateVisual()
			local alpha=0

			if maxValue>minValue then
				alpha=math.clamp((value-minValue)/(maxValue-minValue),0,1)
			end

			fill.Size=UDim2.new(alpha,0,1,0)
			knob.Position=UDim2.new(alpha,0,.5,0)
			valueBox.Text=tostring(value)
		end

		local function setValue(newValue,fire)
			newValue=tonumber(newValue)

			if not newValue then
				updateVisual()
				return
			end

			value=roundValue(math.clamp(newValue,minValue,maxValue),step)
			updateVisual()

			if fire~=false then
				publish(options,key,value)
			end
		end

		local function setFromX(x)
			local width=slider.AbsoluteSize.X

			if width<=0 then
				return
			end

			local alpha=math.clamp((x-slider.AbsolutePosition.X)/width,0,1)
			setValue(minValue+(maxValue-minValue)*alpha,true)
		end

		dragButton.InputBegan:Connect(function(input)
			if input.UserInputType==Enum.UserInputType.MouseButton1
				or input.UserInputType==Enum.UserInputType.Touch then

				dragging=true
				setFromX(input.Position.X)
			end
		end)

		dragButton.InputEnded:Connect(function(input)
			if input.UserInputType==Enum.UserInputType.MouseButton1
				or input.UserInputType==Enum.UserInputType.Touch then

				dragging=false
			end
		end)

		track(UserInputService.InputChanged:Connect(function(input)
			if not dragging then
				return
			end

			if input.UserInputType==Enum.UserInputType.MouseMovement
				or input.UserInputType==Enum.UserInputType.Touch then

				setFromX(input.Position.X)
			end
		end))

		valueBox.FocusLost:Connect(function()
			setValue(valueBox.Text,true)
		end)

		updateVisual()
		applyInitial(options,key,value)

		local object={}

		function object:Set(newValue,fire)
			setValue(newValue,fire)
		end

		function object:Get()
			return value
		end

		return object
	end

	function api:Dropdown(options)
		local multi=options.Multi==true
		local list=options.Options or {}
		local fallback=multi and {} or list[1]
		local key,value=bindKey(options,fallback)

		if multi then
			if type(value)~="table" then
				value={}
			end
		elseif type(value)=="table" then
			value=value[1]
		end

		local holder=Instance.new("Frame")
		holder.Size=UDim2.new(1,0,0,44)
		holder.AutomaticSize=Enum.AutomaticSize.Y
		holder.BackgroundColor3=COLORS.Card
		holder.BorderSizePixel=0
		holder.ClipsDescendants=true
		holder.LayoutOrder=nextOrder()
		holder.Parent=page

		createCorner(holder,10)
		createStroke(holder,COLORS.Border,.15,1)

		local holderLayout=Instance.new("UIListLayout")
		holderLayout.SortOrder=Enum.SortOrder.LayoutOrder
		holderLayout.Parent=holder

		local header=Instance.new("TextButton")
		header.Size=UDim2.new(1,0,0,44)
		header.BackgroundTransparency=1
		header.BorderSizePixel=0
		header.Text=""
		header.AutoButtonColor=false
		header.LayoutOrder=1
		header.Parent=holder

		local headerLabel=createLabel(
			header,"",
			UDim2.new(1,-64,1,0),UDim2.fromOffset(16,0),
			Enum.Font.GothamMedium,13,COLORS.Text
		)
		headerLabel.TextTruncate=Enum.TextTruncate.AtEnd

		local arrow=createLabel(
			header,"›",
			UDim2.fromOffset(24,44),UDim2.new(1,-40,0,0),
			Enum.Font.GothamBold,20,COLORS.Text,
			Enum.TextXAlignment.Center
		)

		local optionHolder=Instance.new("Frame")
		optionHolder.Size=UDim2.new(1,0,0,0)
		optionHolder.AutomaticSize=Enum.AutomaticSize.Y
		optionHolder.BackgroundTransparency=1
		optionHolder.BorderSizePixel=0
		optionHolder.Visible=false
		optionHolder.LayoutOrder=2
		optionHolder.Parent=holder

		local optionLayout=Instance.new("UIListLayout")
		optionLayout.SortOrder=Enum.SortOrder.LayoutOrder
		optionLayout.Parent=optionHolder

		local optionButtons={}

		local function isSelected(name)
			if multi then
				return table.find(value,name)~=nil
			end

			return value==name
		end

		local function refreshText()
			local shown

			if multi then
				shown=#value>0 and table.concat(value,", ") or "Chưa chọn"
			else
				shown=tostring(value or "Chưa chọn")
			end

			headerLabel.Text=tostring(options.Name)..": "..shown

			for name,button in pairs(optionButtons) do
				button.TextColor3=isSelected(name) and COLORS.Text or COLORS.TextDim
			end
		end

		local function choose(name)
			if multi then
				local index=table.find(value,name)

				if index then
					table.remove(value,index)
				else
					table.insert(value,name)
				end
			else
				value=name
				optionHolder.Visible=false
				arrow.Rotation=0
			end

			refreshText()
			publish(options,key,value)
		end

		local function rebuild(newList)
			list=newList or {}

			for _,button in pairs(optionButtons) do
				button:Destroy()
			end

			table.clear(optionButtons)

			for index,name in ipairs(list) do
				local button=Instance.new("TextButton")
				button.Size=UDim2.new(1,0,0,30)
				button.BackgroundTransparency=1
				button.BorderSizePixel=0
				button.Text=tostring(name)
				button.TextSize=12
				button.Font=Enum.Font.GothamMedium
				button.TextXAlignment=Enum.TextXAlignment.Left
				button.AutoButtonColor=false
				button.LayoutOrder=index
				button.Parent=optionHolder

				local pad=Instance.new("UIPadding")
				pad.PaddingLeft=UDim.new(0,28)
				pad.Parent=button

				button.MouseEnter:Connect(function()
					tween(button,{BackgroundTransparency=.7,BackgroundColor3=COLORS.SurfaceLight},.1)
				end)

				button.MouseLeave:Connect(function()
					tween(button,{BackgroundTransparency=1},.1)
				end)

				button.MouseButton1Click:Connect(function()
					choose(name)
				end)

				optionButtons[name]=button
			end

			refreshText()
		end

		header.MouseButton1Click:Connect(function()
			optionHolder.Visible=not optionHolder.Visible
			arrow.Rotation=optionHolder.Visible and 90 or 0
		end)

		rebuild(list)
		applyInitial(options,key,value)

		local object={}

		function object:SetOptions(newList)
			rebuild(newList)
		end

		function object:Set(newValue,fire)
			value=newValue
			refreshText()

			if fire~=false then
				publish(options,key,value)
			end
		end

		function object:Get()
			return value
		end

		return object
	end

	return api
end

local Loading={}

local function showTabError(api,message)
	api:Paragraph({
		Name="Không tải được tab này",
		Content=tostring(message)
	})
end

local function buildTab(tab)
	local api=Loading[tab.id]
	local placeholder=api:Paragraph({Name="Đang tải...",Content=tab.title})

	local ok,builder=pcall(fetchChunk,tab.file)

	placeholder:Destroy()

	if not ok or type(builder)~="function" then
		warn("[LPT Hub] Failed to load "..tab.file..": ",builder)
		showTabError(api,builder)
		return
	end

	TabBuilders[tab.id]=builder

	local built,err=pcall(builder,api,Ctx)

	if not built then
		warn("[LPT Hub] Failed to build "..tab.file..": ",err)
		showTabError(api,err)
	end
end

local TABS={
	{id="CuaHang",title="Cửa hàng",file="CuaHang"},
	{id="TrangThai",title="Trạng thái và máy chủ",file="TrangThai"},
	{id="NhanVat",title="Nhân vật",file="NhanVat"},
	{id="CaiDatFarm",title="Cài đặt farm",file="CaiDatFarm"},
	{id="KyNang",title="Chọn và giữ kỹ năng",file="KyNang"},
	{id="Farm",title="Farm",file="Farm"},
	{id="FarmKetHop",title="Farm kết hợp",file="FarmKetHop"},
	{id="FarmKhac",title="Farm khác",file="FarmKhac"},
	{id="TraiRaid",title="Trái, Raid và Dungeon",file="TraiRaid"},
	{id="SuKienBien",title="Sự kiện biển",file="SuKienBien"},
	{id="NangCapToc",title="Nâng cấp tộc",file="NangCapToc"},
	{id="VatPham",title="Lấy và nâng cấp vật phẩm",file="VatPham"},
	{id="NuiLua",title="Sự kiện núi lửa",file="NuiLua"},
	{id="ESP",title="ESP",file="ESP"},
	{id="PvP",title="PvP",file="PvP"},
	{id="Webhook",title="Tab Webhook",file="Webhook"},
	{id="CaiDat",title="Cài đặt",file="CaiDat"}
}

local BUTTON_HEIGHT=38
local BUTTON_STEP=44

local sidebarButtons={}
local currentPage=nil
local indicator=nil

local function selectPage(name)
	if not pages[name] then return end
	if currentPage==name then return end

	for pageName,page in pairs(pages) do
		page.Visible=pageName==name
	end

	for pageName,data in pairs(sidebarButtons) do
		local active=pageName==name

		tween(data.button,{
			BackgroundTransparency=active and .12 or 1
		},.16)

		tween(data.label,{
			TextColor3=active and COLORS.Text or COLORS.TextDim
		},.16)
	end

	local data=sidebarButtons[name]

	if data then
		local targetY=data.button.Position.Y.Offset+8

		if not indicator then
			indicator=Instance.new("Frame")
			indicator.Name="ActiveIndicator"
			indicator.Size=UDim2.fromOffset(4,22)
			indicator.Position=UDim2.fromOffset(12,targetY)
			indicator.BackgroundColor3=SIDEBAR_ACCENT
			indicator.BorderSizePixel=0
			indicator.ZIndex=20
			indicator.Parent=sidebarContainer

			createCorner(indicator,50)
		else
			tween(indicator,{Position=UDim2.fromOffset(12,targetY)},.28,Enum.EasingStyle.Quint)
		end
	end

	currentPage=name
end

local function createSidebarButton(tab,order)
	local button=Instance.new("TextButton")
	button.Name=tab.id.."Button"
	button.Size=UDim2.new(1,-24,0,BUTTON_HEIGHT)
	button.Position=UDim2.fromOffset(12,8+(order-1)*BUTTON_STEP)
	button.BackgroundColor3=COLORS.SurfaceLight
	button.BackgroundTransparency=1
	button.BorderSizePixel=0
	button.Text=""
	button.AutoButtonColor=false
	button.ZIndex=5
	button.Parent=sidebarContainer

	createCorner(button,7)

	local label=createLabel(
		button,tab.title,
		UDim2.new(1,-32,1,0),UDim2.fromOffset(18,0),
		Enum.Font.GothamBold,13,COLORS.TextDim
	)

	label.ZIndex=6
	label.TextTruncate=Enum.TextTruncate.AtEnd

	sidebarButtons[tab.id]={button=button,label=label}

	button.MouseEnter:Connect(function()
		if currentPage~=tab.id then
			tween(button,{BackgroundTransparency=.72},.15)
			tween(label,{TextColor3=COLORS.Text},.15)
		end
	end)

	button.MouseLeave:Connect(function()
		if currentPage~=tab.id then
			tween(button,{BackgroundTransparency=1},.15)
			tween(label,{TextColor3=COLORS.TextDim},.15)
		end
	end)

	button.MouseButton1Click:Connect(function()
		selectPage(tab.id)
	end)
end

sidebarContainer.CanvasSize=UDim2.fromOffset(0,16+#TABS*BUTTON_STEP)

for order,tab in ipairs(TABS) do
	local api=createPage(tab.id,tab.title)
	api:Title(tab.title)
	Loading[tab.id]=api
	createSidebarButton(tab,order)
end

selectPage(TABS[1].id)

local maximized=false
local minimized=false
local minimizedHover=false

local normalSize=UDim2.fromOffset(780,500)
local normalPosition=UDim2.new(.5,-390,.5,-250)

local maximizedSize=UDim2.new(1,-40,1,-40)
local maximizedPosition=UDim2.fromOffset(20,20)

local minimizedSize=UDim2.fromOffset(300,38)
local minimizedPosition=UDim2.new(.5,-150,-.060,15)

local savedSize=nil
local savedPosition=nil

local function updateButtons()
	if not minimized then
		minimize.Visible=true
		maximize.Visible=true
		close.Visible=true

		minimize.Active=true
		maximize.Active=true
		close.Active=true

		close.BackgroundTransparency=1
		close.TextTransparency=0

		normalIcon.Visible=not maximized
		restoreBack.Visible=maximized
		restoreFront.Visible=maximized
		return
	end

	minimize.Visible=false
	maximize.Visible=false
	close.Visible=true

	minimize.Active=false
	maximize.Active=false

	normalIcon.Visible=false
	restoreBack.Visible=false
	restoreFront.Visible=false

	close.Active=minimizedHover
	close.BackgroundTransparency=minimizedHover and 0 or 1
	close.TextTransparency=minimizedHover and 0 or 1
end

local function restoreMinimized()
	if not minimized then return end

	minimized=false
	minimizedHover=false

	sidebar.Visible=true
	content.Visible=true
	author.Visible=true

	local size=savedSize or (maximized and maximizedSize or normalSize)
	local position=savedPosition or (maximized and maximizedPosition or normalPosition)

	updateButtons()

	tween(main,{
		Size=size,
		Position=position
	},.28,Enum.EasingStyle.Quint)
end

maximize.MouseButton1Click:Connect(function()
	if minimized then
		restoreMinimized()
		task.wait(.28)
	end

	maximized=not maximized

	if maximized then
		tween(main,{Size=maximizedSize,Position=maximizedPosition},.25,Enum.EasingStyle.Quint)
	else
		tween(main,{Size=normalSize,Position=normalPosition},.25,Enum.EasingStyle.Quint)
	end

	updateButtons()
end)

minimize.MouseButton1Click:Connect(function()
	if minimized then
		restoreMinimized()
		return
	end

	savedSize=main.Size
	savedPosition=main.Position

	minimized=true
	minimizedHover=false

	sidebar.Visible=false
	content.Visible=false
	author.Visible=false

	updateButtons()

	tween(main,{Size=minimizedSize,Position=minimizedPosition},.28,Enum.EasingStyle.Quint)
end)

topBar.MouseEnter:Connect(function()
	if not minimized then return end

	minimizedHover=true
	updateButtons()
end)

topBar.MouseLeave:Connect(function()
	if not minimized then return end

	minimizedHover=false
	updateButtons()
end)

topBar.InputBegan:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1 and minimized then
		restoreMinimized()
	end
end)

local dragging=false
local dragStart=nil
local startPosition=nil

topBar.InputBegan:Connect(function(input)
	if minimized then return end

	if input.UserInputType==Enum.UserInputType.MouseButton1
		or input.UserInputType==Enum.UserInputType.Touch then

		dragging=true
		dragStart=input.Position
		startPosition=main.Position
	end
end)

topBar.InputEnded:Connect(function(input)
	if input.UserInputType==Enum.UserInputType.MouseButton1
		or input.UserInputType==Enum.UserInputType.Touch then

		dragging=false
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging or minimized then return end

	if input.UserInputType~=Enum.UserInputType.MouseMovement
		and input.UserInputType~=Enum.UserInputType.Touch then

		return
	end

	if not dragStart or not startPosition then return end

	local delta=input.Position-dragStart

	main.Position=UDim2.new(
		startPosition.X.Scale,
		startPosition.X.Offset+delta.X,
		startPosition.Y.Scale,
		startPosition.Y.Offset+delta.Y
	)
end)

close.MouseButton1Click:Connect(function()

	saveConfig()

	for _,callback in ipairs(CloseHandlers) do
		pcall(callback)
	end

	for _,connection in ipairs(Connections) do
		pcall(function()
			connection:Disconnect()
		end)
	end

	for _,module in pairs(ModuleCache) do
		if type(module)=="table" and type(module.Destroy)=="function" then
			pcall(function()
				module:Destroy()
			end)
		end
	end

	for name in pairs(GFlags) do
		_G[name]=nil
	end

	if gui and gui.Parent then
		gui:Destroy()
	end
end)

for index,tab in ipairs(TABS) do
	task.spawn(function()
		task.wait((index-1)*0.08)
		buildTab(tab)
	end)
end
