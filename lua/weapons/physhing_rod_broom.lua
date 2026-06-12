AddCSLuaFile()

DEFINE_BASECLASS("physhing_rod")

SWEP.PrintName = "Physhing Rod (Broom)"

SWEP.Spawnable = true

SWEP.ViewModel           = "models/weapons/c_arms.mdl"
SWEP.WorldModel          = "models/props_c17/pushbroom.mdl"

if CLIENT then
    SWEP.UseIndependentModel = true

    function SWEP:CalculateWorldModelTransform()
        local att = self:GetOwner():GetLookupAttachment("anim_attachment_S")
        if att == nil then return nil, nil end

        local ang = att.Ang

        local pos = att.Pos
        pos:Add(ang:Up() * 30)

        return pos, ang
	end
end
