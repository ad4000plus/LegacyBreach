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

local function GetTimeForSetup(n)
	return GetRoundTime() - n
end

local function GetTimeForSetup2(n)
	return GetRoundTime() - (GetRoundTime() - n)
end

function OpenSCP106Camera()
	ents.GetMapCreatedEntity(1904):Fire("use")

	timer.Simple(7.4, function()
		ents.GetMapCreatedEntity(2198):Fire("use")
	end)

end

function OpenSCPDoors()
	for k, v in pairs( ents.FindByClass( "func_door" ) ) do
		for k0, v0 in pairs( POS_DOOR ) do
			if ( v:GetPos() == v0 ) then
				v:Fire( "unlock" )
				v:Fire( "open" )
			end
		end
	end
	for k, v in pairs( ents.FindByClass( "func_button" ) ) do
		for k0, v0 in pairs( POS_BUTTON ) do
			if ( v:GetPos() == v0 ) then
				v:Fire( "use" )
			end
		end
	end
	for k, v in pairs( ents.FindByClass( "func_rot_button" ) ) do
		for k0, v0 in pairs( POS_ROT_BUTTON ) do
			if ( v:GetPos() == v0 ) then
				v:Fire( "use" )
			end
		end
	end
end

ROUNDS = {
	normal = {
		name = "Containment Breach",
		setup = function()
			CBG_COG_VECTOR = nil
			BroadcastLua("CBG_COG_VECTOR = Vector(0,0,0)")
			SetGlobalBool("EventRound", false)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			timer.Create("NewTG_SpanwTimer",80,1, function() 
				new_mog_intro_elevator_start()
			end)
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			BREACH.DonatorLim = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				["GRU"] = false,
				--["CBG"] = false,
			}
		end,
		init = function()
			timer.Simple(4, function()
				SpawnAllItems()
				O5_SPAWN_LOOT()
				AR_PRE_SPAWN()
				SCP1162_SPAWN()
				SCP079_SPAWN()
				CHAIR_SPAWN()
			end)

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()
			timer.Remove("PowerfulUIUSupportDelayed")
			BREACH.PowerfulUIUSupportDelayed = false
			OpenSCPDoors()
			timer.Simple(2, function()
				if istable(MAPS_CHANGESKINPROPSTABLE) then
					for _, prop in ipairs(MAPS_CHANGESKINPROPSTABLE) do
						if IsValid(prop) then prop:SetSkin(1) end
					end
				end
			end)
			timer.Create("Security_Doors", 35, 1, function()
				sound.Play("nextoren/others/button_unlocked.wav", Vector(-2463, 3592, 53))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(6217.42, -6575.99, 183))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(9983, -3292, 54.3))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(10457, -1370.58, 54.3))
				OpenSecDoors = true
			end)

			--[[
			if GetGlobalBool("BigRound", false) then
				timer.Create("AnnounceAboutDetonation", GetTimeForSetup(900), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/main_decont/decont_15_b.mp3")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_15min", color_white)
					end
				end)
			end]]

			local lzlockdowntime = GetTimeForSetup(60 * 7)
			local lzlockdowntheme = GetTimeForSetup(60 * 7 + 106)
			local announcetime = GetTimeForSetup(60 * 8)
			local scp173open = GetTimeForSetup(60 * 10)

			if IsBigRound() then
				lzlockdowntime = GetTimeForSetup(60 * 10 + 30)
				lzlockdowntheme = GetTimeForSetup(60 * 11 + 106)
				announcetime = GetTimeForSetup(60 * 12)
				scp173open = GetTimeForSetup(60 * 20)
			end

			local doors173 = ents.FindInBox(Vector(6446.740723, -3533.156494, 344.553131), Vector(6061.392578, -3381.314209, 81.957375))
			for i = 1, #doors173 do
				local door = doors173[i]
				if IsValid(door) and door:GetClass() == "func_door" then
					door:Fire("lock")
				end
			end

			timer.Create("SCP173Open", scp173open, 1, function()
				local doors = ents.FindInBox(Vector(6446.740723, -3533.156494, 344.553131), Vector(6061.392578, -3381.314209, 81.957375))
				for i = 1, #doors do
					local door = doors[i]
					if IsValid(door) and door:GetClass() == "func_door" then
						door:Fire("unlock")
						door:Fire("open")
					end
				end
			end)

			BroadcastLua("timer.Create(\"LZDecont\", "..lzlockdowntime..", 1, function() end)")
			timer.Create( "LZDecont", lzlockdowntime, 1, function()
				LZLockDown()
			end )

			for _, ent in ipairs(ents.FindByClass("livetablz")) do
				if IsValid(ent) then ent:SetDecontTimer(lzlockdowntime) end
			end

			if IsBigRound() then
				timer.Create("AnnounceAboutDetonation", GetTimeForSetup(900), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/main_decont/decont_15_b.mp3")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_15min", color_white)
					end
				end)
			end

			if IsBigRound() then
				timer.Create( "LZDecont_Anounce1", GetTimeForSetup(300), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/lhz_decont/decont_5_min.ogg")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						if v:GTeam() != TEAM_SPEC and v:IsLZ() then
							v:BrTip(0, "[Legacy Breach]", Color(255,0,0,240), "l:decont_5min", Color(255,255,255,240))
						end
					end
				end)
			end

			timer.Create( "LZDecont_Anounce2", announcetime, 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/lhz_decont/decont_1_min.ogg")
				--net.Broadcast()

				for i, v in pairs(player.GetAll()) do
					if v:GTeam() != TEAM_SPEC and v:IsLZ() then
						v:PlayMusic(BR_MUSIC_LIGHTZONE_DECONT)
						--v:SendLua("BREACH.Decontamination=true PickupActionSong()BREACH.Decontamination=false")
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,240), "l:decont_1min", Color(255,255,255,240))
					end
				end
			end)
			--PlayAnnouncer("rxsend_music/nukes/evacuation_"..math.random(1,6)..".ogg")

			timer.Create("AnnounceAboutDetonation2", GetTimeForSetup(600), 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/main_decont/decont_10_b.mp3")
				--net.Broadcast()
				for i, v in pairs(player.GetAll()) do
					v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_10min", color_white)
				end
			end)

			timer.Create("AnnounceAboutDetonation3", GetTimeForSetup(300), 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/main_decont/decont_5_b.mp3")
				--net.Broadcast()
				for i, v in pairs(player.GetAll()) do
					v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_5min", color_white)
				end
			end)

			if IsBigRound() then
				--timer.Create("NTFEnterTime", GetTimeForSetup(math.random(800, 840)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)

				timer.Create("NTFEnterTime2", GetTimeForSetup(math.random(650, 660)), 1, function()
					if !GetGlobalBool( "NukeTime", false ) then
						SupportSpawn()
					end
				end)

				timer.Create("NTFEnterTime3", GetTimeForSetup(math.random(480, 500)), 1, function()
					if !GetGlobalBool( "NukeTime", false ) then
						SupportSpawn()
					end
				end)
			else
				timer.Create("NTFEnterTime", GetTimeForSetup(math.random(580, 600)), 1, function()
					if !GetGlobalBool( "NukeTime", false ) then
						SupportSpawn()
					end
				end)

				--timer.Create("NTFEnterTime2", GetTimeForSetup(math.random(420, 450)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)				
			end
			local timetostart = 195 - 66
			timer.Create( "Evacuation", GetTimeForSetup(195), 1, function()
				Evacuation()
			end )
			timer.Create( "EvacuationWarhead", GetTimeForSetup(timetostart), 1, function()
				EvacuationWarhead()
			end )
			local r_time = 145
			if IsBigRound() then
				r_time = GetTimeForSetup(60 * 14)
			else
				r_time = GetTimeForSetup(60 * 10)
			end

			timer.Create("FullContainmentOutBreak", r_time, 1, function()
				SCPLockDownHasStarted = true

				local doors682 = ents.FindInBox(Vector(2570.000000, 3006.000000, -334.000000), Vector(2570.000000, 3100.000000, -331.250000))
				for i = 1, #doors682 do
					local door = doors682[i]
					if IsValid(door) and door:GetClass() == "func_door" then
						door:Fire("open")
					end
				end

				--ents.GetMapCreatedEntity(4974):Fire('open')

				--OpenSCP106Camera()

				for i, v in pairs(player.GetAll()) do
					if !v.GTeam or v:GTeam() != TEAM_SCP then continue end
					if v.GetRoleName and v:GetRoleName() == "SCP062DE" and #v:GetWeapons() == 0 then
						v:BreachGive("cw_kk_ins2_doi_k98k")
						break
					end
				end
				for i, v in pairs(ents.FindByModel("models/noundation/doors/860_door.mdl")) do v:Fire("use") end
				for i, v in pairs(ents.FindInBox(Vector(2679.069336, 1976.072876, 368.106079), Vector(2333.408691, 1436.376221, -17.681280))) do
					if IsValid(v) and v:GetClass() == "func_door" then
						v:Fire("Unlock")
						v:Fire("Open")
					end
				end
				local new_scp_doors = {
					Vector(8413.53125, 1153.5559082031, 1.2612457275391),
					Vector(6999.3671875, 2526.9614257813, 0.03125),
					Vector(6571.0922851563, 2354.5971679688, 0.03125),
					Vector(5007.53125, 3558.1787109375, 0.03125),
					Vector(4310.0786132813, 2364.3271484375, 1.2612476348877),
					Vector(6062.5107421875, 1366.46875, 1.2612457275391),
					Vector(5670.7587890625, -670.53125, 1.2612457275391),
					Vector(2410.2827148438, 1853.2991943359, 1.6685428619385),
					Vector(2542.2839355469, 1727.4678955078, 1.2612495422363),
				}
				for k, v in pairs(new_scp_doors) do 
					for v, v in pairs(ents.FindInSphere(v,100)) do 
						if v:GetClass() == "func_door" then
							v:Fire('Unlock') v:Fire('open') 
						end
					end
				end
				for i, v in pairs(BUTTONS) do
					if v.LockDownOpen == true then
						for _, door in pairs(ents.FindInSphere(v.pos, 40)) do
							if IsValid(door) and door:GetClass() == "func_door" then
								door:Fire( "Unlock" )
								door:Fire( "Open" )
							end
						end
					end
				end
				for _, door049 in pairs(ents.FindInSphere(Vector(7565.8999023438, -272.04998779297, 55.389999389648), 10)) do
					if IsValid(door049) and door049:GetClass() == "prop_dynamic" then door049:Remove() end
				end
			end)
		end,
		postround = function()
			makeMVPScore()

		end,
		endcheck = function()
			if #GetActivePlayers() < 2 then return end	
			endround = false
			local ds = gteams.NumPlayers(TEAM_CLASSD)
			local mtfs = gteams.NumPlayers(TEAM_GUARD)
			local res = gteams.NumPlayers(TEAM_SCI)
			local scps = gteams.NumPlayers(TEAM_SCP)
			local chaos = gteams.NumPlayers(TEAM_CHAOS)
			local all = #GetAlivePlayers()		
			why = "idk man"
		end,
	},
	ww2tdm = {
		name = "WW2TDM",
		setup = function()
			SetGlobalBool("EventRound", true)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			SetupWW2(#GetActivePlayers())
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			BREACH.ALPHA1GC = 0
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			
			local usa = gteams.NumPlayers(TEAM_AMERICA)
			local nazi = gteams.NumPlayers(TEAM_NAZI)
			if usa == 0 then
				Breach_EndRound("Победа сил Рейха")
				--makeMVPScore()
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
					v:CompleteAchievement("nazi")
				end
			elseif nazi == 0 then
				Breach_EndRound("Победа сил США")
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
				for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
					v:CompleteAchievement("usa")
				end
			end

			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	},
	hl2tdm = {
		name = "HL2TDM",
		setup = function()
			SetGlobalBool("EventRound", true)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			Setuphl2(#GetActivePlayers())
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			
			local gf = gteams.NumPlayers(TEAM_RESISTANCE)
			local com = gteams.NumPlayers(TEAM_COMBINE)
			if gf == 0 then
				Breach_EndRound("Победа сил Альянса")
				for k,v in pairs(gteams.GetPlayers(TEAM_COMBINE)) do
					v:CompleteAchievement("combine")
				end
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
			elseif com == 0 then
				Breach_EndRound("Победа сил Сопротивления")
				for k,v in pairs(gteams.GetPlayers(TEAM_RESISTANCE)) do
					v:CompleteAchievement("gf")
				end
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
			end
			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	},
	ny_event = {
		name = "HNE_EVENT",
		setup = function()
			SetGlobalBool("EventRound", true)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			Setupny(#GetActivePlayers())
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			
			local gf = gteams.NumPlayers(TEAM_XMAS_VRAG)
			local com = gteams.NumPlayers(TEAM_XMAS_FRIEND)
			if gf == 0 then
				Breach_EndRound("Победа сил Нового Года")
				for k,v in pairs(gteams.GetPlayers(TEAM_XMAS_FRIEND)) do
					--v:CompleteAchievement("combine")
					if v:GetPData( "event_xmas_tvar" ) != nil then
                	    v:SetPData( "event_xmas_tvar", v:GetPData( "event_xmas_tvar" ) + 1 )
                	else
                	    v:SetPData( "event_xmas_tvar", 1 )
                	end
                	v:SetNWInt("event_xmas_tvar", v:GetPData( "event_xmas_tvar" ))
				end
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
			elseif com == 0 then
				Breach_EndRound("НОВОГОДНЯЯ ТВАРЬ ИСПОРТИЛА ПРАЗДНИК!!!")
				for k,v in pairs(gteams.GetPlayers(TEAM_XMAS_VRAG)) do
					--v:CompleteAchievement("gf")
				end
				local topPlayer, frags = GetTopFragger()
				topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
			end
			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	},
	furry_event = {
		name = "Furry_Event",
		setup = function()
			SetGlobalBool("EventRound", true)
			SetGlobalBool("FurryRound", true)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("NextFurry", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			Setupfurry(#GetActivePlayers())
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = true
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			
			local furry = gteams.NumPlayers(TEAM_FURRY)
			local antifurry = gteams.NumPlayers(TEAM_ANTIFURRY)
			if antifurry == 0 then
				Breach_EndRound("Фурри поработили мир")
				--for k,v in pairs(gteams.GetPlayers(TEAM_XMAS_FRIEND)) do
				--	--v:CompleteAchievement("combine")
				--	--if v:GetPData( "event_xmas_tvar" ) != nil then
                --	--    v:SetPData( "event_xmas_tvar", v:GetPData( "event_xmas_tvar" ) + 1 )
                --	--else
                --	--    v:SetPData( "event_xmas_tvar", 1 )
                --	--end
                --	--v:SetNWInt("event_xmas_tvar", v:GetPData( "event_xmas_tvar" ))
				--end
				--local topPlayer, frags = GetTopFragger()
				--topPlayer:AddToStatistics("Чемпион", 500)
				--makeMVPScore()
			end
			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	},
	normalevent = {
		name = "Containment Breach",
		setup = function()
			CBG_COG_VECTOR = nil
			BroadcastLua("CBG_COG_VECTOR = Vector(0,0,0)")
			SetGlobalBool("EventRound", false)
			SetGlobalBool("NewEventRound", true)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			SetupPlayers( GetRoleTable( #GetActivePlayers() ) )

			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			BREACH.DonatorLim = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
				--["CBG"] = false,
			}
		end,
		init = function()
			timer.Simple(4, function()
				SpawnAllItems()
				O5_SPAWN_LOOT()
				AR_PRE_SPAWN()
				SCP1162_SPAWN()
				SCP079_SPAWN()
				CHAIR_SPAWN()
			end)

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()
			timer.Remove("PowerfulUIUSupportDelayed")
			BREACH.PowerfulUIUSupportDelayed = false
			OpenSCPDoors()
			timer.Simple(2, function()
				if istable(MAPS_CHANGESKINPROPSTABLE) then
					for _, prop in ipairs(MAPS_CHANGESKINPROPSTABLE) do
						if IsValid(prop) then prop:SetSkin(1) end
					end
				end
			end)
			timer.Create("Security_Doors", 35, 1, function()
				sound.Play("nextoren/others/button_unlocked.wav", Vector(-2463, 3592, 53))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(6217.42, -6575.99, 183))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(9983, -3292, 54.3))
				sound.Play("nextoren/others/button_unlocked.wav", Vector(10457, -1370.58, 54.3))
				OpenSecDoors = true
			end)

			--[[
			if GetGlobalBool("BigRound", false) then
				timer.Create("AnnounceAboutDetonation", GetTimeForSetup(900), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/main_decont/decont_15_b.mp3")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_15min", color_white)
					end
				end)
			end]]

			local lzlockdowntime = GetTimeForSetup(60 * 7)
			local lzlockdowntheme = GetTimeForSetup(60 * 7 + 106)
			local announcetime = GetTimeForSetup(60 * 8)
			local scp173open = GetTimeForSetup(60 * 10)

			if IsBigRound() then
				lzlockdowntime = GetTimeForSetup(60 * 10 + 30)
				lzlockdowntheme = GetTimeForSetup(60 * 11 + 106)
				announcetime = GetTimeForSetup(60 * 12)
				scp173open = GetTimeForSetup(60 * 20)
			end

			local doors173 = ents.FindInBox(Vector(6446.740723, -3533.156494, 344.553131), Vector(6061.392578, -3381.314209, 81.957375))
			for i = 1, #doors173 do
				local door = doors173[i]
				if IsValid(door) and door:GetClass() == "func_door" then
					door:Fire("lock")
				end
			end

			timer.Create("SCP173Open", scp173open, 1, function()
				local doors = ents.FindInBox(Vector(6446.740723, -3533.156494, 344.553131), Vector(6061.392578, -3381.314209, 81.957375))
				for i = 1, #doors do
					local door = doors[i]
					if IsValid(door) and door:GetClass() == "func_door" then
						door:Fire("unlock")
						door:Fire("open")
					end
				end
			end)

			BroadcastLua("timer.Create(\"LZDecont\", "..lzlockdowntime..", 1, function() end)")
			timer.Create( "LZDecont", lzlockdowntime, 1, function()
				LZLockDown()
			end )

			for _, ent in ipairs(ents.FindByClass("livetablz")) do
				if IsValid(ent) then ent:SetDecontTimer(lzlockdowntime) end
			end

			if IsBigRound() then
				timer.Create("AnnounceAboutDetonation", GetTimeForSetup(900), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/main_decont/decont_15_b.mp3")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_15min", color_white)
					end
				end)
			end

			if IsBigRound() then
				timer.Create( "LZDecont_Anounce1", GetTimeForSetup(300), 1, function()
					--net.Start("ForcePlaySound")
					PlayAnnouncer("nextoren/round_sounds/lhz_decont/decont_5_min.ogg")
					--net.Broadcast()
					for i, v in pairs(player.GetAll()) do
						if v:GTeam() != TEAM_SPEC and v:IsLZ() then
							v:BrTip(0, "[Legacy Breach]", Color(255,0,0,240), "l:decont_5min", Color(255,255,255,240))
						end
					end
				end)
			end

			timer.Create( "LZDecont_Anounce2", announcetime, 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/lhz_decont/decont_1_min.ogg")
				--net.Broadcast()

				for i, v in pairs(player.GetAll()) do
					if v:GTeam() != TEAM_SPEC and v:IsLZ() then
						v:PlayMusic(BR_MUSIC_LIGHTZONE_DECONT)
						--v:SendLua("BREACH.Decontamination=true PickupActionSong()BREACH.Decontamination=false")
						v:BrTip(0, "[Legacy Breach]", Color(255,0,0,240), "l:decont_1min", Color(255,255,255,240))
					end
				end
			end)
			--PlayAnnouncer("rxsend_music/nukes/evacuation_"..math.random(1,6)..".ogg")

			timer.Create("AnnounceAboutDetonation2", GetTimeForSetup(600), 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/main_decont/decont_10_b.mp3")
				--net.Broadcast()
				for i, v in pairs(player.GetAll()) do
					v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_10min", color_white)
				end
			end)

			timer.Create("AnnounceAboutDetonation3", GetTimeForSetup(300), 1, function()
				--net.Start("ForcePlaySound")
				PlayAnnouncer("nextoren/round_sounds/main_decont/decont_5_b.mp3")
				--net.Broadcast()
				for i, v in pairs(player.GetAll()) do
					v:BrTip(0, "[Legacy Breach]", Color(255,0,0,200), "l:evac_5min", color_white)
				end
			end)

			if IsBigRound() then
				--timer.Create("NTFEnterTime", GetTimeForSetup(math.random(800, 840)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)
				--timer.Create("NTFEnterTime2", GetTimeForSetup(math.random(650, 660)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)

				--timer.Create("NTFEnterTime3", GetTimeForSetup(math.random(480, 500)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)
			else
				--timer.Create("NTFEnterTime", GetTimeForSetup(math.random(580, 600)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)

				--timer.Create("NTFEnterTime2", GetTimeForSetup(math.random(420, 450)), 1, function()
				--	if !GetGlobalBool( "NukeTime", false ) then
				--		SupportSpawn()
				--	end
				--end)				
			end
			
			local timetostart = 195 - 66
			timer.Create( "Evacuation", GetTimeForSetup(195), 1, function()
				Evacuation()
			end )
			timer.Create( "EvacuationWarhead", GetTimeForSetup(timetostart), 1, function()
				EvacuationWarhead()
			end )
			local r_time = 145
			if IsBigRound() then
				r_time = GetTimeForSetup(60 * 14)
			else
				r_time = GetTimeForSetup(60 * 10)
			end

			timer.Create("FullContainmentOutBreak", r_time, 1, function()
				SCPLockDownHasStarted = true

				local doors682 = ents.FindInBox(Vector(2570.000000, 3006.000000, -334.000000), Vector(2570.000000, 3100.000000, -331.250000))
				for i = 1, #doors682 do
					local door = doors682[i]
					if IsValid(door) and door:GetClass() == "func_door" then
						door:Fire("open")
					end
				end

				--ents.GetMapCreatedEntity(4974):Fire('open')

				--OpenSCP106Camera()

				for i, v in pairs(player.GetAll()) do
					if !v.GTeam or v:GTeam() != TEAM_SCP then continue end
					if v.GetRoleName and v:GetRoleName() == "SCP062DE" and #v:GetWeapons() == 0 then
						v:BreachGive("cw_kk_ins2_doi_k98k")
						break
					end
				end
				for i, v in pairs(ents.FindByModel("models/noundation/doors/860_door.mdl")) do v:Fire("use") end
				for i, v in pairs(ents.FindInBox(Vector(2679.069336, 1976.072876, 368.106079), Vector(2333.408691, 1436.376221, -17.681280))) do
					if IsValid(v) and v:GetClass() == "func_door" then
						v:Fire("Unlock")
						v:Fire("Open")
					end
				end
				for i, v in pairs(ents.FindByName('scp_door_new_*')) do v:Fire('Unlock') v:Fire('open') end
				for i, v in pairs(BUTTONS) do
					if v.LockDownOpen == true then
						for _, door in pairs(ents.FindInSphere(v.pos, 40)) do
							if IsValid(door) and door:GetClass() == "func_door" then
								door:Fire( "Unlock" )
								door:Fire( "Open" )
							end
						end
					end
				end
				for _, door049 in pairs(ents.FindInSphere(Vector(7565.8999023438, -272.04998779297, 55.389999389648), 10)) do
					if IsValid(door049) and door049:GetClass() == "prop_dynamic" then door049:Remove() end
				end
			end)
		end,
		postround = function()
			makeMVPScore()

		end,
		endcheck = function()
			if #GetActivePlayers() < 2 then return end	
			endround = false
			local ds = gteams.NumPlayers(TEAM_CLASSD)
			local mtfs = gteams.NumPlayers(TEAM_GUARD)
			local res = gteams.NumPlayers(TEAM_SCI)
			local scps = gteams.NumPlayers(TEAM_SCP)
			local chaos = gteams.NumPlayers(TEAM_CHAOS)
			local all = #GetAlivePlayers()		
			why = "idk man"
		end,
	},
	event = {
		name = "event",
		setup = function()
			SetGlobalBool("EventRound", false)
			SetGlobalBool("NewEventRound", true)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			Setupevent(#GetActivePlayers())
			SetGlobalString("gru_objective", nil)
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			if true then
				
			end
			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	},
	uiugoc = {
		name = "uiugoc",
		setup = function()
			SetGlobalBool("EventRound", true)
			SetGlobalBool("NewEventRound", false)
			SetGlobalBool("FurryRound", false)
			MAPBUTTONS = table.Copy(BUTTONS)
			SPAWN_SCP_RANDOM_COPY = table.Copy(SPAWN_SCP_RANDOM)
			Setupuiugoc(#GetActivePlayers())
			SetGlobalString("gru_objective", nil)
			--SetupPlayers( GetRoleTable( #GetActivePlayers() ) )
			--timer.Simple(3, function()
			--	StartSpecialRoleVote()
			--end)
			--UIUSelectTargets()
			disableNTF = false
			disablesupport = false
			OpenSecDoors = nil
			SCPLockDownHasStarted = nil
			supcount = 0
			BREACH.InfectionStartedBy = NULL
			Monitors_Activated = 0
			BREACH.TempStats = {}
			MVPStats = {
				scpkill = {},
				headshot = {},
				kill = {},
				heal = {},
				damage = {},
			}
			timer.UnPause("EndRound_Timer")
			SPAWNEDPLAYERSASSUPPORT = {}
			SUPPORTTABLE = {
				["GOC"] = false,
				["FBI"] = false,
				["CHAOS"] = false,
				["NTF"] = false,
				["DZ"] = false,
				["COTSK"] = false,
				--["GRU"] = false,
			}
		end,
		init = function()

			SetGlobalBool("Evacuation_HUD", false)

			BREACH.RoundPrepareTime = 62
			BREACH.DropWeaponsOnDeath = true
			BREACH.PeopleCanEscape = true
			BREACH.DissolveBodies = false
			BREACH.KillRewardMultiply = 1
			BREACH.DeathRewardMultiply = 1
			SetGlobalBool("AliveCanSeeRoundTime", false)
			SetGlobalBool("NoCutScenes", false)
			SetGlobalBool("DisableMusic", false)
			BREACH.DisableBloodPools = false
			BREACH.DisableTeamKills = false
			BREACH.DisableElo = false
			SetGlobalBool("Breach_ScoreboardForAlive", false)
		end,
		roundstart = function()


		end,
		postround = function()
			--local usa = gteams.NumPlayers(TEAM_AMERICA)
			--local nazi = gteams.NumPlayers(TEAM_NAZI)
			--if usa < nazi then
			--	Breach_EndRound("Победа сил Рейха")
			makeMVPScore()
			--net.Start("New_SHAKYROUNDSTAT")	
			--	net.WriteString("Победила Единая Россия")
			--	net.WriteFloat(GetPostTime())
			--net.Broadcast()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_NAZI)) do
			--		v:CompleteAchievement("nazi")
			--	end
			--elseif usa > nazi then
			--	Breach_EndRound("Победа сил США")
			--	makeMVPScore()
			--	for k,v in pairs(gteams.GetPlayers(TEAM_AMERICA)) do
			--		v:CompleteAchievement("usa")
			--	end
			--else
				--Breach_EndRound("Победила Единая Россия")
				--makeMVPScore()
			--end

		end,
		endcheck = function()
			
			local ARENA = gteams.NumPlayers(TEAM_ARENA)
			if ARENA == 0 or ARENA == 1 then
				Breach_EndRound("Настоящий рыцарь победил")
				for k,v in pairs(gteams.GetPlayers(TEAM_ARENA)) do
					v:CompleteAchievement("uiugoc")
				end
			end
			--[[
			if scps == all then
				endround = true
				why = "there are only scps"
			elseif mtfs == all then
				endround = true
				why = "there are only mtfs"
			elseif res == all then
				endround = true
				why = "there are only researchers"
			elseif ds == all then
				endround = true
				why = "there are only class ds"
			elseif chaos == all then
				endround = true
				why = "there are only chaos insurgency members"
			elseif (mtfs + res) == all then
				endround = true
				why = "there are only mtfs and researchers"
			elseif (chaos + ds) == all then
				endround = true
				why = "there are only chaos insurgency members and class ds"
			end]]
		end,
	}
}