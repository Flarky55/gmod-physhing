AddCSLuaFile()

DEFINE_BASECLASS("physhing_bobber")

if SERVER then
    ENT.Model     = "models/props_c17/lamp001a.mdl"
    ENT.HookClass = "physhing_hook_default"
end
