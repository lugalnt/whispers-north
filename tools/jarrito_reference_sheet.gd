extends SceneTree
func _initialize():
	var src := Image.load_from_file("res://assets/creatures/Jarro/combat/Jarro_Combat.png")
	var sheet := Image.create(320,256,false,Image.FORMAT_RGBA8)
	for i in 19: sheet.blit_rect(src,Rect2i(i*64,0,64,64),Vector2i((i%5)*64,(i/5)*64))
	sheet.resize(1280,1024,Image.INTERPOLATE_NEAREST)
	sheet.save_png("res://tests/jarrito_original_reference.png")
	quit()
