-- Server side. Takes the place of the default chat with the same events and exports:
-- `_chat:messageEntered`, `chatMessage` (other scripts can CancelEvent() it), message hooks,
-- chat modes, `chat:init`, command suggestions, and the exports addMessage, registerMessageHook,
-- registerMode and unregisterMode.

local RES = GetCurrentResourceName()

-- Another chat resource (the default one, or any other) under the name `chat`. When this resource
-- is the one called `chat`, or the other one is a copy of concept_chat, there is nothing to step back from.
local otherChat = false
local function checkOtherChat()
    otherChat = RES ~= 'chat'
        and GetResourceState('chat') == 'started'
        and GetResourceMetadata('chat', 'concept_chat', 0) ~= 'yes'
end
local function otherChatRunning() return otherChat end

-- names

local rpCache = {} -- src -> { name = string|false, at = ms }
local RP_TTL = 5 * 60 * 1000

-- The character's name from the framework, or nil. concept_bridge first (it knows every framework),
-- then the frameworks themselves.
local function characterName(src)
    local first, last
    local function try(fn)
        if first then return end
        local ok, a, b = pcall(fn)
        if ok and type(a) == 'string' and a ~= '' then first, last = a, type(b) == 'string' and b or nil end
    end
    if GetResourceState('concept_bridge') == 'started' then
        try(function() return exports.concept_bridge:Framework().GetPlayerName(src) end)
    end
    if GetResourceState('qbx_core') == 'started' then
        try(function()
            local c = exports.qbx_core:GetPlayer(src).PlayerData.charinfo
            return c.firstname, c.lastname
        end)
    elseif GetResourceState('qb-core') == 'started' then
        try(function()
            local c = exports['qb-core']:GetCoreObject().Functions.GetPlayer(src).PlayerData.charinfo
            return c.firstname, c.lastname
        end)
    end
    if GetResourceState('es_extended') == 'started' then
        try(function() return exports.es_extended:getSharedObject().GetPlayerFromId(src).getName() end)
    end
    if GetResourceState('ox_core') == 'started' then
        try(function()
            local p = exports.ox_core:GetPlayer(src)
            if type(p.get) == 'function' then return p.get('firstName'), p.get('lastName') end
            return p.firstName, p.lastName
        end)
    end
    if not first then return nil end
    return last and last ~= '' and (first .. ' ' .. last) or first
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
    local needRp = Config.Names == nil or Config.Names == 'character' or Config.Names == 'both'
        or (Config.NameFormat or ''):find('{rp}', 1, true) ~= nil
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
        name = data.name:sub(1, 32),
        displayName = tostring(data.displayName or data.name):sub(1, 32),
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

--- One message from a player (or the console) to everyone it is meant for. Same steps as the default chat:
--- mode permission, hooks, the mode's callback, the `chatMessage` event, then out.
local function routeMessage(src, message, mode, fromConsole)
    local author = chatName(src)
    local outMessage = {
        color = Config.AuthorColor or { 255, 255, 255 },
        multiline = true,
        args = { message },
        mode = mode,
    }
    if author ~= '' then outMessage.args = { author, message } end

    local m = mode and modes[mode]
    if m and not allowed(src, m.seObject) then return end

    local canceled = false
    local target = -1
    local hookRef = {
        updateMessage = function(t)
            if type(t) ~= 'table' then return end
            for k, v in pairs(t) do
                if k == 'template' and type(v) == 'string' then
                    outMessage.template = v:gsub('{}', outMessage.template or '@default')
                elseif k == 'params' and type(v) == 'table' then
                    outMessage.params = outMessage.params or {}
                    for pk, pv in pairs(v) do outMessage.params[pk] = pv end
                else
                    outMessage[k] = v
                end
            end
        end,
        cancel = function() canceled = true end,
        setSeObject = function(object) target = matchingPlayers(object) end,
        setRouting = function(t) target = t end,
    }

    for _, hook in ipairs(hooks) do
        local ok, err = pcall(hook.fn, src, outMessage, hookRef)
        if not ok then print(('^1[concept_chat] chat hook of %s failed: %s^0'):format(hook.resource or '?', err)) end
    end
    if m and m.cb then
        local ok, err = pcall(m.cb, src, outMessage, hookRef)
        if not ok then print(('^1[concept_chat] chat mode %s failed: %s^0'):format(m.name, err)) end
    end
    if canceled then return end

    local args = outMessage.args or {}
    TriggerEvent('chatMessage', src, #args > 1 and args[1] or '', args[#args] or '')
    if WasEventCanceled() then return end

    if type(target) == 'table' then
        for _, p in ipairs(target) do TriggerClientEvent('chat:addMessage', p, outMessage) end
    else
        TriggerClientEvent('chat:addMessage', tonumber(target) or -1, outMessage)
    end
    if not fromConsole then
        print(('%s^7%s: %s^7'):format(author, m and (' (' .. m.displayName .. ')') or '', message))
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

-- The client sends its own name and colour like the default chat does; both are ignored here.
RegisterNetEvent('_chat:messageEntered', function(_, _, message, mode)
    local src = source
    if otherChatRunning() then return end
    message = cleanText(message)
    if not message or message:sub(1, 1) == '/' or rateLimited(src) then return end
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
            args = { ('%s: /%s'):format(CC.Text.unknownCommand or 'Unknown command', tostring(command):sub(1, 64)) },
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
            list[#list + 1] = { name = '/' .. n, help = '' }
        end
    end
    return list
end

-- the client asks once it runs: its modes and the commands it may use
RegisterNetEvent('chat:init', function()
    local src = source
    if otherChatRunning() then return end
    for _, m in pairs(modes) do
        if allowed(src, m.seObject) then TriggerClientEvent('chat:addMode', src, modeInfo(m)) end
    end
    TriggerClientEvent('chat:addSuggestions', src, commandsFor(src))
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
            local to = near(src, c.distance)
            if type(to) == 'table' then
                for _, p in ipairs(to) do TriggerClientEvent('chat:addMessage', p, msg) end
            else
                TriggerClientEvent('chat:addMessage', -1, msg)
            end
        end, false)
    end
end

-- txAdmin shows announcements in its own window; this also puts them in the chat when asked to
if Config.TxAdminAnnouncements then
    AddEventHandler('txAdmin:events:announcement', function(data)
        if otherChatRunning() or type(data) ~= 'table' then return end
        TriggerClientEvent('chat:addMessage', -1, {
            color = { 255, 190, 30 },
            args = { tostring(data.author or 'txAdmin'):sub(1, 64), tostring(data.message or ''):sub(1, 512) },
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

CreateThread(function()
    checkOtherChat()
    if otherChat then
        print('^3[concept_chat] another resource called "chat" is running, so concept_chat stays off. Remove it from server.cfg, or rename this folder to chat and remove the old one.^0')
    end
end)
