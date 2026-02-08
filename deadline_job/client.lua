local currentJob = "unemployed"
local currentGrade = 0
local isMenuOpen = false

-- Synchronisation du job au spawn
RegisterNetEvent('deadline_jobs:setJob')
AddEventHandler('deadline_jobs:setJob', function(job, grade)
    currentJob = job
    currentGrade = grade
end)

-- Ouverture du menu via F6
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if IsControlJustPressed(1, 167) and not isMenuOpen then
            if currentJob ~= "unemployed" then
                OpenJobMenu()
            end
        end
    end
end)

function OpenJobMenu()
    isMenuOpen = true
    SetNuiFocus(true, true)
    local actions = {}
    
    if currentJob == "mechanic" then
        actions = {
            { label = "🔧 Réparer Véhicule", value = "repair" },
            { label = "🧽 Nettoyer Véhicule", value = "clean" }
        }
    end

    SendNUIMessage({
        type = "open",
        title = currentJob:upper(),
        actions = actions
    })
end

RegisterNUICallback('click', function(data, cb)
    local action = data.value
    local ped = PlayerPedId()
    
    if action == "repair" then
        local vehicle = GetClosestVehicle(GetEntityCoords(ped), 5.0, 0, 71)
        if vehicle ~= 0 then
            TaskStartScenarioInPlace(ped, "PROP_HUMAN_BUM_BIN", 0, true)
            Citizen.Wait(10000)
            ClearPedTasks(ped)
            TriggerEvent('deadline_damage:repairVehicle')
        end
    end
    
    SetNuiFocus(false, false)
    isMenuOpen = false
    cb('ok')
end)