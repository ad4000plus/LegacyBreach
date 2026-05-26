AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.CurrentFrame = 1
ENT.AutomaticFrameAdvance = true
ENT.IsDriving = true

ENT.HeliHealth = 2000


--[[
] getpos 
setpos -6035.359863 -12358.002930 6992.468750;setang 16.686962 103.439026 0.000000
] getpos 
setpos -6248.479004 -12077.458984 7177.575195;setang 15.564962 93.802872 0.000000
] getpos 
setpos -6276.358398 -11657.900391 7374.932129;setang 15.564962 93.802872 0.000000
setpos -6279.127930 -10642.440430 7646.234863;setang 1.902966 87.928818 0.000000
setpos -6259.794434 -10107.982422 7757.910156;setang 1.902966 87.928818 0.000000
setpos -6214.511230 -8855.887695 7834.942383 ;setang 1.902966 87.928818 0.000000
setpos -6114.824707 -7255.318359 7862.200684 ;setang 1.770970 84.826836 0.000000
setpos -6026.898438 -6284.037598 8139.105469 ;setang 1.770970 84.826836 0.000000
setpos -5864.648438 -4491.857422 8342.057617 ;setang 1.770970 84.826836 0.000000
setpos -5507.418457 -546.073120 8219.565430  ;setang 1.770970 84.826836 0.000000

]]--

--ENT.AnimationFrames = {
--	{Vector(4845.5375976563, 625.88067626953, 3104.2219238281),Angle(33.288124, 100.794769, 0.000000)},
--	{Vector(3812.236328125, -1018.4122314453, 3063.8349609375),Angle(7.284145, 155.960670, 0.000000)},
--	{Vector(1991.240234375, -2067.6333007813, 2942.9743652344),Angle(7.284145, 155.960670, 0.000000)},
--	{Vector(1458.8001708984, -2163.5190429688, 2913.4645996094),Angle(15.666143, 151.802559, 0.000000)},
--	{Vector(991.41552734375, -2144.552734375, 2691.2707519531),Angle(15.666143, 151.802559, 0.000000)},
--	{Vector(914.53924560547, -1997.5634765625, 2684.7236328125),Angle(0.714140, 158.036652, 0.000000)},
--	{Vector(861.54327392578, -1929.8182373047, 2604.8645019531),Angle(-30.416229, 100.226669, 0.000000)},
--	{Vector(862.65008544922, -1903.6722412109, 2500.2048339844),Angle(-60, 91.479073, 0.000000)},
--	{Vector(877.43267822266, -1857.1407470703, 2400.7709960938),Angle(-90, 91.479073, 0.000000)},
--}
--
--
--ENT.EscapeAnimationFrames = {
--	{Vector(-5917.630371, -12485.637695, 6778.127930), Angle(0, 91.479073, 0.000000)},
--	{Vector(-5878.4067382812, -12484.545898438, 6856.67578125), Angle(0.416229, 80.226669, 0.000000)},
--	{Vector(-5878.4067382812, -12484.545898438, 6974.42578125), Angle(0.416229, 60.226669, 0.000000)},
--	{Vector(-5934.9755859375, -12498.293945312, 7039.5498046875), Angle(3.4442138671875, 40.5548095703125, -10.508422851563)},
--	{Vector(-6017.2202148438, -12482.491210938, 7099.6884765625), Angle(1.5380859375, 2.5048828125, -17.550659179688)},
--	{Vector(-6101.2534179688, -12185.892578125, 7126.9829101562), Angle(0.340576171875, 1.1480712890625, -21.8408203125)},
--	{Vector(-6187.7641601562, -11532.302734375, 7150.4169921875), Angle(0.3350830078125, 0.9063720703125, -22.78564453125)},
--	{Vector(-6347.92578125, -10816.579101562, 7257.2314453125), Angle(0.3350830078125, 0.999755859375, -22.78564453125)},
--	{Vector(-6432.8657226562, -10179.200195312, 7462.1206054688), Angle(0.3350830078125, 0.999755859375, -22.78564453125)},
--	{Vector(-6448.3901367188, -9633.2109375, 7646.9487304688), Angle(0.3350830078125, 0.999755859375, -22.78564453125)},
--	{Vector(-5864.648438, -4491.857422, 8342.057617),  Angle(-0.208740234375, 0, -27.789916992188)},
--}

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.CurrentFrame = 1
ENT.AutomaticFrameAdvance = true
ENT.IsDriving = true
ENT.HeliHealth = 2000

