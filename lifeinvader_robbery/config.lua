Config = {}

-- Language file from locales/. Use 'en' or 'fi'.
Config.Locale = 'en'

-- 'standalone' uses ox_inventory rewards. 'qbcore' uses qb-core when configured below.
-- 'auto' uses QBCore if qb-core is running, otherwise falls back to ox_inventory.
Config.Framework = 'standalone'

Config.Debug = false

Config.Robbery = {
    -- Adjust this to your Lifeinvader second-floor office spot if your map/interior differs.
    coords = vector3(-1054.19, -229.09, 44.02),

    duration = 300, -- seconds, 300 = 5 minutes
    cooldown = 900, -- seconds before another robbery can start

    requireStayInArea = true,
    stayRadius = 35.0,
    cancelOnDeath = true,

    -- If true, a cancelled robbery also starts the cooldown.
    cooldownOnCancel = false
}

Config.Marker = {
    enabled = true,
    type = 1,
    drawDistance = 22.0,
    interactDistance = 1.8,
    zOffset = -0.95,
    scale = vector3(1.35, 1.35, 0.25),
    color = { r = 255, g = 0, b = 0, a = 180 },
    bobUpAndDown = false,
    rotate = false
}

Config.Target = {
    -- Optional. Requires ox_target to be ensured before this resource.
    enabled = false,
    radius = 1.5,
    distance = 2.0,
    icon = 'fa-solid fa-user-secret',
    label = 'Start Lifeinvader robbery',
    drawSprite = true
}

Config.Input = {
    -- 38 is E.
    startKey = 38
}

Config.Reward = {
    -- 'ox_inventory', 'qbcore_money', or 'auto'.
    -- ox_inventory gives an item such as 'money'. QBCore adds account money.
    method = 'ox_inventory',

    -- 'random' uses min/max. 'fixed' always gives amount.
    mode = 'random',
    amount = 10000,
    min = 7500,
    max = 12500,

    item = 'money',
    metadata = {},
    checkCanCarry = true,

    account = 'cash',
    reason = 'lifeinvader-robbery'
}

Config.Alert = {
    enabled = true,

    -- Default matches your requested message and sends it to everyone.
    toAllPlayers = true,
    message = 'Yo, oppsit haastaa toimistol',
    title = 'Lifeinvader',
    duration = 8000,

    -- Used only when toAllPlayers = false and QBCore is available.
    jobs = { 'police' }
}

Config.Notifications = {
    position = 'top',
    startType = 'inform',
    alertType = 'warning',
    successType = 'success',
    errorType = 'error'
}

Config.TextUI = {
    promptPosition = 'left-center',
    countdownPosition = 'right-center',
    showCountdown = true
}

Config.Security = {
    validateStartDistance = true,
    maxStartDistance = 8.0,

    -- Usually false because the client already handles leaving the area.
    validateFinishDistance = false,
    maxFinishDistance = 45.0
}
