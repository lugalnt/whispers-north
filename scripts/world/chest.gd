extends Node3D

signal cofre_abierto(cofre: Node3D)
signal recompensas_entregadas(items_entregados: Array[Dictionary], texto_resumen: String)

# Sonidos requeridos para la interacción con el cofre y la rata
@export var sonido_salida_rata: AudioStream = preload("res://assets/audio/sfx/higuys.mp3")
@export var sonido_item: AudioStream = preload("res://assets/audio/acciones_rpg/Audio/recoger_objeto.ogg")
@export var sonido_desvanecer_inicio: AudioStream = preload("res://assets/audio/sfx/byeguys.mp3")
@export var sonido_desvanecer_scream: AudioStream = preload("res://assets/audio/sfx/scream.mp3")
@export var sonido_cristal_roto: AudioStream = preload("res://assets/audio/sfx/snd_glassbreak.wav")

# Escena de la rata para reinstanciar en el bucle cuando se requiera
@export var escena_rata: PackedScene = preload("res://scenes/world/Entities/Rat.tscn")

@export_group("Contenido del Cofre")
## Si es true, el cofre contiene la rata acompañante y realiza su animación de salto a la cabeza.
@export var contiene_rata: bool = true

@export_group("Botín / Ítems")
## Ítem que otorga o suelta el cofre al abrirse (opcional).
@export var item_recompensa: InventoryItem = null
## Cantidad del ítem a otorgar.
@export var cantidad_item: int = 1
## Pool de ítems opcional para el cofre (selecciona un ítem al azar de la pool).
@export var pool_items: ItemPool = null
## Si es true, el ítem salta físicamente en 3D para ser recogido; si es false, se añade directo al inventario.
@export var soltar_como_pickup_3d: bool = false

# Nodos hijos del cofre
@onready var sprite_cerrado: Sprite3D = $StaticBody3D/Closed
@onready var sprite_abierto: Sprite3D = $StaticBody3D/Open
@onready var audio_player: AudioStreamPlayer3D = get_node_or_null("AudioStreamPlayer3D")

# Variables booleanas de estado
## Clave opcional para conservar el botín directo que todavía no cabe.
var clave_botin_pendiente: StringName = &""
var jugador_cerca: bool = false
var esta_abierto: bool = false
var rata_en_cabeza: bool = false
var desvaneciendo: bool = false

# Referencias dinámicas
var jugador_actual: CharacterBody3D = null
var rata_instancia: Node3D = null

func aviso_para(jugador: Node3D) -> String:
	if not jugador_cerca or jugador != jugador_actual or desvaneciendo:
		return ""
	if not esta_abierto:
		return "Abrir cofre"
	return "Acercarse al cofre" if contiene_rata and rata_en_cabeza else ""

func _ready() -> void:
	add_to_group("aviso_interaccion")
	# Permite que otros eventos (p. ej. el jarrón) reinicien el cofre cuando la rata desaparece
	add_to_group("cofre")
	
	if audio_player == null and has_node("AudioStreamPlayer3D"):
		audio_player = $AudioStreamPlayer3D
		
	# Buscar si ya existe un nodo Rata hijo inicial
	if has_node("Rat"):
		rata_instancia = $Rat
		rata_instancia.hide()

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(jugador_actual) or aviso_para(jugador_actual).is_empty():
		return
	if "is_interacting" in jugador_actual and jugador_actual.is_interacting:
		return
		
	if event.is_action_pressed("interact") and not event.is_echo():
		get_viewport().set_input_as_handled()
		interactuar(jugador_actual)

## Abre el cofre programáticamente o desde un diálogo
func abrir(jugador: CharacterBody3D = null) -> void:
	if esta_abierto or desvaneciendo:
		return
	if jugador:
		jugador_actual = jugador
	await _fase_1_abrir_y_saltar()

## Interacción pública genérica con el cofre
func interactuar(jugador: CharacterBody3D = null) -> void:
	if jugador:
		jugador_actual = jugador
	if not esta_abierto and not rata_en_cabeza:
		await _fase_1_abrir_y_saltar()
	elif esta_abierto and rata_en_cabeza and contiene_rata:
		await _fase_2_desvanecer_y_explotar_rata()

# Detecta cuando el jugador entra en el área del cofre
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D and (body.is_in_group("player") or body.name.begins_with("Player")):
		jugador_cerca = true
		jugador_actual = body as CharacterBody3D

