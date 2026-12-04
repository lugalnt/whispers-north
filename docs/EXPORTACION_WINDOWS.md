# Distribución y rendimiento de Whispers of the North

## Nueva compilación · 30 de noviembre de 2026

Release Windows x64 en `builds/windows-2026-11-30/WhispersOfTheNorth.exe`, con su `.pck` en la misma carpeta. Distribución ZIP: `builds/WhispersOfTheNorth-Windows-2026-11-30.zip`. Conservada la compilación anterior en `builds/windows/`.

Incluye los cambios actuales del proyecto y los indicadores QTE de PlayStation. Se añadieron explícitamente sus 22 SVG y el resolver de símbolos al preset, ya que se cargan por nombre. Comprobados los 459 recursos seleccionados desde el PCK: cero recursos ausentes o inválidos. Arranque real del ejecutable con Vulkan/Forward+ y salida automática tras 180 cuadros: código 0, sin errores de ejecución. No sustituye una partida completa ni la prueba con mando físico.

La importación del editor conserva avisos previos de UIDs de Erland y un WAV sin integrar (`drip_loop1.wav`), además del aviso de guardado seguro; ninguno impidió exportar ni cargar los recursos seleccionados. Los registros quedan junto a la compilación, fuera del ZIP.

## Ejecutar y exportar

La distribución del 30/11/2026 ocupa 280 610 700 bytes (267,6 MiB), sin contar el archivo de instrucciones. Entrega juntos `WhispersOfTheNorth.exe` y `WhispersOfTheNorth.pck`. Abre el ejecutable para jugar.

Para reconstruirla, instala las plantillas de exportación de Godot 4.7.2 estable y ejecuta estos comandos en PowerShell desde la raíz del proyecto, con Godot en el PATH.

```powershell
New-Item -ItemType Directory -Force builds/windows | Out-Null
godot --headless --export-release "Windows x64" builds/windows/WhispersOfTheNorth.exe
```

El preset selecciona los recursos de la aventura, sus dependencias, el catálogo de objetos y los archivos de créditos configurados. Cuando se incorpore un recurso que se carga por nombre en tiempo de ejecución, inclúyelo en el preset. El claro opcional del árbol forma parte de la historia aunque su escena esté bajo `scenes/world/Tests/`.

## Guardar y continuar

Durante la exploración abre **Pausa → Sistema → Guardar partida**. Espera a que el botón indique **Partida guardada**. En el menú principal, **Continuar** recupera la zona, posición, cámara, compañero, nivel, salud, experiencia, atributos, equipo, inventario, habilidades y progreso de misiones. **Nueva partida** conserva el guardado anterior hasta guardar de nuevo.

En Windows, las dos copias alternas están en `%APPDATA%/Godot/app_userdata/Whispers of the North/`, con los nombres `finn_1.save` y `finn_2.save`. El juego verifica la escritura antes de sustituir una copia. Si la más reciente está dañada, recupera la anterior.

## Pruebas de mando y del paquete

Se enviaron eventos de mando con identificador 2 al sistema de entrada de Godot. Se verificaron movimiento con palanca, navegación por cruceta, pausa, cambio de pestaña con RB, guardado, continuación después de reiniciar, cancelación con B, visión con Y y ataque perfecto con A. Las letras corresponden al esquema Xbox. La prueba física de conexión, etiquetas del dispositivo y comodidad durante la demo completa queda pendiente.

El paquete cargó los 433 recursos seleccionados. Se comprobó la carga de la introducción, el claro opcional y las ruinas, y se restauraron el progreso de las estelas, el compañero y el estado del botín. La build excluye el laboratorio, los scripts de pruebas y los sonidos sin integrar.

## Rendimiento medido

Equipo de prueba con Windows 11 Home x64, Core i7-11800H y 16 GB de RAM. Se ejecutó la versión de distribución con Forward+ y Vulkan, en ventana, con VSync desactivado. Cada escena se inició en un proceso independiente durante 14 segundos, incluyendo la carga. La tabla muestra el rango de las muestras de FPS por segundo disponibles desde la cámara inicial. La arena se midió desde su escena de combate independiente.

| Escena | Intel UHD a 1280 × 720 | RTX 3060 Laptop de 6 GB a 1920 × 1080 |
| --- | ---: | ---: |
| Casa | 37–40 FPS | 437–445 FPS |
| Vecindad | 53–58 FPS | 68–76 FPS |
| Pueblo | 43–50 FPS | 73–86 FPS |
| Cueva | 62–71 FPS | 432–501 FPS |
| Bosque y ruinas | 42–46 FPS | 51–55 FPS |
| Arena | 52–61 FPS | 556–678 FPS |

El máximo de memoria residente del proceso fue de 1 444 MiB con la integrada y de 1 102 MiB con la dedicada. La casa en Intel tuvo dos muestras tras el arranque. Las dos configuraciones superaron 30 FPS en las vistas medidas. El bosque en la RTX quedó por debajo de 60 FPS a 1080p. Los mínimos de CPU, RAM total y versión de Windows siguen sin establecerse mediante pruebas en otros equipos.
