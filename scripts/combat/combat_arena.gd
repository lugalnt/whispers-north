class_name CombatArena
extends Node3D

## Arena de combate RPG estilo Paper Mario.
##
## Diseñada para ser modular y reutilizable:
##   - Gestiona el ciclo de turnos por iniciativa (velocidad).
##   - Soporta N aliados y N enemigos colocándolos en sus marcadores de posición.
##   - Proporciona utilidades para las acciones: comandos de acción (QTE / timing),
##     números de daño flotantes, sacudida de cámara, sonidos y mensajes.
##   - Menú de combate con navegación mediante acciones `ui_*` (soporta teclado y gamepad).
##   - El escenario visual (suelo, fondo, luces, etc.) vive en el nodo $Escenario y es fácil
##     de cambiar o intercambiar por diferentes arenas en el futuro.

signal combate_terminado(resultado: ResultadoCombate)

enum ResultadoCombate { VICTORIA, DERROTA, HUIDA }
enum EstadoTurno { ESPERANDO, TURNO_JUGADOR, SELECCIONANDO_OBJETIVO, ACCION_EN_CURSO, TERMINADO }

@export_group("Referencias")
@export var camara: Camera3D
@export var comando: ComandoAccion
@export var nodo_escenario: Node3D
@export var contenedor_aliados: Node3D
@export var contenedor_enemigos: Node3D
@export var ui_canvas: CanvasLayer

@export_group("Audio")
@export var musica_combate: AudioStream
## Con un sonido personalizado se sustituye el gesto de preparación del arma.
@export var jingle_inicio: AudioStream
@export var sonido_victoria: AudioStream = preload("res://assets/audio/sfx/cadencia_de_logro.wav")
@export var sonido_derrota: AudioStream = preload("res://assets/audio/impactos_fisicos/Audio/impactSoft_heavy_000.ogg")
const PASOS_HUIDA = [
	preload("res://assets/audio/acciones_rpg/Audio/footstep00.ogg"),
	preload("res://assets/audio/acciones_rpg/Audio/footstep01.ogg"),
	preload("res://assets/audio/acciones_rpg/Audio/footstep02.ogg"),
]
@export var sonido_cursor: AudioStream = preload("res://assets/audio/acciones_rpg/Audio/menu_cursor.ogg")

@export_group("Textos de la Interfaz (HUD)")
## Mensaje mostrado al arrancar la batalla en el banner superior.
@export var texto_inicio_combate: String = "¡Empieza el combate!"
## Formato del banner cuando inicia el turno de un combatiente (%s = nombre).
@export var formato_texto_turno: String = "Turno de %s"
## Título del panel de acciones del jugador.
@export var texto_titulo_acciones: String = "ACCIONES"
## Nombre del botón de huida en el menú de acciones.
@export var texto_opcion_huir: String = "Huir"
## Descripción mostrada al colocarse sobre la opción Huir.
@export var texto_descripcion_huir: String = "Escapar del combate y volver al mapa."
## Mensaje mostrado en el banner al ganar el combate.
@export var texto_victoria: String = "¡Victoria!"
## Mensaje mostrado en el banner al caer derrotado.
@export var texto_derrota: String = "Has sido derrotado..."
## Mensaje mostrado en el banner al huir con éxito.
@export var texto_huida: String = "¡Escapaste del combate!"
## Título del panel de recompensas de victoria.
@export var texto_titulo_recompensas: String = "RECOMPENSAS"
## Formato del texto de vida en las barras del HUD (%d / %d HP).
@export var formato_hp: String = "%d / %d HP"

@export_group("Personalización de Arena")
## Textura de fondo personalizada para el escenario de la arena
@export var textura_fondo_custom: Texture2D
## Texto multilínea mostrado en el panel de recompensas tras la victoria
@export_multiline var texto_recompensas: String = "¡Ganaste el combate!\n\n+20 EXP\nObtuviste: [Fragmento de Cerámica Antiguo]"
## Cantidad de experiencia otorgada por la victoria
@export var exp_victoria: int = 20

@export_group("Prueba standalone")
## Si es true y no se pasan battlers externamente, inicializa con jugador y pot por defecto al pulsar F6
@export var auto_iniciar_si_esta_vacio: bool = true
@export var escena_battler_jugador_defecto: PackedScene = preload("res://scenes/combat/battlers/PlayerBattler.tscn")
@export var escena_battler_enemigo_defecto: PackedScene = preload("res://scenes/combat/battlers/PotBattler.tscn")

# Nodos de UI internos
@onready var menu_acciones: Control = $UICanvas/MenuAcciones
@onready var lista_botones: GridContainer = $UICanvas/MenuAcciones/VBox/VBoxBotones
@onready var desc_accion_label: Label = $UICanvas/MenuAcciones/VBox/LabelDescripcion
@onready var banner_turno: Label = $UICanvas/BannerTurno
@onready var selector_objetivo: Control = $UICanvas/SelectorObjetivo
@onready var contenedor_danio: Control = $UICanvas/ContenedorDanio
@onready var hud_aliados: VBoxContainer = $UICanvas/HUD/Aliados
@onready var hud_enemigos: VBoxContainer = $UICanvas/HUD/Enemigos
@onready var panel_recompensas: PanelContainer = $UICanvas/PanelRecompensas
@onready var nivel_resultado: Label = $UICanvas/PanelRecompensas/MarginContainer/VBox/Nivel
@onready var barra_resultado: ProgressBar = $UICanvas/PanelRecompensas/MarginContainer/VBox/Experiencia
@onready var falta_resultado: Label = $UICanvas/PanelRecompensas/MarginContainer/VBox/FaltaExp
@onready var label_recompensas: Label = $UICanvas/PanelRecompensas/MarginContainer/VBox/LabelTexto
@onready var reproductor_musica: AudioStreamPlayer = $MusicaPlayer

@export var permitir_huida: bool = true
var intentos_huida_fallidos: int = 0
var azar_combate := RandomNumberGenerator.new()

var aliados: Array[Battler] = []
var enemigos: Array[Battler] = []
var todos_los_battlers: Array[Battler] = []

var _estado: EstadoTurno = EstadoTurno.ESPERANDO
var _battler_actual: Battler = null
var _accion_seleccionada: BattlerAction = null
var _indice_objetivo: int = 0
var _objetivos_validos: Array[Battler] = []

var _opciones_menu: Array = []
var _menu_objetos: bool = false
var _menu_habilidades: bool = false
var _battler_menu: Battler
var _pagina_habilidades: int = 0
var _pagina_objetos: int = 0
var _botones_menu: Array[Button] = []
var _indice_menu_accion: int = 0
var _seleccion_menu_resultado = null
var _paneles_hud: Dictionary = {}

var _cam_pos_original: Vector3
var _jugador_mundo_ref: Node = null
var _jingle_reproducido: bool = false

func _ready() -> void:
	azar_combate.randomize()
	if get_tree().current_scene == self or get_parent() == get_tree().root:
		preload("res://scripts/combat/entorno_arena.gd").iluminar(self, "bosque")
	_configurar_marcos_menu()
	_crear_profundidad_y_sombras()
	for visual in $Escenario/DecoracionNueva.find_children("*", "Sprite3D", true, false):
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		visual.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	if camara:
		_cam_pos_original = camara.transform.origin
	if hud_aliados == null:
		hud_aliados = get_node_or_null("UICanvas/HUD/Aliados")
	if hud_enemigos == null:
		hud_enemigos = get_node_or_null("UICanvas/HUD/Enemigos")
	selector_objetivo.hide()
	menu_acciones.hide()
	banner_turno.hide()
	panel_recompensas.hide()

	_aplicar_textos_hud()

	if textura_fondo_custom != null and nodo_escenario != null:
		var fondo_sprite: Sprite3D = nodo_escenario.get_node_or_null("FondoSprite") as Sprite3D
		if fondo_sprite:
			fondo_sprite.texture = textura_fondo_custom

	if auto_iniciar_si_esta_vacio and get_tree().current_scene == self and aliados.is_empty() and enemigos.is_empty():
		inicializar([escena_battler_jugador_defecto], [escena_battler_enemigo_defecto], null)
		comenzar_combate.call_deferred()
	elif not aliados.is_empty() or not enemigos.is_empty():
		var gs = _obtener_game_state()
		if gs and gs.stats:
			for a in aliados:
				if a.controlado_por_jugador:
					a.stats.max_hp = gs.stats.max_hp
					a.stats.ataque = gs.stats.ataque
					a.stats.defensa = gs.stats.defensa
					a.stats.velocidad = gs.stats.velocidad
					if not gs.nombre_jugador.is_empty():
						a.nombre = gs.nombre_jugador
					if gs.hp_actual > 0:
						a.hp = clamp(gs.hp_actual, 1, a.stats.max_hp)
		_reconstruir_hud()

