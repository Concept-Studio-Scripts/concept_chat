-- German. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['de'] = {
    placeholder = 'Schreib etwas oder / für Befehle',
    say = 'SAGEN',
    command = 'BEFEHL',
    unknownCommand = 'Unbekannter Befehl',
    anonymous = 'Anonym',
    noAccess = 'Das darfst du nicht verwenden.',
    openKey = 'Chat öffnen',
    modes = {
        fade = 'Chat: Nachrichten blenden aus',
        always = 'Chat: immer sichtbar',
        hidden = 'Chat: nur beim Schreiben',
    },
}