ENT.AnimationFrames = {
    --{Vector(-4365.157715, -9653.009766, 7840), Angle(18.445833, 160, 0.000000)},
    {Vector(-4259.7104492188, -9853.466796875, 7742.6123046875), Angle(18.445833, 155, 0.000000)},
    {Vector(-4396.3129882813, -10219.21484375, 7634.955078125), Angle(18.445833, 150, 0.000000)},
    {Vector(-4501.5703125, -10504.157226563, 7551.5517578125), Angle(18.445833, 145, 0.000000)},
    {Vector(-4625.033203125, -10828.775390625, 7456.8354492188), Angle(18.445833, 140, 0.000000)},
    {Vector(-4750.3149414063, -11129.575195313, 7369.0234375), Angle(18.445833, 135, 0.000000)},
    {Vector(-4876.8666992188, -11406.143554688, 7287.16796875), Angle(18.445833, 130, 0.000000)},
    {Vector(-5013.2641601563, -11677.614257813, 7204.037109375), Angle(18.445833, 125, 0.000000)},
    {Vector(-5178.2055664063, -11957.110351563, 7112.0317382813), Angle(18.445833, 120, 0.000000)},
    {Vector(-5343.6845703125, -12183.345703125, 7029.4233398438), Angle(18.445833, 115, 0.000000)},
    {Vector(-5597.4228515625, -12413.731445313, 6923.0390625), Angle(18.445833, 110, 0.000000)},
    {Vector(-5852.2626953125, -12549.310546875, 6780.03125), Angle(0, 90, 0.000000)},
}

ENT.EscapeAnimationFrames = {
	{Vector(-5852.2626953125, -12549.310546875, 6780.03125), Angle(0, 90, 0.000000)},
	{Vector(-5852.2626953125, -12549.310546875, 6790.03125), Angle(0, 87, 0.000000)},
	{Vector(-5852.2626953125, -12549.310546875, 6800.03125), Angle(0, 85, 0.000000)},
    {Vector(-5880.8408203125, -12502.782226563, 6979.2221679688), Angle(0, 80, 0.000000)},
    {Vector(-5958.9736328125, -12436.532226563, 7041.7143554688), Angle(0, 80, 0.000000)},
    {Vector(-6046.873046875, -12362.000976563, 7112.0180664063), Angle(0, 70, 0.000000)},
    {Vector(-6144.2041015625, -12278.7421875, 7190.0756835938), Angle(0, 60, 0.000000)},
    {Vector(-6227.2416992188, -12198.669921875, 7260.1025390625), Angle(0, 50, 0.000000)},
    {Vector(-6311.0717773438, -12085.654296875, 7345.603515625), Angle(0, 40, 0.000000)},
    {Vector(-6400.787109375, -11898.392578125, 7388.7524414063), Angle(0, 30, 0.000000)},
    {Vector(-6492.7495117188, -11624.46484375, 7528.1596679688), Angle(0, 25, 0.000000)},
    {Vector(-6573.2700195313, -11283.3046875, 7745.4487304688), Angle(0, 20, 0.000000)},
    {Vector(-6682.7368164063, -10842.763671875, 7643.0981445313), Angle(0, 15, 0.000000)},
    {Vector(-6843.7041015625, -10407.516601563, 7628.8295898438), Angle(0, 10, 0.000000)},
    {Vector(-7024.2026367188, -9910.4765625, 7688.5805664063), Angle(0, 5, 0.000000)},
    {Vector(-7139.8896484375, -9582.119140625, 7743.7504882813), Angle(0, 1, 0.000000)},
}

