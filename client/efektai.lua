local Client = Meska69SkillsClient

local function getSkillState(skillKey)
    return Client.getSkill(skillKey)
end

local function getLevelData(skillKey)
    local skillState = getSkillState(skillKey)
    return skillState and skillState.levelData or Meska69Skills.getLevelData(skillKey, 0)
end

local function getProgressRatio(skillState)
    if not skillState or skillState.isMax or (skillState.xpToNext or 0) <= 0 then
        return 1.0
    end

    return Meska69Skills.clamp((skillState.currentXp or 0) / skillState.xpToNext, 0.0, 1.0)
end

local function interpolateLevelValue(skillKey, valueKey, default)
    local skillState = getSkillState(skillKey)
    local currentLevelData = skillState and skillState.levelData or Meska69Skills.getLevelData(skillKey, 0)
    local currentValue = currentLevelData and tonumber(currentLevelData[valueKey]) or nil

    if currentValue == nil then
        return default
    end

    local nextLevelData = skillState and skillState.nextLevel or nil
    local nextValue = nextLevelData and tonumber(nextLevelData[valueKey]) or nil

    if nextValue == nil then
        return currentValue
    end

    local progressRatio = getProgressRatio(skillState)
    return currentValue + ((nextValue - currentValue) * progressRatio)
end

local function applyStat(skillKey, value)
    local skill = Config.Skills[skillKey]
    if not skill or not skill.stat or type(StatSetInt) ~= 'function' then
        return
    end

    local statValue = math.max(0, Meska69Skills.toInt(value, 0))
    if Client.lastStatValues[skillKey] == statValue then
        return
    end

    Client.lastStatValues[skillKey] = statValue
    StatSetInt(joaat(skill.stat), statValue, true)
end

local function applyPassiveEffects(force)
    local playerId = PlayerId()

    if force or Client.applied.runMultiplier ~= Client.effects.runMultiplier then
        SetRunSprintMultiplierForPlayer(playerId, Client.effects.runMultiplier)
        Client.applied.runMultiplier = Client.effects.runMultiplier
    end

    if force or Client.applied.swimMultiplier ~= Client.effects.swimMultiplier then
        SetSwimMultiplierForPlayer(playerId, Client.effects.swimMultiplier)
        Client.applied.swimMultiplier = Client.effects.swimMultiplier
    end

    if force or Client.applied.meleeDamageMultiplier ~= Client.effects.meleeDamageMultiplier then
        if type(SetPlayerMeleeWeaponDamageModifier) == 'function' then
            SetPlayerMeleeWeaponDamageModifier(playerId, Client.effects.meleeDamageMultiplier)
        end

        Client.applied.meleeDamageMultiplier = Client.effects.meleeDamageMultiplier
    end

    if force or Client.applied.weaponDamageMultiplier ~= Client.effects.weaponDamageMultiplier then
        if type(SetPlayerWeaponDamageModifier) == 'function' then
            SetPlayerWeaponDamageModifier(playerId, Client.effects.weaponDamageMultiplier)
        end

        Client.applied.weaponDamageMultiplier = Client.effects.weaponDamageMultiplier
    end
end

