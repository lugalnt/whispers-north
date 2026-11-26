extends CanvasLayer
var filtro: ColorRect
var tween: Tween
func _ready() -> void:
	layer = 18
	filtro = ColorRect.new()
	filtro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filtro.color = Color(0.22,0.65,0.75,0)
	add_child(filtro)
	filtro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func activar() -> void:
	if tween and tween.is_valid(): tween.kill()
	filtro.color.a = 0.0
	tween = create_tween()
	tween.tween_property(filtro,"color:a",0.12,0.12)
	tween.tween_property(filtro,"color:a",0.0,0.65)
	get_node("/root/DirectorAudio").reproducir(preload("res://assets/audio/sfx/snd_bell_bounce_short.wav"),2,-12,"vision_magica",0.15,self)
