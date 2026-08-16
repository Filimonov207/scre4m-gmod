if CLIENT then
    AddCSLuaFile("cl_init.lua")
    AddCSLuaFile("shared.lua")
    
    -- Подключаем клиентские файлы
    include("cl_hud/dbd_hud.lua")
end

include("shared.lua")

-- Клиентские команды
concommand.Add("dbd_repair", function(ply, cmd, args)
    local trace = ply:GetEyeTrace()
    if IsValid(trace.Entity) and trace.Entity:GetClass() == "dbd_generator" then
        net.Start("DBD_StartRepair")
            net.WriteEntity(trace.Entity)
        net.SendToServer()
    end
end)

concommand.Add("dbd_stoprepair", function(ply, cmd, args)
    local trace = ply:GetEyeTrace()
    if IsValid(trace.Entity) and trace.Entity:GetClass() == "dbd_generator" then
        net.Start("DBD_StopRepair")
            net.WriteEntity(trace.Entity)
        net.SendToServer()
    end
end)

concommand.Add("dbd_openchest", function(ply, cmd, args)
    local trace = ply:GetEyeTrace()
    if IsValid(trace.Entity) and trace.Entity:GetClass() == "dbd_chest" then
        net.Start("DBD_OpenChest")
            net.WriteEntity(trace.Entity)
        net.SendToServer()
    end
end)

concommand.Add("dbd_unhook", function(ply, cmd, args)
    local trace = ply:GetEyeTrace()
    if IsValid(trace.Entity) and trace.Entity:GetClass() == "dbd_hook" then
        local hookedPlayer = trace.Entity:GetHookedPlayer()
        if IsValid(hookedPlayer) and hookedPlayer ~= ply then
            -- Проверяем расстояние
            if ply:GetPos():Distance(trace.Entity:GetPos()) < 100 then
                net.Start("DBD_UnhookPlayer")
                    net.WriteEntity(trace.Entity)
                    net.WriteEntity(hookedPlayer)
                net.SendToServer()
            end
        end
    end
end)
