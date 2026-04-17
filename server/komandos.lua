local Server = Meska69SkillsServer

local function parseTarget(source, rawValue)
    local target = Meska69Skills.toInt(rawValue, -1)
    if target <= 0 then
        Server.notify(source, 'error', 'cmd_bad_id')
        return nil
    end

    if not Server.getPlayer(target) then
        Server.notify(source, 'error', 'cmd_player_not_found')
        return nil
    end

    return target
end

local function parseSkill(source, rawValue)
    local _, skillKey = Meska69Skills.getSkill(rawValue)
    if not skillKey then
        Server.notify(source, 'error', 'cmd_bad_skill')
        return nil
    end

    return skillKey
end

local function parseAmount(source, rawValue)
    local amount = Meska69Skills.toInt(rawValue, -1)
    if amount < 0 then
        Server.notify(source, 'error', 'cmd_bad_amount')
        return nil
    end

    return amount
end

local function checkPermission(source)
    if Server.hasPermission(source) then
        return true
    end

    Server.notify(source, 'error', 'cmd_no_permission')
    return false
end

RegisterCommand(Config.Commands.add, function(source, args)
    if not checkPermission(source) then
        return
    end

    local target = parseTarget(source, args[1])
    local skillKey = parseSkill(source, args[2])
    local amount = parseAmount(source, args[3])

    if not target or not skillKey or not amount or amount <= 0 then
        Server.notify(source, 'error', 'cmd_usage_add', Config.Commands.add)
        return
    end

    local success = Server.addSkillXp(target, skillKey, amount, 'admin_add')
    if not success then
        Server.notify(source, 'error', 'cmd_failed')
        return
    end

    Server.notify(source, 'success', 'cmd_added', amount, Config.Skills[skillKey].label, Server.getName(target))
end, false)

RegisterCommand(Config.Commands.set, function(source, args)
    if not checkPermission(source) then
        return
    end

    local target = parseTarget(source, args[1])
    local skillKey = parseSkill(source, args[2])
    local amount = parseAmount(source, args[3])

    if not target or not skillKey or amount == nil then
        Server.notify(source, 'error', 'cmd_usage_set', Config.Commands.set)
        return
    end

    local success = Server.setSkillXp(target, skillKey, amount, 'admin_set')
    if not success then
        Server.notify(source, 'error', 'cmd_failed')
        return
    end

    Server.notify(source, 'success', 'cmd_set', Config.Skills[skillKey].label, amount, Server.getName(target))
end, false)

RegisterCommand(Config.Commands.remove, function(source, args)
    if not checkPermission(source) then
        return
    end

    local target = parseTarget(source, args[1])
    local skillKey = parseSkill(source, args[2])
    local amount = parseAmount(source, args[3])

    if not target or not skillKey or not amount or amount <= 0 then
        Server.notify(source, 'error', 'cmd_usage_remove', Config.Commands.remove)
        return
    end

    local success = Server.removeSkillXp(target, skillKey, amount, 'admin_remove')
    if not success then
        Server.notify(source, 'error', 'cmd_failed')
        return
    end

    Server.notify(source, 'success', 'cmd_removed', amount, Config.Skills[skillKey].label, Server.getName(target))
end, false)

RegisterCommand(Config.Commands.reset, function(source, args)
    if not checkPermission(source) then
        return
    end

    local target = parseTarget(source, args[1])
    if not target then
        Server.notify(source, 'error', 'cmd_usage_reset', Config.Commands.reset)
        return
    end

    local success = Server.resetPlayer(target)
    if not success then
        Server.notify(source, 'error', 'cmd_failed')
        return
    end

    Server.notify(source, 'success', 'cmd_reset', Server.getName(target))
end, false)

exports('GetSkill', function(source, skillKey)
    return Server.getSkill(source, skillKey)
end)

exports('AddSkillXp', function(source, skillKey, amount, reason)
    return Server.addSkillXp(source, skillKey, amount, reason)
end)

exports('SetSkillXp', function(source, skillKey, amount, reason)
    return Server.setSkillXp(source, skillKey, amount, reason)
end)

exports('RemoveSkillXp', function(source, skillKey, amount, reason)
    return Server.removeSkillXp(source, skillKey, amount, reason)
end)

exports('GautiIguzi', function(source, skillKey)
    return Server.getSkill(source, skillKey)
end)

exports('PridetiPatirti', function(source, skillKey, amount, reason)
    return Server.addSkillXp(source, skillKey, amount, reason)
end)

exports('NustatytiPatirti', function(source, skillKey, amount, reason)
    return Server.setSkillXp(source, skillKey, amount, reason)
end)

exports('AtimtiPatirti', function(source, skillKey, amount, reason)
    return Server.removeSkillXp(source, skillKey, amount, reason)
end)
