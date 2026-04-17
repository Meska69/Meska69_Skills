lib.locale()
Meska69Skills.validateConfig()

local ESX = exports['es_extended']:getSharedObject()

Meska69SkillsClient = Meska69SkillsClient or {}
Meska69SkillsClient.ESX = ESX
Meska69SkillsClient.data = nil
Meska69SkillsClient.loaded = false
Meska69SkillsClient.lastStatValues = {}
Meska69SkillsClient.sprintAssistRemaining = nil
Meska69SkillsClient.applied = {
    runMultiplier = nil,
    swimMultiplier = nil,
    meleeDamageMultiplier = nil,
    weaponDamageMultiplier = nil
}
Meska69SkillsClient.effects = {
    runMultiplier = 1.0,
    staminaRestore = 0.0,
    sprintAssistSeconds = 0.0,
    swimMultiplier = 1.0,
    meleeDamageMultiplier = 1.0,
    weaponDamageMultiplier = 1.0
}

function Meska69SkillsClient.notify(notifyType, key, ...)
    lib.notify({
        title = Config.MenuTitle,
        description = locale(key, ...),
        type = notifyType or 'inform',
        position = Config.NotifyPosition
    })
end

function Meska69SkillsClient.getSkill(skillKey)
    if not Meska69SkillsClient.data or type(Meska69SkillsClient.data.skills) ~= 'table' then
        return nil
    end

    local _, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not resolvedKey then
        return nil
    end

    return Meska69SkillsClient.data.skills[resolvedKey]
end

function Meska69SkillsClient.setData(data, change)
    if type(data) ~= 'table' or type(data.skills) ~= 'table' then
        return
    end

    Meska69SkillsClient.data = data

    if Meska69SkillsClient.refreshEffects then
        Meska69SkillsClient.refreshEffects(true)
    end

    if change and change.skill and change.addedXp and change.addedXp ~= 0 then
        local skill = Config.Skills[change.skill]
        if skill then
            Meska69SkillsClient.notify('inform', 'xp_added', skill.label, change.addedXp)

            if (change.newLevel or 0) > (change.oldLevel or 0) then
                Meska69SkillsClient.notify('success', 'level_up', skill.label, change.newLevel)
            end
        end
    end

    if Meska69SkillsClient.refreshMenu then
        Meska69SkillsClient.refreshMenu()
    end
end

function Meska69SkillsClient.fetchData()
    if not Meska69SkillsClient.loaded then
        return false
    end

    local data = lib.callback.await('meska69_skills:serveris:gautiDuomenis', false)
    if not data then
        return false
    end

    Meska69SkillsClient.setData(data)
    return true
end
