extends SceneTree
const DIR = "res://assets/creatures/Coloso/"
var parts: Array[Node2D] = []
var base: Array[Vector2] = []
var viewport: SubViewport
var rig: Node2D
var palette: Array[Color] = []
var rune_effect: Node2D
func _initialize(): run.call_deferred()
func part(parent: Node2D, index: int, pos: Vector2, size: Vector2i, pivot: Vector2) -> Node2D:
	var src := Image.load_from_file(DIR+"source/mechanical_parts.png")
	var w := src.get_width()/3
	var im := src.get_region(Rect2i((index%3)*w,(index/3)*w,w,w))
	for y in im.get_height():
		for x in im.get_width():
			if im.get_pixel(x,y).a < 0.85: im.set_pixel(x,y,Color(0,0,0,0))
	im=im.get_region(im.get_used_rect())
	im.resize(size.x,size.y,Image.INTERPOLATE_NEAREST)
	quantize(im)
	im.save_png(DIR+"source/part_"+str(index)+".png")
	var n := Node2D.new()
	n.name="Part"+str(index)
	n.position=pos
	parent.add_child(n)
	var s := Sprite2D.new()
	s.texture=ImageTexture.create_from_image(im)
	s.centered=false
	s.position=-pivot
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	n.add_child(s)
	parts[index]=n
	base[index]=pos
	return n
func socket(parent: Node2D, radius: float):
	# A rigid joint remains under both overlapping pieces throughout rotation.
	for layer in 2:
		var joint := Polygon2D.new()
		var points := PackedVector2Array()
		var r := radius - layer * 1.5
		for i in 8:
			var angle := TAU * i / 8.0
			points.append(Vector2(round(cos(angle)*r),round(sin(angle)*r)))
		joint.polygon = points
		joint.color = Color("23252c") if layer==0 else Color("514e43")
		joint.z_index = -1
		parent.add_child(joint)
func quantize(im: Image):
	for y in im.get_height():
		for x in im.get_width():
			var c:=im.get_pixel(x,y)
			if c.a<0.85:
				im.set_pixel(x,y,Color(0,0,0,0))
				continue
			var best:=palette[0]
			var dist:=INF
			for col in palette:
				var d:=Vector3(c.r-col.r,c.g-col.g,c.b-col.b).length_squared()
				if d<dist:
					dist=d
					best=col
			im.set_pixel(x,y,best)
func pose(anim: String, frame: int):
	for i in 9:
		parts[i].position=base[i]
		parts[i].rotation=0
		parts[i].modulate=Color.WHITE
	rig.position=Vector2(32,32)
	rune_effect.hide()
	var k:=frame%8
	# The feet stay planted in idle; hips, chest, head and arm joints settle at different times.
	var hip: float = [0,0,1,1,0,0,-1,0][k]
	var chest: float = [0,-1,-1,0,1,1,0,0][k]
	parts[2].position.y+=hip
	parts[1].position.y+=chest
	parts[0].rotation=deg_to_rad([0,0,-3,-3,0,2,2,0][k])
	parts[3].rotation=deg_to_rad([0,0,-4,-4,-2,0,2,0][k])
	parts[4].rotation=deg_to_rad([0,2,2,0,0,4,4,0][k])
	parts[5].rotation=deg_to_rad([0,-3,-3,0,3,3,0,0][k])
	parts[6].rotation=-parts[5].rotation*0.7
	if anim=="walk":
		var step: float = [0,-12,-12,0,0,12,12,0][k]
		parts[7].rotation=deg_to_rad(step)
		parts[8].rotation=-deg_to_rad(step)
		parts[7].position.y-=maxf(0,-step)*0.3
		parts[8].position.y-=maxf(0,step)*0.3
		parts[3].rotation=-deg_to_rad(step)*0.6
		parts[4].rotation=deg_to_rad(step)*0.6
		parts[1].rotation=deg_to_rad(step)*0.12
	if anim in ["charge","attack"]:
		var wind: float = [0,12,28,28,38,38,22,0][k] if anim=="charge" else [0,12,26,38,38,-18,-8,0][k]
		parts[3].rotation=deg_to_rad(wind)
		parts[4].rotation=-deg_to_rad(wind)
		parts[5].rotation=deg_to_rad(wind*1.7)
		parts[6].rotation=-deg_to_rad(wind*1.7)
		parts[1].position.y += [0,1,2,1,1,5,3,0][k]
		parts[0].rotation=deg_to_rad([0,0,-4,-4,0,7,3,0][k])
	if anim=="hurt":
		var hit: float = [0,9,9,-4,-4,2,0,0][k]
		parts[1].rotation=deg_to_rad(hit)
		parts[0].rotation=-deg_to_rad(hit)*1.5
		parts[5].rotation=-deg_to_rad(hit)*2
		parts[6].rotation=deg_to_rad(hit)
	if anim=="attack_punch":
		# Rear shoulder winds up; one fist shoots forward while the other guards.
		var twist: float = [0,5,9,9,-10,-10,-4,0][k]
		parts[1].rotation=deg_to_rad(twist)
		parts[0].rotation=-deg_to_rad(twist)*0.6
		parts[3].rotation=deg_to_rad([0,-8,-12,-12,54,54,24,0][k])
		parts[5].rotation=deg_to_rad([0,-28,-55,-55,22,22,10,0][k])
		parts[4].rotation=deg_to_rad([0,-8,-15,-15,-12,-12,-6,0][k])
		parts[6].rotation=deg_to_rad([0,18,30,30,22,22,12,0][k])
		parts[2].rotation=deg_to_rad(twist*0.25)
	if anim=="attack_stomp":
		# The supporting leg stays planted; raised knee then a short piston-like drop.
		var lift: float = [0,4,10,14,14,0,0,0][k]
		parts[7].position.y-=lift
		parts[7].rotation=deg_to_rad([0,8,18,25,25,-8,-3,0][k])
		parts[1].position.x += [0,1,3,4,4,-2,-1,0][k]
		parts[1].position.y += [0,0,-1,-2,-2,4,2,0][k]
		parts[2].rotation=deg_to_rad([0,-2,-5,-7,-7,3,1,0][k])
		parts[3].rotation=deg_to_rad([0,5,12,18,18,-4,-2,0][k])
		parts[4].rotation=deg_to_rad([0,-6,-14,-20,-20,4,2,0][k])
	if anim=="attack_rune":
		# Both elbows open a channel in front of the chest, hold, then recoil.
		var opening: float = [0,8,16,24,24,32,12,0][k]
		parts[3].rotation=deg_to_rad(opening)
		parts[4].rotation=-deg_to_rad(opening)
		parts[5].rotation=-deg_to_rad(opening*2.0)
		parts[6].rotation=deg_to_rad(opening*2.0)
		parts[0].rotation=deg_to_rad([0,3,5,5,5,-5,-2,0][k])
		parts[1].position.y += [0,0,-1,-1,-1,2,1,0][k]
		rune_effect.visible=k>=2 and k<=6
		rune_effect.position=Vector2(-2,2)
		rune_effect.scale=Vector2.ONE*[0.0,0.0,0.45,0.7,0.7,1.3,0.5,0.0][k]
		rune_effect.rotation=deg_to_rad([0,0,0,45,45,90,90,0][k])
	# Shoulders rest over the hips, with a slight inward bend at the elbows.
	var rest_angles := [-2.0,-1.0,0.0,-6.0,5.0,-10.0,9.0,2.0,-2.0]
	for i in 9: parts[i].rotation += deg_to_rad(rest_angles[i])
	if anim=="defeat":
		var fall: float = [0,0.08,0.2,0.38,0.6,0.85,1,1][k]
		# Detach all rigid pieces into grounded debris, with staggered release.
		for i in 9:
			var n:=parts[i]
			var target:=Vector2(62+(i%5)*16,124+(i%2)*7)
			n.global_position=n.global_position.lerp(target,fall)
			n.rotation=deg_to_rad((i%2*2-1)*75*fall)
			if i==0: n.modulate=Color(1-fall*0.4,1-fall*0.4,1-fall*0.4,1)
