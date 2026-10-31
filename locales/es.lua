-- Spanish. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['es'] = {
    placeholder = 'Escribe algo o / para comandos',
    say = 'DECIR',
    command = 'CMD',
    unknownCommand = 'Comando desconocido',
    anonymous = 'Anónimo',
    modes = {
        fade = 'Chat: los mensajes se desvanecen',
        always = 'Chat: siempre visible',
        hidden = 'Chat: solo al escribir',
    },
}
