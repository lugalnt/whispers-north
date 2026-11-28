class_name WeaponHitVFX
extends Node3D
## One-shot camera-facing effect. No damage, colliders or weapon silhouette.

const FRAMES = preload("res://assets/sprites/vfx/weapon_hit_v1/frames.tres")
@export_enum("slash", "slash_diagonal", "thrust", "impact") var clip: String = "slash"
@export_range(0.1, 8.0) var ancho: float = 1.5
@export_range(0.1, 4.0) var velocidad: float = 1.0
@export var color: Color = Color.WHITE
@export var invertir: bool = false
@export_range(-180.0, 180.0) var angulo: float = 0.0
@export_range(0, 7) var cuadro_inicial: int = 0
var sprite: AnimatedSprite3D

func _ready() -> void:
	sprite = AnimatedSprite3D.new()
	sprite.name = "Sprite"
	sprite.sprite_frames = FRAMES
	sprite.pixel_size = maxf(ancho, 0.1) / 64.0
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.shaded = false
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sprite.modulate = color
	sprite.flip_h = invertir
	sprite.rotation.z = deg_to_rad(angulo)
	sprite.speed_scale = maxf(velocidad, 0.1)
	add_child(sprite)
	sprite.animation_finished.connect(queue_free)
	sprite.play(clip if FRAMES.has_animation(clip) else "slash")
	sprite.set_frame_and_progress(clampi(cuadro_inicial, 0, 7), 0.0)
	_process(0.0)

func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		global_basis = camera.global_basis.orthonormalized()

static func emitir(padre: Node, posicion: Vector3, animacion: String = "slash", tamano: float = 1.5, volteado: bool = false, rapidez: float = 1.0, tinte: Color = Color.WHITE, desde_contacto: bool = false) -> WeaponHitVFX:
	if not is_instance_valid(padre) or not padre.is_inside_tree(): return null
	var efecto := WeaponHitVFX.new()
	efecto.clip = animacion
	efecto.ancho = tamano
	efecto.invertir = volteado
	efecto.velocidad = rapidez
	efecto.color = tinte
	efecto.cuadro_inicial = 2 if desde_contacto else 0
	padre.add_child(efecto)
	efecto.global_position = posicion
	return efecto