function ENT:LinearMotion(endpos, speed, islast)
if !IsValid(self) then return end
	timer.Remove(self:GetClass().."_linear_motion")

	local ratio = 0
	local time = 0
	local startpos = self:GetPos()

	timer.Create(self:GetClass().."_linear_motion", FrameTime(), 9999999999999, function()
		if !IsValid(self) then return end
	    ratio = speed + ratio
	    time = time + FrameTime()
	    self:SetPos(LerpVector(ratio, startpos, endpos))

	    if self:GetPos():DistToSqr(endpos) < 1 then
	    	self:SetPos(endpos)
	    end

	    if self:GetPos() == endpos then
	    	timer.Remove(self:GetClass().."_linear_motion")
	    	if islast and !isfunction(islast) then
	    		self.PropellerSound:Stop()
	    		local physobj = self:GetPhysicsObject()
				if IsValid(physobj) then physobj:EnableMotion(false) end
	    		self.IsFlying = false
	    		self.IsDriving = false
	    		self:SetBodygroup(2,0)
	    		self:SetBodygroup(3,1)
	    		self:ChangeRotating()
	    		self:AddGestureSequence(self:LookupSequence("door_open"), false)
				--self:ResetSequence(self:LookupSequence("door_opened"))
				--self:ResetSequenceInfo()
				--self:ManipulateBoneAngles(0, Angle(0,90,0))
				self:EmitSound("nextoren/vo/chopper/chopper_evacuate_start_"..math.random(1,7)..".wav", 110, 100, 1.2, CHAN_VOICE, 0, 0)
			elseif isfunction(islast) then
				islast()
			end
	    end
	end)
end

function ENT:LinearAngle(endangle, speed)
if !IsValid(self) then return end
	timer.Remove(self:GetClass().."_linear_angle")

    local ratio = 0
    local startangle = self:GetAngles()
    local startangle_table = startangle:Unpack()
    local endangle_table = endangle:Unpack()
    local startangle_tovector = Vector(startangle[1], startangle[2], startangle[3])
    local endangle_tovector = Vector(endangle[1], endangle[2], endangle[3])

    timer.Create(self:GetClass().."_linear_angle", FrameTime(), 9999999999999, function()
        if !IsValid(self) then return end
        ratio = math.min(ratio + speed, 1)
        self:SetAngles(LerpAngle(ratio, startangle, endangle))

        	
        if startangle_tovector:DistToSqr(endangle_tovector) < 1 then
            self:SetAngles(endangle)
        end

        if self:GetAngles() == endangle then
            timer.Remove(self:GetClass().."_linear_angle")
            return true
        end
    end)
end

function ENT:Initialize()
    self:SetModel("models/scp_helicopter/resque_helicopter.mdl")
    self:SetMoveType(MOVETYPE_NONE)
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetTrigger(true)

    self.IsFlying = true
    self.HelicopterHealth = self.HeliHealth
    self.IsBroken = false
    self.IsEscaping = false  -- флаг побега

    -- Звук пропеллера
    local filt = RecipientFilter()
    filt:AddAllPlayers()
    self.PropellerSound = CreateSound(self, "nextoren/others/helicopter/helicopter_propeller.wav", filt)
    self.PropellerSound:Play()

    -- Начальная позиция
    self:SetPos(self.AnimationFrames[1][1])
    self:SetAngles(self.AnimationFrames[1][2])

    -- Параметры основного маршрута
    self.Path = self.AnimationFrames
    self.CurPathIndex = 1
    self.NextPathIndex = 2
    self.PathProgress = 0
    self.MoveSpeed = 150
    self.AngSpeed = 30   -- не используется напрямую, можно удалить

    -- Параметры для побега (будут инициализированы в Escape)
    self.EscapePath = self.EscapeAnimationFrames
    self.EscapeCurIndex = 1
    self.EscapeNextIndex = 2
    self.EscapeProgress = 0
    self.EscapeSpeed = 100  -- скорость побега (можно подобрать)

    -- Анимация вращения лопастей
    self:ResetSequence(self:LookupSequence("rotating"))
    self:ResetSequenceInfo()
    self:SetBodygroup(2, 3)

    -- Отключаем физику
    self:PhysicsDestroy()
    local physobj = self:GetPhysicsObject()
    if IsValid(physobj) then physobj:EnableMotion(false) end

    -- Таймер для автоматического продвижения анимации
    local remembername = "Frame_Advance_"..self:EntIndex()
    timer.Create(remembername, FrameTime(), 0, function()
        if IsValid(self) then
            self:FrameAdvance()
        else
            timer.Remove(remembername)
        end
    end)
end

function ENT:ChangeRotating(start)

	local unid = "change_playback_"..self:EntIndex()

	timer.Create(unid, FrameTime(), 0, function()

		if !IsValid(self) or (!start and self:GetPlaybackRate() <= 0) or (start and self:GetPlaybackRate() >= 1) then
			timer.Remove(unid)
			return
		end

		if start then
			self:SetPlaybackRate(math.Approach(self:GetPlaybackRate(), 1, FrameTime()/2))
		else
			self:SetPlaybackRate(math.Approach(self:GetPlaybackRate(), 0, FrameTime()/2))
		end

	end)

