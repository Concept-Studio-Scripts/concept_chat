-- Polish. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['pl'] = {
    placeholder = 'Napisz coś lub / aby użyć komend',
    say = 'MÓW',
    command = 'KOMENDA',
    unknownCommand = 'Nieznana komenda',
    anonymous = 'Anonim',
    noAccess = 'Nie możesz tego używać.',
    openKey = 'Otwórz czat',
    modes = {
        fade = 'Czat: wiadomości znikają',
        always = 'Czat: zawsze widoczny',
        hidden = 'Czat: tylko podczas pisania',
    },
}
