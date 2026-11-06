-- Self-test helpers shared by the client runner and the server report. Plain Lua, no FiveM calls,
-- so test/selftest_spec.lua can run it outside the game. The same file ships in concept_ui and concept_chat.

local M = {}

M.VERSION = 1

-- status -> what the table shows. "yes"/"no" are the answers to a Y/N question, "none" is no answer.
local VERDICT = { pass = 'PASS', yes = 'PASS', fail = 'FAIL', no = 'FAIL', skip = 'SKIP', none = 'SKIP' }
M.VERDICT = VERDICT

-- text that has broken layouts before
M.STRINGS = {
    hu = 'Árvíztűrő tükörfúrógép ŐŰ őű',
    cyrillic = 'Съешь же ещё этих мягких французских булок',
    cjk = '日本語のテキスト 中文测试 한국어 테스트',
    arabic = 'مرحبا بك في الخادم، هذا نص تجريبي',
    emoji = 'Emoji 🚓🔧👍🏽 👨‍👩‍👧 🇭🇺 end',
}
M.STRINGS.mixed = table.concat({ M.STRINGS.hu, M.STRINGS.cyrillic, M.STRINGS.cjk, M.STRINGS.arabic, M.STRINGS.emoji }, ' | ')
M.STRINGS.longword = ('Árvíztűrő'):rep(34) -- 306 letters, no space
M.STRINGS.long = ('Lorem ipsum dolor sit amet, árvíztűrő tükörfúrógép. '):rep(12)
M.ORDER = { 'hu', 'cyrillic', 'cjk', 'arabic', 'emoji', 'mixed', 'longword', 'long' }

