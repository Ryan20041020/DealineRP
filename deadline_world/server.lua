local currentWeather = "EXTRASUNNY"
local currentTime = {h = 12, m = 0}

-- Applique la météo quand un joueur se connecte
RegisterNetEvent('deadline_world:requestSync')
AddEventHandler('deadline_world:requestSync', function()
    TriggerClientEvent('deadline_world:updateWeather', source, currentWeather)
    TriggerClientEvent('deadline_world:updateTime', source, currentTime.h, currentTime.m)
end)

-- Reçoit l'ordre du menu et diffuse à tout le monde
RegisterNetEvent('deadline_world:changeWeather')
AddEventHandler('deadline_world:changeWeather', function(weather)
    currentWeather = weather
    TriggerClientEvent('deadline_world:updateWeather', -1, currentWeather)
end)

RegisterNetEvent('deadline_world:changeTime')
AddEventHandler('deadline_world:changeTime', function(hour, minute)
    currentTime.h = hour
    currentTime.m = minute
    TriggerClientEvent('deadline_world:updateTime', -1, hour, minute)
end)