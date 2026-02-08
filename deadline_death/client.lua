local isDead = false
local guiEnabled = false

-- TENTATIVE DE BLOCAGE AU LANCEMENT
AddEventHandler('onClientResourceStart', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then return end
    exports.spawnmanager:setAutoSpawn(false)
    Citizen.Wait(1000)
    exports.spawnmanager:setAutoSpawn(false)
end)

Citizen.CreateThread(function()
    -- BLOCAGE ENCORE UNE FOIS
    Citizen.Wait(2000)
    exports.spawnmanager:setAutoSpawn(false)

    while true do
        Citizen.Wait(0) -- BOUCLE RAPIDE
        local ped = PlayerPedId()
        
        -- 1. DÉTECTION DE LA MORT
        if IsEntityDead(ped) and not isDead then
            isDead = true
            guiEnabled = true
            OpenDeathMenu()
        end

        -- 2. LA SÉCURITÉ ANTI-BUG (Le fix de ton écran bloqué)
        -- Si le joueur est VIVANT mais que le script pense qu'il est MORT (isDead = true)
        if not IsEntityDead(ped) and isDead then
            -- C'est que GTA a fait un respawn forcé. On nettoie tout.
            print("^1[DEATH] Respawn forcé détecté ! Fermeture d'urgence du menu.^7")
            isDead = false
            guiEnabled = false
            SendNUIMessage({ type = "close" })
            SetNuiFocus(false, false)
            -- On demande à deadline_save de remettre le skin d'urgence
            TriggerServerEvent('deadline_save:playerJoined')
        end

        -- 3. BLOCAGE AGRESSIF PENDANT LA MORT
        -- Tant qu'on est mort, on empêche GTA de faire n'importe quoi
        if isDead then
            exports.spawnmanager:setAutoSpawn(false)
            DisableAllControlActions(0)
            EnableControlAction(0, 1, true) -- Caméra Souris
            EnableControlAction(0, 2, true) -- Caméra Souris
            
            -- Si le GUI est actif, on cache le curseur de base du jeu
            if guiEnabled then HideHudAndRadarThisFrame() end
        end
    end
end)

function OpenDeathMenu()
    local isStaff = IsAceAllowed("command") or IsAceAllowed("txadmin.menu") or IsAceAllowed("command.revive")
    
    SetNuiFocus(true, true)
    SendNUIMessage({
        type = "open",
        isStaff = isStaff
    })
end

RegisterNUICallback('action', function(data, cb)
    local ped = PlayerPedId()
    
    -- On ferme le NUI tout de suite pour éviter qu'il ne reste bloqué
    SendNUIMessage({ type = "close" })
    SetNuiFocus(false, false)
    guiEnabled = false

    if data.type == "hospital" then
        local respawnCoords = vector3(298.6, -584.5, 43.2)
        DoRevive(respawnCoords, 73.0)
        
    elseif data.type == "admin" then
        local coords = GetEntityCoords(ped)
        local heading = GetEntityHeading(ped)
        DoRevive(coords, heading)
    end

    cb('ok')
end)

function DoRevive(coords, heading)
    -- C'est la commande magique qui ressuscite sans changer le ped
    NetworkResurrectLocalPlayer(coords.x, coords.y, coords.z, heading, true, false)
    
    local ped = PlayerPedId()
    ClearPedBloodDamage(ped)
    ResetPedVisibleDamage(ped)
    ClearPedTasksImmediately(ped)
    SetEntityHealth(ped, 200)
    isDead = false -- On confirme qu'on est vivant
    
    -- Par double sécurité, on recharge le skin
    Citizen.Wait(500)
    TriggerServerEvent('deadline_save:playerJoined')
end