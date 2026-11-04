# concept_chat, guide en français

[English README](../README.md) | La liste des events et exports est uniquement dans le README anglais.

Un chat pour FiveM qui remplace la ressource `chat` par défaut. Les scripts écrits pour le chat par défaut marchent sans changement : mêmes events, exports, templates, suggestions et modes. C'est une implémentation indépendante, sans code du chat par défaut.

## Prérequis

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou plus récent, démarré avant le chat. Le manifest le déclare en dépendance, sans lui le chat ne démarre pas.
- Ce que demande le bridge : artifacts serveur 6116 ou plus récents, OneSync, ox_lib et oxmysql (à partir du bridge 1.1.0).
- Le framework est facultatif. Sans framework, `Config.Names = 'character'` affiche l'entrée suivante de `Config.Fallback`.
- Facultatif : concept_ui (thème commun), concept_hud (position).

## Installation

1. Retire le chat par défaut : supprime son dossier ou arrête-le.
2. Installe concept_bridge et ce dont il a besoin.
3. Place ce dossier dans `resources` et renomme-le `chat`.
4. Ordre dans le `server.cfg` :

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # ici ton framework et ton inventaire
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Si le `server.cfg` contient `set resources_useSystemChat true`, passe-le à `false`. Avec `true`, le serveur charge le chat intégré à FiveM.
6. En jeu : `/cchatdemo` montre tout, `/cchattest` (avec concept_ui, `/cstest`) teste tout et écrit `selftest_results.md`.

Le dossier peut aussi garder le nom `concept_chat`. `provide 'chat'` couvre alors les ressources avec `dependency 'chat'`, mais `exports.chat:*` ne marche qu'avec un dossier nommé `chat`.

## Configuration

En haut de `config.lua` : `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.FollowUiTheme`, `Config.Theme`, `Config.Accent`, `Config.Scale`, `Config.Debug`. Plus bas : position, touche, fondu, limite de messages et cooldown, `Config.Fallback` et `Config.NameFormat` (par exemple `'[{id}] {name}'`), les commandes `/me`, `/do`, `/ooc`, `/looc` (désactivées par défaut), suggestions de commandes (`Config.Suggestions`, `Config.SuggestValues`), chat_theme et annonces txAdmin.

## Style, onglets et éditeur

La liste des messages existe en cinq styles : `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`) ; chaque joueur change avec `/chatstyle`. `Config.Tabs` ajoute les onglets Tout / IC / HRP au-dessus des messages, Ctrl+Tab passe de l'un à l'autre. `Config.Input` choisit la barre de saisie (`classic`, `slim`, `pill`) et `Config.Opacity` l'intensité du fond (0 = sans panneau). `/editchat` règle tout en direct : « Enregistrer pour moi » ne vaut que pour vous, « Enregistrer pour tous » demande l'ACE `concept_chat.edit` (`chat_settings.json` ; `editchat reset` dans la console revient à config.lua). Défilement : molette ou Page préc. / Page suiv.

## Concept Bridge

Les noms de personnage viennent du module `Framework` du bridge et les suggestions `item` de son module `Inventory`, donc tout framework et inventaire pris en charge par le bridge fonctionne. La ligne de démarrage indique le framework trouvé par le bridge. `dependency` dans FiveM ne vérifie pas les versions, utilise donc le bridge 1.0.0 ou plus récent. Avec ESX, le nom vient de `firstName` et `lastName` ; si ton ESX le stocke ailleurs, le chat affiche le nom suivant de `Config.Fallback`.

## Compatibilité

Tous les events et exports du chat par défaut (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` et les autres), `provide 'chat'` et les thèmes `chat_theme`. ox_core, Qbox, QBCore, ESX ou sans framework, avec ou sans concept_ui.

## FAQ et dépannage

- Le chat ne démarre pas et la console affiche `Could not find dependency concept_bridge` : le bridge manque, son dossier porte un autre nom ou il s'est arrêté sur une erreur. Nomme le dossier `concept_bridge`, mets `ensure concept_bridge` au-dessus de `ensure chat` et regarde les erreurs du bridge (souvent ox_lib, oxmysql ou OneSync manquant).
- La console dit qu'une autre ressource nommée chat tourne : le chat par défaut démarre encore. Retire-le et nomme ce dossier `chat`.
- Un script affiche `No such export addMessage in resource chat` : le dossier s'appelle encore `concept_chat`. Renomme-le `chat`.
- Le nom FiveM s'affiche au lieu du personnage : le personnage n'est pas encore chargé ou le bridge n'a trouvé aucun framework. Vérifie `framework:` dans la ligne de démarrage et démarre le framework avant le bridge.
- `/me` s'affiche deux fois : un autre script l'a déjà. Laisse `Config.Commands.me.enabled = false`.
- Le chat ignore `Config.Theme` : concept_ui tourne et le chat le suit. `Config.FollowUiTheme = false`.
- La ligne de démarrage n'apparaît jamais : `set resources_useSystemChat true` est dans le `server.cfg`. Mets `false`.
- `/cchatdemo` refuse l'accès : `add_ace group.admin concept_chat.demo allow` ou `Config.Demo.permission = false`.
- Après une mise à jour, la console affiche `attempt to call a nil value` dans `client/main.lua` : le serveur utilise encore l'ancienne liste de fichiers. Lance `refresh` puis `ensure chat` dans la console du serveur, ou redémarre le serveur.
- Les messages n'ont pas d'étiquette de nom sur Qbox ou ESX : mets à jour vers cette version. qbx_chat_theme et esx_chat_theme peuvent garder leur feuille de style (elle peut changer la police), mais plus la ligne du message.

## Support et licence

Support : [Discord](https://discord.com/invite/HPTZzHHwe6). Autres scripts : [store.conceptstudio.store](https://store.conceptstudio.store). Code : MIT. Polices : SIL OFL 1.1, voir `THIRD_PARTY_LICENSES.md`.
