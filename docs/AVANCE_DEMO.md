# Avance de Implementación de la Demo (`plandeescenasWOTN.docx`)

## Actualización vigente: recorrido, presentación y duración — 25/11/2026

Esta sección prevalece sobre las entregas históricas. La estimación de duración es un análisis del contenido y código actuales, no una partida completa cronometrada.

### Cambios implementados

- Visión mágica: se aprende únicamente al pulsar la acción de interacción junto a la runa de entrada de la cueva (alcance 2.5 m). Acercarse no la desbloquea. Indicador «Examinar runa»; respeta los bloqueos de interacción/encuentro. El desbloqueo habilita visión en exploración y Analizar en combate, se conserva durante la sesión y se reinicia con Nueva partida.
- Ofrenda: recibir el encargo de la abuela abre la cueva; vencer al grupo doble permite colocar la ofrenda en el brasero de mitad del túnel. Volver a hablar con la abuela concede Barrida Torbellino y abre el paso al bosque. Colocar la ofrenda por sí sola no concede esas recompensas. Los consejos de la abuela se presentan como exploración.
- Casa de Finn: fachada crema cálido y madera oscura, porche y tejado rojo. Sustituye la paleta verde salvia anterior.
- Arenas según lugar del encuentro: bosque, cueva, ruinas, pueblo y casa. Decoración y ambientación animada por entorno; troncos y rocas 3D, formaciones de cueva, pórticos y muros, cercas, vigas y mesas. Zona central libre para los combatientes. Se conserva la opción de escenario personalizado.
- Estado real de ruinas: cuatro encuentros normales (dos individuales y dos dobles), más el Coloso. El mandoble aún se obtiene mediante el pedestal; el acertijo sigue pendiente. El acceso al jefe todavía no exige derrotar todos los Jarritos.

### Objetivo de duración

Objetivo solicitado: demo de aproximadamente **20 minutos**.

| Tramo actual | Estimación de primera partida |
| --- | --- |
| Casa, diario y Erland | 1–2 min |
| Encargo de troncos, guardián y entrega | 3–4 min |
| Pueblo, abuela y búsqueda de la cueva | 1–2 min |
| Cueva, runa, equipo, combate doble, ofrenda y regreso | 4–5 min |
| Regreso a la cueva, bosque y ruinas | 4–6 min |
| Coloso y cierre | 2–3 min |
| Total | **15–22 min** |

Punto medio aproximado: 18 minutos. Ruta conocida evitando encuentros: estimación de 10–14 minutos, no medición. Supuestos: lectura normal, algo de exploración, sin derrotas; equipo, dominio de QTE y encuentros opcionales modifican la duración. No se cuenta la decoración como contenido jugable adicional ni los pendientes como ya implementados.

### Recomendaciones pendientes de implementación y validación

1. Priorizar el acertijo de runas ya previsto para el mandoble: objetivo de 2–3 minutos, pista clara y poco recorrido repetido. Tres activaciones son una propuesta de diseño, no una configuración ya aprobada o implementada.
2. Completar el pasaje/cofre secreto de visión en la cueva: 1–2 minutos opcionales y recompensa útil.
3. Introducir las variantes a distancia y kamikaze previstas sustituyendo encuentros repetitivos; no aumentar automáticamente el número de combates.
4. Balancear el Coloso hacia aproximadamente 2 minutos. Actualmente tiene 40 HP; medir con el equipo real antes de cambiar estadísticas o patrones.
5. Realizar tres pruebas con personas que no conozcan el mapa. Cronometrar por tramo desde Nueva partida hasta el final y registrar derrotas, desvíos, tiempo de orientación y tiempo de combate.

Meta de ajuste propuesta: **18–22 minutos de recorrido principal y 22–25 con secretos**, pendiente de medición. No ampliar el mapa ni añadir misiones de relleno antes de esas pruebas. La recomendación de no exigir limpiar todos los Jarritos solo para alargar la demo NO cambia por sí misma el requisito todavía planificado de fase 6; resolver esa decisión de diseño antes de implementarlo.

### Evidencia y límites

- `vision_test.gd`: última ejecución, 16 comprobaciones aprobadas, 0 fallos; incluye proximidad sin aprendizaje, interacción lejana, interacción válida, persistencia de sesión, combate y reinicio.
- `entornos_preview.gd`: cinco arenas cargadas correctamente; capturas de las cinco y exterior de Finn revisadas.
- `encuentros_test.gd`: 34 comprobaciones, 0 fallos tras enriquecer las arenas.
- Son resultados de las entregas anteriores a esta actualización documental; no se han repetido al editar estos documentos. Pendientes: partida completa cronometrada, revisión con mando, balance, mezcla final y guardado/carga en disco. No se declara cerrada la fase 7.

## Estado vigente — 25 de noviembre de 2026

Este resumen sustituye los estados de las entradas históricas inferiores. «Implementada» indica funcionalidad disponible; no equivale a haber cerrado toda la revisión manual. Estado contrastado con código y validaciones registradas. Las pruebas nuevas de 2.6 constan en la entrega del 24/11 al final del documento.

| Fase | Estado actual | Qué falta para cerrarla |
| --- | --- | --- |
| 0 — Baseline | Completada | Sin trabajo pendiente del baseline original. |
| 1 — Recorrido y estado | Implementada | Revisión final de recorrido, cámaras y transiciones con teclado y mando en fase 7. Persistencia en disco corresponde a 2.5C. |
| 2 — Casa y tutorial | Implementada; revisión manual pendiente | Encargo de troncos con recepción y entrega implementados. Falta recorrido manual completo y balance del tutorial. |
| 2.5A — Inventario de exploración | Implementada | Revisión final de interfaz y mando en fase 7. |
| 2.5B — Objetos en combate | Implementada | Comprobación manual con mando físico; consumo, selección y cancelación ya funcionan. |
| 2.5C — Organización y persistencia | Parcial | Guardado/carga completos en disco: inventario, equipo, encargos de troncos y ofrenda, secuencia de runas, descubrimientos y derrotas requeridas. Actualmente se conserva estado durante la sesión. |
| 2.5D — Equipamiento | Funcional; cierre parcial | Arte definitivo del chaleco, revisión de colocación del botín, balance y mando. Espada, hacha, mandoble y chaleco ya funcionan; comparación, ranuras y bonos están integrados. |
| 2.6 — Combate ampliado | Funcional; cierre parcial | Bloqueo, aturdimiento con inmunidad, críticos, huida probabilística e iniciativa estable implementados. Faltan balance jugando, prueba manual con mando y arte definitivo; interacción con el futuro kamikaze en fase 5. |
| 2.7 — Visión mágica | Parcial: base funcional | Aprendizaje por interacción con la runa de la cueva y análisis implementados. Falta pasaje/cofre secreto de fase 4 y revisión con mando. |
| 2.8 — Audio y música | Base funcional; mezcla pendiente | Prioridades, límites de SFX y restauración musical implementados. Faltan mezcla auditiva y selección definitiva de pistas. |
| 3 — Vecindad y pueblo | Encargos implementados; revisión pendiente | Troncos de Erland y ofrenda de la abuelita implementados. Falta recorrido manual completo con teclado y mando. |
| 4 — Cueva | Parcial | Ofrenda y Barrida Torbellino implementadas; chaleco colocado. Faltan Jarrito a distancia, pasaje/cofre secreto mediante visión y validación de botín con inventario lleno. |
| 5 — Bosque y ruinas | Parcial | Acertijo de la espada colosal: una runa por zona de ruinas, identificada por su cantidad de pilares, y orden de activación indicado junto a la espada. Además, Jarrito kamikaze, grupos mixtos, secretos y registro de derrotas requeridas. |
| 6 — Jefe y final | Parcial; base implementada | Puerta condicionada a todos los Jarritos requeridos, contador de faltantes, persistencia del requisito y adaptación del jefe a las nuevas reglas. Jefe, recompensa y final ya tienen flujo implementado. |
| 7 — Pulido y validación | Parcial | Balance para una demo de unos 20 minutos, revisión visual/auditiva, accesibilidad, partida completa cronometrada con teclado y mando y limpieza de avisos de recursos retenidos en pruebas. |

El arco fue eliminado por petición del usuario: no es un pendiente ni debe reintroducirse para cerrar equipamiento. La infraestructura genérica de distancia permanece sin arma disponible. El Jarrito a distancia de fase 4 es un enemigo distinto y sigue planificado.

Apoyo ya disponible: `scenes/combat/tests/LaboratorioCombate.tscn`, con catálogo automático de equipo y combates contra uno y tres Jarritos. Evidencia registrada: familias de armas 23 comprobaciones tras retirar el arco, catálogo 9, laboratorio 10 y equipamiento 14; son resultados previos, no una ejecución nueva.

**Siguiente trabajo recomendado:** continuar fase 4 con pasaje/cofre secreto mediante visión y Jarrito a distancia; después acertijo de fase 5 y persistencia completa de 2.5C antes de cerrar fase 6. La ofrenda de la abuelita (3–4) ya está implementada, pendiente de recorrido manual.

Los encargos de troncos de Erland (2–3) y ofrenda de la abuelita (3–4) están implementados. El acertijo de runas por cantidad de pilares para liberar la espada colosal (5) sigue pendiente.

Plan detallado y criterios de cierre: [AMPLIACION_FASES.md](AMPLIACION_FASES.md).

## Historial de implementación

Las entradas fechadas que siguen conservan el estado de cada entrega. Para pendientes actuales, usar exclusivamente el resumen vigente anterior.

## Texturas QTE integradas — 22 de noviembre de 2026

ComandoAccion usa los seis PNG nórdicos para botón, anillo, flechas y resultados. Márgenes transparentes normalizados mediante atlas en memoria, conservando proporciones y etiquetas dinámicas; tiempos de precisión intactos. Vista de los estados revisada y 23 comprobaciones de familias de armas sin fallos.

## Retirada del arco — 22 de noviembre de 2026

Arco de cazador eliminado del catálogo, su icono y el botín del bosque por petición del usuario. El laboratorio ofrece espada, hacha y mandoble, además del chaleco. Las menciones anteriores al arco son historial de desarrollo y no describen el contenido vigente. La infraestructura genérica de armas a distancia queda sin ningún objeto disponible. Reiniciar la ejecución del juego para descartar recursos que ya estuvieran cargados en memoria.

## Ataques por familia — 21 de noviembre de 2026

Primera entrega de 2.6: doble corte ligero, golpe cargado colosal y disparo con proyectil a distancia, seleccionados automáticamente por el arma equipada. QTE por impacto, interrupción de la secuencia al derrotar al objetivo y retorno a la formación. Armas y proyectil con presentación provisional. Validación: 36 comprobaciones de familias, 14 de equipamiento y 22 de consumibles sin fallos; disparo revisado en captura. Sigue pendiente bloqueo, stun, críticos, huida probabilística, desempates, balance y animación definitiva.


## Catálogo de equipo ampliado — 21 de noviembre de 2026

Arco de cazador (+3 ATQ) y chaleco de cuero (+2 DEF) disponibles en inventario y laboratorio. Botín fijo en bosque y cueva respectivamente, con recogida persistente en memoria que no se pierde con inventario lleno ni se duplica al volver. Iconos SVG provisionales propios. 39 comprobaciones pasaron (catálogo 9, inventario 20, laboratorio 10). Continúa pendiente el disparo real del arco y los patrones de familias de 2.6; revisión artística de iconos y colocación también pendiente. El test de inventario conserva el aviso de recursos retenidos al cerrar.


## Laboratorio de combate — 19 de noviembre de 2026

