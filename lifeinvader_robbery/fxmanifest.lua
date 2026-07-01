fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'lifeinvader_robbery'
author 'Lepa'
description 'Simple configurable Lifeinvader office robbery for standalone and QBCore servers.'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

files {
    'locales/*.json'
}

dependencies {
    'ox_lib',
    'ox_inventory'
}
