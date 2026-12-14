# Versión 0.6.0: más redondo

La sexta versión de *¡Plop!* cambia cómo se ve: deja las figuras facetadas y geométricas por un aspecto de dibujo animado, más blando y redondo:
- las criaturas son bolas lisas, con dos tonos de luz, un brillo y un contorno oscuro;
- la habitación tiene volumen: la luna es una bola, y los libros, la estantería, la ventana y el escritorio son bloques de cantos redondos;
- el marco del tarro también tiene los cantos redondos.

**No cambia ninguna regla del juego:** ni los puntos, ni la física, ni el guardado, ni los textos. Cubre M-24 a M-27 del [documento maestro](../../documento-maestro.md). Empieza cuando la 0.5.0 está en `develop`.

Viene del prototipo de la rama `feature/toon-prototype`, que el usuario vio y aprobó el 2026-12-14 (las comparaciones de antes y después, en `.boost/proto/`). Esa rama es la base de la versión: lo que falta se hace encima de ella. Las versiones pensadas antes se mueven una: los poderes pasan a la 0.7.0 y las legendarias a la 0.8.0 (siguen en [ideas.md](../../ideas.md)).

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Qué número tiene? | **0.6.0.** Poderes pasa a la 0.7.0 y Legendarias a la 0.8.0 |
| ¿De dónde se parte? | **Del prototipo** (`feature/toon-prototype`): ya hace las criaturas redondas, la habitación con volumen y el marco del tarro. La versión lo pule y lo deja documentado |
| ¿Cómo se dibuja? | **Un shader propio sin luces** (`ToonLook`): una luz fija en el mundo, dos tonos, una banda de brillo y un borde de luz. El contorno es una segunda pasada (`material_overlay`) que dibuja las caras de atrás un poco infladas. Lo aguantan el renderer Compatibility y la web |
| ¿Ruedan las criaturas al caer? | **No.** La figura sigue de pie (`CreatureBody._process`); el usuario lo decidió viendo el prototipo |
| ¿Qué se queda plano? | El cristal de la ventana, las estrellas, el halo de la luna, el canto delantero del escritorio y el fondo: dibujos lejanos que no ganan nada con volumen |
| ¿Y la silueta del álbum? | **Se queda plana y sin luces** (`creature-silhouette`), sin contorno: un hueco impreso en la página |
| ¿Las alas del Murciélago y del Dragón? | **Lisas y con contorno,** como los cuerpos: ninguna pieza se queda facetada al lado de un cuerpo liso |
| ¿El Gólem? | **Vuelve a parecer piedra:** un perfil con bultos fijos (no caras planas), con el mismo sombreado liso |
| ¿El color del contorno? | **Un token nuevo, `creature-outline`** (el morado casi negro del prototipo, `#1a1020`), en vez de un color escrito en el código |
| ¿El icono de la web? | **Se vuelve a dibujar** con `pwa_icons.gd`: la Gota redonda, como en el juego |

## 1. Las criaturas redondas (M-24)

- **El cuerpo** es un torno liso: el perfil de cada criatura se suaviza con una curva (Catmull-Rom) y se dibuja con normales suaves, sin caras.
- **La luz** es la de `ToonLook`: un tono de luz y uno de sombra (la sombra tira a morado, como la noche), una banda de brillo arriba y un borde de luz alrededor.
- **El contorno** es oscuro y crece un poco con el tamaño de la criatura, para que una Gota y un Dragón tengan un trazo parecido en pantalla.
- **Los rasgos** (ojos, boca, mejillas, sombrero de la Seta, orejas y hocico del Lobo, cuernos, musgo) también son lisos; los que se leen como piezas sueltas (el sombrero, el musgo, las orejas) llevan contorno.
- **Las alas** del Murciélago y del Dragón pasan a ser lisas y con contorno.
- **El Gólem** recupera la piedra con un perfil de bultos fijos (los mismos en cada partida: nada aleatorio).
- Valen igual en el tarro (`CreatureBody`), en la criatura que espera (`DropAim`), en «Siguiente» y en los cromos del álbum (`CreatureView`).

## 2. La habitación con volumen (M-25)

- **La luna** es una bola con sus cráteres encima, delante del cielo; los barrotes de la ventana van delante de ella. El halo es más pequeño y más tenue (`room-moon-halo` al 10 %).
- **La ventana:** el marco, los barrotes y el alféizar son bloques de madera de cantos redondos.
- **El escritorio:** una tabla de cantos redondos, un poco inclinada hacia la cámara para que se vea su cara de arriba, con el canto delantero oscuro y plano de antes.
- **La estantería y los libros** son bloques redondos con contorno; cada libro, un poco girado, lleva dos bandas más claras en el lomo.
- **La tapa** es un cilindro con su anillo y su brillo, de pie en la estantería.
- Si en los fotogramas la ventana estorba al marcador del HUD, se baja o se encoge la ventana, nunca el HUD.

## 3. El tarro (M-26)

