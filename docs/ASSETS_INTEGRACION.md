# Integración de assets nórdicos — estado al 16 de noviembre de 2026

Estado general por fases: [AVANCE_DEMO.md](AVANCE_DEMO.md). La integración de casas y caminos incluye revisión visual y nueva ejecución de recorrido_fase1_test.gd sin fallos.

## Arquitectura de ruinas, arma importante y jefe — 16 de noviembre de 2026

- Paquete 3D modular `assets/models/nordic_ruins/` generado con `tools/build_nordic_ruins.py`: cinco variantes de columnas acanaladas rotas (`PilarRoto_Bajo`, `PilarRoto_PuntaBaja`, `PilarRoto_Medio`, `PilarRoto_PuntaAlta`, `PilarRoto_Alto`), portal roto de doble pilar (`ArcoRuina_Doble`), muro bajo de sillería (`MuroRuina_Tramo`), altar del arma (`Pedestal_Reliquia`) y monolito carmesí (`Monolito_Jefe`).
- Tres sprites RGBA generados e integrados en `World_ForestRuins.tscn`:
  - `assets/sprites/enemies/guardian_ruinas_boss.png` (`BossRuinasBattler.tscn` y `Guardian_Jefe` en `Zona_Jefe`).
  - `assets/sprites/items/nordic_v1/great_ruin_greatsword.png` (`data/items/mandoble_ruinas.tres` y `Pedestal_ArmaGrande`).
  - `assets/sprites/environment/nordic_decor_v1/ruin_runestone_stele.tscn` (`ruin_runestone_stele.png`, 6 estelas leíbles + sello oriental).
- Validación: `tests/forest_ruins_fase5_test.gd`, `recorrido_fase1_test.gd`, `camera_route_test.gd` y `sector_cameras_test.gd` con 0 fallos y revisión de capturas en `GL Compatibility`.

## Modelos originales de casas — 16 de noviembre de 2026

- Paquete `assets/models/nordic_houses/`: CasaRoja, CasaEntramado y CasaPorche, cada una en `.tscn` editable y `.glb` exportado. Geometría original con texturas ya existentes; no añade nuevas texturas PNG al catálogo. `preview.png` es una captura de revisión, no un asset de superficie.
- Fachadas roja, yeso con entramado y madera oscura con porche; tejados a dos aguas, ventanas en cuatro lados, puertas, chimeneas, zócalos y molduras. Fuente reproducible: `tools/build_nordic_houses.py`.
- Escenas `.tscn` con colisión de volumen principal y marcador Entrance. Frente +Z, origen al suelo, escala 1. Puertas visuales, sin interiores ni transiciones. Aleros y porche no amplían la caja de colisión.
- Validación: instanciación de las tres escenas, comprobación de colisión/marcador, exportación GLB y captura conjunta inspeccionada en Godot 4.7.2. Abrir `assets/models/nordic_houses/Preview.tscn` para revisar.
- **Integrado en World_Town**: 13 instancias sustituidas por los tres modelos nuevos. Escala 0.76, salvo House_C2 a 1.05; orientación hacia calles y apoyo en Y=0.07861329. Revisión visual del pueblo y recorrido entre zonas sin fallos. El exterior de la casa del protagonista en World conserva su geometría e interacción existentes.

## Catálogo de assets generados

Actualizado el 16 de noviembre de 2026 mediante revisión de archivos y referencias de escenas, scripts y recursos. Hay **89 PNG originales en dieciséis paquetes** (sin contar capturas de revisión). «Generado» significa que el archivo está disponible; «integrado» significa que existe una referencia en el juego. La creación de un material o una escena reutilizable no implica que se haya colocado en un mapa.

Las rutas de esta tabla son relativas a `res://`. Los README de cada paquete conservan sus prompts de `image_gen`, instrucciones y limitaciones de generación; este documento registra el estado de integración posterior.

| Paquete | Ruta | PNG | Contenido y estado |
| --- | --- | ---: | --- |
| Casa y ambiente | `assets/sprites/environment/house_ambient_v1/` | 14 | Nueve texturas para geometría de casa/ventanas, dos adornos de pared y tres sprites ambientales. Generados; pendientes de asignación y animación. |
| Decoración de cuatro zonas | `assets/sprites/environment/nordic_decor_v1/` | 8 | Ocho assets integrados en casa, arena, pueblo y cueva; ver detalle al final. |
| Superficies base | `assets/sprites/environment/materials/nordic_v1/` | 6 | `wood_wall`, `red_roof`, `cold_grass`, `dirt_path`, `combat_ground`, `village_stone`. Integrados en superficies compatibles; detalles abajo. |
| Vegetación y obstáculos | `assets/sprites/environment/nordic_props_v1/` | 6 | `nordic_pine`, `grass_tuft`, `mossy_rock`, `snow_bank`, `wildflowers`, `dense_bush`. Incluyen escenas en `scenes/world/Entities/NordicProps/`; integración inicial y restricciones descritas abajo. |
| Interfaz Nordic Carved | `assets/sprites/ui/nordic_carved_v1/` | 5 | `button_normal`, `button_hover`, `button_pressed`, `menu_panel`, `inventory_slot`. Temas de menú/gameplay integrados. Foco y deshabilitado son estilos, no PNG adicionales. |
| Objetos | `assets/sprites/items/nordic_v1/` | 11 | Cofre `chest_closed`/`chest_open`; comida `rye_bread`, `nordic_cheese`, `wild_berries`; armas `short_sword`, `wood_axe`; drops `ceramic_shard`, `forest_crystal`; dinero `coin_pile`; llave `old_wood_key`. Nueve iconos de inventario y dos estados de cofre integrados. |
| Maderas por superficie | `assets/sprites/environment/materials/nordic_wood_v1/` | 6 | Seis PNG y seis materiales `.tres` disponibles. Integradas en casa, fachada, vigas, pasarela y ruinas; ver asignaciones abajo. |
| Superficies complementarias y agua | `assets/sprites/environment/materials/nordic_surfaces_v2/` | 8 | `cave_rock`, `fractured_rock`, `ruin_masonry`, `cream_plaster`, `packed_snow`, `frozen_ice`, `nordic_water`, `woven_wool`. Integradas en cueva, rocas, ruinas, casa, detalles de nieve/hielo y piscina de fuente. |
| Efectos visuales pequeños | `assets/sprites/vfx/nordic_v1/` | 4 | `hit_spark`, `step_dust`, `water_splash`, `pickup_glint`. PNG con alfa, animados mediante Tween y conectados a daño, pasos, agua y recogidas. |
| Fondo de montañas | `assets/sprites/environment/backgrounds/nordic_v1/` | 1 | `snowy_mountain_panorama.png`: panorama nevado con cielo transparente. Integrado en World, World_Town y CombatArena con escala normalizada y revisión visual. |

## Fondo de montañas integrado — 16 de noviembre de 2026

- `snowy_mountain_panorama.png` (1774 × 887, RGBA) sustituye la textura antigua en World, World_Town y CombatArena.
- Pixel size normalizado por 510/1774 para conservar anchura del recurso anterior. En exteriores se ocultan las copias superpuestas y la fila vertical duplicada; se conservan cuerpos y límites físicos existentes.
- Combate: cielo opaco detrás de la transparencia del panorama y ampliación moderada del fondo al encuadrar grupos. No se modifica la formación ni la cámara del combate.
- Validación: importación y capturas de vecindad, pueblo y combate de tres jarritos. `grupo_jarrito_test.gd`: 0 fallos. Las capturas comprueban estos encuadres; no constituyen una validación de todos los ángulos posibles ni de repetición seamless.
- Auditoría de los ocho paquetes: 47 PNG con referencia en escenas, scripts, materiales, temas o recursos. La auditoría incluye dependencias en `assets/` y excluye tests y la escena de preview del tema. Registrar iconos en ItemDatabase no equivale a distribuir todos los objetos como botín ni implementar equipamiento/economía.

## Asignaciones completadas — 14 de noviembre de 2026

| Paquete | Uso efectivo |
| --- | --- |
| Maderas | `light_pine_planks`: ambos pisos de la casa; `birch_furniture`: muebles, puertas y escalera con tintes coherentes; `dark_oak_panels`: vigas exteriores; `red_painted_siding`: fachada de la casa de World; `weathered_boardwalk`: tablones de la cueva; `mossy_old_timber`: vigas caídas de las ruinas. |
| Superficies | `cave_rock`: paredes/techo de cueva; `fractured_rock`: reborde de cueva y rocas de pueblo/bosque; `ruin_masonry`: seis conjuntos decorativos de pilares del bosque; `cream_plaster`: paredes de la casa; `woven_wool`: manta y alfombra; `packed_snow`/`frozen_ice`: detalles de entrada y charco en cueva; `nordic_water`: material de piscina de la fuente. |
| VFX | `scripts/vfx/nordic_vfx.gd`: impacto al recibir daño efectivo en Battler; polvo por desplazamiento real sobre suelo del jugador; destello tras recoger una cantidad aceptada; salpicadura periódica con la fuente animada. Escala y fundido, con liberación automática en 0.18–0.38 s. |

