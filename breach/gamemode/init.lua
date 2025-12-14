-- breach/gamemode/init.lua
-- Серверная инициализация гейммода

AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

-- --- РЕГИСТРАЦИЯ СЕТЕВЫХ СТРОК (здесь они должны быть) ---
util.AddNetworkString("BreachStartCountdown")
util.AddNetworkString("BreachStartRoundTransition")
util.AddNetworkString("BreachRoundStarted")
util.AddNetworkString("BreachPlayerConnectFadeOut")
-- Добавьте другие строки, если они используются
print("[Breach Gamemode] Network strings registered.")
-- ---

include("shared.lua")
-- include("sv_init.lua") -- Основной серверный файл (если существует; иначе закомментируйте)

-- Загрузка серверных файлов из core
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/core/*.lua", "LUA")) do
    if file:StartWith("sv_") and not file:StartWith("cl_") then -- Загружаем только файлы, начинающиеся с "sv_", но не "cl_"
        include("core/" .. file)
    end
end

-- Загрузка серверных файлов из modules (если есть)
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/modules/*.lua", "LUA")) do
    if file:StartWith("sv_") and not file:StartWith("cl_") then -- Пример: sv_hud.lua
        include("modules/" .. file)
    end
end

-- Инициализация раунда
function GM:Initialize()
    print("Gamemode Breach server initialized!")
    SetGlobalInt("RoundState", ROUND_WAITING)
    SetGlobalFloat("WaitingStartTime", 0)
end

-- Логика управления раундами
local minPlayersToStart = 2  -- Минимальное количество игроков для запуска таймера (измените по необходимости)

hook.Add("Think", "BreachRoundManager", function()
    local roundState = GetGlobalInt("RoundState", ROUND_WAITING)
    local playerCount = #player.GetHumans()  -- Только активные игроки (не боты)

    if roundState == ROUND_WAITING then
        if playerCount >= minPlayersToStart then
            if GetGlobalFloat("WaitingStartTime", 0) == 0 then
                SetGlobalFloat("WaitingStartTime", CurTime())
                SetGlobalInt("WaitingDuration", 120)  -- 2 минуты
                net.Start("BreachStartCountdown")
                net.Broadcast()  -- Отправляем клиентам для запуска звука и отсчёта
            else
                local elapsed = CurTime() - GetGlobalFloat("WaitingStartTime")
                if elapsed >= GetGlobalInt("WaitingDuration", 120) then
                    -- Начинаем переход к раунду с fade in
                    net.Start("BreachStartRoundTransition")
                    net.Broadcast()
                    timer.Simple(2, function()  -- Время на fade in (2 секунды)
                        StartRound()
                    end)
                end
            end
        else
            -- Сброс таймера, если игроков стало меньше
            SetGlobalFloat("WaitingStartTime", 0)
        end
    elseif roundState == ROUND_ACTIVE then
        local elapsed = CurTime() - GetGlobalFloat("RoundStartTime")
        if elapsed >= GetGlobalInt("RoundTimeLimit", 1200) then
            EndRound()
        end
    end
end)

-- Функция запуска раунда
function StartRound()
    SetGlobalInt("RoundState", ROUND_ACTIVE)
    SetGlobalFloat("RoundStartTime", CurTime())
    SetGlobalInt("RoundTimeLimit", ROUND_TIME)  -- 20 минут из shared.lua

    -- Назначение команд и спавн игроков (пример; расширьте с логикой SCP)
    for _, ply in ipairs(player.GetAll()) do
        local randomTeam = math.random(TEAM_SECURITY, TEAM_SCP)  -- Случайная команда (кроме spectator)
        ply:SetTeam(randomTeam)
        ply:Spawn()
    end

    -- Отправляем клиентам сигнал для fade out после fade in
    net.Start("BreachRoundStarted")
    net.Broadcast()
end

-- Функция окончания раунда
function EndRound()
    SetGlobalInt("RoundState", ROUND_ENDING)
    timer.Simple(10, function()  -- 10 секунд на ending phase
        SetGlobalInt("RoundState", ROUND_WAITING)
        SetGlobalFloat("WaitingStartTime", 0)
        -- Сброс карты или другие действия (добавьте по необходимости)
    end)
end

-- Fade out при подключении игрока
hook.Add("PlayerInitialSpawn", "BreachPlayerSpawn", function(ply)
    ply:SetTeam(TEAM_SPECTATOR)
    timer.Simple(0.1, function()  -- Небольшая задержка для стабильности
        net.Start("BreachPlayerConnectFadeOut")
        net.Send(ply)
    end)
end)

-- Другие серверные хуки...