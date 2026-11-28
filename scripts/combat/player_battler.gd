extends Battler

## Usa siempre el personaje de 32x32 y añade el golpe sin mutar sus SpriteFrames.
const PERSONAJE_32 = preload("res://scenes/player/player_32.tscn")
const PUNCH_32 = preload("res://data/combat/player_punch_32.tres")
const WEAPON_32 = preload("res://assets/sprites/player/weapon_attack_v1/frames.tres")
const DEFENSE_32 = preload("res://assets/sprites/player/defense_v1/frames.tres")
var _defensa_id: int = 0
var _defensa_activa: bool = false
var _salto_defensivo: Tween

func copiar_sprite_de(_jugador_campo: Node) -> void:
	var personaje: Node = PERSONAJE_32.instantiate()
	super.copiar_sprite_de(personaje)
	personaje.free()
	var sprite := visual as AnimatedSprite3D
	if sprite == null or sprite.sprite_frames == null:
		return
	var frames: SpriteFrames = sprite.sprite_frames.duplicate()
	var ataque: SpriteFrames = PUNCH_32
	if frames.has_animation(anim_ataque):
		frames.remove_animation(anim_ataque)
	frames.add_animation(anim_ataque)
	frames.set_animation_loop(anim_ataque, false)
	frames.set_animation_speed(anim_ataque, ataque.get_animation_speed(anim_ataque))
	for i in ataque.get_frame_count(anim_ataque):
		frames.add_frame(anim_ataque, ataque.get_frame_texture(anim_ataque, i), ataque.get_frame_duration(anim_ataque, i))
	sprite.sprite_frames = frames
	for extra: SpriteFrames in [WEAPON_32, DEFENSE_32]:
		for clip in extra.get_animation_names():
			if frames.has_animation(clip): frames.remove_animation(clip)
			frames.add_animation(clip)
			frames.set_animation_loop(clip, false)
			frames.set_animation_speed(clip, extra.get_animation_speed(clip))
			for i in extra.get_frame_count(clip):
				frames.add_frame(clip, extra.get_frame_texture(clip,i), extra.get_frame_duration(clip,i))

func preparar_arma(tiempo: float) -> void:
	reproducir(&"weapon_prepare")
	var sprite := visual as AnimatedSprite3D
	sprite.stop()
	sprite.play(&"weapon_prepare", 0.42 / maxf(tiempo,0.01))

func descargar_arma(pesada: bool = false) -> void:
	reproducir(&"weapon_release")
	var sprite := visual as AnimatedSprite3D
	sprite.stop()
	sprite.play(&"weapon_release", 0.8 if pesada else 1.0)

func reproducir(anim: StringName) -> bool:
	_cancelar_defensa()
	if (anim == anim_ataque or anim in [&"block", &"jump"]) and visual is AnimatedSprite3D:
		(visual as AnimatedSprite3D).stop()
	return super.reproducir(anim)

## Starts in the guarding pose when called at damage resolution.
func animar_bloqueo(desde_contacto: bool = true) -> void:
	if not esta_vivo() or not reproducir(&"block"): return
	_defensa_activa = true
	var token := _defensa_id
	var sprite := visual as AnimatedSprite3D
	var primero := 2 if desde_contacto else 0
	sprite.set_frame_and_progress(primero,0.0)
	var duracion := 0.0
	for i in range(primero,8): duracion += DEFENSE_32.get_frame_duration(&"block",i)
	await get_tree().create_timer(duracion).timeout
	if token == _defensa_id and esta_vivo(): quedarse_quieto()

## Pose changes provide anticipation/landing; only this tween supplies elevation.
func animar_esquive() -> void:
	if not esta_vivo() or not reproducir(&"jump"): return
	_defensa_activa = true
	var token := _defensa_id
	_salto_defensivo = create_tween()
	_salto_defensivo.tween_interval(0.08)
	_salto_defensivo.tween_property(visual,"position:y",_pos_visual.y+1.3,0.17).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_salto_defensivo.tween_interval(0.10)
	_salto_defensivo.tween_property(visual,"position:y",_pos_visual.y,0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await get_tree().create_timer(0.62).timeout
	if token == _defensa_id and esta_vivo(): quedarse_quieto()

func _cancelar_defensa() -> void:
	_defensa_id += 1
	if not _defensa_activa: return
	_defensa_activa = false
	if _salto_defensivo and _salto_defensivo.is_valid(): _salto_defensivo.kill()
	if is_instance_valid(visual): visual.position = _pos_visual

func quedarse_quieto() -> void:
	_cancelar_defensa()
	super.quedarse_quieto()

func animar_derrota() -> void:
	_cancelar_defensa()
	await super.animar_derrota()
