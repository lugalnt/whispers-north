# Llegada a la plaza

Escena breve en tiempo real, integrada en World_Town. Se activa la primera vez que Finn entra a menos de 10 unidades de la fuente y no hay diálogo, combate, pausa ni transición en curso. Puede desactivarse desde `habilitar_cinematica_plaza` en el nodo raíz del pueblo.

## Secuencia

| Plano | Duración |
|---|---|
| Entrada desde negro | 0.8 s |
| Agua de la fuente | 3 s |
| Apertura hacia la plaza | 3 s |
| Finn camina hacia Erland | 2.5 s |
| Consejo de Erland | Hasta que el jugador avance |
| Sonido grave y reacción | 2 s |
| Vista del acceso a la cueva | 3 s |
| Regreso a la plaza | 1.5 s |
| Fundido final | 0.6 s |

Duración de planos automáticos: 16.4 s, más el tiempo de lectura. Erland dice: «Un consejo, Finn: observa antes de dar el siguiente paso». Se usan la fuente animada, los sprites existentes de Finn/Erland, el marco de diálogo nórdico, pasos sobre piedra y un impacto grave con tono reducido. El ambiente de la plaza continúa desde los emisores existentes. No hay voces grabadas.

## Controles y prueba

- `interact` o `ui_accept`: avanzar cuando aparece el consejo. La pista muestra la asignación del dispositivo actual.
- `ui_cancel` o `pause`: saltar en cualquier plano. Se consume el evento para que no abra además el menú.
- F6 sobre `scenes/world/Tests/TownArrivalPreview.tscn`: reproduce directamente la secuencia en una instancia del pueblo. Esta escena de prueba reinicia únicamente la bandera de la cinemática.

No se crean acciones nuevas de entrada. La cámara y los actores están en `scenes/cinematics/TownArrival.tscn`, con controlador `scripts/cinematics/town_arrival.gd`; tiempos y diálogo son editables allí. `velocidad` permite acelerar la reproducción en pruebas sin acelerar el mundo.

## Estado y restauración

La bandera `cinematica.llegada_pueblo` se marca al completar o saltar. Vive en GameState durante la partida, como el resto del progreso actual; Nueva partida la limpia. No se añade guardado en disco.

Los personajes de la toma son representaciones temporales: el jugador real permanece en su ubicación con su acompañante oculto junto a él. Se guardan y restauran visibilidad, procesamiento físico, interacción, velocidad y cámara. No se cambia inventario, misiones, posición, salud ni la instancia de Erland de la casa. La llegada y el retorno al juego ocurren mediante fundidos/cortes de cámara.

La cinemática reserva una actividad en CoordinadorEncuentros. Terminar, saltar o retirar el nodo libera la reserva y elimina cámara, interfaz, actores y sonidos temporales. Retirar el nodo o llamar `cancelar()` no marca el evento como visto. Los planos usan una máquina de estados sin corrutinas de recuperación pendientes.

## Validación

`tests/town_arrival_test.gd` ejecuta la secuencia en el pueblo real y verifica espera de diálogo, avance, cámara, restauración de control, progreso, salto en los nueve planos, exclusión de otras actividades, retirada durante reproducción y activación por proximidad. Capturas: `tests/town_arrival_dialogue.png` y `tests/town_arrival_cave.png`.

Se corrigió además `erland_visual.gd` para descomprimir la imagen antes de calcular las regiones de sus cuatro orientaciones; evita errores con texturas importadas comprimidas. No se alteró su diseño.

### Ajuste de encuadre y árbol de primer plano

Cámara de diálogo bajada de 5.8 a 4.2 unidades sobre el centro de la fuente y alejada de 8.5 a 9.5 en Z, conservando objetivo y tamaño del plano. Reduce el ángulo cenital y permite ver mejor las proporciones de los personajes.

Durante la secuencia se oculta únicamente la copa frondosa del bosque distante situada frente a los actores de la plaza. Se identifica por textura y posición relativa a la fuente, porque sus nodos se generan en ejecución. Su visibilidad se restaura al finalizar, saltar o retirar la cinemática; no cambia colisiones ni la distribución del mapa. La prueba verifica esa restauración y captura también el plano abierto en tests/town_arrival_plaza.png.
