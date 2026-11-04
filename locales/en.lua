-- English. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['en'] = {
    placeholder = 'Say something or type / for commands',
    say = 'SAY',
    command = 'CMD',
    unknownCommand = 'Unknown command',
    anonymous = 'Anonymous',
    noAccess = 'You may not use this.',
    openKey = 'Open chat',
    modes = {
        fade = 'Chat: messages fade',
        always = 'Chat: always visible',
        hidden = 'Chat: only while typing',
    },
    tabs = { all = 'All', ic = 'IC', ooc = 'OOC' },
    style = 'Chat style: %s',
}
