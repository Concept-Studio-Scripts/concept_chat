# concept_chat, guia em português

[English README](../README.md) | A lista de eventos e exports está só no README em inglês.

Um chat para FiveM que substitui o resource `chat` padrão. Os scripts feitos para o chat padrão continuam funcionando sem mudanças: os mesmos eventos, exports, templates, sugestões e modos. É uma implementação própria, sem código do chat padrão.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 ou mais recente, iniciado antes do chat. O manifest declara ele como dependência, sem ele o chat não inicia.
- O que o bridge pede: artifacts do servidor 6116 ou mais recentes, OneSync, ox_lib e oxmysql (a partir do bridge 1.1.0).
- O framework é opcional. Sem framework, `Config.Names = 'character'` mostra o próximo item de `Config.Fallback`.
- Opcional: concept_ui, concept_hud (posição).

## Instalação

1. Tire o chat padrão: apague a pasta dele ou pare ele.
2. Instale o concept_bridge e o que ele precisa.
3. Coloque esta pasta em `resources` e renomeie para `chat`.
4. Ordem no `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # aqui o seu framework e inventário
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Se o `server.cfg` tiver `set resources_useSystemChat true`, mude para `false`. Com `true` o servidor carrega o chat embutido do FiveM.
6. No jogo: `/cchatdemo` mostra tudo, `/cchattest` (com concept_ui, `/cstest`) testa tudo e grava `selftest_results.md`.

A pasta também pode se chamar `concept_chat`. Aí o `provide 'chat'` cobre os resources com `dependency 'chat'`, mas `exports.chat:*` só funciona com a pasta chamada `chat`.

## Configuração

No começo do `config.lua`: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.Theme`, `Config.Accent`, `Config.NameColor`, `Config.CommandColor`, `Config.TextColor`, `Config.Scale`, `Config.Debug`. Mais abaixo: posição, tecla, esmaecimento, limite de mensagens e cooldown, `Config.Fallback` e `Config.NameFormat` (por exemplo `'[{id}] {name}'`), os comandos `/me`, `/do`, `/ooc`, `/looc` (desligados por padrão), sugestões de comandos (`Config.Suggestions`, `Config.SuggestValues`), chat_theme e anúncios do txAdmin. Se o OOC é global ou local é definido por `scope` em `Config.Commands`: `'global'` chega a todos, `'local'` só a quem está perto (dentro de `distance` metros). `/clear` limpa o seu próprio chat (`Config.ClearCommand`). As mensagens dos jogadores também vão para o console do servidor, como no chat padrão; `Config.ConsoleLog = false` desliga isso.

O `pt` é português do Brasil, escrito para soar natural em Portugal também, quando possível.

## Estilo, abas e editor

A lista de mensagens tem cinco estilos: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`); cada jogador troca com `/chatstyle`. `Config.Tabs` coloca as abas Tudo / IC / OOC acima das mensagens, Ctrl+Tab alterna. `Config.Input` escolhe a barra de digitação (`classic`, `slim`, `pill`) e `Config.Opacity` a força do fundo (0 = sem painel). `/editchat` ajusta tudo ao vivo: "Salvar para mim" vale só para o jogador, "Salvar para todos" exige o ACE `concept_chat.edit` (`chat_settings.json`; `editchat reset` no console volta ao config.lua). Rolagem: roda do mouse ou PageUp / PageDown.

## Concept Bridge

Os nomes dos personagens vêm do módulo `Framework` do bridge e as sugestões de `item` do módulo `Inventory`, então funciona qualquer framework e inventário que o bridge suporte. A linha de início mostra qual framework o bridge encontrou. O `dependency` do FiveM não verifica versões, então use o bridge 1.0.0 ou mais recente. No ESX o nome vem de `firstName` e `lastName`; se o seu ESX guarda em outro lugar, o chat mostra o próximo nome de `Config.Fallback`.

## Compatibilidade

Todos os eventos e exports do chat padrão (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` e os demais), `provide 'chat'` e temas `chat_theme`. ox_core, Qbox, QBCore, ESX ou sem framework, com ou sem concept_ui.

<!-- config-reference -->
## Referência de configuração

Cada opção do `config.lua`. Os comentários no arquivo explicam com mais detalhe.

