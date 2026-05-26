if SERVER then return end
local color = {
	clip = Cool_HL2.color,
	ammo = Cool_HL2.color,
	grenades = Cool_HL2.color,
	alts = Cool_HL2.color,
	background = Color(0,0,0,200),
	rect = Cool_HL2.color,
	white = Cool_HL2.color,
	red = Color(255,0,0),
	yellow = Color(255,200,50),
}

local lerp = {
	clip = 0,
	ammo = 0,
	text_clipSize = 0,
	text_ammoSize = 0,
	text_wepName = 0,
	current = 0
}

local ammo_x = 0
local frags_mat = Material('hl2_vgui/ammoType/10')

local ammoMat = {
			[0] = Material('hl2_vgui/weapon'),			
			[1] = Material('hl2_vgui/ammoType/1'),
			[2] = Material('hl2_vgui/ammoType/2'),
			[3] = Material('hl2_vgui/ammoType/3'),
			[4] = Material('hl2_vgui/ammoType/4'),
			[5] = Material('hl2_vgui/ammoType/5'),
			[6] = Material('hl2_vgui/ammoType/6'),
			[7] = Material('hl2_vgui/ammoType/7'),
			[8] = Material('hl2_vgui/ammoType/8'),
			[9] = Material('hl2_vgui/ammoType/9'),
			[10] = Material('hl2_vgui/ammoType/10'),
		}

local ammotypes = {1,2,3,4,5,6,7,8,9,10}

local stims = 0
local current = 0
local last_type

local need_reload
local ammoType_mat
local oldClip = 0
local oldWeapon
lerp.fireflick = 0

