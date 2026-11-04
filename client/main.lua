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
        for i = 1, math.min(#msg.args, 10) do args[i] = CC.Cut(msg.args[i], 512) end
    end
    local params
    if type(msg.params) == 'table' then
        params = {}
        local n = 0
        for k, v in pairs(msg.params) do
            n = n + 1
            if n > 20 then break end
            if type(k) == 'string' or type(k) == 'number' then params[tostring(k)] = CC.Cut(v, 512) end
        end
    end
    send('message', { msg = {
        args = args,
        color = type(msg.color) == 'table' and msg.color or nil,
        template = type(msg.template) == 'string' and CC.Cut(msg.template, 2000) or nil,
        templateId = type(msg.templateId) == 'string' and msg.templateId or nil,
        params = params,
        mode = type(msg.mode) == 'string' and msg.mode:sub(1, 32) or nil,
        multiline = msg.multiline ~= false,
    } })
end

-- Values the chat knows by itself (Config.SuggestValues): the inventory's items and the game's vehicle models,
-- read the first time the chat opens (and again after the inventory restarts). Players come from the server.
local valuesSent = false

local function itemValues()
    local items
    if GetResourceState('ox_inventory') == 'started' then
        local ok, list = pcall(function() return exports.ox_inventory:Items() end)
        if ok then items = list end
    elseif GetResourceState('qb-core') == 'started' then
        local ok, core = pcall(function() return exports['qb-core']:GetCoreObject() end)
        if ok and core and core.Shared then items = core.Shared.Items end
    end
    if type(items) ~= 'table' then return nil end
    local out = {}
    for name, it in pairs(items) do
        if type(name) == 'string' then
            out[#out + 1] = { value = name, label = type(it) == 'table' and type(it.label) == 'string' and CC.Cut(it.label, 48) or nil }
        end
    end
    table.sort(out, function(a, b) return a.value < b.value end)
    return out
end

local function vehicleValues()
    local ok, models = pcall(GetAllVehicleModels)
    if not ok or type(models) ~= 'table' then return nil end
    local out = {}
    for i = 1, #models do out[i] = string.lower(models[i]) end
    table.sort(out)
    return out
end

local function sendValues()
    if valuesSent then return end
    valuesSent = true
    local want = Config.SuggestValues or {}
    send('lists', {
        items = want.items ~= false and itemValues() or nil,
        vehicles = want.vehicles ~= false and vehicleValues() or nil,
        weather = want.weather ~= false,
    })
end

RegisterNetEvent('concept_chat:players', function(list)
    if type(list) == 'table' and (Config.SuggestValues or {}).players ~= false then send('lists', { players = list }) end
end)

AddEventHandler('onClientResourceStart', function(res)
    if res == 'ox_inventory' or res == 'qb-core' then valuesSent = false end
end)

-- the settings in use (see settings below); clickable tabs need the cursor
local current = CC.DefaultSettings(Config)
local function tabsMouse() return current.tabs and current.tabsMouse end

local function setOpen(v)
    if v == open then return end
    open = v
    if v then sendValues() end
    SetNuiFocus(v, v and tabsMouse())
    send(v and 'open' or 'close')
    if not v then return end
    -- after Alt-Tab the game can come back without the page's keyboard focus: take it again while the chat is open
    -- the page has no cursor, so the mouse wheel is read here and sent on (SCROLL_MARK)
    CreateThread(function()
        while open do
            Wait(0)
            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)
            if IsDisabledControlJustPressed(0, 15) then send('scroll', { dir = -1 }) end
            if IsDisabledControlJustPressed(0, 14) then send('scroll', { dir = 1 }) end
        end
    end)
    CreateThread(function()
        while open do
            Wait(250)
            if open and not IsNuiFocused() then
                SetNuiFocus(true, tabsMouse())
                send('refocus')
            end
        end
    end)
end

-- events used by FiveM's default chat

RegisterNetEvent('chat:addMessage', addMessage)

RegisterNetEvent('chatMessage', function(author, color, text)
    local args = { tostring(text or '') }
    if author and author ~= '' then table.insert(args, 1, tostring(author)) end
    addMessage({ args = args, color = color })
end)

-- a script's suggestion, with the gaps (help, argument values) filled from Config.Suggestions
local function suggest(name, help, params)
    return CC.FillSuggestion({ name = name, help = help, params = params }, Config.Suggestions)
end

RegisterNetEvent('chat:addSuggestion', function(name, help, params)
    send('suggestions', { list = { suggest(name, help, params) } })
end)

RegisterNetEvent('chat:addSuggestions', function(list)
    if type(list) ~= 'table' then return end
    local out = {}
    for i, s in ipairs(list) do
        if type(s) == 'table' then out[#out + 1] = s.auto and s or suggest(s.name, s.help, s.params) end
        if i >= 500 then break end
    end
    send('suggestions', { list = out })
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

-- server output for this player (e.g. a server command run from the chat). It comes over the network,
-- so it has to be registered as a net event, and like the default chat it goes to the F8 console
RegisterNetEvent('__cfx_internal:serverPrint', function(text)
    if type(text) == 'string' and text ~= '' then print(text) end
end)

-- settings: config.lua, then the server's defaults (/editchat, chat_settings.json), then the player's own
-- (/editchat, /chatmode, /chatstyle, kept on their PC with KVP), then what a script set until the player rejoins

local SETTINGS_KVP = 'concept_chat:settings'
local serverSettings = nil
local playerSettings = nil
local scriptSettings = {}

do
    local ok, t = pcall(json.decode, GetResourceKvpString(SETTINGS_KVP) or '')
    if ok and type(t) == 'table' then playerSettings = CC.CleanSettings(t) end
    -- older versions kept only these two
    local m, s = GetResourceKvpString('concept_chat:mode'), GetResourceKvpString('concept_chat:style')
    -- once: fill in what the new settings lack, save them, and drop the old keys so they never come back
    if m or s then
        playerSettings = CC.MigrateLegacy(playerSettings, m, s)
        if playerSettings then SetResourceKvp(SETTINGS_KVP, json.encode(playerSettings)) end
        DeleteResourceKvp('concept_chat:mode')
        DeleteResourceKvp('concept_chat:style')
    end
end

local function serverLook()
    return CC.MergeSettings(CC.DefaultSettings(Config), serverSettings)
end

local function mine()
    return Config.PlayerSettings ~= false and playerSettings or nil
end

local function effective()
    return CC.MergeSettings(serverLook(), mine(), scriptSettings)
end

-- concept_hud moves the chat out of its way, unless the server or the player picked a place in /editchat
local function position()
    local picked = (mine() and mine().position) or (serverSettings and serverSettings.position)
    if not picked and Config.HudPosition and GetResourceState('concept_hud') == 'started' then
        return CC.POSITIONS[Config.HudPosition] and Config.HudPosition or 'top-left'
    end
    return current.position
end

local function applySettings()
    current = effective()
    send('settings', { settings = current, position = position() })
end

local function setPlayerSettings(s)
    playerSettings = type(s) == 'table' and next(s) and CC.CleanSettings(s) or nil
    if playerSettings then
        SetResourceKvp(SETTINGS_KVP, json.encode(playerSettings))
    else
        DeleteResourceKvp(SETTINGS_KVP)
    end
    applySettings()
end

-- one value for this player; save = remember it, otherwise it lasts until they rejoin
local function setOne(key, value, save)
    if save and Config.PlayerSettings ~= false then
        scriptSettings[key] = nil
        local s = CC.MergeSettings(playerSettings)
        s[key] = value
        return setPlayerSettings(s)
    end
    scriptSettings[key] = value
    applySettings()
end

RegisterNetEvent('concept_chat:settings', function(s)
    serverSettings = type(s) == 'table' and CC.CleanSettings(s) or nil
    applySettings()
end)

---@param m 'fade'|'always'|'hidden'
---@param save boolean|nil remember it for this player
local function setMode(m, save)
    if not CC.MODES[m] then return false end
    setOne('mode', m, save)
    return true
end

local function setStyle(s, save)
    if not CC.STYLES[s] then return false end
    setOne('style', s, save)
    return true
end

local function nextOf(order, now)
    for i, v in ipairs(order) do
        if v == now then return order[i % #order + 1] end
    end
    return order[1]
end

if Config.ModeCommand then
    RegisterCommand(Config.ModeCommand, function(_, args)
        local wanted = args[1] and args[1]:lower()
        if not CC.MODES[wanted] then wanted = nextOf({ 'fade', 'always', 'hidden' }, current.mode) end
        setMode(wanted, true)
        local labels = CC.Text.modes or {}
        addMessage({ args = { '^5' .. (labels[wanted] or wanted) } })
    end, false)
end

-- /chatstyle: a shortcut, the same style /editchat sets
if Config.StyleCommand then
    RegisterCommand(Config.StyleCommand, function(_, args)
        local wanted = args[1] and args[1]:lower()
        if not CC.STYLES[wanted] then wanted = nextOf({ 'classic', 'glass', 'depth', 'neon', 'minimal' }, current.style) end
        setStyle(wanted, true)
        addMessage({ args = { '^5' .. (CC.Text.style or 'Chat style: %s'):format(wanted) } })
    end, false)
end

-- exports

-- the default chat's export names
exports('addMessage', addMessage)
exports('addSuggestion', function(name, help, params)
    send('suggestions', { list = { suggest(name, help, params) } })
end)
exports('removeSuggestion', function(name) send('removeSuggestion', { name = name }) end)
exports('addTemplate', function(id, html) send('template', { id = id, html = html }) end)
exports('ClearChat', function() send('clear') end)
exports('IsChatOpen', function() return open end)
exports('CloseChat', function() setOpen(false) end)
--- Change the chat mode for this player: 'fade', 'always' or 'hidden'. save = remember it.
exports('SetChatMode', function(m, save) return setMode(m, save) end)
exports('GetChatMode', function() return current.mode end)
--- Change the chat style for this player: classic, glass, depth, neon or minimal. save = remember it.
exports('SetChatStyle', function(s, save) return setStyle(s, save) end)
exports('GetChatStyle', function() return current.style end)

-- Open with T (players can rebind it under Settings > Key Bindings > FiveM) --

local pageOk = false  -- the page answered a ping since the last resolution change (WATCHDOG_MARK)
local resync         -- set further down
local clearStalePause -- set further down

RegisterCommand('concept_chat', function()
    if clearStalePause then clearStalePause() end
    if not active or open or IsPauseMenuActive() or next(hiddenBy) or IsNuiFocused() then
        -- never open over the pause menu, a hidden UI, or another script's NUI that has focus
        CC.Log.debug('T ignored: active=%s open=%s pause=%s hidden=%s nuiFocused=%s ready=%s pageOk=%s', tostring(active),
            tostring(open), tostring(IsPauseMenuActive()), tostring(next(hiddenBy)), tostring(IsNuiFocused()), tostring(nuiReady), tostring(pageOk))
        return
    end
    if not pageOk and resync then
        -- the page may have been rebuilt (resolution change): give it everything before it opens
        CC.Log.debug('T: page not confirmed, sending the state first')
        resync()
    end
    setOpen(true)
end, false)
RegisterKeyMapping('concept_chat', CC.Text.openKey or 'Open chat', 'keyboard', Config.Key or 't')


RegisterNUICallback('chatSubmit', function(data, cb)
    cb({})
    setOpen(false)
    local text = type(data.text) == 'string' and data.text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '') or ''
    if text == '' then return end
    text = CC.Cut(text, 256)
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
            list[#list + 1] = CC.SuggestionFor(n, Config.Suggestions)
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

-- the pause hide can stay on when the menu closes during a video mode change: drop it if the menu is gone
clearStalePause = function()
    if hiddenBy.pause and not IsPauseMenuActive() then
        hiddenBy.pause = nil
        CC.Log.debug('the pause menu is closed, showing the chat again')
        applyHidden()
    end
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

-- a script that hid the chat and then stopped (or restarted) would leave it hidden for good
AddEventHandler('onClientResourceStop', function(res)
    if hiddenBy[res] then
        hiddenBy[res] = nil
        applyHidden()
    end
end)

-- concept_hud starting or stopping can move the chat (see position above)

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

-- theme: concept_ui's look while it runs (Config.FollowUiTheme), our own config otherwise.
-- The values are the same in both, see docs/THEMES.md.

local function following()
    return Config.FollowUiTheme ~= false and GetResourceState('concept_ui') == 'started'
end

local function applyTheme(t)
    if type(t) ~= 'table' then
        t = { preset = Config.Theme, accent = Config.Accent, scale = Config.Scale or 1.0 }
    end
    send('theme', {
        theme = t.preset,
        accent = t.accent,
        scale = t.scale,
        background = t.background,
        background2 = t.background2,
        radius = t.radius,
    })
end

local function pullUiTheme()
    if not following() then return applyTheme(nil) end
    -- an older concept_ui has no GetSharedTheme: use our own config then
    local ok, t = pcall(function() return exports.concept_ui:GetSharedTheme() end)
    if not ok then CC.Log.debug('could not read the theme from concept_ui: %s', t) end
    applyTheme(ok and t or nil)
end

AddEventHandler('concept_ui:themeChanged', function(t)
    if Config.FollowUiTheme ~= false then applyTheme(t) end
end)

AddEventHandler('onClientResourceStop', function(res)
    if res == 'concept_ui' then applyTheme(nil) end
end)

-- demo (/cchatdemo, or concept_ui's /cuidemo). Only shows lines to this player, nothing is sent.

local demoRunning = false

RegisterNetEvent('concept_chat:demo', function()
    if not active or demoRunning then return end
    demoRunning = true
    addMessage({ args = { 'Colours', '^1red ^2green ^3yellow ^4blue ^5cyan ^6purple ^7white ^8dark red ^9grey^7, back to normal' } })
    Wait(400)
    addMessage({ color = { 255, 190, 30 }, args = { 'Dispatch', 'A colour from the color field, as old scripts send it.' } })
    Wait(400)
    send('template', { id = 'cc_demo', html = '<b>{0}</b> paid you <b>{1}</b>' })
    addMessage({ templateId = 'cc_demo', args = { 'Fleeca Bank', '$1,250' } })
    addMessage({ template = '{who} sent a template with named values.', params = { who = 'A script' } })
    Wait(400)
    send('addMode', { mode = { name = 'cc_demo', displayName = 'Demo', color = { 255, 190, 30 } } })
    addMessage({ mode = 'cc_demo', args = { 'Mode', 'This line carries a chat mode tag.' } })
    send('removeMode', { name = 'cc_demo' })
    Wait(400)
    send('suggestions', { list = { { name = '/cchatdemo', help = 'Plays this demo again', params = { { name = 'none', help = 'no arguments' } } } } })
    addMessage({ args = { 'Suggestions', 'Open the chat and type /cch to see one.' } })
    TriggerServerEvent('concept_chat:demoNames')
    SetTimeout(3000, function() demoRunning = false end)
end)

RegisterNetEvent('concept_chat:demoNames', function(list)
    if type(list) ~= 'table' then return end
    for _, row in ipairs(list) do
        addMessage({ args = { 'Names: ' .. tostring(row[1]), tostring(row[2]) } })
    end
end)

-- everything the page needs to show the chat; sent again when the page reloads
local function sendState()
    send('config', {
        position = position(),
        fadeMs = (Config.FadeSeconds or 9) * 1000,
        maxMessages = Config.MaxMessages or 100,
        text = CC.Text,
        tabs = type(Config.Tabs) == 'table' and {
            enabled = Config.Tabs.enabled == true,
            ooc = Config.Tabs.ooc,
            modes = Config.Tabs.modes,
        } or nil,
    })
    pullUiTheme()
    send('enabled', { enabled = true })
    applySettings()
    loadThemes()
    -- like the default chat: the server answers with the modes and commands this player may use
    TriggerServerEvent('chat:init')
    refreshClientCommands()
end

RegisterNUICallback('ready', function(_, cb)
    cb({})
    if nuiReady then
        -- the page loaded again (a resolution or window change can reload it): it starts empty and hidden
        if open then
            open = false
            SetNuiFocus(false, false)
        end
        valuesSent = false
        if CC.Client.onPageReload then CC.Client.onPageReload() end
        if active then
            sendState()
            applyHidden()
        end
        return
    end
    nuiReady = true
    for i = 1, #queue do SendNUIMessage(queue[i]) end
    queue = {}
end)

-- Watchdog: after a resolution change the page can come back empty, or miss what was sent while the
-- game rebuilt its screen. The page answers 'ping'; until it does, the state is sent again.
local pingId = 0

RegisterNUICallback('pong', function(data, cb)
    cb({})
    if type(data) == 'table' and data.id == pingId then
        if not pageOk then CC.Log.debug('page answered ping %d', pingId) end
        pageOk = true
    end
end)

resync = function()
    nuiReady = true
    for i = 1, #queue do SendNUIMessage(queue[i]) end
    queue = {}
    valuesSent = false
    sendState()
    applyHidden()
end

local function checkPage(reason)
    pageOk = false
    if open then setOpen(false) end
    CC.Log.debug('checking the chat page (%s)', reason)
    clearStalePause()
    CreateThread(function()
        for try = 1, 10 do
            pingId = pingId + 1
            send('ping', { id = pingId })
            Wait(500)
            if pageOk then return end
            CC.Log.debug('no answer from the page (try %d), sending the state again', try)
            resync()
            if try == 6 then send('reset') end -- last resort: the page reloads and says ready again
        end
        CC.Log.warn('the chat page does not answer; try restart chat or reconnect')
    end)
end

CreateThread(function()
    while not active do Wait(500) end
    Wait(2000)
    if not pageOk then checkPage('start') end
    local w, h = GetActiveScreenResolution()
    while true do
        Wait(1000)
        local nw, nh = GetActiveScreenResolution()
        if nw ~= w or nh ~= h then
            CC.Log.debug('resolution changed %dx%d -> %dx%d', w, h, nw, nh)
            w, h = nw, nh
            Wait(1000) -- let the game finish the video mode change
            checkPage('resolution')
        end
    end
end)

CreateThread(function()
    Wait(1000)
    if otherChatRunning() then
        CC.Log.warn('another resource called "chat" is running, so concept_chat stays off.')
        return
    end
    active = true
    sendState()
    TriggerServerEvent('concept_chat:settingsRequest')

    -- the pause menu hides the chat; checked twice a second, nothing runs per frame
    while true do
        local paused = IsPauseMenuActive()
        if paused ~= (hiddenBy.pause == true) then
            hiddenBy.pause = paused or nil
            local ok, err = pcall(applyHidden)
            if not ok then CC.Log.error('pause check: %s', err) end
        end
        Wait(500)
    end
end)

-- for client/selftest.lua only
CC.Client = {
    send = send,
    addMessage = addMessage,
    setOpen = setOpen,
    isOpen = function() return open end,
    isActive = function() return active end,
    getMode = function() return current.mode end,
    setMode = setMode,
    effective = effective,
    serverLook = serverLook,
    defaults = function() return CC.DefaultSettings(Config) end,
    getPlayerSettings = function() return playerSettings end,
    setPlayerSettings = setPlayerSettings,
    applySettings = applySettings,
    applyTheme = applyTheme,
    pullUiTheme = pullUiTheme,
}
