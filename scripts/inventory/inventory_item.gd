class_name InventoryItem
extends Resource

## Definición de un ítem para el inventario del juego (estilo Open RPG / Paper Mario).
## Permite crear recursos independientes .tres en data/items/ configurables desde el editor.

enum Categoria {
	OBJETO,
	CONSUMIBLE,
	CLAVE
}

@export var id: String = "item"
@export var nombre: String = "Objeto"
@export_multiline var descripcion: String = "Descripción del objeto."
@export var icono: Texture2D
@export var categoria: Categoria = Categoria.OBJETO
@export var cantidad_maxima: int = 99

## Efecto de curación inmediata en HP al consumirse (si aplica)
@export var curacion_hp: int = 0

## Devuelve el texto legible de la categoría
func obtener_nombre_categoria() -> String:
	match categoria:
		Categoria.CONSUMIBLE:
			return "Consumible"
		Categoria.CLAVE:
			return "Objeto Clave"
		_:
			return "Objeto General"

func puede_usarse() -> bool:
	return categoria == Categoria.CONSUMIBLE and curacion_hp > 0

enum Ranura { NINGUNA, ARMA, ARMADURA }
enum FamiliaArma { LIGERA, COLOSAL, DISTANCIA }
@export_group("Equipamiento")
@export var ranura: Ranura = Ranura.NINGUNA
@export var familia_arma: FamiliaArma = FamiliaArma.LIGERA
@export var bonus_ataque: int = 0
@export var bonus_defensa: int = 0
@export var bonus_velocidad: int = 0

@export_group("Agarre visual del arma")
## Punto de la empuñadura en el icono, de 0 a 1 desde la esquina superior izquierda.
@export var agarre_arma: Vector2 = Vector2(0.72, 0.28)
## Dirección de la hoja en el icono: 0=derecha, 90=arriba, -90=abajo.
@export_range(-180.0, 180.0) var angulo_hoja: float = -135.0

func es_equipable() -> bool:
	return categoria == Categoria.OBJETO and ranura != Ranura.NINGUNA
