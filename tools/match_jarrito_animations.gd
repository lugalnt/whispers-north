extends SceneTree
func opaque_bounds(im: Image) -> Rect2i:
	var clean := im.duplicate() as Image
	for y in clean.get_height():
		for x in clean.get_width():
			if clean.get_pixel(x,y).a < 0.7: clean.set_pixel(x,y,Color(0,0,0,0))
	return clean.get_used_rect()
func _initialize():
	var original := Image.load_from_file("res://assets/creatures/Jarro/combat/Jarro_Combat.png")
	var palette: Array[Color] = []
	for hex in ["000000","222222","522b22","69392b","774030","a95f48","bd8264","d9a17f","efbe95","f05038","ff9b64","ffe2ab","315b54","3e8278","68a495","d9e5bc","ba8b27"]: palette.append(Color(hex))
	var files = ["JarritoEscupidor","JarritoKamikaze"]
	for v in 2:
		var input := Image.load_from_file("res://assets/creatures/"+files[v]+"/source/animation_edit.png")
		var output := Image.create(1216,64,false,Image.FORMAT_RGBA8)
		for i in 19:
			var x := int((i%5)*input.get_width()/5.0)
			var y := int((i/5)*input.get_height()/4.0)
			var crop := input.get_region(Rect2i(x,y,int(input.get_width()/5.0),int(input.get_height()/4.0)))
			var ref := original.get_region(Rect2i(i*64,0,64,64))
			var target := opaque_bounds(ref)
			crop = crop.get_region(opaque_bounds(crop))
			crop.resize(target.size.x,target.size.y,Image.INTERPOLATE_NEAREST)
			for cy in crop.get_height():
				for cx in crop.get_width():
					var c := crop.get_pixel(cx,cy)
					if c.a < 0.7:
						crop.set_pixel(cx,cy,Color(0,0,0,0))
						continue
					var best := palette[0]
					var dist := INF
					for color in palette:
						var d := Vector3(c.r-color.r,c.g-color.g,c.b-color.b).length_squared()
						if d < dist:
							dist = d
							best = color
					crop.set_pixel(cx,cy,best)
			output.blit_rect(crop,Rect2i(Vector2i.ZERO,crop.get_size()),Vector2i(i*64,0)+target.position)
		# Lock the pot during idle: only the flame changes, no crawling texture or shape.
		var body := output.get_region(Rect2i(0,29,64,35))
		for i in [1,2,3,4,9,12]: output.blit_rect(body,Rect2i(0,0,64,35),Vector2i(i*64,29))
		# Small baked idle hop; keep the same body drawing while translating it.
		for i in [1,2]:
			var lift: int = 2 if i == 1 else 1
			var frame := output.get_region(Rect2i(i*64,0,64,64))
			output.fill_rect(Rect2i(i*64,0,64,64),Color(0,0,0,0))
			output.blit_rect(frame,Rect2i(0,lift,64,64-lift),Vector2i(i*64,0))
		var variant: String = ["Escupidor","Kamikaze"][v]
		assert(output.save_png("res://assets/creatures/Jarrito"+variant+"/combat/Jarrito"+variant+"_Combat.png") == OK)
		print(variant, " 19 cuadros 64x64, salto de reposo 0/2/1/0 px")
	quit()
