fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'concept_chat'
author 'Concept Studio'
description 'A chat for FiveM that takes the place of the default chat. Same events and exports (exports.chat needs the folder named chat). Needs concept_bridge. Free and open source.'
version '1.0.0' -- x-release-please-version
repository 'https://github.com/Concept-Studio-Scripts/concept_chat'

-- scripts with dependency 'chat' start with this one in its place
provide 'chat'
-- lets this resource tell itself apart from another chat when both are installed
concept_chat 'yes'

-- names and item suggestions come from concept_bridge (1.0.0 or newer)
dependency 'concept_bridge'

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

-- Open source (GPL-3.0): keep every Lua file readable when uploaded to the Cfx portal.
escrow_ignore {
    '*.lua',
    'client/*.lua',
    'server/*.lua',
    'shared/*.lua',
    'locales/*.lua',
}
