local Server = Meska69SkillsServer

local function getPlayerPedSafe(source)
    local ped = GetPlayerPed(source)
    if not ped or ped <= 0 or not DoesEntityExist(ped) then
        return 0
    end

    return ped
end

local function callBool(nativeFn, ...)
    if type(nativeFn) ~= 'function' then
        return false
    end

    local ok, result = pcall(nativeFn, ...)
    return ok and (result == true or result == 1)
end

local function isEntityDeadSafe(entity)
    if not entity or entity == 0 then
        return true
    end

    if type(IsEntityDead) == 'function' then
        local ok, result = pcall(IsEntityDead, entity)
        if ok then
            return result == true or result == 1
        end
    end

    if type(IsPedDeadOrDying) == 'function' then
        local ok, result = pcall(IsPedDeadOrDying, entity, true)
        if ok then
            return result == true or result == 1
        end
    end

    if type(IsPedFatallyInjured) == 'function' then
        local ok, result = pcall(IsPedFatallyInjured, entity)
        if ok then
            return result == true or result == 1
        end
    end

    if type(GetEntityHealth) == 'function' then
        local ok, health = pcall(GetEntityHealth, entity)
        if ok and type(health) == 'number' then
            return health <= 0
        end
    end

    return false
end

local function normalizeBool(value)
    return value == true or value == 1 or value == '1'
end

local function isOnFoot(ped)
    return callBool(IsPedOnFoot, ped)
end

local function isRunning(ped)
    if callBool(IsPedSprinting, ped) or callBool(IsPedRunning, ped) then
        return true
    end

    local speed = GetEntitySpeed(ped)
    if speed >= 2.2 then
        return true
    end

    if type(GetPedMoveBlendRatio) ~= 'function' then
        return false
    end

    local ok, blend = pcall(GetPedMoveBlendRatio, ped)
    return ok and type(blend) == 'number' and blend >= 1.0 and speed >= 1.3
end

local function getWeaponGroup(weapon)
    if type(GetWeapontypeGroup) ~= 'function' then
        return 0
    end

    local ok, result = pcall(GetWeapontypeGroup, weapon)
    if not ok then
        return 0
    end

    return result
end

local function hasHeavyWeapon(ped)
    if not callBool(IsPedArmed, ped, 4) then
        return false
    end

    local weapon = GetSelectedPedWeapon(ped)
    if not weapon or weapon == `WEAPON_UNARMED` then
        return false
    end

    return Config.WeaponGroups.heavy[getWeaponGroup(weapon)] == true
end

local function hasMeleeTarget(ped)
    if type(GetMeleeTargetForPed) ~= 'function' or not callBool(IsPedInMeleeCombat, ped) then
        return false
    end

    local ok, target = pcall(GetMeleeTargetForPed, ped)
    if not ok or not target or target == 0 or not DoesEntityExist(target) then
        return false
    end

    return IsEntityAPed(target) and not isEntityDeadSafe(target)
end

local function sanitizeSnapshot(snapshot)
    if type(snapshot) ~= 'table' then
        return nil
    end

    return {
        onFoot = normalizeBool(snapshot.onFoot),
        swimming = normalizeBool(snapshot.swimming),
        underwater = normalizeBool(snapshot.underwater),
        ragdoll = normalizeBool(snapshot.ragdoll),
        falling = normalizeBool(snapshot.falling),
        climbing = normalizeBool(snapshot.climbing),
        running = normalizeBool(snapshot.running),
        sprinting = normalizeBool(snapshot.sprinting),
        shooting = normalizeBool(snapshot.shooting),
        armed = normalizeBool(snapshot.armed),
        heavyWeapon = normalizeBool(snapshot.heavyWeapon),
        meleeTarget = normalizeBool(snapshot.meleeTarget),
        speed = tonumber(snapshot.speed) or 0.0,
        blend = tonumber(snapshot.blend) or 0.0
    }
end

function Server.checkActivityWindow(source)
    local now = GetGameTimer()
    local state = Server.activityWindow[source]

    if not state or (now - state.startedAt) > Config.ActivityWindowMs then
        Server.activityWindow[source] = {
            startedAt = now,
            count = 1
        }
        return true, 'window-reset'
    end

    state.count = state.count + 1
    if state.count > Config.ActivityWindowLimit then
        return false, 'activity-window-limit'
    end

    return true, 'window-ok'
