# Revisión de sprites · 2026-11-28

Herramienta: ImageGen integrado, salida transparente. Los originales se guardan junto a los atlas; la conversión técnica se realiza con Godot Image, nearest y alfa binario. Finn conserva la paleta del walk-sheet original. No se utiliza Python para editar imágenes.

## Finn

Referencias: `tests/finn_weapon_reference.png` (identidad/paleta) y `finn_sleep_source.png` (poses).

Prompt: Edit/rebuild the second reference sleeping/waking sprite sheet. First reference is the authoritative Finn pixel art identity and palette. Four cells in ONE horizontal row, transparent background. Keep the same four poses as second reference: reclined asleep, asleep breathing, startled sitting up, relaxed sitting. Correct the blurry muddy rendering. TRUE simple native 32x32-style pixel sprites enlarged with hard nearest-neighbor square pixel blocks. Flat solid colors ONLY: limited palette around 12 colors of first reference, solid chestnut hair, pale face, sharp gray glasses, navy jacket, dark gray trousers. NO gradients, NO soft edges, NO tiny subpixel details, NO lighting variation inside one color block. Same head shape and proportions as first reference. Sleeping closed eyes should be sharp horizontal 2-pixel strokes, waking eyes simple dark pixels. Clear separate sleeves/hands. Each pose completely within its cell with equal margins, consistent size. No outlines around cells, no text, no bed, no background. Crisp silhouette and readable forms at 32px actual resolution. Four aligned cells.

Salida: `finn_sleep_v2_source.png`. En la integración se eligieron celdas de **64 × 64** para conservar gafas y párpados en el primer plano, manteniendo el tamaño físico anterior y el filtro nearest.

## Erland

Referencia: `assets/sprites/player/Erland (Padre)/nordic_v1/erland_idle_directions.png`.

Prompt: Create animation game sprite sheet for this EXACT Erland character: white swept hair, gray glasses, white moustache and beard, black formal coat and pants, navy vest and tie. Match simple chunky flat pixel art and original proportions exactly. Transparent background. Layout EXACTLY 4 columns x 2 rows of equal square cells. ALL EIGHT figures face RIGHT in profile. Top row four successive WALK cycle poses: right leg forward and left arm forward, passing legs, left leg forward and right arm forward, opposite passing. Bottom row same four leg poses but both arms extended forward at chest height as if CARRYING a box; DO NOT DRAW ANY BOX or prop. Both hands visible in front, palms up. Head/face/hair identical across all frames; do not turn head. Feet aligned to same bottom baseline, head same height. Full figure within each cell with clear transparent gutters. No labels, no text, no blur, no gradient, no antialiasing, solid limited palette. Output will be reduced to 64x64 per cell. Arms and legs visibly articulate separately; a coherent loop, not eight identical standing characters.

Corrección del fondo, también con ImageGen: Remove all background, gray noise, stains and stray marks from this sprite sheet. Preserve exactly the EIGHT Erland character sprites, their arrangement in 4 columns and 2 rows, poses and pixel art colors. The empty space between figures must be 100% transparent alpha=0. No checkerboard artwork, no gray pattern, no black stains, no shadow. Only the character silhouettes with clean hard pixel edges remain visible. Keep all sprites fully inside cells with a small transparent margin at top and bottom. Do not redraw identity or change any pose.

Salida seleccionada: `erland_walk_source.png`, normalizada a `erland_walk.png` (256 × 128).

## Erland v3: ciclo equivalente a Finn

Nueva salida activa: `erland_walk_v3_source.png` → `erland_walk_v3.png` (128 × 64, ocho celdas de 32 × 32). Herramienta ImageGen integrada. Referencias: `finn_walk_reference.png`, con los cuatro cuadros reales de `walk_side`, y `erland_idle_directions.png`, solo para identidad. Las versiones anteriores permanecen como fuentes históricas.

Prompt: Make Erland's walking sprite sheet by using the FIRST reference's Finn walk cycle as the exact style, pixel-grid, proportions, posture and animation template. The second reference supplies ONLY Erland identity: short white hair combed back, small white beard/moustache, glasses, black suit/navy vest. Do NOT copy second reference's large detailed proportions. Output 4 columns by 2 rows, eight equally sized square cells, transparent background. Each character must look like it belongs to the same native 32x32 pixel game as reference1: chunky flat blocks, 12-16 solid colors, NO detailed shading, NO gradients, NO soft pixels. All face RIGHT. Row1 copies four modest walk-cycle poses of reference1 exactly, short grounded steps, no exaggerated knees or huge stride. Row2 same poses with hands together in front at waist to carry a separate box, no box drawn. Head and torso size identical across frames; same stable head x alignment. Feet at same baseline. Character about28 pixels high in32x32 equivalent cell with transparent margins. White hair SHORT, no long hair. Never float or lean entire body. Thin gray glasses, small white beard, compact silhouette. No shadows, no labels, no checkerboard. Clean fully transparent gutters.