end

function ENT:Explode(tem)

	if self.Blownup then return end

	local pos = self:GetPos()
	local dmg = 625
	local dmgowner = self

	self.Blownup = true

	local r_inner = 550
	local r_outer = r_inner * 1.15

	for i = 2, #self.AnimationFrames do
		timer.Remove("helicopter__anim_"..tostring(i))
	end

	--util.BlastDamage(self, dmgowner, pos, r_outer, dmg)

	--[[
	local effect = EffectData()
	effect:SetStart(pos)
	effect:SetOrigin(pos)
	effect:SetScale(r_outer)
	effect:SetRadius(r_outer)
	effect:SetMagnitude(dmg)
	util.Effect("Explosion", effect, true, true)]]

	if !self.IsFlying then
		ParticleEffect("gas_explosion_main", self:GetPos(), Angle(0,0,0), game.GetWorld())
		BroadcastLua("ParticleEffect(\"gas_explosion_main\", Vector("..tostring(self:GetPos().x)..", "..tostring(self:GetPos().y)..", "..tostring(self:GetPos().z).."), Angle(0,0,0), game.GetWorld())")
		local dmginfo = DamageInfo()
		dmginfo:SetDamageType(DMG_BLAST)
		dmginfo:SetDamage(450)
		local savepos = self:GetPos()

		sound.Play( "bullet/explode/large_4.wav", savepos, 125, 100, 1.3 )

		self:Remove()

		util.BlastDamageInfo(dmginfo, savepos, 1450)
	else

		local filt = RecipientFilter()
		filt:AddAllPlayers()

		self:SetCollisionGroup(COLLISION_GROUP_WORLD)

		self.PropellerSound:Stop()
		self.PropellerSound = CreateSound(self, "nextoren/others/helicopter/apache_damage_alarm.wav", filt)
		self.PropellerSound:Play()


		local fallpos = GroundPos(self:GetPos())
		self:LinearMotion(fallpos, 0.02, function()
			ParticleEffect("gas_explosion_main", self:GetPos(), Angle(0,0,0), game.GetWorld())
			BroadcastLua("ParticleEffect(\"gas_explosion_main\", Vector("..tostring(self:GetPos().x)..", "..tostring(self:GetPos().y)..", "..tostring(self:GetPos().z).."), Angle(0,0,0), game.GetWorld())")
			local dmginfo = DamageInfo()
			dmginfo:SetDamageType(DMG_BLAST)
			dmginfo:SetDamage(450)
			local savepos = self:GetPos()

			sound.Play( "bullet/explode/large_4.wav", savepos, 125, 100, 1.3 )

			self.NOMOREEXPLOSIONS = true

			self:Remove()

			util.BlastDamageInfo(dmginfo, savepos, 1450)
		end)
		self:Ignite(1000)


		local _timername = "Helicopter_Crush_Animation_"..self:EntIndex()
		timer.Create(_timername, FrameTime(), 999999, function()
			if IsValid(self) then
				local curang = self:GetManipulateBoneAngles(0)
				local curpos = self:GetManipulateBoneAngles(0)
				local yaw = math.Clamp(curang.yaw + math.random(0.5, 2), 0, 360)
				if yaw == 360 then
					yaw = -3.5
				end
				self:ManipulateBonePosition(0, Vector(curpos.x, math.Clamp(curpos.y + math.random(0.5, 2), 0, 70), curpos.z))
				self:ManipulateBoneAngles(0, Angle(0, math.Clamp(curang.yaw + math.random(0.5, 2), 0, 360), math.Clamp(curang.roll + math.random(0.5, 2), 0, 90)))
			else
				timer.Remove(_timername)
			end
		end)

		self.IsBroken = true
	end

	for _, ply in pairs(player.GetAll()) do
		if ply:GTeam() == tem then
			ply:RXSENDNotify("l:ci_choppa_down")
			ply:AddToStatistics("l:choppa_bonus", 100)
		end
	end

end