Los materiales usan filtro Nearest y escalas adaptadas. Las superficies nuevas no añaden mecánicas de hielo/agua. Los detalles de ruinas y cueva son decoración sin colisión y no completan sus fases de diseño. La fuente ahora usa el modelo nórdico original y chorros geométricos descritos en la revisión del 27/11/2026 al final del documento.

## Correcciones de presentación — 14 de noviembre de 2026

- Opciones: fuente legible, fondo oscuro uniforme, controles dentro del panel, centrado y adaptación al tamaño de ventana. Fondo del menú ampliado para cubrir formatos altos sin franja gris.
- Pausa: panel lógico de 960 × 600 adaptable, margen interior adicional, estadísticas de menor tamaño, perfil más compacto y relleno en paneles interiores.
- Casa: pino de piso menos amarillo, muebles de abedul más cálidos, puertas y escaleras de la misma familia e iluminación más neutra en ambos pisos.
- `world_presentation.gd`: apoyo visual de árboles, pinos, arbustos y decoraciones sobre el suelo mediante raycast y límite alfa de textura; orientación vertical del billboard. Conserva las colisiones y marcadores originales.
- Arbustos de World retirados del centro del camino hacia su borde; se conservan referencias y teletransporte.
- Encuadre: zona segura central con corrección de cámara al salir el jugador de ella. Aplicado a las cinco zonas, incluidas cámaras bajo `Cameras`; no modifica cámaras de combate. Mantiene altura de cámara y usa inclinación de 30° al corregir. Atenúa la vegetación que se interpone delante del protagonista.

## Integrado

- Materiales cold_grass, dirt_path, wood_wall y red_roof en las superficies compatibles de World, World_Town, World_House y World_ForestRuins. World_Cave también referencia dirt_path para el suelo. CombatArena usa combat_ground. Las cinco plataformas de ruinas del bosque usan village_stone. Se mantienen los tamaños y colisiones originales.
- Iconos nuevos de queso, fragmento de cerámica y llave en sus recursos existentes.
- Seis recursos nuevos registrados en ItemDatabase: pan_centeno (6 HP), bayas_bosque (3 HP), espada_corta, hacha_lenador, cristal_bosque y monedas_laton. Los valores de curación son provisionales. No se añaden al inventario inicial ni a los drops automáticamente; se pueden asignar desde el Inspector a cofres y recogibles. Espada, hacha y monedas son objetos de inventario, no sistemas de equipamiento o economía.
- Cofre abierto/cerrado sustituido en Chest.tscn y retrato del cofre. Se conserva su lógica y se ajusta tamaño/apoyo a los PNG nuevos.
- Bush.tscn usa dense_bush conservando el teletransporte. Tree_Pine usa nordic_pine conservando nodos y colisiones; sus dos variantes visuales usan por ahora el mismo pino sin nieve.
- Pasto, flores, roca y nieve colocados como decoración inicial junto a caminos del bosque. Sus obstáculos se desactivan en esas instancias para mantener el recorrido actual. Esto no completa el diseño de bosque/ruinas de Fase 5.
- Menú principal, pausa/inventario y paneles de combate usan Nordic Carved. Casillas cuadradas usan inventory_slot. En gameplay se conserva una fuente legible mediante nordic_gameplay_theme.tres; el menú principal mantiene BridgeParapet.
- Los recogibles ajustan pixel_size al tamaño del PNG para no aparecer gigantes. Se preservan los archivos antiguos por si otras escenas o herramientas los necesitan.

## Todavía faltan assets o adaptación

| Elemento | Pendiente concreto |
| --- | --- |
| Casas del pueblo | Tres modelos originales integrados en las 13 casas de World_Town, con materiales por pieza, escalas y orientación ajustadas. Puertas decorativas: faltan interiores y transiciones propias de estas viviendas. |
| Caminos de vecindad y pueblo | nordic_path_v1 integrado en las cinco escenas de caminos de World y World_Town: 1218 celdas conservadas, bordes y esquinas reasignados por vecindad. Autotiling editable y nieve acumulada siguen pendientes; el grano presenta variaciones entre tiles. |
| Vegetación | Árbol frondoso original y variantes nevadas de árbol y pino. Árboles frondosos anteriores siguen en uso; el pino nuevo no incluye versión nevada. |
| Casa | Arte definitivo de cama, ropero, mesa, sillas, diario, espejo, cajas y alfombras. Maderas, cream_plaster y woven_wool ya asignadas; no sustituyen muebles ni alfombras completas. |
| Cueva y relieve | cave_rock y fractured_rock ya cubren los mapas de color de roca y grietas. Materiales aplicados; faltan entrada/relieve definitivos y revisión de UV en esas futuras mallas; mossy_rock sigue siendo un sprite decorativo. |
| Ruinas | Columnas, arcos, muros rotos y piezas arquitectónicas. village_stone y ruin_masonry integrados en plataformas/pilares de prueba; falta arquitectura definitiva. |
| Agua y terreno invernal | Agua, nieve y hielo ya tienen texturas base. Colocados detalles de cueva y agua de piscina; faltan orillas/transiciones definitivas y comportamiento del terreno. |
| Efectos visuales | Cuatro efectos conectados con animación por escala/fundido. Faltan spritesheets si se requieren animaciones dibujadas cuadro a cuadro. |
| Fondo de combate y paisaje | Panorama integrado en vecindad, pueblo y combate. Faltan variantes específicas por bioma si se desean fondos diferentes para cueva, bosque o jefe. |
| Personajes | Erland tiene cuatro vistas estáticas y retrato integrados en World_House; orientación al protagonista cercano, altura visual 1.9 y pivote al suelo. Faltan animaciones y retratos definitivos de los demás personajes. |
| Jefe/final | Sprite y animaciones del jefe, objeto narrativo definitivo y presentación del final. La espada nueva no se ha asignado por inferencia al objeto del desenlace. |
| Interfaz complementaria | Iconos de estados/acciones, barras y selector propios; panel de controles y diálogo todavía conservan estilos anteriores. |

## Comprobación

- Catálogo: 89 PNG en dieciséis paquetes; los dos atlas del camino ya están integrados en World y World_Town; las seis maderas, ocho superficies complementarias y cuatro VFX tienen usos conectados en el proyecto. El panorama nuevo está integrado y revisado como se detalla arriba. Las pruebas siguientes conservan su historial previo.
- `assets_nordic_test.gd`: carga/render de escenas y recursos, 0 fallos; inspeccionada la casa con la nueva paleta.
- `presentation_test.gd`: opciones dentro del panel, estadísticas dentro del marco, vegetación registrada para apoyo, veinte muestras de encuadre en cinco zonas y vida útil de cuatro VFX, 0 fallos. Capturas revisadas de opciones, pausa y World en formato ancho y ventana 900 × 700. Son muestras automatizadas, no una revisión manual de cada punto del mapa ni garantía contra toda oclusión por edificios.
- Regresiones ejecutadas: recorrido_fase1, casa_fase2, inventario_fase25, grupo_jarrito y encuentros; consultar el registro de avance para resultados finales.
- Pendientes visuales observados en esa revisión: atlas de caminos con bordes verdes y árboles frondosos antiguos. La antigua malla de chorro con forma de cúpula fue sustituida por chorros separados en la revisión de fuente del 27/11/2026.
- El bosque conserva geometría de prototipo. La importación mantiene avisos previos de UID duplicado de Erland/plantilla.

## Mantenimiento al generar nuevos assets

Al añadir un paquete o variante, actualizar este documento con nombre, ruta, cantidad, uso previsto y estado de integración. Registrar por separado generación, asignación a recursos/escenas y validación visual o pruebas efectivamente realizadas. Añadir los pendientes concretos y revisar el total del catálogo. No dar por resuelto un pendiente de modelado, UV, animación o gameplay solo porque exista un PNG relacionado.

## Decoración exterior — 16 de noviembre de 2026

- World (zona exterior de la casa): 28 instancias de flores silvestres, hierbas y piedras musgosas, agrupadas junto a la fachada y los bordes del sendero.
- World_Town: 42 instancias distribuidas por la plaza de la fuente, los jardines de las fachadas y las zonas verdes hacia la cueva.
- Instancias editables bajo DecoracionEntorno en cada escena; reutilizan NordicProps. Las piedras de estos grupos tienen collision_layer y collision_mask a cero. No se modifican sus prefabs ni las colisiones de piedras existentes en otras zonas.
- Altura visual adaptada al suelo por WorldPresentation y tamaños variados moderadamente. Entradas, caminos y encuentro de los tres jarritos conservados.
- Verificación: ambas escenas cargadas y capturadas en Godot sin errores. Inspección visual de decoración junto a casa y plaza. Script de revisión: tests/decoration_preview.gd.

