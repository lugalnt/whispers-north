extends Node

## Estado global del juego y persistencia del jugador (Autoload GameState).
## Inspirado en el autoload `Player` de Godot Open RPG.
## Mantiene el inventario, nivel, EXP, stats y estado de acompañantes.

const Partida = preload("res://scripts/core/partida.gd")
const SPAWN_GUARDADO := "@partida"

signal inventario_modificado()
signal stats_modificadas()
signal exp_ganada(cantidad: int)
signal habilidad_aprendida(nombre: String)
signal nivel_subido(nuevo_nivel: int)

const PlayerBattlerScene = preload("res://scenes/combat/battlers/PlayerBattler.tscn")

var inventario: Inventory = Inventory.new()

var nombre_jugador: String = "Finn"
var titulo_jugador: String = "Explorador del Norte"
var nivel: int = 1
var exp_actual: int = 0
var exp_para_siguiente_nivel: int = 50

# Estadísticas base del jugador
var stats: BattlerStats
var stats_base: BattlerStats
var equipo: Dictionary = {InventoryItem.Ranura.ARMA: "", InventoryItem.Ranura.ARMADURA: ""}
var hp_actual: int = 15

# Estado del acompañante
var tiene_rata: bool = false

# Acciones de combate desbloqueadas para el jugador
var acciones_desbloqueadas: Array[String] = []

# Transición entre escenas de mundo
var spawn_nombre_marcador: String = ""
var spawn_offset: Vector3 = Vector3.ZERO
var spawn_camara_siguiente: String = ""
var usar_personaje_32: bool = false

# ---------------------------------------------------------------------------
# Recorrido de la demo y progresión entre mapas
# ---------------------------------------------------------------------------

signal progreso_cambiado(id: StringName, valor: Variant)

## Escenas del recorrido Casa → Vecindad → Pueblo → Cueva → Bosque y ruinas.
const ESCENA_CASA: String = "res://scenes/world/World_House.tscn"
const ESCENA_VECINDAD: String = "res://scenes/world/World.tscn"
const ESCENA_PUEBLO: String = "res://scenes/world/World_Town.tscn"
const ESCENA_CUEVA: String = "res://scenes/world/World_Cave.tscn"
const ESCENA_BOSQUE: String = "res://scenes/world/World_ForestRuins.tscn"
const ESCENA_PRUEBA_ARBOL: String = "res://scenes/world/Tests/tree_unused.tscn"

## Escena en la que empieza una Nueva partida.
## La demo comienza junto a la cama. El diario conserva los controles de consulta opcional.
var escena_nueva_partida: String = ESCENA_CASA

## Identificadores ESTABLES de progresión (no renombrar: son claves persistentes).
## Formato "categoria.nombre". Ver docs/AVANCE_DEMO.md.
const PROGRESO_TUTORIAL_DIARIO: StringName = &"tutorial.diario_casa"
const PROGRESO_CHARLA_PROGENITOR: StringName = &"dialogo.progenitor_casa"
const RECOMPENSA_NPC_UTIL: StringName = &"recompensa.npc_util_pueblo"
const ENCUENTRO_POT_VECINDAD: StringName = &"encuentro.pot_vecindad"
const ENCUENTRO_TRIO_POTS_PUEBLO: StringName = &"encuentro.trio_pots_pueblo"
const COFRE_CUEVA_OCULTO: StringName = &"cofre.cueva_oculto"
const OBJETO_IMPORTANTE_RUINAS: StringName = &"evento.objeto_importante_ruinas"
const JEFE_RUINAS_DERROTADO: StringName = &"jefe.ruinas_derrotado"
const DEMO_COMPLETADA: StringName = &"demo.completada"
const PROGRESO_EVENTO_ARBOL: StringName = &"mundo.evento_arbol"
const PROGRESO_REGRESO_RUINAS: StringName = &"mundo.regreso_ruinas"
const PROBABILIDAD_DESVIO_ARBOL: int = 70

var _forzar_desvio_arbol: bool = false
var ruta_retorno_escena: String = ESCENA_CUEVA
var ruta_retorno_marcador: String = "Llegada_DesdeBosque"
var ruta_retorno_camara: String = "Camera4"
var _rng_evento_arbol := RandomNumberGenerator.new()

## Banderas de progresión: StringName -> Variant (normalmente bool).
## Se restaura antes de instanciar la zona guardada.
var progreso: Dictionary = {}
## Ruta de la zona cargada actualmente (la actualiza ZonaMundo/World al entrar).
var zona_actual: String = ""

