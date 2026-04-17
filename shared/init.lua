Meska69Skills = Meska69Skills or {}

function Meska69Skills.toInt(value, default)
    local number = tonumber(value)
    if not number then
        return math.floor(default or 0)
    end

    return math.floor(number)
end

function Meska69Skills.clamp(value, min, max)
    local number = tonumber(value) or 0

    if min ~= nil and number < min then
        number = min
    end

    if max ~= nil and number > max then
        number = max
    end

    return number
end

function Meska69Skills.resolveSkillKey(value)
    if type(value) ~= 'string' then
        return nil
    end

    local key = value:lower():gsub('%s+', ''):gsub('-', ''):gsub('_', '')
    if Config.SkillAliases[key] then
        return Config.SkillAliases[key]
    end

    if Config.Skills[key] then
        return key
    end

    return nil
end
