extends Node3D
## Capa ambiental con fundido cruzado o eventos espaciados. Sigue al jugador, no a la cámara fija.
@export var sonido: AudioStream
@export_range(-60,0) var volumen_db := -24.0
@export var radio_local := 0.0
@export var intervalo := Vector2.ZERO
var canales: Array[AudioStreamPlayer] = []
var actual := 0
var edad := 0.0
var espera := 0.0
var duracion := 0.0
var fundido := 1.0
var bloqueado := false
var jugador: Node3D
func _ready() -> void:
	if sonido == null: return
	duracion = sonido.get_length()
	if duracion <= 0: return
	fundido = minf(1.5,duracion * 0.2)
	for i in range(2):
		var p := AudioStreamPlayer.new()
		p.stream = sonido.duplicate()
		if p.stream is AudioStreamWAV: p.stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
		elif p.stream is AudioStreamOggVorbis or p.stream is AudioStreamMP3: p.stream.loop = false
		p.bus = &"Ambiente"
		p.volume_db = -60
		add_child(p)
		canales.append(p)
	var director = get_node("/root/DirectorAudio")
	bloqueado = director.en_combate
	var coord = get_node("/root/CoordinadorEncuentros")
	coord.encuentro_reservado.connect(_reservar)
	coord.encuentro_liberado.connect(_liberar)
	if intervalo.y <= 0: canales[0].play()
	espera = randf_range(1.0,3.0)
	_reservar(null) if bloqueado else _liberar(false,"")
	add_to_group("ambiente_sonoro")
func _reservar(_n: Node) -> void:
	bloqueado = true
	for p in canales: p.stream_paused = true
func _liberar(_cancelado: bool, _motivo: String) -> void:
	bloqueado = false
	for p in canales: p.stream_paused = false
func _process(delta: float) -> void:
	if bloqueado or canales.is_empty(): return
	var ganancia := 1.0
	if radio_local > 0:
		if not is_instance_valid(jugador):
			var mundo = get_parent()
			if mundo.has_method("get_active_player"): jugador = mundo.get_active_player()
		if is_instance_valid(jugador):
			ganancia = pow(clampf(1.0-global_position.distance_to(jugador.global_position)/radio_local,0,1),2)
	if intervalo.y > 0:
		espera -= delta
		if espera <= 0:
			canales[0].play()
			espera = duracion + randf_range(intervalo.x,intervalo.y)
		canales[0].volume_db = volumen_db + linear_to_db(maxf(ganancia,0.001))
		return
	edad += delta
	if edad >= duracion - fundido:
		actual = 1-actual
		edad = 0
		canales[actual].play()
	var mezcla := clampf(edad/fundido,0,1)
	canales[actual].volume_db = volumen_db + linear_to_db(maxf(ganancia*mezcla,0.001))
	canales[1-actual].volume_db = volumen_db + linear_to_db(maxf(ganancia*(1-mezcla),0.001))
func _exit_tree() -> void:
	for p in canales:
		p.stop()
		p.stream = null
