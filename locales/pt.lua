-- Portuguese. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['pt'] = {
    placeholder = 'Escreva uma mensagem ou / para comandos',
    say = 'CHAT',
    command = 'COMANDO',
    unknownCommand = 'Comando desconhecido',
    anonymous = 'Anônimo',
    noAccess = 'Você não tem permissão para isso.',
    openKey = 'Abrir chat',
    modes = {
        fade = 'Chat: as mensagens desaparecem',
        always = 'Chat: sempre visível',
        hidden = 'Chat: só ao escrever',
    },
    tabs = { all = 'Tudo', ic = 'IC', ooc = 'OOC' },
    style = 'Estilo do chat: %s',
}