func _process(_delta: float) -> void:
	if _estado == EstadoTurno.SELECCIONANDO_OBJETIVO and _objetivos_validos.size() > 0:
		_actualizar_posicion_selector()

# ---------------------------------------------------------------------------
# Inicialización y preparación de la batalla
# ---------------------------------------------------------------------------

## Aplica los textos del inspector a los nodos de la interfaz
func _aplicar_textos_hud() -> void:
	if banner_turno:
		banner_turno.text = texto_inicio_combate
	if menu_acciones:
		var lbl_titulo_menu: Label = menu_acciones.get_node_or_null("VBox/LabelTitulo") as Label
		if lbl_titulo_menu:
			lbl_titulo_menu.text = texto_titulo_acciones
	if panel_recompensas:
		var lbl_titulo_rec: Label = panel_recompensas.get_node_or_null("MarginContainer/VBox/LabelTitulo") as Label
		if lbl_titulo_rec:
			lbl_titulo_rec.text = texto_titulo_recompensas
		if label_recompensas:
			label_recompensas.text = texto_recompensas

## Permite a EncuentroCombate o triggers externos configurar música, fondo, recompensas y textos dinámicamente
func aplicar_configuracion_encuentro(
	musica: AudioStream = null,
	fondo: Texture2D = null,
	texto_rec: String = "",
	exp_rec: int = -1,
	jingle: AudioStream = null,
	txt_inicio: String = "",
	txt_victoria: String = "",
	txt_derrota: String = "",
	txt_huida: String = "",
	txt_titulo_rec: String = ""
) -> void:
	if musica != null:
		musica_combate = musica
	if jingle != null:
		jingle_inicio = jingle
	if fondo != null and nodo_escenario != null:
		var fondo_sprite: Sprite3D = nodo_escenario.get_node_or_null("FondoSprite") as Sprite3D
		if fondo_sprite:
			fondo_sprite.texture = fondo
	if not texto_rec.is_empty():
		texto_recompensas = texto_rec
	if exp_rec >= 0:
		exp_victoria = exp_rec
	if not txt_inicio.is_empty():
		texto_inicio_combate = txt_inicio
	if not txt_victoria.is_empty():
		texto_victoria = txt_victoria
	if not txt_derrota.is_empty():
		texto_derrota = txt_derrota
	if not txt_huida.is_empty():
		texto_huida = txt_huida
	if not txt_titulo_rec.is_empty():
		texto_titulo_recompensas = txt_titulo_rec

	_aplicar_textos_hud()

## Configura la arena instanciando aliados y enemigos.
## Si jugador_mundo se pasa, los battlers con `copiar_sprite_del_jugador` usan su textura actual.
func inicializar(escenas_aliados: Array, escenas_enemigos: Array, jugador_mundo: Node = null, factor_vida_enemiga: float = 1.0) -> void:
	_jugador_mundo_ref = jugador_mundo

	# Limpiar battlers anteriores si los hubiera (evita duplicados)
	for a in aliados:
		if is_instance_valid(a):
			a.queue_free()
	aliados.clear()
	for e in enemigos:
		if is_instance_valid(e):
			e.queue_free()
	enemigos.clear()

	# Instanciar Aliados
	for i in range(escenas_aliados.size()):
		var escena: PackedScene = escenas_aliados[i] as PackedScene
		if escena == null:
			continue
		var battler: Battler = escena.instantiate() as Battler
		contenedor_aliados.add_child(battler)
		battler.inicializar_stats()
		battler.bando = Battler.Bando.ALIADO
		# Sincronizar stats y vida inicial con GameState si es el jugador
		if battler.controlado_por_jugador:
			var gs = _obtener_game_state()
			if gs:
				if gs.stats != null:
					if battler.stats == null:
						battler.stats = BattlerStats.new()
					else:
						battler.stats = battler.stats.duplicate()
					battler.stats.max_hp = gs.stats.max_hp
					battler.stats.ataque = gs.stats.ataque
					battler.stats.defensa = gs.stats.defensa
					battler.stats.velocidad = gs.stats.velocidad
					battler.stats.probabilidad_critico = gs.stats.probabilidad_critico
					battler.stats.multiplicador_critico = gs.stats.multiplicador_critico
				if not gs.nombre_jugador.is_empty():
					battler.nombre = gs.nombre_jugador
				if gs.hp_actual > 0:
					battler.hp = clamp(gs.hp_actual, 1, battler.stats.max_hp)
				else:
					battler.hp = battler.stats.max_hp
				var arma: InventoryItem = gs.obtener_equipo(InventoryItem.Ranura.ARMA)
				if arma != null:
					var ataque = preload("res://scripts/combat/acciones/accion_arma.gd").new()
					ataque.configurar(arma)
					battler.acciones = battler.acciones.duplicate()
					if battler.acciones.is_empty(): battler.acciones.append(ataque)
					else: battler.acciones[0] = ataque
				battler.acciones = battler.acciones.duplicate()
				if gs.tiene_progreso(&"habilidad.vision"):
					_asegurar_accion_desbloqueada(battler, "res://scripts/combat/acciones/accion_analizar.gd")
				# Cargar acciones desbloqueadas por NPCs o misiones
				if gs.has_method("tiene_accion") and gs.tiene_accion("barrida_vortice"):
					_asegurar_accion_desbloqueada(battler, "res://scripts/combat/acciones/accion_barrida_vortice.gd")
		if battler.copiar_sprite_del_jugador and jugador_mundo != null:
			battler.copiar_sprite_de(jugador_mundo)
		aliados.append(battler)
		battler.hp_cambiado.connect(_on_battler_hp_cambiado.bind(battler))
		battler.derrotado.connect(_on_battler_derrotado.bind(battler))

	# Instanciar Enemigos
	for i in range(escenas_enemigos.size()):
		var escena: PackedScene = escenas_enemigos[i] as PackedScene
		if escena == null:
			continue
		var battler: Battler = escena.instantiate() as Battler
		contenedor_enemigos.add_child(battler)
		if factor_vida_enemiga != 1.0:
			battler.stats = battler.stats.duplicate()
			battler.stats.max_hp = maxi(1, roundi(battler.stats.max_hp * factor_vida_enemiga))
		battler.inicializar_stats()
		battler.bando = Battler.Bando.ENEMIGO
		enemigos.append(battler)
		battler.hp_cambiado.connect(_on_battler_hp_cambiado.bind(battler))
		battler.derrotado.connect(_on_battler_derrotado.bind(battler))

	# Posicionar aliados y enemigos con adaptación de encuadre por proyección de cámara
	_posicionar_combatientes_inicial()
	_ajustar_encuadre_camara_y_combatientes()

	_reconstruir_hud()

func _asegurar_accion_desbloqueada(battler: Battler, ruta_script: String) -> void:
	for a in battler.acciones:
		if a and a.get_script() and a.get_script().resource_path == ruta_script:
			return
	var script_accion = load(ruta_script)
	if script_accion:
		var nueva_accion: BattlerAction = script_accion.new()
		battler.acciones.append(nueva_accion)

func _posicionar_combatientes_inicial() -> void:
	_colocar_formacion(aliados, -1.0)
	_colocar_formacion(enemigos, 1.0)

## Filas en profundidad y columnas escalonadas: cada unidad conserva su espacio.
## El trío forma un zigzag; grupos mayores abren otra columna cada tres unidades.
func _colocar_formacion(bando: Array[Battler], lado: float) -> void:
	var filas: int = mini(bando.size(), 3)
	for i in range(bando.size()):
		var fila: int = i % filas
		var columna: int = i / filas
		var profundidad: float = (float(fila) - float(filas - 1) * 0.5) * 2.8
		var escalon: float = 1.5 if fila % 2 == 1 else 0.0
		var b: Battler = bando[i]
		b.position = Vector3(lado * (2.7 + columna * 2.8 + escalon), 0.0, profundidad)
		b.posicion_base = b.global_position if b.is_inside_tree() else b.position
		b.mirar_al_frente()

