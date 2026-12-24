local ServerModule=(function()
	local Players=game:GetService("Players")
	local TeleportService=game:GetService("TeleportService")
	local HttpService=game:GetService("HttpService")

	local player=Players.LocalPlayer

	local Server={}

	local visited={}

	local function fetchPage(sortOrder,cursor)
		local url="https://games.roblox.com/v1/games/"..tostring(game.PlaceId)
			.."/servers/Public?sortOrder="..sortOrder.."&excludeFullGames=true&limit=100"

		if cursor and cursor~="" then
			url=url.."&cursor="..HttpService:UrlEncode(cursor)
		end

		local ok,result=pcall(function()
			return HttpService:JSONDecode(game:HttpGet(url))
		end)

		if ok and type(result)=="table" and type(result.data)=="table" then
			return result
		end

		return nil
	end

	local function usable(serverInfo)
		if type(serverInfo)~="table" or not serverInfo.id then
			return false
		end

		if tostring(serverInfo.id)==tostring(game.JobId) then
			return false
		end

		if visited[serverInfo.id] then
			return false
		end

		local playing=tonumber(serverInfo.playing) or 0
		local maxPlayers=tonumber(serverInfo.maxPlayers) or 12

		return playing<maxPlayers
	end

	local function pick(sortOrder,pages,better)
		local cursor=nil
		local best=nil

		for _=1,pages do
			local page=fetchPage(sortOrder,cursor)

			if not page then
				break
			end

			for _,serverInfo in ipairs(page.data) do
				if usable(serverInfo) then
					if not better then
						return serverInfo
					end

					if not best or better(serverInfo,best) then
						best=serverInfo
					end
				end
			end

			cursor=page.nextPageCursor

			if not cursor then
				break
			end
		end

		return best
	end

	local function teleportTo(serverInfo)
		if not serverInfo then
			return false
		end

		visited[serverInfo.id]=true

		local ok=pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId,serverInfo.id,player)
		end)

		return ok
	end

	function Server:Rejoin()
		return pcall(function()
			TeleportService:Teleport(game.PlaceId,player)
		end)
	end

	function Server:Hop()
		local serverInfo=pick("Desc",3,nil)

		if not serverInfo then
			visited={}
			serverInfo=pick("Desc",3,nil)
		end

		return teleportTo(serverInfo)
	end

	function Server:HopLowest()
		local serverInfo=pick("Asc",1,nil)

		if not serverInfo then
			visited={}
			serverInfo=pick("Asc",1,nil)
		end

		return teleportTo(serverInfo)
	end

	function Server:HopBestPing()
		local serverInfo=pick("Asc",2,function(a,b)
			return (tonumber(a.ping) or 9999)<(tonumber(b.ping) or 9999)
		end)

		return teleportTo(serverInfo)
	end

	function Server:Join(jobId)
		if type(jobId)~="string" or jobId=="" then
			return false
		end

		return pcall(function()
			TeleportService:TeleportToPlaceInstance(game.PlaceId,jobId,player)
		end)
	end

	function Server:CopyJobId()
		if type(setclipboard)=="function" then
			return pcall(setclipboard,tostring(game.JobId))
		end

		return false
	end

	function Server:Destroy()
		visited={}
	end

	return Server
end)()

