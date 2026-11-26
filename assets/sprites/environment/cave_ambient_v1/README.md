# Ambientación de cueva — 22/11/2026

Cuatro sprites originales generados con image_gen integrada, PNG RGBA. Prompts finales en PROMPTS.md.

| Archivo | Resolución | Uso previsto |
| --- | --- | --- |
| cave_water_drop.png | 1254 × 1254 | Gotas pequeñas desde techos húmedos |
| cave_dust_mote.png | 1254 × 1254 | Polvo mineral suspendido, muy pequeño en pantalla |
| cave_rock_chip.png | 1254 × 1254 | Fragmentos ocasionales de desprendimiento decorativo |
| cave_mist.png | 2172 × 724 | Bruma baja desplazable, alfa parcial hasta 156/255 |

Colores gris azul y marfil tomados del arte de roca existente. Originales con márgenes transparentes: ajustar tamaño por contenido visible, no por tamaño del lienzo. La neblina requiere mezcla alfa normal, sin alpha scissor; usar poca opacidad y pocas capas para conservar lectura del suelo.

Estado: imágenes generadas y revisadas visualmente, integridad PNG y alfa comprobados. Animación procedural disponible en CaveAmbientSprites.tscn; integrada en World_Cave; detalles y verificación al final. Los fragmentos son decoración, no un sistema de daño. No se garantiza repetición seamless de la neblina.

## Animaciones de cueva — 22/11/2026

Implementado `res://scenes/world/Entities/CaveAmbientSprites.tscn` con `scripts/world/cave_ambient_sprites.gd`: gotas aceleradas con intervalos, polvo suspendido oscilante, fragmentos con caída/giro ocasional y neblina baja con desplazamiento y fundidos. Reutiliza los cuatro PNG originales; no requiere spritesheets. Recorte alfa compartido, escala física, iluminación y profundidad activadas, sin colisión ni daño.

Por defecto: 8 gotas, 20 motas, 3 fragmentos y 3 capas de bruma. Cantidades, extensión X/Z, altura, velocidad y semilla editables en Inspector; cero desactiva cada tipo. El origen corresponde al suelo local. Instanciar por zonas y ajustar altura al techo y terreno; no hay detección automática de obstáculos. Respeta la pausa del árbol.

Vista de prueba: `res://scenes/world/Tests/CaveAmbientPreview.tscn` (F6). Colocado en World_Cave el 24/11; ver integración final. Validación headless Godot 4.7.2: `tests/cave_ambient_animation_test.gd` pasa con 34 sprites, los cuatro tipos visibles en movimiento, pausa/reanudación y 120 segundos simulados con posiciones y alfa válidos. No se realizó revisión gráfica de esta escena ni benchmark.

## Integración en la cueva — 24/11/2026

World_Cave instancia CaveAmbientSprites en cinco sectores (X=8, 21, 42, 63 y 79), a 0.03 sobre el suelo y con altura de emisión 5.7, bajo el techo. Total: 30 gotas, 80 motas de polvo, 5 fragmentos ocasionales y 10 capas de bruma. Cantidades fijas y semillas distintas; sin colisión, daño ni bloqueo del paso. Se conserva la pausa del árbol y la profundidad.

Gotas y fragmentos reciben luz local. Polvo y bruma emplean color tenue sin sombreado adicional para conservar lectura en sectores oscuros; no emiten luz ni iluminan la cueva. La bruma conserva mezcla alfa suave. Los sprites de hojas, insectos y aves siguen excluidos de los interiores.

Validación: cave_ambient_animation_test.gd pasa (cuatro tipos, movimiento, pausa y 120 segundos simulados); cave_ambient_map_test.gd pasa (125 sprites en cinco sectores dentro de los límites del túnel durante 30 segundos simulados por sector). Captura del escenario real revisada en Compatibility. No se realizó benchmark ni recorrido manual completo.