## Iluminación — 16 de noviembre de 2026

- Casa: cinco faroles de pared visibles (dos en cuarto, tres en planta baja), con luz cálida localizada y sombras de muebles. Prefab editable FarolInterior.tscn, sin colisión. Relleno general reducido y ambiente neutro/frío para conservar lectura sin teñir toda la habitación de amarillo.
- World, World_Town y World_ForestRuins: sol compartiendo orientación (-48°, 32°), energía 0.55 y tono ligeramente cálido; ambiente frío 0.32 para iluminar sombras. Opacidad de sombra 0.72 y reflejo especular moderado. No se modifica la iluminación de cueva ni de combate.
- Validación visual en Godot Compatibility: cuarto, planta baja y los tres exteriores cargados/capturados sin errores con tests/lighting_preview.gd. Intensidad y altura de faroles ajustadas tras revisar la primera captura para reducir zonas sobreexpuestas y mantener las luminarias visibles.

## Tileset de camino — 16 de noviembre de 2026

- Paquete: `assets/sprites/environment/tilesets/nordic_path_v1/`. Dos atlas PNG RGBA, `nordic_path_tileset.tres` y `PathSample.tscn`. Arte generado con image_gen; prompts y coordenadas en README.
- 13 tiles: centro, cuatro bordes, cuatro esquinas exteriores y cuatro interiores. Exterior transparente para superponer sobre pasto/nieve. No incluye acumulación de nieve ni terrain/autotiling.
- Originales 1254 × 1254, importados por Godot a 96 × 96 con process/size_limit=96 en los .png.import. Celdas de 32 × 32; conservar estos ajustes. Fuente 0: nueve celdas. Fuente 1: cuatro esquinas.
- Verificación Godot 4.7.2: resolución importada y conteo correctos, escena de muestra guardada y render rectangular inspeccionado. Falta revisar todas las combinaciones de curvas en el mapa; la continuidad del grano no es matemáticamente garantizada.
- Integrado en World/Path (150 celdas), Main_Path_Section1 (94), Section2 (255), Section3 (173) y World_Town/Main_Path_Town_Section1 (546). Se conserva el trazado y tamaño físico; la escala 2D se compensa por el cambio de 8 a 32 px. El atlas antiguo se conserva como recurso de archivo, sin referencias desde estas cinco escenas. Conversor idempotente: tools/migrate_paths.gd.
- preview.png es una captura de revisión, excluida del conteo de assets originales.

## Erland Erki — 16 de noviembre de 2026

- Paquete: `assets/sprites/player/Erland (Padre)/nordic_v1/`. Dos PNG originales con transparencia, generados con image_gen a partir del diseño de Finn.
- `erland_idle_directions.png`: 1254 × 1254, cuadrícula 2 × 2 con frente, perfil derecho, espalda y perfil izquierdo. Poses estáticas; no es una animación de caminar.
- `erland_portrait.png`: 1312 × 1199, busto para diálogos y consejos. Cabello blanco peinado, lentes, mostacho y barba corta, traje oscuro y chaleco azul.
- README con coordenadas de atlas y PROMPTS.md con instrucciones exactas. Revisión visual de ambas imágenes y validación PNG RGBA/alfa completadas.
- Estado: integrado en World_House. erland_visual.gd selecciona entre cuatro vistas según la posición del protagonista respecto a la cámara, dentro de 2.5 unidades. AtlasTexture recorta márgenes transparentes por celda sin modificar los PNG; altura visual uniforme de 1.9 unidades y billboard vertical. Retrato asignado a InteraccionDialogo. Captura real del diálogo inspeccionada en Godot Compatibility; casa_fase2_test.gd: 23 pruebas, 0 fallos. Pendientes: animaciones de caminar/interacción y una eventual versión de pixel art a resolución final más baja.

## Ajustes tras pruebas Gupi — 16 de noviembre de 2026

Ver [REVISION_GUPI.md](REVISION_GUPI.md). No se generaron nuevas imágenes: se ajustó apoyo de decoraciones, sombra de sus planos, atenuación de árboles, cobertura exterior de terreno y proporciones de la cama. La cobertura del horizonte necesita acabado artístico. Los assets y originales permanecen disponibles.

## Bosque de fondo denso e irregular

Sustituida la cuadrícula de pinos del fondo de World y World_Town por distribución continua determinista con separación mínima entre troncos, mezcla de pinos y árboles de copa verde/nevada, variación de altura, anchura, orientación horizontal y tono. Se añaden grupos de arbustos, hierba, rocas musgosas y nieve como sotobosque. La franja queda entre 9 y 32 unidades fuera de los suelos jugables; no incluye colisiones ni ocupa accesos. Límite de 650 árboles por zona, con decoración agrupada adicional, reutilizando texturas existentes. Las escenas se renderizaron en Godot Compatibility sin errores y se revisaron capturas de casa y pueblo. No se ha realizado un benchmark en hardware de gama baja.

## Decoración de casa, combate, pueblo y cueva — 16 de noviembre de 2026

- Paquete: `assets/sprites/environment/nordic_decor_v1/`. Ocho PNG RGBA de 1254 × 1254, generados con image_gen integrada; README y PROMPTS.md incluidos.
- Casa: house_bookshelf y house_firewood. Combate: combat_broken_pillar y combat_brazier. Pueblo: town_bench y town_flower_planter. Cueva: cave_stalagmites y cave_mushrooms.
- Referencia de estilo: cofre nórdico existente; madera cálida, hierro y piedra azul gris, vegetación apagada. Cada archivo contiene una pieza decorativa independiente con fondo transparente.
- Verificación: revisión visual e integridad PNG, dimensiones y transparencia alfa de los ocho originales. Sin pruebas de escena en Godot.
- Estado: integrados. Ver el registro de integración al final: prefabs, colocación, luces y validación. Son sprites de una vista, no modelos tridimensionales.

## Integración del paquete decorativo

Los ocho assets de nordic_decor_v1 están integrados mediante prefabs editables en scenes/world/Entities/NordicDecor. Recorte AtlasTexture con umbral alfa 128 para ignorar residuos casi transparentes, escala por altura visible y apoyo al suelo; originales PNG conservados.

- Casa: dos estanterías y un leñero.
- Pueblo: dos bancos y cuatro jardineras cerca de la plaza y fachadas.
- Arena: dos columnas, dos braseros con luz cálida y ocho elementos de borde reutilizados (rocas, hierba, arbustos y nieve). Centro reservado a combatientes.
- Cueva: ocho grupos de estalagmitas, ocho de hongos y cuatro leñeros junto a las paredes, además de los faroles/cajas/rocas existentes. Tonos fríos adaptados a la cueva.
- Decoración sin interacciones ni nuevas colisiones; los hongos no son recogibles y la llama dibujada del brasero sigue estática. No se modificó la dificultad ni el botín.
- Validación: grupo_jarrito_test.gd sin fallos; suggestions_test.gd sin fallos y corredor central libre en cuatro tramos. Capturas revisadas de arena, cueva, casa y plaza.

## Ajuste de escala e iluminación de NordicDecor — 16/11/2026

- Los ocho prefabs usan `shaded = true`: reciben iluminación ambiental, luces locales y sombras del escenario en lugar de mantener brillo constante. Se mantienen sin proyectar sombras planas de billboard.
- Alturas base antes de la escala de cada instancia: estantería 1.85, leñero 0.50, banco 0.90, jardinera 0.65, columna 2.10, brasero 1.20, estalagmitas 1.65 y hongos 0.34 unidades.
- Recalculado pixel_size desde el recorte visible y apoyo a -0.015 del suelo. Matices moderados de madera, vegetación y piedra; retirada la corrección azul oscura artificial de cueva para usar luz real.
- Luz del brasero reubicada a la altura de la llama, con alcance 3.2 acorde al nuevo tamaño.
- Validación visual: capturas de casa, planta baja, plaza, arena y cueva. grupo_jarrito_test y suggestions_test: cero fallos. lighting_preview y decoration_preview finalizaron sin errores.
- Limitación: los assets siguen siendo sprites con perspectiva dibujada; la iluminación real mejora su integración pero no sustituye el volumen de un modelo 3D.

## Correcciones tras revisión de capturas — 16/11/2026

