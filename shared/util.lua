-- Pure helpers for client and server. No natives here, so test/name_spec.lua can load this file.

CC = CC or {}

CC.MODES = { fade = true, always = true, hidden = true }
CC.STYLES = { classic = true, glass = true, depth = true, neon = true, minimal = true }
CC.POSITIONS = { ['top-left'] = true, ['middle-left'] = true, ['bottom-left'] = true }

-- Cut a string to at most max characters (not bytes), never inside a UTF-8 sequence.
-- Broken bytes become U+FFFD, so the result is always valid UTF-8. Pure Lua, no utf8 lib needed.
local REPL = '\239\191\189'

local function seqLen(s, i, n)
    local c = s:byte(i)
    local len, lo, hi = 1, 0x80, 0xBF
    if c < 0x80 then return 1
    elseif c >= 0xC2 and c <= 0xDF then len = 2
    elseif c >= 0xE0 and c <= 0xEF then
        len = 3
        if c == 0xE0 then lo = 0xA0 elseif c == 0xED then hi = 0x9F end
    elseif c >= 0xF0 and c <= 0xF4 then
        len = 4
        if c == 0xF0 then lo = 0x90 elseif c == 0xF4 then hi = 0x8F end
    else return nil end
    if i + len - 1 > n then return nil end
    local b = s:byte(i + 1)
    if b < lo or b > hi then return nil end
    for k = i + 2, i + len - 1 do
        b = s:byte(k)
        if b < 0x80 or b > 0xBF then return nil end
    end
    return len
end

---@param s any
---@param max integer characters
---@param ellipsis? boolean add "…" when something was cut
---@return string
function CC.Cut(s, max, ellipsis)
    s = tostring(s)
    local n = #s
    -- bytes past 4 per character can never be kept, so skip them up front
    if n > max * 4 + 4 then s = s:sub(1, max * 4 + 4); n = #s end
    local out, count, i = {}, 0, 1
    local limit = (ellipsis and max > 1) and max - 1 or max
    local keepEnd
    while i <= n do
        if count == limit and not keepEnd then keepEnd = #out end
        if count == max then break end
        local len = seqLen(s, i, n)
        out[#out + 1] = len and s:sub(i, i + len - 1) or REPL
        i = i + (len or 1)
        count = count + 1
    end
    if i > n then return table.concat(out) end
    if ellipsis and max > 1 then return table.concat(out, '', 1, keepEnd or #out) .. '\226\128\166' end
    return table.concat(out)
end

--- Number of characters in a string (broken bytes count as one each).
function CC.Len(s)
    s = tostring(s)
    local n, i, count = #s, 1, 0
    while i <= n do
        i = i + (seqLen(s, i, n) or 1)
        count = count + 1
    end
    return count
end

local NAME_MODES = { character = true, player = true, both = true, id = true, anonymous = true }

--- The name a chat message shows.
---@param parts table { id, player, rp, steam } (rp is nil when there is no character)
---@param opts table|nil { names, fallback, format, anonymous }
---@return string
function CC.ChatName(parts, opts)
    opts = type(opts) == 'table' and opts or {}
    local mode = NAME_MODES[opts.names] and opts.names or 'character'
    local id = tostring(parts.id or '')
    local name
    if mode == 'character' then name = parts.rp
    elseif mode == 'player' then name = parts.player
    elseif mode == 'both' then name = parts.rp and parts.player and ('%s (%s)'):format(parts.rp, parts.player) or nil
    elseif mode == 'id' then name = '#' .. id
    else name = opts.anonymous or 'Anonymous' end
    if not name or name == '' then
        local order = type(opts.fallback) == 'table' and opts.fallback or { 'rp', 'player' }
        for i = 1, #order do
            local v = order[i] == 'id' and ('#' .. id) or parts[order[i]]
            if type(v) == 'string' and v ~= '' then name = v break end
        end
        if not name or name == '' then name = '#' .. id end
    end
    local format = type(opts.format) == 'string' and opts.format ~= '' and opts.format or '{name}'
    local out = format:gsub('{(%a+)}', function(key)
        if key == 'name' then return name end
        local v = parts[key]
        return v ~= nil and tostring(v) or ''
    end)
    -- no line breaks in names, and keep them short
    return CC.Cut((out:gsub('[%c]', ' ')), 64)
end

local function merge(base, top)
    local out = {}
    if type(base) == 'table' then for k, v in pairs(base) do out[k] = v end end
    if type(top) == 'table' then
        for k, v in pairs(top) do
            if type(v) == 'table' and type(out[k]) == 'table' then out[k] = merge(out[k], v)
            elseif type(v) == 'string' or type(v) == 'table' then out[k] = v end
        end
    end
    return out
end

--- English, then the chosen language, then Config.Text.
function CC.ResolveText(locales, lang, overrides)
    locales = type(locales) == 'table' and locales or {}
    return merge(merge(locales.en, locales[lang]), overrides)
end

--- The suggestion for one registered command: its name, plus help and arguments from Config.Suggestions when the
--- server owner described it there ('/name' or 'name' as the key). params keep name, help and options only.
---@param name string the command without the slash
---@param described table|nil Config.Suggestions
function CC.SuggestionFor(name, described)
    local s = { name = '/' .. name, auto = true }   -- (auto: from the command list, a script's own suggestion wins)
    local d = type(described) == 'table' and (described['/' .. name] or described[name]) or nil
    if type(d) ~= 'table' then return s end
    if type(d.help) == 'string' then s.help = CC.Cut(d.help, 200) end
    if type(d.params) == 'table' then
        s.params = {}
        for i = 1, math.min(#d.params, 12) do
            local p = d.params[i]
            if type(p) == 'table' and type(p.name) == 'string' then
                s.params[#s.params + 1] = {
                    name = CC.Cut(p.name, 64),
                    help = type(p.help) == 'string' and CC.Cut(p.help, 200) or nil,
                    options = type(p.options) == 'table' and p.options or nil,
                }
            end
        end
    end
    return s
end

--- A script's own suggestion keeps what it says; Config.Suggestions only fills what it leaves out:
--- the help, missing arguments, and the values (options) of an argument that has none.
---@param s table { name, help, params }
---@param described table|nil Config.Suggestions
function CC.FillSuggestion(s, described)
    if type(s) ~= 'table' or type(s.name) ~= 'string' then return s end
    local d = CC.SuggestionFor((s.name:gsub('^/', '')), described)
    if (s.help == nil or s.help == '') and d.help then s.help = d.help end
    if d.params then
        if type(s.params) ~= 'table' or #s.params == 0 then
            s.params = d.params
        else
            for i, p in ipairs(s.params) do
                local dp = d.params[i]
                if type(p) == 'table' and dp then
                    if p.options == nil then p.options = dp.options end
                    if (p.help == nil or p.help == '') and dp.help then p.help = dp.help end
                end
            end
        end
    end
    return s
end

--- Trim, drop control characters, cap at 256 characters. nil when nothing is left.
function CC.CleanText(text)
    if type(text) ~= 'string' then return nil end
    text = CC.Cut((text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '')), 256)
    return text ~= '' and text or nil
end

--- How far an optional command (Config.Commands entry) reaches: 0 = every player, otherwise metres.
--- scope 'global' or 'local' says it plainly; without a scope the old distance number decides.
function CC.CommandReach(c)
    if type(c) ~= 'table' then return 0 end
    local distance = tonumber(c.distance)
    if c.scope == 'global' then return 0 end
    if c.scope == 'local' then return (distance and distance > 0) and distance or 20.0 end
    return (distance and distance > 0) and distance or 0
end
