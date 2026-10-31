-- Client side. Takes the place of the default chat with the same events and exports, so scripts
-- written for it keep working: chat:addMessage, chatMessage, chat:addSuggestion(s), chat:removeSuggestion,
-- chat:addTemplate, chat:clear, chat:addMode, chat:removeMode, and the exports addMessage,
-- addSuggestion, removeSuggestion and addTemplate.

local RES = GetCurrentResourceName()
local active = false
local open = false
local lastSend = 0
local nuiReady = false
local queue = {}
local hiddenBy = {} -- reason -> true

-- another chat under the name `chat` (see server/main.lua)
local function otherChatRunning()
    return RES ~= 'chat'
        and GetResourceState('chat') == 'started'
        and GetResourceMetadata('chat', 'concept_chat', 0) ~= 'yes'
end

local function post(data)
    if nuiReady then SendNUIMessage(data) else queue[#queue + 1] = data end
end

local function send(op, data)
    if not active then return end
    data = data or {}
    data.op = op
    post(data)
end

local function addMessage(msg)
    if type(msg) == 'string' then msg = { args = { msg } } end
    if type(msg) ~= 'table' then return end
    local args = {}
    if type(msg.args) == 'table' then
        for i = 1, math.min(#msg.args, 10) do args[i] = tostring(msg.args[i]):sub(1, 512) end
    end
    local params
    if type(msg.params) == 'table' then
        params = {}
        local n = 0
        for k, v in pairs(msg.params) do
            n = n + 1
            if n > 20 then break end
            if type(k) == 'string' or type(k) == 'number' then params[tostring(k)] = tostring(v):sub(1, 512) end
        end
    end
    send('message', { msg = {
        args = args,
        color = type(msg.color) == 'table' and msg.color or nil,
        template = type(msg.template) == 'string' and msg.template:sub(1, 2000) or nil,
        templateId = type(msg.templateId) == 'string' and msg.templateId or nil,
        params = params,
        mode = type(msg.mode) == 'string' and msg.mode:sub(1, 32) or nil,
        multiline = msg.multiline ~= false,
    } })
end

local function setOpen(v)
    if v == open then return end
    open = v
    SetNuiFocus(v, false)
    send(v and 'open' or 'close')
end

-- events used by FiveM's default chat

RegisterNetEvent('chat:addMessage', addMessage)

RegisterNetEvent('chatMessage', function(author, color, text)
    local args = { tostring(text or '') }
    if author and author ~= '' then table.insert(args, 1, tostring(author)) end
    addMessage({ args = args, color = color })
end)

RegisterNetEvent('chat:addSuggestion', function(name, help, params)
    send('suggestions', { list = { { name = name, help = help, params = params } } })
end)

RegisterNetEvent('chat:addSuggestions', function(list)
    if type(list) == 'table' then send('suggestions', { list = list }) end
end)

RegisterNetEvent('chat:removeSuggestion', function(name)
    send('removeSuggestion', { name = name })
end)

RegisterNetEvent('chat:addTemplate', function(id, html)
    send('template', { id = id, html = html })
end)

RegisterNetEvent('chat:clear', function()
    send('clear')
end)

-- chat modes from the server's registerMode (players switch with Tab)
RegisterNetEvent('chat:addMode', function(m)
    if type(m) ~= 'table' or type(m.name) ~= 'string' then return end
    send('addMode', { mode = { name = m.name, displayName = tostring(m.displayName or m.name), color = m.color } })
end)

RegisterNetEvent('chat:removeMode', function(name)
    send('removeMode', { name = name })
end)

-- the default chat's old print event
AddEventHandler('__cfx_internal:serverPrint', function(text)
    if type(text) == 'string' and text ~= '' then addMessage({ args = { text }, templateId = 'print' }) end
end)

-- mode: fade / always / hidden, saved per player

local MODE_KVP = 'concept_chat:mode'
local mode = nil

local function applyMode()
    send('mode', { mode = mode })
end

---@param m 'fade'|'always'|'hidden'
---@param save boolean|nil remember it for this player
local function setMode(m, save)
    if not CC.MODES[m] then return false end
    mode = m
    if save then SetResourceKvp(MODE_KVP, m) end
    applyMode()
    return true
end

do
    local saved = GetResourceKvpString(MODE_KVP)
    mode = CC.MODES[saved] and saved or (CC.MODES[Config.Mode] and Config.Mode or 'fade')
end

if Config.ModeCommand then
    local order = { 'fade', 'always', 'hidden' }
    RegisterCommand(Config.ModeCommand, function(_, args)
        local wanted = args[1] and args[1]:lower()
        if not CC.MODES[wanted] then
            -- no argument: go to the next mode
            for i, m in ipairs(order) do
                if m == mode then wanted = order[i % #order + 1] break end
            end
        end
        setMode(wanted, true)
        local labels = CC.Text.modes or {}
        addMessage({ args = { '^5' .. (labels[wanted] or wanted) } })
    end, false)
end

-- exports

-- the default chat's export names
exports('addMessage', addMessage)
exports('addSuggestion', function(name, help, params)
    send('suggestions', { list = { { name = name, help = help, params = params } } })
end)
exports('removeSuggestion', function(name) send('removeSuggestion', { name = name }) end)
exports('addTemplate', function(id, html) send('template', { id = id, html = html }) end)
exports('ClearChat', function() send('clear') end)
exports('IsChatOpen', function() return open end)
exports('CloseChat', function() setOpen(false) end)
--- Change the chat mode for this player: 'fade', 'always' or 'hidden'. save = remember it.
exports('SetChatMode', function(m, save) return setMode(m, save) end)
exports('GetChatMode', function() return mode end)

-- Open with T (players can rebind it under Settings > Key Bindings > FiveM) --

RegisterCommand('concept_chat', function()
    if not active or open then return end
    -- never open over the pause menu, a hidden UI, or another script's NUI that has focus
    if IsPauseMenuActive() or next(hiddenBy) or IsNuiFocused() then return end
    setOpen(true)
end, false)
RegisterKeyMapping('concept_chat', 'Open chat', 'keyboard', Config.Key or 't')


RegisterNUICallback('chatSubmit', function(data, cb)
    cb({})
    setOpen(false)
    local text = type(data.text) == 'string' and data.text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '') or ''
    if text == '' then return end
    text = text:sub(1, 256)
    if text:sub(1, 1) == '/' then
        ExecuteCommand(text:sub(2))
        return
    end
    local now = GetGameTimer()
    if now - lastSend < (Config.CooldownMs or 600) then return end
    lastSend = now
    -- same arguments as the default chat; the server builds the name itself and ignores these two
    local mode = type(data.mode) == 'string' and data.mode or '_global'
    TriggerServerEvent('_chat:messageEntered', GetPlayerName(PlayerId()), { 0, 0x99, 255 }, text, mode)
end)

-- Client commands as suggestions (server commands come from server/main.lua).
local commandOwner = {} -- command name -> resource
local function refreshClientCommands()
    local list = {}
    for _, c in ipairs(GetRegisteredCommands()) do
        local n = c.name
        commandOwner[n] = c.resource
        if not n:find('^[%+%-_]') and n ~= 'concept_chat' and IsAceAllowed(('command.%s'):format(n)) then
            list[#list + 1] = { name = '/' .. n }
        end
    end
    send('suggestions', { list = list })
end

-- the commands of a stopped resource leave the suggestions
AddEventHandler('onClientResourceStop', function(res)
    if not active then return end
    for name, owner in pairs(commandOwner) do
        if owner == res then
            commandOwner[name] = nil
            send('removeSuggestion', { name = '/' .. name })
        end
    end
end)

local refreshQueued = false
AddEventHandler('onClientResourceStart', function()
    if not active or refreshQueued then return end
    refreshQueued = true
    SetTimeout(1000, function()
        refreshQueued = false
        refreshClientCommands()
    end)
end)

-- hiding: the pause menu, and other scripts (cutscenes, screenshot modes) through the export or
-- concept_ui's SetHidden

local function applyHidden()
    local h = next(hiddenBy) ~= nil
    if h then setOpen(false) end
    send('hidden', { hidden = h })
end

--- Hide the chat for a reason of your own; it shows again once every reason is gone.
exports('SetHidden', function(hide, reason)
    reason = tostring(reason or GetInvokingResource() or 'script')
    hiddenBy[reason] = hide and true or nil
    applyHidden()
end)

AddEventHandler('concept_ui:hiddenChanged', function(isHidden)
    hiddenBy.concept_ui = isHidden and true or nil
    applyHidden()
end)

-- position, and concept_hud

local function position()
    local hud = Config.HudPosition and GetResourceState('concept_hud') == 'started'
    local p = hud and Config.HudPosition or Config.Position
    return CC.POSITIONS[p] and p or 'top-left'
end

AddEventHandler('onClientResourceStart', function(res)
    if res == 'concept_hud' then send('position', { position = position() }) end
end)
AddEventHandler('onClientResourceStop', function(res)
    if res == 'concept_hud' then send('position', { position = position() }) end
end)

-- chat_theme: other resources can declare
--   chat_theme 'name' { styleSheet = 'style.css', msgTemplates = { id = '<b>{0}</b> {1}' } }
-- and the stylesheet (listed in that resource's files) and templates load here.
local function loadThemes()
    if not Config.ChatThemes then return end
    for i = 0, GetNumResources() - 1 do
        local res = GetResourceByFindIndex(i)
        if res and GetResourceState(res) == 'started' then
            for j = 0, GetNumResourceMetadata(res, 'chat_theme') - 1 do
                local extra = GetResourceMetadata(res, 'chat_theme_extra', j)
                local ok, data = pcall(json.decode, extra or '')
                if ok and type(data) == 'table' then
                    local css = type(data.styleSheet) == 'string' and ('nui://%s/%s'):format(res, data.styleSheet) or nil
                    local templates = type(data.msgTemplates) == 'table' and data.msgTemplates or nil
                    send('chatTheme', { name = GetResourceMetadata(res, 'chat_theme', j), css = css, templates = templates })
                end
            end
        end
    end
end

RegisterNUICallback('ready', function(_, cb)
    cb({})
    if nuiReady then return end
    nuiReady = true
    for i = 1, #queue do SendNUIMessage(queue[i]) end
    queue = {}
end)

CreateThread(function()
    Wait(1000)
    if otherChatRunning() then
        print('^3[concept_chat] another resource called "chat" is running, so concept_chat stays off.^0')
        return
    end
    active = true
    send('config', {
        theme = Config.Theme,
        accent = Config.Accent,
        scale = Config.Scale or 1.0,
        position = position(),
        fadeMs = (Config.FadeSeconds or 9) * 1000,
        maxMessages = Config.MaxMessages or 100,
        text = CC.Text,
    })
    send('enabled', { enabled = true })
    applyMode()
    loadThemes()
    -- like the default chat: the server answers with the modes and commands this player may use
    TriggerServerEvent('chat:init')
    refreshClientCommands()

    -- the pause menu hides the chat; checked twice a second, nothing runs per frame
    while true do
        local paused = IsPauseMenuActive()
        if paused ~= (hiddenBy.pause == true) then
            hiddenBy.pause = paused or nil
            applyHidden()
        end
        Wait(500)
    end
end)
