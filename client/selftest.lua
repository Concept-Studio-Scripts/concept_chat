-- /cchattest: every chat feature once, the patterns other scripts use, then Y/N for what only your eyes
-- can judge. Lines only go to this player. Results go to the server, which writes selftest_results.md / .json.

local RES = GetCurrentResourceName()
local ST = CC.ST
local C = CC.Client

local running, abort = false, false
local rec, token
local frames, idleFrames = {}, {}
local probes, serverResult = {}, nil
local probeN, stepNo, STEPS = 0, 0, 13

RegisterNUICallback('selftestProbe', function(data, cb)
    cb({})
    if type(data) == 'table' and data.n then probes[data.n] = data end
end)

--- What the page shows right now (rows, last row, suggestions, modes, templates, history, open, mode, theme).
local function probe(what, text)
    probeN = probeN + 1
    local n = probeN
    C.send('selftest', { n = n, what = what, text = text })
    local deadline = GetGameTimer() + 2000
    while probes[n] == nil and GetGameTimer() < deadline do Wait(0) end
    local p = probes[n]
    probes[n] = nil
    return p
end

local function has(list, v)
    for _, x in ipairs(list or {}) do if x == v then return true end end
    return false
end

local function line(text)
    C.addMessage({ color = { 250, 204, 21 }, args = { '[selftest]', text } })
end

local function step(title)
    stepNo = stepNo + 1
    line(('%d/%d %s'):format(stepNo, STEPS, title))
    Wait(300)
end

local Y, N, PAD_A, PAD_B = 246, 249, 201, 202

local function ask(id, label, question)
    if abort then return rec.add(id, label, 'skip', 'stopped') end
    line(question .. '  Y = yes, N = no (controller A / B)')
    local deadline = GetGameTimer() + 25000
    local answer = nil
    while not answer and GetGameTimer() < deadline and not abort do
        DisableControlAction(0, Y, true)
        DisableControlAction(0, N, true)
        if IsDisabledControlJustPressed(0, Y) then answer = 'yes'
        elseif IsDisabledControlJustPressed(0, N) then answer = 'no'
        elseif not IsUsingKeyboard(0) then
            if IsControlJustPressed(2, PAD_A) then answer = 'yes' elseif IsControlJustPressed(2, PAD_B) then answer = 'no' end
        end
        Wait(0)
    end
    return rec.add(id, label, answer or 'none', answer == 'no' and 'you answered no' or (answer == nil and 'no answer' or nil))
end

local function hasExport(res, name)
    local found = nil
    TriggerEvent(('__cfx_export_%s_%s'):format(res, name), function(fn) found = fn end)
    return found ~= nil
end

local function safe(id, label, fn)
    if abort then return rec.add(id, label, 'skip', 'stopped') end
    local ok, err = pcall(fn)
    if not ok then rec.add(id, label, 'fail', 'error: ' .. tostring(err)) end
end

-- the steps ---------------------------------------------------------------------------

local EXPORTS = { 'addMessage', 'addSuggestion', 'removeSuggestion', 'addTemplate', 'ClearChat', 'IsChatOpen', 'CloseChat',
    'SetChatMode', 'GetChatMode', 'SetHidden' }

