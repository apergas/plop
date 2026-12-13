# Versión 0.4.0: más jugoso

La cuarta versión de *¡Plop!* hace que lo que ya pasa en el tarro se vea y se oiga mejor:
- la fusión de dos Dragones se convierte en un espectáculo;
- los puntos vuelan hasta el marcador;
- las criaturas se achatan y suenan al chocar, como juguetes;
- Romper y Cambiar enseñan cuánto les falta para cargarse.

**No cambia ninguna regla del juego:** ni los puntos, ni la física, ni el guardado. Cubre M-16 a M-19 del [documento maestro](../../documento-maestro.md). Empieza cuando la 0.3.0 está en `develop`.

Viene de los evolutivos que el usuario diseñó el 2026-12-13. Se repartieron en cuatro versiones:
- **0.4.0, más jugoso:** este spec.
- **0.5.0, la habitación:** la historia del niño y el álbum de cromos.
- **0.6.0, poderes:** el Imán y las habilidades de las criaturas.
- **0.7.0, legendarias:** las criaturas 9 y 10.

Las tres últimas quedan apuntadas en [ideas.md](../../ideas.md) con sus dudas.

## Decisiones tomadas

| Pregunta | Decisión |
|---|---|
| ¿Las «físicas de juguete» cambian el rebote y la fricción? | **No: solo efectos** (achatarse y sonar). Con fricción baja y más rebote las pilas resbalan y cambia el equilibrio; eso sería una versión de equilibrio aparte, medida con la partida automática |
| ¿El temblor de pantalla se puede quitar? | Sí: sigue a la opción que ya existe, que pasa a llamarse **«Vibración y temblor»**. No hay clave nueva en el guardado |
| ¿Cuándo tiembla la pantalla? | Solo en la fusión de dos Dragones |
| ¿Cuándo se suman los 500 de los Dragones? | **Al momento,** como hasta ahora. La física los suelta en ese instante y solo sus figuras hacen el espectáculo: un tarro guardado a mitad de la animación sigue siendo correcto |
| ¿Qué fusiones lanzan puntos viajeros? | Las que forman un **nivel 5 o más** (Murciélago en adelante) y la de los Dragones; las pequeñas no, para no saturar |
| ¿De dónde salen? | Del punto de la fusión, no del centro de la pantalla |
| ¿El botón de una ayuda brilla siempre que está lista? | No: casi siempre hay alguna carga, y un brillo continuo sería ruido. **Brilla al ganar una carga:** tres pulsos y un «¡ding!» |
| ¿Animaciones con `AnimationPlayer`? | No: con `Tween` en código, como el resto del juego (las escenas solo tienen la raíz) |
| ¿Partículas? | `CPUParticles3D`, como `FusionFx`. El juego es 3D (aunque las criaturas se muevan en un plano) y usa el renderer Compatibility para la web |

## 1. La fusión épica de los Dragones (M-16)

- **Al tocarse dos Dragones,** pasa lo mismo que ahora:
  - los 500 puntos (`Chain.TOP_PAIR_POINTS`, con el combo) se suman al momento;
  - los dos salen de la física al momento;
  - vibra el móvil.
- **Sus figuras siguen en pantalla** y hacen el espectáculo, en unos 1,2 s:
  1. Se juntan en el punto medio (0,25 s).
  2. Suben juntas unos 3 m (0,6 s), dejando una estela de fuego: partículas del `color` y del `accent` del Dragón. Al despegar suena un «fuuush» nuevo (`whoosh`).
  3. Arriba estallan con el destello que ya existe (`FusionFx.flash()`), el arpegio de premio (`prize`) y el «+500».
- **La pantalla tiembla** 0,4 s, de forma suave, al estallar: se mueve el desplazamiento de la cámara (`h_offset` / `v_offset`), no su encuadre. Solo si «Vibración y temblor» está activada. Con la partida automática no tiembla.
- **Con la pausa** la animación se para, como los demás efectos; si la partida se pierde mientras tanto, termina igual.

## 2. Los puntos viajeros (M-17)

- **Una fusión que forma un nivel 5 o más** lanza chispas desde su punto:
  - 2 para el Murciélago (nivel 5), 3 para el Lobo, 4 para el Gólem, 5 para el Dragón y 6 para la pareja de Dragones;
  - lo dice una función nueva de `Chain`, `travels(level)`, según el nivel de las dos que se fusionan: 0 por debajo del 4 y `level - 2` desde el 4 (dos Setas, nivel 4, forman un Murciélago: 2 chispas; dos Dragones, nivel 8: 6).
- **Las chispas** son círculos del color de acento (`text-accent`) y del tamaño de un token nuevo, `spark-size`.
  - Vuelan en curva hasta el marcador de puntos, en unos 0,6 s cada una, saliendo una detrás de otra cada 0,05 s.
