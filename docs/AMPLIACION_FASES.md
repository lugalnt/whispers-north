# Ampliación del plan de la demo — 19 de noviembre de 2026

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
| 2.7 — Visión mágica | Parcial: base funcional | Aprendizaje por interacción con la runa de la cueva, pistas y análisis de resistencia al stun implementados. Falta integrar pasaje/cofre secreto de fase 4 y validación final con mando. |
| 2.8 — Audio y música | Base funcional; mezcla pendiente | Límites/prioridades de SFX, alertas agrupadas, canales musicales, pistas editables por zona y restauración tras encuentros implementados. Faltan selección de pistas definitivas por entorno y revisión auditiva. Véase AUDIO_INTEGRACION.md. |
| 3 — Vecindad y pueblo | Encargos implementados; revisión pendiente | Troncos de Erland y ofrenda de la abuelita implementados. Falta recorrido manual completo con teclado y mando. |
| 4 — Cueva | Parcial | Ofrenda y Barrida Torbellino implementadas; chaleco colocado. Faltan Jarrito a distancia, pasaje/cofre secreto mediante visión y validación de botín con inventario lleno. |
| 5 — Bosque y ruinas | Parcial | Acertijo de la espada colosal: una runa por zona de ruinas, identificada por su cantidad de pilares, y orden de activación indicado junto a la espada. Además, Jarrito kamikaze, grupos mixtos, secretos y registro de derrotas requeridas. |
| 6 — Jefe y final | Parcial; base implementada | Puerta condicionada a todos los Jarritos requeridos, contador de faltantes, persistencia del requisito y adaptación del jefe a las nuevas reglas. Jefe, recompensa y final ya tienen flujo implementado. |
| 7 — Pulido y validación | Parcial | Balance para una demo de unos 20 minutos, revisión visual/auditiva, accesibilidad, partida completa cronometrada con teclado y mando y limpieza de avisos de recursos retenidos en pruebas. |

El arco fue eliminado por petición del usuario: no es un pendiente ni debe reintroducirse para cerrar equipamiento. La infraestructura genérica de distancia permanece sin arma disponible. El Jarrito a distancia de fase 4 es un enemigo distinto y sigue planificado.

Apoyo ya disponible: `scenes/combat/tests/LaboratorioCombate.tscn`, con catálogo automático de equipo y combates contra uno y tres Jarritos. Evidencia registrada: familias de armas 23 comprobaciones tras retirar el arco, catálogo 9, laboratorio 10 y equipamiento 14; son resultados previos, no una ejecución nueva.

**Siguiente trabajo recomendado:** continuar fase 4 con pasaje/cofre secreto mediante visión y Jarrito a distancia; después acertijo de fase 5 y persistencia completa de 2.5C antes de cerrar fase 6. La ofrenda de la abuelita (3–4) ya está implementada, pendiente de recorrido manual.

## Encargos y acertijo añadidos — 22 de noviembre de 2026

Alcance solicitado, pendiente de implementación. Esta actualización modifica la planificación, no el juego. La casa y los sistemas existentes conservan su avance; los siguientes objetivos amplían sus fases.

### Fases 2–3 — Troncos de Erland y primer combate

- En la casa, Erland pide a Finn unos troncos situados en el claro al final del sendero que rodea la roca grande (`World`). El diálogo señala claramente la dirección y activa el objetivo.
- Un único jarrón resguarda los troncos. Su encuentro funciona como introducción al combate: enseñar ataque y QTE de forma gradual, sin introducir grupos ni variantes avanzadas.
- Ganar permite recoger los troncos y llevárselos a Erland. Huir, cancelar o perder no completa el requisito. Recogerlos mediante una sola interacción, sin buscar piezas dispersas.
- Registrar encargo recibido, guardián derrotado, troncos recogidos y entrega completada. Erland adapta el diálogo a cada estado y no vuelve a pedir ni recibir la misma entrega.
- Cierre: completar casa → norte → combate → recogida → Erland; cambiar de mapa no pierde ni duplica el progreso. Ajustar dificultad para el equipo inicial.

