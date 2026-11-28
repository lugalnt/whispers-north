extends SceneTree

const DIR := "res://assets/sprites/player/defense_v1/"
const CLIPS := ["block", "jump"]
const TIMES := [[0.05,0.05,0.07,0.10,0.08,0.06,0.06,0.05], [0.04,0.04,0.07,0.10,0.10,0.12,0.10,0.05]]

func _initialize() -> void:
	var original := Image.load_from_file("res://assets/sprites/player/Finn (Prota)/16x32 Walk-Sheet.png")
	var palette: Array[Color] = []
	for y in original.get_height():
		for x in original.get_width():
			var c := original.get_pixel(x,y)
			if c.a > 0.9 and not palette.has(c): palette.append(c)
	var atlas := Image.create(256,64,false,Image.FORMAT_RGBA8)
	atlas.fill(Color(0,0,0,0))
	for row in 2:
		var source := Image.load_from_file(DIR+"source/generated_"+CLIPS[row]+".png")
		for i in 8:
			var start := Vector2i(roundi((i%4)*source.get_width()/4.0),roundi((i/4)*source.get_height()/2.0))
			var end := Vector2i(roundi((i%4+1)*source.get_width()/4.0),roundi((i/4+1)*source.get_height()/2.0))
			var cell := source.get_region(Rect2i(start,end-start))
			cell.resize(32,32,Image.INTERPOLATE_NEAREST)
			for y in 32:
				for x in 32:
					var c := cell.get_pixel(x,y)
					if c.a < 0.6:
						cell.set_pixel(x,y,Color(0,0,0,0))
						continue
					var closest := palette[0]
					var dist := INF
					for p in palette:
						var d := Vector3(c.r-p.r,c.g-p.g,c.b-p.b).length_squared()
						if d < dist:
							dist = d
							closest = p
					cell.set_pixel(x,y,closest)
			var bounds := cell.get_used_rect()
			# Shared foot anchor; actual jump elevation is applied by the battler.
			atlas.blit_rect(cell,Rect2i(0,0,32,32),Vector2i(i*32,row*32+32-bounds.end.y))
		for i in [0,7]:
			atlas.fill_rect(Rect2i(i*32,row*32,32,32),Color(0,0,0,0))
			atlas.blit_rect(original,Rect2i(256,0,32,32),Vector2i(i*32,row*32))
	assert(atlas.save_png(DIR+"finn_defense.png") == OK)
	var lines := PackedStringArray(['[gd_resource type="SpriteFrames" load_steps=18 format=3]', '', '[ext_resource type="Texture2D" path="'+DIR+'finn_defense.png" id="1"]'])
	for i in 16:
		lines.append('\n[sub_resource type="AtlasTexture" id="F%d"]\natlas = ExtResource("1")\nregion = Rect2(%d, %d, 32, 32)' % [i,(i%8)*32,(i/8)*32])
	lines.append('\n[resource]\nanimations = [')
	var metadata := {"image":"finn_defense.png","cell_size":[32,32],"columns":8,"animations":{}}
	for row in 2:
		var entries := PackedStringArray()
		for i in 8: entries.append('{"duration": %.3f, "texture": SubResource("F%d")}' % [TIMES[row][i],row*8+i])
		lines.append('{"frames": [%s], "loop": false, "name": &"%s", "speed": 1.0}%s' % [", ".join(entries),CLIPS[row],"," if row==0 else ""])
		metadata.animations[CLIPS[row]] = {"row":row,"durations_seconds":TIMES[row],"loop":false}
	metadata["jump_motion"] = {"takeoff_seconds":0.08,"apex_seconds":0.25,"descent_seconds":0.35,"landing_seconds":0.47,"height_world_units":1.3}
	metadata["block_contact_frame"] = 2
	lines.append("]")
	FileAccess.open(DIR+"frames.tres",FileAccess.WRITE).store_string("\n".join(lines)+"\n")
	FileAccess.open(DIR+"finn_defense.json",FileAccess.WRITE).store_string(JSON.stringify(metadata,"\t")+"\n")
	var preview := atlas.duplicate()
	preview.resize(1536,384,Image.INTERPOLATE_NEAREST)
	preview.save_png("res://tests/finn_defense_sheet.png")
	print("FINN_DEFENSE_BUILD_OK")
	quit()
