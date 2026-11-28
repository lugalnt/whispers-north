extends SceneTree
func _initialize() -> void:
	var src := Image.load_from_file("res://assets/sprites/player/Finn (Prota)/16x32 Walk-Sheet.png")
	var img := Image.create(128,32,false,Image.FORMAT_RGBA8)
	img.fill(Color("3b4948"))
	for i in 4: img.blend_rect(src,Rect2i([0,128,256,288][i],0,32,32),Vector2i(i*32,0))
	img.resize(1024,256,Image.INTERPOLATE_NEAREST)
	img.save_png("res://tests/finn_weapon_reference.png")
	quit()
