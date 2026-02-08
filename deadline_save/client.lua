local firstSpawn = true

-- Boucle de détection de session
Citizen.CreateThread(function()
    while true do
        Wait(500)
        if NetworkIsSessionStarted() and firstSpawn then
            -- On informe la console F8 du lancement du processus
            print("^2[ARKOLIOS] Session détectée. Envoi de la requête de chargement...^7")
            
            -- On demande les données au serveur
            TriggerServerEvent('deadline_save:playerJoined')
            
            firstSpawn = false
            break
        end
    end
end)

-- Signal de Spawn définitif
RegisterNetEvent('deadline_save:spawnPlayerNow')
AddEventHandler('deadline_save:spawnPlayerNow', function(skin, coords)
    local ped = PlayerPedId()
    local spawnCoords = coords or {x = 18.0, y = -1107.0, z = 29.8} -- Coordonnées par défaut si vide

    -- 1. On commence par un fondu au noir total pour cacher le monde bleu
    DoScreenFadeOut(0)
    
    -- 2. Téléportation immédiate
    SetEntityCoords(ped, spawnCoords.x, spawnCoords.y, spawnCoords.z)
    FreezeEntityPosition(ped, true) -- On fige le joueur pour ne pas qu'il tombe sous la map
    
    -- 3. FORCE LE CHARGEMENT DE LA MAP (Fix pour l'écran bleu)
    print("^3[SAVE] Chargement des collisions et du monde...^7")
    RequestCollisionAtCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)
    
    local timeout = 0
    while not HasCollisionLoadedAroundEntity(ped) and timeout < 100 do
        Wait(100)
        timeout = timeout + 1
    end

    -- 4. Arrêt définitif du loading screen natif
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    
    -- 5. Application du skin et état physique
    if skin then ApplySkin(skin) end
    FreezeEntityPosition(ped, false)
    SetEntityVisible(ped, true, false)
    
    -- 6. Activation du jeu et de ton HUD néon
    Wait(500) -- Petit délai de sécurité final
    DoScreenFadeIn(1000)
    TriggerEvent('deadline_hud:toggle', true)
    
    print("^2[SAVE] Le monde est chargé. Bon RP sur Arkolios.^7")
end)

-- Boucle de sauvegarde automatique (Restaurée)
Citizen.CreateThread(function()
    while true do
        Wait(300000) -- 5 minutes
        local ped = PlayerPedId()
        if not IsEntityDead(ped) then
            local coords = GetEntityCoords(ped)
            TriggerServerEvent('deadline_save:cacheData', {
                coords = {x = coords.x, y = coords.y, z = coords.z},
                skin = {}, 
                identity = {}
            })
        end
    end
end)