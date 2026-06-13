ENT.Type = "anim"

ENT.Spawnable = false
ENT.PhysicsSounds = true


function ENT:Initialize()
    if SERVER then
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)

        if self.ModelScale ~= nil then self:SetModelScale(self.ModelScale) end

        local physobj = self:GetPhysicsObject()
        physobj:SetBuoyancyRatio(0.0)
    end
end