- Aumentadas las alturas base de estanterías (2.65), leñeros (1.05), bancos (1.65) y jardineras (1.20). Sustituyen los tamaños anteriores del ajuste de NordicDecor.
- Finn usa el 70% de escala visual solo en World_House, conservando apoyo de pies, cápsula y lógica de interacción. Combate y exteriores conservan su tamaño.
- En cueva el sprite recibe iluminación real y un relleno frío limitado a su capa visual para que no brille a intensidad completa ni quede negro; no ilumina el entorno.
- Cambios de cámara cercanos interpolados en 0.45 segundos. Teletransportes lejanos conservan su fundido. Mientras se mantiene una misma dirección de entrada, el movimiento conserva el rumbo del mundo al cruzar cámaras; al soltar o cambiar de dirección se toma la cámara nueva.
- Arena: montañas alejadas a Z=-22, vegetación intermedia con alturas y posiciones variadas, suelo con borde posterior oculto por vegetación y cielo ampliado. Luz solar orientada hacia el suelo, sombras habilitadas y sombras suaves de contacto bajo decoraciones.
- Validación: camera_comfort_test (4 comprobaciones), casa_fase2_test (23), suggestions_test y grupo_jarrito_test sin fallos. Capturas finales revisadas de casa, plaza, cueva y arena. La comodidad de cámaras durante recorridos largos queda sujeta a prueba manual del jugador; no se cambió el mapa de controles.

## Bosque de arena, sombras y cámaras fijas — 16/11/2026

- La arena reutiliza las tres especies del bosque del pueblo (pino, árbol nevado y verde): hasta 135 árboles con separación mínima, posiciones continuas, alturas 2.8–5.0 y varias profundidades. Montañas reducidas y alejadas a Z=-32; terreno extendido bajo el bosque. Captura de combate revisada y grupo_jarrito_test sin fallos.
- Árboles y decoración del mundo proyectan sombras con recorte alfa y doble cara, incluido el bosque distante y NordicDecor. Los prefabs con atlas conservan su apoyo original al suelo. decoration_preview finaliza sin errores.
- Eliminados por completo el giro automático look_at y la interpolación de transformaciones en world_presentation. Solo cambia la cámara activa cuando existe un encuadre fijo válido, con margen y espera de 0.65 para evitar oscilaciones. Se conserva el rumbo del movimiento mientras se mantiene la entrada.
- Tres cámaras fijas adicionales en el pueblo cubren la plaza sur, plaza este y calle central (Camera13–15). Validado el encuadre completo en siete puntos y que las 15 cámaras mantengan su transformación; fixed_cameras_test sin fallos. camera_comfort_test actualizado al contrato de cámaras fijas, sin fallos.
- Muebles cercanos a la fuente desplazados al exterior: centros a más de 6.5 unidades de ella. Añadidos tres bancos y cinco jardineras; total del paquete en el pueblo: cinco bancos y nueve jardineras. Captura revisada sin intersecciones con la fuente.
- Esta revisión sustituye la interpolación de cámaras descrita en el registro anterior. No se ha medido el coste de sombras adicionales en hardware de gama baja.

## Texturas de casa, pared y ambiente — 16 de noviembre de 2026

- Paquete: `assets/sprites/environment/house_ambient_v1/`. 14 PNG nuevos mediante image_gen integrada; análisis por nodo y recomendaciones de UV en README, prompts finales en PROMPTS.md.
- Revisados Cuarto/PlantaBaja de World_House, House_Violet y nodos de ventanas de los modelos nórdicos originales. El interior actual no incluye ventanas; el mapa de vidrio se destina a las ventanas exteriores y al espejo decorativo.
- Nueve texturas: furniture_oak, bed_linen, book_pages, diary_cover, window_glass, nordic_wool, cabinet_front, moving_crate y mountain_painting. Cubren piezas de cama, mesas, ropero/aparador, cajas, diario, espejo, alfombra, cuadro y superficies de ventanas. Maderas, suelos, puertas y paredes existentes siguen disponibles.
- Pared: wall_clock y wall_herbs. Ambiente: falling_leaf, dragonfly y flying_bird, una pose por elemento.
- Validación: revisión visual, integridad de 14 PNG, nueve RGB opacos y cinco RGBA con alfa 0–255. Tamaño 1254 × 1254 salvo reloj 1199 × 1312. Cuatro sprites regenerados para evitar halos.
- Estado: arte generado, sin asignación a escenas ni pruebas Godot. Pendientes mapeado por cara de frontales/cuadro/diario, materiales, escala y colocación. El vidrio es una representación opaca, no reflexión real. Los sprites de ambiente requieren animación/partículas; no incluyen ciclos de aleteo. No se garantiza repetición seamless de las texturas.

## NPCs genéricos del pueblo — 16 de noviembre de 2026

- Paquete: `assets/sprites/npcs/townsfolk_v1/`. Tres PNG RGBA de 1254 × 1254: villager_woman, villager_worker y villager_elder.
- Vecina con trenza/ropa verde y terracota, trabajador con gorro azul/abrigo ocre, vecina mayor con chal azul/vestido burdeos. Una pose frontal estática de cuerpo completo por personaje.
- Generados con image_gen integrada. README y PROMPTS.md incluidos. Variantes iniciales con halo descartadas.
- Validación: revisión visual e integridad PNG, tamaño y alfa 0–255 de los tres archivos finales.
- Estado: generados, sin asignar a escenas. Pendientes de escala/pivote, vistas adicionales, animaciones, diálogos y revisión en Godot.


### Integración de casa y aldeanos — 16/11/2026

- Integrados 14 assets: nueve texturas de superficies, reloj y hierbas de pared, y tres aldeanos. Excluidos por petición hoja, libélula y ave; no se instancian en escenas.
- World_House: roble en muebles y marcos; lino en colchón/almohada; papel y tapa del diario; cajas; tejido en manta y alfombra; frontal de ropero/aparador; espejo y cuadro. Paneles ilustrados con UV 0–1 en la cara visible. Espejo desplazado a x=-1.8 para despejar la librería.
- CasaRoja, CasaEntramado y CasaPorche: cristal dibujado en las ventanas, sin emisión, conservando geometría y marcos.
- Los tres NPCs existentes de World_Town usan villager_woman/worker/elder; conservan diálogos, recompensas y comportamiento de prueba. Alturas 1.95/2.05/1.85 m, pivote a suelo y=0.078613, colisión adaptada e indicador sobre la cabeza. Una pose frontal: faltan vistas direccionales y animaciones; no se simulan con la antigua plantilla blanca.
- Materiales iluminados por el escenario, filtrado nearest y sombras en sprites nuevos. Reloj 0.80 m e hierbas 0.70 m, sin billboard y junto a la pared del comedor.
- Validación: importación sin errores de escenas; casa_fase2_test: 23 pruebas, 0 fallos. Revisión de capturas reales de ambos pisos y los tres aldeanos junto a Finn mediante lighting_preview.gd y assets_preview.gd. Persisten advertencias previas de UID duplicados entre plantillas de Erland/Eris; no corresponden a estos assets.


## Preferencia de aldeanos — 17/11/2026

Por elección del usuario, los tres NPCs usan ahora los primeros diseños generados (1024 × 1536 RGBA), restaurados desde los originales. Segundas versiones conservadas en townsfolk_v1/alternatives_second_pass como alternativas de archivo, excluidas del catálogo principal. Recortes AtlasTexture recalculados por alfa >= 128 y pixel_size ajustado para preservar alturas 1.95/2.05/1.85 m, posiciones y colisiones. Integridad de los tres PNG verificada; pendiente nueva revisión visual en Godot. No se han generado imágenes adicionales.

## Cuadro de diálogo — 17/11/2026

- Paquete: `assets/sprites/ui/nordic_dialogue_v1/`. Un PNG original, dialogue_panel.png (2172 × 724 RGBA), generado con image_gen integrada.
- Estructura basada en NordicDialogueBalloon: panel horizontal, espacio libre para retrato opcional izquierdo, nombre/texto central e indicador derecho. Esos elementos siguen separados del fondo.
- Madera azul oscura y tallas discretas en las esquinas, referencia button_normal de Nordic Carved. README y PROMPT.md incluidos.
- Verificado visualmente y validado PNG/alfa 0–255. Generado, sin asignar a la escena; pendientes región, nine-slice, márgenes y revisión de legibilidad/resoluciones en Godot.

### Nuevo panel de diálogo — 17/11/2026
Integrado nordic_dialogue_v1/dialogue_panel.png en NordicDialogueBalloon. Importación limitada a 768×256, región útil (0,24,768,208) y nine-slice 68/62 px para conservar tallas. Retrato izquierdo de 180×180, nombre encima del texto a la derecha, márgenes protegidos y panel de 286 px incluido margen exterior. Retrato opcional cuando el diálogo no aporta imagen. Captura ui_dialogue_preview con Erland revisada en Godot.

