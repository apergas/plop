# Fundamentos de ¡Plop!

Las escalas, las medidas genéricas, los diez estilos de texto y el papel de cada semántico están en los [fundamentos del núcleo](../addons/design_system/docs/2-fundamentos.md). Aquí está lo del juego: ventanas y botones de madera, como la caja del tarro, con sus esquinas de latón; un acento amarillo para los puntos y lo importante, y texto blanco o crema. En alto contraste no hay madera: todo es liso, casi negro y con borde blanco. Los contrastes están en [accesibilidad](4-accesibilidad.md).

## Los valores que el juego da al núcleo

En el `"overrides"` de `tokens.json`:

| Token | `juego` | `alto-contraste` |
| --- | --- | --- |
| `surface-window` | `wood-900` (opaca, dentro del marco) | `wood-950` |
| `surface-window-solid` | `wood-900` | `wood-950` |
| `surface-selected` | `wood-700` | `wood-800` |
| `surface-track` | #120803cc | `black` |
| `surface-scrim` | #00000080 | #000000b3 |
| `border-window` | `brass-400` (lo tapa el marco dibujado) | `white` |
| `border-subtle` | `wood-500` | `sand-300` |
| `border-focus` | `yellow-300` | `yellow-300` |
| `text-primary` | `white` | `white` |
| `text-secondary` | `sand-200` | `sand-100` |
| `text-disabled` | `sand-200` | `sand-300` |
| `text-accent` | `yellow-300` | `yellow-300` |
| `text-positive` | `green-300` | `green-300` |

Los demás semánticos del núcleo (`text-money`, `text-negative`, `text-danger`, `text-info`, `text-on-fill`, `text-outline`) se quedan con el valor del núcleo: la 0.1.0 no los usa, salvo `text-outline` (negro), el contorno del texto del HUD.

## Paleta base

Colores en bruto: la interfaz usa los semánticos, que apuntan a estos. Ninguno se escribe a mano en un script.

| Token | Papel |
| --- | --- |
| `wood-950` | ventanas, botones y huecos en alto contraste: casi negro |
| `wood-900` | la madera oscura del interior de las ventanas |
| `wood-925` | el hueco de un botón que no se puede pulsar |
| `wood-700`, `wood-800` | lo elegido (normal, alto contraste) |
| `wood-500` | separadores y el borde de los huecos |
| `wood-outline` | el borde oscuro de las tablas y el contorno del texto sobre ellas |
| `brass-400`, `brass-200` | el latón de la bola de los deslizadores y su brillo |
| `cream-50` | el texto sobre una tabla |
| `white`, `black` | texto principal y marco; contornos |
| `sand-100`, `sand-200` | texto secundario (alto contraste, normal); `sand-200`, también el desactivado |
| `sand-300` | texto desactivado y separadores en alto contraste |
| `yellow-300` | el acento: puntos, combo, títulos |
| `green-300` | el récord nuevo |
| `red-500` | la línea de peligro cuando cuenta |

## La madera

Los estilos los hace `WoodStyle` y los pone `UiTheme`. El marco y las tablas son dibujos (`assets/ui/`, recortados del tarro por `scripts/tools/wood_ui.gd`); lo demás son colores:

| Token | Para |
| --- | --- |
| `text-on-wood` | el texto de un botón, con contorno `wood-outline` de `outline-s` |
| `surface-hole`, `border-hole` | el hueco: un botón que no se puede pulsar y la opción sin elegir de un selector |

- **Una tabla** es un botón que se puede pulsar; al pulsarla se oscurece y se hunde 4 unidades.
- **Un hueco** es uno que no se puede.
- **El marco** con sus esquinas de latón es toda ventana.

## La escena

No son de la interfaz, pero son la paleta del juego: `JarBuilder`, `DropAim`, `DangerLine` y `CreatureLooks` los leen con `UiTokens.color()`.

