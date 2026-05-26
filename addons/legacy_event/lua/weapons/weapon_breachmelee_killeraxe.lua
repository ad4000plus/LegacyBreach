if CLIENT then
    SWEP.Category = "[NextOren] Melee"
    SWEP.PrintName = "Топор"
    SWEP.Slot = 1
    SWEP.ViewModelFOV = 95
    SWEP.UseHands = true
    SWEP.DrawSecondaryAmmo = false
    SWEP.DrawAmmo = false
    SWEP.InvIcon = Material("nextoren/gui/new_icons/axe.png")
    SWEP.BlurAmount = 0
end

SWEP.ViewModel = "models/weapons/breach_melee/v_fireaxe.mdl"
SWEP.WorldModel = "models/weapons/breach_melee/w_fireaxe.mdl"
SWEP.HoldType = "axe"
SWEP.ViewModelFlip = false
SWEP.ImpactDecal = "ManhackCut"
SWEP.Spawnable = true
SWEP.Base = "breach_melee_base"

SWEP.PrimaryAttackDelay = 1.8
SWEP.PrimaryAttackRange = 90
SWEP.PrimaryAttackImpactTime = 0.05
SWEP.PrimaryAttackDamageWindow = 0.06
SWEP.PrimaryDamage = 60
SWEP.PrimaryStamina = 20
SWEP.DamageForce = 4

SWEP.AttackPos = Vector(-2, 2, -12)
SWEP.AttackAng = Angle(8, -195, 0)

SWEP.Pos = Vector(-1, 3, 1)
SWEP.Ang = Angle(5, -182.5, 3)

SWEP.WalkAngle = Angle(8, -165, 0)

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:CreateWorldModel()
    if not self.WModel then
        self.WModel = ClientsideModel(self.WorldModel, RENDERGROUP_OPAQUE)
        self.WModel:SetNoDraw(true)
    end
    return self.WModel
end

function SWEP:DrawWorldModel()
    local wm = self:CreateWorldModel()
    local pl = self:GetOwner()
    if pl and pl:IsValid() then
        local bone = self.Owner:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then return end
        local pos, ang = self.Owner:GetBonePosition(bone)
        if bone then
            ang:RotateAroundAxis(ang:Right(), self.Ang.p)
            ang:RotateAroundAxis(ang:Forward(), self.Ang.y)
            ang:RotateAroundAxis(ang:Up(), self.Ang.r)
            wm:SetRenderOrigin(pos + ang:Right() * self.Pos.x + ang:Forward() * self.Pos.y + ang:Up() * self.Pos.z)
            wm:SetRenderAngles(ang)
            wm:DrawModel()
        end
    else
        self:SetRenderOrigin(nil)
        self:SetRenderAngles(nil)
        self:DrawModel()
    end
end

do
  SWEP.vmAngles = Angle(20, -12, 12)
  SWEP.vmOffset = Vector(6, -5, 0)
  SWEP.vmAnimSpeed = 4
  SWEP.vmAnimPercent = 0

  function SWEP:GetViewModelPosition(pos, ang)
      local delta = RealFrameTime() * self.vmAnimSpeed
      self.vmAnimPercent = math.Clamp((self.vmAnimPercent or 0) + delta, 0, 1)
      local t = math.Approach(self.vmAnimPercent, 1, delta)
      local rang = Angle(self.vmAngles.p * t, self.vmAngles.y * t, self.vmAngles.r * t)
      local rpos = Vector(self.vmOffset.x * t, self.vmOffset.y * t, self.vmOffset.z * t)
      ang:RotateAroundAxis(ang:Right(), rang.p)
      ang:RotateAroundAxis(ang:Up(), rang.y)
      ang:RotateAroundAxis(ang:Forward(), rang.r)
      pos = pos + ang:Right() * rpos.x + ang:Forward() * rpos.y + ang:Up() * rpos.z
      return pos, ang
  end
end

local traceData = { }
local bullet = { }
bullet.Damage = 0
bullet.Force = 0
bullet.Tracer = 0
bullet.Num = 1
bullet.Spread = Vector( 0, 0, 0 )

local noNormal = Vector( 1, 1, 1 )

