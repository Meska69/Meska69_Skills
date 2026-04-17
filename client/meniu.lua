local Client = Meska69SkillsClient
local menuId = 'meska69_skills:main'
local menuOpen = false

local function formatProgress(skillState)
    if skillState.isMax then
        return locale('max_level_reached')
    end

    return locale('progress_line', skillState.currentXp, skillState.xpToNext, skillState.progress)
end

local function buildLevelOptions(skillKey)
    local skill = Config.Skills[skillKey]
    local skillState = Client.getSkill(skillKey)
    local options = {
        {
            title = locale('current_level'),
            description = skillState and ('%s | %s'):format(skillState.levelName, formatProgress(skillState)) or '-',
            icon = skill.icon,
            disabled = true,
            metadata = {
                { label = locale('bonus'), value = skillState and skillState.bonus or '-' },
                { label = locale('total_xp'), value = skillState and skillState.totalXp or 0 }
            }
        }
    }

    for index = 1, #skill.levels do
        local levelData = skill.levels[index]
        local unlocked = skillState and (skillState.level or 0) >= (levelData.level or 0)

        options[#options + 1] = {
            title = locale('level_name', levelData.level, levelData.name),
            description = levelData.bonus,
            icon = unlocked and 'circle-check' or 'circle',
            disabled = true,
            metadata = {
                { label = locale('xp_needed'), value = levelData.xpToNext > 0 and levelData.xpToNext or locale('max_level') }
            }
        }
    end

    return options
end

local function openSkillMenu(skillKey)
    local skillState = Client.getSkill(skillKey)
    local skill = Config.Skills[skillKey]
    if not skillState or not skill then
        return
    end

    local skillMenuId = ('meska69_skills:skill:%s'):format(skillKey)

    lib.registerContext({
        id = skillMenuId,
        title = ('%s - %s'):format(skill.label, skillState.levelName),
        menu = menuId,
        options = buildLevelOptions(skillKey)
    })

    lib.showContext(skillMenuId)
end

local function buildMainOptions()
    local options = {}

    for _, skillKey in ipairs(Config.SkillOrder) do
        local skillState = Client.getSkill(skillKey)
        local skill = Config.Skills[skillKey]

        if skillState and skill then
            options[#options + 1] = {
                title = locale('menu_skill_name', skill.label, skillState.level),
                description = ('%s | %s'):format(skillState.bonus, formatProgress(skillState)),
                icon = skill.icon,
                metadata = {
                    { label = locale('level_label'), value = skillState.levelName },
                    { label = locale('total_xp'), value = skillState.totalXp }
                },
                onSelect = function()
                    openSkillMenu(skillKey)
                end
            }
        end
    end

    options[#options + 1] = {
        title = locale('refresh_data'),
        description = locale('refresh_data_desc'),
        icon = 'arrows-rotate',
        onSelect = function()
            Client.fetchData()
            Client.openMenu()
        end
    }

    return options
end

function Client.refreshMenu()
    if menuOpen and lib.getOpenContextMenu() == menuId then
        Client.openMenu()
    end
end

function Client.openMenu()
    if not Client.loaded then
        Client.notify('error', 'player_not_loaded')
        return
    end

    if not Client.data and not Client.fetchData() then
        Client.notify('error', 'data_fetch_failed')
        return
    end

    menuOpen = true

    lib.registerContext({
        id = menuId,
        title = locale('menu_title', Client.data and Client.data.name or locale('unknown_player')),
        options = buildMainOptions()
    })

    lib.showContext(menuId)
end
