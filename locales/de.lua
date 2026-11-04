-- German. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['de'] = {
    placeholder = 'Nachricht schreiben oder / für Befehle',
    say = 'CHAT',
    command = 'BEFEHL',
    unknownCommand = 'Unbekannter Befehl',
    anonymous = 'Anonym',
    noAccess = 'Dafür hast du keine Berechtigung.',
    openKey = 'Chat öffnen',
    modes = {
        fade = 'Chat: Nachrichten verblassen',
        always = 'Chat: immer sichtbar',
        hidden = 'Chat: nur beim Schreiben',
    },
    tabs = { all = 'Alle', ic = 'IC', ooc = 'OOC' },
    style = 'Chat-Stil: %s',
}
