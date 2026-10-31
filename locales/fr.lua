-- French. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['fr'] = {
    placeholder = 'Écris quelque chose ou / pour les commandes',
    say = 'DIRE',
    command = 'CMD',
    unknownCommand = 'Commande inconnue',
    anonymous = 'Anonyme',
    noAccess = 'Tu ne peux pas utiliser ceci.',
    openKey = 'Ouvrir le chat',
    modes = {
        fade = 'Chat : les messages s’effacent',
        always = 'Chat : toujours visible',
        hidden = 'Chat : seulement en écrivant',
    },
}
