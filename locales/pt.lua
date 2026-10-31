-- Portuguese. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['pt'] = {
    placeholder = 'Escreva algo ou / para comandos',
    say = 'DIZER',
    command = 'CMD',
    unknownCommand = 'Comando desconhecido',
    anonymous = 'Anônimo',
    modes = {
        fade = 'Chat: as mensagens somem',
        always = 'Chat: sempre visível',
        hidden = 'Chat: só enquanto digita',
    },
}
