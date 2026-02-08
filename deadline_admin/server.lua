-- Commande Maître
RegisterCommand('admin', function(source)
    local src = source
    local resourceList = {}
    local playerList = {}

    -- 1. Récupère les scripts
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if string.match(res, "deadline") then
            table.insert(resourceList, { name = res, status = GetResourceState(res) })
        end
    end

    -- 2. Récupère les joueurs
    for _, id in ipairs(GetPlayers()) do
        table.insert(playerList, {
            id = id,
            name = GetPlayerName(id),
            ping = GetPlayerPing(id)
        })
    end
    
    TriggerClientEvent('deadline_admin:openMenu', src, resourceList, playerList)
end, true)

-- ACTIONS SUR LES JOUEURS
RegisterNetEvent('deadline_admin:playerAction')
AddEventHandler('deadline_admin:playerAction', function(targetId, action)
    local src = source
    if action == "kick" then
        DropPlayer(targetId, "Expulsé par un modérateur Arkolios.")
    elseif action == "revive" then
        TriggerClientEvent('deadline_death:adminRevive', targetId)
    elseif action == "goto" then
        local targetPed = GetPlayerPed(targetId)
        local coords = GetEntityCoords(targetPed)
        TriggerClientEvent('deadline_admin:teleport', src, coords)
    end
end)

-- ACTIONS SUR LES RESSOURCES
RegisterNetEvent('deadline_admin:resourceAction')
AddEventHandler('deadline_admin:resourceAction', function(resName, type)
    if type == "restart" then ExecuteCommand("restart " .. resName)
    elseif type == "stop" then ExecuteCommand("stop " .. resName)
    elseif type == "start" then ExecuteCommand("start " .. resName) end
end)