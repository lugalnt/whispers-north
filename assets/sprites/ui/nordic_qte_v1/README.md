# Assets de QTE nórdicos

Seis PNG transparentes generados con image_gen integrada. Basados en scripts/combat/comando_accion.gd: botón individual, anillo decreciente, secuencia de movimiento/interact y resultados EXITO, FALLO, ANTICIPADO.

| Archivo | Uso previsto |
| --- | --- |
| button_base.png | Fondo vacío para etiqueta dinámica de teclado/mando |
| timing_ring.png | Anillo independiente que se cierra sobre el botón; centro transparente |
| direction_arrow.png | Flecha hacia arriba; rotar 90/180/270 grados para las otras direcciones |
| result_success.png | Marca verde de acierto |
| result_miss.png | Cruz roja de fallo |
| result_early.png | Reloj ámbar para pulsación anticipada |

No incluyen letras de teclas ni marcas de mando: conservar las etiquetas del sistema de entrada. Los símbolos de PlayStation se superponen desde [playstation_qte_v1](../playstation_qte_v1/README.md), siguiendo el binding de cada acción. La ventana válida puede teñir el anillo; no es un resultado adicional. Mantener feedback textual junto a símbolos para claridad. Normalizar tamaño por la silueta visible: cada imagen tiene margen transparente diferente. Revisar centrado/radio del anillo al superponerlo a la base; la forma generada no es un círculo matemáticamente exacto.

Estado: integrado en ComandoAccion el 22/11/2026. AtlasTexture recorta los márgenes transparentes en memoria una sola vez y conserva la proporción de cada PNG original. Base de 48 px lógicos, flecha de 26.4 px, resultados de 32 px; filtro nearest. El anillo converge a 1.08 veces el radio de la base y se tiñe en la ventana válida. Secuencias: pasos completados con result_success, paso activo con anillo y futuros atenuados. Resultados acompañados de texto. Sin cambios de timing ni de entrada.

Validación: vista renderizada `tests/qte_texturas_preview.gd` (base/anillo, secuencia y tres resultados), más pruebas de ataques ligeros/colosales con timing acertado y fallado. Pendiente revisión manual con mando físico. Prompts originales en PROMPTS.md.
