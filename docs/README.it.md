# concept_chat, guida in italiano

[English README](../README.md) | L'elenco di eventi ed export è solo nel README in inglese.

Una chat per FiveM che prende il posto della resource `chat` predefinita. Gli script scritti per la chat predefinita continuano a funzionare senza modifiche: stessi eventi, export, template, suggerimenti e modalità. È un'implementazione indipendente, senza codice della chat predefinita.

## Requisiti

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o successivo, avviato prima della chat. Il manifest lo dichiara come dipendenza, senza di esso la chat non parte.
- Cosa chiede il bridge: artifact del server 6116 o successivi, OneSync, ox_lib e oxmysql (dal bridge 1.1.0).
- Il framework è facoltativo. Senza framework, `Config.Names = 'character'` mostra la voce successiva di `Config.Fallback`.
- Facoltativi: concept_ui, concept_hud (posizione).

## Installazione

1. Togli la chat predefinita: cancella la sua cartella o fermala.
2. Installa concept_bridge e quello che richiede.
3. Metti questa cartella in `resources` e rinominala `chat`.
4. Ordine nel `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # qui il tuo framework e l'inventario
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Se nel `server.cfg` c'è `set resources_useSystemChat true`, mettilo a `false`. Con `true` il server carica la chat integrata in FiveM.
6. In gioco: `/cchatdemo` mostra tutto, `/cchattest` (con concept_ui, `/cstest`) prova tutto e scrive `selftest_results.md`.

La cartella può anche chiamarsi `concept_chat`. In quel caso `provide 'chat'` copre le resource con `dependency 'chat'`, ma `exports.chat:*` funziona solo con la cartella chiamata `chat`.

## Configurazione

All'inizio di `config.lua`: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`, `Config.Debug`. Più sotto: posizione, tasto, dissolvenza, limite dei messaggi e cooldown, `Config.Fallback` e `Config.NameFormat` (per esempio `'[{id}] {name}'`), i comandi `/me`, `/do`, `/ooc`, `/looc` (spenti di default), suggerimenti dei comandi (`Config.Suggestions`, `Config.SuggestValues`), chat_theme e annunci di txAdmin. Se l'OOC è globale o locale lo decide `scope` in `Config.Commands`: `'global'` raggiunge tutti, `'local'` solo chi è vicino (entro `distance` metri). `/clear` svuota la propria chat (`Config.ClearCommand`). I messaggi dei giocatori finiscono anche nella console del server, come con la chat predefinita; `Config.ConsoleLog = false` lo disattiva.

## Stile, schede ed editor

L'elenco dei messaggi ha cinque stili: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`); ogni giocatore cambia con `/chatstyle`. `Config.Tabs` aggiunge le schede Tutti / IC / OOC sopra i messaggi, Ctrl+Tab passa dall'una all'altra. `Config.Input` sceglie la barra di scrittura (`classic`, `slim`, `pill`) e `Config.Opacity` l'intensità dello sfondo (0 = nessun pannello). `/editchat` regola tutto dal vivo: "Salva per me" vale solo per il giocatore, "Salva per tutti" richiede l'ACE `concept_chat.edit` (`chat_settings.json`; `editchat reset` nella console torna a config.lua). Scorrimento: rotellina o PagSu / PagGiù.

## Concept Bridge

I nomi dei personaggi vengono dal modulo `Framework` del bridge e i suggerimenti `item` dal suo modulo `Inventory`, quindi funziona ogni framework e inventario supportato dal bridge. La riga di avvio mostra quale framework ha trovato il bridge. `dependency` in FiveM non controlla le versioni, quindi usa il bridge 1.0.0 o successivo. Con ESX il nome viene da `firstName` e `lastName`; se il tuo ESX lo salva altrove, la chat mostra il nome successivo di `Config.Fallback`.

## Compatibilità

