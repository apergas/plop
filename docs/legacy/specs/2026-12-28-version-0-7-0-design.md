# Versión 0.7.0: poderes

La séptima versión de *¡Plop!* da vida propia al tarro: tres criaturas tienen una **habilidad** que se dispara sola al nacer, y una tercera ayuda, el **Imán**, junta a las parejas. Cubre M-31, M-32 y M-33 del [documento maestro](../../documento-maestro.md). Sale del segundo de los evolutivos que diseñó el usuario.

## Decisiones tomadas

Las tres primeras las eligió el usuario el 2026-12-28; las demás las aprobó con el diseño.

| Pregunta | Decisión |
|---|---|
| ¿Cómo se disparan las habilidades? | Solas, una vez, al nacer la criatura de una fusión. Premian fusionar y no añaden botones ni esperas que guardar |
| ¿Quién lleva el aleteo? | El Murciélago: es el morado y tiene alas. El Dragón no tiene habilidad |
| ¿A quién atrae el Imán? | A todas las parejas: cada criatura tira de su igual más cercana, en todo el tarro |
| ¿Las esporas dan puntos? | No, como Romper: así no conviene llenar el tarro de gotas para cobrarlas |
| ¿Una Seta que cae de arriba suelta esporas? | No: solo la que nace de una fusión |
| ¿Cuánto duran las habilidades? | Nada: son un golpe único, así que no hay nada nuevo que guardar |
| ¿El tiempo corre con el Imán? | Sí, también la cuenta del peligro. La pausa lo para |

Los números de este spec son los de partida; se ajustan midiendo (ver «Verificación»). Los del Imán ya se ajustaron al hacer el plan: con los primeros (25 m/s² y una carga cada 2500 puntos), 100 partidas de prueba duraron 8,6 minutos de media, contra 3,4 en la 0.6.2.

## 1. Las habilidades (M-31)

| Criatura | Habilidad | Alcance |
|---|---|---|
| Seta saltarina (4) | **Esporas:** rompe las criaturas de nivel 1 y 2 | 1,2 m |
| Murciélago (5) | **Aleteo:** empuja hacia arriba a las cercanas | 2 m |
| Lobo de niebla (6) | **Aullido:** empuja hacia él a las cercanas | 2,5 m |

- **Cuándo:** en el mismo instante en que la fusión crea la criatura. Al soltar una criatura, o al volver a un tarro guardado, no se dispara nada.
- **El alcance** se mide de centro a centro: afecta a la criatura cuyo centro está a esa distancia o menos.
- **El empujón** se suma a la velocidad que lleva la criatura: 3 m/s con los centros juntos y menos cuanto más lejos, en línea recta hasta 0 en el borde del alcance. No depende de su peso.
- **La recién nacida** no se afecta a sí misma. Tampoco afecta a una criatura ya tomada por otra fusión de ese mismo instante.
- **Las esporas** quitan cada criatura con el estallido de su color. No dan puntos, no cambian el combo, no gastan Romper ni ganan ayudas.
- **En cadena:** si un empujón acaba en otra fusión, esa cuenta como cualquiera, con sus puntos, su combo y su habilidad.

## 2. El Imán (M-32)

- **Tocar «Imán»** gasta una carga y, durante **2 segundos**, cada criatura acelera hacia la más cercana de su mismo nivel, a 15 m/s². Es una fuerza física: las que estén en medio estorban.
- La más cercana se busca de nuevo en cada paso de la física, así que las criaturas que nacen o caen mientras dura también cuentan. Una sin igual en el tarro no se mueve.
- **No se puede** sin cargas, sin ninguna pareja del mismo nivel en el tarro, mientras otro Imán actúa, mientras se elige qué romper o con la partida acabada: el botón se apaga.
- Las fusiones que provoca son normales: puntos, combo, cargas y habilidades.

### Las cargas

| | Al empezar | Se gana | Máximo |
|---|---|---|---|
| Imán | 1 | una cada 4000 puntos | 3 |

Romper y Cambiar no cambian. Como en ellas, una carga ganada sobre el máximo se pierde.

### Con el tarro a medias

- `RoundSnapshot` guarda dos claves nuevas: `magnets` (las cargas) y `magnet_left` (los segundos que le quedan al Imán en marcha, 0 si no hay).
- Un tarro de la 0.6.2, sin ellas, vuelve con 1 carga y ningún Imán en marcha.
- `magnets` fuera de 0 a 3, o `magnet_left` fuera de 0 a 2, no es válido: el tarro se descarta como cualquier otro estropeado.
- `SaveData` sigue en la versión 2.

## 3. Lo que se ve y se oye

- **El HUD:** abajo, Romper a la izquierda, **Imán ×1** en el centro y Cambiar a la derecha. Los tres miden `power-button-w` (176): con los márgenes ocupan 560 de las 576 unidades de ancho. El Imán lleva su barra hacia la siguiente carga y brilla con su «¡ding!» al ganarla, como los otros.
- **La onda:** un aro suave que marca cada poder y se apaga en menos de medio segundo. La de una habilidad mide su alcance y lleva el color de la criatura; la del aullido se cierra hacia el Lobo y las otras se abren. La del Imán sale del centro del tarro, con un token nuevo, `magnet-wave`.
- **Los sonidos:** cuatro efectos nuevos sintetizados en `SfxLibrary`: esporas, aleteo, aullido e Imán. Suenan con el volumen de «Efectos».
- **Sin temblor ni vibración nuevos:** salen a menudo y cansarían.
- **El Álbum:** las notas del niño de la Seta, el Murciélago y el Lobo cuentan su habilidad:
  - Seta: «La encontré en el parque, al lado del banco. Cuando nace suelta esporas y las pequeñas estallan.»
  - Murciélago: «Lo cacé en el desván. Nada más nacer aletea y levanta a los que tiene cerca.»
  - Lobo: «Al nacer aúlla y todos se le acercan. Yo creo que se cree que la tapa es la luna.»

