extends "res://scripts/world/world_town.gd"
## F6-only preview: starts the vignette without walking to the plaza.
func _ready() -> void:
	habilitar_cinematica_plaza = false
	super._ready()
	await get_tree().create_timer(1.0).timeout
	get_node("/root/GameState").progreso.erase(&"cinematica.llegada_pueblo")
	var cinematic: Node3D = preload("res://scenes/cinematics/TownArrival.tscn").instantiate()
	cinematic.activar_al_acercarse = false
	add_child(cinematic)
	cinematic.iniciar()
