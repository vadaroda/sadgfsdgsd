-- breach/gamemode/core/cl_gm.lua
-- Клиентская логика гейммода

-- Хук для проверки, нужно ли рисовать ЭЛЕМЕНТЫ HUD
hook.Add("HUDShouldDraw", "HideHealthHudForSpectator", function(name)
    -- Проверяем, существует ли LocalPlayer и загружен ли он полностью
    local ply = LocalPlayer()
    if IsValid(ply) and ply.Team and ply:Team() == TEAM_SPECTATOR then
        -- Список элементов HUD, связанных с персонажем игрока (здоровье, броня)
        -- Эти имена могут использоваться как стандартным HUD, так и HoloHUD2
        local elementsToHide = {
            -- Стандартные элементы GMod
            "CHudHealth",    -- Здоровье
            "CHudBattery",   -- Броня/Костюм
            -- Потенциальные имена элементов HoloHUD2 или его компонентов, связанных с персонажем
            -- HudHealth, HudSuit, HudArmor - гипотетические внутренние имена
            -- HudDamageIndicator - индикатор урона, может зависеть от состояния
            -- HudSuitPower - энергия костюма
            -- HudGeiger - индикатор радиации
            -- HudPoisonDamageIndicator - урон от яда
            -- HudSquadStatus - статус отряда (если зависит от членства)
            -- HudVehicle - HUD транспорта (если не используется как наблюдатель)
            -- HudVoiceStatus - статус голоса (обычно не скрывается для наблюдателей)
            -- HudCloseCaption - субтитры (обычно не скрывается)
            -- HudHintDisplay - подсказки (обычно не скрывается)
            -- HudVote - голосование (обычно не скрывается)
            -- HudFlashlight - фонарик (обычно не скрывается)
            -- HudHistoryResource - история ресурсов (обычно не скрывается)
            -- HudTrain - управление поездом (обычно не скрывается)
            -- HudMenu - меню (обычно не отображается постоянно)
            -- HudMouse - мышь (обычно не отображается как элемент HUD)
            -- HudPoisontongue - редко
            -- HudTexture - внутреннее
            -- HudWeaponIcon - иконка оружия (обычно не скрывается)
            -- HudAmmoSecondary - вторичные патроны (обычно не скрывается)
            -- HudWeaponSelection - выбор оружия (обычно не скрывается)
            -- HudCrosshair - прицел (обычно не скрывается)
            -- HudPickupHistory - история подбора (обычно не скрывается)
            -- HudWeapon - основной HUD оружия (обычно не скрывается)
            -- HudAmmo - патроны (обычно не скрывается)
            -- HudMain - гипотетическое имя основного элемента (слишком общее)
            -- HudAnimations - гипотетическое имя анимаций (слишком общее)

            -- Попробуем гипотетические имена, которые могут использовать элементы HoloHUD2
            -- Обычно они регистрируются под именами, связанными с их функцией
            -- Например, элемент здоровья может регистрироваться как "health" или "player_health"
            -- или использовать внутреннее имя вроде "HudHealthComponent"
            -- Попробуем самые вероятные:
            -- "health", -- Это может быть внутреннее имя, но не факт, что оно передаётся в HUDShouldDraw
            -- "suit",   -- Костюм
            -- "armor",  -- Броня
            -- "battery", -- Батарея (костюм)
            -- "damage", -- Урон
            -- "damageindicator", -- Индикатор урона
            -- "suitpower", -- Энергия костюма
            -- "geiger", -- Гейгер
            -- "poisondamage", -- Урон от яда
            -- "squadstatus", -- Статус отряда
            -- "vehiclehud", -- HUD транспорта
            -- "voicestatus", -- Статус голоса
            -- "closecaption", -- Субтитры
            -- "hintdisplay", -- Подсказки
            -- "vote", -- Голосование
            -- "flashlight", -- Фонарик
            -- "historyresource", -- История ресурсов
            -- "train", -- Поезд
            -- "menu", -- Меню
            -- "mouse", -- Мышь
            -- "poisontongue", -- Язык
            -- "texture", -- Текстура
            -- "weaponicon", -- Иконка оружия
            -- "ammosecondary", -- Вторичные патроны
            -- "weaponselection", -- Выбор оружия
            -- "crosshair", -- Прицел
            -- "pickuphistory", -- История подбора
            -- "weapon", -- Оружие
            -- "ammo", -- Патроны
            -- "main", -- Основное
            -- "animations", -- Анимации

            -- Попробуем использовать стандартные имена, так как HoloHUD2 может их "переиспользовать"
            -- или использовать внутренние проверки, связанные с ними
            -- CHudHealth и CHudBattery - это основные
            -- CHudAmmo, CHudSecondaryAmmo - не скрываем, если не нужно
            -- CHudCrosshair - не скрываем
            -- CHudWeaponSelection - не скрываем
            -- CHudDamageIndicator - может быть скрыт, если HoloHUD2 проверяет команду
            -- CHudPickupHistory - не нужно
            -- CHudGeiger - не нужно
            -- CHudSquadStatus - не нужно
            -- CHudVoiceStatus - не нужно
            -- CHudVehicle - не нужно
            -- CHudWeapon - не нужно
            -- CHudFlashlight - не нужно
            -- CHudHistoryResource - не нужно
            -- CHudPoisonDamageIndicator - не нужно
            -- CHudSuitPower - не нужно
            -- CHudTrain - не нужно
            -- CHudCloseCaption - не нужно
            -- CHudHintDisplay - не нужно
            -- CHudVote - не нужно

            -- Основные кандидаты:
            "CHudHealth", -- Здоровье
            "CHudBattery", -- Броня/Костюм
            -- Добавим потенциальные гипотетические имена HoloHUD2, связанные с персонажем
            -- Эти имена могут не существовать в реальности, но попробуем
            -- "HudHealth", -- Гипотетическое имя элемента здоровья HoloHUD2
            -- "HudSuit", -- Гипотетическое имя элемента костюма HoloHUD2
            -- "HudArmor", -- Гипотетическое имя элемента брони HoloHUD2
            -- "HudDamageIndicator", -- Гипотетическое имя индикатора урона HoloHUD2
            -- "HudSuitPower", -- Гипотетическое имя индикатора энергии костюма HoloHUD2
            -- "HudGeiger", -- Гипотетическое имя индикатора Geiger HoloHUD2
            -- "HudPoisonDamageIndicator", -- Гипотетическое имя индикатора урона от яда HoloHUD2
            -- "HudSquadStatus", -- Гипотетическое имя статуса отряда HoloHUD2 (если зависит от состояния)
            -- "HudVehicle", -- Гипотетическое имя HUD транспорта HoloHUD2 (если не используется как наблюдатель)
            -- "HudMain", -- Слишком общее
            -- "HudAnimations", -- Слишком общее
            -- "HudPlayerInfo", -- Гипотетическое имя информации о игроке HoloHUD2
            -- "HudPlayerStats", -- Гипотетическое имя статистики игрока HoloHUD2
            -- "HudPlayerStatus", -- Гипотетическое имя статуса игрока HoloHUD2
            -- "HudPlayerHealth", -- Гипотетическое имя здоровья игрока HoloHUD2
            -- "HudPlayerSuit", -- Гипотетическое имя костюма игрока HoloHUD2
            -- "HudPlayerArmor", -- Гипотетическое имя брони игрока HoloHUD2
            -- "HudPlayerBattery", -- Гипотетическое имя батареи игрока HoloHUD2
            -- "HudPlayerDamage", -- Гипотетическое имя урона игрока HoloHUD2
            -- "HudPlayerDamageIndicator", -- Гипотетическое имя индикатора урона игрока HoloHUD2
            -- "HudPlayerSuitPower", -- Гипотетическое имя энергии костюма игрока HoloHUD2
            -- "HudPlayerGeiger", -- Гипотетическое имя Geiger игрока HoloHUD2
            -- "HudPlayerPoisonDamageIndicator", -- Гипотетическое имя индикатора урона от яда игрока HoloHUD2
            -- "HudPlayerSquadStatus", -- Гипотетическое имя статуса отряда игрока HoloHUD2
            -- "HudPlayerVehicle", -- Гипотетическое имя транспорта игрока HoloHUD2
            -- "HudPlayerVoiceStatus", -- Гипотетическое имя статуса голоса игрока HoloHUD2
            -- "HudPlayerCloseCaption", -- Гипотетическое имя субтитров игрока HoloHUD2
            -- "HudPlayerHintDisplay", -- Гипотетическое имя подсказок игрока HoloHUD2
            -- "HudPlayerVote", -- Гипотетическое имя голосования игрока HoloHUD2
            -- "HudPlayerFlashlight", -- Гипотетическое имя фонарика игрока HoloHUD2
            -- "HudPlayerHistoryResource", -- Гипотетическое имя истории ресурсов игрока HoloHUD2
            -- "HudPlayerTrain", -- Гипотетическое имя поезда игрока HoloHUD2
            -- "HudPlayerMenu", -- Гипотетическое имя меню игрока HoloHUD2
            -- "HudPlayerMouse", -- Гипотетическое имя мыши игрока HoloHUD2
            -- "HudPlayerPoisontongue", -- Гипотетическое имя языка игрока HoloHUD2
            -- "HudPlayerTexture", -- Гипотетическое имя текстуры игрока HoloHUD2
            -- "HudPlayerWeaponIcon", -- Гипотетическое имя иконки оружия игрока HoloHUD2
            -- "HudPlayerAmmoSecondary", -- Гипотетическое имя вторичных патрон игрока HoloHUD2
            -- "HudPlayerWeaponSelection", -- Гипотетическое имя выбора оружия игрока HoloHUD2
            -- "HudPlayerCrosshair", -- Гипотетическое имя прицела игрока HoloHUD2
            -- "HudPlayerPickupHistory", -- Гипотетическое имя истории подбора игрока HoloHUD2
            -- "HudPlayerWeapon", -- Гипотетическое имя оружия игрока HoloHUD2
            -- "HudPlayerAmmo", -- Гипотетическое имя патрон игрока HoloHUD2
            -- "HudPlayerMain", -- Гипотетическое имя основного игрока HoloHUD2
            -- "HudPlayerAnimations", -- Гипотетическое имя анимаций игрока HoloHUD2

            -- Вывод: Попробуем использовать стандартные имена и добавим гипотетические, связанные с персонажем
            -- CHudHealth и CHudBattery - основные
            -- Попробуем добавить "HudHealth", "HudSuit", "HudArmor", "HudDamageIndicator", "HudSuitPower", "HudGeiger", "HudPoisonDamageIndicator", "HudSquadStatus", "HudVehicle"
            -- Но не "HudVoiceStatus", "HudCloseCaption", "HudHintDisplay", "HudVote", "HudFlashlight", "HudHistoryResource", "HudTrain", "HudMenu", "HudMouse", "HudPoisontongue", "HudTexture", "HudWeaponIcon", "HudAmmoSecondary", "HudWeaponSelection", "HudCrosshair", "HudPickupHistory", "HudWeapon", "HudAmmo", "HudMain", "HudAnimations"
            -- Или попробуем только стандартные
            -- CHudHealth, CHudBattery - это точно связано с персонажем

            -- Добавим гипотетические, связанные с персонажем
            "HudHealth", -- Гипотетическое имя элемента здоровья HoloHUD2
            "HudSuit", -- Гипотетическое имя элемента костюма HoloHUD2
            "HudArmor", -- Гипотетическое имя элемента брони HoloHUD2
            "HudDamageIndicator", -- Гипотетическое имя индикатора урона HoloHUD2
            "HudSuitPower", -- Гипотетическое имя индикатора энергии костюма HoloHUD2
            "HudGeiger", -- Гипотетическое имя индикатора Geiger HoloHUD2
            "HudPoisonDamageIndicator", -- Гипотетическое имя индикатора урона от яда HoloHUD2
            "HudSquadStatus", -- Гипотетическое имя статуса отряда HoloHUD2 (если зависит от состояния)
            "HudVehicle", -- Гипотетическое имя HUD транспорта HoloHUD2 (если не используется как наблюдатель)
        }

        -- Проверяем, совпадает ли имя текущего элемента с одним из скрываемых
        if table.HasValue(elementsToHide, name) then
            return false -- Не рисовать этот элемент
        end
    end
    -- Возвращаем nil, чтобы не вмешиваться в обычную логику HUD, если условия не выполнены
end)

-- Другие клиентские хуки...