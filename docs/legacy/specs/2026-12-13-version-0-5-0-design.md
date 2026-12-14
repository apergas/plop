# Versión 0.5.0: la habitación

La quinta versión de *¡Plop!* cuenta de quién es el tarro: es la colección de un niño. No se le ve; se nota en sus cosas:
- el tarro está encima de su escritorio, en su habitación, de noche;
- el tarro parece de cristal de verdad, abierto, con la tapa al lado;
- las criaturas son bichos que ha cazado, y los textos son sus notas;
- el Bestiario pasa a ser su **Álbum** de cromos.

**No cambia ninguna regla del juego:** ni los puntos, ni la física, ni el guardado. Cubre M-20 a M-23 del [documento maestro](../../documento-maestro.md). Empieza cuando la 0.4.0 está en `develop`.

Viene de los evolutivos que el usuario diseñó el 2026-12-13 (la 0.4.0 fue el primero). La 0.6.0, poderes, y la 0.7.0, legendarias, siguen en [ideas.md](../../ideas.md) con sus dudas.

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Qué entra? | Las cuatro partes juntas: la habitación, el tarro de cristal, las notas del niño y el álbum |
| ¿Se ve al niño? ¿Tiene nombre? | **No.** Se nota por sus cosas: la habitación, sus notas y su álbum. Así no hay que modelar una persona y deja sitio a quien juega |
| ¿Dónde se ve la habitación? | **Alrededor del tarro** (el boceto A): una ventana con la luna arriba a la izquierda, una estantería arriba a la derecha y el escritorio debajo. El fondo del tarro sigue oscuro como ahora, para que las criaturas se lean igual de bien |
| ¿Y la tapa? | El tarro está **abierto** (las criaturas caen desde arriba). La tapa está de pie en la estantería, junto a los libros |
| ¿Cambian los textos de las criaturas? | **Sí:** pasan a ser notas del niño, en primera persona (dónde lo cazó, qué hace) |
| ¿El Bestiario cambia de nombre? | **Sí: «Álbum».** El botón del título y la ventana |
| ¿Cómo es el álbum? | **Huecos numerados** (el boceto C): una página con un hueco impreso para cada cromo, con su número y la silueta; los conseguidos van pegados encima, un poco torcidos. El título cuenta cuántos llevas («3 de 8») |
| ¿Cómo se hace todo? | Con mallas sencillas en código (cajas, cilindros, esferas facetadas como las criaturas), sin texturas ni shaders nuevos: lo que el renderer Compatibility y la web aguantan |

## 1. La habitación (M-20)

- **La pared es la noche morada de ahora:** el degradado de `scene-top` a `scene-bottom` se queda, y las motas de luz pasan a ser el polvo que flota a la luz de la luna.
- **El escritorio:** una tabla de madera ancha (todo el fondo) cuya cara de arriba está a la altura del suelo del tarro, con su canto delante; ocupa la franja de abajo de la pantalla, debajo del tarro.
- **La ventana,** arriba a la izquierda, por encima del tarro (detrás del HUD):
  - un marco de madera con una cruz, y el cristal de un azul de noche;
  - la luna: un disco claro con un halo suave, y unas pocas estrellas.
- **La estantería,** arriba a la derecha: una tabla con unos libros de colores (cajas de alto y ancho distintos, algunos inclinados).
- **Todo es tenue,** en colores apagados: el HUD (los puntos, «Siguiente», la pausa) se lee encima igual de bien que ahora. En un móvil se ve sobre todo por encima del tarro y en las franjas de los lados; en una pantalla más ancha (tablet, ordenador), más.
- **La misma habitación** está detrás del título y de la partida: los dos ya montan el fondo y el tarro con `JarBuilder`.

## 2. El tarro de cristal (M-21)

- **Brillos:** dos tiras verticales claras y casi transparentes en el cristal de delante, cerca del borde izquierdo (una ancha y otra fina), como reflejos de la ventana. Van delante de las criaturas pero son tan suaves que no las tapan; no reciben toques.
- **La boca:** un reborde algo más grueso arriba del tarro, del color del marco, para que se lea que está abierto.
- **La tapa:** un disco metálico de pie en la estantería, apoyado en los libros, con un aro oscuro y un punto de brillo, para que se lea como tapa de rosca.
- **El fondo del tarro** (`jar-back`) no cambia: oscuro y algo translúcido.
- **La física no cambia:** las paredes invisibles, el suelo y `JarSpec` siguen igual; todo lo nuevo es dibujo.

## 3. Las notas del niño (M-22)

Los textos de las criaturas (`lore` en `data/creatures/<id>.tres`) se reescriben como lo que el niño apunta en cada cromo, en primera persona:

| Criatura | Nota |
|---|---|
| Gota de rocío | La cacé en el charco del patio. Es la más pequeña, pero todo empieza por una gota. |
| Slime verde | Dos gotas se juntaron en el tarro y salió esto. No sé qué es, pero es mío. |
| Slime azul | Más grande y con mofletes. Si lo miro mucho, se pone rojo. |
| Seta saltarina | La encontré en el parque, al lado del banco. Salta cuando no la miro. |
| Murciélago | Lo cacé en el desván. Duerme boca abajo, hasta dentro del tarro. |
| Lobo de niebla | Por las noches aúlla a la tapa del tarro. Yo creo que se cree que es la luna. |
| Gólem de musgo | Lo encontré en el bosque. Lleva tanto tiempo quieto que le ha crecido musgo. |
| Dragón pequeño | Dice que es pequeño. Dos no caben en ningún tarro: lo sé porque lo probé. |