- **El marco** (la base, las paredes y los rebordes) pasa de cajas a bloques de cantos redondos, con el mismo material transparente de la 0.5.0.
- El cristal, sus brillos y la boca abierta no cambian.

## 4. El acabado (M-27)

- **El token `creature-outline`** sustituye al color escrito en `ToonLook`.
- **El icono de la web** se vuelve a dibujar con `pwa_icons.gd` y se reimporta.
- **El rendimiento:** el contorno dobla lo que se dibuja de cada criatura. Se mide en la exportación web, en el ordenador, con un tarro lleno; en un móvil de verdad lo comprueba el usuario. Si va lento, se quitan primero los contornos de los rasgos pequeños, luego se bajan los segmentos.
- **La herramienta `creature_lineup.gd`** (en `scripts/tools/`, fuera de la exportación) dibuja las ocho criaturas en una imagen, para comparar su aspecto.

## Arquitectura

### Reglas puras

No cambia ninguna.

### Datos

No cambia ninguno: `look`, `color` y `accent` siguen eligiendo el aspecto.

### Constructores

- **`ToonLook`** (nuevo, `scripts/jar/toon_look.gd`, `## Constructor:`): los dos shaders (el sombreado y el contorno), `material(color, rim)` (cacheado por color) y `outlined(node, width)`. Lee el contorno de `UiTokens.color("creature-outline")`.
- **`LowPoly`:**
  - `blob(profile, segments, smooth)` gana el modo liso;
  - `sphere`, `cylinder` y `cone` ganan el número de lados;
  - `rounded_box(size, radius, steps)` (nuevo): una caja de cantos redondos con normales suaves.
  
  Su cabecera deja de decir solo «facetado».
- **`CreatureLooks`:** perfiles suavizados, `ToonLook` en vez de `StandardMaterial3D` (salvo la silueta), contornos, las alas lisas y el Gólem con bultos. Su cabecera deja de hablar de una «bola facetada».
- **`RoomBuilder`:** la luna, la ventana, el escritorio, la estantería, los libros y la tapa con volumen (`LowPoly.rounded_box` y bolas con `ToonLook`). Su cabecera dice qué queda plano.
- **`JarBuilder`:** el marco del tarro con `LowPoly.rounded_box`.

### Nodos

Ninguno cambia: `CreatureBody`, `DropAim`, `CreatureView`, `Jar` y `TitleScreen` reciben las figuras nuevas de los constructores sin tocarse.

### Lo que no cambia

`save.json`, `SaveData`, `RoundSnapshot`, `GameState`, `JarSpec` (la física), `Game`, `GameAutoplay`, el HUD, los textos, el sonido y las líneas que imprime la partida automática.

### Design system

- **Token nuevo** en `design/tokens.json`: `creature-outline`, documentado en `design/2-fundamentos.md`.
- **Cambia** `room-moon-halo` (`#fff1b81a`, «El halo de la luna: room-moon al 10 %»), ya en el prototipo.
- **Se regeneran** `UiTokens` y `tokens.css`; `check_ui_values.gd` sigue sin literales.
- **Nada es del núcleo:** el submódulo no se toca.

### CLAUDE.md

- En Layout, `ToonLook` entre los constructores de `scripts/jar/` y `creature_lineup.gd` entre las herramientas de `scripts/tools/`.
- `data/creatures/` deja de decir «faceted ball».

## Pruebas unitarias

Ninguna nueva: no cambia ninguna regla ni ningún dato. Las de siempre tienen que seguir pasando.

## Fuera de la 0.6.0

- Que las criaturas rueden al caer.
- Texturas, sombras proyectadas, luces de verdad o postproceso.
- Cambiar los colores de las criaturas, la habitación o la interfaz (salvo el halo y el contorno).
- **0.7.0, poderes; 0.8.0, legendarias:** en [ideas.md](../../ideas.md).

## Verificación

- `--check-only` en cada script cambiado o nuevo; `--import` sin errores.
- `gen_ui_tokens.gd -- --check` y `check_ui_values.gd`, los dos con 0.
- Las pruebas unitarias (GUT) salen con 0.
- `--autoplay --autoplay-games=20 --fixed-fps 60 --headless`, sin un ERROR ni un WARNING (salvo el de Jolt). La física no cambia: las medias quedan en lo de siempre, de 2 a 8 minutos y la criatura 6 o más en al menos 11 de 20.
- **La tira de criaturas** (`creature_lineup.gd`): las ocho lisas, con contorno, y cada una se reconoce.
- **Fotogramas**, con `--autoplay --autoplay-menu`, a 720 × 1280 y con la forma de un móvil, y en alto contraste:
  - el título con la habitación detrás;
  - el álbum con huecos (siluetas planas) y cromos;
  - la partida con el tarro lleno: el contorno separa criaturas iguales que se tocan, y el marcador del HUD se lee encima de la ventana.
- **La web:** exportar, abrirla en el navegador integrado con un tarro lleno y mirar que no hay errores de WebGL en la consola. En un móvil de verdad lo comprueba el usuario.
