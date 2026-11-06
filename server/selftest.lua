-- /cchattest and /cstest. The client runs most steps; the server part checks names, the name cache,
-- message hooks and the proximity commands, then writes selftest_results.md and .json into this folder.
-- Nothing here reaches other players: hook test messages are routed to the tester only.

local RES = GetCurrentResourceName()
local ST = CC.ST
local S = CC.Server
local cfg = Config.Selftest or {}
local pending = {} -- src -> { token, combined, ui }

local function perm()
    local p = cfg.permission
    if p == nil then p = 'concept_chat.demo' end
    return p
end

local function allowed(src)
    local p = perm()
    return not p or IsPlayerAceAllowed(src, p)
end

local function start(src, opts)
    opts = opts or {}
    if not allowed(src) then
        TriggerClientEvent('chat:addMessage', src, { args = { '^1' .. (CC.Text.noAccess or 'You may not use this.') } })
        return
    end
    if S.otherChatRunning() then
        TriggerClientEvent('chat:addMessage', src, { args = { 'concept_chat self-test: SKIP, another chat called "chat" is running' } })
        return
    end
    -- a run still going keeps its token, so its stopped report can still come in
    local t = pending[src] and pending[src].token or ('%x%x'):format(math.random(0, 0x7fffffff), GetGameTimer())
    pending[src] = { token = t, combined = opts.combined == true, ui = opts.ui }
    TriggerClientEvent('concept_chat:selftest', src, t)
end

local function exportExists(res, name)
    local found = nil
    TriggerEvent(('__cfx_export_%s_%s'):format(res, name), function(fn) found = fn end)
    return found ~= nil
end

