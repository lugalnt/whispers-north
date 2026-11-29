extends SceneTree
func _initialize() -> void:
	var player: Node = load("res://scenes/player/player_32.tscn").instantiate()
	var frames: SpriteFrames = player.get_node("Sprite2_5D").sprite_frames
	var sheet := Image.create(128,32,false,Image.FORMAT_RGBA8)
	sheet.fill(Color(0,0,0,0))
	for i in 4:
		var tex := frames.get_frame_texture("walk_side",i)
		var img := tex.get_image()
		if img.is_compressed(): img.decompress()
		sheet.blit_rect(img,Rect2i(Vector2i.ZERO,img.get_size()),Vector2i(i*32,0))
		print("FRAME ",i," ",img.get_used_rect())
	sheet.resize(1024,256,Image.INTERPOLATE_NEAREST)
	sheet.save_png("res://assets/cinematics/opening_v1/finn_walk_reference.png")
	player.free()
	quit()
