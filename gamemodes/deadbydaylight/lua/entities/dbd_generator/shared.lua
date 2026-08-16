AddCSLuaFile()

ENT.Base = "base_entity"
ENT.Type = "anim"
ENT.PrintName = "Генератор"
ENT.Author = "DBD Mode"
ENT.Category = "DBD"
ENT.Spawnable = true
ENT.AdminOnly = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "RepairProgress")
    self:NetworkVar("Bool", 0, "IsBeingRepaired")
    self:NetworkVar("Bool", 1, "IsCompleted")
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        
        local progress = self:GetRepairProgress()
        if progress < 100 then
            local pos = self:GetPos() + Vector(0, 0, 50)
            local angle = self:GetAngles()
            
            cam.Start3D2D(pos, Angle(0, angle.y, 90), 1)
                draw.SimpleText(string.format("%.1f%%", progress), "DermaLarge", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                
                -- Прогресс бар
                surface.SetDrawColor(50, 50, 50, 255)
                surface.DrawRect(-50, -20, 100, 10)
                
                surface.SetDrawColor(0, 255, 0, 255)
                surface.DrawRect(-48, -18, 96 * (progress / 100), 6)
            cam.End3D2D()
        end
    end
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_c17/metallib01a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        
        self:SetRepairProgress(0)
        self:SetIsBeingRepaired(false)
        self:SetIsCompleted(false)
        
        self.repairers = {}
    end
    
    function ENT:StartRepair(player)
        if self:GetIsCompleted() or self:GetIsBeingRepaired() then return false end
        
        self:SetIsBeingRepaired(true)
        table.insert(self.repairers, player)
        return true
    end
    
    function ENT:StopRepair(player)
        local idx = table.KeyFromValue(self.repairers, player)
        if idx then
            table.remove(self.repairers, idx)
        end
        
        if #self.repairers == 0 then
            self:SetIsBeingRepaired(false)
        end
    end
    
    function ENT:AddRepairProgress(amount)
        local current = self:GetRepairProgress()
        local newProgress = math.min(current + amount, 100)
        self:SetRepairProgress(newProgress)
        
        if newProgress >= 100 and not self:GetIsCompleted() then
            self:SetIsCompleted(true)
            self:SetIsBeingRepaired(false)
            self.repairers = {}
            
            -- Уведомление всем игрокам
            for _, ply in ipairs(player.GetAll()) do
                ply:ChatPrint("Генератор отремонтирован!")
            end
            
            -- Проверка победы выживших
            self:CheckSurvivorWin()
        end
    end
    
    function ENT:CheckSurvivorWin()
        local completedGenerators = 0
        for _, ent in ipairs(ents.FindByClass("dbd_generator")) do
            if ent:GetIsCompleted() then
                completedGenerators = completedGenerators + 1
            end
        end
        
        -- Нужно отремонтировать 5 из 7 генераторов для победы
        if completedGenerators >= 5 then
            for _, ply in ipairs(player.GetAll()) do
                if ply:GetTeam() == TEAM_SURVIVORS then
                    ply:ChatPrint("ВЫЖИВШИЕ ПОБЕДИЛИ!")
                end
            end
            timer.Simple(5, function()
                game.LoadNextMap()
            end)
        end
    end
    
    function ENT:Think()
        if self:GetIsBeingRepaired() and #self.repairers > 0 then
            local repairSpeed = 0.5 * #self.repairers -- Скорость ремонта
            self:AddRepairProgress(repairSpeed)
        end
        
        self:NextThink(CurTime() + 0.1)
        return true
    end
end
