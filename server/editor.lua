-- The server's chat defaults: /editchat saves them to chat_settings.json and sends them to every player.
-- Delete the file (or run `editchat reset` in the server console) to go back to config.lua.

local RESOURCE = GetCurrentResourceName()
local FILE = 'chat_settings.json'
local saved = nil

do
    local raw = LoadResourceFile(RESOURCE, FILE)
    local ok, t = pcall(json.decode, raw or '')
    if ok and type(t) == 'table' and next(t) then saved = CC.CleanSettings(t) end
end

-- only the console and the ACE may change it for everyone (Config.Debug does not open it up: debug is for
-- console output, and a server left in debug would let any player restyle everyone's chat)
local function allowed(src)
    return src == 0 or IsPlayerAceAllowed(src, Config.EditPermission or 'concept_chat.edit')
end

RegisterNetEvent('concept_chat:settingsRequest', function()
    if saved then TriggerClientEvent('concept_chat:settings', source, saved) end
end)

if Config.EditCommand then
    RegisterCommand(Config.EditCommand, function(src, args)
        if src == 0 then
            if args[1] == 'reset' then
                saved = nil
                SaveResourceFile(RESOURCE, FILE, '{}', -1)
                TriggerClientEvent('concept_chat:settings', -1, false)
                print(('[concept_chat] chat settings reset to config.lua'))
            else
                print(('[concept_chat] /%s opens the editor in game. "%s reset" here goes back to config.lua.'):format(Config.EditCommand, Config.EditCommand))
            end
            return
        end
        local admin = allowed(src)
        if not admin and Config.PlayerSettings == false then
            TriggerClientEvent('chat:addMessage', src, { args = { '^1' .. (CC.Text.noAccess or 'You may not use this.') } })
            return
        end
        TriggerClientEvent('concept_chat:openEditor', src, admin)
    end, false)
end

RegisterNetEvent('concept_chat:saveSettings', function(s)
    local src = source
    if not allowed(src) then return end
    saved = CC.CleanSettings(s)
    SaveResourceFile(RESOURCE, FILE, json.encode(saved, { indent = true }), -1)
    TriggerClientEvent('concept_chat:settings', -1, saved)
    TriggerClientEvent('concept_chat:editorSaved', src)
    print(('[concept_chat] %s saved the chat settings for everyone'):format(GetPlayerName(src) or src))
end)
