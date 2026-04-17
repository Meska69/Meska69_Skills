local Client = Meska69SkillsClient
local lastSent = {}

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
    if not IsPedArmed(ped, 4) then
        return false
    end

    local weapon = GetSelectedPedWeapon(ped)
    if not weapon or weapon == `WEAPON_UNARMED` then
        return false
    end

    return Config.WeaponGroups.heavy[getWeaponGroup(weapon)] == true
end

local function getMeleeTarget(ped)
    if type(GetMeleeTargetForPed) ~= 'function' or not IsPedInMeleeCombat(ped) then
        return 0
    end

    local ok, target = pcall(GetMeleeTargetForPed, ped)
    if not ok or not target or target == 0 then
        return 0
    end

    if not DoesEntityExist(target) or not IsEntityAPed(target) or IsEntityDead(target) then
        return 0
    end

    return target
end

local function buildSnapshot(ped)
    local armed = IsPedArmed(ped, 4)
    local snapshot = {
        onFoot = IsPedOnFoot(ped),
        swimming = IsPedSwimming(ped),
        underwater = IsPedSwimmingUnderWater(ped),
        ragdoll = IsPedRagdoll(ped),
        falling = IsPedFalling(ped),
        climbing = IsPedClimbing(ped),
        running = IsPedRunning(ped),
        sprinting = IsPedSprinting(ped),
        armed = armed,
        shooting = armed and IsPedShooting(ped) or false,
        heavyWeapon = armed and hasHeavyWeapon(ped) or false,
        meleeTarget = armed and false or (getMeleeTarget(ped) ~= 0),
        speed = GetEntitySpeed(ped),
        blend = 0.0
    }

    if type(GetPedMoveBlendRatio) == 'function' then
        local ok, blend = pcall(GetPedMoveBlendRatio, ped)
        if ok and type(blend) == 'number' then
            snapshot.blend = blend
        end
    end

    return snapshot
end

local function sendActivity(activityKey, snapshot)
    TriggerServerEvent('meska69_skills:serveris:registruotiVeikla', activityKey, snapshot)
end

local function activityMatches(activityKey, snapshot)
    local activity = Config.Activities[activityKey]
    if not activity then
        return false
    end

    if activity.type == 'run' then
        if not snapshot.onFoot or snapshot.swimming or snapshot.underwater or snapshot.ragdoll or snapshot.falling or snapshot.climbing then
            return false
        end

        if activity.requiresHeavyWeapon and snapshot.heavyWeapon ~= true then
            return false
        end

        return snapshot.sprinting or snapshot.running or snapshot.speed >= 2.2 or (snapshot.blend >= 1.0 and snapshot.speed >= 1.3)
    end

    if activity.type == 'swim' then
        return snapshot.swimming or snapshot.underwater
    end

    if activity.type == 'melee' then
        return snapshot.meleeTarget and not snapshot.armed
    end

    if activity.type == 'shoot' then
        return snapshot.shooting and snapshot.armed
    end

    return false
end

local function canSend(activityKey)
    local activity = Config.Activities[activityKey]
    if not activity then
        return false
    end

    local cooldownKey = activity.cooldownKey or activityKey
    local now = GetGameTimer()
    local lastTime = lastSent[cooldownKey] or 0
    if (now - lastTime) < (activity.cooldown or 0) then
        return false
    end

    lastSent[cooldownKey] = now
    return true
end

CreateThread(function()
    while true do
        if not Client.loaded or not Client.data then
            Wait(1500)
        else
            local ped = PlayerPedId()
            if DoesEntityExist(ped) and not IsEntityDead(ped) then
                local snapshot = buildSnapshot(ped)

                for index = 1, #Config.ActivityOrder do
                    local activityKey = Config.ActivityOrder[index]
                    if activityKey ~= 'saudymas' and activityMatches(activityKey, snapshot) and canSend(activityKey) then
                        sendActivity(activityKey, snapshot)
                    end
                end
            end

            Wait(Config.ActivityCheckInterval)
        end
    end
end)

CreateThread(function()
    while true do
        if not Client.loaded or not Client.data then
            Wait(500)
        else
            local ped = PlayerPedId()
            if DoesEntityExist(ped) and not IsEntityDead(ped) and IsPedArmed(ped, 4) and IsPedShooting(ped) and canSend('saudymas') then
                local snapshot = buildSnapshot(ped)
                if activityMatches('saudymas', snapshot) then
                    sendActivity('saudymas', snapshot)
                end
            end

            Wait(75)
        end
    end
end)
