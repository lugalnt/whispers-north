# Coloso de las Ruinas — 25/11/2026

Basado en el guardián existente `assets/sprites/enemies/guardian_ruinas_boss.png`: piedra beige envejecida, articulaciones oscuras, puños y antebrazos de columna, cristales carmesí en hombros/casco y runas naranjas. Modelo nuevo low-poly articulado por nodos rígidos; sin esqueleto de deformación ni archivo .blend. Generador reproducible: `tools/build_coloso.gd`.

## Entrega

- `model/Coloso.glb`: modelo portable, materiales y siete clips.
- `model/Coloso.tscn`: escena nativa Godot, Idle automático.
- `combat/Coloso_Combat.png`: atlas RGBA 768×512, 24 cuadros reales 128×128, 20 colores, transparencia binaria y contornos oscuros.
- `combat/frames.tres`: idle, attack, hurt y defeat, seis cuadros cada uno con tiempos variables. Solo idle repite.
- `combat/Coloso_Combat.json`: regiones y duraciones en milisegundos.
- `combat/ColosoSprite.tscn`: AnimatedSprite3D listo para instanciar, Nearest, pixel_size 0.03.
- `source/coloso_atlas.png`: fuente image_gen; prompts en PROMPTS.md.

## Animación

Modelo: Idle (rebote leve), Walk (brazos/piernas alternados), Alert, Charge (flexión y brazos elevados), Attack (salto y golpe con ambos puños), Hurt (recoil de brazos y rebote), Defeat (hundimiento, desaparición del conjunto y caída de 12 escombros). Defeat conserva los escombros; cualquier otro clip restaura el modelo y oculta los restos. Frente -Z; altura aproximada 3.7 unidades.

Sprites: reposo estable sin cambios de dibujo de armadura, desplazamiento vertical 0/1/2/3/1/0 píxeles, ciclo de 0.80 s. Ataque 1.20 s, daño 0.70 s y derrota 1.40 s. Contornos oscuros también en cristales. No hay llama en este diseño. La máscara del casco pertenece al diseño original; no se añadieron expresiones caricaturescas. No hay caminar 2D dedicado.

## Vista e integración

F6 en `res://scenes/world/Tests/ColosoPreview.tscn`: muestra modelo y sprite y alterna los clips cada 2.5 s. Walk/Alert/Charge solo tienen equivalente 3D; la vista usa idle en el sprite durante esos clips.

World_ForestRuins instancia el modelo articulado en el santuario. BossRuinasBattler usa el sprite animado y sincroniza el impacto con el quinto cuadro de ataque (0.66 s). La animación de derrota termina en escombros.

## Revisión mecánica — 26/11/2026 (vigente)

El sprite se reconstruyó con nueve piezas: cabeza, torso, pelvis, dos brazos superiores, dos antebrazos con puños y dos piernas. Las piezas fuente y recortes están en source/mechanical_parts.png y source/part_0.png ... part_8.png. image_gen creó el arte de piezas; tools/bake_coloso_mechanical.gd ensambla jerarquías Node2D, mueve articulaciones por separado y captura las poses con Godot Compatibility. No son traslaciones de una sola imagen ni cambios aleatorios de dibujo entre cuadros.

Atlas vigente: combat/Coloso_Mechanical.png, 1536×1152, 48 cuadros de 192×192. Se conserva la densidad de píxel del personaje; el lienzo mayor agrega margen para los puños. frames.tres y ColosoSprite.tscn lo consumen. Seis secuencias de ocho cuadros: idle (1.00 s), walk (0.80 s), charge (0.90 s), attack (1.02 s), hurt (0.70 s), defeat (1.48 s). Idle/walk repiten; los demás conservan el final. En reposo los pies quedan plantados y se desplazan torso, pelvis, cabeza y codos con desfase. Los arranques cortos alternan con pausas, dando sensación de mecanismos que encajan. La derrota separa las piezas en una pila y conserva el último cuadro.

BossRuinasBattler usa walk y accion_aplastamiento_mecanico.gd: camina hasta el objetivo, carga y descarga los puños con contacto a 0.66 s, mantiene el QTE de esquive y regresa caminando. Se retiró de esta acción la deformación global, el salto y el deslizamiento de la embestida genérica. HP, ataque, defensa y poder no cambian. Margen inferior 42 px compensa el nuevo lienzo, pixel_size sigue en 0.025.

El modelo 3D y sus clips anteriores no se modificaron: esta revisión corresponde al sprite 2D articulado. El atlas Coloso_Combat.png de 24 cuadros se conserva como versión anterior y ya no es la fuente de frames.tres. No ejecutar build_coloso.gd para regenerar el atlas mecánico; usar bake_coloso_mechanical.gd con renderizado Compatibility.

Verificación: coloso_assets_test.gd pasa en Godot 4.7.2 Compatibility (48 cuadros, regiones, bucles, carga del battler/acción e instante de contacto). Comprobado que las 48 celdas tienen margen transparente sin recortes. No se realizó una partida completa de combate.

### Postura base compacta — 26/11/2026

Ajustada la postura del rig 2D para acercarla a la anterior: torso y hombreras más anchos, cabeza encajada más abajo, pelvis y piernas compactas y puños de mayor volumen adelantados. Ángulos base por articulación se suman al movimiento mecánico existente. Se conservan las seis animaciones, los 48 cuadros, los tiempos y el contacto a 0.66 s. Comparación visual en tests/coloso_rest_pose.png; las 48 celdas conservan margen sin recortes. No es sustitución del rig por el atlas estático anterior.

### Uniones de brazos — 26/11/2026

Hombros acercados al torso, pivotes de antebrazo recolocados dentro del codo y mayor solapamiento entre piezas. Añadidas juntas octogonales oscuras bajo hombros/codos para cubrir la unión al girar. Se regeneraron los 48 cuadros conservando postura compacta, tiempos y movimiento mecánico. Reposo y atlas completo revisados visualmente; la separación sigue siendo intencional únicamente en el derrumbe.
