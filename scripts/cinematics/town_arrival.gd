extends Node3D
## One-shot plaza vignette. Staged actors never move the real player or NPCs.
signal terminada(saltada: bool)
signal plano_cambiado(plano: String)

const FLAG: StringName = &"cinematica.llegada_pueblo"
const HINTS = preload("res://scripts/ui/input_hints.gd")
const DURATIONS := {"entrada":0.8,"agua":3.0,"revelar":3.0,"caminar":2.5,"presagio":2.0,"cueva":3.0,"regreso":1.5,"salida":0.6}
@export var activar_al_acercarse: bool = true
@export_range(5.0,20.0) var radio_activacion: float = 10.0
@export_range(0.25,30.0) var velocidad: float = 1.0
var activa := false
var plano := ""
var tiempo := 0.0
var jugador: CharacterBody3D
var camara: Camera3D
var camara_anterior: Camera3D
var escenario: Node3D
var finn: AnimatedSprite3D
var erland: Sprite3D
var capa: CanvasLayer
var negro: ColorRect
var dialogo: PanelContainer
var pista: Label
var ui: Control
var sonido: AudioStreamPlayer
var pasos: AudioStreamPlayer
var coordinador: Node
var snapshot := {}
var centro := Vector3.ZERO
var suelo := 0.08
var _paso_t := 0.0
var _mando := false
var _arboles_ocultos: Array[Sprite3D] = []

func _process(delta: float) -> void:
	if not activa:
		if not activar_al_acercarse or not is_inside_tree(): return
		var gs := get_node("/root/GameState")
		if gs.tiene_progreso(FLAG): return
		var town := get_parent()
		var p: CharacterBody3D = town.get_active_player() if town.has_method("get_active_player") else null
		var fountain := town.get_node_or_null("Fountain") as Node3D
		if p and fountain and Vector2(p.global_position.x-fountain.global_position.x,p.global_position.z-fountain.global_position.z).length() < radio_activacion:
			iniciar()
		return
	if not is_instance_valid(jugador) or not jugador.is_inside_tree():
		_finalizar(false,false)
		return
	tiempo += delta*velocidad
	var t := clampf(tiempo/float(DURATIONS.get(plano,1.0)),0,1)
	var smooth := t*t*(3.0-2.0*t)
	match plano:
		"entrada": negro.color.a = 1.0-t
		"revelar": _encuadrar(Vector3(5,5,8).lerp(Vector3(3,8,14),smooth),Vector3(0,1.4,0).lerp(Vector3(0,1.0,3),smooth),lerpf(5.0,11.5,smooth))
		"caminar":
			finn.position.x = lerpf(-4.3,-1.4,t)
			_paso_t += delta
			if _paso_t > 0.38/maxf(velocidad,1.0):
				_paso_t = 0
				pasos.play()
		"cueva":
			var cave := get_parent().get_node_or_null("Salida_Cueva") as Node3D
			var target := cave.global_position if cave else centro+Vector3(56,0,-7)
			camara.global_position = target+Vector3(-5,7,13)
			camara.look_at(target+Vector3(0,1,0))
			camara.size = lerpf(13.0,10.5,smooth)
		"salida": negro.color.a = t
	if plano != "dialogo" and tiempo >= float(DURATIONS.get(plano,1.0)):
		match plano:
			"entrada": _plano("agua")
			"agua": _plano("revelar")
			"revelar": _plano("caminar")
			"caminar": _plano("dialogo")
			"presagio": _plano("cueva")
			"cueva": _plano("regreso")
			"regreso": _plano("salida")
			"salida": _finalizar(false,true)

