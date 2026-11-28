# Bloqueo y salto de Finn

`finn_defense.png`: atlas RGBA 256×64, dos filas de ocho cuadros nativos de 32×32. Fila 0: bloqueo. Fila 1: salto. Paleta del personaje original, transparencia binaria, filtro Nearest. Primer/último cuadro de cada fila reutilizan su pose lateral original; no modifica los atlas anteriores.

| Clip | Duración | Poses |
|---|---|---|
| block | 0.52 s | Reposo, levantar brazos, guardia, absorber golpe, sostener guardia, bajar brazos, recuperación, reposo |
| jump | 0.62 s | Reposo, agacharse, impulso, recoger piernas, ápice, extender piernas, aterrizaje, reposo |

Ambos clips están en `frames.tres`, sin bucle. Regiones y tiempos en `finn_defense.json`. Sin arma ni escudo dibujados, utilizables con cualquier equipamiento.

## Uso en combate

PlayerBattler incorpora los clips en una copia privada de SpriteFrames, conservando caminar, puñetazo y ataque equipado.

- `animar_bloqueo()` inicia en el cuadro 2, con la guardia levantada en el instante de contacto; termina en 0.42 s. `animar_bloqueo(false)` reproduce la secuencia completa, incluyendo preparación.
- `CombatArena.aplicar_impacto` activa la pose para bloqueos normales o perfectos de un personaje vivo. Las fórmulas y ventanas de QTE se conservan; un fallo sigue usando la reacción a daño existente.
- `animar_esquive()` reproduce jump: 0.08 s de preparación, ascenso de 0.17 s hasta 1.3 unidades, 0.10 s de ápice y descenso de 0.12 s; aterriza a 0.47 s y termina la recuperación a 0.62 s. Los brazos, torso y piernas cambian de pose; no se estira/aplasta el sprite entero.
- El atlas mantiene una referencia común en los pies; la elevación la aplica solamente el controlador. Si se usa en otro controlador, evitar sumar un segundo desplazamiento de salto.
- Una nueva animación, reposo o derrota cancela el desplazamiento defensivo y restaura la posición. Las recuperaciones anteriores no pueden cambiar una animación posterior.

Integración vigente en combate: defensas contra Jarritos y ataques bloqueables del Coloso; salto en los ataques esquivables. Los sprites quedan disponibles para otros usos, pero no se añadió un control de salto en exploración.

## Vista y fuentes

Abrir `res://scenes/world/Tests/FinnDefensePreview.tscn` con F6 para ver ambas animaciones. Captura `tests/finn_defense_preview.png`; hoja ampliada `tests/finn_defense_sheet.png`.

Fuentes creadas con image_gen integrado usando Finn como referencia; prompts en PROMPTS.md y originales en source/. Exportación técnica reproducible con `tools/build_finn_defense.gd`: Nearest, paleta original y anclaje de pies.

Prueba específica: `tests/finn_defense_test.gd`. Regresiones de integración: `tests/jarrito_combat_test.gd` y `tests/coloso_combate_test.gd`.
