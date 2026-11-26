extends HBoxContainer
var tarjetas: Array[Dictionary] = []
func _ready() -> void:
	add_theme_constant_override("separation",18)
	for ranura in [InventoryItem.Ranura.ARMA,InventoryItem.Ranura.ARMADURA]:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var fondo := StyleBoxFlat.new()
		fondo.bg_color = Color(0.04,0.07,0.09,0.85)
		fondo.border_color = Color(0.28,0.35,0.37)
		fondo.set_border_width_all(1)
		panel.add_theme_stylebox_override("panel",fondo)
		add_child(panel)
		var margen := MarginContainer.new()
		for lado in ["left","right","top","bottom"]: margen.add_theme_constant_override("margin_"+lado,16)
		panel.add_child(margen)
		var caja := VBoxContainer.new()
		caja.add_theme_constant_override("separation",8)
		margen.add_child(caja)
		var titulo := Label.new()
		titulo.text = "Armas" if ranura == InventoryItem.Ranura.ARMA else "Armaduras"
		titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caja.add_child(titulo)
		var elegir := ItemList.new()
		elegir.max_columns = 3
		elegir.same_column_width = true
		elegir.fixed_column_width = 90
		elegir.fixed_icon_size = Vector2i(46,46)
		elegir.max_text_lines = 1
		elegir.icon_mode = ItemList.ICON_MODE_TOP
		elegir.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		elegir.size_flags_vertical = Control.SIZE_EXPAND_FILL
		elegir.add_theme_font_size_override("font_size", 15)
		var seleccion := StyleBoxFlat.new()
		seleccion.bg_color = Color(0.18, 0.24, 0.25)
		seleccion.border_color = Color(0.73, 0.62, 0.37)
		seleccion.set_border_width_all(1)
		elegir.add_theme_stylebox_override("selected", seleccion)
		elegir.add_theme_stylebox_override("selected_focus", seleccion)
		caja.add_child(elegir)
		caja.add_child(HSeparator.new())
		var nombre := Label.new()
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nombre.custom_minimum_size.y = 32
		caja.add_child(nombre)
		var bonos := Label.new()
		bonos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bonos.custom_minimum_size.y = 28
		bonos.add_theme_font_size_override("font_size",14)
		caja.add_child(bonos)
		var confirmar := Button.new()
		confirmar.add_theme_font_size_override("font_size", 16)
		caja.add_child(confirmar)
		var tarjeta := {"ranura":ranura, "nombre":nombre, "bonos":bonos, "elegir":elegir, "confirmar":confirmar}
		tarjetas.append(tarjeta)
		elegir.item_selected.connect(_revisar.bind(tarjeta))
		confirmar.pressed.connect(_confirmar.bind(tarjeta))
	get_node("/root/GameState").inventario_modificado.connect(actualizar)
	actualizar()

func actualizar() -> void:
	var gs = get_node("/root/GameState")
	for t in tarjetas:
		var lista: ItemList = t.elegir
		var activo: InventoryItem = gs.obtener_equipo(t.ranura)
		var seleccion := lista.get_selected_items()
		var id_previo: String = str(lista.get_item_metadata(seleccion[0])) if not seleccion.is_empty() else (activo.id if activo else "")
		lista.clear()
		
		var indice := 0
		for registro in gs.inventario.obtener_lista_items():
			var item: InventoryItem = registro.item
			if item.ranura != t.ranura:
				continue
			var equipado: bool = activo != null and activo.id == item.id
			var i := lista.add_item(("✓" if equipado else "") if item.icono else item.nombre, item.icono)
			lista.set_item_metadata(i, item.id)
			lista.set_item_tooltip(i, item.nombre + "\n" + item.descripcion)
			if item.id == id_previo:
				indice = i
		if lista.item_count == 0:
			lista.add_item("Sin equipo")
			lista.set_item_metadata(0, "")
		lista.select(indice)
		_revisar(indice, t)

func _revisar(indice: int, t: Dictionary) -> void:
	var gs = get_node("/root/GameState")
	var activo: InventoryItem = gs.obtener_equipo(t.ranura)
	var id: String = t.elegir.get_item_metadata(indice)
	var candidato: InventoryItem = gs.inventario.obtener_item(id) if not id.is_empty() else null
	t.nombre.text = candidato.nombre if candidato else "Ningún objeto disponible"
	if candidato:
		var cambio: Vector3i = gs.comparar_equipo(candidato)
		t.nombre.tooltip_text = candidato.descripcion
		t.bonos.text = ("En uso" if gs.esta_equipado(id) else "Cambio") + " · ATQ %+d · DEF %+d · VEL %+d" % ([candidato.bonus_ataque, candidato.bonus_defensa, candidato.bonus_velocidad] if gs.esta_equipado(id) else [cambio.x, cambio.y, cambio.z])
	else:
		t.bonos.text = ""
	var coincide: bool = (activo.id if activo else "") == id
	t.confirmar.text = "Desequipar" if coincide and candidato else "Equipar"
	t.confirmar.disabled = candidato == null or not gs.puede_cambiar_equipo()

func _confirmar(t: Dictionary) -> void:
	var seleccion: PackedInt32Array = t.elegir.get_selected_items()
	if seleccion.is_empty() or t.confirmar.disabled:
		return
	var id: String = t.elegir.get_item_metadata(seleccion[0])
	var gs = get_node("/root/GameState")
	if gs.esta_equipado(id):
		gs.desequipar(t.ranura)
	else:
		gs.equipar(id)
	t.elegir.grab_focus()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not event.is_action_pressed("interact") or event.is_echo():
		return
	var foco := get_viewport().gui_get_focus_owner()
	for tarjeta in tarjetas:
		if foco == tarjeta.elegir or foco == tarjeta.confirmar:
			get_viewport().set_input_as_handled()
			_confirmar(tarjeta)
			return
