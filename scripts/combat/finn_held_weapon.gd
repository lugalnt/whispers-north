extends Node3D
## Attaches the equipped icon to the grip in each native 32x32 pose.
const HANDS := [Vector2(13,25), Vector2(11,24), Vector2(9,17), Vector2(9,12), Vector2(26,20), Vector2(21,26), Vector2(12,23), Vector2(13,25)]
const ANGLES := [-35.0, 40.0, 120.0, 100.0, 0.0, -65.0, -45.0, -35.0]
var actor: AnimatedSprite3D
var item: InventoryItem
var pivot: Node3D
var icon: Sprite3D

func configurar(sprite: AnimatedSprite3D, arma: InventoryItem) -> void:
	actor = sprite
	item = arma

func _ready() -> void:
	pivot = Node3D.new()
	add_child(pivot)
	icon = Sprite3D.new()
	icon.texture = item.icono
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	icon.shaded = false
	icon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if item.icono:
		var size := item.icono.get_size()
		icon.pixel_size = (1.65 if item.familia_arma == InventoryItem.FamiliaArma.COLOSAL else 1.15) / maxf(size.x,size.y)
		icon.position = Vector3((0.5-item.agarre_arma.x)*size.x, (item.agarre_arma.y-0.5)*size.y, 0) * icon.pixel_size
	pivot.add_child(icon)
	actor.frame_changed.connect(actualizar)
	actor.animation_changed.connect(actualizar)
	actualizar()

func _exit_tree() -> void:
	if is_instance_valid(actor):
		if actor.frame_changed.is_connected(actualizar): actor.frame_changed.disconnect(actualizar)
		if actor.animation_changed.is_connected(actualizar): actor.animation_changed.disconnect(actualizar)

func _process(_delta: float) -> void:
	actualizar()

func actualizar() -> void:
	if not is_instance_valid(actor) or pivot == null: return
	var index := 0
	match actor.animation:
		&"weapon_prepare", &"weapon_swing": index = actor.frame
		&"weapon_release": index = actor.frame + 4
	index = clampi(index,0,7)
	var hand: Vector2 = HANDS[index] + Vector2(0.5,0.5)
	var mirror := -1.0 if actor.flip_h else 1.0
	var camera := get_viewport().get_camera_3d()
	var right := Vector3.RIGHT
	if camera: right = Vector3(camera.global_basis.x.x,0,camera.global_basis.x.z).normalized()
	global_basis = Basis(right,Vector3.UP,right.cross(Vector3.UP)).orthonormalized()
	global_position = actor.global_position + global_basis * Vector3((hand.x-16.0)*mirror*actor.pixel_size,(16.0-hand.y)*actor.pixel_size,0.025)
	var reflect := Basis(Vector3(mirror,0,0),Vector3.UP,Vector3.BACK)
	pivot.basis = reflect * Basis(Vector3.BACK,deg_to_rad(ANGLES[index]-item.angulo_hoja))
