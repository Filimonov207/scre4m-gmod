AddCSLuaFile()

ENT.Base = "base_entity"
ENT.Type = "anim"
ENT.PrintName = "Сундук"
ENT.Author = "DBD Mode"
ENT.Category = "DBD"
ENT.Spawnable = true
ENT.AdminOnly = false

function ENT:SetupDataTables()
    self:NetworkVar("Bool", 0, "IsOpened")
    self:NetworkVar("Int", 0, "ItemType")
end

if CLIENT then
    function ENT:Draw()
        self:DrawModel()
        
        if not self:GetIsOpened() then
            local pos = self:GetPos() + Vector(0, 0, 30)
            local angle = self:GetAngles()
            
            cam.Start3D2D(pos, Angle(0, angle.y, 90), 1)
                draw.SimpleText("Нажмите E чтобы открыть", "DermaDefault", 0, 0, Color(255, 255, 0, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end
end

if SERVER then
    function ENT:Initialize()
        self:SetModel("models/props_c17/lockers_left01a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        
        self:SetIsOpened(false)
        self:SetItemType(math.random(1, 3)) -- 1: аптечка, 2: фонарик, 3: инструменты
        
        self.items = {
            [1] = "item_medkit",
            [2] = "item_flashlight",
            [3] = "item_toolbox"
        }
    end
    
    function ENT:Open(player)
        if self:GetIsOpened() then return false end
        
        self:SetIsOpened(true)
        
        local itemType = self:GetItemType()
        local itemName = self.items[itemType]
        
        -- Создаем предмет в инвентаре игрока
        player:GiveItem(itemName)
        
        for _, ply in ipairs(player.GetAll()) do
            ply:ChatPrint(player:Nick() .. " получил предмет из сундука!")
        end
        
        return true
    end
    
    function ENT:OnTakeDamage(dmginfo)
        return true
    end
end
