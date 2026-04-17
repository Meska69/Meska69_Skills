local Client = Meska69SkillsClient

RegisterNetEvent('meska69_skills:klientas:nustatytiDuomenis', function(data, change)
    Client.setData(data, change)
end)

RegisterNetEvent('esx:playerLoaded', function()
    Client.loaded = true
    Client.fetchData()
end)

RegisterNetEvent('esx:onPlayerLogout', function()
    Client.loaded = false
    Client.data = nil
    Client.resetEffects()
end)

RegisterNetEvent('esx:onPlayerSpawn', function()
    if Client.loaded and Client.data and Client.refreshEffects then
        Client.refreshEffects(true)
    end
end)

RegisterCommand(Config.OpenCommand, function()
    Client.openMenu()
end, false)

lib.addKeybind({
    name = 'meska69_skills_open',
    description = locale('keybind_desc'),
    defaultKey = Config.OpenKey,
    onPressed = function()
        Client.openMenu()
    end
})

exports('GetMySkill', function(skillKey)
    return Client.getSkill(skillKey)
end)

exports('GautiManoIguzi', function(skillKey)
    return Client.getSkill(skillKey)
end)

CreateThread(function()
    while not NetworkIsSessionStarted() do
        Wait(500)
    end

    Wait(1500)

    local playerData = Client.ESX.GetPlayerData()
    if playerData and playerData.identifier then
        Client.loaded = true
        Client.fetchData()
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then
        return
    end

    Client.resetEffects()
end)
