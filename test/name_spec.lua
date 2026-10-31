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

-- text: locale, fallback to English, overrides win
local L = { en = { say = 'SAY', modes = { fade = 'Fade' } }, hu = { say = 'MOND' } }
local txt = CC.ResolveText(L, 'hu', { modes = { fade = 'Halvanyul' } })
eq(txt.say, 'MOND', 'locale text')
eq(txt.modes.fade, 'Halvanyul', 'override wins')
txt = CC.ResolveText(L, 'xx', nil)
eq(txt.say, 'SAY', 'unknown locale is English')
eq(CC.CleanText('  a\nb  '), 'a b', 'clean text')
eq(CC.CleanText('   '), nil, 'empty text')

if failed > 0 then print(failed .. ' failed') os.exit(1) end
print('name_spec ok')
