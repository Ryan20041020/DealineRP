local isMenuOpen = false

-- Caméra studio pour la création
local camPos = vector3(402.92, -996.69, -100.00)
local camLookAt = vector3(402.92, -996.69, -99.00)

-- ÉVÉNEMENT MAÎTRE : Appelé par deadline_save si aucun personnage n'existe
RegisterNetEvent('deadline_creator:openMenu')
AddEventHandler('deadline_creator:openMenu', function()
    -- 1. On coupe l'écran de chargement proprement
    ShutdownLoadingScreenNui()
    
    -- 2. On cache le HUD pour l'immersion
    TriggerEvent('deadline_hud:toggle', false)
    
    -- 3. Mise en place de la scène
    DoScreenFadeOut(500)
    Wait(600)
    
    local ped = PlayerPedId()
    SetEntityCoords(ped, camPos.x, camPos.y, camPos.z - 1.0)
    SetEntityHeading(ped, 180.0)
    FreezeEntityPosition(ped, true)
    
    -- Caméra cinématique
    local cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    SetCamCoord(cam, camPos.x, camPos.y - 2.0, camPos.z + 0.5)
    PointCamAtCoord(cam, camLookAt.x, camLookAt.y, camLookAt.z + 0.5)
    RenderScriptCams(true, false, 0, true, true)
    
    DoScreenFadeIn(1000)
    ToggleMenu(true)
end)

function ToggleMenu(state)
    isMenuOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({ type = state and "open" or "close" })
end

-- Sauvegarde finale et envoi vers deadline_save
RegisterNUICallback('save', function(data, cb)
    local ped = PlayerPedId()
    local skinData = data.skin -- Récupéré du JS
    
    ToggleMenu(false)
    RenderScriptCams(false, false, 0, true, true)
    FreezeEntityPosition(ped, false)
    
    -- On envoie les données au système de sauvegarde maître
    TriggerServerEvent('deadline_save:saveNewPlayer', data.identity, skinData)
    
    -- On réactive le HUD
    TriggerEvent('deadline_hud:toggle', true)
    cb('ok')
end)

RegisterNUICallback('updateSkin', function(data, cb)
    -- Application en temps réel du skin pendant la création
    -- (Ici j'appelle ta fonction native déjà présente dans ton creator)
    ApplySkinData(data.part, data.value)
    cb('ok')
end)