--[[
function ENT:PhysicsCollide()
	if self.IsBroken and !self.NOMOREEXPLOSIONS then
		ParticleEffect("gas_explosion_main", self:GetPos(), Angle(0,0,0), game.GetWorld())
		BroadcastLua("ParticleEffect(\"gas_explosion_main\", Vector("..tostring(self:GetPos().x)..", "..tostring(self:GetPos().y)..", "..tostring(self:GetPos().z).."), Angle(0,0,0), game.GetWorld())")
		local dmginfo = DamageInfo()
		dmginfo:SetDamageType(DMG_BLAST)
		dmginfo:SetDamage(450)
		local savepos = self:GetPos()

		sound.Play( "bullet/explode/large_4.wav", savepos, 125, 100, 1.3 )

		self.NOMOREEXPLOSIONS = true

		self:Remove()

		util.BlastDamageInfo(dmginfo, savepos, 1450)
	end
end]]

function ENT:Escape()
    if self.IsEscaping or self.Blownup or self.IsBroken then return end

    -- Запускаем анимацию закрытия дверей и прочее
    self:AddGestureSequence(self:LookupSequence("door_close"), false)
    self:ChangeRotating(true)

    timer.Simple(1, function()
        if not IsValid(self) then return end
        self.PropellerSound:Play()
        self:ManipulateBoneAngles(0, Angle(0,0,0))
        self:SetBodygroup(2, 3)
        self:SetBodygroup(4, 0)

        -- Переключаемся в режим побега
        self.IsFlying = false      -- отключаем основной маршрут
        self.IsEscaping = true

        -- Инициализируем параметры побега
        self.EscapeCurIndex = 1
        self.EscapeNextIndex = 2
        self.EscapeProgress = 0
    end)
end


function ENT:Touch(ply)
	if !IsValid(ply) then return end
	if !ply:IsPlayer() then return end
	if ply:GTeam() == TEAM_SPEC then return end
	if !ply:Alive() or ply:Health() <= 0 then return end
	if self.IsDriving != true then return end
	ply:Kill()
end

