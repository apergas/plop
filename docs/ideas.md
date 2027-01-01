# Ideas

Ideas y pasos pendientes del juego. Cuando una idea pasa a un spec y al [documento maestro](documento-maestro.md), se borra de aquí.

La idea del juego, su arquitectura y la preparación ya están en el [spec de la 0.1.0](legacy/specs/2026-11-16-version-0-1-0-design.md), en el documento maestro y en [CLAUDE.md](../CLAUDE.md).

## 2026-12-13 · Los evolutivos del usuario

El usuario diseñó cuatro evolutivos; se repartieron en cuatro versiones. La primera, «más jugoso», es la [0.4.0](legacy/specs/2026-12-13-version-0-4-0-design.md); la segunda, «la habitación», la [0.5.0](legacy/specs/2026-12-13-version-0-5-0-design.md), y la tercera, «poderes», la [0.7.0](legacy/specs/2026-12-28-version-0-7-0-design.md). Esta es la que queda, con lo que se propuso y lo que hay por decidir.

### Legendarias (Coloso y Albor, niveles 9 y 10)

Se hicieron una vez, en la 1.1.0 de la rama `arte-nuevo`, borrada el 2027-01-02: habría que hacerlas de nuevo. Lo de abajo es lo que se pensó antes.

- **Por decidir: el tamaño.** Siguiendo la escala, el nivel 10 mediría unos 4,4 m en un tarro de 6 m. Se propone romper la regla para ellas (del tamaño del Dragón o algo más, con su aspecto especial).
- **Por decidir: cómo se consiguen.** El diseño propone fusionar 3 Dragones, que choca con la regla de pares. Se propone: dos Dragones forman el Coloso (ya no desaparecen), dos Colosos el Albor y dos Albores desaparecen con el bonus. Otra opción: que aparezcan raras veces como pieza que cae.
- **El bonus** al fusionarlas: limpiar el tarro de niveles bajos o ×2 a los puntos el resto de la partida (un campo de `GameState`, guardado con el tarro).
- **Las misiones** («Consigue 3 Lobos en una partida») son otro sistema, con su guardado y su pantalla: irían con el reto del día, en otra versión.