## Assets QTE — 21/11/2026

- Paquete: `assets/sprites/ui/nordic_qte_v1/`. Seis PNG RGBA de 1254 × 1254, generados con image_gen integrada. README y PROMPTS.md incluidos.
- button_base, timing_ring, direction_arrow, result_success, result_miss y result_early. Cubren botón/anillo, direcciones por rotación y los resultados EXITO/FALLO/ANTICIPADO de ComandoAccion. Etiquetas de entrada y feedback textual permanecen dinámicos.
- Validación: inspección visual, integridad PNG, dimensiones y alfa 0–255; centro del anillo transparente comprobado.
- Estado: generados, sin asignación al combate. Pendientes calibración de radio/centrado, escala, lectura a tamaño real y animación. No hay cambios de timing, entrada ni gameplay, ni pruebas Godot realizadas para este paquete.

### Integración de QTE — 22/11/2026

Los seis assets de nordic_qte_v1 están conectados a ComandoAccion: botón/anillo, flechas rotadas, acierto/fallo/anticipado. Atlas de silueta visible cacheado, filtro nearest y proporciones conservadas. La etiqueta del botón y el texto del resultado siguen dinámicos. Vista gráfica revisada y pruebas de familias de armas sin fallos; tiempos y reglas intactos.

## Animación ambiental — 22/11/2026

- Sin nuevos PNG originales: el catálogo mantiene su cantidad. Auditoría de pendientes y guía en ANIMACIONES_PENDIENTES.md.
- AmbientSprites.tscn y ambient_sprites.gd: caída/balanceo/giro de hojas, vuelo oscilante de libélulas y planeo de aves. Reutilizan los tres sprites existentes, con cantidad/área/altura/velocidad/semilla configurables y pausa del árbol. Prefab disponible y AmbientPreview.tscn ejecutable; no distribuidos por mapas.
- combat_brazier.tscn incorpora brazier_flicker.gd: variación suave de energía en su luz existente; afecta sus instancias en combate y ruinas. El cuerpo y dibujo de llama permanecen estáticos.
- Validación: ambient_animation_test.gd completado en headless y Compatibility; movimiento de 17 elementos, pausa, luz y 100 segundos de ciclos. Captura de muestra revisada. Avisos del entorno por permisos de log/caché, sin fallos de la prueba.
- Pendientes: aleteo dibujado para aves/libélulas, cuadros de llama y reloj; caminar/gestos de Erland y tres aldeanos. La animación procedural no sustituye estos spritesheets. Captura de revisión excluida del catálogo original.

## Hoja adaptada a las copas — 22/11/2026

- Nueva variante house_ambient_v1/falling_leaf_green.png, 1254 × 1254 RGBA, generada con image_gen a partir de la hoja anterior y tree1.png como referencia de follaje. Forma ovalada y verdes medios con sombras verde azulado, sin tonos otoñales.
- ambient_sprites.gd usa ahora esta variante; conserva caída, giro, balanceo y tamaño normalizado. falling_leaf.png se conserva como alternativa otoñal. Es una hoja para árboles frondosos, no una acícula de pino.
- Revisión visual y validación PNG/alfa completadas. Prompt registrado en PROMPTS.md. No se modifica el arte de los árboles.

## Ambientación en mapas — 22/11/2026

Integrado AmbientSprites en World (jardín exterior de la casa, sendero y arboleda), World_Town (jardín de la fuente, oeste, este y camino a la cueva), World_ForestRuins (entrada, sendero y claro) y bordes posteriores de CombatArena. Doce volúmenes con semillas diferentes, 136 hojas, 18 libélulas y 7 aves en total entre escenas; no se cargan todos simultáneamente en exploración. La arena solo lleva 12 hojas laterales para conservar la lectura de QTE y combatientes.

Texturas de hoja verde, libélula y ave con recorte alfa compartido, escala física normalizada y variación de ±15 %. Reciben iluminación y respetan profundidad. Movimiento procedural existente, sin colisiones ni input, pausado con el árbol; coordenadas locales compatibles con la arena trasladada a Y=200. Interiores y cueva conservan sus efectos propios, sin fauna exterior. No se han creado cuadros nuevos de aleteo.

## Validación de integración ambiental — 22/11/2026

Ambientación animada integrada en exterior de casa, pueblo, bosque y arena. Se reutilizan hoja verde, libélula y ave con movimiento procedural y recepción de iluminación. Validaciones ejecutadas: ambient_animation_test.gd (movimiento, pausa, parpadeo y 100 segundos simulados) y ambient_maps_test.gd (cuatro escenas, 161 elementos, recursos, iluminación y altura local de arena), sin errores. Prueba gráfica Compatibility del pueblo revisada. Pendiente recorrido visual completo y benchmark; aleteo dibujado no disponible en los assets actuales. Detalles en ASSETS_INTEGRACION.md y ANIMACIONES_PENDIENTES.md.

## Cobertura exterior ampliada — 22/11/2026

Añadidos 24 arbustos en grupos irregulares alrededor de la casa, con escalas 0.68–0.94, recepción de luz y colisión del prefab. Acceso a la puerta libre. Ambientación ampliada de 12 a 29 volúmenes: patios y caminos de vecindad, calles/plaza del pueblo, recorrido del bosque y ruinas, y fondo de combate. Cantidades totales por escena: vecindad 128, pueblo 116, bosque 205, arena 24. Incluyen hojas, libélulas y aves; mantienen las animaciones y la pausa existentes. Casa interior y cueva excluidas explícitamente.

Validación de esta ampliación: ambient_maps_test.gd pasa en headless y Compatibility (473 elementos repartidos entre cuatro escenas; exclusión de casa/cueva). Captura del exterior de casa revisada; se recolocaron los grupos que invadían el sendero. No se realizó benchmark de rendimiento ni recorrido visual completo.

## Planeo y partículas de cueva — 22/11/2026

- house_ambient_v1/gliding_bird.png: nueva variante 1254 × 1254 RGBA con alas extendidas en planeo neutral. Activa en ambient_sprites.gd; conserva desplazamiento/oscilación sin necesitar ciclo de aleteo. flying_bird.png permanece como original anterior.
- cave_ambient_v1: cuatro sprites, cave_water_drop, cave_dust_mote, cave_rock_chip (1254 × 1254) y cave_mist (2172 × 724). Todos RGBA; neblina con alfa parcial hasta 156/255. Generados con image_gen integrada; prompts y guía incluidos.
- Verificados visualmente e integridad PNG/alfa. Partículas de cueva disponibles como arte, pendientes de emisores y colocación en World_Cave. No hay daño por desprendimientos ni nuevas colisiones.

Corrección de distribución de arbustos: los 24 arbustos se reparten ahora por toda World.tscn (ArbustosVecindad), con solo tres próximos a la casa, separados por sectores y escalas 0.58–0.72. Se eliminó el sombreado dinámico adicional en estos sprites con iluminación dibujada, igualando el tratamiento de vegetación existente mediante modulación suave y conservando sombras proyectadas. Vista general y cámara de casa revisadas en Compatibility; carga de cuatro escenas validada.

## Animaciones de cueva — 22/11/2026

Implementado `res://scenes/world/Entities/CaveAmbientSprites.tscn` con `scripts/world/cave_ambient_sprites.gd`: gotas aceleradas con intervalos, polvo suspendido oscilante, fragmentos con caída/giro ocasional y neblina baja con desplazamiento y fundidos. Reutiliza los cuatro PNG originales; no requiere spritesheets. Recorte alfa compartido, escala física, iluminación y profundidad activadas, sin colisión ni daño.

Por defecto: 8 gotas, 20 motas, 3 fragmentos y 3 capas de bruma. Cantidades, extensión X/Z, altura, velocidad y semilla editables en Inspector; cero desactiva cada tipo. El origen corresponde al suelo local. Instanciar por zonas y ajustar altura al techo y terreno; no hay detección automática de obstáculos. Respeta la pausa del árbol.

Vista de prueba: `res://scenes/world/Tests/CaveAmbientPreview.tscn` (F6). No colocado todavía en World_Cave. Validación headless Godot 4.7.2: `tests/cave_ambient_animation_test.gd` pasa con 34 sprites, los cuatro tipos visibles en movimiento, pausa/reanudación y 120 segundos simulados con posiciones y alfa válidos. No se realizó revisión gráfica de esta escena ni benchmark.

## Integración en la cueva — 24/11/2026

World_Cave instancia CaveAmbientSprites en cinco sectores (X=8, 21, 42, 63 y 79), a 0.03 sobre el suelo y con altura de emisión 5.7, bajo el techo. Total: 30 gotas, 80 motas de polvo, 5 fragmentos ocasionales y 10 capas de bruma. Cantidades fijas y semillas distintas; sin colisión, daño ni bloqueo del paso. Se conserva la pausa del árbol y la profundidad.

