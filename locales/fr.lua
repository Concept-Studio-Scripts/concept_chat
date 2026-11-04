-- French. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['fr'] = {
    placeholder = 'Écrivez un message ou / pour les commandes',
    say = 'CHAT',
    command = 'COMMANDE',
    unknownCommand = 'Commande inconnue',
    anonymous = 'Anonyme',
    noAccess = 'Vous n’avez pas la permission de faire ça.',
    openKey = 'Ouvrir le chat',
    modes = {
        fade = 'Chat : les messages s’effacent',
        always = 'Chat : toujours visible',
        hidden = 'Chat : visible pendant la saisie',
    },
    tabs = { all = 'Tout', ic = 'IC', ooc = 'HRP' },
    style = 'Style du chat : %s',
}
