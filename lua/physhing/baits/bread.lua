local CATCH_TYPE = physhing.CATCH_TYPE

local BAIT = physhing.baits.Define("bread", {})

BAIT.Name        = "Хлеб"
BAIT.Description = "Полный bread"
BAIT.ClassName   = "physhing_bait_default"

BAIT.Attraction  = {
    [CATCH_TYPE.FISH] = 0.2,
    ["fish/bread"]    = 0.8,
}
