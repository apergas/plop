# 1.0.0 · El arte pintado sobre el juego de siempre

El usuario pidió (2026-12-30) el arte de la 1.2.0 (rama `arte-nuevo`) sobre la 0.7.2, sin que cambie nada de cómo se juega. Las criaturas llevan el dibujo nuevo con la forma exacta de las de ahora.

## Qué entra de `arte-nuevo`

La habitación y el tarro de madera (`JarArt`), la interfaz de madera (`WoodStyle`, `PatchStyle`, los tokens), el icono, la pantalla de carga, los anillos del Imán con borde y el balanceo de las criaturas en el Álbum.

## Qué no entra

El Coloso y el Albor, las habilidades, `Silhouette` y toda la física de la 1.2.0 (tamaños, roce, giro de las figuras). Ninguna regla ni ningún número de `JarSpec` cambia; `CreatureData` solo gana `art`.

## Las criaturas

- La figura sigue siendo la de `CreatureLooks`, en 3D: `CreatureArt` le proyecta el dibujo de frente. La silueta, el contorno y quién tapa a quién son los mismos por construcción.
- `scripts/tools/creature_skins.gd` deforma cada original de `art_inbox/` hasta llenar la silueta. Las alas del Murciélago y del Dragón y las orejas del Lobo salen de los dibujos de la 1.1.1 (`art_inbox/alas/`); los de la 1.2.0 no las tienen.
- Dos retoques del usuario: la punta de la Gota, simétrica, y la cabeza de la Seta, un 10 % más estrecha que su bola, por dentro del gorro (`CreatureLooks.SETA_HEAD`). Es la única silueta que cambia; lo que choca sigue siendo la misma esfera.

## Criaturas sólidas

Al ver las capturas, el usuario pidió que no se solapen. Ya pasaba en la 0.7.2, por tres causas:

- El motor corregía poco: con mucho peso encima, una criatura pasaba segundos metida en otra. Ahora Jolt da más pasos y corrige más (`project.godot`).
- La recién nacida se dibujaba más grande que su bola mientras crecía. Ahora la figura mide lo que su bola (`CreatureBody.grow()`), y desaparece `FusionFx.pop()`.
- Al golpearse, la figura se ensanchaba. Ahora solo se achata (`Impact.squash()`).

Lo que sobresale de la bola (alas, orejas, cuernos, la punta de la Gota) sigue sin chocar y queda detrás de las vecinas.

## Cómo se comprobó que se juega igual

Los tres primeros puntos son de antes de «Criaturas sólidas», que mueve un poco las partidas.

- `git diff` de las reglas y la física: vacío.
- Las siluetas, píxel a píxel contra la 0.7.2: 0 distintos en siete; en la Seta, solo la cabeza.
- Las mismas partidas automáticas con las mismas semillas en las dos versiones, con un solo hilo (`threading/worker_pool/max_threads=1` en un `override.cfg`, que quita el azar de Jolt): todos los sucesos iguales.
- El bot en el navegador: `completa` y `reglas`, esta en las dos versiones con la misma semilla.