function SWEP:IndividualThink()

  if ( IsFirstTimePredicted() ) then

    local CT = CurTime()
    local vm = self.Owner:GetViewModel()

    if ( self.Attacking && self.attackDamageTime && CT > self.attackDamageTime && CT < self.attackDamageTime + self.attackDamageTimeWindow ) then

      self.Owner:LagCompensation( true )

        local eyeAngles = self.Owner:EyeAngles()
        local forward = eyeAngles:Forward()
        traceData.start = self.Owner:GetShootPos()
        traceData.endpos = traceData.start + forward * self.attackRange

        traceData.mins = self.attackAABB[1]:Rotate( eyeAngles )
        traceData.maxs = self.attackAABB[2]:Rotate( eyeAngles )

        traceData.filter = self.Owner

        local trace = util.TraceHull( traceData )

      self.Owner:LagCompensation( false )

      self:EmitSound( "weapons/cwc_cbar/swingn" .. math.random( 1, 4 ) .. ".wav" )

      if ( trace.Hit ) then

        local effectData = EffectData()

          effectData:SetDamageType( DMG_SLASH )
          effectData:SetEntity( trace.Entity )
          effectData:SetHitBox( -1 )
          effectData:SetMagnitude( 4 )
          effectData:SetNormal( trace.HitNormal )
          effectData:SetOrigin( trace.HitPos )
          effectData:SetScale( 4 )
          effectData:SetStart( trace.HitNormal )
          effectData:SetSurfaceProp( trace.SurfaceProps )
          effectData:SetFlags( 3 )

        util.Effect( "melee_effects", effectData )

        local ent = trace.Entity

        if ( ent && ent:IsValid() ) then

          if ( ent:IsPlayer() ) then

            self:EmitSound( "weapons/cwc_cbar/nhit" .. math.random( 1, 8 ) .. ".wav", 110, 100, 1, CHAN_WEAPON )
            self:CreateBloodEffectPl( ent, trace )

          elseif ( ent:IsNPC() ) then

            self:EmitSound( "weapons/cwc_cbar/nhit" .. math.random( 1, 8 ) .. ".wav", 110, 100, 1, CHAN_WEAPON )
            self:CreateBloodEffectPl( ent, trace )

          elseif ( ent:GetClass() == "func_button" ) then

            ChangeSkinKeypad( self.Owner, ent, false )
            --ent:EmitSound( "KeycardUse1.ogg" )
            local MuzzleEffect = EffectData() -- AirboatMuzzleFlash
            MuzzleEffect:SetStart( ent:GetPos() )
            MuzzleEffect:SetOrigin( ent:GetPos() )
            MuzzleEffect:SetScale( math.Rand( 0, 1 ) )
            MuzzleEffect:SetMagnitude( math.Rand( 10, 15 ) )

            util.Effect( "HelicopterMegaBomb", MuzzleEffect )

            ent:EmitSound( "ambient/energy/spark"..math.random( 1, 5 )..".wav" )
            util.Decal( self.ButtonDecal, trace.HitPos + trace.HitNormal, trace.HitPos - trace.HitNormal )

          else

            if ( ent:GetClass() == "prop_ragdoll" ) then

              self:EmitSound( "weapons/cwc_cbar/nhit" .. math.random( 1, 8 ) .. ".wav", 110, 100, 1, CHAN_WEAPON )
              self:CreateBloodEffectPl( ent, trace )

            end

            if ( SERVER ) then

              local phys = ent:GetPhysicsObject()

              if ( phys && phys:IsValid() ) then

                phys:AddVelocity( forward * self.PushVelocity )

              end

            end

          end

          if ( SERVER ) then

            local forceDir = noNormal
            local forceMultiplier = 0

            if ( !ent:IsPlayer() && !ent:IsNPC() ) then

              forceDir = trace.HitNormal

            end

            local dmg

            if ( self:isBackstab( ent ) ) then

              if IsValid(ent) and ent:IsPlayer() then self.Owner:CompleteAchievement("backstab") end

              dmg = self.PrimaryDamage * math.random( 3, 4 )

            else

              dmg = self.PrimaryDamage * math.Rand( 1, 1.7 )

            end


            local damageInfo = DamageInfo()
            damageInfo:SetDamage( dmg )
            damageInfo:SetAttacker( self.Owner )
            damageInfo:SetDamageType( DMG_SLASH )
            damageInfo:SetInflictor( self )
            damageInfo:SetDamageForce( forward * self.DamageForce * forceDir )
            damageInfo:SetDamagePosition( trace.HitPos )

            if ent.DamageModifier then
              damageInfo:ScaleDamage(ent.DamageModifier)
            end

            if ent:IsPlayer() and ent:GTeam() == TEAM_SCP and ent:GetRoleName() == SCP096 then
              if !table.HasValue(ent:GetActiveWeapon().victims, self.Owner) and self.Owner:GTeam() != TEAM_DZ then
                table.insert( ent:GetActiveWeapon().victims, self.Owner )

                net.Start( "GetVictimsTable" )

                  net.WriteTable( ent:GetActiveWeapon().victims )

                net.Send( ent )

                if !ent:GetActiveWeapon().IsInRage and !ent:GetActiveWeapon().IsCrying then
                  ent:GetActiveWeapon():StartWatching()
                end
              end
            end

            ent:TakeDamageInfo( damageInfo )

          end

        else

          self:EmitSound( "weapons/cwc_cbar/wallheavy" .. math.random( 1, 3 ) .. ".wav" )

          if ( CLIENT ) then

            util.Decal( self.ImpactDecal, trace.HitPos + trace.HitNormal, trace.HitPos - trace.HitNormal )

          end

        end

        local oldRunSpeed, oldWalkSpeed = self.Owner:GetRunSpeed(), self.Owner:GetWalkSpeed()

        self.Owner:SetWalkSpeed( 100 )
        self.Owner:SetRunSpeed( 100 )

        timer.Simple( 1, function()
            if IsValid( self.Owner ) and self.Owner:Alive() then
                self.Owner:SetWalkSpeed( oldWalkSpeed )
                self.Owner:SetRunSpeed( oldRunSpeed )
            end
        end )

        self.Attacking = false

      end

    end

  end

end