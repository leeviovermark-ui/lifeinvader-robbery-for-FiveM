lib.locale(Config.Locale or 'en')

local activeRobbery
local cooldownEndsAt = 0
local robberyCounter = 0
local QBCore

local function debugPrint(message)
    if Config.Debug then
        print(('[lifeinvader_robbery] %s'):format(message))
    end
end

local function notify(source, description, nType, title, duration)
    TriggerClientEvent(
        'lifeinvader_robbery:client:notify',
        source,
        description,
        nType,
        title or locale('notify_title'),
        duration
    )
end

local function getQBCore()
    if QBCore then return QBCore end
    if Config.Framework == 'standalone' then return nil end
    if GetResourceState('qb-core') ~= 'started' then return nil end

    local ok, core = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)

    if ok then
        QBCore = core
        return QBCore
    end

    return nil
end

local function getFrameworkName()
    if Config.Framework == 'qbcore' then return 'qbcore' end
    if Config.Framework == 'auto' and getQBCore() then return 'qbcore' end

    return 'standalone'
end

local function isNearRobbery(source, maxDistance)
    local ped = GetPlayerPed(source)
    if ped == 0 then return false end

    local coords = GetEntityCoords(ped)
    return #(coords - Config.Robbery.coords) <= maxDistance
end

local function hasAlertJob(jobName)
    for _, allowedJob in ipairs(Config.Alert.jobs or {}) do
        if allowedJob == jobName then return true end
    end

    return false
end

local function sendRobberyAlert()
    if not Config.Alert.enabled then return end

    local payload = {
        title = Config.Alert.title,
        description = Config.Alert.message,
        type = Config.Notifications.alertType,
        duration = Config.Alert.duration
    }

    if Config.Alert.toAllPlayers then
        TriggerClientEvent('lifeinvader_robbery:client:notify', -1, payload.description, payload.type, payload.title, payload.duration)
        return
    end

    local core = getQBCore()
    if not core then
        TriggerClientEvent('lifeinvader_robbery:client:notify', -1, payload.description, payload.type, payload.title, payload.duration)
        return
    end

    for _, playerId in ipairs(GetPlayers()) do
        local id = tonumber(playerId)
        local player = core.Functions.GetPlayer(id)
        local jobName = player and player.PlayerData and player.PlayerData.job and player.PlayerData.job.name

        if jobName and hasAlertJob(jobName) then
            TriggerClientEvent('lifeinvader_robbery:client:notify', id, payload.description, payload.type, payload.title, payload.duration)
        end
    end
end

local function getRewardMethod()
    if Config.Reward.method == 'auto' then
        return getFrameworkName() == 'qbcore' and 'qbcore_money' or 'ox_inventory'
    end

    return Config.Reward.method
end

local function giveReward(source, amount)
    local method = getRewardMethod()

    if method == 'qbcore_money' then
        local core = getQBCore()
        if not core then return false, locale('no_qbcore') end

        local player = core.Functions.GetPlayer(source)
        if not player then return false, locale('player_missing') end

        player.Functions.AddMoney(Config.Reward.account, amount, Config.Reward.reason)
        return true
    end

    local itemName = Config.Reward.item

    if Config.Reward.checkCanCarry then
        local canCarry = exports.ox_inventory:CanCarryItem(source, itemName, amount)
        if not canCarry then return false, locale('inventory_full') end
    end

    local success, response = exports.ox_inventory:AddItem(source, itemName, amount, Config.Reward.metadata)
    if not success then
        return false, response or locale('reward_failed')
    end

    return true
end

local function getRewardAmount()
    if Config.Reward.mode == 'fixed' then
        return Config.Reward.amount
    end

    return math.random(Config.Reward.min, Config.Reward.max)
end

local function startCooldown()
    cooldownEndsAt = os.time() + Config.Robbery.cooldown
end

local function finishRobbery(robberyId)
    if not activeRobbery or activeRobbery.id ~= robberyId then return end

    local source = activeRobbery.source
    activeRobbery = nil
    startCooldown()

    if GetPlayerPed(source) == 0 then
        debugPrint(('Robbery %s ended, but player is gone.'):format(robberyId))
        return
    end

    if Config.Security.validateFinishDistance and not isNearRobbery(source, Config.Security.maxFinishDistance) then
        notify(source, locale('too_far_finish'), Config.Notifications.errorType)
        TriggerClientEvent('lifeinvader_robbery:client:robberyFinished', source)
        return
    end

    local reward = getRewardAmount()
    local success, reason = giveReward(source, reward)

    if success then
        notify(source, locale('robbery_complete', reward), Config.Notifications.successType)
    else
        notify(source, locale('reward_error', reason), Config.Notifications.errorType)
    end

    TriggerClientEvent('lifeinvader_robbery:client:robberyFinished', source)
end

local function cancelRobbery(source, robberyId, reason)
    if not activeRobbery then return end
    if activeRobbery.id ~= robberyId or activeRobbery.source ~= source then return end

    activeRobbery = nil

    if Config.Robbery.cooldownOnCancel then
        startCooldown()
    end

    local message = locale('robbery_cancelled')

    if reason == 'too_far' then
        message = locale('cancelled_too_far')
    elseif reason == 'dead' then
        message = locale('cancelled_dead')
    end

    notify(source, message, Config.Notifications.errorType)
    TriggerClientEvent('lifeinvader_robbery:client:robberyCancelled', source)
end

RegisterNetEvent('lifeinvader_robbery:server:startRobbery', function()
    local source = source
    local now = os.time()

    if activeRobbery then
        notify(source, locale('already_active'), Config.Notifications.errorType)
        return
    end

    if cooldownEndsAt > now then
        notify(source, locale('cooldown_active', cooldownEndsAt - now), Config.Notifications.errorType)
        return
    end

    if Config.Security.validateStartDistance and not isNearRobbery(source, Config.Security.maxStartDistance) then
        notify(source, locale('too_far_start'), Config.Notifications.errorType)
        return
    end

    robberyCounter = robberyCounter + 1
    local robberyId = robberyCounter
    activeRobbery = {
        id = robberyId,
        source = source
    }

    TriggerClientEvent('lifeinvader_robbery:client:robberyStarted', source, robberyId, Config.Robbery.duration)
    sendRobberyAlert()

    debugPrint(('Robbery %s started by %s.'):format(robberyId, source))

    SetTimeout(Config.Robbery.duration * 1000, function()
        finishRobbery(robberyId)
    end)
end)

RegisterNetEvent('lifeinvader_robbery:server:cancelRobbery', function(robberyId, reason)
    cancelRobbery(source, robberyId, reason)
end)

AddEventHandler('playerDropped', function()
    local source = source

    if activeRobbery and activeRobbery.source == source then
        activeRobbery = nil

        if Config.Robbery.cooldownOnCancel then
            startCooldown()
        end
    end
end)

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    math.randomseed(os.time())
    getQBCore()
end)