# Detecta cuando el jugador sale del área del cofre
func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == jugador_actual:
		jugador_cerca = false

# FASE 1: Abrir cofre y salto parabólico de la rata hacia la cabeza del Player
func _fase_1_abrir_y_saltar() -> void:
	if jugador_actual == null:
		# Obtener jugador activo desde la escena principal como fallback
		var world = get_tree().current_scene
		if world and world.has_method("get_active_player"):
			jugador_actual = world.get_active_player()
			
	if jugador_actual == null:
		return
		
	esta_abierto = true
	
	# Animación de interacción del jugador (solo si su modelo la tiene)
	if jugador_actual.has_method("play_interact"):
		await jugador_actual.play_interact(global_position)
		if not is_instance_valid(jugador_actual):
			return
	
	# Cambiar visibilidad de los sprites del cofre
	sprite_cerrado.hide()
	sprite_abierto.show()
	var apertura := AudioStreamPlayer3D.new()
	apertura.stream = preload("res://assets/audio/acciones_rpg/Audio/cofre_abrir.ogg")
	apertura.bus = &"SFX"
	add_child(apertura)
	apertura.finished.connect(apertura.queue_free)
	apertura.play()
	cofre_abierto.emit(self)
	
	# Entregar recompensas configuradas
	_entregar_recompensas_cofre()
	
	if not contiene_rata:
		if esta_abierto:
			reproducir_sonido(sonido_item)
		return
	
	# Asegurar que la rata exista (instanciar si fue liberada anteriormente en el bucle)
	if rata_instancia == null or not is_instance_valid(rata_instancia):
		if has_node("Rat"):
			rata_instancia = $Rat
		else:
			rata_instancia = escena_rata.instantiate()
			add_child(rata_instancia)
			
	rata_instancia.add_to_group("rat")
	rata_instancia.scale = Vector3.ONE
	
	# Asegurar que la rata sea visible y su alfa sea 1.0
	var sprite_rata = _obtener_sprite_rata(rata_instancia)
	if sprite_rata:
		sprite_rata.modulate = Color.WHITE
		
	# Posición inicial de la rata (desde el cofre)
	rata_instancia.global_position = global_position + Vector3(0, 0.5, 0)
	rata_instancia.show()
	
	# Reproducir Sonido 1 (Salida de la rata)
	reproducir_sonido(sonido_item)
	await get_tree().create_timer(0.4).timeout
	reproducir_sonido(sonido_salida_rata)
	
	# Parámetros del salto parabólico
	var duracion: float = 0.8
	var destino_cabeza: Vector3 = jugador_actual.global_position + Vector3(0, 1.2, 0)
	var pos_inicial: Vector3 = rata_instancia.global_position
	var altura_pico: float = max(pos_inicial.y, destino_cabeza.y) + 1.2
	
	# Tweens en paralelo para simular física y gravedad:
	# 1. Movimiento lineal horizontal en ejes X y Z
	var tween_xz: Tween = create_tween().set_parallel(true)
	tween_xz.tween_property(rata_instancia, "global_position:x", destino_cabeza.x, duracion).set_trans(Tween.TRANS_LINEAR)
	tween_xz.tween_property(rata_instancia, "global_position:z", destino_cabeza.z, duracion).set_trans(Tween.TRANS_LINEAR)
	
	# 2. Movimiento parabólico en eje Y (Subida con EASE_OUT, bajada con EASE_IN)
	var tween_y: Tween = create_tween()
	tween_y.tween_property(rata_instancia, "global_position:y", altura_pico, duracion / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween_y.tween_property(rata_instancia, "global_position:y", destino_cabeza.y, duracion / 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	await tween_xz.finished
	
	# Al aterrizar, cambiar nodo padre (reparent) al Player para anclarla a su cabeza
	if is_instance_valid(rata_instancia) and is_instance_valid(jugador_actual):
		rata_instancia.reparent(jugador_actual)
		rata_instancia.position = Vector3(0, 1.2, 0) # Offset relativo a la cabeza
		rata_en_cabeza = true

# FASE 2: Secuencia de desvanecimiento, scream, explosión tipo globo/cristal y sonido de cristal roto
func _fase_2_desvanecer_y_explotar_rata() -> void:
	if not is_instance_valid(rata_instancia):
		return
		
	desvaneciendo = true
	
	# Animación de interacción del jugador (solo si su modelo la tiene)
	if is_instance_valid(jugador_actual) and jugador_actual.has_method("play_interact"):
		await jugador_actual.play_interact(global_position)
		if not is_instance_valid(rata_instancia):
			desvaneciendo = false
			return
	
	# 1. Reproducir Sonido 2 (byeguys.mp3 - inicio interacción)
	reproducir_sonido(sonido_desvanecer_inicio)
	
	# 2. Delay de 1 segundo
	await get_tree().create_timer(1.0).timeout
	
	# 3. Reproducir Sonido 3 (scream.mp3)
	reproducir_sonido(sonido_desvanecer_scream)
	
	# Esperar el punto culminante del sonido scream
	await get_tree().create_timer(0.6).timeout
	
	# La rata pudo ser eliminada por otro evento durante la espera (p. ej. el jarrón)
	if not is_instance_valid(rata_instancia):
		desvaneciendo = false
		return
	
	# 4. Reproducir sonido de cristal roto / explosión
	reproducir_sonido(sonido_cristal_roto)
	
	# 5. Efecto de hinchado/globo y destello blanco antes de estallar
	var pos_cabeza: Vector3 = rata_instancia.global_position
	var sprite_rata = _obtener_sprite_rata(rata_instancia)
	
	if is_instance_valid(rata_instancia):
		var tween_pop: Tween = create_tween().set_parallel(true)
		tween_pop.tween_property(rata_instancia, "scale", Vector3(1.7, 1.7, 1.7), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if sprite_rata:
			tween_pop.tween_property(sprite_rata, "modulate", Color(3.0, 3.0, 3.0, 1.0), 0.08)
		await tween_pop.finished
		
	# 6. Generar explosión de partículas de cristal en 3D
	_crear_explosion_cristal(pos_cabeza)
	
	# 7. Liberar el nodo de la rata inmediatamente tras la explosión
	if is_instance_valid(rata_instancia):
		rata_instancia.queue_free()
		rata_instancia = null
		
	# 8. Reiniciar estado del cofre para permitir repetir la interacción (bucle)
	esta_abierto = false
	rata_en_cabeza = false
	desvaneciendo = false
	sprite_abierto.hide()
	sprite_cerrado.show()

# Reinicia el cofre cuando la rata desaparece por otro evento (p. ej. se sacrifica contra el jarrón):
# queda cerrado y sin rata para poder repetir el bucle de interacción
func reiniciar_estado() -> void:
	if is_instance_valid(rata_instancia):
		rata_instancia.queue_free()
	rata_instancia = null
	esta_abierto = false
	rata_en_cabeza = false
	desvaneciendo = false
	sprite_abierto.hide()
	sprite_cerrado.show()

# Emisor procedural de partículas para simular cristal o globo explotando
func _crear_explosion_cristal(posicion: Vector3) -> void:
	if not is_inside_tree():
		return
	var tree := get_tree()
	var world: Node = tree.current_scene if tree else null
	if world == null:
		return

	var particulas := CPUParticles3D.new()
	particulas.amount = 35
	particulas.lifetime = 0.6
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	
	particulas.direction = Vector3(0, 1, 0)
	particulas.spread = 180.0
	particulas.gravity = Vector3(0, -9.8, 0)
	particulas.initial_velocity_min = 3.5
	particulas.initial_velocity_max = 7.5
	
	# Malla de fragmentos de cristal brillantes
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.12, 0.12)
	
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.95, 1.0, 0.9)
	mat.emission_enabled = true
	mat.emission = Color(0.7, 0.9, 1.0)
	mat.emission_energy_multiplier = 3.0
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mesh.material = mat
	
	particulas.mesh = mesh
	
	world.add_child(particulas)
	particulas.global_position = posicion
	particulas.emitting = true
	tree.create_timer(particulas.lifetime + 0.2).timeout.connect(particulas.queue_free)

# Función para obtener el nodo Sprite3D dentro de la estructura de la rata
func _obtener_sprite_rata(nodo_rata: Node) -> Sprite3D:
	if nodo_rata is Sprite3D:
		return nodo_rata as Sprite3D
	var sprite = nodo_rata.find_child("Sprite3D", true, false)
	if sprite is Sprite3D:
		return sprite as Sprite3D
	return null

# Reproducción de SFX en el AudioStreamPlayer3D
func reproducir_sonido(stream: AudioStream) -> void:
	if audio_player == null:
		audio_player = get_node_or_null("AudioStreamPlayer3D")
	if audio_player and stream:
		audio_player.bus = &"SFX"
		audio_player.stream = stream
		audio_player.play()

func _obtener_botin() -> Array[Dictionary]:
	var gs = get_node("/root/GameState")
	if clave_botin_pendiente != &"" and gs.progreso.has(clave_botin_pendiente):
		var pendientes: Array[Dictionary] = []
		var cantidades: Dictionary = gs.obtener_progreso(clave_botin_pendiente)
		for id in cantidades:
			pendientes.append({"item": ItemDatabase.obtener_item(id), "cant": cantidades[id]})
		return pendientes
	var items_a_dar: Array[Dictionary] = []
	if item_recompensa:
		items_a_dar.append({"item": item_recompensa, "cant": max(1, cantidad_item)})
	if pool_items:
		var item_pool = pool_items.elegir_item()
		if item_pool:
			var cant_pool = pool_items.elegir_cantidad(item_pool)
			items_a_dar.append({"item": item_pool, "cant": cant_pool})
	
	return items_a_dar


func _entregar_recompensas_cofre() -> void:
	var items_a_dar := _obtener_botin()
	var gs = get_node("/root/GameState")
	var sobrantes: Dictionary = {}
	var entregados_reales: Array[Dictionary] = []
	var partes_texto: Array[String] = []
	for drop in items_a_dar:
		var it: InventoryItem = drop["item"]
		var cant: int = drop["cant"]
		if soltar_como_pickup_3d:
			ItemPickup3D.spawn_en_posicion(
				get_tree().current_scene if get_tree().current_scene else self,
				global_position + Vector3(0.0, 0.6, 0.0),
				it,
				cant,
				Vector3(randf_range(-0.5, 0.5), 2.5, randf_range(-0.5, 0.5))
			)
			entregados_reales.append({"item": it, "cant": cant})
			partes_texto.append("+%d %s" % [cant, it.nombre])
		else:
			var aceptada: int = gs.agregar_item(it, cant)
			if clave_botin_pendiente != &"" and it.categoria == InventoryItem.Categoria.CLAVE and it.cantidad_maxima == 1 and gs.inventario.obtener_cantidad(it.id) == 1 and aceptada == 0:
				partes_texto.append("Ya tienes %s" % it.nombre)
				continue
			if aceptada < cant and clave_botin_pendiente != &"":
				sobrantes[it.id] = int(sobrantes.get(it.id, 0)) + cant - aceptada
			if aceptada > 0:
				entregados_reales.append({"item": it, "cant": aceptada})
				partes_texto.append("+%d %s" % [aceptada, it.nombre])
			elif it != null:
				partes_texto.append("Inventario lleno (%s)" % it.nombre)
	
	if clave_botin_pendiente != &"":
		gs.marcar_progreso(clave_botin_pendiente, sobrantes)
		if not sobrantes.is_empty():
			esta_abierto = false
			sprite_cerrado.show()
			sprite_abierto.hide()
	var resumen: String = "  ·  ".join(partes_texto)
	if not resumen.is_empty() and is_inside_tree():
		preload("res://scripts/vfx/nordic_vfx.gd").emitir(get_parent(), &"recogida", global_position + Vector3.UP * 0.55, 0.9)
		if clave_botin_pendiente == &"":
			_mostrar_texto_flotante_cofre(resumen, global_position + Vector3.UP * 1.1)
	recompensas_entregadas.emit(entregados_reales, resumen)


func _mostrar_texto_flotante_cofre(texto: String, pos_mundo: Vector3) -> void:
	if not is_inside_tree() or get_tree() == null:
		return
	var canvas := CanvasLayer.new()
	canvas.layer = 96
	get_tree().root.add_child(canvas)

	var lbl := Label.new()
	lbl.text = texto
	lbl.add_theme_font_size_override("font_size", 19)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.35))
	lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl.add_theme_constant_override("outline_size", 6)
	canvas.add_child(lbl)

	var cam: Camera3D = get_viewport().get_camera_3d()
	var pos_2d: Vector2 = cam.unproject_position(pos_mundo) if cam else (get_viewport().get_visible_rect().size * 0.5)
	lbl.position = pos_2d - Vector2(110, 24)

	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", pos_2d.y - 68.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.45).set_delay(0.75)
	tw.chain().tween_callback(canvas.queue_free)
