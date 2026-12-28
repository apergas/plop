# Versión 0.6.3: seguir jugando, el silencio fuera del juego y ver cómo se pierde

> **Salió dentro de la 0.7.0.** La 0.6.3 no llegó a publicarse: sus cuatro cambios se programaron en la rama de la 0.7.0. Por eso aquí son M-34 a M-37 (antes M-31 a M-34, números que la 0.7.0 ya usaba).

La 0.6.3 de *¡Plop!* recoge lo que encontró el bot de QA en la 0.6.1 y lo que el usuario notó jugando en el móvil. Son cuatro cambios pequeños:

- **«Seguir» entra jugando.** El tarro guardado vuelve sin el menú de pausa.
- **El sonido suena solo si se está mirando el juego.** El usuario cambiaba a WhatsApp para escuchar un audio y se oían a la vez el audio y la música del juego.
- **Se ve cómo se perdió.** La ventana del final sale un segundo después y tapaba el tarro al momento.
- **Se arregla un error de Godot que salía a veces al usar Romper.**

Cubre M-34, M-35, M-36 y M-37 del [documento maestro](../../documento-maestro.md). Empieza con la 0.6.2 en `develop`. Lo pidió el usuario el 2026-12-14.

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Qué número tiene? | **0.6.3**, otro arreglo sobre la 0.6. No hay reglas nuevas ni cambia el equilibrio |
| «Seguir» desde el título: ¿cómo arranca el tarro? | **Al momento**, sin pausa ni cuenta atrás (elegido por el usuario). No cae nada por sí solo: la criatura de arriba espera al dedo, así que no hay prisa |
| ¿Qué sonido se calla al salir del juego? | **Todo**: la música y los efectos, en el título, en la partida y en la pausa |
| ¿Cuándo se calla? | En la web, **cuando la página se oculta** (`visibilitychange` a `hidden`: otra app, otra pestaña, la pantalla de inicio del móvil, la pantalla apagada). En el ordenador, **cuando la ventana pierde el foco o se minimiza**. Vuelve al volver |
| ¿Cómo se calla y cómo vuelve? | **Se calla al momento y vuelve con un fundido corto** (0,2 s) al volumen de las opciones. Al principio se pensó en bajar también con fundido, pero en la web una página oculta para el bucle de Godot y ese fundido no llegaría a correr. Las opciones no cambian |
| ¿Y la pausa abierta con el botón? | **Como ahora:** la música sigue sonando bajo la pausa. Solo se calla cuando no se está mirando el juego |
| La ventana del final, ¿cuándo sale? | **1 segundo después de perder** (elegido por el usuario). Durante ese segundo el tarro se ve congelado, con la línea de peligro en rojo, y no se puede tocar nada. Lo demás sigue pasando en el momento de perder: el sonido, el récord, el guardado y olvidar el tarro guardado |
| ¿Y en autoplay? | Recibe el final de la partida en el momento de perder, como ahora; la ventana espera igual. Nada de lo que imprime cambia |
| El error de Romper | **Se busca la causa y se arregla.** Si la causa está en una regla pura, el arreglo trae un test que falla sin él |
| Lo demás del feedback del bot | **Se queda como está.** El alto contraste que solo se nota en los botones es lo que define el design system. El «+60» se lee bien, según el propio bot. La recarga se arregló en la 0.6.2 |

## M-34 · «Seguir» entra jugando

- `Game.resume_round()` deja de abrir la pausa. El tarro reconstruido corre al momento: la física, el reloj de la partida y la criatura que espera arriba, si la hay.
- `TitleScreen` no cambia: «Seguir» sigue creando un `Game` y llamando a `resume_round()`.
- `--autoplay-resume` sigue igual: guarda el tarro a los 20 s, lo lee del archivo y sigue jugando. `Tarro guardado:` y `Tarro leído:` siguen comparándose.

## M-35 · El silencio fuera del juego

- **El `AudioDirector`** gana un estado «fuera» (`set_away(bool)`). Al entrar en él, la música y los efectos se callan al momento; al salir, los sube a sus volúmenes en 0,2 s. Mientras está fuera:
  - un efecto nuevo no suena;
  - un cambio de melodía se hace igual, pero no se oye hasta volver;
  - `set_volumes()` guarda los volúmenes nuevos sin subirlos.
  En autoplay y sin reproducción (headless o `--write-movie`) sigue siempre callado, como ahora.
- **Una pieza nueva de `TitleScreen`** detecta cuándo se sale del juego. `TitleScreen` es quien tiene el `AudioDirector`, así que la pieza funciona también fuera de la partida. Avisa con una señal y `TitleScreen` llama a `set_away()`:
  - en la web, escucha `visibilitychange` (como `PageLeave` en la 0.6.2);
  - en el ordenador, usa las notificaciones de foco y de app en pausa de Godot.

  `Game` no cambia; perder el foco sigue abriendo la pausa, como ahora.
- **El puente de QA** (`window.plop`, solo con `?qa`) publica un campo nuevo, `away` (`true` mientras el sonido está fuera). El formato sigue siendo `"v": 1`, porque solo se añade un campo.

## M-36 · Ver cómo se perdió

- `Game._lose()` hace todo lo de ahora al momento menos crear la `EndWindow`, que llega 1 s después con un temporizador del árbol. La línea de peligro se queda en rojo, a 1,0, en lugar de apagarse.
- Durante ese segundo no pasa nada al tocar:
  - no hay criatura que soltar;
  - las ayudas están apagadas;
  - la pausa no se abre porque la partida ya acabó.
- Si en ese segundo se sale al título o la página se va, la ventana no llega a crearse y no hay ningún error.

## M-37 · El error de Godot al usar Romper

- El bot lo vio una vez en cuatro pruebas `completa`, 0,1 s después del tercer Romper seguido: `ERROR: Condition "p_child->data.parent != this" is true. at: remove_child (scene/main/node.cpp:1751)`. La partida siguió normal.
- Se busca, con `boost:systematic-debugging`, qué camino quita dos veces la misma criatura o quita una que ya no es hija del `Jar`:
  - `Jar._remove()`, con sus llamadas desde `Jar.merge()`, `Jar.vanish()` y `Jar.break_creature()`;
  - `MergeWatcher.step()`;
  - `Game.break_creature()` y `BreakPicker`.
- Se arregla en ese camino, no tapando el error (por ejemplo, con un `if body.get_parent() == self` que lo esconda).
- Si no se puede reproducir, el plan dice qué se probó, y la pieza que quita las criaturas comprueba y avisa con un `push_warning` que nombre el camino, para que el bot lo atrape la próxima vez.

## Cómo se comprueba

- **GUT, los dos checks del design system y el autoplay**, como siempre:
  - 20 partidas, para ver que el equilibrio no se mueve;
  - el par de `--autoplay-resume`;
  - el tour de los menús.
- **El bot de QA** (`recreo/plop/bot.py`), prueba `completa` contra la build local. Se le añaden tres comprobaciones:
  - tras «Seguir» en el título, la pantalla es `game`, no `pause`, y deja de anotar «Pausa inesperada»;
  - al perder, la pantalla sigue siendo `game` durante algo menos de 1 s y luego pasa a `end`;
  - al simular que la página se oculta (cambiando `document.visibilityState` y mandando `visibilitychange`), `away` pasa a `true`, y vuelve a `false` al mostrarla.
- **Que no se oiga de verdad en el móvil** lo confirma el usuario después de publicar.