## 4. El código

- **`Abilities`** (`scripts/game/`), regla pura nueva: qué habilidad tiene un nivel, su alcance, a qué criaturas afecta y con qué empujón, a partir de sus centros y niveles.
- **`Magnet`** (`scripts/game/`), regla pura nueva: si hay alguna pareja, la aceleración de cada criatura hacia su igual más cercana y la cuenta de los segundos.
- **`PowerUps`** suma las cargas del Imán: cuándo se gana, cuándo se puede usar y su barra. `GameState` gana `magnets` y `magnet_left`.
- **`Jar`** aplica lo que dicen las reglas (empujones, fuerzas y esporas) y `FusionFx` dibuja la onda.
- **`GameHelps`** (M-33), pieza nueva de `Game`: se lleva de `game.gd`, que ya tiene 500 líneas, lo de Romper (con su `BreakPicker`) y Cambiar, y añade el Imán. Romper y Cambiar se comportan igual que antes. Como toda pieza, recibe lo que necesita en `setup()` y no guarda a su dueño.
- **`Game`** dispara la habilidad después de crear la criatura de una fusión y avanza el Imán en su reloj, antes del paso del tarro.
- **`QaBridge`** publica también `magnets` y `magnet_left`. Solo añade claves, así que el formato sigue en `"v": 1`.

## La partida automática

- Usa el **Imán** cuando el peligro lleva contando 0,5 s y se puede usar; Romper sigue entrando a los 1,5 s, así que el Imán va antes.
- Imprime `Imán: N parejas` al usarlo y `Habilidad: seta, N rotas` o `Habilidad: lobo, N empujadas` con cada habilidad.
- Las líneas de ayudas pasan a `Ayudas: 2 Romper, 5 Cambiar, 3 Imán` y `Ayudas de media: 1.8 Romper, 6.2 Cambiar, 2.5 Imán`.
- Las líneas `Partida:` y `Media de …` no cambian de forma.

## Pruebas unitarias

- `tests/game/test_abilities.gd`, nuevo: solo los niveles 4, 5 y 6 tienen habilidad; las esporas solo afectan a los niveles 1 y 2 dentro del alcance; el aleteo empuja hacia arriba y el aullido hacia el Lobo; el empujón baja con la distancia y es 0 en el borde y fuera; dos centros en el mismo punto no dan un número roto.
- `tests/game/test_magnet.gd`, nuevo: hay pareja solo con dos del mismo nivel; cada una tira de la más cercana de su nivel; una sola no se mueve; dos centros en el mismo punto no dan un número roto; la cuenta baja hasta 0 y no sigue.
- `tests/game/test_power_ups.gd`, cambiado: se empieza con 1 Imán; se gana al cruzar cada 4000 puntos y nunca hay más de 3; gastar uno; cuándo no se puede; su barra.
- `tests/game/test_round_snapshot.gd`, cambiado: las dos claves van y vuelven; sin ellas, 1 carga y ningún Imán en marcha; fuera de rango se rechazan.

## Fuera de la 0.7.0

- Las legendarias (0.8.0), las misiones, el reto del día y los tarros distintos.
- Habilidades de otras criaturas y habilidades que se disparan a mano.
- El área segura de la pantalla en móviles con barra de gestos: sigue en las [ideas](../../ideas.md).

## Verificación

- `--check-only` en cada script cambiado o nuevo; `--import` sin errores.
- `gen_ui_tokens.gd -- --check` y `check_ui_values.gd`.
- Las pruebas unitarias (GUT) salen con 0.
- **El equilibrio:** las medias de 20 partidas han ido de 14119 a 21725 puntos sin cambiar las reglas, así que 20 no bastan para comparar. Se juegan **100 partidas antes** de tocar nada, con el código de la 0.6.2 (hechas: 17196 puntos y 3 min 23 s de media), y **100 después**, sin un ERROR ni un WARNING (salvo el de Jolt). Tras el cambio, la media tiene que durar de 2 a 8 minutos y al menos 55 de 100 partidas llegar a la criatura 6 o más.
- Si la media pasa de 8 minutos, se ajusta el Imán, que es lo que las alarga, en este orden: su fuerza a 12 m/s², una carga cada 5000 puntos y, por último, 1,5 segundos.
- `--autoplay-resume` en una partida: `Tarro guardado:` y `Tarro leído:` idénticas.
- Fotogramas, a 720 × 1280 y con la forma de un móvil: los tres botones sin tapar el marco ni pisarse, cada onda, el Imán juntando parejas y las tres notas nuevas en el Álbum.
- A mano: el Imán con el ratón y con `-- --touch`; pausar con el Imán en marcha y seguir.
- El bot de QA, como manda la skill `plop-qa`: `completa` antes de publicar y `humo` después.
