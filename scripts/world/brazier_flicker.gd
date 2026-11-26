extends Node3D
## Parpadeo localizado: conserva el cuerpo del brasero inmóvil.
@export_range(0.0, 0.4) var intensidad: float = 0.12
var _tiempo: float = 0.0
var _energia: float = 0.0
@onready var luz: OmniLight3D = $Resplandor
func _ready() -> void:
	_energia = luz.light_energy
	_tiempo = fposmod(global_position.x * 1.7 + global_position.z * 2.3, TAU)
func _process(delta: float) -> void:
	_tiempo += delta
	var variacion := sin(_tiempo * 9.0) * 0.6 + sin(_tiempo * 17.3) * 0.4
	luz.light_energy = _energia * (1.0 + variacion * intensidad)
