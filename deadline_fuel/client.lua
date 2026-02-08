local fuel = 100.0

-- 1. CONSOMMATION D'ESSENCE
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(1000)
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            local veh = GetVehiclePedIsIn(ped, false)
            if GetPedInVehicleSeat(veh, -1) == ped then
                local rpm = GetVehicleCurrentRpm(veh)
                fuel = GetVehicleFuelLevel(veh)

                -- Consommation de base basée sur le régime moteur
                local consumption = (rpm * 0.1)
                
                -- SI FUITE (Dégâts moteur bas)
                local health = GetVehicleEngineHealth(veh)
                if health < 700.0 then
                    -- Plus le moteur est cassé, plus la fuite est importante
                    local leakFactor = (700.0 - health) / 100.0
                    consumption = consumption + (leakFactor * 0.2)
                end

                local newFuel = fuel - consumption
                if newFuel < 0 then newFuel = 0 end
                
                SetVehicleFuelLevel(veh, newFuel)
                fuel = newFuel

                -- Si plus d'essence, on coupe le moteur
                if fuel <= 0 then
                    SetVehicleEngineOn(veh, false, true, true)
                end
            end
        end
    end
end)

-- 2. VERROUILLAGE DES PORTES (Touche U)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustPressed(1, 303) then -- Touche U (ID 303)
            local ped = PlayerPedId()
            local veh = GetVehiclePedIsIn(ped, false)
            if veh == 0 then
                veh = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71)
            end

            if veh ~= 0 then
                local lock = GetVehicleDoorLockStatus(veh)
                if lock == 1 or lock == 0 then
                    SetVehicleDoorsLocked(veh, 2)
                    TriggerEvent('deadline_hud:notify', "Véhicule Verrouillé", "red")
                    PlayVehicleDoorCloseSound(veh, 1)
                else
                    SetVehicleDoorsLocked(veh, 1)
                    TriggerEvent('deadline_hud:notify', "Véhicule Déverrouillé", "green")
                    PlayVehicleDoorOpenSound(veh, 0)
                end
            end
        end
    end
end)