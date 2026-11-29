extends SceneTree
const PROPS = preload("res://scripts/cinematics/opening_props.gd")
const OUT := "res://assets/cinematics/opening_v1/"
func _initialize() -> void:
	for prop in [PROPS.crate(),PROPS.arch(),PROPS.portal()]:
		own(prop,prop)
		var packed := PackedScene.new()
		assert(packed.pack(prop)==OK)
		assert(ResourceSaver.save(packed,OUT+prop.name+".tscn")==OK)
		prop.free()
	var source := Image.load_from_file(OUT+"finn_sleep_v2_source.png")
	# Close-up poses use 64px cells so glasses and eyelids survive the reduction.
	var result := Image.create(256,64,false,Image.FORMAT_RGBA8)
	result.fill(Color(0,0,0,0))
	var cell_width := source.get_width()/4
	for i in 4:
		var cell := source.get_region(Rect2i(i*cell_width,0,cell_width,source.get_height()))
		cell = cell.get_region(cell.get_used_rect())
		var ratio := minf(56.0/cell.get_width(),58.0/cell.get_height())
		cell.resize(roundi(cell.get_width()*ratio),roundi(cell.get_height()*ratio),Image.INTERPOLATE_NEAREST)
		result.blit_rect(cell,Rect2i(Vector2i.ZERO,cell.get_size()),Vector2i(i*64+(64-cell.get_width())/2,62-cell.get_height()))
	# Match the native protagonist palette; discard soft source alpha after nearest sampling.
	var reference := Image.load_from_file("res://assets/sprites/player/Finn (Prota)/16x32 Walk-Sheet.png")
	var palette: Array[Color] = []
	for y in reference.get_height():
		for x in reference.get_width():
			var c := reference.get_pixel(x,y)
			if c.a>0.99 and not palette.has(c): palette.append(c)
	for y in 64:
		for x in 256:
			var c := result.get_pixel(x,y)
			if c.a<0.5:
				result.set_pixel(x,y,Color(0,0,0,0))
				continue
			var nearest := Color.BLACK
			var distance := INF
			for p in palette:
				var d := Vector3(c.r,c.g,c.b).distance_squared_to(Vector3(p.r,p.g,p.b))
				if d<distance:
					distance=d
					nearest=p
			result.set_pixel(x,y,nearest)
	assert(result.save_png(OUT+"finn_sleep_v2.png")==OK)
	var father := Image.load_from_file(OUT+"erland_walk_v3_source.png")
	var cells: Array[Image] = []
	var bounds := Rect2i()
	for i in 8:
		var cell := father.get_region(Rect2i((i%4)*(father.get_width()/4),(i/4)*(father.get_height()/2),father.get_width()/4,father.get_height()/2))
		cells.append(cell)
		bounds = cell.get_used_rect() if i==0 else bounds.merge(cell.get_used_rect())
	var walking := Image.create(128,64,false,Image.FORMAT_RGBA8)
	walking.fill(Color(0,0,0,0))
	var factor := minf(26.0/bounds.size.x,28.0/bounds.size.y)
	for i in 8:
		var cell := cells[i].get_region(bounds)
		cell.resize(roundi(bounds.size.x*factor),roundi(bounds.size.y*factor),Image.INTERPOLATE_NEAREST)
		for y in cell.get_height():
			for x in cell.get_width():
				var c := cell.get_pixel(x,y)
				c.a = 1.0 if c.a>=0.5 else 0.0
				cell.set_pixel(x,y,c)
		walking.blit_rect(cell,Rect2i(Vector2i.ZERO,cell.get_size()),Vector2i((i%4)*32+(32-cell.get_width())/2,(i/4)*32+32-cell.get_height()))
	assert(walking.save_png(OUT+"erland_walk_v3.png")==OK)
	# Original quiet, wordless call: swelling low harmonics, no sampled speech.
	var data := PackedByteArray()
	data.resize(22050*8*2)
	for i in 22050*8:
		var t := i/22050.0
		var envelope := pow(sin(PI*t/8.0),2)
		var sample := (sin(TAU*110*t)+0.3*sin(TAU*164.8*t)+0.2*sin(TAU*220.5*t))*0.16*envelope
		data.encode_s16(i*2,int(sample*32767))
	var sound := AudioStreamWAV.new()
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	sound.mix_rate = 22050
	sound.data = data
	assert(sound.save_to_wav(OUT+"dream_call.wav")==OK)
	print("OPENING ASSETS BUILT: 3 native scenes, four crisp 64px Finn close-up poses")
	quit()
func own(node: Node, root_node: Node) -> void:
	for child in node.get_children():
		child.owner = root_node
		own(child,root_node)
