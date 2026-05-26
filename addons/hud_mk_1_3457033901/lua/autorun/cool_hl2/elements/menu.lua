local hud = "cool_hl2_hud_"
Cool_HL2.hud = CreateClientConVar(hud.."hud", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.hud_sway = CreateClientConVar(hud.."sway", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.hud_scale = CreateClientConVar(hud.."scale", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.font = CreateClientConVar(hud.."font", "Hitmarker Normal", {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.color_r = CreateClientConVar(hud.."color_r", 255, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.color_g = CreateClientConVar(hud.."color_g", 255, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.color_b = CreateClientConVar(hud.."color_b", 255, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.color_a = CreateClientConVar(hud.."color_a", 255, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.hazards = CreateClientConVar(hud.."hazards", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.indicator = CreateClientConVar(hud.."indicator", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.hazards_x = CreateClientConVar(hud.."hazards_x", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.hazards_y = CreateClientConVar(hud.."hazards_y", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.hazards_debug = CreateClientConVar(hud.."hazards_debug", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.status = CreateClientConVar(hud.."status", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.status_x = CreateClientConVar(hud.."status_x", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.status_y = CreateClientConVar(hud.."status_y", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    --Cool_HL2.status_hide = CreateClientConVar(hud.."status_hide", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    --Cool_HL2.status_hide_delay = CreateClientConVar(hud.."status_hide_delay", 3, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.equipments = CreateClientConVar(hud.."equipments", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.equipments_reload = CreateClientConVar(hud.."equipments_reload", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE}) 
    Cool_HL2.equipments_style = CreateClientConVar(hud.."equipments_style", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.equipments_x = CreateClientConVar(hud.."equipments_x", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.equipments_y = CreateClientConVar(hud.."equipments_y", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.history = CreateClientConVar(hud.."history", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.history_x = CreateClientConVar(hud.."history_x", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.history_y = CreateClientConVar(hud.."history_y", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.cvar_sfx = CreateClientConVar(hud.."sfx", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.cvar_scanline = CreateClientConVar(hud.."scanline", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})      
    Cool_HL2.cvar_abbration = CreateClientConVar(hud.."abberation", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.cvar_glitch = CreateClientConVar(hud.."glitch", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.cvar_distort = CreateClientConVar(hud.."distort", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})

Cool_HL2.selector = CreateClientConVar(hud.."selector", 1, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.selector_x = CreateClientConVar(hud.."selector_x", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})
    Cool_HL2.selector_y = CreateClientConVar(hud.."selector_y", 0, {FCVAR_USERINFO, FCVAR_ARCHIVE})

hook.Add("PopulateToolMenu", "HUD Mk.1 Menu", function()
    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings Main", "Main", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable HUD", hud.."hud")
        panel:CheckBox("Sway", hud.."sway")
        panel:NumSlider("Scale", hud.."scale", 0, 5, 1)
        panel:ColorPicker("Color", hud.."color_r", hud.."color_g", hud.."color_b", hud.."color_a")
        panel:TextEntry("Font", hud.."font")
        panel:ControlHelp([[True Name of your font (Open the font file and you will find it)]])
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings Status", "Status", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable Status", hud.."status")
        panel:NumSlider("Horizontal", hud.."status_x", -ScrW(), ScrW(), 0)
        panel:NumSlider("Vertical", hud.."status_y", -ScrH(), ScrH(), 0)
        --panel:CheckBox("Automatically Hiding HealthBar", hud.."status_hide")
        --panel:NumSlider("Automatically Hiding Delay", hud.."status_hide_delay", 0, 10, 2)
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings Weapons", "Weapons", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable Weapons", hud.."equipments")
        panel:CheckBox("Reload Hint", hud.."equipments_reload")
        panel:NumSlider("Horizontal", hud.."equipments_x", -ScrW(), ScrW(), 0)
        panel:NumSlider("Vertical", hud.."equipments_y", -ScrH(), ScrH(), 0)
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings Selector", "Selector", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable Selector", hud.."selector")
        panel:NumSlider("Horizontal", hud.."selector_x", -ScrW(), ScrW(), 0)
        panel:NumSlider("Vertical", hud.."selector_y", -ScrH(), ScrH(), 0)
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings History", "History", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable History", hud.."history")
        panel:NumSlider("Horizontal", hud.."history_x", -ScrW(), ScrW(), 0)
        panel:NumSlider("Vertical", hud.."history_y", -ScrH(), ScrH(), 0)
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings Hazards", "Hazards", "", "", function(panel)
        panel:ClearControls()

        panel:CheckBox("Enable Hazards Indicator", hud.."hazards")
        panel:CheckBox("Damage Indicator", hud.."indicator")
        panel:CheckBox("Debug Mode", hud.."hazards_debug")
        panel:NumSlider("Horizontal", hud.."hazards_x", -ScrW(), ScrW(), 0)
        panel:NumSlider("Vertical", hud.."hazards_y", -ScrH(), ScrH(), 0)
    end)

    spawnmenu.AddToolMenuOption("Options", "HUD Mk.1", "HUD Mk.1 Settings SFX", "Special Effects", "", "", function(panel)
        panel:ClearControls()

        panel:Help([[--Special Effects]])
        panel:ControlHelp([[Cool staff from 4HUD by YuRaNnNzZZ && DBot]])
        panel:CheckBox("Enable", hud.."sfx")
        panel:CheckBox("Distort", hud.."distort")
        panel:CheckBox("Scanline", hud.."scanline")
        panel:CheckBox("Aberration", hud.."abberation")
        panel:CheckBox("Glitch", hud.."glitch")
    end)
end)

