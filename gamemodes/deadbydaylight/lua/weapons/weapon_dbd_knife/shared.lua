AddCSLuaFile()

ENT.Base = "base_gun"
ENT.Type = "anim"
ENT.PrintName = "Нож Убийцы"
ENT.Author = "DBD Mode"
ENT.Category = "DBD"
ENT.Spawnable = false
ENT.AdminOnly = false

if CLIENT then
    ENT.ViewModelFlip = false
end

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "NextAttack")
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/weapons/w_knife_t.mdl")
        self:SetHoldType("knife")
        
        if CLIENT then return end
        
        self:DropToFloor()
    end
    
    function ENT:PrimaryAttack()
        local ply = self:GetOwner()
        if not IsValid(ply) then return end
        
        local nextAttack = self:GetNextAttack()
        if CurTime() < nextAttack then return end
        
        self:SetNextAttack(CurTime() + 0.8)
        
        -- Анимация атаки
        ply:ViewPunch(Angle(-5, 0, 0))
        ply:LagCompensation(true)
        
        local trace = util.TraceLine({
            start = ply:EyePos(),
            endpos = ply:EyePos() + ply:EyeAngles():Forward() * 100,
            filter = ply,
            mask = MASK_SHOT
        })
        
        ply:LagCompensation(false)
        
        if IsValid(trace.Entity) and trace.Entity:IsPlayer() then
            local target = trace.Entity
            
            -- Проверка на дружественный огонь
            if target:GetTeam() ~= ply:GetTeam() then
                if ply:GetTeam() == TEAM_KILLER and target:GetTeam() == TEAM_SURVIVORS then
                    target:TakeDamage(35, ply, self)
                    
                    -- Эффект крови
                    local effectdata = EffectData()
                    effectdata:SetStart(trace.HitPos)
                    effectdata:SetNormal(trace.Normal)
                    util.Effect("BloodImpact", effectdata)
                    
                    ply:ChatPrint("Вы ранили " .. target:Nick())
                end
            end
        end
        
        -- Звук атаки
        ply:EmitSound("weapons/knife/knife_hit" .. math.random(1, 4) .. ".wav")
    end
    
    function ENT:SecondaryAttack()
        -- Блок (если нужно реализовать в будущем)
    end
    
    function ENT:Reload()
        -- Перезарядка не нужна
    end
    
    function ENT:Think()
    end
    
    function ENT:Holster()
        return true
    end
    
    function ENT:Deploy()
        local ply = self:GetOwner()
        if IsValid(ply) then
            ply:SetAnimation(PLAYER_ATTACK1)
        end
        return true
    end
end

if CLIENT then
    function ENT:Initialize()
        self:SetModel("models/weapons/v_knife_t.mdl")
        self:SetHoldType("knife")
    end
    
    function ENT:DrawWorldModel()
        self:DrawModel()
    end
    
    function ENT:DrawViewModel()
        self:DrawModel()
    end
    
    function ENT:GetViewModelPosition(vec, ang)
        return vec, ang
    end
    
    function ENT:PreDrawViewModel(vm, wep, ply)
    end
    
    function ENT:PostDrawViewModel(vm, wep, ply)
    end
end