## Proyecta un punto 3D del mundo a coordenadas 2D en pantalla basándose en la cámara y resolución
func proyectar_posicion_pantalla(pos_3d: Vector3, tam_pantalla: Vector2) -> Vector2:
	if camara == null:
		return tam_pantalla * 0.5
	
	# Si unproject_position está disponible en el entorno y da coordenadas válidas, usarlo
	if camara.is_inside_tree():
		var p_unproj: Vector2 = camara.unproject_position(pos_3d)
		if p_unproj.length_squared() > 1.0:
			return p_unproj
	
	# Cálculo analítico directo de perspectiva (consistente en cualquier resolución, aspecto y modo headless)
	var cam_xform: Transform3D = camara.global_transform if camara.is_inside_tree() else camara.transform
	if absf(cam_xform.basis.determinant()) < 0.0001:
		return tam_pantalla * 0.5
	var p_cam: Vector3 = cam_xform.affine_inverse() * pos_3d
	var dist_z: float = -p_cam.z
	if dist_z <= 0.05:
		return Vector2(-9999.0, -9999.0)
	
	var fov_rad: float = deg_to_rad(camara.fov)
	var h_half: float = dist_z * tan(fov_rad * 0.5)
	var aspect: float = tam_pantalla.x / maxf(1.0, tam_pantalla.y)
	var w_half: float = h_half * aspect
	
	var ndc_x: float = p_cam.x / w_half
	var ndc_y: float = -p_cam.y / h_half
	
	return Vector2(
		(ndc_x * 0.5 + 0.5) * tam_pantalla.x,
		(ndc_y * 0.5 + 0.5) * tam_pantalla.y
	)

## Comprueba mediante proyección 3D a 2D en pantalla que todos los combatientes (aliados y enemigos)
## quepan dentro de los márgenes visibles de la resolución de la cámara, ajustando su espaciado y/o alejando la cámara.
func _ajustar_encuadre_camara_y_combatientes() -> void:
	if camara == null:
		return
	
	var vp := get_viewport()
	var tam_pantalla: Vector2 = vp.get_visible_rect().size if vp else Vector2(1152, 648)
	if tam_pantalla.x <= 10.0 or tam_pantalla.y <= 10.0:
		tam_pantalla = Vector2(1152, 648)
	
	# Márgenes de seguridad dentro de la resolución de pantalla (6% a 90%)
	var margen_izq: float = tam_pantalla.x * 0.06
	var margen_der: float = tam_pantalla.x * 0.90
	var margen_arr: float = tam_pantalla.y * 0.07
	var margen_aba: float = tam_pantalla.y * 0.91
	
	var todos: Array[Battler] = []
	todos.append_array(aliados)
	todos.append_array(enemigos)
	
	for iteracion in range(8):
		var fuera_derecha: float = 0.0
		var fuera_izquierda: float = 0.0
		var fuera_arriba: float = 0.0
		var fuera_abajo: float = 0.0
		
		for b in todos:
			if not is_instance_valid(b):
				continue
			var pos_b: Vector3 = b.global_position if b.is_inside_tree() else b.position
			var r: float = b.radio if "radio" in b else 0.6
			var h: float = b.altura if "altura" in b else 1.4
			
			var puntos: Array[Vector3] = [
				pos_b,
				pos_b + Vector3(-r * 1.1, 0.0, 0.0),
				pos_b + Vector3(r * 1.1, 0.0, 0.0),
				pos_b + Vector3(0.0, h * 1.1, 0.0),
			]
			
			for pt in puntos:
				var p2d: Vector2 = proyectar_posicion_pantalla(pt, tam_pantalla)
				if p2d.x < -9000.0:
					fuera_derecha = maxf(fuera_derecha, 50.0)
					continue
				if p2d.x > margen_der:
					fuera_derecha = maxf(fuera_derecha, p2d.x - margen_der)
				if p2d.x < margen_izq:
					fuera_izquierda = maxf(fuera_izquierda, margen_izq - p2d.x)
				if p2d.y < margen_arr:
					fuera_arriba = maxf(fuera_arriba, margen_arr - p2d.y)
				if p2d.y > margen_aba:
					fuera_abajo = maxf(fuera_abajo, p2d.y - margen_aba)
		
		if fuera_derecha <= 1.0 and fuera_izquierda <= 1.0 and fuera_arriba <= 1.0 and fuera_abajo <= 1.0:
			break
		
		if fuera_derecha > 1.0:
			camara.position += camara.transform.basis.z * 0.35
		
		if fuera_izquierda > 1.0:
			camara.position += camara.transform.basis.z * 0.35
		
		if fuera_arriba > 1.0:
			camara.position += camara.transform.basis.z * 0.25 + Vector3.UP * 0.15
		
		if fuera_abajo > 1.0:
			camara.position += camara.transform.basis.z * 0.25 - Vector3.UP * 0.1

	# Asegurar que el suelo y el fondo se extiendan lo suficiente cuando se aleja o escala la cámara
	# para evitar que se vea como una plataforma flotante en el vacío.
	if nodo_escenario:
		var dist_extra: float = maxf(0.0, camara.position.z - 6.47)
		var suelo = nodo_escenario.get_node_or_null("PlataformaSuelo") as Node3D
		if suelo and is_instance_valid(suelo):
			var escala_suelo: float = 1.0 + dist_extra * 0.3
			suelo.scale = Vector3(escala_suelo, 1.0, 1.0)
			suelo.position.z = 36.0 # Suelo continuo hasta -24 bajo el bosque.
		var fondo = nodo_escenario.get_node_or_null("FondoSprite") as Node3D
		if fondo and is_instance_valid(fondo):
			var escala_fondo: float = 4.5 * (1.0 + dist_extra * 0.02)
			fondo.scale = Vector3(escala_fondo, escala_fondo, 1.0)
			fondo.position = Vector3(0, 0.0, -32.0)

	for b in todos:
		if is_instance_valid(b):
			b.posicion_base = b.global_position if b.is_inside_tree() else b.position
	_cam_pos_original = camara.transform.origin

func reproducir_inicio(personalizado: AudioStream = null) -> void:
	if _jingle_reproducido:
		return
	_jingle_reproducido = true
	var sonido := personalizado if personalizado != null else jingle_inicio
	var volumen := 0.0
	if sonido == null:
		var gs = _obtener_game_state()
		if gs and (gs.esta_equipado("espada_corta") or gs.esta_equipado("mandoble_ruinas")):
			sonido = preload("res://assets/audio/acciones_rpg/Audio/drawKnife3.ogg")
			volumen = 8.0
		else:
			sonido = preload("res://assets/audio/acciones_rpg/Audio/cloth3.ogg")
			volumen = -4.0
	get_node("/root/DirectorAudio").reproducir(sonido, 3, volumen, "", 0.06, self)

## Arranca el combate y comienza el bucle de turnos
func comenzar_combate() -> void:
	if camara:
		camara.make_current()
	reproducir_inicio()
	if musica_combate:
		reproductor_musica.bus = &"MusicCombat"
		reproductor_musica.stream = musica_combate
		reproductor_musica.play()

	await mostrar_mensaje(texto_inicio_combate, 1.0)
	_bucle_de_turnos()

# ---------------------------------------------------------------------------
# Bucle principal de turnos (estilo Open-RPG + Paper Mario)
# ---------------------------------------------------------------------------

func _bucle_de_turnos() -> void:
	while true:
		# Comprobar condiciones de fin
		if _todos_muertos(aliados):
			await _finalizar_derrota()
			return
		if _todos_muertos(enemigos):
			await _finalizar_victoria()
			return

		# Ordenar combatientes vivos por velocidad descendente
		todos_los_battlers.clear()
		for a in aliados:
			if a.esta_vivo():
				todos_los_battlers.append(a)
		for e in enemigos:
			if e.esta_vivo():
				todos_los_battlers.append(e)

		todos_los_battlers.sort_custom(func(a: Battler, b: Battler) -> bool:
			return prioridad_iniciativa(a, b)
		)

		for battler in todos_los_battlers:
			if not battler.esta_vivo():
				continue
			if _todos_muertos(enemigos) or _todos_muertos(aliados):
				break

			if battler.consumir_aturdimiento():
				await mostrar_mensaje("%s está aturdido y pierde esta acción." % battler.nombre, 0.8)
				continue
			_battler_actual = battler

			if battler.controlado_por_jugador:
				var resuelto_exitoso: bool = await _procesar_turno_jugador(battler)
				if not resuelto_exitoso:
					# Si eligió huir o terminó por otra vía
					return
			else:
				await _procesar_turno_ia(battler)

			battler.terminar_turno()
			await esperar(0.3)

# ---------------------------------------------------------------------------
# Turno del Jugador
# ---------------------------------------------------------------------------