--- Characters, not bytes, stepping by each lead byte (good enough for the self-test's own strings).
function M.len(s)
    s = tostring(s or '')
    local n, i, len = 0, 1, #s
    while i <= len do
        local c = s:byte(i)
        i = i + (c >= 0xF0 and 4 or c >= 0xE0 and 3 or c >= 0xC0 and 2 or 1)
        n = n + 1
    end
    return n
end

--- Cut to max characters without splitting a character.
function M.cut(s, max)
    s = tostring(s or '')
    if #s <= max then return s end
    local n, i = 0, 1
    while i <= #s and n < max do
        local c = s:byte(i)
        i = i + (c >= 0xF0 and 4 or c >= 0xE0 and 3 or c >= 0xC0 and 2 or 1)
        n = n + 1
    end
    return s:sub(1, i - 1)
end

-- results -----------------------------------------------------------------------------

function M.new()
    local r = { list = {} }
    function r.add(id, label, status, note)
        if not VERDICT[status] then status = 'fail' end
        r.list[#r.list + 1] = { id = tostring(id), label = tostring(label), status = status, note = note and tostring(note) or nil }
        return status
    end
    function r.check(id, label, ok, note)
        return r.add(id, label, ok and 'pass' or 'fail', not ok and note or nil)
    end
    return r
end

function M.summary(list)
    local s = { pass = 0, fail = 0, skip = 0, total = #list }
    for _, r in ipairs(list) do
        local v = VERDICT[r.status] or 'FAIL'
        if v == 'PASS' then s.pass = s.pass + 1 elseif v == 'FAIL' then s.fail = s.fail + 1 else s.skip = s.skip + 1 end
    end
    s.ok = s.fail == 0 and s.pass > 0
    return s
end

--- Whatever the client sent, as a list the server can print. Unknown statuses become FAIL.
function M.clean(list, maxItems)
    local out = {}
    if type(list) ~= 'table' then return out end
    for i = 1, math.min(#list, maxItems or 300) do
        local r = list[i]
        if type(r) == 'table' then
            out[#out + 1] = {
                id = M.cut(r.id or ('#' .. i), 40),
                label = M.cut(r.label or '', 120),
                status = VERDICT[r.status] and r.status or 'fail',
                note = r.note ~= nil and M.cut(r.note, 240) or nil,
            }
        end
    end
    return out
end

-- timing ------------------------------------------------------------------------------

--- { n, avg, max, p95 } of a list of numbers.
function M.stats(samples)
    local n = type(samples) == 'table' and #samples or 0
    if n == 0 then return { n = 0, avg = 0, max = 0, p95 = 0 } end
    local sorted, sum = {}, 0
    for i = 1, n do
        local v = tonumber(samples[i]) or 0
        sorted[i] = v
        sum = sum + v
    end
    table.sort(sorted)
    return { n = n, avg = sum / n, max = sorted[n], p95 = sorted[math.max(1, math.ceil(n * 0.95))] }
end

-- locales -----------------------------------------------------------------------------

--- Dotted keys of every string in a nested table.
local function flatten(t, prefix, out)
    out = out or {}
    for k, v in pairs(t) do
        local key = prefix and (prefix .. '.' .. tostring(k)) or tostring(k)
        if type(v) == 'table' then flatten(v, key, out) elseif type(v) == 'string' then out[key] = v end
    end
    return out
end
M.flatten = flatten

--- Keys the base language has and other lacks, sorted.
function M.missingKeys(base, other)
    local a, b, out = flatten(base or {}), flatten(other or {}), {}
    for k in pairs(a) do if b[k] == nil then out[#out + 1] = k end end
    table.sort(out)
    return out
end

--- The n longest strings of a locale table (by characters), longest first.
function M.longest(t, n)
    local all = {}
    for k, v in pairs(flatten(t or {})) do all[#all + 1] = { key = k, text = v, len = M.len(v) } end
    table.sort(all, function(x, y) if x.len ~= y.len then return x.len > y.len end return x.key < y.key end)
    local out = {}
    for i = 1, math.min(n or 3, #all) do out[i] = all[i] end
    return out
end

-- reports -----------------------------------------------------------------------------

local function cell(s)
    return (tostring(s or ''):gsub('[\r\n]+', ' '):gsub('|', '/'))
end

local function ms(v) return ('%.3f ms'):format(tonumber(v) or 0) end

--- Markdown report. r = { title, date, resource, version, server = { k = v }, results, timings, notes }
function M.markdown(r)
    local out, s = {}, M.summary(r.results or {})
    local function add(line) out[#out + 1] = line end
    add('# ' .. (r.title or 'Self-test'))
    add('')
    add(('Result: %s (%d passed, %d failed, %d skipped of %d)'):format(s.ok and 'PASS' or 'FAIL', s.pass, s.fail, s.skip, s.total))
    add('')
    add('| | |')
    add('| --- | --- |')
    add('| Date | ' .. cell(r.date) .. ' |')
    add('| Resource | ' .. cell(r.resource) .. ' ' .. cell(r.version) .. ' |')
    local keys = {}
    for k in pairs(r.server or {}) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do add('| ' .. cell(k) .. ' | ' .. cell(r.server[k]) .. ' |') end
    add('')
    add('## Results')
    add('')
    add('| # | Check | Result | Note |')
    add('| --- | --- | --- | --- |')
    for i, x in ipairs(r.results or {}) do
        add(('| %d | %s | %s | %s |'):format(i, cell(x.label), VERDICT[x.status] or 'FAIL', cell(x.note)))
    end
    if r.timings and #r.timings > 0 then
        add('')
        add('## Timings')
        add('')
        add('| What | Samples | Average | p95 | Max |')
        add('| --- | --- | --- | --- | --- |')
        for _, t in ipairs(r.timings) do
            add(('| %s | %d | %s | %s | %s |'):format(cell(t.label), tonumber(t.n) or 0, ms(t.avg), ms(t.p95), ms(t.max)))
        end
    end
    if r.notes and #r.notes > 0 then
        add('')
        add('## Notes')
        add('')
        for _, n in ipairs(r.notes) do add('- ' .. cell(n)) end
    end
    add('')
    return table.concat(out, '\n')
end

--- Fixed-width lines for the server console.
function M.consoleLines(title, list)
    local s = M.summary(list)
    local out = { ('%s: %s, %d passed, %d failed, %d skipped'):format(title, s.ok and 'PASS' or 'FAIL', s.pass, s.fail, s.skip) }
    for _, x in ipairs(list) do
        local label = M.cut(x.label, 48)
        out[#out + 1] = ('  %-4s %s%s%s'):format(VERDICT[x.status] or 'FAIL', label, (' '):rep(math.max(1, 50 - M.len(label))), x.note and M.cut(x.note, 80) or '')
    end
    return out
end

--- Short lines for the in-game chat: the summary, then only what failed.
function M.chatLines(title, list, maxFails)
    local s = M.summary(list)
    local out = { ('%s: %s (%d/%d passed, %d skipped)'):format(title, s.ok and 'PASS' or 'FAIL', s.pass, s.total, s.skip) }
    local shown = 0
    for _, x in ipairs(list) do
        if (VERDICT[x.status] or 'FAIL') == 'FAIL' then
            shown = shown + 1
            if shown > (maxFails or 8) then
                out[#out + 1] = ('  ... and %d more, see the file'):format(s.fail - shown + 1)
                break
            end
            out[#out + 1] = '  FAIL ' .. M.cut(x.label, 60) .. (x.note and (': ' .. M.cut(x.note, 60)) or '')
        end
    end
    return out
end

if CUI then CUI.ST = M end
if CC then CC.ST = M end
return M
