# concept_chat, guía en español

[English README](../README.md) | La lista de eventos y exports está solo en el README en inglés.

Un chat para FiveM que sustituye al resource `chat` por defecto. Los scripts hechos para el chat por defecto siguen funcionando sin cambios: los mismos eventos, exports, plantillas, sugerencias y modos. Es una implementación propia, sin código del chat por defecto.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o superior, iniciado antes que el chat. El manifest lo declara como dependencia, sin él el chat no arranca.
- Lo que pide el bridge: artifacts del servidor 6116 o superiores, OneSync, ox_lib y oxmysql (desde el bridge 1.1.0).
- El framework es opcional. Sin framework, `Config.Names = 'character'` muestra la siguiente opción de `Config.Fallback`.
- Opcional: concept_ui (tema compartido), concept_hud (posición).

## Instalación

1. Quita el chat por defecto: borra su carpeta o páralo.
2. Instala concept_bridge y lo que necesita.
3. Pon esta carpeta en `resources` y renómbrala a `chat`.
4. Orden en `server.cfg`:

   ```cfg
   ensure oxmysql
   ensure ox_lib
   # aquí tu framework y tu inventario
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

5. Si `server.cfg` tiene `set resources_useSystemChat true`, cámbialo a `false`. Con `true` el servidor carga el chat integrado de FiveM.
6. En el juego: `/cchatdemo` lo enseña todo y `/cchattest` (con concept_ui, `/cstest`) lo prueba todo y escribe `selftest_results.md`.

La carpeta también puede llamarse `concept_chat`. Entonces `provide 'chat'` cubre los resources con `dependency 'chat'`, pero `exports.chat:*` solo funciona con la carpeta llamada `chat`.

## Configuración

Al principio de `config.lua`: `Config.Locale` (en, hu, de, es, fr, it, pl, pt), `Config.Names` (`character`, `player`, `both`, `id`, `anonymous`), `Config.FollowUiTheme`, `Config.Theme`, `Config.Accent`, `Config.Scale`, `Config.Debug`. Más abajo: posición, tecla, desvanecido, límite de mensajes y cooldown, `Config.Fallback` y `Config.NameFormat` (por ejemplo `'[{id}] {name}'`), los comandos `/me`, `/do`, `/ooc`, `/looc` (desactivados por defecto), sugerencias de comandos (`Config.Suggestions`, `Config.SuggestValues`), chat_theme y anuncios de txAdmin.

## Estilo, pestañas y editor

La lista de mensajes tiene cinco estilos: `classic`, `glass`, `depth`, `neon`, `minimal` (`Config.Style`); cada jugador cambia con `/chatstyle`. `Config.Tabs` pone las pestañas Todo / IC / OOC sobre los mensajes, Ctrl+Tab cambia entre ellas. `Config.Input` elige la barra de escritura (`classic`, `slim`, `pill`) y `Config.Opacity` la fuerza del fondo (0 = sin panel). `/editchat` lo ajusta todo en directo: "Guardar para mí" vale solo para el jugador, "Guardar para todos" necesita el ACE `concept_chat.edit` (`chat_settings.json`; `editchat reset` en la consola vuelve a config.lua). Desplazar: rueda del ratón o RePág / AvPág.

## Concept Bridge

Los nombres de personaje salen del módulo `Framework` del bridge y las sugerencias de `item` de su módulo `Inventory`, así que funciona cualquier framework e inventario que el bridge soporte. La línea de arranque muestra qué framework encontró el bridge. `dependency` en FiveM no comprueba versiones, así que usa el bridge 1.0.0 o superior. Con ESX el nombre sale de `firstName` y `lastName`; si tu ESX lo guarda en otro sitio, el chat muestra el siguiente nombre de `Config.Fallback`.

## Compatibilidad

Todos los eventos y exports del chat por defecto (`chat:addMessage`, `chatMessage`, `chat:addSuggestion`, `chat:addTemplate`, `chat:clear`, `addMessage`, `registerMessageHook`, `registerMode` y el resto), `provide 'chat'` y temas `chat_theme`. ox_core, Qbox, QBCore, ESX o sin framework, con o sin concept_ui.

## Preguntas frecuentes y problemas

- El chat no arranca y la consola dice `Could not find dependency concept_bridge`: falta el bridge, su carpeta tiene otro nombre o se paró con un error. Llama a la carpeta `concept_bridge`, pon `ensure concept_bridge` encima de `ensure chat` y mira los errores del bridge (suele faltar ox_lib, oxmysql o OneSync).
- La consola dice que hay otro resource llamado chat: el chat por defecto sigue arrancando. Quítalo y llama a esta carpeta `chat`.
- Un script da `No such export addMessage in resource chat`: la carpeta sigue llamándose `concept_chat`. Renómbrala a `chat`.
- Sale el nombre de FiveM en vez del personaje: el personaje aún no ha cargado o el bridge no encontró framework. Mira `framework:` en la línea de arranque e inicia el framework antes del bridge.
- `/me` sale dos veces: otro script ya lo tiene. Deja `Config.Commands.me.enabled = false`.
- El chat ignora `Config.Theme`: concept_ui está activo y el chat lo sigue. `Config.FollowUiTheme = false`.
- La línea de arranque nunca aparece: hay `set resources_useSystemChat true` en `server.cfg`. Ponlo en `false`.
- `/cchatdemo` dice que no tienes acceso: `add_ace group.admin concept_chat.demo allow` o `Config.Demo.permission = false`.
- Tras actualizar, la consola muestra `attempt to call a nil value` en `client/main.lua`: el servidor sigue con la lista de archivos antigua. Ejecuta `refresh` y luego `ensure chat` en la consola del servidor, o reinicia el servidor.
- Los mensajes no tienen etiqueta de nombre en Qbox o ESX: actualiza a esta versión. qbx_chat_theme y esx_chat_theme pueden mantener su hoja de estilos (puede cambiar la fuente), pero ya no la fila del mensaje.

## Soporte y licencia

Soporte: [Discord](https://discord.com/invite/HPTZzHHwe6). Más scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Código: MIT. Fuentes: SIL OFL 1.1, ver `THIRD_PARTY_LICENSES.md`.
