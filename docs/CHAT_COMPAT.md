# Chat compatibility checklist

What scripts written for FiveM's default chat usually do, and what concept_chat should show. Most of it runs in one go with the test resource in `tests/chat_compat`: copy that folder into `resources`, `ensure chat_compat` after the chat, then `/chatcompat` in game (`/chatcompatclear` empties the chat). Write the date and the result next to each line.

Run it twice: once with the folder named `chat` (default chat removed) and once with the folder named `concept_chat` while the default chat still runs. concept_bridge has to be started first both times.

## Start and names

- [ ] A resource with `dependency 'chat'` (chat_compat itself) starts with only concept_chat running.
- [ ] Folder named `chat`: `exports.chat:addMessage` works.
- [ ] Folder named `concept_chat` with the default chat still running: concept_chat stays off, the console says so, nothing is shown twice.
- [ ] A player message shows the character's name; `Config.Names` = `player`, `both`, `id`, `anonymous` and `Config.NameFormat = '[{id}] {name}'` change it.
- [ ] After a character switch the new name shows on the next message.

## Messages from scripts

- [ ] Server announcement to everyone: `TriggerClientEvent('chat:addMessage', -1, { color = {...}, args = { 'SERVER', '...' } })`.
- [ ] A message to one player with `chat:addMessage` and with the old `chatMessage` event (author, colour, text).
- [ ] `chat:addMessage` with only a string.
- [ ] Job script messages: an author with a colour code (`'^1SYSTEM'`), and a colour table with `multiline = true`.
- [ ] Inventory and menu script lines, including a template with the `chat-message` class.
- [ ] `template` with `{0}` `{1}`, `chat:addTemplate` then `templateId`, `params` with `{name}` placeholders, the `print` template.
- [ ] Colour codes `^0` to `^9`, `^*` bold, `^_` underline, `^~` strikethrough, `^r` reset.
- [ ] HTML in args shows as text (`<img onerror>` does nothing); only templates are HTML.
- [ ] A 160-character word wraps inside the message.

## Player messages

- [ ] A normal message reaches everyone; other scripts see it in `chatMessage` and `_chat:messageEntered` (the server console prints both with chat_compat).
- [ ] A `chatMessage` handler that calls `CancelEvent()` stops the message ("secret" with chat_compat).
- [ ] A message hook changes a message ("tag me" gets a HOOK tag) and routes one to an ACE group ("staff:").
- [ ] A registered mode: Tab switches to it, the input shows its name and colour, the message carries its tag, and players without its `seObject` do not get the mode.
- [ ] Up / Down bring back earlier messages; Tab completes a command.
- [ ] `/notacommand` says "Unknown command" to the player only.
- [ ] Two messages within `Config.CooldownMs` send only the first.

## Suggestions

- [ ] `/` lists the commands the player may use (ACE), with parameters for `chat:addSuggestion` ones (`/compat`).
- [ ] `chat:removeSuggestion` removes one (`/compatgone` does not show).
- [ ] Starting a resource adds its commands; stopping it removes them.

## Commands (`Config.Commands`, all off by default)

- [ ] `/me`, `/do` and `/looc` reach only players within their distance; `/ooc` with distance 0 reaches everyone.
- [ ] With them off, a server's own `/me` script works unchanged.

## txAdmin

txAdmin shows announcements, direct messages and warnings in its own window, not in the chat, so nothing changes for it. With `Config.TxAdminAnnouncements = true` announcements also appear in the chat.

- [ ] An announcement from the txAdmin panel shows in txAdmin's window (and in the chat with the option on).

## Look

- [ ] `Config.Theme` default, midnight and light; `Config.Accent` changes the main colour.
- [ ] With concept_hud running the chat sits at `Config.HudPosition`; stopping concept_hud moves it back.
- [ ] Pause menu hides the chat; it comes back after.
- [ ] `/chatmode` cycles fade, always and hidden and remembers the choice after a reconnect.
- [ ] A resource with `chat_theme` metadata: its stylesheet loads and its `msgTemplates` work as `templateId`.
- [ ] With concept_ui running, its theme shows in the chat and an `/editui` change follows live; `stop concept_ui` goes back to `Config.Theme`.
- [ ] Unicode: send `Árvíztűrő tükörfúrógép`, Cyrillic, Arabic, emoji and a 300 letter word, with a long character name. Nothing leaves the box, no `�` at the cut, 256 emoji fit, Arabic reads right to left, a Japanese IME does not send early. Check at 1080p, 1440p and ultrawide, with `Config.Locale = 'de'`.

## Demo and console

- [ ] `/cchatdemo` as admin shows colours, the color field, both templates, the mode tag, the suggestion and the name lines; as a normal player it says no access.
- [ ] concept_ui's `/cuidemo` plays the same demo in its chat step.
- [ ] The startup line shows the right name, framework and theme source; with `Config.Debug = false` no other lines.
