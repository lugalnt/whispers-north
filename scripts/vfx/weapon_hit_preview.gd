extends Node2D

const FRAMES = preload("res://assets/sprites/vfx/weapon_hit_v1/frames.tres")

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("283532"))
	var clips := ["slash", "slash_diagonal", "thrust", "impact"]
	var titles := ["Corte", "Corte diagonal", "Estocada", "Impacto"]
	for i in 4:
		var sprite := AnimatedSprite2D.new()
		sprite.sprite_frames = FRAMES
		sprite.position = Vector2(170 + (i % 2) * 330, 160 + (i / 2) * 280)
		sprite.scale = Vector2(4, 4)
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.animation = clips[i]
		add_child(sprite)
		var label := Label.new()
		label.text = titles[i] + " · 64 × 64"
		label.position = sprite.position + Vector2(-100, 100)
		add_child(label)
		var timer := Timer.new()
		timer.wait_time = 0.9
		timer.autostart = true
		timer.timeout.connect(func(): sprite.stop(); sprite.play())
		add_child(timer)
		sprite.play()
