-- Spanish. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['es'] = {
    placeholder = 'Escribe un mensaje o / para comandos',
    say = 'CHAT',
    command = 'COMANDO',
    unknownCommand = 'Comando desconocido',
    anonymous = 'Anónimo',
    noAccess = 'No tienes permiso para esto.',
    openKey = 'Abrir chat',
    modes = {
        fade = 'Chat: los mensajes se desvanecen',
        always = 'Chat: siempre visible',
        hidden = 'Chat: solo al escribir',
    },
    tabs = { all = 'Todo', ic = 'IC', ooc = 'OOC' },
    style = 'Estilo del chat: %s',
}