Gotas y fragmentos reciben luz local. Polvo y bruma emplean color tenue sin sombreado adicional para conservar lectura en sectores oscuros; no emiten luz ni iluminan la cueva. La bruma conserva mezcla alfa suave. Los sprites de hojas, insectos y aves siguen excluidos de los interiores.

Validación: cave_ambient_animation_test.gd pasa (cuatro tipos, movimiento, pausa y 120 segundos simulados); cave_ambient_map_test.gd pasa (125 sprites en cinco sectores dentro de los límites del túnel durante 30 segundos simulados por sector). Captura del escenario real revisada en Compatibility. No se realizó benchmark ni recorrido manual completo.

## Jarrito Escupidor y Jarrito Kamikaze — 25/11/2026

Dos variantes nuevas en `assets/creatures/JarritoEscupidor` y `assets/creatures/JarritoKamikaze`, con modelo GLB, escena nativa TSCN, atlas PNG RGBA, JSON de regiones, SpriteFrames y prefab AnimatedSprite3D. Se conserva el Jarrito original. Geometría/UV y cinco animaciones base proceden de su GLB; boquilla, bandas, refuerzos, fisura, rostro y efectos son geometría nueva creada por `tools/build_jarrito_variants.gd`.

Cada modelo incluye Idle, Walk, Alert, Encounter, Flame, Charge, Attack, Hurt y Defeat. Escupidor: ataque visual de ascua desde boquilla. Kamikaze: expansión, destello y esquirlas, con final destruido. Cuatro animaciones 2D de cuatro cuadros: idle, attack, hurt y defeat (32 cuadros en total); solo idle en bucle. Atlas originales generados con image_gen, prompts guardados. Escupidor 1254×1254 y Kamikaze 1230×1278; usar las regiones de frames.tres, no asumir celdas de 64 píxeles.

Vista conjunta: `scenes/world/Tests/JarritoVariantsPreview.tscn` (F6). Assets visuales preparados; todavía no hay nuevos Battler/IA, daño a distancia, autodestrucción de gameplay ni colocación en mapas. El controlador futuro del Kamikaze debe retirar al enemigo después de Attack y no volver a Idle. El ascua del Escupidor es visual.

Validación: jarrito_variants_test.gd pasa en Godot 4.7.2 Compatibility, verifica las pistas de las escenas nativas, carga ambos GLB exportados, reproduce Attack/Hurt/Defeat y comprueba los 32 cuadros y sus bucles. Captura conjunta revisada en tests/jarrito_variants_preview.png. El importador mostró avisos existentes de safe-save y UID duplicados de Erland; la prueba gráfica terminó sin errores.


### Jarritos sin rostro — 25/11/2026

Eliminadas las caras de Escupidor y Kamikaze: nodos de cejas/boca retirados del generador, GLB y TSCN regenerados; ambos atlas editados con image_gen sin ojos, cejas ni bocas en sus 16 cuadros. Se conservan dimensiones, regiones, nombres de animación y detalles distintivos. El generador ya no vuelve a crear rostros.

### Sprites Jarrito a 64×64 — revisión vigente

Escupidor y Kamikaze rediseñados con image_gen tomando Jarro_Combat.png como referencia directa: contornos escalonados, cerámica moteada, llamas angulares y ausencia de rostros. Exportación técnica mediante Godot (normalize_jarrito_atlases.gd): cada PNG mide 256×256, con 16 regiones de 64×64, alfa binario y paleta compartida de 17 colores. frames.tres y JSON actualizados; prefabs y battlers usan pixel_size 0.04, igual al original, con margen inferior de 4 píxeles. Modelos 3D intactos. Prompts guardados en PROMPT_64.md de cada variante. Esta revisión sustituye los atlas grandes y la escala 0.008 anteriores.

### Coherencia de animación Jarritos — revisión posterior al video

Analizado el video de 48.82 s y los cuadros/tiempos de Jarro_Combat.json y jarrito_frames.tres. El original mantiene estable la vasija en reposo mientras cambia la llama; las variantes anteriores cambiaban más la silueta y usaban cuatro cuadros uniformes por estado. Rediseñados ambos atlas desde una hoja de referencia de las 19 poses originales, usando image_gen y normalización técnica en Godot.

Estado vigente: atlas 1216×64 por variante, 19 cuadros 64×64, paleta cerámica compartida, proporciones y apoyo ajustados al original. Idle 4/0.56 s, attack 6/0.85 s, hurt 3/0.34 s, defeat 6/0.93 s. Copiados los tiempos por cuadro, no solo el promedio. Cuerpo de idle estable, sin rostros. Battlers con margen inferior 10 px y pixel_size 0.04. Escupidor emite ascua turquesa a 0.51 s e impacta a 1.06 s, manteniendo vuelo de 0.55 s; Kamikaze resuelve impacto a 0.68 s como la embestida base. El destello y daño del Kamikaze siguen siendo responsabilidad de su acción; el atlas termina en vasija rota, igual al original. Modelos 3D intactos.

Fuentes y prompts dentro de cada variante; generador vigente tools/match_jarrito_animations.gd. Los recuentos anteriores de 16 cuadros/atlas 256×256 quedan sustituidos por esta revisión.

Validación de esta revisión: jarrito_variants_test.gd pasa en Godot 4.7.2 Compatibility con 38 cuadros, tamaños 64×64, tiempos individuales idénticos al original, bucles correctos y píxeles visibles del cuerpo estables en idle. Comparativa original/Escupidor/Kamikaze revisada en tests/jarrito_matched_comparison.png. Se verificó carga/render de los assets; no se repitió una partida completa del laboratorio.

### Corrección de reposo y llama

Ambas variantes incorporan salto de reposo de 0/2/1/0 píxeles en sus cuatro cuadros, conservando el dibujo del cuerpo y el ciclo de 0.56 s. Sustituye la indicación anterior de cuerpo inmóvil. Se añadió contorno negro a las llamas con image_gen y se regeneraron los atlas de 19 cuadros 64×64. Fuentes actualizadas y prompt en PROMPT_OUTLINE.md. jarrito_variants_test.gd verifica tiempos, tamaños y desplazamiento del cuerpo, y pasa en Godot 4.7.2. Comparativa revisada visualmente.

## Coloso de las Ruinas — assets 25/11/2026

Nuevo paquete `assets/creatures/Coloso` basado en guardian_ruinas_boss.png: modelo articulado por nodos rígidos en GLB/TSCN, piedra beige, juntas oscuras, placas, runas y cristales carmesí. Siete clips 3D: Idle, Walk, Alert, Charge, Attack, Hurt, Defeat. Derrota con 12 escombros y restablecimiento al iniciar otro clip. Generador Godot en tools/build_coloso.gd; no requiere Blender.

Atlas RGBA 768×512, 24 cuadros 128×128, paleta de 20 colores y contornos oscuros. SpriteFrames/JSON: idle seis cuadros (0.80 s), attack seis (1.20 s), hurt seis (0.70 s), defeat seis (1.40 s). Reposo con rebote de 0/1/2/3/1/0 píxeles y dibujo estable. Transparencia binaria, Nearest y sin resplandor difuso. Fuente generada con image_gen integrada; PROMPTS.md documenta referencia e instrucciones. Prefab ColosoSprite.tscn.

Vista: scenes/world/Tests/ColosoPreview.tscn (F6). Pendiente integrar en BossRuinasBattler/World_ForestRuins y sincronizar Aplastamiento Rúnico: la entrega crea assets, sin modificar HP, daño ni encuentros. El salto visual debe coordinarse con el desplazamiento procedural de la acción al integrar. No hay caminar 2D dedicado.

Validación: coloso_assets_test.gd pasa en Godot 4.7.2 Compatibility; carga GLB/TSCN, siete clips y rutas válidas, derrota/restablecimiento de escombros, 24 cuadros 128×128 y bucles. Captura tests/coloso_preview.png revisada visualmente. Importación con aviso ambiental de safe-save; prueba de assets terminada sin errores. No se ejecutó combate integrado porque aún usa el arte anterior.

## Coloso articulado mecánico — 26/11/2026

Sustituido el sprite activo por Coloso_Mechanical.png: nueve piezas independientes capturadas en 48 cuadros de 192×192, seis secuencias (idle, walk, charge, attack, hurt, defeat). Reposo con pies apoyados y movimiento desfasado de torso/cabeza/brazos; marcha con piernas alternadas; brazos cargan por etapas y golpean; derrota desmonta las piezas. Los intervalos breves alternan con pausas para expresar peso mecánico. Los cuadros extra de margen evitan recortar las extremidades.

