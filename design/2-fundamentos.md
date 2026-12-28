# Fundamentos de ¡Plop!

Las escalas, las medidas genéricas, los diez estilos de texto y el papel de cada semántico están en los [fundamentos del núcleo](../addons/design_system/docs/2-fundamentos.md). Aquí está lo del juego: un fondo morado oscuro para que las criaturas destaquen, ventanas moradas translúcidas con marco claro, un acento amarillo para los puntos y lo importante, y texto blanco. Los contrastes están en [accesibilidad](4-accesibilidad.md).

## Los valores que el juego da al núcleo

En el `"overrides"` de `tokens.json`:

| Token | `juego` | `alto-contraste` |
| --- | --- | --- |
| `surface-window` | #1d1238e6 (`purple-900` al 90 %: el tarro se ve detrás) | `purple-950` |
| `surface-window-solid` | `purple-900` | `purple-950` |
| `surface-selected` | `purple-800` | `purple-700` |
| `surface-track` | #0000008c | `black` |
| `surface-scrim` | #00000080 | #000000b3 |
| `border-window` | `white` | `white` |
| `border-subtle` | `purple-600` | `grey-400` |
| `border-focus` | `yellow-300` | `yellow-300` |
| `text-primary` | `white` | `white` |
| `text-secondary` | `grey-300` | `grey-200` |
| `text-disabled` | `grey-500` | `grey-400` |
| `text-accent` | `yellow-300` | `yellow-300` |
| `text-positive` | `green-300` | `green-300` |

Los demás semánticos del núcleo (`text-money`, `text-negative`, `text-danger`, `text-info`, `text-on-fill`, `text-outline`) se quedan con el valor del núcleo: la 0.1.0 no los usa, salvo `text-outline` (negro), el contorno del texto del HUD.

## Paleta base

Colores en bruto: la interfaz usa los semánticos, que apuntan a estos. Ninguno se escribe a mano en un script.

| Token | Papel |
| --- | --- |
| `purple-950` | ventanas opacas en alto contraste |
| `purple-900` | el morado del juego: base de las ventanas |
| `purple-800`, `purple-700` | lo elegido (normal, alto contraste) |
| `purple-600` | separadores |
| `white`, `black` | texto principal y marco; contornos |
| `grey-200`, `grey-300` | texto secundario (alto contraste, normal) |
| `grey-400`, `grey-500` | texto desactivado (alto contraste, normal) |
| `yellow-300` | el acento: puntos, combo, títulos |
| `green-300` | el récord nuevo |
| `red-500` | la línea de peligro cuando cuenta |

## La escena

No son de la interfaz, pero son la paleta del juego: `JarBuilder`, `DropAim`, `DangerLine` y `CreatureLooks` los leen con `UiTokens.color()`.

| Token | Para |
| --- | --- |
| `scene-top`, `scene-bottom` | el degradado morado del fondo, de arriba abajo (`scene-bottom` es también el fondo de la web y de su arranque) |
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
