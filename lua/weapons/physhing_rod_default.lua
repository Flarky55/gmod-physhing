AddCSLuaFile()

DEFINE_BASECLASS("physhing_rod")

SWEP.PrintName = "Physhing Rod (Default)"

SWEP.Spawnable = true

SWEP.ViewModel           = "models/weapons/c_arms.mdl"
SWEP.WorldModel          = "models/props_junk/harpoon002a.mdl"

SWEP.UseIndependentModel = true

if CLIENT then
    function SWEP:CalculateWorldModelTransform()
        local att = self:GetOwner():GetLookupAttachment("anim_attachment_S")
        if att == nil then return nil, nil end

        local ang = att.Ang

        local pos = att.Pos
        pos:Add(ang:Forward() * 30)

        return pos, ang
    end
end

function SWEP:CalculateFishingLinePosition()
    local att = self:GetOwner():GetLookupAttachment("anim_attachment_S")
    if att == nil then return nil end

    local ang = att.Ang

    local pos = att.Pos
    pos:Add(ang:Forward() * 70)

    return pos
end