Integrado en frames.tres y BossRuinasBattler: caminar usa walk, margen inferior 42 px, misma escala física. Nueva accion_aplastamiento_mecanico mantiene daño y esquive existentes, sincroniza contacto a 0.66 s y evita squash/stretch, salto y arrastre de toda la imagen. Los clips del modelo 3D no se alteraron. Fuentes image_gen y prompt guardados; generador tools/bake_coloso_mechanical.gd. README del paquete explica el flujo vigente y las versiones conservadas.

Validación: coloso_assets_test.gd en Compatibility pasa (GLB/TSCN anteriores, 48 cuadros/regiones/bucles nuevos, battler y acción cargables, contacto 0.66 s). Las 48 celdas tienen margen transparente sin recortes. Pendiente prueba manual de una partida completa para evaluar el ritmo durante combate.

### Postura base compacta — 26/11/2026

Ajustada la postura del rig 2D para acercarla a la anterior: torso y hombreras más anchos, cabeza encajada más abajo, pelvis y piernas compactas y puños de mayor volumen adelantados. Ángulos base por articulación se suman al movimiento mecánico existente. Se conservan las seis animaciones, los 48 cuadros, los tiempos y el contacto a 0.66 s. Comparación visual en tests/coloso_rest_pose.png; las 48 celdas conservan margen sin recortes. No es sustitución del rig por el atlas estático anterior.

### Uniones de brazos — 26/11/2026

Hombros acercados al torso, pivotes de antebrazo recolocados dentro del codo y mayor solapamiento entre piezas. Añadidas juntas octogonales oscuras bajo hombros/codos para cubrir la unión al girar. Se regeneraron los 48 cuadros conservando postura compacta, tiempos y movimiento mecánico. Reposo y atlas completo revisados visualmente; la separación sigue siendo intencional únicamente en el derrumbe.

## Ataques extra del Coloso — 26/11/2026

Añadidos attack_punch, attack_stomp y attack_rune al sprite articulado: puñetazo con torsión, pisotón con apoyo alternado y descarga de glifos del pecho. Ocho cuadros 192×192 por clip; total vigente 72 cuadros en atlas 1536×1728. Se conservan articulaciones conectadas, postura compacta y tiempos no uniformes. El clip attack existente no cambia. Recursos SpriteFrames/JSON y vista ColosoPreview actualizados.

Duración/contacto: punch 1.02/0.54 s; stomp 1.08/0.70 s; rune 1.16/0.72 s. Son animaciones disponibles para integración, aún sin nuevas acciones de daño, VFX de impacto externos ni elección por IA. Modelo 3D sin clips adicionales. Fuentes y generador reutilizan las piezas ya aprobadas; no hay nuevo diseño del personaje. README del paquete detalla los eventos sugeridos.

Validado en Godot 4.7.2 Compatibility: 72 cuadros, nueve secuencias y eventos sugeridos a 0.54/0.70/0.72 s. Las 72 celdas mantienen márgenes transparentes sin recortes. Contact sheet de nuevos ataques revisado visualmente. No se verificó daño de los tres ataques porque su lógica aún no está implementada.

## Golpe universal de arma — 27/11/2026

Paquete nuevo `assets/sprites/vfx/weapon_hit_v1`: atlas transparente 512×256, 32 cuadros de 64×64, ocho colores y contorno oscuro. Cuatro clips sin bucle: slash, slash_diagonal, thrust e impact. Cada clip dura 0.32 s, contiene siete cuadros visibles y uno vacío; contacto sugerido a 0.07 s (cuadro 2). Sin espada ni personaje dibujado para reutilizar en armas distintas.

Incluye SpriteFrames, JSON de tiempos/regiones, prefab `scenes/vfx/WeaponHit.tscn` y componente `scripts/vfx/weapon_hit_vfx.gd`, con tamaño, velocidad, tinte, espejo, giro y cuadro inicial. Orientación hacia cámara y eliminación automática al finalizar. No genera daño ni colisiones. `scenes/world/Tests/WeaponHitPreview.tscn` permite ver las cuatro secuencias en bucle (F6).

Integrado en `accion_arma.gd`: ligera alterna corte horizontal/diagonal, colosal usa diagonal grande y más lento, distancia emite destello al llegar el proyectil. Empieza en el cuadro de contacto al aplicar daño para no añadir retrasos al QTE. Estocada disponible para otras acciones; ataques que no usen accion_arma.gd deben invocar el componente. No se alteran estadísticas ni cálculos de daño.

Fuente creada con image_gen integrado; prompt y original conservados en el paquete. Exportación técnica reproducible en `tools/build_weapon_hit_assets.gd`. `tests/weapon_hit_assets_test.gd` pasa en Godot 4.7.2 Compatibility: regiones, 32 cuadros, transparencia final, márgenes, tiempos, propiedades, orientación a cámara, carga de acción y autolimpieza. Captura revisada en `tests/weapon_hit_preview.png`. No se jugó una partida completa; la importación general también detectó un WAV preexistente incompatible (`drip_loop1.wav`), ajeno al paquete.

## Finn: animación de ataque equipado — 27/11/2026

Nuevo paquete `assets/sprites/player/weapon_attack_v1`: ocho cuadros nativos 32×32 en PNG RGBA 256×32, SpriteFrames y JSON. Generado con image_gen a partir del personaje original y normalizado con su paleta. Entrada/salida reutilizan sus píxeles de walk_side; piernas, torso, pelo y brazo cambian de pose durante preparación, golpe y recuperación. Pies en la misma línea, sin desplazar una imagen rígida. Fuente y prompt conservados; exportador `tools/build_finn_weapon_attack.gd`.

Clips sin bucle: weapon_swing (8 cuadros, 0.80 s), weapon_prepare (0–3, 0.42 s) y weapon_release (4–7, 0.38 s). Contacto en cuadro 4. Preparación adaptada a duración del QTE; descarga al resolverlo y al emitir daño/VFX. Recuperación colosal más lenta (0.475 s); no corta la secuencia antes de terminar. Los sprites no contienen arma, permitiendo usar el objeto equipado.

Integrado en player_battler.gd y accion_arma.gd para armas cuerpo a cuerpo. SpriteFrames privados conservan caminar y puñetazo. `scripts/combat/finn_held_weapon.gd` sigue el punto de la mano y su orientación por cuadro, también mirando a la izquierda. Agarre calibrado para espada corta, hacha y mandoble; nuevos campos visuales de InventoryItem permiten ajustar otras armas. Sin cambio de estadísticas o fórmulas de daño. Ataques a distancia y del mapa mantienen su comportamiento anterior.

Vista animada: `scenes/world/Tests/FinnWeaponPreview.tscn` (F6), tres armas con VFX. Captura revisada en tests/finn_weapon_preview.png y hoja en tests/finn_weapon_sheet.png. `tests/finn_weapon_attack_test.gd` pasa en Godot 4.7.2 Compatibility: cuadros, apoyo, tiempos, preparación sostenida, descarga, clips previos y agarre espejado. `tests/familias_armas_test.gd` finaliza con 0 fallos: QTE acertado/fallado, daño, doble corte, objetivo único, muerte en primer impacto y vuelta a base. No se realizó una partida manual completa.

## Finn: bloqueo y salto — 27/11/2026

Paquete `assets/sprites/player/defense_v1`: atlas RGBA 256×64, 16 cuadros de 32×32; block en primera fila y jump en segunda. Ocho poses por animación, sin bucle, con tiempos de 0.52 s y 0.62 s respectivamente. Paleta original y alfa binario; la primera/última pose de cada clip usa los píxeles originales de walk_side. Fuentes image_gen y prompts conservados; normalización reproducible en `tools/build_finn_defense.gd`.

Bloqueo: brazos en guardia, flexión de rodillas, absorción del impacto y recuperación sin levantar los pies. `animar_bloqueo()` comienza en cuadro 2 al contacto y dura 0.42 s; pasando false incluye la preparación. Activado desde CombatArena.aplicar_impacto al bloquear o realizar bloqueo perfecto, siempre que Finn siga vivo. No cambia daño, ventanas de QTE ni invulnerabilidad.

Salto: preparación, impulso, piernas recogidas, ápice, extensión y aterrizaje. PlayerBattler.animar_esquive usa los nuevos cuadros con ascenso real de 1.3 unidades; impulso a 0.08 s, ápice a 0.25 s, descenso a 0.35 s y aterrizaje a 0.47 s, recuperando postura a 0.62 s. Sustituye el salto con pose rígida y squash/stretch anterior solo para Finn. Una interrupción por otra animación, reposo o derrota cancela la elevación y evita que una recuperación atrasada sobrescriba la nueva pose.

