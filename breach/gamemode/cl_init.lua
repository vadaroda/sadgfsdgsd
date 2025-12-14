-- breach/gamemode/cl_init.lua
-- Клиентская инициализация гейммода

include("shared.lua")
-- include("core/cl_round_countdown.lua")  -- Если файл существует; иначе закомментируйте

-- Клиентская часть гейммода

-- Загрузка клиентских файлов из core
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/core/*.lua", "LUA")) do
    if file:StartWith("cl_") then -- Загружаем только файлы, начинающиеся с "cl_"
        include("core/" .. file)
    end
end

-- Загрузка клиентских файлов из modules (если есть)
for _, file in ipairs(file.Find(GM.FolderName .. "/gamemode/modules/*.lua", "LUA")) do
    if file:StartWith("cl_") then -- Пример: cl_hud.lua
        include("modules/" .. file)
    end
end

-- --- ГЛОБАЛЬНОЕ ОТКЛЮЧЕНИЕ ТАБЛИЦЫ ИГРОКОВ ---
hook.Add("ScoreboardShow", "BreachDisableGlobalScoreboard", function()
    return false
end)

hook.Add("ScoreboardHide", "BreachHideGlobalScoreboard", function()
    return true
end)

print("[Breach Gamemode] Global scoreboard disabled via hooks.")

-- --- Логика fade эффектов ---
local fadeAlpha = 0
local fadeStartTime = 0
local fadeDuration = 2  -- Длительность fade (2 секунды)
local isFadeIn = false  -- true = fade in (затемнение), false = fade out (раstemнение)

function StartFade(fadeIn)
    fadeStartTime = CurTime()
    isFadeIn = fadeIn
    if fadeIn then
        fadeAlpha = 0  -- Начинаем с прозрачного
    else
        fadeAlpha = 255  -- Начинаем с чёрного
    end
end

hook.Add("HUDPaint", "BreachFadeEffect", function()
    if fadeAlpha > 0 then
        surface.SetDrawColor(0, 0, 0, fadeAlpha)
        surface.DrawRect(0, 0, ScrW(), ScrH())
    end
end)

hook.Add("Think", "BreachFadeThink", function()
    if fadeStartTime > 0 then
        local elapsed = CurTime() - fadeStartTime
        local fraction = math.Clamp(elapsed / fadeDuration, 0, 1)
        if isFadeIn then
            fadeAlpha = 255 * fraction
        else
            fadeAlpha = 255 * (1 - fraction)
        end
        if elapsed >= fadeDuration then
            fadeStartTime = 0
            if not isFadeIn then
                fadeAlpha = 0
            end
        end
    end
end)

-- Net receivers для fade и звука
net.Receive("BreachPlayerConnectFadeOut", function()
    StartFade(false)  -- Fade out (раstemнение) при подключении
end)

net.Receive("BreachStartCountdown", function()
    surface.PlaySound("ambient/alarms/warningbell1.wav")  -- Пример звука; замените на ваш (играет при старте отсчёта 2 мин)
end)

net.Receive("BreachStartRoundTransition", function()
    StartFade(true)  -- Fade in (затемнение) перед стартом раунда
end)

net.Receive("BreachRoundStarted", function()
    StartFade(false)  -- Fade out (раstemнение) после старта раунда
end)

-- Другие клиентские хуки...