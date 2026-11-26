extends Node3D
const DERROTADOS := &"encargo.ofrenda.guardias_derrotados"
func _ready() -> void:
	if get_node("/root/GameState").tiene_progreso(DERROTADOS):
		queue_free()
		return
	for guardian in get_children():
		guardian.get_node("EncuentroCombate").victoria.connect(_victoria)
func _victoria() -> void:
	get_node("/root/GameState").marcar_progreso(DERROTADOS)
