Cool_HL2 = {}

function Cool_HL2.LerpColor(fraction,color,newcolor)
    color.r = Lerp(fraction,color.r,newcolor.r)
    color.b = Lerp(fraction,color.b,newcolor.b)
    color.g = Lerp(fraction,color.g,newcolor.g)
    color.a = Lerp(fraction,color.a,newcolor.a)
    return color
end

function Cool_HL2.IncludeFile(file)
    if SERVER then
        include(file)
        AddCSLuaFile(file)
    end

    if CLIENT then
        include(file)
    end
end

Cool_HL2.IncludeFile("Cool_HL2/elements/status.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/equipment.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/history.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/menu.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/hazards.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/damage_indicator.lua")
Cool_HL2.IncludeFile("Cool_HL2/elements/sfx.lua")
--Cool_HL2.IncludeFile("Cool_HL2/elements/selector.lua")

--local hide = {
--        ["CHudHealth"] = true,
--        ["CHudBattery"] = true,
--        ["CHudAmmo"] = true,
--        ["CHudSecondaryAmmo"] = true,
--        ["CHudPoisonDamageIndicator"]  = true,
--        ["CHudDamageIndicator"]  = true,
--        ["CHudSuitPower"] = true,
--        ['CHudSquadStatus'] = true
--}
--
--hook.Add( "HUDShouldDraw", "Cool_HL2ShouldDraw", function( name )
--    if ( hide[ name ] ) then
--        return false
--    end
--end )

