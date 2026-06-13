local CATCH_TYPE = physhing.CATCH_TYPE

local FISH = physhing.catches.Define( "fish/toxic", {} )

FISH.Type = CATCH_TYPE.FISH

FISH.Name           = "Токсичная рыба"
FISH.Description    = "Рыба, живущая в загрязненных водах"
FISH.ClassName      = "physhing_catch"

FISH.CalculateAttraction = function( rod )
    -- Если поплавок в плохой воде, то можно поймать
    return 0
end