var tutorial_inicial := false
var _tutorial_ataque_visto := false
var _tutorial_bloqueo_visto := false

func _procesar_turno_jugador(battler: Battler) -> bool:
	if tutorial_inicial and not _tutorial_ataque_visto:
		_tutorial_ataque_visto = true
		await mostrar_mensaje("Elige Atacar. Pulsa el botón cuando el anillo alcance el centro dorado.", 4.0)
	_estado = EstadoTurno.TURNO_JUGADOR
	await mostrar_mensaje(formato_texto_turno % battler.nombre, 0.7)

	# Preparar menú de acciones
	_crear_botones_acciones(battler)
	menu_acciones.show()

	# Esperar a que el jugador tome una decisión (señal o await)
	var decision_tomada: bool = false
	while not decision_tomada:
		var accion_o_huida = await _esperar_seleccion_menu()
		if accion_o_huida is String and accion_o_huida == "huir":
			menu_acciones.hide()
			if not permitir_huida:
				await mostrar_mensaje("No puedes huir de este encuentro.", 0.7)
				menu_acciones.show()
				continue
			var escapado: bool = await _intentar_huida()
			return not escapado
		elif accion_o_huida is InventoryItem:
			menu_acciones.hide()
			var seleccion := BattlerAction.new()
			seleccion.objetivo = BattlerAction.Objetivo.ALIADO
			var receptor: Battler = await _elegir_objetivo(seleccion)
			if receptor != null:
				var curacion: int = usar_consumible_combate(accion_o_huida.id, receptor)
				if curacion > 0:
					_estado = EstadoTurno.ACCION_EN_CURSO
					mostrar_texto(receptor, "+%d HP" % curacion, Color.GREEN)
					await mostrar_mensaje("%s recupera %d HP." % [receptor.nombre, curacion], 0.7)
					decision_tomada = true
					continue
				await mostrar_mensaje("No se puede usar: salud completa u objeto no disponible.", 0.8)
			_estado = EstadoTurno.TURNO_JUGADOR
			_crear_menu_objetos()
			menu_acciones.show()
		elif accion_o_huida is String and accion_o_huida == "habilidades":
			_pagina_habilidades = 0
			_crear_menu_habilidades()
		elif accion_o_huida is String and accion_o_huida == "mas_habilidades":
			_pagina_habilidades += 1
			_crear_menu_habilidades()
		elif accion_o_huida is String and accion_o_huida == "objetos":
			_pagina_objetos = 0
			_crear_menu_objetos()
		elif accion_o_huida is String and accion_o_huida == "siguiente":
			_pagina_objetos += 1
			_crear_menu_objetos()
		elif accion_o_huida is String and accion_o_huida == "volver":
			_crear_botones_acciones(battler)
		elif accion_o_huida is BattlerAction:
			_accion_seleccionada = accion_o_huida
			if _accion_seleccionada.requiere_elegir_objetivo():
				menu_acciones.hide()
				var objetivo: Battler = await _elegir_objetivo(_accion_seleccionada)
				if objetivo == null:
					# Canceló la selección de objetivo: vuelve al menú de acciones
					_estado = EstadoTurno.TURNO_JUGADOR
					menu_acciones.show()
					_actualizar_resaltado_menu()
					continue
				else:
					decision_tomada = true
					_estado = EstadoTurno.ACCION_EN_CURSO
					await _accion_seleccionada.ejecutar(battler, [objetivo], self)
			else:
				decision_tomada = true
				menu_acciones.hide()
				_estado = EstadoTurno.ACCION_EN_CURSO
				var objs: Array[Battler] = []
				if _accion_seleccionada.objetivo == BattlerAction.Objetivo.TODOS_ENEMIGOS:
					for e in enemigos:
						if e.esta_vivo():
							objs.append(e)
				else:
					objs = [battler]
				await _accion_seleccionada.ejecutar(battler, objs, self)

	_estado = EstadoTurno.ESPERANDO
	return true

## Devuelve HP restaurados; una selección inválida no gasta objeto ni turno.
func usar_consumible_combate(item_id: String, receptor: Battler) -> int:
	var gs = _obtener_game_state()
	if gs == null or not is_instance_valid(receptor) or receptor not in aliados:
		return 0
	if not receptor.esta_vivo() or receptor.hp >= receptor.stats.max_hp:
		return 0
	var item: InventoryItem = gs.inventario.obtener_item(item_id)
	if item == null or not item.puede_usarse():
		return 0
	if not gs.inventario.quitar(item_id, 1):
		return 0
	var restaurado: int = receptor.curar(item.curacion_hp)
	_sincronizar_estado_global()
	return restaurado

func _configurar_marcos_menu() -> void:
	var tema: Theme = menu_acciones.theme.duplicate()
	for estado in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		var original: StyleBoxTexture = tema.get_stylebox(estado, "Button") as StyleBoxTexture
		var estilo := preload("res://scripts/ui/marco_nordico.gd").crear(original.texture, 216, Vector2(40, 32), Vector2(44, 16))
		estilo.modulate_color = original.modulate_color
		tema.set_stylebox(estado, "Button", estilo)
	menu_acciones.theme = tema
	var panel: StyleBoxTexture = tema.get_stylebox("panel", "PanelContainer") as StyleBoxTexture
	menu_acciones.add_theme_stylebox_override("panel", preload("res://scripts/ui/marco_nordico.gd").crear(panel.texture, 400, Vector2(78, 78), Vector2(64, 48)))
	get_viewport().size_changed.connect(_ajustar_ancho_menu)
	_ajustar_ancho_menu()

func _ajustar_ancho_menu() -> void:
	var ancho: float = minf(760.0, get_viewport().get_visible_rect().size.x - 48.0)
	menu_acciones.offset_left = -ancho * 0.5
	menu_acciones.offset_right = ancho * 0.5

func _crear_botones_acciones(battler: Battler) -> void:
	_menu_objetos = false
	_menu_habilidades = false
	_battler_menu = battler
	_opciones_menu = ["atacar", "habilidades", "objetos", "huir"]
	menu_acciones.get_node("VBox/LabelTitulo").text = texto_titulo_acciones
	_renderizar_botones_menu()

func _crear_menu_habilidades() -> void:
	_menu_objetos = false
	_menu_habilidades = true
	_opciones_menu.clear()
	var cantidad: int = maxi(0, _battler_menu.acciones.size() - 1)
	var paginas: int = maxi(1, ceili(cantidad / 2.0))
	_pagina_habilidades %= paginas
	for i in range(1 + _pagina_habilidades * 2, mini(_battler_menu.acciones.size(), 3 + _pagina_habilidades * 2)):
		_opciones_menu.append(_battler_menu.acciones[i])
	if paginas > 1:
		_opciones_menu.append("mas_habilidades")
	_opciones_menu.append("volver")
	menu_acciones.get_node("VBox/LabelTitulo").text = "HABILIDADES %d/%d" % [_pagina_habilidades + 1, paginas] if cantidad > 0 else "SIN HABILIDADES DESBLOQUEADAS"
	_renderizar_botones_menu()

func _crear_menu_objetos() -> void:
	_menu_habilidades = false
	_menu_objetos = true
	_opciones_menu.clear()
	var consumibles: Array[InventoryItem] = []
	var gs = _obtener_game_state()
	if gs != null:
		for registro in gs.inventario.obtener_lista_items():
			var item: InventoryItem = registro["item"]
			if item.puede_usarse() and registro["cantidad"] > 0:
				consumibles.append(item)
	var paginas: int = maxi(1, ceili(consumibles.size() / 2.0))
	_pagina_objetos = _pagina_objetos % paginas
	for i in range(_pagina_objetos * 2, mini(consumibles.size(), _pagina_objetos * 2 + 2)):
		_opciones_menu.append(consumibles[i])
	if paginas > 1:
		_opciones_menu.append("siguiente")
	_opciones_menu.append("volver")
	menu_acciones.get_node("VBox/LabelTitulo").text = "OBJETOS %d/%d" % [_pagina_objetos + 1, paginas] if not consumibles.is_empty() else "SIN CONSUMIBLES"
	_renderizar_botones_menu()

