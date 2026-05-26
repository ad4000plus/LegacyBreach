local RunConsoleCommand = RunConsoleCommand;
local tonumber = tonumber;
local tostring = tostring;
local CurTime = CurTime;
local Entity = Entity;
local unpack = unpack;
local table = table;
local pairs = pairs;
local concommand = concommand;
local timer = timer;
local ents = ents;
local hook = hook;
local math = math;
local pcall = pcall;
local ErrorNoHalt = ErrorNoHalt;
local DeriveGamemode = DeriveGamemode;
local util = util
local net = net
local player = player

--[[
	self.Inventory = {}

	self.Inventory = {
		["Helmets"] = {},
		["Armors"] = {},
		["Cloth"] = {},
		["Items"] = {
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
			{},
		},
	}
	self:SetNWInt("InventoryMaxSlots",8)
]]--

local mply = FindMetaTable( "Player" )
local ment = FindMetaTable( "Entity" )

--local oldGive = mply.Give
--
--function mply:Give(weapon_class, bNoAmmo, old)
--    if old then
--        return oldGive(self, weapon_class, bNoAmmo)
--    else
--        return nil
--    end
--end

function InventoryGetFreeSlots(ply)
    local count = 12
    for k,v in pairs(ply.Inventory["Items"]) do
        if !table.IsEmpty(v) then
            count = count - 1
        end
    end
    return count
end

function InventoryGetFreeSlot(ply)
    local count = 0
    for k,v in pairs(ply.Inventory["Items"]) do
        count = count + 1
        if table.IsEmpty(v) then
            return count
        end
    end
end

util.AddNetworkString("AskInventoryData")
util.AddNetworkString("SendInventoryData")
util.AddNetworkString("InventoryTakeItem")
util.AddNetworkString("InventoryTakeHands")
util.AddNetworkString("InventoryDropItem")
util.AddNetworkString("InventoryDragAnDrop")
util.AddNetworkString("SendInventoryDataOper")

util.AddNetworkString("InventoryTakeVictimItem")
util.AddNetworkString("InventoryDropVictimItem")

util.AddNetworkString("InventoryEffect_CQC")
util.AddNetworkString("InventoryEffect_checker")
util.AddNetworkString("InventoryEffect_cannibal")
util.AddNetworkString("SendInventoryDataTryp")
--SendInventoryDataTryp

net.Receive("InventoryEffect_cannibal", function(len, ply)
	local SoundList = {
	  "nextoren/others/cannibal/gibbing1.wav",
	  "nextoren/others/cannibal/gibbing2.wav",
	  "nextoren/others/cannibal/gibbing3.wav"
	}
	if (table.HasValue(GetRoleTableSH(ply:GetRoleName()).weapons,"weapon_cannibal")) then
		local tr = ply:GetEyeTraceNoCursor()

		local ent = tr.Entity

		if !ent then return end
		if ent:GetClass() != "prop_ragdoll" then return end
		if ent:GetModel():find("corpse.mdl") then return end

		local uniqid = "GibSound"..ply:SteamID64()

		local function start()
			ply:EmitSound( "nextoren/others/cannibal/gibbing"..math.random(1,3)..".wav", 90, 100, 1, CHAN_AUTO )  
			timer.Create(uniqid, 1, 8, function()
				ply:EmitSound( "nextoren/others/cannibal/gibbing"..math.random(1,3)..".wav", 90, 100, 1, CHAN_AUTO )  
			end)
		end

		local function stop()
			timer.Remove(uniqid)
		end

		local function finish()
			if IsValid(ent) then

				ent:SetModel( "models/cultist/humans/corpse.mdl" )
				ent:SetSkin( 2 )

				if ent.IsFemale then
					ent:SetBodygroup(0, 1)
				else
					ent:SetBodygroup(0, 0)
				end

				ent.AlreadyEaten = true
				ent.breachsearchable = false

				ply:AddToAchievementPoint("cannibal", 1)
				ply:SetHealth( ply:Health() + 30 )
				ply:SetMaxHealth( ply:GetMaxHealth() + 40 )

				for i, bnmrg in pairs(ent:LookupBonemerges()) do
					bnmrg:Remove()
				end

			end
		end

		ply:BrProgressBar( "l:cannibal", 8, "nextoren/gui/new_icons/canibal.png", ent, false, finish, start, stop )
	end
end)