Añadida `scenes/combat/tests/LaboratorioCombate.tscn` (F6), con catálogo automático de equipo, encuentros contra uno y tres Jarritos, reposición de HP/consumibles, cancelación y restauración del estado al abandonar. Diez comprobaciones sin fallos. Uso y extensibilidad en [LABORATORIO_COMBATE.md](LABORATORIO_COMBATE.md).

## Equipamiento inicial — 19 de noviembre de 2026

Fase 2.5D parcial: espada corta, hacha y mandoble equipables; ranuras arma/armadura, comparación de atributos y botón Equipar/Desequipar en inventario. Bonos separados de estadísticas base, respetando mejoras permanentes y niveles; retirada de última unidad limpia equipo. Mandoble ahora aporta su +4 ATQ solo equipado. El combate toma las estadísticas efectivas.

Validado: 14 comprobaciones de equipamiento, 20 de inventario, 22 de consumibles y 23 de ruinas, todas sin fallos. Captura del inventario revisada tras estabilizar el layout. La prueba de ruinas sigue avisando de recursos retenidos al cerrar. Pendientes: catálogo y botín de armadura/arma a distancia, iconos correspondientes, prueba manual con mando, balance y comportamientos de familias en 2.6. Detalles en AMPLIACION_FASES.md.


## Menú de acciones en cuadrícula — 19 de noviembre de 2026

Panel inferior ancho con Atacar / Habilidades en la primera fila y Objetos / Huir en la segunda. Atacar conserva la primera acción (golpe básico); las acciones adicionales desbloqueadas se agrupan en Habilidades, con paginación y Volver. Navegación en dos ejes mediante las acciones existentes, ratón y cancelación sin gasto. Se conserva el marco nórdico y se ocultan título/descripción en el menú principal para mantenerlo compacto. Captura 1280×720 revisada; 22 comprobaciones de consumibles, disposición, navegación y selección de habilidades sin fallos.


## Primera implementación de la ampliación — 19 de noviembre de 2026

- **2.5B implementada:** menú Objetos en combate con consumibles del inventario compartido, cantidades actuales, páginas de dos objetos y selección de un aliado vivo. Confirmar una curación válida consume exactamente una unidad y resuelve el turno; cancelar el objeto o el objetivo no consume nada. Vida llena, enemigos, aliados caídos, claves y objetos ausentes se rechazan sin gasto.
- La curación usa los HP actuales del combatiente y sincroniza los de Finn con GameState. La última unidad desaparece del inventario; no hay revivir ni guardado nuevo.
- Controles existentes: navegación `ui_*`/movimiento, confirmar `ui_accept`/`interact`, volver `ui_cancel` o botón Volver. Sin nuevas acciones de entrada. Menú paginado para limitar su altura y conservar los márgenes del diseño.
- Validación: `consumibles_combate_test.gd` **15 PASS**, `inventario_fase25_test.gd` **20 PASS**, `encuentros_test.gd` **34 PASS**. Prueba de selección/cancelación dentro del turno real y captura gráfica a 1280×720 revisada. El test de inventario sigue avisando de recursos retenidos al cerrar; no se ha corregido ese aviso en este cambio. Falta prueba manual con mando físico.
- Siguiente ampliación: **2.5D, equipamiento**. No se consideran implementados equipo, bloqueo, stun, visión, probabilidades ni gestión de audio por este cambio.


## Ampliación del plan — 19 de noviembre de 2026

Asignación detallada, separación de ampliaciones sobre fases implementadas, dependencias y bibliotecas gratuitas en [AMPLIACION_FASES.md](AMPLIACION_FASES.md). Esta actualización cambia el alcance planificado; no declara nuevas mecánicas implementadas ni nuevas pruebas ejecutadas.

| Fase | Alcance añadido | Estado del añadido |
| --- | --- | --- |
| 1 y 2 — Recorrido/casa | Extender progreso y tutoriales cuando se integren las nuevas mecánicas; conservar el trabajo implementado. | Planificado |
| 2.5A — Inventario de exploración | Conservar la base implementada; separar equipamiento en 2.5D. | Sin cambio funcional |
| 2.5B — Objetos en combate | Mantener el alcance pendiente de consumibles. | Pendiente |
| 2.5C — Organización/persistencia | Incluir equipo, descubrimientos y derrotas necesarias para el jefe en el guardado completo. | Planificado |
| **2.5D — Equipamiento (nueva)** | Equipar armas/armaduras y definir familias ligeras, colosales y a distancia. | Pendiente |
| **2.6 — Combate ampliado (nueva)** | Ampliar QTE de ataque y añadir bloqueo; stun; comportamiento de armas; críticos y huida probabilísticos. Conservar iniciativa por velocidad ya existente. | Pendiente; reutiliza ataque con QTE, esquive e iniciativa actuales |
| **2.7 — Visión mágica (nueva)** | Revelar debilidades, pistas y pasajes secretos. | Pendiente |
| **2.8 — Audio y música (nueva)** | Controlar duplicación/superposición de sonidos y añadir música ambiental por zona. | Pendiente |
| 3 — Vecindad/pueblo | Más NPCs y enseñanza gradual de sistemas. | Planificado sobre fase parcial |
| 4 — Cueva | Jarrón a distancia y primera aplicación de visión a pista/pasaje/cofre. | Planificado sobre fase parcial |
| 5 — Bosque/ruinas | Jarrón kamikaze, grupos mixtos, secretos y registro de jarrones requeridos. | Planificado sobre fase parcial |
| 6 — Jefe/final | Acceso condicionado a derrotar todos los jarrones enemigos de la demo; contador y persistencia de progreso. | Pendiente |
| 7 — Pulido | Balance integral y revisión de audio, QTE, equipo y progresión. | Planificado sobre fase parcial |

Orden recomendado: **2.5B → 2.5D → 2.6 → 2.7 → 2.8 → completar 3 → 4 → 5 → 6 → 7**. Integrar 2.5C tras definir los nuevos datos y antes de cerrar 6. Este orden sustituye la recomendación anterior de pasar directamente de 2.5B a 3. El estado implementado registrado el 16 de noviembre sigue siendo la base histórica.

## Correcciones de pruebas Gupi — 16 de noviembre de 2026

Revisión de dos videos y pruebasgupi.docx. Detalles, validaciones y recomendaciones en [REVISION_GUPI.md](REVISION_GUPI.md).

- Límites físicos alrededor de los suelos de World y World_Town, cobertura visual exterior y recuperación ante caídas; acceso físico a la cueva verificado.
- Las cámaras mantienen su posición; ajuste de orientación al borde del encuadre. Este comportamiento sustituye el desplazamiento automático documentado anteriormente.
- Atenuación de vegetación reducida a 35 % con transición gradual; apoyo ligeramente hundido y sombras de planos desactivadas. Protagonista sin sombreado del billboard para preservar sus colores.
- Indicaciones compactas de mando en tutorial, diario y pausa; navegación vertical estable en remapeo. Cama alargada y márgenes del HUD de combate ampliados.
- Jarritos retirados tras victoria y derrota recordada al regresar al mapa; Nueva partida los restaura. Se elimina el puñetazo anticipado de la carga de Barrida Vórtice.
- Pruebas de recorrido, casa, grupo, revisión Gupi, persistencia y acceso físico a cueva sin fallos. Pendientes de pulido: horizonte, sombras de contacto y revisión manual exhaustiva de cámaras con mando.


## Erland integrado — 16 de noviembre de 2026

- Sustituido el sprite provisional del padre en World_House por las cuatro vistas estáticas de nordic_v1, con orientación hacia el protagonista cercano y ajuste de pivote/altura.
- Retrato nuevo conectado a sus diálogos iniciales y posteriores; se conservan textos y progresión.
- Validación: captura del diálogo revisada en Godot Compatibility y casa_fase2_test.gd con 23 pruebas, 0 fallos, sin errores del controlador visual.
- Pendiente: el paquete no contiene animaciones de caminar/interacción. Los PNG originales se conservan sin modificación.


## Integración de casas y caminos — 16 de noviembre de 2026

- World_Town: 13 casas sustituidas por CasaRoja, CasaEntramado y CasaPorche; escala, orientación y apoyo ajustados. Colisión incluida en los modelos. Puertas decorativas sin nuevos interiores.
- World y World_Town: cinco escenas de caminos migradas a nordic_path_v1, con 1218 celdas conservadas y tamaño físico compensado al pasar de 8 a 32 px por tile.
- Validación ejecutada: render de ambas zonas con decoration_preview.gd e inspección de capturas; recorrido_fase1_test.gd sin fallos. No equivale a un recorrido manual de cada fachada.
- Pendiente artístico: variaciones de grano/uniones del tileset y nieve acumulada. La casa del protagonista conserva su exterior y transición existentes.


Registro de avance por fases para la demo jugable de **Whispers of the North**, siguiendo el recorrido:
**Casa (`World_House`) → Vecindad (`World`) → Pueblo (`World_Town`) → Cueva (`World_Cave`) → Bosque y ruinas (`World_ForestRuins`) → Jefe → Final de demo**.

---

## Estado vigente — 16 de noviembre de 2026

El proyecto es una demo en desarrollo en Godot 4.7.2, renderizador GL Compatibility. Este resumen prevalece sobre las decisiones fechadas del historial inferior. Implementado no equivale a arte final ni a validación manual completa.

| Fase | Estado actual | Trabajo restante |
| --- | --- | --- |
| 0 — Baseline | Completada | Conservar el historial de pruebas y avisos previos. |
| 1 — Recorrido y estado | Implementada: cinco zonas conectadas de ida y vuelta | Recorrido manual exhaustivo; el estado entre mapas vive en memoria, no es guardado en disco. |
| 2 — Casa | Implementada: diario/tutorial, muebles provisionales, escalera, progenitor y salida | Arte definitivo, revisión auditiva y recorrido con mando físico. |
| 2.5A — Inventario de exploración | Implementada | Revisar excedentes entregados directamente por NPC/cofres/combate. Los pickups conservan sobrantes. |
| 2.5B — Objetos en combate | Implementada; revisión manual con mando pendiente | Selección, objetivo, cancelación y gasto de turno/consumible. |
| 2.5C — Organización y persistencia | Parcial: nueve iconos nórdicos integrados | Filtros y guardado/carga de partida completa. |
| 3 — Vecindad y pueblo | Parcial: mapas, Jarritos, persecución, grupo, decoración e iluminación | Contenido narrativo, recompensa única del NPC, justificación del arbusto y pulido de colisiones/encuadres. |
| 4 — Cueva | Parcial: túnel, cámaras, transiciones y materiales | Encuentro, cofre oculto, botín y relieve definitivo. |
| 5 — Bosque y ruinas | Parcial: trazado, cámaras, marcadores y decoración/materiales | Arquitectura, cuatro tesoros, encuentros y progresión interactiva. |
| 6 — Jefe y final | Pendiente | Jefe, objeto narrativo y secuencia/pantalla final. |
| 7 — Pulido | Parcial: interfaz, cámara, iluminación y assets | Balance, mando/audio, recorrido integral y arte final. |

### Comportamiento actual

