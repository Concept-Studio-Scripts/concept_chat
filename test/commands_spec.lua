-- lua test/commands_spec.lua (run from the resource root)
-- How far /me, /do, /ooc and /looc reach: scope 'global' / 'local', or the older distance number.

CC = {}
dofile('shared/util.lua')

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        io.write(('FAIL %s: got %s, want %s\n'):format(what, tostring(got), tostring(want)))
    end
end

eq(CC.CommandReach({ scope = 'global', distance = 20.0 }), 0, 'global ignores the distance')
eq(CC.CommandReach({ scope = 'local', distance = 15.0 }), 15.0, 'local uses the distance')
eq(CC.CommandReach({ scope = 'local' }), 20.0, 'local without a distance: 20 m')
eq(CC.CommandReach({ scope = 'local', distance = 0 }), 20.0, 'local with distance 0 is still local')
eq(CC.CommandReach({ distance = 0 }), 0, 'no scope, distance 0: everyone (as before)')
eq(CC.CommandReach({ distance = 20.0 }), 20.0, 'no scope, a distance: local (as before)')
eq(CC.CommandReach(nil), 0, 'no entry: everyone')

if failed > 0 then
    io.write(failed .. ' failed\n')
    os.exit(1)
end
print('commands_spec: all passed')
