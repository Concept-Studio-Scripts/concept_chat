# Concept Chat

Un chat gratuit pour FiveM par Concept Studio qui remplace la ressource `chat` par défaut. Les scripts écrits pour le chat par défaut continuent de marcher : mêmes événements, exports, modèles, suggestions et modes. En plus, cinq styles, des onglets IC et OOC, des suggestions de commandes qui montrent leurs valeurs et un éditeur en jeu pour tout le style.

![Concept Chat : valeurs des commandes, styles, l'éditeur /editchat et le style enregistré](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · Français · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Ce qu'il contient

- Remplace directement le chat par défaut : `chat:addMessage`, `chatMessage`, suggestions, modèles, modes et `exports.chat` marchent comme avant
- Cinq styles (classic, glass, depth, neon, minimal), trois barres de saisie et un réglage d'opacité du fond
- Onglets All, IC et OOC avec compteur ; un message écrit dans l'onglet OOC part en OOC
- Des suggestions de commandes qui montrent leurs valeurs pendant la frappe : joueurs, objets, véhicules, météo, ou celles du script
- Les noms de personnage du framework (ox_core, Qbox, QBCore, ESX via concept_bridge)
- `/me`, `/do`, `/ooc` et `/looc` en option, chacun local ou global
- `/editchat` pour changer couleurs, taille, disparition, lignes et largeur en direct, enregistré pour toi ou pour tout le serveur
- `/clear`, un historique qui défile, huit langues

Il rend le mieux avec [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), mais n'en a pas besoin.

## Prérequis

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou plus récent (gratuit), démarré avant le chat.
- Facultatif : concept_ui, concept_hud.

## Installation

1. Sauvegarde le dossier `chat` par défaut et retire-le (ou enlève son `ensure` de `server.cfg`).
2. Mets ce dossier dans `resources` sous le nom `chat`.
3. Dans `server.cfg` :

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Si `server.cfg` contient `set resources_useSystemChat true`, passe-le à `false`. Avec `true`, le serveur charge le chat intégré de FiveM et ignore le dossier `chat`.
5. Connecte-toi et tape `/cchatdemo`.

## Commandes

| Commande | Qui | Ce qu'elle fait |
| --- | --- | --- |
| T | tout le monde | Ouvre le chat. Tab complète, Haut et Bas rappellent les messages précédents, Ctrl+Tab change d'onglet |
| `/chatstyle` | tout le monde | Choisit un style : classic, glass, depth, neon, minimal |
| `/chatmode` | tout le monde | Fade, always ou hidden |
| `/clear` | tout le monde | Vide ton propre chat |
| `/editchat` | tout le monde, `concept_chat.edit` | L'éditeur. Enregistrer pour moi, ou pour tous avec l'ACE |
| `/cchatdemo` | `concept_chat.demo` | Montre ce que sait faire le chat |
| `/cchattest` | `concept_chat.demo` | Teste tout en jeu et écrit un rapport |
| `editchat reset` | console du serveur | Retour à `config.lua` |

## Pour les scripts

Les scripts écrits pour le chat par défaut n'ont rien à changer. Une suggestion peut lister les valeurs d'un argument ; le chat par défaut ignore ce champ, on peut donc toujours l'envoyer :

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Tous les événements, exports et hooks (en anglais) : [SCRIPTS.md](SCRIPTS.md).

## Documentation

La description détaillée est en anglais : [Style et éditeur](THEMES.md) · [Configuration](CONFIG.md) · [Pour les scripts](SCRIPTS.md) · [Dépannage](TROUBLESHOOTING.md).

## Support

Fait par Concept Studio. Plus de scripts : [store.conceptstudio.store](https://store.conceptstudio.store). Questions et mises à jour : [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licence

Gratuit et open source, MIT. C'est une réalisation indépendante : aucun code du chat par défaut, seulement les mêmes événements et exports publics. Polices : SIL OFL 1.1, voir `THIRD_PARTY_LICENSES.md`.