local scale_Last
local font_Last
if CLIENT then
    local lagger = Angle()
    
    local function HUDPaint()
        --if true then return end
        if LocalPlayer():GTeam() != TEAM_AR then return end
        local eyeAng = LocalPlayer():EyeAngles()
        lagger = LerpAngle(FrameTime()*10,lagger,eyeAng)
        local swayX = math.AngleDifference(eyeAng.y,lagger.y)
        local swayY = math.AngleDifference(eyeAng.p,lagger.p)
        local ply = LocalPlayer()
        Cool_HL2.scale = ScreenScale(0.25)*Cool_HL2.hud_scale:GetFloat()
        Cool_HL2.color = Color(Cool_HL2.color_r:GetFloat(),Cool_HL2.color_g:GetFloat(),Cool_HL2.color_b:GetFloat())

        if scale_Last != Cool_HL2.scale then
            Cool_HL2.CreateFont()
            scale_Last = Cool_HL2.scale
        end

        if font_Last != Cool_HL2.font:GetString() then
            Cool_HL2.CreateFont()
            font_Last = Cool_HL2.font:GetString()
        end

        if !Cool_HL2.hud_sway:GetBool() then
            swayX = 0
            swayY = 0
        end

        local alpha = math.Remap(Cool_HL2.color_a:GetFloat(),0,255,0,1)

        surface.SetAlphaMultiplier(alpha)
            Cool_HL2.PreDrawHUDFX()
                if Cool_HL2.cvar_distort:GetBool() && Cool_HL2.cvar_sfx:GetBool() then
                    surface.DisableClipping(true)                   
                        local eyePos = ply:EyePos()
                        local eyeAngles = ply:EyeAngles()
                        local distance = 80
                        local pos = eyePos + eyeAngles:Forward() * distance
                        local angles = Angle(eyeAngles)
                        angles:RotateAroundAxis(angles:Right(),90)
                        angles:RotateAroundAxis(angles:Up(),-90)
                
                        cam.Start3D(eyePos,eyeAngles,130)
                            local angleL = Angle(angles)
                            angleL:RotateAroundAxis(angleL:Right(),-10)
                            cam.Start3D2D(pos,angleL,0.1/ScreenScale(0.25))
                                --draw.RoundedBox(0, - ScrW()/2,- ScrH()/2,ScrW(),ScrH(),Color(255,255,255,100))
                                if Cool_HL2.status:GetBool() then
                                    Cool_HL2.Status(swayX - ScrW()/4,swayY + ScrH()/4)
                                end
                            
                                if Cool_HL2.hazards:GetBool() then
                                    Cool_HL2.Hazards(swayX - ScrW()/4,swayY + ScrH()/4)
                                end
                            cam.End3D2D()
                
                            local angleR = Angle(angles)
                            angleR:RotateAroundAxis(angleR:Right(),10)
                            cam.Start3D2D(pos,angleR,0.1/ScreenScale(0.25))
                                if Cool_HL2.equipments:GetBool() then
                                    Cool_HL2.Equipment(swayX - ScrW()/4,swayY + ScrH()/4)
                                end
                                
                                if Cool_HL2.history:GetBool() then
                                    Cool_HL2.History(swayX - ScrW()/4,swayY + ScrH()/4)
                                end
                            cam.End3D2D()

                            --[[local angleA = Angle(angles)
                            angleA:RotateAroundAxis(angleA:Forward(),-10)
                            cam.Start3D2D(pos,angleA,0.095)]]
                                --draw.RoundedBox(0, - ScrW()/2,- ScrH()/2,ScrW(),ScrH(),Color(255,255,255,100))
                                if Cool_HL2.indicator:GetBool() then
                                    Cool_HL2.DrawDamageSense(swayX,swayY)
                                end
                            --cam.End3D2D()
                        cam.End3D()
                    surface.DisableClipping(false)
                else
                    if Cool_HL2.status:GetBool() then
                        Cool_HL2.Status(swayX,swayY)
                    end
                    
                    if Cool_HL2.hazards:GetBool() then
                        Cool_HL2.Hazards(swayX,swayY)
                    end

                    if Cool_HL2.equipments:GetBool() then
                        Cool_HL2.Equipment(swayX,swayY)
                    end
                    
                    if Cool_HL2.history:GetBool() then
                        Cool_HL2.History(swayX,swayY)
                    end
                end

                if Cool_HL2.indicator:GetBool() then
                    Cool_HL2.DrawDamageSense(swayX,swayY)
                end

            Cool_HL2.PostDrawHUDFX()  
        surface.SetAlphaMultiplier(1) 
    end

    function Cool_HL2.InsertSpaceBetweenChars(inputStr)
        if #inputStr <= 1 then
            return inputStr
        end
    
        local chars = {}
        for i = 1, #inputStr do
            chars[#chars + 1] = inputStr:sub(i, i)
        end

        return table.concat(chars, " ")
    end
    
    hook.Add("HUDPaint","Cool_HL2Paint",HUDPaint)

    function Cool_HL2.CreateFont()
        local font = Cool_HL2.font:GetString() != "" && Cool_HL2.font:GetString() || 'Hitmarker Normal'

        surface.CreateFont("Cool_HL2.SmallText", {
            font = font,
            extended = false,
            size = 12*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.MediumText", {
            font = font,
            extended = false,
            size = 20*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Health", {
            font = font,
            extended = false,
            size = 45*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Armor", {
            font = font,
            extended = false,
            size = 30*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Nick", {
            font = font,
            extended = false,
            size = 30*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.WeaponName", {
            font = font,
            extended = false,
            size = 25*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Clip", {
            font = font,
            extended = false,
            size = 40*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Ammo", {
            font = font,
            extended = false,
            size = 30*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Specials", {
            font = font,
            extended = false,
            size = 20*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Reload", {
            font = font,
            extended = false,
            size = 20*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.Charge", {
            font = font,
            extended = false,
            size = 10*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
    
        surface.CreateFont("Cool_HL2.History", {
            font = font,
            extended = false,
            size = 30*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })

        surface.CreateFont("Cool_HL2.Selector", {
            font = font,
            extended = false,
            size = 25*Cool_HL2.scale, 
            weight = 500,
            antialias = true,
        })
        
    end    
end