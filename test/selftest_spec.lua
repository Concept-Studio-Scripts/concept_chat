-- lua test/selftest_spec.lua (run from the resource root)
-- shared/selftest.lua: results, summary, cleaning what a client sends, timings, locale checks, reports.

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        io.write(('FAIL %s: got %s, want %s\n'):format(what, tostring(got), tostring(want)))
    end
end

local ST = dofile('shared/selftest.lua')

-- characters, not bytes
eq(ST.len('Árvíztűrő'), 9, 'len accents')
eq(ST.len('🚓🔧'), 2, 'len emoji')
eq(ST.cut('Árvíztűrő', 3), 'Árv', 'cut accents')
eq(ST.cut('🚓🔧👍', 2), '🚓🔧', 'cut emoji')
eq(ST.cut('abc', 10), 'abc', 'cut short')
eq(ST.len(ST.STRINGS.longword) >= 300, true, 'long word is 300+ letters')
for _, k in ipairs(ST.ORDER) do eq(type(ST.STRINGS[k]), 'string', 'string ' .. k) end

-- results
local r = ST.new()
r.add('a', 'one', 'pass')
r.add('b', 'two', 'yes')
r.check('c', 'three', false, 'why')
r.check('d', 'four', true, 'ignored')
r.add('e', 'five', 'none')
r.add('f', 'six', 'weird')
eq(r.list[3].note, 'why', 'note on fail')
eq(r.list[4].note, nil, 'no note on pass')
eq(r.list[6].status, 'fail', 'unknown status is a fail')
local s = ST.summary(r.list)
eq(s.pass, 3, 'pass count')
eq(s.fail, 2, 'fail count')
eq(s.skip, 1, 'skip count')
eq(s.ok, false, 'not ok with a fail')
eq(ST.summary({ { status = 'pass' }, { status = 'skip' } }).ok, true, 'ok without fails')
eq(ST.summary({}).ok, false, 'nothing run is not ok')

-- cleaning a client payload
local dirty = { { id = ('x'):rep(100), label = 'ok', status = 'pass' }, 'junk', { status = 'hacked', label = 5 }, { label = 'n', status = 'no', note = ('é'):rep(500) } }
local c = ST.clean(dirty)
eq(#c, 3, 'non-tables dropped')
eq(#c[1].id, 40, 'id cut')
eq(c[2].status, 'fail', 'bad status becomes fail')
eq(c[2].label, '5', 'label to string')
eq(ST.len(c[3].note), 240, 'note cut by characters')
eq(#ST.clean(setmetatable({}, { __len = function() return 1000 end }), 10), 0, 'max items')
eq(#ST.clean('nope'), 0, 'not a table')

-- timings
local t = ST.stats({ 1, 2, 3, 4, 100 })
eq(t.n, 5, 'stats n')
eq(t.avg, 22, 'stats avg')
eq(t.max, 100, 'stats max')
eq(t.p95, 100, 'stats p95')
eq(ST.stats({}).avg, 0, 'stats empty')

-- locales
local en = { a = 'x', b = { c = 'yy', d = 'zzz' } }
local hu = { a = 'x', b = { c = 'árvíztűrő' } }
local miss = ST.missingKeys(en, hu)
eq(#miss, 1, 'one missing key')
eq(miss[1], 'b.d', 'missing key path')
local long = ST.longest(hu, 5)
eq(long[1].key, 'b.c', 'longest first')
eq(long[1].len, 9, 'longest length in characters')
eq(#long, 2, 'longest capped by count')

-- reports
local md = ST.markdown({
    title = 'T', date = 'D', resource = 'R', version = '1', server = { framework = 'none' },
    results = { { label = 'a|b', status = 'pass' }, { label = 'line\nbreak', status = 'no', note = 'n' } },
    timings = { { label = 'frame', n = 2, avg = 1.5, p95 = 2, max = 2 } },
    notes = { 'hello' },
})
eq(md:find('Result: FAIL (1 passed, 1 failed, 0 skipped of 2)', 1, true) ~= nil, true, 'md summary')
eq(md:find('| 1 | a/b | PASS |', 1, true) ~= nil, true, 'md pipe escaped')
eq(md:find('line break', 1, true) ~= nil, true, 'md newline flattened')
eq(md:find('| frame | 2 | 1.500 ms | 2.000 ms | 2.000 ms |', 1, true) ~= nil, true, 'md timing row')
eq(md:find('| framework | none |', 1, true) ~= nil, true, 'md server row')
local lines = ST.consoleLines('X', r.list)
eq(#lines, 7, 'console lines')
eq(lines[1]:find('FAIL', 1, true) ~= nil, true, 'console summary')
local chat = ST.chatLines('X', r.list, 1)
eq(chat[2]:find('^  FAIL three: why') ~= nil, true, 'chat shows the first fail')
eq(chat[3]:find('1 more', 1, true) ~= nil, true, 'chat folds the rest')
eq(#ST.chatLines('X', { { label = 'a', status = 'pass' } }), 1, 'chat only summary when all pass')

if failed > 0 then
    io.write(('selftest_spec: %d failed\n'):format(failed))
    os.exit(1)
end
print('selftest_spec: all passed')
