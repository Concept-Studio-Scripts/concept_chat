# Concept Chat

Darmowy czat do FiveM od Concept Studio, który zastępuje domyślny zasób `chat`. Skrypty pisane pod domyślny czat działają dalej: te same eventy, eksporty, szablony, podpowiedzi i tryby. Do tego pięć stylów, karty IC i OOC, podpowiedzi komend pokazujące ich wartości i edytor w grze dla całego wyglądu.

![Concept Chat: wartości komend, style, edytor /editchat i zapisany wygląd](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · Polski · [Português](README.pt.md)

## Co zawiera

- Bezpośredni zamiennik domyślnego czatu: `chat:addMessage`, `chatMessage`, podpowiedzi, szablony, tryby i `exports.chat` działają jak wcześniej
- Pięć stylów (classic, glass, depth, neon, minimal), trzy paski wpisywania i suwak przezroczystości tła
- Karty All, IC i OOC z licznikiem; wiadomość wpisana w karcie OOC wychodzi jako OOC
- Podpowiedzi komend, które pokazują wartości podczas pisania: graczy, przedmioty, pojazdy, pogodę albo własne wartości skryptu
- Imiona postaci z frameworka (ox_core, Qbox, QBCore, ESX przez concept_bridge)
- Opcjonalne `/me`, `/do`, `/ooc` i `/looc`, każda lokalna albo globalna
- `/editchat` do zmiany kolorów, rozmiaru, zanikania, wierszy i szerokości na żywo, zapis dla siebie albo dla całego serwera
- `/clear`, przewijana historia, osiem języków

Najlepiej wygląda z [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), ale go nie potrzebuje.

## Wymagania

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 lub nowszy (darmowy), uruchomiony przed czatem.
- Opcjonalnie: concept_ui, concept_hud.

## Instalacja

1. Zrób kopię domyślnego folderu `chat` i usuń go (albo wyjmij jego `ensure` z `server.cfg`).
2. Wrzuć ten folder do `resources` pod nazwą `chat`.
3. W `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Jeśli `server.cfg` ma `set resources_useSystemChat true`, ustaw `false`. Przy `true` serwer ładuje wbudowany czat FiveM i pomija folder `chat`.
5. Wejdź na serwer i wpisz `/cchatdemo`.

## Komendy

| Komenda | Kto | Co robi |
| --- | --- | --- |
| T | wszyscy | Otwiera czat. Tab uzupełnia, Góra i Dół przywracają wcześniejsze wiadomości, Ctrl+Tab zmienia kartę |
| `/chatstyle` | wszyscy | Wybiera styl: classic, glass, depth, neon, minimal |
| `/chatmode` | wszyscy | Fade, always albo hidden |
| `/clear` | wszyscy | Czyści twój czat |
| `/editchat` | wszyscy, `concept_chat.edit` | Edytor. Zapisz dla mnie, albo dla wszystkich z ACE |
| `/cchatdemo` | `concept_chat.demo` | Pokazuje, co potrafi czat |
| `/cchattest` | `concept_chat.demo` | Testuje wszystko w grze i zapisuje raport |
| `editchat reset` | konsola serwera | Powrót do `config.lua` |

## Dla skryptów

Skrypty pisane pod domyślny czat nie wymagają zmian. Podpowiedź może wymienić wartości argumentu; domyślny czat ignoruje to pole, więc można je zawsze wysyłać:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Wszystkie eventy, eksporty i hooki (po angielsku): [SCRIPTS.md](SCRIPTS.md).

## Dokumentacja

Szczegółowy opis jest po angielsku: [Wygląd i edytor](THEMES.md) · [Konfiguracja](CONFIG.md) · [Dla skryptów](SCRIPTS.md) · [Rozwiązywanie problemów](TROUBLESHOOTING.md).

## Wsparcie

Stworzone przez Concept Studio. Więcej skryptów: [store.conceptstudio.store](https://store.conceptstudio.store). Pytania i aktualizacje: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licencja

Darmowe i open source, MIT. To własna implementacja: bez kodu domyślnego czatu, tylko te same publiczne eventy i eksporty. Czcionki: SIL OFL 1.1, zobacz `THIRD_PARTY_LICENSES.md`.
