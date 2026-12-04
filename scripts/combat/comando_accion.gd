class_name ComandoAccion
extends Control

## Comando de acción estilo Paper Mario: pulsar el botón justo en el momento del impacto.
##
## Es la pieza reutilizable para TODAS las mecánicas de timing (golpe a tiempo, esquive,
## defensa, superguardia, saltos encadenados...). Las acciones lo usan así:
##
##     # Arranca la animación de la acción para que el impacto caiga dentro de 0.6 s...
##     var resultado := await arena.comando.ejecutar(0.6, 0.18, 0.05, arena.a_pantalla(pos))
##     if resultado == ComandoAccion.Resultado.EXITO:
##         ...bonus de daño / esquive...
##
## Reglas:
##   - La ventana válida es [impacto - ventana_antes, impacto + ventana_despues].
##   - Pulsar ANTES de la ventana = ANTICIPADO (bloquea el intento, como en Paper Mario:
##     así no sirve machacar el botón).
##   - `ejecutar()` nunca devuelve antes del momento del impacto, así la acción puede aplicar
##     el daño justo al terminar el await.
##
## Botón: acción `interact` del Input Map (ver docs/INPUT_MAP.md). No se leen teclas crudas.
##
## Visual: texturas nórdicas normalizadas, etiqueta dinámica y anillo que se cierra.
## Para un look definitivo se puede sustituir por sprites/AnimationPlayer manteniendo la
## misma API (`ejecutar` + señal `resuelto`).

const TEXTURAS_QTE = {
	"base": preload("res://assets/sprites/ui/nordic_qte_v1/button_base.png"),
	"anillo": preload("res://assets/sprites/ui/nordic_qte_v1/timing_ring.png"),
	"flecha": preload("res://assets/sprites/ui/nordic_qte_v1/direction_arrow.png"),
	"exito": preload("res://assets/sprites/ui/nordic_qte_v1/result_success.png"),
	"fallo": preload("res://assets/sprites/ui/nordic_qte_v1/result_miss.png"),
	"pronto": preload("res://assets/sprites/ui/nordic_qte_v1/result_early.png"),
}
static var _atlas_qte: Dictionary = {}
const INPUT_HINTS = preload("res://scripts/ui/input_hints.gd")
const PLAYSTATION = preload("res://scripts/ui/qte_playstation.gd")

## Recorte en memoria; conserva PNG originales y evita que sus márgenes alteren el tamaño.
func _preparar_texturas_qte() -> void:
	if not _atlas_qte.is_empty(): return
	for clave in TEXTURAS_QTE:
		var textura: Texture2D = TEXTURAS_QTE[clave]
		var imagen := textura.get_image()
		if imagen.is_compressed(): imagen.decompress()
		var atlas := AtlasTexture.new()
		atlas.atlas = textura
		atlas.region = Rect2(imagen.get_used_rect())
		if clave == "base": atlas.region = Rect2(132,132,990,990)
		elif clave == "anillo": atlas.region = Rect2(130,131,992,992)
		_atlas_qte[clave] = atlas

func _dibujar_textura_qte(clave: String, centro: Vector2, diametro: float, tinte: Color = Color.WHITE, angulo: float = 0.0) -> void:
	var textura: Texture2D = _atlas_qte[clave]
	var tam: Vector2 = textura.get_size()
	tam *= diametro / maxf(tam.x, tam.y)
	draw_set_transform(centro, angulo)
	draw_texture_rect(textura, Rect2(-tam * 0.5, tam), false, tinte)
	draw_set_transform(Vector2.ZERO)

enum Resultado { EXITO, FALLO, ANTICIPADO }

signal resuelto(resultado: Resultado)

## Acción del Input Map que se usa para los comandos
@export var accion_input: StringName = &"interact"
@export var radio_boton: float = 24.0
## Tamaño inicial del anillo (en múltiplos del radio del botón)
@export var escala_anillo_inicial: float = 3.2
@export var color_boton: Color = Color(0.13, 0.15, 0.22, 0.92)
@export var color_borde: Color = Color(1.0, 1.0, 1.0, 0.95)
@export var color_anillo: Color = Color(1.0, 1.0, 1.0, 0.85)
@export var color_ventana: Color = Color(0.45, 1.0, 0.55, 1.0)
@export var color_exito: Color = Color(0.45, 1.0, 0.55)
@export var color_fallo: Color = Color(0.75, 0.78, 0.85)
@export var color_anticipado: Color = Color(1.0, 0.65, 0.3)
@export var duracion_feedback: float = 0.55

