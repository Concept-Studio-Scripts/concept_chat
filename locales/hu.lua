-- Hungarian. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['hu'] = {
    placeholder = 'Írj valamit, vagy / a parancsokhoz',
    say = 'ÍRÁS',
    command = 'PARANCS',
    unknownCommand = 'Ismeretlen parancs',
    anonymous = 'Névtelen',
    noAccess = 'Ehhez nincs jogod.',
    openKey = 'Chat megnyitása',
    modes = {
        fade = 'Chat: az üzenetek elhalványulnak',
        always = 'Chat: mindig látszik',
        hidden = 'Chat: csak írás közben',
    },
}
