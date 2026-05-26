AddCSLuaFile()

ENT.Type = "anim"
ENT.PrintName = "Generator"
ENT.Author = "KUTARUM"
ENT.Spawnable = false

ENT.MaxCharge = 90

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "Charge" )

	self:SetCharge( 0 )
end

function ENT:Initialize()
	self:SetModel( "models/elan_shara/rooms/props/generator.mdl" )
	self:PhysicsInit( SOLID_VPHYSICS )
	self:SetMoveType( MOVETYPE_NONE )
	self:SetSolid( SOLID_VPHYSICS )

	if SERVER then
	    self:SetUseType( CONTINUOUS_USE )
	    local phys = self:GetPhysicsObject()
	    if phys:IsValid() then
	        phys:EnableMotion( false )
	    end
	end
end

local nfs = 0

function ENT:Use( activator, caller, useType, value )
	if self:GetCharge() >= self.MaxCharge or activator.dbdmaniac == true or GetGlobalInt( "DBDGensToStart" ) <= 0 then return end

	if CurTime() > nfs then
		self:EmitSound( "doors/default_locked.wav" )

		nfs = CurTime() + 1
	end

	self:SetCharge( math.min( self:GetCharge() + FrameTime(), self.MaxCharge ) )

	if self:GetCharge() >= self.MaxCharge then
		self:StopSound( "doors/default_locked.wav" )
		self:EmitSound( "buttons/blip1.wav" )

		SetGlobalInt( "DBDGensToStart", GetGlobalInt( "DBDGensToStart" ) - 1 )

		if GetGlobalInt( "DBDGensToStart" ) <= 0 then
			LegacyEvents.SpawnExit()
		else
			for i, ply in ipairs( player.GetAll() ) do
				ply:ChatPrint( "Генератор запущен! Осталось запустить: " .. GetGlobalInt( "DBDGensToStart" ) )
			end
		end
	end
end

function ENT:Think()
	self:NextThink( CurTime() + 1 )

	return true
end

if not CLIENT then return end

function draw.Circle( x, y, radius, seg )
	local cir = {}

	table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
	for i = 0, seg do
		local a = math.rad( ( i / seg ) * -360 )
		table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
	end

	local a = math.rad( 0 )
	table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )

	surface.DrawPoly( cir )
end

function ENT:Draw()
	self:DrawModel()

	if ( self:GetPos():Distance( EyePos() ) > 360 ) then return end

	local alpha = math.max( 1 - self:GetPos():Distance( EyePos() ) / 360, 0 )

	if ( self == LocalPlayer() ) then return end

	local pos = self:GetPos() + self:GetUp() * ( self:OBBMaxs().z + 25 )

	local angle = ( pos - EyePos() ):GetNormalized():Angle()
	angle = Angle( 0, angle.y, 0 )

	angle:RotateAroundAxis( angle:Up(), -90 )
	angle:RotateAroundAxis( angle:Forward(), 90 )

	local ratio = ( self:GetCharge() / self.MaxCharge )

	cam.Start3D2D( pos, angle, .125 )
		draw.NoTexture()
		surface.SetDrawColor( 100 - ( 100 * ratio ), 100 * ratio, 0, 100 * alpha )
		draw.Circle( 0, 0, 64, 360 )

		surface.DrawCircle( 0, 0, 64, Color( 255, 255, 255, 200 * alpha ) )

		draw.SimpleText( math.floor( ratio * 100 ) .. "%", "CloseCaption_Normal", 0, 0, Color( 255, 255, 255, 200 * alpha ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
	cam.End3D2D()
end