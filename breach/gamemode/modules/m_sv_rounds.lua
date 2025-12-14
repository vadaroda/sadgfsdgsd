-- breach/gamemode/modules/m_sv_rounds.lua
-- Модуль управления раундами

local roundTimer = nil
local roundState = ROUND_WAITING

-- Установить глобальное состояние раунда
local function SetRoundState(state)
    roundState = state
    SetGlobalInt("RoundState", state)
    print("[ROUNDS] Round State changed to: " .. state)
end

-- Проверить, можно ли начать раунд
local function CanStartRound()
    local playerCount = #player.GetAll()
    return playerCount >= 2
end

-- Перезапустить раунд (переход в ожидание)
local function RestartRound()
    print("[ROUNDS] Restarting Round...")

    -- Убить всех живых игроков
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:Alive() then
            ply:KillSilent() -- Убить без анимации смерти
        end
    end

    -- Вернуть всех в наблюдатели
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            ply:SetTeam(TEAM_SPECTATOR)
            ply:Spectate(OBS_MODE_ROAMING)
            ply:SpectateEntity(nil)
            ply:StripWeapons() -- Убрать оружие
            ply:StripAmmo()    -- Убрать патроны
        end
    end

    SetRoundState(ROUND_WAITING) -- Установить состояние ожидания

    -- Проверить снова, можно ли начать (на случай, если кто-то вышел)
    timer.Simple(1, function() -- Небольшая задержка, чтобы обновились данные
        if CanStartRound() then
            StartRound()
        end
    end)
end

-- Завершить раунд
local function EndRound()
    if roundState ~= ROUND_ACTIVE then return end -- Не завершать, если не активен

    print("[ROUNDS] Ending Round...")
    SetRoundState(ROUND_ENDING) -- Установить состояние завершения

    -- Через короткое время перезапустить
    timer.Simple(5, function() -- Ждем 5 секунд перед перезапуском
        RestartRound()
    end)
end

-- Начать раунд
local function StartRound()
    if roundState ~= ROUND_WAITING then return end -- Не начинать, если не ждем

    if not CanStartRound() then
        print("[ROUNDS] Cannot start round: Not enough players.")
        return
    end

    print("[ROUNDS] Starting Round...")
    SetRoundState(ROUND_ACTIVE) -- Установить состояние активного раунда
    SetGlobalFloat("RoundStartTime", CurTime()) -- Установить время начала раунда
    -- УСТАНОВИТЬ ГЛОБАЛЬНОЕ ЗНАЧЕНИЕ ROUND_TIME
    SetGlobalInt("RoundTimeLimit", ROUND_TIME) -- <<< ЭТА СТРОКА ВАЖНА

    -- Простой пример распределения: первый -> Security, второй -> Class-D, остальные -> SCP или оставить наблюдателем?
    local players = {}
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:Team() == TEAM_SPECTATOR then
            table.insert(players, ply)
        end
    end

    if #players >= 2 then
        if players[1] then players[1]:SetTeam(TEAM_SECURITY) end
        if players[2] then players[2]:SetTeam(TEAM_CLASSD) end
        -- Игроки[3] и далее могут стать SCP или остаться наблюдателями
    end

    -- После распределения ролей - спауним всех
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            ply:Spawn() -- Вызовет PlayerSpawn, который проверит команду и состояние
        end
    end

    -- Запустить таймер раунда
    if roundTimer then
        timer.Remove("BreachRoundTimer") -- Удаляем старый таймер, если он был
    end
    roundTimer = "BreachRoundTimer"
    -- Используем анонимную функцию, чтобы гарантировать вызов EndRound
    timer.Create(roundTimer, ROUND_TIME, 1, function() EndRound() end)
end

-- Хук на подключение игрока - проверить, нужно ли начать раунд
hook.Add("PlayerInitialSpawn", "CheckStartRoundOnJoin", function(ply)
    print("[ROUNDS] PlayerInitialSpawn hook called for " .. ply:Nick()) -- <<< ДОБАВИТЬ ЭТУ СТРОКУ для отладки
    timer.Simple(1, function() -- Даем время на полное подключение
        print("[ROUNDS] Checking round start after PlayerInitialSpawn for " .. ply:Nick()) -- <<< ДОБАВИТЬ ЭТУ СТРОКУ для отладки
        if roundState == ROUND_WAITING and CanStartRound() then
            print("[ROUNDS] Conditions met, calling StartRound") -- <<< ДОБАВИТЬ ЭТУ СТРОКУ для отладки
            StartRound()
        end
    end)
end)

-- Инициализация: Устанавливаем начальное состояние
hook.Add("InitPostEntity", "InitializeRoundSystem", function()
    print("[ROUNDS] InitPostEntity hook called, initializing round system.")
    SetRoundState(ROUND_WAITING) -- Убедиться, что стартуем в состоянии ожидания
    SetGlobalInt("RoundTimeLimit", ROUND_TIME) -- <<< ЭТА СТРОКА ВАЖНА
    print("[ROUNDS] Round System Initialized. State: Waiting. Time Limit: " .. ROUND_TIME)
end)

-- --- ХУКИ ДЛЯ HOLOHUD2 ---
-- Хук для получения времени раунда (в секундах, оставшихся до конца)
hook.Add("GetTime", "BreachGetTime", function()
    local roundState = GetGlobalInt("RoundState", ROUND_WAITING)
    if roundState == ROUND_ACTIVE then
        local roundStartTime = GetGlobalFloat("RoundStartTime", CurTime())
        local roundTimeLimit = GetGlobalInt("RoundTimeLimit", 1200) -- Используем глобально установленное значение, 1200 как fallback
        local elapsed = CurTime() - roundStartTime
        local remainingTime = math.max(0, roundTimeLimit - elapsed)
        return remainingTime -- Возвращаем оставшееся время в секундах
    elseif roundState == ROUND_WAITING then
        return -1 -- Возвращаем -1 или nil, чтобы показать "Waiting..." (HoloHUD2 может отображать как 00:00 или не отображать)
    elseif roundState == ROUND_ENDING then
        return -2 -- Возвращаем -2, чтобы показать "Ending..." (если HoloHUD2 поддерживает)
    else
        return -3 -- Ошибка
    end
end)

-- Хук для определения, нужно ли рисовать таймер
hook.Add("ShouldDrawTimer", "BreachShouldDrawTimer", function()
    local roundState = GetGlobalInt("RoundState", ROUND_WAITING)
    -- Рисуем таймер, только если раунд активен
    return roundState == ROUND_ACTIVE
end)

print("[ROUNDS] Round Module Loaded.")