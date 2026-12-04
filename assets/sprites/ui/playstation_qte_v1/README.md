# Indicadores QTE de PlayStation

22 símbolos transparentes de 32 × 32, creados como SVG nativos con geometría entera y contorno oscuro. Se superponen a `nordic_qte_v1/button_base.png`, conservando el marco, anillo, estados de acierto/fallo y timing existentes. No dependen de fuentes ni contienen una imagen de fondo.

- `cross`, `circle`, `square`, `triangle`: cruz azul, círculo salmón, cuadrado rosa y triángulo verde.
- `l1`, `r1`, `l2`, `r2`, `l3`, `r3`: hombros, gatillos y pulsación de sticks.
- `dpad_up/right/down/left`: cruceta.
- `lstick_up/right/down/left`, `rstick_up/right/down/left`: dirección y letra del stick.

## Integración

`scripts/ui/qte_playstation.gd` resuelve el primer evento de mando de cada acción desde Input Map. `ComandoAccion` selecciona estos iconos cuando `InputHints` reconoce PlayStation, Sony, DualShock, DualSense, PS4 o PS5. Interact usa cruz con el mapa actual; las secuencias de movimiento muestran el stick izquierdo. También se admiten botones reasignados y gatillos por eje sin modificar los controles.

Los índices de botón solo se consultan para presentar el símbolo: la entrada del combate sigue usando `event.is_action_pressed`. Teclado y otros mandos conservan sus indicadores. Ruido de stick inferior a 0.3 no cambia de dispositivo. Botones sin asset utilizan la etiqueta del Input Map.

Importación SVG a 32 px, filtro nearest en el QTE. Tamaño visual del lienzo del icono: 1.4 × radio del botón (33.6 px para radio 24); la silueta queda dentro del marco.

## Regeneración y comprobación

Ejecutar `python tools/build_playstation_qte.py` desde la raíz del proyecto y reimportar en Godot. Es geometría SVG editable, sin generación raster ni prompts de IA.

`tests/qte_playstation_test.gd` comprueba los 22 recursos, familias, mapeo de acciones, retorno al teclado y ruido del stick. Ejecutado con renderizado genera `preview.png`, que muestra la colección y dos QTE al tamaño del juego. No representa una prueba con mando físico; un mando presentado por Steam Input como Xbox se identificará como Xbox.

Validación del 30/11/2026: prueba de indicadores sin fallos y arranque normal de Godot sin errores. La prueba existente `qte_estado_test.gd` pasó sus comprobaciones de timing, daño y audio, aunque al ejecutarla como `--script` registró `Identifier not found: GameState` en `pause_menu.gd:296`, archivo con cambios previos ajenos a estos indicadores. No se modificó ese menú.
