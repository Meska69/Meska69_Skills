function Meska69Skills.validateConfig()
    if Meska69Skills.configValidated then
        return true
    end

    for _, skillKey in ipairs(Config.SkillOrder) do
        local skill = Config.Skills[skillKey]
        if not skill then
            error('Missing skill config for ' .. tostring(skillKey))
        end

        if type(skill.levels) ~= 'table' or #skill.levels == 0 then
            error('Skill "' .. tostring(skillKey) .. '" has no levels configured')
        end

        local lastLevel = -1
        for index = 1, #skill.levels do
            local levelData = skill.levels[index]
            local level = Meska69Skills.toInt(levelData.level, -1)
            local xpToNext = Meska69Skills.toInt(levelData.xpToNext, -1)

            if level < 0 or level <= lastLevel then
                error('Levels are not sorted for skill "' .. tostring(skillKey) .. '"')
            end

            if xpToNext < 0 then
                error('Negative xpToNext found for skill "' .. tostring(skillKey) .. '"')
            end

            lastLevel = level
        end
    end

    for activityKey, activity in pairs(Config.Activities) do
        if not Config.Skills[activity.skill] then
            error('Activity "' .. tostring(activityKey) .. '" points to missing skill "' .. tostring(activity.skill) .. '"')
        end

        if Meska69Skills.toInt(activity.xp, -1) <= 0 then
            error('Activity "' .. tostring(activityKey) .. '" must give positive xp')
        end

        if Meska69Skills.toInt(activity.cooldown, -1) < 0 then
            error('Activity "' .. tostring(activityKey) .. '" has invalid cooldown')
        end
    end

    Meska69Skills.configValidated = true
    return true
end
