extends Node3D
## Punto explícito de visión. No revela objetos arbitrarios del mapa.
@export var id_descubrimiento: StringName
@export_multiline var texto: String = ""
@export var ensena_vision: bool = false
@export var radio: float = 8.0
var luz_runa: OmniLight3D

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
		luz_runa = OmniLight3D.new()
		luz_runa.position.y = 1.3
		luz_runa.light_color = Color(0.25, 0.7, 1)
		luz_runa.light_energy = 0.8
		luz_runa.omni_range = 3
		add_child(luz_runa)
		var gs := get_node("/root/GameState")
		luz_runa.visible = gs.tiene_progreso(&"encargo.ofrenda.entregado") and not gs.tiene_progreso(&"habilidad.vision")

		if luz_runa.visible:
			var cercania := Area3D.new()
			cercania.collision_layer = 0
			cercania.collision_mask = 1
			var forma := SphereShape3D.new()
			forma.radius = 3.8
			var volumen := CollisionShape3D.new()
			volumen.shape = forma
			cercania.add_child(volumen)
			add_child(cercania)
			cercania.body_entered.connect(_sentir_runa)

func _sentir_runa(body: Node3D) -> void:
	var mundo := get_tree().current_scene
	if not mundo or not mundo.has_method("get_active_player") or body != mundo.get_active_player():
		return
	var gs := get_node("/root/GameState")
	if luz_runa.visible and gs.reclamar_unico(&"cueva.pulso_piedra"):
		get_tree().call_group("hud_exploracion", "mostrar_hallazgo", "Me hormiguean las manos. Cuanto más me acerco a esa piedra, más brilla.")

func aviso_para(jugador: Node3D) -> String:
	if ensena_vision and luz_runa.visible and global_position.distance_squared_to(jugador.global_position) <= 6.25:
		return "Examinar piedra luminosa"
	return ""

func absorber(jugador: Node3D, pulso: CanvasLayer) -> void:
	if aviso_para(jugador).is_empty():
		return
	var eco := InteraccionDialogo.new()
	eco.nombre_hablante = "Finn"
	eco.mostrar_indicador = false
	eco.orientar_jugador_al_hablar = false
	eco.orientar_npc_al_jugador = false
	eco.lineas_rapidas = [
		"Al venir con las flores habría jurado que esto era un trozo de granito. Ahora casi me quema la palma.",
		"Esa luz… se me está metiendo bajo la piel. Un momento. Si suelto la pared, me caigo.",
		"Había una sola grieta y ahora veo dos… No. Son letras. Aquí dice «camino de los hornos». Antes solo había piedra."
	]
	add_child(eco)
	eco.dialogo_terminado.connect(func():
		if eco._recurso_generado_cache != null:
			get_node("/root/GameState").marcar_progreso(&"habilidad.vision")
			luz_runa.hide()
		eco.queue_free(), CONNECT_ONE_SHOT)
	eco.iniciar_dialogo(jugador)
	if eco._en_dialogo:
		pulso.activar()
		create_tween().tween_property(luz_runa, "light_energy", 0.0, 0.9)
	else:
		eco.queue_free()

func revelar() -> String:
	if id_descubrimiento == &"" or texto.is_empty(): return ""
	var gs = get_node("/root/GameState")
	if not gs.tiene_progreso(&"habilidad.vision"): return ""
	gs.marcar_progreso(StringName("vision."+str(id_descubrimiento)))
	return texto
