include("shared.lua")

function SWEP:DrawHUD()
    -- if not self.m_bInitialized then return end

    draw.SimpleText(Format("pitch: %.5f, yaw: %.5f", self:GetPosePitch(), self:GetPoseYaw()), "DermaLarge", ScrW() * .5, ScrH() * .5 - 64,
        color_white)

    draw.SimpleText(Format("%.5f, %.5f", self.m_fCastFraction, self.m_fCastForce), "DermaLarge", ScrW() * .5, ScrH() * .5,
        color_white)

    draw.SimpleText(Format("%.5f, %.5f", self.m_fFOVDecreaseFraction, self.m_fFOVDecrease), "DermaLarge", ScrW() * .5, ScrH() * .5 + 32,
        color_white)

    draw.SimpleText(Format("%.5f", self.m_fReelSpeed), "DermaLarge", ScrW() * .5, ScrH() * .5 + 64,
        color_white)

    draw.SimpleText(Format("m_bCasting: %s - m_bReeling: %s - m_bFocused: %s", self.m_bCasting, self.m_bReeling, self.m_bFocused), "DermaLarge", ScrW() * .5, ScrH() * .5 - 32, color_white)
end

function SWEP:DrawWorldModel(flags)
    if self.UseIndependentModel then
        local pos, ang = self:CalculateWorldModelTransform()
        if pos == nil then return end

        self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
    end

    self:DrawModel(flags)
end
