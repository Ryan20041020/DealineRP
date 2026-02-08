local isHudVisible = false
local hunger, thirst = 100, 100

-- GESTION DE LA VISIBILITÉ NUI
RegisterNetEvent('deadline_hud:toggle')
AddEventHandler('deadline_hud:toggle', function(state)
    isHudVisible = state
    SendNUIMessage({ action = "toggle_hud", status = state })
    -- On affiche/cache la map GTA en fonction du HUD
    DisplayRadar(state)
end)

-- BOUCLE DE DÉSACTIVATION DU HUD GTA
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if isHudVisible then
            -- On cache les composants natifs de Michael
            HideHudComponentThisFrame(1)  -- Wanted Stars
            HideHudComponentThisFrame(3)  -- Cash
            HideHudComponentThisFrame(4)  -- MP Cash
            HideHudComponentThisFrame(13) -- Cash Change
            HideHudComponentThisFrame(14) -- Reticle
            HideHudComponentThisFrame(2)  -- Weapon Icon
        end
    end
end)

-- MISE À JOUR DES DONNÉES
Citizen.CreateThread(function()
    while true do
        if isHudVisible then
            local ped = PlayerPedId()
            SendNUIMessage({
                action = "update_hud",
                health = (GetEntityHealth(ped) - 100),
                armor = GetPedArmour(ped),
                hunger = hunger,
                thirst = thirst,
                inVeh = IsPedInAnyVehicle(ped, false),
                fuel = exports.deadline_fuel:getFuel()
            })
        end
        Citizen.Wait(200)
    end
end)

RegisterNetEvent('deadline_hud:updateStatus')
AddEventHandler('deadline_hud:updateStatus', function(h, t)
    hunger, thirst = h, t
end)