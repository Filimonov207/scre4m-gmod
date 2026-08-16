-- Общие настройки и константы

TEAM_UNASSIGNED = 0
TEAM_SURVIVORS = 1
TEAM_KILLER = 2

GM.Name = "Dead By Daylight"
GM.Author = "DBD Mode"
GM.Email = "N/A"
GM.Website = "N/A"

function GM:Initialize()
    -- Настройки команды выживших
    team.SetUp(TEAM_SURVIVORS, "Выжившие", Color(0, 255, 0))
    
    -- Настройки команды убийцы
    team.SetUp(TEAM_KILLER, "Убийца", Color(255, 0, 0))
    
    -- Настройки для неотобранных игроков
    team.SetUp(TEAM_UNASSIGNED, "Не выбран", Color(100, 100, 100))
end

function GM:SetupTeams()
    -- Устанавливаем лимиты команд
    team.SetMaxSize(TEAM_KILLER, 1)
    team.SetMaxSize(TEAM_SURVIVORS, 4)
end

function GM:PlayerSpawn(ply)
    if ply:GetTeam() == TEAM_UNASSIGNED then
        ply:Spectate(OBS_MODE_CHASE)
        return
    end
    
    if ply:GetTeam() == TEAM_KILLER then
        self:SpawnKiller(ply)
    elseif ply:GetTeam() == TEAM_SURVIVORS then
        self:SpawnSurvivor(ply)
    end
    
    -- Даем базовые предметы выжившим
    if ply:GetTeam() == TEAM_SURVIVORS then
        ply:GiveItem("item_flashlight")
    end
end

function GM:SpawnKiller(ply)
    ply:SetModel("models/player/combine_soldier.mdl")
    ply:SetHealth(100)
    ply:StripWeapons()
    
    -- Даем оружие убийцы
    timer.Simple(0.5, function()
        if IsValid(ply) then
            ply:Give("weapon_dbd_knife")
        end
    end)
    
    ply:SetWalkSpeed(300)
    ply:SetRunSpeed(450)
end

function GM:SpawnSurvivor(ply)
    ply:SetModel("models/player/group01/male_01.mdl")
    ply:SetHealth(100)
    ply:StripWeapons()
    
    ply:SetWalkSpeed(250)
    ply:SetRunSpeed(400)
end

function GM:PlayerDeath(ply, inflictor, attacker)
    if IsValid(attacker) and attacker:IsPlayer() then
        if attacker:GetTeam() == TEAM_KILLER and ply:GetTeam() == TEAM_SURVIVORS then
            attacker:AddFrags(1)
            
            -- Ищем ближайший крюк
            local hooks = ents.FindByClass("dbd_hook")
            local nearestHook = nil
            local minDist = math.huge
            
            for _, hook in ipairs(hooks) do
                local dist = hook:GetPos():Distance(ply:GetPos())
                if dist < minDist then
                    minDist = dist
                    nearestHook = hook
                end
            end
            
            if IsValid(nearestHook) then
                timer.Simple(3, function()
                    if IsValid(ply) then
                        ply:SetPos(nearestHook:GetPos())
                        nearestHook:HookPlayer(ply)
                    end
                end)
            end
        end
    end
end

function GM:StartMatch()
    -- Спавн генераторов (7 штук)
    local spawnPoints = {
        Vector(0, 0, 0),
        Vector(500, 0, 0),
        Vector(-500, 0, 0),
        Vector(0, 500, 0),
        Vector(0, -500, 0),
        Vector(500, 500, 0),
        Vector(-500, -500, 0)
    }
    
    for i, pos in ipairs(spawnPoints) do
        local gen = ents.Create("dbd_generator")
        gen:SetPos(pos)
        gen:SetAngles(Angle(0, i * 45, 0))
        gen:Spawn()
        gen:Activate()
    end
    
    -- Спавн крюков (4 штуки по углам)
    local hookPoints = {
        Vector(1000, 1000, 0),
        Vector(-1000, 1000, 0),
        Vector(1000, -1000, 0),
        Vector(-1000, -1000, 0)
    }
    
    for _, pos in ipairs(hookPoints) do
        local hook = ents.Create("dbd_hook")
        hook:SetPos(pos)
        hook:SetAngles(Angle(0, 0, 0))
        hook:Spawn()
        hook:Activate()
    end
    
    -- Спавн сундуков (3 штуки)
    local chestPoints = {
        Vector(250, 250, 0),
        Vector(-250, 250, 0),
        Vector(0, -250, 0)
    }
    
    for _, pos in ipairs(chestPoints) do
        local chest = ents.Create("dbd_chest")
        chest:SetPos(pos)
        chest:SetAngles(Angle(0, math.random(0, 360), 0))
        chest:Spawn()
        chest:Activate()
    end
    
    for _, ply in ipairs(player.GetAll()) do
        ply:ChatPrint("Матч начался! Выжившие: отремонтируйте 5 генераторов. Убийца: принесите в жертву всех выживших.")
    end
end

-- Настройка взаимодействия с клавишей E
hook.Add("PlayerUse", "DBD_PlayerUse", function(ply, ent)
    if not IsValid(ent) then return end
    
    if ply:GetTeam() == TEAM_SURVIVORS then
        -- Ремонт генератора
        if ent:GetClass() == "dbd_generator" then
            if ply:CanRepair() then
                net.Start("DBD_StartRepair")
                    net.WriteEntity(ent)
                net.SendToServer()
                return true
            end
        end
        
        -- Открытие сундука
        if ent:GetClass() == "dbd_chest" then
            if ply:CanOpenChest() then
                net.Start("DBD_OpenChest")
                    net.WriteEntity(ent)
                net.SendToServer()
                return true
            end
        end
        
        -- Спасение с крюка
        if ent:GetClass() == "dbd_hook" then
            local hookedPlayer = ent:GetHookedPlayer()
            if IsValid(hookedPlayer) and hookedPlayer ~= ply then
                if ply:CanUnhook() and ply:GetPos():Distance(ent:GetPos()) < 100 then
                    net.Start("DBD_UnhookPlayer")
                        net.WriteEntity(ent)
                        net.WriteEntity(hookedPlayer)
                    net.SendToServer()
                    return true
                end
            end
        end
    end
    
    return false
end)

function GM:CanPlayerSuicide(ply)
    return false
end

function GM:PlayerShouldTakeDamage(ply, attacker)
    if IsValid(attacker) and attacker:IsPlayer() then
        if ply:GetTeam() == attacker:GetTeam() then
            return false
        end
    end
    return true
end
