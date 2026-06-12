local CATCH_TYPE = physhing.CATCH_TYPE

local BAIT       = physhing.DefineBait("worm", {})

BAIT.Name        = "Черв"
BAIT.Description = "Обычный дождевой черв"
BAIT.ClassName   = "physhing_bait_default"

BAIT.Attraction  = {
    [CATCH_TYPE.FISH] = 0.2,
    ["fish/worm"]     = 0.8,
}
