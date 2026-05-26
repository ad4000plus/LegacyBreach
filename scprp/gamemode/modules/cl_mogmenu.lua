MainMogFrame = MainMogFrame or {}
--MainMogFrame.comand_chars = MainMogFrame.comand_chars or {}

net.Receive("Breach:SENDMOGVIStoCLIENT", function(len, ply)
	local C_1_1 = net.ReadString()
	local C_1_2 = net.ReadString()
	local C_1_3 = net.ReadTable()
	local C_1_4 = net.ReadInt(8)
	local C_2_1 = net.ReadString()
	local headmat = net.ReadString()
	local ply = net.ReadPlayer()
	local animatia_table = {
		--"0_gangnam",
		--"wos_fn_intensity",
		--"wos_fn_rambunctious",
		--"wos_fn_zany",
		--"0_twerk",
		"idle_passive",
		--"roofidle2",
		--"mpf_pistolidle2",
		--"mpf_pistolidle1",
		--"mpf_idle_baton",
		--"mpf_harrassidle",
		--"mpf_busyidle2",
		"idle_relaxed_ar2_1",
		"idle_relaxed_ar2_2",
		"idle_relaxed_ar2_3",
		"idle_relaxed_ar2_4",
		"idle_relaxed_ar2_5",
		"idle_relaxed_ar2_6",
		"idle_relaxed_ar2_7",
		"idle_relaxed_ar2_8",
		"idle_relaxed_ar2_9",
		--"",
		--"",
		--"",
		--"",
		--"",
		--"0_gangnam",
		--"0_gangnam",
		--"0_gangnam",
		--"0_gangnam",
	}
    if ply:SteamID64() == LocalPlayer():SteamID64() then return end
	--for k,v in pairs(MainMogFrame.comand_chars) do
	--	if v.steamid == ply:SteamID64() then
	--		table.RemoveByValue(MainMogFrame.comand_chars,v)
	--		v:Remove()
	--	end
	--end
	local pos = nil
	for k,v in pairs(ents.GetAll()) do
		if v:GetModel() == "models/cultist/humans/mog/mog.mdl" and v:GetClass() == "base_gmodentity" and v.steamid == ply:SteamID64() then
			pos = v:GetPos()
			v:Remove()
		end
	end
    if LocalPlayer():GetModel() != "models/cultist/humans/mog/mog.mdl" then return end
	MainMogFrame.comand_charsBut = ents.CreateClientside( "base_gmodentity" )
	MainMogFrame.comand_charsBut.steamid = ply:SteamID64()
	local character = MainMogFrame.comand_charsBut
	character:SetPos( pos )
	character:SetAngles( Angle( 2.835353, -100.405533, -0 ) )
	character:SetModel( LocalPlayer():GetModel() )
	character:Spawn()
	character:SetSequence( table.Random(animatia_table) )
	character:SetCycle( 0 )
	character:SetPlaybackRate( 1 )
	local vec = Vector(0,0,2)
	local seq = character:LookupSequence(table.Random(animatia_table))
	local nextblink = SysTime() + math.Rand(0.1,1)
	local blink_tar = NULL
	local blink_id = character:GetFlexIDByName("Eyes")
	local gesturelist = {
		"hg_chest_twistL",
		"HG_TURNR",
		"HG_TURNL"
	}
	print("создал")
	local nextgesture = SysTime() + math.Rand(0.1, 1)
	local blinkback = false
	local blinklerp = 0
	local doblink = false
	local blink_speed = 7
	local lookaround_val = 0
	local nextlookaround = SysTime() + math.Rand(3,10)
	local lookaroundendtime = 0
	local lookingaround = false
	local waitbegin = false
	local reverse_look = false
	local headang = Angle(0,0,0)
	local headid = character:LookupBone("ValveBiped.Bip01_Head1")
	local headid2 = character:LookupBone("ValveBiped.Bip01_Neck1")
	local currentBodygroups = {}
	local currentWep = C_2_1
	local currenthell = {}
	local currentskin = 0
	local currentgaz = false
	local currentnvg = {}
	local currenthead = "models/cultist/heads/male/male_head_15.mdl"
	for i = 0, 7 do
		currentBodygroups[i] = 0
	end
	local localweptype = currentWep
	character.AutomaticFrameAdvance = true
	local cycle = 0
	local origin_angle = Vector( 0, 10, 180 )
	local handsid2 = character:LookupAttachment('anim_attachment_RH')
	local hands2 = character:GetAttachment( handsid2 )
	local weapon = ents.CreateClientside("base_gmodentity")
	weapon:SetModel("models/weapons/w_cw_kk_ins2_rpk_tac.mdl")
	weapon:SetPos(hands2.Pos)
	weapon:SetAngles(hands2.Ang)
	weapon:SetMoveType(MOVETYPE_NONE)
	weapon:Spawn()
	character.Think = function( self )
		self:NextThink( CurTime() )
		self:SetCycle( math.Approach( cycle, 1, FrameTime() * 0.2 ) )
		cycle = self:GetCycle()
		weapon:SetModel(weapons.Get( localweptype ).WorldModel)
		handsid2 = character:LookupAttachment('anim_attachment_RH')
		hands2 = character:GetAttachment( handsid2 )
		if hands2 then
			if localweptype:find("medkit") then
				weapon:SetPos(hands2.Pos )
				weapon:SetAngles(Angle(hands2.Ang.x + 90,hands2.Ang.y,hands2.Ang.z))
				weapon:SetSkin(weapons.Get( localweptype ).Skin)
			else
				weapon:SetPos(hands2.Pos )
				weapon:SetAngles(hands2.Ang)
			end
		end
		return true
	end
    function character:Draw()
		self:DrawModel()
		if nextgesture <= SysTime() then
			self:SetLayerSequence(0, self:LookupSequence(gesturelist[math.random(1, #gesturelist)]))
			self:SetLayerCycle(0.4)
			nextgesture = SysTime() + math.Rand(0.1, 5.5)
		end
		if SysTime() >= nextblink and !doblink and IsValid(blink_tar) then
			nextblink = SysTime() + math.Rand(0.5,2.6)
			blinkback = false
			blinklerp = 0
			doblink = true
			blink_speed = math.Rand(7,10)
		end
		if nextlookaround <= SysTime() and !lookingaround then
			lookingaround = true
		end
		if lookingaround then
			if lookaroundendtime <= SysTime() and !waitbegin then
				lookaround_val = math.Approach(lookaround_val, 1, FrameTime()/2)
				if lookaround_val == 1 then
					lookaroundendtime = SysTime() + 3
					waitbegin = true
				end
			elseif lookaround_val >= 0 and lookaroundendtime <= SysTime() and waitbegin then
				lookaround_val = math.Approach(lookaround_val, 0, FrameTime()/2)
				if lookaround_val == 0 then
					reverse_look = !reverse_look
					waitbegin = false
					lookingaround = false
					nextlookaround = SysTime() + math.Rand(5,10)
				end
			end
			local mul = 10
			if reverse_look then
				mul = -20
			end
			local easeval = math.ease.OutQuint(lookaround_val)
			if waitbegin then
				easeval = math.ease.InQuart(lookaround_val)
			end
			headang.r = easeval*mul
			self:ManipulateBoneAngles(headid, headang)
			self:ManipulateBoneAngles(headid2, Angle(0,0,(easeval*.4)*mul))
		end
		if doblink and blink_id and IsValid(blink_tar) then
			if blinkback then
				blinklerp = math.Approach(blinklerp, 0, FrameTime()*blink_speed)
			else
				blinklerp = math.Approach(blinklerp, 1, FrameTime()*blink_speed)
			end
			if blinklerp == 1 then
				blinkback = true
			end
			blink_tar:SetFlexWeight(blink_id, blinklerp)
			if blinkback and blinklerp == 0 then
				doblink = false
			end
		end
		if self:GetCycle() == 1 then self:SetCycle(0) end
		self:SetCycle(math.Approach(self:GetCycle(), 1, 0.00039172791875899))
	end
	function character:OnRemove()
        if IsValid(weapon) then
            weapon:Remove()
        end
    end
	if C_1_1 != "а нету" then
	ClientBoneMerge(character,C_1_1)
	end
	local head = ClientBoneMerge(character,C_1_2)
	if C_1_2 != "models/cultist/humans/balaclavas_new/mog_hazmat.mdl" then
		head:SetSubMaterial(0,headmat)
	end
	character:SetSkin(C_1_4)
	for bodygroup, value in pairs(C_1_3) do
		character:SetBodygroup(bodygroup, value)
	end
	--for _, bonemerge in pairs(role:LookupBonemerges()) do
	--	if !IsValid(bonemerge) then continue end
	--	local head
	--	if bonemerge:GetModel():find('/balaclavas_new/') then
	--		head = ClientBoneMerge(character,"models/cultist/heads/male/male_head_15.mdl",bonemerge:GetSubMaterial(0))
	--		character.HeadMat = bonemerge:GetSubMaterial(0)
	--		--head:SetSubMaterial(0,character.HeadMat)
	--	end
	--end
	--table.insert(MainMogFrame.comand_chars,MainMogFrame.comand_charsBut)
	MainMogFrame.comand_chars[#MainMogFrame.comand_chars + 1] = MainMogFrame.comand_charsBut
	--if true then return end


	
end)

--[[
⠀⠀⠀⠀     ⠀⠀⡔⠠⢤⣄⡀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⡴⠒⠒⠒⠒⠒⠶⠦⠄⢹⣄⠀⠀⠑⠄⣀⡠⠤⠴⠒⠒⠒⠀⠀
⢇⠀⠀⠀⠀⠀⠀⠐⠋⠀⠒⠂⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢠⠀
⠈⢆⠀⠀⠀⠀⡤⠤⣄⠀⠀⠀⠀⡤⠤⢄⠀⠀⠀⠀⠀⣠⠃⠀
⠀⡀⠑⢄⡀⡜⠀⡜⠉⡆⠀⠀⠀⡎⠙⡄⠳⡀⢀⣀⣜⠁⠀⠀
⠀⠹⣍⠑⠀⡇⠀⢣⣰⠁⠀⠀⠀⠱⣠⠃⠀⡇⠁⣠⠞⠀⠀⠀
⠀⠀⠀⡇⠔⣦⠀⠀⠀⠈⣉⣀⡀⠀⠀⠰⠶⠖⠘⢧⠀⠀⠀⠀
⠀⠀⠰⠤⠐⠤⣀⡀⠀⠈⠑⣄⡁⠀⡀⣀⠴⠒⠀⠒⠃⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠘⢯⡉⠁⠀⠀⠀⠀⠉⢆⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⢀⣞⡄⠀⠀⠀⠀⠀⠀⠈⡆⠀⠀
You like coding, don't you? 

:3 :3 :3 :3 :3 :3 :3 :3 :3 :3 :3

HAAVEE FUNNNN!!! >:3

--]]

local originalViewData = nil
local cameraSwayTime = 0
local swayStartTime = 0

surface.CreateFont("MogM_16", {
  font = "Hitmarker Normal",
  size = ScreenScale( 16 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_12", {
  font = "Hitmarker Normal",
  size = ScreenScale( 12 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_10", {
  font = "Hitmarker Normal",
  size = ScreenScale( 10 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_8", {
  font = "Hitmarker Normal",
  size = ScreenScale( 8 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_7", {
  font = "Hitmarker Normal",
  size = ScreenScale( 7 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_6", {
  font = "Hitmarker Normal",
  size = ScreenScale( 6 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_5", {
  font = "Hitmarker Normal",
  size = ScreenScale( 5 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_4", {
  font = "Hitmarker Normal",
  size = ScreenScale( 4 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

surface.CreateFont("MogM_3", {
  font = "Hitmarker Normal",
  size = ScreenScale( 3 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

concommand.Add("camera_move_to", function()
    originalViewData = {
        pos = LocalPlayer():EyePos(),
        angles = LocalPlayer():EyeAngles()
    }
    
    swayStartTime = CurTime()
    
    hook.Add("CalcView", "CustomCameraView", function(ply, pos, angles, fov)
        local view = {}
        
        cameraSwayTime = CurTime() - swayStartTime
        
        local swayX = math.sin(cameraSwayTime * 0.7) * 0.3
        local swayY = math.cos(cameraSwayTime * 0.5) * 0.2
        local swayZ = math.sin(cameraSwayTime * 0.3) * 0.1
        
        view.origin = Vector(7552.584961, -4492.091309, 60)
        view.angles = Angle(
            6.174009 + swayX,
            126.334579 + swayY,
            0.000000 + swayZ
        )
        view.fov = fov
        view.drawviewer = true
        
        return view
    end)
    
    gui.EnableScreenClicker(false)
    input.SetCursorPos(ScrW() / 2, ScrH() / 2)
end)

concommand.Add("camera_reset", function()
    hook.Remove("CalcView", "CustomCameraView")
    
    if originalViewData then
        LocalPlayer():SetEyeAngles(originalViewData.angles)
        originalViewData = nil
    end
    
    gui.EnableScreenClicker(true)
end)


local sin, cos, rad = math.sin, math.cos, math.rad
local rad0 = rad(0)
local function DrawCircle(x, y, radius, seg)
  local cir = {
    {x = x, y = y}
  }
  for i = 0, seg do
    local a = rad((i / seg) * -360)
    table.insert(cir, {x = x + sin(a) * radius, y = y + cos(a) * radius})
  end
  table.insert(cir, {x = x + sin(rad0) * radius, y = y + cos(rad0) * radius})
  surface.DrawPoly(cir)
end

function mog_menu()

	-- Функции поиска элемента по идентификатору в конфигурациях
	local function FindInConfig(configList, key, value)
	    if not value then return configList[1] end -- если нет значения, берём первый (пустой)
	    for _, item in ipairs(configList) do
	        if item[key] == value then
	            return item
	        end
	    end
	    return configList[1] -- если не найдено, возвращаем дефолт
	end

	local function FindHelmet(model)
	    return FindInConfig(MogConfigurations.helmets, "model", model)
	end

	local function FindFace(model)
	    return FindInConfig(MogConfigurations.faces, "model", model)
	end

	local function FindArmor(name)
	    return FindInConfig(MogConfigurations.armor, "name", name)
	end

	local function FindSkin(skin)
	    -- skin это число, ищем по skin
	    if skin == nil then return MogConfigurations.skins[1] end
	    for _, item in ipairs(MogConfigurations.skins) do
	        if item.skin == skin then
	            return item
	        end
	    end
	    return MogConfigurations.skins[1]
	end

	local function FindPrimary(name)
	    return FindInConfig(MogConfigurations.primary_weapons, "name", name)
	end

	local function FindSecondary(name)
	    return FindInConfig(MogConfigurations.secondary_weapons, "name", name)
	end

	local function FindNVG(name)
	    return FindInConfig(MogConfigurations.nvgs, "name", name)
	end

	local function FindGasMask(name)
	    return FindInConfig(MogConfigurations.gasmasks, "name", name)
	end

	local function FindMedkit(name)
	    return FindInConfig(MogConfigurations.medkits, "name", name)
	end

	local function FindConsumable(name)
	    return FindInConfig(MogConfigurations.consumables, "name", name)
	end

	local function FindHPAbility(name)
	    return FindInConfig(MogConfigurations.health_abilities, "name", name)
	end

	local function FindSpeedAbility(name)
	    return FindInConfig(MogConfigurations.speed_abilities, "name", name)
	end

	local function FindSpecial(name)
	    return FindInConfig(MogConfigurations.special_equipment, "name", name)
	end
	
	--if !client:GetNWBool("Dolboeeb") then return end
	local client = LocalPlayer()
	local ply = client

	local gU = Material("vgui/gradient_up")
	local gD = Material("vgui/gradient_down")
	local gR = Material("vgui/gradient-r")
	local gL = Material("vgui/gradient-l")
	
	local C_1_1 = MogConfigurations.helmets[1]
	local C_1_2 = MogConfigurations.faces[1]
	local C_1_3 = MogConfigurations.armor[1]
	local C_1_4 = MogConfigurations.skins[1]
	local C_2_1 = MogConfigurations.primary_weapons[1]
	local C_2_2 = MogConfigurations.secondary_weapons[1]
	local C_2_3 = MogConfigurations.nvgs[1]
	local C_2_4 = MogConfigurations.gasmasks[1]
	local C_2_5 = MogConfigurations.medkits[1]
	local C_2_6 = MogConfigurations.consumables[1]
	local C_3_1 = MogConfigurations.health_abilities[1]
	local C_3_2 = MogConfigurations.speed_abilities[1]
	local C_3_3 = MogConfigurations.special_equipment[1]

	MainMogFrame = vgui.Create("DFrame")
	MainMogFrame:SetPos(ScrW() / 4086, ScrH() / 4086)
	MainMogFrame:SetSize(ScrW(), ScrH())
	MainMogFrame:SetDraggable(false)
	MainMogFrame:ShowCloseButton(false)
    MainMogFrame:SetAlpha(0)
	MainMogFrame:AlphaTo(255,10)
	local team_tg = table.Random({"ALPHA","BETA","GAMMA","DELTA","ZETA","ETA","IOTA"})
	local number_tg = math.random(1,99)
	--MainMogFrame:SetZPos(OverHidePanel:GetZPos() - 1)
	--timer.Simple(6, function()
		gui.EnableScreenClicker( true )
	--	MainMogFrame:SetZPos(MainMogFrame:GetZPos() + 1)
	--	MainMogFrame:SetMouseInputEnabled( true )
	--end)
	MainMogFrame:SetTitle("")
	gui.EnableScreenClicker( true )
	MainMogFrame.comand_chars = MainMogFrame.comand_chars or {}
	MainMogFrame:SetMouseInputEnabled( true )
    MainMogFrame.Wallet = GetRoleTableSH(LocalPlayer():GetRoleName()).wallet or 200
	if LocalPlayer():IsDonator() then MainMogFrame.Wallet = 500 end
	local avatar = vgui.Create("AvatarImage", MainMogFrame)
    avatar:SetPlayer(LocalPlayer(), 64)
    avatar:SetSize(ScrH() / 24,ScrH() / 24)
	avatar:SetPos(ScrW() / 1.057, ScrH() / 6.9 - ScrH() / 12)
	avatar:SetPaintedManually(true)
    --avatar:SetPaintedManually(true)
	local hsiz = ScrH() / 12
	MainMogFrame.Paint = function( self, w, h )
		surface.SetMaterial(gU)
		surface.SetDrawColor(0,0,0)
		surface.DrawTexturedRect(0, h/2, w, h/2)
		--surface.SetDrawColor( 255, 255, 255, 255 )
		--surface.SetMaterial( Material("nextoren/mog/MainFon4.png") )
		--surface.DrawTexturedRect( 0, 0, w, h )
		--DrawBlurRect(w / 32, h / 32 , w / 3.2, h / 10)
		--surface.SetDrawColor(0, 0, 0, 255)
        --surface.DrawOutlinedRect(w / 1.5, h / 32 , w / 3.2, h / 10, 1)
		--SigmaYgliDraw(w / 1.5, h / 32 , w / 3.2, h / 10, Color(255,255,255), ScrW() / 64)
		--SigmaYgliDraw(w / 64, h / 32 , w / 3.2, h / 10, Color(255,255,255), ScrW() / 64)
		--render.ClearStencil()
      	--render.SetStencilEnable(true)
--
      	--render.SetStencilWriteMask(1)
      	--render.SetStencilTestMask(1)
--
      	--render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
      	--render.SetStencilPassOperation(STENCILOPERATION_ZERO)
      	--render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
      	--render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
      	--render.SetStencilReferenceValue(1)
--
      	--draw.NoTexture()
      	--surface.SetDrawColor(color_black)
      	--DrawCircle(ScrW() / 1.044, ScrH() / 6 - ScrH() / 12 , hsiz / 2 / 2, hsiz / 2 / 2)
--
      	--render.SetStencilFailOperation(STENCILOPERATION_ZERO)
      	--render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
      	--render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
      	--render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
      	--render.SetStencilReferenceValue(1)
--
      	--avatar:PaintManual()
--
      	--render.SetStencilEnable(false)
      	--render.ClearStencil()
--
		--draw.SimpleText(team_tg.."-"..number_tg, "ImpactBig", w / 1.495, h / 5.3 - ScrH() / 18, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
		--draw.SimpleText(LocalPlayer():GetNamesurvivor(), "ImpactSmall", w / 1.065, h / 12, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		--draw.SimpleText(GetLangRole(LocalPlayer():GetRoleName()), "ImpactBig", w / 1.495, h / 7 - ScrH() / 8.7, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)


	end

	

	MainMogFrame.character = ents.CreateClientside( "base_gmodentity" )
	local character = MainMogFrame.character
	character:SetPos( Vector(7516.0668945313, -4475.4716796875, 1.3310508728027) )
	character:SetAngles( Angle( 2.835353, 0.405533, -0 ) )
	character:SetModel( LocalPlayer():GetModel() )
	character:Spawn()
	character:SetSequence( "p_ar2_relaxedloop" )
	character:SetCycle( 0 )
	character:SetPlaybackRate( 1 )
	local vec = Vector(0,0,2)
	local seq = character:LookupSequence("p_ar2_relaxedloop")
	local nextblink = SysTime() + math.Rand(0.1,1)
	local blink_tar = NULL
	local blink_id = character:GetFlexIDByName("Eyes")
	local gesturelist = {
		"hg_chest_twistL",
		"HG_TURNR",
		"HG_TURNL"
	}
	local nextgesture = SysTime() + math.Rand(0.1, 1)
	local blinkback = false
	local blinklerp = 0
	local doblink = false
	local blink_speed = 7
	local lookaround_val = 0
	local nextlookaround = SysTime() + math.Rand(3,10)
	local lookaroundendtime = 0
	local lookingaround = false
	local waitbegin = false
	local reverse_look = false
	local headang = Angle(0,0,0)
	local headid = character:LookupBone("ValveBiped.Bip01_Head1")
	local headid2 = character:LookupBone("ValveBiped.Bip01_Neck1")
	local currentBodygroups = {}
	local currentWep = "cw_kk_ins2_cq300"
	local currenthell = {}
	local currentskin = 0
	local currentgaz = false
	local currentnvg = {}
	local currenthead = "models/cultist/heads/male/male_head_15.mdl"
	for i = 0, 7 do
		currentBodygroups[i] = 0
	end
	local localweptype = currentWep
	character.AutomaticFrameAdvance = true
	local cycle = 0
	local origin_angle = Vector( 0, 10, 180 )

	local handsid2 = character:LookupAttachment('anim_attachment_RH')
	local hands2 = character:GetAttachment( handsid2 )

	local weapon = ents.CreateClientside("base_gmodentity")
	weapon:SetModel("models/weapons/w_cw_kk_ins2_rpk_tac.mdl")
	weapon:SetPos(hands2.Pos)
	weapon:SetAngles(hands2.Ang)
	weapon:SetMoveType(MOVETYPE_NONE)
	weapon:Spawn()

	character.Think = function( self )

		self:NextThink( CurTime() )
		self:SetCycle( math.Approach( cycle, 1, FrameTime() * 0.2 ) )
		cycle = self:GetCycle()
		weapon:SetModel(weapons.Get( localweptype ).WorldModel)
		handsid2 = character:LookupAttachment('anim_attachment_RH')
		hands2 = character:GetAttachment( handsid2 )
		if hands2 then
			if localweptype:find("medkit") then
				weapon:SetPos(hands2.Pos )
				weapon:SetAngles(Angle(hands2.Ang.x + 90,hands2.Ang.y,hands2.Ang.z))
				weapon:SetSkin(weapons.Get( localweptype ).Skin)
			else
				weapon:SetPos(hands2.Pos )
				weapon:SetAngles(hands2.Ang)
			end
		end
		return true

	end
    function character:Draw()
		self:DrawModel()
		if nextgesture <= SysTime() then
			self:SetLayerSequence(0, self:LookupSequence(gesturelist[math.random(1, #gesturelist)]))
			self:SetLayerCycle(0.4)
			nextgesture = SysTime() + math.Rand(0.1, 5.5)
		end
		if SysTime() >= nextblink and !doblink and IsValid(blink_tar) then
			nextblink = SysTime() + math.Rand(0.5,2.6)
			blinkback = false
			blinklerp = 0
			doblink = true
			blink_speed = math.Rand(7,10)
		end
		if nextlookaround <= SysTime() and !lookingaround then
			lookingaround = true
		end
		if lookingaround then
			if lookaroundendtime <= SysTime() and !waitbegin then
				lookaround_val = math.Approach(lookaround_val, 1, FrameTime()/2)
				if lookaround_val == 1 then
					lookaroundendtime = SysTime() + 3
					waitbegin = true
				end
			elseif lookaround_val >= 0 and lookaroundendtime <= SysTime() and waitbegin then
				lookaround_val = math.Approach(lookaround_val, 0, FrameTime()/2)
				if lookaround_val == 0 then
					reverse_look = !reverse_look
					waitbegin = false
					lookingaround = false
					nextlookaround = SysTime() + math.Rand(5,10)
				end
			end
			local mul = 10
			if reverse_look then
				mul = -20
			end
			local easeval = math.ease.OutQuint(lookaround_val)
			if waitbegin then
				easeval = math.ease.InQuart(lookaround_val)
			end
			headang.r = easeval*mul
			self:ManipulateBoneAngles(headid, headang)
			self:ManipulateBoneAngles(headid2, Angle(0,0,(easeval*.4)*mul))
		end
		if doblink and blink_id and IsValid(blink_tar) then
			if blinkback then
				blinklerp = math.Approach(blinklerp, 0, FrameTime()*blink_speed)
			else
				blinklerp = math.Approach(blinklerp, 1, FrameTime()*blink_speed)
			end
			if blinklerp == 1 then
				blinkback = true
			end
			blink_tar:SetFlexWeight(blink_id, blinklerp)
			if blinkback and blinklerp == 0 then
				doblink = false
			end
		end
		if self:GetCycle() == 1 then self:SetCycle(0) end
		self:SetCycle(math.Approach(self:GetCycle(), 1, 0.00039172791875899))
	end



	function character:OnRemove()
        if IsValid(weapon) then
            weapon:Remove()
        end
    end
--
	for _, bonemerge in pairs(client:LookupBonemerges()) do
		if !IsValid(bonemerge) then continue end
		local head
		if bonemerge:GetModel():find('/balaclavas_new/') then
			head = ClientBoneMerge(character,"models/cultist/heads/male/male_head_15.mdl",bonemerge:GetSubMaterial(0))
			character.HeadMat = bonemerge:GetSubMaterial(0)
			--head:SetSubMaterial(0,character.HeadMat)
		end
	end
--
	--if LocalPlayer():GetRoleName() == role.TG_Com then
	--	character:BoneMerged("models/cultist/humans/mog/head_gear/helmet_beret.mdl")
	--end
--
	--if character.BoneMergedEnts then
	--	for _, bnm in pairs(character.BoneMergedEnts) do
	--		local mdl = bnm:GetModel()
	--		if mdl:find("male_head") or mdl:find("fat") or mouth_allowed_models[mdl] then
	--			blink_tar = bnm
	--			blink_id = blink_tar:GetFlexIDByName("Eyes")
	--		end
	--	end
	--else
	--	if client:GetModel():find("scp_special") or mouth_allowed_playermodels[client:GetModel()] then
	--		blink_tar = character
	--	end
	--end


    --

	--for id, role in pairs(player.GetAll()) do
    --    if role:GTeam() == TEAM_GUARD and role:GetModel() == "models/cultist/humans/mog/mog.mdl" then
	--	    --MainMogFrame.comand_chars[#MainMogFrame.comand_chars + 1] = {name = role:GetNamesurvivor(), ply = role, id = id, max = 3, level = 12}
    --    end
	--end

	local pos_golov = {
		Vector(7571.3842773438, -4363.244140625, 1.3310508728027),
		Vector(7534.1958007813, -4364.611328125, 1.3310508728027),
		Vector(7491.31640625, -4381.5556640625, 1.3310508728027),
		Vector(7551.3442382813, -4319.8920898438, 1.3310508728027),
		Vector(7496.892578125, -4328.4682617188, 1.3310508728027),
		Vector(7575.826171875, -4283.138671875, 1.3310508728027),
		Vector(7533.2021484375, -4266.9443359375, 1.3310508728027),
		Vector(7492.6875, -4289.8520507813, 1.3310508728027),
		Vector(7566.1147460938, -4232.7534179688, 1.3310508728027),
		Vector(7497.6650390625, -4241.6459960938, 1.3310508728027),
		Vector(7526.3510742188, -4204.4169921875, 1.3310508728027),
		Vector(7576.7817382813, -4189.388671875, 1.3310508728027),
		Vector(7491.9135742188, -4195.9760742188, 1.3310508728027),
		Vector(7557.2143554688, -4420.7412109375, 1.3310508728027),
		Vector(7507.1728515625, -4439.3110351563, 1.3310508728027),
		Vector(7526.763671875, -4406.9638671875, 1.3310508728027),
		Vector(7527.3784179688, -4309.5146484375, 1.3310508728027),
	}

	local animatia_table = {
		--"0_gangnam",
		--"wos_fn_intensity",
		--"wos_fn_rambunctious",
		--"wos_fn_zany",
		--"0_twerk",
		"idle_passive",
		--"roofidle2",
		--"mpf_pistolidle2",
		--"mpf_pistolidle1",
		--"mpf_idle_baton",
		--"mpf_harrassidle",
		--"mpf_busyidle2",
		"idle_relaxed_ar2_1",
		"idle_relaxed_ar2_2",
		"idle_relaxed_ar2_3",
		"idle_relaxed_ar2_4",
		"idle_relaxed_ar2_5",
		"idle_relaxed_ar2_6",
		"idle_relaxed_ar2_7",
		"idle_relaxed_ar2_8",
		"idle_relaxed_ar2_9",
		--"",
		--"",
		--"",
		--"",
		--"",
		--"0_gangnam",
		--"0_gangnam",
		--"0_gangnam",
		--"0_gangnam",
	}
	
	for id, role in pairs(player.GetAll()) do
		--if role != imper() then return end
		if role:SteamID64() == LocalPlayer():SteamID64() then continue end
		if role:GTeam() != TEAM_GUARD or role:GetModel() != "models/cultist/humans/mog/mog.mdl" then continue end
		local pos = table.Random(pos_golov)
		table.RemoveByValue(pos_golov,pos)
		local character = ents.CreateClientside( "base_gmodentity" )
		local me = character
		local anim = table.Random(animatia_table)
		character.steamid = role:SteamID64()
		--local character = MainMogFrame.comand_charsBut
		character:SetPos( pos )
		character:SetAngles( Angle( 2.835353, -100.405533, -0 ) )
		character:SetModel( LocalPlayer():GetModel() )
		character:Spawn()
		character:SetSequence( anim )
		character:SetCycle( 0 )
		character:SetPlaybackRate( 1 )
		local vec = Vector(0,0,2)
		local seq = character:LookupSequence(anim)
		local nextblink = SysTime() + math.Rand(0.1,1)
		local blink_tar = NULL
		local blink_id = character:GetFlexIDByName("Eyes")
		local gesturelist = {
			"hg_chest_twistL",
			"HG_TURNR",
			"HG_TURNL"
		}
		print("создал")
		local nextgesture = SysTime() + math.Rand(0.1, 1)
		local blinkback = false
		local blinklerp = 0
		local doblink = false
		local blink_speed = 7
		local lookaround_val = 0
		local nextlookaround = SysTime() + math.Rand(3,10)
		local lookaroundendtime = 0
		local lookingaround = false
		local waitbegin = false
		local reverse_look = false
		local headang = Angle(0,0,0)
		local headid = character:LookupBone("ValveBiped.Bip01_Head1")
		local headid2 = character:LookupBone("ValveBiped.Bip01_Neck1")
		local currentBodygroups = {}
		local currentWep = "cw_kk_ins2_cq300"
		local currenthell = {}
		local currentskin = 0
		local currentgaz = false
		local currentnvg = {}
		local currenthead = "models/cultist/heads/male/male_head_15.mdl"
		for i = 0, 7 do
			currentBodygroups[i] = 0
		end
		local localweptype = currentWep
		character.AutomaticFrameAdvance = true
		local cycle = 0
		local origin_angle = Vector( 0, 10, 180 )

		local handsid2 = character:LookupAttachment('anim_attachment_RH')
		local hands2 = character:GetAttachment( handsid2 )

		local weapon = ents.CreateClientside("base_gmodentity")
		weapon:SetModel("models/weapons/w_cw_kk_ins2_rpk_tac.mdl")
		weapon:SetPos(hands2.Pos)
		weapon:SetAngles(hands2.Ang)
		weapon:SetMoveType(MOVETYPE_NONE)
		weapon:Spawn()

		character.Think = function( self )

			self:NextThink( CurTime() )
			self:SetCycle( math.Approach( cycle, 1, FrameTime() * 0.05 ) )
			cycle = self:GetCycle()
			weapon:SetModel(weapons.Get( localweptype ).WorldModel)
			handsid2 = character:LookupAttachment('anim_attachment_RH')
			hands2 = character:GetAttachment( handsid2 )
			if hands2 then
				if localweptype:find("medkit") then
					weapon:SetPos(hands2.Pos )
					weapon:SetAngles(Angle(hands2.Ang.x + 90,hands2.Ang.y,hands2.Ang.z))
					weapon:SetSkin(weapons.Get( localweptype ).Skin)
				else
					weapon:SetPos(hands2.Pos )
					weapon:SetAngles(hands2.Ang)
				end
			end
			return true

		end
    	function character:Draw()
			self:DrawModel()
			if nextgesture <= SysTime() then
				self:SetLayerSequence(0, self:LookupSequence(gesturelist[math.random(1, #gesturelist)]))
				self:SetLayerCycle(0.4)
				nextgesture = SysTime() + math.Rand(0.1, 5.5)
			end
			if SysTime() >= nextblink and !doblink and IsValid(blink_tar) then
				nextblink = SysTime() + math.Rand(0.5,2.6)
				blinkback = false
				blinklerp = 0
				doblink = true
				blink_speed = math.Rand(7,10)
			end
			if nextlookaround <= SysTime() and !lookingaround then
				lookingaround = true
			end
			if lookingaround then
				if lookaroundendtime <= SysTime() and !waitbegin then
					lookaround_val = math.Approach(lookaround_val, 1, FrameTime()/2)
					if lookaround_val == 1 then
						lookaroundendtime = SysTime() + 3
						waitbegin = true
					end
				elseif lookaround_val >= 0 and lookaroundendtime <= SysTime() and waitbegin then
					lookaround_val = math.Approach(lookaround_val, 0, FrameTime()/2)
					if lookaround_val == 0 then
						reverse_look = !reverse_look
						waitbegin = false
						lookingaround = false
						nextlookaround = SysTime() + math.Rand(5,10)
					end
				end
				local mul = 10
				if reverse_look then
					mul = -20
				end
				local easeval = math.ease.OutQuint(lookaround_val)
				if waitbegin then
					easeval = math.ease.InQuart(lookaround_val)
				end
				headang.r = easeval*mul
				self:ManipulateBoneAngles(headid, headang)
				self:ManipulateBoneAngles(headid2, Angle(0,0,(easeval*.4)*mul))
			end
			if doblink and blink_id and IsValid(blink_tar) then
				if blinkback then
					blinklerp = math.Approach(blinklerp, 0, FrameTime()*blink_speed)
				else
					blinklerp = math.Approach(blinklerp, 1, FrameTime()*blink_speed)
				end
				if blinklerp == 1 then
					blinkback = true
				end
				blink_tar:SetFlexWeight(blink_id, blinklerp)
				if blinkback and blinklerp == 0 then
					doblink = false
				end
			end
			if self:GetCycle() == 1 then self:SetCycle(0) end
			self:SetCycle(math.Approach(self:GetCycle(), 1, 0.00039172791875899))
		end

		for _, bonemerge in pairs(role:LookupBonemerges()) do
			if !IsValid(bonemerge) then continue end
			local head
			if bonemerge:GetModel():find('/balaclavas_new/') then
				head = ClientBoneMerge(character,"models/cultist/heads/male/male_head_15.mdl",bonemerge:GetSubMaterial(0))
				character.HeadMat = bonemerge:GetSubMaterial(0)
				--head:SetSubMaterial(0,character.HeadMat)
			end
		end

		function character:OnRemove()
    	    if IsValid(weapon) then
    	        weapon:Remove()
    	    end
    	end

		--for bodygroup, value in pairs(C_1_3) do
		--	character:SetBodygroup(bodygroup, value)
		--end

		--table.insert(MainMogFrame.comand_chars,MainMogFrame.comand_charsBut)
		--MainMogFrame.comand_chars[#MainMogFrame.comand_chars + 1] = character
		--if true then return end

	end

	--PrintTable(MainMogFrame.comand_chars)
	
	MainMogFrame.TeamList = vgui.Create( "DPanel", MainMogFrame )
	MainMogFrame.TeamList:SetSize( ScrW() / 3.8, ScrH() / 1.43 )
	MainMogFrame.TeamList:SetPos( ScrW() / 1.5, ScrH() / 5.5  )
	MainMogFrame.TeamList:SetText( "" )

	MainMogFrame.TeamList:SetAlpha(0)
	MainMogFrame.TeamList:AlphaTo(255,1)

	local client = LocalPlayer()

	local title = "НАХУЙ ОТСЮДА"

	MainMogFrame.TeamList.Paint = function( self, w, h )

		--draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_white, 120 ) )
		--draw.OutlinedBox( 0, 0, w, h, 1.5, color_black )

		local plys = player.GetAll()

		--draw.DrawText( title, "ChatFont_new", w / 2, h / 2 - 16, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

	function MainMogFrame:OnRemove()
        if IsValid(MainMogFrame.character) then
            MainMogFrame.character:Remove()
			--MainMogFrame.comand_charsBut:Remove()
        end
		--if !table.IsEmpty(MainMogFrame.comand_chars) then
		--	for k,v in pairs(MainMogFrame.comand_chars) do
		--		table.RemoveByValue(MainMogFrame.comand_chars,v)
		--		v:Remove()
		--	end
		--end
		for k,v in pairs(ents.GetAll()) do
			if v:GetModel() == "models/cultist/humans/mog/mog.mdl" and v:GetClass() == "base_gmodentity" then
				v:Remove()
			end
		end
    end

-- Экиперовка
	-- Функции для работы с бодигруппами
	local function SetBodygroup(bodygroup, value, table)
		if IsValid(character) then
			character:SetBodygroup(bodygroup, value)
			currentBodygroups[bodygroup] = value
			if table then
				C_1_3 = table
			end
		end
	end

	local function SetBodygroupPreview(bodygroup, value)
		if IsValid(character) then
			character:SetBodygroup(bodygroup, value)
		end
	end

	local function ResetBodygroupPreview(bodygroup)
		if IsValid(character) then
			character:SetBodygroup(bodygroup, currentBodygroups[bodygroup])
		end
	end

	local function SetBnm(table)
		if IsValid(character) then
			C_1_1 = table
			if table.model != "а нету" then
				ClientBoneMerge(character,table.model)
			end
		end
	end

	local function ResetBnmPreview(table)
		if IsValid(character) and table.model != "а нету" then
			--surv.Entity:SetBodygroup(bodygroup, currentBodygroups[bodygroup])
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == table.model or (!bonemerge:GetModel():find("/balaclavas_new/") and bonemerge:GetModel() != "models/cultist/heads/male/male_head_15.mdl")  then
					bonemerge:Remove()
				end
			end
			if C_1_1.model and C_1_1.model != "а нету" then
				--character:BoneMerged(C_1_1.model)
				ClientBoneMerge(character,C_1_1.model)
			end
		elseif table.model == "а нету" then
			--if C_1_1.model then
			--	surv:BoneMerged(C_1_1.model)
			--end
		end
	end

	local function SetBnmPreview(table)
		if IsValid(character) and table.model != "а нету" then
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == C_1_1.model then
					bonemerge:Remove()
				end
			end
			--character:BoneMerged(table.model)
			ClientBoneMerge(character,table.model)
		elseif table.model == "а нету" then
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == C_1_1.model then
					--currenthell = bonemerge:GetModel()
					bonemerge:Remove()
				end
			end
		end
		--/head_gear/
	end


	local function SetBnmH(table)
		if IsValid(character) then
			if table.model != "а нету" then
				--character:BoneMerged(table.model)
				ClientBoneMerge(character,table.model)
				C_1_2 = table
			else
				C_1_2.model = "models/cultist/heads/male/male_head_15.mdl"
				local head = ClientBoneMerge(character,"models/cultist/heads/male/male_head_15.mdl")
				head:SetSubMaterial(0,character.HeadMat)
				--character:BoneMerged("models/cultist/heads/male/male_head_15.mdl", character.HeadMat)
			end
		end
	end

	local function ResetBnmPreviewH(table)
		if IsValid(character) and table.model != "а нету" then
			--surv.Entity:SetBodygroup(bodygroup, currentBodygroups[bodygroup])
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == table.model or bonemerge:GetModel():find("/balaclavas_new/") or bonemerge:GetModel() == "models/cultist/heads/male/male_head_15.mdl" then
					bonemerge:Remove()
				end
			end
			if C_1_2.model and C_1_2.model != "models/cultist/humans/balaclavas_new/mog_hazmat.mdl" then
				--character:BoneMerged(C_1_2.model, character.HeadMat)
				local head = ClientBoneMerge(character,C_1_2.model)
				head:SetSubMaterial(0,character.HeadMat)
			else
				--character:BoneMerged(C_1_2.model,0)
				local head = ClientBoneMerge(character,C_1_2.model)
				head:SetSubMaterial(0,0)
			end
		elseif table.model == "а нету" then
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == table.model or bonemerge:GetModel():find("/balaclavas_new/") or bonemerge:GetModel() == "models/cultist/heads/male/male_head_15.mdl" then
					bonemerge:Remove()
				end
			end
			if C_1_2.model then
				--character:BoneMerged(C_1_2.model, character.HeadMat)
				local head = ClientBoneMerge(character,C_1_2.model)
				head:SetSubMaterial(0,character.HeadMat)
			end
		end
	end

	local function SetBnmPreviewH(table)
		if IsValid(character) then
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == C_1_2.model or bonemerge:GetModel():find("/balaclavas_new/") or bonemerge:GetModel() == "models/cultist/heads/male/male_head_15.mdl" then
					bonemerge:Remove()
				end
			end
			if table.model != "models/cultist/humans/balaclavas_new/mog_hazmat.mdl" then
				--character:BoneMerged(table.model,character.HeadMat)
				local head = ClientBoneMerge(character,table.model)
				head:SetSubMaterial(0,character.HeadMat)
			else
				--character:BoneMerged(table.model,0)
				local head = ClientBoneMerge(character,table.model)
				head:SetSubMaterial(0,0)
			end
		end
		--/head_gear/
	end

	local function SetBnmNvgs(model)
		if IsValid(character) then
			if model != nil then
				--character:BoneMerged(model)
				ClientBoneMerge(character,model)
				currentnvg = model
			else
				currenthead = nil
				for _, bonemerge in pairs(character.BoneMergedEnts) do
					if !IsValid(bonemerge) then continue end
					if bonemerge:GetModel() == model or bonemerge:GetModel():find("/nightvision/") then
						bonemerge:Remove()
					end
				end
				--surv:BoneMerged("models/cultist/heads/male/male_head_15.mdl", surv.HeadMat)
			end
		end
	end

	local function ResetBnmPreviewNvgs(model)
		if IsValid(character) and model != nil then
			--surv.Entity:SetBodygroup(bodygroup, currentBodygroups[bodygroup])
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == model or bonemerge:GetModel():find("/nightvision/") then
					bonemerge:Remove()
				end
			end
			if currentnvg and !istable(currentnvg) then
				--character:BoneMerged(currentnvg, character.HeadMat)
				ClientBoneMerge(character,currentnvg)
			end
		end
	end

	local function SetBnmPreviewNvgs(model)
		if IsValid(character) and model != nil then
			for _, bonemerge in pairs(character.BoneMergedEnts) do
				if !IsValid(bonemerge) then continue end
				if bonemerge:GetModel() == currentnvg or bonemerge:GetModel():find("/nightvision/")then
					bonemerge:Remove()
				end
			end
			--character:BoneMerged(model)
			ClientBoneMerge(character,model)
		end
		--/head_gear/
	end

	local function SetScinH(table)
		if IsValid(character) then
			character:SetSkin(table.skin)
			currentskin = table.skin
			C_1_4 = table
		end
	end

	local function SetScinPreview(skin)
		if IsValid(character) then
			character:SetSkin(skin)
		end
	end

	local function ResetScinPreview(skin)
		if IsValid(character) then
			character:SetSkin(currentskin)
		end
	end



local function LerpAnim(panel, animName, target, time)
    if panel[animName] == target then return end
    
    local start = panel[animName] or 0
    local anim = panel:NewAnimation(time, 0, -1, function()
        panel[animName] = target
    end)
    
    anim.Think = function(anim, pnl, fraction)
        pnl[animName] = Lerp(fraction, start, target)
    end
end

local function PaintStylishButton(self, w, h, icon, colorData)
    local hoverScale = 1 - (self.animHoverPress or 0) * (self.scaleHoverMod or 0.05)
    local pressScale = 1 - (self.animPress or 0) * (self.scalePressMod or 0.1)
    local appearScale = self.animScale or 1
    
    local totalScale = hoverScale * pressScale * appearScale
    local alphaMod = self.animAlpha or 1

    local scaledW, scaledH = w * totalScale, h * totalScale
    local offsetX, offsetY = (w - scaledW) / 2, (h - scaledH) / 2
    
    local t = self.animHover or 0
    local col = {
        r = Lerp(t, 255, 255),
        g = Lerp(t, 255, 200),
        b = Lerp(t, 255, 100),
        a = Lerp(t, 200, 255) * alphaMod
    }

    if self.DoBlur then DrawBlurPanel(self) end
    if colorData and colorData.bg then 
        draw.RoundedBox(6, offsetX, offsetY, scaledW, scaledH, Color(0, 0, 0, 200 * alphaMod))
    end

    if SigmaYgliDraw then
        SigmaYgliDraw(offsetX, offsetY, scaledW, scaledH, Color(col.r, col.g, col.b, (colorData and colorData.outlineAlpha or 255) * alphaMod), ScrW() / 64)
    end

    if icon then
        surface.SetDrawColor(255, 255, 255, 255 * alphaMod)
        surface.SetMaterial(type(icon) == "IMaterial" and icon or Material(icon))
        surface.DrawTexturedRect(offsetX, offsetY, scaledW, scaledH)
    end
end


MainMogFrame.PlayerInfo = vgui.Create( "DPanel", MainMogFrame )
MainMogFrame.PlayerInfo:SetSize( ScrW() / 5, ScrH() / 12 )
MainMogFrame.PlayerInfo:SetPos( ScrW() / 64, ScrH() / 32 )
MainMogFrame.PlayerInfo:SetText( "" )
MainMogFrame.PlayerInfo.Count = 0
for id, role in pairs(player.GetAll()) do
    if role:GTeam() == TEAM_GUARD and role:GetModel() == "models/cultist/humans/mog/mog.mdl" then
	    MainMogFrame.PlayerInfo.Count = MainMogFrame.PlayerInfo.Count + 1
    end
end
--MainMogFrame.PlayerInfo:SetAlpha(0)
--MainMogFrame.PlayerInfo:AlphaTo(255,1)
MainMogFrame.PlayerInfo.Paint = function( self, w, h )
	--draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_white, 120 ) )
	--local id = character:LookupBone("ValveBiped.Bip01_Head1")
	--local pos_body = character:GetBonePosition(id):ToScreen()
	--MainMogFrame.PlayerInfo:SetPos(pos_body.x + ScrW() / 3.5, pos_body.y + ScrH() / 32)
	DrawBlurPanel(self)
	SigmaYgliDraw(0, 0, w, h, Color(255,255,255),ScrH() / 64)
	draw.SimpleText("Численность  : "..MainMogFrame.PlayerInfo.Count, "MogM_6", w / 64, h / 1.3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Соединение  : "..team_tg.."-"..number_tg, "MogM_6", w / 64, h / 1.8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Еденица : "..LocalPlayer():GetNamesurvivor(), "MogM_8", w / 64, h / 9, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Звание  : "..GetLangRole(LocalPlayer():GetRoleName()), "MogM_6", w / 64, h / 3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText("Очки снаряжения  : "..MainMogFrame.Wallet, "MogM_6", w / 1, h / 1.1, Color(255,174,0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	--draw.SimpleText(LocalPlayer():GetNameSu, "MogM_8", w/2, h/26, Color(255,255,255, 255*s.alpha), 1, 1)
	--draw.OutlinedBox( 0, 0, w, h, 1.5, color_black )
	--local plys = player.GetAll()
	--draw.DrawText( title, "ChatFont_new", w / 2, h / 2 - 16, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

MainMogFrame.Info = vgui.Create( "DPanel", MainMogFrame )
MainMogFrame.Info:SetSize( ScrW() / 6, ScrH() / 16 )
MainMogFrame.Info:SetPos( ScrW() / 4.6, ScrH() / 32 )
MainMogFrame.Info:SetText( "" )
MainMogFrame.Info.Count = 0

--MainMogFrame.PlayerInfo:SetAlpha(0)
--MainMogFrame.PlayerInfo:AlphaTo(255,1)
MainMogFrame.Info.Paint = function( self, w, h )
	--draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_white, 120 ) )
	--local id = character:LookupBone("ValveBiped.Bip01_Head1")
	--local pos_body = character:GetBonePosition(id):ToScreen()
	--self:SetPos(pos_body.x + ScrW() / 3.5, pos_body.y + ScrH() / 8)
	DrawBlurPanel(self)
	SigmaYgliDraw(0, 0, w, h, Color(255,255,255),ScrH() / 64)
	if timer.Exists("NewTG_SpanwTimer") then
		--draw.SimpleText(string.ToMinutesSeconds(timer.TimeLeft("NewTG_SpanwTimer")), "ImpactBig2", w * 0.5, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(string.ToMinutesSeconds(timer.TimeLeft("NewTG_SpanwTimer")), "MogM_16", w / 64, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		draw.SimpleText("Выезжаем", "MogM_16", w / 64, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	--draw.SimpleText("Численность  : "..MainMogFrame.PlayerInfo.Count, "MogM_6", w / 64, h / 1.3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	--draw.SimpleText(LocalPlayer():GetNameSu, "MogM_8", w/2, h/26, Color(255,255,255, 255*s.alpha), 1, 1)
	--draw.OutlinedBox( 0, 0, w, h, 1.5, color_black )
	--local plys = player.GetAll()
	--draw.DrawText( title, "ChatFont_new", w / 2, h / 2 - 16, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

--MainMogFrame.RoundInfo = vgui.Create( "DPanel", MainMogFrame )
--MainMogFrame.RoundInfo:SetSize( ScrW() / 8, ScrH() / 12 )
--MainMogFrame.RoundInfo:SetPos( ScrW() / 1.3, ScrH() / 1.2  )
--MainMogFrame.RoundInfo:SetText( "" )
--MainMogFrame.RoundInfo.Count = 0
--for id, role in pairs(player.GetAll()) do
--    if role:GTeam() == TEAM_GUARD and role:GetModel() == "models/cultist/humans/mog/mog.mdl" then
--	    MainMogFrame.PlayerInfo.Count = MainMogFrame.PlayerInfo.Count + 1
--    end
--end
----MainMogFrame.PlayerInfo:SetAlpha(0)
----MainMogFrame.PlayerInfo:AlphaTo(255,1)
--	
--MainMogFrame.RoundInfo.Paint = function( self, w, h )
--	local Statistics = {}
--	local players = player.GetAll()
--
--	for i = 1, #players do
--
--		local player = players[ i ]
--
--		if ( player:GTeam() != TEAM_SPEC && player:Health() > 0 && !player:Outside() ) then
--
--			local team = player:GTeam()
--
--			if ( !Statistics[ team ] ) then
--
--				Statistics[ team ] = 1
--
--				continue
--			end
--
--			Statistics[ team ] = Statistics[ team ] + 1
--
--		end
--
--	end
--	--draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_white, 120 ) )
--	DrawBlurPanel(self)
--	SigmaYgliDraw(0, 0, w, h, Color(255,255,255),ScrH() / 64)
--	--draw.SimpleText("Численность  : "..MainMogFrame.PlayerInfo.Count, "MogM_6", w / 64, h / 1.3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
--	--draw.SimpleText("Соединение  : "..team_tg.."-"..number_tg, "MogM_6", w / 64, h / 1.8, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
--	--draw.SimpleText("Еденица : "..LocalPlayer():GetNamesurvivor(), "MogM_8", w / 64, h / 9, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
--	--draw.SimpleText("Звание  : "..GetLangRole(LocalPlayer():GetRoleName()), "MogM_6", w / 64, h / 3, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
--	--draw.SimpleText("Очки снаряжения  : "..MainMogFrame.Wallet, "MogM_6", w / 1, h / 1.1, Color(255,174,0), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
--	draw.SimpleText( L"l:livetaboz_sci " .. ( Statistics[ TEAM_SCI ] || 0 ) + ( Statistics[ TEAM_SPECIAL ] || 0 ), "MogM_7", w / 2, h / 9, Color(54,180,202), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
--	draw.SimpleText( L"l:livetaboz_mil " .. ( Statistics[ TEAM_GUARD ] || 0 ) + ( Statistics[ TEAM_CB ] || 0 ) + ( Statistics[ TEAM_OBR ] || 0 ) + ( Statistics[ TEAM_OSN ] || 0 ), "MogM_7", w / 2, h / 3, Color(31,61,160), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
--	draw.SimpleText( L"l:livetaboz_d " .. ( Statistics[ TEAM_CLASSD ] || 0 ), "MogM_7", w / 2, h / 1.8, Color(231,137,15), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
--	draw.SimpleText( L"l:livetaboz_anon " .. ( Statistics[ TEAM_DZ ] || 0 ) + ( Statistics[ TEAM_AR ] || 0 ) + ( Statistics[ TEAM_GRU ] || 0 ) + ( Statistics[ TEAM_CHAOS ] || 0 ) + ( Statistics[ TEAM_GOC ] || 0 )+ ( Statistics[ TEAM_COTSK ] || 0 ), "MogM_7", w / 2, h / 1.3, Color(112,38,38), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
--
--	--draw.SimpleText(LocalPlayer():GetNameSu, "MogM_8", w/2, h/26, Color(255,255,255, 255*s.alpha), 1, 1)
--	--draw.OutlinedBox( 0, 0, w, h, 1.5, color_black )
--	--local plys = player.GetAll()
--	--draw.DrawText( title, "ChatFont_new", w / 2, h / 2 - 16, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
--end

local weapons_table = {
	}

	for id, role in pairs(player.GetAll()) do
        if role:GTeam() == TEAM_GUARD and role:GetModel() == "models/cultist/humans/mog/mog.mdl" then
		    weapons_table[#weapons_table + 1] = {name = role:GetNamesurvivor(), class = role, id = id, max = 3, level = 12}
        end
	end

	TeamList = vgui.Create( "DPanel", MainMogFrame )
	TeamList:SetSize( ScrW() / 7, ScrH() / 1.43 )
	TeamList:SetPos( ScrW() / 1.2, ScrH() / 32  )
	TeamList:SetText( "" )

	TeamList:SetAlpha(0)
	TeamList:AlphaTo(255,1)

	local client = LocalPlayer()

	local title = "НАХУЙ ОТСЮДА"

	TeamList.Paint = function( self, w, h )

		--draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_white, 120 ) )
		--draw.OutlinedBox( 0, 0, w, h, 1.5, color_black )

		local plys = player.GetAll()

		--local id = character:LookupBone("ValveBiped.Bip01_Head1")
		--local pos_body = character:GetBonePosition(id):ToScreen()
		--self:SetPos(pos_body.x + ScrW() / 1.4, pos_body.y + ScrH() / 32)

		--draw.DrawText( title, "ChatFont_new", w / 2, h / 2 - 16, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

	end

	TeamList.ScrollPanel = vgui.Create( "DScrollPanel", TeamList )
	TeamList.ScrollPanel:Dock( FILL )
	local bar = TeamList.ScrollPanel:GetVBar()
    local buttH = 0
    function bar.btnUp:Paint( w, h )
		surface.SetDrawColor(Color(0,0,0,100))
		surface.DrawRect(0, 0, w, h)
    end
    function bar:Paint( w, h )
		surface.SetDrawColor(Color(0,0,0,100))
		surface.DrawRect(0, 0, w, h)
    end
    function bar.btnDown:Paint( w, h )
		surface.SetDrawColor(Color(0,0,0,100))
		surface.DrawRect(0, 0, w, h)
    end
    function bar.btnGrip:Paint( w, h )
        --surface.SetDrawColor(Color(255,255,255,10))
		--surface.DrawRect(0, 0, w, h)
		draw.RoundedBox( 0, 0, 0, w, h, Color(255,255,255,100))
    end
    PrintTable(weapons_table)
    for i = 1, #weapons_table do

		TeamList.Users = TeamList.ScrollPanel:Add( "DButton" )
		TeamList.Users:SetText( "" )
		TeamList.Users:Dock( TOP )
		TeamList.Users:SetSize( ScrW() / 3, ScrW() / 24 )
		TeamList.Users:DockMargin( 0, 0, 0, 2 )
		TeamList.Users.CursorOnPanel = false
		TeamList.Users.gradientalpha = 0

		TeamList.Users.CharPanel = vgui.Create("DModelPanel", TeamList.Users)

		local char = TeamList.Users.CharPanel

		local ang = Angle(0,-25,0)

		function char:LayoutEntity(ent)
			ent:SetAngles(ang)
			return
		end

		function char:RunAnimation(ent)
		end

		TeamList.Users.CharPanel:SetSize(ScrW()/24,ScrW()/24)
		TeamList.Users.CharPanel:SetPos(ScrW()* 0.1, ScrW()/-512)


		-- load model
		char:SetModel(weapons_table[i].class:GetModel())

		char:SetDirectionalLight(BOX_TOP, Color(0, 0, 0))
		char:SetDirectionalLight(BOX_FRONT, Color(166, 144, 207))
		char:SetDirectionalLight(BOX_RIGHT, Color(160, 66, 66))
		char:SetDirectionalLight(BOX_LEFT, Color(86, 161, 158))

        for _, bonemerge in pairs(weapons_table[i].class:LookupBonemerges()) do
		    if !IsValid(bonemerge) then continue end
		    local head
		    if bonemerge:GetModel():find('/balaclavas_new/') then
		    	head = char:BoneMerged("models/cultist/heads/male/male_head_15.mdl", bonemerge:GetSubMaterial(0), bonemerge:GetInvisible(), bonemerge:GetSkin())
		    end
	    end
		if table.IsEmpty(char.Entity:LookupBonemerges()) then
			char:SetModel("models/cultist/humans/corpse.mdl")
			char:SetDirectionalLight(BOX_TOP, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_FRONT, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_RIGHT, Color(0, 0, 0))
			char:SetDirectionalLight(BOX_LEFT, Color(46, 28, 28))
		end
		if weapons_table[i].class:GetRoleName() == role.TG_Com then
			char:BoneMerged("models/cultist/humans/mog/head_gear/helmet_beret.mdl")
		end
        
		char.Entity:SetSequence(char.Entity:LookupSequence("ragdoll"))

		local eyepos = char.Entity:GetBonePosition(char.Entity:LookupBone("ValveBiped.Bip01_Head1"))

		eyepos:Add(Vector(0, 0, 2))	-- Move up slightly

		char:SetLookAt(eyepos)

		char:SetFOV(35)

		char:SetCamPos(eyepos-Vector(-25, 0, 0))	-- Move cam in front of eyes

		char.Entity:SetEyeTarget(eyepos-Vector(-12, 0, 0))


		local locked = false
		local lockreason = 0

		local players = player.GetAll()

		local amount = 0

		TeamList.Users.Paint = function( self, w, h )

			if ( self.CursorOnPanel ) then

				self.gradientalpha = math.Approach( self.gradientalpha, 255, FrameTime() * 64 )

			else

				self.gradientalpha = math.Approach( self.gradientalpha, 0, FrameTime() * 128 )

			end
           --if weapons_table[ i ].role == LocalPlayer() then
           --    draw.RoundedBox( 0, 0, 0, w, h, Color(255,0,0,100) )
           --else
			    --draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,100) )
           -- end
			DrawBlurPanel(self)
			SigmaYgliDraw(0,0,w,h,Color(255,255,255), ScrH() / 64)
			--draw.OutlinedBox( 0, 0, w, h, 1.5, clrgray )

			--surface.SetDrawColor( ColorAlpha( color_white, self.gradientalpha ) )
			--surface.SetMaterial( gradient )
			--surface.DrawTexturedRect( 0, 0, w, h )

			--if weapons_table[ i ].class == LocalPlayer():GetRoleName() then
			--	draw.SimpleText( "CURRENT:", "BudgetLabel", w / 2, 15, ColorAlpha(color_white, 55), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                draw.SimpleText( GetLangRole(weapons_table[ i ].class:GetRoleName()), "MogM_5", w / 32, h / 1.6, ColorAlpha(color_white, 100), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
				draw.SimpleText( weapons_table[ i ].name, "MogM_7", w / 32, h / 1.2, ColorAlpha(color_white, 100), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

           if weapons_table[ i ].class == LocalPlayer() then
               draw.SimpleText( "Это вы", "MogM_5", w / 32, h / 8, ColorAlpha(Color(255,123,0), 100), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
           end
			--elseif !locked then
			--	draw.SimpleText( weapons_table[ i ].name, "HUDFont", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			--else
			--	if lockreason == 1 then
			--		draw.SimpleText( "REQUIRED LEVEL: "..weapons_table[ i ].level, "BudgetLabel", w / 2, 15, Color(50+Pulsate(1)*105,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			--	else
			--		draw.SimpleText( "ALREADY TAKEN", "BudgetLabel", w / 2, 15, Color(50+Pulsate(1)*105,0,0), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			--	end
			--	draw.SimpleText( weapons_table[ i ].name, "HUDFont", w / 2, h / 2, lockedcolor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			--end

		end

		TeamList.Users.OnCursorEntered = function( self )

			self.CursorOnPanel = true

		end

		TeamList.Users.OnCursorExited = function( self )

			self.CursorOnPanel = false

		end

		TeamList.Users.DoClick = function( self )

		end

	end

local function SetupHoverLogic(btn, onEnter, onExit)
    btn.animHover = 0
    btn.animHoverPress = 0
    
    btn.OnCursorEntered = function(s)
        if (s.animAlpha and s.animAlpha < 0.5) then return end
        LerpAnim(s, "animHover", 1, 0.2)
        LerpAnim(s, "animHoverPress", 1, 0.15)
        if onEnter then onEnter(s) end
    end
    
    btn.OnCursorExited = function(s)
        LerpAnim(s, "animHover", 0, 0.2)
        LerpAnim(s, "animHoverPress", 0, 0.15)
        if onExit then onExit(s) end
    end
end

local function DoClickAnim(btn)
    btn.animPress = 1
    LerpAnim(btn, "animPress", 0, 0.3)
end

local activePanel = nil
local activeButtons = {}

local function CloseConfigPanel()
    if not IsValid(activePanel) then return end
    
    local pnl = activePanel
    activePanel = nil
    
    local hasButtons = false
    for _, btn in ipairs(activeButtons) do
        if IsValid(btn) and (btn.animAlpha or 0) > 0.1 then
            hasButtons = true
            LerpAnim(btn, "animScale", 0, 0.2)
            LerpAnim(btn, "animAlpha", 0, 0.2)
        end
    end
    activeButtons = {}

    local delay = hasButtons and 0.2 or 0
    timer.Simple(delay, function()
        if IsValid(pnl) then
            LerpAnim(pnl, "panelScale", 0, 0.2)
            LerpAnim(pnl, "alpha", 0, 0.2)
            timer.Simple(0.2, function() if IsValid(pnl) then pnl:Remove() end end)
        end
    end)
end

local function OpenConfigPanel(parentFrame, configList, onSelectCallback)
    if IsValid(activePanel) then CloseConfigPanel() return end

    local pnl = vgui.Create("DFrame", parentFrame)
    pnl:SetSize(ScrW() / 4, ScrH() / 1.85)
    pnl:SetPos(ScrW() / 4.02, ScrH() / 5.5)
    pnl:SetTitle("")
    pnl:ShowCloseButton(false)
    pnl:MakePopup()
    pnl.panelScale = 0
    pnl.alpha = 0
    
    LerpAnim(pnl, "panelScale", 1, 0.3)
    LerpAnim(pnl, "alpha", 1, 0.3)
    
    pnl.Paint = function(s, w, h)
        local sc = s.panelScale
        local sw, sh = w * sc, h * sc
        local ox, oy = (w - sw)/2, (h - sh)/2
        
        DrawBlurPanel(s)
        SigmaYgliDraw(ox, oy, sw, sh, Color(255,255,255), ScrW() / 64)
        draw.SimpleText("Бронежилеты", "MogM_8", w/2, h/26, Color(255,255,255, 255*s.alpha), 1, 1)
    end
    
    pnl.OnClose = function() activeButtons = {} activePanel = nil end
    activePanel = pnl

    local scroll = vgui.Create("DScrollPanel", pnl)
    scroll:Dock(FILL)
    scroll:DockMargin(5, 5, 5, 5)

    for i, cfg in ipairs(configList) do
        local btn = vgui.Create("DButton", scroll)
        btn:SetText("")
        btn:SetTall(ScrW() / 19.7)
        btn:Dock(TOP)
        btn:DockMargin(5, 5, 5, 5)
        
        btn.animScale = 0
        btn.animAlpha = 0
        btn.scaleHoverMod = 0.03
        
        btn.Paint = function(s, w, h)
            PaintStylishButton(s, w, h, nil, {bg=true, outlineAlpha=50})
            
            local a = s.animAlpha
            if a <= 0.01 then return end
            
            draw.SimpleText(cfg.name, "MogM_8", w*0.25, h/2.5, Color(255,255,255,255*a), 0, 1)
            draw.SimpleText(cfg.buf, "MogM_4", w*0.25, h/1.5, Color(109,201,114,255*a), 0, 1)
            if cfg.debuf then
                draw.SimpleText(cfg.debuf, "MogM_4", w*0.25, h/1.2, Color(201,109,109,255*a), 0, 1)
            end
            
            if cfg.price > 0 then
                local canAfford = (MainMogFrame.Wallet + (C_1_3 and C_1_3.price or 0)) >= cfg.price
                local col = canAfford and Color(201,192,109) or Color(201,109,109)
                draw.SimpleText(cfg.price, "MogM_6", w, h/1.1, Color(col.r,col.g,col.b, 255*a), 2, 1)
            end
            
            if cfg.icon then
                local iconSize = w/5 * (1 - s.animHoverPress * 0.03)
                local ipos = w*0.01 + (w*0.01)/2
                SigmaYgliDraw(ipos, ipos, iconSize, iconSize, Color(255,255,255,200*a), ScrW()/64)
                surface.SetDrawColor(255,255,255,255*a)
                surface.SetMaterial(Material(cfg.icon))
                surface.DrawTexturedRect(ipos, ipos, iconSize, iconSize)
            end
        end
        
        SetupHoverLogic(btn, 
            function()
                for bg, val in pairs(cfg.bodygroups) do SetBodygroupPreview(bg, val) end
            end,
            function()
                for bg, _ in pairs(cfg.bodygroups) do ResetBodygroupPreview(bg) end
            end
        )
        
        btn.DoClick = function(s)
            if s.animAlpha < 0.5 then return end
            DoClickAnim(s)
            
            local success = onSelectCallback(cfg)
            if success then
				net.Start("Breach:SENDMOGVIS")
				net.WriteString(C_1_1.model)
				net.WriteString(C_1_2.model)
				net.WriteTable(C_1_3.bodygroups)
				net.WriteInt(C_1_4.skin, 8)
				net.WriteString(C_2_1.name)
				net.WriteString(character.HeadMat)
				net.SendToServer()
                CloseConfigPanel()
            end
        end
        
        table.insert(activeButtons, btn)
        
        timer.Simple(0.1 + (i * 0.05), function()
            if IsValid(btn) then
                LerpAnim(btn, "animScale", 1, 0.3)
                LerpAnim(btn, "animAlpha", 1, 0.3)
            end
        end)
    end
end

local function CreateMogButton(parent, posData, configTable, initialConfigIndex)
    local btn = vgui.Create("DButton", parent)
    btn:SetSize(posData.w, posData.h)
    btn:SetPos(posData.x, posData.y)
    btn:SetText("")
    
    local currentCfg = configTable[initialConfigIndex or 1]
    btn.currentIcon = currentCfg.icon
    
    for bg, val in pairs(currentCfg.bodygroups) do SetBodygroup(bg, val) end
    
    btn.DoBlur = true
    btn.Paint = function(s, w, h)
		--local id = character:LookupBone("ValveBiped.Bip01_Spine4")
		--local pos_body = character:GetBonePosition(id):ToScreen()
		--btn:SetPos(pos_body.x + ScrW() / 5.7, pos_body.y + ScrH() / 32)
		--pos_body.x
		PaintStylishButton(s, w, h, s.currentIcon, { outlineAlpha = 255 })
		--:ToScreen()
    end
    
    SetupHoverLogic(btn)
    
    btn.DoClick = function(s)
        DoClickAnim(s)
        
        OpenConfigPanel(parent, configTable, function(selectedConfig)

            local currentPriceStub = (C_1_3 and C_1_3.price or 0)
            
            if MainMogFrame.Wallet + currentPriceStub >= selectedConfig.price then
                for bg, _ in pairs(selectedConfig.bodygroups) do ResetBodygroupPreview(bg) end
                
                MainMogFrame.Wallet = MainMogFrame.Wallet + currentPriceStub
                for bg, val in pairs(selectedConfig.bodygroups) do 
                    SetBodygroup(bg, val, selectedConfig) 
                end
                
                s.currentIcon = selectedConfig.icon
                MainMogFrame.Wallet = MainMogFrame.Wallet - selectedConfig.price
                return true
            end
            return false
        end)
    end
    
    return btn
end

local armor = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 2.99, y = ScrH() / 1.15, w = ScrW() / 25, h = ScrW() / 25 },
    MogConfigurations.armor,
    1
)

-- Шрифты и материалы (предполагается, что они определены выше или в этом файле)
-- Если функции SigmaYgliDraw, PaintStylishButton, LerpAnim, SetupHoverLogic, DrawBlurPanel
-- еще не определены глобально, убедитесь, что они есть в коде выше.

--------------------------------------------------------------------------------
-- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ (Универсальные)
--------------------------------------------------------------------------------

local activePanel = nil
local activeButtons = {}

-- Функция разрешения иконки (обрабатывает обычные пути и оружие)
local function GetConfigIcon(cfg)
    if cfg.name and weapons.Get(cfg.name) then
        return weapons.Get(cfg.name).InvIcon
    elseif cfg.icon then
        return Material(cfg.icon)
    end
    return Material("nextoren/gui/icons/weapons/empty.png") -- Фоллбек
end

-- Функция разрешения имени (обрабатывает обычные имена и оружие)
local function GetConfigName(cfg)
    if cfg.name and weapons.Get(cfg.name) then
        return weapons.Get(cfg.name).PrintName
    end
    return cfg.name or "Ничего"
end

-- Универсальная функция открытия панели выбора
local function OpenConfigPanel(parentFrame, configList, panelSettings, onSelectCallback, onPreviewCallback)
    if IsValid(activePanel) then 
        -- Если открываем ту же панель, закрываем её. Если другую - пересоздаем.
        local oldPanel = activePanel
        activePanel:Remove()
        activeButtons = {}
        if oldPanel.panelID == panelSettings.id then return end
    end

    local pnl = vgui.Create("DFrame", parentFrame)
    pnl:SetSize(ScrW() / 4, panelSettings.h or (ScrH() / 1.85))
    pnl:SetPos(panelSettings.x or (ScrW() / 8), panelSettings.y or (ScrW() / 5.5))
    pnl:SetTitle("")
    pnl:ShowCloseButton(false)
    pnl:MakePopup()
    pnl.panelScale = 0
    pnl.alpha = 0
    pnl.panelID = panelSettings.id
    
    LerpAnim(pnl, "panelScale", 1, 0.3)
    LerpAnim(pnl, "alpha", 1, 0.3)
    
    pnl.Paint = function(s, w, h)
        local sc = s.panelScale
        local sw, sh = w * sc, h * sc
        local ox, oy = (w - sw)/2, (h - sh)/2
        
        DrawBlurPanel(s) -- Предполагается наличие этой функции из вашего стиля
        
        -- Отрисовка рамки/фона (адаптировано под ваш стиль)
        if SigmaYgliDraw then
            SigmaYgliDraw(ox, oy, sw, sh, Color(255,255,255), ScrW() / 64)
        else
            draw.RoundedBox(0, ox, oy, sw, sh, Color(50, 50, 50, 240 * s.alpha))
            surface.SetDrawColor(255, 255, 255, 200 * s.alpha)
            surface.DrawOutlinedRect(ox, oy, sw, sh, 2)
        end

        draw.SimpleText(panelSettings.title, "MogM_8", w/2, h/26, Color(255,255,255, 255*s.alpha), 1, 1)
    end
    
    pnl.OnClose = function() activeButtons = {} activePanel = nil end
    activePanel = pnl

    local scroll = vgui.Create("DScrollPanel", pnl)
    scroll:Dock(FILL)
    scroll:DockMargin(5, 5, 5, 5)

    -- Кастомный скроллбар (из вашего оригинала)
    local bar = scroll:GetVBar()
    function bar:Paint(w, h) surface.SetDrawColor(0,0,0,100) surface.DrawRect(0,0,w,h) end
    function bar.btnUp:Paint(w, h) surface.SetDrawColor(0,0,0,100) surface.DrawRect(0,0,w,h) end
    function bar.btnDown:Paint(w, h) surface.SetDrawColor(0,0,0,100) surface.DrawRect(0,0,w,h) end
    function bar.btnGrip:Paint(w, h) draw.RoundedBox(0,0,0,w,h, Color(255,255,255,100)) end

    for i, cfg in ipairs(configList) do
        local btn = vgui.Create("DButton", scroll)
        btn:SetText("")
        btn:SetTall(ScrW() / 19.7)
        btn:Dock(TOP)
        btn:DockMargin(5, 5, 5, 5)
        
        btn.animScale = 0
        btn.animAlpha = 0
        btn.animHoverPress = 0
        btn.scaleHoverMod = 0.03
        
        btn.Paint = function(s, w, h)
            -- Используем вашу функцию стиля, если она есть, или фоллбек на оригинал
            if PaintStylishButton then
                PaintStylishButton(s, w, h, nil, {bg=true, outlineAlpha=50})
            else
                local appearAlpha = s.animAlpha
                draw.RoundedBox(6, 0, 0, w, h, Color(70, 70, 70, 200 * appearAlpha))
                surface.SetDrawColor(255, 255, 255, 50 * appearAlpha)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
            
            local a = s.animAlpha
            if a <= 0.01 then return end
            
            -- Тексты
            local name = GetConfigName(cfg)
            draw.SimpleText(name, "MogM_8", w*0.25, h/2.5, Color(255,255,255,255*a), 0, 1)
            draw.SimpleText(cfg.buf or "", "MogM_4", w*0.25, h/1.5, Color(109,201,114,255*a), 0, 1)
            
            if cfg.debuf then
                draw.SimpleText(cfg.debuf, "MogM_4", w*0.25, h/1.2, Color(201,109,109,255*a), 0, 1)
            end
            
            -- Цена (используем переданную функцию для проверки текущего баланса и цены текущего предмета)
            if cfg.price > 0 then
                local canAfford = panelSettings.canAffordCheck(cfg.price)
                local col = canAfford and Color(201,192,109) or Color(201,109,109)
                draw.SimpleText(cfg.price, "MogM_6", w, h/1.1, Color(col.r,col.g,col.b, 255*a), 2, 1)
            end
            
            -- Иконка
            local mat = GetConfigIcon(cfg)
            if mat then
                local iconSize = w/5 * (1 - (s.animHoverPress or 0) * 0.03)
                local ipos = w*0.01 + (w*0.01)/2
                
                surface.SetDrawColor(255,255,255,255*a)
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(ipos, ipos, iconSize, iconSize)
                
                -- Желтый оверлей при наведении (эффект из оригинала)
                if s.Hovered then
                     surface.SetDrawColor(255, 200, 100, 50 * a) -- Условный цвет
                     surface.SetMaterial(Material("nextoren_hud/round_box_3_big_r2.png"))
                     surface.DrawTexturedRect(ipos, ipos, iconSize, iconSize)
                end
            end
        end
        
        -- Логика наведения (Превью)
        if SetupHoverLogic then
            SetupHoverLogic(btn, 
                function() if onPreviewCallback then onPreviewCallback(cfg, true) end end,
                function() if onPreviewCallback then onPreviewCallback(cfg, false) end end
            )
        else
            -- Фоллбек если нет функции SetupHoverLogic
            btn.OnCursorEntered = function(s) 
                if onPreviewCallback then onPreviewCallback(cfg, true) end 
                LerpAnim(s, "animHoverPress", 1, 0.15)
            end
            btn.OnCursorExited = function(s) 
                if onPreviewCallback then onPreviewCallback(cfg, false) end 
                LerpAnim(s, "animHoverPress", 0, 0.15)
            end
        end
        
        btn.DoClick = function(s)
            if s.animAlpha < 0.5 then return end
            if DoClickAnim then DoClickAnim(s) end
            
            local success = onSelectCallback(cfg)
            if success then
				net.Start("Breach:SENDMOGVIS")
				net.WriteString(C_1_1.model)
				net.WriteString(C_1_2.model)
				net.WriteTable(C_1_3.bodygroups)
				net.WriteInt(C_1_4.skin, 8)
				net.WriteString(C_2_1.name)
				net.WriteString(character.HeadMat)
				net.SendToServer()
                if IsValid(activePanel) then
                    activePanel:Remove()
                    activePanel = nil
                end
            end
        end
        
        table.insert(activeButtons, btn)
        
        timer.Simple(0.1 + (i * 0.05), function()
            if IsValid(btn) then
                LerpAnim(btn, "animScale", 1, 0.3)
                LerpAnim(btn, "animAlpha", 1, 0.3)
            end
        end)
    end
end

-- Универсальная кнопка на HUD
local function CreateMogButton(parent, posData, initialIcon, onClickFunc,bone,x,y)
    local btn = vgui.Create("DButton", parent)
    btn:SetSize(posData.w or (ScrW() / 25), posData.h or (ScrW() / 25))
    btn:SetPos(posData.x, posData.y)
    btn:SetText("")
    
    btn.currentIcon = initialIcon
    btn.locked = false -- Для TG_Com

    btn.DoBlur = true
    btn.Paint = function(s, w, h)
		if bone != nil then
			--local id = character:LookupBone(bone)
			--local pos_body = character:GetBonePosition(id):ToScreen()
			--if x == nil then
			--	x = 0
			--end
			--if y == nil then
			--	y = 0
			--end
			--if pos_body.x == nil then
			--	btn:SetPos(posData.x, posData.y)
			--else
				--btn:SetPos(pos_body.x + ScrW() / 6.7 + x, pos_body.y + y)
			--end
		end
        if PaintStylishButton then
            PaintStylishButton(s, w, h, s.currentIcon, { outlineAlpha = 255 })
        else
            -- Фоллбек отрисовки
            draw.RoundedBox(8, 0, 0, w, h, Color(63, 63, 63))
            if s.currentIcon then
                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(type(s.currentIcon) == "string" and Material(s.currentIcon) or s.currentIcon)
                surface.DrawTexturedRect(5, 5, w-10, h-10)
            end
        end
        
        if s.locked then
             surface.SetDrawColor(255, 200, 100, 100)
             surface.SetMaterial(Material("nextoren/mog/abb/locked_m.png"))
             surface.DrawTexturedRect(0, 0, w, h)
        end
    end
    
    if SetupHoverLogic then SetupHoverLogic(btn) end
    
    btn.DoClick = function(s)
        if s.locked then return end
        if DoClickAnim then DoClickAnim(s) end
        onClickFunc(s)
    end
    
    return btn
end

--------------------------------------------------------------------------------
-- КОНФИГУРАЦИЯ И ДАННЫЕ
--------------------------------------------------------------------------------
MainMogFrame.Buttons = MainMogFrame.Buttons or {}
-- ШЛЕМЫ
MainMogFrame.Buttons.helmet = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 4, y = ScrH() / 1.15 },
    MogConfigurations.helmets[1].icon,
    function(btn)
        -- Логика блокировки для TG_Com
        if LocalPlayer():GetRoleName() == role.TG_Com then return end

        OpenConfigPanel(MainMogFrame, MogConfigurations.helmets, 
        {
            title = "Головные уборы",
            id = "helmets",
            x = ScrW() / 8, y = ScrH() / 5.5, -- Позиция панели
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_1_1.price) >= price end
        },
        function(selected) -- On Select
            if (MainMogFrame.Wallet + C_1_1.price) >= selected.price then
                ResetBnmPreview(selected) -- Сброс превью
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_1_1.price
                SetBnm(selected) -- Применение
                C_1_1 = selected -- Сохранение текущего
                btn.currentIcon = selected.icon
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered) -- On Preview
            if isHovered then SetBnmPreview(cfg) else ResetBnmPreview(cfg) end
        end)
    end,
	"ValveBiped.Bip01_Head1",ScrW() / 12,ScrH() / -8
)
-- Блокировка иконки шлема при старте, если нужно
if LocalPlayer():GetRoleName() == role.TG_Com then
    MainMogFrame.Buttons.helmet.currentIcon = "nextoren/mog/hel/head.png"
    MainMogFrame.Buttons.helmet.locked = true
end

-- ЛИЦА (МАСКИ)
MainMogFrame.Buttons.face = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 3.42, y = ScrH() / 1.15 },
    MogConfigurations.faces[1].icon,
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.faces, 
        {
            title = "Маски",
            id = "masks",
            x = ScrW() / 5.3, y = ScrH() / 5.5,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_1_2.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_1_2.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_1_2.price
                SetBnmH(selected)
                C_1_2 = selected
                btn.currentIcon = selected.icon
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                ResetBnmPreviewH(selected)
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then SetBnmPreviewH(cfg) else ResetBnmPreviewH(cfg) end
        end)
    end,"ValveBiped.Bip01_Head1", ScrW() / -20, ScrH() / -8
)

-- КОМБИНЕЗОНЫ (СКИНЫ)
MainMogFrame.Buttons.skin = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 2.65, y = ScrH() / 1.15 },
    MogConfigurations.skins[1].icon,
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.skins, 
        {
            title = "Комбинезоны",
            id = "skins",
            x = ScrW() / 512, y = ScrH() / 5.5, -- Координата X из оригинала была странной (ScrW()/512), оставил как есть
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_1_4.price) >= price end
        },
        function(selected)
            ResetScinPreview(selected.skin)
            if (MainMogFrame.Wallet + C_1_4.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_1_4.price
                SetScinH(selected)
                C_1_4 = selected
                btn.currentIcon = selected.icon
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then SetScinPreview(cfg.skin) else ResetScinPreview(cfg.skin) end
        end)
    end,"ValveBiped.Bip01_Spine4",ScrW() / 32,ScrH() / 6
)

-- ОСНОВНОЕ ОРУЖИЕ
MainMogFrame.Buttons.primary = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.9, y = ScrH() / 1.15 },
    weapons.Get(MogConfigurations.primary_weapons[1].name).InvIcon,
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.primary_weapons, 
        {
            title = "Основное оружие",
            id = "primary_wep",
            x = ScrW() / 4, y = ScrH() / 2.2,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_1.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_1.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_1.price
                currentWep = localweptype -- Применяем выбор превью как основное
                C_2_1 = selected
                character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                btn.currentIcon = weapons.Get(selected.name).InvIcon
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then localweptype = cfg.name else localweptype = currentWep end
        end)
    end,"ValveBiped.Bip01_R_Hand",ScrW() / 4,ScrH() / -4
)

-- ВТОРИЧНОЕ ОРУЖИЕ (ПИСТОЛЕТЫ)
MainMogFrame.Buttons.secondary = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.76, y = ScrH() / 1.15 },
    Material("nextoren/gui/icons/weapons/empty.png"),
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.secondary_weapons, 
        {
            title = "Вторичное оружие",
            id = "sec_wep",
            x = ScrW() / 5.3, y = ScrH() / 2.8,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_2.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_2.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_2.price
                character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                localweptype = currentWep
                C_2_2 = selected
                if selected.name then
                    btn.currentIcon = weapons.Get(selected.name).InvIcon
                else
                    btn.currentIcon = Material("nextoren/gui/icons/weapons/empty.png")
                end
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then
                if cfg.name then
                    --character:ResetSequence(character:LookupSequence("idle_revolver"))
                    localweptype = cfg.name
                else
                    character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                    localweptype = currentWep
                end
            else
                character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                localweptype = currentWep
            end
        end)
    end,"ValveBiped.Bip01_Spine2"
)

-- ПНВ (СПЕЦ ОБОРУДОВАНИЕ)
MainMogFrame.Buttons.nvg = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.64, y = ScrH() / 1.15 },
    Material("nextoren/gui/icons/nvg_empty.png"),
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.nvgs, 
        {
            title = "Спец. оборудование",
            id = "nvg",
            x = ScrW() / 4.02, y = ScrH() / 2.8,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_3.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_3.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_3.price
                if selected.name then
                    btn.currentIcon = weapons.Get(selected.name).InvIcon
                else
                    btn.currentIcon = Material("nextoren/gui/icons/nvg_empty.png")
                end
                SetBnmNvgs(selected.model)
                C_2_3 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then SetBnmPreviewNvgs(cfg.model) else ResetBnmPreviewNvgs(cfg.model) end
        end)
    end,"ValveBiped.Bip01_Head1", ScrW() / 64, ScrH() / -8
)

-- ПРОТИВОГАЗЫ
MainMogFrame.Buttons.gasmask = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.535, y = ScrH() / 1.15 },
    Material("nextoren/gui/icons/gaz_empty.png"),
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.gasmasks, 
        {
            title = "Противогазы",
            id = "gaz",
            x = ScrW() / 3.22, y = ScrH() / 2.8,
            h = ScrH() / 4, -- Маленькая высота из оригинала
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_4.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_4.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_4.price
                if selected.name then
                    character:SetBodygroup(6, 1)
                    currentgaz = true
                    btn.currentIcon = Material("nextoren/gui/new_icons/gasmask.png")
                else
                    character:SetBodygroup(6, 0)
                    currentgaz = false
                    btn.currentIcon = Material("nextoren/gui/icons/gaz_empty.png")
                end
                C_2_4 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered then
                if cfg.name then character:SetBodygroup(6, 1) else character:SetBodygroup(6, 0) end
            else
                if currentgaz then character:SetBodygroup(6, 1) else character:SetBodygroup(6, 0) end
            end
        end)
    end,"ValveBiped.Bip01_Head1", ScrW() / 6.5, ScrH() / -8
)

-- МЕДИЦИНА
MainMogFrame.Buttons.medkit = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.442, y = ScrH() / 1.15 },
    Material("nextoren/gui/icons/med_empty.png"),
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.medkits, 
        {
            title = "Мед. оборудование",
            id = "med",
            x = ScrW() / 16, y = ScrH() / 2.8,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_5.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_5.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_5.price
                character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                localweptype = currentWep
                if selected.name then
                    btn.currentIcon = weapons.Get(selected.name).InvIcon
                else
                    btn.currentIcon = Material("nextoren/gui/icons/med_empty.png")
                end
                C_2_5 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        function(cfg, isHovered)
            if isHovered and cfg.name then
                --character:ResetSequence(character:LookupSequence("idle_revolver"))
                localweptype = cfg.name
            else
                character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))
                localweptype = currentWep
            end
        end)
    end,"ValveBiped.Bip01_Spine2", ScrW() / 14, ScrH() / -2048
)

-- РАСХОДНИКИ (Усилки)
MainMogFrame.Buttons.consumable = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 1.359, y = ScrH() / 1.15 },
    Material("nextoren/gui/icons/other_empty.png"),
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.consumables, -- Обратите внимание: в оригинале массив называется также configurations_other, хотя ниже переопределяется. Использую первый блок
        {
            title = "Расходники",
            id = "boosters",
            x = ScrW() / 8, y = ScrH() / 2.15,
            h = ScrH() / 2.3,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_2_6.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_2_6.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_2_6.price
                if selected.name then
                    btn.currentIcon = weapons.Get(selected.name).InvIcon
                else
                    btn.currentIcon = Material("nextoren/gui/icons/other_empty.png")
                end
                C_2_6 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        nil) -- Нет превью
    end,"ValveBiped.Bip01_Spine2", ScrW() / 7, ScrH() / -2048
)

-- СПОСОБНОСТИ (HP) - configurations_other (переопределенный блок с ХП)
MainMogFrame.Buttons.hpAbility = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 64, y = ScrH() / 1.15 },
    "nextoren/mog/abb/h_empty.png",
    function(btn)
        -- Здесь нужно использовать тот массив configurations_other, который про ХП. 
        -- Т.к. в исходнике переменные перезаписываются, я создам локальную ссылку на правильную таблицу.
        -- В вашем исходном коде они назывались одинаково. Я предполагаю, что вы разделите их или они идут по порядку.
        -- Здесь используется массив с иконками h1.png, h2.png
        local configHP = {
            { name = "Норма", icon = "nextoren/mog/abb/h_empty.png", price = 0 },
            { name = "Хорошая генетика", icon = "nextoren/mog/abb/h1.png", buf = "25% к запасу здоровья", price = 100 },
            { name = "Годы тренировок", icon = "nextoren/mog/abb/h2.png", buf = "50% к запасу здоровья", price = 150 },
            { name = "Монах Шаолиня", icon = "nextoren/mog/abb/h3.png", buf = "100% к запасу здоровья", price = 200 }
        }

        OpenConfigPanel(MainMogFrame, configHP, 
        {
            title = "Способности (HP)",
            id = "hp_abil",
            x = ScrW() / 12, y = ScrH() / 2.2,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_3_1.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_3_1.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_3_1.price
                btn.currentIcon = selected.icon
                C_3_1 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        nil)
    end
)

-- СПОСОБНОСТИ (СКОРОСТЬ)
MainMogFrame.Buttons.speedAbility = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 17, y = ScrH() / 1.15 },
    "nextoren/mog/abb/s_empty.png",
    function(btn)
        local configSpeed = {
            { name = "Норма", icon = "nextoren/mog/abb/s_empty.png", price = 0 },
            { name = "Сильные ноги", icon = "nextoren/mog/abb/s1.png", buf = "10% к скорости бега", price = 70 },
            { name = "Спортсмен", icon = "nextoren/mog/abb/s2.png", buf = "30% к скорости бега", price = 120 },
            { name = "Олимпийский атлет", icon = "nextoren/mog/abb/s3.png", buf = "50% к скорости бега", price = 200 }
        }

        OpenConfigPanel(MainMogFrame, configSpeed, 
        {
            title = "Способности (Бег)",
            id = "speed_abil",
            x = ScrW() / 12, y = ScrH() / 2.2,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_3_2.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_3_2.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_3_2.price
                btn.currentIcon = selected.icon
                C_3_2 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        nil)
    end
)

-- СПЕЦ СРЕДСТВА
MainMogFrame.Buttons.special = CreateMogButton(
    MainMogFrame,
    { x = ScrW() / 10, y = ScrH() / 1.15 },
    "nextoren/mog/abb/nothing.png",
    function(btn)
        OpenConfigPanel(MainMogFrame, MogConfigurations.special_equipment, 
        {
            title = "Особенное",
            id = "special",
            x = ScrW() / 12, y = ScrH() / 2.2,
            canAffordCheck = function(price) return (MainMogFrame.Wallet + C_3_3.price) >= price end
        },
        function(selected)
            if (MainMogFrame.Wallet + C_3_3.price) >= selected.price then
                MainMogFrame.Wallet = MainMogFrame.Wallet + C_3_3.price
                btn.currentIcon = selected.icon
                C_3_3 = selected
                MainMogFrame.Wallet = MainMogFrame.Wallet - selected.price
                return true
            end
            return false
        end,
        nil)
    end
)

MainMogFrame.Buttons.armor = armor

MainMogFrame.finalbutton = vgui.Create("DButton", MainMogFrame)
MainMogFrame.finalbutton:SetText("")
MainMogFrame.finalbutton:SetSize(ScrW() / 4, ScrH() / 12)
MainMogFrame.finalbutton:SetPos(ScrW() / 1.01, ScrH() / 1.12)

MainMogFrame.finalbutton.animPress = 0
MainMogFrame.finalbutton.animHover = 0
MainMogFrame.finalbutton.animHoverPress = 0

local btnHover = false
MainMogFrame.finalbutton.Paint = function(self, w, h)
	if true then return end
	local hoverPressScale = 1 - self.animHoverPress * 0.03
	local pressScale = 1 - self.animPress * 0.05
	local totalScale = hoverPressScale * pressScale
	
	local scaledW = w * totalScale
	local scaledH = h * totalScale
	local offsetX = (w - scaledW) / 2
	local offsetY = (h - scaledH) / 2
	

	local colorLerp = self.animHover
	local r = Lerp(colorLerp, 255, 255)
	local g = Lerp(colorLerp, 255, 200)
	local b = Lerp(colorLerp, 255, 100)

	if timer.Exists("NewTG_SpanwTimer") then
		r = Lerp(colorLerp, 255, 255)
		g = Lerp(colorLerp, 255, 0)
		b = Lerp(colorLerp, 255, 0)
	end
	

	draw.RoundedBox(6, offsetX, offsetY, scaledW, scaledH, Color(70, 70, 70, 200))
	
	local textColor = Color(r, g, b, 255)
	if timer.Exists("NewTG_SpanwTimer") then
		draw.SimpleText(string.ToMinutesSeconds(timer.TimeLeft("NewTG_SpanwTimer")), "ImpactBig2", w * 0.5, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		draw.SimpleText("Выезжаем!", "ImpactBig2", w * 0.5, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	
	surface.SetDrawColor(r, g, b, 50)
	surface.DrawOutlinedRect(offsetX, offsetY, scaledW, scaledH, 2)
end

MainMogFrame.finalbutton.OnCursorEntered = function(self)
	btnHover = true
	self:LerpAnim("animHover", 1, 0.2)
	self:LerpAnim("animHoverPress", 1, 0.15)
end

MainMogFrame.finalbutton.OnCursorExited = function(self)
	btnHover = false
	self:LerpAnim("animHover", 0, 0.2)
	self:LerpAnim("animHoverPress", 0, 0.15)
end

function MainMogFrame.finalbutton:LerpAnim(animName, target, time)
	if self[animName] == target then return end
	
	local start = self[animName] or 0
	local anim = self:NewAnimation(time, 0, -1, function()
		self[animName] = target
	end)
	
	anim.Think = function(anim, panel, fraction)
		self[animName] = Lerp(fraction, start, target)
	end
end

function MainMogFrame.finalbutton:DoClickAnim()
	self.animPress = 1
	self:LerpAnim("animPress", 0, 0.3)
end

function MainMogFrame.finalbutton:DoClick()
	self:DoClickAnim()
	if timer.Exists("NewTG_SpanwTimer") then return end
	if self.used then return end
	self.used = true 
	timer.Simple(0.1, function()
		-- Отправка данных на сервер
		print(C_3_3.name)
		net.Start("Breach:SENDMOGPRESET")
		net.WriteString(C_1_1.model)
		net.WriteString(C_1_2.model)
		net.WriteTable(C_1_3.bodygroups)
		net.WriteInt(C_1_4.skin, 8)
		net.WriteString(C_2_1.name)
		net.WriteString(C_2_2.name or "ничего")
		net.WriteString(C_2_3.name or "ничего")
		net.WriteString(C_2_4.name or "ничего")
		net.WriteString(C_2_5.name or "ничего")
		net.WriteString(C_2_6.name or "ничего")
		net.WriteString(C_3_1.name or "ничего")
		net.WriteString(C_3_2.name or "ничего")
		net.WriteString(C_3_3.name or "ничего")
		net.WriteString(character.HeadMat)
		net.SendToServer()

		RunConsoleCommand("mog_loading")

        timer.Simple(3,function()
            gui.EnableScreenClicker( false )
        end)

		if IsValid(MainMogFrame) then
			MainMogFrame:LerpAnim("alpha", 0, 0.5)
			timer.Simple(2, function()
				if IsValid(MainMogFrame) then
					MainMogFrame:Remove()
				end
			end)
		end
	end)
end

-- Создаём папку для пресетов, если её нет
file.CreateDir("mog_presets")

local function SavePresetDialog()
    if IsValid(MainMogFrame.Saveframe) then MainMogFrame.Saveframe:Remove() end
    MainMogFrame.Saveframe = vgui.Create("DFrame", MainMogFrame)
    local frame = MainMogFrame.Saveframe
    frame:SetSize(300, 150)
    frame:Center()
    frame:SetTitle("Сохранить пресет")
    frame:MakePopup()
    frame:ShowCloseButton(false)
    frame.Paint = function(self, w, h)
        DrawBlurPanel(self)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.SimpleText("Название пресетов должны быть написаны ", "MogM_4", w * 0.5, h / 1.2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("слитно и только на англиском языке", "MogM_4", w * 0.5, h / 1.1, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local entry = vgui.Create("DTextEntry", frame)
    entry:SetPos(10, 30)
    entry:SetSize(280, 25)
    entry:SetPlaceholderText("Введите имя пресета")

    -- Стилизованная кнопка "Сохранить"
    local btnSave = vgui.Create("DButton", frame)
    btnSave:SetPos(10, 70)
    btnSave:SetSize(130, 30)
    btnSave:SetText("")

    btnSave.hoverProgress = 0
    btnSave.hoverAnimSpeed = 8
    btnSave.pressProgress = 0
    btnSave.pressAnimSpeed = 15
    btnSave.isPressed = false
    btnSave.roundedCorners = 0

    btnSave.baseWidth = 130
    btnSave.baseHeight = 30
    btnSave.currentWidth = btnSave.baseWidth
    btnSave.currentHeight = btnSave.baseHeight
    btnSave.currentY = 0

    btnSave.easeInOutSine = function(t)
        return -(math.cos(math.pi * t) - 1) / 2
    end

    btnSave.easeOutSine = function(t)
        return math.sin((t * math.pi) / 2)
    end

    btnSave.easeInOutCubic = function(t)
        if t < 0.5 then
            return 4 * t * t * t
        else
            return 1 - math.pow(-2 * t + 2, 3) / 2
        end
    end

    btnSave.Think = function(self)
        if self:IsHovered() then
            self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
        else
            self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
        end

        if self.isPressed then
            self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
        else
            self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
        end

        local hoverEased = self.easeOutSine(self.hoverProgress)
        local pressEased = self.easeInOutSine(self.pressProgress)

        local hoverScale = Lerp(hoverEased, 1.0, 0.92)
        local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)

        local pressScale = Lerp(pressEased, 1.0, 0.88)
        local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)

        local finalScale
        local finalOffsetY

        if self.pressProgress > 0 then
            finalScale = Lerp(pressEased, hoverScale, pressScale)
            finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
        else
            finalScale = hoverScale
            finalOffsetY = hoverOffsetY
        end

        self.currentWidth = self.baseWidth * finalScale
        self.currentHeight = self.baseHeight * finalScale
        self.currentY = finalOffsetY
    end

    btnSave.Paint = function(self, w, h)
        local offsetX = (w - self.currentWidth) / 2
        local offsetY = self.currentY

        draw.RoundedBox(self.roundedCorners, offsetX, offsetY,
            self.currentWidth, self.currentHeight, Color(0,0,0))

        if self.hoverProgress > 0 then
            local inset = 2 * self.easeOutSine(self.hoverProgress)
            draw.RoundedBox(self.roundedCorners,
                offsetX + inset, offsetY + inset,
                self.currentWidth - inset * 2, self.currentHeight - inset * 2,
                Color(0, 0, 0, 30))
        end

        if self.pressProgress > 0 then
            local pressLerp = self.easeInOutSine(self.pressProgress)
            local inset = 4 * pressLerp
            draw.RoundedBox(self.roundedCorners,
                offsetX + inset, offsetY + inset,
                self.currentWidth - inset * 2, self.currentHeight - inset * 2,
                Color(0, 0, 0, 60 * pressLerp))
        end

        SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

        -- Иконка сохранения
        --surface.SetDrawColor(Color(255,255,255))
        --surface.SetMaterial(Material("nextoren/gui/save.png"))
        --surface.DrawTexturedRect(offsetX + self.currentHeight * 0.2, offsetY + self.currentHeight * 0.2,
        --    self.currentHeight * 0.6, self.currentHeight * 0.6)

        if self.hoverProgress > 0 then
            local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
            SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2,
                Color(255, 255, 255, glowAlpha), ScrH() / 64)
        end

        local font = "MM_Exp"
        local text = "Сохранить"

        local textOffsetY = 0
        if self.pressProgress > 0 then
            textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
        end

        -- Позиция текста справа от иконки
        local textX = offsetX + self.currentWidth * 0.5
        local textY = offsetY + self.currentHeight / 4 + textOffsetY
        draw.DrawText(text, font, textX, textY, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btnSave.DoClick = function(self)
        self.isPressed = true
        timer.Simple(0.15, function()
            if IsValid(self) then
                self.isPressed = false
                local name = entry:GetValue()
                if name and name ~= "" then
                    local presetData = {
                        helmet = C_1_1 and C_1_1.model,
                        face = C_1_2 and C_1_2.model,
                        armor = C_1_3 and C_1_3.name,
                        skin = C_1_4 and C_1_4.skin,
                        primary = C_2_1 and C_2_1.name,
                        secondary = C_2_2 and C_2_2.name,
                        nvg = C_2_3 and C_2_3.name,
                        gasmask = C_2_4 and C_2_4.name,
                        medkit = C_2_5 and C_2_5.name,
                        consumable = C_2_6 and C_2_6.name,
                        hpAbility = C_3_1 and C_3_1.name,
                        speedAbility = C_3_2 and C_3_2.name,
                        special = C_3_3 and C_3_3.name,
                        headMat = character.HeadMat
                    }
                    local json = util.TableToJSON(presetData)
                    file.Write("mog_presets/" .. name .. ".txt", json)
                    --notification.AddLegacy("Пресет сохранён", NOTIFY_GENERIC, 2)
                end
                if IsValid(frame) then frame:Close() end
            end
        end)
    end

    btnSave.OnCursorEntered = function(self)
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
                station:SetVolume(0.15)
                station:Play()
            end
        end)
    end

    -- Стилизованная кнопка "Отмена"
    local btnCancel = vgui.Create("DButton", frame)
    btnCancel:SetPos(160, 70)
    btnCancel:SetSize(130, 30)
    btnCancel:SetText("")

    -- Копируем все анимационные поля из btnSave (можно просто присвоить аналогично)
    btnCancel.hoverProgress = 0
    btnCancel.hoverAnimSpeed = 8
    btnCancel.pressProgress = 0
    btnCancel.pressAnimSpeed = 15
    btnCancel.isPressed = false
    btnCancel.roundedCorners = 0

    btnCancel.baseWidth = 130
    btnCancel.baseHeight = 30
    btnCancel.currentWidth = btnCancel.baseWidth
    btnCancel.currentHeight = btnCancel.baseHeight
    btnCancel.currentY = 0

    btnCancel.easeInOutSine = btnSave.easeInOutSine
    btnCancel.easeOutSine = btnSave.easeOutSine
    btnCancel.easeInOutCubic = btnSave.easeInOutCubic

    btnCancel.Think = btnSave.Think  -- можно использовать ту же функцию, она универсальна

    btnCancel.Paint = function(self, w, h)
        local offsetX = (w - self.currentWidth) / 2
        local offsetY = self.currentY

        draw.RoundedBox(self.roundedCorners, offsetX, offsetY,
            self.currentWidth, self.currentHeight, Color(0,0,0))

        if self.hoverProgress > 0 then
            local inset = 2 * self.easeOutSine(self.hoverProgress)
            draw.RoundedBox(self.roundedCorners,
                offsetX + inset, offsetY + inset,
                self.currentWidth - inset * 2, self.currentHeight - inset * 2,
                Color(0, 0, 0, 30))
        end

        if self.pressProgress > 0 then
            local pressLerp = self.easeInOutSine(self.pressProgress)
            local inset = 4 * pressLerp
            draw.RoundedBox(self.roundedCorners,
                offsetX + inset, offsetY + inset,
                self.currentWidth - inset * 2, self.currentHeight - inset * 2,
                Color(0, 0, 0, 60 * pressLerp))
        end

        SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)

        -- Иконка отмены (крестик) – если есть материал, иначе можно закомментировать
        -- Если материала нет, уберите или замените на другой
        --surface.SetDrawColor(Color(255,255,255))
        --surface.SetMaterial(Material("nextoren/gui/cancel.png")) -- предполагаем наличие
        --surface.DrawTexturedRect(offsetX + self.currentHeight * 0.2, offsetY + self.currentHeight * 0.2,
        --    self.currentHeight * 0.6, self.currentHeight * 0.6)

        if self.hoverProgress > 0 then
            local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
            SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2,
                Color(255, 255, 255, glowAlpha), ScrH() / 64)
        end

        local font = "MM_Exp"
        local text = "Отмена"

        local textOffsetY = 0
        if self.pressProgress > 0 then
            textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
        end

        local textX = offsetX + self.currentWidth * 0.5
        local textY = offsetY + self.currentHeight / 4 + textOffsetY
        draw.DrawText(text, font, textX, textY, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btnCancel.DoClick = function(self)
        self.isPressed = true
        timer.Simple(0.15, function()
            if IsValid(self) then
                self.isPressed = false
                if IsValid(frame) then frame:Close() end
            end
        end)
    end

    btnCancel.OnCursorEntered = function(self)
        sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
            if IsValid(station) then
                station:SetVolume(0.15)
                station:Play()
            end
        end)
    end
end


local function ApplyPreset(data)
    if not data then return false end

    -- Получаем полные данные из конфигураций по сохранённым идентификаторам
    local newHelmet = FindHelmet(data.helmet)
    local newFace = FindFace(data.face)
    local newArmor = FindArmor(data.armor)
    local newSkin = FindSkin(data.skin)
    local newPrimary = FindPrimary(data.primary)
    local newSecondary = FindSecondary(data.secondary)
    local newNVG = FindNVG(data.nvg)
    local newGasMask = FindGasMask(data.gasmask)
    local newMedkit = FindMedkit(data.medkit)
    local newConsumable = FindConsumable(data.consumable)
    local newHP = FindHPAbility(data.hpAbility)
    local newSpeed = FindSpeedAbility(data.speedAbility)
    local newSpecial = FindSpecial(data.special)

    -- Вспомогательная функция для получения цены
    local function getPrice(item) return item.price or 0 end

    -- Текущая сумма всех предметов
    local sumCurrent = getPrice(C_1_1) + getPrice(C_1_2) + getPrice(C_1_3) + getPrice(C_1_4) +
                       getPrice(C_2_1) + getPrice(C_2_2) + getPrice(C_2_3) + getPrice(C_2_4) +
                       getPrice(C_2_5) + getPrice(C_2_6) + getPrice(C_3_1) + getPrice(C_3_2) +
                       getPrice(C_3_3)

    -- Сумма пресета (из конфигов)
    local sumPreset = getPrice(newHelmet) + getPrice(newFace) + getPrice(newArmor) + getPrice(newSkin) +
                      getPrice(newPrimary) + getPrice(newSecondary) + getPrice(newNVG) + getPrice(newGasMask) +
                      getPrice(newMedkit) + getPrice(newConsumable) + getPrice(newHP) + getPrice(newSpeed) +
                      getPrice(newSpecial)

    -- Проверка баланса
    if MainMogFrame.Wallet + sumCurrent < sumPreset then
        --notification.AddLegacy("Недостаточно средств для применения пресета", NOTIFY_ERROR, 3)
        return false
    end

    -- Корректируем баланс
    MainMogFrame.Wallet = MainMogFrame.Wallet + sumCurrent - sumPreset

    -- Применяем каждый элемент (используем существующие функции установки, которые обновляют и переменные и внешний вид)

    -- Шлем
    SetBnm(newHelmet)
    C_1_1 = newHelmet
    if MainMogFrame.Buttons.helmet then
        MainMogFrame.Buttons.helmet.currentIcon = newHelmet.icon or "nextoren/mog/hel/nill.png"
    end

    -- Лицо
    SetBnmH(newFace)
    C_1_2 = newFace
    if MainMogFrame.Buttons.face then
        MainMogFrame.Buttons.face.currentIcon = newFace.icon or "nextoren/mog/head/nill.png"
    end

    -- Броня (бодигруппы)
    if newArmor and newArmor.bodygroups then
        for bg, val in pairs(newArmor.bodygroups) do
            character:SetBodygroup(bg, val)
            currentBodygroups[bg] = val
        end
    end
    C_1_3 = newArmor
    if MainMogFrame.Buttons.armor then
        MainMogFrame.Buttons.armor.currentIcon = newArmor.icon or "nextoren/mog/armor/nill.png"
    end

    -- Скин
    character:SetSkin(newSkin.skin)
    currentskin = newSkin.skin
    C_1_4 = newSkin
    if MainMogFrame.Buttons.skin then
        MainMogFrame.Buttons.skin.currentIcon = newSkin.icon or "nextoren/mog/form/standart.png"
    end

    -- Основное оружие
    if newPrimary and newPrimary.name then
        currentWep = newPrimary.name
        localweptype = currentWep
    else
        currentWep = "cw_kk_ins2_cq300" -- дефолт, если пусто
        localweptype = currentWep
    end
    C_2_1 = newPrimary
    if MainMogFrame.Buttons.primary then
        if newPrimary and newPrimary.name then
            local wepData = weapons.Get(newPrimary.name)
            MainMogFrame.Buttons.primary.currentIcon = wepData and wepData.InvIcon or Material("nextoren/gui/icons/weapons/empty.png")
        else
            MainMogFrame.Buttons.primary.currentIcon = Material("nextoren/gui/icons/weapons/empty.png")
        end
    end

    -- Вторичное оружие
    C_2_2 = newSecondary
    if MainMogFrame.Buttons.secondary then
        if newSecondary and newSecondary.name then
            local wepData = weapons.Get(newSecondary.name)
            MainMogFrame.Buttons.secondary.currentIcon = wepData and wepData.InvIcon or Material("nextoren/gui/icons/weapons/empty.png")
        else
            MainMogFrame.Buttons.secondary.currentIcon = Material("nextoren/gui/icons/weapons/empty.png")
        end
    end

    -- ПНВ
    if newNVG and newNVG.name then
        SetBnmNvgs(newNVG.model)
        currentnvg = newNVG.model
    else
        SetBnmNvgs(nil)
        currentnvg = nil
    end
    C_2_3 = newNVG
    if MainMogFrame.Buttons.nvg then
        if newNVG and newNVG.name then
            local wepData = weapons.Get(newNVG.name)
            MainMogFrame.Buttons.nvg.currentIcon = wepData and wepData.InvIcon or Material("nextoren/gui/icons/nvg_empty.png")
        else
            MainMogFrame.Buttons.nvg.currentIcon = Material("nextoren/gui/icons/nvg_empty.png")
        end
    end

    -- Противогаз
    if newGasMask and newGasMask.name then
        character:SetBodygroup(6, 1)
        currentgaz = true
    else
        character:SetBodygroup(6, 0)
        currentgaz = false
    end
    C_2_4 = newGasMask
    if MainMogFrame.Buttons.gasmask then
        if newGasMask and newGasMask.name then
            MainMogFrame.Buttons.gasmask.currentIcon = Material("nextoren/gui/new_icons/gasmask.png")
        else
            MainMogFrame.Buttons.gasmask.currentIcon = Material("nextoren/gui/icons/gaz_empty.png")
        end
    end

    -- Медицина
    C_2_5 = newMedkit
    if MainMogFrame.Buttons.medkit then
        if newMedkit and newMedkit.name then
            local wepData = weapons.Get(newMedkit.name)
            MainMogFrame.Buttons.medkit.currentIcon = wepData and wepData.InvIcon or Material("nextoren/gui/icons/med_empty.png")
        else
            MainMogFrame.Buttons.medkit.currentIcon = Material("nextoren/gui/icons/med_empty.png")
        end
    end

    -- Расходники
    C_2_6 = newConsumable
    if MainMogFrame.Buttons.consumable then
        if newConsumable and newConsumable.name then
            local wepData = weapons.Get(newConsumable.name)
            MainMogFrame.Buttons.consumable.currentIcon = wepData and wepData.InvIcon or Material("nextoren/gui/icons/other_empty.png")
        else
            MainMogFrame.Buttons.consumable.currentIcon = Material("nextoren/gui/icons/other_empty.png")
        end
    end

    -- Способность HP
    C_3_1 = newHP
    if MainMogFrame.Buttons.hpAbility then
        MainMogFrame.Buttons.hpAbility.currentIcon = newHP.icon or "nextoren/mog/abb/h_empty.png"
    end

    -- Способность скорость
    C_3_2 = newSpeed
    if MainMogFrame.Buttons.speedAbility then
        MainMogFrame.Buttons.speedAbility.currentIcon = newSpeed.icon or "nextoren/mog/abb/s_empty.png"
    end

    -- Спецсредства
    C_3_3 = newSpecial
    if MainMogFrame.Buttons.special then
        MainMogFrame.Buttons.special.currentIcon = newSpecial.icon or "nextoren/mog/abb/nothing.png"
    end

    -- Материал головы
    if data.headMat and character.HeadMat then
        character.HeadMat = data.headMat
        for _, bonemerge in pairs(MainMogFrame.character.BoneMergedEnts or {}) do
            if bonemerge:GetModel():find("/balaclavas_new/") then
                bonemerge:SetSubMaterial(0, data.headMat)
            end
        end
    end

    -- Перезапустить анимацию
    character:ResetSequence(character:LookupSequence("p_ar2_relaxedloop"))

	net.Start("Breach:SENDMOGVIS")
	net.WriteString(C_1_1.model)
	net.WriteString(C_1_2.model)
	net.WriteTable(C_1_3.bodygroups)
	net.WriteInt(C_1_4.skin, 8)
	net.WriteString(C_2_1.name)
	net.WriteString(character.HeadMat)
	net.SendToServer()

    --notification.AddLegacy("Пресет применён", NOTIFY_GENERIC, 2)
    return true
end

-- Функция загрузки пресета
local function LoadPresetDialog()
    local files = file.Find("mog_presets/*.txt", "DATA")
    if #files == 0 then
        --notification.AddLegacy("Нет сохранённых пресетов", NOTIFY_ERROR, 3)
        return
    end

    local frame = vgui.Create("DFrame")
    frame:SetSize(400, 300)
    frame:Center()
    frame:SetTitle("Выберите пресет")
    frame:MakePopup()
    frame:ShowCloseButton(true)
	frame.Paint = function(self, w, h)
        DrawBlurPanel(self)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        --draw.SimpleText("Название пресетов должны быть написаны ", "MogM_4", w * 0.5, h / 1.2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        --draw.SimpleText("слитно и только на англиском языке", "MogM_4", w * 0.5, h / 1.1, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    scroll:DockMargin(5,5,5,5)

    for _, fname in ipairs(files) do
        local name = string.StripExtension(fname)
        --local btn = scroll:Add("DButton")
        --btn:SetText(name)
        --btn:Dock(TOP)
        --btn:DockMargin(0,0,0,2)
        --btn:SetTall(25)
        --btn.DoClick = function()
        --    local json = file.Read("mog_presets/" .. fname, "DATA")
        --    local data = util.JSONToTable(json)
        --    if data then
        --        ApplyPreset(data)
        --        frame:Close()
        --        notification.AddLegacy("Пресет загружен", NOTIFY_GENERIC, 2)
        --    end
        --end
		local btn = scroll:Add("DButton")
		--btn:SetSize(ScrW() / 8, ScrH() / 32)
		--btn:SetPos(ScrW() / 1.185, ScrH() / 1.10)
		btn:Dock(TOP)
        btn:DockMargin(0,0,0,2)
        btn:SetTall(36)
		btn:SetText("")

		btn.hoverProgress = 0 
		btn.hoverAnimSpeed = 8
		btn.pressProgress = 0
		btn.pressAnimSpeed = 15
		btn.isPressed = false
		btn.roundedCorners = 0

		btn.baseWidth = ScrW() / 8
		btn.baseHeight = ScrH() / 32
		btn.currentWidth = btn.baseWidth
		btn.currentHeight = btn.baseHeight
		btn.currentY = 0

		btn.easeInOutSine = function(t)
		    return -(math.cos(math.pi * t) - 1) / 2
		end

		btn.easeOutSine = function(t)
		    return math.sin((t * math.pi) / 2)
		end

		btn.easeInOutCubic = function(t)
		    if t < 0.5 then
		        return 4 * t * t * t
		    else
		        return 1 - math.pow(-2 * t + 2, 3) / 2
		    end
		end

		btn.Think = function(self)
		    if self:IsHovered() then
		        self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
		    else
		        self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
		    end
		
		    if self.isPressed then
		        self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
		    else
		        self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
		    end
		
		    local hoverEased = self.easeOutSine(self.hoverProgress)
		    local pressEased = self.easeInOutSine(self.pressProgress)
		
		    local hoverScale = Lerp(hoverEased, 1.0, 0.92)
		    local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
		
		    local pressScale = Lerp(pressEased, 1.0, 0.88)
		    local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
		
		    local finalScale
		    local finalOffsetY
		
		    if self.pressProgress > 0 then
		        finalScale = Lerp(pressEased, hoverScale, pressScale)
		        finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
		    else
		        finalScale = hoverScale
		        finalOffsetY = hoverOffsetY
		    end
		
		    self.currentWidth = self.baseWidth * finalScale
		    self.currentHeight = self.baseHeight * finalScale
		    self.currentY = finalOffsetY
		end

		btn.Paint = function(self, w, h)
		    local offsetX = (w - self.currentWidth) / 2
		    local offsetY = self.currentY
		
		    draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
		        self.currentWidth, self.currentHeight, Color(0,0,0))
		
		    if self.hoverProgress > 0 then
		        local inset = 2 * self.easeOutSine(self.hoverProgress)
		        draw.RoundedBox(self.roundedCorners, 
		            offsetX + inset, offsetY + inset, 
		            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
		            Color(0, 0, 0, 30))
		    end
		
		    if self.pressProgress > 0 then
		        local pressLerp = self.easeInOutSine(self.pressProgress)
		        local inset = 4 * pressLerp
		        draw.RoundedBox(self.roundedCorners, 
		            offsetX + inset, offsetY + inset, 
		            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
		            Color(0, 0, 0, 10 * pressLerp))
		    end
		
		    SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)
		
		    if self.hoverProgress > 0 then
		        local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
		        SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
		            Color(255, 255, 255, glowAlpha), ScrH() / 64)
		    end
		
		    local font = "MM_Exp"
		
		    text = name
		
		    local textOffsetY = 0
		    if self.pressProgress > 0 then
		        textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
		    end
		
		    local textY = h/2 + textOffsetY
		    draw.DrawText(text, font, w/2, textY / 3, 
		        Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		btn.DoClick = function(self)
		    self.isPressed = true
		
		    timer.Simple(0.15, function()
		        if IsValid(self) then
		            self.isPressed = false
		            local json = file.Read("mog_presets/" .. fname, "DATA")
       				local data = util.JSONToTable(json)
       				if data then
       				    ApplyPreset(data)
       				    frame:Close()
       				    --notification.AddLegacy("Пресет загружен", NOTIFY_GENERIC, 2)
						--MakeTip("[Legacy Breach]", Color(118,189,111,200), "Пресет загружен", Color(255,255,255))
       				end
		        end
		    end)
		end

		btn.DoRightClick = function(self)
		    self.isPressed = true
		
		    timer.Simple(0.15, function()
		        if IsValid(self) then
		            self.isPressed = false
		            file.Delete("mog_presets/" .. fname, "DATA")
					self:Remove()
		        end
		    end)
		end

		btn.OnCursorEntered = function(self)
		    sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
		        if IsValid(station) then
		            station:SetVolume(0.15)
		            station:Play()
		        end
		    end)
		end
    end
end

-- Кнопки пресетов (разместите в удобном месте, например под PlayerInfo)
--local presetY = ScrH() / 32 + 60
--MainMogFrame.btnSavePreset = vgui.Create("DButton", MainMogFrame)
--MainMogFrame.btnSavePreset:SetSize(ScrW()/12, ScrH()/18)
--MainMogFrame.btnSavePreset:SetPos(ScrW()/2 - ScrW()/12 - 5, presetY)
--MainMogFrame.btnSavePreset:SetText("Сохранить пресет")
--MainMogFrame.btnSavePreset.DoClick = SavePresetDialog

--MainMogFrame.btnLoadPreset = vgui.Create("DButton", MainMogFrame)
--MainMogFrame.btnLoadPreset:SetSize(ScrW()/12, ScrH()/18)
--MainMogFrame.btnLoadPreset:SetPos(ScrW()/2 + 5, presetY)
--MainMogFrame.btnLoadPreset:SetText("Загрузить пресет")
--MainMogFrame.btnLoadPreset.DoClick = LoadPresetDialog

MainMogFrame.btnSavePreset = vgui.Create("DButton", MainMogFrame)
MainMogFrame.btnSavePreset:SetSize(ScrW() / 8, ScrH() / 32)
MainMogFrame.btnSavePreset:SetPos(ScrW() / 1.185, ScrH() / 1.10)
MainMogFrame.btnSavePreset:SetText("")

MainMogFrame.btnSavePreset.hoverProgress = 0 
MainMogFrame.btnSavePreset.hoverAnimSpeed = 8
MainMogFrame.btnSavePreset.pressProgress = 0
MainMogFrame.btnSavePreset.pressAnimSpeed = 15
MainMogFrame.btnSavePreset.isPressed = false
MainMogFrame.btnSavePreset.roundedCorners = 0

MainMogFrame.btnSavePreset.baseWidth = ScrW() / 8
MainMogFrame.btnSavePreset.baseHeight = ScrH() / 32
MainMogFrame.btnSavePreset.currentWidth = MainMogFrame.btnSavePreset.baseWidth
MainMogFrame.btnSavePreset.currentHeight = MainMogFrame.btnSavePreset.baseHeight
MainMogFrame.btnSavePreset.currentY = 0

MainMogFrame.btnSavePreset.easeInOutSine = function(t)
    return -(math.cos(math.pi * t) - 1) / 2
end

MainMogFrame.btnSavePreset.easeOutSine = function(t)
    return math.sin((t * math.pi) / 2)
end

MainMogFrame.btnSavePreset.easeInOutCubic = function(t)
    if t < 0.5 then
        return 4 * t * t * t
    else
        return 1 - math.pow(-2 * t + 2, 3) / 2
    end
end

MainMogFrame.btnSavePreset.Think = function(self)
    if self:IsHovered() then
        self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
    else
        self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
    end
    
    if self.isPressed then
        self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
    else
        self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
    end
    
    local hoverEased = self.easeOutSine(self.hoverProgress)
    local pressEased = self.easeInOutSine(self.pressProgress)
    
    local hoverScale = Lerp(hoverEased, 1.0, 0.92)
    local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
    
    local pressScale = Lerp(pressEased, 1.0, 0.88)
    local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
    
    local finalScale
    local finalOffsetY
    
    if self.pressProgress > 0 then
        finalScale = Lerp(pressEased, hoverScale, pressScale)
        finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
    else
        finalScale = hoverScale
        finalOffsetY = hoverOffsetY
    end
    
    self.currentWidth = self.baseWidth * finalScale
    self.currentHeight = self.baseHeight * finalScale
    self.currentY = finalOffsetY
end

MainMogFrame.btnSavePreset.Paint = function(self, w, h)
    local offsetX = (w - self.currentWidth) / 2
    local offsetY = self.currentY
    
    draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
        self.currentWidth, self.currentHeight, Color(0,0,0))
    
    if self.hoverProgress > 0 then
        local inset = 2 * self.easeOutSine(self.hoverProgress)
        draw.RoundedBox(self.roundedCorners, 
            offsetX + inset, offsetY + inset, 
            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
            Color(0, 0, 0, 30))
    end
    
    if self.pressProgress > 0 then
        local pressLerp = self.easeInOutSine(self.pressProgress)
        local inset = 4 * pressLerp
        draw.RoundedBox(self.roundedCorners, 
            offsetX + inset, offsetY + inset, 
            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
            Color(0, 0, 0, 60 * pressLerp))
    end
    
    SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)
    surface.SetDrawColor(Color(255,255,255))
    surface.SetMaterial(Material("nextoren/gui/save.png"))
    surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
    
    if self.hoverProgress > 0 then
        local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
        SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
            Color(255, 255, 255, glowAlpha), ScrH() / 64)
    end
    
    local font = "MM_Exp"
    
    text = "Сохранить пресетт"
    
    local textOffsetY = 0
    if self.pressProgress > 0 then
        textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
    end
    
    local textY = h/2 + textOffsetY
    draw.DrawText(text, font, w/1.1, textY / 2, 
        Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

MainMogFrame.btnSavePreset.DoClick = function(self)
    self.isPressed = true
    
    timer.Simple(0.15, function()
        if IsValid(self) then
            self.isPressed = false
            SavePresetDialog()
        end
    end)
end

MainMogFrame.btnSavePreset.OnCursorEntered = function(self)
    sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
        end
    end)
end

MainMogFrame.btnLoadPreset = vgui.Create("DButton", MainMogFrame)
MainMogFrame.btnLoadPreset:SetSize(ScrW() / 8, ScrH() / 32)
MainMogFrame.btnLoadPreset:SetPos(ScrW() / 1.185, ScrH() / 1.15)
MainMogFrame.btnLoadPreset:SetText("")

MainMogFrame.btnLoadPreset.hoverProgress = 0 
MainMogFrame.btnLoadPreset.hoverAnimSpeed = 8
MainMogFrame.btnLoadPreset.pressProgress = 0
MainMogFrame.btnLoadPreset.pressAnimSpeed = 15
MainMogFrame.btnLoadPreset.isPressed = false
MainMogFrame.btnLoadPreset.roundedCorners = 0

MainMogFrame.btnLoadPreset.baseWidth = ScrW() / 8
MainMogFrame.btnLoadPreset.baseHeight = ScrH() / 32
MainMogFrame.btnLoadPreset.currentWidth = MainMogFrame.btnLoadPreset.baseWidth
MainMogFrame.btnLoadPreset.currentHeight = MainMogFrame.btnLoadPreset.baseHeight
MainMogFrame.btnLoadPreset.currentY = 0

MainMogFrame.btnLoadPreset.easeInOutSine = function(t)
    return -(math.cos(math.pi * t) - 1) / 2
end

MainMogFrame.btnLoadPreset.easeOutSine = function(t)
    return math.sin((t * math.pi) / 2)
end

MainMogFrame.btnLoadPreset.easeInOutCubic = function(t)
    if t < 0.5 then
        return 4 * t * t * t
    else
        return 1 - math.pow(-2 * t + 2, 3) / 2
    end
end

MainMogFrame.btnLoadPreset.Think = function(self)
    if self:IsHovered() then
        self.hoverProgress = math.min(self.hoverProgress + FrameTime() * self.hoverAnimSpeed, 1)
    else
        self.hoverProgress = math.max(self.hoverProgress - FrameTime() * self.hoverAnimSpeed, 0)
    end
    
    if self.isPressed then
        self.pressProgress = math.min(self.pressProgress + FrameTime() * self.pressAnimSpeed, 1)
    else
        self.pressProgress = math.max(self.pressProgress - FrameTime() * self.pressAnimSpeed, 0)
    end
    
    local hoverEased = self.easeOutSine(self.hoverProgress)
    local pressEased = self.easeInOutSine(self.pressProgress)
    
    local hoverScale = Lerp(hoverEased, 1.0, 0.92)
    local hoverOffsetY = Lerp(hoverEased, 0, self.baseHeight * 0.04)
    
    local pressScale = Lerp(pressEased, 1.0, 0.88)
    local pressOffsetY = Lerp(pressEased, 0, self.baseHeight * 0.08)
    
    local finalScale
    local finalOffsetY
    
    if self.pressProgress > 0 then
        finalScale = Lerp(pressEased, hoverScale, pressScale)
        finalOffsetY = Lerp(pressEased, hoverOffsetY, pressOffsetY)
    else
        finalScale = hoverScale
        finalOffsetY = hoverOffsetY
    end
    
    self.currentWidth = self.baseWidth * finalScale
    self.currentHeight = self.baseHeight * finalScale
    self.currentY = finalOffsetY
end

MainMogFrame.btnLoadPreset.Paint = function(self, w, h)
    local offsetX = (w - self.currentWidth) / 2
    local offsetY = self.currentY
    
    draw.RoundedBox(self.roundedCorners, offsetX, offsetY, 
        self.currentWidth, self.currentHeight, Color(0,0,0))
    
    if self.hoverProgress > 0 then
        local inset = 2 * self.easeOutSine(self.hoverProgress)
        draw.RoundedBox(self.roundedCorners, 
            offsetX + inset, offsetY + inset, 
            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
            Color(0, 0, 0, 30))
    end
    
    if self.pressProgress > 0 then
        local pressLerp = self.easeInOutSine(self.pressProgress)
        local inset = 4 * pressLerp
        draw.RoundedBox(self.roundedCorners, 
            offsetX + inset, offsetY + inset, 
            self.currentWidth - inset * 2, self.currentHeight - inset * 2, 
            Color(0, 0, 0, 60 * pressLerp))
    end
    
    SigmaYgliDraw(offsetX, offsetY, self.currentWidth, self.currentHeight, Color(255,255,255), ScrH() / 64)
    surface.SetDrawColor(Color(255,255,255))
    surface.SetMaterial(Material("nextoren/gui/load.png"))
    surface.DrawTexturedRect(w / 16, h / 16, self.currentHeight / 1.2, self.currentHeight / 1.2)
    
    if self.hoverProgress > 0 then
        local glowAlpha = 20 * self.easeOutSine(self.hoverProgress)
        SigmaYgliDraw(offsetX - 1, offsetY - 1, self.currentWidth + 2, self.currentHeight + 2, 
            Color(255, 255, 255, glowAlpha), ScrH() / 64)
    end
    
    local font = "MM_Exp"
    
    text = "Загрузить пресет"
    
    local textOffsetY = 0
    if self.pressProgress > 0 then
        textOffsetY = self.baseHeight * 0.02 * self.easeInOutSine(self.pressProgress)
    end
    
    local textY = h/2 + textOffsetY
    draw.DrawText(text, font, w/1.1, textY / 2, 
        Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

MainMogFrame.btnLoadPreset.DoClick = function(self)
    self.isPressed = true
    
    timer.Simple(0.15, function()
        if IsValid(self) then
            self.isPressed = false
            LoadPresetDialog()
        end
    end)
end

MainMogFrame.btnLoadPreset.OnCursorEntered = function(self)
    sound.PlayFile("sound/nextoren/gui/main_menu/button_hover.wav", "noplay", function(station, errCode, errStr)
        if IsValid(station) then
            station:SetVolume(0.15)
            station:Play()
        end
    end)
end

if not MainMogFrame.LerpAnim then
	function MainMogFrame:LerpAnim(animName, target, time)
		if self[animName] == target then return end
		
		local start = self[animName] or 1
		local anim = self:NewAnimation(time, 0, -1, function()
			self[animName] = target
		end)
		
		anim.Think = function(anim, panel, fraction)
			self[animName] = Lerp(fraction, start, target)
		end
	end
	
	MainMogFrame.alpha = 1
end

if not MainMogFrame.LerpAnim then
	function MainMogFrame:LerpAnim(animName, target, time)
		if self[animName] == target then return end
		
		local start = self[animName] or 1
		local anim = self:NewAnimation(time, 0, -1, function()
			self[animName] = target
		end)
		
		anim.Think = function(anim, panel, fraction)
			self[animName] = Lerp(fraction, start, target)
		end
	end
	
	MainMogFrame.alpha = 1
end

end
--concommand.Add("dev_mog_menu_new", mog_menu)