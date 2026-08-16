-- HUD для режима DBD

local surface = surface
local draw = draw
local team = team

-- Отрисовка HUD
function GM:HUDPaint()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    -- Отображение команды
    local playerTeam = ply:GetTeam()
    if playerTeam == TEAM_KILLER then
        draw.SimpleText("ВЫ - УБИЙЦА", "DermaLarge", ScrW() / 2, 50, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Очки крови
        local bloodPoints = ply:GetBloodPoints()
        draw.SimpleText("Очки крови: " .. bloodPoints, "DermaDefault", ScrW() / 2, 90, Color(255, 100, 100, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Количество выживших
        local survivorsAlive = 0
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and p:GetTeam() == TEAM_SURVIVORS and p:Alive() then
                survivorsAlive = survivorsAlive + 1
            end
        end
        
        draw.SimpleText("Выживших осталось: " .. survivorsAlive, "DermaDefault", ScrW() / 2, 110, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
    elseif playerTeam == TEAM_SURVIVORS then
        draw.SimpleText("ВЫ - ВЫЖИВШИЙ", "DermaLarge", ScrW() / 2, 50, Color(0, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Статус генераторов
        local completedGens = 0
        local totalGens = 0
        for _, ent in ipairs(ents.FindByClass("dbd_generator")) do
            totalGens = totalGens + 1
            if ent:GetIsCompleted() then
                completedGens = completedGens + 1
            end
        end
        
        draw.SimpleText("Генераторы: " .. completedGens .. "/5 (отремонтировано)", "DermaDefault", ScrW() / 2, 90, Color(255, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        -- Инвентарь
        local inventory = ply:GetInventory()
        if #inventory > 0 then
            draw.SimpleText("Инвентарь:", "DermaDefault", 50, ScrH() - 150, Color(255, 255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            for i, item in ipairs(inventory) do
                draw.SimpleText("- " .. item, "DermaDefault", 50, ScrH() - 150 + (i * 20), Color(200, 200, 200, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
            end
        end
        
        -- Состояние здоровья
        local health = ply:Health()
        if health < 100 then
            draw.SimpleText("РАНЕН!", "DermaLarge", ScrW() / 2, ScrH() - 100, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    
    -- Подсказки управления
    if playerTeam == TEAM_SURVIVORS then
        draw.SimpleText("[E] - Ремонт генератора / Открыть сундук / Спасти с крюка", "DermaDefault", ScrW() / 2, ScrH() - 50, Color(255, 255, 255, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function GM:HUDDrawTargetID()
    -- Кастомный HUD для идентификации целей
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local trace = ply:GetEyeTrace()
    if IsValid(trace.Entity) then
        local ent = trace.Entity
        local dist = ply:GetPos():Distance(ent:GetPos())
        
        if dist < 300 then
            if ent:GetClass() == "dbd_generator" then
                local progress = ent:GetRepairProgress()
                if progress < 100 then
                    draw.SimpleText("Генератор (" .. math.floor(progress) .. "%)", "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(255, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText("Генератор (ГОТОВ)", "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(0, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            elseif ent:GetClass() == "dbd_hook" then
                local hookedPlayer = ent:GetHookedPlayer()
                if IsValid(hookedPlayer) then
                    draw.SimpleText("Крюк: " .. hookedPlayer:Nick(), "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            elseif ent:GetClass() == "dbd_chest" then
                if not ent:GetIsOpened() then
                    draw.SimpleText("Сундук (закрыт)", "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(255, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText("Сундук (пуст)", "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(100, 100, 100, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            elseif ent:IsPlayer() then
                if ent:GetTeam() == TEAM_KILLER then
                    draw.SimpleText("УБИЙЦА!", "DermaLarge", ScrW() / 2, ScrH() / 2 + 50, Color(255, 0, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                elseif ent:GetTeam() == TEAM_SURVIVORS then
                    draw.SimpleText(ent:Nick() .. " (Выживший)", "DermaDefault", ScrW() / 2, ScrH() / 2 + 50, Color(0, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end
    end
end

function GM:CalcView(ply, origin, angles, fov, znear, zfar)
    -- Камера от третьего лица для наблюдателей
    if ply:GetTeam() == TEAM_UNASSIGNED then
        local target = ply:GetObserverTarget()
        if IsValid(target) then
            origin = target:GetPos() + Vector(0, 0, 100) + angles:Forward() * -200
        end
    end
    
    return GAMEMODE:BaseClass CalcView(ply, origin, angles, fov, znear, zfar)
end

-- Уведомления о важных событиях
hook.Add("EntityRemoved", "DBD_HookNotifications", function(ent)
    if ent:GetClass() == "dbd_generator" and ent:GetIsCompleted() then
        if CLIENT then
            notification.AddLegacy("Генератор отремонтирован!", NOTIFY_GENERIC, 5)
        end
    end
end)