local function serverChecks(src)
    local rec = ST.new()
    local out = { names = {} }

    -- concept_bridge, where names and items come from
    local okFw, fw = pcall(function() return exports.concept_bridge:Framework() end)
    local okInv, inv = pcall(function() return exports.concept_bridge:Inventory() end)
    rec.check('bridge', 'concept_bridge runs with its Framework and Inventory modules',
        GetResourceState('concept_bridge') == 'started' and okFw and type(fw) == 'table' and okInv and type(inv) == 'table',
        'start concept_bridge before the chat')

    -- names in every format
    local steam = GetPlayerIdentifierByType and GetPlayerIdentifierByType(src, 'steam')
    local parts = { id = src, player = GetPlayerName(src), rp = S.cachedName(src), steam = steam and steam:gsub('^steam:', '') or nil }
    local okNames = true
    for _, n in ipairs({ 'character', 'player', 'both', 'id', 'anonymous' }) do
        local name = CC.ChatName(parts, { names = n, fallback = Config.Fallback, anonymous = CC.Text.anonymous })
        out.names[#out.names + 1] = { n, name }
        if type(name) ~= 'string' or name == '' then okNames = false end
    end
    rec.check('names', 'a name in every Config.Names format', okNames)
    local withId = CC.ChatName(parts, { names = 'player', format = '[{id}] {name}' })
    rec.check('name-format', 'NameFormat "[{id}] {name}" puts the id in', withId:find('[' .. src .. ']', 1, true) == 1, withId)
    local odd = CC.ChatName({ id = src, player = ST.STRINGS.emoji .. ST.STRINGS.longword }, { names = 'player' })
    rec.check('name-unicode', 'a long unicode name is cut to 64 characters, no broken character',
        ST.len(odd) <= 64 and (not utf8 or utf8.len(odd) ~= nil), ST.len(odd) .. ' characters')
    out.names[#out.names + 1] = { 'your config', S.chatName(src) }

    -- the character name cache
    S.cachedName(src)
    local cached = S.isCached(src)
    S.forget(src)
    rec.check('name-cache', 'the name cache fills and forget() clears it', cached and not S.isCached(src))

    -- message hooks, as other scripts use them; routed to the tester only
    local marker = 'cc-selftest-' .. math.random(100000, 999999)
    out.marker = marker
    local hook = function(s, msg, ref)
        local text = msg.args and msg.args[#msg.args] or ''
        if s ~= src or not tostring(text):find(marker, 1, true) then return end
        ref.setRouting(src)
        if tostring(text):find('cancel', 1, true) then return ref.cancel() end
        ref.updateMessage({ color = { 1, 2, 3 }, template = '<b>{}</b>', params = { tag = 'x' } })
    end
    local before = S.hookCount()
    S.registerMessageHook(hook, RES)
    local msg, target, canceled = S.buildMessage(src, marker .. ' modify')
    rec.check('hook-modify', 'registerMessageHook: updateMessage changes the message', msg and msg.color and msg.color[1] == 1
        and type(msg.template) == 'string' and msg.template:find('<b>', 1, true) ~= nil and not canceled)
    rec.check('hook-routing', 'registerMessageHook: setRouting sends it to one player', target == src, tostring(target))
    local _, _, wasCanceled = S.buildMessage(src, marker .. ' cancel')
    rec.check('hook-cancel', 'registerMessageHook: cancel() stops the message', wasCanceled == true)
    S.removeHook(hook)
    rec.check('hook-removed', 'the test hook is gone afterwards', S.hookCount() == before)
    if msg and not canceled then
        msg.args = { 'Hook', marker .. ' changed by a hook, only you see this' }
        TriggerClientEvent('chat:addMessage', src, msg)
    end

    -- server exports
    for _, name in ipairs({ 'addMessage', 'registerMessageHook', 'registerMode', 'unregisterMode' }) do
        rec.check('srv-export-' .. name, 'server export ' .. name, exportExists(RES, name))
    end
    if RES == 'chat' then
        exports.chat:addMessage(src, { args = { 'exports.chat:addMessage(src, ...) from the server' } })
        rec.add('srv-exports-chat', 'exports.chat on the server', 'pass')
    else
        rec.add('srv-exports-chat', 'exports.chat on the server', 'skip', 'running as "' .. RES .. '"')
    end

    -- a Tab mode only players with the ACE get
    if perm() then
        -- one mode per tester, so one tester's cleanup never removes another's
        out.modeName = 'cc_selftest_srv_' .. src
        exports[RES]:registerMode({ name = out.modeName, displayName = 'SELFTEST', seObject = perm() })
        out.modeTested = true
    end

    -- proximity commands
    local registered = {}
    for _, c in ipairs(GetRegisteredCommands()) do registered[c.name] = true end
    for cmd in pairs(S.commands) do
        local c = type(Config.Commands) == 'table' and Config.Commands[cmd]
        if type(c) == 'table' and c.enabled then
            rec.check('cmd-' .. cmd, '/' .. cmd .. ' is registered', registered[cmd] == true)
            local to = S.near(src, c.distance)
            local self = to == -1
            if type(to) == 'table' then for _, p in ipairs(to) do if p == src then self = true end end end
            rec.check('cmd-near-' .. cmd, '/' .. cmd .. ' reaches the player who typed it', self)
        else
            rec.add('cmd-' .. cmd, '/' .. cmd, 'skip', 'off in Config.Commands')
        end
    end
    out.results = rec.list
    return out
end

RegisterNetEvent('concept_chat:selftestServer', function(token, phase)
    local src = source
    local p = pending[src]
    if not p or p.token ~= token then return end
    if phase == 'cleanup' then
        exports[RES]:unregisterMode('cc_selftest_srv_' .. src)
        return
    end
    if p.ran then return end
    p.ran = true
    local ok, out = pcall(serverChecks, src)
    if not ok then out = { results = { { id = 'server', label = 'server checks', status = 'fail', note = tostring(out) } } } end
    out.token = token
    TriggerClientEvent('concept_chat:selftestServerResult', src, out)
end)

local function report(src, data, p)
    local results = ST.clean(data.results)
    local timings = {}
    for i, t in ipairs(type(data.timings) == 'table' and data.timings or {}) do
        if i > 30 then break end
        if type(t) == 'table' then
            timings[#timings + 1] = { label = ST.cut(t.label or '', 100), n = tonumber(t.n) or 0, avg = tonumber(t.avg) or 0, p95 = tonumber(t.p95) or 0, max = tonumber(t.max) or 0 }
        end
    end
    local client = type(data.client) == 'table' and data.client or {}
    local deps = {}
    for _, name in ipairs({ 'concept_ui', 'ox_lib', 'concept_bridge', 'ox_core', 'qbx_core', 'qb-core', 'es_extended' }) do
        if GetResourceState(name) == 'started' then deps[#deps + 1] = name .. ' ' .. (GetResourceMetadata(name, 'version', 0) or '?') end
    end
    return {
        title = 'concept_chat self-test',
        date = os.date('%Y-%m-%d %H:%M:%S'),
        resource = RES,
        version = GetResourceMetadata(RES, 'version', 0) or '?',
        server = {
            ['running as'] = RES,
            names = tostring(Config.Names or 'character'),
            dependencies = #deps > 0 and table.concat(deps, ', ') or 'none',
            ['server build'] = GetConvar('version', '?'),
            screen = tostring(client.resolution or '?'),
            tester = GetPlayerName(src) or tostring(src),
            combined = p.combined and 'yes, with concept_ui' or 'no',
            stopped = data.stopped and 'yes, part of the run was skipped' or 'no',
        },
        results = results,
        timings = timings,
        notes = {
            'Frame times are the whole game (GetFrameTime) on the tester PC. "Before" and "after" should match.',
            'For the resource alone use resmon: F8, "resmon 1", the concept_chat row should read 0.00 ms while the chat is closed.',
        },
    }
end

RegisterNetEvent('concept_chat:selftestDone', function(token, data)
    local src = source
    local p = pending[src]
    if not p or p.token ~= token or type(data) ~= 'table' then return end
    pending[src] = nil
    local r = report(src, data, p)
    local md = ST.markdown(r)
    r.summary = ST.summary(r.results)
    local saved = SaveResourceFile(RES, 'selftest_results.md', md, -1)
    saved = SaveResourceFile(RES, 'selftest_results.json', json.encode(r, { indent = true }), -1) and saved
    for _, l in ipairs(ST.consoleLines('concept_chat self-test', r.results)) do print(l) end
    local lines = ST.chatLines('concept_chat', r.results)
    if saved then
        print(('[concept_chat] saved resources/%s/selftest_results.md and .json'):format(RES))
        lines[#lines + 1] = 'File: ' .. RES .. '/selftest_results.md'
    else
        print(('^1[concept_chat] could not write selftest_results.md in resources/%s (folder read-only?)^7'):format(RES))
        lines[#lines + 1] = 'The report file could not be written (see the server console).'
    end

    if p.combined then
        -- one file with both parts, to send in one go
        local ui = p.ui and LoadResourceFile(p.ui, 'selftest_results.md')
        local all = (ui or '# concept_ui self-test\n\nSkipped: concept_ui is not running.\n') .. '\n---\n\n' .. md
        if SaveResourceFile(RES, 'selftest_all.md', all, -1) then
            print(('[concept_chat] both parts in resources/%s/selftest_all.md'):format(RES))
            lines[#lines + 1] = 'Both parts: ' .. RES .. '/selftest_all.md'
        end
    end
    TriggerClientEvent('concept_chat:selftestSummary', src, lines)
end)

AddEventHandler('playerDropped', function() pending[source] = nil end)

-- concept_ui's /cstest hands the player over here when its own part is done (server side only)
AddEventHandler('concept_chat:selftestStart', function(src, opts)
    if type(src) == 'number' and src > 0 then start(src, type(opts) == 'table' and opts or nil) end
end)

if cfg.enabled ~= false then
    if cfg.command ~= false then
        RegisterCommand(cfg.command or 'cchattest', function(src)
            if src == 0 then return print('[concept_chat] the self-test runs in game: type the command in chat.') end
            start(src)
        end, false)
    end
    if cfg.combined ~= false then
        -- concept_ui registers the same name; both lead to the same run
        RegisterCommand(cfg.combined or 'cstest', function(src)
            if src == 0 then return print('[concept_chat] the self-test runs in game: type the command in chat.') end
            if not allowed(src) then
                TriggerClientEvent('chat:addMessage', src, { args = { '^1' .. (CC.Text.noAccess or 'You may not use this.') } })
                return
            end
            if GetResourceState('concept_ui') == 'started' then
                TriggerEvent('concept_ui:selftestCombined', src)
            else
                TriggerClientEvent('chat:addMessage', src, { args = { '[selftest]', 'concept_ui: SKIP, not running' } })
                start(src, { combined = true })
            end
        end, false)
    end
end
