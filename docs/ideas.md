# Ideas

Ideas y pasos pendientes del juego. Cuando una idea pasa a un spec y al [documento maestro](documento-maestro.md), se borra de aquí.

La idea del juego, su arquitectura y la preparación ya están en el [spec de la 0.1.0](legacy/specs/2026-11-16-version-0-1-0-design.md), en el documento maestro y en [CLAUDE.md](../CLAUDE.md).

## 2026-11-16 · Lo que hay que mirar en un móvil de verdad

- **Los botones de las ayudas y la barra de gestos.** Romper y Cambiar están en las esquinas de abajo con un margen fijo: en un móvil con barra de gestos o esquinas redondeadas podrían quedar debajo. Si pasa, dejar margen con el área segura de la pantalla (`DisplayServer.get_display_safe_area()`).
- **La música al abrir la web.** El navegador no deja sonar nada hasta el primer toque, así que la melodía del título puede empezar de golpe, sin su entrada suave. Si se nota, empezarla con el primer toque.
- **El tirón al crear la música.** Cada melodía se genera una vez (unos 100 ms en el ordenador); en un móvil lento podría notarse al abrir el título o la primera partida. Si se nota, prepararla antes.

## 2026-12-14 · Para la próxima versión

- **«Seguir» desde el título entra al tarro con la pausa abierta.** Lo pide el usuario: al pulsar «Seguir» en el título, el tarro debe empezar a correr sin el menú de pausa. Hoy `Game.resume_round()` reanuda el tarro guardado *en la pausa*, así que el jugador pulsa «Seguir» dos veces, una en el título y otra en la pausa. El bot de QA lo vio (`recreo/plop/feedback.md`, punto 2). A cuidar: que el tarro no arranque de golpe (quizá una cuenta atrás corta o que espere al primer toque) y que `--autoplay-resume` siga leyendo el mismo tarro.

## 2026-12-13 · Los evolutivos del usuario: 0.7.0 y 0.8.0

El usuario diseñó cuatro evolutivos; se repartieron en cuatro versiones. La primera, «más jugoso», ya es la [0.4.0](legacy/specs/2026-12-13-version-0-4-0-design.md), y la segunda, «la habitación», la [0.5.0](legacy/specs/2026-12-13-version-0-5-0-design.md). Estas son las otras dos, con lo que se propuso y lo que queda por decidir; se movieron una versión cuando la [0.6.0](legacy/specs/2026-12-14-version-0-6-0-design.md) pasó a ser la del aspecto redondo.

### 0.7.0 · Poderes

- **El Imán**, una tercera ayuda junto a Romper y Cambiar: se carga con puntos, máximo 3 (encaja con `PowerUps`), y atrae a las criaturas iguales cercanas con **fuerzas físicas**, no con `Tween` (pelearía con la física).
- **Las habilidades de las criaturas:** Seta (esporas que rompen los niveles 1 y 2), Lobo (aullido que atrae a las cercanas), Dragón o Murciélago (aleteo que lo levanta para desatascar).
- **Por decidir:**
  - **¿Automáticas o manuales?** Se propone que **se disparen solas al nacer la criatura** por una fusión: no hacen falta botones, ni cooldowns, ni guardar temporizadores con el tarro, y premian fusionar. Si son manuales: tocar una criatura choca con soltar (el dedo en el tarro apunta), así que irían como Romper (un botón y luego tocar, con el juego parado), y su cooldown de 15 s se guardaría con el tarro. Además, el HUD se llenaría de botones.
  - **¿Dragón o Murciélago?** El diseño dice «Dragón morado», pero el Dragón es naranja; el morado es el Murciélago.
- Todo se mide con 20 partidas automáticas: cambia el equilibrio.

### 0.8.0 · Legendarias (Coloso y Albor, niveles 9 y 10)

- **Por decidir: el tamaño.** Siguiendo la escala, el nivel 10 mediría unos 4,4 m en un tarro de 6 m. Se propone romper la regla para ellas (del tamaño del Dragón o algo más, con su aspecto especial).
- **Por decidir: cómo se consiguen.** El diseño propone fusionar 3 Dragones, que choca con la regla de pares. Se propone: dos Dragones forman el Coloso (ya no desaparecen), dos Colosos el Albor y dos Albores desaparecen con el bonus. Otra opción: que aparezcan raras veces como pieza que cae.
- **El bonus** al fusionarlas: limpiar el tarro de niveles bajos o ×2 a los puntos el resto de la partida (un campo de `GameState`, guardado con el tarro).
- **Las misiones** («Consigue 3 Lobos en una partida») son otro sistema, con su guardado y su pantalla: irían con el reto del día, en otra versión.