### Fases 3–4 — Ofrenda de la abuelita y habilidad

- La abuelita del pueblo encarga a Finn colocar una ofrenda en la cueva y le entrega el objeto necesario una sola vez. Su diálogo identifica el lugar de colocación.
- En la cueva, un punto de ofrenda visible permite colocarla con la acción de interacción. El acceso a ese punto no requiere la habilidad que se va a desbloquear.
- Colocar la ofrenda permite volver con la abuela: completar esa conversación termina el encargo y desbloquea la habilidad que actualmente concede la abuelita (`barrida_vortice`, presentada por el NPC como Barrida Torbellino). No confundirla con la visión mágica de fase 2.7.
- Sustituir el desbloqueo por conversaciones repetidas por esta condición. Mostrar el nombre de la habilidad y una explicación breve al obtenerla; exigir volver al pueblo y hablar con la abuela para aprenderla y abrir el paso al bosque.
- Registrar encargo, ofrenda recibida, colocación y habilidad desbloqueada. La ofrenda es un objeto de misión que no se puede consumir o perder accidentalmente; la entrega y colocación no deben bloquearse por inventario lleno.
- Cierre: hablar sin colocar la ofrenda no concede la habilidad; colocarla registra el avance. La conversación posterior con la abuela concede la habilidad una sola vez y abre el bosque. Volver a hablar o interactuar no duplica recompensas.

### Fase 5 — Acertijo de la espada colosal

- Colocar un objeto interactivo (por ejemplo, una runa) en cada zona de ruinas. Cada zona tiene una cantidad distinta de pilares que identifica su runa.
- Los pilares que cuentan deben estar claramente agrupados junto a la runa y distinguirse de las columnas decorativas. La cámara permite contarlos sin ocultaciones.
- Junto a la espada colosal (el Mandoble de las Ruinas existente), mostrar la secuencia de cantidades que indica el orden de activación. Por ejemplo, si hubiera tres zonas con uno, dos y tres pilares, una pista `2 → 1 → 3` pediría activar primero la runa de dos pilares, después la de uno y finalmente la de tres. Es solo un ejemplo: cantidad de zonas y secuencia definitiva se fijarán al colocar los objetos.
- El jugador consulta la pista y recorre las ruinas activando sus runas en ese orden. La pista no significa activar cada runa tantas veces como pilares tenga.
- Completar la secuencia libera la espada; antes no se puede recoger. Mantener su recompensa única y comportamiento de equipamiento existentes tras resolver el acertijo.
- Propuesta de facilidad: conservar la pista consultada en el objetivo, iluminar cada acierto y mostrar avance. Sin temporizador, consumo ni daño por error; una activación incorrecta reinicia solo la secuencia y permite reintentar. Interactuar con una runa ya acertada solo informa su estado.
- Cierre: verificar secuencia correcta e incorrecta, repetición de interacciones, recogida única, cambio de zona y Nueva partida. Todas las runas y la pista deben ser accesibles antes de obtener la espada y antes del jefe.

### Dependencias y validación transversal

- Fase 2.5C: persistir los encargos, derrota del guardián, objetos de misión, habilidad, progreso de runas, acertijo resuelto y espada reclamada; Nueva partida restablece todo. Mantener coherencia entre la secuencia registrada y las runas iluminadas.
- Fase 7: probar el recorrido con teclado y mando, claridad del norte, ubicación de la ofrenda, conteo de pilares, lectura de la pista y dificultad del primer combate.
- El acertijo condiciona la obtención de la espada. Esta adición no cambia por sí sola el requisito de todos los Jarritos que sigue documentado en fase 6; sustituir ese requisito por la espada fue una recomendación anterior, no una modificación incluida en esta petición.

## Retirada del arco — 22 de noviembre de 2026

Arco de cazador eliminado del catálogo, su icono y el botín del bosque por petición del usuario. El laboratorio ofrece espada, hacha y mandoble, además del chaleco. Las menciones anteriores al arco son historial de desarrollo y no describen el contenido vigente. La infraestructura genérica de armas a distancia queda sin ningún objeto disponible. Reiniciar la ejecución del juego para descartar recursos que ya estuvieran cargados en memoria.

