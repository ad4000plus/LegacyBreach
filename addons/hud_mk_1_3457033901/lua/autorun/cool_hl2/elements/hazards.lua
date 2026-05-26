if SERVER then
	util.AddNetworkString("CoolHL2_HUD_DamageType")

	local function DamageType(victim,dmginfo)
		if !victim:IsPlayer() then return end
		local type = dmginfo:GetDamageType()

		net.Start('CoolHL2_HUD_DamageType')
			net.WriteFloat(type)
		net.Send(victim)
	end

	hook.Add("EntityTakeDamage", "CoolHL2_HUD_Damage",DamageType,-100)
else
	local color = {
		back = Color(0,0,0,150),
		ap = Color(0,200,255),
		clip = Color(255,255,255),
		ammo = Color(255,255,255),
		white = Color(255,255,255),
		red = Color(255,0,0),
		blue = Color(0,200,255), 
		yellow = Color(255,200,0),
	}
	local mat = {
		Hazards = {
			[131072] = Material("hl2_vgui/hazards/poison"),
			[65536] = Material("hl2_vgui/hazards/poison"),
			[1048576] = Material("hl2_vgui/hazards/acid"),
			[262144] = Material("hl2_vgui/hazards/radiation"), 
			[64] = Material("hl2_vgui/hazards/blast"),  
			[134217792] = Material("hl2_vgui/hazards/blast"), 
			[8] = Material("hl2_vgui/hazards/burn"),
			[32] = Material("hl2_vgui/hazards/fall"),
			[256] = Material("hl2_vgui/hazards/shock"),  
			[16384] = Material("hl2_vgui/hazards/drown"), 
			[67108864] = Material("hl2_vgui/hazards/energy"), 
		}
	}

	local Hazards_tbl = {}
	local Hazards_exist_tbl = {}
	local hazard_types = {131072,65536,1048576,262144,64,134217792,8,32,256,16384,67108864}
	local function AddHazards(type)
		if !table.HasValue(hazard_types,type) then return end
		if !table.HasValue(Hazards_exist_tbl,type) then
			local hazard = {
				icon = mat.Hazards[type],
				y = 0,
				life = CurTime() + 5,
				alpha = 0,
				flare_alpha = 1,
				height = 0
			}
			table.insert(Hazards_tbl,hazard)
			table.insert(Hazards_exist_tbl,type)
		end
	end

	net.Receive("CoolHL2_HUD_DamageType",function()
		local type = net.ReadFloat()
		AddHazards(type)
	end)

	local color_Last
	function Cool_HL2.Hazards(swayX,swayY)
		local scr_w = ScrW()*0.5
		local hazard_size = scr_w * 0.05
		local AddX,AddY = Cool_HL2.hazards_x:GetFloat(),Cool_HL2.hazards_y:GetFloat()
		local hazard_x,hazard_y = ScrW()*0.05 - hazard_size*.5 + swayX*2 + AddX,ScrH()*0.6 - hazard_size*2 - swayY*2 + AddY
		local flick_speed = CurTime()*2
		local flick_alpha = math.abs(math.sin(flick_speed))

		if color_Last != Cool_HL2.color then
			color = {
				back = Color(0,0,0,150),
				ap = Color(0,200,255),
				clip = Cool_HL2.color,
				ammo = Cool_HL2.color,
				white = Cool_HL2.color,
				red = Color(255,0,0),
				blue = Color(0,200,255), 
				yellow = Color(255,200,0),
			}
	
			color_Last = Cool_HL2.color
		end

		for k,hazard in pairs(Hazards_tbl) do
			if hazard.life >= CurTime() then
				hazard.alpha = math.Approach(hazard.alpha,1,FrameTime()*3)
			else
				hazard.alpha = math.Approach(hazard.alpha,0,FrameTime()*2)

				if hazard.alpha <= 0 then
					table.remove(Hazards_tbl,k)
					table.remove(Hazards_exist_tbl,k)
				end
			end

			if hazard.height < 1 then
				hazard.height = math.Approach(hazard.height,1,FrameTime()*5)
			else
				hazard.flare_alpha = math.Approach(hazard.flare_alpha,0,FrameTime()*3)
			end

			hazard.y = Lerp(FrameTime()*10,hazard.y,(k-1)*1.25)

			//危险指示
			surface.SetDrawColor(ColorAlpha(color.back,(150 + math.min((4-k)*150/2,0))*hazard.alpha))
			surface.DrawRect(hazard_x,hazard_y + hazard_size*hazard.y,hazard_size,hazard_size*hazard.height)
	
			surface.SetDrawColor(ColorAlpha(color.white,(255 + math.min((4-k)*255/2,0))*hazard.alpha*flick_alpha))
			surface.SetMaterial(hazard.icon)
			surface.DrawTexturedRect(hazard_x,hazard_y + hazard_size*hazard.y,hazard_size,hazard_size*hazard.height)

			surface.SetDrawColor(ColorAlpha(color.white,(255 + math.min((4-k)*255/2,0))*hazard.flare_alpha))
			surface.DrawRect(hazard_x,hazard_y + hazard_size*hazard.y,hazard_size,hazard_size*hazard.height)
		end

		if Cool_HL2.hazards_debug:GetBool() then
			surface.SetDrawColor(color.back)
			surface.DrawRect(hazard_x,hazard_y,hazard_size,hazard_size)

			surface.SetDrawColor(ColorAlpha(color.white,255*flick_alpha))
			surface.SetMaterial(mat.Hazards[262144])
			surface.DrawTexturedRect(hazard_x,hazard_y,hazard_size,hazard_size)
		end
	end
end