net.Receive("InventoryEffect_checker", function(len, ply)
	local Phrases = {

  		[ TEAM_CLASSD ] = "Класс-Д",
  		[ TEAM_GOC ] = "Класс-Д",
  		[ TEAM_SCI ] = "ученый",
  		[ TEAM_SPECIAL ] = "учёный",
  		[ TEAM_DZ ] = "из неизвестной организации",
  		[ TEAM_USA ] = "из неизвестной организации",
  		[ TEAM_CHAOS ] = "из неизвестной организации",
  		[ TEAM_SECURITY ] = "из Службы Безопасности",
  		[ TEAM_QRT ] = "из Отряда Быстрого Реагирования",
  		[ TEAM_NTF ] = "из специальной группировки",
  		[ TEAM_GUARD ] = "из военного персонала",
  		[ TEAM_OSN ] = "из Отряда Специального Назначения"

	}
	if (table.HasValue(GetRoleTableSH(ply:GetRoleName()).weapons,"weapon_checker")) then
	  local tr = ply:GetEyeTrace()

	  if ( !tr.Entity:IsPlayer() ) then return end

	  if ( tr.Entity:GTeam() == TEAM_SCP ) then return end

	  ply:BrProgressBar( "l:checking_class", 4, "nextoren/gui/new_icons/player_check.png", tr.Entity, true, function()

			local tr = ply:GetEyeTrace()

			if ( !( tr.Entity && tr.Entity:IsValid() ) ) then return end

			if ( tr.Entity:GTeam() == TEAM_CLASSD || tr.Entity:GTeam() == TEAM_CHAOS || tr.Entity:GTeam() == TEAM_DZ || tr.Entity:GTeam() == TEAM_USA ) then

				ply:AddToStatistics( "l:checker_bonus", 100 )

			end
		if Phrases[ tr.Entity:GTeam() ] then
	   	 	ply:ConCommand( "say Этот человек - "..Phrases[ tr.Entity:GTeam() ] .. "." )
		else
			ply:ConCommand( "say Я не знаю кто это." )
		end

	    local t = tr.Entity:GTeam()
	    if t == TEAM_GOC or t == TEAM_CHAOS or t == TEAM_DZ then
	      ply:CompleteAchievement("mtfagent")
	    end

	  end )
	end
end)

net.Receive("InventoryEffect_CQC", function(len, ply)
	if (table.HasValue(GetRoleTableSH(ply:GetRoleName()).weapons,"weapon_cqc")) then
		local tr = ply:GetEyeTrace()

		local ent = tr.Entity

 		if ( !ent:IsPlayer() ) then return end

 		if !ply:IsSuperAdmin() then
 		  if ( ent:GTeam() == TEAM_SCP || !( ent:GTeam() == TEAM_CLASSD && ent:GetModel() != "models/cultist/humans/mog/mog.mdl" || ent:GTeam() == TEAM_SCI && ent:GetModel() != "models/cultist/humans/mog/mog.mdl" || ent:GTeam() == TEAM_GOC && ent:GetRoleName() == "ClassD_GOCSpy" && ent:GetModel() != "models/cultist/humans/mog/mog.mdl"
 		  || ent:GTeam() == TEAM_DZ && ent:GetModel() != "models/cultist/humans/mog/mog.mdl" ) ) then return end
 		end

		local wep = ent:GetActiveWeapon()

  		if ( wep && wep != NULL && !wep.UnDroppable ) then

    	ply:BrProgressBar( "l:disarming", 2, "nextoren/gui/new_icons/disarm.png", ent, true, function()

    	  if ( ent && ent:IsValid() ) then

    	    ent:IIDrop(ent:GetNWInt("ActiveSlot"))

    	  end

    	end )

  		end
	end
end)

util.AddNetworkString("InventoryTakeVictimAmmo")
net.Receive("InventoryTakeVictimAmmo", function(len, ply)
	local ammoid = net.ReadUInt(16)
	local amount = net.ReadUInt(16)
	local tr = ply:GetEyeTrace()
	if !IsValid(tr.Entity) then return end
    if !tr.Entity.vtable.Ammo then return end
	if !tr.Entity.Ammo[ammoid] then return end
	if tr.Entity.Ammo[ammoid] < amount then return end
	--if ammo_maxs[game.GetAmmoName(ammoid)] and ply:GetAmmoCount(ammoid) > ammo_maxs[game.GetAmmoName(ammoid)] then return end --exploiter?

	tr.Entity.Ammo[ammoid] = tr.Entity.Ammo[ammoid] - amount
	ply:GiveAmmo(amount, game.GetAmmoName(ammoid), true)
	local translated = BREACH.AmmoTranslation[game.GetAmmoName(ammoid)] or game.GetAmmoName(ammoid)
	ply:RXSENDNotify("l:looted_ammo_pt1 "..translated.." l:looted_ammo_pt2" or "l:looted_ammo_pt1 "..game.GetAmmoName(ammoid).." l:looted_ammo_pt2")
	ply:EmitSound("^items/ammo_pickup.wav", 50, math.random(95, 105), 1, CHAN_REPLACE)
end)

