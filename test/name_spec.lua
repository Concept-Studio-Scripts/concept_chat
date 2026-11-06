-- lua test/name_spec.lua (run from the resource root)
dofile('shared/util.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        print(('FAIL %s: got %s, want %s'):format(what, tostring(got), tostring(want)))
    end
end

-- chat names
local parts = { id = 12, player = 'Kristof', rp = 'John Doe', steam = '110000100000001' }
eq(CC.ChatName(parts, { names = 'character' }), 'John Doe', 'character name')
eq(CC.ChatName(parts, { names = 'player' }), 'Kristof', 'player name')
eq(CC.ChatName(parts, { names = 'both' }), 'John Doe (Kristof)', 'both names')
eq(CC.ChatName(parts, { names = 'id' }), '#12', 'id name')
eq(CC.ChatName(parts, { names = 'anonymous', anonymous = 'Stranger' }), 'Stranger', 'anonymous word')
eq(CC.ChatName(parts, { names = 'nope' }), 'John Doe', 'unknown mode is character')
eq(CC.ChatName({ id = 4, player = '' }, { names = 'player', fallback = {} }), '#4', 'empty name falls back to the id')
local noRp = { id = 3, player = 'Mike' }
eq(CC.ChatName(noRp, { names = 'character' }), 'Mike', 'no character falls back to the player name')
eq(CC.ChatName(noRp, { names = 'character', fallback = { 'id' } }), '#3', 'fallback order')
eq(CC.ChatName({ id = 4 }, { names = 'character', fallback = {} }), '#4', 'nothing at all gives the id')
eq(CC.ChatName(noRp, { names = 'both' }), 'Mike', 'both without a character falls back')
eq(CC.ChatName(parts, { names = 'character', format = '[{id}] {name}' }), '[12] John Doe', 'name format')
eq(CC.ChatName(parts, { names = 'player', format = '{name} | {steam}' }), 'Kristof | 110000100000001', 'steam in the format')
eq(CC.ChatName(parts, { format = '{name} {nope}' }), 'John Doe ', 'unknown placeholder is empty')
eq(CC.ChatName({ id = 1, player = 'A\nB%' }, { names = 'player' }), 'A B%', 'no line breaks, % kept')
eq(#CC.ChatName({ id = 1, player = string.rep('x', 100) }, { names = 'player' }), 64, 'names stay short')

-- suggestions from Config.Suggestions
local described = { ['/fhfake'] = { help = 'Counterfeit places', params = { { name = 'spot', options = { 'dealer', 'fence' } }, 'junk' } } }
local sg = CC.SuggestionFor('fhfake', described)
eq(sg.name, '/fhfake', 'suggestion name')
eq(sg.help, 'Counterfeit places', 'suggestion help')
eq(#sg.params, 1, 'bad params are dropped')
eq(sg.params[1].options[2], 'fence', 'options pass through')
eq(sg.auto, true, 'list entries are marked auto')
eq(CC.SuggestionFor('other', described).help, nil, 'undescribed command has no help')
eq(CC.SuggestionFor('fhfake', { fhfake = { help = 'no slash' } }).help, 'no slash', 'key without the slash')

local filled = CC.FillSuggestion({ name = '/fhfake', help = 'Own help', params = { { name = 'spot', help = 'own' } } }, described)
eq(filled.help, 'Own help', 'the script keeps its help')
eq(filled.params[1].help, 'own', 'the script keeps its argument help')
eq(filled.params[1].options[1], 'dealer', 'config fills the values')
eq(CC.FillSuggestion({ name = '/fhfake' }, described).params[1].name, 'spot', 'config fills missing arguments')
eq(CC.FillSuggestion({ name = '/x', help = 'h' }, described).help, 'h', 'undescribed command is untouched')

-- text: locale, fallback to English, overrides win
local L = { en = { say = 'SAY', modes = { fade = 'Fade' } }, hu = { say = 'MOND' } }
local txt = CC.ResolveText(L, 'hu', { modes = { fade = 'Halvanyul' } })
eq(txt.say, 'MOND', 'locale text')
eq(txt.modes.fade, 'Halvanyul', 'override wins')
txt = CC.ResolveText(L, 'xx', nil)
eq(txt.say, 'SAY', 'unknown locale is English')
eq(CC.CleanText('  a\nb  '), 'a b', 'clean text')
eq(CC.CleanText('   '), nil, 'empty text')

-- every locale has exactly the keys English has
local function keys(t, prefix, out)
    for k, v in pairs(t) do
        local key = prefix .. k
        if type(v) == 'table' then keys(v, key .. '.', out) else out[key] = true end
    end
    return out
end
local codes = { 'en', 'hu', 'de', 'es', 'fr', 'it', 'pl', 'pt' }
for _, code in ipairs(codes) do dofile('locales/' .. code .. '.lua') end
local en = keys(CC.Locales.en, '', {})
for _, code in ipairs(codes) do
    local have = keys(CC.Locales[code], '', {})
    for k in pairs(en) do eq(have[k], true, code .. ' has ' .. k) end
    for k in pairs(have) do eq(en[k], true, code .. ' has no extra key ' .. k) end
end

-- unicode: names and messages are cut on characters and stay valid UTF-8
local MIXED = 'Árvíztűrő tükörfúrógép ő ű ñ ß ł ş Привет Γειά مرحبا שלום 你好世界 สวัสดี '
    .. '👍 👨‍👩‍👧 e\204\129 <b>x</b> & "q" ' .. ('a'):rep(300)
local function valid(s) if utf8 then return utf8.len(s) ~= nil end return true end
local nm = CC.ChatName({ id = 1, player = MIXED }, { names = 'player', format = '[{id}] {name}' })
eq(valid(nm), true, 'mixed name is valid utf8')
eq(CC.Len(nm), 64, 'name is 64 characters')
local msg = CC.CleanText(MIXED .. MIXED)
eq(valid(msg), true, 'mixed message is valid utf8')
eq(CC.Len(msg), 256, 'message is 256 characters')
eq(CC.CleanText(('ő'):rep(300)), ('ő'):rep(256), 'accents count as one')
for max = 1, 120 do
    local c = CC.Cut(MIXED, max)
    eq(valid(c) and CC.Len(c) <= max and MIXED:sub(1, #c) == c, true, 'cut at ' .. max)
end
eq(CC.Cut('a\255b', 5), 'a\239\191\189b', 'broken byte replaced')

if failed > 0 then print(failed .. ' failed') os.exit(1) end
print('name_spec ok')
