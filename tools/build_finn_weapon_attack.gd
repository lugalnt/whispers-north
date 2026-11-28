extends SceneTree

const DIR := "res://assets/sprites/player/weapon_attack_v1/"
const TIMES := [0.08, 0.10, 0.12, 0.12, 0.06, 0.10, 0.12, 0.10]

func _initialize() -> void:
	var original := Image.load_from_file("res://assets/sprites/player/Finn (Prota)/16x32 Walk-Sheet.png")
	var source := Image.load_from_file(DIR + "source/generated_attack.png")
	var palette: Array[Color] = []
	for y in original.get_height():
		for x in original.get_width():
			var c := original.get_pixel(x,y)
			if c.a > 0.9 and not palette.has(c): palette.append(c)
	var atlas := Image.create(256,32,false,Image.FORMAT_RGBA8)
	atlas.fill(Color(0,0,0,0))
	for i in 8:
		var start := Vector2i(roundi((i % 4) * source.get_width()/4.0), roundi((i / 4) * source.get_height()/2.0))
		var end := Vector2i(roundi((i % 4 + 1) * source.get_width()/4.0), roundi((i / 4 + 1) * source.get_height()/2.0))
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
		atlas.blit_rect(cell,Rect2i(0,0,32,32),Vector2i(i*32,32-bounds.end.y))
	# Reuse the exact standing pixels for the entry/exit of the new motion.
	for i in [0,7]:
		atlas.fill_rect(Rect2i(i*32,0,32,32),Color(0,0,0,0))
		atlas.blit_rect(original,Rect2i(256,0,32,32),Vector2i(i*32,0))
	assert(atlas.save_png(DIR + "finn_weapon_attack.png") == OK)
	var lines := PackedStringArray(['[gd_resource type="SpriteFrames" load_steps=10 format=3]', '', '[ext_resource type="Texture2D" path="' + DIR + 'finn_weapon_attack.png" id="1"]'])
	for i in 8: lines.append('\n[sub_resource type="AtlasTexture" id="F%d"]\natlas = ExtResource("1")\nregion = Rect2(%d, 0, 32, 32)' % [i,i*32])
	lines.append('\n[resource]\nanimations = [')
	var names := ["weapon_swing", "weapon_prepare", "weapon_release"]
	for n in 3:
		var entries := PackedStringArray()
		for i in range(4 if n == 2 else 0,4 if n == 1 else 8):
			entries.append('{"duration": %.3f, "texture": SubResource("F%d")}' % [TIMES[i],i])
		lines.append('{"frames": [%s], "loop": false, "name": &"%s", "speed": 1.0}%s' % [", ".join(entries),names[n],"," if n < 2 else ""])
	lines.append("]")
	FileAccess.open(DIR+"frames.tres",FileAccess.WRITE).store_string("\n".join(lines)+"\n")
	FileAccess.open(DIR+"finn_weapon_attack.json",FileAccess.WRITE).store_string(JSON.stringify({"image":"finn_weapon_attack.png","cell_size":[32,32],"columns":8,"durations_seconds":TIMES,"contact_frame":4,"contact_seconds":0.42,"clips":{"weapon_swing":[0,7],"weapon_prepare":[0,3],"weapon_release":[4,7]}},"\t")+"\n")
	var preview := atlas.duplicate()
	preview.resize(1536,192,Image.INTERPOLATE_NEAREST)
	preview.save_png("res://tests/finn_weapon_sheet.png")
	print("FINN_WEAPON_BUILD_OK")
	quit()