net.Receive("InventoryTakeVictimItem", function(len, ply)
    local id = net.ReadInt(8)
	local tr = ply:GetEyeTrace()
	if !IsValid(tr.Entity) then return end
	if InventoryGetFreeSlot(ply) > tonumber(ply:GetNWInt("InventoryMaxSlots")) then
		--PrintTable(customtable)
		local point = table.Copy(tr.Entity.vtable.Items[id])
		local weptable = {}
		--if customtable == nil or table.IsEmpty(customtable) then
        --	weptable = {}
    	--else
    	--    weptable = customtable
    	--end
		    local prop = ents.Create(point.class)
			local eyePos = nil

			if not pos then
				eyePos = ply:EyePos()
				local aimVec = ply:GetAimVector()
				eyePos = eyePos + aimVec * 40
			else
				eyePos = pos
			end

			local eyeAng = nil

			if not ang then
				eyeAng = ply:EyeAngles()
				eyeAng:RotateAroundAxis(eyeAng:Up(), 90)
			else
				eyeAng = ang
			end

			prop:SetPos(eyePos)
			prop:SetAngles(ply:GetAngles())

			prop:Spawn()
			prop:Activate()

			local physObj = prop:GetPhysicsObject()

			if velocity then
				physObj:SetVelocity(velocity)
			end

			if angleVelocity then
				physObj:AddAngleVelocity(angleVelocity)
			end
    		prop:GetPhysicsObject():SetVelocity(Vector(eyeAng:Right() * 325))
		
    		--local customtable = ply.Inventory["Items"][ply:GetNWInt("ActiveSlot")] or {}
			if prop:GetClass() == "item_tazer" then
    		    prop:SetClip1(point.Clip)
				--print("ГОЙДА",weapon:Clip1())
				--ply:SetNWInt("TaizerCount", last_weapon:Clip1())
				--LootBox.vtable.Weapons[weapon:GetClass().."_Clip1"] = weapon:Clip1()
			end
			--if prop:GetClass() == "weapon_special_gaus" then
			--	--wepent.Charging
			--	--print(wepent.Charging)
			--	customtable = {
			--		class = prop:GetClass(),
			--		Charging = point.Charging,
			--	}
			--end
			--table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
			if prop:GetClass() == "item_special_document" then
				ply:SetNWBool("HasDocument", false)
			end
			if prop.CW20Weapon then
			    local attachmentsCopy = {}
			    for k, v in pairs(point.Atach or {}) do
			        if v == true then
			            attachmentsCopy[k] = v
			        end
			    end
			
			    prop.ActiveAttachments = attachmentsCopy
				if point.Clip then
			    	prop:SetClip1(point.Clip)
				else
					prop:SetClip1(0)
				end
			
			    for k, v in pairs(prop.ActiveAttachments) do
			        if v then
			            prop:attachSpecificAttachment(k)
			            timer.Simple(0.01, function()
			                prop:ValidateAttachments()
			            end)
			        end
			    end
			end
		tr.Entity.vtable.Items[id] = {}
		return
	else
	ply.Inventory["Items"][InventoryGetFreeSlot(ply)] = table.Copy(tr.Entity.vtable.Items[id])
	end
	tr.Entity.vtable.Items[id] = {}
	--tr.Entity.vtable.Items
end)

local function SendInventoryData(ply)
	local copy_table = table.Copy(ply.Inventory)
	for k,v in pairs(copy_table["Items"]) do
		if v.class == "item_drink_294" then
			v.effect = nil
			v.scp294 = nil
		end
	end
    net.Start("SendInventoryData")
    net.WriteTable(copy_table)
    net.Send(ply)
    --PrintTable(ply.Inventory)
end

function mply:BreachGive(wep,customtable)
	self.JustSpawned = true
	--local item = self:Give(wep)
	self.JustSpawned = false

    if InventoryGetFreeSlots(self) == 0 then 
        --self:DropWeapon( item )
        return
    end
	--print(InventoryGetFreeSlot(self))
	if InventoryGetFreeSlot(self) > tonumber(self:GetNWInt("InventoryMaxSlots")) then
		--PrintTable(customtable)
		local ply = self
		local weptable = {}
		if customtable == nil or table.IsEmpty(customtable) then
        	weptable = {}
    	else
    	    weptable = customtable
    	end
    		local prop = ents.Create(wep)
			local eyePos = nil
			print("Прописываю")
			if not pos then
				eyePos = ply:GetPos()
				local aimVec = ply:GetAimVector()
				eyePos = eyePos
			else
				eyePos = pos
			end

			local eyeAng = nil

			if not ang then
				eyeAng = ply:EyeAngles()
				eyeAng:RotateAroundAxis(eyeAng:Up(), 90)
			else
				eyeAng = ang
			end

		
			prop:SetPos(ply:GetPos() + Vector(0,0,30))
			prop:SetAngles(ply:GetAngles())

			prop:Spawn()
			prop:Activate()
			print("Спавн")

			local physObj = prop:GetPhysicsObject()

			if velocity then
				physObj:SetVelocity(velocity)
			end

			if angleVelocity then
				physObj:AddAngleVelocity(angleVelocity)
			end
    		prop:GetPhysicsObject():SetVelocity(Vector(eyeAng:Right() * 300))
		
    		--local customtable = ply.Inventory["Items"][ply:GetNWInt("ActiveSlot")] or {}
			if prop:GetClass() == "item_tazer" then
    		    prop:SetClip1(weptable.Clip)
				--print("ГОЙДА",weapon:Clip1())
				--ply:SetNWInt("TaizerCount", last_weapon:Clip1())
				--LootBox.vtable.Weapons[weapon:GetClass().."_Clip1"] = weapon:Clip1()
			end
			--if prop:GetClass():find("item_medkit_") then
			--	prop.Heal_Left = weapons.GetStored(prop:GetClass()).Heal_Left
			--end
			--if prop:GetClass() == "weapon_special_gaus" then
			--	--wepent.Charging
			--	--print(wepent.Charging)
			--	customtable = {
			--		class = prop:GetClass(),
			--		Charging = weptable.Charging,
			--	}
			--end
			--table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
			if prop:GetClass() == "item_special_document" then
				ply:SetNWBool("HasDocument", false)
			end
			if prop.CW20Weapon then
			    local attachmentsCopy = {}
			    for k, v in pairs(weptable.Atach or {}) do
			        if v == true then
			            attachmentsCopy[k] = v
			        end
			    end
			
			    prop.ActiveAttachments = attachmentsCopy
				if weptable.Clip then
			    	prop:SetClip1(weptable.Clip)
				else
					prop:SetClip1(0)
				end
			
			    for k, v in pairs(prop.ActiveAttachments) do
			        if v then
			            prop:attachSpecificAttachment(k)
			            timer.Simple(0.01, function()
			                prop:ValidateAttachments()
			            end)
			        end
			    end
			end
		return
	end
    local itemtable = {}
    if customtable == nil or table.IsEmpty(customtable) then
        itemtable = 
        {
            class = wep,
            --desc = item.InvDesc or "Я не имею никакого представления что это может быть и для чего оно нужно",
        }
		--print("вот тута мы")
    else
		--print("неа мы тута вот тута мы")
        itemtable = customtable
    end
    self.Inventory["Items"][InventoryGetFreeSlot(self)] = itemtable
    --PrintTable(self.Inventory["Items"])
    --table.insert(self.Inventory["Items"][InventoryGetFreeSlot(self)],class)
    --table.insert(self.Inventory["Items"][InventoryGetFreeSlot(self)],icon)
    --table.insert(self.Inventory["Items"][InventoryGetFreeSlot(self)],desc)
    --table.insert(self.Inventory["Items"][InventoryGetFreeSlot(self)],megatable)
    --timer.Simple(0.1,function ()
        --self:StripWeapon(item:GetClass())
    --end)
	--SendInventoryData(self)
	net.Start("SendInventoryDataOper")
    net.WriteTable(self.Inventory)
    net.Send(self)
