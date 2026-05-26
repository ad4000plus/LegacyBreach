if SERVER then return end
local vitals = Material("hl2_vgui/vitals")
local AP = Material("hl2_vgui/AP")
local plate = Material('hl2_vgui/weapon')
local lerp = {
	health = 0,
	healthLoss = 0,
	armor = 0,
	armorLoss = 0,
	aux = 0,
	color = Cool_HL2.color,
	alpha = 0,
}
local color = {
	health = Cool_HL2.color,
	armor = Cool_HL2.color,
	aux = Cool_HL2.color,
	background = Color(0,0,0,200),
	white = Cool_HL2.color,
	red = Color(255,0,0)
}

local temp = {
	health = 0,
	healthLoss = 0,
	armor = 0,
}

local immersive = false

local hide_timer = 0
local alpha_mul = 0

local health_loss = 0
local loss_timer = 0
local loss_delay = 0.5
local scale = 2

local function HideStatus(ply,fraction)
	local hide_delay = Cool_HL2.status_hide_delay:GetFloat()
	local health = ply:Health()
	local armor = ply:Armor()

	if temp.health != health then
		hide_timer = CurTime() + hide_delay
		
		if temp.health > health then
			loss_timer = CurTime() + loss_delay
		end

		temp.health = health
	end

	if !Cool_HL2.status_hide:GetBool() then alpha_mul = 1 return end

	if CurTime() < hide_timer then
		alpha_mul = Lerp(fraction,alpha_mul,1)
	else
		alpha_mul = Lerp(fraction,alpha_mul,0)
	end
end

function Cool_HL2.Health(ply,x,y,bar_w,bar_h,fraction,color)
	local health = {
		current = ply:Health(),
		max = ply:GetMaxHealth(),
	}
	local sep = {
		w = 25*Cool_HL2.scale,
		h = 4*Cool_HL2.scale,
	}

	lerp.health = Lerp(fraction,lerp.health,math.max(health.current,0))

	surface.SetFont("Cool_HL2.Health")
	local w,h = surface.GetTextSize("000")
	local health_color = Color(color.r,math.min(lerp.health,50)*2*(color.g/100),math.min(lerp.health,50)*2*(color.b/100))

    draw.SimpleTextOutlined( 'V I T A L S',"Cool_HL2.SmallText",x + sep.w,y-bar_h-sep.h,health_color,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))

    surface.SetDrawColor(health_color)
    surface.SetMaterial(vitals)
    surface.DrawTexturedRectRotated(x,y,h,h,0)

    surface.SetFont("Cool_HL2.SmallText")
	local nickW,nickH = surface.GetTextSize('P L A Y E R')
	local nickX,nickY = x - w/5,y - h

	surface.DrawOutlinedRect(nickX,nickY,nickW + sep.w,nickH + sep.h*2,2)
    draw.SimpleTextOutlined( 'S T A T U S',"Cool_HL2.SmallText",nickX + (nickW + sep.w)/2,nickY + nickH/2 + sep.h,health_color,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))

    if temp.health != health.current then		
		if temp.health > health.current then
			loss_timer = CurTime() + loss_delay
		end

		temp.health = health.current
	end

    if CurTime() >= loss_timer then	

		if temp.healthLoss != lerp.health then
			temp.healthLoss = lerp.health
		end

		health_loss = 0

	else
		health_loss = temp.healthLoss - health.current
	end

	lerp.healthLoss = Lerp(fraction,lerp.healthLoss,health_loss)

	--[[draw.RoundedBox(0,x + sep.w - bar_w*.02,y - bar_h/2,bar_w*1.04,bar_h*2,Color(0,0,0,50))
	surface.SetDrawColor(ColorAlpha(health_color,25))
    surface.DrawRect(x + sep.w,y,bar_w,bar_h)]]

    local health_length = math.max(bar_w*math.min(lerp.health/health.max,1),0)
    local healthLoss_length = math.max(bar_w*math.min(lerp.healthLoss/health.max,1),0)

    surface.SetDrawColor(255,100,100,255)
    surface.DrawRect(x + sep.w + health_length,y,healthLoss_length,bar_h)

	surface.SetDrawColor(health_color)
    surface.DrawRect(x + sep.w,y,health_length,bar_h)

    surface.DrawOutlinedRect(x + sep.w - bar_w*.02,y - bar_h/2,bar_w*1.04,bar_h*2,2)
end

function Cool_HL2.Aux(ply,x,y,w,h,fraction,color)
	local aux = {
		current = ply:GetSuitPower(),
		max = 100,
	}
	local border = {
		w = 4*Cool_HL2.scale,
		h = 3*Cool_HL2.scale,
	}

	lerp.aux = Lerp(fraction,lerp.aux,math.max(aux.current,0))