- **Al llegar la primera,** el marcador enseña los puntos nuevos; hasta entonces enseña los de antes.
  - Con cada chispa que llega da un saltito (la escala a 1,15 y vuelta) y suena una «moneda» (`coin`), cada vez un poco más aguda.
- **El «+150» que sube** sobre la fusión se queda como está.
- **Las fusiones de nivel 2 a 4** cambian el marcador al momento, como ahora.
- **Si se abre la pausa** con chispas en el aire, se paran con ella. Si la partida se pierde, el marcador enseña los puntos de verdad al abrirse la ventana del final.

## 3. Criaturas de juguete (M-18)

- **Al chocar con fuerza** contra el suelo, una pared u otra criatura, la figura se achata en la dirección del golpe y vuelve, elástica, en 0,18 s.
  - Solo cambia el dibujo: el colisionador sigue siendo una esfera de su radio.
  - La dirección es la del eje en el que más deprisa iba (la figura siempre está derecha):
    - si caía, se achata en vertical y se ensancha;
    - si iba de lado, al revés.
- **Cuánto se achata:**
  - los golpes por debajo de un umbral (unos 1,5 m/s) no hacen nada;
  - por encima, cuanto más fuerte, más, hasta un tope (un 25 %).
- **Una criatura recién formada** no se achata mientras hace su salto de aparición (`FusionFx.POP_TIME`).
- **Suena un «clack»:**
  - más grave cuanto más grande es la criatura (`clack_<nivel>`, ocho tonos, como los de `plop_`);
  - más fuerte cuanto más fuerte es el golpe.
- **Un limitador** evita que una pila que se asienta sea ruido:
  - como mucho unos 8 clacks por segundo en total;
  - cada criatura, como mucho uno cada 0,15 s.
- **Los valores** (umbral, tope, límites) se ajustan a ojo y a oído; los tests fijan sus formas, no sus números exactos.

## 4. Romper y Cambiar se cargan (M-19)

- **Cada botón de ayuda** lleva debajo de su texto una barra fina (`power-bar-h` de alto) con lo que falta para ganar la siguiente carga:
  - **Cambiar:** lo que va de los últimos 1000 puntos a los siguientes (a 1500 puntos, la mitad).
  - **Romper:** se llena por niveles, según lo cerca que está la criatura más grande de la partida del siguiente nivel que da una carga. Antes del 6, el nivel de la más grande entre 6; después, el 7 y el 8 se ganan de uno en uno: la barra está vacía hasta llegar.
  - **Sin barra:** con 3 cargas (no se gana más) y, en Romper, cuando la más grande ya es el Dragón (no hay más niveles que den carga).
- **Al ganar una carga,** el botón brilla con tres pulsos (un `Tween` sobre su `modulate`, unos 1,2 s) y suena un «¡ding!» (`earn`).
  - Una carga ganada por encima del máximo, que se pierde, no brilla.
  - Esto cumple la idea «Ganar una ayuda» de `ideas.md`, que se borra de allí.
- **Los botones** mantienen su tamaño (`power-button-w` × `hud-button`); la barra cabe dentro.

## Arquitectura

### Reglas puras

- **`Impact`** (nueva, `scripts/game/impact.gd`, `RefCounted`). Decide:
  - el achatado: dada la velocidad de antes del choque, la escala de la figura, `Vector3.ONE` si no llega al umbral;
  - el volumen del clack en decibelios, según la fuerza del golpe;
  - el limitador, una clase interna `Impact.ClackGate`: se le pasa la hora y la criatura, y dice si suena.
- **`PowerUps`** gana:
  - `swap_progress(state) -> float`;
  - `break_progress(state) -> float`.
  
  Las dos devuelven de 0 a 1, o −1 cuando no hay barra.
- **`Chain`** gana `travels(level) -> int`.

### Constructores

- **`SfxLibrary`** gana, sintetizados como los demás:
  - `clack_<nivel>`: un golpe corto y seco, de tono según el nivel;
  - `coin`: dos notas agudas;
  - `earn`: el «¡ding!», más brillante que `coin`;
  - `whoosh`: ruido que sube.
- **`FusionFx`** gana:
  - `epic(figures, at, radius)`: el vuelo y la estela;
  - `shake(camera)`: el temblor.
  
  Pasa de unas 90 a unas 150 líneas.

### Nodos y piezas

- **`CreatureBody`:**
  - guarda la velocidad del fotograma de física anterior;
  - al chocar (`body_entered`, que ya da el monitor de contactos), pregunta a `Impact`, achata su figura y emite `bumped(body, impact)`.
- **`Jar`:**
  - conecta el `bumped` de cada criatura, pasa por el limitador y emite `bumped(level, volume_db)` hacia `Game`;
  - `vanish(a, b, shake)` hace la fusión épica;
  - gana `screen_point(world) -> Vector2`, el punto de la pantalla de un punto del tarro (`camera.unproject_position`).