## Marca una bandera de progreso (cofre abierto, tutorial visto, jefe derrotado...).
func marcar_progreso(id: StringName, valor: Variant = true) -> void:
	if id == &"":
		push_warning("GameState: id de progreso vacío")
		return
	var aprendio_vision := id == &"habilidad.vision" and bool(valor) and not tiene_progreso(id)
	progreso[id] = valor
	if aprendio_vision:
		habilidad_aprendida.emit("Visión mágica")
	progreso_cambiado.emit(id, valor)

## Devuelve true si la bandera existe y es verdadera.
func tiene_progreso(id: StringName) -> bool:
	return bool(progreso.get(id, false))

## Objetivo principal al explorar; se deriva del progreso real, incluso al volver a otra zona.
func objetivo_actual(zona: String) -> String:
	const LENA = preload("res://scripts/world/encargo_troncos.gd")
	const OFRENDA = preload("res://scripts/world/encargo_ofrenda.gd")
	if not es_zona_de_aventura(zona) or tiene_progreso(DEMO_COMPLETADA):
		return ""
	if zona == ESCENA_PRUEBA_ARBOL:
		return "Encuentra la salida del claro."
	if tiene_progreso(OBJETO_IMPORTANTE_RUINAS):
		return "Sigue el eco del mandoble hacia el este."
	if tiene_progreso(OFRENDA.ENTREGADO):
		if not tiene_progreso(&"habilidad.vision"):
			return "Examina la piedra que brilla en la cueva." if zona == ESCENA_CUEVA else "Vuelve a la cueva en busca de la ciudad."
		if zona != ESCENA_BOSQUE:
			return "Cruza la cueva hacia el bosque."
		var estelas := int(obtener_progreso(&"ruinas.secuencia_pilares", 0))
		if estelas >= 4:
			return "Vuelve al altar del mandoble."
		return "Descifra las estelas de las ruinas (%d/4)." % estelas
	if tiene_progreso(OFRENDA.COLOCADA):
		return "Pregunta a la anciana por las ruinas que viste."
	if tiene_progreso(OFRENDA.RECIBIDO):
		return "Deja las flores en el santuario de la cueva."
	if tiene_progreso(LENA.ENTREGADO):
		return "Pregunta en el pueblo por el jarrón del claro."
	if tiene_progreso(LENA.RECOGIDO):
		return "Vuelve con papá y cuéntale lo del jarrón."
	if tiene_progreso(LENA.GUARDIAN):
		return "Recoge los troncos del claro."
	if tiene_progreso(LENA.DESPIERTO):
		return "Ahuyenta al jarrón del claro."
	if tiene_progreso(LENA.RECIBIDO):
		return "Busca leña en el claro de la vecindad."
	return "Baja a hablar con papá sobre la leña."

## Devuelve el valor guardado para la bandera o `defecto` si no existe.
func obtener_progreso(id: StringName, defecto: Variant = null) -> Variant:
	return progreso.get(id, defecto)

## Reclama un evento único: devuelve true SOLO la primera vez y lo marca.
## Usar para recompensas únicas, cofres, encuentros relevantes y secuencias del jefe.
func reclamar_unico(id: StringName) -> bool:
	if id == &"" or tiene_progreso(id):
		return false
	marcar_progreso(id, true)
	return true

var despertar_tras_derrota := false

func es_zona_de_aventura(ruta: String) -> bool:
	return ruta in [ESCENA_CASA, ESCENA_VECINDAD, ESCENA_PUEBLO, ESCENA_CUEVA, ESCENA_BOSQUE, ESCENA_PRUEBA_ARBOL]

func regresar_tras_derrota(origen: Node) -> void:
	if not is_instance_valid(origen) or get_tree().current_scene != origen:
		return
	preparar_transicion("Llegada_Cama", Vector3.ZERO, "Camera1")
	despertar_tras_derrota = true
	var error := get_tree().change_scene_to_file(ESCENA_CASA)
	if error != OK:
		despertar_tras_derrota = false
		consumir_posicion_spawn(null)
		consumir_camara_spawn()
		push_error("No se pudo regresar a casa: " + error_string(error))
	curar_hp(stats.max_hp)

