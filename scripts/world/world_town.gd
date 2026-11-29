extends "res://scripts/world/zona_mundo.gd"

## Script controlador para World_Town (pueblo).
## La gestión del menú de pausa, la recepción de transiciones de escena
## (posición, cámara, rata, fundido) y el arranque viven en ZonaMundo
## (scripts/world/zona_mundo.gd), compartido con Casa, Cueva y Bosque.

@export var habilitar_cinematica_plaza: bool = true

func _ready() -> void:
	super._ready()
	var finn = get_active_player()
	if finn:
		finn.update_animation(Vector2.DOWN)
		finn.anim_sprite.stop()
	if habilitar_cinematica_plaza:
		add_child(preload("res://scenes/cinematics/TownArrival.tscn").instantiate())