end

function mply:RemoveItem(id)
	local ply = self
	timer.Create("Invent_Drop_CD_"..ply:SteamID64(), 1.5, 1, function() end)
	ply.Inventory["Items"][id] = {}
    if ply:GetNWInt("ActiveSlot") == id then
        ply:SetNWInt("ActiveSlot",0)
		if IsValid(ply:GetActiveWeapon()) then
       		ply:GetActiveWeapon():Remove()
		end
		timer.Simple(0.5, function()
			ply:SelectWeapon("br_holster")
			ply:SendLua('LocalPlayer():SelectWeapon("br_holster")')
		end)
    end
	--SendInventoryData(ply)
	net.Start("SendInventoryDataOper")
    net.WriteTable(ply.Inventory)
    net.Send(ply)
end

function mply:RemoveItemClass(class)
	timer.Create("Invent_Drop_CD_"..self:SteamID64(), 1.5, 1, function() end)
	for k,v in pairs(self.Inventory["Items"]) do
		if v.class == class then
			timer.Simple(0.1, function()
				self.Inventory["Items"][k] = {}
			end)
			--print("удалил")
			return
		end
	end
end

net.Receive("InventoryDragAnDrop", function(len, ply)
    local old = net.ReadInt(8)
	local new = net.ReadInt(8)
	if new > tonumber(ply:GetNWInt("InventoryMaxSlots")) then SendInventoryData(ply) return end
	local slot_data_old = table.Copy(ply.Inventory["Items"][old])
	local slot_data_new = table.Copy(ply.Inventory["Items"][new])
	ply.Inventory["Items"][new] = slot_data_old
	ply.Inventory["Items"][old] = slot_data_new
	--print(old,new)\
	if old == tonumber(ply:GetNWInt("ActiveSlot")) then
		ply:SetNWInt("ActiveSlot",new)
	elseif new == tonumber(ply:GetNWInt("ActiveSlot")) then
		ply:SetNWInt("ActiveSlot",old)
	end
	SendInventoryData(ply)
end)

net.Receive("AskInventoryData", function(len, ply)
    SendInventoryData(ply)
end)