| Chave | Padrão | O que faz |
|---|---|---|
| `Config.Locale` | `'en'` | Idioma (en, hu, de, fr, es, it, pl, pt) |
| `Config.Names` | `'character'` | Nome nas mensagens: character, player, both, id, anonymous |
| `Config.Theme` | `'default'` | default, midnight ou light |
| `Config.Accent` | `'#0055c4'` | Cor principal: barras, etiquetas, a linha neon |
| `Config.NameColor` | `'#0055c4'` | Etiqueta do nome dos jogadores |
| `Config.CommandColor` | `'#ffbe1e'` | Etiqueta CMD ao digitar um /comando |
| `Config.TextColor` | `''` | Texto das mensagens; '' = o do tema |
| `Config.Scale` | `1.0` | Tamanho do chat |
| `Config.Style` | `'classic'` | Estilo da lista: classic, glass, depth, neon, minimal |
| `Config.StyleCommand` | `'chatstyle'` | Comando do estilo próprio; false = nenhum |
| `Config.Input` | `'classic'` | Barra de entrada: classic, slim, pill |
| `Config.Opacity` | `100` | Intensidade dos fundos, 0 a 100 |
| `Config.EditCommand` | `'editchat'` | Comando do editor; false = sem editor |
| `Config.EditPermission` | `'concept_chat.edit'` | ACE que salva os ajustes para todos |
| `Config.PlayerSettings` | `true` | Ajustes próprios do jogador; false = só servidor |
| `Config.Tabs` | `enabled, mouse, ooc, modes` | Abas All, IC, OOC e o que conta como OOC |
| `Config.Tabs.routeByTab` | `true` | Uma mensagem normal na aba OOC sai como OOC, na IC como IC |
| `Config.Debug` | `false` | Mais linhas no console |
| `Config.Position` | `'top-left'` | top-left, middle-left ou bottom-left |
| `Config.HudPosition` | `'middle-left'` | Posição com concept_hud; false = manter Position |
| `Config.Key` | `'t'` | Tecla para abrir (pode mudar) |
| `Config.Mode` | `'fade'` | fade, always ou hidden |
| `Config.ModeCommand` | `'chatmode'` | Comando para trocar modo; false = off |
| `Config.FadeSeconds` | `9` | Segundos antes de sumir |
| `Config.MaxMessages` | `100` | Mensagens mantidas na lista |
| `Config.CooldownMs` | `600` | Mínimo de ms entre duas mensagens (servidor) |
| `Config.Fallback` | `{ 'rp', 'player' }` | Nomes reserva se faltar o principal |
| `Config.NameFormat` | `'{name}'` | Modelo: {name}, {id}, {rp}, {player}, {steam} |
| `Config.Commands` | `me, do, ooc, looc (off)` | /me /do /ooc /looc embutidos com distância e cor |
| `Config.SuggestValues` | `players, items, vehicles, weather` | Listas de valores sugeridas pelo chat |
| `Config.Suggestions` | `{}` | Ajuda e valores para comandos sem descrição |
| `Config.Demo` | `{ command = 'cchatdemo', permission = 'concept_chat.demo' }` | Comando /cchatdemo e ACE; false remove |
| `Config.Selftest` | `{ enabled = true, command = 'cchattest', combined = 'cstest', permission = 'concept_chat.demo' }` | Autoteste /cchattest e /cstest, grava selftest_results.md/.json |
| `Config.ChatThemes` | `true` | Carregar chat_theme de outros recursos |
| `Config.TxAdminAnnouncements` | `false` | Mostrar avisos do txAdmin no chat |
| `Config.Text` | `{}` | Trocar palavras do arquivo de idioma |
<!-- /config-reference -->

## Perguntas frequentes e problemas

- O chat não inicia e o console diz `Could not find dependency concept_bridge`: falta o bridge, a pasta dele tem outro nome ou ele parou com erro. Chame a pasta de `concept_bridge`, ponha `ensure concept_bridge` acima de `ensure chat` e veja os erros do bridge (muitas vezes falta ox_lib, oxmysql ou OneSync).
- O console diz que outro resource chamado chat está rodando: o chat padrão ainda inicia. Tire ele e chame esta pasta de `chat`.
- Um script dá `No such export addMessage in resource chat`: a pasta ainda se chama `concept_chat`. Renomeie para `chat`.
- Aparece o nome do FiveM em vez do personagem: o personagem ainda não carregou ou o bridge não encontrou framework. Veja `framework:` na linha de início e inicie o framework antes do bridge.
- O `/me` aparece duas vezes: outro script já tem. Deixe `Config.Commands.me.enabled = false`.
- O `/editui` não muda as cores do chat: de propósito, o chat tem as suas. Elas ficam no `/editchat` ou em `Config.Accent` e nas linhas ao lado.
- A linha de início nunca aparece: tem `set resources_useSystemChat true` no `server.cfg`. Mude para `false`.
- O `/cchatdemo` diz que você não tem acesso: `add_ace group.admin concept_chat.demo allow` ou `Config.Demo.permission = false`.
- Depois de atualizar, o console mostra `attempt to call a nil value` em `client/main.lua`: o servidor ainda usa a lista de arquivos antiga. Rode `refresh` e depois `ensure chat` no console do servidor, ou reinicie o servidor.
- As mensagens ficam sem a etiqueta de nome no Qbox ou ESX: atualize para esta versão. qbx_chat_theme e esx_chat_theme podem manter a folha de estilo (ela pode mudar a fonte), mas não a linha da mensagem.

## Suporte e licença

Suporte: [Discord](https://discord.com/invite/HPTZzHHwe6). Mais scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Código: MIT. Fontes: SIL OFL 1.1, veja `THIRD_PARTY_LICENSES.md`.
