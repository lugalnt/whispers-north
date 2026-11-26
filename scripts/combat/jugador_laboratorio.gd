extends CharacterBody3D
## Ancla inmóvil del encuentro: cumple el contrato del coordinador sin movimiento de mundo.
var is_interacting: bool = false

func _ready() -> void:
	set_physics_process(true)
