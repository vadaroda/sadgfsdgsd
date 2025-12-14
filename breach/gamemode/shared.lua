-- breach/gamemode/shared.lua
print("Breach shared.lua loaded")

GM.Name = "Breach"
GM.Author = "Your Name"
GM.Email = ""
GM.Website = ""

-- Определение команд (Teams) - Убедимся, что значения уникальны и не пересекаются
TEAM_SPECTATOR = 10
TEAM_SECURITY = 11
TEAM_CLASSD   = 12
TEAM_SCP      = 13

-- Определение состояний раунда
ROUND_WAITING = 0
ROUND_ACTIVE  = 1
ROUND_ENDING  = 2

-- Константы
ROUND_TIME = 20 * 60 -- 20 минут в секундах

-- Регистрация команд - Добавим принты для проверки
print("Setting up teams...")
team.SetUp(TEAM_SPECTATOR, "Spectators", Color(200, 200, 200, 255))
team.SetUp(TEAM_SECURITY, "Security Personnel", Color(0, 0, 255, 255))
team.SetUp(TEAM_CLASSD, "Class-D Personnel", Color(255, 165, 0, 255)) -- Orange
team.SetUp(TEAM_SCP, "SCP Objects", Color(255, 0, 0, 255))
print("Teams set up.")

function GM:Initialize()
    print("Gamemode Breach initialized!")
    -- Убираем вызов родительского Initialize, чтобы не было конфликта с пустым гейммодом
    -- self.BaseClass.Initialize(self) -- <<< ЗАКОММЕНТИРОВАТЬ ЭТУ СТРОКУ
end

-- Упрощённая загрузка файлов
local function IncludeFile(path)
    if SERVER then
        AddCSLuaFile(path)
    end
    include(path)
end

-- Загрузка файлов из core
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/core/*.lua", "LUA")) do
    if file:StartWith("sh_") then -- Загружаем файлы, начинающиеся с "sh_"
        include("core/" .. file)
    elseif SERVER and file:StartWith("sv_") then -- На сервере загружаем файлы, начинающиеся с "sv_"
        include("core/" .. file)
    elseif CLIENT and file:StartWith("cl_") then -- На клиенте загружаем файлы, начинающиеся с "cl_"
        include("core/" .. file)
    end
end

-- Загрузка файлов из modules (если есть)
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/modules/*.lua", "LUA")) do
    if file:StartWith("sh_") then
        include("modules/" .. file)
    elseif SERVER and file:StartWith("sv_") then
        include("modules/" .. file)
    elseif CLIENT and file:StartWith("cl_") then
        include("modules/" .. file)
    end
end

-- Загрузка файла со списком предметов (временно уберём, если он пуст или вызывает ошибки)
-- IncludeFile("config/items_spawnlist.lua")
print("Shared.lua finished loading.")
