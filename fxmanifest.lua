fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_chat'
author 'Concept Studio'
description 'A chat for FiveM that takes the default chat\'s place. Same events and exports, so other scripts need no changes.'
version '1.0.0'
repository 'https://github.com/Concept-Studio-Scripts/concept_chat'

-- scripts with dependency 'chat' start with this one in its place
provide 'chat'
-- lets this resource tell itself apart from another chat when both are installed
concept_chat 'yes'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/*.js',
    'html/*.css',
    'html/fonts/*.woff2',
}

shared_scripts {
    'config.lua',
    'shared/util.lua',
    'shared/settings.lua',
    'shared/log.lua',
    'locales/*.lua',
    'shared/text.lua',
    'shared/selftest.lua',
}

client_scripts {
    'client/main.lua',
    'client/selftest.lua',
    'client/editor.lua',
}

server_scripts {
    'server/main.lua',
    'server/selftest.lua',
    'server/editor.lua',
}
