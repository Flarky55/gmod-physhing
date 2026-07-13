local IsNearlyEqual = math.IsNearlyEqual
local FrameTime = FrameTime

DEFINE_BASECLASS( "weapon_base_input" )

SWEP.PrintName      = "Physhing Rod 2"
SWEP.Author         = "Flarky"
SWEP.Instructions   = "Fishing Simulator 2027"

SWEP.Spawnable = true

SWEP.ViewModel  = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""

SWEP.UseIndependentModel = false
SWEP.HoldType       = "slam"
SWEP.HoldTypeFocus  = "melee2"


local function CalculateSmoothedValue( current, target )
    if current == target then return nil end
    if IsNearlyEqual( current, target, 1e-2 ) then return target end

    return Lerp( FrameTime(), current, target )
end


function SWEP:SetupDataTables()
    self:NetworkVar( "Float", "PosePitch" )
    self:NetworkVar( "Float", "PosePitchTarget" )
    self:NetworkVar( "Float", "PoseYaw" )
    self:NetworkVar( "Float", "PoseYawTarget" )
end

function SWEP:SetupInputActions()
    self:InputState( IN_ATTACK2 )

    self:InputState( IN_ATTACK ) -- зависит от IN_ATTACK2
    self:InputState( IN_RELOAD ) -- зависит от IN_ATTACK2

    self:InputState( KEY_LSHIFT )   -- зависит от IN_ATTACK2
    self:InputState( KEY_LCONTROL ) -- зависит от IN_ATTACK2
end


function SWEP:Initialize()
    self.m_fFOVDecrease = 0.0

    self:SetHoldType( self.HoldType )

    BaseClass.Initialize( self )
end

function SWEP:Think()
    BaseClass.Think( self )

    local pitch = CalculateSmoothedValue( self:GetPosePitch(), self:GetPosePitchTarget() )
    if pitch ~= nil then self:SetPosePitch( pitch ) end

    local yaw = CalculateSmoothedValue( self:GetPoseYaw(), self:GetPoseYawTarget() )
    if yaw ~= nil then self:SetPoseYaw( yaw ) end
end


function SWEP:TranslateFOV( fov )
    return fov - self.m_fFOVDecrease
end


function SWEP:UpdateAnimation( owner )
    owner:SetPoseParameter( "aim_yaw",      self:GetPoseYaw() )
    owner:SetPoseParameter( "aim_pitch",    self:GetPosePitch() )
end

function SWEP:StartCommand( ply, cmd )

end

function SWEP:SetupMove( ply, mv, cmd )
    mv:SetMaxClientSpeed( mv:GetMaxClientSpeed() * 0.3 )
end


--[[
        Focus
--]]
function SWEP:OnFocusStarted()
    print("focus: OnStarted")

    self:SetHoldType( self.HoldTypeFocus )
end

function SWEP:OnFocusFinished()
    print("focus: OnFinished")

    self:SetHoldType( self.HoldType )
end

--[[
        Cast
--]]
function SWEP:OnCastStarted()

end

function SWEP:OnCastFinished()

end

--[[
        Reel
--]]
function SWEP:OnReelStarted()

end

function SWEP:OnReelFinished()

end