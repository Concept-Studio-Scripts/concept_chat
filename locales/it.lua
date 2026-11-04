-- Italian. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['it'] = {
    placeholder = 'Scrivi un messaggio o / per i comandi',
    say = 'CHAT',
    command = 'COMANDO',
    unknownCommand = 'Comando sconosciuto',
    anonymous = 'Anonimo',
    noAccess = 'Non hai i permessi per farlo.',
    openKey = 'Apri chat',
    modes = {
        fade = 'Chat: i messaggi svaniscono',
        always = 'Chat: sempre visibile',
        hidden = 'Chat: solo mentre scrivi',
    },
    tabs = { all = 'Tutti', ic = 'IC', ooc = 'OOC' },
    style = 'Stile della chat: %s',
}
