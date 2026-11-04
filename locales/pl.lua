-- Polish. Pick the language with Config.Locale.
CC = CC or {}
CC.Locales = CC.Locales or {}
CC.Locales['pl'] = {
    placeholder = 'Napisz wiadomość lub wpisz /, by użyć komendy',
    say = 'CZAT',
    command = 'KOMENDA',
    unknownCommand = 'Nieznana komenda',
    anonymous = 'Anonim',
    noAccess = 'Nie masz do tego uprawnień.',
    openKey = 'Otwórz czat',
    modes = {
        fade = 'Czat: wiadomości znikają',
        always = 'Czat: zawsze widoczny',
        hidden = 'Czat: tylko podczas pisania',
    },
    tabs = { all = 'Wszystko', ic = 'IC', ooc = 'OOC' },
    style = 'Styl czatu: %s',
}