Tutti gli eventi e gli export della chat predefinita (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` e gli altri), `provide 'chat'` e temi `chat_theme`. ox_core, Qbox, QBCore, ESX o senza framework, con o senza concept_ui.

<!-- config-reference -->
## Riferimento configurazione

Ogni impostazione di `config.lua`. I commenti nel file la spiegano meglio.

| Chiave | Predefinito | Cosa fa |
|---|---|---|
| `Config.Locale` | `'en'` | Lingua (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Nome sui messaggi: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight o light |
| `Config.Accent` | `'#0055c4'` | Colore principale: barre, etichette, la linea neon |
| `Config.NameColor` | `'#0055c4'` | Etichetta del nome dei giocatori |
| `Config.CommandColor` | `'#ffbe1e'` | Etichetta CMD mentre scrivi un /comando |
| `Config.TextColor` | `''` | Testo dei messaggi; '' = quello del tema |
| `Config.Scale` | `1.0` | Dimensione chat |
| `Config.Style` | `'classic'` | Stile della lista: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Comando per lo stile personale; false = nessuno |
| `Config.Input` | `'classic'` | Barra di input: classic, slim, pill |
| `Config.Opacity` | `100` | Intensità degli sfondi, 0-100 |
| `Config.EditCommand` | `'editchat'` | Comando dell'editor; false = nessun editor |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE che salva le impostazioni per tutti |
| `Config.PlayerSettings` | `true` | Impostazioni personali; false = solo server |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | Schede All, IC, OOC e cosa conta come OOC |
| `Config.Tabs.routeByTab` | `true` | Un messaggio normale nella scheda OOC esce come OOC, in IC come IC |
| `Config.Debug` | `false` | Più righe in console |
| `Config.Position` | `'top-left'` | top-left, middle-left o bottom-left |
| `Config.HudPosition` | `'middle-left'` | Posizione con concept_hud; false = tieni Position |
| `Config.Key` | `'t'` | Tasto di apertura (modificabile) |
| `Config.Mode` | `'fade'` | fade, always o hidden |
| `Config.ModeCommand` | `'chatmode'` | Comando per cambiare modo; false = off |
| `Config.FadeSeconds` | `9` | Secondi prima della dissolvenza |
| `Config.MaxMessages` | `100` | Messaggi tenuti nella lista |
| `Config.CooldownMs` | `600` | Ms minimi tra due messaggi (server) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Nomi di riserva se manca il principale |
| `Config.NameFormat` | `'{name}'` | Modello: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | /me /do /ooc /looc integrati con distanza e colore |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Liste di valori suggerite dalla chat |
| `Config.Suggestions` | `{}` | Aiuto e valori per comandi senza descrizione |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | Comando /cchatdemo e ACE; false lo rimuove |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | Autotest /cchattest e /cstest, scrive selftest_results.md/.json |
| `Config.ChatThemes` | `true` | Carica i chat_theme di altre risorse |
| `Config.TxAdminAnnouncements` | `false` | Mostra gli annunci txAdmin in chat |
| `Config.Text` | `{}` | Cambiare parole del file di lingua |
<!-- /config-reference -->

## Domande frequenti e problemi

- La chat non parte e la console dice `Could not find dependency concept_bridge`: il bridge manca, la sua cartella ha un altro nome o si è fermato per un errore. Chiama la cartella `concept_bridge`, metti `ensure concept_bridge` sopra `ensure chat` e guarda gli errori del bridge (spesso mancano ox_lib, oxmysql o OneSync).
- La console dice che c'è un'altra resource chiamata chat: la chat predefinita parte ancora. Toglila e chiama questa cartella `chat`.
- Uno script dà `No such export addMessage in resource chat`: la cartella si chiama ancora `concept_chat`. Rinominala `chat`.
- Si vede il nome FiveM invece del personaggio: il personaggio non è ancora caricato o il bridge non ha trovato un framework. Controlla `framework:` nella riga di avvio e avvia il framework prima del bridge.
- `/me` compare due volte: un altro script lo ha già. Lascia `Config.Commands.me.enabled = false`.
- `/editui` non cambia i colori della chat: di proposito, la chat ha i suoi. Si cambiano in `/editchat` o con `Config.Accent` e le righe vicine.
- La riga di avvio non compare mai: nel `server.cfg` c'è `set resources_useSystemChat true`. Mettilo a `false`.
- `/cchatdemo` dice che non hai accesso: `add_ace group.admin concept_chat.demo allow` oppure `Config.Demo.permission = false`.
- Dopo un aggiornamento la console mostra `attempt to call a nil value` in `client/main.lua`: il server usa ancora la vecchia lista dei file. Esegui `refresh` e poi `ensure chat` nella console del server, oppure riavvia il server.
- Su Qbox o ESX i messaggi non hanno l'etichetta del nome: aggiorna a questa versione. qbx_chat_theme ed esx_chat_theme possono tenere il loro foglio di stile (può cambiare il font), ma non più la riga del messaggio.

## Supporto e licenza

Supporto: [Discord](https://discord.com/invite/HPTZzHHwe6). Altri script: [store.conceptstudio.store](https://store.conceptstudio.store). Codice: MIT. Font: SIL OFL 1.1, vedi `THIRD_PARTY_LICENSES.md`.
