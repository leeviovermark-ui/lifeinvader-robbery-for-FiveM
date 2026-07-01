lib.locale(Config.Locale or 'en')

local activeRobbery
local textUiMode
local textUiValue
local targetZone

local function notify(data)
    data.position = data.position or Config.Notifications.position
    lib.notify(data)
end

local function showTextUI(mode, text, options)
    if textUiMode == mode and textUiValue == text then return end

    lib.showTextUI(text, options)
    textUiMode = mode
    textUiValue = text
end

local function hideTextUI(mode)
    if textUiMode ~= mode then return end

    lib.hideTextUI()
    textUiMode = nil
    textUiValue = nil
end

local function clearActiveRobbery()
    activeRobbery = nil
    hideTextUI('countdown')
end

local function startRobbery()
    if activeRobbery then
        notify({
            title = locale('notify_title'),
            description = locale('already_waiting'),
            type = Config.Notifications.errorType
        })
        return
    end

    TriggerServerEvent('lifeinvader_robbery:server:startRobbery')
end

RegisterNetEvent('lifeinvader_robbery:client:notify', function(description, nType, title, duration)
    notify({
        title = title or locale('notify_title'),
        description = description,
        type = nType or 'inform',
        duration = duration
    })
end)

RegisterNetEvent('lifeinvader_robbery:client:robberyStarted', function(robberyId, duration)
    activeRobbery = {
        id = robberyId,
        endsAt = GetGameTimer() + (duration * 1000)
    }

    hideTextUI('prompt')

    notify({
        title = locale('notify_title'),
        description = locale('robbery_started', duration),
        type = Config.Notifications.startType
    })

    CreateThread(function()
        while activeRobbery and activeRobbery.id == robberyId do
            local ped = PlayerPedId()
            local remaining = math.max(0, math.ceil((activeRobbery.endsAt - GetGameTimer()) / 1000))

            if Config.TextUI.showCountdown then
                showTextUI('countdown', locale('robbery_timer', remaining), {
                    position = Config.TextUI.countdownPosition,
                    icon = 'fa-solid fa-clock'
                })
            end

            if Config.Robbery.cancelOnDeath and IsEntityDead(ped) then
                TriggerServerEvent('lifeinvader_robbery:server:cancelRobbery', robberyId, 'dead')
                clearActiveRobbery()
                break
            end

            if Config.Robbery.requireStayInArea then
                local distance = #(GetEntityCoords(ped) - Config.Robbery.coords)

                if distance > Config.Robbery.stayRadius then
                    TriggerServerEvent('lifeinvader_robbery:server:cancelRobbery', robberyId, 'too_far')
                    clearActiveRobbery()
                    break
                end
            end

            Wait(1000)
        end
    end)
end)

RegisterNetEvent('lifeinvader_robbery:client:robberyFinished', function()
    clearActiveRobbery()
end)

RegisterNetEvent('lifeinvader_robbery:client:robberyCancelled', function()
    clearActiveRobbery()
end)

local function createTarget()
    if not Config.Target.enabled then return false end
    if GetResourceState('ox_target') ~= 'started' then
        print('[lifeinvader_robbery] Config.Target.enabled is true, but ox_target is not started. Marker mode is still available.')
        return false
    end

    targetZone = exports.ox_target:addSphereZone({
        coords = Config.Robbery.coords,
        radius = Config.Target.radius,
        drawSprite = Config.Target.drawSprite,
        options = {
            {
                name = 'lifeinvader_robbery_start',
                icon = Config.Target.icon,
                label = Config.Target.label,
                distance = Config.Target.distance,
                canInteract = function()
                    return not activeRobbery
                end,
                onSelect = startRobbery
            }
        }
    })

    return true
end

CreateThread(function()
    createTarget()

    if not Config.Marker.enabled then return end

    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local playerCoords = GetEntityCoords(ped)
        local distance = #(playerCoords - Config.Robbery.coords)

        if distance <= Config.Marker.drawDistance then
            sleep = 0

            DrawMarker(
                Config.Marker.type,
                Config.Robbery.coords.x,
                Config.Robbery.coords.y,
                Config.Robbery.coords.z + Config.Marker.zOffset,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                Config.Marker.scale.x,
                Config.Marker.scale.y,
                Config.Marker.scale.z,
                Config.Marker.color.r,
                Config.Marker.color.g,
                Config.Marker.color.b,
                Config.Marker.color.a,
                Config.Marker.bobUpAndDown,
                false,
                2,
                Config.Marker.rotate,
                nil,
                nil,
                false
            )

            if not activeRobbery and distance <= Config.Marker.interactDistance then
                showTextUI('prompt', locale('press_start'), {
                    position = Config.TextUI.promptPosition,
                    icon = 'fa-solid fa-keyboard'
                })

                if IsControlJustReleased(0, Config.Input.startKey) then
                    startRobbery()
                end
            else
                hideTextUI('prompt')
            end
        else
            hideTextUI('prompt')
        end

        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if resourceName ~= GetCurrentResourceName() then return end

    if textUiMode then
        lib.hideTextUI()
    end

    if targetZone and GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeZone(targetZone)
    end
end)
