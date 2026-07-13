physhing = physhing or {}

local Sessions = {}


-- wait for bobber to touch the water
--  timeout | touches ground -> Finish
local StateCast = {}

-- wait for predefined time to bite
local StateIdle = {}

-- wait for player to start reel
--  timeout -> Idle
local StateBite = {}

--
local StateReel = {}

-- fish is running away
local StateKill = {}

-- player catch fish!
local StateFinish = {}


local Session = CR.Class.Define( "Physhing.Session" )
CR.Class.MakeConstructable( Session )
CR.Class.MakeDeletable( Session )

function Session:OnInit( weapon )
    self.Weapon = weapon

    self:Transit( StateCast )

    table.insert( Sessions, self )
end

function Session:OnDelete()
    table.RemoveByValue( Sessions, self )
end

function Session:Transit( state )
    if self.State ~= nil then
        self.State.OnExit( self )
    end

    self.State = state
end

function Session:Think()

end


hook.Add( "Think", "Physhing", function()
    for i = 1, #Sessions do
        local session = Sessions[i]
        session:Think()
    end
end )