- Nueva partida comienza en `World_House.tscn` y reinicia HP, inventario, acompañante y progreso. Ruta: Casa → World → World_Town → World_Cave → World_ForestRuins.
- Un Jarrito en World; tres en el pueblo unidos a `trio_jarritos_pueblo`. Detectan a 9 m, persiguen a velocidad 3.4, abandonan a 18 m y regresan al origen; hay línea de vista configurable y sonido de detección. El contacto físico inicia el encuentro sin esperar Alert/Encounter. No hay navegación alrededor de laberintos.
- Combate con protagonista de 32 × 32 y ataque coloreado `punch_down_site`, siete cuadros 8–14 de `16x32 Attack.aseprite`. Cámara base (0, 7.6, 12), inclinación de 30° hacia abajo y FOV 44; formación separada en profundidad y encuadre automático.
- Inventario de exploración con consumo útil, cantidades/límites y foco conservado. Espada, hacha y monedas son recursos de inventario; no implementan equipamiento ni economía. El pool general conserva fragmento, queso y llave.
- Presentación: opciones legibles, pausa adaptable, apoyo visual de vegetación, protección de encuadre y atenuación de vegetación que tapa al jugador. La corrección de apoyo no rehace colisiones de árboles; todavía pueden existir oclusiones por edificios.
- Decoración: 28 instancias alrededor de la casa y 42 en el pueblo. Casa con cinco faroles visibles; sol y ambiente equilibrados en vecindad, pueblo y bosque.
- Assets: 47 PNG nórdicos en ocho paquetes con referencias en escenas/scripts/recursos, incluidos materiales y temas. Panorama nuevo en World, World_Town y CombatArena, con escala adaptada y cielo de soporte en combate. Detalle y límites en [ASSETS_INTEGRACION.md](ASSETS_INTEGRACION.md).

### Validación disponible y límites

Esta actualización es documental: contrasta archivos y resultados registrados; no vuelve a ejecutar las suites ni declara nuevos resultados.

| Evidencia | Última ejecución registrada en este trabajo |
| --- | --- |
| `recorrido_fase1_test`, `casa_fase2_test`, `inventario_fase25_test`, `encuentros_test`, `assets_nordic_test`, `presentation_test` | 14 de noviembre: cero fallos funcionales; casa 23 comprobaciones e inventario 20. |
| `grupo_jarrito_test` | 16 de noviembre, tras integrar el panorama: cero fallos. Comprueba contacto, grupo, encuadre y restauración; inyecta resultados y no evalúa balance manual. |
| `decoration_preview`, `lighting_preview` | 16 de noviembre: escenas cargadas y capturas revisadas en Compatibility. Son ayudas visuales, no suites de aserciones. |
| Mando físico, audio y recorrido completo | Pendientes de revisión manual. Las capturas y muestras de cámara no cubren todos los puntos del mapa. |

Avisos conocidos: referencias de audio `snd_item.wav` retenidas al cerrar la prueba de inventario y UID duplicados de Erland/plantilla durante la importación. No confundir cero fallos funcionales con cierre sin advertencias.

Pendientes de arte: atlas de casas y caminos, árboles frondosos/variantes nevadas, mobiliario y retratos definitivos, relieve y arquitectura de ruinas, jefe/final. La fuente conserva el chorro con forma de cúpula. El panorama nuevo sustituye el fondo repetido anterior, pero no está certificado como seamless para cualquier ángulo.

Siguiente trabajo funcional recomendado: Fase 2.5B (consumibles en combate), seguida del contenido pendiente de Fase 3. No se ha completado una fase narrativa por integrar su decoración.

---

## Historial de implementación

Las secciones siguientes conservan las decisiones y resultados de cada entrega. Las configuraciones antiguas de cámara, ataque blanco, trío individual y detección quedan sustituidas por el resumen vigente y las correcciones posteriores.

## Plan actualizado: inventario integrado (13 de noviembre de 2026)

Se intercala la Fase 2.5 sin renumerar las fases de escenarios. Fases 0–2 implementadas; se conserva la revisión manual pendiente de casa, mando y audio.

| Fase | Alcance | Estado |
| --- | --- | --- |
| 2.5A — Inventario de exploración | Cantidades seguras, consumo útil, información del menú, recogida parcial y pruebas | Implementada |
| 2.5B — Objetos en combate | Seleccionar consumible y objetivo, gastar turno solo al confirmar, sincronizar cantidades y HP, cancelar sin consumo | Pendiente |
| 2.5C — Organización y persistencia | Filtros por categoría, iconos definitivos, guardado/carga integrado con la partida completa | Pendiente |
| 3 — Vecindad y pueblo | Contenido previsto más entrega única de recompensas de NPC y tratamiento de excedentes | Pendiente |
| 4 — Cueva | Encuentro y cofre con contenido definido; comprobar capacidad y conservación de botín | Pendiente |
| 5 — Bosque y ruinas | Tesoros, objetos clave y uso contextual para progresión | Pendiente |
| 6 — Jefe y final | Objeto importante del desenlace, recompensas únicas y validación de progresión | Pendiente |
| 7 — Pulido | Balance de curación/botín, presentación, mando físico y recorrido completo | Pendiente |

### Fase 2.5A — Resultado

- Inventory.agregar y GameState.agregar_item devuelven las unidades realmente aceptadas; límites y cantidades inválidas se controlan. Quitar más unidades de las disponibles no modifica la pila.
- Lista ordenada por categoría y nombre, con registros independientes de los datos internos.
- Consumo en exploración: no gasta comida con HP completo ni la usa para revivir; los objetos clave no se consumen. Cura hasta el máximo y retira exactamente una unidad.
- Menú: cantidad/límite, curación efectiva, botón deshabilitado con motivo cuando no procede, nombre/cantidad al pasar el cursor y conservación de selección al actualizar. Elimina las casillas antiguas de la cuadrícula antes de reconstruirla.
- Recogibles: solo el protagonista activo puede recogerlos. El sobrante permanece en el suelo si la pila llega al límite; con pila llena no desaparecen. Tras liberar espacio se puede volver a acercar o interactuar. La notificación indica la cantidad realmente recibida. Un recogible sin recurso no se convierte silenciosamente en queso.
- En esa entrega se conservó el arte provisional; posteriormente se integraron nueve iconos nórdicos. El inventario inicial se conserva. No se presenta el guardado aislado del recurso Inventory como guardado completo de partida.
- Los excedentes de recompensas entregadas directamente por cofres/NPC/combate quedan para la integración posterior; esta entrega garantiza conservación en los recogibles del mundo.

Validación: tests/inventario_fase25_test.gd cubre 20 comprobaciones de cantidades, consumo, menú real, foco, recogida parcial, exclusión de enemigos y Nueva partida. Se inspeccionó captura renderizada del menú. Prueba manual sugerida: perder vida en combate, abrir pausa, usar queso, comprobar curación y que no permite desperdiciarlo con HP completo.

## Fase 0 — Baseline

### 1. Ejecutable Godot y pruebas base
- **Ejecutable localizado:** `C:\Users\angel\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe` (`Godot Engine v4.7.2.stable.official.ed1daf0bf`, compatible con `config/features = ["4.7", "GL Compatibility"]`).
- **Ejecución de pruebas existentes (`res://tests/encuentros_test.gd`):**
  - Comando: `godot --headless --path . --script res://tests/encuentros_test.gd`
  - Resultado: **34 PASS, 0 fallos**.
  - Advertencia esperada del propio test: `WARNING: InteraccionDialogo en '@Area3D@15' no tiene diálogo configurado.`
- **Separación de errores previos vs. introducidos:**
  - *Previo:* al cerrar `MainMenu.tscn` en modo headless aparece `WARNING: 2 ObjectDB instances were leaked at exit` / `ERROR: 1 resources still in use at exit`.
  - *Previo (corregido en Fase 1):* `CameraSwitchManager._ready()` forzaba `Camera1` mediante `call_deferred` incluso cuando una transición de mundo acababa de activar otra cámara de llegada; y `WorldTransition._asegurar_colision()` compartía el subrecurso `BoxShape3D` del prefab entre instancias de una misma escena.
  - *Introducidos:* **0 errores**.

### 2. Estado inicial por requisito de `plandeescenasWOTN.docx`

| Escena / Sistema | Requisito del documento (incl. imágenes incrustadas) | Estado en Baseline (Fase 0) | Estado tras Fase 1 |
| :--- | :--- | :--- | :--- |
| **Recorrido global** | Conectar Casa → Vecindad → Pueblo → Cueva → Bosque y ruinas (ida y vuelta) | **Parcial** (solo `World` ↔ `World_Town`) | **Implementado** (5 zonas conectadas con `WorldTransition`) |
| **Progresión y Nueva partida** | Estado persistente entre mapas (tutorial, recompensas únicas, cofres, encuentros, jefe) y reinicio en Nueva partida | **Parcial** (`GameState` guardaba stats, HP, inventario, rata y acciones, pero no banderas de mundo ni reiniciaba en Nueva partida) | **Implementado** (`GameState.progreso`, `reclamar_unico()`, `nueva_partida()` conectado en `MainMenu.gd`) |
| **Escena 1: Interior Casa (`World_House.tscn`)** | Cuarto (Cámara 1) + Planta baja (Cámara 2) como cubos interiores que oculten el exterior | **Pendiente** (no existía escena) | **Parcial (base geométrica, cámaras y transiciones listas en Fase 1)** |
| **Escena 1: Interior Casa** | Muebles (cama, ropero, cajas, espejo, mesa/diario), tutorial de controles 1 vez, transición con pasos/delay y charla con progenitor | **Pendiente** (`Door.tscn` solo alternaba sprite 16x16/32x32) | **Pendiente (Fase 2)** |
| **Escena 2: Vecindad (`World.tscn`)** | Terreno, casa exterior, cámaras, encuentro con Pot, cofre con rata, arbusto teletransportador y salida al pueblo | **Parcial** (prototipada y jugable; usa switches antiguos `SwitchC_*`) | **Parcial** (conectada además con `World_House.tscn`; ajustes visuales/narrativos en Fase 3) |
| **Escena 2: Vecindad** | Mejoras de iluminación, colisiones de árboles, encuadre de Fire Mountain, esconder rata, justificar arbusto | **Pendiente** | **Pendiente (Fase 3)** |
| **Escena 3: Pueblo (`World_Town.tscn`)** | Calles, casas placeholder, fuente, `CameraSwitch`, 3 NPCs de prueba y trío de Pots | **Parcial** (falta salida hacia cueva a la derecha; diálogos de prueba; recompensa de `Npc_Util` repetible al recargar) | **Parcial** (añadida salida derecha a `World_Cave.tscn` con `Camera12` y `Switch_11_12`; ajustes de NPCs/decoración en Fase 3) |
| **Escena 4: Pasaje de Cueva (`World_Cave.tscn`)** | Túnel recto oscuro iluminado por grietas, cámaras sucesivas, rocas, encuentro y cofre oculto | **Pendiente** (no existía escena) | **Parcial (túnel, 4 cámaras, iluminación base y transiciones listas en Fase 1; rocas, encuentro y cofre en Fase 4)** |
| **Escena 5: Bosque y Ruinas (`World_ForestRuins.tscn`)** | Mapa del boceto incrustado (`image1.png`): entrada inferior izquierda, bifurcaciones, 5 áreas de ruinas, 4 tesoros, encuentros y ruta al jefe arriba a la derecha | **Pendiente** (no existía escena) | **Parcial (trazado del mapa del DOCX, 10 cámaras y marcadores de referencia listos en Fase 1; ruinas interactivas, cofres y encuentros en Fase 5)** |
| **Desenlace: Jefe y Final** | Arma/objeto importante en el extremo derecho, secuencia breve, combate de jefe y pantalla de final de demo | **Pendiente** | **Pendiente (Fase 6)** |
| **Presentación y Relieve** | Relieve/vegetación sobre superficies de pasto compatible con `gl_compatibility` y pulido general | **Pendiente** | **Pendiente (Fase 7)** |

