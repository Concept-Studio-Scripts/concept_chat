-- Italian. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['it'] = {
    placeholder = 'Scrivi qualcosa o / per i comandi',
    say = 'DIRE',
    command = 'CMD',
    unknownCommand = 'Comando sconosciuto',
    anonymous = 'Anonimo',
    noAccess = 'Non puoi usarlo.',
    openKey = 'Apri chat',
    modes = {
        fade = 'Chat: i messaggi svaniscono',
        always = 'Chat: sempre visibile',
        hidden = 'Chat: solo mentre scrivi',
    },
}
