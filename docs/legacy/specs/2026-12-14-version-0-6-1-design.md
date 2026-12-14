# Versión 0.6.1: el QA en el navegador

La 0.6.1 de *¡Plop!* no cambia nada de lo que ve el jugador. Añade una forma de revisar el juego como lo usa la gente: **un bot de Playwright** abre la versión web en Chromium, juega con clics y arrastres reales, recorre los menús, recarga la página a mitad de partida y deja un informe.

El bot vive en la carpeta de QA del usuario, `C:\Users\peixe\Claude Code\recreo`, junto al de Penombra, y usa el mismo motor (`recreo/motor/`). Los resultados de cada revisión se guardan allí, no en este repositorio. Para que el bot sepa qué pasa dentro del lienzo de Godot, el juego publica su estado en `window.plop`, **solo en la web y solo cuando la URL lo pide** (`?qa`).

Cubre M-28 y M-29 del [documento maestro](../../documento-maestro.md). Empieza cuando la 0.6.0 está en `develop`. Lo pidió el usuario el 2026-12-14: «a partir de ahora, cuando tengas que probar una implementación, quiero que uses Playwright».

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Qué número tiene? | **0.6.1.** No hay ninguna regla nueva ni ningún cambio visible: es una herramienta de revisión |
| ¿Dónde vive el bot? | **En `recreo/plop/`,** como `recreo/penombra/`, con el motor común. recreo no es un repositorio de git: lo de allí no se hace commit desde aquí |
| ¿Cómo ve el bot el juego? | **Por un puente de lectura, `window.plop`,** que publica el juego. Mirar píxeles sería frágil: en el lienzo no hay botones del DOM ni texto que leer |
| ¿Cómo juega el bot? | **Con el ratón real de Playwright** (clic, pulsar, arrastrar y soltar) sobre el lienzo, en coordenadas de pantalla. El puente **no** tiene acciones: así se prueban los controles de verdad |
| ¿Cuándo existe el puente? | **Solo en la web y con `?qa` en la URL.** Sin eso no se crea ningún nodo ni se toca `window`. Un jugador nunca lo ve |
| ¿Cómo se lee `?qa`? | **Por `RunFlags`,** que sigue siendo lo único que lee los flags. En la web, la consulta de la URL se convierte en flags: `?qa&seed=5` vale `--qa --seed=5`. En el ordenador, `-- --qa` crea el puente, pero sin `window` no publica nada |
| ¿Qué build se prueba? | **El local** (`build/web`, servido por el motor) al revisar una versión; **el publicado** (https://apergas.github.io/plop/?qa) después de desplegar, con una pasada corta |
| ¿Y la caché del service worker? | **Se bloquea en el bot** (`service_workers="block"`): si no, el perfil del bot seguiría sirviendo la versión anterior |
| ¿Con ventana o sin ella? | **Se mide primero.** Si Chromium sin ventana mueve el juego a 20 fps o más, se usa sin ventana desde las herramientas. Si no, las partidas largas se lanzan con ventana desde el panel Terminal, como en Penombra |
| ¿Sustituye al autoplay o a GUT? | **No.** GUT prueba las reglas y el autoplay de Godot mide el equilibrio. El bot añade lo que ninguno de los dos ve: WebGL, el ratón en el lienzo, los menús, el guardado del navegador y la recarga |

## 1. El puente de QA en el juego (M-28)

### Los flags desde la URL

- `RunFlags` gana `QA := "--qa"` y `qa() -> bool`.
- En la web (`OS.has_feature("web")`), `RunFlags` lee `location.search` con `JavaScriptBridge` y lo convierte en flags con una función pura, `RunFlags.from_query(query: String) -> PackedStringArray`:
  - `?qa` da `--qa`;
  - `?qa&seed=5` da `--qa` y `--seed=5`;
  - `?` vacío, o una consulta sin nada, da una lista vacía.

  Solo se aceptan `qa`, `seed` y `touch`. El autoplay **no** se puede activar desde la URL.
- Fuera de la web, nada cambia: los flags siguen viniendo de `OS.get_cmdline_user_args()`.

### El nodo `QaBridge`

Es nuevo (`scripts/qa/qa_bridge.gd`), un nodo hijo de `TitleScreen`, que lo crea solo si `RunFlags.qa()` es verdad.

- Cada 0,1 s escribe en `window.plop` (con `JavaScriptBridge.get_interface("window")`) una cadena JSON con el estado, y suma uno a `window.plopTick`.
- Lo que publica (versión `1` del formato, en `"v"`):
  - **`screen`**: `title`, `game`, `pause`, `options`, `album`, `confirm`, `end` o `picking` (Romper eligiendo). La ventana de encima manda.
  - **`buttons`**: los botones visibles y que se pueden pulsar, con su texto y su rectángulo en píxeles de la ventana de Godot (`{text, x, y, w, h}`). Así el bot pulsa «Seguir», «Jugar», «Álbum», «Cambiar» o «Romper» por su texto, como hace `pulsar_boton` con Penombra.
  - **`size`**: el tamaño de la ventana de Godot en píxeles, para que el bot lo pase a las coordenadas CSS del lienzo.
  - **`fps`**: `Engine.get_frames_per_second()`.
  - En partida:
    - `score`, `best`, `time`;
    - `waiting` y `next` (niveles);
    - `breaks` y `swaps`;
    - `danger` (el tiempo contado);
    - `lost`;
    - `jar`: los límites del tarro en pantalla (las dos paredes y la boca, con `Jar.screen_point()`);
    - `creatures`: `{level, x, y, r}` en pantalla, sin las que se ha llevado una fusión.
  - **`version`**: `application/config/version`.
- No guarda nada, no cambia nada del juego y no escucha nada de JavaScript.
- **Cómo lee la partida:** `TitleScreen` le pasa el `Game` cuando lo crea (`QaBridge.watch(game)`) y `null` cuando vuelve al título. El puente lee los campos públicos de `Game` (su `GameState` y su `Jar`). No es su dueño ni los cambia.
- **`Game` no crece:** tiene 492 líneas. Lo que haga falta leer y no sea público se expone como un getter de una línea, nunca como lógica nueva dentro de `Game`.

### Lo que no cambia

Las reglas, `save.json`, `SaveData`, la física, el HUD, los textos, el sonido, el autoplay y lo que imprime. El export web sigue siendo el mismo preset. `QaBridge` va en el export: no pesa nada cuando no se crea.

## 2. El bot de Plop en recreo (M-29)

Todo esto vive en `C:\Users\peixe\Claude Code\recreo\` y no se hace commit desde aquí.

### El motor común (`recreo/motor/`)

Los cambios no rompen a Penombra: su `bot.py` sigue funcionando sin tocarlo.

- **`--url`:** sustituye la `url` del juego, por ejemplo para el build local.
- **`--servir <carpeta>`:** levanta un servidor estático de esa carpeta en un hilo (`http.server`, con `.wasm` como `application/wasm`) en un puerto libre y abre la URL local.
- **`Juego.service_workers`** (por defecto `"allow"`): Plop lo pone a `"block"`.
- **`Juego.argumentos(ap)`:** un gancho para que cada juego añada sus flags. Plop añade `--prueba`.
- **Errores de la consola:** el motor anota en el registro cada `console.error` y cada `pageerror` de la página, y los cuenta al final.

### `recreo/plop/`

Tiene la misma forma que `penombra/`: `bot.py`, `instrucciones.md`, `feedback.md`, `perfil/`, `logs/`, `videos/` y, nueva, `informes/`.

- **`bot.py`** es una subclase de `Juego`:
  - `viewport` es el de un móvil en vertical (360 × 740);
  - `url` es `https://apergas.github.io/plop/?qa`;
  - `listo_js` espera a que exista `window.plop`;
  - lee `JSON.parse(window.plop)` en cada paso y pasa las coordenadas de Godot a las del lienzo (con `getBoundingClientRect()` del `canvas`).
- **Cómo juega:**
  - para soltar, apunta (pulsar, arrastrar y soltar) sobre la criatura del mismo nivel que la que espera y que esté más alta; si no hay ninguna, sobre la más pequeña; y si el tarro está vacío, al centro;
  - usa Cambiar cuando «Siguiente» tiene pareja y la que espera no;
  - usa Romper cuando el peligro pasa de 1 s, y entonces pulsa la criatura más alta;
  - es la misma idea que `GameAutoplay`, pero con el ratón.
- **`--prueba`** elige qué hace:
  - **`humo`** (unos 2 min): carga, el puente aparece, se juega una partida corta y no hay errores en la consola;
  - **`completa`** (la de revisar una versión):
    1. **Arranque:** carga sin errores; `version` es la esperada (`--version-esperada`).
    2. **Menús:** abre el Álbum y lo cierra; abre Opciones, cambia el alto contraste y lo deja como estaba; vuelve al título.
    3. **Partida:** juega hasta perder, usando las ayudas. Anota los puntos, la criatura más grande, la duración, los usos de Romper y Cambiar y los fps medio y mínimo.
    4. **Pausa:** a los 20 s de la segunda partida pulsa la pausa y luego «Seguir».
    5. **Recarga:** a los 30 s **recarga la página**. El título tiene que ofrecer «Seguir» y, al pulsarlo, la partida vuelve con los mismos puntos y el mismo número de criaturas.
    6. **Final:** al perder sale la ventana del final; pulsa jugar otra vez y la partida nueva empieza con 0 puntos.
  - **`libre`:** juega partidas hasta que se acabe `--minutos`, como el bot de Penombra.
- **El informe:** cada pasada escribe `informes/<fecha>-<hora>-<versión>.md` con:
  - una tabla de comprobaciones (✅ o ❌, con el motivo);
  - los números de cada partida y sus medias;
  - los errores de la consola;
  - capturas en `informes/capturas/<misma marca>/`: el título, el álbum, las opciones, un tarro a medias, la pausa y el final;
  - los enlaces al vídeo y al registro.

  El código de salida es 0 si todo es ✅ y 1 si algo falla.
- **`instrucciones.md`:** cómo lanzarlo, qué publica `window.plop`, los resultados de las pruebas y lo pendiente, como en Penombra.
- **`feedback.md`:** las notas para el juego que salgan de jugar (con la misma forma que el de Penombra).
- **`recreo/CLAUDE.md`:** la sección de bots nombra `plop/`, los ganchos nuevos del motor y `informes/`.

### La primera medición

Antes de escribir el bot entero se mide cuánto va el juego en Chromium:

- con Playwright, sin ventana (con el WebGL por software que trae) y con ventana;
- abriendo el build local con `?qa`, durante 30 s de partida, leyendo `fps` del puente.

El resultado se anota en `recreo/plop/instrucciones.md` y decide cómo se lanza la prueba `completa`:

- **20 fps o más sin ventana:** desde las herramientas, sin ventana.
- **Menos:** con ventana, desde el panel Terminal del usuario (`run_in_terminal`), esperando al final del registro.

## 3. La revisión con el bot

- **Una skill nueva del proyecto, `plop-qa`** (`.claude/skills/plop-qa/SKILL.md`), dice:
  - cómo exportar y lanzar el bot contra el build local;
  - cómo lanzarlo contra el publicado;
  - dónde queda el informe;
  - cómo leerlo.
- **Cuándo se usa:**
  - al final de cada versión, antes de la release: la prueba `completa` contra el build local;
  - después de desplegar en Pages: la prueba `humo` contra la URL publicada, con `--version-esperada`;
  - en una tarea que cambie algo que se vea en la web, si quien revisa lo pide.
- **`CLAUDE.md`:**
  - en Tests: el bot de recreo es la revisión en el navegador; no sustituye ni a GUT ni al autoplay;
  - en Layout: `scripts/qa/`;
  - en Commands: cómo lanzar la prueba;
  - en lo que el código no explica: `?qa`, el formato de `window.plop` y que el puente es solo de lectura.
- **`plop-autoplay`** enlaza a `plop-qa` para la parte del navegador.

## Arquitectura

### Reglas puras

- **`RunFlags`:** `QA`, `qa()` y `from_query()`. `from_query` es pura y tiene sus pruebas.

### Nodos

- **`QaBridge`** (nuevo, `scripts/qa/qa_bridge.gd`): lo crea `TitleScreen` solo con `RunFlags.qa()`.
- **`TitleScreen`:** crea el puente y le pasa el `Game` con `watch()`. Son unas pocas líneas.
- **`Game`:** como mucho, getters de una línea para lo que el puente necesite y no sea público.

### Lo que no cambia

`GameState`, `SaveData`, `RoundSnapshot`, `Jar` (salvo, quizá, un getter), `GameAutoplay`, el HUD, el design system y el preset web.

## Pruebas unitarias

`tests/game/test_run_flags.gd` (nuevo):

- `from_query` convierte `?qa` y `?qa&seed=5`;
- no convierte nada que no sea `qa`, `seed` o `touch` (por ejemplo, `?autoplay` da una lista vacía);
- una consulta vacía, o solo con `?`, da una lista vacía;
- `qa()` es falso sin el flag. Para eso el flag se lee a través de una función que recibe la lista; la prueba no depende de la línea de comandos real.

## Fuera de la 0.6.1

- Tocar la pantalla de verdad (eventos táctiles): el juego trata el toque como ratón (`emulate_mouse_from_touch`), y el ratón ya lo prueba.
- Que el bot juegue bien: le basta con jugar como `GameAutoplay`.
- Lanzar el bot en GitHub Actions.
- Que el puente haga cosas (soltar o pausar desde JavaScript).
- Probar otros navegadores (Firefox, WebKit).

## Verificación

- `--check-only` en cada script cambiado o nuevo, e `--import` sin errores.
- `gen_ui_tokens.gd -- --check` y `check_ui_values.gd`, los dos con 0.
- Las pruebas unitarias (GUT) salen con 0, con las nuevas de `RunFlags`.
- `--autoplay --autoplay-games=20 --fixed-fps 60 --headless`, como siempre, sin ningún ERROR ni WARNING (salvo el de Jolt), con las medias de siempre.
- **Sin `?qa`:**
  - el build web no crea `QaBridge`;
  - `window.plop` no existe (se comprueba con el propio bot, `--prueba humo` sin `?qa`, que tiene que fallar en el arranque);
  - no hay errores nuevos en la consola.
- **Con `?qa`:**
  - la prueba `completa` contra el build local sale con 0;
  - el informe tiene todas sus comprobaciones en ✅ y sus capturas;
  - el vídeo muestra al bot jugando de verdad.
- **El bot de Penombra** sigue arrancando con el motor cambiado (`--headless --sin-video --minutos 0.5`).
- **Después de desplegar:** la prueba `humo` contra https://apergas.github.io/plop/?qa, con `--version-esperada 0.6.1`.
