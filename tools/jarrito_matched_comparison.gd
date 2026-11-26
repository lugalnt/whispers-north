extends SceneTree
func _initialize():
	var sheet := Image.create(64*6,64*3,false,Image.FORMAT_RGBA8)
	var paths = ["Jarro/combat/Jarro_Combat.png","JarritoEscupidor/combat/JarritoEscupidor_Combat.png","JarritoKamikaze/combat/JarritoKamikaze_Combat.png"]
	for r in 3:
		var im := Image.load_from_file("res://assets/creatures/"+paths[r])
		for c in 6:
			var frame: int = [0,1,2,3,7,18][c]
			sheet.blit_rect(im,Rect2i(frame*64,0,64,64),Vector2i(c*64,r*64))
	sheet.resize(1536,768,Image.INTERPOLATE_NEAREST)
	sheet.save_png("res://tests/jarrito_matched_comparison.png")
	quit()
