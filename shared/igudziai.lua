function Meska69Skills.getSkill(skillKey)
    local resolvedKey = Meska69Skills.resolveSkillKey(skillKey)
    if not resolvedKey then
        return nil, nil
    end

    return Config.Skills[resolvedKey], resolvedKey
end

function Meska69Skills.getEmptyProgress()
    local progress = {}

    for _, skillKey in ipairs(Config.SkillOrder) do
        progress[skillKey] = 0
    end

    return progress
end

function Meska69Skills.sanitizeProgress(progress)
    local clean = Meska69Skills.getEmptyProgress()

    if type(progress) ~= 'table' then
        return clean
    end

    for _, skillKey in ipairs(Config.SkillOrder) do
        clean[skillKey] = math.max(0, Meska69Skills.toInt(progress[skillKey], 0))
    end

    return clean
end

function Meska69Skills.getLevelData(skillKey, level)
    local skill = Meska69Skills.getSkill(skillKey)
    if not skill then
        return nil
    end

    local wantedLevel = Meska69Skills.toInt(level, 0)

    for index = 1, #skill.levels do
        local levelData = skill.levels[index]
        if levelData.level == wantedLevel then
            return levelData
        end
    end

    return skill.levels[1]
end

function Meska69Skills.getMaxXp(skillKey)
    local skill = Meska69Skills.getSkill(skillKey)
    if not skill then
        return 0
    end

    local total = 0
    for index = 1, #skill.levels do
        total = total + math.max(0, Meska69Skills.toInt(skill.levels[index].xpToNext, 0))
    end

    return total
end

function Meska69Skills.getXpForLevel(skillKey, level)
    local skill = Meska69Skills.getSkill(skillKey)
    if not skill then
        return 0
    end

    local wantedLevel = math.max(0, Meska69Skills.toInt(level, 0))
    local total = 0

    for index = 1, #skill.levels do
        local levelData = skill.levels[index]
        if (levelData.level or 0) >= wantedLevel then
            break
        end

        total = total + math.max(0, Meska69Skills.toInt(levelData.xpToNext, 0))
    end

    return total
end

function Meska69Skills.getSkillState(skillKey, totalXp)
    local skill, resolvedKey = Meska69Skills.getSkill(skillKey)
    if not skill then
        return nil
    end

    local fullXp = math.max(0, Meska69Skills.toInt(totalXp, 0))
    local remainingXp = fullXp

    for index = 1, #skill.levels do
        local levelData = skill.levels[index]
        local xpToNext = math.max(0, Meska69Skills.toInt(levelData.xpToNext, 0))
        local nextLevel = skill.levels[index + 1]

        if not nextLevel or xpToNext == 0 then
            return {
                key = resolvedKey,
                label = skill.label,
                icon = skill.icon,
                level = levelData.level,
                levelName = levelData.name,
                bonus = levelData.bonus,
                totalXp = fullXp,
                currentXp = 0,
                xpToNext = 0,
                progress = 100,
                isMax = true,
                levelData = levelData,
                nextLevel = nil
            }
        end

        if remainingXp < xpToNext then
            return {
                key = resolvedKey,
                label = skill.label,
                icon = skill.icon,
                level = levelData.level,
                levelName = levelData.name,
                bonus = levelData.bonus,
                totalXp = fullXp,
                currentXp = remainingXp,
                xpToNext = xpToNext,
                progress = math.floor((remainingXp / xpToNext) * 100),
                isMax = false,
                levelData = levelData,
                nextLevel = nextLevel
            }
        end

        remainingXp = remainingXp - xpToNext
    end

    return nil
end

function Meska69Skills.getAllSkillStates(progress)
    local cleanProgress = Meska69Skills.sanitizeProgress(progress)
    local result = {}

    for _, skillKey in ipairs(Config.SkillOrder) do
        result[skillKey] = Meska69Skills.getSkillState(skillKey, cleanProgress[skillKey] or 0)
    end

    return result
end
