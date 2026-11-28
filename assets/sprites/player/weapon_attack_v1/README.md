# Ataque equipado de Finn

`finn_weapon_attack.png`: ocho cuadros de 32×32, atlas RGBA 256×32. Misma paleta que el Finn original; primer y último cuadro son su pose lateral original. Movimiento de piernas, torso, pelo y brazo, con pies apoyados en la misma línea. Sin arma ni efecto incrustados.

`frames.tres` y `finn_weapon_attack.json` incluyen tres secuencias sin bucle:

| Clip | Cuadros | Duración base |
|---|---|---|
| weapon_swing | 0–7 | 0.80 s |
| weapon_prepare | 0–3 | 0.42 s |
| weapon_release | 4–7 | 0.38 s |

Contacto en el cuadro 4 del atlas. La preparación se adapta a los 0.42 s del arma ligera o 0.9 s del arma colosal; mantiene la pose cargada hasta resolver el QTE. La descarga comienza en el mismo instante que daño y VFX, incluso cuando se falla el QTE. Recuperación pesada a velocidad 0.8 (0.475 s). Se espera su final antes de otro corte o de volver a base.

Integración: player_battler.gd copia estos clips sobre una copia privada de SpriteFrames; mantiene caminar y puñetazo. accion_arma.gd los usa en ataques cuerpo a cuerpo. No añade animación de disparo ni sustituye ataques del mapa.

El componente finn_held_weapon.gd sigue ocho puntos de agarre y orientaciones, invierte posición/rotación al mirar a la izquierda y muestra el icono equipado. Espada corta, hacha y mandoble tienen el agarre calibrado. InventoryItem permite definir agarre_arma (coordenadas normalizadas desde arriba/izquierda) y angulo_hoja (grados; 0 derecha, 90 arriba) para nuevas armas. El recurso de arma sigue controlando sus estadísticas.

Vista animada con las tres armas y los VFX: `res://scenes/world/Tests/FinnWeaponPreview.tscn` (F6). Captura: tests/finn_weapon_preview.png; hoja ampliada: tests/finn_weapon_sheet.png.

Fuente generada con image_gen integrado a partir de los sprites originales. Prompt en PROMPT.md; original conservado en source/generated_attack.png. Exportador reproducible: tools/build_finn_weapon_attack.gd, usando Nearest, alfa binario y paleta del personaje. No modifica los atlas de caminar o puñetazo.

Validación de recursos y poses: tests/finn_weapon_attack_test.gd. Regresión de combate: tests/familias_armas_test.gd.
