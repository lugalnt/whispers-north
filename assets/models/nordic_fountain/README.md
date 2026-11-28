# Fuente nórdica del pueblo

Modelo original de geometría editable, construido para Whispers of the North con las texturas de piedra y agua existentes del juego. Dos pilas de doce lados, pedestal de ocho caras, escalón, bordes de piedra y cuatro salidas de bronce. Diámetro exterior 7.8 unidades, altura máxima aproximada 3.4 unidades incluyendo el agua.

## Archivos

- `NordicFountain.tscn`: modelo nativo con materiales y AnimationPlayer; versión usada en el juego.
- `NordicFountain.glb`: modelo portátil con geometría, materiales, texturas y animaciones de gotas/ondas. En otros programas activar la repetición del clip `flow`; glTF no conserva el desplazamiento UV de Godot ni garantiza el ajuste de bucle.
- `res://scenes/world/Entities/Fountain.tscn`: entidad lista para colocar, con colisión y controlador del agua.
- `res://scenes/world/Tests/NordicFountainPreview.tscn`: vista iluminada de demostración (F6).
- `res://tools/build_nordic_fountain.gd`: generador reproducible del modelo TSCN y GLB. No necesita Blender.

## Agua

Ocho chorros geométricos separados: cuatro arcos del surtidor central a la pila superior y cuatro vertidos desde sus boquillas hacia la pila inferior. Veinticuatro gotas claras recorren esas trayectorias; dieciséis anillos animados indican las zonas de caída. Las piscinas tienen corriente superficial mediante desplazamiento UV, con la textura nordic_water y filtro Nearest. Agua estilizada opaca, sin refracción, simulación física ni dependencias de partículas GPU.

El ciclo nativo `flow` dura 1.6 s y se repite. `animar_agua` pausa/reanuda el conjunto; `velocidad_flujo` regula el ritmo. El pueblo conserva 0.6, equivalente a un ciclo de aproximadamente 2.67 s. Los materiales animados son locales a cada instancia.

## Integración

Fountain.tscn sustituye la malla provisional anterior. World_Town mantiene posición (-7.1823196, 0, 11.616127), nombre y radio de colisión 4.0. El emisor ambiental FuenteAgua de la plaza permanece en su escena; no se añade una segunda reproducción del mismo sonido. La salpicadura flotante periódica antigua se reemplaza por gotas/ondas situadas donde cae cada chorro. Los archivos originales anteriores se conservan, pero no los referencia la nueva entidad.

No permite entrar en la pila: el cuerpo estático ocupa la misma huella de colisión que antes. No añade agua interactiva ni cambios de navegación del pueblo.

## Validación

`tests/nordic_fountain_test.gd` pasa en Godot 4.7.2 Compatibility: carga TSCN/GLB, ocho chorros, 24 gotas, 16 ondas, pistas válidas, movimiento, pausa/velocidad, materiales independientes, raycast contra la colisión y colocación del prefab en World_Town. Captura revisada: `tests/nordic_fountain_preview.png`. El cierre de la prueba informa dos texturas no liberadas del controlador OpenGL; las comprobaciones funcionales terminan correctamente. No se realizó un recorrido manual completo por el pueblo.
