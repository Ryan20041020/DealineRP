RegisterNetEvent('deadline_creator:saveCharacter')
AddEventHandler('deadline_creator:saveCharacter', function(charData)
    TriggerEvent('deadline_save:receiveCreatorData', source, charData)
end)