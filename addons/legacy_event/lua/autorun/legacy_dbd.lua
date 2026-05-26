local genSpawns = {
	Vector( 10085.302734375, -3448.3291015625, 1.3310546875 ),
	Vector( 9437.7861328125, -2209.1784667969, 1.3310546875 ),
	Vector( 8157.9658203125, -2212.5842285156, 1.3310546875 ),
	Vector( 8156.8286132813, -2867.6745605469, 1.3310546875 ),
	Vector( 8838.841796875, -3499.958984375, 1.3310546875 ),
	Vector( 8789.6904296875, -4789.07421875, 1.3310546875 ),
	Vector( 6574.6176757813, -4830.470703125, 1.3310546875 ),
	Vector( 6877.6489257813, -2793.1953125, 1.3310546875 ),
	Vector( 6372.7348632813, -1923.7512207031, 1.3310470581055 ),
	Vector( 5565.6655273438, -1731.6004638672, 2.03125 ),
	Vector( 5610.6313476563, -3013.6044921875, 2.03125 ),
	Vector( 7341.6401367188, -2531.4362792969, 1.3310470581055 ),
}

local slasherSpawns = {
	Vector( 5462.568359375, -1864.1324462891, 2.03125 ),
	Vector( 5869.845703125, -2823.9304199219, 2.03125 ),
	Vector( 6917.8330078125, -1692.6170654297, 1.3310470581055 ),
	Vector( 8139.7724609375, -1698.978515625, 1.3310470581055 ),
	Vector( 9280.3671875, -1421.8570556641, -30.668952941895 ),
	Vector( 9125.091796875, -1689.5299072266, -30.668952941895 ),
	Vector( 9633.240234375, -731.0009765625, 1.3310508728027 ),
	Vector( 10323.170898438, -1455.0756835938, 1.3310470581055 ),
	Vector( 10095.077148438, -2852.1472167969, 2.3310508728027 ),
}

local exitSpawn = Vector( 8959.2451171875, -5774.7075195313, 2.3312530517578 )

LegacyEvents = {}

local PLAYER = FindMetaTable( "Player" )

function PLAYER:BreachAlive()
	return self:Alive() and self:GTeam() != TEAM_SPEC
end

local function GetAliveDummies()
	local tbl = {}

	for i, ply in ipairs( player.GetAll() ) do
		if ply:Alive() and ply:GTeam() != TEAM_SPEC then
			table.insert( tbl, ply )
		end
	end

	return tbl
end

if SERVER then
	util.AddNetworkString( "LegacyEventSync" )
	util.AddNetworkString( "ManiacSync" )
end

