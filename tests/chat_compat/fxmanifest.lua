fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'chat_compat'
description 'concept_chat test: sends the chat patterns other scripts use. Not for a live server.'
version '1.0.0'

-- like many scripts written for FiveM's chat (concept_chat answers through provide 'chat')
dependency 'chat'

client_script 'client.lua'
server_script 'server.lua'