- **`PointsFlight`** (nuevo, `scripts/ui/points_flight.gd`, `CanvasLayer` sobre el HUD), una pieza de `Game`:
  - `fly(from, to, count)` lanza las chispas;
  - emite `landed(index)` por cada una que llega;
  - sigue la pausa (se para con ella).
- **`Hud`** gana:
  - `score_point() -> Vector2`, el centro del marcador;
  - `bump_score()`, el saltito;
  - `pulse_power(which)`, el brillo de un botón.
  
  Además, `set_power_ups()` recibe el progreso de cada ayuda.
- **`PowerButton`** gana su barra (un `ProgressBar` con el tema del juego) y su brillo.
- **`AudioDirector.play_sfx(id, volume_db := 0.0)`** gana el volumen opcional, para el clack.
- **`OptionsWindow`:** «Vibración» pasa a «Vibración y temblor».
- **`Game`** solo conecta:
  - los `bumped` de `Jar` con el sonido;
  - las fusiones de nivel alto con `PointsFlight`, y sus `landed` con el marcador y `coin`;
  - las cargas ganadas (lo que ya devuelve `PowerUps.earn()`) con `pulse_power` y `earn`;
  - `vanish(..., _options.vibration and _autopilot == null)`.
  
  Tiene 433 líneas y crecerá unas 25: lo nuevo vive en las piezas.

### Lo que no cambia

`save.json`, `SaveData`, `RoundSnapshot`, `GameState`, `JarSpec` (la física), `GameAutoplay` y las líneas que imprime la partida automática.

### Design system

- **Tokens nuevos** en `design/tokens.json`:
  - `power-bar-h`;
  - `spark-size`;
  - los colores de la barra: relleno enlazado a `text-accent`, fondo a una superficie translúcida de las que ya hay.
  
  Los dos temas (normal y alto contraste) los tienen.
- **Se documentan** en `design/2-fundamentos.md`; el contraste del relleno sobre el fondo de la barra, en `design/4-accesibilidad.md`.
- **Se regeneran** `UiTokens` y `tokens.css`; `check_ui_values.gd` sigue sin literales.
- **Nada es del núcleo:** el submódulo no se toca.

## Pruebas unitarias

- **`tests/game/test_impact.gd`**, nuevo:
  - un golpe por debajo del umbral no achata;
  - el achatado crece con el golpe y no pasa del tope;
  - el eje achatado es el dominante (caer achata en vertical, ir de lado en horizontal);
  - el volumen crece con el golpe;
  - el limitador no deja pasar más del máximo por segundo ni dos clacks de la misma criatura demasiado juntos, y vuelve a dejar con el tiempo.
- **`tests/game/test_power_ups.gd`**, ampliado:
  - el progreso de Cambiar a 0, 500 y 999 puntos (0, 0,5 y casi 1) y tras cruzar los 1000;
  - el de Romper por niveles de la más grande (antes del 6, entre el 6 y el 7, ya en el Dragón: −1);
  - −1 con 3 cargas.
- **`tests/game/test_chain.gd`**, ampliado: `travels()` da 0 para fusiones de nivel 1 a 3, crece con el nivel y da 6 para la pareja de Dragones (nivel 8).

## Fuera de la 0.4.0

- Cambiar la física (rebote, fricción) para que se sientan como juguetes: sería una versión de equilibrio.
- El temblor en otras fusiones.
- **0.5.0, la habitación; 0.6.0, poderes; 0.7.0, legendarias:** en [ideas.md](../../ideas.md).

## Verificación

- `--check-only` en cada script cambiado o nuevo; `--import` sin errores.
- `gen_ui_tokens.gd -- --check` y `check_ui_values.gd`, los dos con 0.
- Las pruebas unitarias (GUT) salen con 0.
- `--autoplay --autoplay-games=20 --fixed-fps 60 --headless`, sin un ERROR ni un WARNING (salvo el de Jolt). Como la física no cambia, las medias quedan en lo de siempre: de 2 a 8 minutos y la criatura 6 o más en al menos 11 de 20.
- **Fotogramas**, a 720 × 1280 y con la forma de un móvil:
  - **La fusión épica:** un tarro guardado a mano en el `APPDATA` de prueba (`save_autoplay.json`) con dos Dragones juntos, seguido con `--autoplay-resume`. El temblor no sale en la partida automática; se mira a mano.
  - Las chispas volando al marcador.
  - Una criatura achatada al caer.
  - Las barras de los dos botones, y un botón brillando al ganar una carga.
- **A mano, con el ratón y con `-- --touch`:**
  - el temblor con «Vibración y temblor» encendida y apagada;
  - los clacks de una pila que se asienta no saturan;
  - el «¡ding!» y la moneda se oyen.
- En un móvil de verdad lo comprueba el usuario.