var ultimo_perfecto: bool = false
var _ventana_perfecta: float = 0.0
var _indicacion: String = ""
var _activo: bool = false
var _mostrar_indicador: bool = true
var _t: float = 0.0
var _impacto: float = 0.0
var _antes: float = 0.0
var _despues: float = 0.0
var _resultado: Resultado = Resultado.FALLO
var _centro: Vector2 = Vector2.ZERO
var _usando_mando: bool = false

var _es_secuencia: bool = false
var _secuencia_acciones: Array[StringName] = []
var _indice_secuencia: int = 0
var _tiempo_por_paso: float = 0.65

var _texto_feedback: String = ""
var _color_feedback: Color = Color.WHITE
var _t_feedback: float = 0.0

const ACCIONES_SECUENCIA: Array[StringName] = [
	&"move_up",
	&"move_down",
	&"move_left",
	&"move_right",
	&"interact"
]

func _ready() -> void:
	_preparar_texturas_qte()
	_usando_mando = not Input.get_connected_joypads().is_empty()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	set_process(false)

## Abre una ventana de timing para un único botón. `tiempo_impacto` = segundos hasta el impacto.
func ejecutar(tiempo_impacto: float, ventana_antes: float = 0.18, ventana_despues: float = 0.05,
		posicion_pantalla: Vector2 = Vector2(-1, -1), mostrar_indicador: bool = true,
		ventana_perfecta: float = 0.0, indicacion: String = "") -> Resultado:
	if _activo:
		push_warning("ComandoAccion: ya hay un comando en curso.")
		return Resultado.FALLO

	ultimo_perfecto = false
	_ventana_perfecta = maxf(ventana_perfecta, 0.0)
	_indicacion = indicacion
	_es_secuencia = false
	_secuencia_acciones.clear()
	_indice_secuencia = 0
	_impacto = maxf(tiempo_impacto, 0.01)
	_antes = maxf(ventana_antes, 0.0)
	_despues = maxf(ventana_despues, 0.0)
	_t = 0.0
	_resultado = Resultado.FALLO
	_mostrar_indicador = mostrar_indicador
	_centro = posicion_pantalla if posicion_pantalla.x >= 0.0 else size * Vector2(0.5, 0.45)
	_ajustar_centro()
	_texto_feedback = ""
	_activo = true
	set_process(true)
	queue_redraw()

	var resultado: Resultado = await resuelto

	# Nunca devolver antes del impacto: así la animación y el daño quedan sincronizados
	var falta: float = _impacto - _t
	if falta > 0.0:
		await get_tree().create_timer(falta, true).timeout
	return resultado

## Ejecuta una secuencia encadenada de varios botones (movimiento y acción) con timing por cada uno.
func ejecutar_secuencia(secuencia: Array[StringName], tiempo_por_paso: float = 0.65,
		ventana_antes: float = 0.25, ventana_despues: float = 0.12,
		posicion_pantalla: Vector2 = Vector2(-1, -1), mostrar_indicador: bool = true) -> Resultado:
	if _activo:
		push_warning("ComandoAccion: ya hay un comando en curso.")
		return Resultado.FALLO

	if secuencia.is_empty():
		return Resultado.EXITO

	ultimo_perfecto = false
	_ventana_perfecta = 0.0
	_indicacion = ""
	_es_secuencia = true
	_secuencia_acciones = secuencia.duplicate()
	_indice_secuencia = 0
	_tiempo_por_paso = maxf(tiempo_por_paso, 0.1)
	_impacto = _tiempo_por_paso
	_antes = maxf(ventana_antes, 0.0)
	_despues = maxf(ventana_despues, 0.0)
	_t = 0.0
	_resultado = Resultado.FALLO
	_mostrar_indicador = mostrar_indicador
	_centro = posicion_pantalla if posicion_pantalla.x >= 0.0 else size * Vector2(0.5, 0.45)
	_ajustar_centro()
	_texto_feedback = ""
	_activo = true
	set_process(true)
	queue_redraw()

	var resultado: Resultado = await resuelto

	var falta: float = _impacto - _t
	if falta > 0.0:
		await get_tree().create_timer(falta, true).timeout
	return resultado

func esta_activo() -> bool:
	return _activo

func _process(delta: float) -> void:
	if _activo:
		_t += delta
		if _t > _impacto + _despues:
			_resolver(Resultado.FALLO)
	elif _t_feedback > 0.0:
		_t_feedback -= delta
		if _t_feedback <= 0.0:
			_texto_feedback = ""
			set_process(false)
	queue_redraw()

func _input(event: InputEvent) -> void:
	INPUT_HINTS.registrar(event)
	if event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf(event.axis_value) > 0.3):
		_usando_mando = true
	elif event is InputEventKey:
		_usando_mando = false

