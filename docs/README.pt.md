# Concept Chat

Um chat gratuito para FiveM da Concept Studio que substitui o recurso `chat` padrão. Os scripts feitos para o chat padrão continuam funcionando: os mesmos eventos, exports, templates, sugestões e modos. Além disso, cinco estilos, abas IC e OOC, sugestões de comandos que mostram seus valores e um editor dentro do jogo para todo o visual.

![Concept Chat: valores de comandos, estilos, o editor /editchat e o visual salvo](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · [Español](README.es.md) · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · Português

## O que tem

- Substitui direto o chat padrão: `chat:addMessage`, `chatMessage`, sugestões, templates, modos e `exports.chat` funcionam como antes
- Cinco estilos (classic, glass, depth, neon, minimal), três barras de digitação e um controle de opacidade do fundo
- Abas All, IC e OOC com contador; uma mensagem escrita na aba OOC sai como OOC
- Sugestões de comandos que mostram os valores enquanto você digita: jogadores, itens, veículos, clima ou os do próprio script
- Nomes de personagem do framework (ox_core, Qbox, QBCore, ESX pelo concept_bridge)
- `/me`, `/do`, `/ooc` e `/looc` opcionais, cada um local ou global
- `/editchat` para mudar cores, tamanho, desvanecer, linhas e largura ao vivo, salvo para você ou para o servidor todo
- `/clear`, histórico com rolagem, oito idiomas

Fica melhor com o [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), mas não precisa dele.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou mais recente (gratuito), iniciado antes do chat.
- Opcional: concept_ui, concept_hud.

## Instalação

1. Faça uma cópia da pasta `chat` padrão e remova-a (ou tire o `ensure` dela do `server.cfg`).
2. Coloque esta pasta em `resources` com o nome `chat`.
3. No `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Se o `server.cfg` tiver `set resources_useSystemChat true`, mude para `false`. Com `true` o servidor carrega o chat embutido do FiveM e pula a pasta `chat`.
5. Entre e digite `/cchatdemo`.

## Comandos

| Comando | Quem | O que faz |
| --- | --- | --- |
| T | todos | Abre o chat. Tab completa, Cima e Baixo trazem mensagens anteriores, Ctrl+Tab troca de aba |
| `/chatstyle` | todos | Escolhe um estilo: classic, glass, depth, neon, minimal |
| `/chatmode` | todos | Fade, always ou hidden |
| `/clear` | todos | Limpa o seu próprio chat |
| `/editchat` | todos, `concept_chat.edit` | O editor. Salvar para mim, ou para todos com o ACE |
| `/cchatdemo` | `concept_chat.demo` | Mostra o que o chat sabe fazer |
| `/cchattest` | `concept_chat.demo` | Testa tudo no jogo e escreve um relatório |
| `editchat reset` | console do servidor | Volta ao `config.lua` |

## Para scripts

Scripts feitos para o chat padrão não precisam de mudança. Uma sugestão pode listar os valores de um argumento; o chat padrão ignora esse campo, então dá para enviar sempre:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Todos os eventos, exports e hooks (em inglês): [SCRIPTS.md](SCRIPTS.md).

## Documentação

A descrição detalhada está em inglês: [Visual e editor](THEMES.md) · [Configuração](CONFIG.md) · [Para scripts](SCRIPTS.md) · [Solução de problemas](TROUBLESHOOTING.md).

## Suporte

Feito pela Concept Studio. Mais scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Dúvidas e novidades: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licença

Gratuito e de código aberto, MIT. É uma implementação própria: nenhum código do chat padrão, só os mesmos eventos e exports públicos. Fontes: SIL OFL 1.1, veja `THIRD_PARTY_LICENSES.md`.
