-- cl_round_countdown.lua
-- Клиентская логика для 2-минутного таймера ожидания, звука и эффектов в гейммоде Breach

if CLIENT then

    print("[Breach Countdown Effects] Loading client-side countdown effects...")

    -- --- НАСТРОЙКИ ---
    local COUNTDOWN_SOUND_PATH = "buttons/button17.wav" -- Используем стандартный звук GMod
    local TRANSITION_SOUND_PATH = "hl1/fvox/blip.wav" -- Используем стандартный звук GMod
    local FADE_DURATION = 2.0 -- Длительность эффекта fade-out и fade-in (в секундах)
    local CONNECT_FADE_DURATION = 2.0 -- Длительность эффекта fade-out при подключении (в секундах)
    -- ---

    -- --- ПЕРЕМЕННЫЕ ---
    local countdownEndTime = nil -- Время окончания отсчёта (RealTime)
    local isFading = false
    local fadeStartTime = 0
    local fadeTargetAlpha = 255
    local fadeType = nil -- "countdown_start", "round_start_transition_out", "round_start_transition_in", "connect_fadeout"
    local fadePanel = nil -- Панель для отрисовки эффекта затухания
    -- ---

    -- --- ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ---

    -- Функция для создания/получения панели затухания
    local function GetOrCreateFadePanel()
        if not IsValid(fadePanel) then
            fadePanel = vgui.Create("DPanel")
            fadePanel:SetSize(ScrW(), ScrH())
            fadePanel:SetPos(0, 0)
            fadePanel:SetZPos(9999) -- Очень высокий Z-Order, поверх всего
            fadePanel:SetVisible(false) -- Сначала скрыта
            fadePanel:SetMouseInputEnabled(false)
            fadePanel:SetKeyboardInputEnabled(false)
            fadePanel.Paint = function(self, w, h)
                if not isFading then return end

                local elapsed = RealTime() - fadeStartTime
                local progress = math.Clamp(elapsed / FADE_DURATION, 0, 1)

                local currentAlpha = 0
                if fadeType == "countdown_start" or fadeType == "round_start_transition_out" or fadeType == "connect_fadeout" then
                    -- Fade Out: Alpha увеличивается от 0 до fadeTargetAlpha
                    currentAlpha = fadeTargetAlpha * progress
                elseif fadeType == "round_start_transition_in" then
                    -- Fade In: Alpha уменьшается от fadeTargetAlpha до 0
                    currentAlpha = fadeTargetAlpha * (1 - progress)
                end

                surface.SetDrawColor(0, 0, 0, currentAlpha)
                surface.DrawRect(0, 0, w, h)
            end
        end
        return fadePanel
    end

    -- Функция для запуска эффекта затухания
    local function StartFade(typeOfFade, targetAlpha)
        fadeType = typeOfFade
        fadeTargetAlpha = targetAlpha or 255
        fadeStartTime = RealTime()
        isFading = true
        GetOrCreateFadePanel():SetVisible(true)
        print("[Breach Countdown Effects] Started fade effect: " .. typeOfFade)
    end

    -- Функция для остановки эффекта затухания
    local function StopFade()
        isFading = false
        if IsValid(fadePanel) then
            fadePanel:SetVisible(false)
        end
        fadeType = nil
        print("[Breach Countdown Effects] Stopped fade effect.")
    end

    -- --- СЕТЕВЫЕ СОБЫТИЯ ---

    -- Получить сигнал начать обратный отсчёт
    net.Receive("BreachStartCountdown", function(len)
        print("[Breach Countdown Effects] Received signal to start countdown.")
        local serverStartTime = net.ReadFloat()
        local totalTime = net.ReadInt(32)

        -- Рассчитываем локальное время окончания отсчёта
        -- Учитываем задержку сети (грубо)
        -- local approxNetworkDelay = (RealTime() - CurTime()) / 2 -- Не самый точный способ
        -- local adjustedServerStartTime = serverStartTime + approxNetworkDelay
        -- countdownEndTime = adjustedServerStartTime + totalTime
        -- Более простой способ: сервер отправляет *оставшееся* время
        -- Для этого изменим sv_gm.lua, чтобы он отправлял оставшееся время вместо totalTime
        -- Но мы используем totalTime и serverStartTime.
        -- Попробуем использовать serverStartTime как точку отсчёта, скорректированную на приблизительную задержку
        local clientReceiveTime = RealTime()
        local serverSendTime = CurTime() -- Сервер использует CurTime() для отправки
        local approxLatency = (clientReceiveTime - serverSendTime) / 2 -- Грубая оценка
        local adjustedServerStartTime = serverStartTime + approxLatency
        countdownEndTime = adjustedServerStartTime + totalTime

        -- Воспроизвести звук
        LocalPlayer():EmitSound(COUNTDOWN_SOUND_PATH, 75, 100, 1, CHAN_STATIC)

        -- Применить эффект затухания (по желанию, например, короткий всплеск при *старте*)
        -- StartFade("countdown_start", 100) -- Пример: полупрозрачное затухание
        -- timer.Simple(0.5, StopFade) -- Быстро исчезает
        -- Пока оставим без визуального эффекта при *старте* таймера.
        -- Визуальный эффект будет при *переходе* к раунду.
    end)

    -- Получить сигнал начать переход к раунду (fade-out -> fade-in)
    net.Receive("BreachStartRoundTransition", function(len)
        print("[Breach Countdown Effects] Received signal for round start transition.")
        -- Воспроизвести звук перехода
        LocalPlayer():EmitSound(TRANSITION_SOUND_PATH, 75, 100, 1, CHAN_STATIC)

        -- Применить эффект fade-out
        StartFade("round_start_transition_out", 255)
        timer.Simple(FADE_DURATION, function()
            if fadeType == "round_start_transition_out" then
                -- После fade-out, начать fade-in
                StartFade("round_start_transition_in", 255)
                timer.Simple(FADE_DURATION, StopFade) -- Остановить после fade-in
            end
        end)
    end)

    -- Получить сигнал, что раунд начался (после перехода)
    net.Receive("BreachRoundStarted", function(len)
        print("[Breach Countdown Effects] Received signal that round has started.")
        -- Сбрасываем время отсчёта
        countdownEndTime = nil
        -- Здесь, возможно, нужно обновить HUD или начать отсчёт таймера раунда (20 минут).
        -- Это уже может обрабатываться в cl_hud.lua или breach_elements.lua (если он будет исправлен).
    end)

    -- Получить сигнал применить эффект затухания при подключении
    net.Receive("BreachPlayerConnectFadeOut", function(len)
        print("[Breach Countdown Effects] Received signal for connect fade-out.")
        -- Применить эффект затухания
        StartFade("connect_fadeout", 255)
        timer.Simple(CONNECT_FADE_DURATION, function()
             if fadeType == "connect_fadeout" then
                 StopFade()
             end
        end)
    end)

    -- --- ОТРИСОВКА ТАЙМЕРА ОТСЧЁТА (если он активен) ---
    -- Хук для отрисовки оставшегося времени до начала раунда
    hook.Add("HUDPaint", "DrawBreachCountdownTimer", function()
        if not countdownEndTime then return end -- Если таймер не запущен, не рисуем

        local remainingTime = math.max(0, countdownEndTime - RealTime())
        if remainingTime <= 0 then
            countdownEndTime = nil -- Сбросить таймер, когда он закончился
            return
        end

        local minutes = math.floor(remainingTime / 60)
        local seconds = math.floor(remainingTime % 60)
        local timeStr = string.format("Round Starts In: %02d:%02d", minutes, seconds)

        -- Позиция (например, в центре экрана сверху)
        local x = ScrW() / 2
        local y = 100

        -- Шрифт и цвет (используем надёжные)
        local fontName = "TargetID"
        local textColor = Color(255, 255, 255)

        -- Рисуем текст
        draw.DrawText(timeStr, fontName, x, y, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        -- (Можно добавить фон, обводку и т.д.)
    end)

    print("[Breach Countdown Effects] Client-side countdown effects loaded.")

else -- SERVER
    print("[Breach Countdown Effects] This file should not run on the server.")
end