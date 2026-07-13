require( "map" )

SWEP.Primary.ClipSize       = -1
SWEP.Primary.DefaultClip    = -1
SWEP.Primary.Automatic      = false
SWEP.Primary.Ammo           = ""

SWEP.Secondary.ClipSize     = -1
SWEP.Secondary.DefaultClip  = -1
SWEP.Secondary.Automatic    = false
SWEP.Secondary.Ammo         = ""

local NOOP = function() end
SWEP.PrimaryAttack      = NOOP
SWEP.SecondaryAttack    = NOOP
SWEP.Reload             = NOOP


local CLASS_NAME = string.match( SWEP.Folder, ".+/(.+)" )


hook.AddWeapon( "KeyPress", CLASS_NAME, CLASS_NAME, function( weapon, ply, key )
    if not IsFirstTimePredicted() then return end

    safecall( weapon["KeyPress"], weapon, ply, key )
end )

hook.AddWeapon( "KeyRelease", CLASS_NAME, CLASS_NAME, function( weapon, ply, key )
    if not IsFirstTimePredicted() then return end

    safecall( weapon["KeyRelease"], weapon, ply, key )
end )


function SWEP:Initialize()
    self:SetupInputActions()
end

function SWEP:Think()
    -- local thinkables = self.m_tThinkables

    -- for i = 1, #thinkables do
    --     thinkables[i].Think( self )
    -- end
end

function SWEP:OnReloaded()
    -- self:SetupInputActions()
end

function SWEP:KeyPress( ply, key )

end

function SWEP:KeyRelease( ply, key )

end


function SWEP:IsAction( id )

end

function SWEP:InputState( key )

end