# Concept Chat release

Developer notes for publishing. Not in the release zip.

## GitHub description

Free drop-in replacement for the FiveM default chat: same events and exports, command suggestions with values, character names, themes. Needs Concept Bridge.

Website: https://store.conceptstudio.store (or leave it empty)

## GitHub topics

fivem, fivem-script, fivem-resource, gta5, lua, nui, chat, ox-core, qbox, qbcore, esx, concept-ui

## Done in the release/1.0.0 branch

- [x] `dependency 'concept_bridge'` in fxmanifest.lua; the package script refuses to build without it.
- [x] README in English.
- [x] CHANGELOG 1.0.0 lists the bridge requirement.
- [x] `powershell -ExecutionPolicy Bypass -File tools/package-release.ps1` builds `dist/concept_chat-1.0.0.zip` and checks it: LICENSE, THIRD_PARTY_LICENSES.md, README, CHANGELOG, every language file and README, no dev files (tests, tools, .git, dev docs).
- [x] Lua syntax, Lua specs and the JavaScript tests pass.

## Before you publish

- [ ] Concept Bridge 1.0.0 or newer is public with a release zip, because this resource does not start without it.
- [ ] On a test server with the bridge and the default chat removed: `ensure chat` (this folder) starts with no warnings.
- [ ] Without concept_bridge: FiveM refuses to start it with `Could not find dependency concept_bridge`.
- [ ] `/cchattest` in game: every line passes, once on ox_core or Qbox and once on ESX if you can (ESX names need firstName and lastName on the player).
- [ ] `/cchatdemo` once through, a command with item and player values, and a script that uses `chat:addMessage` and `chatMessage`.
- [ ] With Concept UI running: the chat follows its theme and changes from `/editui`.
- [ ] resmon: idle, and with the chat open while typing. Write the numbers into docs/FORUM_POST.md (and README.md if you add a Performance part).

## Publishing

Merging the standard release workflow makes release-please open a `chore(main): release 1.0.0` PR. Nothing is published until that PR is merged. The flow is described in [CONTRIBUTING.md](../CONTRIBUTING.md).

- [ ] Change the date in the 1.0.0 part of CHANGELOG.md through a normal PR if you publish on another day.
- [ ] Merge the release PR once it is green. The workflow tags `v1.0.0`, builds the zip and publishes the GitHub release titled `concept_chat v1.0.0` with the 1.0.0 notes.
- [ ] After testing, make the repository public yourself (Settings, General, Danger Zone, Change visibility).
- [ ] Set the description and topics from the top of this file (the gear next to About on the repo page).
- [ ] Check that the release download works while logged out (a private window).
- [ ] Post the forum thread from docs/FORUM_POST.md in Releases, after rewriting it in your own words. Upload the GIFs, fill in resmon, delete the note at the top.
- [ ] Put the forum link into the other resource's forum post ("More from Concept Studio").
