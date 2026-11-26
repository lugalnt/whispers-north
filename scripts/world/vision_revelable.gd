extends Node3D
## Punto explícito de visión. No revela objetos arbitrarios del mapa.
@export var id_descubrimiento: StringName
@export_multiline var texto: String = ""
@export var ensena_vision: bool = false
@export var radio: float = 8.0
func _ready() -> void:
	add_to_group("vision_revelable")
	if ensena_vision:
		add_to_group("aviso_interaccion")
		var piedra := Sprite3D.new()
		piedra.texture = preload("res://assets/sprites/environment/nordic_decor_v1/ruin_runestone_stele.png")
		piedra.pixel_size = 1.5 / piedra.texture.get_height()
		piedra.position.y = 0.75
		piedra.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		piedra.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		piedra.shaded = true
		add_child(piedra)
		var luz := OmniLight3D.new()
		luz.position.y = 1.3
		luz.light_color = Color(0.25,0.7,1)
		luz.light_energy = 0.8
		luz.omni_range = 3
		add_child(luz)

func aviso_para(jugador: Node3D) -> String:
	if ensena_vision and global_position.distance_squared_to(jugador.global_position) <= 6.25 and not get_node("/root/GameState").tiene_progreso(&"habilidad.vision"):
		return "Examinar runa"
	return ""

func revelar() -> String:
	if id_descubrimiento == &"" or texto.is_empty(): return ""
	var gs = get_node("/root/GameState")
	if not gs.tiene_progreso(&"habilidad.vision"): return ""
	gs.marcar_progreso(StringName("vision."+str(id_descubrimiento)))
	return texto