| Token | Para |
| --- | --- |
| `scene-top`, `scene-bottom` | el degradado morado del fondo, de arriba abajo |
| `scene-mote` | las motas de luz que flotan despacio |
| `jar-back` | el fondo del tarro, algo más oscuro que la escena |
| `jar-frame` | el marco claro del tarro, como de cristal |
| `jar-shine` | los dos brillos del cristal, delante de las criaturas y tan suaves que se ven a través |
| `room-wood`, `room-wood-dark` | la madera de la habitación a la luz de la luna: el canto del escritorio, el marco de la ventana y la estantería; el frente del escritorio, en sombra |
| `room-window` | el cristal de la ventana, el cielo de noche |
| `room-moon`, `room-moon-halo` | la luna y las estrellas; el halo de la luna |
| `room-book-1`, `room-book-2`, `room-book-3` | los libros de la estantería, en tonos apagados |
| `room-lid` | la tapa del tarro, de pie en la estantería |
| `room-lid-dark` | el aro oscuro de la tapa, un poco dentro de su borde |
| `room-lid-shine` | el brillo de la tapa, un punto de brillo junto a su borde |
| `aim-line` | la línea blanca al 45 % que marca dónde caerá la criatura |
| `magnet-wave` | la onda del Imán, un aro que se abre desde el centro del tarro y se apaga |
| `danger-line` | la línea de peligro en calma |
| `danger-line-alert` | la línea de peligro mientras cuenta: parpadea, más deprisa cuanto menos falta |
| `creature-silhouette` | la silueta de una criatura sin descubrir en el álbum |
| `creature-outline` | el contorno oscuro de las criaturas y de las cosas de la habitación |
| `album-page`, `album-slot`, `album-card` | el papel del álbum: la página, el hueco impreso de cada cromo y el cromo conseguido (más claro); en alto contraste, casi blancos |
| `album-ink`, `album-ink-soft` | la tinta del álbum: los números y los nombres; la nota del niño, solo sobre un cromo |

## Letras

- **Baloo 2** (`display`): redondeada y con cuerpo, como las criaturas. Para el nombre del juego, los puntos y el combo.
- **Nunito** (`ui`): redondeada y muy legible en pequeño. Para todo lo demás.

Las dos son libres (OFL, licencias en `assets/fonts/`) y variables; las dos vienen de Villaclaro.

## Tamaño

Toda la interfaz se dibuja 1,25 veces más grande que sus tokens (`DisplaySettings.UI_SCALE`): el lienzo mide 720 de ancho y un móvil en vertical lo enseña a unos 360 puntos. Las medidas de abajo están en esas unidades.

| Token | Medida | Para |
| --- | --- | --- |
| `button-big-w` × `button-big-h` | 400 × 80 | todo botón grande: título, fin, pausa, ventanas (más que `touch-target`) |
| `hud-button` | 64 | el botón de pausa del HUD |
| `next-view` | 80 | la criatura de «Siguiente» |
| `album-view` | 160 | la criatura de un cromo del álbum |
| `slider-w` | 240 | los deslizadores de volumen (música y efectos) |
| `hud-combo-top` | 196 | dónde empieza «¡Combo ×n!», sobre la boca del tarro, y la pista de Romper |
| `power-button-w` × `hud-button` | 176 × 64 | los botones de las ayudas en la fila de abajo: Romper, Imán y Cambiar |
| `power-bar-h` | 6 | la barra de carga de Romper, Imán y Cambiar, dentro del botón y bajo su texto: `text-accent` lleno sobre `surface-track` vacío; no sale con 3 cargas ni, en Romper, con el Dragón |
| `spark-size` | 14 | cada chispa de puntos que vuela de una fusión de nivel 5 o más al marcador, redonda, en `text-accent` |

## Capas

`layer-hud` 1 (el HUD y el menú del título) · `layer-sparks` 2 (las chispas de puntos, sobre el HUD) · `layer-window` 5 (las ventanas con velo). Una pantalla nueva elige su capa de esta lista; si no encaja, se añade aquí antes de usarla.