## Reinicia todo el estado de partida para comenzar una Nueva partida coherente.
## No toca nombre/título del jugador ni configuración de audio/vídeo.
func nueva_partida() -> void:
	var coordinador: Node = get_node_or_null("/root/CoordinadorEncuentros")
	if coordinador != null and coordinador.has_method("cancelar"):
		coordinador.cancelar(null, "nueva_partida")
	despertar_tras_derrota = false
	nivel = 1
	exp_actual = 0
	exp_para_siguiente_nivel = EXP_INICIAL_SIGUIENTE_NIVEL
	equipo = {InventoryItem.Ranura.ARMA: "", InventoryItem.Ranura.ARMADURA: ""}
	stats_base = null
	stats = null
	_inicializar_stats()
	tiene_rata = false
	acciones_desbloqueadas.clear()
	spawn_nombre_marcador = ""
	spawn_offset = Vector3.ZERO
	spawn_camara_siguiente = ""
	usar_personaje_32 = false
	progreso.clear()
	zona_actual = ""
	_forzar_desvio_arbol = false
	ruta_retorno_escena = ESCENA_CUEVA
	ruta_retorno_marcador = "Llegada_DesdeBosque"
	ruta_retorno_camara = "Camera4"
	# Vaciar en el mismo recurso para conservar las conexiones de señales existentes
	inventario.items.clear()
	_cargar_items_iniciales()
	inventario.inventario_actualizado.emit()
	stats_modificadas.emit()

const EXP_INICIAL_SIGUIENTE_NIVEL: int = 50

## Comprueba si hay un cambio de mundo en curso esperando ubicar al jugador
func hay_transicion_pendiente() -> bool:
	return not spawn_nombre_marcador.is_empty()

## Prepara los parámetros para la escena de destino
func preparar_transicion(marcador_destino: String, offset: Vector3, camara: String) -> void:
	spawn_nombre_marcador = marcador_destino
	spawn_offset = offset
	spawn_camara_siguiente = camara

## Obtiene la posición final en la nueva escena a partir del marcador y limpia el estado
func consumir_posicion_spawn(mundo: Node) -> Vector3:
	var pos: Vector3 = Vector3.ZERO
	if not spawn_nombre_marcador.is_empty() and mundo != null:
		if spawn_nombre_marcador == SPAWN_GUARDADO:
			pos = spawn_offset
			spawn_nombre_marcador = ""
			spawn_offset = Vector3.ZERO
			return pos
		var marcador = mundo.find_child(spawn_nombre_marcador, true, false)
		if marcador != null and marcador is Node3D:
			var m_pos = marcador.global_position if marcador.is_inside_tree() else marcador.position
			pos = m_pos + spawn_offset
	spawn_nombre_marcador = ""
	spawn_offset = Vector3.ZERO
	return pos

## Obtiene el nombre de la cámara que debe activarse y limpia el estado
func consumir_camara_spawn() -> String:
	var cam: String = spawn_camara_siguiente
	spawn_camara_siguiente = ""
	return cam

static var instancia: Node = null

func _enter_tree() -> void:
	# El autoload es la única instancia válida; evita que copias creadas con .new() la reemplacen
	if instancia == null or not is_instance_valid(instancia):
		instancia = self

func _ready() -> void:
	if instancia == null or not is_instance_valid(instancia):
		instancia = self
	_rng_evento_arbol.randomize()
	_inicializar_stats()
	_cargar_items_iniciales()
	inventario.inventario_actualizado.connect(_al_modificar_inventario)

func _inicializar_stats() -> void:
	if stats != null:
		return
	# Cargar stats base del arquetipo del jugador si existen
	var temp_battler: Battler = PlayerBattlerScene.instantiate() as Battler
	if temp_battler and temp_battler.stats:
		stats = temp_battler.stats.duplicate()
	else:
		stats = BattlerStats.new()
		stats.max_hp = 15
		stats.ataque = 2
		stats.defensa = 1
		stats.velocidad = 12
	stats_base = stats.duplicate()
	hp_actual = stats.max_hp
	if temp_battler:
		temp_battler.queue_free()

@export_group("Inventario Inicial")
## Ítems iniciales otorgados al comenzar. Configurable visualmente asignando recursos .tres desde data/items/
@export var items_iniciales: Array[InventoryItem] = [
	preload("res://data/items/fragmento_ceramica.tres"),
	preload("res://data/items/queso_nordico.tres"),
	preload("res://data/items/llave_antigua.tres"),
]
## Cantidades de cada ítem inicial
@export var cantidades_iniciales: Array[int] = [3, 2, 1]

## Carga los objetos temáticos iniciales desde los recursos .tres configurados
func _cargar_items_iniciales() -> void:
	if not inventario.esta_vacio():
		return
	
	for i in range(items_iniciales.size()):
		var item: InventoryItem = items_iniciales[i]
		if item == null:
			continue
		var cant: int = cantidades_iniciales[i] if i < cantidades_iniciales.size() else 1
		inventario.agregar(item, cant)

