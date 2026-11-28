extends Node3D

## Banco de pruebas: catálogo real, encuentros reales y préstamo temporal de objetos.
var _respaldo: Dictionary
var _ocupado := false
var _encuentro: EncuentroCombate
var _catalogo: Array[InventoryItem] = []
var _armas: OptionButton
var _armaduras: OptionButton
var _estado: Label
var _panel: PanelContainer
var _cancelar: Button

func _ready() -> void:
	var gs = get_node("/root/GameState")
	_respaldo = {"items": gs.inventario.items.duplicate(true), "equipo": gs.equipo.duplicate(), "hp": gs.hp_actual}
	_crear_interfaz()
	recargar_catalogo()

func recargar_catalogo() -> void:
	if _ocupado: return
	var gs = get_node("/root/GameState")
	ItemDatabase.inicializar()
	_catalogo = ItemDatabase.obtener_todos_los_items()
	_catalogo.sort_custom(func(a: InventoryItem, b: InventoryItem): return a.nombre.naturalnocasecmp_to(b.nombre) < 0)
	for item in _catalogo:
		if item.es_equipable() or item.puede_usarse():
			var cantidad := 10 if item.puede_usarse() else 1
			gs.agregar_item(item, maxi(0, cantidad - gs.inventario.obtener_cantidad(item.id)))
	_llenar_selector(_armas, InventoryItem.Ranura.ARMA)
	_llenar_selector(_armaduras, InventoryItem.Ranura.ARMADURA)
	_actualizar_estado()

func _llenar_selector(selector: OptionButton, ranura: int) -> void:
	var gs = get_node("/root/GameState")
	selector.clear()
	selector.add_item("Sin equipar")
	selector.set_item_metadata(0, "")
	for item in _catalogo:
		if item.es_equipable() and item.ranura == ranura:
			selector.add_item("%s  (ATQ %+d / DEF %+d / VEL %+d)" % [item.nombre, item.bonus_ataque, item.bonus_defensa, item.bonus_velocidad])
			var indice := selector.item_count - 1
			selector.set_item_metadata(indice, item.id)
			if gs.esta_equipado(item.id): selector.select(indice)

func _equipar(indice: int, selector: OptionButton, ranura: int) -> void:
	if _ocupado: return
	var gs = get_node("/root/GameState")
	var id: String = selector.get_item_metadata(indice)
	if id.is_empty(): gs.desequipar(ranura)
	else: gs.equipar(id)
	_actualizar_estado()

func _actualizar_estado(mensaje: String = "") -> void:
	var gs = get_node("/root/GameState")
	_estado.text = "%s\nFinn · HP %d/%d · ATQ %d · DEF %d · VEL %d\nArmas disponibles: %d · Armaduras: %d\nCada prueba restaura HP y repone consumibles. No concede EXP ni botín." % [mensaje, gs.hp_actual, gs.stats.max_hp, gs.stats.ataque, gs.stats.defensa, gs.stats.velocidad, _armas.item_count - 1, _armaduras.item_count - 1]

func iniciar_prueba(grupo: bool) -> void:
	_iniciar_encuentro($Grupo if grupo else $Individual)

func _iniciar_encuentro(encuentro: EncuentroCombate) -> void:
	if _ocupado: return
	if not get_node("/root/CoordinadorEncuentros").disponible($JugadorPrueba):
		_actualizar_estado("Espera unos segundos antes de repetir el combate.")
		return
	recargar_catalogo()
	var gs = get_node("/root/GameState")
	gs.actualizar_hp(gs.stats.max_hp)
	_ocupado = true
	_panel.hide()
	_cancelar.show()
	_encuentro = encuentro
	var resultado: int = await _encuentro.iniciar_combate($JugadorPrueba)
	_ocupado = false
	_cancelar.hide()
	_panel.show()
	_actualizar_estado("Prueba cancelada." if not _encuentro.ultima_cancelacion.is_empty() else "Resultado: " + ["Victoria", "Derrota", "Huida"][resultado])
	_armas.grab_focus()

func _crear_interfaz() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	_panel = PanelContainer.new()
	canvas.add_child(_panel)
	_panel.add_theme_font_size_override("font_size", 16)
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.offset_left = 32
	_panel.offset_top = 32
	_panel.offset_right = -32
	_panel.offset_bottom = -32
	var fondo := StyleBoxFlat.new()
	fondo.bg_color = Color("18262e")
	for lado in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: fondo.set_content_margin(lado, 24)
	_panel.add_theme_stylebox_override("panel", fondo)
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	_panel.add_child(scroll)
	var lista := VBoxContainer.new()
	lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lista.add_theme_constant_override("separation", 12)
	scroll.add_child(lista)
	var titulo := Label.new()
	titulo.text = "LABORATORIO DE COMBATE"
	titulo.add_theme_font_size_override("font_size", 26)
	lista.add_child(titulo)
	var ayuda := Label.new()
	ayuda.text = "Elige tu equipo y el tipo de encuentro. El catálogo incluye automáticamente los objetos equipables de data/items.\nFlechas / mando para navegar; aceptar para seleccionar. También puedes usar el ratón."
	ayuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lista.add_child(ayuda)
	for ranura in [InventoryItem.Ranura.ARMA, InventoryItem.Ranura.ARMADURA]:
		var nombre := Label.new()
		nombre.text = "Arma" if ranura == InventoryItem.Ranura.ARMA else "Armadura"
		lista.add_child(nombre)
		var selector := OptionButton.new()
		selector.custom_minimum_size.y = 44
		lista.add_child(selector)
		selector.item_selected.connect(_equipar.bind(selector, ranura))
		if ranura == InventoryItem.Ranura.ARMA: _armas = selector
		else: _armaduras = selector
	_estado = Label.new()
	_estado.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lista.add_child(_estado)
	for datos in [["Combate individual · 1 ánfora ígnea", iniciar_prueba.bind(false)], ["Combate grupal · 3 ánforas", iniciar_prueba.bind(true)], ["Jefe · Coloso de las Ruinas", _iniciar_encuentro.bind($Coloso)], ["Actualizar catálogo y reponer objetos", recargar_catalogo]]:
		var boton := Button.new()
		boton.text = datos[0]
		boton.custom_minimum_size.y = 44
		boton.pressed.connect(datos[1])
		lista.add_child(boton)
	_cancelar = Button.new()
	_cancelar.text = "Cancelar prueba"
	canvas.add_child(_cancelar)
	_cancelar.position = Vector2(16, 8)
	_cancelar.pressed.connect(func():
		if _ocupado: _encuentro.cancelar_combate("laboratorio")
	)
	_cancelar.hide()
	_armas.grab_focus.call_deferred()

func _exit_tree() -> void:
	if _respaldo.is_empty(): return
	var gs = get_node_or_null("/root/GameState")
	if gs == null: return
	if _ocupado: _encuentro.cancelar_combate("salida_laboratorio")
	gs.inventario.items = _respaldo.items
	gs.equipo = _respaldo.equipo
	gs._recalcular_equipo()
	gs.actualizar_hp(_respaldo.hp)
	gs.inventario.inventario_actualizado.emit()
