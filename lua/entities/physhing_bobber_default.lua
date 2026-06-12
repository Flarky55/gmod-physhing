AddCSLuaFile()

DEFINE_BASECLASS("physhing_bobber")

if SERVER then
    ENT.Model     = "models/props_c17/lamp001a.mdl"
    ENT.BaitClass = "physhing_bait_default"
end