net.Receive("InventoryTakeItem", function(len, ply)
	if timer.Exists("Invent_Take_CD_"..ply:SteamID64()) then return end
	if timer.Exists("Invent_Operation_1_CD_"..ply:SteamID64()) then return end
	if timer.Exists("Invent_Operation_2_CD_"..ply:SteamID64()) then return end
	if timer.Exists("Invent_Operation_3_CD_"..ply:SteamID64()) then return end
	timer.Create("Invent_Take_CD_"..ply:SteamID64(), 1, 1, function() end)
	timer.Create("Invent_Drop_CD_"..ply:SteamID64(), 1.5, 1, function() end)
    local id = net.ReadInt(8)
    if table.IsEmpty(ply.Inventory["Items"][id]) or ply:GetNWInt("ActiveSlot") == id then
		local last_weapon = ply:GetActiveWeapon()
    	local select_time = 1

    	if tonumber(ply:GetNWInt("ActiveSlot")) != 0 and IsValid(last_weapon) then
    	    local customtable = ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] or {}
		    if last_weapon:GetClass() == "item_radio" then
		    	--itemtable.RadioChannel = weapon.Channel
		    	customtable = {
		    		class = last_weapon:GetClass(),
		    		RadioChannel = last_weapon.Channel,
		    	}
		    end
			if last_weapon:GetClass() == "item_tazer" then
				customtable = {
					class = last_weapon:GetClass(),
					Clip = last_weapon:Clip1(),
				}
			end
			--if ply.Inventory["Items"][id].class == "weapon_special_gaus" then
			--	--item.Charging = ply.Inventory["Items"][id].Charging
			--	--print(wepent.Charging)
			--	customtable = {
			--		class = last_weapon:GetClass(),
			--		Charging = last_weapon.Charging,
			--	}
			--end
		    --table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
		    if last_weapon:GetClass() == "item_special_document" then
		    	ply:SetNWBool("HasDocument", true)
		    end
			if last_weapon.CW20Weapon then
			    local attachmentsCopy = {}
			    for k, v in pairs(last_weapon.ActiveAttachments or {}) do
			        if v == true then
			            attachmentsCopy[k] = v
			        end
			    end
			
			    customtable = {
			        class = last_weapon:GetClass(),
			        Atach = attachmentsCopy,
			        Clip = last_weapon:Clip1(),
			    }
			end
    	    ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] = customtable
    	end
    	ply:SetNWInt("ActiveSlot",0)
    	ply:SendLua('LocalPlayer():SelectWeapon("br_holster")')
		timer.Create("Invent_Operation_1_CD_"..ply:SteamID64(), 0.5, 1, function()
			if !IsValid(last_weapon) then return end
		    if last_weapon:GetClass() != "br_holster" then 
		        if last_weapon.ActiveAttachments then
		            table.Empty(last_weapon.ActiveAttachments)
		        end
		        last_weapon:Remove() 
		    end
		end)
		return 
	end
    local last_weapon = ply:GetActiveWeapon()
    local select_time = 1

    if tonumber(ply:GetNWInt("ActiveSlot")) != 0 and IsValid(last_weapon) then
        local customtable = ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] or {}
	    if last_weapon:GetClass() == "item_radio" then
	    	--itemtable.RadioChannel = weapon.Channel
	    	customtable = {
	    		class = last_weapon:GetClass(),
	    		RadioChannel = last_weapon.Channel,
	    	}
	    end
		if last_weapon:GetClass() == "item_tazer" then
			customtable = {
				class = last_weapon:GetClass(),
				Clip = last_weapon:Clip1(),
			}
		end
		--if ply.Inventory["Items"][id].class == "weapon_special_gaus" then
		--	--item.Charging = ply.Inventory["Items"][id].Charging
		--	--print(wepent.Charging)
		--	customtable = {
		--		class = last_weapon:GetClass(),
		--		Charging = last_weapon.Charging,
		--	}
		--end
	    --table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
	    if last_weapon:GetClass() == "item_special_document" then
	    	ply:SetNWBool("HasDocument", true)
	    end
		if last_weapon.CW20Weapon then
		    local attachmentsCopy = {}
		    for k, v in pairs(last_weapon.ActiveAttachments or {}) do
		        if v == true then
		            attachmentsCopy[k] = v
		        end
		    end
		
		    customtable = {
		        class = last_weapon:GetClass(),
		        Atach = attachmentsCopy,
		        Clip = last_weapon:Clip1(),
		    }
		end
        ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] = customtable
    end
    ply:SetNWInt("ActiveSlot",id)


    --last_weapon:Holster()
    --if IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() != "br_holster" then
    --ply:Give("br_holster",true,true)
    --ply:SelectWeapon("br_holster")
    --select_time = 1.3
    --end
    --ply:SelectWeapon("br_holster")
	ply:SendLua('LocalPlayer():SelectWeapon("br_holster")')
    --ply:SendLua("LocalPlayer():SelectWeapon( LocalPlayer():GetWeapon("..last_weapon:GetClass()..") )")
    --ply.DoWeaponSwitch = last_weapon
    local item
	timer.Create("Invent_Operation_2_CD_"..ply:SteamID64(), 0.5, 1, function()
		if !IsValid(last_weapon) then return end
	    if last_weapon:GetClass() != "br_holster" then 
	        if last_weapon.ActiveAttachments then
	            table.Empty(last_weapon.ActiveAttachments)
	        end
	        last_weapon:Remove() 
	    end
	end)
    timer.Create("Invent_Operation_3_CD_"..ply:SteamID64(), 0.7, 1, function()
    	ply.JustSpawned = true
    	item = ply:Give(ply.Inventory["Items"][id].class,true)
    	ply.JustSpawned = false
    	if ply.Inventory["Items"][id].class == "item_tazer" then
			item:SetClip1(ply.Inventory["Items"][id].Clip or 0)
		end
		--if ply.Inventory["Items"][id].class == "weapon_special_gaus" then
		--	item.Charging = ply.Inventory["Items"][id].Charging
		--end
		print(item.Charging)
		if ply.Inventory["Items"][id].class == "item_drink_294" then
			item.SCP294 = ply.Inventory["Items"][id].scp294
			item.effect = ply.Inventory["Items"][id].effect
			item.drink = ply.Inventory["Items"][id].drink
			item.sip = ply.Inventory["Items"][id].sip
		end
		if ply.Inventory["Items"][id].class:find("item_medkit_") then
			item.Heal_Left = ply.Inventory["Items"][id].Heal_Left
		end
		if item.CW20Weapon then
		    local attachmentsCopy = {}
		    for k, v in pairs(ply.Inventory["Items"][id].Atach or {}) do
		        if v == true then
		            attachmentsCopy[k] = v
		        end
		    end
		
		    item.ActiveAttachments = attachmentsCopy
		    item:SetClip1(ply.Inventory["Items"][id].Clip or 0)
		
		    for k, v in pairs(item.ActiveAttachments) do
		        if v then
		            item:attachSpecificAttachment(k)
		            timer.Simple(0.01, function()
		                item:ValidateAttachments()
		            end)
		        end
		        if v == false then
		            table.RemoveByValue(item.ActiveAttachments, v)
		        end
		    end
		end
        --ply:SelectWeapon(ply:GetWeapon(ply.Inventory["Items"][id].class):GetClass())
		ply:SendLua('LocalPlayer():SelectWeapon("'..ply.Inventory["Items"][id].class..'")')
    end)
    --timer.Simple(0.1, function()
    --ply:SelectWeapon(ply:GetWeapon(ply.Inventory["Items"][id].class):GetClass())
    --end)
    --print(item:GetClass())
    --print(ply:GetActiveWeapon():GetClass())
    --PrintTable(ply:GetWeapons())
    --SendInventoryData(id)
	--SendInventoryData(ply)
