local oldSpeed = 0.0
local currentVehicle = 0
local lastEngineHealth = 1000.0
local isDriver = false

-- 1. NO REGEN
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(100)
        SetPlayerHealthRechargeMultiplier(PlayerId(), 0.0)
    end
end)

-- 2. DÉTECTION DES IMPACTS ET ZONES
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(50)
        local ped = PlayerPedId()
        local veh = GetVehiclePedIsIn(ped, false)

        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then
            isDriver = true
            currentVehicle = veh
            local currentSpeed = GetEntitySpeed(veh) * 3.6
            local engineHealth = GetVehicleEngineHealth(veh)

            -- Détection d'un choc brutal (chute de vitesse)
            local diff = oldSpeed - currentSpeed
            if diff > 15.0 then -- On a tapé quelque chose
                local multiplier = Config.GlobalDamageMult
                
                -- Détection de la direction de l'impact
                local localVector = GetEntityByEntityMax(veh, true) -- Simplifié pour l'exemple
                -- On vérifie si le choc est frontal via la vélocité
                if diff > 40.0 then -- Choc violent
                    multiplier = multiplier * Config.FrontalBonus
                    -- Effet visuel d'écrasement frontal forcé
                    SetVehicleBodyHealth(veh, GetVehicleBodyHealth(veh) - (diff * 2))
                end

                local finalDamage = diff * multiplier
                SetVehicleEngineHealth(veh, engineHealth - finalDamage)
                
                -- Dégâts au joueur
                if diff > Config.MinCrashSpeed then
                    ApplyDamageToPed(ped, math.floor(diff / 3), false)
                end
            end

            oldSpeed = currentSpeed
            lastEngineHealth = engineHealth
        else
            isDriver = false
            currentVehicle = 0
            oldSpeed = 0.0
        end
    end
end)

-- 3. BOUCLE DES INDICATEURS DE DÉGÂTS (SYMPTÔMES)
Citizen.CreateThread(function()
    while true do
        if isDriver and currentVehicle ~= 0 then
            local health = GetVehicleEngineHealth(currentVehicle)
            
            -- SYMPTÔME : FUMÉE ET ESSENCE (Visuel)
            if health < Config.SymptomFuite then
                -- On simule une fuite de réservoir si on roule
                if GetEntitySpeed(currentVehicle) > 2.0 then
                    local fuel = GetVehicleFuelLevel(currentVehicle)
                    SetVehicleFuelLevel(currentVehicle, fuel - 0.05)
                end
            end

            -- SYMPTÔME : DIRECTION CASSÉE
            if health < Config.SymptomDirection then
                -- Force le véhicule à tirer légèrement vers la droite
                SetVehicleSteerBias(currentVehicle, 0.05)
            end

            -- SYMPTÔME : RATÉS MOTEUR (BRUIT)
            if health < Config.SymptomToux then
                if math.random(1, 100) > 95 then
                    -- On coupe le moteur brièvement pour simuler un raté
                    SetVehicleEngineOn(currentVehicle, false, true, true)
                    AddExplosion(GetEntityCoords(currentVehicle), 1, 0.0, false, true, 0.0) -- Petit pet d'échappement
                    Citizen.Wait(200)
                    SetVehicleEngineOn(currentVehicle, true, true, false)
                end
            end

            -- SYMPTÔME : MODE DÉGRADÉ (LIMP MODE)
            if health < Config.LimpMode then
                SetVehicleMaxSpeed(currentVehicle, 8.0) -- Environ 30 km/h max
                SetVehicleEngineTorqueMultiplier(currentVehicle, 0.1)
            end

            -- MOTEUR MORT
            if health < Config.DeadEngine then
                SetVehicleEngineHealth(currentVehicle, -1.0)
                SetVehicleEngineOn(currentVehicle, false, true, true)
            end

            Citizen.Wait(500)
        else
            Citizen.Wait(1500)
        end
    end
end)

-- EVENT DE RÉPARATION (Appelé par le Mécano)
RegisterNetEvent('deadline_damage:repairVehicle')
AddEventHandler('deadline_damage:repairVehicle', function()
    if currentVehicle ~= 0 then
        SetVehicleEngineHealth(currentVehicle, 1000.0)
        SetVehicleBodyHealth(currentVehicle, 1000.0)
        SetVehicleFixed(currentVehicle)
        SetVehicleMaxSpeed(currentVehicle, -1.0) -- Reset vitesse
        SetVehicleSteerBias(currentVehicle, 0.0)
    end
end)