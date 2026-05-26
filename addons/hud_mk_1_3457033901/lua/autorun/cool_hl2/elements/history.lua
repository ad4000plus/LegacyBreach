local pickupHistory = {}
local items = {}
local duration = 2
local randomChars = "!@#$%^&*()_+{}:<>?~/|`"
local crate_mat = Material('hl2_vgui/weapon')
local mat = {
    AR2 = Material('hl2_vgui/ammoType/1'),
    AR2AltFire = Material('hl2_vgui/ammoType/2'),
    Pistol = Material('hl2_vgui/ammoType/3'),
    SMG1 = Material('hl2_vgui/ammoType/4'),
    ['357'] = Material('hl2_vgui/ammoType/5'),
    XBowBolt = Material('hl2_vgui/ammoType/6'),
    Buckshot = Material('hl2_vgui/ammoType/7'),
    RPG_Round = Material('hl2_vgui/ammoType/8'),
    SMG1_Grenade = Material('hl2_vgui/ammoType/9'),
    Grenade = Material('hl2_vgui/ammoType/10')
}

local function AddPickupRecord(itemName,matName,amount)

    if !table.HasValue(items,itemName) then
        local record = {
            life = 3,
            mat = matName || crate_mat,
            targetString = itemName,
            currentString = "",
            startTime = CurTime(),
            alpha = 1,
            yOffset = 0,
            box = {
                width = 0,
                alpha = 1,
            },
            amount = 1,
        }
    
        for i = 1, #itemName do
            record.currentString = record.currentString .. string.char(math.random(33, 126))
        end
    
        table.insert(pickupHistory, record)
        table.insert(items, itemName)
    else
        local key = table.KeyFromValue(items, itemName)
        pickupHistory[key].amount = pickupHistory[key].amount + 1
        pickupHistory[key].life = 3
    end
end

local function updatePickupRecords()
    for _, record in ipairs(pickupHistory) do
        local elapsedTime = CurTime() - record.startTime
        local progress = math.Clamp(elapsedTime / duration, 0, 1)

        local newString = ""
        for i = 1, #record.targetString do
            if progress >= i / #record.targetString then
                newString = newString .. record.targetString:sub(i, i)
            else
                newString = newString .. randomChars[math.random(1, #randomChars)]
            end
        end
        record.currentString = newString
    end
end

local function DrawHistory(AddX,AddY)
    local fraction = FrameTime()*10

    updatePickupRecords()
    for k, record in ipairs(pickupHistory) do
        surface.SetFont("Cool_HL2.History")
        local w, h = surface.GetTextSize(record.currentString..'*'..record.amount)
        local x =  ScrW()*.85 + AddX
        local y = record.yOffset + ScrH()*.65 + AddY
        --local speed = 5
        --local flick = math.sin(CurTime()*speed) + 1

        record.yOffset = Lerp(fraction,record.yOffset,k*(h + 5))

        surface.SetDrawColor(ColorAlpha(Cool_HL2.color,255*record['box'].alpha - math.max((k-3)*100,0)))
        surface.SetMaterial(record.mat)
        surface.DrawTexturedRectRotated(x - h*.5,y - h*.5,h,h,0)

        draw.SimpleTextOutlined( record.currentString..'*'..record.amount ,"Cool_HL2.History",x,y,ColorAlpha(Cool_HL2.color,255*record.alpha - math.max((k-3)*100,0)),TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER,2, Color(0, 0, 0, 20*record.alpha - math.max((k-3)*100,0)))
        --draw.RoundedBox(0,x + w + 5,y + 5,10,5,Color(255,255,255,255*record['box'].alpha * flick))

        draw.RoundedBox(0,x - 5,y - h*.5,record['box'].width*(w + 10),h,ColorAlpha(Cool_HL2.color,255*record['box'].alpha))

        if CurTime() - record.startTime > duration + record.life*k then
            record['box'].width = Lerp(fraction,record['box'].width,1)

            if record['box'].width > 0.99 then
                record.alpha = 0
                record['box'].alpha = Lerp(fraction,record['box'].alpha,0)
            end

            if record['box'].alpha <= 0.01 then
                table.remove(pickupHistory, k)
                table.remove(items, k)
            end
        end
    end

end

function Cool_HL2.History(swayX,swayY)
    local fraction = FrameTime()*10
    local AddX,AddY = swayX*2 + Cool_HL2.history_x:GetFloat(),-swayY*2 + Cool_HL2.history_y:GetFloat()
    DrawHistory(AddX,AddY)  
end

hook.Add("HUDDrawPickupHistory", "Cool_HL2HidePickHistory", function()
    return false
end)

hook.Add( "HUDAmmoPickedUp", "Cool_HL2AmmoPickedUp", function(itemName, amount)
    local item = string.upper(language.GetPhrase("#" .. itemName .. "_ammo"))..'  '..amount
    AddPickupRecord(item,mat[itemName])
end)

hook.Add( "HUDItemPickedUp", "Cool_HL2ItemPickedUp", function(itemName)
    local item = string.upper(language.GetPhrase("#" .. itemName))

    if itemName == 'item_battery' then
        item = 'ARMOR PLATE'
    end

    AddPickupRecord(item)
end)

hook.Add( "HUDWeaponPickedUp", "Cool_HL2WeaponPickedUp", function(weapon)
    if LocalPlayer():GTeam() != TEAM_AR then return end
    local item = string.upper(language.GetPhrase(weapon:GetPrintName()))
    if weapon:GetClass() == "weapon_frag" then return end
    AddPickupRecord(item)
end)