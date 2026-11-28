extends AudioStreamPlayer
## Música de exploración por zona, editable sin modificar la gestión de encuentros.
@export var fundido_entrada: float = 1.0
func _ready() -> void:
	if stream == null: return
	stream = stream.duplicate()
	if stream is AudioStreamMP3 or stream is AudioStreamOggVorbis: stream.loop = true
	var volumen := volume_db
	volume_db = -60
	play()
	get_node("/root/DirectorAudio").registrar_musica_mundo(self)
	var tween := create_tween()
	tween.tween_property(self,"volume_db",volumen,fundido_entrada)

func _exit_tree() -> void:
	stop()
	stream = null
