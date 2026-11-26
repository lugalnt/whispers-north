@tool
class_name ItemPickup3D
extends Area3D

## Objeto interactivo / coleccionable en el mundo 3D.
## Totalmente configurable desde el Inspector de Godot:
## - Arrastra cualquier InventoryItem (.tres) al campo 'item'.
## - El sprite 3D se actualiza automáticamente en el editor y en el juego.
## - Puede recogerse automáticamente al tocarlo o pulsando la tecla/botón 'interact'.

signal recogido(item: InventoryItem, cantidad: int)

@export_group("Objeto a Recoger")
## Recurso de ítem (.tres) asignado a este coleccionable del mundo
@export var item: InventoryItem:
	set(nuevo_item):
		item = nuevo_item
		_actualizar_visual()

## Cantidad otorgada al recoger este objeto
@export_range(1, 999, 1) var cantidad: int = 1

@export_group("Comportamiento")
## Si es true, se recoge al entrar en contacto con el jugador. Si es false, requiere pulsar 'interact'.
@export var auto_recoger: bool = true
## ID estable opcional para botín fijo; guarda cantidad restante entre mapas.
@export var id_progreso: StringName = &""
## Tiempo de inmunidad antes de poder ser recogido (evita que se recoja instantáneamente tras un combate o drop)
@export var tiempo_espera_recoleccion: float = 0.6
## Si es true, el ítem flota suavemente arriba y abajo
@export var animar_flotacion: bool = true
@export var velocidad_flotacion: float = 3.0
@export var amplitud_flotacion: float = 0.12
## Tiempo en segundos antes de desaparecer (0 = nunca desaparece)
@export var tiempo_vida: float = 0.0

@export_group("Visual y Efectos")
@export var sfx_recoger: AudioStream = preload("res://assets/audio/acciones_rpg/Audio/recoger_objeto.ogg")
@export var mostrar_texto_flotante: bool = true
@export var formato_texto_recogido: String = "+%d %s"
@export var color_texto: Color = Color(1.0, 0.88, 0.3)

@onready var sprite: Sprite3D = $Sprite3D
@onready var destello: Sprite3D = $Sprite3D/Destello
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

var _pos_y_base: float = 0.0
var _tiempo_acumulado: float = 0.0
var _ya_recogido: bool = false
var _puede_recogerse: bool = false
var _jugador_en_rango: Node3D = null

func _ready() -> void:
	_pos_y_base = 0.95
	sprite.position.y = _pos_y_base
	_actualizar_visual()
	
	# Tamaño base más pequeño de 32x32 píxeles (escala 0.5 respecto al sprite original de 64x64)
	if scale == Vector3.ONE:
		scale = Vector3(0.5, 0.5, 0.5)
	
	if item and item.id == "chaleco_cuero":
		sprite.scale = Vector3.ONE * 1.08
		sprite.shaded = true
		sprite.modulate = Color(0.72,0.70,0.66)
		amplitud_flotacion = 0.04
	if Engine.is_editor_hint():
		return
	
	destello.pixel_size = 0.8 / destello.texture.get_width()
	var brillo := create_tween().set_loops()
	brillo.tween_interval(1.7 + fmod(absf(position.x), 0.8))
	brillo.tween_property(destello, "modulate:a", 0.88, 0.16)
	brillo.tween_property(destello, "modulate:a", 0.0, 0.32)

	if id_progreso != &"":
		var gs = _obtener_game_state()
		if gs:
			cantidad = int(gs.obtener_progreso(id_progreso, cantidad))
			if cantidad <= 0:
				_ya_recogido = true
				hide()
				queue_free()
				return
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)
	
	if tiempo_espera_recoleccion > 0.0:
		_puede_recogerse = false
		get_tree().create_timer(tiempo_espera_recoleccion).timeout.connect(_activar_recoleccion)
	else:
		_puede_recogerse = true
	
	if tiempo_vida > 0.0:
		get_tree().create_timer(tiempo_vida).timeout.connect(func():
			if not _ya_recogido and is_instance_valid(self):
				var tw = create_tween()
				tw.tween_property(self, "scale", Vector3.ONE * 0.001, 0.3)
				tw.tween_callback(queue_free)
		)

func _activar_recoleccion() -> void:
	if _ya_recogido or not is_instance_valid(self):
		return
	_puede_recogerse = true
	if not is_inside_tree():
		return
	for body in get_overlapping_bodies():
		if _es_jugador(body):
			if auto_recoger:
				recoger(body)
				return
			else:
				_jugador_en_rango = body

func _process(delta: float) -> void:
	if animar_flotacion and not Engine.is_editor_hint():
		_tiempo_acumulado += delta * velocidad_flotacion
		sprite.position.y = _pos_y_base + sin(_tiempo_acumulado) * amplitud_flotacion

func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _ya_recogido or auto_recoger or not _puede_recogerse:
		return
	if _jugador_en_rango and event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		recoger(_jugador_en_rango)

func _actualizar_visual() -> void:
	if not is_instance_valid(sprite):
		sprite = get_node_or_null("Sprite3D") as Sprite3D
	if sprite != null:
		if item != null and item.icono != null:
			sprite.texture = item.icono
		elif sprite.texture == null:
			sprite.texture = preload("res://assets/sprites/items/nordic_v1/nordic_cheese.png")

		if sprite.texture != null:
			sprite.pixel_size = 1.85 / maxf(sprite.texture.get_width(), sprite.texture.get_height())

func _on_body_entered(body: Node3D) -> void:
	if _ya_recogido:
		return
	if _es_jugador(body):
		if not _puede_recogerse:
			return
		if auto_recoger:
			recoger(body)
		else:
			_jugador_en_rango = body

