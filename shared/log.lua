-- Console output. Errors and warnings always print, info and debug lines only with Config.Debug.
--   CC.Log.warn('no menu with id "%s"', id)

CC = CC or {}

local NAME = GetCurrentResourceName and GetCurrentResourceName() or 'concept_chat'
local COLOUR = { error = '^1', warn = '^3', info = '^5', debug = '^7' }

local function out(level, msg, ...)
    msg = tostring(msg)
    if select('#', ...) > 0 then
        local ok, s = pcall(string.format, msg, ...)
        if ok then msg = s end
    end
    print(('%s[%s] %s^0'):format(COLOUR[level] or '', NAME, msg))
end

local function debugOn() return Config and Config.Debug == true end

CC.Log = {
    error = function(...) out('error', ...) end,
    warn = function(...) out('warn', ...) end,
    info = function(...) if debugOn() then out('info', ...) end end,
    debug = function(...) if debugOn() then out('debug', ...) end end,
    -- one line that shows even with debug off (the startup line)
    always = function(...) out('info', ...) end,
}

return CC.Log