-- Chat settings for /editchat: what a player or an admin may change, and how the layers merge.
-- Pure Lua, no natives, so test/settings_spec.lua can load it.

CC = CC or {}

CC.TAB_NAMES = { 'all', 'ic', 'ooc' }
-- how the box you type in looks: classic is the slanted tag in a framed bar, as it always was
CC.INPUTS = { classic = true, slim = true, pill = true }
CC.THEMES = { default = true, midnight = true, light = true }
-- the chat's own colours, '#rrggbb'. textColor may also be '' (the theme's text colour)
CC.COLOR_KEYS = { 'accent', 'nameColor', 'cmdColor', 'textColor' }

local RANGES = {
    scale = { 0.6, 1.6 },
    fade = { 2, 60 },
    rows = { 4, 20 },
    width = { 360, 800 },
    opacity = { 0, 100 }, -- percent of each style's own background
}

local function num(v, key)
    v = tonumber(v)
    if not v or v ~= v then return nil end
    local r = RANGES[key]
    return math.min(r[2], math.max(r[1], v))
end

--- '#abc' or '#aabbcc' as '#aabbcc' in lower case, nil for anything else
local function hex(v)
    if type(v) ~= 'string' then return nil end
    v = v:lower()
    if v:match('^#%x%x%x$') then
        v = '#' .. v:sub(2, 2):rep(2) .. v:sub(3, 3):rep(2) .. v:sub(4, 4):rep(2)
    end
    return v:match('^#%x%x%x%x%x%x$') and v or nil
end

--- Only the keys and values the chat knows; anything else is dropped. Returns a new table.
function CC.CleanSettings(t)
    local out = {}
    if type(t) ~= 'table' then return out end
    if CC.STYLES[t.style] then out.style = t.style end
    if CC.MODES[t.mode] then out.mode = t.mode end
    if CC.POSITIONS[t.position] then out.position = t.position end
    if CC.INPUTS[t.input] then out.input = t.input end
    if CC.THEMES[t.theme] then out.theme = t.theme end
    for _, key in ipairs(CC.COLOR_KEYS) do out[key] = hex(t[key]) end
    if t.textColor == '' then out.textColor = '' end
    if type(t.tabs) == 'boolean' then out.tabs = t.tabs end
    if type(t.tabsMouse) == 'boolean' then out.tabsMouse = t.tabsMouse end
    if type(t.tabList) == 'table' then
        local want, list = {}, {}
        for _, v in pairs(t.tabList) do want[v] = true end
        for _, name in ipairs(CC.TAB_NAMES) do
            if want[name] then list[#list + 1] = name end
        end
        if #list > 0 then out.tabList = list end
    end
    for key in pairs(RANGES) do
        local v = num(t[key], key)
        if v then out[key] = key == 'scale' and math.floor(v * 100 + 0.5) / 100 or math.floor(v + 0.5) end
    end
    return out
end

--- The settings config.lua gives, before /editchat.
function CC.DefaultSettings(cfg)
    local tabs = type(cfg.Tabs) == 'table' and cfg.Tabs or {}
    return CC.CleanSettings({
        style = CC.STYLES[cfg.Style] and cfg.Style or 'classic',
        mode = CC.MODES[cfg.Mode] and cfg.Mode or 'fade',
        position = CC.POSITIONS[cfg.Position] and cfg.Position or 'top-left',
        input = CC.INPUTS[cfg.Input] and cfg.Input or 'classic',
        theme = CC.THEMES[cfg.Theme] and cfg.Theme or 'default',
        accent = hex(cfg.Accent) or '#0055c4',
        nameColor = hex(cfg.NameColor) or '#0055c4',
        cmdColor = hex(cfg.CommandColor) or '#ffbe1e',
        textColor = hex(cfg.TextColor) or '',
        opacity = cfg.Opacity or 100,
        tabs = tabs.enabled == true,
        tabsMouse = tabs.mouse == true,
        tabList = CC.TAB_NAMES,
        scale = 1.0,
        fade = cfg.FadeSeconds or 9,
        rows = 11,
        width = 540,
    })
end

--- Later layers win, key by key. nil layers are skipped.
function CC.MergeSettings(...)
    local out = {}
    for i = 1, select('#', ...) do
        local layer = select(i, ...)
        if type(layer) == 'table' then
            for k, v in pairs(layer) do out[k] = v end
        end
    end
    return out
end

local function same(a, b)
    if type(a) == 'table' and type(b) == 'table' then
        if #a ~= #b then return false end
        for i = 1, #a do if a[i] ~= b[i] then return false end end
        return true
    end
    return a == b
end

--- true when both settings show the chat the same way.
function CC.SameSettings(a, b)
    for k in pairs(CC.MergeSettings(a, b)) do
        if not same(a[k], b[k]) then return false end
    end
    return true
end
