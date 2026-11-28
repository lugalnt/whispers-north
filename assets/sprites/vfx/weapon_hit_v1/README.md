# Golpe universal de arma

Atlas `weapon_hit.png`: RGBA 512×256, 4 filas × 8 columnas, cuadros 64×64. Paleta de ocho colores con contorno oscuro y alfa binario; importación sin mipmaps y filtro Nearest. Origen común en el centro de cada celda. No contiene arma ni personaje.

| Fila | Clip | Uso |
|---|---|---|
| 0 | slash | Arco horizontal; espada, hacha, arma ligera |
| 1 | slash_diagonal | Tajo diagonal; mandoble o segundo golpe |
| 2 | thrust | Estocada hacia la derecha; lanza o punta de espada |
| 3 | impact | Destello de contacto; cualquier arma o proyectil |

Cada secuencia dura 0.32 s: 35, 35, 45, 55, 45, 40, 35 y 30 ms; sin bucle. Último cuadro transparente. Contacto sugerido al iniciar el cuadro 2 (índice desde cero), a 0.07 s. El cuadro 3 conserva el arco completo. No desplazar todo el sprite para animar: la trayectoria está en los cuadros.

`frames.tres` funciona con AnimatedSprite2D y AnimatedSprite3D. Prefab `res://scenes/vfx/WeaponHit.tscn`: tamaño, velocidad, color, espejo horizontal, giro en grados y cuadro inicial configurables; se orienta hacia la cámara y se elimina al terminar. Debe instanciarse nuevamente para otro golpe.

Ejemplo de emisión desde una acción:

```gdscript
WeaponHitVFX.emitir(arena, posicion, "slash", 1.5, false, 1.0, Color.WHITE)
```

Para sincronizar con daño que ya ocurrió, el último parámetro `desde_contacto = true` empieza en el cuadro 2, sin retrasar daño/QTE. Para reproducir desde el comienzo, usar false (predeterminado) y programar el contacto a 0.07 / velocidad segundos.

Integración actual en accion_arma.gd: ligera alterna slash/slash_diagonal a 1.35 unidades; colosal usa slash_diagonal a 2.1 y velocidad 0.8; distancia usa impact a 0.8. Velocidad ligera/distancia 1.15. Se emite al aplicar daño, por delante del centro del objetivo hacia la cámara. No cambia estadísticas, colisiones ni tiempos de QTE. Estocada queda disponible para futuras acciones. No se incorpora automáticamente a ataques que no usen accion_arma.gd.

Vista animada: `res://scenes/world/Tests/WeaponHitPreview.tscn` (F6). Las cuatro animaciones se repiten cada 0.9 s únicamente en esta vista. Captura: `tests/weapon_hit_preview.png`.

Fuente creada con image_gen integrado y prompt en PROMPT.md. Exportación reproducible: `tools/build_weapon_hit_assets.gd`; conserva la cuadrícula, reduce con Nearest, normaliza paleta/alfa y añade margen. Prueba: `tests/weapon_hit_assets_test.gd` en Compatibility.