local weapon = {}
local specials = {}
local sep = {}
function Cool_HL2.Weapon(ply,wep,x,y,w,h,fraction)
	sep = {
		w = 25*Cool_HL2.scale,
		h = 5*Cool_HL2.scale,
	}

	local ammoColor = Color(color.ammo.r,color.ammo.g*math.min(lerp.ammo/weapon.maxClip,1),color.ammo.b*math.min(lerp.ammo/weapon.maxClip,1),100)

	if weapon.maxClip <= 0 then
		if weapon.ammoType == -1 then
			weapon.clip = 1
			weapon.ammo = 0
			weapon.maxClip = weapon.clip
			ammoColor = color.ammo
		else
			weapon.maxClip = 1
			weapon.clip = weapon.ammo
			weapon.ammo = 0
		end
	elseif wep:GetClass() == 'weapon_slam' then
		weapon.clip = specials.alts
	end

	if wep:GetClass() != 'vrnvgs' && wep:GetClass() != 'metro_gasmask_wipe' && wep:GetClass() != 'weapon_quicknade' then

		if weapon.clip <= weapon.maxClip*.25 then
			need_reload = true
		else
			need_reload = false
		end

	end

	if !table.HasValue(ammotypes,weapon.ammoType) then
		ammoType_mat = ammoMat[0]
	else
		ammoType_mat = ammoMat[weapon.ammoType]
	end

	lerp.clip = Lerp(fraction,lerp.clip,weapon.clip)
	lerp.ammo = Lerp(fraction,lerp.ammo,weapon.ammo)

	--[[if oldWeapon == wep then
		if oldClip != weapon.clip then
			lerp.fireflick = (oldClip > weapon.clip) && 1 || 0
			oldClip = weapon.clip
		end
	else
		oldWeapon = wep
		oldClip = weapon.clip
	end]]

	lerp.fireflick = math.max(lerp.fireflick  - FrameTime()*3,0)

	local clipColor = Color(color.clip.r,color.clip.g*( math.min(lerp.clip/(weapon.maxClip*.3),1) ),color.clip.b*( math.min(lerp.clip/(weapon.maxClip*.3),1) ),255)

	surface.SetFont("Cool_HL2.Clip")
	local clip_w,clip_h = surface.GetTextSize('000')
	surface.SetFont("Cool_HL2.Ammo")
	local ammo_w,ammo_h = surface.GetTextSize('0000')
	local frag_w,frag_h = surface.GetTextSize('000')

	if (weapon.ammoType != -1 || wep:GetClass() == 'weapon_slam') then
		draw.SimpleTextOutlined( 'M A G',"Cool_HL2.SmallText",x - clip_w ,y - clip_h/2 - sep.h,clipColor,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
		--draw.SimpleTextOutlined( 'C L I P',"Cool_HL2.SmallText",x - clip_w ,y - clip_h/2 - sep.h,Color(255,75,25,255*lerp.fireflick),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20*lerp.fireflick))
	
		draw.SimpleText( '000',"Cool_HL2.Clip",x,y,ColorAlpha(clipColor,25),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		--draw.SimpleText( '000',"Cool_HL2.Clip",x,y,Color(255,75,25,25*lerp.fireflick),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
	
		draw.SimpleTextOutlined( string.format("%.0f",math.min(lerp.clip,999)),"Cool_HL2.Clip",x,y,clipColor,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
		--draw.SimpleTextOutlined( string.format("%.0f",math.min(lerp.clip,999)),"Cool_HL2.Clip",x,y,Color(255,75,25,255*lerp.fireflick),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20*lerp.fireflick))
	
		draw.SimpleText( '0000',"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 2*Cool_HL2.scale,ColorAlpha(ammoColor,25),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		draw.SimpleTextOutlined( 'A M M O',"Cool_HL2.SmallText",x + sep.w + 80*Cool_HL2.scale - ammo_w,y - sep.h - ammo_h/2,ammoColor,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
		draw.SimpleTextOutlined( string.format("%.0f",math.min(lerp.ammo,9999)),"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 2*Cool_HL2.scale,ammoColor,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
	
		surface.SetDrawColor(clipColor)
    	surface.SetMaterial(ammoType_mat)
    	surface.DrawTexturedRect(x - clip_h - clip_w,y - clip_h/2 - 5*Cool_HL2.scale,clip_h,clip_h)
    end

    --surface.SetDrawColor(255,75,25,255*lerp.fireflick)
    --surface.DrawTexturedRect(x - clip_h - clip_w,y - clip_h/2 - 5*Cool_HL2.scale,clip_h,clip_h)

	--[[local frag_color = ColorAlpha(color.grenades,50 + math.min(specials.grenades,1)*205)

    surface.SetDrawColor(frag_color)
    surface.SetMaterial(frags_mat)
    surface.DrawTexturedRect(x,y - frag_h/2 + 50*Cool_HL2.scale,frag_h,frag_h)
    draw.SimpleText( '000',"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 50*Cool_HL2.scale,ColorAlpha(color.grenades,25),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
	draw.SimpleTextOutlined( 'F R A G S',"Cool_HL2.SmallText",x + sep.w + 80*Cool_HL2.scale - ammo_w,y - sep.h - frag_h/2 + 50*Cool_HL2.scale,frag_color,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
	draw.SimpleTextOutlined( math.min(specials.grenades,999),"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 50*Cool_HL2.scale,frag_color,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))]]

	Cool_HL2.AddEquipment(frags_mat,'F R A G S',specials.grenades,x,y,color.grenades)

	if (wep:GetSecondaryAmmoType() == 2 || wep:GetSecondaryAmmoType() == 9) then
		if specials.alts > 0 && (ply.CHLaltsType != wep:GetSecondaryAmmoType() || ply.CHLalts != specials.alts) then
			ply.CHLaltsType = wep:GetSecondaryAmmoType()
			ply.CHLalts = specials.alts
		end
	
		lerp['altsOffset'] = Lerp(FrameTime()*10,(lerp['altsOffset'] || 0),math.min(specials.grenades,1)) 
		Cool_HL2.AddEquipment(ammoMat[ply.CHLaltsType || 0],'A L T S',specials.alts,x - ammo_w*1.5*lerp['altsOffset'],y,color.alts)
	end

	surface.SetFont("Cool_HL2.SmallText")
	local weaponName = Cool_HL2.InsertSpaceBetweenChars(string.upper(language.GetPhrase(wep:GetPrintName())))
	local nickW,nickH = surface.GetTextSize(weaponName)
	local nickX,nickY = x + ammo_w + sep.w - (nickW + sep.w*1.45),y - clip_h - sep.h*2 - nickH
	
	surface.SetDrawColor(clipColor)
	surface.DrawOutlinedRect(nickX,nickY,nickW + sep.w,nickH + sep.h*2,2)
    draw.SimpleTextOutlined( weaponName,"Cool_HL2.SmallText",nickX + nickW + sep.w/2,nickY + nickH/2 + sep.h,clipColor,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
end

function Cool_HL2.AddEquipment(mat,name,count,x,y,color)
	surface.SetFont("Cool_HL2.Ammo")
	local w,h = surface.GetTextSize('000')
	local eqp_color = ColorAlpha(color,50 + math.min(count,1)*205)

	lerp[name..'alpha'] = Lerp(FrameTime()*10,(lerp[name..'alpha'] || 0),math.min(count,1))
	surface.SetAlphaMultiplier(lerp[name..'alpha'])
	    surface.SetDrawColor(eqp_color)
	    surface.SetMaterial(mat)
	    surface.DrawTexturedRect(x,y - h/2 + 50*Cool_HL2.scale,h,h)
	    draw.SimpleText( '000',"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 50*Cool_HL2.scale,ColorAlpha(color,25),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		draw.SimpleTextOutlined( name,"Cool_HL2.SmallText",x + sep.w + 80*Cool_HL2.scale - w*1.325,y - sep.h - h/2 + 50*Cool_HL2.scale,eqp_color,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
		draw.SimpleTextOutlined( math.min(count,999),"Cool_HL2.Ammo",x + sep.w + 60*Cool_HL2.scale,y + 50*Cool_HL2.scale,eqp_color,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
	surface.SetAlphaMultiplier(1)
end

local reload_alpha = 0
local function NeedReload(fraction)
	if !Cool_HL2.equipments_reload:GetBool() then return end
	local x,y = ScrW()/2, ScrH()/1.8
	local speed = 3
	local flick = math.min(math.sin(CurTime()*speed) + 1,1)

	if need_reload then
		reload_alpha = Lerp(fraction,reload_alpha,1)
	else
		reload_alpha = Lerp(fraction,reload_alpha,0)
	end

	draw.SimpleTextOutlined( 'R E L O A D' ,"Cool_HL2.Reload",x,y,Color(200,0,0,255*flick*reload_alpha),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20*flick*reload_alpha))
end

local color_Last
function Cool_HL2.Equipment(swayX,swayY)
	local fraction = FrameTime()*10
	local AddX,AddY = Cool_HL2.equipments_x:GetFloat(),Cool_HL2.equipments_y:GetFloat()
	local w,h = 10*Cool_HL2.scale,10*Cool_HL2.scale
	local x,y = ScrW()*0.925+swayX*2+AddX,ScrH()*0.9-swayY*2-AddY
	local ply = LocalPlayer()

	if !ply:Alive() then return end

	local wep = ply:GetActiveWeapon()
	if !IsValid(wep) then return end

	weapon = {
		name = wep:GetPrintName(),
		clip = wep:Clip1(),
		maxClip = wep:GetMaxClip1(),
		ammoType = wep:GetPrimaryAmmoType(),
		ammo = ply:GetAmmoCount(wep:GetPrimaryAmmoType()),
	}

	specials = {
		grenades = ply:GetAmmoCount(10),
		alts = ply:GetAmmoCount(wep:GetSecondaryAmmoType()),
	}

	if color_Last != Cool_HL2.color then
		color = {
			clip = Cool_HL2.color,
			ammo = Cool_HL2.color,
			grenades = Cool_HL2.color,
			alts = Cool_HL2.color,
			background = Color(0,0,0,200),
			rect = Cool_HL2.color,
			white = Cool_HL2.color,
			red = Color(255,0,0),
			yellow = Color(255,200,50),
		}

		color_Last = Cool_HL2.color
	end
	
	lerp['ammoOffset'] = Lerp(FrameTime()*10,(lerp['ammoOffset'] || 0),math.min(specials.grenades + specials.alts,1)) 
	Cool_HL2.Weapon(ply,wep,x,y - 50*Cool_HL2.scale*lerp['ammoOffset'] + 50*Cool_HL2.scale,w,h,fraction)

	NeedReload(fraction)	
end
