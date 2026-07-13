local FrameTime = FrameTime
local Lerp = Lerp

SWEP.PrintName      = "Physhing Rod"
SWEP.Author         = "Flarky"
SWEP.Instructions   = "Fishing Simulator 2027"

SWEP.Spawnable = false

SWEP.ViewModel  = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""

SWEP.Primary.ClipSize       = -1
SWEP.Primary.DefaultClip    = -1
SWEP.Primary.Automatic      = false
SWEP.Primary.Ammo           = ""

SWEP.Secondary.ClipSize     = -1
SWEP.Secondary.DefaultClip  = -1
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = ""

SWEP.UseIndependentModel    = false
SWEP.HoldType               = "slam"

SWEP.ShootSound = "Physhing.Shoot"
SWEP.ReelShotSound = "Physhing.ReelShot"

sound.Add({
    name = "Physhing.Shoot",
    channel = CHAN_WEAPON,
    level = 70,
    sound = "weapons/tripwire/ropeshoot.wav"
})

sound.Add({
    name = "Physhing.NoFocus",
    channel = CHAN_WEAPON,
    level = 60,
    volume = 0.3,
    sound = {
        "physics/wood/wood_crate_impact_soft1.wav",
        "physics/wood/wood_crate_impact_soft2.wav",
        "physics/wood/wood_crate_impact_soft3.wav"
        -- "physics/wood/wood_solid_impact_soft1.wav",
        -- "physics/wood/wood_solid_impact_soft2.wav",
        -- "physics/wood/wood_solid_impact_soft3.wav",
        -- "physics/wood/wood_furniture_impact_soft1.wav",
        -- "physics/wood/wood_furniture_impact_soft2.wav",
        -- "physics/wood/wood_furniture_impact_soft3.wav"
    }
})

sound.Add({
    name = "Physhing.Focus",
    channel = CHAN_WEAPON,
    level = 60,
    volume = 0.2,
    pitch = {60, 80},
    sound = {
        "physics/wood/wood_strain6.wav",
        "physics/wood/wood_strain7.wav",
        "physics/wood/wood_strain8.wav"
    },
})

sound.Add({
    name = "Physhing.ReelShot",
    channel = CHAN_WEAPON,
    level = 70,
    volume = 0.3,
    pitch = 255,
    sound = "physics/metal/metal_grenade_impact_hard1.wav"
})


hook.Add( "UpdateAnimation", "Physhing", function( ply )
    local weapon = ply:GetActiveWeapon()
    if not IsValid( weapon )
        or weapon.Base ~= "physhing_rod"
    then return end

    local owner = weapon:GetOwner()
    if owner ~= ply then return end

    weapon:UpdateAnimation( ply )
end )

hook.Add( "StartCommand", "Physhing", function( ply, cmd )
    local weapon = ply:GetActiveWeapon()
    if not IsValid( weapon )
        or weapon.Base ~= "physhing_rod"
    then return end

    local owner = weapon:GetOwner()
    if owner ~= ply then return end

    weapon:StartCommand( ply, cmd )
end )

hook.Add( "SetupMove", "Physhing", function( ply, mv, cmd )
    local weapon = ply:GetActiveWeapon()
    if not IsValid( weapon )
        or weapon.Base ~= "physhing_rod"
    then return end

    local owner = weapon:GetOwner()
    if owner ~= ply then return end

    weapon:SetupMove( ply, mv, cmd )
end )


function SWEP:SetupDataTables()
    self:NetworkVar( "Float", "PosePitch" )
    self:NetworkVar( "Float", "PosePitchTarget" )
    self:NetworkVar( "Float", "PoseYaw" )
    self:NetworkVar( "Float", "PoseYawTarget" )
    self:NetworkVar( "Float", "NextPoseDecayTime" )
end

function SWEP:Initialize()
    self.m_fFOVDecreaseFraction = 0.0
    self.m_fFOVDecrease         = 0.0
    self.m_fFOVDecreaseFrom     = 0.0
    self.m_fFOVDecreaseTo       = 0.0

    self.m_fPosePitchVelocity   = 0.0
    self.m_fPoseYawVelocity     = 0.0

    self.m_fCastFraction    = 0.0
    self.m_fCastForce       = 0.0

    self.m_fReelSpeed           = 1.0
    self.m_fReelStepDelay       = 0.3
    self.m_fNextReelStepTime    = 0.0
    self.m_fNextReelTime        = 0.0

    self.m_sndShoot = CreateSound(self, self.ShootSound)

    self:SetHoldType(self.HoldType)

    -- self.m_bInitialized = true