Los nombres de las criaturas no cambian.

## 4. El álbum de cromos (M-23)

- **«Bestiario» pasa a «Álbum»:** el botón del título y el título de la ventana. Lo demás de la ventana (se abre desde el título, ocupa la pantalla, «Volver», el velo y Esc cierran) no cambia.
- **Cuenta los cromos:** debajo del título, «3 de 8» (los descubiertos de los 8 de la cadena).
- **La página:** el fondo de la ventana es papel, de un crema apagado; encima, dos columnas de huecos, uno por criatura, como ahora.
- **Un hueco sin cromo:** un recuadro algo más oscuro que la página, con el número grande (`Nº 4`) y la silueta de la criatura (el modo silueta de `CreatureView` ya existe). Sin nombre ni nota.
- **Un cromo conseguido,** pegado encima de su hueco:
  - papel más claro, un poco torcido (cada número tiene su ángulo fijo, entre −4° y 4°, siempre el mismo);
  - el número (`Nº 3`), la criatura girando, su nombre y la nota del niño;
  - el número sustituye a «Nivel n», porque el número del cromo es su nivel.
- **Los colores del papel** son tokens nuevos de la capa del juego, también en alto contraste (donde el papel es más claro y la tinta negra).
- **El descubrimiento** sigue igual: en silencio, guardado al momento (`Bestiary`, la clave `discovered` del guardado).

## Arquitectura

### Reglas puras

- **`Bestiary`** gana `count(profile) -> int`: cuántas criaturas de la cadena están descubiertas (las ids que no son de la cadena no cuentan).
- El resto de reglas no cambia.

### Datos

- **`data/creatures/<id>.tres`:** cambia el texto de `lore` (la nota). El campo se queda.

### Constructores

- **`RoomBuilder`** (nuevo, `scripts/jar/room_builder.gd`, `## Constructor:`): `room(root)` monta el escritorio, la ventana con la luna y las estrellas, la estantería con los libros y la tapa del tarro. Sus medidas van en constantes, en metros del tarro (el suelo en y 0). Lee los colores de `UiTokens.color()`.
- **`JarBuilder`:**
  - `jar(root)` gana los brillos y el reborde de la boca;
  - `backdrop(root)` llama a `RoomBuilder.room(root)` después del degradado, así que `Jar` y `TitleScreen` tienen la habitación sin cambiar nada (las `CreatureView` no usan `backdrop`, solo `light`).

  Tiene 193 líneas y crecerá unas 20: la habitación vive en su propio constructor.

### Nodos

- **`AlbumWindow`** (sustituye a `BestiaryWindow`, `scripts/ui/album_window.gd`): la página, los huecos, los cromos y la cuenta. Guarda `scroll` público, para la gira de `--autoplay-menu`.
- **`TitleScreen`:** el botón dice «Álbum» y abre un `AlbumWindow`.
- **`UiTheme`** gana las variaciones de la página, el hueco y el cromo.

### Lo que no cambia

`save.json`, `SaveData`, `RoundSnapshot`, `GameState`, `JarSpec` (la física), `Game`, `GameAutoplay`, el HUD y las líneas que imprime la partida automática.

### Design system

- **Tokens nuevos** en `design/tokens.json`, en los dos temas cuando son de la interfaz:
  - la habitación: la madera clara y oscura, el cristal de la ventana, la luna y su halo, tres colores de libros, el metal de la tapa y el brillo del tarro (`jar-shine`);
  - el álbum: la página, el hueco, el cromo, la tinta y la tinta suave.
- **`bestiary-view` pasa a `album-view`** (el lado de la criatura de un cromo).
- **Se documentan** en `design/2-fundamentos.md`; el contraste de la tinta sobre la página, el hueco y el cromo, en `design/4-accesibilidad.md` (al menos 4,5:1).
- **Se regeneran** `UiTokens` y `tokens.css`; `check_ui_values.gd` sigue sin literales.
- **Nada es del núcleo:** el submódulo no se toca.

## Pruebas unitarias

- **`tests/game/test_bestiary.gd`**, ampliado: `count()` da 0 a un perfil nuevo, crece al descubrir, no cuenta dos veces la misma criatura ni ids de fuera de la cadena, y da 8 con todas.
- **`tests/data/test_creatures.gd`** sigue pidiendo una nota a cada criatura, distinta de su nombre.

## Fuera de la 0.5.0

- Ver al niño o darle nombre.
- Un cristal con reflejos de verdad (shaders, refracción): la web no lo aguanta bien.
- Cambiar los sonidos o la música para la habitación.
- **0.6.0, poderes; 0.7.0, legendarias:** en [ideas.md](../../ideas.md).

## Verificación

- `--check-only` en cada script cambiado o nuevo; `--import` sin errores.
- `gen_ui_tokens.gd -- --check` y `check_ui_values.gd`, los dos con 0.
- Las pruebas unitarias (GUT) salen con 0.
- `--autoplay --autoplay-games=20 --fixed-fps 60 --headless`, sin un ERROR ni un WARNING (salvo el de Jolt). Como la física no cambia, las medias quedan en lo de siempre: de 2 a 8 minutos y la criatura 6 o más en al menos 11 de 20.
- **Fotogramas**, con `--autoplay --autoplay-menu`, a 720 × 1280 y con la forma de un móvil, y en alto contraste:
  - el título con la habitación detrás;
  - el álbum vacío al empezar y con varios cromos;
  - la partida con el HUD encima de la ventana y la estantería, que se lee bien;
  - los brillos del tarro no tapan las criaturas.
- En un móvil de verdad lo comprueba el usuario.
