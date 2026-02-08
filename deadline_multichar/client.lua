local cam, inLobby = nil, false
local storedData, selectedSlot = {}, 1
local camPos = vector3(-5.5, 522.0, 175.5)
local camPointAt = vector3(-12.5, 513.0, 174.0)
local spawnInvisible = vector3(-11.5, 513.7, 174.6)
local slots = {
    [1] = { x = -9.74, y = 520.36, z = 173.65, h = 237.05, anim = "WORLD_HUMAN_LEANING" },      
    [2] = { x = -5.84, y = 518.73, z = 173.65, h = 57.33, anim = "WORLD_HUMAN_AA_COFFEE" }, 
    [3] = { x = -9.82, y = 508.3, z = 173.65, h = 172.45, anim = "WORLD_HUMAN_SMOKING" }      
}

-- ECRAN NOIR JUSQU'AU LOBBY
Citizen.CreateThread(function()
    Citizen.Wait(0)
    ShutdownLoadingScreen()
    ShutdownLoadingScreenNui()
    DoScreenFadeOut(0)
    while not inLobby do
        Citizen.Wait(0)
        if not IsScreenFadedOut() and not IsScreenFadingOut() then DoScreenFadeOut(0) end
        HideHudAndRadarThisFrame()
    end
end)

RegisterNetEvent('deadline_multichar:startLobby')
AddEventHandler('deadline_multichar:startLobby', function(fullData)
    print("^3[MULTICHAR] Démarrage du Lobby...^7") -- DEBUG
    if inLobby then return end
    storedData = fullData or {}
    
    local model = GetHashKey("mp_m_freemode_01")
    if storedData[1] and storedData[1].skin and storedData[1].skin.model then 
        model = storedData[1].skin.model 
    end
    
    -- SECURITE : On charge le modèle AVANT de spawn pour éviter l'écran noir infini
    RequestModel(model)
    while not HasModelLoaded(model) do Citizen.Wait(0) end
    print("^3[MULTICHAR] Modèle chargé. Spawn en cours...^7") -- DEBUG

    exports.spawnmanager:spawnPlayer({ 
        x=spawnInvisible.x, y=spawnInvisible.y, z=spawnInvisible.z, 
        model=model, 
        skipFade=true 
    }, function() 
        print("^2[MULTICHAR] Spawn réussi ! Création de la scène...^7") -- DEBUG
        SetupLobby() 
    end)
end)

RegisterNetEvent('deadline_multichar:forceLobby')
AddEventHandler('deadline_multichar:forceLobby', function()
    DoScreenFadeOut(500); Wait(500)
    TriggerEvent('deadline_creator:forceClose'); Wait(500)
    TriggerEvent('deadline_save:retrieveData') 
end)

function SetupLobby()
    inLobby = true
    local ped = PlayerPedId()
    SetEntityVisible(ped, false, 0); FreezeEntityPosition(ped, true)
    StartAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE")
    TriggerEvent('deadline_hud:toggle', false); DisplayRadar(false)
    
    if not DoesCamExist(cam) then cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", false) end
    SetCamCoord(cam, camPos); PointCamAtCoord(cam, camPointAt); SetCamActive(cam, true); RenderScriptCams(true, false, 0, true, true); SetCamFov(cam, 60.0)

    for i=1, 3 do
        local d = storedData[i]
        if d and d.skin then
            local m = d.skin.model or GetHashKey("mp_m_freemode_01")
            RequestModel(m); while not HasModelLoaded(m) do Wait(0) end
            local a = CreatePed(4, m, slots[i].x, slots[i].y, slots[i].z, slots[i].h, false, true)
            if d.skin.components then for k,v in pairs(d.skin.components) do local x=tonumber(k); if x then SetPedComponentVariation(a,x,v.drawable,v.texture,v.palette) end end end
            if d.skin.hairColor then SetPedHairColor(a, d.skin.hairColor, d.skin.hairHighlight or 0) end
            SetEntityHeading(a, slots[i].h); FreezeEntityPosition(a, true); SetEntityInvincible(a, true); SetBlockingOfNonTemporaryEvents(a, true)
            TaskStartScenarioInPlace(a, slots[i].anim, 0, true)
        end
    end
    
    Citizen.Wait(1000)
    SetNuiFocus(true, true); SendNUIMessage({ type = "show" })
    DoScreenFadeIn(1500)
    print("^2[MULTICHAR] Lobby Ouvert !^7") -- DEBUG
    
    Citizen.CreateThread(function() while inLobby do Wait(0); HideHudAndRadarThisFrame() end end)
end

RegisterNUICallback('selectSlot', function(d, cb) selectedSlot = tonumber(d.slot); cb('ok') end)
RegisterNUICallback('play', function(d, cb)
    if not inLobby then return end
    DoScreenFadeOut(500); Wait(500)
    inLobby = false; SetNuiFocus(false, false); SendNUIMessage({ type = "hide" })
    RenderScriptCams(false, false, 0, true, true); DestroyCam(cam, false); cam = nil
    StopAudioScene("CHARACTER_CHANGE_IN_SKY_SCENE")
    
    local char = storedData[selectedSlot]
    TriggerEvent('deadline_save:setSlot', selectedSlot)
    if char then 
        local p = PlayerPedId(); SetEntityVisible(p, true); FreezeEntityPosition(p, false)
        TriggerEvent('deadline_save:spawnPlayerNow')
    else 
        TriggerEvent('deadline_creator:openMenu')
    end
    cb('ok')
end)