Clips incorporados en copia privada de SpriteFrames, conservando caminar, puñetazo y arma. Integrados en defensas de combate; no se añade un botón de salto ni se cambia exploración. Prefab de demostración `scenes/world/Tests/FinnDefensePreview.tscn` (F6). Captura revisada `tests/finn_defense_preview.png`; hoja ampliada `tests/finn_defense_sheet.png`.

Validación específica en Godot 4.7.2 Compatibility: `tests/finn_defense_test.gd` pasa con 16 regiones, alfa, tiempos, apoyo de pies, elevación, aterrizaje, cancelación por ataque, defensa normal/perfecta y conservación de recursos del mapa. `tests/jarrito_combat_test.gd` termina con 0 fallos; `tests/coloso_combate_test.gd` completa 113 comprobaciones con 0 fallos, incluyendo los cuatro ataques y sus defensas. No se realizó una partida manual completa.

## Fuente nórdica del pueblo — 27/11/2026

Nuevo modelo original en `assets/models/nordic_fountain/NordicFountain.tscn` y `.glb`: dos pilas de piedra de doce lados, pedestal, escalón, bordes y boquillas de bronce. Geometría creada con Godot y texturas existentes ruin_masonry/nordic_water; generador reproducible `tools/build_nordic_fountain.gd`. No requiere nuevas imágenes generadas. Diámetro exterior 7.8 unidades y altura aproximada 3.4 con el agua.

Agua tridimensional: ocho chorros separados en dos niveles, 24 gotas en movimiento, 16 ondas en las zonas de caída y corriente UV en las piscinas. Clip nativo flow de 1.6 s en bucle. Materiales locales a instancia y filtro Nearest; agua estilizada opaca sin simulación física. El GLB incluye geometría y animación de transformaciones; repetir flow en el programa destino y recrear allí la corriente UV si se necesita.

Integrado sustituyendo el contenido visual de `scenes/world/Entities/Fountain.tscn`. El pueblo mantiene ubicación, velocidad 0.6, colisión de radio 4 y emisor ambiental existente. El controlador conserva pausa/reanudación y velocidad; se retira la salpicadura flotante antigua, reemplazada por ondas y gotas en los puntos de caída. Los recursos de la fuente provisional se conservan sin referencias en el nuevo prefab.

Vista F6: `scenes/world/Tests/NordicFountainPreview.tscn`. Captura revisada: `tests/nordic_fountain_preview.png`. `tests/nordic_fountain_test.gd` pasa en Godot 4.7.2 Compatibility: TSCN/GLB cargables, conteos de elementos, pistas, movimiento, pausa/velocidad, materiales independientes, colisión mediante raycast y ubicación en World_Town. Al cerrar, OpenGL informó dos texturas no liberadas; no fallaron las comprobaciones funcionales. No se realizó un recorrido manual completo del pueblo.

## Cinemática de llegada al pueblo — 27/11/2026

Integrada `scenes/cinematics/TownArrival.tscn` desde world_town.gd: primera aproximación a la fuente, plano del agua, apertura de plaza, Finn caminando hacia Erland, consejo con avance manual, sonido grave, mirada a la cueva y retorno al juego. Duración automática 16.4 s más lectura. Reutiliza los sprites de Finn/Erland, fuente nórdica, marco de diálogo y sonidos existentes; sin nuevos assets raster.

Vista directa F6: `scenes/world/Tests/TownArrivalPreview.tscn`. Bandera de sesión `cinematica.llegada_pueblo`: se marca al terminar/saltar y se limpia con Nueva partida. Saltar mediante ui_cancel/pause, avanzar mediante interact/ui_accept; pistas según dispositivo. Actores temporales, bloqueo por CoordinadorEncuentros y restauración de cámara/controles sin mover al jugador real. No modifica inventario ni misiones.

Documentación y tiempos en `docs/CINEMATICA_PUEBLO.md`. Se corrigió el recorte de orientaciones de Erland para admitir imágenes comprimidas. Prueba `tests/town_arrival_test.gd`: recorrido completo, diálogo, cámara, restauración, progreso, nueve puntos de salto, actividad ocupada, cancelación por retirada y activación por proximidad. Capturas revisadas de conversación y cueva en tests/town_arrival_dialogue.png y tests/town_arrival_cave.png.

### Corrección de cámara y oclusión de la cinemática

Bajado el plano de conversación para reducir la vista desde arriba. La copa del bosque distante que tapaba a Erland se oculta durante la cinemática y recupera su visibilidad al completar, saltar o cancelar. No se mueve el árbol ni su colisión. Verificado con capturas de diálogo/plaza y prueba de restauración de visibilidad integrada en town_arrival_test.gd.

## Cueva y Coloso · 27 de noviembre de 2026

En la cueva, el sello del pasaje y los tramos contiguos usan el mismo material de roca. La textura se proyecta en coordenadas del mundo para que la veta atraviese las uniones. Al revelar el pasaje, desaparecen el sello y su colisión.

En la arena, el Coloso usa el atlas de 72 cuadros regenerado con postura erguida. La escala de combate y los márgenes transparentes se ajustaron al dibujo. [Ficha del Coloso](../assets/creatures/Coloso/README.md)

## Introducción: llegada, mudanza y sueño (2026-11-27)
Integrada scenes/cinematics/Opening.tscn en Inicio, con Finn y Erland, automóvil del menú, cajas transportables, dormitorio, bosque que aparece al caminar, cueva onírica propia, siluetas y portal animado. Recursos nuevos en assets/cinematics/opening_v1/: tres escenas 3D, dos shaders, cuatro poses de Finn de 32 × 32 y llamada sonora original. Al terminar o saltar comienza el juego junto a la cama. Detalles, regeneración y pruebas: [CINEMATICA_INTRODUCCION.md](CINEMATICA_INTRODUCCION.md).

## Revisión de la introducción (2026-11-28)

Reemplazadas las poses activas de dormir/despertar por `finn_sleep_v2.png` (cuatro cuadros de 64 × 64, paleta del protagonista, alfa binario y nearest). Añadido `erland_walk.png` con ocho cuadros de caminar/cargar. El auto tiene giro de ruedas sin billboard, suspensión, polvo, frenado y motor CC0 alternativo; la música usa los temas existentes de PeriTune con el bus Music. Las cajas se descargan de arriba hacia abajo y se colocan progresivamente sin dejar pilas suspendidas.

El pueblo incorpora perspectiva, montañas y vegetación en distintas profundidades. Finn camina a la derecha en negro; aparecen 56 árboles y 36 plantas/rocas de las especies de las ruinas a ambos lados del corredor. Después se revela la cueva con 16 destellos, entra, ve siluetas y portal, se acerca y despierta. Nuevo shader `forest_reveal.gdshader`. Créditos, prompts y generador documentados en [CINEMATICA_INTRODUCCION.md](CINEMATICA_INTRODUCCION.md).

### Ajuste de continuidad y caminatas · 2026-11-28

La introducción utiliza `CasaFinn.tscn`, la misma fachada y porche de la vecindad. Rutas por delante del auto, regreso únicamente tras la primera entrega y entrada continua al porche después de las últimas cajas. Primer diálogo de Finn ampliado a siete segundos, tomas con más tiempo y duración total aproximada de 119 segundos. La entrada a la cueva mantiene un encuadre estable, sombra de contacto y pies alineados por cuadro; la cadencia depende de la distancia recorrida.

Nuevo atlas activo `assets/cinematics/opening_v1/erland_walk_v3.png` (128 × 64, ocho celdas de 32 × 32), generado con el walk-cycle original de Finn como referencia. Sustituye los pasos amplios de la versión anterior y elimina la oscilación artificial del cuerpo. Original y prompt conservados; generador actualizado. Pruebas de rutas, continuidad, poses y regreso a gameplay en `tests/opening_test.gd`.

## Indicadores QTE para PlayStation · 2026-11-30

Añadidos 22 SVG transparentes de 32 × 32 en `assets/sprites/ui/playstation_qte_v1/`: cuatro símbolos frontales, cuatro direcciones de cruceta, seis botones L/R y ocho direcciones de sticks. Conservan la base nórdica y el anillo de timing existentes, con símbolos de color y contorno oscuro. Son recursos vectoriales nativos sobre cuadrícula de píxeles, sin dependencia de fuentes.

`ComandoAccion` usa `InputHints` para reconocer PlayStation y `qte_playstation.gd` para resolver el botón/eje asignado a cada acción. Interact muestra cruz; las secuencias muestran el stick izquierdo según el Input Map actual. Teclado recupera su etiqueta al utilizarlo. No se modificaron acciones, ventanas de timing ni lógica de combate. Generador, vista previa y pruebas documentados en [la ficha de los indicadores](../assets/sprites/ui/playstation_qte_v1/README.md). Verificados 22 assets y alternancia de dispositivos mediante pruebas; pendiente comprobación con mando físico.