function LegacyEvents.StartDBD()
	SetGlobalInt( "DBDGensToStart", 0 )
	SetGlobalInt( "DBDRoundState", 0 )

	if SERVER then
		SetGlobalInt( "DBDGensToStart", 3 )

		net.Start( "LegacyEventSync" )
			net.WriteString( "dbd" )
			net.WriteBool( true )
		net.Broadcast()

		local dbdQueue = GetAliveDummies()

		LegacyEvents.SpawnGenerators()

		local slasher = table.remove( dbdQueue, math.random( 1, #dbdQueue ) )
		LegacyEvents.SelectSlasher( slasher )
		slasher:SetPos( table.Random( slasherSpawns ) )

		local spets = table.remove( dbdQueue, math.random( 1, #dbdQueue ) )
		local rand = math.random( 1, 3 )

		if rand == 1 then
			spets:ChatPrint( "Ты МЕДИК!" )
			spets:BreachGive( "item_deffib_medic" )
			spets:BreachGive( "item_medkit_2" )
		elseif rand == 2 then
			spets:ChatPrint( "Ты СПОРТСМЕН!" )
			spets:BreachGive( "item_syringe" )
			ulx.giveability( spets, { spets }, "l:abilities_name_lomao" )
		else
			spets:ChatPrint( "Ты ОХРАННИК!" )
			spets:BreachGive( "item_tazer" )
			spets:BreachGive( "battery_1" )
		end
		spets:ChatPrint( "Запустите "..GetGlobalInt( "DBDGensToStart" ).." гeнeрaтopa!" )
		spets:SetWalkSpeed( 150 )
		spets:SetRunSpeed( 300 )
		spets.dbdmaniac = nil

		for i, ply in ipairs( dbdQueue ) do
			ply:ChatPrint( "Ты ВЫЖИВШИЙ!" )
			ply:ChatPrint( "Запустите "..GetGlobalInt( "DBDGensToStart" ).." гeнeрaтopa!" )

			ply:SetWalkSpeed( 150 )
			ply:SetRunSpeed( 300 )

			ply.dbdmaniac = nil
		end

		local exit = ents.Create( "" )

		hook.Add( "PlayerUse","DBDExit", function( p, e )
			if e == LegacyEvents.DBDExit and p.dbdmaniac != true and p:BreachAlive() then
				p:ChatPrint("Ты СБЕЖАЛ!")

				p:AddToStatistics( "l:escaped", 600 )
				net.Start("Ending_HUD")
					net.WriteString("l:ending_escaped_site19")
				net.Send(p)
				                
				p:LevelBar()
				p:SetupNormal()
				p:SetSpectator()

				local survCount = 0
				for k, v in ipairs( player.GetAll() ) do
					if v:BreachAlive() and v.dbdmaniac != true then
						survCount = survCount + 1
					end
				end

				SetGlobalInt( "DBDRoundState", 1 )

				if survCount == 0 then
					for i, v in ipairs( player.GetAll() ) do
						v:ChatPrint( "ВЫЖИВШИЕ ПОБЕДИЛИ!" )
					end
				end
			end
		end )

		hook.Add( "EntityTakeDamage", "DBDKillerDmg",function( t, d )
			local a = d:GetAttacker()

			if !IsValid(a) or !a:IsPlayer() or a.dbdmaniac != true or !t:IsPlayer() or t.dbdmaniac == true then return end

			print( "nigga" )

			t:SetHealth( math.max( 0, t:Health() - 25 ) )

			if t:Health() <= 0 then
				t:ChatPrint( "Ты УБИТ!" )

				local survCount = 0
				for k, v in ipairs( player.GetAll() ) do
					if v:BreachAlive() and v.dbdmaniac != true then
						survCount = survCount + 1
					end
				end

				if survCount == 0 then
					for k, v in ipairs(player.GetAll()) do
						v:ChatPrint( GetGlobalInt( "DBDRoundState" ) == 0 and "КИЛЛЕР ПОБЕДИЛ!" or "ВЫЖИВШИЕ ПОБЕДИЛИ!" )
					end
				else
					a:ChatPrint( "Жертва принята. Убейте ещё: " .. survCount )
				end
			end
		end )
	else
		local nhb = nhb or 0
		local hbs = CreateSound( LocalPlayer(), "dbd/heartbeat.wav" )
		hook.Add( "Think", "DBDThings", function()
			if LocalPlayer():BreachAlive() and LocalPlayer().dbdmaniac != true and ( CurTime() > nhb ) then
				nhb = CurTime() + .45
				hbs:PlayEx( CalcHBVolume(), 100 )
				timer.Simple( .40, function() hbs:Stop() end )
			end

			for i, ply in ipairs( player.GetAll() ) do
				if ply.dbdmaniac then
					local dlight = DynamicLight( ply:EntIndex() )
					if ( dlight ) then
						dlight.pos = ply:GetPos() + Vector( 0, 0, 10 )
						dlight.r = 255
						dlight.g = 0
						dlight.b = 0
						dlight.brightness = 3
						dlight.decay = 1000
						dlight.size = 256
						dlight.dietime = CurTime() + 1
					end
				end
			end
		end )

		hook.Add( "SetupWorldFog","DBDFog",function()
			render.FogMode( 1 )
			render.FogStart( 0 )
			render.FogEnd( 256 )
			render.FogMaxDensity( 1 )
			render.FogColor( 0, 0, 0 )

			return true
		end )

		hook.Add( "PostDrawEffects", "DBDGenOutline", function()
			local item = LocalPlayer():GetEyeTrace().Entity

			for i, ent in ipairs( ents.GetAll() ) do
				if ent == LegacyEvents.DBDExit then
					outline.Add( ent, color_white, OUTLINE_MODE_BOTH )
				elseif ent:GetClass() == "breach_dbd_generator" and LocalPlayer().dbdmaniac == true then
					outline.Add( ent, color_white, OUTLINE_MODE_BOTH )
				end
			end
		end )
	end
end

function LegacyEvents.StopDBD()
	if SERVER then
		SetGlobalInt( "DBDGensToStart", 0 )

		net.Start( "LegacyEventSync" )
			net.WriteString( "dbd" )
			net.WriteBool( false )
		net.Broadcast()

		for i, ent in ipairs( ents.GetAll() ) do
			if ent:GetClass() == "breach_dbd_generator" then
				ent:Remove()
			end
		end

		net.Start( "ManiacSync" )
			net.WritePlayer( nil )
			net.WriteBool( false )
		net.Broadcast()

		hook.Remove( "PlayerUse","DBDExit" )

		hook.Remove( "EntityTakeDamage", "DBDKillerDmg" )
	else
		hook.Remove( "Think", "DBDThings" )

		hook.Remove( "SetupWorldFog","DBDFog" )

		hook.Remove( "PostDrawEffects", "DBDGenOutline" )
	end
end

if SERVER then

function LegacyEvents.SpawnGenerators()
	local vectbl = table.Copy( genSpawns )

	for i = 1, 5 do
		local gen = ents.Create( "breach_dbd_generator" )
		gen:Spawn()
		gen:SetPos( table.remove( vectbl, math.random( 1, #vectbl ) ) )
	end
end

function LegacyEvents.SpawnExit()
	for i, ply in ipairs( player.GetAll() ) do
		ply:ChatPrint( "Все генераторы запущены! Бегите на выход (стеклянный куб)!" )
	end

	for i, ent in ipairs( ents.FindInSphere( Vector( 8675.6875, -5617, 57.78125 ), 8 ) ) do
		ent:Remove()
	end

	LegacyEvents.DBDExit = ents.Create("prop_physics")
	LegacyEvents.DBDExit:SetModel("models/props_c17/door01_left.mdl")
	LegacyEvents.DBDExit:SetPos( exitSpawn )
	LegacyEvents.DBDExit:Spawn()
	LegacyEvents.DBDExit:SetColor(Color(255,215,0))
end

function LegacyEvents.SelectSlasher( ply )
	ply.dbdmaniac = true
	net.Start( "ManiacSync" )
		net.WritePlayer( ply )
		net.WriteBool( true )
	net.Broadcast()

	ply:SetWalkSpeed( 200 )
	ply:SetRunSpeed( 350 )
	ply.abilityCD = 0

	ply:ChatPrint( "Ты КИЛЛЕР!" )

	ply:BreachGive( "weapon_breachmelee_killeraxe" )
end

else

function CalcHBVolume()
	local maniacs = {}
	for i, ply in ipairs( ents.FindInSphere( EyePos(), 1024 ) ) do
		if not IsValid( ply ) or not ply:IsPlayer() or not ply:BreachAlive() or ply.dbdmaniac != true then continue end

		table.insert( maniacs, LocalPlayer():EyePos():Distance( ply:GetPos() ) )
	end

	if #maniacs == 0 then return 0 end

	table.sort( maniacs, function( a, b ) return a < b end )

	return math.max( 0, 1024 - maniacs[1] ) / 1024
end

net.Receive( "LegacyEventSync", function()
	if net.ReadString() == "dbd" then
		if net.ReadBool() then
			LegacyEvents.StartDBD()
		else
			LegacyEvents.StopDBD()
		end
	end
end )

net.Receive( "ManiacSync", function()
	local ply = net.ReadPlayer()

	if net.ReadBool() then
		ply.dbdmaniac = true
	else
		for i, pl in ipairs( player.GetAll() ) do
			pl.dbdmaniac = nil
		end
	end
end )

end