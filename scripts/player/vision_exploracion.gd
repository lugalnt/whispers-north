extends Node
## Pulso de visión accesible solo durante exploración libre.
var aviso: Label
var restante := 0.0
var mando := false
var pulso: CanvasLayer
func _ready() -> void:
	pulso = preload("res://scripts/vfx/pulso_vision.gd").new()
	add_child(pulso)
	var capa := CanvasLayer.new()
	capa.layer = 20
	add_child(capa)
	aviso = Label.new()
	aviso.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	aviso.offset_left = 70
	aviso.offset_right = -70
	aviso.offset_top = 40
	aviso.offset_bottom = 150
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.add_theme_font_size_override("font_size",20)
	aviso.add_theme_color_override("font_color", Color(0.65,0.94,1))
	aviso.add_theme_constant_override("outline_size",5)
	capa.add_child(aviso)
	aviso.hide()
func disponible() -> bool:
	return get_node("/root/CoordinadorEncuentros").disponible(get_parent())
func _process(delta: float) -> void:
	restante = maxf(0, restante-delta)
	aviso.visible = restante > 0 and disponible()

func mostrar(texto: String) -> void:
	aviso.text = texto
	restante = 7.0
	aviso.show()
func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo() or not disponible(): return
	if event.is_action_pressed("interact"):
		var estado = get_node("/root/GameState")
		if estado.tiene_progreso(&"habilidad.vision"): return
		for punto in get_tree().get_nodes_in_group("vision_revelable"):
			if not punto.ensena_vision or get_parent().global_position.distance_to(punto.global_position) > 2.5: continue
			get_viewport().set_input_as_handled()
			estado.marcar_progreso(&"habilidad.vision")
			pulso.activar()
			mostrar("Visión mágica aprendida. %s revela pistas cercanas." % preload("res://scripts/ui/input_hints.gd").accion(&"vision_magica",false))
			return
		return
	if not event.is_action_pressed("vision_magica") or event.is_echo() or not disponible(): return
	get_viewport().set_input_as_handled()
	var gs = get_node("/root/GameState")
	if not gs.tiene_progreso(&"habilidad.vision"):
		mostrar("Por un instante, creí sentir algo bajo la piedra.")
		return
	pulso.activar()
	var textos: Array[String] = []
	for punto in get_tree().get_nodes_in_group("vision_revelable"):
		if get_parent().global_position.distance_to(punto.global_position) <= punto.radio:
			var texto: String = punto.revelar()
			if not texto.is_empty(): textos.append(texto.replace("\n"," "))
	if textos.is_empty():
		mostrar("No percibes pistas mágicas cerca. Acércate a las runas y vuelve a usar visión.")
	else:
		restante = 0
		aviso.hide()
		get_tree().call_group("hud_exploracion", "mostrar_hallazgo", "\n".join(textos))