Planificación de las ampliaciones. 2.5B está implementada; 2.5D es funcional con pulido pendiente; 2.6 tiene ataques por familia y texturas QTE integrados. El resumen vigente distingue lo implementado de los trabajos pendientes. Complementa el estado de AVANCE_DEMO.md y conserva la numeración de escenarios. Las fases nuevas se intercalan por dependencia.

## Base existente y ampliaciones de fases implementadas

La fase 0 está completada; 1, 2 y 2.5A están implementadas con revisiones pendientes. Las fases 3–7 son parciales; el jefe y final base de 6 ya están implementados, pero falta su nuevo requisito de acceso. No se reabren como si su trabajo anterior hubiera desaparecido.

| Base implementada | Propuesta relacionada | Tratamiento |
| --- | --- | --- |
| Fase 1: recorrido y estado entre mapas | Recordar jarrones derrotados y secretos descubiertos para acceder al jefe | Ampliación de progresión en 5–6; guardado en disco en 2.5C. Ya se recuerdan derrotas de Jarritos entre mapas en memoria. |
| Fase 2: casa, diario y tutorial | Explicar equipamiento, visión y nuevos controles | Añadir enseñanza donde se desbloquee cada sistema; actualizar la casa solo si se entrega allí. No cargar el diario inicial con todas las mecánicas. |
| Fase 2.5A: inventario de exploración | Equipar armas y armaduras | 2.5D funcional: espada, hacha, mandoble y chaleco ya son equipables con bonos efectivos. Conservar consumo y cantidades existentes. |
| Base de combate ya integrada, sin fase independiente original | QTE de ataque y velocidad para determinar quién actúa primero | Ya existen en AccionGolpe y CombatArena. Ampliar y validar en 2.6; no contarlos como desarrollo desde cero ni como fase 3 completada. |
| Base defensiva existente | QTE para bloquear | AccionEmbestida ya permite esquivar con timing; bloqueo con reducción de daño es una ampliación, no el mismo comportamiento. Ubicar en 2.6. |
| Audio existente en casa, interfaz y encuentros | Evitar superposición y añadir música ambiental | Integración transversal en 2.8 y revisión auditiva en 7. |

## Asignación completa

