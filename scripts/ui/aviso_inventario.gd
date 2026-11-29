extends CanvasLayer

const TEMA := preload("res://assets/sprites/ui/nordic_carved_v1/nordic_gameplay_theme.tres")
const CONTROLES := preload("res://scripts/ui/input_hints.gd")
var etiqueta: Label
var mision: Label
var accion: Label
var mando := false
const DURACION_ACCION := 4.0
var panel_accion := Panel.new()
var aprendizajes: Array[String] = []
var tiempo_aprendizaje := 0.0
var objetivo_id := 0
var restante := 0.0
var hallazgo := ""
var hallazgos_pendientes: Array[String] = []
var habilidad_actual := ""
var ultimo_ancho := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 5
	etiqueta = _crear_aviso(PanelContainer.new())
	etiqueta.get_parent().position = Vector2(18, 18)
	var panel := Panel.new()
	mision = _crear_aviso(panel)
	mision.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mision.add_theme_font_size_override("font_size", 15)
	panel.name = "ObjetivoActual"
	panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	mision.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.offset_top = 18
	panel.offset_right = -18
	get_viewport().size_changed.connect(_ajustar_objetivo)
	get_node("/root/GameState").progreso_cambiado.connect(_actualizar_objetivo)
	_actualizar_objetivo()
	add_to_group("hud_exploracion")
	get_node("/root/GameState").habilidad_aprendida.connect(func(nombre: String): aprendizajes.append(nombre))
	panel_accion.theme = TEMA
	panel_accion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_accion.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var marco := TEMA.get_stylebox("normal", "Button").duplicate() as StyleBoxTexture
	marco.content_margin_left = 24
	marco.content_margin_right = 24
	marco.content_margin_top = 12
	marco.content_margin_bottom = 12
	panel_accion.add_theme_stylebox_override("panel", marco)
	add_child(panel_accion)
	panel_accion.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	accion = Label.new()
	accion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	accion.add_theme_font_size_override("font_size", 17)
	accion.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	accion.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	accion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_accion.add_child(accion)
	accion.position = Vector2(24, 12)
	panel_accion.hide()

func _actualizar_objetivo(_id: StringName = &"", _valor: Variant = null) -> void:
	var gs := get_node("/root/GameState")
	var zona := get_parent().scene_file_path
	var texto: String = gs.objetivo_actual(zona)
	mision.get_parent().visible = not texto.is_empty()
	mision.text = "Objetivo actual\n" + texto
	_ajustar_objetivo()

func _ajustar_objetivo() -> void:
	var panel := mision.get_parent() as Panel
	var marco := panel.get_theme_stylebox("panel")
	var ancho := minf(300, get_viewport().get_visible_rect().size.x * 0.43)
	# El texto debe tener su ancho definitivo antes de medir las líneas.
	mision.position = marco.get_offset()
	mision.size.x = maxf(1, ancho - marco.get_minimum_size().x)
	mision.size.y = mision.get_minimum_size().y
	panel.offset_left = panel.offset_right - ancho
	panel.offset_bottom = panel.offset_top + mision.size.y + marco.get_minimum_size().y

func _crear_aviso(panel: Control) -> Label:
	panel.theme = TEMA
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var marco := TEMA.get_stylebox("normal", "Button").duplicate() as StyleBoxTexture
	marco.content_margin_left = 22
	marco.content_margin_right = 22
	marco.content_margin_top = 9
	marco.content_margin_bottom = 9
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.add_theme_stylebox_override("panel", marco)
	add_child(panel)
	var texto := Label.new()
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.add_theme_font_size_override("font_size", 17)
	panel.add_child(texto)
	return texto

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact") and not event.is_echo():
		restante = 0
		hallazgo = ""
		panel_accion.hide()
	CONTROLES.registrar(event)
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.3):
		mando = true
	elif event is InputEventKey or event is InputEventMouseButton:
		mando = false

func mostrar_hallazgo(texto: String) -> void:
	if not texto.is_empty() and texto != hallazgo and not hallazgos_pendientes.has(texto):
		hallazgos_pendientes.append(texto)

func _process(delta: float) -> void:
	var coordinador = get_node_or_null("/root/CoordinadorEncuentros")
	var escena := get_tree().current_scene
	var jugador: Node3D = escena.get_active_player() if escena and escena.has_method("get_active_player") else null
	visible = jugador != null and not get_tree().paused and not (coordinador and coordinador.ocupado())
	if not visible:
		return
	if "is_interacting" in jugador and jugador.is_interacting:
		hide()
		return
	etiqueta.text = "Inventario   [%s]" % CONTROLES.accion(&"pause", mando)
	if tiempo_aprendizaje <= 0 and not aprendizajes.is_empty():
		tiempo_aprendizaje = 4.0
		habilidad_actual = aprendizajes.pop_front()
	if tiempo_aprendizaje > 0:
		var mensaje := "Habilidad aprendida · " + habilidad_actual
		if habilidad_actual == "Visión mágica":
			mensaje += "\n[%s] Usar al explorar" % CONTROLES.accion(&"vision_magica", mando)
		_ajustar_aviso(mensaje)
		tiempo_aprendizaje -= delta
		panel_accion.show()
		return
	if hallazgo.is_empty() and not hallazgos_pendientes.is_empty():
		hallazgo = hallazgos_pendientes.pop_front()
		restante = 6.0
	var verbo := ""
	var cercano := 0
	var distancia := INF
	for punto in get_tree().get_nodes_in_group("aviso_interaccion"):
		var d := jugador.global_position.distance_squared_to(punto.global_position)
		if d >= distancia or not punto.is_visible_in_tree():
			continue
		var candidato: String = punto.aviso_para(jugador)
		if not candidato.is_empty():
			verbo = candidato
			cercano = punto.get_instance_id()
			distancia = d
	if cercano != objetivo_id:
		objetivo_id = cercano
		if hallazgo.is_empty():
			restante = DURACION_ACCION if cercano else 0.0
	restante = maxf(0, restante - delta)
	if restante <= 0:
		hallazgo = ""
		panel_accion.hide()
		return
	var texto := hallazgo
	if texto.is_empty() and cercano:
		texto = "[%s]  %s" % [CONTROLES.accion(&"interact", mando), verbo]
	panel_accion.visible = not texto.is_empty()
	if panel_accion.visible:
		_ajustar_aviso(texto)

func _ajustar_aviso(texto: String) -> void:
	var ancho := get_viewport().get_visible_rect().size.x
	if texto == accion.text and is_equal_approx(ancho, ultimo_ancho):
		return
	ultimo_ancho = ancho
	var fuente := accion.get_theme_font("font")
	var tam := accion.get_theme_font_size("font_size")
	var disponible := maxf(1.0, ancho - 36.0 - 48.0)
	var natural := fuente.get_multiline_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var interior := minf(ceilf(natural) + 2.0, minf(350.0, disponible))
	# El ancho de composición debe ser definitivo antes de medir las líneas.
	accion.size.x = interior
	accion.text = texto
	var alto_texto := accion.get_minimum_size().y
	accion.size = Vector2(interior, alto_texto)
	panel_accion.offset_left = 18
	panel_accion.offset_right = 18 + interior + 48
	panel_accion.offset_top = -18 - alto_texto - 24
	panel_accion.offset_bottom = -18