### 3. Recursos visuales locales aprovechables e inventario de faltantes
- **Aprovechables en el repositorio:**
  - *Personajes:* `player.tscn` (16x16), `player_32.tscn` (16x32), `placeholder_npc.tscn`, hojas de sprites en `assets/sprites/player/Finn (Prota)/` y `assets/sprites/player/Erland (Padre)/`.
  - *Criaturas y combate:* `Pot.tscn`, `Jarrito.tscn` (`assets/creatures/Jarro/model/Jarron_3D.glb`), `PotBattler.tscn`, `PlayerBattler.tscn`, `CombatArena.tscn`.
  - *Entorno y materiales:* `pokemon_grass.png`, `dirtpath.png`, `rock01_snow_c.png` / `rock01_snow_n.png`, `woodTexture.png`, `lightwood_wall.png`, `darkwood_wall.png`, `creamwall.png`, `redroof.png`, `puerta.png`, `window.png`, `Tree.tscn`, `Tree_Pine.tscn`, `Bush.tscn`, `Chest.tscn`, `Fountain.tscn`, casas (`House_Cianwood`, `House_Violet`, `House_Pastoria`) y `fire_mountain.tscn`.
  - *Ítems y pools:* `fragmento_ceramica.tres`, `queso_nordico.tres`, `llave_antigua.tres`, `pool_mundo_general.tres`.
- **Faltantes (requieren geometría/materiales/recursos provisionales documentados):**
  - Modelos 3D de mobiliario interior (cama, ropero, cajas, mesa, diario, espejo) y de columnas/arcos de ruinas estilo Pokémon DP (`image2.png`).
  - Recurso `InventoryItem` del objeto/arma importante del desenlace y `Battler` propio para el jefe final.
  - Packs externos de Itch.io mencionados en el documento (no presentes en el repositorio).
- **Decisiones provisionales adoptadas:**
  - Nombre oficial confirmado por el usuario el 17/11/2026: `"Finn"`, aplicado globalmente en juego y documentación.
  - Conservar el inicio de Nueva partida en `World.tscn` durante la Fase 1 y conmutarlo a `World_House.tscn` al completar y validar la Fase 2.

---

## Fase 1 — Recorrido y Estado

### 1. Resultado implementado y archivos afectados

#### Archivos nuevos
- [scripts/world/zona_mundo.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/world/zona_mundo.gd): controlador base `ZonaMundo` reutilizado por `World_House`, `World_Town`, `World_Cave` y `World_ForestRuins`. Gestiona la instancia de `PauseMenu` (acción `pause`), recepción de `WorldTransition` (posición por marcador, activación de cámara, restauración de la rata acompañante y fundido de entrada), registro de `GameState.zona_actual` y arranque limpio sin transición (`F6` o Nueva partida).
- [scenes/world/World_House.tscn](C:/Users/angel/Documents/GitHub/whispers-north/scenes/world/World_House.tscn): escena interior de la casa con dos estancias separadas (`Cuarto` con `Camera1` y `PlantaBaja` con `Camera2`), colisiones cerradas, `CameraSwitch` en modo `ZONA_FIJA` y `WorldTransition` entre plantas y hacia la vecindad (`World.tscn`).
- [scenes/world/World_Cave.tscn](C:/Users/angel/Documents/GitHub/whispers-north/scenes/world/World_Cave.tscn): pasaje subterráneo recto a lo largo del eje `+X` con colisiones, iluminación de bocas y grietas superiores, 4 cámaras sucesivas (`Camera1`..`Camera4` con `ZonaCam_1`..`ZonaCam_4`), marcadores de referencia para la Fase 4 y `WorldTransition` hacia `World_Town.tscn` (oeste) y `World_ForestRuins.tscn` (este).
- [scenes/world/World_ForestRuins.tscn](C:/Users/angel/Documents/GitHub/whispers-north/scenes/world/World_ForestRuins.tscn): escena de bosque y ruinas que reproduce la topología del mapa incrustado en `plandeescenasWOTN.docx` (`image1.png`): entrada inferior izquierda desde la cueva, camino inferior con claro sureste, ramal central norte con desvíos este y oeste, sector de ruinas noroeste, camino superior este, ruina grande noreste y explanada del jefe en el extremo superior derecho; 10 cámaras y zonas (`Camera1`..`Camera10`) y marcadores `Ref_*` para los encuentros y tesoros de las Fases 5 y 6.
- [tests/recorrido_fase1_test.gd](C:/Users/angel/Documents/GitHub/whispers-north/tests/recorrido_fase1_test.gd): suite automatizada de pruebas de la Fase 1.

#### Archivos modificados
- [scripts/core/game_state.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/core/game_state.gd): añadidas constantes de escenas del recorrido (`ESCENA_CASA`, `ESCENA_VECINDAD`, `ESCENA_PUEBLO`, `ESCENA_CUEVA`, `ESCENA_BOSQUE`), identificadores estables de progresión (`PROGRESO_TUTORIAL_DIARIO`, `PROGRESO_CHARLA_PROGENITOR`, `RECOMPENSA_NPC_UTIL`, `ENCUENTRO_POT_VECINDAD`, `ENCUENTRO_TRIO_POTS_PUEBLO`, `COFRE_CUEVA_OCULTO`, `OBJETO_IMPORTANTE_RUINAS`, `JEFE_RUINAS_DERROTADO`, `DEMO_COMPLETADA`), API de progreso (`marcar_progreso`, `tiene_progreso`, `obtener_progreso`, `reclamar_unico`) y `nueva_partida()`.
- [scripts/ui/MainMenu.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/ui/MainMenu.gd): al iniciar partida llama a `GameState.nueva_partida()` y carga `GameState.escena_nueva_partida`.
- [scripts/world/world_town.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/world/world_town.gd): refactorizado para heredar de `res://scripts/world/zona_mundo.gd`, eliminando duplicación con las nuevas zonas.
- [scripts/world/world.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/world/world.gd): registra `GameState.zona_actual` y verifica por nodo la existencia del marcador de entrada.
- [scripts/world/world_transition.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/world/world_transition.gd): duplica defensivamente el `BoxShape3D` cuando no es `resource_local_to_scene` para evitar que varias transiciones en una misma escena alteren mutuamente su tamaño.
- [scripts/world/camera_switch_manager.gd](C:/Users/angel/Documents/GitHub/whispers-north/scripts/world/camera_switch_manager.gd): evita sobrescribir en diferido la cámara activada por una transición de entrada cuando el viewport ya tiene una `Camera3D` activa.
- [scenes/world/World.tscn](C:/Users/angel/Documents/GitHub/whispers-north/scenes/world/World.tscn): añadidos `Entrada_Casa` (`WorldTransition` frente a la puerta de la casa hacia `World_House.tscn`) y el marcador `Llegada_DesdeCasa`. Conserva exclusivamente su sistema `SwitchC_*` sin mezclar `CameraSwitch`.
- [scenes/world/World_Town.tscn](C:/Users/angel/Documents/GitHub/whispers-north/scenes/world/World_Town.tscn): añadidos en el extremo derecho `Camera12`, `Switch_11_12`, `Salida_Cueva` (`WorldTransition` hacia `World_Cave.tscn`), `Llegada_DesdeCueva` y geometría provisional `BocaCueva`; reubicado el trío de Pots unos metros al oeste (`X ≈ 34..35`) para despejar el punto de aparición desde la cueva.

### 2. Mapa de conexiones entre zonas

| Origen | Nodo `WorldTransition` | Destino | Marcador de llegada | Cámara activada |
| :--- | :--- | :--- | :--- | :--- |
| `World_House.tscn` (Cuarto) | `Puerta_Cuarto_Escalera` | `World_House.tscn` | `Llegada_Escalera` | `Camera2` |
| `World_House.tscn` (Planta baja) | `Escalera_Subir` | `World_House.tscn` | `Llegada_PuertaCuarto` | `Camera1` |
| `World_House.tscn` (Planta baja) | `Puerta_Salida_Vecindad` | `World.tscn` | `Llegada_DesdeCasa` | `Camera1` |
| `World.tscn` (Vecindad) | `Entrada_Casa` | `World_House.tscn` | `Llegada_DesdeVecindad` | `Camera2` |
| `World.tscn` (Vecindad) | `Marker_Exit_World` | `World_Town.tscn` | `Marker_Exit_World` | `Camera1` |
| `World_Town.tscn` (Pueblo, izq.) | `Marker_Exit_World` | `World.tscn` | `Marker_Exit_World` | `Camera6` |
| `World_Town.tscn` (Pueblo, der.) | `Salida_Cueva` | `World_Cave.tscn` | `Llegada_DesdePueblo` | `Camera1` |
| `World_Cave.tscn` (Oeste) | `Entrada_Pueblo` | `World_Town.tscn` | `Llegada_DesdeCueva` | `Camera12` |
| `World_Cave.tscn` (Este) | `Salida_Bosque` | `World_ForestRuins.tscn` | `Llegada_DesdeCueva` | `Camera1` |
| `World_ForestRuins.tscn` (Inf. izq.) | `Entrada_Cueva` | `World_Cave.tscn` | `Llegada_DesdeBosque` | `Camera4` |

### 3. Pruebas ejecutadas y resultados (Headless)
1. **Suite de recorrido y estado (`res://tests/recorrido_fase1_test.gd`):**
   - Comando: `godot --headless --path . --script res://tests/recorrido_fase1_test.gd`
   - Resultado: **136 PASS, 0 fallos**.
   - Cobertura comprobada:
     - `GameState.reclamar_unico()`, `marcar_progreso()`, `tiene_progreso()`, señal `progreso_cambiado` y reinicio completo con `nueva_partida()`.
     - Carga limpia de las 5 escenas, presencia de `PauseMenu`, `get_active_player()`, cámara inicial activa y ausencia total de mezcla entre `SwitchC_*` y `CameraSwitch`.
     - Recorrido completo de ida y vuelta por las 10 transiciones verificando posición segura sobre suelo tras simular física, cámara de destino activa, ausencia de solapamiento con triggers de retorno (sin bucles) y persistencia de HP, inventario, acompañante (`Rat`) y progreso.
2. **Suite de coordinación de encuentros (`res://tests/encuentros_test.gd`):**
   - Comando: `godot --headless --path . --script res://tests/encuentros_test.gd`
   - Resultado: **34 PASS, 0 fallos** (sin regresiones).

### 4. Pasos para probarlo manualmente en Godot (Validación visual pendiente)
> Las pruebas anteriores se ejecutaron en modo `--headless`; la comprobación visual en ventana queda pendiente de inspección manual en el editor:
1. Abrir el proyecto en Godot 4.7 y ejecutar `scenes/world/World_House.tscn` con `F6`:
   - Caminar hacia la puerta derecha del cuarto para bajar a la planta baja (`Camera2`), volver a subir por la escalera izquierda (`Camera1`) y salir por la puerta derecha hacia `World.tscn`.
2. En `World.tscn`, comprobar que al volver a acercarse al umbral de la casa (`Entrada_Casa`) se regresa a la planta baja de `World_House.tscn`, y que `Door` sigue pudiendo usarse si se interactúa con `[E]`.
3. Recorrer `World.tscn` → `World_Town.tscn` y caminar por la calle principal hacia el extremo derecho hasta cruzar `Salida_Cueva` (`Camera11` → `Camera12` → `World_Cave.tscn`).
4. Cruzar `World_Cave.tscn` hacia la derecha observando el cambio entre `Camera1`..`Camera4` hasta salir a `World_ForestRuins.tscn`.
5. En `World_ForestRuins.tscn`, recorrer los senderos (inferior, central, desvíos y extremo superior derecho) y luego regresar hasta la casa comprobando el menú de pausa (`Escape` / `P`).

### 5. Recursos provisionales y decisiones pendientes
- La geometría interior de `World_House.tscn`, la abertura `BocaCueva` en `World_Town.tscn`, el túnel de `World_Cave.tscn` y las masas de arboleda (`Masa_01`..`Masa_27`) de `World_ForestRuins.tscn` usan bloques `CSGBox3D` con materiales locales existentes.
- En la Fase 1 el cambio entre plantas de `World_House.tscn` reutiliza `WorldTransition` como conexión base; en la Fase 2 se reemplazará por la transición dedicada con sonido de pisadas y demora con blackout que pide el documento.

