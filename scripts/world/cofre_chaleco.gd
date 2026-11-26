extends "res://scripts/world/chest.gd"
## Usa la misma clave del antiguo pickup: cero significa recompensa recogida.
const CLAVE := &"botin.chaleco_cuero"
@export var clave_recompensa: StringName = CLAVE
func _ready() -> void:
	super._ready()
	if int(get_node("/root/GameState").obtener_progreso(clave_recompensa, 1)) == 0:
		esta_abierto = true
		sprite_cerrado.hide()
		sprite_abierto.show()
	for sprite in [sprite_cerrado, sprite_abierto]:
		sprite.shaded = true
	remove_from_group("cofre") # No participa en el reinicio del antiguo cofre de la rata.

func _entregar_recompensas_cofre() -> void:
	var gs = get_node("/root/GameState")
	if int(gs.obtener_progreso(clave_recompensa, 1)) == 0: return
	var cantidad: int = gs.agregar_item(item_recompensa, 1)
	if cantidad == 1:
		gs.marcar_progreso(clave_recompensa, 0)
		_mostrar_texto_flotante_cofre("+1 " + item_recompensa.nombre, global_position + Vector3.UP)
		recompensas_entregadas.emit([{"item":item_recompensa,"cant":1}], item_recompensa.nombre)
	else:
		esta_abierto = false
		sprite_cerrado.show()
		sprite_abierto.hide()
		_mostrar_texto_flotante_cofre("Inventario lleno", global_position + Vector3.UP)
