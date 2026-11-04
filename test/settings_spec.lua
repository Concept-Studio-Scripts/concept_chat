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
eq(#d.tabList, 3, 'all tabs by default')
eq(CC.DefaultSettings({ Style = 'odd' }).style, 'classic', 'bad config style')

local m = CC.MergeSettings(d, nil, { style = 'neon' }, { rows = 6 })
eq(m.style, 'neon', 'later layer wins')
eq(m.rows, 6, 'last layer')
eq(m.mode, 'always', 'earlier layer stays')
eq(d.style, 'glass', 'merge leaves the layers alone')

eq(CC.SameSettings(d, CC.MergeSettings(d)), true, 'a copy is the same')
eq(CC.SameSettings(d, m), false, 'changed is not the same')
eq(CC.SameSettings({ tabList = { 'all' } }, { tabList = { 'all', 'ic' } }), false, 'tab lists differ')

-- the old mode and style keys only fill what the new settings lack
local g = CC.MigrateLegacy(nil, 'always', 'neon')
eq(g.mode, 'always', 'legacy mode into empty settings')
eq(g.style, 'neon', 'legacy style into empty settings')
g = CC.MigrateLegacy({ style = 'classic', rows = 16 }, 'hidden', 'minimal')
eq(g.style, 'classic', 'a saved style wins over the legacy one')
eq(g.mode, 'hidden', 'legacy mode fills the gap')
eq(g.rows, 16, 'other settings stay')
eq(CC.MigrateLegacy(nil, 'nope', nil), nil, 'nothing valid gives nil')
if failed > 0 then
    io.write(failed .. ' failed\n')
    os.exit(1)
end
print('settings_spec: ok')