### 6. Próxima fase
- **Fase 2 — Casa (`World_House.tscn`):** mobiliario rústico moderno (cama, ropero, cajas de mudanza, espejo, mesa con diario), tutorial de movimiento e interacción dinámico según controles configurados (una sola vez por partida), transición entre plantas con sonido de pasos y delay con fade blackout, conversación con progenitor mediante `InteraccionDialogo` y activación de `World_House.tscn` como escena inicial de Nueva partida.


---

## Fase 2 — Casa (12 de noviembre de 2026)

### Resultado implementado

- `World_House.tscn`: cuarto con cama, almohada/manta, ropero, mesa y diario, cajas, espejo decorativo y alfombra; planta baja con aparador, cuadro, zona de comedor delimitada, cajas, peldaños y progenitor. Mobiliario editable como nodos CSG y materiales en el Inspector. Marcador junto a la cama desplazado fuera de la colisión del mueble.
- `scripts/world/casa.gd`: hereda de ZonaMundo. El diario explica movimiento, interacción y pausa con los eventos existentes del Input Map. La indicación cambia al recibir teclado o mando. La lectura completa reclama `tutorial.diario_casa`, desactiva el diario y oculta la ayuda; al volver a casa no se repite. La puerta del cuarto recuerda leerlo antes de permitir bajar.
- Progenitor Erland (nombre visible: Papá), con Sprite3D que referencia el recurso local `Erland (Padre)/16x16 Walk-Sheet.png`. Conversación mediante InteraccionDialogo; registra `dialogo.progenitor_casa` al finalizar y utiliza un saludo breve en visitas posteriores. No concede estadísticas ni recompensas.
- `scripts/world/transicion_casa.gd`: especialización de WorldTransition aplicada exclusivamente a los dos pasos entre plantas. Conserva nombres, destinos y marcadores de Fase 1; realiza fundido, tres pasos y demora negra de 0.75 s, mueve al jugador y cambia de cámara sin recargar la casa. Usa CoordinadorEncuentros; restaura controles y reserva al terminar o al eliminar el componente. El sonido es sustituible desde el Inspector.
- La salida y el regreso entre casa y vecindad siguen usando WorldTransition existente.
- `scripts/core/game_state.gd`: Nueva partida ahora carga ESCENA_CASA. Mantiene el reinicio de progresión de Fase 1.
- Los recursos rápidos privados de los diálogos de la casa liberan las referencias a sí mismos inyectadas por Dialogue Manager al completar la lectura. La última ejecución de Fase 2 cierra sin avisos de recursos retenidos; no se modificó el addon.

### Validación ejecutada

- Baseline de recorrido antes de editar: `recorrido_fase1_test.gd`, 0 fallos.
- `tests/casa_fase2_test.gd`: **23 comprobaciones, 0 fallos**, tanto en headless como en ejecución renderizada (la ejecución renderizada final terminó sin errores ni avisos de recursos retenidos).
- La prueba de casa abre diálogos reales y avanza su globo mediante InputEventAction; verifica bloqueo antes del diario, progreso al finalizar, conservación de la escena/jugador en escaleras, cámaras, retorno a casa, saludo posterior, cancelación durante fundido y reinicio. Comprueba textos de teclado/mando, pero no sustituye una prueba con mando físico.
- Regresión: `recorrido_fase1_test.gd`, 0 fallos; `encuentros_test.gd`, 0 fallos. La advertencia del diálogo sin recurso en encuentros_test es esperada por esa prueba.
- Inspección de capturas renderizadas de cuarto, planta baja y diálogo. Se amplió el encuadre de planta baja para incluir la puerta de salida. Esta inspección no constituye un recorrido manual exhaustivo ni una escucha del audio.
- La importación detectó UID duplicados en sprites existentes de Erland y del paquete de plantilla. No se cambiaron esos recursos ni sus identidades para resolverlos dentro de esta fase.

Comandos (sustituir `godot` por la ruta al ejecutable registrada en Fase 0):

```text
godot --headless --path . --script res://tests/casa_fase2_test.gd
godot --headless --path . --script res://tests/recorrido_fase1_test.gd
godot --headless --path . --script res://tests/encuentros_test.gd
godot --path . --rendering-method gl_compatibility --windowed --max-fps 60 --script res://tests/casa_fase2_test.gd
```

### Cómo probarlo manualmente

1. Iniciar Nueva partida desde el menú: se aparece junto a la cama. También puede ejecutarse World_House con F6.
2. Intentar bajar sin leer el diario: permanece en el cuarto y se muestra el recordatorio.
3. Acercarse al diario sobre la mesa, usar el control indicado y completar las cinco líneas. Comprobar teclado y mando físico.
4. Cruzar la puerta derecha del cuarto: fundido, pasos, demora negra y aparición frente a la escalera de planta baja.
5. Acercarse a Papá, completar la conversación y repetirla: debe usar el saludo breve.
6. Subir, bajar, salir por la puerta derecha y volver desde la vecindad: no deben repetirse el tutorial ni la charla introductoria.
7. Comprobar pausa, inventario, acompañante, audibilidad de los pasos y todas las colisiones de los muebles.
8. Volver al menú e iniciar Nueva partida: el diario y la charla inicial vuelven a estar disponibles.

### Recursos provisionales y límites

- Arte de mobiliario mediante geometría simple y materiales existentes; no se presenta como arte final.
- El padre usa el sprite local existente, de aspecto genérico; no se dibujó un personaje definitivo. El nombre oficial Finn quedó confirmado por el usuario el 17/11/2026 y aplicado en GameState.
- El espejo es decorativo: no simula reflejos ni abre estadísticas (el plan lo proponía como interacción opcional).
- Pasos sintetizados como tres golpes suaves de madera al no localizarse un recurso local específico; pendiente aprobación auditiva o sustitución por foley final en `sonido_pasos`.
- Diálogo del progenitor provisional y breve, sin añadir lore definitivo. Hablar con él es opcional; completar el diario sí es requisito para bajar por primera vez.
- Estado de progresión en memoria por partida; no se añadió guardado en disco.
- Queda pendiente el recorrido manual completo con teclado/mando físico y prueba auditiva. En ese cierre aún no se había iniciado el contenido de Fase 3; actualmente hay mejoras parciales de combate y presentación, sin completar la fase.

### Prueba de Jarrito en los mapas existentes (12 de noviembre de 2026)

Antes de Fase 3, se sustituyeron las cuatro instancias de Pot de World (una) y World_Town (tres) por Entities/Jarrito.tscn. Conservan posiciones y usan JarritoBattler con sus animaciones y embestida/esquive. Detección configurada a 4 m y abandono a 6 m para limitar la persecución durante las pruebas.

Los tres enemigos del pueblo son encuentros individuales: no se transfirió el sistema de grupo exclusivo de Pot. Los recursos antiguos siguen disponibles para pruebas y referencias; no se eliminaron. No se añadieron enemigos a cueva ni bosque ni se inició Fase 3.

Validación: cuatro instancias con JarritoBattler, combate habilitado y apoyo sobre suelo; recorrido_fase1_test y jarrito_combat_test con 0 fallos. Jarrito se verificó también con renderizado OpenGL, sin los errores de consulta de teclas físicas que el indicador actual emite en headless. La comprobación temporal de instancias emitió avisos de recursos retenidos al cerrar; no se presenta como cierre limpio.

Para probar: ejecutar World_Town.tscn con F6, avanzar hacia la derecha hasta los Jarritos próximos al camino de salida a la cueva y acercarse. Para probar solo la arena, ejecutar scenes/combat/tests/JarritoCombatTest.tscn con F6. Victoria desactiva nuevas detecciones de esa instancia hasta recargar el mapa, según el comportamiento actual de Jarrito.

### Persecución y puñetazo del jugador (12 de noviembre de 2026)

- Jarrito recupera los valores de persecución del antiguo Pot: velocidad 3.4, detección 9 m y abandono 18 m. World y World_Town tienen esos alcances. Se incorpora línea de vista configurable, regreso físico al punto de aparición al perder al jugador y reacquisición durante el regreso. Conserva las animaciones Alert/Walk/Encounter y la llama independiente. Se detiene durante diálogo, transición, protección o combate. Se preservan los valores de los estados anteriores; RETURN se añade al final.
- No se trasladan los eventos cómicos de explosión, empuje ni el combate grupal de Pot: este cambio recupera la persecución y el regreso solicitados. El movimiento utiliza colisiones y dirección directa, como el Pot anterior; no implementa navegación alrededor de laberintos.
- El recurso fuente se llama Punch_Down_Side en ambos archivos Attack.aseprite de la plantilla Eris Esra. Se expone como down_site_punch. Los nuevos SpriteFrames player_punch_16.tres y player_punch_32.tres referencian la segunda fila completa del PNG existente (6 cuadros de 24x24 y 7 de 32x32), con las duraciones originales 100/100/200/50/100/100 ms y un último cuadro de 100 ms adicional para 16x32. No se modifican ni generan imágenes.
- PlayerBattler ahora usa scripts/combat/player_battler.gd, subclase de Battler. Copia los frames del jugador, duplica el recurso y añade el ataque adecuado a su tamaño. Los SpriteFrames de exploración permanecen intactos. Los ataques consecutivos reinician desde el primer cuadro.
- Golpear inicia la secuencia completa y configura el impacto/QTE a 0.4 s, sin la deformación procedural de respaldo; espera la recuperación antes de volver a la base. Otros combatientes conservan el respaldo anterior. La acción especial también puede reproducir anim_ataque sin cambios en sus reglas.
- Arte provisional: el atlas de ataque disponible es el de la plantilla, sin la personalización visual de Finn. No existe un atlas de ataque propio en Finn (Prota); sustituir los recursos cuando se aporte.
- Validación: tests/persecucion_punch_test.gd con 0 fallos (obstáculo bloquea visión, persecución física a 8 m, pausa por diálogo, regreso, llama, variantes 16/32, recursos sin mutación, repetición de ataque, Golpear real, daño y retorno). Captura renderizada del golpe inspeccionada. encuentros_test.gd y recorrido_fase1_test.gd: 0 fallos. La prueba de integración sigue emitiendo avisos de recursos retenidos al cerrar, también observados antes de este cambio en la comprobación de Jarrito en mapas; no se declara cierre limpio.

Para probar: F6 en World_Town, aproximarse a un Jarrito y alejarse hasta que regrese. En combate elegir Golpear y pulsar interact cuando lo indique el QTE. Para ejecutar la nueva prueba sin las limitaciones headless del indicador: godot --path . --rendering-method gl_compatibility --windowed --max-fps 60 --script res://tests/persecucion_punch_test.gd.

### Correcciones de combate confirmadas (13 de noviembre de 2026)

Esta sección sustituye las decisiones provisionales anteriores sobre el ataque blanco, el tamaño variable del jugador y los encuentros individuales del trío.

- Ataque personalizado: se exportaron los cuadros 8–14 de Aseprite (índices 7–13) de assets/sprites/player/movimiento/16x32 Attack.aseprite, secuencia Punch_Down_Side, con autorización expresa del usuario. finn_punch.png y finn_punch.json contienen los siete cuadros coloreados; el archivo fuente permanece intacto. La animación de combate se llama punch_down_site y conserva las duraciones de origen.
- PlayerBattler usa siempre player_32.tscn como base, incluso cuando el personaje de exploración es de 16 píxeles. Duplica los SpriteFrames antes de añadir el ataque. player_punch_16.tres queda sin uso.
- Los tres Jarritos de World_Town comparten grupo_encuentro = trio_jarritos_pueblo: una reserva y una arena con tres enemigos. Los tres se ocultan al confirmar el encuentro, se restauran al huir o cancelar y quedan derrotados al ganar. El Jarrito de World mantiene su encuentro individual. Se conserva la IA de persecución, línea de vista y regreso.
- Cada Jarrito reproduce snd_mysterygo.wav al entrar en alerta, mediante audio 3D en el bus SFX a -6 dB. Se comprobó que la reproducción se inicia; queda pendiente valorar su volumen mediante escucha manual.
- Cámara de combate más baja y alejada: posición (0.56, 2.4, 8.4), inclinación -8 grados y giro -7 grados; FOV 44 y encuadre automático conservados. Captura del trío inspeccionada sin recortes.

