-- Server side. Takes the place of the default chat with the same events and exports:
-- `_chat:messageEntered`, `chatMessage` (other scripts can CancelEvent() it), message hooks,
-- chat modes, `chat:init`, command suggestions, and the exports addMessage, registerMessageHook,
-- registerMode and unregisterMode.

local RES = GetCurrentResourceName()

-- Another chat resource under the name `chat` (the default one, any other, or a second copy of this one).
-- Only the copy called `chat` runs; any other copy steps back, so no message is handled twice.
local otherChat = false
local function checkOtherChat()
    otherChat = RES ~= 'chat' and GetResourceState('chat') == 'started'
end
local function otherChatRunning() return otherChat end

-- names

local rpCache = {} -- src -> { name = string|false, at = ms }
local RP_TTL = 5 * 60 * 1000

-- The character's name through concept_bridge, or nil while the player has no character loaded.
local function characterName(src)
    local ok, first, last = pcall(function() return exports.concept_bridge:Framework().GetPlayerName(src) end)
    if not ok or type(first) ~= 'string' or first == '' then return nil end
    if type(last) == 'string' and last ~= '' then return first .. ' ' .. last end
    return first
end

local function cachedCharacterName(src)
    local now = GetGameTimer()
    local c = rpCache[src]
    -- a missing name is asked again sooner: the character may be loading
    if c and now - c.at < (c.name and RP_TTL or 10000) then return c.name or nil end
    local name = characterName(src)
    rpCache[src] = { name = name or false, at = now }
    return name
end

local function forget(src)
    src = tonumber(src)
    if src then rpCache[src] = nil end
end

-- a character switch or logout clears the cached name (the first argument is the player for these)
for _, ev in ipairs({ 'ox:playerLoaded', 'ox:playerLogout', 'QBCore:Server:PlayerLoaded', 'QBCore:Server:OnPlayerUnload',
    'esx:playerLoaded', 'esx:playerLogout' }) do
    AddEventHandler(ev, function(a)
        if type(a) == 'table' and a.PlayerData then a = a.PlayerData.source end
        forget(type(a) == 'number' and a or source)
    end)
end

--- The name the chat shows for a player (Config.Names, Fallback, NameFormat). Built here, never by the client.
local function chatName(src)
    if src == 0 then return 'console' end
    local steam = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'steam')
    -- the character name is needed unless the setting is one that never uses it (an unknown value means 'character',
    -- as in CC.ChatName) and the fallback list does not ask for it either
    local noRp = { player = true, id = true, anonymous = true }
    local fallback = type(Config.Fallback) == 'table' and Config.Fallback or { 'rp', 'player' }
    local needRp = not noRp[Config.Names]
    for _, f in ipairs(fallback) do if f == 'rp' then needRp = true end end
    if (Config.NameFormat or ''):find('{rp}', 1, true) then needRp = true end
    return CC.ChatName({
        id = src,
        player = GetPlayerName(src),
        rp = needRp and cachedCharacterName(src) or nil,
        steam = steam and steam:gsub('^steam:', '') or nil,
    }, { names = Config.Names, fallback = Config.Fallback, format = Config.NameFormat, anonymous = CC.Text.anonymous })
end

-- hooks and modes, as in the default chat

local hooks = {}  -- { fn, resource }
local modes = {}  -- name -> { name, displayName, color, seObject, cb, resource }

local function allowed(src, seObject)
    return not seObject or src == 0 or IsPlayerAceAllowed(src, seObject)
end

