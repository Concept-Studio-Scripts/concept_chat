-- the server half of /chatcompat: broadcasts, hooks, modes, the chatMessage event

local function chat(target, label, msg)
    TriggerClientEvent('chat:addMessage', target, { args = { '^3TEST', label } })
    TriggerClientEvent('chat:addMessage', target, msg)
end

-- other scripts listening to player messages
AddEventHandler('chatMessage', function(src, author, text)
    print(('[chat_compat] chatMessage from %s (%s): %s'):format(src, author, text))
    if text:find('secret', 1, true) then
        CancelEvent()
        TriggerClientEvent('chat:addMessage', src, { args = { '^3TEST', 'your "secret" message was cancelled by chat_compat' } })
    end
end)

AddEventHandler('_chat:messageEntered', function(_, _, text, mode)
    print(('[chat_compat] _chat:messageEntered from %s: %s (mode %s)'):format(source, text, tostring(mode)))
end)

local registered = false
local function register()
    if registered then return end
    registered = true
    -- the folder can be called chat or concept_chat
    local chatRes = GetResourceState('chat') == 'started' and 'chat' or 'concept_chat'
    -- a hook that tags messages with "tag me" and sends "staff:" lines only to players with command.say
    exports[chatRes]:registerMessageHook(function(src, msg, hook)
        local text = msg.args[#msg.args] or ''
        if text:find('tag me', 1, true) then
            hook.updateMessage({ template = '<span class="cn-ch-tag">HOOK</span>{}' })
        end
        if text:find('^staff:') then hook.setSeObject('command.say') end
    end)
    exports[chatRes]:registerMode({
        name = 'compat', displayName = 'Compat', color = '#0d9488',
        cb = function(_, _, hook) hook.updateMessage({ color = { 13, 148, 136 } }) end,
    })
end

RegisterNetEvent('chat_compat:server', function()
    local src = source
    register()
    chat(-1, 'server broadcast to everyone (-1)', { color = { 255, 190, 30 }, args = { 'SERVER', 'Restart in 10 minutes' } })
    chat(src, 'server message to one player', { args = { 'SERVER', 'only you see this' } })
    chat(src, 'job script style, colour code author', { args = { '^1SYSTEM', 'You do not have enough money' } })
    chat(src, 'job script style, colour table', { color = { 255, 0, 0 }, multiline = true, args = { 'Police', 'You are not on duty' } })
    chat(src, 'inventory style', { args = { 'Inventory', 'Item added: water x1' } })
    chat(src, 'menu script line', { template = '<div class="chat-message"><b>MENU</b> {0}</div>', args = { 'You bought a burger for $12' } })
    TriggerClientEvent('chatMessage', src, 'chatMessage (server to client)', { 120, 120, 255 }, 'the old way')
    TriggerClientEvent('chat:addMessage', src, { args = { '^3TEST', 'hook and mode added: say "tag me", press Tab in the chat for the Compat mode' } })
    TriggerEvent('txAdmin:events:announcement', { author = 'txAdmin', message = 'txAdmin announcement (in the chat only with Config.Chat.txAdminAnnouncements)' })
end)