end

local stims_mat = Material('hl2_vgui/kit')
function Cool_HL2.AddItems(mat,name,count,x,y,color)
	surface.SetFont("Cool_HL2.Armor")
	local w,h = surface.GetTextSize("000")
	local eqp_color = ColorAlpha(color,50 + math.min(count,1)*205)
	local sep = {
		w = 25*Cool_HL2.scale,
		h = 5*Cool_HL2.scale,
	}

	lerp[name..'alpha'] = Lerp(FrameTime()*10,(lerp[name..'alpha'] || 0),math.min(count,1))
	surface.SetAlphaMultiplier(lerp[name..'alpha'])
		draw.SimpleTextOutlined(name,"Cool_HL2.SmallText",x+sep.w,y + 50*Cool_HL2.scale-sep.h-h/2,eqp_color,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20))
		draw.SimpleText( '000',"Cool_HL2.Armor",x + sep.w + w/2 + h - 5*Cool_HL2.scale,y + 50*Cool_HL2.scale,ColorAlpha(color,25),TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
		draw.SimpleTextOutlined( string.format("%.0f",count),"Cool_HL2.Armor",x + sep.w + w/2 + h - 5*Cool_HL2.scale,y + 50*Cool_HL2.scale,eqp_color,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER,2,Color(0, 0, 0, 20))
	
		surface.SetDrawColor(eqp_color)
    	surface.SetMaterial(mat)
    	surface.DrawTexturedRectRotated(x,y + 50*Cool_HL2.scale,h,h,0)
	surface.SetAlphaMultiplier(1)
end

local color_Last
function Cool_HL2.Status(swayX,swayY)
	local fraction = FrameTime()*10
	local AddX,AddY = Cool_HL2.status_x:GetFloat(),Cool_HL2.status_y:GetFloat()
	local w,h = 250*Cool_HL2.scale,8*Cool_HL2.scale
	local x,y = swayX*2+AddX+ScrW()*0.05,-swayY*2-AddY+ScrH()*0.9
	local ply = LocalPlayer()
	if !ply:Alive() then return end
	local sep = {
		h = 10*Cool_HL2.scale
	}

	if color_Last != Cool_HL2.color then
		color = {
			health = Cool_HL2.color,
			armor = Cool_HL2.color,
			aux = Cool_HL2.color,
			background = Color(0,0,0,200),
			white = Cool_HL2.color,
			red = Color(255,0,0)
		}

		color_Last = Cool_HL2.color
	end

	--HideStatus(ply,fraction)

	--surface.SetAlphaMultiplier(alpha_mul)
	ply.CHLstims = (GetConVar("mw_stims_max") && ply:GetStims()) || (GetConVar("iw_nanoshots_maxshotscarry") && ply:GetNanoShots()) || 0
	ply.armorPlate = ( GetConVar("wz_armorsys_maxarmor") && ply:GetAmmoCount("WZ_ARMORPLATE") ) || ( GetConVar("sv_armorplates_maxarmor") && ply:GetArmorPlates() ) || 0 

	lerp['statusOffset'] = Lerp(FrameTime()*10,(lerp['statusOffset'] || 0),math.min(lerp.armor + ply.CHLstims + ply.armorPlate,1)) 
    Cool_HL2.Health(ply,x,y + 50*Cool_HL2.scale*(1 - lerp['statusOffset']),w,h,fraction,ColorAlpha(color.health,255))
	--surface.SetAlphaMultiplier(1)

	lerp.armor = Lerp(fraction,lerp.armor,math.max(ply:Armor(),0))
	Cool_HL2.AddItems(AP,'S H I E L D',lerp.armor,x,y,color.armor)

	if GetConVar("mw_stims_max") || GetConVar("iw_nanoshots_maxshotscarry") then
		lerp['stimsOffset'] = Lerp(FrameTime()*10,(lerp['stimsOffset'] || 0),math.min(lerp.armor,1))
		Cool_HL2.AddItems(vitals,'S T I M S',math.min(ply.CHLstims,99),x + 120*Cool_HL2.scale*lerp['stimsOffset'],y,color.white)
	end

	if GetConVar("wz_armorsys_maxarmor") || GetConVar("sv_armorplates_maxarmor") then
		lerp['armporPlateOffset'] = Lerp(FrameTime()*10,(lerp['armporPlateOffset'] || 0),math.min(ply.CHLstims,1) + math.min(lerp.armor,1))
		Cool_HL2.AddItems(plate,'A R M O R  P L A T E',math.min(ply.armorPlate,99),x + 120*Cool_HL2.scale*lerp['armporPlateOffset'],y,color.white)
	end
end