-- breach/gamemode/core/sv_gm.lua
-- Серверная логика гейммода

-- Константы для состояний раунда (согласованы с shared.lua)
ROUND_WAITING = 0
ROUND_ACTIVE = 1
ROUND_ENDING = 2

-- Константы
REQUIRED_PLAYERS = 2
COUNTDOWN_TIME = 2 * 60 -- 2 минуты в секундах

-- Переменные
local roundState = ROUND_WAITING
local countdownTimerActive = false
local roundStartTime = 0
local countdownEndTime = 0

-- Установить глобальное состояние раунда
local function SetRoundState(newState)
    roundState = newState
    SetGlobalInt("RoundState", newState)
    print("Round State changed to: " .. newState)
end

-- Функция проверки количества игроков (была nil, теперь определена)
local function AreEnoughPlayersConnected()
    return #player.GetHumans() >= REQUIRED_PLAYERS  -- Только реальные игроки, без ботов
end

-- Запуск таймера отсчёта
local function StartCountdownTimer()
    if countdownTimerActive then return end
    countdownTimerActive = true
    countdownEndTime = CurTime() + COUNTDOWN_TIME
    SetGlobalFloat("WaitingStartTime", CurTime())
    SetGlobalInt("WaitingDuration", COUNTDOWN_TIME)
    net.Start("BreachStartCountdown")
    net.Broadcast()
    print("Countdown started: 2 minutes until round begins.")
end

-- Остановка таймера отсчёта
local function StopCountdownTimer()
    countdownTimerActive = false
    countdownEndTime = 0
    SetGlobalFloat("WaitingStartTime", 0)
    print("Countdown stopped: Not enough players.")
end

-- Запуск раунда
local function StartRound()
    SetRoundState(ROUND_ACTIVE)
    SetGlobalFloat("RoundStartTime", CurTime())
    SetGlobalInt("RoundTimeLimit", ROUND_TIME)  -- Из shared.lua

    -- Назначение команд и спавн (расширьте с SCP-логикой)
    for _, ply in ipairs(player.GetAll()) do
        if ply:Team() == TEAM_SPECTATOR then
            local randomTeam = math.random(TEAM_SECURITY, TEAM_SCP)  -- Случайная роль
            ply:SetTeam(randomTeam)
            ply:UnSpectate()
            ply:Spawn()
        end
    end

    net.Start("BreachRoundStarted")
    net.Broadcast()
    print("Round started!")
end

-- Окончание раунда
local function EndRound()
    SetRoundState(ROUND_ENDING)
    timer.Simple(10, function()
        SetRoundState(ROUND_WAITING)
        SetGlobalFloat("WaitingStartTime", 0)
        -- Сброс игроков в spectator (расширьте по необходимости)
        for _, ply in ipairs(player.GetAll()) do
            ply:SetTeam(TEAM_SPECTATOR)
            ply:Spectate(OBS_MODE_ROAMING)
            ply:StripWeapons()
        end
        print("Round ended. Back to waiting.")
    end)
end

-- --- Обработка подключения игрока ---
function GM:PlayerInitialSpawn(ply)
    print(ply:Nick() .. " joined the game.")

    -- Устанавливаем игрока в команду наблюдателей
    ply:SetTeam(TEAM_SPECTATOR)
    -- Переводим в режим наблюдения
    ply:Spectate(OBS_MODE_ROAMING)
    ply:SpectateEntity(nil)
    ply:StripWeapons()  -- Убираем оружие
    ply:SetMoveType(MOVETYPE_NOCLIP)  -- Noclip для свободного полёта

    -- --- ЭФФЕКТ ЗАТУХАНИЯ ПРИ ПОДКЛЮЧЕНИИ ---
    net.Start("BreachPlayerConnectFadeOut")
    net.Send(ply)
    -- ---

    -- Сообщение игроку
    ply:ChatPrint("You are currently a spectator. Waiting for the next round to begin...")

    -- Проверяем, нужно ли запустить/остановить таймер ожидания
    if AreEnoughPlayersConnected() and roundState == ROUND_WAITING then
        StartCountdownTimer()
    elseif not AreEnoughPlayersConnected() and countdownTimerActive then
        StopCountdownTimer()
    end
end

-- Обработка отключения игрока
function GM:PlayerDisconnected(ply)
    print(ply:Nick() .. " left the game.")
    if not AreEnoughPlayersConnected() and countdownTimerActive then
        StopCountdownTimer()
    end
end

-- Предотвращаем спавн в spectator (если пытается)
function GM:PlayerSpawn(ply)
    if ply:Team() == TEAM_SPECTATOR then
        ply:Spectate(OBS_MODE_ROAMING)
        ply:SetMoveType(MOVETYPE_NOCLIP)
        ply:StripWeapons()
        return  -- Не спавним как игрока
    end
    -- Нормальный спавн для других команд (расширьте)
end

-- Отключаем +use для spectator
function GM:PlayerUse(ply, ent)
    if ply:Team() == TEAM_SPECTATOR then
        return false  -- Запрещаем использование
    end
    return true
end

-- Основной цикл для управления раундом
hook.Add("Think", "BreachRoundManager", function()
    if roundState == ROUND_WAITING then
        if countdownTimerActive and CurTime() >= countdownEndTime then
            countdownTimerActive = false
            -- Начинаем переход с fade in
            net.Start("BreachStartRoundTransition")
            net.Broadcast()
            timer.Simple(2, StartRound)  -- 2 секунды на fade
        end
    elseif roundState == ROUND_ACTIVE then
        local elapsed = CurTime() - GetGlobalFloat("RoundStartTime")
        if elapsed >= GetGlobalInt("RoundTimeLimit") then
            EndRound()
        end
    end
end)

-- Инициализация: Устанавливаем начальное состояние
hook.Add("InitPostEntity", "InitializeBreachRoundSystem", function()
    SetRoundState(ROUND_WAITING)
    print("Round System Initialized. State: Waiting For Players.")
end)

print("Breach Server GM Core Loaded.")