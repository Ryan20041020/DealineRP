local isMenuOpen = false

RegisterNetEvent('deadline_admin:openMenu')
AddEventHandler('deadline_admin:openMenu', function(resources, players)
    isMenuOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "open",
        resources = resources,
        players = players
    })
end)

RegisterNetEvent('deadline_admin:teleport')
AddEventHandler('deadline_admin:teleport', function(coords)
    SetEntityCoords(PlayerPedId(), coords.x, coords.y, coords.z)
end)

RegisterNUICallback('doPlayer', function(data, cb)
    TriggerServerEvent('deadline_admin:playerAction', data.id, data.type)
    cb('ok')
end)

RegisterNUICallback('doResource', function(data, cb)
    TriggerServerEvent('deadline_admin:resourceAction', data.name, data.type)
    cb('ok')
end)

RegisterNUICallback('close', function(data, cb)
    isMenuOpen = false
    SetNuiFocus(false, false)
    cb('ok')
end)