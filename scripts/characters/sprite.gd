extends "res://scripts/characters/character.gd"
## A sprite: the fairy (Lumi: fighter.gd's own wings, bellflower skirt, head and feelers, with
## fairy = true in the roster) caught fire and quite happy about it. The same little figure in
## reds and golds, always aglow, flames for the ends of her hair, and a lit match for a wand.
## "blaze" (0 to 1) feeds the fire; "out" puts the match out.


func _init() -> void:
	arm_w = 1.9
	leg_w = 1.9


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 3, "arm": 30, "sword": 0},
		"ready": {"lean": 6, "crouch": 0, "stance": 5, "arm": 20, "sword": 0},
		"cast": {"lean": -8, "crouch": 0, "stance": 5, "arm": -50, "sword": 0, "blaze": 0.6, "open": true},
		"cast_up": {"lean": 14, "crouch": 0, "stance": 7, "arm": 0, "sword": 0, "blaze": 0.4, "wand": -10},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 4, "arm": -45, "sword": 0, "blaze": 1.0, "open": true},
		"windup": {"lean": -14, "crouch": 0, "arm": -120, "sword": 0, "wand": -140},
		"slash": {"lean": 22, "crouch": 1, "stance": 8, "arm": 30, "sword": 0, "wand": 30},
		"slash_up": {"lean": -6, "crouch": 0, "stance": 6, "arm": -50, "sword": 0, "wand": -70},
		"thrust": {"lean": 30, "crouch": 0, "stance": 7, "arm": 0, "sword": 0, "wand": 0},
		"run": {"lean": 26, "crouch": 0, "arm": 30, "sword": 0, "hair": 4},
		"run2": {"lean": 25, "crouch": 0, "arm": 36, "sword": 0, "hair": 5},
		"dodge": {"lean": -20, "arm": 40, "sword": 0},
		"hurt": {"lean": -18, "crouch": 0, "arm": 70, "sword": 0, "wand": 40},
		"fallen": {"arm": 84, "sword": 0, "wand": 70, "out": true},
	}


func _skeleton() -> void:
	super()
	f._base.y -= f.hover + sin(f.t * 3.0) * 1.2
	var ad := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	if not p.has("arm2"):
		back = sh - fwd * 3.4 + up * (2.4 if p.get("open", false) else -2.4) - ad * 0.8  # the free arm out for balance


## One tongue of flame from q along v, w wide.
func _tongue(q: Vector2, v: Vector2, w: float, k: String) -> void:
	var n := v.normalized().orthogonal() * w
	var m := q + v * 0.5 + n * sin(f.t * 17.0 + q.x * 2.0) * 0.5
	poly([q + n, m + n * 0.7, q + v, m - n * 0.7, q - n], k)


func behind() -> void:
	var bl := float(p.get("blaze", 0.0))
	# the light she gives off, always
	if not mono:
		var g: Color = f.pal["glow"]
		var pulse := sin(f.t * 5.0) * 0.6
		dot(b(0, 6), 17.0 + pulse + bl * 4.0, Color(g, 0.10 + bl * 0.05))
		dot(b(0, 6), 12.0 + pulse + bl * 3.0, Color(g, 0.15 + bl * 0.06))
	f._fairy_wings(sh - fwd * 1.4 - up * 0.6, hf, col, mono)
	# the back of her hair is fire
	for i in 4:
		var q := h(-3.0 + i * 0.9, -2.6 - (0.0 if i < 2 else 0.9) + (1.6 if i == 0 else 0.0))
		var v := Vector2(-3.4 + i * 0.9 - hf * 0.7, -2.6 - i * 1.1) * (1.0 + bl * 0.6) + Vector2(sin(f.t * 13.0 + i * 2.0) * 0.6, 0)
		_tongue(q, v, 1.5, "flame" if i % 2 == 0 else "flame2")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	dln(k + Vector2(-0.8, 1.0), k + Vector2(0.9, 1.0), "gold", 0.6)


func torso() -> void:
	f._batch24_torso(hip, sh, fwd, up, -0.5, hf * 0.6, fk, bk, ff, bf, col, mono)
	# the petals smoulder at the ends, and shed sparks
	if not mono:
		for x: float in [-6.0, 1.4, 5.2]:
			dot(hip + Vector2(x, 6.4 + sin(f.t * 9.0 + x) * 0.4), 0.8, "flame3")
		for i in 3:
			var u := fmod(f.t * 0.9 + i * 0.33, 1.0)
			dot(hip + Vector2(-5.0 + i * 4.6 + sin(u * 7.0 + i) * 1.0, 6.0 - u * 15.0), 0.8 * (1.0 - u), "flame2")


func face() -> void:
	f._batch24_head(head, hf, col, mono)


func weapon() -> void:
	var d := Vector2.from_angle(deg_to_rad(float(p.get("wand", -62.0 if p.get("open", false) else -40.0))))
	var bl := float(p.get("blaze", 0.0))
	var c0 := hand + d * 9.0
	ln(hand - d * 3.0, c0, "wood", 1.4)
	if p.get("out", false):
		dot(c0, 1.4, "char")
		if not mono:
			for i in 3:
				var u := fmod(f.t * 0.6 + i * 0.33, 1.0)
				dot(c0 + Vector2(sin(u * 6.0) * 1.2, -u * 9.0), 1.0 + u, Color(0.7, 0.7, 0.72, 0.5 * (1.0 - u)))
	else:
		if not mono:
			dot(c0 + Vector2(0, -2.0), 4.6 + bl * 2.0, Color(f.pal["glow"], 0.25))
		var ht := 7.0 + bl * 4.0 + sin(f.t * 19.0) * 0.8
		dot(c0, 2.0, "flame")
		_tongue(c0, Vector2(-hf * 0.5 + sin(f.t * 11.0) * 0.5, -ht), 2.0, "flame")
		_tongue(c0, Vector2(-hf * 0.4, -ht * 0.66), 1.3, "flame2")
		ddot(c0, 0.9, "flame3")
	f._tip = f._tp(c0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	if rear:
		f._batch24_off(sh, to, fwd, -0.5, col, mono)
	else:
		f._batch24_arm(sh, to, -0.5, col, mono)