local function stepBasics()
    step('Basics: exports, page, languages')
    rec.check('active', 'concept_chat is the running chat', C.isActive(), 'another chat called "chat" is running')
    local missing = {}
    for _, name in ipairs(EXPORTS) do if not hasExport(RES, name) then missing[#missing + 1] = name end end
    rec.check('exports', ('%d client exports registered'):format(#EXPORTS), #missing == 0, 'missing: ' .. table.concat(missing, ', '))
    if RES == 'chat' then
        local before = probe()
        exports.chat:addMessage({ args = { 'exports.chat:addMessage works' } })
        Wait(200)
        local after = probe()
        -- (a full list drops its oldest row, so the count can stay the same: look at the text)
        rec.check('exports-chat', 'exports.chat:addMessage (scripts written for the default chat)',
            before and after and after.lastText:find('exports.chat:addMessage works', 1, true) ~= nil)
    else
        rec.add('exports-chat', 'exports.chat:*', 'skip', ('running as "%s"; exports.chat works only when the folder is called chat'):format(RES))
    end
    local samples = {}
    for _ = 1, 5 do
        local t0 = GetGameTimer()
        if probe() then samples[#samples + 1] = GetGameTimer() - t0 end
    end
    rec.check('nui', 'NUI callbacks answer', #samples == 5, ('%d of 5'):format(#samples))
    local st = ST.stats(samples)
    rec.timings[#rec.timings + 1] = { label = 'Lua -> page -> NUI callback round trip', n = st.n, avg = st.avg, p95 = st.p95, max = st.max }
    for lang, t in pairs(CC.Locales or {}) do
        if lang ~= 'en' then
            local miss = ST.missingKeys(CC.Locales.en, t)
            rec.check('locale-' .. lang, ('language %s has every key'):format(lang), #miss == 0,
                ('%d missing: %s'):format(#miss, table.concat(miss, ', ', 1, math.min(#miss, 6))))
        end
    end
end

--- Sends one message the way fn does and returns the new last row, or nil when no row came.
local function after(fn)
    local before = probe()
    fn()
    Wait(150)
    local p = probe()
    -- the log keeps MaxMessages rows, so the count may not grow; the last row is what counts
    if not before then return nil end
    return p
end

local function stepMessages()
    step('Messages, colours, the old chatMessage event')
    local p = after(function() TriggerEvent('chat:addMessage', { color = { 255, 0, 0 }, args = { 'Author', 'chat:addMessage with author' } }) end)
    rec.check('msg-table', 'chat:addMessage { args = { author, text } }', p and p.lastText:find('chat:addMessage with author', 1, true) ~= nil)
    p = after(function() TriggerEvent('chat:addMessage', 'plain string message') end)
    rec.check('msg-string', 'chat:addMessage("text")', p and p.lastText:find('plain string message', 1, true) ~= nil)
    p = after(function() TriggerEvent('chatMessage', 'Old', { 0, 200, 255 }, 'chatMessage event') end)
    rec.check('msg-old', 'TriggerEvent("chatMessage", author, color, text)', p and p.lastText:find('chatMessage event', 1, true) ~= nil)
    p = after(function() TriggerEvent('chat:addMessage', { args = { '^1red ^2green ^3yellow ^4blue ^5cyan ^6purple ^7white ^8dark ^9grey' } }) end)
    rec.check('msg-colours', 'colour codes ^1..^9 are drawn, not shown', p and not p.lastText:find('^', 1, true), p and p.lastText)
    p = after(function() TriggerEvent('chat:addMessage', { args = { '<img src=x onerror=alert(1)> <script>x</script>' } }) end)
    rec.check('msg-html', 'HTML in a message is shown as text', p and not p.lastHasElement and p.lastText:find('<img', 1, true) ~= nil)
    p = after(function() TriggerEvent('chat:addMessage', { multiline = false, args = { 'one\ntwo' } }) end)
    rec.check('msg-multiline', 'multiline = false still adds the row', p ~= nil)
end

local function stepLong()
    step('Long text and unicode')
    local p = after(function() TriggerEvent('chat:addMessage', { args = { ('x'):rep(600) } }) end)
    rec.check('long-cut', 'an argument over 512 characters is cut to 512', p and ST.len(p.lastText) == 512, p and ST.len(p.lastText))
    p = after(function() TriggerEvent('chat:addMessage', { args = { ST.STRINGS.emoji .. ('é'):rep(600) } }) end)
    rec.check('long-cut-utf8', 'the cut never splits a character', p and p.lastText:find('\239\191\189', 1, true) == nil)
    for _, k in ipairs({ 'hu', 'cyrillic', 'cjk', 'arabic', 'emoji', 'mixed' }) do
        p = after(function() TriggerEvent('chat:addMessage', { args = { ST.STRINGS[k] } }) end)
        rec.check('unicode-' .. k, 'unicode comes back unchanged: ' .. k, p and p.lastText == ST.STRINGS[k], p and p.lastText)
    end
    after(function() TriggerEvent('chat:addMessage', { args = { ST.STRINGS.hu, ST.STRINGS.longword } }) end)
    after(function() TriggerEvent('chat:addMessage', { args = { 'Long', ST.STRINGS.long } }) end)
    local t0 = os.clock()
    for _ = 1, 1000 do CC.Cut(ST.STRINGS.long, 200) end
    local per = os.clock() - t0
    rec.timings[#rec.timings + 1] = { label = 'CC.Cut on a 600 character text (per call)', n = 1000, avg = per, p95 = per, max = per }
end

local function stepTemplates()
    step('Templates and modes')
    TriggerEvent('chat:addTemplate', 'cc_selftest', '<b>{0}</b>: {1}')
    Wait(150)
    local p = probe()
    rec.check('tpl-add', 'chat:addTemplate registers it', p and has(p.templates, 'cc_selftest'))
    p = after(function() TriggerEvent('chat:addMessage', { templateId = 'cc_selftest', args = { 'Tpl', 'by id' } }) end)
    rec.check('tpl-id', 'a message with templateId', p and p.lastText:find('by id', 1, true) ~= nil)
    p = after(function() TriggerEvent('chat:addMessage', { template = '<i>{name}</i> said {0}', params = { name = ST.STRINGS.hu }, args = { 'hi' } }) end)
    rec.check('tpl-params', 'an inline template with named params', p and p.lastText:find(ST.STRINGS.hu, 1, true) ~= nil)
    TriggerEvent('chat:addMode', { name = 'cc_selftest', displayName = 'TEST', color = '#22c55e' })
    Wait(150)
    p = probe()
    rec.check('mode-add', 'chat:addMode adds a Tab mode', p and has(p.modes, 'cc_selftest'))
    p = after(function() TriggerEvent('chat:addMessage', { mode = 'cc_selftest', args = { 'Mode', 'tagged' } }) end)
    rec.check('mode-tag', 'a message in a mode shows its tag', p and p.lastTag == 'TEST', p and p.lastTag)
    TriggerEvent('chat:removeMode', 'cc_selftest')
    Wait(150)
    p = probe()
    rec.check('mode-remove', 'chat:removeMode takes it away', p and not has(p.modes, 'cc_selftest'))
end

local function stepSuggestions()
    step('Command suggestions')
    TriggerEvent('chat:addSuggestion', '/cc_selftest_a', 'One', { { name = 'id', help = 'player id' } })
    TriggerEvent('chat:addSuggestions', { { name = '/cc_selftest_b', help = 'Two' }, { name = '/cc_selftest_c', help = ST.STRINGS.hu } })
    exports[RES]:addSuggestion('/cc_selftest_d', 'Export')
    Wait(200)
    local p = probe()
    rec.check('sugg-add', 'addSuggestion, addSuggestions and the export', p and has(p.suggestions, '/cc_selftest_a') and has(p.suggestions, '/cc_selftest_b')
        and has(p.suggestions, '/cc_selftest_c') and has(p.suggestions, '/cc_selftest_d'))
    TriggerEvent('chat:removeSuggestion', '/cc_selftest_a')
    TriggerEvent('chat:removeSuggestion', '/cc_selftest_b')
    TriggerEvent('chat:removeSuggestion', '/cc_selftest_c')
    exports[RES]:removeSuggestion('/cc_selftest_d')
    Wait(200)
    p = probe()
    rec.check('sugg-remove', 'removeSuggestion takes them away', p and not has(p.suggestions, '/cc_selftest_a') and not has(p.suggestions, '/cc_selftest_d'))
    p = probe('remember', 'selftest ' .. ST.STRINGS.hu)
    rec.check('history', 'the input history keeps the last line', p and p.history[1] == 'selftest ' .. ST.STRINGS.hu)
end

local function stepStates()
    step('Open, close, hide, display mode, theme')
    local savedMode = C.getMode()
    C.setMode('always', false)
    Wait(100)
    local p = probe()
    rec.check('mode-always', 'SetChatMode("always") without saving', p and p.mode == 'always', p and p.mode)
    exports[RES]:SetHidden(true, 'selftest')
    Wait(100)
    p = probe()
    rec.check('hide', 'SetHidden(true) hides it', p and p.hidden == true)
    exports[RES]:SetHidden(false, 'selftest')
    Wait(100)
    p = probe()
    rec.check('unhide', 'SetHidden(false) shows it again', p and p.hidden == false)
    C.setOpen(true)
    Wait(300)
    p = probe()
    rec.check('open', 'the input opens with focus', p and p.open == true and IsNuiFocused())
    exports[RES]:CloseChat()
    Wait(300)
    p = probe()
    rec.check('close', 'CloseChat closes it and lets go of the cursor', p and p.open == false and not IsNuiFocused() and not exports[RES]:IsChatOpen())
    C.previewSettings({ theme = 'light', scale = 1.2 })
    Wait(100)
    p = probe()
    rec.check('theme', 'the light theme applies', p and p.theme == 'light', p and p.theme)
    line('Light theme at size 1.2 ' .. ST.STRINGS.hu)
    Wait(1500)
    C.applySettings()
    C.setMode(savedMode, false)
end

local function stepServer()
    step('Server: names, the name cache, message hooks, proximity commands')
    serverResult = nil
    TriggerServerEvent('concept_chat:selftestServer', token, 'run')
    local deadline = GetGameTimer() + 5000
    while not serverResult and GetGameTimer() < deadline do Wait(50) end
    if not serverResult then return rec.add('server', 'server checks', 'fail', 'no answer from the server') end
    for _, r in ipairs(serverResult.results or {}) do rec.add(r.id, r.label, r.status, r.note) end
    for _, n in ipairs(serverResult.names or {}) do line(('name %s: %s'):format(n[1], n[2])) end
    Wait(400)
    local p = probe()
    local seen = false
    for _, t in ipairs(p and p.recent or {}) do
        if t:find(serverResult.marker or '?', 1, true) then seen = true end
    end
    rec.check('hook-delivered', 'the changed hook message reached only you', seen)
    if serverResult.modeTested then
        p = probe()
        rec.check('mode-server', 'registerMode reaches a player with the ACE', p and has(p.modes, serverResult.modeName or 'cc_selftest_srv'))
    else
        rec.add('mode-server', 'registerMode', 'skip', 'Config.Selftest.permission is false, so the test mode would reach everyone')
    end
    TriggerServerEvent('concept_chat:selftestServer', token, 'cleanup')
    Wait(400)
    if serverResult.modeTested then
        p = probe()
        rec.check('mode-server-gone', 'unregisterMode takes it away', p and not has(p.modes, serverResult.modeName or 'cc_selftest_srv'))
    end
end

local function stepLook()
    step('Your eyes')
    ask('look', 'chat looks right', 'Colours, the template, the TEST tag, the unicode lines and the long word all look right in the chat?')
    ask('look-theme', 'light theme', 'Did the chat switch to the light theme for a moment and back?')
end

local function stepClear()
    step('chat:clear (the log is cleared, the result follows)')
    Wait(800)
    TriggerEvent('chat:clear')
    Wait(200)
    local p = probe()
    rec.check('clear', 'chat:clear empties the log', p and p.rows == 0, p and p.rows)
end

local function stepTimings()
    local samples = {}
    local deadline = GetGameTimer() + 3000
    while GetGameTimer() < deadline and not abort do samples[#samples + 1] = GetFrameTime() * 1000 Wait(0) end
    local idle, during, done = ST.stats(idleFrames), ST.stats(frames), ST.stats(samples)
    rec.timings[#rec.timings + 1] = { label = 'frame time before the test (whole game)', n = idle.n, avg = idle.avg, p95 = idle.p95, max = idle.max }
    rec.timings[#rec.timings + 1] = { label = 'frame time during the test (whole game)', n = during.n, avg = during.avg, p95 = during.p95, max = during.max }
    rec.timings[#rec.timings + 1] = { label = 'frame time after the test (whole game)', n = done.n, avg = done.avg, p95 = done.p95, max = done.max }
    rec.check('idle-cost', 'frame time after the test is back to the start', idle.n == 0 or done.avg <= idle.avg * 1.15 + 1.0,
        ('before %.2f ms, after %.2f ms'):format(idle.avg, done.avg))
end

local function run()
    rec = ST.new()
    rec.timings = {}
    frames, idleFrames, stepNo = {}, {}, 0
    line('Chat self-test starting. Stand still for 3 seconds.')
    local deadline = GetGameTimer() + 3000
    while GetGameTimer() < deadline do idleFrames[#idleFrames + 1] = GetFrameTime() * 1000 Wait(0) end
    CreateThread(function()
        while running do frames[#frames + 1] = GetFrameTime() * 1000 Wait(0) end
    end)
    local steps = {
        { 'basics', 'Basics', stepBasics }, { 'messages', 'Messages', stepMessages }, { 'long', 'Long text', stepLong },
        { 'templates', 'Templates', stepTemplates }, { 'suggestions', 'Suggestions', stepSuggestions },
        { 'states', 'States', stepStates }, { 'server', 'Server', stepServer }, { 'look', 'Look', stepLook },
        { 'clear', 'Clear', stepClear },
    }
    STEPS = #steps
    if not C.isActive() then
        rec.add('active', 'concept_chat is the running chat', 'fail', 'another chat called "chat" is running, nothing else was tested')
        return
    end
    for _, s in ipairs(steps) do safe(s[1], s[2], s[3]) end
    safe('timings', 'Timings', stepTimings)
end

local function restore()
    pcall(function()
        C.setOpen(false)
        exports[RES]:SetHidden(false, 'selftest')
        C.applySettings()
    end)
end

RegisterNetEvent('concept_chat:selftest', function(t)
    if running then
        abort = true
        return
    end
    if type(t) ~= 'string' then return end
    token, running, abort = t, true, false
    CreateThread(function()
        local savedMode = C.getMode()
        local ok, err = pcall(run)
        running = false
        restore()
        C.setMode(savedMode, false)
        if not ok then rec.add('runner', 'self-test runner', 'fail', tostring(err)) end
        TriggerServerEvent('concept_chat:selftestDone', token, {
            results = rec.list,
            timings = rec.timings,
            stopped = abort,
            client = { resolution = ('%dx%d'):format(GetActiveScreenResolution()), controller = not IsUsingKeyboard(0) },
        })
    end)
end)

RegisterNetEvent('concept_chat:selftestServerResult', function(data)
    -- only the answer for this run: a late one from an earlier run is dropped
    if running and type(data) == 'table' and data.token == token then serverResult = data end
end)

RegisterNetEvent('concept_chat:selftestSummary', function(lines)
    if type(lines) ~= 'table' then return end
    for _, l in ipairs(lines) do C.addMessage({ color = { 250, 204, 21 }, args = { '[selftest]', tostring(l) } }) end
end)

AddEventHandler('onResourceStop', function(name)
    if name == RES and running then restore() end
end)
