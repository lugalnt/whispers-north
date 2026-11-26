# Auditoría de animaciones — 22/11/2026

Revisión de recursos y scripts activos, centrada en los paquetes originales del proyecto. No es una auditoría de todos los spritesheets heredados sin uso.

| Grupo | Estado y pendiente |
| --- | --- |
| Finn | Tiene caminar/interacción direccionales en player_32 y golpe en player_punch_32. No es un personaje completamente estático. Faltan animaciones definitivas específicas de las nuevas familias de armas según el alcance de Fase 2.6. |
| Jarrito | jarrito_frames incluye idle, attack, hurt y defeat. No necesita crear estos ciclos desde cero. |
| Erland | Cuatro vistas estáticas; faltan caminar y gestos/interacción animados. |
| Tres aldeanos originales | Una pose frontal por personaje; faltan vistas laterales/traseras, caminar y gestos. |
| Hoja | Ahora caída, balanceo, giro y fundido al reiniciar mediante movimiento procedural. |
| Libélula | Ahora vuelo oscilante y cambios suaves de inclinación. Falta aleteo dibujado. |
| Ave | Planeo horizontal con oscilación y entrada/salida gradual. Desde 22/11 usa gliding_bird con alas extendidas; no requiere aleteo para este comportamiento. |
| Brasero | Ahora parpadeo de luz en su prefab compartido; llama dibujada aún estática. |
| Reloj de pared | Agujas y péndulo están dibujados juntos; falta separarlos o crear cuadros para animarlos sin mover todo el reloj. |
| Hierbas de pared y vegetación original | Sin ciclo de viento propio; opcional añadir balanceo, conservando raíces y soportes. |
| VFX impacto/polvo/agua/brillo | Ya tienen escala y desvanecimiento en nordic_vfx.gd; faltan cuadros dibujados solo si se busca una animación más detallada. |
| Cofre | Tiene estados abierto/cerrado y lógica de apertura; no una secuencia dibujada de bisagra. |
| Muebles, rocas, nieve, cuadros, comida e iconos | Estáticos por función; no requieren animación para estar terminados. |
| Jefe/final | Arte y animaciones definitivas siguen pendientes según ASSETS_INTEGRACION. |

## Ambientación implementada

Instanciar `res://scenes/world/Entities/AmbientSprites.tscn`. Su origen representa el suelo. Configurar cantidades, extensión X/Z, altura, velocidad y semilla desde el Inspector; poner una cantidad a cero desactiva ese tipo. Por defecto: 12 hojas, 3 libélulas, 2 aves. Sin colisiones ni lectura de input. Procesa con la pausa del árbol y no usa relojes independientes que sigan avanzando durante la pausa.

Abrir `res://scenes/world/Tests/AmbientPreview.tscn` y ejecutar F6 para ver las tres animaciones y el brasero. La entrega inicial solo incluyó prefab y muestra. La integración posterior, autorizada el 22/11, ya distribuye hojas y fauna por los mapas exteriores y hojas por la arena; véase la sección final. El parpadeo sí se aplica a los braseros que ya instancian el prefab compartido, incluidos combate y ruinas.

Se conservan todos los PNG originales. No hay spritesheets nuevos ni aleteo simulado deformando todo el cuerpo. La hoja gira en el plano de cámara; aves y libélulas desplazan su pose original. La colocación definitiva requiere comprobar obstáculos visuales y alturas del terreno.

## Verificación

`tests/ambient_animation_test.gd`: 17 elementos, movimiento de cada uno, variación luminosa, pausa y 100 segundos simulados sin posiciones inválidas ni alfa fuera de rango. Ejecutado en headless y Godot 4.7.2 Compatibility; captura `tests/ambient_preview.png` revisada. La ejecución mostró avisos de permisos de log/caché de usuario, sin impedir completar la prueba. No se realizó benchmark ni recorrido completo de los mapas.

## Ambientación en mapas — 22/11/2026

Integrado AmbientSprites en World (jardín exterior de la casa, sendero y arboleda), World_Town (jardín de la fuente, oeste, este y camino a la cueva), World_ForestRuins (entrada, sendero y claro) y bordes posteriores de CombatArena. Doce volúmenes con semillas diferentes, 136 hojas, 18 libélulas y 7 aves en total entre escenas; no se cargan todos simultáneamente en exploración. La arena solo lleva 12 hojas laterales para conservar la lectura de QTE y combatientes.

