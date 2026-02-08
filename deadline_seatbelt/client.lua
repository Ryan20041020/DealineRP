local isBuckled = false
local lastSpeed = 0.0
local wasInCar = false

-- --- CONFIGURATION SENSIBILITÉ ---

-- Vitesse minimum pour que le script commence à surveiller (20 km/h)
local MIN_SPEED_LIMIT = 20.0 

-- La "Perte de Vitesse" nécessaire pour éjecter.
-- À 50.0 : Il faut une décélération violente (Mur, Poteau, Choc frontal).
-- Les trottoirs ou petits accrochages ne déclencheront rien.
local DIFF_TRIGGER = 50.0 

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0) -- Vérification à chaque frame (Indispensable pour la précision)
        local ped = PlayerPedId()
        
        if IsPedInAnyVehicle(ped, false) then
            local vehicle = GetVehiclePedIsIn(ped, false)
            wasInCar = true

            if isBuckled == nil then isBuckled = false end

            -- Conversion m/s en km/h
            local currentSpeed = GetEntitySpeed(vehicle) * 3.6

            if not isBuckled then
                -- On autorise l'éjection physique (Flag 32 = Traverser pare-brise)
                SetPedCanBeKnockedOffVehicle(ped, 1)
                SetPedConfigFlag(ped, 32, true)

                if lastSpeed > MIN_SPEED_LIMIT then
                    -- Calcul de la perte de vitesse brutale
                    local deceleration = lastSpeed - currentSpeed

                    -- Si on perd plus de 50 km/h d'un coup
                    if deceleration > DIFF_TRIGGER then
                        EjectPlayer(ped, vehicle)
                    end
                end
            else
                -- Ceinture attachée : Protection totale
                SetPedConfigFlag(ped, 32, false)
                SetPedCanBeKnockedOffVehicle(ped, 0)
                DisableControlAction(0, 75, true) -- Bloque la sortie (F)
            end

            lastSpeed = currentSpeed
        else
            -- Réinitialisation quand on sort normalement
            if wasInCar then
                wasInCar = false
                isBuckled = false
                lastSpeed = 0.0
                SetPedConfigFlag(ped, 32, false)
                SendNUIMessage({ type = "toggle", visible = false })
            end
            isBuckled = false
        end
    end
end)

function EjectPlayer(ped, vehicle)
    local coords = GetEntityCoords(ped)
    local forward = GetEntityForwardVector(ped)
    local vel = GetEntityVelocity(vehicle)
    
    -- 1. On brise la vitre
    SmashVehicleWindow(vehicle, 6) 
    
    -- 2. Ejection forcée (Warp out)
    TaskLeaveVehicle(ped, vehicle, 4160)
    
    -- 3. Physique Ragdoll
    SetEntityCoords(ped, coords.x + forward.x, coords.y + forward.y, coords.z + 0.5)
    SetPedToRagdoll(ped, 5000, 5000, 0, 0, 0, 0)
    
    -- 4. Projection (On garde l'élan de la voiture)
    SetEntityVelocity(ped, vel.x * 2.5, vel.y * 2.5, vel.z + 1.0)
    
    -- 5. Dégâts (25% de vie en moins)
    ApplyDamageToPed(ped, 25, false)
    
    -- Reset pour éviter une double éjection
    lastSpeed = 0.0
end

-- Commandes et HUD
RegisterCommand('togglebelt', function()
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        isBuckled = not isBuckled
        if isBuckled then
            PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", 1)
            TriggerEvent('chat:addMessage', {args = {"^2CEINTURE", "Attachée"}})
        else
            PlaySoundFrontend(-1, "RETREIVE_COLLECTIBLE", "HUD_AWARDS", 1)
            TriggerEvent('chat:addMessage', {args = {"^1CEINTURE", "Détachée"}})
        end
        SendNUIMessage({ type = "update", status = isBuckled, visible = true })
    end
end)
RegisterKeyMapping('togglebelt', 'Mettre/Enlever Ceinture', 'keyboard', 'B')

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(500)
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) then
            SendNUIMessage({ type = "update", status = isBuckled, visible = true })
        end
    end
end)