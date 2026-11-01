-- French. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['fr'] = {
    placeholder = 'Écris un message ou / pour les commandes',
    say = 'CHAT',
    command = 'COMMANDE',
    unknownCommand = 'Commande inconnue',
    anonymous = 'Anonyme',
    noAccess = 'Tu n’as pas la permission.',
    openKey = 'Ouvrir le chat',
    modes = {
        fade = 'Chat : les messages s’effacent',
        always = 'Chat : toujours visible',
        hidden = 'Chat : visible pendant la saisie',
    },
}
