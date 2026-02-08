local ServerCache = {}

-- ============================================================
-- SYSTEME D'AUTO-INSTALLATION (Sécurisé)
-- ============================================================
MySQL.ready(function() -- Utilisation de MySQL.ready pour éviter le crash 'nil'
    local sqlQuery = [[
        CREATE TABLE IF NOT EXISTS `users` (
            `identifier` varchar(60) NOT NULL,
            `skin` longtext DEFAULT NULL,
            `coords` longtext DEFAULT NULL,
            `identity` longtext DEFAULT NULL,
            `job` varchar(50) DEFAULT 'unemployed',
            `job_grade` int(11) DEFAULT 0,
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    ]]
    
    MySQL.query(sqlQuery, {}, function(success)
        if success then
            print("^2[AUTO-INSTALL] Table 'users' verifiee/creee avec succes.^7")
        else
            print("^1[ERREUR] Echec de l'auto-installation SQL.^7")
        end
    end)
end)

-- ============================================================
-- GESTION DES LOGS TEXTE (Ton système original)
-- ============================================================
function WriteLog(text)
    local path = GetResourcePath(GetCurrentResourceName()) .. "/historique.txt"
    local file = io.open(path, "a")
    if file then
        file:write(text .. "\n")
        file:close()
    else
        print("^1[ERREUR] Impossible d'ecrire dans historique.txt^7")
    end
end

-- ============================================================
-- CONNEXION ET CHARGEMENT
-- ============================================================
RegisterNetEvent('deadline_save:playerJoined')
AddEventHandler('deadline_save:playerJoined', function()
    local _source = source
    local identifier = GetPlayerIdentifiers(_source)[1]
    if not identifier then return end

    print("^4[SQL] Connexion de : "..identifier.."^7")

    -- Utilisation de MySQL.query au lieu de exports.oxmysql pour la stabilité
    MySQL.query('SELECT * FROM users WHERE identifier = ?', {identifier}, function(result)
        if result and result[1] then
            local playerData = {
                skin = json.decode(result[1].skin or "{}"),
                coords = json.decode(result[1].coords or "{}"),
                identity = json.decode(result[1].identity or "{}"),
                job = result[1].job,
                job_grade = result[1].job_grade
            }
            ServerCache[_source] = { identifier = identifier, data = playerData }
            
            -- Envoi des données au client pour spawn
            TriggerClientEvent('deadline_save:loadData', _source, json.encode(playerData))
            
            -- Liaison Job restaurée
            TriggerClientEvent('deadline_jobs:setJob', _source, result[1].job, result[1].job_grade)
        else
            -- Nouveau joueur : Envoi vers ton Creator
            print("^3[SQL] Nouveau joueur détecté : "..identifier.."^7")
            ServerCache[_source] = { identifier = identifier, data = {} }
            TriggerClientEvent('deadline_save:loadData', _source, nil)
        end
    end)
end)

-- ============================================================
-- SAUVEGARDE AUTOMATIQUE (Ton système original)
-- ============================================================
RegisterNetEvent('deadline_save:cacheData')
AddEventHandler('deadline_save:cacheData', function(data)
    local _source = source
    local identifier = GetPlayerIdentifiers(_source)[1]
    
    if identifier and data then
        local charData = data[1] or data 
        
        if charData and charData.identity and charData.identity.firstname then
            ServerCache[_source] = { identifier = identifier, data = charData }
            
            MySQL.update('UPDATE users SET skin = ?, coords = ?, identity = ? WHERE identifier = ?', {
                json.encode(charData.skin), 
                json.encode(charData.coords), 
                json.encode(charData.identity),
                identifier
            }, function(affected)
                if affected > 0 then
                    local date = os.date("%d/%m/%Y a %H:%M:%S")
                    local nom = charData.identity.firstname .. " " .. charData.identity.lastname
                    local logMsg = string.format("[%s] SAUVEGARDE REUSSIE | %s | %s", date, nom, identifier)
                    WriteLog(logMsg)
                    print("^2[SQL] "..logMsg.."^7")
                end
            end)
        end
    end
end)

-- ============================================================
-- AUTRES EVENEMENTS
-- ============================================================
AddEventHandler('playerDropped', function() ServerCache[source] = nil end)

RegisterNetEvent('deadline_save:receiveCreatorData')
AddEventHandler('deadline_save:receiveCreatorData', function(sourceId, charData)
    TriggerClientEvent('deadline_save:receiveCreatorData', sourceId, charData)
end)

RegisterNetEvent('deadline_save:saveJob')
AddEventHandler('deadline_save:saveJob', function(job, grade)
    local _source = source
    local identifier = GetPlayerIdentifiers(_source)[1]
    if identifier then
        MySQL.update('UPDATE users SET job = ?, job_grade = ? WHERE identifier = ?', {job, grade, identifier})
    end
end)