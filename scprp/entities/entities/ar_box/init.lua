AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

function ENT:Initialize()
    self:SetModel("models/imperator/ar/box.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_NONE)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType( SIMPLE_USE )
    local phys = self:GetPhysicsObject()
    if phys:IsValid() then
        phys:Wake()
    end
    self:SetAngles(Angle(0,180,90))
end
--BREACH.ALPHA1GC = 0
function ENT:Think()
	if ( SERVER ) then
		self:NextThink( CurTime() )
        return true
	end
end

--BREACH.ALPHA1GC = 0
function ENT:Use(a,c)
    if a:GTeam() == TEAM_AR then
        local pickedplayers = {}
		local pick = 0
		for _, ply in RandomPairs(GetActivePlayers()) do
			if ply:GTeam() != TEAM_SPEC then continue end
			if ply.SpawnAsSupport == false then continue end
			if ply:GetPenaltyAmount() > 0 then continue end
			--if LevelRequiredForSupport[pickedsupport] and ply:GetNLevel() < LevelRequiredForSupport[pickedsupport] then continue end
			--if table.HasValue(SPAWNEDPLAYERSASSUPPORT, ply) and !ply:IsDonator() then continue end
			pickedplayers[#pickedplayers + 1] = ply
		end
		local ply = table.Random(pickedplayers)
		ply:SetupNormal()
		ply:ApplyRoleStats( BREACH_ROLES.AR.ar.roles[table.Random({1,1,1,1,2,3,3})] )
		--if !notp then
        self:Remove()
		ply:SetPos( self:GetPos() + (self:GetUp() * 71.8) )
    --    BREACH.ALPHA1GC = BREACH.ALPHA1GC + 1
    --    a:RXSENDNotify(L"l:gaus_box_pickup " .. 3 - BREACH.ALPHA1GC )
    --    if BREACH.ALPHA1GC >= 3 then
    --        a:RXSENDNotify(L"l:gaus_box_end")
    --        a:BreachGive("weapon_special_gaus")
    --    end

    end
end