end

function SWEP:OnReloaded()

end

function SWEP:PrimaryAttack()
    if not self.m_bFocused then
        self:OnCastStartFailed()
        return
    end
    if self.m_bCasting then return end

    self:StartCast()
end

function SWEP:SecondaryAttack()
    if self.m_bFocused then return end

    self:StartFocus()
end

function SWEP:Reload()
    if not self:CanReel()
        or not self:GetOwner():KeyPressed(IN_RELOAD) -- To run once when +reload pressed
    then return end

    if not self.m_bFocused then
        self:OnReelStartFailed()
        return
    end
    if self.m_bReeling then return end

    self.m_bReeling = true
    self:OnReelStarted()
end

function SWEP:Holster()
    if SERVER then
        self.eo:Remove()
    end

    return true
end

function SWEP:Think()
    local owner = self:GetOwner()

    if self.m_fFOVDecreaseFraction < 1.0 then
        local step = (1 / 0.6) * FrameTime()
        local fraction = math.min( 1.0, self.m_fFOVDecreaseFraction + step )

        self.m_fFOVDecreaseFraction = fraction
        self.m_fFOVDecrease         = Lerp( math.ease.InOutCubic( fraction ), self.m_fFOVDecreaseFrom, self.m_fFOVDecreaseTo )
    end

    local yawCurrent, yawTarget = self:GetPoseYaw(), self:GetPoseYawTarget()
    if not math.IsNearlyEqual( yawCurrent, yawTarget, 1e-2 ) then
        local yaw, velocity = math.SmoothDamp( yawCurrent, yawTarget, self.m_fPoseYawVelocity or 0.0, 0.3 )

        self:SetPoseYaw( yaw )
        self.m_fPoseYawVelocity = velocity
    end

    local pitchCurrent, pitchTarget = self:GetPosePitch(), self:GetPosePitchTarget()
    if not math.IsNearlyEqual( pitchCurrent, pitchTarget, 1e-2 ) then
        local pitch, velocity = math.SmoothDamp( pitchCurrent, pitchTarget, self.m_fPosePitchVelocity or 0.0, 0.3 )

        self:SetPosePitch( pitch )
        self.m_fPosePitchVelocity = velocity
    end


    if self.m_bFocused then
        if not owner:KeyDown( IN_ATTACK2 ) then
            self:FinishFocus()
        else

        end
    end

    if self.m_bCasting then
        if not self.m_bFocused then
            self.m_bCasting = false
            self:OnCastFailed()
        else
            if not owner:KeyDown(IN_ATTACK) then
                self:FinishCast()
            else
                self:ThinkCasting()
            end
        end
    end

    if self.m_bReeling then
        if not self.m_bFocused then
            self.m_bReeling = false
            self:OnReelFinished()
        else
            if not owner:KeyDown(IN_RELOAD) then
                self.m_bReeling = false
                self:OnReelFinished()
            else
                self:ThinkReeling()
            end
        end
    end
end

function SWEP:TranslateFOV( fov )
    return fov - self.m_fFOVDecrease
end

function SWEP:StartCommand( ply, cmd )
    if self.m_bFocused then
        local dmx = cmd:GetMouseX() * FrameTime()
        local dmy = cmd:GetMouseY() * FrameTime()
        local dmxChanged = dmx ~= 0
        local dmyChanged = dmy ~= 0

        if dmxChanged or dmyChanged then
            -- self:SetNextPoseDecayTime( CurTime() + 0.3 )

            if dmxChanged then
                self:SetPoseYawTarget( math.Clamp( self:GetPoseYawTarget() - dmx, -50, 50 ) )
            end

            if dmyChanged then
                self:SetPosePitchTarget( math.Clamp( self:GetPosePitchTarget() + dmy, -50, 50 ) )
            end
        end

        cmd:SetViewAngles( self.m_aFocusAngle + Angle( self:GetPosePitch() * 0.3, self:GetPoseYaw() * 0.3, 0.0 ) )

        if cmd:KeyDown(IN_SPEED) then
            local step = 0.1 * FrameTime()

            self.m_fReelSpeed = math.min( 1.0, self.m_fReelSpeed + step )
        end

        if cmd:KeyDown(IN_DUCK) then
            local step = 0.1 * FrameTime()

            self.m_fReelSpeed = math.max( 0.1, self.m_fReelSpeed - step )
        end

        cmd:RemoveKey(IN_DUCK)
    end
end