func _renderizar_botones_menu() -> void:
	var submenu: bool = _menu_objetos or _menu_habilidades
	menu_acciones.get_node("VBox/LabelTitulo").visible = submenu
	menu_acciones.get_node("VBox/HSeparator").visible = submenu
	desc_accion_label.visible = submenu
	for c in lista_botones.get_children():
		lista_botones.remove_child(c)
		c.queue_free()
	_botones_menu.clear()
	for i in range(_opciones_menu.size()):
		var btn: Button = Button.new()
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size.y = 64
		btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.add_theme_font_size_override("font_size", 16)
		btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		
		# Conectar eventos de ratón
		var idx: int = i
		btn.mouse_entered.connect(func(): _seleccionar_indice_menu(idx, false))
		btn.pressed.connect(func(): _confirmar_opcion_menu(idx))
		
		lista_botones.add_child(btn)
		_botones_menu.append(btn)

	_indice_menu_accion = 0
	_actualizar_resaltado_menu()

func _seleccionar_indice_menu(nuevo_indice: int, reproducir_sfx: bool = true) -> void:
	if _botones_menu.is_empty():
		return
	var idx_valido: int = clampi(nuevo_indice, 0, _botones_menu.size() - 1)
	if _indice_menu_accion != idx_valido and reproducir_sfx:
		reproducir_sonido(sonido_cursor)
	_indice_menu_accion = idx_valido
	_actualizar_resaltado_menu()

func _actualizar_resaltado_menu() -> void:
	for i in range(_botones_menu.size()):
		var btn: Button = _botones_menu[i]
		var opcion = _opciones_menu[i]
		var nombre_base: String = ""
		var descripcion: String = ""
		if opcion is BattlerAction:
			nombre_base = opcion.nombre
			descripcion = opcion.descripcion
			if opcion.get_script().resource_path == "res://scripts/combat/acciones/accion_analizar.gd":
				var gs = _obtener_game_state()
				for enemigo in enemigos:
					var informe: String = str(gs.obtener_progreso(StringName("informe.enemigo."+str(enemigo.id_analisis)), ""))
					if enemigo.esta_vivo() and not informe.is_empty():
						descripcion = informe
						break
		elif opcion is InventoryItem:
			nombre_base = "%s ×%d" % [opcion.nombre, _obtener_game_state().inventario.obtener_cantidad(opcion.id)]
			descripcion = "Restaura hasta %d HP a un aliado vivo. Consume un turno. Cancelar no gasta objetos." % opcion.curacion_hp
		else:
			nombre_base = {"atacar": "Atacar", "habilidades": "Habilidades", "mas_habilidades": "Más habilidades", "huir": texto_opcion_huir, "objetos": "Objetos", "volver": "Volver", "siguiente": "Más objetos"}.get(opcion, "")
			descripcion = texto_descripcion_huir if opcion == "huir" else "Confirmar selecciona. Cancelar vuelve sin gastar el turno."
		if opcion is String and opcion == "huir":
			nombre_base = "%s (%d%%)" % [texto_opcion_huir, roundi(probabilidad_huida() * 100)] if permitir_huida else "Huida bloqueada"
			descripcion = "Si falla, consumes el turno. La probabilidad aumenta tras cada fallo." if permitir_huida else "No se puede huir de este encuentro."
		if i == _indice_menu_accion:
			btn.text = "▶  " + nombre_base
			btn.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
			desc_accion_label.text = descripcion
		else:
			btn.text = "    " + nombre_base
			btn.remove_theme_color_override("font_color")

func _confirmar_opcion_menu(indice: int) -> void:
	if _seleccion_menu_resultado != null:
		return
	if indice >= 0 and indice < _opciones_menu.size():
		reproducir_sonido(sonido_cursor)
		var opcion = _opciones_menu[indice]
		if opcion is String and opcion == "huir" and not permitir_huida: return
		if opcion is String and opcion == "atacar":
			if _battler_menu.acciones.is_empty(): return
			opcion = _battler_menu.acciones[0]
		_seleccion_menu_resultado = opcion

func _esperar_seleccion_menu():
	_seleccion_menu_resultado = null
	while _seleccion_menu_resultado == null:
		await get_tree().process_frame
	var res = _seleccion_menu_resultado
	_seleccion_menu_resultado = null
	return res

# ---------------------------------------------------------------------------
# Selección de Objetivo
# ---------------------------------------------------------------------------

var _seleccion_objetivo_terminada: bool = false
var _objetivo_elegido: Battler = null

func _elegir_objetivo(accion: BattlerAction) -> Battler:
	_estado = EstadoTurno.SELECCIONANDO_OBJETIVO
	_objetivos_validos.clear()

	var grupo: Array[Battler] = enemigos if accion.objetivo == BattlerAction.Objetivo.ENEMIGO else aliados
	for b in grupo:
		if b.esta_vivo():
			_objetivos_validos.append(b)

	if _objetivos_validos.is_empty():
		return null

	_indice_objetivo = 0
	var pistas := preload("res://scripts/ui/input_hints.gd")
	var mando := _menu_con_mando
	banner_turno.text = "[%s] Confirmar   ·   [%s] Volver" % [pistas.accion(&"interact", mando), pistas.accion(&"ui_cancel", mando)]
	banner_turno.modulate.a = 1.0
	banner_turno.show()
	selector_objetivo.show()
	_actualizar_posicion_selector()

	_seleccion_objetivo_terminada = false
	_objetivo_elegido = null

	while not _seleccion_objetivo_terminada:
		await get_tree().process_frame

	selector_objetivo.hide()
	banner_turno.hide()
	return _objetivo_elegido

# Un movimiento deliberado produce un paso, incluso si el mando envía ruido
# en ambos ejes mientras la palanca permanece inclinada.
var _inclinacion := Vector2.ZERO
var _paso_stick_consumido := false
var _menu_con_mando := false

func _input(event: InputEvent) -> void:
	# Escape también abre la pausa del mundo. La selección activa tiene prioridad.
	if event.is_action_pressed("ui_cancel") and (_estado == EstadoTurno.SELECCIONANDO_OBJETIVO or (_estado == EstadoTurno.TURNO_JUGADOR and (_menu_habilidades or _menu_objetos))):
		_unhandled_input(event)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo(): return
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		_menu_con_mando = true
	elif event is InputEventKey or event is InputEventMouseButton:
		_menu_con_mando = false
	if event is InputEventJoypadMotion:
		match event.axis:
			JOY_AXIS_LEFT_X: _inclinacion.x = event.axis_value
			JOY_AXIS_LEFT_Y: _inclinacion.y = event.axis_value
			_: return
		if maxf(absf(_inclinacion.x), absf(_inclinacion.y)) < 0.28:
			_paso_stick_consumido = false
		if _paso_stick_consumido or absf(event.axis_value) < 0.60:
			return
		if _estado in [EstadoTurno.TURNO_JUGADOR, EstadoTurno.SELECCIONANDO_OBJETIVO]:
			_paso_stick_consumido = true

	var direccion := Vector2i.ZERO
	var exacto := event is InputEventJoypadMotion
	for lado: String in ["up", "down", "left", "right"]:
		if event.is_action_pressed("ui_" + lado, false, exacto) or event.is_action_pressed("move_" + lado, false, exacto):
			match lado:
				"up": direccion = Vector2i.UP
				"down": direccion = Vector2i.DOWN
				"left": direccion = Vector2i.LEFT
				"right": direccion = Vector2i.RIGHT
			break
	var cancelar := event.is_action_pressed("ui_cancel")
	var confirmar := event.is_action_pressed("ui_accept") or event.is_action_pressed("interact")
	if _estado == EstadoTurno.TURNO_JUGADOR and not _botones_menu.is_empty():
		if cancelar and (_menu_objetos or _menu_habilidades):
			_seleccion_menu_resultado = "volver"
		elif confirmar:
			_confirmar_opcion_menu(_indice_menu_accion)
		elif direccion != Vector2i.ZERO:
			var columna := _indice_menu_accion % 2 + direccion.x
			var indice := _indice_menu_accion + direccion.x + 2 * direccion.y
			if columna >= 0 and columna < 2 and indice >= 0 and indice < _botones_menu.size():
				_seleccionar_indice_menu(indice, true)
		else:
			return
	elif _estado == EstadoTurno.SELECCIONANDO_OBJETIVO and not _seleccion_objetivo_terminada:
		if cancelar:
			_objetivo_elegido = null
			_seleccion_objetivo_terminada = true
		elif confirmar and not _objetivos_validos.is_empty():
			reproducir_sonido(sonido_cursor)
			_objetivo_elegido = _objetivos_validos[_indice_objetivo]
			_seleccion_objetivo_terminada = true
		elif direccion != Vector2i.ZERO:
			_cambiar_objetivo(direccion.x + direccion.y)
		else:
			return
	else:
		return
	get_viewport().set_input_as_handled()

