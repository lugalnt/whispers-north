extends CanvasLayer

const ESTADO = preload("res://scripts/core/game_state.gd")
const NOMBRES := {
	ESTADO.ESCENA_CASA: "Casa de Finn",
	ESTADO.ESCENA_VECINDAD: "Vecindad",
	ESTADO.ESCENA_PUEBLO: "Pueblo",
	ESTADO.ESCENA_CUEVA: "Cueva",
	ESTADO.ESCENA_BOSQUE: "Bosque y ruinas",
	ESTADO.ESCENA_PRUEBA_ARBOL: "Claro del bosque",
}

func cargar(ruta: String, color: Color, duracion: float) -> Error:
	%Destino.text = NOMBRES.get(ruta, "")
	%Destino.visible = not %Destino.text.is_empty()
	$Fondo.color = color
	var arbol := get_tree()
	var error := ResourceLoader.load_threaded_request(ruta, "PackedScene")
	if error != OK:
		return error

	var fundido := create_tween()
	fundido.tween_property($Fondo, "modulate:a", 1.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var avance := []
	while true:
		var estado := ResourceLoader.load_threaded_get_status(ruta, avance)
		if estado == ResourceLoader.THREAD_LOAD_FAILED or estado == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			return ERR_CANT_OPEN
		%Progreso.value = avance[0]
		if estado == ResourceLoader.THREAD_LOAD_LOADED:
			break
		await arbol.process_frame
	if fundido.is_running():
		await fundido.finished
	# Dar un fotograma al indicador completo antes de instanciar el mapa.
	await arbol.process_frame
	var zona := ResourceLoader.load_threaded_get(ruta) as PackedScene
	if zona == null:
		return ERR_INVALID_DATA

	# La pantalla pertenece al portal hasta aquí; desde ahora debe sobrevivirlo.
	reparent(arbol.root, false)
	error = arbol.change_scene_to_packed(zona)
	if error == OK:
		arbol.scene_changed.connect(_mostrar_llegada.bind(duracion), CONNECT_ONE_SHOT)
	return error

func _mostrar_llegada(duracion: float) -> void:
	var fundido := create_tween()
	fundido.tween_property($Fondo, "modulate:a", 0.0, duracion).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fundido.tween_callback(queue_free)