function SWEP:SetupMove( ply, mv, cmd )
    local owner = self:GetOwner()
    if ply ~= owner then return end

    if self.m_bFocused then
        mv:SetMaxClientSpeed( mv:GetMaxClientSpeed() * 0.3 )
    end
end

function SWEP:UpdateAnimation( ply )
    ply:SetPoseParameter( "aim_yaw",    self:GetPoseYaw() )
    ply:SetPoseParameter( "aim_pitch",  self:GetPosePitch() )
end


function SWEP:OnActionFailed()
    self:GetOwner():AnimRestartGestureNetworked( GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_CROSSBOW, true )
end


--[[
        Focus
--]]
function SWEP:SetFocusCooldown(time)
    self:SetNextSecondaryFire( CurTime() + time )
end

function SWEP:StartFocus()
    self.m_bFocused = true
    self:OnFocusStarted()
end

function SWEP:FinishFocus()
    self.m_bFocused = false
    self:OnFocusFinished()
end

function SWEP:ThinkFocus()

end

function SWEP:OnFocusStarted()
    self.m_fFOVDecreaseFrom = 0.0
    self.m_fFOVDecreaseTo   = 10.0
    self.m_fFOVDecreaseFraction = 0.0

    local angle = self:GetOwner():EyeAngles()

    self.m_aFocusAngle = angle
    -- self.m_fPitch   = angle.pitch
    -- self.m_fYaw     = angle.yaw % 45

    self:SetHoldType("melee2")
    -- self:EmitSound("Physhing.Focus")
end

function SWEP:OnFocusFinished()
    self.m_fFOVDecreaseFrom = self.m_fFOVDecrease
    self.m_fFOVDecreaseTo   = 0.0
    self.m_fFOVDecreaseFraction = 0.0

    self:SetHoldType( self.HoldType )

    self:SetPoseYawTarget( 0.0 )
    self:SetPosePitchTarget( 0.0 )

    self:SetFocusCooldown( 0.3 )
end


--[[
        Cast
--]]
function SWEP:SetCastCooldown(time)
    self:SetNextPrimaryFire( CurTime() + time )
end

function SWEP:StartCast()
    self.m_bCasting = true
    self:OnCastStarted()
end

function SWEP:FinishCast()
    self.m_bCasting = false
    self:OnCastFinished()
end

function SWEP:ThinkCasting()
    if self.m_fCastFraction < 1.0 then
        local step           = 0.3 * FrameTime()
        local fraction       = math.min(1.0, self.m_fCastFraction + step)

        self.m_fCastFraction = fraction
        self.m_fCastForce    = Lerp(math.ease.InOutSine(fraction), 0.0, 1.0)
    end
end

function SWEP:OnCastStartFailed()
    self:OnActionFailed()

    self:EmitSound("Physhing.NoFocus")

    self:SetCastCooldown( 1.0 )
end

function SWEP:OnCastFailed()
    self:OnActionFailed()

    self:EmitSound("physics/cardboard/cardboard_box_impact_bullet1.wav")

    self.m_fCastFraction = 0.0
    self.m_fCastForce    = 0.0
end

function SWEP:OnCastStarted()
    self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_SHOTGUN, true)
    self:GetOwner():SetLayerDuration(GESTURE_SLOT_ATTACK_AND_RELOAD, 3)
end

function SWEP:OnCastFinished()
    -- self:SetHoldType(self.HoldType)

    self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2, true)
    self:GetOwner():SetLayerDuration(GESTURE_SLOT_ATTACK_AND_RELOAD, 0.8)

    self.m_sndShoot:Play()
    self.m_sndShoot:FadeOut(1.2)

    self.m_fCastFraction = 0.0
    self.m_fCastForce    = 0.0

    self:SetCastCooldown( 0.3 )
end


--[[
        Reel
--]]
function SWEP:SetReelCooldown( time )
    self.m_fNextReelTime = CurTime() + time
end

function SWEP:CanReel()
    if self.m_fNextReelTime > CurTime() then return false end

    return true
end

function SWEP:ThinkReeling()
    if self.m_fNextReelStepTime < CurTime() then
        self:EmitSound("Physhing.ReelShot")

        self.m_fNextReelStepTime = CurTime() + self.m_fReelStepDelay * (1.0 - self.m_fReelSpeed)
    end
end

function SWEP:OnReelStartFailed()
    self:OnActionFailed()

    self:EmitSound("Physhing.NoFocus")

    self:SetReelCooldown( 1.0 )
end

function SWEP:OnReelStarted()

end

function SWEP:OnReelFinished()

end