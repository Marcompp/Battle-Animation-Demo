extends "res://scripts/characters/character.gd"
## A kyubi: the kitsune's fox (fighter.gd's _wolf, with kitsune and fox_tails = 9 set in the
## roster) grown old and pale gold, nine long tails fanned wide, violet foxfire, and the
## fox's star-pearl floating over its back. It fights with magic: the cast poses lift the
## head and open the jaw, and the pearl flares.


func _init() -> void:
	hefty = true
	tall = 4.0
	shadow = 14.0


func poses() -> Dictionary:
	return {
		"cast": {"howl": 0.35, "maw": 0.5, "rise": 0.15, "flare": 0.6},
		"cast_up": {"howl": 0.8, "maw": 0.9, "rise": 0.3, "flare": 1.0},
		"crit_ready": {"howl": 0.6, "maw": 0.7, "rise": 0.4, "flare": 1.0},
		"idle": {"maw": 0.0},
	}


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	var fl := float(p.get("flare", 0.0))
	# a third wisp of foxfire, low behind the tails
	f._foxfire(Vector2(-22.0 + sin(f.t * 1.3) * 1.5, -26.0 + cos(f.t * 2.1) * 1.5), 0.9, col, mono)
	f._wolf(p, col, mono)
	if float(p.get("down", 0.0)) > 0.3:
		return
	# the star-pearl over the shoulders: a white ball wrapped in a violet flame
	var pp := Vector2(2.0, -38.0 - fl * 4.0 + sin(f.t * 2.0) * 1.0)
	if not mono:
		dot(pp, 3.4 + fl * 1.6, Color(0.75, 0.45, 1.0, 0.25 + fl * 0.2))
	f._foxfire(pp + Vector2(0, 1.0), 0.7 + fl * 0.3, col, mono)
	dot(pp, 1.5, "pearl")
	ddot(pp + Vector2(-0.5, -0.5), 0.6, Color.WHITE)
	# a gold mark on the brow
	ddot(_brow(), 0.6, "gold")


## Roughly where the fox's brow is, following the head's howl and dip like _wolf() does.
func _brow() -> Vector2:
	var ha := -float(p.get("howl", 0.0)) * deg_to_rad(55.0) + float(p.get("dip", 0.0)) * deg_to_rad(20.0)
	var neck := Vector2(8, -21)  # _wolf() has already moved _base by the lunge
	return neck + (Vector2(14.6, -28.6) - Vector2(8, -21)).rotated(ha)
