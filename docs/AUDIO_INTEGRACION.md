# Sonidos integrados de Kenney

Carpetas: impactos_fisicos y acciones_rpg. Licencias CC0 originales conservadas en License.txt de cada paquete.

| Paquete | Nombre original | Nombre actual |
| --- | --- | --- |
| impactos_fisicos | impactPunch_medium_000.ogg | golpe_puno.ogg |
| impactos_fisicos | impactPunch_heavy_000.ogg | golpe_pesado.ogg |
| impactos_fisicos | impactMetal_light_000.ogg | bloqueo_exitoso.ogg |
| impactos_fisicos | impactBell_heavy_000.ogg | bloqueo_perfecto.ogg |
| impactos_fisicos | impactPlate_heavy_000.ogg | jarrito_rotura.ogg |
| acciones_rpg | knifeSlice.ogg | corte_espada.ogg |
| acciones_rpg | metalPot1.ogg | jarrito_impacto.ogg |
| acciones_rpg | metalClick.ogg | menu_cursor.ogg |
| acciones_rpg | cloth1.ogg | inventario_abrir.ogg |
| acciones_rpg | cloth2.ogg | inventario_cerrar.ogg |
| acciones_rpg | handleCoins.ogg | recoger_objeto.ogg |
| acciones_rpg | creak1.ogg | cofre_abrir.ogg |

Integrados: golpes de Finn, ataques ligeros/colosales, impacto y derrota del Jarrito, bloqueo normal/perfecto, abrir/cerrar inventario, cursor y recogida. cofre_abrir suena al mostrar el cofre abierto; las demás variantes del paquete conservan su nombre original. Música y avisos narrativos conservados. Revisión auditiva manual de mezcla pendiente.

Restaurado data/default_bus_layout.tres con Master y SFX; verificado en ejecución. Efectos nuevos de combate, inventario, recogida y cofre respetan SFX.

## Fase 2.8 — Gestión de audio — 24/11/2026

- DirectorAudio limita sus efectos gestionados a 12 simultáneos, dos copias por clave y separación de 60 ms. Prioridades: adorno 0, interfaz/recogida 1, impactos 2 y QTE/jingles 3. En saturación solo desplaza un efecto de prioridad inferior. Alertas 3D de Jarritos conservan distancia/volumen y comparten una ventana de 400 ms para evitar el triple aviso.
- Integrados los reproductores de arena, battlers, inicio de encuentro, pausa y recogida. Los sonidos asociados a la arena se eliminan con ella; victoria se dirige al canal musical de combate. Otros efectos 3D existentes no se convierten en audio global.
- Canales Music, MusicWorld y MusicCombat. El deslizador musical controla menú, zonas, combate y victoria. El de efectos conserva su valor al regresar al menú. Ajustes durante la sesión; persistencia de opciones en disco no incluida.
- MusicaZona en casa, vecindad, pueblo, cueva y bosque: bucle, entrada gradual y volumen editable. Reutiliza MusicaMenu.mp3 como pista provisional a distintos niveles, NO cinco composiciones nuevas. El evento del árbol conserva Man_music.ogg.
- Al reservar un encuentro se pausan las pistas del mundo y se conserva su posición; al liberar por victoria, derrota, huida o cancelación se restaura su estado anterior. Referencias débiles impiden reactivar reproductores de mapas eliminados. Música nueva registrada durante combate permanece pausada hasta el cierre.
- Validación: audio_fase28_test.gd (17 comprobaciones, sin avisos de recursos al cierre tras limpiar playback) y encuentros_test.gd (34 comprobaciones, sin fallos; incluye huida real, cancelación, cambio de mundo, eliminación de arena y grupos). Importación/editor sin errores de script; permanecen los avisos anteriores de UID duplicados de sprites del padre.
- Pendiente: escuchar y ajustar mezcla en juego, elegir pistas específicas de cada entorno y completar revisión con mando. No se declara cerrada la fase 7 ni se presenta la música provisional como definitiva.

## Ambiente sugAmbience — 24/11/2026

Integradas diez capas con nueve archivos originales, sin renombrar ni borrar los demás candidatos:

| Zona | Sonidos | Volumen base |
| --- | --- | --- |
| Casa, planta baja | 387128__nooneisreal__the-fireplace-3.wav, localizado cerca del farol/comedor | -30 dB, radio 16 |
| Vecindad | forest_treewind3.wav; forest_dist_birds1.wav cada 9–19 s tras terminar | -26 / -25 dB |
| Pueblo | forest_treewind3.wav; forest_dist_birds2.wav cada 12–25 s; 457476__arnaud-coutancier__fountain-quiet-flow.wav localizado en la fuente | -30 / -29 / -18 dB, fuente radio 22 |
| Cueva | 553080__nox_sound__ambiance_atmosphere_cave_loop_stereo.ogg; distant_drip1.wav cada 4–11 s | -27 / -23 dB |
| Bosque y ruinas | 377002__atks__forest-birds-crow-wind.wav; 353501__inspectorj__ambience-wind-chimes-a.wav localizado en el claro sureste | -25 / -32 dB, campanillas radio 20 |

Implementación: ambiente_sonoro.gd, recursos exportados editables en cada escena. Dos reproductores por capa para fundidos cruzados de hasta 1.5 s; eventos intermitentes sin bucle. Canal Ambiente subordinado a SFX y controlado por el volumen de efectos existente. Atenuación respecto a Finn para evitar saltos al cambiar cámaras. Pausa/resume mediante CoordinadorEncuentros; pausa de menú heredada del árbol y liberación de audio al salir del mapa.

Fuera de la selección: pasos de madera/escalera (requieren sincronización de movimiento), FairyPop/aah (efectos puntuales), grabación FLAC del parque y otras capas redundantes. Se conserva todo el paquete original. Selección por organización, identificación de archivos y revisión técnica de duración/formato; escucha subjetiva y mezcla final en juego pendientes, no se afirma audición completa.

Validación ejecutada: ambiente_audio_test.gd, 54 comprobaciones aprobadas: carga de las cinco zonas, duración válida, bucles cruzados, eventos espaciados, pausa/restauración de combate, atenuación y limpieza. Los nueve audios seleccionados cargan correctamente. La importación general del paquete produjo además un aviso get_multiple_md5; no se reprodujo en la carga de los audios utilizados. Persisten los avisos previos de UID duplicados de Erland.

## Música de la demo · 27/11/2026

Música de [PeriTune](https://peritune.com/). El juego usa las versiones OGG en bucle. Las cinco zonas de exploración conservan sus capas ambientales y suspenden la música durante los encuentros.

| Escena o evento | Tema | Versión del archivo original |
| --- | --- | --- |
| Menú principal | Glistening Ripples | Original |
| Menú de pausa | Deep Frost Calling | Original |
| Casa de Finn y vecindad | Morning Snowfields | Loop |
| Pueblo | Sylblanc | Loop |
| Cueva | Rainwalk | Loop |
| Bosque y ruinas durante la exploración | Frozen Fjord | Original |
| Combates normales | Frosylva | Original |
| Coloso de las Ruinas, incluida la prueba de laboratorio | Ancient Gust | Loop |
| Desvío secreto del árbol | Glass Cradle | Instrumental loop |
