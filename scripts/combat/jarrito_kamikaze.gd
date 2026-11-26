extends "res://scripts/combat/jarrito_battler.gd"

func consumir_aturdimiento() -> bool:
	if not super.consumir_aturdimiento(): return false
	if has_meta(&"mecha_encendida"):
		remove_meta(&"mecha_encendida")
		visual.modulate = Color.WHITE
	return true
