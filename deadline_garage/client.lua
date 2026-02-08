local isMenuOpen = false
local isCamMode = false 

AddEventHandler('onClientResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    SetNuiFocus(false, false)
    SendNUIMessage({ type = "close" })
end)

function ToggleMenu(state)
    isMenuOpen = state
    SetNuiFocus(state, state)
    
    if state then
        local caps = GetVehicleCapabilities()
        SendNUIMessage({ type = "open", caps = caps })
    else
        SendNUIMessage({ type = "close" })
    end
end

function GetVehicleCapabilities()
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    SetVehicleModKit(vehicle, 0)
    local caps = { mods = {} }
    for i = 0, 49 do
        if GetNumVehicleMods(vehicle, i) > 0 then
            table.insert(caps.mods, i)
        end
    end
    return caps
end

RegisterNUICallback('close', function(data, cb) ToggleMenu(false) cb('ok') end)

local neonColors = {
    [0] = {255, 255, 255}, [1] = {255, 0, 0}, [2] = {0, 0, 255}, [3] = {255, 255, 0},
    [4] = {255, 0, 255}, [5] = {0, 255, 0}, [6] = {255, 165, 0}, [7] = {0, 255, 255},
    [8] = {128, 0, 128}, [9] = {255, 192, 203}, [10] = {50, 255, 50}, [11] = {255, 215, 0}
}

RegisterNUICallback('action', function(data, cb)
    local playerPed = PlayerPedId()
    local vehicle = GetVehiclePedIsIn(playerPed, false)
    SetVehicleModKit(vehicle, 0) 
    
    if data.action == 'enable_cam' then
        if not isCamMode then SetNuiFocus(false, false) isCamMode = true end
        cb('ok') return
    end

    -- === GESTION PRESETS ===
    if data.action == 'preset_black' then
        -- 12 = Noir Mat
        SetVehicleColours(vehicle, 12, 12) 
        SetVehicleExtraColours(vehicle, 12, 12) -- Nacrage + Jantes
        SetVehicleWindowTint(vehicle, 1) -- Pure Black
        SetVehicleNumberPlateTextIndex(vehicle, 1) -- Jaune sur Noir
        cb('ok') return

    elseif data.action == 'preset_white' then
        -- 121 = Blanc Mat (ou 111 Blanc Eclatant si tu préfères)
        SetVehicleColours(vehicle, 111, 111) 
        SetVehicleExtraColours(vehicle, 111, 111)
        SetVehicleWindowTint(vehicle, 3) -- Fumé Clair (Light Smoke)
        SetVehicleNumberPlateTextIndex(vehicle, 3) -- Bleu sur Blanc
        cb('ok') return
    end
    -- ========================

    if data.action == 'set_color' then
        local c1, c2 = GetVehicleColours(vehicle)
        local pearl, wheel = GetVehicleExtraColours(vehicle)
        if data.type == 'primary' then SetVehicleColours(vehicle, tonumber(data.id), c2)
        elseif data.type == 'secondary' then SetVehicleColours(vehicle, c1, tonumber(data.id))
        elseif data.type == 'pearl' then SetVehicleExtraColours(vehicle, tonumber(data.id), wheel)
        elseif data.type == 'wheels' then SetVehicleExtraColours(vehicle, pearl, tonumber(data.id))
        elseif data.type == 'dashboard' then SetVehicleDashboardColour(vehicle, tonumber(data.id))
        elseif data.type == 'interior' then SetVehicleInteriorColour(vehicle, tonumber(data.id))
        end

    elseif data.action == 'set_mod' then
        SetVehicleMod(vehicle, tonumber(data.id), tonumber(data.val), false)

    elseif data.action == 'set_wheel_type' then
        SetVehicleWheelType(vehicle, tonumber(data.val))
        SetVehicleMod(vehicle, 23, -1, false)
        local count = GetNumVehicleMods(vehicle, 23)
        cb({ count = count })
        return

    elseif data.action == 'set_special' then
        if data.type == 'tint' then SetVehicleWindowTint(vehicle, tonumber(data.val))
        elseif data.type == 'plate' then SetVehicleNumberPlateTextIndex(vehicle, tonumber(data.val)) 
        elseif data.type == 'smoke' then
            ToggleVehicleMod(vehicle, 20, true)
            local rgb = neonColors[tonumber(data.val)]
            if rgb then SetVehicleTyreSmokeColor(vehicle, rgb[1], rgb[2], rgb[3]) end
        end

    elseif data.action == 'set_lighting' then
        if data.type == 'xenon_toggle' then ToggleVehicleMod(vehicle, 22, true)
        elseif data.type == 'xenon_color' then
            ToggleVehicleMod(vehicle, 22, true)
            SetVehicleXenonLightsColor(vehicle, tonumber(data.val))
        elseif data.type == 'neon_toggle' then for i = 0, 3 do SetVehicleNeonLightEnabled(vehicle, i, true) end
        elseif data.type == 'neon_color' then
            for i = 0, 3 do SetVehicleNeonLightEnabled(vehicle, i, true) end
            local rgb = neonColors[tonumber(data.val)]
            if rgb then SetVehicleNeonLightsColour(vehicle, rgb[1], rgb[2], rgb[3]) end
        end

    elseif data.action == 'repair' then
        SetVehicleFixed(vehicle)
        SetVehicleDirtLevel(vehicle, 0.0)
    elseif data.action == 'perf' then
        SetVehicleMod(vehicle, 11, GetNumVehicleMods(vehicle, 11)-1, false)
        SetVehicleMod(vehicle, 12, GetNumVehicleMods(vehicle, 12)-1, false)
        SetVehicleMod(vehicle, 13, GetNumVehicleMods(vehicle, 13)-1, false)
        SetVehicleMod(vehicle, 15, GetNumVehicleMods(vehicle, 15)-1, false)
        ToggleVehicleMod(vehicle, 18, true)
    
    elseif data.action == 'get_mods' then
        local modType = tonumber(data.id)
        local count = GetNumVehicleMods(vehicle, modType)
        local modNames = {}
        for i = 0, count - 1 do
            local name = ""
            if modType == 11 then name = "Moteur Tier " .. (i + 1)
            elseif modType == 12 then name = "Freins Tier " .. (i + 1)
            elseif modType == 13 then name = "Transmission Tier " .. (i + 1)
            elseif modType == 15 then name = "Suspension Tier " .. (i + 1)
            elseif modType == 16 then name = "Blindage Tier " .. (i + 1)
            else
                local label = GetModTextLabel(vehicle, modType, i)
                local val = GetLabelText(label)
                if val == "NULL" or label == nil then name = "Option Custom " .. (i + 1)
                else name = val end
            end
            table.insert(modNames, name)
        end
        cb({ mods = modNames })
        return
    end

    cb('ok')
end)

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        local ped = PlayerPedId()
        if isMenuOpen and not IsPedInAnyVehicle(ped, false) then ToggleMenu(false) end
        if isMenuOpen and isCamMode then
            if IsControlJustReleased(0, 19) then SetNuiFocus(true, true) isCamMode = false end
        end
        if IsControlJustPressed(1, 167) then 
            if IsPedInAnyVehicle(ped, false) then 
                if not isMenuOpen then ToggleMenu(true) end 
            end
        end
    end
end)