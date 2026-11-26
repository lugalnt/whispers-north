extends "res://scripts/world/vision_revelable.gd"

func _ready() -> void:
	super._ready()
	if get_node("/root/GameState").tiene_progreso(StringName("vision." + str(id_descubrimiento))):
		_abrir()

func revelar() -> String:
	var pista := super.revelar()
	if not pista.is_empty():
		_abrir()
	return pista

func _abrir() -> void:
	var sello := get_node_or_null("Sello") as CSGBox3D
	if sello:
		sello.hide()
		sello.use_collision = false
		sello.queue_free()
	$Refugio.show()