end)

net.Receive("InventoryTakeHands", function(len, ply)
	if timer.Exists("Invent_Take_CD_"..ply:SteamID64()) then return end
	timer.Create("Invent_Take_CD_"..ply:SteamID64(), 0.8, 1, function() end)
    local id = net.ReadInt(8)
    if table.IsEmpty(ply.Inventory["Items"][id]) then return end
    local last_weapon = ply:GetActiveWeapon()
    local select_time = 1

    if tonumber(ply:GetNWInt("ActiveSlot")) != 0 and IsValid(last_weapon) then
        local customtable = ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] or {}
	    if last_weapon:GetClass() == "item_radio" then
	    	--itemtable.RadioChannel = weapon.Channel
	    	customtable = {
	    		class = last_weapon:GetClass(),
	    		RadioChannel = last_weapon.Channel,
	    	}
	    end
	    if last_weapon:GetClass() == "item_tazer" then
	    	--print("ГОЙДА",weapon:Clip1())
	    	ply:SetNWInt("TaizerCount", last_weapon:Clip1())
	    	--LootBox.vtable.Weapons[weapon:GetClass().."_Clip1"] = weapon:Clip1()
	    end
	    --table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
	    if last_weapon:GetClass() == "item_special_document" then
	    	ply:SetNWBool("HasDocument", true)
	    end
		if last_weapon.CW20Weapon then
		    local attachmentsCopy = {}
		    for k, v in pairs(last_weapon.ActiveAttachments or {}) do
		        if v == true then
		            attachmentsCopy[k] = v
		        end
		    end
		
		    customtable = {
		        class = last_weapon:GetClass(),
		        Atach = attachmentsCopy,
		        Clip = last_weapon:Clip1(),
		    }
		end
        ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] = customtable
    end
    ply:SetNWInt("ActiveSlot",0)
    --ply:SelectWeapon("br_holster")
	ply:SendLua('LocalPlayer():SelectWeapon("br_holster")')
	timer.Simple(0.5, function()
		if !IsValid(last_weapon) then return end
	    if last_weapon:GetClass() != "br_holster" then 
	        if last_weapon.ActiveAttachments then
	            table.Empty(last_weapon.ActiveAttachments)
	        end
	        last_weapon:Remove() 
	    end
	end)
    SendInventoryData(ply)
end)