function ENT:Think()
    -- Старая логика bodygroup (можно оставить, но возможно она конфликтует)
    if self:GetPos() == self.AnimationFrames[#self.AnimationFrames][1] and self.IsDriving == true then
        self:SetBodygroup(1, 1)
        self.IsDriving = false
    end
    if self.IsDriving and self:GetBodygroup(0) != 3 then self:SetBodygroup(0, 3) end
    if !self.IsDriving and self:GetBodygroup(0) != 0 then self:SetBodygroup(0, 0) end

    -- Rotorwash
    if !self.RotorWash then
        self.RotorWash = ents.Create("env_rotorwash_emitter")
        self.RotorWash:SetPos(self:GetPos())
        self.RotorWash:SetParent(self)
        self.RotorWash:Activate()
    end

    -- Уничтожение ракет
    local mypos = self:GetPos()
    local ang = self:GetAngles()
    local pos1, pos2 = mypos + ang:Forward() * -450 + ang:Right() * -150 + ang:Up() * -150,
                       mypos + ang:Forward() * 350 + ang:Right() * 150 + ang:Up() * 150
    for k, v in ipairs(ents.FindInBox(pos1, pos2)) do
        if v:GetClass():find("cw_kk_ins2_projectile_") then
            if !v.Fuse and v.selfDestruct then
                v:selfDestruct()
            end
        end
    end

    -- ДВИЖЕНИЕ (основной маршрут или побег)
    local isMoving = false
    local path, curIdx, nextIdx, progress, speed

    if self.IsEscaping then
        path = self.EscapePath
        curIdx = self.EscapeCurIndex
        nextIdx = self.EscapeNextIndex
        progress = self.EscapeProgress
        speed = self.EscapeSpeed
        isMoving = true
    elseif self.IsFlying and not self.IsBroken and not self.Blownup then
        path = self.Path
        curIdx = self.CurPathIndex
        nextIdx = self.NextPathIndex
        progress = self.PathProgress
        speed = self.MoveSpeed
        isMoving = true
    end

    if isMoving and nextIdx and nextIdx <= #path then
        local p1 = path[curIdx][1]
        local p2 = path[nextIdx][1]
        local segLength = p1:Distance(p2)
        local step = speed * FrameTime() / segLength
        progress = progress + step

        -- Переход к следующему сегменту
        if progress >= 1 then
            curIdx = nextIdx
            nextIdx = nextIdx + 1
            progress = 0

            -- Достигнут конец маршрута
            if nextIdx > #path then
                if self.IsEscaping then
                    -- Завершение побега: удаляем вертолёт
                    self:Remove()
                    return
                else
                    -- Завершение основного маршрута: действия как в islast
                    self.PropellerSound:Stop()
                    local physobj = self:GetPhysicsObject()
                    if IsValid(physobj) then physobj:EnableMotion(false) end
                    self.IsFlying = false
                    self.IsDriving = false
                    self:SetBodygroup(2, 0)
                    self:SetBodygroup(3, 1)
                    self:ChangeRotating()
                    self:AddGestureSequence(self:LookupSequence("door_open"), false)
                    self:EmitSound("nextoren/vo/chopper/chopper_evacuate_start_"..math.random(1,7)..".wav", 110, 100, 1.2, CHAN_VOICE, 0, 0)

                    -- Сбрасываем указатели, чтобы больше не двигаться
                    self.NextPathIndex = nil
                    return
                end
            else
                -- Обновляем индексы и прогресс для следующего кадра
                p1 = path[curIdx][1]
                p2 = path[nextIdx][1]
            end
        end

        -- Базовая позиция и угол
        local basePos = LerpVector(progress, p1, p2)
        local baseAng = LerpAngle(progress, path[curIdx][2], path[nextIdx][2])

        -- ПОКАЧИВАНИЯ (для любого движения)
        local time = CurTime()
        local posAmp = self.IsEscaping and 8 or 5    -- чуть больше при побеге?
        local angAmp = self.IsEscaping and 4 or 3

        local dx = math.sin(time * 1.3) * posAmp * 0.7 + math.cos(time * 2.1) * posAmp * 0.3
        local dy = math.sin(time * 1.7) * posAmp * 0.6 + math.cos(time * 2.4) * posAmp * 0.4
        local dz = math.sin(time * 2.2) * posAmp * 0.5 + math.cos(time * 1.8) * posAmp * 0.5

        local dPitch = math.sin(time * 1.1) * angAmp * 0.8 + math.cos(time * 1.9) * angAmp * 0.2
        local dYaw   = math.sin(time * 1.5) * angAmp * 0.6 + math.cos(time * 2.3) * angAmp * 0.4
        local dRoll  = math.sin(time * 1.9) * angAmp * 0.7 + math.cos(time * 1.4) * angAmp * 0.3

        local newPos = basePos + Vector(dx, dy, dz)
        local newAng = Angle(baseAng.p + dPitch, baseAng.y + dYaw, baseAng.r + dRoll)

        self:SetPos(newPos)
        self:SetAngles(newAng)

        -- Сохраняем обновлённые значения обратно в self
        if self.IsEscaping then
            self.EscapeCurIndex = curIdx
            self.EscapeNextIndex = nextIdx
            self.EscapeProgress = progress
        else
            self.CurPathIndex = curIdx
            self.NextPathIndex = nextIdx
            self.PathProgress = progress
        end
    end

    self:NextThink(CurTime() + FrameTime())
    return true
end

function ENT:OnTakeDamage( dmginfo )
	--self:Escape()
	if self.NOMOREEXPLOSIONS or self.Blownup then return end
	if dmginfo:GetDamageType() == DMG_BLAST and IsValid(dmginfo:GetAttacker()) and dmginfo:GetAttacker():IsPlayer() and dmginfo:GetAttacker():GTeam() == TEAM_CHAOS then
		self:Explode(TEAM_CHAOS)
	end

	if dmginfo:GetDamageType() == DMG_BLAST and IsValid(dmginfo:GetAttacker()) and dmginfo:GetAttacker():IsPlayer() and dmginfo:GetAttacker():GTeam() == TEAM_GRU then
		self:Explode(TEAM_GRU)
	end


	if IsValid(dmginfo:GetAttacker()) and dmginfo:GetAttacker():IsPlayer() and dmginfo:GetAttacker():GTeam() == TEAM_GRU then
		if GRU_Objective != "Срыв эвакуации" then
			dmginfo:GetAttacker():RXSENDNotify(Color(255,0,0), "l:gru_psycho_pt1 ", color_white, "l:gru_psycho_pt2")
			return
		end
		--local Ef = EffectData()
		--Ef:SetOrigin(dmginfo:GetDamagePosition())
		--Ef:SetEntity(self)
		--util.Effect("helicopter_impact", Ef)
		self.HelicopterHealth = self.HelicopterHealth - dmginfo:GetDamage()
		if self.HelicopterHealth <= 0 then
			self:Explode(TEAM_GRU)
		end
	end

	return dmginfo:GetDamage()
end