func iniciar() -> bool:
	if activa or get_node("/root/GameState").tiene_progreso(FLAG): return false
	var town := get_parent()
	jugador = town.get_active_player() if town.has_method("get_active_player") else null
	var fountain := town.get_node_or_null("Fountain") as Node3D
	coordinador = get_node_or_null("/root/CoordinadorEncuentros")
	if jugador == null or fountain == null or coordinador == null: return false
	if not coordinador.disponible(jugador) or not coordinador.bloquear_actividad(self): return false
	camara_anterior = get_viewport().get_camera_3d()
	snapshot = {"visible":jugador.visible,"physics":jugador.is_physics_processing(),"interacting":jugador.is_interacting,"velocity":jugador.velocity}
	jugador.is_interacting = true
	jugador.velocity = Vector3.ZERO
	jugador.set_physics_process(false)
	jugador.hide()
	centro = fountain.global_position
	_despejar_primer_plano()
	# Query the plaza surface, not the fountain's collision cylinder.
	var at := centro+Vector3(0,0,5)
	var ray := PhysicsRayQueryParameters3D.create(at+Vector3.UP*5,at-Vector3.UP*5,1,[jugador.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	suelo = float(hit.position.y) if not hit.is_empty() else centro.y+0.08
	_crear_actores()
	_crear_ui()
	activa = true
	_plano("entrada")
	return true

func _crear_actores() -> void:
	escenario = Node3D.new()
	escenario.name = "ActoresCinematica"
	add_child(escenario)
	escenario.global_position = Vector3(centro.x,suelo,centro.z)
	var original := jugador.get_node("Sprite2_5D") as AnimatedSprite3D
	finn = AnimatedSprite3D.new()
	finn.sprite_frames = original.sprite_frames
	finn.pixel_size = original.pixel_size*original.scale.y
	finn.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	finn.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	finn.position = Vector3(-4.3,16*finn.pixel_size,5.0)
	escenario.add_child(finn)
	finn.play(&"walk_side")
	finn.pause()
	erland = Sprite3D.new()
	erland.set_script(preload("res://scripts/world/erland_visual.gd"))
	erland.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	erland.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	escenario.add_child(erland)
	erland.set_process(false)
	erland.position.x = 1.1
	erland.position.z = 5.0
	erland._mostrar(3)
	camara = Camera3D.new()
	camara.projection = Camera3D.PROJECTION_ORTHOGONAL
	camara.far = 160
	add_child(camara)
	_encuadrar(Vector3(5,5,8),Vector3(0,1.4,0),5.0)
	camara.make_current()
	sonido = AudioStreamPlayer.new()
	sonido.stream = preload("res://assets/audio/impactos_fisicos/Audio/golpe_pesado.ogg")
	sonido.volume_db = -17
	sonido.pitch_scale = 0.48
	add_child(sonido)
	pasos = AudioStreamPlayer.new()
	pasos.stream = preload("res://assets/audio/impactos_fisicos/Audio/footstep_concrete_003.ogg")
	pasos.volume_db = -19
	add_child(pasos)

func _crear_ui() -> void:
	capa = CanvasLayer.new()
	capa.layer = 130
	add_child(capa)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(ui)
	for bottom in [false,true]:
		var bar := ColorRect.new()
		bar.color = Color(0.015,0.02,0.025,0.95)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE if bottom else Control.PRESET_TOP_WIDE)
		if bottom: bar.offset_top = -42
		else: bar.offset_bottom = 42
	pista = Label.new()
	pista.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pista.add_theme_font_size_override("font_size",18)
	ui.add_child(pista)
	pista.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	pista.offset_left = 20
	pista.offset_right = -24
	pista.offset_top = 8
	dialogo = PanelContainer.new()
	ui.add_child(dialogo)
	dialogo.anchor_left = 0.08
	dialogo.anchor_right = 0.92
	dialogo.anchor_top = 1.0
	dialogo.anchor_bottom = 1.0
	dialogo.offset_top = -225
	dialogo.offset_bottom = -48
	var style := StyleBoxTexture.new()
	style.texture = preload("res://assets/sprites/ui/nordic_dialogue_v1/dialogue_panel.png")
	style.region_rect = Rect2(0,24,768,208)
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		style.set_texture_margin(side,62)
		style.set_content_margin(side,28 if side in [SIDE_LEFT,SIDE_RIGHT] else 18)
	dialogo.add_theme_stylebox_override("panel",style)
	var box := VBoxContainer.new()
	dialogo.add_child(box)
	var name_label := Label.new()
	name_label.text = "Erland"
	name_label.add_theme_color_override("font_color",Color("ebd6a6"))
	name_label.add_theme_font_size_override("font_size",24)
	box.add_child(name_label)
	var text_label := Label.new()
	text_label.text = "Un consejo, Finn: observa antes de dar el siguiente paso."
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size",22)
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(text_label)
	var hint := Label.new()
	hint.name = "Continuar"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(hint)
	dialogo.hide()
	negro = ColorRect.new()
	negro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	negro.color = Color.BLACK
	ui.add_child(negro)
	negro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_actualizar_pistas()

func _actualizar_pistas() -> void:
	if not is_instance_valid(pista): return
	pista.text = "%s · Saltar cinemática" % HINTS.accion(&"ui_cancel",_mando)
	var label := dialogo.find_child("Continuar",true,false) as Label
	label.text = "%s · Continuar" % HINTS.accion(&"interact",_mando)

func _encuadrar(offset: Vector3, target: Vector3, size: float) -> void:
	camara.global_position = centro+offset
	camara.look_at(centro+target)
	camara.size = size

func _despejar_primer_plano() -> void:
	# The distant forest is generated at runtime, so its node names are not stable.
	# Only mask the broad canopy directly in front of the plaza actors.
	var bosque := get_parent().get_node_or_null("LimitesMundo/BosqueDistante")
	if bosque == null: return
	for sprite: Sprite3D in bosque.find_children("*","Sprite3D",true,false):
		if not sprite.visible or sprite.texture == null: continue
		if not sprite.texture.resource_path.begins_with("res://assets/sprites/environment/trees/tree1"): continue
		var offset := sprite.global_position-centro
		if offset.x >= 0.0 and offset.x <= 6.0 and offset.z >= 10.0 and offset.z <= 15.0:
			_arboles_ocultos.append(sprite)
			sprite.hide()

func _plano(nuevo: String) -> void:
	plano = nuevo
	tiempo = 0
	dialogo.visible = plano == "dialogo"
	match plano:
		"caminar": finn.play(&"walk_side")
		"dialogo":
			finn.pause()
			finn.frame = 0
			_encuadrar(Vector3(0,4.2,9.5),Vector3(0,1,5),7.8)
		"presagio":
			sonido.play()
			finn.play(&"walk_up_side")
			finn.pause()
			erland._mostrar(1)
		"regreso": _encuadrar(Vector3(3,8,14),Vector3(0,1,3),11.5)
	plano_cambiado.emit(plano)

func _input(event: InputEvent) -> void:
	if not activa or event.is_echo(): return
	HINTS.registrar(event)
	if event is InputEventJoypadButton or event is InputEventJoypadMotion: _mando = true
	elif event is InputEventKey or event is InputEventMouseButton: _mando = false
	_actualizar_pistas()
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		_finalizar(true,true)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if plano == "dialogo" and tiempo > 0.15: _plano("presagio")

func cancelar() -> void:
	_finalizar(true,false)

func _finalizar(saltada: bool, registrar: bool) -> void:
	if not activa: return
	activa = false
	if registrar: get_node("/root/GameState").marcar_progreso(FLAG)
	if is_instance_valid(jugador):
		jugador.visible = snapshot.visible
		jugador.is_interacting = snapshot.interacting
		jugador.velocity = snapshot.velocity
		jugador.set_physics_process(snapshot.physics)
	if is_instance_valid(camara_anterior) and camara_anterior.is_inside_tree(): camara_anterior.make_current()
	if is_instance_valid(coordinador): coordinador.liberar_actividad(self)
	for sprite in _arboles_ocultos:
		if is_instance_valid(sprite): sprite.show()
	_arboles_ocultos.clear()
	for node in [escenario,camara,capa,sonido,pasos]:
		if is_instance_valid(node):
			if node is AudioStreamPlayer: node.stop()
			node.queue_free()
	snapshot.clear()
	terminada.emit(saltada)

func _exit_tree() -> void:
	_finalizar(true,false)
