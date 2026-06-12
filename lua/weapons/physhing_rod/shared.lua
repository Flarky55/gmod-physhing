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


sound.Add({
    name = "Physhing.Shoot",
    channel = CHAN_WEAPON,
    level = 70,
    sound = ")weapons/tripwire/ropeshoot.wav"
})


function SWEP:Initialize()
    self.m_fCastFraction = 0.0
    self.m_fCastForce    = 0.0

    self.m_fReelStep     = 1
    self.m_fReelDelay    = 0.3
    self.m_fNextReelTime = 0

    self.m_sndShoot = CreateSound(self, "Physhing.Shoot")

    self:SetHoldType(self.HoldType)

    -- hook.Add("StartCommand", self, self.StartCommand)

    -- self.m_bInitialized = true
end

function SWEP:PrimaryAttack()
    if self.m_bCasting then return end

    self.m_bCasting = true
    self:OnCastStarted()
end

function SWEP:SecondaryAttack()
    if self.m_bFocused then return end

    self.m_bFocused = true
end

function SWEP:Reload()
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

    if self.m_bFocused then
        if not owner:KeyDown(IN_ATTACK2) then
            self.m_bFocused = false
            return
        end

        if owner:KeyDown(IN_JUMP) then

        end
    end

    if self.m_bCasting then
        if not owner:KeyDown(IN_ATTACK) then
            self.m_bCasting = false
            self:OnCastFinished()
            return
        end

        if self.m_fCastFraction < 1.0 then
            local step           = 0.3 * FrameTime()
            local fraction       = math.min(1.0, self.m_fCastFraction + step)

            self.m_fCastFraction = fraction
            self.m_fCastForce    = Lerp(math.ease.InExpo(fraction), 0.0, 1.0)
        end
    end

    if self.m_bReeling then
        if self.m_fNextReelTime < CurTime() then
            self:EmitSound("physics/metal/metal_grenade_impact_hard1.wav", 50, 255)

            self.m_fNextReelTime = CurTime() + self.m_fReelDelay
        end

        if not owner:KeyDown(IN_RELOAD) then
            self.m_bReeling = false
            self:OnReelFinished()
            return
        end
    end
end

function SWEP:StartCommand(ply, cmd)
    local owner = self:GetOwner()
    if ply ~= owner then return end

    if self.m_bFocued then
        local mx, my = cmd:GetMouseX(), cmd:GetMouseY()
        print(mx, my)
    end
end

function SWEP:OnCastFinished()
    self:SetHoldType(self.HoldType)
    self:SendWeaponAnim(ACT_VM_PULLBACK)

    self.m_sndShoot:Play()
    self.m_sndShoot:FadeOut(1.2)

    if SERVER and false then
        local eo = ents.Create("prop_physics")
        eo:SetModel("models/props_interiors/pot01a.mdl")

        if self.UseIndependentModel then
            local pos = self:CalculateFishingLinePosition()
            eo:SetPos(pos)
        end

        eo:SetParent(self:GetOwner(), self:GetOwner():LookupAttachment("anim_attachment_S"))
        eo:Spawn()

        self.eo = eo

        local e = ents.Create("physhing_bobber_default")
        e:SetPos(self:GetPos())
        e:Spawn()

        -- local const = constraint.Elastic(
        --     e, eo,
        --     0, 0,
        --     vector_origin, vector_origin,
        --     6000, 1200, 0, "", 1
        -- )

        local const = constraint.Rope(
            e, eo,
            0, 0,
            vector_origin, vector_origin,
            50, nil, nil, 0.5,
            "cable/rope"
        )

        -- print(const)
    end


    self.m_fCastFraction = 0.0
    self.m_fCastForce    = 0.0
end

function SWEP:OnCastStarted()
    self:SetHoldType("melee2")
end


function SWEP:OnReelStarted()

end

function SWEP:OnReelFinished()

end
