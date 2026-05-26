local surface = surface
local Material = Material
local draw = draw
local DrawBloom = DrawBloom
local DrawSharpen = DrawSharpen
local DrawToyTown = DrawToyTown
local Derma_StringRequest = Derma_StringRequest;
local RunConsoleCommand = RunConsoleCommand;
local tonumber = tonumber;
local tostring = tostring;
local CurTime = CurTime;
local Entity = Entity;
local unpack = unpack;
local table = table;
local pairs = pairs;
local ScrW = ScrW;
local ScrH = ScrH;
local concommand = concommand;
local timer = timer;
local ents = ents;
local hook = hook;
local math = math;
local draw = draw;
local pcall = pcall;
local ErrorNoHalt = ErrorNoHalt;
local DeriveGamemode = DeriveGamemode;
local vgui = vgui;
local util = util
local net = net
local player = player
local render = render




if CLIENT then

    local hitboxCurrentlyRendering = false
    local renderAll = false
    local renderRagDolls = false
    local renderLocalPlayer = false
    local zeroAngle = Angle(0, 0, 0)
    local function HitboxRender()

        for _, ent in pairs(ents.GetAll()) do

            --if ply == LocalPlayer() then continue end

            if not renderAll then

                if not ent:IsPlayer() and not ent:IsRagdoll() and not ent:IsNPC() then continue end

                if not renderLocalPlayer and ent == LocalPlayer() then continue end

                if not renderRagDolls and ent:IsRagdoll() then continue end

            end

            if ent:GetHitBoxGroupCount() == nil then continue end

            for group=0, ent:GetHitBoxGroupCount() - 1 do

                 for hitbox=0, ent:GetHitBoxCount( group ) - 1 do

                     local pos, ang =  ent:GetBonePosition( ent:GetHitBoxBone(hitbox, group) )
                     local mins, maxs = ent:GetHitBoxBounds(hitbox, group)

                    render.DrawWireframeBox( pos, ang, mins, maxs, Color(51, 204, 255, 255), true )
                end
            end

            render.DrawWireframeBox( ent:GetPos(), zeroAngle, ent:OBBMins(), ent:OBBMaxs(), Color(255, 204, 51, 255), true )

        end
    end 

    concommand.Add( "debug_hitbox", function( ply, cmd, args, str)

        if !ply:IsSuperAdmin() then
            ply:RXSENDWarning("I would like to debug your non-existent superadmin rights.")
            return
        end

        if hitboxCurrentlyRendering then
            hook.Remove("PostDrawOpaqueRenderables", "HitboxRender")
            hitboxCurrentlyRendering = false
        else
            hook.Add("PostDrawOpaqueRenderables", "HitboxRender", HitboxRender )
            hitboxCurrentlyRendering = true
        end

    end )

    concommand.Add( "debug_hitbox_renderall", function( ply, cmd, args, str)

        renderAll = not renderAll

    end )

    concommand.Add( "debug_hitbox_renderragdolls", function( ply, cmd, args, str)

        renderRagDolls = not renderRagDolls

    end )

    concommand.Add( "debug_hitbox_renderclient", function( ply, cmd, args, str)

        renderLocalPlayer = not renderLocalPlayer

    end )


    FSpectate = {}

    local isSpectating = false
    local specEnt
    local thirdperson = true
    local isRoaming = false

    local maxdistmeters_plys = 200
    local maxdist_plys = maxdistmeters_plys / 0.01905
    local maxdistsqr_plys = maxdist_plys * maxdist_plys

    local maxdistmeters_ents = 35
    local maxdist_ents = maxdistmeters_ents / 0.01905
    local maxdistsqr_ents = maxdist_ents * maxdist_ents


    hook.Add("Initialize", "FSpectate", function()
        surface.CreateFont("UiBold", {
            size = 16,
            weight = 800,
            antialias = true,
            shadow = false,
            font = "Verdana"})
    end)


    local LineMat = Material("cable/new_cable_lit")
    local linesToDraw = {}

    local view = {}

    function specCalcView()
        view.origin = LocalPlayer():GetShootPos()
        view.angles = LocalPlayer():EyeAngles()
    end

    local function lookingLines()
        if IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetClass() == "kasanov_scp_079" then return end
        if not linesToDraw[0] then return end
        render.SetMaterial(LineMat)
        cam.Start3D(view.origin, view.angles)
            for i = 0, #linesToDraw, 3 do
                render.DrawLine(linesToDraw[i], linesToDraw[i + 1], linesToDraw[i + 2]) --render.DrawBeam(linesToDraw[i], linesToDraw[i + 1], 2, 0.01, 10, linesToDraw[i + 2])
            end
        cam.End3D()
    end

    local function gunpos(ply)
        return ply:EyePos()
    end


    local function specThink()
        local ply = LocalPlayer()

        local pls = player.GetAll()
        local lastPly = 0
        local skip = 0
        for i = 0, #pls - 1 do
            local p = pls[i + 1]
            if not IsValid(p) then continue end
            if p == LocalPlayer() then
                skip = skip + 3
                continue
            end
            if not isRoaming and p == specEnt and not thirdperson then skip = skip + 3 continue end

            local tr = p:GetEyeTrace()
            local sp = gunpos(p)

            local pos = i * 3 - skip

            linesToDraw[pos] = tr.HitPos
            linesToDraw[pos + 1] = sp
            linesToDraw[pos + 2] = gteams.GetColor(p:GTeam())
            lastPly = i
        end

        for i = #linesToDraw, lastPly * 3 + 3, -1 do linesToDraw[i] = nil end
    end

    local uiForeground, uiBackground = Color(240, 240, 255, 255), Color(20, 20, 20, 120)
    local red = Color(255, 0, 0, 255)
    local green = Color(0, 255, 0, 255)

    local ents_blacklist = {
        ["ent_bonemerged"] = true,
        ["base_gmodentity"] = true,
    }

    local function drawHelp()
        local scrHalfH = math.floor(ScrH() / 2)
        if IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetClass() == "kasanov_scp_079" then return end
        local pls = player.GetAll()
        for i = 1, #pls do
            local ply = pls[i]
            if not IsValid(ply) then continue end

            if LocalPlayer():GetPos():DistToSqr(ply:GetPos()) > maxdistsqr_plys then continue end

            local pos = ply:GetShootPos():ToScreen()
            if not pos.visible then continue end

            local x, y = pos.x, pos.y

            draw.RoundedBox(2, x, y - 6, 12, 12, gteams.GetColor(ply:GTeam()))
            draw.WordBox(2, x, y - 86, ply:Nick().."("..ply:GetNamesurvivor()..")", "BudgetLabel", uiBackground, uiForeground) --LVL:"..ply:GetNLevel()
            draw.WordBox(2, x, y - 66, ply:GetRoleName(), "BudgetLabel", uiBackground, gteams.GetColor(ply:GTeam())) --gteams.GetName(ply:GTeam()).." "..
            draw.WordBox(2, x, y - 46, "HP: "..ply:Health().."/"..ply:GetMaxHealth(), "BudgetLabel", uiBackground, green)
            draw.WordBox(2, x, y - 26, ply:SteamID(), "BudgetLabel", uiBackground, uiForeground)

        end

    end
    local funnywh = false

    concommand.Add("funny_wallhackers", function()

        if !LocalPlayer():IsSuperAdmin() then return end

        funnywh = !funnywh

    end)
    
    hook.Add("Think", "FSpectate_AdminObserver", function()
    if !LocalPlayer():IsAdmin() then return end
    
    if LocalPlayer():InVehicle() then return end
        if (LocalPlayer():GetMoveType() == MOVETYPE_NOCLIP or funnywh) and !isSpectating and LocalPlayer():GTeam() != TEAM_SPEC then
            isSpectating = true
            hook.Add("Think", "FSpectate", specThink)
            hook.Add("HUDPaint", "FSpectate", drawHelp)
            hook.Add("CalcView", "FSpectate", specCalcView)
            hook.Add("RenderScreenspaceEffects", "FSpectate", lookingLines)
        elseif ((LocalPlayer():GetMoveType() != MOVETYPE_NOCLIP and !funnywh) or LocalPlayer():GTeam() == TEAM_SPEC) and isSpectating then
            isSpectating = false
            hook.Remove("Think", "FSpectate")
            hook.Remove("HUDPaint", "FSpectate")
            hook.Remove("CalcView", "FSpectate", specCalcView)
            hook.Remove("RenderScreenspaceEffects", "FSpectate")
        end
    end)

    BREACH = BREACH || {}
    BREACH.Descriptions = BREACH.Descriptions || {}
    BREACH.Descriptions.russian = BREACH.Descriptions.russian || {}
    BREACH.Descriptions.english = BREACH.Descriptions.english || {}

    function BREACH.GetDescription(rolename)

    	local mylang = langtouse

    	if !mylang then mylang = "english" end

    	local langtable = BREACH.Descriptions[mylang]
    	if !langtable then
    		if mylang == "ukraine" then
    			langtable = BREACH.Descriptions.russian
    		else
    			langtable = BREACH.Descriptions.english
    		end
    	end

    	if !langtable[rolename] and rolename:find("SCP") then
    		if mylang == "russian" or mylang == "ukraine" then
    			return "Вы - Аномальный SCP-Объект\n\nСкооперируйтесь с другими SCP, убейте всех людей кроме Длани Змей и сбегите!"
    		elseif mylang == "chinese" then
    			return "你是一个异常的SCP对象\n\n与其他Scp合作，杀死除蛇之手以外的所有人类并逃跑！"
    		else
    			return "You are an Anomalous SCP Object\n\nCooperate with other SCPs, kill all humans except the Hand of the Serpents and escape!"
    		end
    	elseif !langtable[rolename] then
    		if mylang == "russian" or mylang == "ukraine" then
    			return "Вы - "..GetLangRole(rolename).."\n\nВыполняйте свою нынешнюю задачу."
    		elseif mylang == "chinese" then
    			return "你 -"..GetLangRole(rolename).."\n\n完成当前任务"
    		else
    			return "You - "..GetLangRole(rolename).."\n\nComplete your current task."
    		end
    	else
    		return langtable[rolename]
    	end

    end


    function StartIntroMusic()
    	local client = LocalPlayer()
    	if client:GTeam() == TEAM_SCP then
    		SCPStart()
    	elseif client:GTeam() != TEAM_GUARD and client:GTeam() != TEAM_FURRY and client:GTeam() != TEAM_ANTIFURRY and client:GTeam() != TEAM_COMBINE and client:GTeam() != TEAM_RESISTANCE and client:GTeam() != TEAM_NAZI and client:GTeam() != TEAM_AMERICA then
    		--if client:GTeam() == TEAM_CLASSD then
    		--	surface.PlaySound("nextoren/xmas/song_d_"..math.random(1, 2)..".wav")
    		--elseif client:GTeam() == TEAM_SCI then
    		--	surface.PlaySound("nextoren/xmas/song_sci_"..math.random(1, 2)..".wav")
    		--elseif client:GTeam() == TEAM_SECURITY then
    		--	surface.PlaySound("nextoren/xmas/song_sec_1.wav")
    		--else
    		--	surface.PlaySound("nextoren/xmas/song_sci_"..math.random(1, 2)..".wav")
    		--end
    		surface.PlaySound("no_music/start_round_ambient/start_ambience"..math.random(1, 10)..".ogg")
    	end
    end

    function IntroSound()
    	local client = LocalPlayer()
    	if client:GTeam() != TEAM_GUARD then
    		FadeMusic(1)
    	end
    	if client:GTeam() == TEAM_GUARD then
    		surface.PlaySound("nextoren/start_round/start_round_mtf.mp3")		
    		--timer.Simple(24, function()
    		--	surface.PlaySound("nextoren/start_round/start_round_lockdown.wav")
    		--end)			
    	elseif client:GTeam() == TEAM_CLASSD then
            surface.PlaySound("nextoren/start_round/start_round_classd.mp3")
            timer.Simple(7, function()
            	util.ScreenShake( Vector(0, 0, 0), 35, 15, 3, 150 )
            	surface.PlaySound("nextoren/others/horror/horror_14.ogg")
            	local blackscreen = vgui.Create( "DPanel" )
            	blackscreen:SetSize(ScrW(), ScrH())
            	blackscreen:SetAlpha(0)
            	blackscreen:AlphaTo(255,0.6, 0, function()
            		BREACH.Round.GeneratorsActivated = false
            		blackscreen:AlphaTo(0,1,3,function()
            			blackscreen:Remove()
            		end)
            	end)
            	blackscreen.Paint = function(self, w, h)
            		draw.RoundedBox(0,0,0,w,h,color_black)
            	end
            	timer.Simple(3.16, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 3, 150 )
            	end)
            	timer.Simple(6, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(6.2, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(8.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(10.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(14, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(16, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
				timer.Simple(18, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(21.28, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(23.28, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(25, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(26, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(29.15, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(34, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	--util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	timer.Simple(36, function()
            		util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	end)
            	timer.Simple(39, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(40.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	end)
			end)
    	elseif client:GTeam() == TEAM_SCP then
    		surface.PlaySound("nextoren/start_round/start_round_scp.mp3")
    	else
    		surface.PlaySound("nextoren/start_round/start_round_sci.mp3")
    	    timer.Simple(5, function()
    			            	util.ScreenShake( Vector(0, 0, 0), 35, 15, 3, 150 )
            	surface.PlaySound("nextoren/others/horror/horror_14.ogg")
            	local blackscreen = vgui.Create( "DPanel" )
            	blackscreen:SetSize(ScrW(), ScrH())
            	blackscreen:SetAlpha(0)
            	blackscreen:AlphaTo(255,0.6, 0, function()
            		BREACH.Round.GeneratorsActivated = false
            		blackscreen:AlphaTo(0,1,3,function()
            			blackscreen:Remove()
            		end)
            	end)
            	blackscreen.Paint = function(self, w, h)
            		draw.RoundedBox(0,0,0,w,h,color_black)
            	end
            	timer.Simple(3.16, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 3, 150 )
            	end)
            	timer.Simple(6, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(6.2, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(8.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(10.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(14, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(16, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
				timer.Simple(18, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(21.28, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(23.28, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(25, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(26, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(29.15, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(34, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	--util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	timer.Simple(36, function()
            		util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	end)
            	timer.Simple(39, function()
            		util.ScreenShake( Vector(0, 0, 0), 15, 15, 1, 50 )
            	end)
            	timer.Simple(40.5, function()
            		util.ScreenShake( Vector(0, 0, 0), 55, 15, 3, 50 )
            	end)
    			surface.PlaySound("nextoren/others/horror/horror_14.ogg")
    			local blackscreen = vgui.Create( "DPanel" )
    			blackscreen:SetSize(ScrW(), ScrH())
    			blackscreen:SetAlpha(0)
    			blackscreen:AlphaTo(255,0.6, 0, function()
    				BREACH.Round.GeneratorsActivated = false
    				blackscreen:AlphaTo(0,1,3,function()
    					blackscreen:Remove()
    				end)
    			end)
    			blackscreen.Paint = function(self, w, h)
    				draw.RoundedBox(0,0,0,w,h,color_black)
    			end
    		end)
    	end
    end

    function StartOutisdeSounds()
    	surface.PlaySound("Satiate Strings.ogg")
    end

    function StartEndSound()
    	surface.PlaySound("Mandeville.ogg")
    end


    function CreateFirstPersonFlashlight(texture, enableshadows, farz, fov, brightness)
    	if texture == nil then
    		texture = "effects/flashlight001"
    	end
    	if enableshadows == nil then
    		enableshadows = true
    	end
    	if farz == nil then
    		farz = 512
    	end
    	if fov == nil then
    		fov = 60
    	end
    	if brightness == nil then
    		brightness = 3
    	end
    
    	local pt = ProjectedTexture()
        pt:SetTexture(texture)
        pt:SetEnableShadows(enableshadows)
        pt:SetFarZ(farz)
        pt:SetFOV(fov)
        pt:SetBrightness(brightness)
        LocalPlayer().FlashlightProjectedTexture = pt
    
        return LocalPlayer().FlashlightProjectedTexture
    end
    
    function EnableFirstPersonFlashlight()
    	if !IsValid(LocalPlayer().FlashlightProjectedTexture) then
    		CreateFirstPersonFlashlight()
    		return
    	end
    
    	LocalPlayer().FlashlightProjectedTexture:SetNearZ(0)
    end
    
    function DisableFirstPersonFlashlight()
    	if !IsValid(LocalPlayer().FlashlightProjectedTexture) then
    		CreateFirstPersonFlashlight()
    	end
    
    	LocalPlayer().FlashlightProjectedTexture:SetNearZ(1)
    end
    
    hook.Add('NotifyShouldTransmit', 'FlashLight_NotifyShouldTransmit', function(ent, shouldTransmit)
        if ent:GetClass() == 'ent_flashlight' then
            local owner = ent:GetParent()
            if owner and owner:IsValid() then
                ent:SetParent(owner)
            end
        end
    end)

end

local mply = FindMetaTable("Player")

DEFINE_BASECLASS( "player_default" )

local templevel = 0 -- set 0 to disable

local bonuslevel = 0

local PLAYER = {}

function PLAYER:SetupDataTables()

	if self._datatableapplied then return end

	self._datatableapplied = true

	local check = SysTime()
	
	self.Player:NetworkVar( "String", 0, "RoleName" )
	self.Player:NetworkVar( "String", 1, "Namesurvivor")
	self.Player:NetworkVar( "Int", 0, "NEXP" )
	self.Player:NetworkVar( "Int", 1, "NLevel" )
	self.Player:NetworkVar( "Int", 2, "NGTeam" )
	self.Player:NetworkVar( "Int", 3, "MaxSlots" )
	self.Player:NetworkVar( "Int", 4, "SpecialMax" )
    self.Player:NetworkVar( "Int", 5, "PenaltyAmount" )
	self.Player:NetworkVar( "Float", 0, "SpecialCD" )
	self.Player:NetworkVar( "Float", 1, "StaminaScale" )
	self.Player:NetworkVar( "Bool", 0, "Energized" )
	self.Player:NetworkVar( "Bool", 1, "Boosted" )
	self.Player:NetworkVar( "Bool", 2, "Adrenaline" )
	self.Player:NetworkVar( "Bool", 3, "Female" )
	self.Player:NetworkVar( "Bool", 4, "InDimension")
	self.Player:NetworkVar( "Bool", 5, "Crouching")

	print(SysTime() - check, " Spent on networkvaring..")
	
	if SERVER then
		print("Setting up datatables for " .. self.Player:Nick())
		self.Player:SetRoleName("Spectator")
		self.Player:SetNamesurvivor( "" )

		print("setting up data")

		BREACH.DataBaseSystem:LoadPlayer(self.Player, function()

			print("[RXSEND MYSQLOO] Data for " .. self.Player:Nick() .." has been set successfuly!")

		end)

		self.Player:SetNGTeam(1)
		self.Player:SetSpecialCD( 0 )
		self.Player:SetInDimension( false )
		self.Player:SetAdrenaline( false )
		self.Player:SetEnergized( false )
		self.Player:SetBoosted( false )
		self.Player:SetMaxSlots( 8 )
		self.Player:SetFemale( false )
		self.Player:SetCrouching( false )
		self.Player:SetSpecialMax( 0 )
		self.Player:SetStaminaScale(1.0)
	end
end

function CheckPlayerData( player, name )
	local pd = player:GetPData( name, 0 )
	if pd == "nil" then
		print( "Damaged playerdata found..." )
		player:RemovePData( name )
		player:SetPData( name, 1 )
	end
end

player_manager.RegisterClass( "class_breach", PLAYER, "player_default" )