function Client.refreshEffects(force)
    local endurance = getLevelData('istverme')
    local swimming = getLevelData('plaukimas')
    local strength = getLevelData('jega')
    local shooting = getLevelData('saudymas')
    local previousSprintAssistSeconds = Client.effects.sprintAssistSeconds or 0.0

    Client.effects.runMultiplier = Meska69Skills.clamp(interpolateLevelValue('istverme', 'runMultiplier', endurance.runMultiplier or 1.0), 1.0, 1.49)
    Client.effects.staminaRestore = Meska69Skills.clamp(interpolateLevelValue('istverme', 'staminaRestore', endurance.staminaRestore or 0.0), 0.0, 1.0)
    Client.effects.sprintAssistSeconds = Meska69Skills.clamp(interpolateLevelValue('istverme', 'sprintAssistSeconds', endurance.sprintAssistSeconds or 0.0), 0.0, 180.0)
    Client.effects.swimMultiplier = Meska69Skills.clamp(interpolateLevelValue('plaukimas', 'swimMultiplier', swimming.swimMultiplier or 1.0), 1.0, 1.49)
    Client.effects.meleeDamageMultiplier = Meska69Skills.clamp(interpolateLevelValue('jega', 'meleeDamageMultiplier', strength.meleeDamageMultiplier or 1.0), 1.0, 5.0)
    Client.effects.weaponDamageMultiplier = Meska69Skills.clamp(interpolateLevelValue('saudymas', 'weaponDamageMultiplier', shooting.weaponDamageMultiplier or 1.0), 1.0, 5.0)

    if Client.sprintAssistRemaining == nil then
        Client.sprintAssistRemaining = Client.effects.sprintAssistSeconds
    elseif Client.sprintAssistRemaining > Client.effects.sprintAssistSeconds then
        Client.sprintAssistRemaining = Client.effects.sprintAssistSeconds
    elseif Client.effects.sprintAssistSeconds > previousSprintAssistSeconds then
        Client.sprintAssistRemaining = math.min(
            Client.effects.sprintAssistSeconds,
            Client.sprintAssistRemaining + (Client.effects.sprintAssistSeconds - previousSprintAssistSeconds)
        )
    end

    applyStat('istverme', math.floor(interpolateLevelValue('istverme', 'nativeValue', endurance.nativeValue or 0) + 0.5))
    applyStat('plaukimas', math.floor(interpolateLevelValue('plaukimas', 'nativeValue', swimming.nativeValue or 0) + 0.5))
    applyStat('jega', math.floor(interpolateLevelValue('jega', 'nativeValue', strength.nativeValue or 0) + 0.5))
    applyStat('saudymas', math.floor(interpolateLevelValue('saudymas', 'nativeValue', shooting.nativeValue or 0) + 0.5))

    applyPassiveEffects(force)
end

function Client.resetEffects()
    local playerId = PlayerId()

    SetRunSprintMultiplierForPlayer(playerId, 1.0)
    SetSwimMultiplierForPlayer(playerId, 1.0)

    if type(SetPlayerMeleeWeaponDamageModifier) == 'function' then
        SetPlayerMeleeWeaponDamageModifier(playerId, 1.0)
    end

    if type(SetPlayerWeaponDamageModifier) == 'function' then
        SetPlayerWeaponDamageModifier(playerId, 1.0)
    end

    for _, skillKey in ipairs(Config.SkillOrder) do
        applyStat(skillKey, 0)
    end

    Client.applied = {
        runMultiplier = nil,
        swimMultiplier = nil,
        meleeDamageMultiplier = nil,
        weaponDamageMultiplier = nil
    }

    Client.effects = {
        runMultiplier = 1.0,
        staminaRestore = 0.0,
        sprintAssistSeconds = 0.0,
        swimMultiplier = 1.0,
        meleeDamageMultiplier = 1.0,
        weaponDamageMultiplier = 1.0
    }

    Client.sprintAssistRemaining = nil
end

CreateThread(function()
    local lastTick = GetGameTimer()

    while true do
        if Client.loaded and Client.data then
            local now = GetGameTimer()
            local deltaSeconds = math.max(0.0, (now - lastTick) / 1000.0)
            lastTick = now
            local ped = PlayerPedId()
            if DoesEntityExist(ped) and not IsEntityDead(ped) then
                local playerId = PlayerId()
                local maxSprintAssist = Client.effects.sprintAssistSeconds or 0.0

                if Client.sprintAssistRemaining == nil then
                    Client.sprintAssistRemaining = maxSprintAssist
                end

                if IsPedOnFoot(ped) and not IsPedSwimming(ped) and not IsPedSwimmingUnderWater(ped) then
                    if IsPedSprinting(ped) and maxSprintAssist > 0.0 and Client.sprintAssistRemaining > 0.0 then
                        Client.sprintAssistRemaining = math.max(0.0, Client.sprintAssistRemaining - deltaSeconds)
                        RestorePlayerStamina(playerId, 1.0)
                    elseif Client.effects.staminaRestore > 0.0 then
                        RestorePlayerStamina(playerId, Client.effects.staminaRestore)

                        if maxSprintAssist > 0.0 then
                            local rechargeRate = 1.0 + (Client.effects.staminaRestore * 2.0)
                            Client.sprintAssistRemaining = math.min(
                                maxSprintAssist,
                                (Client.sprintAssistRemaining or 0.0) + (deltaSeconds * rechargeRate)
                            )
                        end
                    end
                end
            end

            Wait(250)
        else
            lastTick = GetGameTimer()
            Wait(1500)
        end
    end
end)
