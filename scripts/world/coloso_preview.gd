extends Node3D
const CLIPS = ["Idle","Walk","Alert","Charge","Attack","Hurt","Defeat","attack_punch","attack_stomp","attack_rune"]
var clock := 0.0
var index := -1
func _process(delta: float):
	clock += delta
	var next := int(clock/2.5)%CLIPS.size()
	if next==index: return
	index=next
	var clip: String = CLIPS[index]
	$Modelo/AnimationPlayer.play(clip if $Modelo/AnimationPlayer.has_animation(clip) else "Idle")
	var anim := clip.to_lower()
	if not $Sprite.sprite_frames.has_animation(anim): anim="idle"
	$Sprite.play(anim)
	$Label.text="Coloso — "+clip+"\nModelo 3D / Sprite 192×192"
