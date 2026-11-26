# Laboratorio de combate

Abrir `res://scenes/combat/tests/LaboratorioCombate.tscn` y pulsar **F6** en Godot.

- Elegir arma y armadura en los desplegables. Se muestran los atributos efectivos de Finn.
- Combate individual: Finn contra un Jarrito. Combate grupal: Finn contra tres Jarritos en una sola arena.
- **Jefe · Coloso de las Ruinas** inicia una prueba individual en su arena de ruinas con el equipo seleccionado. Puedes interrumpirla con «Cancelar prueba». La huida está bloqueada como en la historia.
- Victoria, derrota y huida regresan al selector. El botón «Cancelar prueba» permite interrumpir con el ratón. El coordinador conserva su protección de tres segundos entre encuentros.
- Antes de cada intento se restaura HP y se repone hasta diez unidades de cada consumible (respetando su límite). Sin EXP ni botín de recompensa.
- El catálogo descubre los recursos InventoryItem equipables de `data/items/`. Para añadir equipo: guardar un .tres con ID único, categoría OBJETO, ranura ARMA o ARMADURA y sus bonos. Abrir de nuevo la escena o pulsar «Actualizar catálogo». Los recursos editados externamente que ya estén cargados pueden requerir reiniciar la escena/juego por la caché de Godot.
- Actualmente hay tres armas (espada, hacha y mandoble) y una armadura (chaleco de cuero). El equipo futuro aparecerá sin editar el laboratorio. Atacar usa dos cortes con espada ligera, un golpe cargado con hacha/mandoble. Cada impacto tiene su comando de timing; fallarlo conserva el daño base y pierde el bono.
- Al abandonar la escena se restauran inventario, equipo y HP anteriores. No escribe partidas en disco ni cambia la escena principal.

Validación: `tests/laboratorio_combate_test.gd`, comprobaciones del catálogo, los tres encuentros reales, atributos equipados, cancelación y restauración. Captura gráfica revisada.
