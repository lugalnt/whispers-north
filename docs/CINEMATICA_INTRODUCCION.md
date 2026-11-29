# Introducción: llegada y sueño de Finn

`scenes/cinematics/Opening.tscn` se reproduce al pulsar Inicio cuando el destino de nueva partida es la casa. Mantiene el destino configurable de depuración: los demás destinos no pasan por la introducción. No cambia el arranque directo con F6 de los mapas ni la cinematográfica posterior de la plaza.

Finn llega con **Erland**, según la composición familiar indicada. La secuencia dura aproximadamente 119 segundos, con pausas de lectura y observación: llegada, estacionamiento, salida de ambos, dos viajes de mudanza, entrada al porche, anochecer y dormitorio. En el sueño, Finn camina hacia la derecha sobre negro; aparecen árboles por encima y debajo del recorrido hasta formar un bosque con las especies de las ruinas. Después aparece la cueva con destellos que salen de ella. Finn entra, ve siluetas y portal, se acerca al umbral y despierta sin cruzarlo.

El decorado de la habitación reutiliza `Cuarto` de `World_House.tscn`, sin ejecutar interacciones, misiones ni actores de gameplay. El resto son decorados independientes. La entrada rocosa del sueño tiene geometría propia y no instancia la cueva del pueblo. Las sombras no crean combates ni conceden recompensas.

## Recursos

- `assets/cinematics/opening_v1/MovingCrate.tscn`: caja 3D transportable, textura de mudanza existente.
- `DreamCaveEntrance.tscn`: arco rocoso irregular y fondo negro, diferente de la entrada del pueblo.
- `DreamPortal.tscn` y `dream_portal.gdshader`: marco de piedra, marcas luminosas y superficie de remolinos cuantizados; animación de pulsación.
- `dream_ground.gdshader`: aparición del suelo desde la oscuridad acompañando el avance de Finn.
- `finn_sleep_v2_source.png`: nuevo original de ImageGen. `finn_sleep_v2.png`: atlas RGBA 256 × 64, cuatro poses de 64 × 64 para el primer plano, con la paleta del protagonista, alfa binario, filtro nearest y sin mipmaps. Las versiones anteriores se conservan como fuente histórica.
- `erland_walk_v3_source.png` / `erland_walk_v3.png`: ocho poses de 32 × 32, cuatro de caminar y cuatro llevando carga, en atlas 128 × 64. Usan el ciclo original de Finn como referencia (`finn_walk_reference.png`, extraído por `tools/opening_walk_reference.gd`). Recorte común, pies alineados, pasos cortos y cambio de cuadro por distancia, como el protagonista. Las versiones anteriores se conservan pero no se usan en la introducción.
- `forest_reveal.gdshader`: aparición gradual por píxeles y brisa leve; conserva la altura del árbol en lugar de escalarlo desde una miniatura. También revela la cueva, sin deformación por viento.
- `car_engine_loop.wav`: motor alternativo CC0 de domasx2, bucle con tono/volumen según la marcha. Créditos en `assets/cinematics/opening_v1/CREDITS.md`.
- `dream_call.wav`: llamada original de ocho segundos, armónicos suaves sin voz, sintetizada por el generador.
- Automóvil, ruedas, montañas, casas y texturas reutilizan recursos del juego. Las ruedas conservan su giro local (sin billboard), la carrocería y el equipaje tienen suspensión independiente, y hay polvo y frenado. Erland articula brazos y piernas mediante sus nuevos cuadros; Finn usa sus animaciones existentes de caminar e interactuar.
- Música existente de PeriTune: `Morning Snowfields` en la llegada y dormitorio; `Deep Frost Calling` durante el sueño. Ambas usan el bus Music, fundidos de volumen y se detienen al saltar o finalizar.

Las cajas superiores se retiran primero. Cada caja visible tiene un estado definido: techo, carga o pila de destino. La carga interpola entre origen, manos y destino; las pilas superiores solo aparecen sobre cajas ya depositadas. El pueblo usa perspectiva, montañas, arboleda lejana y vegetación frontal. El sueño usa cámara ortográfica con un corredor despejado entre 56 árboles y 36 elementos bajos de las mismas especies que las ruinas.

