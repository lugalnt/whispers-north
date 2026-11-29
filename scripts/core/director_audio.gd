extends Node
## Prioridad 0: adorno; 1: interfaz; 2: impacto; 3: QTE/jingle.
@export var max_efectos := 12
var efectos: Array[Dictionary] = []
var ultimo: Dictionary = {}
var pausados: Array[Dictionary] = []
var en_combate := false
var _sonido_nivel := AudioStreamPlayer.new()
var _niveles_pendientes := 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var coordinador = get_node("/root/CoordinadorEncuentros")
	coordinador.encuentro_reservado.connect(_reservar)
	coordinador.encuentro_liberado.connect(_liberar)
	_sonido_nivel.name = "SonidoSubidaNivel"
	_sonido_nivel.stream = preload("res://assets/audio/sfx/LeveLUp.wav")
	_sonido_nivel.bus = &"SFX"
	_sonido_nivel.volume_db = -4.0
	add_child(_sonido_nivel)
	_sonido_nivel.finished.connect(_reproducir_nivel_pendiente)
	get_node("/root/GameState").nivel_subido.connect(_al_subir_nivel)

func _al_subir_nivel(_nivel: int) -> void:
	_niveles_pendientes += 1
	if not _sonido_nivel.playing:
		_reproducir_nivel_pendiente()

func _reproducir_nivel_pendiente() -> void:
	if _niveles_pendientes > 0:
		_niveles_pendientes -= 1
		_sonido_nivel.play()

func permitir(clave: String, intervalo: float) -> bool:
	var ahora := Time.get_ticks_msec()/1000.0
	if ahora-float(ultimo.get(clave,-1000.0)) < intervalo: return false
	ultimo[clave] = ahora
	return true
func reproducir(stream: AudioStream, prioridad: int = 2, volumen_db: float = 0.0, clave: String = "", intervalo: float = 0.06, propietario: Node = null) -> AudioStreamPlayer:
	if stream == null: return null
	if clave.is_empty(): clave = stream.resource_path if not stream.resource_path.is_empty() else str(stream.get_instance_id())
	efectos = efectos.filter(func(e): return is_instance_valid(e.player) and not e.player.is_queued_for_deletion() and e.player.playing)
	var copias := 0
	for e in efectos:
		if e.clave == clave: copias += 1
	if copias >= 2: return null
	var ahora := Time.get_ticks_msec()/1000.0
	if ahora-float(ultimo.get(clave,-1000.0)) < intervalo: return null
	if efectos.size() >= max_efectos:
		var candidato := -1
		for i in efectos.size():
			if efectos[i].prioridad < prioridad and (candidato < 0 or efectos[i].prioridad < efectos[candidato].prioridad): candidato = i
		if candidato < 0: return null
		var viejo: AudioStreamPlayer = efectos[candidato].player
		viejo.stop()
		viejo.queue_free()
		efectos.remove_at(candidato)
	ultimo[clave] = ahora
	var p := AudioStreamPlayer.new()
	p.bus = &"SFX"
	p.stream = stream
	p.volume_db = volumen_db
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	var padre: Node = propietario if is_instance_valid(propietario) else self
	padre.add_child(p)
	p.finished.connect(p.queue_free)
	efectos.append({"player":p,"clave":clave,"prioridad":prioridad})
	p.play()
	return p
func registrar_musica_mundo(p: AudioStreamPlayer) -> void:
	p.bus = &"MusicWorld"
	p.add_to_group("musica_mundo")
	if en_combate: _pausar(p)
func _pausar(p: AudioStreamPlayer) -> void:
	for e in pausados:
		if e.player.get_ref() == p: return
	pausados.append({"player":weakref(p),"pausa":p.stream_paused})
	p.stream_paused = true
func _reservar(_propietario: Node) -> void:
	en_combate = true
	for p in get_tree().get_nodes_in_group("musica_mundo"):
		if p is AudioStreamPlayer: _pausar(p)
func _liberar(_cancelado: bool, _motivo: String) -> void:
	en_combate = false
	for e in pausados:
		var p = e.player.get_ref()
		if is_instance_valid(p) and not p.is_queued_for_deletion(): p.stream_paused = e.pausa
	pausados.clear()
