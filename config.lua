-- concept_chat settings. Most servers only touch the first block. Everything else works as it is.

Config = {}

-- the basics

-- Language: en | hu | de | fr | es | it | pl | pt (files in locales/). en and hu are checked, the rest are not yet reviewed by native speakers.
Config.Locale = 'en'

-- The name on a player's messages, always built on the server:
--   'character' the RP name (ox_core, QBCore, Qbox or ESX, through concept_bridge)
--   'player'    the FiveM name          'both'       "John Doe (Kristof)"
--   'id'        "#12"                   'anonymous'  one word for everybody (from the language file)
Config.Names = 'character'

-- Look: the chat's own theme and colours, apart from concept_ui's /editui. Players and admins change them
-- in /editchat too. Colours are '#rrggbb'. Names and values: docs/THEMES.md
Config.Theme = 'default'               -- default | midnight | light
Config.Accent = '#0055c4'              -- main colour: bars, tags, the neon line
Config.NameColor = '#0055c4'           -- name tag on player messages
Config.CommandColor = '#ffbe1e'        -- the CMD tag while typing a /command
Config.TextColor = ''                  -- message text, '' = the theme's
Config.Scale = 1.0

-- How the message list looks, on top of the theme above:
--   classic  the rows as they always were, the oldest fades out at the top
--   glass    a frosted glass panel behind the rows (blur: costs a few frames on weak PCs)
--   depth    older rows on top get smaller and softer
--   neon     one dark panel with a glowing line in the main colour
--   minimal  no boxes, a coloured line next to each name, a dotted top edge
Config.Style = 'classic'
-- A quick way for players to switch their own style (saved per player, like /editchat). false = no command.
Config.StyleCommand = 'chatstyle'

-- The box you type in:
--   classic  the slanted mode tag in a framed bar, the look it always had
--   slim     no box, a thin line under the text and a small tag
--   pill     a round bar with a soft glow in the main colour
Config.Input = 'classic'
-- How strong the styles' backgrounds are, 0 to 100 percent (0 = no panel at all). 100 = as designed (neon's dark panel, glass,
-- the row boxes, the input bar). Lower lets more of the game show through.
Config.Opacity = 100

-- /editchat: a panel to set the colours, style, tabs, place, size, fade, rows and width, with the chat as the preview.
-- Players save it for themselves. Admins (this ACE, or everyone with Config.Debug on) can also save it for
-- everyone: it goes to chat_settings.json in this folder. `editchat reset` in the server console clears that.
--   add_ace group.admin concept_chat.edit allow
Config.EditCommand = 'editchat'   -- false = no editor
Config.EditPermission = 'concept_chat.edit'
-- false = players can't keep their own settings (editor, /chatmode, /chatstyle); only the server's count
Config.PlayerSettings = true

-- Tabs above the messages while the chat is open: All, IC and OOC.
-- Switch with a click (only with mouse = true), Ctrl+Tab, or Tab while the box is empty.
-- A message counts as OOC when its name or its text starts with one of the words in ooc
-- (colour codes are ignored), or when it was sent in one of the chat modes in modes. Everything else is IC.
Config.Tabs = {
    enabled = true,
    mouse = false,                     -- true shows the cursor while the chat is open, so tabs can be clicked
    ooc = { 'OOC', 'LOOC', '((' },
    modes = {},                        -- e.g. { 'ooc' } for a registerMode('ooc', ...) from another script
    -- true: a message typed (no /) while the OOC tab is open goes out as OOC, in the IC tab as a normal IC message.
    -- OOC uses the first chat mode in modes when one is registered, else the /ooc format and Commands.ooc distance and colour.
    routeByTab = true,
}

-- Extra console lines. Leave off on a live server.
Config.Debug = false