return function(P,Ctx)
	Ctx.Provide("Server",ServerModule)
	local ReplicatedStorage=game:GetService("ReplicatedStorage")
	local Lighting=game:GetService("Lighting")
	local Players=game:GetService("Players")
	local Server=ServerModule
	local player=Players.LocalPlayer

	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function loop(interval,callback)
		task.spawn(function()
			while alive do
				pcall(callback)
				task.wait(interval)
			end
		end)
	end

	local function locations()
		local origin=workspace:FindFirstChild("_WorldOrigin")
		return origin and origin:FindFirstChild("Locations")
	end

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

	local function mark(flag)
		return flag and "✅" or "❌"
	end

	P:Section("Thông tin máy chủ")

	local clock=P:Paragraph({Name="Thời gian",Content=""})
	local gameTime=P:Paragraph({Name="Thời gian trong game",Content=""})
	local players=P:Paragraph({Name="Người chơi",Content=""})
	local jobId=P:Paragraph({Name="Job ID",Content=tostring(game.JobId)})

	loop(1,function()
		local now=os.date("*t")
		clock:Set(string.format("%02d/%02d/%04d  %02d:%02d:%02d",now.day,now.month,now.year,now.hour,now.min,now.sec))

		local seconds=math.floor(workspace.DistributedGameTime+0.5)
		gameTime:Set(string.format("%d giờ %d phút %d giây",math.floor(seconds/3600)%24,math.floor(seconds/60)%60,seconds%60))

		players:Set(#Players:GetPlayers().." / "..Players.MaxPlayers)
	end)

	P:Section("Sự kiện trên máy chủ")

	local page=P.page
	page.order=page.order+1

	local grid=Instance.new("Frame")
	grid.Size=UDim2.new(1,0,0,0)
	grid.AutomaticSize=Enum.AutomaticSize.Y
	grid.BackgroundTransparency=1
	grid.LayoutOrder=page.order
	grid.Parent=page.frame

	local gridLayout=Instance.new("UIListLayout")
	gridLayout.Padding=UDim.new(0,10)
	gridLayout.SortOrder=Enum.SortOrder.LayoutOrder
	gridLayout.Parent=grid

	local function line(order)
		local frame=Instance.new("Frame")
		frame.Size=UDim2.new(1,0,0,44)
		frame.BackgroundTransparency=1
		frame.LayoutOrder=order
		frame.Parent=grid
		return frame
	end

	local function cell(parent,name,column)
		local box=Instance.new("Frame")
		box.Size=column and UDim2.new(.5,-5,1,0) or UDim2.fromScale(1,1)
		box.Position=column==2 and UDim2.new(.5,5,0,0) or UDim2.fromScale(0,0)
		box.BackgroundColor3=Color3.fromRGB(20,22,27)
		box.BorderSizePixel=0
		box.Parent=parent

		local corner=Instance.new("UICorner")
		corner.CornerRadius=UDim.new(0,12)
		corner.Parent=box

		local stroke=Instance.new("UIStroke")
		stroke.Color=Color3.fromRGB(35,38,46)
		stroke.Parent=box

		local label=Instance.new("TextLabel")
		label.Position=UDim2.fromOffset(12,0)
		label.Size=UDim2.new(1,-24,1,0)
		label.BackgroundTransparency=1
		label.Font=Enum.Font.GothamBold
		label.TextSize=13
		label.TextColor3=Color3.fromRGB(244,245,247)
		label.TextXAlignment=Enum.TextXAlignment.Left
		label.TextTruncate=Enum.TextTruncate.AtEnd
		label.Text=name..": ..."
		label.Parent=box

		return {Set=function(_,value)
			label.Text=name..": "..tostring(value)
		end}
	end

	local moon=cell(line(1),"Trăng")

	local islands1=line(2)
	local mirage=cell(islands1,"Đảo Kì Bí",1)
	local kitsune=cell(islands1,"Đảo Kitsune",2)

	local islands2=line(3)
	local prehistoric=cell(islands2,"Đảo Tiền Sử",1)
	local frozen=cell(islands2,"Vùng Băng Giá",2)

	local bosses1=line(4)
	local ripIndra=cell(bosses1,"Rip Indra",1)
	local doughKing=cell(bosses1,"Dough King",2)

	local bosses2=line(5)
	local cake=cell(bosses2,"Cake Prince",1)
	local elite=cell(bosses2,"Elite Hunter",2)

	local moonPhases={
		["http://www.roblox.com/asset/?id=9709135895"]="0/8",
		["http://www.roblox.com/asset/?id=9709139597"]="1/8",
		["http://www.roblox.com/asset/?id=9709143733"]="2/8",
		["http://www.roblox.com/asset/?id=9709149052"]="3/8 (đêm kế tiếp)",
		["http://www.roblox.com/asset/?id=9709149431"]="4/8 (Trăng tròn)",
		["http://www.roblox.com/asset/?id=9709149680"]="5/8 (đêm cuối)",
		["http://www.roblox.com/asset/?id=9709150086"]="6/8",
		["http://www.roblox.com/asset/?id=9709150401"]="7/8"
	}

	loop(1,function()
		local places=locations()
		local map=workspace:FindFirstChild("Map")

		mirage:Set(mark((places and places:FindFirstChild("Mirage Island")) or (map and map:FindFirstChild("MysticIsland"))))
		kitsune:Set(mark((places and places:FindFirstChild("Kitsune Island")) or (map and map:FindFirstChild("KitsuneIsland"))))
		prehistoric:Set(mark((places and places:FindFirstChild("Prehistoric Island")) or (map and map:FindFirstChild("PrehistoricIsland"))))
		frozen:Set(mark(places and places:FindFirstChild("Frozen Dimension")))

		local sky=Lighting:FindFirstChild("Sky")
		moon:Set(sky and moonPhases[sky.MoonTextureId] or "Không rõ")

		local enemies=workspace:FindFirstChild("Enemies")
		local function exists(name)
			return ReplicatedStorage:FindFirstChild(name)~=nil or (enemies and enemies:FindFirstChild(name)~=nil)
		end

		ripIndra:Set(mark(exists("rip_indra True Form") or exists("rip_indra")))
		doughKing:Set(mark(exists("Dough King")))
		elite:Set(mark(exists("Diablo") or exists("Deandre") or exists("Urban")))
	end)

	loop(2,function()
		local result=comm("CakePrinceSpawner")
		if type(result)=="string" then
			local count=string.match(result,"%d+")
			if count and string.len(result)>=86 then
				cake:Set("Đã giết: "..tostring(500-tonumber(count)))
			else
				cake:Set("Có thể gọi ✅")
			end
		end
	end)

	P:Section("Công cụ máy chủ")

	P:Button({Name="Vào lại máy chủ (Rejoin)",Callback=function()
		if Server then
			Server:Rejoin()
		end
	end})

	P:Button({Name="Đổi máy chủ (Hop)",Callback=function()
		if Server then
			Ctx.Notify("Đang tìm máy chủ...")
			task.spawn(function()
				Server:Hop()
			end)
		end
	end})

	P:Button({Name="Đổi sang máy chủ ít người nhất",Callback=function()
		if Server then
			Ctx.Notify("Đang tìm máy chủ ít người...")
			task.spawn(function()
				Server:HopLowest()
			end)
		end
	end})

	P:Button({Name="Đổi sang máy chủ ping thấp nhất",Callback=function()
		if Server then
			Ctx.Notify("Đang tìm máy chủ ping thấp...")
			task.spawn(function()
				Server:HopBestPing()
			end)
		end
	end})

	local targetJob=""

	P:Input({Name="Nhập Job ID",Placeholder="Job ID",Callback=function(text)
		targetJob=text
	end})

	P:Button({Name="Dịch chuyển tới Job ID",Callback=function()
		if Server then
			Server:Join(targetJob)
		end
	end})

	P:Button({Name="Sao chép Job ID hiện tại",Callback=function()
		if Server and Server:CopyJobId() then
			Ctx.Notify("Đã sao chép Job ID")
		else
			Ctx.Notify("Executor không hỗ trợ clipboard")
		end
	end})

	P:Section("Chuyển thế giới")

	P:Button({Name="Đi East Blue (Sea 1)",Callback=function()
		comm("TravelMain")
	end})

	P:Button({Name="Đi Dressrosa (Sea 2)",Callback=function()
		comm("TravelDressrosa")
	end})

	P:Button({Name="Đi Zou (Sea 3)",Callback=function()
		comm("TravelZou")
	end})

	P:Section("Chọn phe")

	P:Button({Name="Vào phe Hải tặc (Pirates)",Callback=function()
		comm("SetTeam","Pirates")
	end})

	P:Button({Name="Vào phe Hải quân (Marines)",Callback=function()
		comm("SetTeam","Marines")
	end})
end