La casa principal instancia **`scenes/world/Entities/CasaFinn.tscn`**, el mismo recurso de `World.tscn`, a escala 1.1, con fachada clara y porche. `FINN_RUTA` y `ERLAND_RUTA` llevan a ambos por delante del parachoques. Solo el primer viaje vuelve al coche; el segundo permanece junto a las cajas y enlaza sin cambiar de posición con la entrada al porche, rodeando las pilas depositadas. El primer diálogo de Finn dispone de siete segundos; la mudanza tiene 28 segundos. La entrada a la cueva dura seis segundos, mantiene la cámara estable, usa poses según la distancia recorrida, alinea los pies de cada cuadro y muestra una sombra de contacto. El acercamiento al portal empieza desde el encuadre anterior para evitar un corte brusco.

`tools/build_opening_assets.gd` reconstruye las tres escenas, los atlas mediante recorte/redimensionado nearest y la llamada sonora. Conserva los PNG originales. `scripts/cinematics/opening_props.gd` contiene la geometría; `scripts/cinematics/opening.gd` controla los planos, cámaras, movimiento, audio y subtítulos. Los prompts de revisión están en `assets/cinematics/opening_v1/PROMPTS_V2.md`.

## Controles y ciclo de vida

Usa `ui_cancel` o `pause` del Input Map para saltar. La pista se adapta al teclado/mando. Los planos avanzan automáticamente. Se puede ajustar `velocidad` en el Inspector; `iniciar_juego_al_terminar = false` permite revisar la secuencia sin iniciar una partida.

Completar o saltar marca `cinematica.introduccion`, prepara `Llegada_Cama` / `Camera1` y carga la casa. No completa el tutorial ni modifica el inventario. Nueva partida borra esa marca y vuelve a reproducirla. Los actores, audio y cámaras temporales pertenecen exclusivamente a la escena y se liberan al cambiarla.

## Validación

`tests/opening_test.gd -- --capture` captura trece planos y verifica todos los saltos, el avance hacia la derecha en negro, las dos orillas del bosque, el orden de aparición de la cueva y destellos, el giro de las ruedas, la conservación de las cuatro cajas en 101 muestras, rutas fuera de la huella del coche, continuidad al bajar y al acabar la mudanza, modelo real de la casa, duración del primer diálogo, cuatro poses durante la entrada a la cueva, música, las 16 etapas y la devolución del control junto a la cama tanto al completar como al saltar. La espera de finalización usa tiempo real, no una cantidad fija de frames dependiente de los FPS del equipo.

Validado el 2026-11-27 con Godot 4.7.2 / OpenGL Compatibility: prueba completa aprobada, incluido Inicio desde el menú y reinicio del progreso. Se revisaron las capturas y se corrigieron la oclusión de Finn y el solapamiento de los pinos. Los PNG de revisión están en `tests/opening_*.png`.

Revisión del 2026-11-28 validada con la misma prueba ampliada: aprobados el recorrido completo, los 16 puntos de salto, 101 muestras de la descarga, avance en negro, música y regreso a gameplay. Revisadas las diez capturas actuales, incluidas llegada, bosque, destellos y despertar. La importación del proyecto sigue reportando el WAV preexistente `drip_loop1.wav` no PCM; ese archivo no es usado por esta introducción. La ejecución de la prueba de introducción terminó sin errores.

## Generación de poses

ImageGen integrado, referencia `tests/finn_weapon_reference.png`. Prompt: “Create a production game sprite sheet of Finn matching the supplied reference identity EXACTLY: simple chunky low resolution pixel art equivalent to 32x32 pixels per cell, chestnut shoulder-length hair, pale skin, glasses, navy jacket, gray shirt, charcoal pants. Transparent background. One horizontal row of FOUR equal square cells, no text, no labels, no ground, no shadows, no bed, no props. Full character visible in each. Four sleeping/waking poses from slightly front right three-quarter view: cell1 lying on back, head toward upper left and feet lower right, eyes shut; cell2 same lying pose, subtle inhale; cell3 startled awake sitting up with bent knees, eyes open, elbows bent hands braced beside hips; cell4 seated catching breath, shoulders lowered. Large readable pixel clusters, limited muted colors exactly matching reference, NOT smooth detailed illustration. Keep full poses centered and entirely inside their own square cell with margins. These will be reduced to native32x32 with nearest neighbor. Sheet aspect4:1. Reference is identity/style only, do not copy its walking poses.”
