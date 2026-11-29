# Distribución y rendimiento de Whispers of the North

## Ejecutar y exportar

La distribución de Windows x64 ocupa 280 422 900 bytes (267,4 MiB). Entrega juntos `WhispersOfTheNorth.exe` y `WhispersOfTheNorth.pck` desde `builds/windows/`. Abre el ejecutable para jugar.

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
