require("map")


local CATCH_TYPE = {
    FISH = 0,
    ITEM = 1
}
physhing.CATCH_TYPE = CATCH_TYPE


local baits = {
    All = {}
}
do
    local all = baits.All

    function baits.GetAll()
        return all
    end

    function baits.Define(id, tbl)
        all[id] = tbl

        return tbl
    end
end
physhing.baits = baits

local bobbers = {
    All = {}
}
do
    local all = bobbers.All

    function bobbers.GetAll()
        return all
    end

    function bobbers.Define(id, tbl)
        all[id] = tbl

        return tbl
    end
end
physhing.bobbers = bobbers

local catches = {
    All = map()
}
do
    local all = catches.All

    function catches.GetAll()
        return all
    end

    function catches.Define(id, tbl)
        all[id] = tbl

        return tbl
    end
end
physhing.catches = catches

local hooks = {
    All = {}
}
do
    local all = hooks.All

    function hooks.GetAll()
        return all
    end

    function hooks.Define(id, tbl)
        all[id] = tbl

        return tbl
    end
end
physhing.hooks = hooks


do
    local root = file.CurrentDir()

    loader.Dir(root .. "baits",     loader.REALM_SHARED)
    loader.Dir(root .. "bobbers",   loader.REALM_SHARED)
    loader.Dir(root .. "catches",   loader.REALM_SHARED)
    loader.Dir(root .. "hooks",     loader.REALM_SHARED)
end