# Jarrito Kamikaze

Variante creada el 25/11/2026 a partir de la geometría, UV, textura y animaciones de `Jarro/model/Jarron_3D.glb`. El original permanece intacto.

## Archivos

- `model/JarritoKamikaze.glb`: modelo portable con geometría, materiales, textura y nueve clips.
- `model/JarritoKamikaze.tscn`: modelo nativo de Godot; reproduce Idle al instanciar.
- `combat/JarritoKamikaze_Combat.png`: atlas RGBA original de image_gen, cuatro columnas y cuatro filas.
- `combat/frames.tres`: SpriteFrames con idle, attack, hurt, defeat, cuatro cuadros por animación. Solo idle repite.
- `combat/JarritoKamikazeSprite.tscn`: AnimatedSprite3D reutilizable con filtro Nearest.
- JSON: regiones y etiquetas del atlas. PROMPT.md: prompt y procedencia.

## Animaciones y uso

Clips 3D: Idle, Walk, Alert, Encounter, Flame (heredados), Charge, Attack, Hurt y Defeat (nuevos). La llama está animada dentro de cada clip corporal; Flame se conserva para el controlador de exploración original que separa cuerpo/fuego. Las esquirlas se restablecen al reproducir otra animación. Usar Charge antes de Attack para anticipación adicional. Frente del modelo: -Z. Escala sugerida para exploración: 0.5, igual al Jarrito original.

Attack es autodestrucción visual, con destello y esquirlas; conserva el final roto. El controlador que lo use debe retirar al enemigo y no volver a Idle después de ese ataque. Defeat es rotura sin destello.

El atlas es una variante artística nueva; no conserva la cuadrícula 64×64 del original. Usar frames.tres y su escala propia. No hay caminar dibujado en el atlas, solo en el modelo 3D. Los sprites de ataque incluyen el efecto dibujado; evitar duplicarlo con un segundo efecto superpuesto.

## Vista y alcance

Ejecutar `res://scenes/world/Tests/JarritoVariantsPreview.tscn` con F6: alterna automáticamente los clips de ambos modelos y sus sprites. La entrega crea assets y animaciones; no cambia enemigos existentes, encuentros, IA, daño ni balance del combate.

Generador reproducible de modelos: `tools/build_jarrito_variants.gd` (Godot --headless --path . --script). No requiere Blender. La fuente de los modelos es el GLB original más este generador; no se entrega archivo .blend.


Revisión 25/11/2026: eliminados ojos, cejas y bocas de todos los cuadros mediante image_gen. Modelos regenerados sin nodos Ceja/Boca; se mantienen los clips y detalles de cada variante. Atlas actualizado: 1230×1278.


Revisión vigente: atlas 256×256 con 16 cuadros reales de 64×64. Paleta de 17 colores, alfa binario, filtro Nearest; pixel_size 0.04 como el original y margen inferior 4 px en los battlers. Sustituye las dimensiones y escala de las versiones anteriores. Sin rostros. Prompt en PROMPT_64.md.


## Revisión vigente: animación igualada al original

Sustituye los atlas y recuentos anteriores: PNG 1216×64, **19 cuadros de 64×64**. Idle 4 (0.56 s), attack 6 (0.85 s), hurt 3 (0.34 s), defeat 6 (0.93 s). Duraciones individuales y bucles copiados de data/combat/jarrito_frames.tres. El cuerpo queda fijo en idle y solo cambia la llama. Proporciones y posición por cuadro se ajustan al original, sin caras. Pixel_size 0.04 y margen inferior 10 px en battlers, igual al original.

Atlas generado con image_gen a partir de las poses originales; fuente en source/animation_edit.png, prompt en PROMPT_MATCH_ORIGINAL.md. Reproducir normalización con tools/match_jarrito_animations.gd; normalize_jarrito_atlases.gd corresponde a una revisión anterior. El JSON preserva los tiempos originales. La animación de rotura conserva la vasija rota al final, evitando reconstrucción o vuelta a idle. Modelos 3D no modificados en esta revisión.

### Corrección de reposo y llama

Ambas variantes incorporan salto de reposo de 0/2/1/0 píxeles en sus cuatro cuadros, conservando el dibujo del cuerpo y el ciclo de 0.56 s. Sustituye la indicación anterior de cuerpo inmóvil. Se añadió contorno negro a las llamas con image_gen y se regeneraron los atlas de 19 cuadros 64×64. Fuentes actualizadas y prompt en PROMPT_OUTLINE.md. jarrito_variants_test.gd verifica tiempos, tamaños y desplazamiento del cuerpo, y pasa en Godot 4.7.2. Comparativa revisada visualmente.
