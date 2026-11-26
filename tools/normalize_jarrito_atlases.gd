extends SceneTree
func _initialize():
	var inputs = ["C:/Users/angel/.codex/generated_images/01a1d5ec-c4f6-7781-9a9b-0a549718f7c6/exec-2135c755-a695-49bc-9248-f07cf6600929.png", "C:/Users/angel/.codex/generated_images/01a1d5ec-c4f6-7781-9a9b-0a549718f7c6/exec-2458a2e5-cb39-4220-97f4-4a9055d137f3.png"]
	for i in 2:
		var im := Image.load_from_file(inputs[i])
		im.resize(256,256,Image.INTERPOLATE_NEAREST)
		var colors: Array[Color] = []
		for hex in ["211816","4c3029","754839","a56850","c28b69","e3ad85","f2c99a","883921","c53e20","ef6625","ffa044","fff0bb","315b54","3e8278","68a495","d9e5bc","ba8b27"]:
			colors.append(Color(hex))
		for y in 256:
			for x in 256:
				var c := im.get_pixel(x,y)
				if c.a < 0.5:
					im.set_pixel(x,y,Color.TRANSPARENT)
					continue
				var best := colors[0]
				var distance := INF
				for color in colors:
					var d := Vector3(c.r-color.r,c.g-color.g,c.b-color.b).length_squared()
					if d < distance:
						distance = d
						best = color
				im.set_pixel(x,y,best)
		var variant: String = ["Escupidor","Kamikaze"][i]
		assert(im.save_png("res://assets/creatures/Jarrito"+variant+"/combat/Jarrito"+variant+"_Combat.png") == OK)
		print(variant," 256x256; 16 frames 64x64")
	quit()