func run():
	for h in ["000000","23252c","3b3d43","514e43","716b55","8f866a","b3aa87","d3c9a5","e8dfbc","414b35","657047","351524","5a1c32","8e2943","b64b5c","d4787c","8c3b27","c65d30","ed793d","ffd08a"]:palette.append(Color(h))
	parts.resize(9);base.resize(9)
	viewport=SubViewport.new()
	viewport.size=Vector2i(192,192)
	viewport.transparent_bg=true
	viewport.disable_3d=true
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	rig=Node2D.new();viewport.add_child(rig)
	part(rig,7,Vector2(52,78),Vector2i(23,42),Vector2(12,3))
	part(rig,8,Vector2(76,78),Vector2i(23,42),Vector2(12,3))
	part(rig,2,Vector2(64,76),Vector2i(34,22),Vector2(17,10))
	var torso=part(rig,1,Vector2(64,49),Vector2i(43,43),Vector2(21,12))
	var left=part(torso,3,Vector2(-21,-1),Vector2i(24,37),Vector2(13,15))
	var right=part(torso,4,Vector2(21,-1),Vector2i(24,37),Vector2(11,15))
	var fore_left = part(left,5,Vector2(-5,18),Vector2i(20,32),Vector2(13,5))
	var fore_right = part(right,6,Vector2(5,18),Vector2i(20,32),Vector2(7,5))
	socket(left,8)
	socket(right,8)
	socket(fore_left,7)
	socket(fore_right,7)
	part(torso,0,Vector2(0,-11),Vector2i(24,29),Vector2(12,23))
	rune_effect=Node2D.new()
	torso.add_child(rune_effect)
	for i in 4:
		var glyph := Polygon2D.new()
		glyph.polygon=PackedVector2Array([Vector2(0,-5),Vector2(4,0),Vector2(0,5),Vector2(-4,0)])
		glyph.color=Color("23252c")
		glyph.position=Vector2(cos(i*PI/2),sin(i*PI/2))*11
		rune_effect.add_child(glyph)
		var inset:=Polygon2D.new()
		inset.polygon=PackedVector2Array([Vector2(0,-3),Vector2(2,0),Vector2(0,3),Vector2(-2,0)])
		inset.color=Color("ffd08a")
		glyph.add_child(inset)
	var sheet:=Image.create(1536,1728,false,Image.FORMAT_RGBA8)
	for row in 9:
		var anim: String=["idle","walk","charge","attack","hurt","defeat","attack_punch","attack_stomp","attack_rune"][row]
		for frame in 8:
			pose(anim,frame)
			await process_frame
			await RenderingServer.frame_post_draw
			var im:=viewport.get_texture().get_image()
			if row==0 and frame==0:
				var preview := im.duplicate() as Image
				preview.resize(768,768,Image.INTERPOLATE_NEAREST)
				preview.save_png("res://tests/coloso_rest_pose.png")
			sheet.blit_rect(im,Rect2i(0,0,192,192),Vector2i(frame*192,row*192))
	assert(sheet.save_png(DIR+"combat/Coloso_Mechanical.png")==OK)
	sheet.get_region(Rect2i(0,1152,1536,576)).save_png("res://tests/coloso_extra_attacks.png")
	print("MECHANICAL_BAKE_OK 72 frames, 9 articulated parts")
	quit()