## Añade un ítem al inventario pasando su recurso InventoryItem o su ID en String
func agregar_item(item_o_id, cantidad: int = 1) -> int:
	var item: InventoryItem = null
	if item_o_id is String:
		item = ItemDatabase.obtener_item(item_o_id)
	elif item_o_id is InventoryItem:
		item = item_o_id
	
	if item != null:
		return inventario.agregar(item, cantidad)
	return 0

## Suma experiencia y sube de nivel si corresponde
func agregar_exp(cantidad: int) -> Array[Vector3i]:
	# Punto de partida de cada barra recorrida (nivel, experiencia inicial, umbral).
	var tramos: Array[Vector3i] = [Vector3i(nivel, exp_actual, exp_para_siguiente_nivel)]
	if cantidad <= 0:
		return tramos
	exp_actual += cantidad
	exp_ganada.emit(cantidad)
	
	while exp_actual >= exp_para_siguiente_nivel:
		exp_actual -= exp_para_siguiente_nivel
		nivel += 1
		exp_para_siguiente_nivel = int(exp_para_siguiente_nivel * 1.5)
		# Incrementos por nivel
		if stats:
			stats_base.max_hp += 2
			stats_base.ataque += 1
			stats_base.defensa += 1
			_recalcular_equipo()
			hp_actual = clamp(hp_actual + 2, 1, stats.max_hp)
		tramos.append(Vector3i(nivel, 0, exp_para_siguiente_nivel))
		nivel_subido.emit(nivel)
	
	stats_modificadas.emit()
	return tramos

## Aumenta el ataque base del jugador y notifica a la interfaz
func aumentar_ataque(cantidad: int = 1) -> void:
	if stats == null:
		_inicializar_stats()
	stats_base.ataque += cantidad
	_recalcular_equipo()
	stats_modificadas.emit()

## Actualiza la salud actual tras un combate o evento
func actualizar_hp(nuevo_hp: int) -> void:
	if stats:
		hp_actual = clamp(nuevo_hp, 0, stats.max_hp)
	else:
		hp_actual = max(0, nuevo_hp)
	stats_modificadas.emit()

## Cura una cantidad de HP al jugador
func curar_hp(cantidad: int) -> int:
	if not stats or cantidad <= 0:
		return 0
	var hp_anterior: int = hp_actual
	hp_actual = clamp(hp_actual + cantidad, 0, stats.max_hp)
	var curado: int = hp_actual - hp_anterior
	stats_modificadas.emit()
	return curado

## Motivo legible por el que un objeto no puede usarse en exploración.
func motivo_no_usable(item_id: String) -> String:
	var item: InventoryItem = inventario.obtener_item(item_id)
	if item == null or inventario.obtener_cantidad(item_id) <= 0:
		return "No tienes este objeto."
	if not item.puede_usarse():
		return "Este objeto no se consume desde el inventario."
	if stats == null or hp_actual <= 0:
		return "Este objeto no puede revivir al personaje."
	if hp_actual >= stats.max_hp:
		return "Salud completa."
	return ""

## Consume una unidad únicamente cuando puede aplicar su efecto.
func usar_item(item_id: String) -> bool:
	if not motivo_no_usable(item_id).is_empty():
		return false
	var item: InventoryItem = inventario.obtener_item(item_id)
	if not inventario.quitar(item_id, 1):
		return false
	curar_hp(item.curacion_hp)
	return true

## Desbloquea una nueva acción de combate para el jugador
func desbloquear_accion(id_accion: String, nombre_visible: String = "") -> void:
	if id_accion not in acciones_desbloqueadas:
		acciones_desbloqueadas.append(id_accion)
		var nombre := nombre_visible if not nombre_visible.is_empty() else id_accion.capitalize()
		habilidad_aprendida.emit(nombre)
		print("[GameState] ¡Acción de combate desbloqueada: %s!" % id_accion)

## Comprueba si el jugador tiene una acción de combate desbloqueada
func tiene_accion(id_accion: String) -> bool:
	return id_accion in acciones_desbloqueadas

func es_enlace_cueva_ruinas(origen_escena: String, destino_escena: String) -> bool:
	return (
		(origen_escena == ESCENA_CUEVA and destino_escena == ESCENA_BOSQUE)
		or (origen_escena == ESCENA_BOSQUE and destino_escena == ESCENA_CUEVA)
	)

