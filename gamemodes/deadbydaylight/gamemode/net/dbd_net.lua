-- Net сообщения для режима DBD

if SERVER then
    util.AddNetworkString("DBD_StartRepair")
    util.AddNetworkString("DBD_StopRepair")
    util.AddNetworkString("DBD_OpenChest")
    util.AddNetworkString("DBD_UnhookPlayer")
end

if CLIENT then
    util.AddNetworkString("DBD_StartRepair")
    util.AddNetworkString("DBD_StopRepair")
    util.AddNetworkString("DBD_OpenChest")
    util.AddNetworkString("DBD_UnhookPlayer")
end

-- Обработка начала ремонта
net.Receive("DBD_StartRepair", function(len, ply)
    if not IsValid(ply) or ply:GetTeam() ~= TEAM_SURVIVORS then return end
    
    local ent = net.ReadEntity()
    if IsValid(ent) and ent:GetClass() == "dbd_generator" then
        if ply:GetPos():Distance(ent:GetPos()) < 150 then
            ent:StartRepair(ply)
        end
    end
end)

-- Обработка остановки ремонта
net.Receive("DBD_StopRepair", function(len, ply)
    if not IsValid(ply) then return end
    
    local ent = net.ReadEntity()
    if IsValid(ent) and ent:GetClass() == "dbd_generator" then
        ent:StopRepair(ply)
    end
end)

-- Обработка открытия сундука
net.Receive("DBD_OpenChest", function(len, ply)
    if not IsValid(ply) or ply:GetTeam() ~= TEAM_SURVIVORS then return end
    
    local ent = net.ReadEntity()
    if IsValid(ent) and ent:GetClass() == "dbd_chest" then
        if ply:GetPos():Distance(ent:GetPos()) < 100 then
            ent:Open(ply)
        end
    end
end)

-- Обработка спасения с крюка
net.Receive("DBD_UnhookPlayer", function(len, ply)
    if not IsValid(ply) or ply:GetTeam() ~= TEAM_SURVIVORS then return end
    
    local hook = net.ReadEntity()
    local hookedPlayer = net.ReadEntity()
    
    if IsValid(hook) and hook:GetClass() == "dbd_hook" and IsValid(hookedPlayer) then
        if ply:GetPos():Distance(hook:GetPos()) < 100 then
            hook:UnhookPlayer(hookedPlayer)
            
            -- Небольшой бонус к скорости после спасения
            hookedPlayer:SetRunSpeed(450)
            timer.Simple(5, function()
                if IsValid(hookedPlayer) then
                    hookedPlayer:SetRunSpeed(400)
                end
            end)
        end
    end
end)
