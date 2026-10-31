-- Spanish. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['es'] = {
    placeholder = 'Escribe algo o / para comandos',
    say = 'DECIR',
    command = 'CMD',
    unknownCommand = 'Comando desconocido',
    anonymous = 'Anónimo',
    noAccess = 'No puedes usar esto.',
    openKey = 'Abrir chat',
    modes = {
        fade = 'Chat: los mensajes se desvanecen',
        always = 'Chat: siempre visible',
        hidden = 'Chat: solo al escribir',
    },
}
