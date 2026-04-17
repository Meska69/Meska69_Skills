lib.locale()
Meska69Skills.validateConfig()

local ESX = exports['es_extended']:getSharedObject()

Meska69SkillsServer = Meska69SkillsServer or {}

Meska69SkillsServer.ESX = ESX
Meska69SkillsServer.players = {}
Meska69SkillsServer.dirty = {}
Meska69SkillsServer.cooldowns = {}
Meska69SkillsServer.activityWindow = {}

function Meska69SkillsServer.getPlayer(source)
    return ESX.GetPlayerFromId(source)
end

function Meska69SkillsServer.getIdentifier(source)
    local xPlayer = Meska69SkillsServer.getPlayer(source)
    if not xPlayer or not xPlayer.identifier then
        return nil
    end

    return xPlayer.identifier
end

function Meska69SkillsServer.getName(source)
    local xPlayer = Meska69SkillsServer.getPlayer(source)
    if xPlayer and xPlayer.getName then
        local name = xPlayer.getName()
        if name and name ~= '' then
            return name
        end
    end

    return GetPlayerName(source) or ('ID %s'):format(source)
end

function Meska69SkillsServer.notify(source, notifyType, key, ...)
    local payload = {
        title = Config.MenuTitle,
        description = locale(key, ...),
        type = notifyType or 'inform',
        position = Config.NotifyPosition
    }

    if source == 0 then
        return
    end

    TriggerClientEvent('ox_lib:notify', source, payload)
end

function Meska69SkillsServer.hasPermission(source)
    if source == 0 then
        return true
    end

    local xPlayer = Meska69SkillsServer.getPlayer(source)
    if not xPlayer then
        return false
    end

    local group = xPlayer.getGroup and xPlayer.getGroup() or xPlayer.group
    return Config.AdminGroups[group] == true
end
