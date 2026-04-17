local Server = Meska69SkillsServer

MySQL.ready(function()
    Server.ensureTable()

    local players = Server.ESX.GetExtendedPlayers()
    for index = 1, #players do
        local xPlayer = players[index]
        Server.loadPlayer(xPlayer.source)
        Server.syncPlayer(xPlayer.source)
    end
end)

lib.callback.register('meska69_skills:serveris:gautiDuomenis', function(source)
    return Server.getClientPayload(source)
end)

RegisterNetEvent('meska69_skills:serveris:registruotiVeikla', function(activityKey, snapshot)
    local source = source
    local activity = Config.Activities[activityKey]
    if not activity then
        return
    end

    local windowOk, windowReason = Server.checkActivityWindow(source)
    if not windowOk then
        return
    end

    local isValid, validationReason = Server.validateActivity(source, activityKey, snapshot)
    if not isValid then
        return
    end

    local cooldownOk, cooldownReason = Server.checkCooldown(source, activityKey, activity)
    if not cooldownOk then
        return
    end

    Server.addSkillXp(source, activity.skill, activity.xp, activityKey)
end)

AddEventHandler('esx:playerLoaded', function(source)
    Server.loadPlayer(source)
    Server.syncPlayer(source)
end)

AddEventHandler('playerDropped', function()
    local source = source
    Server.savePlayer(source, true)
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    Server.saveAll()
end)
