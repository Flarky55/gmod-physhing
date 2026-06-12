require("map")

physhing = physhing or {}


do
    local Registry = {}
    physhing.BaitRegistry = Registry

    local function GetBait(id)
        return Registry[id]
    end
    physhing.GetBait = GetBait

    local function DefineBait(id, tbl)
        Registry[id] = tbl

        return tbl
    end
    physhing.DefineBait = DefineBait
end

do
    local CATCH_TYPE = {
        FISH = 0,
        ITEM = 1,
    }
    physhing.CATCH_TYPE = CATCH_TYPE


    local Registry = map()
    physhing.CatchRegistry = Registry

    local function GetCatch(id)
        return Registry[id]
    end
    physhing.GetCatch = GetCatch

    local function DefineCatch(id, tbl)
        Registry[id] = tbl

        return tbl
    end
    physhing.DefineCatch = DefineCatch
end

do
    local Registry = {}

    local function GetBobber(id)
        return Registry[id]
    end
    physhing.GetBobber = GetBobber

    local function DefineBobber(id, tbl)
        Registry[id] = tbl

        return tbl
    end
    physhing.DefineBobber = DefineBobber
end


loader.Dir(file.CurrentDir() .. "baits", loader.REALM_SHARED)
loader.Dir(file.CurrentDir() .. "bobbers", loader.REALM_SHARED)
loader.Dir(file.CurrentDir() .. "catches", loader.REALM_SHARED)


local SESSION_STATE = {
    IDLE = 0,
}

local function StartSession(weapon)
    local session = {}

    return session
end
physhing.StartSession = StartSession
