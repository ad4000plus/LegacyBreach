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

local inv_oper_data = inv_oper_data or {}
local hudButtonAnimations = hudButtonAnimations or {}
LocalPlayer().operdatainv = LocalPlayer().operdatainv or {}

net.Receive("SendInventoryDataOper", function(len, ply)
    local data = net.ReadTable()
    inv_oper_data = data
    LocalPlayer().operdatainv = inv_oper_data
    --NewLegacyInventoryFrame(data)
end)

surface.CreateFont("MM_Desc", {
  font = "Hitmarker Normal",
  size = ScreenScale( 4 ),
	extended = true,
	--scanlines = 3,
  weight = 400
})

surface.CreateFont("MM_Form", {
  font = "Hitmarker Normal",
  size = ScreenScale( 7 ),
	extended = true,
	--scanlines = 3,
  weight = 300
})

Breach = Breach or {}

BREACH.AmmoTranslation = {
	["AR2"] = "l:machinegun_ammo",
	["GRU"] = "l:gru_ammo",
	["SMG1"] = "l:smg_ammo",
	["Pistol"] = "l:pistol_ammo",
	["Revolver"] = "l:revolver_ammo",
	["GOC"] = "l:goc_ammo",
	["Shotgun"] = "l:shotgun_ammo",
	["Sniper"] = "l:sniper_ammo",
}

local ammo_maxs = {

	["Pistol"] = 60,
	["Revolver"] = 30,
	["SMG1"] = 120,
	["AR2"] = 120,
	["Shotgun"] = 80,
	["Sniper"] = 30,
  	["RPG_Rocket"] = 2,
	["GOC"] = 120,
	["GRU"] = 120,

}

function ReadInventoryData(ply)
    -- Мгновенно открываем инвентарь с локальными данными
    if LocalPlayer().operdatainv then
        NewLegacyInventoryFrame(LocalPlayer().operdatainv)
    else
        -- Если локальных данных нет (например, первый запуск), открываем пустой инвентарь
        NewLegacyInventoryFrame({ Items = {} })
    end

    -- Запрашиваем актуальные данные с сервера
    net.Start("AskInventoryData")
    net.SendToServer()
end
concommand.Add("dev_new_inventory", ReadInventoryData)

local function TakeItem(id)
    if timer.Exists("Invent_Take_CD") then return end
    if LocalPlayer():GetActiveWeapon() and LocalPlayer():GetActiveWeapon().dt and LocalPlayer():GetActiveWeapon().dt.PinPulled then return end
    --if LocalPlayer():GetNWInt("ActiveSlot") == id then return end
	timer.Create("Invent_Take_CD", 0.5, 1, function() end)
    net.Start("InventoryTakeItem")
    net.WriteInt(id,8)
    net.SendToServer()
	LocalPlayer():SelectWeapon("br_holster")
end

local function TakeVictimItem(id)
    --if timer.Exists("Invent_Take_CD") then return end
    --if LocalPlayer():GetNWInt("ActiveSlot") == id then return end
	--timer.Create("Invent_Take_CD", 1.5, 1, function() end)
    net.Start("InventoryTakeVictimItem")
    net.WriteInt(id,8)
    net.SendToServer()
    ReadInventoryData()
	--LocalPlayer():SelectWeapon("br_holster")
end

local function DropItem(id)
    if LocalPlayer():GetActiveWeapon() and LocalPlayer():GetActiveWeapon().dt and LocalPlayer():GetActiveWeapon().dt.PinPulled then return end
    net.Start("InventoryDropItem")
    net.WriteInt(id,8)
    net.SendToServer()
	ReadInventoryData()
end

local function DragID(old,new)
    if new > tonumber(LocalPlayer():GetNWInt("InventoryMaxSlots")) then return end
	net.Start("InventoryDragAnDrop")
    net.WriteInt(old,8)
	net.WriteInt(new,8)
    net.SendToServer()
end

local lookaroundendtime = 0
local lookingaround = false
local waitbegin = false
local reverse_look = false
local headang = Angle(0,0,0)
local blink_tar = NULL--surv.Entity
local blinkback = false
local blinklerp = 0
local doblink = false
local blink_speed = 7
local lookaround_val = 0

local function DrawInspectWindow( wep, customname, id )

	if ( IsValid( Breach.InventoryMainFrame.InspectWindow ) ) then

		Breach.InventoryMainFrame.InspectWindow:Remove()

	end

	local client = LocalPlayer()

	if ( ( Breach.InventoryMainFrame.NextSound || 0 ) < CurTime() ) then

		Breach.InventoryMainFrame.NextSound = CurTime() + FrameTime() * 33
		client:EmitSound( "character.inventory_interaction" )

	end

	Breach.InventoryMainFrame.SelectedID = id

	surface.SetFont( "BudgetNewSmall2" )
	local swidth, sheight = surface.GetTextSize( wep and wep.ClassName and L(GetLangWeapon(wep.ClassName)) || "ERROR!" )

	Breach.InventoryMainFrame.InspectWindow = vgui.Create( "DPanel" )
	Breach.InventoryMainFrame.InspectWindow:SetSize( ScrW() / 6.7, ScrH() / 3.9)
	Breach.InventoryMainFrame.InspectWindow:SetText( "" )
	Breach.InventoryMainFrame.InspectWindow:SetPos( ScrW() / 1.71, ScrH() / 3.6 )
	Breach.InventoryMainFrame.InspectWindow.OnRemove = function()

		if ( IsValid( Breach.InventoryMainFrame ) ) then

			Breach.InventoryMainFrame.SelectedID = nil

		end

	end
	Breach.InventoryMainFrame.InspectWindow.Paint = function( self, w, h )

		if ( !vgui.CursorVisible() ) then

			self:Remove()

		end
        if weapons.GetStored(wep) and weapons.GetStored(wep).InvIcon then
            surface.SetDrawColor(Color(255,255,255,255))
            surface.SetMaterial(weapons.GetStored(wep).InvIcon)
            surface.DrawTexturedRect(w/4, h/32, h / 2, h/2)
        else
            surface.SetDrawColor(Color(255,255,255,alpha))
            surface.SetMaterial(Material("nextoren/gui/new_icons/missing.png"))
            surface.DrawTexturedRect(w/4, h/32, h / 2, h/2)
        end
        local ygli_color = Color(255,255,255)
        if weapons.GetStored(wep) then
            if weapons.GetStored(wep).red == "OMG" then
                ygli_color = Color(247,243,45)
                draw.DrawText("ЛЕГЕНДАРНЫЙ ПРЕДМЕТ", "MogM_6", w/64, h/64, ygli_color, TEXT_ALIGN_LEFT)
            end
            if weapons.GetStored(wep).red == "SCP" then
                ygli_color = Color(255,108,108)
                draw.DrawText("Аномальный обьект", "MogM_6", w/64, h/64, ygli_color, TEXT_ALIGN_LEFT)
            end
        end
        draw.DrawText(customname || weapons.GetStored(wep) and weapons.GetStored(wep).ClassName and GetLangWeapon(wep) || "Неизвестный предмет!", "MogM_5", w/64, h/2.4, ygli_color, TEXT_ALIGN_LEFT)
        if LocalPlayer().operdatainv["Items"][id].drink then
            draw.DrawText("В стакане налито : " .. LocalPlayer().operdatainv["Items"][id].drink, "MogM_5", w/64, h/1.7, ygli_color, TEXT_ALIGN_LEFT)
        else
           -- print(GetLangWeaponDesc(weapons.GetStored(wep).ClassName))
            --draw.DrawText(weapons.GetStored(wep) and weapons.GetStored(wep).Desc and weapons.GetStored(wep).Desc || "Я понятия не имею что это и для чего оно надо!", "MogM_4", w/64, h/1.7, ygli_color, TEXT_ALIGN_LEFT)
            --print(weapons.GetStored(wep).Desc)
            --print(GetLangWeaponDesc(weapons.GetStored(wep).ClassName))
            local tasks = weapons.GetStored(wep) and weapons.GetStored(wep).Desc || GetLangWeaponDesc(wep) || ""
            local y = ScrH() * 0.139
            surface.SetFont("MogM_4")
            local lines = {}
            local line = ""
            
            for word in tasks:gmatch("%S+") do
              local testLine = line .. (line == "" and "" or " ") .. word
              local tw = surface.GetTextSize(testLine)
              if tw > ScrW() / 7 then
                table.insert(lines, line)
                line = word
              else
                line = testLine
              end
            end
            table.insert(lines, line)
            
            for i, textLine in ipairs(lines) do
              --draw.DrawText(textLine, "MM_Level", scrw * 0.0052, y + (i-1)*scrh * 0.0185, color_white)
              draw.DrawText(textLine, "MogM_4", w/64, h/2.12 + (i-1)*ScrW() / 128, ygli_color, TEXT_ALIGN_LEFT)
            end
        end
        --self:SetPos( gui.MouseX() + 15, gui.MouseY() )
		--DrawBlurPanel( self )

		--if ( !customname ) then
