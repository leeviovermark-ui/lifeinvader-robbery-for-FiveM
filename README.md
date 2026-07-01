# lifeinvader_robbery

Simple Lifeinvader office robbery resource for FiveM.

## Features

- Standalone by default with `ox_inventory` money item rewards.
- QBCore support with `Config.Framework = 'qbcore'` and `Config.Reward.method = 'qbcore_money'`.
- Red ground marker with `Press E to start robbery`.
- Optional `ox_target` support.
- Configurable robbery timer, cooldown, location, reward amount, reward method, alert behavior, marker, TextUI, and security checks.
- English and Finnish locales.

## Dependencies

- `ox_lib`
- `ox_inventory`
- Optional: `ox_target`
- Optional: `qb-core` when using QBCore money rewards

## Install

1. Put `lifeinvader_robbery` in your server `resources` folder.
2. Ensure dependencies before this resource:

```cfg
ensure ox_lib
ensure ox_inventory
# ensure ox_target
# ensure qb-core
ensure lifeinvader_robbery
```

3. Edit `config.lua`.

## Common Config Changes

Standalone cash item reward:

```lua
Config.Framework = 'standalone'
Config.Reward.method = 'ox_inventory'
Config.Reward.item = 'money'
Config.Reward.mode = 'random'
Config.Reward.min = 7500
Config.Reward.max = 12500
```

Fixed reward:

```lua
Config.Reward.mode = 'fixed'
Config.Reward.amount = 10000
```

QBCore cash reward:

```lua
Config.Framework = 'qbcore'
Config.Reward.method = 'qbcore_money'
Config.Reward.account = 'cash'
```

Finnish locale:

```lua
Config.Locale = 'fi'
```

Optional ox_target:

```lua
Config.Target.enabled = true
```

The default robbery spot is:

```lua
vector3(-1054.19, -229.09, 44.02)
```

Change `Config.Robbery.coords` if your Lifeinvader second-floor interior uses different coordinates.
