-- Автозагрузка для режима Dead By Daylight

if SERVER then
    print("[DBD] Загрузка серверных файлов...")
    
    -- Добавляем файлы для клиента
    AddCSLuaFile("entities/dbd_generator/shared.lua")
    AddCSLuaFile("entities/dbd_hook/shared.lua")
    AddCSLuaFile("entities/dbd_chest/shared.lua")
    AddCSLuaFile("weapons/weapon_dbd_knife/shared.lua")
end

print("[DBD] Dead By Daylight режим загружен!")
