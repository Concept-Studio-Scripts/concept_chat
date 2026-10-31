-- Pure helpers for client and server. No natives here, so test/name_spec.lua can load this file.

CC = CC or {}

CC.MODES = { fade = true, always = true, hidden = true }
CC.POSITIONS = { ['top-left'] = true, ['middle-left'] = true, ['bottom-left'] = true }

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
        name = name or ('#' .. id)
    end
    local format = type(opts.format) == 'string' and opts.format ~= '' and opts.format or '{name}'
    local out = format:gsub('{(%a+)}', function(key)
        if key == 'name' then return name end
        local v = parts[key]
        return v ~= nil and tostring(v) or ''
    end)
    -- no line breaks in names, and keep them short
    return (out:gsub('[%c]', ' '):sub(1, 64))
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

--- Trim, drop control characters, cap at 256. nil when nothing is left.
function CC.CleanText(text)
    if type(text) ~= 'string' then return nil end
    text = text:gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', ''):sub(1, 256)
    return text ~= '' and text or nil
end