Validación realizada antes de este cierre documental: grupo_jarrito_test.gd, persecucion_punch_test.gd, encuentros_test.gd y recorrido_fase1_test.gd terminaron con 0 fallos. La prueba del grupo verifica tres enemigos, sonido de detección, tamaño fijo, restauración tras huida/cancelación y victoria conjunta; inyecta los resultados de huida/victoria y no evalúa el balance de una partida manual. La prueba de ataque ejecuta Golpear y comprueba daño, repetición y retorno. Captura del impacto inspeccionada con el ataque coloreado. La advertencia de diálogo sin recurso en encuentros_test es esperada.

Para probar manualmente: ejecutar World_Town.tscn con F6, acercarse al trío, comprobar el aviso sonoro y la entrada de los tres en la arena. Elegir Golpear y comprobar el ataque coloreado. Huir y verificar que vuelven los tres al mundo. Pendientes: escucha manual y valoración del encuadre y balance jugando.

Ajuste posterior de cámara (13 de noviembre de 2026): a petición del usuario, se eleva la cámara de combate de 2.4 a 2.8 y se cambia la inclinación de -8 a -11 grados. Se mantienen distancia Z 8.4, giro -7 grados y FOV 44. Pendiente valoración visual del usuario.

Referencia visual de combate (13 de noviembre de 2026): cámara elevada a (0, 7.6, 12), mirando 30 grados hacia abajo, sin giro lateral y FOV 44. Formación de ambos bandos en profundidad: hasta tres filas separadas 2.8 unidades, alternando 1.5 unidades laterales; grupos mayores abren columnas adicionales. El encuadre automático aleja la cámara sin comprimir las posiciones. Captura renderizada del trío inspeccionada, con los tres enemigos separados y visibles. Sustituye los ajustes anteriores de cámara.

Contacto de inicio de combate: el sensor del Jarrito usa el tamaño del cuerpo (radio 0.65, altura 1.0) con tolerancia de 0.02 para el margen físico, en vez del antiguo radio de proximidad 1.25. Al tocar al jugador reserva el encuentro sin esperar Alert/Encounter. Se mantienen detección, persecución, protección tras huida y encuentro grupal. grupo_jarrito_test verifica que la cercanía no inicia combate y que el contacto inicia dentro de cuatro cuadros físicos: 0 fallos.

### Integración visual de assets nórdicos
Se integraron los paquetes de objetos, materiales, props y UI en escenas jugables. Detalle de reemplazos y faltantes en ASSETS_INTEGRACION.md. Los iconos de inventario ya tienen arte; equipamiento/economía, atlas de casas/caminos y arte final de escenarios siguen pendientes. Esta integración no marca como completadas las Fases 3–7.


## Integración de assets y correcciones visuales — 14 de noviembre de 2026

- Integradas seis maderas, ocho superficies complementarias y cuatro efectos de impacto/pasos/agua/recogida. Asignaciones y pendientes concretos en ASSETS_INTEGRACION.md.
- Opciones con fuente legible, panel adaptable y fondo que cubre ventanas altas. Pausa/inventario/estadísticas con más espacio interior y contenido dentro del marco.
- Casa: materiales e iluminación coherentes en ambos pisos. Árboles/arbustos apoyados visualmente en suelo, billboard vertical y arbustos desplazados al borde del camino.
- Protección del encuadre en cinco zonas y atenuación de vegetación delante del protagonista. Se conserva el sistema de switches y se excluye la cámara de combate. Se verificaron muestras de encuadre; queda revisión manual exhaustiva de oclusiones por edificios.
- Validación: assets_nordic_test, presentation_test, recorrido_fase1_test, casa_fase2_test (23), inventario_fase25_test (20), grupo_jarrito_test y encuentros_test: cero fallos funcionales. Capturas revisadas de casa, opciones, pausa/inventario y World; pruebas visuales en formato ancho y 900 × 700.
- Aviso adicional: inventario_fase25_test termina con referencias de audio snd_item.wav pendientes de liberar (AudioStreamWAV/Playback); no falla ninguna comprobación, pero el cierre del audio de la prueba requiere seguimiento.
- Pendientes visuales adicionales: repetición del fondo de montaña, bordes verdes del tileset de caminos, árboles frondosos anteriores y malla de chorro de fuente. No se considera terminada la arquitectura de bosque/ruinas ni se avanza a una fase narrativa nueva.


## Auditoría de assets y panorama — 16 de noviembre de 2026

Revisados los 47 PNG de ocho paquetes. El pendiente nuevo era snowy_mountain_panorama: integrado en World, World_Town y CombatArena, con escala corregida, capas exteriores redundantes ocultas y cielo de soporte en combate. Capturas inspeccionadas y grupo_jarrito_test con cero fallos. ASSETS_INTEGRACION.md actualizado con los pendientes de creación/adaptación y la distinción entre iconos registrados y sistemas de gameplay aún pendientes.

## Sugerencias implementadas

- Bosque distante en World y World_Town reutilizando nordic_pine, fuera del perímetro jugable y sin colisión. Variación determinista de alturas/posiciones y color frío para cubrir el horizonte.
- Etiquetas según el nombre del mando conectado y último dispositivo usado: Xbox, PlayStation y Nintendo. Botones y gatillos en tutorial, pausa y remapeo; un dispositivo no reconocido usa nomenclatura Xbox. Validación de mapeo automatizada; falta prueba física de cada familia, especialmente mandos traducidos por Steam Input.
- Túnel: cuatro faroles, cuatro cajas y cuatro rocas junto a la pared posterior. Relleno cálido localizado; corredor central comprobado libre de colisión.
- Dormitorio: lámpara elevada y relleno suave para iluminar el centro sin aumentar la luz ambiente global.
- Validación: presentation_test.gd sin fallos (20 puntos de encuadre en cinco zonas); suggestions_test.gd sin fallos (familias de mando, decoración y paso central). Capturas de bosque, casa y túnel revisadas en Godot Compatibility.
- Siguen pendientes de pulido: sombras de contacto de decoraciones, mobiliario definitivo y recorrido manual exhaustivo con mando físico en varios formatos de pantalla. No se añadieron enemigos al túnel ni se modificó su progresión.

## Bosque de fondo denso e irregular

Sustituida la cuadrícula de pinos del fondo de World y World_Town por distribución continua determinista con separación mínima entre troncos, mezcla de pinos y árboles de copa verde/nevada, variación de altura, anchura, orientación horizontal y tono. Se añaden grupos de arbustos, hierba, rocas musgosas y nieve como sotobosque. La franja queda entre 9 y 32 unidades fuera de los suelos jugables; no incluye colisiones ni ocupa accesos. Límite de 650 árboles por zona, con decoración agrupada adicional, reutilizando texturas existentes. Las escenas se renderizaron en Godot Compatibility sin errores y se revisaron capturas de casa y pueblo. No se ha realizado un benchmark en hardware de gama baja.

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


## Nombre oficial del protagonista — 17/11/2026

Finn es el nombre oficial confirmado. Actualizados GameState, menú de pausa, nombre base de combate, resolución del retrato de diálogo, reconocimiento por nombre del jugador, comentarios, mensajes de pruebas y documentación. El plan DOCX no contenía menciones del nombre anterior.


## Escala de Finn frente a aldeanos — 17/11/2026

Reducida la escala visual de exploración al 75% (32 px × 0.08 × 0.75 = 1.92 unidades), comparable a los aldeanos de 1.85–2.05. Compensada la posición vertical para conservar los pies. La casa mantiene el 70% ya aplicado; la arena usa su combatiente independiente. Sin cambios en movimiento ni colisiones de interacción.

## Márgenes de combate, diálogo nórdico y cruces — 17/11/2026

- HUD de combate: márgenes laterales 38 y verticales 28, panel mínimo 236×128 y nombres con ajuste de línea. Vida y texto permanecen dentro de la zona libre del marco tallado.
- Diálogo: reutiliza button_normal del paquete nordic_carved_v1, texto marfil, opciones verde oscuro y bordes oliva/dorados. Mayor espacio interior y altura; captura de revisión en tests/ui_dialogue_preview.gd.
- Caminos: sustituidos 24 tiles cóncavos que introducían huecos de pasto y diferencias de tono dentro de cruces conectados. Conservadas las 1218 celdas y las dimensiones de las cinco escenas; herramientas de migración actualizadas para no reintroducirlos. Los bordes exteriores conservan su atlas; el grano de los originales todavía presenta variación entre tiles.
- Verificación: capturas del HUD con tres Jarritos, diálogo y cruce central del pueblo revisadas. grupo_jarrito_test sin fallos; casa_fase2_test 23 pruebas, 0 fallos.

## Opciones centradas y árboles de arena — 17/11/2026
- CheckPantalla y OpcionesResolucion centrados tanto en escena como en creación dinámica para evitar invadir los adornos laterales.
- Árboles de combate: AtlasTexture recortado a píxeles con alfa >= 0.5, descompresión previa de imágenes importadas, base calculada sobre ese recorte y raíces hundidas 0.12 unidades. Se mantiene distribución, iluminación y sombras.
- Capturas de opciones a 900×700 y combate revisadas; botón dentro del panel y grupo_jarrito_test sin fallos.

## Arbustos del pueblo — 17/11/2026
Añadidos 65 arbustos dense_bush bajo ArbustosPueblo, editables en la escena. Escalas 0.48–0.78, orientación variada, iluminación y sombras activas. Posiciones excluyen celdas de caminos con margen, casas, NPCs, fuente y mobiliario; arbustos decorativos sin bloqueo físico. Revisadas capturas de calles y plaza con assets_preview y decoration_preview, sin errores de carga.

## Validación de integración ambiental — 22/11/2026

Ambientación animada integrada en exterior de casa, pueblo, bosque y arena. Se reutilizan hoja verde, libélula y ave con movimiento procedural y recepción de iluminación. Validaciones ejecutadas: ambient_animation_test.gd (movimiento, pausa, parpadeo y 100 segundos simulados) y ambient_maps_test.gd (cuatro escenas, 161 elementos, recursos, iluminación y altura local de arena), sin errores. Prueba gráfica Compatibility del pueblo revisada. Pendiente recorrido visual completo y benchmark; aleteo dibujado no disponible en los assets actuales. Detalles en ASSETS_INTEGRACION.md y ANIMACIONES_PENDIENTES.md.

## Cobertura exterior ampliada — 22/11/2026

Añadidos 24 arbustos en grupos irregulares alrededor de la casa, con escalas 0.68–0.94, recepción de luz y colisión del prefab. Acceso a la puerta libre. Ambientación ampliada de 12 a 29 volúmenes: patios y caminos de vecindad, calles/plaza del pueblo, recorrido del bosque y ruinas, y fondo de combate. Cantidades totales por escena: vecindad 128, pueblo 116, bosque 205, arena 24. Incluyen hojas, libélulas y aves; mantienen las animaciones y la pausa existentes. Casa interior y cueva excluidas explícitamente.

## Integración en la cueva — 24/11/2026