function mply:IIDrop(id)
	local ply = self
	if timer.Exists("Invent_Drop_CD_"..ply:SteamID64()) then return end
	--print(id)
	--print(table.IsEmpty(ply.Inventory["Items"][id]))
	--print(weapons.GetStored(ply.Inventory["Items"][id].class))
	--print(weapons.GetStored(ply.Inventory["Items"][id].class).droppable)
	--print(id)
	if id == 0 then return end
	print("Запрос кинул")
	--if table.IsEmpty(ply.Inventory) then return end
	if table.IsEmpty(ply.Inventory["Items"]) then return end
	if table.IsEmpty(ply.Inventory["Items"][id]) then return end
	if ply.Inventory["Items"][id].class == nil then return end
	if weapons.GetStored(ply.Inventory["Items"][id].class) == nil then return end
	--if weapons.GetStored(ply.Inventory["Items"][id].class) and weapons.GetStored(ply.Inventory["Items"][id].class).droppable == false then return end
	if weapons.GetStored(ply.Inventory["Items"][id].class).droppable == false then return end
	if ply.Inventory["Items"][id].class == "item_scp_1499" and ply:GetPos().y < -13000 then return end
	print("кинул")
	if tonumber(ply:GetNWInt("ActiveSlot")) == id then
		local last_weapon = ply:GetActiveWeapon()
		if IsValid(last_weapon) then
			local customtable = ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))]
			if last_weapon:GetClass() == "item_radio" then
				--itemtable.RadioChannel = weapon.Channel
				customtable = {
					class = last_weapon:GetClass(),
					RadioChannel = last_weapon.Channel,
				}
			end
			if last_weapon:GetClass() == "item_tazer" then
				customtable = {
					class = last_weapon:GetClass(),
					Clip = last_weapon:Clip1(),
				}
			end
			--if ply.Inventory["Items"][id].class == "weapon_special_gaus" then
			--	--item.Charging = ply.Inventory["Items"][id].Charging
			--	--print(wepent.Charging)
			--	customtable = {
			--		class = last_weapon:GetClass(),
			--		Charging = last_weapon.Charging,
			--	}
			--end
			--table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
			if last_weapon:GetClass() == "item_special_document" then
				ply:SetNWBool("HasDocument", true)
			end
			if last_weapon.CW20Weapon then
			    local attachmentsCopy = {}
			    for k, v in pairs(last_weapon.ActiveAttachments or {}) do
			        if v == true then
			            attachmentsCopy[k] = v
			        end
			    end
			
			    customtable = {
			        class = last_weapon:GetClass(),
			        Atach = attachmentsCopy,
			        Clip = last_weapon:Clip1(),
			    }
			end
    		ply.Inventory["Items"][tonumber(ply:GetNWInt("ActiveSlot"))] = customtable
		end
	end

    local prop = ents.Create(ply.Inventory["Items"][id].class)
	local eyePos = nil
	print("Прописываю")
	if not pos then
		eyePos = ply:GetPos()
		local aimVec = ply:GetAimVector()
		eyePos = eyePos
	else
		eyePos = pos
	end
	
	local eyeAng = nil
	
	if not ang then
		eyeAng = ply:EyeAngles()
		eyeAng:RotateAroundAxis(eyeAng:Up(), 90)
	else
		eyeAng = ang
	end
	

	prop:SetPos(ply:GetPos() + Vector(0,0,30))
	prop:SetAngles(ply:GetAngles())
	
	prop:Spawn()
	prop:Activate()
	print("Спавн")
	
	local physObj = prop:GetPhysicsObject()
	
	if velocity then
		physObj:SetVelocity(velocity)
	end
	
	if angleVelocity then
		physObj:AddAngleVelocity(angleVelocity)
	end
    prop:GetPhysicsObject():SetVelocity(Vector(eyeAng:Right() * 300))

    --local customtable = ply.Inventory["Items"][ply:GetNWInt("ActiveSlot")] or {}
	if prop:GetClass() == "item_radio" then
		prop.Channel = ply.Inventory["Items"][id].RadioChannel
		--customtable = {
		--	class = last_weapon:GetClass(),
		--	RadioChannel = last_weapon.Channel,
		--}
	end
	if prop:GetClass() == "item_tazer" then
		--print(ply.Inventory["Items"][id].Clip)
		--customtable = {
		--	class = prop:GetClass(),
		--	Clip = ply.Inventory["Items"][id].Clip,
		--}
		prop:SetClip1(ply.Inventory["Items"][id].Clip)
	end
	--table.insert( LootBox.vtable.Weapons, weapon:GetClass() )
	if prop:GetClass() == "item_special_document" then
		ply:SetNWBool("HasDocument", false)
	end
	if prop:GetClass() == "item_drink_294" then
		prop.SCP294 = ply.Inventory["Items"][id].scp294
		prop.effect = ply.Inventory["Items"][id].effect
		prop.drink = ply.Inventory["Items"][id].drink
		prop.sip = ply.Inventory["Items"][id].sip
	end
	if prop:GetClass():find("item_medkit_") then
		prop.Heal_Left =  ply.Inventory["Items"][id].Heal_Left
	end
	--if prop:GetClass() == "weapon_special_gaus" then
	--	prop.Charging = ply.Inventory["Items"][id].Charging
	--end
	if prop.CW20Weapon then
	    local attachmentsCopy = {}
	    for k, v in pairs(ply.Inventory["Items"][id].Atach or {}) do
	        if v == true then
	            attachmentsCopy[k] = v
	        end
	    end
	
	    prop.ActiveAttachments = attachmentsCopy
		if ply.Inventory["Items"][id].Clip then
	    	prop:SetClip1(ply.Inventory["Items"][id].Clip)
		else
			prop:SetClip1(0)
		end
	
	    for k, v in pairs(prop.ActiveAttachments) do
	        if v then
	            prop:attachSpecificAttachment(k)
	            timer.Simple(0.01, function()
	                prop:ValidateAttachments()
	            end)
	        end
	    end
	end

	ply.Inventory["Items"][id] = {}
    if ply:GetNWInt("ActiveSlot") == id then
        ply:SetNWInt("ActiveSlot",0)
        --ply:StripWeapon(ply:GetActiveWeapon():GetClass())
		--ply:GetActiveWeapon().ActiveAttachments = {}
        ply:StripWeapons()
    end

	if ( self:Health() > 0 && istable( self.BoneMergedEnts ) || self && self:IsValid() ) and IsValid(self.NVG_Bonemerged) then
		if self.NVG_Bonemerged:GetModel() == "models/imperator/items/nightvision/bonemerge_nvg_forface_green.mdl" and prop:GetClass() == "item_nightvision_green" then
			if !self:IIHasWeapon(prop:GetClass()) then 
				if ( self.NVG_Bonemerged && self.NVG_Bonemerged:IsValid() ) then
					self.NVG_Bonemerged:Remove()
				end
				self:SendLua( 'LocalPlayer().NVG = nil' )
				net.Start( "NightvisionOff" )
				net.Send( self )
			end
		elseif self.NVG_Bonemerged:GetModel() == "models/imperator/items/nightvision/bonemerge_nvg_forface_blue.mdl" and prop:GetClass() == "item_nightvision_blue" then
			if !self:IIHasWeapon(prop:GetClass()) then 
				if ( self.NVG_Bonemerged && self.NVG_Bonemerged:IsValid() ) then
					self.NVG_Bonemerged:Remove()
				end
				self:SendLua( 'LocalPlayer().NVG = nil' )
				net.Start( "NightvisionOff" )
				net.Send( self )
			end
		elseif self.NVG_Bonemerged:GetModel() == "models/imperator/items/nightvision/bonemerge_nvg_forface_white.mdl" and prop:GetClass() == "item_nightvision_white" then
			if !self:IIHasWeapon(prop:GetClass()) then 
				if ( self.NVG_Bonemerged && self.NVG_Bonemerged:IsValid() ) then
					self.NVG_Bonemerged:Remove()
				end
				self:SendLua( 'LocalPlayer().NVG = nil' )
				net.Start( "NightvisionOff" )
				net.Send( self )
			end
		elseif self.NVG_Bonemerged:GetModel() == "models/imperator/items/nightvision/bonemerge_nvg_forface_red.mdl" and prop:GetClass() == "item_nightvision_red" then
			if !self:IIHasWeapon(prop:GetClass()) then 
				if ( self.NVG_Bonemerged && self.NVG_Bonemerged:IsValid() ) then
					self.NVG_Bonemerged:Remove()
				end
				self:SendLua( 'LocalPlayer().NVG = nil' )
				net.Start( "NightvisionOff" )
				net.Send( self )
			end
		elseif self.NVG_Bonemerged:GetModel() == "models/imperator/items/nightvision/bonemerge_nvg_forface_white.mdl" and prop:GetClass() == "item_nightvision_goc" then
			if !self:IIHasWeapon(prop:GetClass()) then 
				if ( self.NVG_Bonemerged && self.NVG_Bonemerged:IsValid() ) then
					self.NVG_Bonemerged:Remove()
				end
				self:SendLua( 'LocalPlayer().NVG = nil' )
				net.Start( "NightvisionOff" )
				net.Send( self )
			end
		end
	end

	if self.GASMASK_Equiped then
		--print(prop:GetClass())
		if !self:IIHasWeapon("gasmask") then 
    		self.GASMASK_Ready = false
    		self:GASMASK_SetEquipped(false)
    		self:GASMASK_RequestToggle()
		end
 	end

	--net.Start( "NightvisionOff" )
	--net.Send( self.Owner )

    --ply.Inventory["Items"][ply:GetNWInt("ActiveSlot")] = customtable

