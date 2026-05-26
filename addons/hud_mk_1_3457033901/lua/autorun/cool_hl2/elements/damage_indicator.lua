if SERVER then
	util.AddNetworkString("CHLdmgIndicator.Took")

	--function Cool_HL2.DamageSense(target, dmginfo)
	--	if !target:IsPlayer() then return end
	--	local attacker = dmginfo:GetAttacker()
	--	local dmg = dmginfo:GetDamage()
	--	local dmgtype = dmginfo:GetDamageType()
	--	--local dmgDir = Cool_HL2.GetRelativeDirection(target, attacker)
	--	local atkPos = attacker:GetPos()
--
	--	local color = Color(200,30,30)
--
	--	if dmgtype == 131072 || dmgtype == 65536 then
	--		color = Color(150, 150, 20)
	--	elseif dmgtype == 1048576 then	
	--		color = Color(150, 150, 20)
	--	elseif dmgtype == 262144 then
	--		color = Color(150, 150, 20)
	--	elseif dmgtype == 64 || dmgtype == 134217792 then	
	--		color = Color(255, 170, 64)
	--	elseif dmgtype == 8 then	
	--		color = Color(255, 64, 64)
	--	elseif dmgtype == 256 then	
	--		color = Color(255,200,0)
	--	elseif target:Armor() > 0 then
	--		color = Color(200,200,200)
	--	end
--
	--	if attacker:IsWorld() then atkPos = target:GetPos() end
--
	--	net.Start("CHLdmgIndicator.Took")
	--		net.WriteVector(atkPos)
	--		net.WriteFloat(dmg)
	--		net.WriteColor(color)
	--	net.Send(target)
	--end
--
	--hook.Add("EntityTakeDamage", "Cool_HL2.dmgIndicator.TakeDamage", Cool_HL2.DamageSense, -100)
else
	local baseMat = CreateMaterial( "chl_base_texture","UnlitGeneric",{
						["$basetexture"] = "color/white",
						["$vertexalpha"] = 1,
						["$vertexcolor"] = 1,
					})
	local arrowMat = Material("hl2_vgui/arrow")
	local index = 0
	local dmgIndicators = {}
	local lerp = {}

	net.Receive("CHLdmgIndicator.Took",function()
		local pos = net.ReadVector()
		local dmg = net.ReadFloat()
		local color = net.ReadColor()
		index = index + 1

		if !dmgIndicators[index] then
			dmgIndicators[index] = {pos = pos,dmg = dmg*.05,color = color,life = 1}
		else
			dmgIndicators[index].pos = pos
			dmgIndicators[index].dmg = dmgIndicators[index].dmg + dmg*.05
			dmgIndicators[index].color = color
			dmgIndicators[index].life = 1
		end

		Cool_HL2.GenerateGlitch(0.5,12,10)
	end)

	function Cool_HL2.DrawDamageSense(swayX,swayY)
		local ply = LocalPlayer()
		local indctX,indctsY = ScrW()*.5 + swayX*2,ScrH()*.5 - swayY*2
		local eyePos = ply:EyePos()
	    local eyeAng = ply:EyeAngles()

		for k,indct in pairs(dmgIndicators) do
			indct.dmg = math.Clamp(indct.dmg - FrameTime()*.25,0,1) 
	    	indct.deg = ((EyePos() - indct.pos):Angle().y - EyeAngles().y) + 180
	    	lerp['CHLIndicatorDir'..k] = Lerp(FrameTime()*10,(lerp['CHLIndicatorDir'..k] || 0),indct.deg)
	    	lerp['CHLIndicatorDMG'..k] = Lerp(FrameTime()*10,(lerp['CHLIndicatorDMG'..k] || 0),indct.dmg)

	    	local lifeLerp = lerp['CHLIndicatorDMG'..k] <= 0.1 && 1 || 0
			indct.life = math.Clamp(indct.life - FrameTime()*lifeLerp,0,1)

			if indct.life <= 0 then
				table.remove(dmgIndicators,k)
				index = index - 1
			end

			surface.SetAlphaMultiplier(indct.life)
				surface.SetMaterial(baseMat)
	    		surface.SetDrawColor(indct.color)
				Cool_HL2.DrawArc(indctX,indctsY,ScrH()*.25,ScrH()*.01,225 + (1 - lerp['CHLIndicatorDMG'..k])*45 - indct.deg,315 - (1 - lerp['CHLIndicatorDMG'..k])*45 - indct.deg,30) 

				surface.SetMaterial(arrowMat)
	    		surface.SetDrawColor(indct.color)
	    		Cool_HL2.DrawArc(indctX,indctsY,ScrH()*.25,ScrH()*.025,225 - indct.deg + 42,315 - indct.deg - 42,30)
			surface.SetAlphaMultiplier(1)
		end
	end

	local vertCache = {}
	for i=1, 256 do 
		vertCache[i] = { x = 0, y = 0, u = 0, v = 0, } 
	end
	
	local math_rad = math.rad
	local math_pi = math.pi
	local math_cos = math.cos
	local math_sin = math.sin
	local math_min = math.min
	local math_max = math.max
	local surface_DrawPoly = surface.DrawPoly
	
	function Cool_HL2.DrawArc(centerX,centerY,radius,thickness,startAngle,endAngle,numSegments)
		numSegments = math_max(numSegments or 50, 1)
		local temp = nil
		local angle = math_rad(startAngle or 0)
		local sweep = math_rad(endAngle or 360) - angle
		local increment = sweep / numSegments
		local cos = math_cos(increment)
		local sin = math_sin(increment)
		local x = math_cos(angle)
		local y = math_sin(angle)
		local invSegments = 1 / numSegments
		local v0 = vertCache[1]
		local v1 = vertCache[2]
		local v2 = vertCache[3]
		local v3 = vertCache[4]
	
		if thickness < 0 then
			radius = radius + thickness
			thickness = -thickness
		end
	
		local outer = radius + (thickness or 10)
		local prevCache = vertCache[5]
		vertCache[5] = nil
	
		for i=1, numSegments do
			v0.x = centerX + x * outer
			v0.y = centerY + y * outer
			v0.u = (i-1) * invSegments
			v0.v = 0
			v3.x = centerX + x * radius
			v3.y = centerY + y * radius
			v3.u = (i-1) * invSegments
			v3.v = 1
	
			temp = x * cos - y * sin
			y = x * sin + y * cos
			x = temp
	
			v1.x = centerX + x * outer
			v1.y = centerY + y * outer
			v1.u = i * invSegments
			v1.v = 0
			v2.x = centerX + x * radius
			v2.y = centerY + y * radius
			v2.u = i * invSegments
			v2.v = 1
			surface_DrawPoly( vertCache )
		end

		vertCache[5] = prevCache
	end
end