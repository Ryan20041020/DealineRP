local isMenuOpen = false

-- Variables pour stocker l'heure et la météo actuelles
local currentHour = 12
local currentMinute = 0
local currentWeather = "EXTRASUNNY"

-- Demande la synchro au démarrage
Citizen.CreateThread(function()
    TriggerServerEvent('deadline_world:requestSync')
    -- Désactive le chat au démarrage (comme demandé précédemment)
    TriggerEvent('chat:display', false)
end)

-- --- RÉCEPTION DES DONNÉES DU SERVEUR ---

RegisterNetEvent('deadline_world:updateWeather')
AddEventHandler('deadline_world:updateWeather', function(weather)
    currentWeather = weather
    -- On force la transition météo
    ClearOverrideWeather()
    ClearWeatherTypePersist()
    SetWeatherTypeOverTime(weather, 15.0)
    Citizen.Wait(100)
    SetWeatherTypeNowPersist(weather)
    SetWeatherTypeNow(weather)
    SetWeatherTypePersist(weather)
end)

RegisterNetEvent('deadline_world:updateTime')
AddEventHandler('deadline_world:updateTime', function(h, m)
    currentHour = h
    currentMinute = m
end)

-- --- BOUCLE DE FORÇAGE (ANTI-CONFLICT) ---
-- C'est cette partie qui empêche le jour de revenir
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0) -- On force à CHAQUE image du jeu
        
        -- Force l'heure
        NetworkOverrideClockTime(currentHour, currentMinute, 0)
        
        -- Force la météo (optionnel, évite les scintillements)
        SetWeatherTypePersist(currentWeather)
        SetWeatherTypeNowPersist(currentWeather)
        SetWeatherTypeNow(currentWeather)
        SetOverrideWeather(currentWeather)
    end
end)


-- --- GESTION DU MENU ---

function ToggleMenu(state)
    isMenuOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({ type = state and "open" or "close" })
end

RegisterNUICallback('close', function(data, cb) ToggleMenu(false) cb('ok') end)

RegisterNUICallback('action', function(data, cb)
    if data.action == 'weather' then
        TriggerServerEvent('deadline_world:changeWeather', data.value)
    elseif data.action == 'time' then
        TriggerServerEvent('deadline_world:changeTime', tonumber(data.h), 0)
    elseif data.action == 'blackout' then
        SetBlackout(data.value)
    end
    cb('ok')
end)

RegisterKeyMapping('world_menu', 'Menu Météo', 'keyboard', 'F10')
RegisterCommand('world_menu', function() ToggleMenu(not isMenuOpen) end)