-- Every player message also goes to the server console (and so to txAdmin's log), like the default chat.
-- false = keep the console free of chat.
Config.ConsoleLog = true

-- position

-- Where the chat sits: top-left | middle-left | bottom-left
Config.Position = 'top-left'
-- While concept_hud runs the chat moves here, out of the HUD's way. false = keep Position.
Config.HudPosition = 'middle-left'

-- messages

Config.Key = 't'                       -- players can rebind it in Settings > Key Bindings > FiveM

-- fade:   new messages show for FadeSeconds, then fade (they all come back while typing)
-- always: messages stay on screen
-- hidden: messages show only while the chat is open
Config.Mode = 'fade'
-- Players switch mode with this command (saved per player). false turns it off.
Config.ModeCommand = 'chatmode'
Config.FadeSeconds = 9
Config.MaxMessages = 100
Config.CooldownMs = 600                -- per player, between two messages (checked on the server)

-- /clear empties the player's own chat (only on their screen, nobody else's). false = no command.
Config.ClearCommand = 'clear'

-- names, in more detail

-- When the name is missing (no character loaded yet) these are tried in order: rp, player, id.
Config.Fallback = { 'rp', 'player' }
-- How the name is shown. {name} is the one from Config.Names; also {id}, {rp}, {player}, {steam}.
-- Example: '[{id}] {name}'
Config.NameFormat = '{name}'

-- commands

-- /me, /do, /ooc and /looc. Off by default so your own scripts for these keep working.
-- scope: 'global' = every player on the server, 'local' = only players within distance (metres).
-- /ooc is global out of the box; set its scope to 'local' to make OOC local too.
Config.Commands = {
    me   = { enabled = false, scope = 'local', distance = 20.0, color = { 194, 140, 255 } },
    ['do'] = { enabled = false, scope = 'local', distance = 20.0, color = { 120, 190, 255 } },
    ooc  = { enabled = false, scope = 'global', distance = 20.0, color = { 150, 156, 168 } },
    looc = { enabled = false, scope = 'local', distance = 20.0, color = { 150, 156, 168 } },
}

-- Values the chat knows by itself, for arguments named like them (or typed so by ox_lib):
--   players   target, player, playerId, or an id whose help says player: the online players, id and name
--   items     item: the items of the inventory concept_bridge uses
--   vehicles  model, vehicle, car: the game's vehicle models
--   weather   weather: the weather types
-- Choices written in an argument's help ("on | off", "poly, box, sphere") become values too.
Config.SuggestValues = { players = true, items = true, vehicles = true, weather = true }

-- Help for commands that do not describe themselves: a plain RegisterCommand shows only its name.
-- params are the arguments in order. options: the values one takes; the chat lists them while you type,
-- Tab or a click fills one in, Up / Down picks. Strings, or { value = 'x', label = 'what x does' }.
-- Only commands that exist and the player may use show up. When a script describes its own command, its text
-- wins and this table only fills the gaps: the values of an argument, a missing help line.
Config.Suggestions = {
    -- ['/givecar'] = { help = 'Give a player a car', params = {
    --     { name = 'id', help = 'Player id' },
    --     { name = 'model', help = 'Car model', options = { 'adder', 'zentorno', 't20' } },
    -- } },
}

-- /cchatdemo shows colours, templates, a mode, suggestions and your name in every format.
-- permission: the ACE needed (add_ace group.admin concept_chat.demo allow), false = everyone.
-- command = false removes it. With Config.Debug on, everyone may run it.
Config.Demo = {
    command = 'cchatdemo',
    permission = 'concept_chat.demo',
}

-- /cchattest runs every chat feature on its own, asks Y/N where only your eyes can tell, and writes
-- selftest_results.md and .json into this folder. /cstest runs concept_ui's test first when it runs.
-- Only shows lines to you; nothing is sent to other players. enabled = false removes both commands.
Config.Selftest = {
    enabled = true,
    command = 'cchattest',
    combined = 'cstest',
    permission = 'concept_chat.demo',
}

-- other resources

-- Load chat_theme stylesheets and templates that other resources declare (the default chat's theme format).
Config.ChatThemes = true

-- txAdmin shows its announcements in its own window. true = put them in the chat as well.
Config.TxAdminAnnouncements = false

-- Change single words without editing the language file, e.g. { say = 'TALK' }
Config.Text = {}