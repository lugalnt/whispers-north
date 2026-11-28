# Balance de combate — 26/11/2026

## Objetivo

El primer Jarrito permite aprender los bloqueos sin perder toda la vida por uno o dos fallos. El Coloso es el encuentro más resistente y tiene una secuencia que se puede aprender. El equipo, los consumibles y el timing siguen ofreciendo ventajas.

## Coloso integrado

Historia y Laboratorio de Combate usan `BossRuinasBattler.tscn`, con las cuatro acciones configurables desde el Inspector. Su patrón por instancia es **puñetazo → pisotón → descarga → aplastamiento**, y vuelve a empezar. Aturdirlo omite una acción de combate sin saltarse un paso del patrón. La escena mantiene 12 puntos de resistencia al aturdimiento: cuatro golpes pesados, con un turno de inmunidad posterior al stun.

| Acción | Clip | Contacto/emisión desde inicio del clip | Defensa | Poder |
| --- | --- | --- | --- | --- |
| Puñetazo de Piedra | `attack_punch` | 0.54 s | Bloqueo individual | 0 |
| Pisotón Sísmico | `attack_stomp` | 0.70 s | Un esquive protege al grupo vivo | 1 |
| Descarga Rúnica | `attack_rune` | Emite a 0.72 s; llega a 1.12 s | Bloquear al llegar el proyectil | 1 |
| Aplastamiento Rúnico | `attack` | 0.66 s; precedido por el clip `charge` | Esquive individual | 3 |

Cada acción avisa antes de animarse. El pisotón genera una onda y la descarga un cristal en vuelo; sus nodos se liberan al finalizar. Puñetazo/descarga permiten bloquear desde 0.22 s antes hasta 0.07 s después del contacto, con bloqueo perfecto dentro de ±0.045 s. Pisotón/aplastamiento permiten esquivar desde 0.24 s antes hasta 0.07 s después. Un bloqueo normal conserva el 35 % del daño, redondeado y con mínimo 1; perfecto o esquive acertado evitan todo el daño. El QTE nunca aplica daño antes del contacto; si no se pulsa, espera a cerrar el margen tardío.

La IA de la arena respeta el tipo de objetivo de la acción y el bando del atacante. Los ataques de área alcanzan todos los rivales vivos. El Coloso conserva su último cuadro de derrota y rechaza nuevos ataques después de caer.

## Estadísticas

| Enemigo | HP antes → ahora | Ataque antes → ahora | Poder de acción |
| --- | --- | --- | --- |
| Jarrito básico / Pot de compatibilidad | 24 → 10 | 10 → 3 | 1 |
| Guardián Jarrito | 10 → 10 | 3 → 3 | 1 |
| Escupidor | 18 → 12 | 5 → 4 | 1 |
| Kamikaze | 16 → 10 | 8 → 6 | 1 |
| Coloso | 40 → 48 | 4 → 5 | 0–3 según ataque |

Estos enemigos tienen probabilidad de crítico 0: sus avisos y movimientos determinan el peligro, sin picos aleatorios. La probabilidad de crítico del jugador y la fórmula compartida se conservan. El Kamikaze mantiene su turno de preparación y autodestrucción.

Las armas colosales pasan de `redondear(base × 1.4) + 2 por QTE` a `redondear(base × 1.2) + 1 por QTE`. Mantienen sus 3 puntos de stun y el bonus de ataque del objeto. La espada conserva dos golpes y hasta 2 puntos de stun. El hacha ofrece más daño y stun, pero reduce la velocidad; el mandoble sigue siendo la mejora de las ruinas.

## Verificación

- `tests/coloso_assets_test.gd`: atlas de 72 cuadros, tiempos y recursos.
- `tests/coloso_combate_test.gd`: 113 comprobaciones con acciones y QTE reales: fallo, pulsación anticipada, defensa normal y perfecta; alcance de área, patrón de IA, aliados caídos, vuelta a base, efectos temporales y derrota.
- `tests/balance_combate_test.gd`: progresión inicial y simulación determinista con recursos reales.
- Regresiones: `jarrito_combat_test.gd`, `familias_armas_test.gd`, `fase26_test.gd` y `laboratorio_combate_test.gd`.

La simulación usa Finn de nivel 2 con chaleco, todos los QTE ofensivos acertados y dos defensas normales de cada tres; no incluye críticos, curas ni stun. Resultado contra el Coloso: espada **8 turnos / 5 HP restantes**, hacha **6 / 8 HP**, mandoble **5 / 9 HP**. Es una referencia reproducible de balance, no una medición de dificultad con jugadores. No se ha recorrido la campaña completa en esta revisión.

Ejecutar desde la raíz del repositorio:

```powershell
godot --headless --path . --script tests/coloso_combate_test.gd
godot --headless --path . --script tests/balance_combate_test.gd
```
