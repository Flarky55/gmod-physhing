local CATCH_TYPE = physhing.CATCH_TYPE

local BAIT = physhing.baits.Define("none", {})

BAIT.Name        = "Нет наживки"
BAIT.Description = "Наживки нет"

BAIT.Attraction = {
    [CATCH_TYPE.ITEM] = 0.7,
    [CATCH_TYPE.FISH] = 0.3,
}