World_Cave instancia CaveAmbientSprites en cinco sectores (X=8, 21, 42, 63 y 79), a 0.03 sobre el suelo y con altura de emisión 5.7, bajo el techo. Total: 30 gotas, 80 motas de polvo, 5 fragmentos ocasionales y 10 capas de bruma. Cantidades fijas y semillas distintas; sin colisión, daño ni bloqueo del paso. Se conserva la pausa del árbol y la profundidad.

Gotas y fragmentos reciben luz local. Polvo y bruma emplean color tenue sin sombreado adicional para conservar lectura en sectores oscuros; no emiten luz ni iluminan la cueva. La bruma conserva mezcla alfa suave. Los sprites de hojas, insectos y aves siguen excluidos de los interiores.

Validación: cave_ambient_animation_test.gd pasa (cuatro tipos, movimiento, pausa y 120 segundos simulados); cave_ambient_map_test.gd pasa (125 sprites en cinco sectores dentro de los límites del túnel durante 30 segundos simulados por sector). Captura del escenario real revisada en Compatibility. No se realizó benchmark ni recorrido manual completo.

## Fase 2.6 — Mecánicas de combate implementadas — 24/11/2026

- Jarrito común: el QTE defensivo exitoso reduce el daño un 65 % (daño recibido = redondear el 35 %, mínimo 1 HP); el bloqueo perfecto, dentro de ±40 ms del impacto, anula todo el daño, incluido el crítico. Fallar o pulsar antes recibe daño completo. Una sola ventana por impacto, sin salto de esquive. El Pot heredado y el Coloso conservan el esquive en sus acciones específicas.
- Aturdimiento acumulativo: umbral 6; Coloso 12. Golpe básico y barrida añaden 1 por objetivo/impacto, arma ligera 1 por corte (máximo 2 por acción), colosal 3. Alcanzar umbral hace perder la siguiente acción. Después hay inmunidad hasta finalizar la siguiente acción propia; sin acumulación sobre muertos, aturdidos o inmunes. Estado visible en HUD. El comportamiento de la futura carga kamikaze sigue perteneciendo a fase 5.
- Críticos aleatorios independientes del QTE: probabilidad y multiplicador editables en BattlerStats (10 % y ×1.5 iniciales). Impactos ofensivos usan la resolución común; autodaño no hace crítico. El bloqueo se aplica después del crítico. El daño mostrado se limita a los HP realmente perdidos. El equipo conserva los valores base de crítico.
- Iniciativa estable: velocidad descendente, aliados primero en empate y orden de formación dentro del mismo bando.
- Huida: porcentaje visible en el botón. Probabilidad = 50 % + 2.5 puntos por diferencia entre las velocidades máximas vivas de ambos bandos + 15 puntos por fallo, limitada a 25–95 %. Fallar gasta el turno y continúa la IA; acertar sincroniza estado y cierra como HUIDA sin recompensa. permitir_huida configurable por encuentro; desactivada y anunciada en el jefe, sin gastar turno al seleccionar el botón bloqueado.
- Conservados el menú 2×2, texturas QTE, consumibles, ataques equipados y laboratorio. No se ha reintroducido el arco.

Validación ejecutada: fase26_test.gd (35 comprobaciones, individual/grupal y render Compatibility), familias_armas_test.gd (23), consumibles_combate_test.gd (22), equipamiento_test.gd (14), encuentros_test.gd y jarrito_combat_test.gd, sin fallos de comprobación. Captura del HUD grupal revisada. Persisten avisos de recursos retenidos al cerrar equipamiento y avisos de UID duplicados de sprites heredados al abrir el editor; no se atribuyen a esta entrega. Falta balance jugando, mando físico y arte definitivo de ataques; no se declara cerrada la fase 7.

Siguiente implementación: 2.7, visión mágica. Los encargos de troncos/ofrenda, acertijo de runas y demás ampliaciones de escenarios conservan sus pendientes.


## Ajustes de stun, QTE y audio — 24/11/2026

- Barra de stun porcentual en el HUD de aliados/enemigos, con estados Aturdido, Inmune y Derrotado.
- QTE: texto separado del anillo, base y tecla centradas, proporción del asset conservada y posición limitada a pantalla. Feedback de resultado centrado como conjunto.
- Bloqueo perfecto: 0 daño (±40 ms). Exitoso: reducción del 65 %, redondeando HP restantes al entero más cercano (mínimo 1). Fallo/anticipado: daño completo.
- Carpetas de audio renombradas a impactos_fisicos y acciones_rpg, licencias CC0 preservadas. Doce sonidos identificados e integrados en golpes, armas, Jarrito, bloqueos, inventario, cursor, recogida y cofre. Detalle en AUDIO_INTEGRACION.md. Los reproductores modificados usan SFX.
- Validación: qte_estado_test.gd (27 comprobaciones), fase26_test.gd (35), familias_armas_test.gd (23) y jarrito_combat_test.gd sin fallos. Captura del HUD grupal y QTE revisada en Compatibility. Importación de los doce sonidos verificada; falta revisión auditiva de mezcla y prueba con mando físico.

- Restaurado data/default_bus_layout.tres, ausente pese a estar configurado en project.godot. Canal SFX verificado para que el control de efectos tenga destino real.

## Visión mágica — fase 2.7, 24/11/2026

Base funcional integrada. Acercarse a la estela de entrada de World_Cave enseña visión; V o botón superior del mando revela las pistas configuradas dentro de 8 unidades. No funciona durante pausa, diálogo, transición o encuentro. Dos pistas colocadas, sin bloquear el camino principal ni ocultar el equipo ya disponible.

Habilidades → Analizar permite seleccionar un enemigo vivo y consultar su resistencia real al stun y consejo configurado. Consume un turno; cancelar la selección no lo consume. Jarrito y Coloso tienen IDs independientes. El resultado se conserva durante la sesión y puede releerse en la descripción de Analizar al reencontrar esa especie. Nueva partida borra habilidad y descubrimientos.

Validación: vision_test.gd, 14 comprobaciones sin fallos, incluyendo selección/cancelación/turno real, recarga de zona y reinicio. Captura Compatibility de la cueva revisada. Regresión fase26_test.gd sin fallos. Siguen pendientes pasaje/cofre secreto de fase 4, guardado en disco de 2.5C y prueba manual con mando. No se declara 2.7 completamente cerrada.

## Exterior de la cueva naturalizado — 24/11/2026

Reemplazados el bloque CSG y la abertura plana de BocaCueva por ExteriorCuevaNatural.tscn: contorno asimétrico, arco irregular, paredes interiores y oscuridad al fondo, con material fractured_rock triplanar iluminado por el escenario. Pedregal de distintas alturas y orientaciones en la base; sustituidos los muros rectos Muro2/Muro3 del acceso por rocas con colisión. Geometría guardada en escena, sin generación durante el juego; herramienta reproducible en tools/construir_exterior_cueva.gd.

Conservadas posición y configuración de Salida_Cueva y Llegada_DesdeCueva. Tres rayos de acceso libres de obstáculos y capturas desde cámara de sector y vista general revisadas en Compatibility.

## Fase 2.8 — Gestión de audio — 24/11/2026

- DirectorAudio limita sus efectos gestionados a 12 simultáneos, dos copias por clave y separación de 60 ms. Prioridades: adorno 0, interfaz/recogida 1, impactos 2 y QTE/jingles 3. En saturación solo desplaza un efecto de prioridad inferior. Alertas 3D de Jarritos conservan distancia/volumen y comparten una ventana de 400 ms para evitar el triple aviso.
- Integrados los reproductores de arena, battlers, inicio de encuentro, pausa y recogida. Los sonidos asociados a la arena se eliminan con ella; victoria se dirige al canal musical de combate. Otros efectos 3D existentes no se convierten en audio global.
- Canales Music, MusicWorld y MusicCombat. El deslizador musical controla menú, zonas, combate y victoria. El de efectos conserva su valor al regresar al menú. Ajustes durante la sesión; persistencia de opciones en disco no incluida.
- MusicaZona en casa, vecindad, pueblo, cueva y bosque: bucle, entrada gradual y volumen editable. Reutiliza MusicaMenu.mp3 como pista provisional a distintos niveles, NO cinco composiciones nuevas. El evento del árbol conserva Man_music.ogg.
- Al reservar un encuentro se pausan las pistas del mundo y se conserva su posición; al liberar por victoria, derrota, huida o cancelación se restaura su estado anterior. Referencias débiles impiden reactivar reproductores de mapas eliminados. Música nueva registrada durante combate permanece pausada hasta el cierre.
- Validación: audio_fase28_test.gd (17 comprobaciones, sin avisos de recursos al cierre tras limpiar playback) y encuentros_test.gd (34 comprobaciones, sin fallos; incluye huida real, cancelación, cambio de mundo, eliminación de arena y grupos). Importación/editor sin errores de script; permanecen los avisos anteriores de UID duplicados de sprites del padre.
- Pendiente: escuchar y ajustar mezcla en juego, elegir pistas específicas de cada entorno y completar revisión con mando. No se declara cerrada la fase 7 ni se presenta la música provisional como definitiva.

## Pulido solicitado — 24 de noviembre de 2026

- QTE: anillo y botón comparten centro óptico; se retiran instrucciones superpuestas. Se conserva el símbolo del botón y las calificaciones como feedback textual.
- Menú: nueva pestaña Equipo, con ranuras de arma/armadura, iconos, bonos y selección de objetos poseídos; permite equipar y retirar. Marco fijo de 960×600, escalado al viewport, descripción desplazable y cuadrícula de cuatro columnas.
- Pueblo: tres sectores de ambientación viva al oeste. Jardineras apartadas de puertas/cruce y escalas negativas corregidas. Retirados los tres Jarritos del encuentro triple del pueblo; el laboratorio de combate mantiene sus grupos de prueba.
- Chaleco: mayor tamaño, iluminación del escenario, color moderado y flotación reducida. Sigue pendiente su arte definitivo.
- Ruinas: material de suelo con repetición triplanar a escala uniforme y tono pétreo verdoso, sin estiramiento de la textura en plataformas grandes.
- Visión: pulso de filtro cian tenue y sonido al activar la habilidad en exploración y análisis de combate; el filtro desaparece en menos de un segundo.
- Validación ejecutada: pulido_interfaz_test 10 PASS, vision_test 14 PASS, equipamiento_test 14 PASS y qte_estado_test 27 PASS, sin fallos funcionales. Revisadas capturas del menú, QTE, pueblo, cueva y ruinas. Persisten avisos de recursos retenidos al terminar equipamiento_test y dos texturas al cerrar la prueba gráfica de interfaz; no se consideran cierre de la limpieza de fase 7. La mezcla de audio y el mando físico requieren revisión manual.

Estas correcciones no completan los encargos y acertijos pendientes de fases 2–6 ni la persistencia en disco de 2.5C.

## Ajustes de cofre, menú, oeste y timing — 24 de noviembre de 2026

- El chaleco de la cueva ahora se obtiene abriendo un cofre. Conserva la clave anterior de recogida, no duplica el objeto al volver al mapa y permite reintentar con inventario lleno.
- El oeste del pueblo recibe 27 elementos estáticos: ocho arbustos, seis grupos de hierba, cinco flores, cuatro rocas, dos bancas y dos jardineras. Distribuidos fuera del camino y accesos.
- Menú: retirado el resumen de arma/armadura bajo las pestañas; márgenes interiores mayores en los cuatro lados y distribución de inventario ajustada. Se mantiene el marco fijo. Capturas revisadas de Inventario, Estadísticas y Equipo.
- Aves: rutas en ambos sentidos con orientación calculada respecto a la cámara; dejan de deslizarse de espaldas.
- QTE: retirado el texto flotante «¡QTE!». Diana dorada fija y destello durante la ventana perfecta; los ataques de puño y armas usan ±40 ms para esta calificación visual, sin modificar sus bonos de daño. El bloqueo mantiene sus reglas de reducción de daño.
- Validación: prueba de interfaz/cofre 13 PASS; QTE 33 PASS; aves cuatro combinaciones de dirección/cámara verificadas. Capturas del oeste y del indicador perfecto revisadas. Persisten los dos avisos de texturas retenidas al salir de la prueba gráfica de interfaz y los UID duplicados ya registrados en assets de Erland.