end

net.Receive("InventoryDropItem", function(len, ply)
    local id = net.ReadInt(8)
	ply:IIDrop(id)
end)

timer.Create("Oper_data_send",64,0,function()
	for k,v in pairs(player.GetAll()) do
		if v:GTeam() == TEAM_SPEC or v:GTeam() == TEAM_SCP then continue end
		timer.Simple(k*1, function()
    		v.JustSpawned = true
    		v:Give("br_holster",true)
    		v.JustSpawned = false
			local copy_table = table.Copy(v.Inventory)
			for k,v in pairs(copy_table["Items"]) do
				if v.class == "item_drink_294" then
					v.effect = nil
					v.scp294 = nil
				end
			end
    		net.Start("SendInventoryDataOper")
    		net.WriteTable(copy_table)
    		net.Send(v)
		end)
	end
end)

timer.Create("Oper_data_send_2",1,0,function()
	for k,v in pairs(player.GetAll()) do
		if v:GTeam() == TEAM_SPEC and v:HasWeapon("br_holster") then
    		v:StripWeapons()
		end
		if !IsValid(v:GetActiveWeapon()) and v:GTeam() != TEAM_SPEC and v:GTeam() != TEAM_SCP then 
			v.JustSpawned = true
    		v:Give("br_holster",true)
    		v.JustSpawned = false
			v:SendLua("LocalPlayer():SelectWeapon( 'br_holster' )")
		end
	end
end)

util.AddNetworkString( "SetFrequency" )
util.AddNetworkString( "RadioHooks" )
util.AddNetworkString( "GetRadioChannel" )
net.Receive( "SetFrequency", function( len, ply )
	local wep = net.ReadEntity()
	local freq = net.ReadFloat()
	freq = tonumber( string.sub( tostring( freq ), 1, 5 ) )
	wep.Channel = freq
	if ( wep.SetKeyRedact ) then
		wep:SetKeyRedact( false )
	end
end )
hook.Add( "PlayerButtonDown", "Radio_TriggerOn_InvNew", function( caller, button )
	--print("сво")
	if ( caller:GTeam() == TEAM_SPEC || caller:GTeam() == TEAM_SCP ) then return end
	if ( !caller:IIHasWeapon( "item_radio" ) ) then return end
	if ( caller:IsFrozen() || caller:GetMoveType() != MOVETYPE_WALK ) then return end
	if ( button == KEY_G ) then
		if timer.Exists("RadioTogleCD.."..caller:SteamID64()) then return end
		timer.Create("RadioTogleCD.."..caller:SteamID64(), 2,1,function() end)
		if caller:GetNWBool("radio_enbl") != true then
			caller:SetNWBool("radio_enbl",true)
			caller:EmitSound( "radio.toggle" )
		else
			caller:SetNWBool("radio_enbl",false)
		end
		--local radio = caller:GetWeapon( "item_radio" )
		--if ( radio && radio:IsValid() && ( radio.NextKeyTrap || 0 ) < CurTime() ) then
		--	radio.NextKeyTrap = CurTime() + 2.25
		--	radio:SecondaryAttack()
		--end
	end
end )