--
		--	self:SetSize( swidth + 8, sheight + 4 )
		--	draw.SimpleText( customname || wep and wep.ClassName and L(GetLangWeapon(wep.ClassName)) || "ERROR!", "BudgetNewSmall2", 5, 2, clrgreyinspect2, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
		--	draw.SimpleText( customname || wep and wep.ClassName and L(GetLangWeapon(wep.ClassName)) || "ERROR!", "BudgetNewSmall2", 4, 0, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
	--
--
--
--
		--else
--
		--	self:SetSize( swidth + 8, sheight + 4 )
		--	draw.SimpleText( GetLangWeapon(wep.ClassName), "BudgetNewSmall2", 6, 2, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
		--	draw.SimpleText( customname || wep and wep.ClassName and GetLangWeapon(wep.ClassName) || "ERROR!", "BudgetNewSmall2", 4, 0, ColorAlpha( color_white, 210 ), TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
		--	
		--end

	end

end

local dragData = {
    handledByButton = false,
    isDragging = false,
    startIndex = nil,
    itemData = nil,
    dragIcon = nil,
    dragTimer = nil,
    mousePressed = false,
    animScale = 0.85,
    animAlpha = 200,
    dragDistance = 0,
    startMouseX = 0,
    startMouseY = 0
}

function SwapItemsLocally(oldIndex, newIndex)
    local data = inv_oper_data["Items"]
    if not data then return end
    data[oldIndex], data[newIndex] = data[newIndex], data[oldIndex]

    if IsValid(Breach.InventoryMainFrame) then
        local btnOld = Breach.InventoryMainFrame["InventoryButton_" .. oldIndex]
        local btnNew = Breach.InventoryMainFrame["InventoryButton_" .. newIndex]
        if btnOld then btnOld.itemData = data[oldIndex] or {} end
        if btnNew then btnNew.itemData = data[newIndex] or {} end
    end
end

function NewLegacyInventoryFrame(data,loot_data)
local client = LocalPlayer()
if IsValid(MainMogFrame) then return end
local ply = client
if not Breach.InventoryPanels then
    Breach.InventoryPanels = {}
end

--if IsValid(Breach.InventoryMainFrame) then
--    UpdateInventoryFrame(data, loot_data)
--    return
--end


local buttonAnimations = {}
local activeSlot = client:GetNWInt("ActiveSlot") or 0

if IsValid(Breach.InventoryMainFrame) then
    if IsValid(Breach.InventoryMainFrame.Survivor) then
        Breach.InventoryMainFrame.Survivor:Remove()
    end

    if IsValid(Breach.InventoryMainFrame.RadioPanel) then
        Breach.InventoryMainFrame.RadioPanel:Remove()
    end
    
    if IsValid(Breach.InventoryMainFrame.armortable) then
        Breach.InventoryMainFrame.armortable:Remove()
    end
    
    for i = 1, 12 do
        local buttonName = "InventoryButton_" .. i
        if IsValid(Breach.InventoryMainFrame[buttonName]) then
            Breach.InventoryMainFrame[buttonName]:Remove()
        end
    end
    
    if IsValid(Breach.InventoryMainFrame.dragPanel) then
        Breach.InventoryMainFrame.dragPanel:Remove()
    end
else
    Breach.InventoryMainFrame = vgui.Create("DPanel")
    Breach.InventoryMainFrame:SetSize(ScrW() / 2, ScrH()/2)
    Breach.InventoryMainFrame:Center()
end

Breach.InventoryMainFrame.dragPanel = vgui.Create("DPanel")
local dragPanel = Breach.InventoryMainFrame.dragPanel
dragPanel:SetSize(ScrW(), ScrH())
dragPanel:SetPos(0, 0)
dragPanel:SetMouseInputEnabled(false)
dragPanel:SetKeyboardInputEnabled(false)
dragPanel.Paint = function(self, w, h)
    if dragData.isDragging and dragData.dragIcon then
        local x, y = gui.MousePos()
        local iconSize = ScrH() / 12 * dragData.animScale
        
        surface.SetDrawColor(Color(255,255,255, dragData.animAlpha))
        surface.SetMaterial(dragData.dragIcon)
        surface.DrawTexturedRect(x - iconSize/2, y - iconSize/2, iconSize, iconSize)
        
        surface.SetDrawColor(0, 0, 0, dragData.animAlpha * 0.3)
        surface.DrawTexturedRect(x - iconSize/2 + 1, y - iconSize/2 + 1, iconSize, iconSize)
    end
end
-- панель лутания
if loot_data != nil and !table.IsEmpty(loot_data) then
    if IsValid(Breach.InventoryMainFrame.loot) then
        Breach.InventoryMainFrame.loot:Remove()
    end
    Breach.InventoryMainFrame.loot = vgui.Create("DPanel")
    Breach.InventoryMainFrame.loot:SetPos(ScrW() / 1.32,ScrH() / 4)
    Breach.InventoryMainFrame.loot:SetSize(ScrW() / 6,ScrH() / 2)
    Breach.InventoryMainFrame.loot.Paint = function(self, w, h)
        if !IsValid(Breach.InventoryMainFrame) then self:Remove() end
        DrawBlurPanel( self )
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
        draw.DrawText(LocalPlayer():GetNamesurvivor(), "MM_Level", w/2, h/64, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    Breach.InventoryMainFrame.loot.SP = vgui.Create("DScrollPanel",Breach.InventoryMainFrame.loot)
    local sbar = Breach.InventoryMainFrame.loot.SP:GetVBar()
    function sbar:Paint(w, h)
    end
    function sbar.btnUp:Paint(w, h)
    end
    function sbar.btnDown:Paint(w, h)
    end
    function sbar.btnGrip:Paint(w, h)
        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    end

    --Breach.InventoryMainFrame.loot.SP:SetPos(ScrW() / 1.32,ScrH() / 4)
    --Breach.InventoryMainFrame.loot.SP:SetSize(ScrW() / 6,ScrH() / 2)
    Breach.InventoryMainFrame.loot.SP:Dock(FILL)
    --Breach.InventoryMainFrame.loot.SP:SetSize(0,50)
    Breach.InventoryMainFrame.loot.SP:DockMargin(0, 30, 0, 20)

    Breach.InventoryMainFrame.loot.SP.Paint = function(self, w, h)
        if !IsValid(Breach.InventoryMainFrame) then self:Remove() end
        --DrawBlurPanel( self )
        --surface.SetDrawColor(0, 0, 0, 255)
        --surface.DrawOutlinedRect(0, 0, w, h, 1)
        --SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
    end

    Breach.InventoryMainFrame.loot.SP.PaintOver = function(self, w, h)
        --SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
    end

    for k = 1, 12 do
        local v = loot_data.Items[k] or {}
        if table.IsEmpty(v) then continue end
        local button = vgui.Create("DButton", Breach.InventoryMainFrame.loot.SP)
        local w, h = button:GetSize()
        button:SetText(" ")
        button:Dock(TOP)
        button:SetSize(0,50)
        button:DockMargin(10, 5, 10, 5)
        button.Paint = function(self, w, h)
            if weapons.GetStored(v.class) and weapons.GetStored(v.class).droppable == false then
                draw.RoundedBox(0,0,0,w,h,Color(206,99,99,50))
            else
                draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
            end
            SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
            if weapons.GetStored(v.class) and weapons.GetStored(v.class).InvIcon != nil then
                surface.SetDrawColor(Color(255,255,255,alpha))
                surface.SetMaterial(weapons.GetStored(v.class).InvIcon)
                surface.DrawTexturedRect(0, 0, h , h )
            else
                draw.DrawText("?", "MM_BigName", w/2, h/2.5, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end

            --if weapons.GetStored(v.class) and weapons.GetStored(v.class).droppable == false then
            --    surface.SetDrawColor(Color(206,99,99,255))
            --    surface.SetMaterial(Material("nextoren/mog/abb/locked.png"))
            --    surface.DrawTexturedRect(w/12, h/16, h / 4, h / 4)
            --end
            draw.DrawText(weapons.GetStored(v.class).PrintName, "MM_Exp", w/6, h/2.5, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.DrawText(k, "MM_Exp", w/1.03, h/1.6, Color(255,255,255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        end
        button.OnMouseReleased = function(self, mouseCode)
            if weapons.GetStored(v.class) and weapons.GetStored(v.class).droppable == false then return end
            if mouseCode == MOUSE_LEFT then
                TakeVictimItem(k)
                self:Remove()
            elseif mouseCode == MOUSE_RIGHT then
                DropItem(k)
            end
        end
    end

	for ammotype, amount in pairs(loot_data.Ammo) do
		--local button = vgui.Create("DButton", Breach.InventoryMainFrame.loot.SP)
		--local w, h = button:GetSize()
		--button:SetText("")
		--button:SetSize(w, h + 10)
		--button:Dock( TOP )
		--button:DockMargin( 10, 10, 10, 2 )
		--button.AmmoType = ammotype
		--button.Amount = amount
		--button.Paint = function(self, w, h)
		--	--draw.RoundedBox( 0, 0, 0, w, h, Color(2,2,2,255) )
		--	--surface.SetDrawColor( color_white )
		--	--surface.SetMaterial( frame )
		--	--surface.DrawTexturedRect( -5, 0, w+10, h )
		--	--local translation = BREACH.AmmoTranslation[game.GetAmmoName(ammotype)] or game.GetAmmoName(ammotype)
		--	--local str = BREACH.TranslateString(translation)
		--	--draw.SimpleText( str..L" l:looted_ammo_pt2", "BudgetNewMini", 5, 6, clrgreyinspect2, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
		--	--draw.SimpleText( str..L" l:looted_ammo_pt2", "BudgetNewMini", 4, 4, color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_LEFT )
		--end--

        local button = vgui.Create("DButton", Breach.InventoryMainFrame.loot.SP)
        local w, h = button:GetSize()
        button:SetText(" ")
        button:Dock(TOP)
        button:SetSize(0,50)
        button:DockMargin(10, 5, 10, 5)
        button.AmmoType = ammotype
		button.Amount = amount
        button.Paint = function(self, w, h)
            --if weapons.GetStored(v.class) and weapons.GetStored(v.class).droppable == false then
                draw.RoundedBox(0,0,0,w,h,Color(255,172,134,10))
            --else
            --    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
            --end
            SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
            --if weapons.GetStored(v.class) and weapons.GetStored(v.class).InvIcon != nil then
            --    surface.SetDrawColor(Color(255,255,255,alpha))
            --    surface.SetMaterial(weapons.GetStored(v.class).InvIcon)
            --    surface.DrawTexturedRect(0, 0, h , h )
            --else
            --    draw.DrawText("?", "MM_BigName", w/2, h/2.5, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            --end

            --if weapons.GetStored(v.class) and weapons.GetStored(v.class).droppable == false then
            --    surface.SetDrawColor(Color(206,99,99,255))
            --    surface.SetMaterial(Material("nextoren/mog/abb/locked.png"))
            --    surface.DrawTexturedRect(w/12, h/16, h / 4, h / 4)
            --end
            local translation = BREACH.AmmoTranslation[game.GetAmmoName(ammotype)] or game.GetAmmoName(ammotype)
			local str = BREACH.TranslateString(translation)
            draw.DrawText(str..L" l:looted_ammo_pt2", "MM_Exp", w/6, h/2.5, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.DrawText("Подсумки", "MM_Exp", w/1.03, h/1.6, Color(255,255,255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            draw.DrawText(amount, "MM_Level", w/12, h/3.5, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        button.OnMouseReleased = function(self, mouseCode)
            if mouseCode == MOUSE_LEFT then
                net.Start("InventoryTakeVictimAmmo", true)
					net.WriteUInt(self.AmmoType, 16)
					net.WriteUInt(amount, 16)
				net.SendToServer()
                self:Remove()
                ReadInventoryData()
            elseif mouseCode == MOUSE_RIGHT then
                --DropItem(k)
            end
        end
	end

end
-- конец панели лутания

Breach.InventoryMainFrame.Effects = vgui.Create("DScrollPanel")
local sbar = Breach.InventoryMainFrame.Effects:GetVBar()
function sbar:Paint(w, h)
end
function sbar.btnUp:Paint(w, h)
end
function sbar.btnDown:Paint(w, h)
end
function sbar.btnGrip:Paint(w, h)
    --surface.SetDrawColor(0, 0, 0, 255)
    --surface.DrawOutlinedRect(0, 0, w, h, 1)
    --SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 32)
end

Breach.InventoryMainFrame.Effects:SetPos(ScrW() / 8,ScrH() / 4)
Breach.InventoryMainFrame.Effects:SetSize(ScrW() / 8,ScrH() / 2)

Breach.InventoryMainFrame.Effects.Paint = function(self, w, h)
    if !IsValid(Breach.InventoryMainFrame) then self:Remove() end
    --draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
    --DrawBlurPanel(self)
    --surface.SetDrawColor(0, 0, 0, 255)
    --surface.DrawOutlinedRect(0, 0, w, h, 1)
end

Breach.InventoryMainFrame.Effects.PaintOver = function(self, w, h)
    --SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
end
-- weapon_checker
if table.HasValue(GetRoleTableSH(client:GetRoleName()).weapons, "weapon_cqc") then
	Breach.InventoryMainFrame.cqc = vgui.Create("DButton", Breach.InventoryMainFrame.Effects)
	Breach.InventoryMainFrame.cqc:SetText(" ")
	Breach.InventoryMainFrame.cqc:Dock(TOP)
	-- Заменяем фиксированную высоту 50 на относительную
	Breach.InventoryMainFrame.cqc:SetSize(0, ScrH() / 22)  -- ~49px при 1080p
	-- Заменяем фиксированные отступы DockMargin(10,10,10,1)
	Breach.InventoryMainFrame.cqc:DockMargin(ScrW() * 0.0052, ScrH() * 0.0093, ScrW() * 0.0052, ScrH() * 0.001)  -- ~10px,10px,10px,1px при 1920x1080
	Breach.InventoryMainFrame.cqc.DoClick = function()
		net.Start("InventoryEffect_CQC")
		net.SendToServer()
	end
	Breach.InventoryMainFrame.cqc.DoRightClick = function()
		Breach.InventoryMainFrame.cqc.DoClick()
	end
	Breach.InventoryMainFrame.cqc.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 100))
		surface.SetDrawColor(Color(255, 255, 255))
		surface.SetMaterial(Material("nextoren/gui/new_icons/disarm.png"))
		surface.DrawTexturedRect(0, 0, h, h)
		SigmaYgliDraw(0, 0, h, h, Color(255, 255, 255), ScrH() / 64)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255), ScrH() / 64)
		draw.DrawText("Обезоруживание", "MogM_6", w / 4, h / 5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("Наведитесь на цель и", "MogM_4", w / 4, h / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("нажмите на способность", "MogM_4", w / 4, h / 1.5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

-- weapon_cannibal (исправлено: предыдущий комментарий был с ошибкой, здесь проверка на "weapon_cannibal")
if table.HasValue(GetRoleTableSH(client:GetRoleName()).weapons, "weapon_cannibal") then
	Breach.InventoryMainFrame.cannibal = vgui.Create("DButton", Breach.InventoryMainFrame.Effects)
	Breach.InventoryMainFrame.cannibal:SetText(" ")
	Breach.InventoryMainFrame.cannibal:Dock(TOP)
	Breach.InventoryMainFrame.cannibal:SetSize(0, ScrH() / 22)
	Breach.InventoryMainFrame.cannibal:DockMargin(ScrW() * 0.0052, ScrH() * 0.0093, ScrW() * 0.0052, ScrH() * 0.001)
	Breach.InventoryMainFrame.cannibal.DoClick = function()
		net.Start("InventoryEffect_cannibal")
		net.SendToServer()
	end
	Breach.InventoryMainFrame.cannibal.DoRightClick = function()
		Breach.InventoryMainFrame.cannibal.DoClick()
	end
	Breach.InventoryMainFrame.cannibal.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 100))
		surface.SetDrawColor(Color(255, 255, 255))
		surface.SetMaterial(Material("nextoren/gui/new_icons/canibalism.png"))
		surface.DrawTexturedRect(0, 0, h, h)
		SigmaYgliDraw(0, 0, h, h, Color(255, 255, 255), ScrH() / 64)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255), ScrH() / 64)
		draw.DrawText("Каннибализм", "MogM_6", w / 4, h / 5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("Наведитесь на цель и", "MogM_4", w / 4, h / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("нажмите на способность", "MogM_4", w / 4, h / 1.5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

-- weapon_checker (если подразумевалась именно эта проверка, как в исходном фрагменте)
if table.HasValue(GetRoleTableSH(client:GetRoleName()).weapons, "weapon_checker") then
	Breach.InventoryMainFrame.checker = vgui.Create("DButton", Breach.InventoryMainFrame.Effects)
	Breach.InventoryMainFrame.checker:SetText(" ")
	Breach.InventoryMainFrame.checker:Dock(TOP)
	Breach.InventoryMainFrame.checker:SetSize(0, ScrH() / 22)
	Breach.InventoryMainFrame.checker:DockMargin(ScrW() * 0.0052, ScrH() * 0.0093, ScrW() * 0.0052, ScrH() * 0.001)
	Breach.InventoryMainFrame.checker.DoClick = function()
		net.Start("InventoryEffect_checker")
		net.SendToServer()
	end
	Breach.InventoryMainFrame.checker.DoRightClick = function()
		Breach.InventoryMainFrame.checker.DoClick()
	end
	Breach.InventoryMainFrame.checker.Paint = function(self, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 100))
		surface.SetDrawColor(Color(255, 255, 255))
		surface.SetMaterial(Material("nextoren/gui/new_icons/player_check.png"))
		surface.DrawTexturedRect(0, 0, h, h)
		SigmaYgliDraw(0, 0, h, h, Color(255, 255, 255), ScrH() / 64)
		SigmaYgliDraw(0, 0, w, h, Color(255, 255, 255), ScrH() / 64)
		draw.DrawText("Проверка Класса", "MogM_6", w / 4, h / 5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("Наведитесь на цель и", "MogM_4", w / 4, h / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.DrawText("нажмите на способность", "MogM_4", w / 4, h / 1.5, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

-- Я выдрал себе волос

dragPanel:SetVisible(false)

Breach.InventoryMainFrame.Paint = function( self, w, h )
    DrawBlurPanel( self )
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)

    draw.RoundedBox( 0, w / 1.5, h / 16, w / 3.3, h / 2.9, Color(0,0,0,100) )
    SigmaYgliDraw(w / 1.5, h / 16, w / 3.3, h / 2.9, Color(255,255,255),ScrH() / 64)

    --draw.RoundedBox( 0, w / 1.5, h / 2.3, w / 3.3, h / 7.9, Color(0,0,0,100) )
    --SigmaYgliDraw(w / 1.5, h / 2.3, w / 3.3, h / 7.9, Color(255,255,255),ScrH() / 64)

    --surface.SetDrawColor(Color(255,255,255))
    --surface.SetMaterial(Material("nextoren/gui/new_icons/sila.png"))
    --surface.DrawTexturedRect(w / 1.35, h / 2.43, h / 6, h / 6)
--
    --surface.SetDrawColor(Color(255,255,255))
    --surface.SetMaterial(Material("nextoren/gui/new_icons/trys.png"))
    --surface.DrawTexturedRect(w / 1.25, h / 2.43, h / 6, h / 6)
    draw.DrawText(LocalPlayer():GetNamesurvivor(), "MM_Level", w/2, h/128, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
local function GlobalMouseRelease(mouseCode)
    if mouseCode == MOUSE_LEFT and dragData.mousePressed then
        dragData.mousePressed = false

        if dragData.isDragging then
            -- Проверяем, была ли мыша отпущена над кнопкой
            if not dragData.handledByButton then
                -- Мышь отпущена не над кнопкой – выбрасываем предмет
                if dragData.startIndex then
                    DropItem(dragData.startIndex)
                    timer.Simple(0.1, function()
                        if IsValid(Breach.InventoryMainFrame) then
                            ReadInventoryData()
                        end
                    end)
                end
            end

            -- Полный сброс состояния перетаскивания
            dragData.isDragging = false
            dragData.startIndex = nil
            dragData.itemData = nil
            dragData.dragIcon = nil
            dragData.handledByButton = false
            dragData.animScale = 0.85
            dragData.animAlpha = 200
            dragData.dragDistance = 0

            dragPanel:SetVisible(false)
        end

        if dragData.dragTimer then
            timer.Remove(dragData.dragTimer)
            dragData.dragTimer = nil
        end
    end
end
hook.Add("VGUIMouseReleased", "InventoryDragRelease", GlobalMouseRelease)
hook.Add("PlayerButtonUp", "InventoryDragReleaseGlobal", function(ply, button)
    if button == MOUSE_LEFT and dragData.mousePressed then
        GlobalMouseRelease(MOUSE_LEFT)
    end
end)

Breach.InventoryMainFrame.Survivor = vgui.Create( "DModelPanel", Breach.InventoryMainFrame )
local surv = Breach.InventoryMainFrame.Survivor
surv:SetSize(ScrW() * 330 / 1920, ScrH() * 475 / 1080)
surv:SetPos(ScrW() / 64, ScrH() / 32)

surv.PaintOver = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
end

surv.CustomPaint = function(self, w, h)
    surface.SetDrawColor( bgcol )
    surface.SetMaterial( backgroundmat )
    surface.DrawTexturedRect( 0, 0, w, h )
end

surv:SetModel(client:GetModel())
surv.Entity:SetSkin(ply:GetSkin())
surv:SetFOV(23)

local vec = Vector(0,0,-13)
local seq = surv.Entity:LookupSequence("mpf_batonidle1")
surv.Angles = Angle(0,56,0)

surv.LayoutEntity = function(self, ent)
    ent:SetPos(vec)
    ent:SetAngles(self.Angles)
    if ent:GetCycle() == 1 then ent:SetCycle(0) end
    ent:SetCycle(math.Approach(ent:GetCycle(), 1, 0.00039172791875899))
end

surv:SetCursor("arrow")
surv.Entity:ManipulateBoneAngles(surv.Entity:LookupBone("ValveBiped.Bip01_R_UpperArm"), Angle(5,0,0))
surv.Entity:ManipulateBoneAngles(surv.Entity:LookupBone("ValveBiped.Bip01_L_UpperArm"), Angle(-2,0,0))
surv.Entity:ResetSequence(seq)

for i = 0, ply:GetNumBodyGroups() do
    surv.Entity:SetBodygroup(i, ply:GetBodygroup(i))
end

local gloves_bl_models = {
	"models/cultist/humans/class_d/shaky/class_d_bor_new.mdl",
	"models/cultist/humans/class_d/shaky/class_d_fat_new.mdl",
	"models/cultist/humans/class_d/class_d_cleaner.mdl",
	"models/cultist/humans/class_d/class_d_cleaner_female.mdl",
	"models/cultist/humans/sci/scientist_female.mdl"
}
if LEFACY_GLOVES_BOY[client:SteamID64()] or LEFACY_GLOVES_MGE[client:SteamID64()] or client:IsPremium() or LEFACY_GLOVES_d_1[client:SteamID64()] then
	for _, bonemerge in pairs(client:LookupBonemerges()) do
		if !IsValid(bonemerge) then continue end
		if bonemerge:GetModel() == "models/imperator/hands/skins/stanadart.mdl" then
			if
			client:GTeam() != TEAM_SPEC 
			and client:GTeam() != TEAM_SCP 
			and client:GTeam() != TEAM_ARENA
			and client:GTeam() != TEAM_NAZI
			and client:GTeam() != TEAM_AMERICA
			and client:GTeam() != TEAM_RESISTANCE
			and client:GTeam() != TEAM_COMBINE
			and client:GTeam() != TEAM_AR
			and client:GTeam() != TEAM_ALPHA1 and !table.HasValue(gloves_bl_models,client:GetModel()) then 
				local have_gloves = false
				for k1,v1 in pairs(surv.Entity:GetMaterials()) do
					if v1 == "models/weapons/c_arms_combine/c_arms_combinesoldier_hands" then
						have_gloves = true
					end
				end
				for k1,v1 in pairs(surv.Entity:GetMaterials()) do
					if 
					v1 == "models/weapons/c_arms_combine/c_arms_combinesoldier_hands" 
					or v1 == "models/all_scp_models/class_d/arms" 
					or v1 == "models/all_scp_models/class_d/arms_b" 
					or v1 == "models/all_scp_models/shared/f_hands/f_hands_black" 
					or (v1 == "models/all_scp_models/shared/f_hands/f_hands_white" and !have_gloves)
					or v1 == "models/all_scp_models/sci/sci_hands" 
					or v1 == "models/all_scp_models/shared/f_hands/f_hands_gloves" 
					then
						surv.Entity:SetSubMaterial(k1 - 1,"models/imperator/female/no_draw")
					end
				end
			end
		end
	end
end

for _, bonemerge in pairs(client:LookupBonemerges()) do
    if !IsValid(bonemerge) then continue end
    local head
    if CORRUPTED_HEADS[bonemerge:GetModel()] then
        head = surv:BoneMerged(bonemerge:GetModel(), bonemerge:GetSubMaterial(1), bonemerge:GetInvisible(), bonemerge:GetSkin(), Color(255,255,255))
    elseif bonemerge:GetModel():find('/hair/') then
        head = surv:BoneMerged(bonemerge:GetModel(), bonemerge:GetSubMaterial(0), bonemerge:GetInvisible(), bonemerge:GetSkin(), string.ToColor(client:GetNWString("HairColor")))
    else
        head = surv:BoneMerged(bonemerge:GetModel(), bonemerge:GetSubMaterial(0), bonemerge:GetInvisible(), bonemerge:GetSkin(), Color(255,255,255))
    end
    
    if bonemerge:GetModel():find('male_head') then
        surv.headply = bonemerge
        surv.headpanel = head
    end
    
    for i = 0, 3 do
        head:SetBodygroup(i, bonemerge:GetBodygroup(i))
    end
end

local function AnimateItemSwap(oldIndex, newIndex)
    if buttonAnimations[oldIndex] and buttonAnimations[newIndex] then
        buttonAnimations[oldIndex].swapAnim = {
            targetX = buttonAnimations[newIndex].originalX,
            targetY = buttonAnimations[newIndex].originalY,
            progress = 0,
            active = true
        }
        
        buttonAnimations[newIndex].swapAnim = {
            targetX = buttonAnimations[oldIndex].originalX,
            targetY = buttonAnimations[oldIndex].originalY,
            progress = 0,
            active = true
        }
        
        timer.Simple(2, function()
            if buttonAnimations[oldIndex] then
                buttonAnimations[oldIndex].swapAnim = nil
            end
            if buttonAnimations[newIndex] then
                buttonAnimations[newIndex].swapAnim = nil
            end
        end)
    end
end

local function FinishDrag(targetIndex)
    if not dragData.isDragging or not dragData.startIndex then return end
    local old, new = dragData.startIndex, targetIndex
    if old and new and old ~= new then
        SwapItemsLocally(old, new)
        --AnimateItemSwap(old, new)
        net.Start("InventoryDragAnDrop")
        net.WriteInt(old, 8)
        net.WriteInt(new, 8)
        net.SendToServer()
    end
    
    dragData.isDragging = false
    dragData.startIndex = nil
    dragData.itemData = nil
    dragData.dragIcon = nil
    dragData.animScale = 0.85
    dragData.animAlpha = 200
    dragData.dragDistance = 0
    
    for i = 1, 12 do
        if buttonAnimations[i] then
            buttonAnimations[i].press = 0
            buttonAnimations[i].dragHover = 0
            buttonAnimations[i].scale = 1
        end
    end
end

local function StartDrag(button, index, itemData)
    if dragData.isDragging then return end
    
    dragData.isDragging = true
    dragData.startIndex = index
    dragData.itemData = itemData
    
    dragData.animScale = 0.85
    dragData.animAlpha = 200
    
    if itemData.icon then
        dragData.dragIcon = itemData.icon
    elseif weapons.GetStored(itemData.class) and weapons.GetStored(itemData.class).InvIcon then
        dragData.dragIcon = weapons.GetStored(itemData.class).InvIcon
    end
    
    dragPanel:SetVisible(true)
    dragPanel:MoveToFront()
    
    if buttonAnimations[index] then
        buttonAnimations[index].press = 1
        buttonAnimations[index].scale = 0.85
    end
end

for k = 1, 12 do
    local v = data["Items"][k] or {}
    local buttonName = "InventoryButton_" .. k
    local button = vgui.Create("DButton", Breach.InventoryMainFrame)
    button:SetText(" ")
    button.id = k
    button.itemData = v
    
    Breach.InventoryMainFrame[buttonName] = button
    
    local posX, posY
    if k <= 6 then
        posX = ScrW() / 5 + ScrW() / 20.75 * (k - 1)
        posY = ScrH() / 3.37
    else
        posX = ScrW() / 5 + ScrW() / 20.75 * (k - 7)
        posY = ScrH() / 2.59
    end
    
    button:SetPos(posX, posY)
    button:SetSize(ScrH() / 12.5, ScrH() / 12.5)
    
    button.originalX = posX
    button.originalY = posY
    
    buttonAnimations[k] = {
        x = posX,
        y = posY,
        originalX = posX,
        originalY = posY,
        scale = 1,
        alpha = 255,
        hover = 0,
        press = 0,
        pressTarget = 0,
        selected = 0,
        glow = 0,
        dragHover = 0
    }
    
    local isActiveSlot = (activeSlot == k)
    if isActiveSlot then
        buttonAnimations[k].selected = 1
        buttonAnimations[k].glow = 1
    end
    
    button.Think = function(self)
    local anim = buttonAnimations[k]
    
    anim.press = Lerp(FrameTime() * 8, anim.press, anim.pressTarget)
    
    if self:IsHovered() and not dragData.isDragging then
        anim.hover = Lerp(FrameTime() * 10, anim.hover, 1)
    else
        anim.hover = Lerp(FrameTime() * 10, anim.hover, 0)
    end
    
    if dragData.isDragging and dragData.startIndex ~= k and self:IsHovered() then
        anim.dragHover = Lerp(FrameTime() * 10, anim.dragHover, 1)
    else
        anim.dragHover = Lerp(FrameTime() * 10, anim.dragHover, 0)
    end
    
    if isActiveSlot then
        anim.glow = (math.sin(CurTime() * 3) + 1) * 0.5
    else
        anim.glow = Lerp(FrameTime() * 3, anim.glow, 0)
    end
    
    if anim.swapAnim and anim.swapAnim.active then
        anim.swapAnim.progress = math.min(anim.swapAnim.progress + FrameTime() * 3, 1)
        local ease = math.ease.OutQuad(anim.swapAnim.progress)
        self.x = Lerp(ease, self.originalX, anim.swapAnim.targetX)
        self.y = Lerp(ease, self.originalY, anim.swapAnim.targetY)
        
        if anim.swapAnim.progress >= 1 then
            self.originalX = anim.swapAnim.targetX
            self.originalY = anim.swapAnim.targetY
            anim.swapAnim.active = false
        end
    else
        self.x = self.originalX
        self.y = self.originalY
    end
        
        if anim.swapAnim and anim.swapAnim.active then
            self:SetPos(self.x, self.y)
        end
        
        anim.scale = 1 - 0.1 * anim.hover - 0.15 * anim.press - 0.1 * anim.dragHover
        
        if dragData.mousePressed and not dragData.isDragging and dragData.startIndex == k then
            local mx, my = gui.MousePos()
            local distance = math.sqrt((mx - dragData.startMouseX)^2 + (my - dragData.startMouseY)^2)
            dragData.dragDistance = distance
            
            if distance > 15 then
                if dragData.dragTimer and timer.Exists("InventoryDrag_" .. self.id) then
                    timer.Remove("InventoryDrag_" .. self.id)
                    dragData.dragTimer = nil
                    StartDrag(self, k, v)
                end
            end
        end
    end
    
    button.OnMousePressed = function(self, mouseCode)
        if mouseCode == MOUSE_LEFT and not table.IsEmpty(v) then
            dragData.mousePressed = true
            dragData.startMouseX, dragData.startMouseY = gui.MousePos()
            dragData.dragDistance = 0
            
            buttonAnimations[k].pressTarget = 1
            
            dragData.dragTimer = timer.Create("InventoryDrag_" .. self.id, 0.1, 1, function()
                if IsValid(self) and not dragData.isDragging and dragData.mousePressed then
                    StartDrag(self, k, v)
                end
            end)
        end
    end
    
    button.OnMouseReleased = function(self, mouseCode)
        if mouseCode == MOUSE_LEFT then
            dragData.mousePressed = false
            dragData.handledByButton = true
            --print(")")
            if dragData.dragTimer and timer.Exists("InventoryDrag_" .. self.id) then
                timer.Remove("InventoryDrag_" .. self.id)
                dragData.dragTimer = nil
            end
            
            if dragData.isDragging then
                if dragData.startIndex ~= k then
                    --print("ч")
                    FinishDrag(k)
                else
                    ---print("ч2")
                    dragData.isDragging = false
                    dragData.startIndex = nil
                    dragData.itemData = nil
                    dragData.dragIcon = nil
                    dragPanel:SetVisible(false)
                    
                    buttonAnimations[k].pressTarget = 0
                end
                --print("фу")
            else
                if not dragData.isDragging and dragData.dragDistance < 10 then
                    TakeItem(k)
                end
                buttonAnimations[k].pressTarget = 0
            end
            --dragData.isDragging = false
            --dragData.startIndex = nil
            --dragData.itemData = nil
            --dragData.dragIcon = nil
            --dragPanel:SetVisible(false)
            --buttonAnimations[k].pressTarget = 0
            --ReadInventoryData(LocalPlayer())
            --NewLegacyInventoryFrame(LocalPlayer().operdatainv)
        elseif mouseCode == MOUSE_RIGHT then
            --print(data["Items"][k].class:find("battery"))
            if data["Items"][k] and data["Items"][k].class and data["Items"][k].class:find("battery") and client:IIHasWeapon("item_tazer") then
				local menu = DermaMenu() 
				menu:AddOption( L"l:load_tazer", function() 
					net.Start("tazer_load") 
					net.WriteInt(k,8) 
					net.SendToServer() 
                    timer.Simple(0.1, function()
                        if IsValid(Breach.InventoryMainFrame) then
                            ReadInventoryData()
                        end
                    end)
					--EQHUD.weps.Equipable[id] = nil 
				end ):SetIcon( "icon16/lightning_add.png" )
				menu:AddOption( L"l:inv_throw_away", function() DropItem(k) end )
				menu:Open()
				menu.Paint = function( self, w, h )
				   draw.RoundedBox( 0, 0, 0, w, h, ColorAlpha( color_black, 225 ) )
				end
			else
				--drop()
                DropItem(k)
			end
            --DropItem(k)
        end
    end
    
    button.OnCursorExited = function(self)
        if dragData.dragTimer and timer.Exists("InventoryDrag_" .. self.id) and not dragData.isDragging then
            timer.Remove("InventoryDrag_" .. self.id)
            dragData.dragTimer = nil
            
            buttonAnimations[k].pressTarget = 0
        end
        
        if IsValid(Breach.InventoryMainFrame.InspectWindow) then
            Breach.InventoryMainFrame.InspectWindow:Remove()
        end
    end
    
    button.OnCursorEntered = function(self)
        if !table.IsEmpty(v) and not dragData.isDragging then
            DrawInspectWindow(v.class, nil, k)
        end
    end

    button.Paint = function(self, w, h)
        local anim = buttonAnimations[k]
        
        local scale = anim.scale
        local alpha = anim.alpha
        local offsetX = (w - w * scale) / 2
        local offsetY = (h - h * scale) / 2
        
        if !table.IsEmpty(v) then
            if v.icon != nil then
                surface.SetDrawColor(Color(255,255,255,alpha))
                surface.SetMaterial(v.icon)
                surface.DrawTexturedRect(offsetX, offsetY, w * scale, h * scale)
            elseif weapons.GetStored(v.class) and weapons.GetStored(v.class).InvIcon != nil then
                surface.SetDrawColor(Color(255,255,255,alpha))
                surface.SetMaterial(weapons.GetStored(v.class).InvIcon)
                surface.DrawTexturedRect(offsetX, offsetY, w * scale, h * scale)
            else
                surface.SetDrawColor(Color(255,255,255,alpha))
                surface.SetMaterial(Material("nextoren/gui/new_icons/missing.png"))
                surface.DrawTexturedRect(offsetX, offsetY, w * scale, h * scale)
            end
            
            if weapons.GetStored(v.class) and (weapons.GetStored(v.class).droppable == false or (v.class == "item_scp_1499" and LocalPlayer():GetPos().y < -13000) ) then
                surface.SetDrawColor(Color(206,99,99,255 * anim.alpha/255))
                surface.SetMaterial(Material("nextoren/mog/abb/locked.png"))
                surface.DrawTexturedRect(offsetX + w/12, offsetY + h/16, w * scale / 4, h * scale / 4)
            end
            
            if anim.glow > 0 then
                surface.SetDrawColor(255, 215, 0, 50 * anim.glow)
                surface.DrawRect(offsetX, offsetY, w * scale, h * scale)
                
                local pulse = (math.sin(CurTime() * 5) + 1) * 0.5
                surface.SetDrawColor(255, 215, 0, 200 * anim.glow * pulse)
                surface.DrawOutlinedRect(offsetX, offsetY, w * scale, h * scale, 2)
            end
            
            if anim.dragHover > 0 then
                surface.SetDrawColor(100, 150, 255, 30 * anim.dragHover)
                surface.DrawRect(offsetX, offsetY, w * scale, h * scale)
                
                surface.SetDrawColor(100, 150, 255, 150 * anim.dragHover)
                surface.DrawOutlinedRect(offsetX, offsetY, w * scale, h * scale, 1)
            end
            
            if anim.hover > 0 and not dragData.isDragging then
                surface.SetDrawColor(255, 255, 255, 20 * anim.hover)
                surface.DrawRect(offsetX, offsetY, w * scale, h * scale)
            end
        end

        surface.SetDrawColor(0, 0, 0, 255)
        surface.DrawOutlinedRect(offsetX, offsetY, w * scale, h * scale, 1)
        local ygli_color = Color(255,255,255)
        local ygli_size = 64
        if weapons.GetStored(v.class) then
            if weapons.GetStored(v.class).red == "OMG" then
                ygli_color = Color(247,243,45)
                ygli_size = 32
            end
            if weapons.GetStored(v.class).red == "SCP" then
                ygli_color = Color(255,108,108)
                ygli_size = 32
            end
        end
        
        SigmaYgliDraw(offsetX, offsetY, w * scale, h * scale, ygli_color, ScrH() / ygli_size)
        if k > tonumber(LocalPlayer():GetNWInt("InventoryMaxSlots")) then
           draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,100) )
           draw.DrawText("Нет Места", "MM_Exp", w/2, h/2.5, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) 
        end
        draw.DrawText(k, "MM_Exp", w/1.05, h/1.3, Color(255,255,255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end

Breach.InventoryMainFrame.OnRemove = function(self)
    hook.Remove("VGUIMouseReleased", "InventoryDragRelease")
    hook.Remove("PlayerButtonUp", "InventoryDragReleaseGlobal")
    
    if IsValid(dragPanel) then
        dragPanel:Remove()
    end
    if IsValid(Breach.InventoryMainFrame.Effects) then
        Breach.InventoryMainFrame.Effects:Remove()
    end
end

Breach.InventoryMainFrame.armortable = vgui.Create("DScrollPanel", Breach.InventoryMainFrame)
local sbar = Breach.InventoryMainFrame.armortable:GetVBar()
function sbar:Paint(w, h)
end
function sbar.btnUp:Paint(w, h)
end
function sbar.btnDown:Paint(w, h)
end
function sbar.btnGrip:Paint(w, h)
    surface.SetDrawColor(0, 0, 0, 255)
    surface.DrawOutlinedRect(0, 0, w, h, 1)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrW() / 64)
end

Breach.InventoryMainFrame.armortable:SetPos(ScrW() / 5,ScrH() / 32)
Breach.InventoryMainFrame.armortable:SetSize(ScrW() / 8,ScrH() / 4)

Breach.InventoryMainFrame.armortable.Paint = function(self, w, h)
    draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
end

Breach.InventoryMainFrame.armortable.PaintOver = function(self, w, h)
    SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
end

if (client:GetUsingHelmet() != "") then
    Breach.InventoryMainFrame.Head = vgui.Create("DButton", Breach.InventoryMainFrame.armortable)
    Breach.InventoryMainFrame.Head:SetText(" ")
    Breach.InventoryMainFrame.Head:Dock(TOP)
    Breach.InventoryMainFrame.Head:SetSize(0,50)
    Breach.InventoryMainFrame.Head:DockMargin(10, 10, 10, 1)
    Breach.InventoryMainFrame.Head.DoClick = function()
        net.Start("DropAdditionalArmor", true)
        net.WriteString(client:GetUsingHelmet())
        net.SendToServer()
        Breach.InventoryMainFrame.Head:Remove()
        for i, v in pairs(surv.Entity.BoneMergedEnts) do
            if v:GetModel() == scripted_ents.GetStored(client:GetUsingHelmet()).t.ArmorModel or scripted_ents.GetStored(client:GetUsingHelmet()).t.Bonemerge == v:GetModel() then
                v:Remove()
            end
        end
    end
    Breach.InventoryMainFrame.Head.DoRightClick = function()
        Breach.InventoryMainFrame.Head.DoClick()
    end
    Breach.InventoryMainFrame.Head.Paint = function(self,w,h)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
        surface.SetDrawColor(Color(255,255,255))
        surface.SetMaterial(scripted_ents.GetStored(client:GetUsingHelmet()).t.InvIcon)
        surface.DrawTexturedRect(0, 0, h, h)
        SigmaYgliDraw(0, 0, h, h, Color(255,255,255), ScrH() / 64)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.DrawText(scripted_ents.GetStored(client:GetUsingHelmet()).t.PrintName, "MM_Level", w/4, h/4, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

if (client:GetUsingArmor() != "") then
    Breach.InventoryMainFrame.Body = vgui.Create("DButton", Breach.InventoryMainFrame.armortable)
    Breach.InventoryMainFrame.Body:SetText(" ")
    Breach.InventoryMainFrame.Body:Dock(TOP)
    Breach.InventoryMainFrame.Body:SetSize(0,50)
    Breach.InventoryMainFrame.Body:DockMargin(10, 10, 10, 1)
    Breach.InventoryMainFrame.Body.DoClick = function()
        net.Start("DropAdditionalArmor", true)
        net.WriteString(client:GetUsingArmor())
        net.SendToServer()
        Breach.InventoryMainFrame.Body:Remove()
        for i, v in pairs(surv.Entity.BoneMergedEnts) do
            if v:GetModel() == scripted_ents.GetStored(client:GetUsingArmor()).t.ArmorModel or scripted_ents.GetStored(client:GetUsingArmor()).t.Bonemerge == v:GetModel() then
                v:Remove()
            end
        end
    end
    Breach.InventoryMainFrame.Body.DoRightClick = function()
        Breach.InventoryMainFrame.Body.DoClick()
    end
    Breach.InventoryMainFrame.Body.Paint = function(self,w,h)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
        surface.SetDrawColor(Color(255,255,255))
        surface.SetMaterial(scripted_ents.GetStored(client:GetUsingArmor()).t.InvIcon)
        surface.DrawTexturedRect(0, 0, h, h)
        SigmaYgliDraw(0, 0, h, h, Color(255,255,255), ScrH() / 64)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.DrawText(L(scripted_ents.GetStored(client:GetUsingArmor()).t.PrintName), "MM_Level", w/4, h/4, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

if (client:GetUsingBag() != "") then
    Breach.InventoryMainFrame.Bag = vgui.Create("DButton", Breach.InventoryMainFrame.armortable)
    Breach.InventoryMainFrame.Bag:SetText(" ")
    Breach.InventoryMainFrame.Bag:Dock(TOP)
    Breach.InventoryMainFrame.Bag:SetSize(0,50)
    Breach.InventoryMainFrame.Bag:DockMargin(10, 10, 10, 1)
    Breach.InventoryMainFrame.Bag.DoClick = function()
        net.Start("DropAdditionalArmor", true)
        net.WriteString(client:GetUsingBag())
        net.SendToServer()
        Breach.InventoryMainFrame.Bag:Remove()
        for i, v in pairs(surv.Entity.BoneMergedEnts) do
            if v:GetModel() == scripted_ents.GetStored(client:GetUsingBag()).t.ArmorModel or scripted_ents.GetStored(client:GetUsingBag()).t.Bonemerge == v:GetModel() then
                v:Remove()
            end
        end
    end
    Breach.InventoryMainFrame.Bag.DoRightClick = function()
        Breach.InventoryMainFrame.Bag.DoClick()
    end
    Breach.InventoryMainFrame.Bag.Paint = function(self,w,h)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
        surface.SetDrawColor(Color(255,255,255))
        surface.SetMaterial(scripted_ents.GetStored(client:GetUsingBag()).t.InvIcon)
        surface.DrawTexturedRect(0, 0, h, h)
        SigmaYgliDraw(0, 0, h, h, Color(255,255,255), ScrH() / 64)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.DrawText(L(scripted_ents.GetStored(client:GetUsingBag()).t.PrintName), "MM_Level", w/4, h/4, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

if (client:GetUsingCloth() != "") then
    Breach.InventoryMainFrame.Form = vgui.Create("DButton", Breach.InventoryMainFrame.armortable)
    Breach.InventoryMainFrame.Form:SetText(" ")
    Breach.InventoryMainFrame.Form:Dock(TOP)
    Breach.InventoryMainFrame.Form:SetSize(0,50)
    Breach.InventoryMainFrame.Form:DockMargin(10, 10, 10, 1)
    Breach.InventoryMainFrame.Form.DoClick = function()
        DropCurrentVest()
        Breach.InventoryMainFrame.Form:Remove()
        timer.Simple(0.1, function()
            ReadInventoryData()
        end)
    end
    Breach.InventoryMainFrame.Form.DoRightClick = function()
        Breach.InventoryMainFrame.Form.DoClick()
    end
    Breach.InventoryMainFrame.Form.Paint = function(self,w,h)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
        surface.SetDrawColor(Color(255,255,255))
        surface.SetMaterial(scripted_ents.GetStored(client:GetUsingCloth()).t.InvIcon or Material("chemer.png"))
        surface.DrawTexturedRect(0, 0, h, h)
        SigmaYgliDraw(0, 0, h, h, Color(255,255,255), ScrH() / 64)
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.DrawText(L(scripted_ents.GetStored(client:GetUsingCloth()).t.PrintName), "MM_Form", w/4, h/4, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

for ammotype, amount in pairs(LocalPlayer():GetAmmo()) do
    if ammotype == 101 then continue end
    local button = vgui.Create("DButton", Breach.InventoryMainFrame.armortable)
    local w, h = button:GetSize()
    button:SetText(" ")
    button:Dock(TOP)
    button:SetSize(0,50)
    button:DockMargin(10, 10, 10, 1)
    button.AmmoType = ammotype
    button.Amount = amount
    button.Paint = function(self, w, h)
        local translation = BREACH.AmmoTranslation[game.GetAmmoName(ammotype)] or game.GetAmmoName(ammotype)
        local str = BREACH.TranslateString(translation)
        draw.RoundedBox(0,0,0,w,h,Color(0,0,0,100))
        SigmaYgliDraw(0, 0, w, h, Color(255,255,255), ScrH() / 64)
        draw.DrawText(str..L" l:looted_ammo_pt2", "MM_Exp", w/2, h/8, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.DrawText(amount, "MM_Level", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

Breach.InventoryMainFrame:MoveToFront()
end


--[[
	if ( client:GetUsingHelmet() != "" ) then
		EQHUD.weps.Equipable[ #EQHUD.weps.Equipable + 1 ] = scripted_ents.GetStored( client:GetUsingHelmet() ).t
	end
	if ( client:GetUsingArmor() != "" ) then
		EQHUD.weps.Equipable[ #EQHUD.weps.Equipable + 1 ] = scripted_ents.GetStored( client:GetUsingArmor() ).t
	end
	if ( client:GetUsingBag() != "" ) then
		EQHUD.weps.Equipable[ #EQHUD.weps.Equipable + 1 ] = scripted_ents.GetStored( client:GetUsingBag() ).t
	end
]]--
net.Receive("SendInventoryData", function(len, ply)
    --print("приход")
    local data = net.ReadTable()
    --local loot_data = net.ReadTable()
    inv_oper_data = data
    LocalPlayer().operdatainv = data
    if IsValid(Breach.InventoryMainFrame) then
        --print("приход2")
        --UpdateInventoryFrame(data, loot_data)
        Breach.InventoryMainFrame:Remove()
        NewLegacyInventoryFrame(data)
    else
        NewLegacyInventoryFrame(data)
        gui.EnableScreenClicker( true )
    end
end)

net.Receive("SendInventoryDataTryp", function(len, ply)
    --print("приход")
    local data = net.ReadTable()
    local loot_data = net.ReadTable()
    inv_oper_data = data
    LocalPlayer().operdatainv = data
    if IsValid(Breach.InventoryMainFrame) then
        --print("приход2")
        --UpdateInventoryFrame(data, loot_data)
        Breach.InventoryMainFrame:Remove()
        NewLegacyInventoryFrame(data,loot_data)
    else
        NewLegacyInventoryFrame(data,loot_data)
        gui.EnableScreenClicker( true )
    end
end)

function NewLegacyInventoryClose()
	if IsValid(Breach.InventoryMainFrame) then
        Breach.InventoryMainFrame:Remove()
		gui.EnableScreenClicker( false )
    end
end

hook.Add( "PlayerButtonDown", "HotBar_Button", function( ply, button )
    --print(BREACH.EMOTECOOLMENU)
    if IsValid(Breach.InventoryMainFrame) then return end
    if IsValid(BREACH.QuickChatPanel) then return end
    if IsValid(BREACH.EMOTECOOLMENU) then return end
    if IsValid(MainMogFrame) then return end
    if LocalPlayer():GetActiveWeapon().dt and LocalPlayer():GetActiveWeapon().dt.State == 4 then return end
    if LocalPlayer():GTeam() == TEAM_SPEC or LocalPlayer():GTeam() == TEAM_SCP then return end
    if LocalPlayer().cantopeninventory then return end
    
    if button == KEY_1 and IsFirstTimePredicted() then 
        hudButtonAnimations[1] = {press = 1, pressTime = CurTime()}
        TakeItem(1)
    end
    if button == KEY_2 and IsFirstTimePredicted() then 
        hudButtonAnimations[2] = {press = 1, pressTime = CurTime()}
        TakeItem(2)
    end
    if button == KEY_3 and IsFirstTimePredicted() then 
        hudButtonAnimations[3] = {press = 1, pressTime = CurTime()}
        TakeItem(3)
    end
end)

hook.Add("HUDPaint", "HotBar_HUD", function()
    if !IsValid(ply) then ply = LocalPlayer() end
    local client = ply
    local myteam = LocalPlayer():GTeam()
    local myrole = LocalPlayer():GetRoleName()
    if table.IsEmpty(inv_oper_data) then return end
    if disablehud then return end
    if playing then return end
    local my_par = client:GetParent()
    if IsValid(client) and IsValid(my_par) and my_par:GetClass() == "prop_ragdoll" then return end
    if client:Health() <= 0 then return end
    local clienttable = client:GetTable()
    if clienttable.CameraEnabled == true then return end
    if myteam == TEAM_AR then return end
    if myteam == TEAM_SCP or myteam == TEAM_SPEC then return end
    if LocalPlayer().br_scp079_mode then return end
    if IsValid(MainMogFrame) then return end

    local hudButtonAnimations = hudButtonAnimations or {}
    local activeSlot = client:GetNWInt("ActiveSlot") or 0
    
    local w = ScrW()
    local h = ScrH()

    local have_radio = false 
    for k,v in pairs(inv_oper_data["Items"]) do
        ---print(v)
        if v.class == "item_radio" then
            have_radio = true
        end
    end
    if have_radio then
        if LocalPlayer():GetNWBool("radio_enbl") then
            draw.DrawText("Режим рации : ", "MM_Exp", ScrW() / 128, ScrH() / 1.15, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.DrawText("Включена", "MM_Exp", ScrW() / 9, ScrH() / 1.15, Color(123, 226, 92), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            draw.DrawText("Канал рации : ", "MM_Exp", ScrW() / 128, ScrH() / 1.18, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            draw.DrawText(math.Round(LocalPlayer():GetNWFloat("radio_chanel"),1), "MM_Exp", ScrW() / 9, ScrH() / 1.18, Color(92, 195, 226), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
        else
            draw.DrawText("Выключена", "MM_Exp", ScrW() / 9, ScrH() / 1.15, Color(226, 92, 92), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
            draw.DrawText("Режим рации : ", "MM_Exp", ScrW() / 128, ScrH() / 1.15, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        end
    end
    for i = 1, 3 do
        local anim = hudButtonAnimations[i] or {}
        local press = 0
        local glow = (activeSlot == i) and ((math.sin(CurTime() * 3) + 1) * 0.5) or 0
        
        if anim.pressTime then
            local timeSincePress = CurTime() - anim.pressTime
            if timeSincePress <= 0.2 then
                press = 1 - math.ease.OutElastic(timeSincePress / 1.2)
            else
                hudButtonAnimations[i] = nil
            end
        end
        
        local scale = 1 - 0.15 * press
        local iconSize = h / 16
        local x = w / 128 + ((i - 1) * (w / 28))
        local y = h / 1.12
        local offsetX = (iconSize - iconSize * scale) / 2
        local offsetY = (iconSize - iconSize * scale) / 2
        local ygli_color = Color(255, 255, 255)
        local ygli_size = 64
        if weapons.GetStored(inv_oper_data["Items"][i].class) then
            if weapons.GetStored(inv_oper_data["Items"][i].class).red == "OMG" then
                ygli_color = Color(247,243,45)
                ygli_size = 32
            end
            if weapons.GetStored(inv_oper_data["Items"][i].class).red == "SCP" then
                ygli_color = Color(255,108,108)
                ygli_size = 32
            end
        end
        surface.SetDrawColor(255, 255, 255, 4)
        surface.DrawOutlinedRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale, 1)
        SigmaYgliDraw(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale, ygli_color, ScrH() / ygli_size)
        
        if glow > 0 then
            surface.SetDrawColor(255, 215, 0, 50 * glow)
            surface.DrawRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale)
            
            local pulse = (math.sin(CurTime() * 5) + 1) * 0.5
            surface.SetDrawColor(255, 215, 0, 200 * glow * pulse)
            surface.DrawOutlinedRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale, 2)
        end
        
        if press > 0 then
            surface.SetDrawColor(255, 255, 255, 20 * press)
            surface.DrawRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale)
        end
        
        if weapons.GetStored(inv_oper_data["Items"][i].class) and weapons.GetStored(inv_oper_data["Items"][i].class).InvIcon != nil then
            surface.SetDrawColor(Color(255, 255, 255, 255))
            surface.SetMaterial(weapons.GetStored(inv_oper_data["Items"][i].class).InvIcon)
            surface.DrawTexturedRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale)
        elseif !table.IsEmpty(inv_oper_data["Items"][i]) then
            surface.SetDrawColor(Color(255,255,255,alpha))
            surface.SetMaterial(Material("nextoren/gui/new_icons/missing.png"))
            surface.DrawTexturedRect(x + offsetX, y + offsetY, iconSize * scale, iconSize * scale)
        end

        draw.DrawText(i, "MM_Exp", x + iconSize - ScrW() * 5 / 1920, y + iconSize - ScrH() * 20 / 1080, Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM)
    end
end)

net.Receive( "SetFrequency", function( len )
	local wep = net.ReadEntity()
	local freq = net.ReadFloat()
	wep.Channel = math.Round(freq, 1)
	if ( wep.SetKeyRedact ) then
		wep:SetKeyRedact( false )
	end
end )

--function UpdateInventoryFrame(data, loot_data)
--    if not IsValid(Breach.InventoryMainFrame) then return end
--
--    -- Обновляем данные в кнопках слотов
--    for i = 1, 12 do
--        local btn = Breach.InventoryMainFrame["InventoryButton_" .. i]
--        if btn then
--            btn.itemData = data["Items"][i] or {}
--        end
--    end
--
--    -- Пересоздаём панель лутания (если есть)
--    if IsValid(Breach.InventoryMainFrame.loot) then
--        Breach.InventoryMainFrame.loot:Remove()
--    end
--    if loot_data and not table.IsEmpty(loot_data) then
--        CreateLootPanel(Breach.InventoryMainFrame, loot_data) -- вынести код создания
--    end
--
--    -- Пересоздаём панели брони и эффектов
--    -- (аналогично для armortable, Effects, RadioPanel)
--end

--[[
local radioicon = Material( "nextoren/gui/new_icons/radio.png" )
local boxclr11 = ColorAlpha( color_black, 155 )
local boxclr22 = Color( 255, 255, 255, 155 )
local onclr = Color( 0, 255, 0 )
local offclr = Color( 255, 0, 0 )
local redact_clr = Color( 90, 90, 255 )
local NextWave = 0
net.Receive( "RadioHooks", function()
	hook.Add( "HUDPaintBackground", "Radio_HUD", function()
		local client = LocalPlayer()
		if ( !client:HasWeapon( "item_radio" ) ) then
			hook.Remove( "HUDPaintBackground", "Radio_HUD" )
			return
		end
		local wep = client:GetWeapon( "item_radio" )
		local screenwidth = ScrW()
		local screenheight = ScrH()
		local line_pos = screenheight / 1.4 + 30
		draw.RoundedBox( 0, screenwidth - 100, screenheight / 1.4, 100, 60, boxclr11 )
		draw.RoundedBox( 0, screenwidth - 100, line_pos, 100, 2, boxclr22 )
		surface.SetDrawColor( color_white )
		surface.SetMaterial( radioicon )
		surface.DrawTexturedRect( screenwidth - 100 - 34,	screenheight / 1.4, 32, 35)
		surface.SetDrawColor( color_black )
		surface.DrawOutlinedRect( screenwidth - 100 - 34, screenheight / 1.4, 32, 35 )
		surface.DrawOutlinedRect( screenwidth - 100, screenheight / 1.4, 100, 60 )
		if ( wep:GetEnabled() ) then
			draw.SimpleText( "ON", "char_title24", screenwidth - 50, line_pos - 12, onclr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( "ON", "char_title24", screenwidth - 52, line_pos - 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		else
			draw.SimpleText( "OFF", "char_title24", screenwidth - 50, line_pos - 12, offclr, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
			draw.SimpleText( "OFF", "char_title24", screenwidth - 52, line_pos - 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
		end
		draw.SimpleText( wep.Channel, "char_title24", screenwidth - 50, line_pos + 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	end )
	net.Receive( "GetRadioChannel", function()
		local channel = net.ReadFloat()
		local radio = LocalPlayer():GetWeapon( "item_radio" )
		if ( radio && radio:IsValid() ) then
			radio.Channel = math.Round( channel, 1 )
		end
	end )
	timer.Simple( 1, function()
		hook.Add( "CreateMove", "RadioFrequencyChanger", function( cmd )
			local client = LocalPlayer()
			if ( !client:HasWeapon( "item_radio" ) ) then
				hook.Remove( "CreateMove", "RadioFrequencyChanger" )
				return
			end
			if ( client:GetWeapon( "item_radio" ).GetEnabled && client:GetWeapon( "item_radio" ):GetEnabled() && cmd:GetMouseWheel() != 0 && client:GetWeapon( "item_radio" ).OnRedacted ) then
				local radio = client:GetWeapon( "item_radio" )
				if ( cmd:GetMouseWheel() > 0 && ( NextWave || 0 ) <= CurTime() ) then
					NextWave = CurTime() + .2
					radio:PlaySequence( "use_idle" )
					radio.Channel = radio.Channel + .1
					if ( !string.match( tostring( radio.Channel ), "%d%d%d%.%d" ) ) then
						radio.Channel = radio.Channel + .1
					end
					net.Start( "SetFrequency" )
						net.WriteEntity( radio )
						net.WriteFloat( radio.Channel )
					net.SendToServer()
					if ( radio.Channel == 1000 ) then
						radio.Channel = 100.1
						return
					end
				elseif ( cmd:GetMouseWheel() < 0 && radio.Channel > 1 && radio.OnRedacted && ( NextWave || 0 ) <= CurTime() ) then
					NextWave = CurTime() + .2
					radio:PlaySequence( "use_idle" )
					radio.Channel = radio.Channel - .1
					if ( !string.match( tostring( radio.Channel ), "%d%d%d%.%d" ) ) then
						radio.Channel = radio.Channel - .1
					end
					net.Start( "SetFrequency" )
						net.WriteEntity( radio )
						net.WriteFloat( radio.Channel )
					net.SendToServer()
				end
			end
		end )
	end )
end )
]]--