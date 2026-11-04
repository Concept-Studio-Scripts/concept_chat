-- lua test/settings_spec.lua (run from the resource root)
-- shared/settings.lua: cleaning what the editor or a json file sends, the defaults from config.lua, merging layers.

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        io.write(('FAIL %s: got %s, want %s\n'):format(what, tostring(got), tostring(want)))
    end
end

dofile('shared/util.lua')
dofile('shared/settings.lua')

local c = CC.CleanSettings({ style = 'neon', mode = 'nope', position = 'middle-left', tabs = 'yes', tabsMouse = true,
    tabList = { 'ooc', 'all', 'x' }, scale = 9, fade = 0.4, rows = '12', width = 555, extra = 1 })
eq(c.style, 'neon', 'style kept')
eq(c.mode, nil, 'bad mode dropped')
eq(c.position, 'middle-left', 'position kept')
eq(c.tabs, nil, 'tabs must be a boolean')
eq(c.tabsMouse, true, 'tabsMouse kept')
eq(table.concat(c.tabList, ','), 'all,ooc', 'tab list in order, unknown dropped')
eq(c.scale, 1.6, 'scale capped')
eq(c.fade, 2, 'fade raised to the minimum')
eq(c.rows, 12, 'rows from a string')
eq(c.width, 555, 'width kept')
eq(c.extra, nil, 'unknown key dropped')
eq(next(CC.CleanSettings('x')), nil, 'not a table')
local o = CC.CleanSettings({ input = 'pill', opacity = -5 })
eq(o.input, 'pill', 'input design kept')
eq(o.opacity, 0, 'opacity raised to the minimum')
eq(CC.CleanSettings({ opacity = 0 }).opacity, 0, 'opacity 0 kept (no background)')
eq(CC.DefaultSettings({ Opacity = 0 }).opacity, 0, 'Config.Opacity 0')
eq(CC.CleanSettings({ input = 'round', opacity = '55.4' }).input, nil, 'unknown input dropped')
eq(CC.CleanSettings({ opacity = '55.4' }).opacity, 55, 'opacity from a string, rounded')
eq(CC.CleanSettings({ tabList = { 'x' } }).tabList, nil, 'empty tab list dropped')

local d = CC.DefaultSettings({ Style = 'glass', Mode = 'always', Position = 'bottom-left', FadeSeconds = 15, Tabs = { enabled = true } })
eq(d.style, 'glass', 'default style')
eq(d.mode, 'always', 'default mode')
eq(d.position, 'bottom-left', 'default position')
eq(d.tabs, true, 'default tabs')
eq(d.tabsMouse, false, 'default tab mouse')
eq(d.fade, 15, 'default fade')
eq(d.rows, 11, 'default rows')
eq(d.width, 540, 'default width')
eq(d.input, 'classic', 'default input design')
eq(d.opacity, 100, 'default opacity keeps the styles as designed')
local d2 = CC.DefaultSettings({ Input = 'slim', Opacity = 40 })
eq(d2.input, 'slim', 'Config.Input')
eq(d2.opacity, 40, 'Config.Opacity')
eq(CC.DefaultSettings({ Input = 'x', Opacity = 900 }).input, 'classic', 'bad Config.Input falls back')
eq(CC.DefaultSettings({ Opacity = 900 }).opacity, 100, 'Config.Opacity capped')
eq(#d.tabList, 3, 'all tabs by default')
eq(CC.DefaultSettings({ Style = 'odd' }).style, 'classic', 'bad config style')

local k = CC.CleanSettings({ theme = 'light', accent = '#ABC', nameColor = 'red', cmdColor = '#ffbe1e', textColor = '' })
eq(k.theme, 'light', 'theme kept')
eq(k.accent, '#aabbcc', 'short hex grows, lower case')
eq(k.nameColor, nil, 'not a hex code')
eq(k.textColor, '', 'empty text colour = the theme\'s')
eq(CC.CleanSettings({ theme = 'pink' }).theme, nil, 'unknown theme dropped')
local look = CC.DefaultSettings({ Theme = 'midnight', Accent = '#112233', TextColor = '#fff' })
eq(look.theme, 'midnight', 'Config.Theme')
eq(look.accent, '#112233', 'Config.Accent')
eq(look.nameColor, '#0055c4', 'default name tag')
eq(look.cmdColor, '#ffbe1e', 'default CMD tag')
eq(look.textColor, '#ffffff', 'Config.TextColor')
eq(d.textColor, '', 'theme text by default')

local m = CC.MergeSettings(d, nil, { style = 'neon' }, { rows = 6 })
eq(m.style, 'neon', 'later layer wins')
eq(m.rows, 6, 'last layer')
eq(m.mode, 'always', 'earlier layer stays')
eq(d.style, 'glass', 'merge leaves the layers alone')

eq(CC.SameSettings(d, CC.MergeSettings(d)), true, 'a copy is the same')
eq(CC.SameSettings(d, m), false, 'changed is not the same')
eq(CC.SameSettings({ tabList = { 'all' } }, { tabList = { 'all', 'ic' } }), false, 'tab lists differ')

if failed > 0 then
    io.write(failed .. ' failed\n')
    os.exit(1)
end
print('settings_spec: ok')
