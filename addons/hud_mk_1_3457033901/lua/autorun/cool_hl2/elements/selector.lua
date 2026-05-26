if SERVER then
	util.AddNetworkString("Cool_HL2.SelectWeapon")

	net.Receive('Cool_HL2.SelectWeapon',function(len,ply)
		local class = net.ReadString()
		ply:SelectWeapon(class)
	end)
	
	hook.Add("OnPhysgunPickup", "Cool_HL2.OnPhysgunPickup", function(ply, ent)
		ply:SetNW2Bool("Cool_HL2.PhysgunBlock",true)
	end)
	
	hook.Add("PhysgunDrop", "Cool_HL2.PhysgunDrop", function(ply, ent)
		ply:SetNW2Bool("Cool_HL2.PhysgunBlock",false)
	end)
else
	local lastWeapons
	local weaponSlots = {}
	local selector = {}
	local selectedWeapon
	local selectorLife,selectorAlpha = 0,0
	local xOffset,yOffset = 0,0
	
	local HasTableChanged = function(tbl)
		for _,v in pairs(tbl) do
			if not table.HasValue(lastWeapons,v) then return true end
		end
	end

	local function InsertSpaceBetweenChars(inputStr)
    	if #inputStr <= 1 then
    	    return inputStr
    	end
	
    	local chars = {}
    	for i = 1, #inputStr do
    	    chars[#chars + 1] = inputStr:sub(i, i)
    	end
	
    	return table.concat(chars, " ")
	end
	
	function Cool_HL2.DrawWeaponSelector(x,y)
		if not Cool_HL2.selector:GetBool() then return end
		local ft = FrameTime()*10
		local ply = LocalPlayer()
		local weapons = ply:GetWeapons()
		local activeWeapon = ply:GetActiveWeapon()
		if not weapons then return end
		--x = x - 420*Cool_HL2.scale*(table.Count(selector) - 1)/2
	
		if selectorLife > RealTime() then
			selectorAlpha = Lerp(ft,selectorAlpha,1)
		else
			selectorAlpha = Lerp(ft,selectorAlpha,0)
		end
	
		if not lastWeapons || HasTableChanged(weapons) then
			table.Empty(selector)
			table.Empty(weaponSlots)
	
			for _,weapon in ipairs(weapons) do
				local slot = weapon:GetSlot()
				if slot <= 10 then
					weaponSlots[slot] = weaponSlots[slot] || {}
					table.insert(weaponSlots[slot],weapon)
				end
			end
			
			for _,slot in pairs(weaponSlots) do
				table.insert(selector,slot)
			end
			
			for k,slot in ipairs(selector) do
				for slotPos,weapon in ipairs(slot) do
					weapon['selectorSlot'] = k
					weapon['selectorSlotPos'] = slotPos
				end
			end
	
			lastWeapons = weapons
		end
	
		for _,weapon in ipairs(weapons) do
			if IsValid(weapon) && weapon:GetSlot() <= 10 then
				local boxWidth, boxHeight = 400*Cool_HL2.scale,150*Cool_HL2.scale
				local separationWidth,separationHeight = 20*Cool_HL2.scale,20*Cool_HL2.scale
				local slot = weapon['selectorSlot']
				local slotPos = weapon['selectorSlotPos']
				local ammoType = weapon:GetPrimaryAmmoType()
				local weaponType = {
					[-1] = "melee",
					[1] = "assault rifle",
					[2] = "energy ball",
					[3] = "pistol",
					[4] = "submachine gun",
					[5] = "sniper",
					[6] = "crossbow",
					[7] = "shotgun",
					[8] = "launcher",
					[9] = "explosive",
					[10] = "explosive",
					[11] = "slam",
					[12] = "pistol",
					[13] = "sniper",
					[14] = "sniper",
				}

				local typeName = weaponType[ammoType]

				if weapon.Base == "mg_base" || weapon.Base == "arc9_base" then
					typeName = weapon.SubCategory || weaponType[ammoType]
				else
					if ammoType == 5 && (weapon:GetHoldType() == "revolver" || weapon:GetHoldType() == "pistol") then
						typeName = "pistol"
					end
				end
		
				if not weapon.CHL2 then
					weapon.CHL2 = {x = 0,y  = 0,w = 0,h = 0,textColor = Color(0,0,0),boxColor = Color(0,0,0),rectColor = Color(0,0,0)}
				end

				local data = {
					name = string.upper(language.GetPhrase(weapon:GetPrintName())),
					x = x + (slot - 1)*(boxWidth + separationWidth) - xOffset + weapon.CHL2["x"],
					y = y + (slotPos - 1)*(boxHeight + separationHeight) - yOffset + weapon.CHL2["y"],
				}

				if weapon == selectedWeapon then
					xOffset,yOffset = Lerp(ft,xOffset,(slot - 1)*(boxWidth + separationWidth)),Lerp(ft,yOffset,(slotPos - 1)*(boxHeight + separationHeight))
					weapon.CHL2["w"] = Lerp(ft,weapon.CHL2["w"],50*Cool_HL2.scale)
					weapon.CHL2["h"] = Lerp(ft,weapon.CHL2["h"],50*Cool_HL2.scale)
					weapon.CHL2["x"] = Lerp(ft,weapon.CHL2["x"],0)
					weapon.CHL2["y"] = Lerp(ft,weapon.CHL2["y"],0)
				else
					weapon.CHL2["w"] = Lerp(ft,weapon.CHL2["w"],0)
					weapon.CHL2["h"] = Lerp(ft,weapon.CHL2["h"],0)
					if IsValid(selectedWeapon) then
						if slot > selectedWeapon['selectorSlot'] then
							weapon.CHL2["x"] = Lerp(ft,weapon.CHL2["x"],25*Cool_HL2.scale)
							weapon.CHL2["y"] = Lerp(ft,weapon.CHL2["y"],0)
						elseif slot < selectedWeapon['selectorSlot'] then
							weapon.CHL2["x"] = Lerp(ft,weapon.CHL2["x"],-25*Cool_HL2.scale)
							weapon.CHL2["y"] = Lerp(ft,weapon.CHL2["y"],0)
						else
							weapon.CHL2["x"] = Lerp(ft,weapon.CHL2["x"],0)
							if slotPos < selectedWeapon['selectorSlotPos'] then
								weapon.CHL2["y"] = Lerp(ft,weapon.CHL2["y"],-25*Cool_HL2.scale)
							else
								weapon.CHL2["y"] = Lerp(ft,weapon.CHL2["y"],25*Cool_HL2.scale)
							end
						end
					end
				end
		
				local clip = weapon:Clip1()
				local maxClip = weapon:GetMaxClip1()
				local ammoType = weapon:GetPrimaryAmmoType()
				local ammo = ply:GetAmmoCount(ammoType)
	
				if maxClip <= 0 then
	              	if ammoType == -1 then
	              	    clip = 1
	              	    ammo = 0
	              	    maxClip = clip
	              	else
	              	    maxClip = 1
	              	    clip = ammo
	              	    ammo = 0
	              	end
	          	end
				
				if clip > maxClip*.3 then
					weapon.CHL2["rectColor"] = weapon.CHL2["rectColor"]:Lerp(Cool_HL2.color,ft)
					if selectedWeapon == weapon then
						weapon.CHL2["textColor"] = weapon.CHL2["textColor"]:Lerp(Color(0,0,0),ft)
						weapon.CHL2["boxColor"] = weapon.CHL2["boxColor"]:Lerp(Color(Cool_HL2.color.r,Cool_HL2.color.g,Cool_HL2.color.b,200),ft)
					else
						weapon.CHL2["textColor"] = weapon.CHL2["textColor"]:Lerp(Color(Cool_HL2.color.r,Cool_HL2.color.g,Cool_HL2.color.b),ft)
						weapon.CHL2["boxColor"] = weapon.CHL2["boxColor"]:Lerp(Color(0,0,0,50),ft)
					end
				else
					weapon.CHL2["rectColor"] = weapon.CHL2["rectColor"]:Lerp(Color(255,0,0),ft)
					weapon.CHL2["textColor"] = weapon.CHL2["textColor"]:Lerp(Color(255,0,0),ft)
					if selectedWeapon == weapon then
						weapon.CHL2["boxColor"] = weapon.CHL2["boxColor"]:Lerp(Color(255,0,0,150),ft)
					else
						weapon.CHL2["boxColor"] = weapon.CHL2["boxColor"]:Lerp(Color(0,0,0,50),ft)
					end
				end
				
				local alpha = (1 - math.abs(ScrW()/2 - data['x'])/ScrW()*1.75)*selectorAlpha
				surface.SetAlphaMultiplier(alpha)
	    			draw.RoundedBox(0,data['x'] - (boxWidth + weapon.CHL2["w"])/2,data['y'] - (boxHeight + weapon.CHL2["h"])/2,(boxWidth + weapon.CHL2["w"]),(boxHeight + weapon.CHL2["h"]),weapon.CHL2["boxColor"])
	    			surface.SetDrawColor(weapon.CHL2["rectColor"])
	    			surface.DrawOutlinedRect(data['x'] - (boxWidth + weapon.CHL2["w"])/2,data['y'] - (boxHeight + weapon.CHL2["h"])/2,(boxWidth + weapon.CHL2["w"]),(boxHeight + weapon.CHL2["h"]),2)
	    			draw.RoundedBox(6,data['x'] - (boxWidth + weapon.CHL2["w"])/2,data['y'] - (boxHeight + weapon.CHL2["h"])/2 + (boxHeight + weapon.CHL2["h"])/3*2,(boxWidth + weapon.CHL2["w"]),(boxHeight + weapon.CHL2["h"])/3,ColorAlpha(weapon.CHL2["textColor"],50))
	
	    			if activeWeapon == weapon then
	    				draw.RoundedBox(0,data['x'] - (boxWidth + weapon.CHL2["w"])/2,data['y'] - (boxHeight + weapon.CHL2["h"])/2 - (boxHeight + weapon.CHL2["h"])/8,(boxWidth + weapon.CHL2["w"]),(boxHeight + weapon.CHL2["h"])/10,weapon.CHL2["rectColor"])
	    			end
	
	    			draw.SimpleTextOutlined(data['name'],'Cool_HL2.Selector',data['x'],data['y'],weapon.CHL2["textColor"],TEXT_ALIGN_CENTER,TEXT_ALIGN_BOTTOM,2,Color(0,0,0,20))

	    			draw.SimpleTextOutlined(InsertSpaceBetweenChars(string.upper(typeName || "weapon")),'Cool_HL2.SmallText',data['x'] + (boxWidth + weapon.CHL2["w"])/2 - 15*Cool_HL2.scale,data['y'] - 15*Cool_HL2.scale - (boxHeight + weapon.CHL2["h"])/2 + (boxHeight + weapon.CHL2["h"])/6,weapon.CHL2["textColor"],TEXT_ALIGN_RIGHT,TEXT_ALIGN_TOP,2,Color(0,0,0,20))
	    			if ammoType > 0 then
	    				draw.SimpleTextOutlined(tostring(clip)..'/'..tostring(ammo || 0),'Cool_HL2.Ammo',data['x'],data['y'] + (boxHeight + weapon.CHL2["h"])/4,weapon.CHL2["textColor"],TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP,2,Color(0,0,0,20))
	    			else
	    				draw.SimpleTextOutlined("1/0",'Cool_HL2.Ammo',data['x'],data['y'] + (boxHeight + weapon.CHL2["h"])/4,weapon.CHL2["textColor"],TEXT_ALIGN_CENTER,TEXT_ALIGN_TOP,2,Color(0,0,0,20))
	    			end    			
	    			draw.SimpleTextOutlined(slot,'Cool_HL2.SmallText',data['x'] - (boxWidth + weapon.CHL2["w"])/2 + (boxHeight + weapon.CHL2["h"])/10,data['y'] - 15*Cool_HL2.scale - (boxHeight + weapon.CHL2["h"])/2 + (boxHeight + weapon.CHL2["h"])/6,ColorAlpha(weapon.CHL2["textColor"],150),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2,Color(0,0,0,20))
	    			
	    			--[[local size = (boxHeight + weapon.CHL2["h"])/4
	    			surface.SetDrawColor(weapon.CHL2["textColor"])
	    			surface.SetMaterial(Cool_HL2.Materials.ammo[ammoType] || Cool_HL2.Materials.ammo[0])
	    			surface.DrawTexturedRectRotated(data['x'] - boxWidth/2 + (boxHeight + weapon.CHL2["h"])/6,data['y'] + (boxHeight + weapon.CHL2["h"])/4 + size/4,size,size,0)]]
	    		surface.SetAlphaMultiplier(1)
	    	end
		end
	end
	
	local keyBinds = {'invprev','invnext'}
	for i = 1,10 do
		table.insert(keyBinds,'slot'..i)
	end
	
	local slot
	local slotPos
	local lastSelectedSlot
	local handleHooks
	
	hook.Add("PlayerBindPress", "Cool_HL2.SelectBehavior", function(ply, bind, pressed)
		if not Cool_HL2.selector:GetBool() || not Cool_HL2.hud:GetBool() then return end
		local weapons = ply:GetWeapons()
		local activeWeapon = ply:GetActiveWeapon()
		if not IsValid(activeWeapon) then return end
	
		if handleHooks then return end
		handleHooks = true
			local prevent = hook.Run('PlayerBindPress', ply, bind, pressed)
		handleHooks = false
		if prevent then return true end
		if ply:GetNW2Bool("Cool_HL2.PhysgunBlock",false) then return end
	
		if not IsValid(selectedWeapon) then 
			selectedWeapon = activeWeapon 
			slot = selectedWeapon['selectorSlot']
			slotPos = selectedWeapon['selectorSlotPos']
		end
		local slot = selectedWeapon['selectorSlot']
		local slotPos = selectedWeapon['selectorSlotPos']
	
	    if selectorLife > RealTime() then
	    	if bind == '+attack' then
	    		surface.PlaySound('Click')
	    		selectorLife = 0
	    		net.Start('Cool_HL2.SelectWeapon')
	    			net.WriteString(selectedWeapon:GetClass())
	    		net.SendToServer()
	    		return true
	    	elseif bind == '+attack2' then
	    		selectorLife = 0
	    		return true
	    	end
	    end
	
	    if table.HasValue(keyBinds,bind) && pressed then
	    	nextSelect = RealTime() + 0.1
	    	selectorLife = RealTime() + 3
	    	if bind == 'invprev' then 
	    		if selector[slot][slotPos - 1] then
	    			slotPos = slotPos - 1
	    		elseif selector[slot - 1] then
	    			slot = slot - 1
	    			slotPos = #selector[slot]
	    		else
	    			slot = #selector
	    			slotPos = #selector[slot]
				end
	
				surface.PlaySound('Select')
	   		elseif bind == 'invnext' then
	   			if selector[slot][slotPos + 1] then
	    			slotPos = slotPos + 1
	    		elseif selector[slot + 1] then
	    			slot = slot + 1
	    			slotPos = 1
	    		else
	    			slot = 1
	    			slotPos = 1
				end
	
				surface.PlaySound('Select')
	    	elseif string.find(bind,'slot',1) then
	    		local selectedSlot = tonumber(string.sub(bind,5,string.len(bind)))
	    		if not selector[selectedSlot] then selectorLife = 0 return end
	    		if slot ~= selectedSlot then
	    			slot = selectedSlot 
	    			slotPos = 1
	    		elseif slotPos + 1 <= #selector[slot] then
	    			slotPos = slotPos + 1
	    		else
	    			slotPos = 1
	    		end
	
	    		surface.PlaySound('Select')
	    	end
	    	selectedWeapon = selector[slot][slotPos]
	
	    	return true
	    end
	end)
end

sound.Add( {
    name = "Select",
    channel = CHAN_ATMO,
    level = 100,
    pitch = {80,110},
    volume = 1,
    sound = {
        "HUD/select.wav",
    }
} )

sound.Add( {
    name = "Click",
    channel = CHAN_ATMO,
    level = 100,
    pitch = {80,110},
    volume = 1,
    sound = {
        "HUD/click.wav",
    }
} )