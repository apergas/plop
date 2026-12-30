# Accesibilidad en ¡Plop!

Las reglas generales (4,5:1 en el tema normal, 7:1 en el de alto contraste, nunca solo color) están en la [accesibilidad del núcleo](../addons/design_system/docs/4-accesibilidad.md). Aquí, los pares comprobados con los valores del juego.

## Contraste

Sobre `surface-window-solid` (contraste WCAG):

| Texto | `juego` (`wood-900`) | `alto-contraste` (`wood-950`) |
| --- | --- | --- |
| `text-primary` | 15,1:1 | 19,4:1 |
| `text-secondary` | 9,4:1 | 14,9:1 |
| `text-accent` | 10,9:1 | 14,0:1 |
| `text-positive` | 9,1:1 | 11,7:1 |
| `border-focus` sobre `surface-selected` | 8,0:1 (`wood-700`) | 9,3:1 (`wood-800`) |
| `border-subtle` (separadores) | 2,2:1 (decorativo) | 12,1:1 |

Los botones (en el tema normal, medido sobre los píxeles de la tabla dibujada):

| Par | `juego` | `alto-contraste` |
| --- | --- | --- |
| `text-on-wood` sobre la tabla | 7,0:1 de mediana; 6,2:1 o más en el 90 % de la tabla | 19,4:1 |
| `text-disabled` sobre `surface-hole` | 11,2:1 | 12,1:1 |
| `text-primary` sobre `surface-hole` (la opción sin elegir) | 17,9:1 | 19,4:1 |
| `surface-window-solid` sobre `border-focus` (la opción elegida) | 10,9:1 | 14,0:1 |

El filo de arriba de la tabla es más claro (2,5:1): el texto no lo toca y lleva contorno `wood-outline`.

Sobre la escena (el HUD no lleva ventana; todo su texto lleva contorno negro):

| Texto | `scene-top` | `scene-bottom` |
| --- | --- | --- |
| `text-primary` | 15,8:1 | 19,6:1 |
| `text-accent` | 11,4:1 | 14,1:1 |

La barra de carga de las ayudas, lleno sobre vacío (`surface-track` sobre el botón):

| Par | `juego` | `alto-contraste` |
| --- | --- | --- |
| `text-accent` sobre `surface-track` | 12,6:1 (`#120803cc` sobre la tabla) | 15,2:1 (`black`) |

La barra nunca es el único aviso: el número del botón («Romper ×1») dice las cargas.

### El álbum

| Par | `juego` | `alto-contraste` |
| --- | --- | --- |
| `album-ink` sobre `album-card` | 11,1:1 | 21,0:1 |
| `album-ink` sobre `album-slot` | 6,4:1 | 15,5:1 |
| `album-ink-soft` sobre `album-card` | 6,4:1 | 16,8:1 |

La tinta suave solo va sobre un cromo. El título y la cuenta van sobre la ventana, como siempre.

## Tema «Alto contraste»

La opción de Opciones: ventanas y botones lisos (`wood-950`) con borde blanco, sin la madera dibujada; texto secundario y desactivado más claros y separadores visibles (12:1).

## Nunca solo color

- La línea de peligro, además de ponerse roja, parpadea, y más deprisa cuanto menos falta.
- El récord nuevo se dice con palabras: «¡Nuevo récord!».
- Una criatura sin descubrir es un hueco con su número y la silueta, sin nombre.
- En un selector, la opción activa va rellena y dice «Sí» o «No».
- Una ayuda que no se puede usar deja de ser una tabla y pasa a ser un hueco (en alto contraste, cambian el borde y el texto), y su botón dice cuántas quedan («Romper ×0»); mientras se elige qué romper, el botón se queda pulsado y una pista lo dice con palabras.