## Ambientación sonora por zona — 24/11/2026

Integrada la carpeta sugAmbience mediante diez capas (nueve audios): fuego en planta baja, viento/aves en vecindad y pueblo, fuente localizada, aire/gotas en cueva, bosque y campanillas localizadas en ruinas. Control por SFX, fundidos cruzados, pausa durante encuentros y limpieza al cambiar mapas. Prueba ambiente_audio_test: 54 PASS, cero fallos. Detalle y archivos excluidos en AUDIO_INTEGRACION.md. Pendiente escucha subjetiva y ajuste fino; no cierra mezcla de fase 2.8/7.

## Sotobosque decorativo — 24/11/2026

Ampliada la decoración entre árboles de fondo en World, World_Town y World_ForestRuins: césped y flores bajas predominantes, rocas y nieve intercaladas, con grupos irregulares y alturas variables. Añadido wildflowers al generador; todos los elementos se apoyan mediante el borde visible del sprite. Se reutilizan los límites de bosque para no invadir caminos ni accesos y no se añaden colisiones. Distribución determinista. Prueba sotobosque_test verifica presencia de los cuatro tipos en los tres mapas y límites exteriores de World/Town; ejecución visual sin errores y captura del pueblo revisada. No se ha realizado perfilado de rendimiento integral tras aumentar la densidad.

## Fases 2–3: encargo de troncos — 24/11/2026

Implementado el encargo de Erland: conversación en casa, montón en el sector norte de World (frente a la casa, junto al camino), guardián solitario, recogida única y entrega al regresar. Erland cambia sus líneas según recibido/recogido/entregado. Los troncos se registran como estado de misión y no consumen espacio de inventario. Cuatro claves encargo.troncos.* sobreviven cambios de mapa y se limpian en Nueva partida; guardado en disco sigue pendiente en 2.5C.

Guardián específico con 10 HP y 3 ATQ, velocidad de persecución reducida. El contacto inicia combate; enseñanza separada antes del primer turno de Finn (Atacar y timing) y del primer turno enemigo (bloqueo y perfecto). Tutorial opcional del encuentro, sin texto adicional sobre el QTE. Huir, perder o cancelar no libera el botín. Derrota y recogida únicas; el resto de Jarritos conserva sus parámetros.

Validación ejecutada: troncos_test 11 PASS (transiciones de estado y señales de resultados, recogida, entrega, repetición y reinicio); encuentros_test 34 PASS, cero fallos. Ubicación revisada en captura. Pendiente jugar el recorrido completo con teclado y mando y ajustar balance; las pruebas de misión no sustituyen esa partida manual.

Siguiente bloque: encargo de ofrenda de la abuelita y desbloqueo de Barrida Torbellino al colocarla en la cueva (fases 3–4), seguido del pasaje secreto y acertijo de runas. Esta entrega no cierra toda la fase 3.

Incidencia identificada durante importación: assets/audio/sugAmbience/4.-cueva larga/sr/drip_loop1.wav no es PCM/IEEE float compatible con Godot. No está referenciado por las capas ambientales integradas; pendiente convertirlo si se quiere utilizar.
## Ajustes del recorrido y tutorial — 24/11/2026
- Erland advierte de un ruido entre la leña sin explicar las reglas del combate; indica el claro al final del sendero que rodea la roca grande.
- Troncos y guardián trasladados a ese claro. Eliminado el Jarrito independiente: queda un encuentro solitario.
- Ampliada la colisión de SwitchC_1_2 para cubrir los laterales del camino sin modificar los ángulos de cámara.
- Añadidas 34 decoraciones de hierba, flores y rocas a los bordes del sendero, dejando libre el paso.
- Banner del tutorial centrado debajo del HUD, con ancho limitado y salto de línea. Captura comprobada visualmente.
- Interacción de diálogo: menu_cursor.ogg a -10 dB en lugar de snd_mysterygo.wav; pendiente valorar su mezcla escuchándolo durante una partida.
- Validación: troncos_test.gd, 11 PASS y 0 fallos. revisar_recorrido.gd comprueba solapamiento físico del switch en tres posiciones laterales, selección de cámaras a ambos lados y guardián único; genera capturas del claro, sendero y tutorial. No sustituye el recorrido manual completo.

## Encargo, exploración e interfaz — 25/11/2026
- Troncos detrás del guardián respecto a la entrada del claro; retirada la explicación de combate al examinarlos.
- Guardián: detección a 5 m, abandono a 9 m; conserva persecución, regreso y encuentro solitario por contacto. Alerta de Jarritos aumentada de -6 a -3 dB.
- La salida World → pueblo requiere encargo.troncos.entregado. Intentar cruzar antes muestra el pensamiento de Finn; recoger los troncos no desbloquea la salida hasta entregarlos.
- Aviso Inventario con botón del Input Map, compatible con teclado/mando y oculto durante pausa, diálogos y encuentros.
- Quinta pestaña Habilidades: muestra Visión/Analizar y Barrida Torbellino únicamente tras aprenderlas; describe sus efectos y costes sin variar el tamaño del menú.
- Árboles junto al perímetro real de World y pueblo, sin ocupar el suelo transitable ni cambiar sus barreras. Pueblo: 80 árboles de borde, 20 en el cuadrante sureste.
- Farol cálido pequeño junto al cofre del chaleco en la cueva.
- Validación: encargo_mejoras_test.gd comprueba bloqueo antes de entrega, persecución real, volumen, habilidades vacías/aprendidas, farol y perímetro. troncos_test.gd: 11 PASS, 0 fallos. pensamiento_test.gd verifica entrada física en salida bloqueada y permanencia en World. Capturas revisadas de pensamiento, menú, cueva y sureste. Pendiente recorrido manual completo y ajuste auditivo de mezcla.
- Importación: persisten avisos previos de UID de sprites Erland y WAV drip_loop1.wav no PCM, ajenos a estos cambios; el WAV no se utiliza en las escenas.

### Pestaña Habilidades: lista y detalle — 25/11/2026
- Distribución en dos columnas: lista desplazable de habilidades aprendidas a la izquierda y descripción de la seleccionada a la derecha.
- Selección por clic o foco de teclado/mando, desplazamiento siguiendo el foco y conservación de la selección al volver a la pestaña.
- Paneles con márgenes interiores y dimensiones estables; descripción con scroll independiente para textos largos; estado vacío cuando no hay habilidades.
- Comprobado en Godot con habilidades vacías y dos aprendidas; captura revisada sin desbordamiento. Prueba encargo_mejoras_test.gd actualizada a la vista de lista/detalle y aprobada.


## Ofrenda de la abuelita — 25/11/2026
- La anciana entrega una ofrenda de misión una sola vez y señala el altar junto al primer farol, a la izquierda del cofre de la entrada de la cueva.
- Retirados el aumento repetible de ataque y el desbloqueo por cinco conversaciones de Npc_Util. Hablar repetidamente ya no concede Barrida Torbellino.
- La ofrenda se custodia mediante progreso, separada del inventario consumible: no ocupa capacidad, no puede venderse ni consumirse. Estados encargo.ofrenda.recibido, objeto_recibido, colocada y habilidad_desbloqueada.
- Colocar la ofrenda completa el encargo y concede barrida_vortice inmediatamente; explica su efecto y autodaño. Aparece en el menú Habilidades y en el siguiente combate sin volver al pueblo.
- Altar accesible sin visión ni habilidad; piedra texturada, farol y flores visibles tras la colocación. Diálogos cambian al volver a la anciana y repetir el altar no da recompensas.
- ofrenda_test.gd: 14 comprobaciones aprobadas, incluyendo acceso sin encargo, diálogo fallido, conversaciones repetidas, inventario con pila máxima, cambio de mapa, habilidad en arena, recompensa única y Nueva partida. Captura del altar revisada. No equivale a recorrido manual completo; persisten avisos de recursos retenidos al finalizar algunas pruebas headless.
- El progreso se conserva durante la sesión. Guardado completo en disco sigue pendiente de 2.5C.

## Orden vigente de la misión de la abuela — 25/11/2026
Esta revisión sustituye el desbloqueo inmediato y la ubicación de entrada descritos en la entrega anterior.
1. Hablar con la abuela y recibir la ofrenda desbloquea la entrada pueblo → cueva.
2. Vencer el encuentro doble de Jarritos (grupo guardias_ofrenda) situado antes del brasero, aproximadamente en la mitad del túnel.
3. Colocar la ofrenda en el brasero (x=43) registra la colocación, pero NO concede Barrida ni acceso al bosque.
4. Regresar y terminar la conversación con la abuela registra encargo.ofrenda.entregado, concede Barrida Torbellino una sola vez y desbloquea cueva → bosque.
- Retorno cueva → pueblo siempre disponible. Pensamientos específicos explican cada salida bloqueada.
- La derrota del grupo se conserva con encargo.ofrenda.guardias_derrotados; huida o derrota no habilitan la colocación.
- orden_ofrenda_test.gd (también ejecutable mediante ofrenda_test.gd) verifica requisitos, grupo de dos, victoria, colocación sin habilidad, regreso, recompensa única, recarga de cueva y reinicio. Comprobaciones aprobadas; captura del brasero revisada. Se observaron avisos de texturas GL retenidas al cerrar la prueba visual; queda pendiente partida manual completa.

## Presentación local y diálogos — 25/11/2026
- Abuela: consejos sobre claros, señales, luces y runas como agradecimiento; sin instrucciones de combate ni costes de HP. Se mantiene la recompensa mecánica de Barrida y el acceso al bosque tras entregar el encargo. Retirada también la mención explícita a combate del guardián de ruinas.
- CasaFinn.tscn: exterior independiente derivado de CasaPorche, fachada verde salvia, tejado rojo, porche y chimenea, alineado con la entrada existente. Los demás modelos no cambian.
- Bosque del pueblo: la franja vacía exterior entre el límite y el bosque distante se reduce de 9 a 2.5 m; relleno natural, incluido sureste, fuera del suelo jugable.
- Arenas: scripts/combat/entorno_arena.gd configura suelo, decoraciones y luz para bosque, cueva, ruinas, pueblo y casa. Cada raíz de zona define metadata/entorno_combate. EncuentroCombate ofrece entorno_arena (auto u override) y escenario_personalizado (PackedScene) para futuras zonas. El escenario personalizado se instancia bajo Escenario/EntornoLocal; los combatientes, HUD y cámara siguen en CombatArena.
- Revisadas capturas de cinco entornos y exterior de Finn; recorrido_fase1_test.gd sin fallos. Mezcla visual final y recorrido manual siguen siendo parte de fase 7.

### 2026-11-25 — Paleta de Finn y profundidad de arenas
- CasaFinn: fachada crema calida, madera de roble oscura en puertas y estructura; se conserva porche y tejado rojo.
- Cinco arenas enriquecidas con decoracion por entorno, geometria 3D con sombras y ambientacion animada: troncos/rocas en bosque, formaciones rocosas y hongos en cueva, porticos/muros en ruinas, cercas/bancos en pueblo, vigas/mesas en casa.
- Pasillos centrales de combate libres; distribucion reproducible con semilla fija.
- Validacion: entornos_preview.gd ejecutado, cinco PASS; inspeccion de capturas de cinco arenas y exterior de CasaFinn.