func _cambiar_objetivo(direccion: int) -> void:
	if _objetivos_validos.is_empty():
		return
	_indice_objetivo = (_indice_objetivo + direccion) % _objetivos_validos.size()
	if _indice_objetivo < 0:
		_indice_objetivo = _objetivos_validos.size() - 1
	reproducir_sonido(sonido_cursor)
	_actualizar_posicion_selector()

func _actualizar_posicion_selector() -> void:
	if _indice_objetivo < 0 or _indice_objetivo >= _objetivos_validos.size():
		return
	var b: Battler = _objetivos_validos[_indice_objetivo]
	var pos_cabeza: Vector3 = b.punto_cabeza() + Vector3.UP * 0.4
	var pantalla: Vector2 = a_pantalla(pos_cabeza)
	selector_objetivo.position = pantalla - selector_objetivo.size * 0.5

# ---------------------------------------------------------------------------
# Turno de la IA (Enemigo)
# ---------------------------------------------------------------------------

func _procesar_turno_ia(battler: Battler) -> void:
	if tutorial_inicial and not _tutorial_bloqueo_visto:
		_tutorial_bloqueo_visto = true
		await mostrar_mensaje("Ahora bloquea al impacto. El destello dorado indica un bloqueo perfecto sin daño.", 4.0)
	_estado = EstadoTurno.ACCION_EN_CURSO
	if battler.anunciar_turno_ia:
		await mostrar_mensaje("Turno de %s" % battler.nombre, 0.7)

	# Elegir una acción de sus acciones disponibles
	if battler.acciones.is_empty():
		await esperar(0.5)
		return

	var accion: BattlerAction = battler.elegir_accion_ia(azar_combate)
	if accion == null:
		return

	# Elegir un objetivo vivo del bando contrario
	var candidatos: Array[Battler] = []
	var contrarios: Array[Battler] = aliados if battler.bando == Battler.Bando.ENEMIGO else enemigos
	var amigos: Array[Battler] = enemigos if battler.bando == Battler.Bando.ENEMIGO else aliados
	var grupo: Array[Battler] = amigos if accion.objetivo == BattlerAction.Objetivo.ALIADO else contrarios
	if accion.objetivo == BattlerAction.Objetivo.UNO_MISMO:
		grupo = [battler]
	for a in grupo:
		if a.esta_vivo():
			candidatos.append(a)

	if candidatos.is_empty():
		return

	if accion.objetivo != BattlerAction.Objetivo.TODOS_ENEMIGOS:
		candidatos = [candidatos[azar_combate.randi_range(0, candidatos.size() - 1)]]
	await accion.ejecutar(battler, candidatos, self)

# ---------------------------------------------------------------------------
# Huida y Resoluciones
# ---------------------------------------------------------------------------

func _intentar_huida() -> bool:
	if not permitir_huida:
		return false
	_estado = EstadoTurno.ACCION_EN_CURSO
	if not resolver_huida():
		await mostrar_mensaje("No logras escapar. Pierdes el turno.", 1.0)
		_estado = EstadoTurno.ESPERANDO
		return false
	_estado = EstadoTurno.TERMINADO
	_sincronizar_estado_global()
	reproductor_musica.stop()
	var pasos := create_tween()
	var director := get_node("/root/DirectorAudio")
	for i in PASOS_HUIDA.size():
		pasos.tween_callback(director.reproducir.bind(PASOS_HUIDA[i], 3, -2.0 - 4.0 * i, "", 0.06, self))
		pasos.tween_interval(0.19)
	await _mostrar_progreso_final(ResultadoCombate.HUIDA)
	combate_terminado.emit(ResultadoCombate.HUIDA)
	return true

func _finalizar_victoria() -> void:
	_estado = EstadoTurno.TERMINADO
	_sincronizar_estado_global()
	var gs = _obtener_game_state()
	var tramos: Array[Vector3i] = []
	var mejoras := PackedStringArray()
	if gs:
		var antes: BattlerStats = gs.stats.duplicate()
		tramos = gs.agregar_exp(exp_victoria)
		if tramos.size() > 1:
			var nombres := {"max_hp": "HP máx.", "ataque": "Ataque", "defensa": "Defensa", "velocidad": "Velocidad"}
			for clave in nombres:
				if antes.get(clave) != gs.stats.get(clave):
					mejoras.append("%s  %d → %d" % [nombres[clave], antes.get(clave), gs.stats.get(clave)])
	reproductor_musica.stop()
	# Cada tramo extra ya ha activado la fanfarria de nivel en el director de audio.
	if tramos.size() <= 1:
		reproducir_sonido(sonido_victoria)
	await mostrar_mensaje(texto_victoria, 1.0)
	
	await _mostrar_progreso_final(ResultadoCombate.VICTORIA, tramos, mejoras)
	combate_terminado.emit(ResultadoCombate.VICTORIA)

func _finalizar_derrota() -> void:
	_estado = EstadoTurno.TERMINADO
	_sincronizar_estado_global()
	reproductor_musica.stop()
	reproducir_sonido(sonido_derrota)
	await _mostrar_progreso_final(ResultadoCombate.DERROTA)
	combate_terminado.emit(ResultadoCombate.DERROTA)

func _mostrar_progreso_final(resultado: ResultadoCombate, tramos: Array[Vector3i] = [], mejoras := PackedStringArray()) -> void:
	var gs = _obtener_game_state()
	if gs == null:
		return
	var victoria := resultado == ResultadoCombate.VICTORIA
	var ganancia := maxi(exp_victoria, 0) if victoria else 0
	if tramos.is_empty():
		tramos.append(Vector3i(gs.nivel, gs.exp_actual, gs.exp_para_siguiente_nivel))
	_aplicar_textos_hud()
	if victoria:
		# El total numérico se muestra junto al nivel, incluso con recompensas personalizadas.
		var lineas := PackedStringArray()
		for linea in texto_recompensas.split("\n", false):
			var resumen := linea.strip_edges()
			if resumen.ends_with(" EXP") and resumen.trim_suffix(" EXP").is_valid_int():
				continue
			lineas.append(linea)
		label_recompensas.text = "\n".join(lineas)
	else:
		panel_recompensas.get_node("MarginContainer/VBox/LabelTitulo").text = texto_huida if resultado == ResultadoCombate.HUIDA else texto_derrota
	label_recompensas.visible = victoria and not label_recompensas.text.is_empty()
	var resumen_mejoras: Label = %MejorasNivel
	resumen_mejoras.hide()
	resumen_mejoras.text = "   ·   ".join(mejoras)
	panel_recompensas.show()
	for i in tramos.size():
		var tramo := tramos[i]
		var destino: int = gs.exp_actual if i == tramos.size() - 1 else tramo.z
		var encabezado := "¡Nivel %d alcanzado!" % tramo.x if i > 0 else "Nivel %d" % tramo.x
		resumen_mejoras.visible = i > 0 and i == tramos.size() - 1 and not mejoras.is_empty()
		nivel_resultado.text = "%s   ·   +%d EXP" % [encabezado, ganancia]
		barra_resultado.max_value = tramo.z
		_actualizar_progreso_visible(tramo.y, tramo.x)
		if destino > tramo.y:
			var animacion := create_tween()
			animacion.tween_method(_actualizar_progreso_visible.bind(tramo.x), float(tramo.y), float(destino), 0.65)
			await animacion.finished
	await esperar(1.6 if resultado == ResultadoCombate.HUIDA else 1.8)

func _actualizar_progreso_visible(cantidad: float, nivel: int) -> void:
	barra_resultado.value = cantidad
	var falta := int(barra_resultado.max_value) - roundi(cantidad)
	falta_resultado.text = "Faltan %d EXP para el nivel %d" % [falta, nivel + 1]

# ---------------------------------------------------------------------------
# Utilidades para las acciones
# ---------------------------------------------------------------------------

## Convierte una coordenada 3D del mundo en píxeles 2D de la pantalla
func a_pantalla(pos_3d: Vector3) -> Vector2:
	var vp := get_viewport()
	var tam_pantalla: Vector2 = vp.get_visible_rect().size if vp else Vector2(1152, 648)
	if tam_pantalla.x <= 10.0 or tam_pantalla.y <= 10.0:
		tam_pantalla = Vector2(1152, 648)
	return proyectar_posicion_pantalla(pos_3d, tam_pantalla)

func esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos).timeout

func reproducir_sonido(stream: AudioStream) -> void:
	if not is_inside_tree() or stream == null: return
	var prioridad := 2
	if stream in [sonido_victoria, sonido_derrota] or "bloqueo" in stream.resource_path:
		prioridad = 3
	var p: AudioStreamPlayer = get_node("/root/DirectorAudio").reproducir(stream,prioridad,0.0,"",0.06,self)
	if p != null and stream == sonido_victoria:
		p.bus = &"MusicCombat"

