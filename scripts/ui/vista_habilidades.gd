extends HBoxContainer
## Lista de habilidades aprendidas y detalle independiente, con tamaño estable.
var lista: VBoxContainer
var scroll: ScrollContainer
var detalle: RichTextLabel
var botones: Array[Button] = []
var seleccion := ""

func _ready() -> void:
	add_theme_constant_override("separation", 20)
	var izquierda := _panel(0.45)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	scroll.follow_focus = true
	izquierda.add_child(scroll)
	lista = VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 14)
	scroll.add_child(lista)
	var derecha := _panel(0.55)
	detalle = RichTextLabel.new()
	detalle.bbcode_enabled = true
	detalle.add_theme_font_size_override("normal_font_size", 17)
	detalle.add_theme_font_size_override("bold_font_size", 19)
	derecha.add_child(detalle)

func _panel(proporcion: float) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = proporcion
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.04, 0.07, 0.09, 0.85)
	estilo.border_color = Color(0.28, 0.35, 0.37)
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(6)
	for lado in ["left", "right", "top", "bottom"]:
		estilo.set("content_margin_" + lado, 16.0)
	panel.add_theme_stylebox_override("panel", estilo)
	add_child(panel)
	return panel

func actualizar(entradas: Array[Dictionary]) -> void:
	for hijo in lista.get_children():
		lista.remove_child(hijo)
		hijo.queue_free()
	botones.clear()
	if entradas.is_empty():
		seleccion = ""
		var vacio := Label.new()
		vacio.text = "Sin habilidades aprendidas"
		vacio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lista.add_child(vacio)
		detalle.text = "Aún no has aprendido habilidades."
		return
	var indice := 0
	for i in range(entradas.size()):
		var entrada := entradas[i]
		var boton := Button.new()
		boton.text = entrada.nombre
		boton.custom_minimum_size.y = 52
		boton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		boton.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		boton.tooltip_text = entrada.nombre
		boton.add_theme_font_size_override("font_size", 16)
		lista.add_child(boton)
		botones.append(boton)
		boton.pressed.connect(_seleccionar.bind(entrada, boton))
		boton.focus_entered.connect(_seleccionar.bind(entrada, boton))
		if entrada.id == seleccion: indice = i
	_seleccionar(entradas[indice], botones[indice])

func enfocar() -> void:
	for boton in botones:
		if boton.get_meta("seleccionado", false):
			boton.grab_focus()
			return

func _seleccionar(entrada: Dictionary, boton: Button) -> void:
	seleccion = entrada.id
	detalle.text = "[color=#ffdc70][b]%s[/b][/color]\n\n%s" % [entrada.nombre, entrada.descripcion]
	for otro in botones:
		otro.set_meta("seleccionado", otro == boton)
		if otro == boton: otro.add_theme_color_override("font_color", Color(1, 0.85, 0.3))
		else: otro.remove_theme_color_override("font_color")