func _on_body_exited(body: Node3D) -> void:
	if _jugador_en_rango == body:
		_jugador_en_rango = null

func _es_jugador(node: Node) -> bool:
	if node == null:
		return false
	if not node.is_in_group("player") or not node is CharacterBody3D:
		return false
	if not node.is_visible_in_tree() or not node.is_physics_processing():
		return false
	var mundo := get_tree().current_scene
	return mundo == null or not mundo.has_method("get_active_player") or mundo.call("get_active_player") == node

## Ejecuta la recolección del objeto, lo agrega al inventario y muestra retroalimentación visual/sonora
func recoger(_jugador: Node3D = null) -> void:
	if _ya_recogido or (_jugador != null and not _es_jugador(_jugador)):
		return
	var gs = _obtener_game_state()
	if gs == null or item == null:
		return
	# Bloquear reentradas durante las señales de inventario.
	_ya_recogido = true
	var aceptada: int = gs.agregar_item(item, cantidad)
	if aceptada == 0:
		_ya_recogido = false
		if mostrar_texto_flotante:
			_mostrar_texto_flotante_mundo("No cabe más " + item.nombre, global_position)
		return
	preload("res://scripts/vfx/nordic_vfx.gd").emitir(get_parent(), &"recogida", global_position + Vector3.UP * 0.35, 0.65)
	cantidad -= aceptada
	if id_progreso != &"":
		gs.marcar_progreso(id_progreso, cantidad)
	_reproducir_sfx(sfx_recoger)
	if mostrar_texto_flotante and is_inside_tree():
		_mostrar_texto_flotante_mundo(formato_texto_recogido % [aceptada, item.nombre], global_position + Vector3.UP * 0.8)
	recogido.emit(item, aceptada)
	if cantidad > 0:
		# El sobrante sigue en el mundo; se puede recoger al volver a acercarse.
		_ya_recogido = false
		return
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
	animar_flotacion = false

	# 4. Animación de recogida y eliminación: se expande a 64x64 (escala 1.0) y flota hacia arriba
	if is_inside_tree():
		var tw = create_tween()
		if tw:
			tw.set_parallel(true)
			tw.tween_property(self, "position:y", position.y + 0.45, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(self, "scale", Vector3(1.0, 1.0, 1.0), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.chain().tween_property(self, "scale", Vector3.ONE * 0.001, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			await tw.finished
	queue_free()

## Spawnea un ItemPickup3D en una posición dada con animación de rebote parabólico
static func spawn_en_posicion(padre: Node, pos: Vector3, item_obj: InventoryItem, cant: int = 1, con_rebote = true) -> Node:
	if padre == null or item_obj == null:
		return null
	var escena_pickup: PackedScene = load("res://scenes/world/Entities/ItemPickup.tscn") as PackedScene
	if escena_pickup == null:
		return null
	
	var pickup = escena_pickup.instantiate()
	pickup.item = item_obj
	pickup.cantidad = cant
	pickup.scale = Vector3(0.5, 0.5, 0.5)
	padre.add_child(pickup)
	pickup.global_position = pos
	
	if con_rebote is bool and con_rebote:
		var destino_x: float = pos.x + randf_range(-1.0, 1.0)
		var destino_z: float = pos.z + randf_range(-1.0, 1.0)
		var destino: Vector3 = Vector3(destino_x, pos.y, destino_z)
		
		var duracion: float = 0.55
		pickup.tiempo_espera_recoleccion = duracion + 0.15
		var tw: Tween = pickup.create_tween()
		tw.set_parallel(true)
		tw.tween_property(pickup, "global_position:x", destino.x, duracion).set_trans(Tween.TRANS_LINEAR)
		tw.tween_property(pickup, "global_position:z", destino.z, duracion).set_trans(Tween.TRANS_LINEAR)
		
		var tw_y: Tween = pickup.create_tween()
		tw_y.tween_property(pickup, "global_position:y", pos.y + 1.2, duracion * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_y.tween_property(pickup, "global_position:y", destino.y, duracion * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw_y.tween_callback(pickup._activar_recoleccion)
	elif con_rebote is Vector3:
		var destino: Vector3 = pos + con_rebote
		var duracion: float = 0.5
		pickup.tiempo_espera_recoleccion = duracion + 0.15
		var tw: Tween = pickup.create_tween()
		tw.tween_property(pickup, "global_position", destino, duracion).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_callback(pickup._activar_recoleccion)
	
	return pickup

func _mostrar_texto_flotante_mundo(texto: String, pos_mundo: Vector3) -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var canvas := CanvasLayer.new()
	canvas.layer = 95
	get_tree().root.add_child(canvas)
	
	var lbl := Label.new()
	lbl.text = texto
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", color_texto)
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 5)
	canvas.add_child(lbl)
	
	var cam: Camera3D = get_viewport().get_camera_3d()
	var pos_2d: Vector2
	if cam:
		pos_2d = cam.unproject_position(pos_mundo)
	else:
		pos_2d = get_viewport().get_visible_rect().size * 0.5
	
	lbl.position = pos_2d - Vector2(lbl.size.x * 0.5, 20)
	
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", pos_2d.y - 60.0, 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.4).set_delay(0.5)
	tw.chain().tween_callback(canvas.queue_free)

func _reproducir_sfx(stream: AudioStream) -> void:
	if is_inside_tree(): get_node("/root/DirectorAudio").reproducir(stream,1)

func _obtener_game_state():
	# Autoload GameState (acceso por nodo para compatibilidad con scripts headless)
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null("GameState") if ml else null
