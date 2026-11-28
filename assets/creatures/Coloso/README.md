# Coloso de las Ruinas

## Sprite de combate vigente · 27 de noviembre de 2026

El jefe de la historia y el laboratorio comparten un atlas de **1536 × 1728** con nueve animaciones de ocho cuadros de **192 × 192**. La postura de reposo sitúa la cabeza por encima de las hombreras y los puños a los lados de la pelvis. Las poses de ataque parten de las mismas articulaciones. [Atlas activo](combat/Coloso_Mechanical.png) · [Vista de reposo](../../../tests/coloso_rest_pose.png)

La escena del combatiente usa `pixel_size = 0.040`. El cuadro de reposo deja 43 píxeles transparentes bajo los pies y 47 sobre la cabeza. Estos márgenes sitúan los pies sobre el suelo y los indicadores a una altura visible de 4,08 unidades. Si cambia la silueta, regenerar los cuadros y revisar ambos márgenes en la escena. [Generador](../../../tools/bake_coloso_mechanical.gd) · [Escena del jefe](../../../scenes/combat/battlers/BossRuinasBattler.tscn)

## Historial del recurso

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

### Tres ataques adicionales — 26/11/2026

Se reutilizan las nueve piezas del rig actual, conservando postura compacta y juntas cubiertas. Nuevas animaciones de sprite, ocho cuadros 192×192 cada una:

| Clip | Movimiento | Duración | Momento de impacto/emisión sugerido |
| --- | --- | --- | --- |
| attack_punch | Carga asimétrica, torsión de torso y puñetazo lateral; brazo opuesto en guardia | 1.02 s | Inicio del cuadro 4: 0.54 s |
| attack_stomp | Apoyo sobre una pierna, elevación de rodilla y caída corta de pistón | 1.08 s | Inicio del cuadro 5: 0.70 s |
| attack_rune | Apertura de codos, concentración de cuatro glifos del pecho y descarga | 1.16 s | Inicio del cuadro 5: 0.72 s |

Índices de cuadro desde cero. Ninguno repite. Estos momentos se ofrecen para conectar daño/VFX; no se han añadido acciones, proyectiles ni patrones de IA nuevos. La acción de aplastamiento existente conserva su clip attack y contacto a 0.66 s. Los glifos son geometría 2D nativa del rig, capturada con el sprite, sin brillo difuso.

Atlas vigente ampliado a 1536×1728, 72 cuadros y nueve secuencias. Las seis filas originales conservan su orden y tiempos. frames.tres y Coloso_Mechanical.json incluyen las tres secuencias. F6 en ColosoPreview muestra también los ataques adicionales; el modelo 3D queda en Idle durante esos tres clips porque esta entrega amplía los sprites, no sus clips 3D. Regenerar con tools/bake_coloso_mechanical.gd. Contact sheet: tests/coloso_extra_attacks.png.

### Integración jugable y balance — 26/11/2026

Los tres clips adicionales ya tienen acciones reales. `BossRuinasBattler` usa `coloso_battler.gd` y recorre puñetazo, pisotón, descarga y aplastamiento. El puñetazo y la descarga permiten bloqueo/perfecto; el pisotón afecta al grupo con un esquive compartido, y el aplastamiento conserva su esquive con una carga previa visible. La descarga emite su proyectil a 0.72 s y conecta tras 0.40 s de vuelo. El daño/defensa, los avisos y los efectos se configuran en los recursos de la escena, sin modificar el atlas.

El jefe pasa a 48 HP y ataque 5, sin críticos aleatorios; el resto de ajustes y las pruebas están en [BALANCE_COMBATE.md](../../../docs/BALANCE_COMBATE.md). Los bloques anteriores describen las entregas históricas de arte: sus notas de «sin integración» y «HP sin cambios» quedan sustituidas por esta sección. La misma escena se consume desde la historia y el laboratorio.
