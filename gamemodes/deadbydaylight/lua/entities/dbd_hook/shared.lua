AddCSLuaFile()

ENT.Base = "base_entity"
ENT.Type = "anim"
ENT.PrintName = "Крюк"
ENT.Author = "DBD Mode"
ENT.Category = "DBD"
ENT.Spawnable = true
ENT.AdminOnly = false

-- Состояния крюка
HOOK_STATE_EMPTY = 0
HOOK_STATE_OCCUPIED = 1
HOOK_STATE_SACRIFICING = 2

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "HookState")
    self:NetworkVar("Entity", 0, "HookedPlayer")
    self:NetworkVar("Float", 0, "SacrificeTimer")
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        
        local hookedPlayer = self:GetHookedPlayer()
        if IsValid(hookedPlayer) then
            local pos = self:GetPos() + Vector(0, 0, 40)
            local angle = self:GetAngles()
            
            cam.Start3D2D(pos, Angle(0, angle.y, 90), 0.8)
                draw.SimpleText("Игрок на крюке", "DermaDefault", 0, 0, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                
                local timer = self:GetSacrificeTimer()
                if timer > 0 then
                    draw.SimpleText(string.format("%.1f сек до жертвоприношения", timer), "DermaDefault", 0, 20, Color(255, 100, 100, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            cam.End3D2D()
        end
    end
    
    function ENT:Initialize()
        self.hookBone = self:LookupBone("hook")
    end
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_c17/furnituremetalshelf001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        
        self:SetHookState(HOOK_STATE_EMPTY)
        self:SetHookedPlayer(nil)
        self:SetSacrificeTimer(0)
        
        self.struggleProgress = 0
    end
    
    function ENT:HookPlayer(player)
        if self:GetHookState() ~= HOOK_STATE_EMPTY then return false end
        
        self:SetHookState(HOOK_STATE_OCCUPIED)
        self:SetHookedPlayer(player)
        
        -- Позиционируем игрока на крюке
        player:SetPos(self:GetPos() + Vector(0, 0, 30))
        player:SetMoveType(MOVETYPE_NONE)
        player:LockControls()
        
        -- Запускаем таймер жертвоприношения
        timer.Create("HookSacrifice_" .. self:EntIndex(), 1, 90, function()
            if not IsValid(self) or not IsValid(player) then
                timer.Remove("HookSacrifice_" .. self:EntIndex())
                return
            end
            
            local currentTimer = self:GetSacrificeTimer()
            self:SetSacrificeTimer(currentTimer + 1)
            
            -- Этапы жертвоприношения
            if currentTimer >= 90 then
                self:SacrificePlayer(player)
            end
        end)
        
        return true
    end
    
    function ENT:UnhookPlayer(player)
        if not IsValid(player) or self:GetHookedPlayer() ~= player then return false end
        
        timer.Remove("HookSacrifice_" .. self:EntIndex())
        
        self:SetHookState(HOOK_STATE_EMPTY)
        self:SetHookedPlayer(nil)
        self:SetSacrificeTimer(0)
        
        player:SetMoveType(MOVETYPE_WALK)
        player:UnlockControls()
        
        return true
    end
    
    function ENT:SacrificePlayer(player)
        if not IsValid(player) then return end
        
        -- Убиваем игрока
        player:Kill()
        
        self:SetHookState(HOOK_STATE_EMPTY)
        self:SetHookedPlayer(nil)
        self:SetSacrificeTimer(0)
        
        timer.Remove("HookSacrifice_" .. self:EntIndex())
        
        for _, ply in ipairs(player.GetAll()) do
            ply:ChatPrint(player:Nick() .. " был принесен в жертву!")
        end
        
        -- Проверка победы убийцы
        self:CheckKillerWin()
    end
    
    function ENT:CheckKillerWin()
        local survivorsAlive = 0
        for _, ply in ipairs(player.GetAll()) do
            if ply:GetTeam() == TEAM_SURVIVORS and ply:Alive() then
                survivorsAlive = survivorsAlive + 1
            end
        end
        
        if survivorsAlive <= 0 then
            for _, ply in ipairs(player.GetAll()) do
                if ply:GetTeam() == TEAM_KILLER then
                    ply:ChatPrint("УБИЙЦА ПОБЕДИЛ!")
                end
            end
            timer.Simple(5, function()
                game.LoadNextMap()
            end)
        end
    end
    
    function ENT:OnTakeDamage(dmginfo)
        -- Крюк нельзя уничтожить
        return true
    end
    
    function ENT:OnRemove()
        timer.Remove("HookSacrifice_" .. self:EntIndex())
    end
end
