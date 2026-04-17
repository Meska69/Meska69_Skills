local Server = Meska69SkillsServer

local function decodeProgress(value)
    if type(value) ~= 'string' or value == '' then
        return Meska69Skills.getEmptyProgress()
    end

    local ok, data = pcall(json.decode, value)
    if not ok or type(data) ~= 'table' then
        return Meska69Skills.getEmptyProgress()
    end

    return Meska69Skills.sanitizeProgress(data)
end

local function encodeProgress(progress)
    return json.encode(Meska69Skills.sanitizeProgress(progress))
end

function Server.ensureTable()
    MySQL.query.await(([[
        CREATE TABLE IF NOT EXISTS `%s` (
            `identifier` varchar(64) NOT NULL,
            `progress_data` longtext NOT NULL,
            `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
            PRIMARY KEY (`identifier`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
    ]]):format(Config.DatabaseTable))
end

function Server.getProfile(source, autoLoad)
    local profile = Server.players[source]
    if profile or autoLoad == false then
        return profile
    end

    return Server.loadPlayer(source)
end

function Server.loadPlayer(source)
    local identifier = Server.getIdentifier(source)
    if not identifier then
        return nil
    end

    local row = MySQL.single.await(
        ('SELECT `progress_data` FROM `%s` WHERE `identifier` = ? LIMIT 1'):format(Config.DatabaseTable),
        { identifier }
    )

    local profile = {
        identifier = identifier,
        name = Server.getName(source),
        progress = decodeProgress(row and row.progress_data or nil)
    }

    Server.players[source] = profile
    return profile
end

function Server.markDirty(source)
    Server.dirty[source] = true
end

function Server.savePlayer(source, dropCache)
    local profile = Server.players[source]
    if not profile or not profile.identifier then
        if dropCache then
            Server.players[source] = nil
            Server.dirty[source] = nil
            Server.cooldowns[source] = nil
            Server.activityWindow[source] = nil
        end
        return false
    end

    if Server.dirty[source] then
        MySQL.query.await(
            ('INSERT INTO `%s` (`identifier`, `progress_data`) VALUES (?, ?) ON DUPLICATE KEY UPDATE `progress_data` = VALUES(`progress_data`)'):format(Config.DatabaseTable),
            {
                profile.identifier,
                encodeProgress(profile.progress)
            }
        )

        Server.dirty[source] = nil
    end

    if dropCache then
        Server.players[source] = nil
        Server.cooldowns[source] = nil
        Server.activityWindow[source] = nil
    end

    return true
end

function Server.saveAll()
    for source in pairs(Server.players) do
        Server.savePlayer(source, false)
    end
end

function Server.getClientPayload(source)
    local profile = Server.getProfile(source, true)
    if not profile then
        return nil
    end

    profile.name = Server.getName(source)

    return {
        name = profile.name,
        skills = Meska69Skills.getAllSkillStates(profile.progress)
    }
end

function Server.syncPlayer(source, change)
    local payload = Server.getClientPayload(source)
    if not payload then
        return false
    end

    TriggerClientEvent('meska69_skills:klientas:nustatytiDuomenis', source, payload, change)
    return true
end

function Server.getSkill(source, skillKey)
    local profile = Server.getProfile(source, true)
    local _, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not profile or not resolvedKey then
        return nil
    end

    return Meska69Skills.getSkillState(resolvedKey, profile.progress[resolvedKey] or 0)
end

function Server.setSkillXp(source, skillKey, amount, reason)
    local profile = Server.getProfile(source, true)
    local skill, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not profile or not skill or not resolvedKey then
        return false, 'bad-skill'
    end

    local maxXp = Meska69Skills.getMaxXp(resolvedKey)
    local newXp = Meska69Skills.clamp(Meska69Skills.toInt(amount, 0), 0, maxXp)
    local oldState = Meska69Skills.getSkillState(resolvedKey, profile.progress[resolvedKey] or 0)

    profile.progress[resolvedKey] = newXp
    profile.name = Server.getName(source)
    Server.markDirty(source)

    local newState = Meska69Skills.getSkillState(resolvedKey, newXp)
    Server.syncPlayer(source, {
        skill = resolvedKey,
        reason = reason,
        addedXp = newXp - (oldState and oldState.totalXp or 0),
        oldLevel = oldState and oldState.level or 0,
        newLevel = newState and newState.level or 0
    })

    return true, newState, oldState
end

function Server.addSkillXp(source, skillKey, amount, reason)
    local profile = Server.getProfile(source, true)
    local _, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not profile or not resolvedKey then
        return false, 'bad-skill'
    end

    local addXp = Meska69Skills.toInt(amount, 0)
    if addXp <= 0 then
        return false, 'bad-amount'
    end

    local currentXp = profile.progress[resolvedKey] or 0
    return Server.setSkillXp(source, resolvedKey, currentXp + addXp, reason)
end

function Server.removeSkillXp(source, skillKey, amount, reason)
    local profile = Server.getProfile(source, true)
    local _, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not profile or not resolvedKey then
        return false, 'bad-skill'
    end

    local removeXp = Meska69Skills.toInt(amount, 0)
    if removeXp <= 0 then
        return false, 'bad-amount'
    end

    local currentXp = profile.progress[resolvedKey] or 0
    return Server.setSkillXp(source, resolvedKey, currentXp - removeXp, reason)
end

function Server.resetPlayer(source)
    local profile = Server.getProfile(source, true)
    if not profile then
        return false
    end

    profile.progress = Meska69Skills.getEmptyProgress()
    profile.name = Server.getName(source)
    Server.markDirty(source)

    Server.syncPlayer(source, {
        reason = 'reset',
        resetAll = true
    })

    return true
end

CreateThread(function()
    while true do
        Wait(Config.SaveInterval)
        Server.saveAll()
    end
end)