| Fase | Trabajo asignado | Criterio para cerrar el alcance nuevo |
| --- | --- | --- |
| 2 — Casa y tutorial (base implementada; ampliación pendiente) | Erland encarga los troncos del claro y recibe la entrega tras el encuentro tutorial de fase 3. | Diálogos por estado y entrega única; el encargo se conserva entre mapas. |
| 2.5B — Objetos en combate (implementada; revisión manual con mando pendiente) | Menú Objetos paginado, selección de aliado vivo, cancelación sin gasto y consumo de una unidad y un turno al curar. No consume con vida llena ni permite resucitar con comida. | Cancelar no gasta objetos; confirmar consume una unidad y el turno correspondiente. |
| 2.5C — Organización y persistencia (existente, parcial) | Ampliar el futuro guardado completo a equipo, encargos de troncos/ofrenda, habilidad, secuencia de runas, descubrimientos y derrotas necesarias para el jefe. | Cargar restaura estado consistente; Nueva partida lo reinicia; los IDs sobreviven a cambios de escena. |
| **2.5D — Equipamiento (parcial)** | Inventario con ranuras de arma y armadura, equipar/desequipar, comparación de atributos y catálogo activo de armas ligeras y colosales y armadura. Arco retirado del alcance jugable. | El equipo modifica las estadísticas efectivas en exploración y combate sin acumular bonos al reequipar. Un objeto equipado no puede desaparecer dejando una referencia inválida. |
| **2.6 — Combate ampliado (parcial)** | QTE de ataque y bloqueo; acumulación de stun; funcionamiento de las familias de armas disponibles; iniciativa por velocidad; probabilidad de críticos y de huida. | El ciclo de turnos contempla fallo de huida, stun y muerte durante una secuencia; señales y ventanas de QTE son legibles con teclado y mando. |
| **2.7 — Visión mágica (nueva)** | Sistema común para revelar debilidades enemigas, pistas y entradas de pasajes secretos; información descubierta y feedback visual. | Solo revela contenido configurado, recuerda descubrimientos y no vuelve inaccesible la ruta obligatoria antes del desbloqueo. |
| **2.8 — Audio y música (nueva)** | Control de sonidos simultáneos, prioridades y repetición; música ambiental por zona y cambios a combate/victoria. | Sin música duplicada ni alertas apiladas del trío; transiciones y regreso del combate restauran el ambiente correcto. |
| 3 — Vecindad y pueblo (existente, parcial) | Encargo de troncos en el claro con jarrón tutorial y encargo de ofrenda de la abuelita (detalle arriba). Más NPCs con función narrativa o práctica; enseñar equipo, QTE y visión; conservar la recompensa única y pendientes narrativos actuales. | Cada nuevo NPC tiene diálogo, función y estado de repetición definidos. Primeros combates enseñan reglas de manera gradual. |
| 4 — Cueva (existente, parcial) | Colocar la ofrenda para desbloquear la habilidad de la abuelita (detalle arriba). Introducir el **jarrón a distancia**; primera pista/pasaje y cofre oculto mediante visión; botín relacionado con equipo. | Proyectil con anticipación y defensa legibles; secreto accesible tras aprender visión y recompensa conservada con inventario lleno. |
| 5 — Bosque y ruinas (existente, parcial) | Acertijo de runas identificadas por pilares, con secuencia junto a la espada colosal (detalle arriba). Introducir el **jarrón kamikaze**, encuentros mixtos, secretos y tesoros; registrar todos los jarrones requeridos y preparar el acceso al jefe. | Explosión anticipada, interacción con stun definida y registro único de derrotas; todos los jarrones requeridos son alcanzables antes del jefe. |
| 6 — Jefe y final (existente, parcial; base implementada) | Exigir derrotar a **todos los jarrones enemigos de la demo** para abrir el acceso; mensaje/contador de faltantes; jefe que use las reglas nuevas, objeto y final previstos. | No abre por huir ni cancelar; abre al completar el conjunto requerido; no exige enemigos detrás de la puerta ni se vuelve a bloquear al recargar. |
| 7 — Pulido (existente, parcial) | Balance conjunto de armas, QTE, stun, críticos y huida; revisión auditiva, mezcla, accesibilidad de señales, NPCs y recorrido completo. | Partida completa con teclado y mando, sin bloqueos de progresión y con una razón útil para elegir cada familia de armas. |

## Reglas de diseño recomendadas

Estas decisiones concretan el plan para su futura implementación; los valores numéricos se fijarán durante balance.

