-- Commande Admin pour changer le métier
RegisterCommand('setjob', function(source, args)
    local target = tonumber(args[1])
    local job = args[2]

    if target and job and Config.Jobs[job] then
        TriggerClientEvent('deadline_jobs:setJob', target, job)
        -- Liaison avec le système de sauvegarde
        TriggerEvent('deadline_save:updateJob', target, job)
    end
end, true)

-- Sync au chargement du joueur
RegisterNetEvent('deadline_jobs:requestSync')
AddEventHandler('deadline_jobs:requestSync', function()
    local source = source
    -- Ici on récupérera le job depuis deadline_save
end)