local function matchingPlayers(seObject)
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        if IsPlayerAceAllowed(p, seObject) then list[#list + 1] = p end
    end
    return list
end

local function modeInfo(m) return { name = m.name, displayName = m.displayName, color = m.color } end

--- registerMessageHook(function(source, outMessage, hookRef) end): runs for every message before it is sent.
--- hookRef.updateMessage(t), hookRef.cancel(), hookRef.setSeObject(ace), hookRef.setRouting(target).
local function registerMessageHook(fn, owner)
    hooks[#hooks + 1] = { fn = fn, resource = type(owner) == 'string' and owner or GetInvokingResource() }
end

local function unregisterMode(name)
    if not modes[name] then return end
    modes[name] = nil
    TriggerClientEvent('chat:removeMode', -1, name)
end

--- registerMode({ name, displayName, color, seObject, cb }): a chat mode players pick with Tab.
local function registerMode(data, owner)
    if type(data) ~= 'table' or type(data.name) ~= 'string' then return end
    local m = {
        name = CC.Cut(data.name, 32),
        displayName = CC.Cut(data.displayName or data.name, 32),
        color = type(data.color) == 'string' and data.color or nil,
        seObject = type(data.seObject) == 'string' and data.seObject or nil,
        cb = data.cb,
        resource = type(owner) == 'string' and owner or GetInvokingResource(),
    }
    modes[m.name] = m
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        if allowed(p, m.seObject) then TriggerClientEvent('chat:addMode', p, modeInfo(m)) end
    end
end

AddEventHandler('onResourceStop', function(res)
    for i = #hooks, 1, -1 do
        if hooks[i].resource == res then table.remove(hooks, i) end
    end
    for name, m in pairs(modes) do
        if m.resource == res then unregisterMode(name) end
    end
end)

-- Fields a hook merges into the message; every other field is replaced.
local hookFieldMergers = {
    -- '{}' in a new template stands for the template the message has now
    template = function(current, value)
        if type(value) ~= 'string' then return value end
        return (value:gsub('{}', current or '@default'))
    end,
    params = function(current, value)
        if type(value) ~= 'table' then return value end
        local merged = current or {}
        for name, param in pairs(value) do merged[name] = param end
        return merged
    end,
}

local function applyHookChanges(message, changes)
    if type(changes) ~= 'table' then return end
    for field, value in pairs(changes) do
        local merge = hookFieldMergers[field]
        if merge then value = merge(message[field], value) end
        message[field] = value
    end
end

--- The message after the mode check, the hooks and the mode's callback. Returns outMessage, target, canceled,
--- the mode and the author; outMessage is nil when the player may not use the mode.
--- preset / to: a message already built (the OOC tab) and who gets it, instead of a plain row to everyone.
local function buildMessage(src, message, mode, preset, to)
    local author = chatName(src)
    local outMessage = preset or {
        player = true, -- the page colours the name tag (Config.NameColor, /editchat)
        multiline = true,
        args = { message },
        mode = mode,
    }
    if not preset and author ~= '' then outMessage.args = { author, message } end

    local m = mode and modes[mode]
    -- a mode that is gone (or never was) would skip its permission and routing: drop the message
    if mode and mode ~= '_global' and not m then return nil end
    if m and not allowed(src, m.seObject) then return nil end

    local canceled = false
    local target = to or -1
    local hookRef = {
        updateMessage = function(changes) applyHookChanges(outMessage, changes) end,
        cancel = function() canceled = true end,
        setSeObject = function(object) target = matchingPlayers(object) end,
        setRouting = function(t) target = t end,
    }

    for _, hook in ipairs(hooks) do
        local ok, err = pcall(hook.fn, src, outMessage, hookRef)
        if not ok then CC.Log.error('chat hook of %s failed: %s', hook.resource or '?', err) end
    end
    if m and m.cb then
        local ok, err = pcall(m.cb, src, outMessage, hookRef)
        if not ok then CC.Log.error('chat mode %s failed: %s', m.name, err) end
    end
    return outMessage, target, canceled, m, author
end

--- One message from a player (or the console) to everyone it is meant for. Same steps as the default chat:
--- mode permission, hooks, the mode's callback, the `chatMessage` event, then out.
local function routeMessage(src, message, mode, fromConsole, preset, to, label)
    local outMessage, target, canceled, m, author = buildMessage(src, message, mode, preset, to)
    if not outMessage or canceled then return end

    local args = outMessage.args or {}
    TriggerEvent('chatMessage', src, #args > 1 and args[1] or '', args[#args] or '')
    if WasEventCanceled() then return end

    if type(target) == 'table' then
        for _, p in ipairs(target) do TriggerClientEvent('chat:addMessage', p, outMessage) end
    else
        TriggerClientEvent('chat:addMessage', tonumber(target) or -1, outMessage)
    end
    if not fromConsole and Config.ConsoleLog ~= false then
        print(('%s^7%s: %s^7'):format(author, m and (' (' .. m.displayName .. ')') or label or '', message))
    end
end

-- player messages

local lastMessage = {}

local cleanText = CC.CleanText

local function rateLimited(src)
    local now = GetGameTimer()
    if lastMessage[src] and now - lastMessage[src] < (Config.CooldownMs or 600) then return true end
    lastMessage[src] = now
    return false
end

local sendOoc -- set below, next to the /ooc command

local function routeByTab()
    local t = Config.Tabs
    return type(t) == 'table' and t.enabled == true and t.routeByTab ~= false
end

-- The client sends its own name and colour like the default chat does; both are ignored here.
-- tab is 'ooc' when the player wrote with the OOC tab open.
RegisterNetEvent('_chat:messageEntered', function(_, _, message, mode, tab)
    local src = source
    if otherChatRunning() then return end
    message = cleanText(message)
    if not message or message:sub(1, 1) == '/' or rateLimited(src) then return end
    if tab == 'ooc' and routeByTab() then return sendOoc(src, message) end
    routeMessage(src, message, type(mode) == 'string' and mode ~= '_global' and mode or nil)
end)

AddEventHandler('playerDropped', function()
    lastMessage[source] = nil
    rpCache[source] = nil
end)

-- A command nobody registered: give old scripts that read '/cmd' from chatMessage a chance,
-- otherwise tell only the player who typed it.
AddEventHandler('__cfx_internal:commandFallback', function(command)
    if otherChatRunning() then return end
    local src = source
    TriggerEvent('chatMessage', src, chatName(src), '/' .. command)
    if not WasEventCanceled() then
        TriggerClientEvent('chat:addMessage', src, {
            args = { ('%s: /%s'):format(CC.Text.unknownCommand or 'Unknown command', CC.Cut(command, 64)) },
            color = { 255, 90, 106 },
        })
    end
    CancelEvent()
end)

-- `say` from the server console, as in the default chat (not registered next to the real one)
if RES == 'chat' or GetResourceState('chat') ~= 'started' then
    RegisterCommand('say', function(src, _, raw)
        if src ~= 0 or otherChatRunning() then return end
        local text = cleanText(raw:sub(5))
        if text then routeMessage(0, text, nil, true) end
    end, true)
end

-- command suggestions

local commandOwner = {} -- command name -> resource

local function commandsFor(src)
    local list = {}
    for _, c in ipairs(GetRegisteredCommands()) do
        local n = c.name
        commandOwner[n] = c.resource
        if not n:find('^[%+%-_]') and IsPlayerAceAllowed(src, ('command.%s'):format(n)) then
            list[#list + 1] = CC.SuggestionFor(n, Config.Suggestions)
        end
    end
    return list
end

-- the online players, as values for command arguments that want one (Config.SuggestValues.players):
-- { value = id, label = character name, or the FiveM name before a character is loaded }
local function wantPlayers() return (Config.SuggestValues or {}).players ~= false end

local function playerValues()
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        list[#list + 1] = { value = tostring(p), label = CC.Cut(cachedCharacterName(p) or GetPlayerName(p) or '', 64) }
    end
    table.sort(list, function(a, b) return tonumber(a.value) < tonumber(b.value) end)
    return list
end

-- sent to everyone when it changes (a join, a drop, a character loaded); checked every 15 seconds
local lastPlayers = ''
local function pushPlayers()
    if wantPlayers() and not otherChatRunning() then
        local list = playerValues()
        local parts = {}
        for i, p in ipairs(list) do parts[i] = p.value .. '=' .. p.label end
        local key = table.concat(parts, ';')
        if key ~= lastPlayers then
            lastPlayers = key
            TriggerClientEvent('concept_chat:players', -1, list)
        end
    end
    SetTimeout(15000, pushPlayers)
end
SetTimeout(15000, pushPlayers)

-- the client asks once it runs: its modes and the commands it may use
RegisterNetEvent('chat:init', function()
    local src = source
    if otherChatRunning() then return end
    for _, m in pairs(modes) do
        if allowed(src, m.seObject) then TriggerClientEvent('chat:addMode', src, modeInfo(m)) end
    end
    TriggerClientEvent('chat:addSuggestions', src, commandsFor(src))
    if wantPlayers() then TriggerClientEvent('concept_chat:players', src, playerValues()) end
end)

local refreshQueued = false
local function refreshAll()
    if refreshQueued then return end
    refreshQueued = true
    SetTimeout(1500, function()
        refreshQueued = false
        if otherChatRunning() then return end
        for _, id in ipairs(GetPlayers()) do
            local p = tonumber(id)
            TriggerClientEvent('chat:addSuggestions', p, commandsFor(p))
        end
    end)
end

AddEventHandler('onServerResourceStart', function(res)
    if res == 'chat' then checkOtherChat() end
    refreshAll()
end)

-- the commands of a stopped resource leave the suggestions
AddEventHandler('onServerResourceStop', function(res)
    if res == 'chat' then SetTimeout(0, checkOtherChat) end
    for name, owner in pairs(commandOwner) do
        if owner == res then
            commandOwner[name] = nil
            TriggerClientEvent('chat:removeSuggestion', -1, '/' .. name)
        end
    end
end)

-- optional proximity and OOC commands (Config.Commands), all off by default

local function near(src, distance)
    if not distance or distance <= 0 then return -1 end
    local from = GetEntityCoords(GetPlayerPed(src))
    local list = {}
    for _, id in ipairs(GetPlayers()) do
        local p = tonumber(id)
        if #(GetEntityCoords(GetPlayerPed(p)) - from) <= distance then list[#list + 1] = p end
    end
    return list
end

local COMMANDS = {
    me = function(name, text) return { args = { ('* %s %s'):format(name, text) } } end,
    ['do'] = function(name, text) return { args = { ('* %s (( %s ))'):format(text, name) } } end,
    ooc = function(name, text) return { args = { 'OOC | ' .. name, text } } end,
    looc = function(name, text) return { args = { 'LOOC | ' .. name, text } } end,
}

for cmd, build in pairs(COMMANDS) do
    local c = type(Config.Commands) == 'table' and Config.Commands[cmd]
    if type(c) == 'table' and c.enabled then
        RegisterCommand(cmd, function(src, _, raw)
            if src == 0 or otherChatRunning() then return end
            local text = cleanText(raw:sub(#cmd + 2))
            if not text or rateLimited(src) then return end
            local msg = build(chatName(src), text)
            msg.color = c.color
            local to = near(src, CC.CommandReach(c))
            if type(to) == 'table' then
                for _, p in ipairs(to) do TriggerClientEvent('chat:addMessage', p, msg) end
            else
                TriggerClientEvent('chat:addMessage', -1, msg)
            end
        end, false)
    end
end

-- A message from the OOC tab: into the first OOC chat mode when a script registered one,
-- otherwise in the /ooc look (Commands.ooc distance and colour, everyone when it has none).
sendOoc = function(src, text)
    local list = type(Config.Tabs.modes) == 'table' and Config.Tabs.modes or {}
    for _, name in ipairs(list) do
        if modes[name] then return routeMessage(src, text, name) end
    end
    local c = type(Config.Commands) == 'table' and Config.Commands.ooc or {}
    local msg = COMMANDS.ooc(chatName(src), text)
    msg.color = c.color or { 150, 156, 168 }
    msg.ooc = true -- the page files it under OOC whatever Config.Tabs.ooc says
    -- same steps as any message (hooks, chatMessage, Config.ConsoleLog), with /ooc's reach (scope)
    routeMessage(src, text, nil, false, msg, near(src, CC.CommandReach(c)), ' (OOC tab)')
end

-- txAdmin shows announcements in its own window; this also puts them in the chat when asked to
if Config.TxAdminAnnouncements then
    AddEventHandler('txAdmin:events:announcement', function(data)
        if otherChatRunning() or type(data) ~= 'table' then return end
        TriggerClientEvent('chat:addMessage', -1, {
            color = { 255, 190, 30 },
            args = { CC.Cut(data.author or 'txAdmin', 64), CC.Cut(data.message or '', 512) },
        })
    end)
end

-- exports (the default chat's names, so exports.chat:* works when the folder is called chat)

--- addMessage(target, message): target is a player id or -1.
exports('addMessage', function(target, message)
    if type(target) == 'table' and message == nil then target, message = -1, target end
    TriggerClientEvent('chat:addMessage', tonumber(target) or -1, message)
end)
exports('registerMessageHook', registerMessageHook)
exports('registerMode', registerMode)
exports('unregisterMode', unregisterMode)

-- for server/selftest.lua only; nothing here is reachable from a client
CC.Server = {
    buildMessage = buildMessage,
    chatName = chatName,
    cachedName = cachedCharacterName,
    forget = forget,
    isCached = function(src) return rpCache[tonumber(src)] ~= nil end,
    near = near,
    registerMessageHook = registerMessageHook,
    removeHook = function(fn)
        for i = #hooks, 1, -1 do if hooks[i].fn == fn then table.remove(hooks, i) end end
    end,
    hookCount = function() return #hooks end,
    commands = COMMANDS,
    otherChatRunning = otherChatRunning,
}

-- demo: /cchatdemo (Config.Demo), and the names part of it

local demo = Config.Demo or {}
if demo.command ~= false then
    RegisterCommand(demo.command or 'cchatdemo', function(src)
        if src == 0 then return print('[concept_chat] the demo runs in game.') end
        local perm = demo.permission
        if perm == nil then perm = 'concept_chat.demo' end
        if not Config.Debug and perm and not IsPlayerAceAllowed(src, perm) then
            TriggerClientEvent('chat:addMessage', src, { args = { '^1' .. (CC.Text.noAccess or 'You may not use this.') } })
            return
        end
        TriggerClientEvent('concept_chat:demo', src)
    end, false)
end

-- the player's own name in every format (asked by the client demo; nothing here is secret to them)
local demoAsked = {}
RegisterNetEvent('concept_chat:demoNames', function()
    local src = source
    local now = GetGameTimer()
    if demoAsked[src] and now - demoAsked[src] < 5000 then return end
    demoAsked[src] = now
    local steam = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'steam')
    local parts = {
        id = src,
        player = GetPlayerName(src),
        rp = cachedCharacterName(src),
        steam = steam and steam:gsub('^steam:', '') or nil,
    }
    local list = {}
    for _, n in ipairs({ 'character', 'player', 'both', 'id', 'anonymous' }) do
        list[#list + 1] = { n, CC.ChatName(parts, { names = n, fallback = Config.Fallback, anonymous = CC.Text.anonymous }) }
    end
    list[#list + 1] = { '[{id}] {name}', CC.ChatName(parts, { names = Config.Names, fallback = Config.Fallback, format = '[{id}] {name}', anonymous = CC.Text.anonymous }) }
    list[#list + 1] = { 'your config', chatName(src) }
    TriggerClientEvent('concept_chat:demoNames', src, list)
end)
AddEventHandler('playerDropped', function() demoAsked[source] = nil end)

-- startup line, like concept_ui's:
--   [concept_chat] 1.0.0 | running as: chat | framework: qbx_core | names: character | theme: from concept_ui

local function started(name) return GetResourceState(name) == 'started' end

-- the framework concept_bridge found, or nil
local function framework()
    local ok, name = pcall(function() return exports.concept_bridge:Framework().GetResourceName() end)
    if ok and type(name) == 'string' and name ~= '' and name ~= 'none' and name ~= '_default' then return name end
end

CreateThread(function()
    checkOtherChat()
    if otherChat then
        CC.Log.warn('another resource called "chat" is running, so concept_chat stays off. Remove it from server.cfg, or rename this folder to chat and remove the old one.')
        return
    end
    Wait(2000)
    local fw = framework()
    CC.Log.always('%s | running as: %s | framework: %s | names: %s | theme: %s',
        GetResourceMetadata(RES, 'version', 0) or '?', RES, fw or 'none', tostring(Config.Names or 'character'),
        tostring(Config.Theme or 'default'))

    local wantsRp = Config.Names == nil or Config.Names == 'character' or Config.Names == 'both'
    if wantsRp and not fw then
        CC.Log.warn('Config.Names wants character names but concept_bridge found no framework, so players show with their FiveM name.')
    end
    if RES ~= 'chat' then
        CC.Log.debug('running as "%s": dependency \'chat\' works, exports.chat:* only when the folder is called chat.', RES)
    end
end)
