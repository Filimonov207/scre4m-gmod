-- Расширение игрока для режима DBD

local PLAYER = FindMetaTable("Player")

if not PLAYER.DBD then
    PLAYER.DBD = {}
end

-- Инвентарь игрока
function PLAYER:GiveItem(itemName)
    if not self.DBD.Inventory then
        self.DBD.Inventory = {}
    end
    
    table.insert(self.DBD.Inventory, itemName)
    self:ChatPrint("Получен предмет: " .. itemName)
end

function PLAYER:HasItem(itemName)
    if not self.DBD.Inventory then return false end
    
    for _, item in ipairs(self.DBD.Inventory) do
        if item == itemName then
            return true
        end
    end
    return false
end

function PLAYER:RemoveItem(itemName)
    if not self.DBD.Inventory then return false end
    
    for i, item in ipairs(self.DBD.Inventory) do
        if item == itemName then
            table.remove(self.DBD.Inventory, i)
            return true
        end
    end
    return false
end

function PLAYER:GetInventory()
    return self.DBD.Inventory or {}
end

function PLAYER:ClearInventory()
    self.DBD.Inventory = {}
end

-- Состояния игрока
function PLAYER:SetInjured(isInjured)
    self.DBD.IsInjured = isInjured
    if CLIENT and isInjured then
        -- Эффект ранения (красный экран)
        self:ScreenFade(SCREENFADE.IN, Color(255, 0, 0, 100), 0.5, 2)
    end
end

function PLAYER:IsInjured()
    return self.DBD.IsInjured or false
end

function PLAYER:SetExhausted(isExhausted)
    self.DBD.IsExhausted = isExhausted
end

function PLAYER:IsExhausted()
    return self.DBD.IsExhausted or false
end

function PLAYER:SetHiding(isHiding)
    self.DBD.IsHiding = isHiding
end

function PLAYER:IsHiding()
    return self.DBD.IsHiding or false
end

function PLAYER:SetCarryingBody(body)
    self.DBD.CarryingBody = body
end

function PLAYER:GetCarryingBody()
    return self.DBD.CarryingBody
end

function PLAYER:DropCarriedBody()
    local body = self.DBD.CarryingBody
    if IsValid(body) then
        body:SetMoveType(MOVETYPE_VPHYSICS)
        body:PhysicsInit(SOLID_VPHYSICS)
        self.DBD.CarryingBody = nil
    end
end

-- Очки крови (для убийцы)
function PLAYER:AddBloodPoints(amount)
    if not self.DBD.BloodPoints then
        self.DBD.BloodPoints = 0
    end
    
    self.DBD.BloodPoints = self.DBD.BloodPoints + amount
    
    if CLIENT then
        notification.AddLegacy("+" .. amount .. " очков крови", NOTIFY_GENERIC, 3)
    end
end

function PLAYER:GetBloodPoints()
    return self.DBD.BloodPoints or 0
end

function PLAYER:ResetBloodPoints()
    self.DBD.BloodPoints = 0
end

-- Перки (будут добавлены позже)
function PLAYER:HasPerk(perkName)
    if not self.DBD.Perks then return false end
    
    for _, perk in ipairs(self.DBD.Perks) do
        if perk == perkName then
            return true
        end
    end
    return false
end

function PLAYER:AddPerk(perkName)
    if not self.DBD.Perks then
        self.DBD.Perks = {}
    end
    
    if not self:HasPerk(perkName) then
        table.insert(self.DBD.Perks, perkName)
        self:ChatPrint("Получена перк: " .. perkName)
    end
end

function PLAYER:RemovePerk(perkName)
    if not self.DBD.Perks then return false end
    
    for i, perk in ipairs(self.DBD.Perks) do
        if perk == perkName then
            table.remove(self.DBD.Perks, i)
            return true
        end
    end
    return false
end

function PLAYER:GetPerks()
    return self.DBD.Perks or {}
end

function PLAYER:ClearPerks()
    self.DBD.Perks = {}
end

-- Проверка состояния для взаимодействия
function PLAYER:CanRepair()
    return self:Alive() and 
           self:GetTeam() == TEAM_SURVIVORS and 
           not self:IsInjured() and 
           not self:IsExhausted()
end

function PLAYER:CanUnhook()
    return self:Alive() and 
           self:GetTeam() == TEAM_SURVIVORS and 
           not self:IsInjured()
end

function PLAYER:CanOpenChest()
    return self:Alive() and self:GetTeam() == TEAM_SURVIVORS
end
