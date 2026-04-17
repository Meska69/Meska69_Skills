fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Meska69'
description 'Skillsai'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared/init.lua',
    'shared/igudziai.lua',
    'shared/validacija.lua'
}

client_scripts {
    'client/init.lua',
    'client/efektai.lua',
    'client/veiklos.lua',
    'client/meniu.lua',
    'client/events.lua'
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/init.lua',
    'server/saugykla.lua',
    'server/validacija.lua',
    'server/komandos.lua',
    'server/events.lua'
}

files {
    'locales/*.json',
    'sql/install.sql'
}

dependencies {
    'es_extended',
    'ox_lib',
    'oxmysql'
}
