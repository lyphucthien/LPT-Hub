return function(P,Ctx)
	local alive=true
	Ctx.OnClose(function()
		alive=false
	end)

	local function flag(name,g)
		P:Toggle({Name=name,Key=g,G=g,Default=false})
	end

	P:Section("Farm Mastery")

	P:Dropdown({Name="Chọn đảo farm mastery",Key="MasteryIsland",G="SelectIsland",Options={"Cake","Bone"},Default="Bone"})

	flag("Auto Mastery Blox Fruit","FarmMastery_Dev")
	flag("Auto Mastery Gun","FarmMastery_G")
	flag("Auto Mastery tất cả Sword","FarmMastery_S")

	P:Section("Farm kèm đổi máy chủ")

	flag("Farm Berry + Hop","AutoBerryH")
	flag("Farm Elite + Hop","FarmEliteH")
	flag("Farm Dough King + Hop","AutoHop_Dough")

	P:Section("Farm tổng hợp")

	flag("Farm toàn bộ đảo","AutoFarmIsland")
	flag("Farm tất cả Boss","AutoFarmAllBoss")
	flag("Dough King (đầy đủ)","AutoDoughKing")

	P:Section("Sự kiện Magnet")

	local magnet=P:Paragraph({Name="Trạng thái Magnet Event",Content="Đang tải..."})

	task.spawn(function()
		while alive do
			pcall(function()
				local now=os.date("*t")
				local active=now.min<10
				local remaining

				if active then
					remaining=(10-now.min)*60-now.sec
				else
					remaining=(60-now.min)*60-now.sec
				end

				remaining=math.max(0,remaining)

				local text=string.format("%02d:%02d",math.floor(remaining/60),remaining%60)

				if active then
					magnet:Set("🟢 Đang diễn ra, còn "..text)
				else
					magnet:Set("🔴 Chưa diễn ra, còn "..text.." nữa")
				end
			end)

			task.wait(1)
		end
	end)

	flag("Auto Farm Magnet Token","AutoMagnetToken")
end