## Muestra un número flotante de daño o curación
func mostrar_numero(battler: Battler, cantidad: int, critico: bool = false) -> void:
	if contenedor_danio == null:
		contenedor_danio = get_node_or_null("UICanvas/ContenedorDanio")
	if contenedor_danio == null or battler == null:
		return

	var label: Label = Label.new()
	label.text = str(cantidad)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 30 if critico else 22)
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2) if critico else Color(1.0, 0.35, 0.35))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)

	contenedor_danio.add_child(label)
	var pos: Vector2 = a_pantalla(battler.punto_cabeza() + Vector3.UP * 0.2)
	label.position = pos - Vector2(30, 15)

	var tween: Tween = label.create_tween()
	tween.tween_property(label, "position:y", pos.y - 45.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(label, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.2)
	tween.tween_callback(label.queue_free)

## Muestra un texto flotante encima del combatiente (e.g. "¡Esquivado!")
func mostrar_texto(battler: Battler, texto: String, color: Color = Color.WHITE) -> void:
	if contenedor_danio == null:
		contenedor_danio = get_node_or_null("UICanvas/ContenedorDanio")
	if contenedor_danio == null or battler == null:
		return

	var label: Label = Label.new()
	label.text = texto
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)

	contenedor_danio.add_child(label)
	var pos: Vector2 = a_pantalla(battler.punto_cabeza() + Vector3.UP * 0.3)
	label.position = pos - Vector2(60, 15)

	var tween: Tween = label.create_tween()
	tween.tween_property(label, "position:y", pos.y - 40.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(label, "modulate:a", 0.0, 0.3).set_delay(0.3)
	tween.tween_callback(label.queue_free)

## Muestra un cartel / mensaje temporal en el centro de la pantalla
func mostrar_mensaje(texto: String, duracion: float = 1.0) -> void:
	banner_turno.text = texto
	banner_turno.show()
	banner_turno.modulate.a = 0.0
	var tween: Tween = banner_turno.create_tween()
	tween.tween_property(banner_turno, "modulate:a", 1.0, 0.2)
	tween.tween_interval(duracion)
	tween.tween_property(banner_turno, "modulate:a", 0.0, 0.2)
	await tween.finished
	banner_turno.hide()

## Sacudida de cámara ante impactos
func sacudir_camara(intensidad: float = 0.15) -> void:
	if not camara:
		return
	var tween: Tween = camara.create_tween()
	for i in range(5):
		var offset: Vector3 = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0.0).normalized() * intensidad
		tween.tween_property(camara, "transform:origin", _cam_pos_original + offset, 0.03)
	tween.tween_property(camara, "transform:origin", _cam_pos_original, 0.04)

# ---------------------------------------------------------------------------
# Gestión de HUD y Eventos
# ---------------------------------------------------------------------------

func _reconstruir_hud() -> void:
	if hud_aliados == null:
		hud_aliados = get_node_or_null("UICanvas/HUD/Aliados")
	if hud_enemigos == null:
		hud_enemigos = get_node_or_null("UICanvas/HUD/Enemigos")
	if hud_aliados == null or hud_enemigos == null:
		return

	_paneles_hud.clear()
	for c in hud_aliados.get_children():
		c.queue_free()
	for c in hud_enemigos.get_children():
		c.queue_free()

	for a in aliados:
		var panel: Control = _crear_panel_hud(a, Color(0.2, 0.7, 1.0))
		hud_aliados.add_child(panel)

	for e in enemigos:
		var panel: Control = _crear_panel_hud(e, Color(1.0, 0.35, 0.35))
		hud_enemigos.add_child(panel)

func _crear_panel_hud(battler: Battler, color_borde: Color) -> Control:
	var contenedor: PanelContainer = PanelContainer.new()
	var marco_hud := StyleBoxTexture.new()
	marco_hud.texture = preload("res://assets/sprites/ui/nordic_carved_v1/button_normal.png")
	marco_hud.content_margin_left = 38.0
	marco_hud.content_margin_right = 38.0
	marco_hud.content_margin_top = 28.0
	marco_hud.content_margin_bottom = 28.0
	contenedor.add_theme_stylebox_override("panel", marco_hud)
	contenedor.custom_minimum_size = Vector2(236, 128)
	contenedor.name = "HUD_" + str(battler.get_instance_id())
	var vbox: VBoxContainer = VBoxContainer.new()
	contenedor.add_child(vbox)

	var lbl_nombre: Label = Label.new()
	lbl_nombre.text = battler.nombre
	lbl_nombre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_nombre.custom_minimum_size.x = 160
	lbl_nombre.add_theme_font_size_override("font_size", 16)
	lbl_nombre.add_theme_color_override("font_color", color_borde)
	vbox.add_child(lbl_nombre)

	var pbar: ProgressBar = ProgressBar.new()
	pbar.name = "BarraHP"
	pbar.min_value = 0
	pbar.max_value = battler.stats.max_hp
	pbar.value = battler.hp
	pbar.custom_minimum_size = Vector2(160, 16)
	pbar.show_percentage = false

	# Fondo oscuro con borde sutil
	var bg_box: StyleBoxFlat = StyleBoxFlat.new()
	bg_box.bg_color = Color(0.08, 0.1, 0.14, 0.95)
	bg_box.border_width_left = 1
	bg_box.border_width_top = 1
	bg_box.border_width_right = 1
	bg_box.border_width_bottom = 1
	bg_box.border_color = Color(0.3, 0.35, 0.45, 0.8)
	bg_box.corner_radius_top_left = 4
	bg_box.corner_radius_top_right = 4
	bg_box.corner_radius_bottom_right = 4
	bg_box.corner_radius_bottom_left = 4
	pbar.add_theme_stylebox_override("background", bg_box)

	# Relleno verde para aliados, rojo para enemigos
	var fill_box: StyleBoxFlat = StyleBoxFlat.new()
	fill_box.bg_color = Color(0.2, 0.85, 0.35) if battler.bando == Battler.Bando.ALIADO else Color(0.95, 0.3, 0.3)
	fill_box.corner_radius_top_left = 3
	fill_box.corner_radius_top_right = 3
	fill_box.corner_radius_bottom_right = 3
	fill_box.corner_radius_bottom_left = 3
	pbar.add_theme_stylebox_override("fill", fill_box)
	vbox.add_child(pbar)

	var lbl_hp: Label = Label.new()
	lbl_hp.name = "TextoHP"
	lbl_hp.text = formato_hp % [battler.hp, battler.stats.max_hp]
	lbl_hp.add_theme_font_size_override("font_size", 13)
	vbox.add_child(lbl_hp)
	var barra_stun := ProgressBar.new()
	barra_stun.name = "BarraStun"
	barra_stun.max_value = 100.0
	barra_stun.show_percentage = false
	barra_stun.custom_minimum_size = Vector2(160, 18)
	barra_stun.add_theme_stylebox_override("background", bg_box.duplicate())
	var relleno_stun: StyleBoxFlat = fill_box.duplicate()
	relleno_stun.bg_color = Color(0.47, 0.27, 0.72)
	barra_stun.add_theme_stylebox_override("fill", relleno_stun)
	vbox.add_child(barra_stun)
	var estado := Label.new()
	estado.name = "Estado"
	estado.add_theme_font_size_override("font_size", 10)
	estado.add_theme_color_override("font_outline_color", Color.BLACK)
	estado.add_theme_constant_override("outline_size", 2)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	estado.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	barra_stun.add_child(estado)
	estado.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var actualizar: Callable = func() -> void:
		barra_stun.value = 100.0 * battler.aturdimiento / maxi(1, battler.umbral_aturdimiento)
		var sufijo := " · Aturdido" if battler.aturdido else (" · Inmune" if battler.inmunidad_aturdimiento > 0 else "")
		estado.text = "Stun %d%%%s" % [roundi(barra_stun.value), sufijo]
		if not battler.esta_vivo():
			barra_stun.value = 0
			estado.text = "Stun 0% · Derrotado"
	actualizar.call()
	battler.estado_cambiado.connect(actualizar)
	estado.tree_exiting.connect(func() -> void:
		if is_instance_valid(battler) and battler.estado_cambiado.is_connected(actualizar):
			battler.estado_cambiado.disconnect(actualizar))

	_paneles_hud[battler] = {
		"pbar": pbar,
		"lbl": lbl_hp,
		"panel": contenedor
	}

	return contenedor

