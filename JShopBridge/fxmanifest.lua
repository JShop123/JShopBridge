fx_version 'cerulean'
game 'gta5'
lua54 'yes'

description 'A library of functions used to ease the bridge between JShop Scripts'
author 'JShop'
version '1.0.0'

shared_scripts {
    'config.lua',
    '@ox_lib/init.lua',
    'utils/shared.lua'
}

client_scripts {
    'utils/client/*.lua',
    'frameworks/***/client.lua',
    'appearances/***/client.lua',
    'targets/*.lua',
    'inventories/***/client.lua',
    'customize/client/*.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'utils/server/*.lua',
    'frameworks/***/server.lua',
    'inventories/***/server.lua',
    'customize/server/*.lua'
}

files {
    'import.lua'
}

dependencies {
    'oxmysql',
    'ox_lib'
}

escrow_ignore {
    'config.lua',
    'appearances/***/*.lua',
    'frameworks/***/*.lua',
    'targets/*.lua',
    'inventories/***/*.lua',
    'customize/client/*.lua',
    'customize/server/*.lua'
}