- **Velocidad e iniciativa:** conservar el orden descendente por velocidad que ya existe. Hacer explícito el desempate; el comparador actual solo compara velocidad, aunque un comentario promete prioridad aliada. Separar iniciativa de cantidad de impactos: actuar primero no equivale automáticamente a tener más turnos.
- **Ligeras:** varios impactos por acción, menos daño y stun por impacto. Así atacan más veces sin rehacer inicialmente todo el calendario de turnos. Limitar el stun total de la secuencia para que no supere accidentalmente al arma colosal.
- **Colosales:** un golpe más fuerte y mayor acumulación de stun, con preparación/recuperación más larga. Si se desea además reducir turnos, introducir un coste de recuperación explícito; una animación lenta por sí sola no reduce la frecuencia de turnos.
- **A distancia (referencia histórica; sin arma jugable tras retirar el arco):** alto daño al acertar y QTE de puntería con ventana más exigente. Recomiendo que la dificultad dependa de la ejecución del QTE, sin sumar de inicio otra tirada oculta que convierta un acierto preciso en fallo. Explicar el resultado del fallo al jugador.
- **Bloqueo:** timing correcto reduce daño; fallo recibe el daño previsto. Definir si el esquive actual se conserva para ataques específicos. Evitar pedir dos QTE defensivos para un mismo impacto.
- **Stun:** medidor separado de HP, umbral por enemigo, duración visible y reinicio tras recuperación. Propuesta inicial: perder una acción y tener protección breve contra encadenamiento. Definir resistencias del jefe y si el stun cancela la carga del kamikaze.
- **Críticos:** tirada explícita por impacto válido, con probabilidad y multiplicador configurables. Distinguir crítico aleatorio de bonificación por QTE perfecto; balancear su combinación y el mayor número de tiradas de las armas ligeras.
- **Huida:** probabilidad visible que puede depender de velocidad relativa; el fallo consume el turno y continúa el combate. El flujo actual devuelve el control como si la batalla hubiera terminado tras intentar huir: debe adaptarse antes de introducir fallos. Recomiendo incrementar la probabilidad tras fallos consecutivos. Si el jefe prohíbe huir, indicarlo antes de gastar una acción.
- **Visión:** infraestructura única con usos distintos. En exploración revela pistas y accesos; en combate revela vulnerabilidades configuradas por enemigo. Recomiendo que analizar consuma una acción y registre el resultado; no hace falta añadir un sistema elemental completo para empezar con vulnerabilidades a tipos de arma o stun.
- **Kamikaze:** carga visible, oportunidad de interrumpir y resolución clara de la autodestrucción. Propuesta: cuenta como derrotado si se autodestruye y el jugador gana el encuentro; derrota del jugador, cancelación o huida no acreditan el encuentro. Nunca reaparece infinitamente como requisito del jefe.
- **Todos los jarrones:** se interpreta como enemigos Jarrito, no recipientes decorativos o de botín. Mantener un conjunto explícito de IDs únicos por zona, incluyendo nuevas variantes; no contar nodos presentes solo en el mapa cargado. Mostrar progreso por zona para evitar una búsqueda ciega del último enemigo.
- **Audio:** limitar copias simultáneas del mismo efecto, agrupar alertas cercanas y priorizar impactos/QTE sobre adornos. Permitir música, ambiente y efectos compatibles a la vez; evitar la superposición molesta no exige silenciar todo salvo un sonido. Detener o fundir pistas al cambiar de estado y reducir música durante diálogos si mejora su lectura.

## Orden recomendado

Implementar 2.7 → 2.8 → completar 3 → 4 → 5 → cerrar 6 → 7. Conservar 2.5B y el equipo funcional de 2.5D; llevar su revisión artística, balance y mando al pulido.

Integrar 2.5C una vez definidos equipo, descubrimientos y derrotas, antes de cerrar 6. Adelantar el control de alertas duplicadas de 2.8 si dificulta probar combates. No esperar a 7 para crear los sistemas de audio: esa fase debe revisarlos y equilibrarlos.

## Bibliotecas de audio gratuitas

Fuentes oficiales consultadas el 19 de noviembre de 2026. Selección por uso previsto; las pistas concretas aún deben escucharse dentro del juego.