func _on_battler_hp_cambiado(hp_actual: int, max_hp: int, battler: Battler) -> void:
	var hud_data = _paneles_hud.get(battler)
	if hud_data == null:
		var id: String = "HUD_" + str(battler.get_instance_id())
		var hud_item = hud_aliados.get_node_or_null(id)
		if hud_item == null:
			hud_item = hud_enemigos.get_node_or_null(id)
		if hud_item:
			hud_data = {
				"pbar": hud_item.find_child("BarraHP") as ProgressBar,
				"lbl": hud_item.find_child("TextoHP") as Label
			}
	if hud_data:
		var pbar: ProgressBar = hud_data.get("pbar")
		var lbl: Label = hud_data.get("lbl")
		if pbar:
			pbar.max_value = max_hp
			var tween: Tween = create_tween()
			tween.tween_property(pbar, "value", float(hp_actual), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if lbl:
			lbl.text = formato_hp % [hp_actual, max_hp]

func _on_battler_derrotado(battler: Battler) -> void:
	var hud_data = _paneles_hud.get(battler)
	if hud_data:
		var pbar: ProgressBar = hud_data.get("pbar")
		var lbl: Label = hud_data.get("lbl")
		if pbar:
			pbar.value = 0
		if lbl:
			lbl.text = formato_hp % [0, battler.stats.max_hp]
			lbl.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	await battler.animar_derrota()

func _todos_muertos(grupo: Array[Battler]) -> bool:
	for b in grupo:
		if b.esta_vivo():
			return false
	return true

func _sincronizar_estado_global() -> void:
	var gs = _obtener_game_state()
	if gs == null:
		return
	for a in aliados:
		if is_instance_valid(a) and a.controlado_por_jugador:
			gs.actualizar_hp(a.hp)
			break

func _obtener_game_state():
	# Autoload GameState (acceso por nodo para compatibilidad con scripts headless)
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null("GameState") if ml else null


func _crear_profundidad_y_sombras() -> void:
	# Vegetación a distintas profundidades entre el suelo jugable y las montañas.
	var rutas := ["res://assets/sprites/environment/nordic_props_v1/nordic_pine.png", "res://assets/sprites/environment/trees/tree1_snowy.png", "res://assets/sprites/environment/trees/tree1.png"]
	var texturas: Array[Texture2D] = []
	var recortes: Array[Rect2i] = []
	for ruta in rutas:
		var tex: Texture2D = load(ruta)
		texturas.append(tex)
		# Ignorar píxeles casi transparentes que no sobreviven al alpha-cut.
		var imagen := tex.get_image()
		if imagen.is_compressed(): imagen.decompress()
		var mascara := BitMap.new()
		mascara.create_from_image_alpha(imagen, 0.5)
		var minimo := Vector2i(imagen.get_width(), imagen.get_height())
		var maximo := Vector2i.ZERO
		for y in imagen.get_height():
			for x in imagen.get_width():
				if mascara.get_bit(x, y):
					minimo = minimo.min(Vector2i(x, y))
					maximo = maximo.max(Vector2i(x + 1, y + 1))
		recortes.append(Rect2i(minimo, maximo - minimo))
	var rng := RandomNumberGenerator.new()
	rng.seed = 161126
	var puntos: Array[Vector2] = []
	for intento in 700:
		var punto := Vector2(rng.randf_range(-35, 35), rng.randf_range(-21, -9))
		var libre := true
		for otro in puntos:
			if otro.distance_squared_to(punto) < 2.8: libre = false; break
		if not libre: continue
		puntos.append(punto)
		var tipo := 0 if rng.randf() < 0.6 else (1 if rng.randf() < 0.7 else 2)
		var alto := rng.randf_range(2.8, 5.0)
		var arbol := Node3D.new()
		$Escenario/DecoracionNueva.add_child(arbol)
		arbol.name = "ArbolArena_%03d" % puntos.size()
		# Las raíces penetran ligeramente el suelo para evitar una junta visible.
		arbol.position = Vector3(punto.x, -0.12, punto.y)
		var visual := Sprite3D.new()
		visual.name = "Visual"
		var atlas := AtlasTexture.new()
		atlas.atlas = texturas[tipo]
		atlas.region = recortes[tipo]
		visual.texture = atlas
		visual.pixel_size = alto / recortes[tipo].size.y
		visual.position.y = alto * 0.5
		visual.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
		visual.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		visual.flip_h = rng.randf() < 0.5
		var tono := rng.randf_range(0.85, 1.0)
		visual.modulate = Color(0.64 * tono, 0.75 * tono, 0.74 * tono)
		arbol.add_child(visual)
		if puntos.size() >= 135: break
	# Sombras de contacto suaves: anclan los recortes al suelo sin siluetas flotantes.
	var shader := Shader.new()
	shader.code = "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; void fragment(){ float d=length((UV-vec2(0.5))*2.0); ALBEDO=vec3(0.035,0.045,0.055); ALPHA=(1.0-smoothstep(0.25,1.0,d))*0.38; }"
	var material := ShaderMaterial.new()
	material.shader = shader
	for prop in $Escenario/DecoracionNueva.get_children():
		var visual := prop.get_node_or_null("Visual") as Sprite3D
		if visual == null: continue
		var sombra := MeshInstance3D.new()
		var plano := PlaneMesh.new()
		var ancho: float = visual.texture.get_width() * visual.pixel_size
		plano.size = Vector2(ancho * 0.9, maxf(0.4, ancho * 0.45))
		sombra.mesh = plano
		sombra.material_override = material
		sombra.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		prop.add_child(sombra)
		sombra.position.y = 0.018 - prop.position.y / absf(prop.scale.y)

## Desempate estable: aliados primero y luego orden de formación.
func prioridad_iniciativa(a: Battler, b: Battler) -> bool:
	if a.stats.velocidad != b.stats.velocidad:
		return a.stats.velocidad > b.stats.velocidad
	if a.bando != b.bando:
		return a.bando == Battler.Bando.ALIADO
	var grupo: Array[Battler] = aliados if a.bando == Battler.Bando.ALIADO else enemigos
	return grupo.find(a) < grupo.find(b)

func probabilidad_huida() -> float:
	if not permitir_huida: return 0.0
	var rapida_aliada := 0
	var rapida_enemiga := 0
	for a in aliados:
		if a.esta_vivo(): rapida_aliada = maxi(rapida_aliada, a.stats.velocidad)
	for e in enemigos:
		if e.esta_vivo(): rapida_enemiga = maxi(rapida_enemiga, e.stats.velocidad)
	return clampf(0.5 + (rapida_aliada - rapida_enemiga) * 0.025 + intentos_huida_fallidos * 0.15, 0.25, 0.95)

func resolver_huida() -> bool:
	if not permitir_huida: return false
	if azar_combate.randf() < probabilidad_huida(): return true
	intentos_huida_fallidos += 1
	return false

## Crítico antes de bloqueo; autodaño usa recibir_danio directamente.
func aplicar_impacto(origen: Battler, victima: Battler, base: int, puntos_stun: int = 0, qte: bool = false, bloqueado: bool = false, perfecto: bool = false) -> Dictionary:
	if not victima.esta_vivo() or base <= 0:
		return {"danio": 0, "critico": false}
	var probabilidad := origen.stats.probabilidad_critico
	if victima.debilidad_analizada and origen.controlado_por_jugador and origen.bando != victima.bando:
		probabilidad = minf(1.0, probabilidad + 0.30)
		victima.debilidad_analizada = false
	var critico: bool = azar_combate.randf() < probabilidad
	var danio: int = maxi(1, roundi(base * origen.stats.multiplicador_critico)) if critico else base
	if perfecto:
		danio = 0
		bloqueado = true
		critico = false
	elif bloqueado: danio = maxi(1, roundi(danio * 0.35))
	danio = victima.recibir_danio(danio)
	if bloqueado and victima.esta_vivo() and victima.has_method("animar_bloqueo"):
		victima.animar_bloqueo()
	mostrar_numero(victima, danio, critico)
	var aturdido_ahora: bool = not bloqueado and victima.acumular_aturdimiento(puntos_stun)
	if aturdido_ahora:
		mostrar_texto(victima, "¡Crítico y aturdido!" if critico else "¡Aturdido!", Color(0.8, 0.65, 1.0))
	elif critico and not bloqueado:
		mostrar_texto(victima, "¡Crítico!", Color.GOLD)
	if not victima.esta_vivo(): victima.estado_cambiado.emit()
	return {"danio": danio, "critico": critico}