func _unhandled_input(event: InputEvent) -> void:
	if not _activo:
		return

	if _es_secuencia:
		var accion_pulsada: StringName = &""
		for acc in ACCIONES_SECUENCIA:
			if event.is_action_pressed(acc) and not event.is_echo():
				accion_pulsada = acc
				break
		
		if accion_pulsada == &"":
			return
		
		get_viewport().set_input_as_handled()
		var accion_esperada: StringName = _secuencia_acciones[_indice_secuencia]
		
		if accion_pulsada == accion_esperada:
			if _t < _impacto - _antes:
				_texto_feedback = "¡Muy pronto!"
				_color_feedback = color_anticipado
				_resolver(Resultado.ANTICIPADO)
			else:
				_indice_secuencia += 1
				if _indice_secuencia >= _secuencia_acciones.size():
					_texto_feedback = "¡PERFECTO!"
					_color_feedback = color_exito
					_resolver(Resultado.EXITO)
				else:
					_t = 0.0
					_texto_feedback = "¡Bien!"
					_color_feedback = color_exito
					_t_feedback = 0.25
					queue_redraw()
		else:
			_texto_feedback = "¡Fallo!"
			_color_feedback = color_fallo
			_resolver(Resultado.FALLO)
	else:
		if not event.is_action_pressed(accion_input) or event.is_echo():
			return
		get_viewport().set_input_as_handled()
		if _t < _impacto - _antes:
			_resolver(Resultado.ANTICIPADO)
		elif _t > _impacto + _despues:
			_resolver(Resultado.FALLO)
		else:
			_resolver(Resultado.EXITO)

func _resolver(resultado: Resultado) -> void:
	if not _activo:
		return
	_activo = false
	_resultado = resultado
	ultimo_perfecto = resultado == Resultado.EXITO and not _es_secuencia and _ventana_perfecta > 0.0 and absf(_t - _impacto) <= _ventana_perfecta
	if _mostrar_indicador or resultado == Resultado.EXITO:
		match resultado:
			Resultado.EXITO:
				if _texto_feedback.is_empty():
					_texto_feedback = "¡Perfecto!" if ultimo_perfecto else "¡Bien!"
				_color_feedback = color_exito
			Resultado.ANTICIPADO:
				_texto_feedback = "¡Muy pronto!"
				_color_feedback = color_anticipado
			_:
				if _texto_feedback.is_empty():
					_texto_feedback = "¡Fallo!"
				_color_feedback = color_fallo
		_t_feedback = duracion_feedback
	resuelto.emit(resultado)

# ---------------------------------------------------------------------------
# Dibujo
# ---------------------------------------------------------------------------

func _draw() -> void:
	var fuente: Font = ThemeDB.fallback_font
	if _activo and _mostrar_indicador:
		if _es_secuencia:
			_dibujar_secuencia(fuente)
		else:
			_dibujar_boton_individual(fuente, _centro, accion_input, true)

	if _texto_feedback != "":
		var vida: float = clampf(_t_feedback / duracion_feedback, 0.0, 1.0)
		var subida: float = (1.0 - vida) * 18.0
		var tam: int = 26
		var ancho_f: float = fuente.get_string_size(_texto_feedback, HORIZONTAL_ALIGNMENT_CENTER, -1, tam).x
		var pos: Vector2 = _centro + Vector2(-ancho_f * 0.5, (fuente.get_ascent(tam)-fuente.get_descent(tam))*0.5 - subida)
		var color_f: Color = Color(_color_feedback, vida)
		draw_string_outline(fuente, pos, _texto_feedback, HORIZONTAL_ALIGNMENT_CENTER, -1, tam, 6, Color(0, 0, 0, 0.7 * vida))
		draw_string(fuente, pos, _texto_feedback, HORIZONTAL_ALIGNMENT_CENTER, -1, tam, color_f)

func _dibujar_secuencia(fuente: Font) -> void:
	var cant: int = _secuencia_acciones.size()
	var separacion: float = radio_boton * 2.6
	var offset_inicio_x: float = -float(cant - 1) * 0.5 * separacion
	
	for i in range(cant):
		var pos_i: Vector2 = _centro + Vector2(offset_inicio_x + float(i) * separacion, 0.0)
		var acc: StringName = _secuencia_acciones[i]
		
		if i < _indice_secuencia:
			_dibujar_textura_qte("exito", pos_i, radio_boton * 2.0)
		else:
			_dibujar_boton_individual(fuente, pos_i, acc, i == _indice_secuencia)

func en_ventana_perfecta() -> bool:
	return _activo and not _es_secuencia and _ventana_perfecta > 0.0 and absf(_t - _impacto) <= _ventana_perfecta and _t >= _impacto - _antes and _t <= _impacto + _despues

