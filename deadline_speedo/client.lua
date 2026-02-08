local uiVisible = false

Citizen.CreateThread(function()
    while true do
        local sleep = 200
        local ped = PlayerPedId()
        
        if IsPedInAnyVehicle(ped, false) then
            sleep = 50 -- Rafraîchissement plus rapide en voiture
            local veh = GetVehiclePedIsIn(ped, false)
            
            -- Calcul vitesse (m/s * 3.6 = km/h)
            local speed = GetEntitySpeed(veh) * 3.6
            
            -- Envoi au HUD
            SendNUIMessage({
                type = "update",
                speed = math.floor(speed),
                visible = true
            })
            uiVisible = true
        else
            -- Si on sort de voiture, on cache le HUD
            if uiVisible then
                SendNUIMessage({ type = "update", visible = false })
                uiVisible = false
            end
        end
        Citizen.Wait(sleep)
    end
end)