end

function Server.checkCooldown(source, activityKey, activity)
    local cooldownKey = activity.cooldownKey or activityKey
    local playerCooldowns = Server.cooldowns[source]

    if not playerCooldowns then
        playerCooldowns = {}
        Server.cooldowns[source] = playerCooldowns
    end

    local lastTime = playerCooldowns[cooldownKey] or 0
    local now = GetGameTimer()
    if (now - lastTime) < (activity.cooldown or 0) then
        return false, ('cooldown-active:%s'):format(cooldownKey)
    end

    playerCooldowns[cooldownKey] = now
    return true, ('cooldown-ok:%s'):format(cooldownKey)
end

function Server.validateActivity(source, activityKey, snapshot)
    local activity = Config.Activities[activityKey]
    if not activity then
        return false, 'unknown-activity'
    end

    local ped = getPlayerPedSafe(source)
    if ped == 0 then
        return false, 'ped-not-found'
    end

    if isEntityDeadSafe(ped) then
        return false, 'ped-dead'
    end

    local cleanSnapshot = sanitizeSnapshot(snapshot)

    if activity.type == 'run' then
        if cleanSnapshot then
            if not cleanSnapshot.onFoot or cleanSnapshot.swimming or cleanSnapshot.underwater or cleanSnapshot.ragdoll or cleanSnapshot.falling or cleanSnapshot.climbing then
                return false, 'run-snapshot-invalid-state'
            end

            if activity.requiresHeavyWeapon and cleanSnapshot.heavyWeapon ~= true then
                return false, 'run-heavy-weapon-required'
            end

            if cleanSnapshot.sprinting or cleanSnapshot.running or cleanSnapshot.speed >= 2.2 or (cleanSnapshot.blend >= 1.0 and cleanSnapshot.speed >= 1.3) then
                return true, 'run-snapshot-ok'
            end

            return false, 'run-snapshot-too-slow'
        end

        if not isOnFoot(ped) or callBool(IsPedSwimming, ped) or callBool(IsPedSwimmingUnderWater, ped) then
            return false, 'run-ped-invalid-state'
        end

        if callBool(IsPedRagdoll, ped) or callBool(IsPedFalling, ped) or callBool(IsPedClimbing, ped) then
            return false, 'run-ped-ragdoll-fall-climb'
        end

        if activity.requiresHeavyWeapon and not hasHeavyWeapon(ped) then
            return false, 'run-heavy-weapon-missing'
        end

        if isRunning(ped) then
            return true, 'run-ped-ok'
        end

        return false, 'run-ped-too-slow'
    end

    if activity.type == 'swim' then
        if cleanSnapshot then
            if cleanSnapshot.swimming or cleanSnapshot.underwater then
                return true, 'swim-snapshot-ok'
            end

            return false, 'swim-snapshot-invalid'
        end

        if callBool(IsPedSwimming, ped) or callBool(IsPedSwimmingUnderWater, ped) then
            return true, 'swim-ped-ok'
        end

        return false, 'swim-ped-invalid'
    end

    if activity.type == 'melee' then
        if cleanSnapshot then
            if cleanSnapshot.meleeTarget and not cleanSnapshot.armed then
                return true, 'melee-snapshot-ok'
            end

            return false, 'melee-snapshot-invalid'
        end

        if not callBool(IsPedArmed, ped, 4) and hasMeleeTarget(ped) then
            return true, 'melee-ped-ok'
        end

        return false, 'melee-ped-invalid'
    end

    if activity.type == 'shoot' then
        if cleanSnapshot then
            if cleanSnapshot.shooting and cleanSnapshot.armed then
                return true, 'shoot-snapshot-ok'
            end

            return false, 'shoot-snapshot-invalid'
        end

        if callBool(IsPedShooting, ped) and callBool(IsPedArmed, ped, 4) then
            return true, 'shoot-ped-ok'
        end

        return false, 'shoot-ped-invalid'
    end

    return false, 'unsupported-activity-type'
end
