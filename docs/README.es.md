# Concept Chat

Un chat gratuito para FiveM de Concept Studio que sustituye al recurso `chat` por defecto. Los scripts escritos para el chat por defecto siguen funcionando: los mismos eventos, exports, plantillas, sugerencias y modos. Además tiene cinco estilos, pestañas IC y OOC, sugerencias de comandos que muestran sus valores y un editor dentro del juego para todo el aspecto.

![Concept Chat: valores de comandos, estilos, el editor /editchat y el aspecto guardado](images/preview.jpg)

[English](../README.md) · [Magyar](README.hu.md) · [Deutsch](README.de.md) · Español · [Français](README.fr.md) · [Italiano](README.it.md) · [Polski](README.pl.md) · [Português](README.pt.md)

## Qué incluye

- Sustituto directo del chat por defecto: `chat:addMessage`, `chatMessage`, sugerencias, plantillas, modos y `exports.chat` funcionan como antes
- Cinco estilos (classic, glass, depth, neon, minimal), tres barras de entrada y un control de opacidad del fondo
- Pestañas All, IC y OOC con contador; un mensaje escrito en la pestaña OOC sale como OOC
- Sugerencias de comandos que muestran sus valores al escribir: jugadores, objetos, vehículos, clima o los del propio script
- Nombres de rol del framework (ox_core, Qbox, QBCore, ESX a través de concept_bridge)
- `/me`, `/do`, `/ooc` y `/looc` opcionales, cada uno local o global
- `/editchat` para cambiar colores, tamaño, desvanecido, filas y ancho en vivo, guardado para ti o para todo el servidor
- `/clear`, historial con desplazamiento, ocho idiomas

Se ve mejor con [concept_ui](https://github.com/Concept-Studio-Scripts/concept_ui), pero no lo necesita.

## Requisitos

- [concept_bridge](https://github.com/Concept-Studio-Scripts/concept_bridge) 1.0.0 o superior (gratis), iniciado antes del chat.
- Opcional: concept_ui, concept_hud.

## Instalación

1. Haz una copia de la carpeta `chat` por defecto y quítala (o saca su `ensure` de `server.cfg`).
2. Pon esta carpeta en `resources` con el nombre `chat`.
3. En `server.cfg`:

   ```cfg
   ensure concept_bridge
   ensure chat
   add_ace group.admin concept_chat.demo allow
   add_ace group.admin concept_chat.edit allow
   ```

4. Si `server.cfg` tiene `set resources_useSystemChat true`, ponlo en `false`. Con `true` el servidor carga el chat integrado de FiveM y se salta la carpeta `chat`.
5. Entra y escribe `/cchatdemo`.

## Comandos

| Comando | Quién | Qué hace |
| --- | --- | --- |
| T | todos | Abre el chat. Tab completa, Arriba y Abajo recuperan mensajes anteriores, Ctrl+Tab cambia de pestaña |
| `/chatstyle` | todos | Elige un estilo: classic, glass, depth, neon, minimal |
| `/chatmode` | todos | Fade, always o hidden |
| `/clear` | todos | Vacía tu propio chat |
| `/editchat` | todos, `concept_chat.edit` | El editor. Guardar para mí, o para todos con el ACE |
| `/cchatdemo` | `concept_chat.demo` | Muestra lo que puede hacer el chat |
| `/cchattest` | `concept_chat.demo` | Lo prueba todo en el juego y escribe un informe |
| `editchat reset` | consola del servidor | Vuelve a `config.lua` |

## Para scripts

Los scripts escritos para el chat por defecto no necesitan cambios. Una sugerencia puede listar los valores de un argumento; el chat por defecto ignora ese campo, así que se puede enviar siempre:

```lua
TriggerClientEvent('chat:addMessage', -1, { color = { 255, 80, 80 }, args = { 'SERVER', 'Restart in 5 minutes' } })

TriggerEvent('chat:addSuggestion', '/garage', 'Open a garage', {
    { name = 'where', help = 'Which garage', options = { 'legion', 'pier', { value = 'airport', label = 'Airport' } } },
})
```

Todos los eventos, exports y hooks (en inglés): [SCRIPTS.md](SCRIPTS.md).

## Documentación

La descripción detallada está en inglés: [Aspecto y editor](THEMES.md) · [Configuración](CONFIG.md) · [Para scripts](SCRIPTS.md) · [Solución de problemas](TROUBLESHOOTING.md).

## Soporte

Hecho por Concept Studio. Más scripts: [store.conceptstudio.store](https://store.conceptstudio.store). Preguntas y novedades: [Discord](https://discord.com/invite/HPTZzHHwe6).

## Licencia

Gratis y de código abierto, MIT. Es una implementación propia: no usa código del chat por defecto, solo los mismos eventos y exports públicos. Fuentes: SIL OFL 1.1, ver `THIRD_PARTY_LICENSES.md`.
