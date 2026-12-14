# Versión 0.6.2: el tarro se guarda al salir de la página

La 0.6.2 de *¡Plop!* arregla un fallo de la versión web que encontró el bot de QA de la 0.6.1: **recargar la página o cerrar la pestaña a mitad de partida pierde todo lo jugado desde la última pausa.** El título ofrece «Seguir», pero con el tarro de la última vez que se abrió la pausa (el bot midió 3377 puntos y 6 criaturas antes de recargar, y 1968 puntos y 5 criaturas después), o sin tarro si nunca se pausó.

Cubre M-30 del [documento maestro](../../documento-maestro.md).

## Por qué pasa

- En el ordenador, cerrar la ventana (`NOTIFICATION_WM_CLOSE_REQUEST`) y perder el foco (`Game.FOCUS_LOST`) guardan el tarro (`Game.keep_round()`). En la web, una recarga o una pestaña cerrada no mandan ninguna de las dos.
- Además, en la web `user://` es IndexedDB: Godot escribe el archivo en la memoria y lo pasa a IndexedDB **en el fotograma siguiente** (`OS_Web::main_loop_iterate`, `godot_js_os_fs_sync`), y de forma asíncrona. Una página que se recarga o se cierra no llega a terminarlo: se probó a empezar la escritura en el mismo momento (`GodotFS.sync()`), y el aviso llegaba y la escritura empezaba, pero nunca acababa antes de que la página se fuera. Guardar en `user://` no basta.

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Qué número tiene? | **0.6.2,** un arreglo sobre la 0.6.1 |
| ¿Cuándo se guarda? | **Cuando la página se oculta (`visibilitychange` a `hidden`) o se deja (`pagehide`).** Los navegadores mandan los dos al recargar, al cerrar la pestaña, al cambiar de pestaña y al ir a la pantalla de inicio del móvil; `beforeunload` y `unload` no llegan siempre en el móvil. No se guarda cada pocos segundos: los dos avisos cubren todas las salidas y no escriben de más |
| ¿Qué se guarda? | **Lo mismo que al abrir la pausa:** `Game.keep_round()`. No se abre la pausa (perder el foco ya la abre, como en el ordenador) |
| ¿Cómo sobrevive el guardado a la página que se va? | **En la web, `SaveStore` escribe cada guardado también en el `localStorage` del navegador,** con el mismo texto, a la vez que en `user://`. `localStorage` es síncrono: lo escrito está ahí aunque la página se vaya justo después. Al cargar, en la web se lee primero esa copia, que nunca es más vieja que el archivo (cada guardado escribe las dos); si no está (una partida guardada antes de la 0.6.2), se lee el archivo como siempre. Una copia dañada se trata como un archivo dañado: se guarda como `.bak` y no se aplica |
| ¿Dónde va el código? | **En una pieza nueva de `Game`, `PageLeave`** (`scripts/game/page_leave.gd`), un nodo que fuera de la web no hace nada. Avisa con una señal (`leaving`) que `Game` conecta a `keep_round()`. `Game` crece solo unas líneas. La copia en `localStorage` va en `SaveStore`, que es quien lee y escribe el guardado |
| ¿Y los flags? | No hay ninguno nuevo. `OS.has_feature("web")` no es un flag |
| ¿Tests? | **No:** no cambia ninguna regla pura. Se comprueba con el autoplay (que no cambie nada en el ordenador) y con el bot de QA en la web |

## Cómo se comprueba

- GUT, los dos checks del design system y el autoplay, como siempre.
- El bot de QA, prueba `completa` contra la build local: su nota de «Recargar sin pausar» dice **«guarda el tarro»**, con los mismos puntos y criaturas antes y después de recargar.
