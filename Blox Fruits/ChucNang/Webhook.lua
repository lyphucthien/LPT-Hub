return function(P,Ctx)
	local Settings=Ctx.Wait("Settings")

	local function setSetting(name,value)
		if Settings then
			Settings:Set(name,value)
		end
	end

	local function toggle(name,key)
		P:Toggle({Name=name,Key=key,Default=false,Callback=function(value)
			setSetting(key,value)
		end})
	end

	P:Section("Cấu hình Webhook")

	P:Input({Name="Url Webhook",Key="WebhookURL",Default="",Callback=function(text)
		setSetting("WebhookURL",text)
	end})

	P:Input({Name="Discord Ping (Everyone hoặc ID Role)",Key="WebhookPing",Default="",Callback=function(text)
		setSetting("WebhookPing",text)
	end})

	toggle("Bật Ping","WebhookPingEnabled")

	P:Button({Name="Gửi thử Webhook",Callback=function()
		if not Settings then
			return
		end

		local ok,reason=Settings:SendWebhook("LPT Hub","Webhook hoạt động bình thường",{})

		if ok==false then
			Ctx.Notify("Gửi thất bại: "..tostring(reason))
		else
			Ctx.Notify("Đã gửi Webhook thử")
		end
	end})

	P:Section("Nội dung thông báo")

	toggle("Thông báo Profile","WebhookNotiProfile")
	toggle("Thông báo cất trái vào kho","WebhookStoreFruit")

	P:Dropdown({
		Name="Độ hiếm trái tối thiểu",
		Key="WebhookRarity",
		Options={"Common","Uncommon","Rare","Legendary","Mythical"},
		Default="Common",
		Callback=function(value)
			setSetting("WebhookRarity",value)
		end
	})

	P:Section("Sự kiện")

	toggle("Tìm thấy Prehistoric Island","WebhookFindPrehistoricIsland")
	toggle("Tìm thấy Leviathan","WebhookFindLeviathan")
	toggle("Phá hủy IDK","WebhookDestroyIDK")
	toggle("Tìm thấy Mirage Island","WebhookFindMirage")
end