func _dibujar_boton_individual(fuente: Font, centro: Vector2, acc: StringName, con_anillo: bool) -> void:
	var progreso: float = clampf(_t / _impacto, 0.0, 1.0)
	var en_ventana: bool = con_anillo and _t >= _impacto - _antes
	var tinte := Color.WHITE if con_anillo else Color(0.65, 0.7, 0.75, 0.65)
	_dibujar_textura_qte("base", centro, radio_boton * 2.0, tinte)
	if con_anillo and _ventana_perfecta > 0.0:
		# Diana fija: el anillo móvil converge aquí al llegar el impacto.
		var oro := Color(1.0, 0.82, 0.22, 1.0 if en_ventana_perfecta() else 0.45)
		draw_arc(centro, radio_boton * 1.08, 0, TAU, 64, oro, 4.0 if en_ventana_perfecta() else 1.5, true)
		if en_ventana_perfecta():
			for i in range(4):
				var dir := Vector2.from_angle(PI * 0.25 + i * PI * 0.5)
				draw_line(centro + dir * radio_boton * 1.35, centro + dir * radio_boton * 1.65, oro, 3.0, true)
	if con_anillo:
		var radio_anillo: float = lerpf(radio_boton * escala_anillo_inicial, radio_boton * 1.08, progreso)
		_dibujar_textura_qte("anillo", centro, radio_anillo * 2.0, Color(1.0,0.82,0.22) if en_ventana_perfecta() else (color_ventana if en_ventana else Color.WHITE))
	var icono := _icono_accion(acc)
	if icono != null:
		var lado := radio_boton * 1.4
		draw_texture_rect(icono, Rect2(centro - Vector2.ONE * lado * 0.5, Vector2.ONE * lado), false, tinte)
	elif acc in [&"move_up", &"move_right", &"move_down", &"move_left"]:
		var giro: float = {&"move_up": 0.0, &"move_right": PI * 0.5, &"move_down": PI, &"move_left": -PI * 0.5}[acc]
		_dibujar_textura_qte("flecha", centro, radio_boton * 1.1, tinte, giro)
	else:
		var etiqueta: String = _etiqueta_accion(acc)
		var tam_fuente: int = 22 if etiqueta.length() <= 2 else 13
		var ancho: float = fuente.get_string_size(etiqueta, HORIZONTAL_ALIGNMENT_CENTER, -1, tam_fuente).x
		var pos := centro + Vector2(-ancho * 0.5, (fuente.get_ascent(tam_fuente)-fuente.get_descent(tam_fuente))*0.5)
		draw_string_outline(fuente, pos, etiqueta, HORIZONTAL_ALIGNMENT_CENTER, -1, tam_fuente, 3, Color.BLACK)
		draw_string(fuente, pos, etiqueta, HORIZONTAL_ALIGNMENT_CENTER, -1, tam_fuente, tinte)

func _etiqueta_accion(acc: StringName) -> String:
	if _usando_mando:
		return INPUT_HINTS.accion(acc, true)
	match acc:
		&"move_up":
			return "↑"
		&"move_down":
			return "↓"
		&"move_left":
			return "←"
		&"move_right":
			return "→"
		&"interact":
			return _nombre_boton_interact()
		_:
			return INPUT_HINTS.accion(acc, false)

func _familia_mando() -> String:
	return INPUT_HINTS.familia_actual()

func _icono_accion(acc: StringName) -> Texture2D:
	if _usando_mando and _familia_mando() == "ps":
		return PLAYSTATION.icono_accion(acc)
	return null

func _nombre_boton_interact() -> String:
	for evento in InputMap.action_get_events(&"interact"):
		if evento is InputEventKey:
			var tecla: InputEventKey = evento
			var codigo: Key = tecla.keycode
			if int(tecla.physical_keycode) != 0:
				codigo = tecla.physical_keycode if DisplayServer.get_name() == "headless" else DisplayServer.keyboard_get_keycode_from_physical(tecla.physical_keycode)
			var texto: String = OS.get_keycode_string(codigo)
			if texto != "":
				return texto
	return "E"

func _nombre_boton() -> String:
	return _etiqueta_accion(accion_input)

func _ajustar_centro() -> void:
	var radio := radio_boton * escala_anillo_inicial
	var semiancho := radio + (maxi(0, _secuencia_acciones.size() - 1) * radio_boton * 1.3 if _es_secuencia else 0.0)
	semiancho = minf(semiancho + 12.0, size.x * 0.5)
	_centro.x = clampf(_centro.x, semiancho, maxf(semiancho, size.x - semiancho))
	var margen_y := minf(radio + 40.0, size.y * 0.5)
	_centro.y = clampf(_centro.y, margen_y, maxf(margen_y, size.y - margen_y))