| Fuente | Uso recomendado | Condiciones principales |
| --- | --- | --- |
| [Kenney RPG Audio](https://kenney.nl/assets/rpg-audio) y [Impact Sounds](https://kenney.nl/assets/impact-sounds) | Pasos, armas, golpes e impactos; primera opción para prototipar el combate. | Packs gratuitos CC0; atribución no obligatoria según [Kenney](https://kenney.nl/support). |
| [Sonniss GameAudioGDC](https://gdc.sonniss.com/gdc-game-audio-bundle/) | Buscar ambiente, foley y efectos para cueva, bosque y criaturas. | Bundle gratuito; permite uso comercial y modificación sin atribución, integrado en proyectos. No redistribuir la biblioteca de sonidos sueltos; [licencia](https://sonniss.com/gdc-bundle-license/). |
| [Freesound](https://freesound.org/) | Buscar viento, madera, cerámica, agua y ambientes específicos. | Licencia por archivo: preferir CC0 o CC BY con crédito; evitar CC BY-NC si el juego será comercial. Consultar la [guía oficial](https://freesound.org/help/faq/). |
| [Incompetech](https://incompetech.com/music/royalty-free/collections.html) | Buscar música de misterio, exploración y ambiente para pueblo/cueva/bosque. | Opción Creative Commons gratuita con crédito; la opción sin atribución es de pago. Usar el texto generado en [licencias](https://apps.incompetech.com/music/royalty-free/licenses/). |

Selección inicial recomendada: Kenney para efectos de combate/interfaz, Freesound para ambiente nórdico específico e Incompetech para música provisional. Guardar junto a cada recurso su fuente, autor, licencia y texto de crédito; los sonidos de Sonniss requieren atención especial antes de incluir archivos fuente en un repositorio público.

## Historial de entregas

Las siguientes entradas describen cada entrega en su fecha; sus pendientes y cifras no sustituyen el resumen vigente.

## Implementación de 2.5D — 19 de noviembre de 2026

- Ranuras lógicas de arma y armadura, equipar/desequipar desde el inventario, resumen de equipo y comparación ATQ/DEF/VEL. La espada corta aporta +2 ATQ; hacha +3 ATQ/-1 VEL; mandoble +4 ATQ/-2 VEL. Valores iniciales sujetos a balance.
- Estadísticas base separadas de los bonos: cambiar equipo, subir nivel y recibir mejoras permanentes no acumula bonos. Retirar la última unidad desequipa automáticamente. Cambio bloqueado durante encuentros; Nueva partida limpia equipo.
- El mandoble del pedestal se equipa automáticamente y ya no concede además +4 permanentes. El combate recibe los atributos efectivos actuales.
- Categorías ligera/colosal/distancia declaradas en InventoryItem. **Pendiente para cerrar 2.5D:** recursos jugables de armadura y arma a distancia, sus iconos y colocación como botín. La ranura de armadura está validada con un recurso de prueba, no se ha añadido una armadura invisible al botín. Los comportamientos especiales de cada familia pertenecen a 2.6 y aún no están implementados.
- Sin guardado en disco nuevo: el equipo se conserva en GameState durante la sesión. Persistencia completa corresponde a 2.5C.

## Catálogo y botín de 2.5D — 21 de noviembre de 2026

- Añadidos `arco_cazador` (+3 ATQ, familia DISTANCIA) y `chaleco_cuero` (+2 DEF, ranura ARMADURA), máximo una unidad de cada uno. Iconos SVG provisionales propios en `assets/sprites/items/equipment_prototype/`; sustitución artística definitiva pendiente.
- Chaleco recogible en la cueva, posición (16, 0.45, 1.5). Arco al entrar al bosque, posición (13, 0.45, 61). IDs estables `botin.chaleco_cuero` y `botin.arco_cazador`.
- ItemPickup permite `id_progreso` opcional y recuerda cantidad restante en memoria. Inventario lleno no reclama el botín; regresar no lo duplica; Nueva partida lo restaura. Los drops sin ID mantienen su comportamiento.
- Laboratorio descubre ahora cuatro armas y una armadura sin listas manuales. El arco aún usa la acción de ataque existente: proyectil, QTE específico y diferencias entre familias corresponden a 2.6; no se presentan como implementados.
- Validación: 9 comprobaciones de catálogo/recogida, 20 de inventario y 10 del laboratorio sin fallos. Catálogo visible revisado; colocación final en los escenarios e iconos pendientes de revisión artística. Persistencia en disco sigue pendiente de 2.5C.

## Primera implementación de 2.6 — 21 de noviembre de 2026

- Atacar adopta la familia del arma equipada al iniciar el encuentro. Sin arma conserva AccionGolpe; las habilidades desbloqueadas siguen separadas.
- Ligera: dos cortes, dos ventanas de timing, un solo turno. Cada impacto usa 45 % del daño base (mínimo 1) y +1 al acertar.
- Colosal: un impacto con preparación de 0.9 s, daño base ×1.4 y +2 al acertar. No consume turnos adicionales; el coste de velocidad ya procede del equipo.
- Distancia: Finn permanece en su sitio, apunta y lanza un proyectil visible hacia el enemigo elegido. Preparación 0.7 s y ventana de 0.09 s antes / 0.04 s después; daño ×1.2 y +3 al acertar. Fallar el timing pierde el bono, no hay tirada oculta de precisión.
- Presentación provisional del arma con su icono y flecha geométrica; Finn conserva el sprite 32×32. La muerte durante el primer corte interrumpe la secuencia restante.
- Prueba `familias_armas_test.gd`: 36 comprobaciones, tres familias en encuentros individual/grupal, QTE fallado/acertado, posición final, proyectil sin desplazamiento y muerte a mitad de secuencia. Captura del disparo revisada. Equipamiento 14 y consumibles 22 comprobaciones adicionales sin fallos. Aviso de recursos retenidos al salir en prueba de equipamiento pendiente de limpieza.
- 2.6 sigue parcial: faltan bloqueo defensivo, stun con inmunidad, críticos aleatorios, huida probabilística y desempate explícito de iniciativa. Balance y animaciones definitivas pendientes.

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



## Visión mágica — 24/11/2026

Entrega 2.7: visión en exploración y Analizar en combate. La runa de entrada de la cueva enseña visión; dos pistas configuradas, registro durante la sesión y reinicio en Nueva partida. Los pasajes secretos y su cofre quedan para la ampliación física de fase 4; no se bloquea la ruta principal. No añade multiplicadores elementales: informa resistencia real al stun y consejo de ataque configurado.

Validación de esta entrega: vision_test.gd (14 comprobaciones), aprendizaje, alcance, bloqueo durante interacción, recarga de zona, selección/cancelación y consumo de turno real, Nueva partida. Captura de la cueva revisada en Compatibility. Regresión de combate fase26_test.gd sin fallos. Guardado en disco sigue en 2.5C; pasaje/cofre secreto en 4 y mando físico en 7.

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

## Fases 2–3: encargo de troncos — 24/11/2026

Implementado el encargo de Erland: conversación en casa, montón en el sector norte de World (frente a la casa, junto al camino), guardián solitario, recogida única y entrega al regresar. Erland cambia sus líneas según recibido/recogido/entregado. Los troncos se registran como estado de misión y no consumen espacio de inventario. Cuatro claves encargo.troncos.* sobreviven cambios de mapa y se limpian en Nueva partida; guardado en disco sigue pendiente en 2.5C.

Guardián específico con 10 HP y 3 ATQ, velocidad de persecución reducida. El contacto inicia combate; enseñanza separada antes del primer turno de Finn (Atacar y timing) y del primer turno enemigo (bloqueo y perfecto). Tutorial opcional del encuentro, sin texto adicional sobre el QTE. Huir, perder o cancelar no libera el botín. Derrota y recogida únicas; el resto de Jarritos conserva sus parámetros.

Validación ejecutada: troncos_test 11 PASS (transiciones de estado y señales de resultados, recogida, entrega, repetición y reinicio); encuentros_test 34 PASS, cero fallos. Ubicación revisada en captura. Pendiente jugar el recorrido completo con teclado y mando y ajustar balance; las pruebas de misión no sustituyen esa partida manual.

Siguiente bloque: encargo de ofrenda de la abuelita y desbloqueo de Barrida Torbellino al colocarla en la cueva (fases 3–4), seguido del pasaje secreto y acertijo de runas. Esta entrega no cierra toda la fase 3.

Incidencia identificada durante importación: assets/audio/sugAmbience/4.-cueva larga/sr/drip_loop1.wav no es PCM/IEEE float compatible con Godot. No está referenciado por las capas ambientales integradas; pendiente convertirlo si se quiere utilizar.

### Ajustes del encargo y presentación — 25/11/2026
El acceso al pueblo requiere entregar los troncos a Erland. La salida recuerda el encargo mediante un pensamiento de Finn. El guardián persigue en un radio de 5 m y regresa al perder al jugador; los troncos quedan detrás de él. Menú ampliado con habilidades aprendidas y sus descripciones, y exploración con aviso del botón de inventario. Validación y límites de revisión registrados en AVANCE_DEMO.md.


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

