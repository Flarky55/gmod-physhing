ENT.Type = "anim"

ENT.Spawnable = false
ENT.PhysicsSounds = true


function ENT:Initialize()
    if SERVER then
        self:SetModel(self.Model)
        self:PhysicsInit(SOLID_VPHYSICS)

        local physobj = self:GetPhysicsObject()
        physobj:SetBuoyancyRatio(1.0)


        local entHook = ents.Create(self.HookClass)
        entHook:SetPos(self:GetPos())
        entHook:Spawn()
        self.m_entHook = entHook

        local rope = constraint.Rope(
            self, entHook,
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
        self.m_entHook:Remove()
    end
end