Texturas de hoja verde, libélula y ave con recorte alfa compartido, escala física normalizada y variación de ±15 %. Reciben iluminación y respetan profundidad. Movimiento procedural existente, sin colisiones ni input, pausado con el árbol; coordenadas locales compatibles con la arena trasladada a Y=200. Interiores y cueva conservan sus efectos propios, sin fauna exterior. No se han creado cuadros nuevos de aleteo.


## Animaciones de cueva — 22/11/2026

Implementado `res://scenes/world/Entities/CaveAmbientSprites.tscn` con `scripts/world/cave_ambient_sprites.gd`: gotas aceleradas con intervalos, polvo suspendido oscilante, fragmentos con caída/giro ocasional y neblina baja con desplazamiento y fundidos. Reutiliza los cuatro PNG originales; no requiere spritesheets. Recorte alfa compartido, escala física, iluminación y profundidad activadas, sin colisión ni daño.

Por defecto: 8 gotas, 20 motas, 3 fragmentos y 3 capas de bruma. Cantidades, extensión X/Z, altura, velocidad y semilla editables en Inspector; cero desactiva cada tipo. El origen corresponde al suelo local. Instanciar por zonas y ajustar altura al techo y terreno; no hay detección automática de obstáculos. Respeta la pausa del árbol.

Vista de prueba: `res://scenes/world/Tests/CaveAmbientPreview.tscn` (F6). No colocado todavía en World_Cave. Validación headless Godot 4.7.2: `tests/cave_ambient_animation_test.gd` pasa con 34 sprites, los cuatro tipos visibles en movimiento, pausa/reanudación y 120 segundos simulados con posiciones y alfa válidos. No se realizó revisión gráfica de esta escena ni benchmark.

## Integración en la cueva — 24/11/2026

World_Cave instancia CaveAmbientSprites en cinco sectores (X=8, 21, 42, 63 y 79), a 0.03 sobre el suelo y con altura de emisión 5.7, bajo el techo. Total: 30 gotas, 80 motas de polvo, 5 fragmentos ocasionales y 10 capas de bruma. Cantidades fijas y semillas distintas; sin colisión, daño ni bloqueo del paso. Se conserva la pausa del árbol y la profundidad.

Gotas y fragmentos reciben luz local. Polvo y bruma emplean color tenue sin sombreado adicional para conservar lectura en sectores oscuros; no emiten luz ni iluminan la cueva. La bruma conserva mezcla alfa suave. Los sprites de hojas, insectos y aves siguen excluidos de los interiores.

Validación: cave_ambient_animation_test.gd pasa (cuatro tipos, movimiento, pausa y 120 segundos simulados); cave_ambient_map_test.gd pasa (125 sprites en cinco sectores dentro de los límites del túnel durante 30 segundos simulados por sector). Captura del escenario real revisada en Compatibility. No se realizó benchmark ni recorrido manual completo.

## Variantes Jarrito — 25/11/2026

Escupidor y Kamikaze: modelos con Idle, Walk, Alert, Encounter, Flame, Charge, Attack, Hurt y Defeat; sprites con idle, attack, hurt y defeat (16 cuadros por variante). Assets terminados y probados en JarritoVariantsPreview; pendiente integración de IA/acciones de combate y colocación. No hay sprites 2D de caminar. Detalles en ASSETS_INTEGRACION.md y README de cada variante.

Revisión de Jarritos tras video: las dos variantes pasan a 19 cuadros por atlas (4 idle, 6 attack, 3 hurt, 6 defeat), con tiempos y proporciones del original. Reemplaza la entrega anterior de 16 cuadros. Mantienen 64×64 y sin rostro. Ver ASSETS_INTEGRACION.md y PROMPT_MATCH_ORIGINAL.md de cada variante.

## Coloso — 25/11/2026

Disponibles siete clips 3D y cuatro animaciones de sprite (24 cuadros 128×128) en assets/creatures/Coloso. Contornos oscuros, rebote pequeño de reposo, ataque de aplastamiento y derrumbe final. Falta conectarlos al jefe existente y sincronizar el contacto del ataque; caminar 2D no incluido. Vista ColosoPreview.tscn.

Coloso 26/11: sprite articulado mecánico activo con 48 cuadros (idle/walk/charge/attack/hurt/defeat); caminata y ataque sincronizados en BossRuinasBattler. Sustituye el atlas de 24 cuadros y su rebote global. Modelo 3D anterior sin cambios.
