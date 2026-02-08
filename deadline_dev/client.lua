local showDevMenu = false

RegisterCommand('dev', function()
    showDevMenu = not showDevMenu
    SetNuiFocus(showDevMenu, showDevMenu)
    SendNUIMessage({ type = "toggle", status = showDevMenu })
end)

RegisterNUICallback('close', function(data, cb)
    showDevMenu = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "toggle", status = false })
    cb('ok')
end)

-- FONCTIONS OUTILS
RegisterNUICallback('action', function(data, cb)
    local action = data.act
    local ped = PlayerPedId()

    if action == "coords" then
        local pos = GetEntityCoords(ped)
        local h = GetEntityHeading(ped)
        print(string.format("vector3(%.2f, %.2f, %.2f), h=%.2f", pos.x, pos.y, pos.z, h))
        TriggerEvent('chat:addMessage', { args = { "^1DEV", "Coordonnées copiées (F8)" } })
    
    elseif action == "tpm" then
        local waypoint = GetFirstBlipInfoId(8)
        if DoesBlipExist(waypoint) then
            local coords = GetBlipInfoIdCoord(waypoint)
            local z = 0.0
            for i=0, 100 do
                z = i * 10.0
                SetEntityCoords(ped, coords.x, coords.y, z)
                local found, groundZ = GetGroundZFor_3dCoord(coords.x, coords.y, z, false)
                if found then SetEntityCoords(ped, coords.x, coords.y, groundZ); break end
                Wait(0)
            end
        else
            TriggerEvent('chat:addMessage', { args = { "^1DEV", "Pas de marqueur sur la map." } })
        end

    elseif action == "heal" then
        SetEntityHealth(ped, 200)
        ClearPedBloodDamage(ped)
        ResetPedVisibleDamage(ped)
        TriggerEvent('deadline_hud:updateStatus', 100, 100) -- Reset Faim/Soif HUD

    elseif action == "car" then
        local pos = GetEntityCoords(ped)
        local model = GetHashKey("adder") -- Voiture par défaut
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(0) end
        local veh = CreateVehicle(model, pos.x, pos.y, pos.z, GetEntityHeading(ped), true, false)
        SetPedIntoVehicle(ped, veh, -1)

    elseif action == "dv" then
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 then DeleteEntity(veh)
        else
            local offset = GetOffsetFromEntityInWorldCoords(ped, 0.0, 5.0, 0.0)
            local vehFront = GetClosestVehicle(offset.x, offset.y, offset.z, 5.0, 0, 71)
            if vehFront ~= 0 then DeleteEntity(vehFront) end
        end
    end
    cb('ok')
end)