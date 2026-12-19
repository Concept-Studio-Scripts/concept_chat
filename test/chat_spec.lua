-- lua test/chat_spec.lua (run from the resource root)
-- server/main.lua with the FiveM functions stubbed: player messages, message hooks (update, cancel,
-- routing), modes with ACE checks, the chatMessage event and CancelEvent, names, the rate limit.

local failed = 0
local function eq(got, want, what)
    if got ~= want then
        failed = failed + 1
        io.write(('FAIL %s: got %s, want %s\n'):format(what, tostring(got), tostring(want)))
    end
end

-- the stubbed server -------------------------------------------------------------------

local now = 0
local handlers, netHandlers, commands, exported = {}, {}, {}, {}
local sent = {}          -- { target, event, payload }
local canceled = false
local aces = { [2] = { ['chat.staff'] = true } }

function GetGameTimer() return now end
function GetPlayers() return { '1', '2', '3' } end
function GetPlayerName(id) return ({ [1] = 'Kristof', [2] = 'Mod', [3] = 'Mike' })[id] end
function GetPlayerIdentifierByType() return nil end
function IsPlayerAceAllowed(id, ace) return aces[id] and aces[id][ace] or (ace:find('^command%.') ~= nil) end
function GetResourceState() return 'missing' end
function GetResourceMetadata() return nil end
function GetInvokingResource() return 'other_script' end
function GetRegisteredCommands() return {} end
function RegisterNetEvent(name, fn) netHandlers[name] = fn end
function AddEventHandler(name, fn) handlers[name] = handlers[name] or {} table.insert(handlers[name], fn) end
function RegisterCommand(name, fn) commands[name] = fn end
function TriggerClientEvent(name, target, payload) sent[#sent + 1] = { target = target, event = name, payload = payload } end
function TriggerEvent(name, ...)
    canceled = false
    for _, fn in ipairs(handlers[name] or {}) do fn(...) end
end
function CancelEvent() canceled = true end
function WasEventCanceled() return canceled end
function SetTimeout() end
function CreateThread(fn) fn() end
function exports(name, fn) exported[name] = fn end
function print() end
function Wait() end
RegisterCommand = RegisterCommand or function() end
GetResourceMetadata = GetResourceMetadata or function() return '1.0.0' end
GetResourceState = GetResourceState or function() return 'missing' end

function GetCurrentResourceName() return 'chat' end
Config = { CooldownMs = 600, Names = 'player', NameFormat = '{name}',
    Commands = { me = { enabled = true, scope = 'local', distance = 20.0 } } }
-- players 1 and 2 stand together, 3 stands at the same spot in another routing bucket
local position = {}
position.__sub = function(a, b) return setmetatable({ x = a.x - b.x }, position) end
position.__len = function(v) return math.abs(v.x) end
function GetPlayerPed(id) return id end
function GetEntityCoords(ped) return setmetatable({ x = ({ 0, 5, 0 })[ped] }, position) end
function GetPlayerRoutingBucket(id) return id == 3 and 7 or 0 end
dofile('shared/util.lua')
dofile('shared/log.lua')
CC.Text = { anonymous = 'Anonymous', unknownCommand = 'Unknown command' }
dofile('server/main.lua')

local function say(src, text, mode)
    source = src
    sent = {}
    now = now + 1000
    netHandlers['_chat:messageEntered']('ignored', { 1, 2, 3 }, text, mode)
    return sent
end

-- a plain message goes to everyone, with the server's name, not the client's
local out = say(1, 'hello')
eq(#out, 1, 'one broadcast')
eq(out[1].event, 'chat:addMessage', 'sent as chat:addMessage')
eq(out[1].target, -1, 'to everyone')
eq(out[1].payload.args[1], 'Kristof', 'author from the server')
eq(out[1].payload.args[2], 'hello', 'text')
eq(out[1].payload.player, true, 'player message, the page colours the name tag')

-- commands and control characters
eq(#say(1, '/kill'), 0, 'a command is not a message')
eq(say(1, 'a\nb')[1].payload.args[2], 'a b', 'line breaks removed')

-- rate limit
source = 3
sent = {}
netHandlers['_chat:messageEntered'](nil, nil, 'one', nil)
netHandlers['_chat:messageEntered'](nil, nil, 'two', nil)
eq(#sent, 1, 'second message within the cooldown is dropped')

-- /me reaches the players nearby, not the ones in another routing bucket
now = now + 1000
sent = {}
commands.me(1, {}, 'me waves')
eq(#sent, 2, '/me goes to the two players in this bucket')
eq(sent[1].target, 1, '/me to the player')
eq(sent[2].target, 2, '/me to the one nearby')

-- chatMessage event: other scripts see it and can cancel it
local seen
AddEventHandler('chatMessage', function(src, author, text)
    seen = { src = src, author = author, text = text }
    if text == 'secret' then CancelEvent() end
end)
say(1, 'visible')
eq(seen.author, 'Kristof', 'chatMessage author')
eq(seen.text, 'visible', 'chatMessage text')
eq(#say(1, 'secret'), 0, 'CancelEvent stops the broadcast')

-- hooks: change the message, route it, cancel it
exported.registerMessageHook(function(src, msg, ref)
    if msg.args[2] == 'drop me' then return ref.cancel() end
    if msg.args[2] == 'staff only' then ref.setSeObject('chat.staff') end
    if msg.args[2] == 'to two' then ref.setRouting(2) end
    ref.updateMessage({ color = { 1, 2, 3 }, template = '<b>{}</b>', params = { tag = 'X' } })
end)
out = say(1, 'hooked')
eq(out[1].payload.color[1], 1, 'hook changed the colour')
eq(out[1].payload.template, '<b>@default</b>', 'hook wrapped the default template')
eq(out[1].payload.params.tag, 'X', 'hook added params')
eq(#say(1, 'drop me'), 0, 'hook cancel')
out = say(1, 'staff only')
eq(#out, 1, 'routed to the one staff player')
eq(out[1].target, 2, 'staff player id')
eq(say(1, 'to two')[1].target, 2, 'setRouting')

-- a hook that errors does not stop the chat
exported.registerMessageHook(function() error('boom') end)
eq(#say(1, 'still works'), 1, 'broken hook is skipped')

-- modes: ACE checked, the callback runs, players get chat:addMode
sent = {}
local modeCalls = 0
exported.registerMode({ name = 'staff', displayName = 'Staff', color = '#e11d48', seObject = 'chat.staff',
    cb = function(src, msg, ref) modeCalls = modeCalls + 1 ref.setSeObject('chat.staff') end })
eq(#sent, 1, 'addMode only to players allowed')
eq(sent[1].target, 2, 'addMode to the staff player')
eq(#say(1, 'in staff mode', 'staff'), 0, 'player without the ACE cannot use the mode')
out = say(2, 'staff talk', 'staff')
eq(modeCalls, 1, 'mode callback ran')
eq(out[1].payload.mode, 'staff', 'message keeps its mode')
sent = {}
exported.unregisterMode('staff')
eq(sent[1].event, 'chat:removeMode', 'removeMode sent')

-- a stopped resource takes its hooks and modes along
exported.registerMode({ name = 'gone', displayName = 'Gone' })
for _, fn in ipairs(handlers.onResourceStop) do fn('other_script') end
eq(#say(1, 'drop me'), 1, 'hooks of a stopped resource are gone')

-- chat:init sends the modes and the commands
sent = {}
exported.registerMode({ name = 'ooc', displayName = 'OOC' }, 'mine')
sent = {}
source = 1
netHandlers['chat:init']()
eq(sent[1].event, 'chat:addMode', 'init sends modes')
local initEvents = {}
for _, m in ipairs(sent) do initEvents[m.event] = m end
eq(initEvents['chat:addSuggestions'] ~= nil, true, 'init sends suggestions')
eq(initEvents['concept_chat:players'] ~= nil, true, 'init sends the online players')

-- exports.addMessage(target, message) and addMessage(message)
sent = {}
exported.addMessage(3, { args = { 'hi' } })
exported.addMessage({ args = { 'all' } })
eq(sent[1].target, 3, 'addMessage to one player')
eq(sent[2].target, -1, 'addMessage with only a message goes to everyone')

if failed > 0 then
    io.write(failed .. ' failed\n')
    os.exit(1)
end
io.write('chat_spec: all passed\n')
