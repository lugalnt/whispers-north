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
