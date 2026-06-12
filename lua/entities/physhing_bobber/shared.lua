ENT.Type = "anim"

ENT.Spawnable = false
ENT.PhysicsSounds = true


function ENT:Initialize()
    if SERVER then
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)

        local physobj = self:GetPhysicsObject()
        physobj:SetBuoyancyRatio(1.0)


        local bait = ents.Create(self.BaitClass)
        bait:SetPos(self:GetPos())
        bait:Spawn()
        self.m_entBait = bait

        local rope = constraint.Rope(
            self, bait,
            0, 0,
            vector_origin, vector_origin,
            50, nil, nil, 0.5,
            "cable/rope"
        )
        self.m_entRope = rope
    end
end

function ENT:OnRemove()
    if SERVER then
        self.m_entBait:Remove()
    end
end
