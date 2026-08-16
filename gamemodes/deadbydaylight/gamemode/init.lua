if SERVER then
    AddCSLuaFile("cl_init.lua")
    AddCSLuaFile("shared.lua")
    
    -- Подключаем файлы режима
    include("shared.lua")
    include("net/dbd_net.lua")
    include("player_extension/dbd_player.lua")
end

include("shared.lua")

-- Команды для режима
concommand.Add("dbd_start", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    GAMEMODE:StartMatch()
end)

concommand.Add("dbd_setkiller", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    local target = player.GetBySteamID(args[1])
    if IsValid(target) then
        target:SetTeam(TEAM_KILLER)
        ply:ChatPrint("Игрок " .. target:Nick() .. " назначен убийцей")
    end
end)

concommand.Add("dbd_setsurvivor", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    local target = player.GetBySteamID(args[1])
    if IsValid(target) then
        target:SetTeam(TEAM_SURVIVORS)
        ply:ChatPrint("Игрок " .. target:Nick() .. " назначен выжившим")
    end
end)

concommand.Add("dbd_spawn_generator", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    local ent = ents.Create("dbd_generator")
    ent:SetPos(ply:GetShootPos())
    ent:SetAngles(ply:GetAimVector():Angle())
    ent:Spawn()
    ent:Activate()
    
    ply:ChatPrint("Генератор создан")
end)

concommand.Add("dbd_spawn_hook", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    local ent = ents.Create("dbd_hook")
    ent:SetPos(ply:GetShootPos())
    ent:SetAngles(ply:GetAimVector():Angle())
    ent:Spawn()
    ent:Activate()
    
    ply:ChatPrint("Крюк создан")
end)

concommand.Add("dbd_spawn_chest", function(ply, cmd, args)
    if not IsValid(ply) or not ply:IsAdmin() then return end
    
    local ent = ents.Create("dbd_chest")
    ent:SetPos(ply:GetShootPos())
    ent:SetAngles(ply:GetAimVector():Angle())
    ent:Spawn()
    ent:Activate()
    
    ply:ChatPrint("Сундук создан")
end)