func evento_arbol_completado() -> bool:
	return tiene_progreso(PROGRESO_EVENTO_ARBOL) or inventario.obtener_cantidad("huevo") > 0

func guardar_retorno_escena(escena: String, marcador: String, camara: String) -> void:
	ruta_retorno_escena = escena if not escena.is_empty() else ESCENA_CUEVA
	ruta_retorno_marcador = marcador if not marcador.is_empty() else "Llegada_DesdeBosque"
	ruta_retorno_camara = camara if not camara.is_empty() else "Camera4"

func evaluar_desvio_enlace(origen_escena: String, destino_escena: String) -> bool:
	if evento_arbol_completado():
		return false
	if not es_enlace_cueva_ruinas(origen_escena, destino_escena):
		return false
	if not tiene_progreso(PROGRESO_REGRESO_RUINAS):
		if origen_escena == ESCENA_BOSQUE and destino_escena == ESCENA_CUEVA:
			marcar_progreso(PROGRESO_REGRESO_RUINAS, true)
		else:
			return false
	if _forzar_desvio_arbol:
		_forzar_desvio_arbol = false
		return true
	return _rng_evento_arbol.randi_range(1, maxi(1, PROBABILIDAD_DESVIO_ARBOL)) == 1

func registrar_evento_arbol() -> bool:
	if not reclamar_unico(PROGRESO_EVENTO_ARBOL):
		return false
	var item_res := ItemDatabase.obtener_item("huevo")
	if item_res == null and ResourceLoader.exists("res://data/items/huevo.tres"):
		item_res = load("res://data/items/huevo.tres") as InventoryItem
	if item_res != null:
		agregar_item(item_res, 1)
	else:
		agregar_item("huevo", 1)
	return true

func _al_modificar_inventario() -> void:
	# Si se retira la última unidad, no queda una referencia equipada huérfana.
	var cambio := false
	for ranura in equipo:
		if equipo[ranura] != "" and inventario.obtener_cantidad(equipo[ranura]) <= 0:
			equipo[ranura] = ""
			cambio = true
	if cambio:
		_recalcular_equipo()
	inventario_modificado.emit()

func obtener_equipo(ranura: int) -> InventoryItem:
	return inventario.obtener_item(equipo.get(ranura, ""))

func esta_equipado(id_item: String) -> bool:
	return not id_item.is_empty() and id_item in equipo.values()

func puede_cambiar_equipo() -> bool:
	var coordinador := get_node_or_null("/root/CoordinadorEncuentros")
	return coordinador == null or not coordinador.ocupado()

func equipar(id_item: String) -> bool:
	var item: InventoryItem = inventario.obtener_item(id_item)
	if not puede_cambiar_equipo() or item == null or not item.es_equipable() or inventario.obtener_cantidad(id_item) <= 0:
		return false
	equipo[item.ranura] = id_item
	_recalcular_equipo()
	inventario_modificado.emit()
	return true

func desequipar(ranura: int) -> bool:
	if not puede_cambiar_equipo() or not equipo.has(ranura) or equipo[ranura] == "":
		return false
	equipo[ranura] = ""
	_recalcular_equipo()
	inventario_modificado.emit()
	return true

func comparar_equipo(item: InventoryItem) -> Vector3i:
	var anterior: InventoryItem = obtener_equipo(item.ranura)
	var bono := Vector3i(item.bonus_ataque, item.bonus_defensa, item.bonus_velocidad)
	if anterior:
		bono -= Vector3i(anterior.bonus_ataque, anterior.bonus_defensa, anterior.bonus_velocidad)
	return Vector3i(maxi(0, stats.ataque + bono.x) - stats.ataque, maxi(0, stats.defensa + bono.y) - stats.defensa, maxi(1, stats.velocidad + bono.z) - stats.velocidad)

func _recalcular_equipo() -> void:
	if stats_base == null: return
	stats.max_hp = stats_base.max_hp
	stats.ataque = stats_base.ataque
	stats.defensa = stats_base.defensa
	stats.velocidad = stats_base.velocidad
	stats.probabilidad_critico = stats_base.probabilidad_critico
	stats.multiplicador_critico = stats_base.multiplicador_critico
	for ranura in equipo:
		var item: InventoryItem = obtener_equipo(ranura)
		if item:
			stats.ataque += item.bonus_ataque
			stats.defensa += item.bonus_defensa
			stats.velocidad += item.bonus_velocidad
	stats.ataque = maxi(0, stats.ataque)
	stats.defensa = maxi(0, stats.defensa)
	stats.velocidad = maxi(1, stats.velocidad)
	stats_modificadas.emit()
