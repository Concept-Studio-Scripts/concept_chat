# Concept Chat

Una chat gratuita per FiveM di Concept Studio che sostituisce la risorsa `chat` predefinita. Gli script scritti per la chat predefinita continuano a funzionare: stessi eventi, export, template, suggerimenti e modalità. In più ha cinque stili, schede IC e OOC, suggerimenti dei comandi che mostrano i loro valori e un editor in gioco per tutto l'aspetto.

![Concept Chat: valori dei comandi, stili, l'editor /editchat e l'aspetto salvato](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · Italiano · [Polski](README.pl.md) · [Português](README.pt.md)

## Cosa contiene

- Sostituisce direttamente la chat predefinita: `chat:addMessage`, `chatMessage`, suggerimenti, template, modalità ed `exports.chat` funzionano come prima
- Cinque stili (classic, glass, depth, neon, minimal), tre barre di input e un cursore per l'opacità dello sfondo
- Schede All, IC e OOC con contatore; un messaggio scritto nella scheda OOC esce come OOC
- Suggerimenti dei comandi che mostrano i valori mentre scrivi: giocatori, oggetti, veicoli, meteo o quelli dello script
- Nomi dei personaggi dal framework (ox_core, Qbox, QBCore, ESX tramite concept_bridge)
- `/me`, `/do`, `/ooc` e `/looc` facoltativi, ognuno locale o globale
- `/editchat` per cambiare colori, dimensione, dissolvenza, righe e larghezza dal vivo, salvato per te o per tutto il server
- `/clear`, cronologia scorrevole, otto lingue

Rende al meglio con [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), ma non ne ha bisogno.

## Requisiti

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o successivo (gratuito), avviato prima della chat.
- Facoltativi: concept_ui, concept_hud.

## Installazione

1. Fai una copia della cartella `chat` predefinita e toglila (o togli il suo `ensure` da `server.cfg`).
2. Metti questa cartella in `resources` con il nome `chat`.
3. In `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Se `server.cfg` ha `set resources_useSystemChat true`, mettilo a `false`. Con `true` il server carica la chat integrata di FiveM e salta la cartella `chat`.
5. Entra e scrivi `/cchatdemo`.

## Comandi

| Comando | Chi | Cosa fa |
| --- | --- | --- |
| T | tutti | Apre la chat. Tab completa, Su e Giù richiamano i messaggi precedenti, Ctrl+Tab cambia scheda |
| `/chatstyle` | tutti | Sceglie uno stile: classic, glass, depth, neon, minimal |
| `/chatmode` | tutti | Fade, always o hidden |
| `/clear` | tutti | Svuota la tua chat |
| `/editchat` | tutti, `concept_chat.edit` | L'editor. Salva per me, o per tutti con l'ACE |
| `/cchatdemo` | `concept_chat.demo` | Mostra cosa sa fare la chat |
| `/cchattest` | `concept_chat.demo` | Prova tutto in gioco e scrive un rapporto |
| `editchat reset` | console del server | Torna a `config.lua` |

## Per gli script

Gli script scritti per la chat predefinita non devono cambiare nulla. Un suggerimento può elencare i valori di un argomento; la chat predefinita ignora quel campo, quindi si può inviare sempre:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Tutti gli eventi, export e hook (in inglese): [SCRIPTS.md](SCRIPTS.md).

## Documentazione

La descrizione dettagliata è in inglese: [Aspetto ed editor](THEMES.md) · [Configurazione](CONFIG.md) · [Per gli script](SCRIPTS.md) · [Risoluzione dei problemi](TROUBLESHOOTING.md).

## Supporto

Realizzato da Concept Studio. Altri script: [store.conceptstudio.store](https://store.conceptstudio.store). Domande e aggiornamenti: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licenza

Gratuito e open source, MIT. È una realizzazione indipendente: nessun codice della chat predefinita, solo gli stessi eventi ed export pubblici. Font: SIL OFL 1.1, vedi `THIRD_PARTY_LICENSES.md`.
