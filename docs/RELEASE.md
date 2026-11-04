# Concept Chat release

Developer notes for publishing. Not in the release zip.

## GitHub description

Free drop-in replacement for the FiveM default chat: same events and exports, command suggestions with values, character names, themes. Needs Concept Bridge.

Website: https://store.conceptstudio.store (or leave it empty)

## GitHub topics

fivem, fivem-script, fivem-resource, gta5, lua, nui, chat, ox-core, qbox, qbcore, esx, concept-ui

## Done in the release/1.0.0 branch

- [x] `dependency 'concept_bridge'` in fxmanifest.lua; the package script refuses to build without it.
- [x] README in English, plus docs/README.hu/de/es/fr/it/pl/pt.md with the same install steps.
- [x] CHANGELOG 1.0.0 lists the bridge requirement.
- [x] `powershell -ExecutionPolicy Bypass -File tools/package-release.ps1` builds `dist/concept_chat-1.0.0.zip` and checks it: LICENSE, THIRD_PARTY_LICENSES.md, README, CHANGELOG, every language file and README, no dev files (tests, tools, .git, dev docs).
- [x] Lua syntax, Lua specs and the JavaScript tests pass.

## Before you publish (Kristof)

- [ ] Concept Bridge 1.0.0 or newer is public with a release zip, because this resource does not start without it.
- [ ] On a test server with the bridge and the default chat removed: `ensure chat` (this folder) starts with no warnings.
- [ ] Without concept_bridge: FiveM refuses to start it with `Could not find dependency concept_bridge`.
- [ ] `/cchattest` in game: every line passes, once on ox_core or Qbox and once on ESX if you can (ESX names need firstName and lastName on the player).
- [ ] `/cchatdemo` once through, a command with item and player values, and a script that uses `chat:addMessage` and `chatMessage`.
- [ ] With Concept UI running: the chat follows its theme and changes from `/editui`.
- [ ] resmon: idle, and with the chat open while typing. Write the numbers into docs/FORUM_POST.md (and README.md if you add a Performance part).

## Publishing (Kristof)

- [ ] Set the date in CHANGELOG.md (`## 1.0.0 (YYYY-MM-DD)`, the TODO comment under it goes away).
- [ ] Merge the stacked pull requests in this order, each into the one below it, with a merge commit: #1 (feature/initial), #2, #3, #4, #5, #6, #7 (cleanup/simplify), then #9 (release/1.0.0-rc) into release/1.0.0, then the release/1.0.0 pull request. When a branch is deleted after its merge, GitHub moves the next pull request to `main` by itself; check that the base says `main` before you merge it.
- [ ] On `main`, run `powershell -ExecutionPolicy Bypass -File tools/package-release.ps1` once more and check the zip name and version.
- [ ] Make the repository public (Settings, General, Danger Zone, Change visibility).
- [ ] Set the description and topics from the top of this file (the gear next to About on the repo page).
- [ ] Create the GitHub release: tag `v1.0.0` on `main`, title `Concept Chat 1.0.0`, text from the 1.0.0 part of CHANGELOG.md, attach `dist/concept_chat-1.0.0.zip`.
- [ ] Check that the release download works while logged out (a private window).
- [ ] Post the forum thread from docs/FORUM_POST.md in Releases, after rewriting it in your own words. Upload the GIFs, fill in resmon, delete the note at the top.
- [ ] Put the forum link into the other resource's forum post ("More from Concept Studio").
