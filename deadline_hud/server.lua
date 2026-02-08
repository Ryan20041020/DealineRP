-- Gestion de la dégradation des besoins
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(60000) -- Toutes les minutes
        -- Ici on bouclera sur les joueurs pour baisser hunger/thirst
        -- Et on déclenchera la sauvegarde via deadline_save
    end
end)

-- Commandes de test (Manger/Boire)
RegisterCommand('manger', function(source)
    TriggerClientEvent('deadline_hud:updateStatus', source, 100, 100)
end, false)