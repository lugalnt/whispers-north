extends Node3D
const CLIPS = ["Idle", "Walk", "Alert", "Charge", "Attack", "Hurt", "Defeat"]
var clock := 0.0
var clip_index := -1
var models: Array[Node3D] = []
var sprites: Array[AnimatedSprite3D] = []
var caption: Label
func _ready() -> void:
	for i in 2:
		var variant: String = ["Escupidor", "Kamikaze"][i]
		var model: Node3D = load("res://assets/creatures/Jarrito"+variant+"/model/Jarrito"+variant+".tscn").instantiate()
		model.position = Vector3(2.2 - i * 4.4, 0, 0)
		add_child(model)
		models.append(model)
		var frames_path := "res://assets/creatures/Jarrito"+variant+"/combat/frames.tres"
		if ResourceLoader.exists(frames_path):
			var sprite := AnimatedSprite3D.new()
			sprite.sprite_frames = load(frames_path)
			sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
			sprite.pixel_size = 0.04
			sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			sprite.position = Vector3(model.position.x,1.2,-4.5)
			add_child(sprite)
			sprites.append(sprite)
	caption = Label.new()
	caption.position = Vector2(20,20)
	caption.add_theme_font_size_override("font_size",24)
	add_child(caption)
func _process(delta: float) -> void:
	clock += delta
	var index := int(clock / 2.5) % CLIPS.size()
	if index == clip_index: return
	clip_index = index
	var clip: String = CLIPS[index]
	caption.text = "Escupidor / Kamikaze — " + clip + "\nModelos detrás · Sprites delante"
	for model in models:
		var player: AnimationPlayer = model.get_node("AnimationPlayer")
		player.stop()
		player.play(clip)
	for sprite in sprites:
		var anim := clip.to_lower()
		if not sprite.sprite_frames.has_animation(anim): anim = "idle"
		sprite.play(anim)
