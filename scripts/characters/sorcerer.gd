extends "res://scripts/characters/character.gd"
## A sorcerer: born with it, no book, no staff and no idea of restraint. Magenta hair that
## stands and drifts as if under water, a long white coat with gold edges open on a bare chest,
## and the magic itself running under the skin in lines of light. "charge" (0 to 1) makes the
## lines blaze and the coat lift.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.6
	waist = 2.4
	chest = 3.2
	arm2_rest = 130


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 4, "arm": 62, "sword": 0, "arm2": 124},
		"ready": {"lean": 4, "crouch": 2, "stance": 7, "arm": 10, "sword": 0, "arm2": 150},
		"cast": {"lean": -10, "crouch": 2, "stance": 7, "arm": -100, "sword": 0, "arm2": 130, "charge": 0.7},
		"cast_up": {"lean": 14, "crouch": 3, "stance": 10, "arm": -2, "sword": 0, "arm2": 170, "ext": 1.0, "charge": 0.7},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 6, "arm": 40, "sword": 0, "arm2": 140, "charge": 1.0, "nod": -12, "hair": 2},
		"windup": {"lean": -14, "crouch": 2, "stance": 8, "arm": -140, "sword": 0, "arm2": 40, "charge": 0.5},
		"slash": {"lean": 20, "crouch": 4, "stance": 11, "arm": 24, "sword": 0, "arm2": 170, "charge": 0.5},
		"thrust": {"lean": 18, "crouch": 3, "stance": 12, "arm": 0, "sword": 0, "arm2": 170, "ext": 1.0, "charge": 0.6},
		"run": {"lean": 20, "arm": 50, "sword": 0, "arm2": 150, "hair": 4},
		"run2": {"lean": 19, "arm": 56, "sword": 0, "arm2": 140, "hair": 5},
		"jump": {"arm": -60, "sword": 0, "arm2": -120, "charge": 0.6},
		"dodge": {"lean": -22, "arm": 50, "sword": 0, "arm2": -140, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 88, "sword": 0, "arm2": 160},
	}


func _lit() -> Color:
	return Color(f.pal["glow"]).lerp(Color.WHITE, 0.25 + 0.25 * sin(f.t * 5.0) + 0.4 * float(p.get("charge", 0.0)))


func behind() -> void:
	var ch := float(p.get("charge", 0.0))
	var s := sin(f.t * 3.0) * (0.6 + ch)
	# the coat's tails, riding up on nothing
	poly([b(-chest, 7.8), b(0.6, 8.0), b(1.0, 0.0), hip + Vector2(-0.6, 7.6), hip + Vector2(-3.4 - hf * 0.6 - ch * 1.6, 8.6 - ch * 2.4 + s), hip + Vector2(-5.6 - hf - ch * 3.0, 7.6 - ch * 3.6 + s), hip + Vector2(-4.2 - hf * 0.5, 0.6)], "coat2")
	dln(hip + Vector2(-0.6, 7.4), hip + Vector2(-5.4 - hf - ch * 3.0, 7.4 - ch * 3.4 + s), "gold", 0.9)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	dln(k.lerp(ft, 0.45) + Vector2(-1.2, 0), k.lerp(ft, 0.45) + Vector2(1.3, 0), "gold", 0.7)


func torso() -> void:
	trunk("skin")
	# lines of light, branching up from the heart
	var g := _lit()
	dln(b(0.2, 4.6), b(1.8, 7.4), g, 0.7)
	dln(b(0.2, 4.6), b(1.4, 1.6), g, 0.7)
	dln(b(0.8, 3.2), b(2.4, 4.0), g, 0.6)
	ddot(b(0.2, 4.6), 0.9, g)
	# the coat, open, its collar standing
	poly([b(-chest, 8.4), b(-0.6, 8.8), b(-0.4, 3.0), b(-0.8, -1.8), b(-waist - 0.8, -2.0), b(-waist - 0.2, 1.0)], "coat")
	dln(b(-0.6, 8.6), b(-0.4, 3.0), "gold", 0.7)
	dln(b(-0.4, 3.0), b(-0.8, -1.8), "gold", 0.7)
	poly([b(-chest - 0.4, 7.6), b(-chest - 1.6, 11.4), b(-1.4, 10.0), b(-0.2, 8.4)], "coat")
	dln(b(-chest - 1.4, 11.2), b(-1.4, 9.8), "gold", 0.7)
	ln(b(-waist, 0.2), b(waist, 0.2), "belt", 1.4)
	ddot(b(1.2, 0.2), 0.8, "gold")


func face() -> void:
	var ch := float(p.get("charge", 0.0))
	# locks of hair drifting straight up and back
	for i in 5:
		var r := h(-2.6 + i * 1.2, -1.8 - sin(i * 0.8) * 1.2)
		var a := deg_to_rad(-150.0 + i * 17.0 + sin(f.t * 1.8 + i * 1.3) * 7.0) - hf * 0.04
		var d := Vector2.from_angle(a)
		var ln_ := (4.6 + (i % 2) * 1.6) * (1.0 + ch * 0.45)
		var n := d.orthogonal()
		poly([r + n * 1.6, r + d * ln_ * 0.55 + n * (1.0 + sin(f.t * 2.4 + i) * 0.4), r + d * ln_ + n * sin(f.t * 2.4 + i) * 1.0, r + d * ln_ * 0.5 - n * 1.0, r - n * 1.6], "hair" if i % 2 == 0 else "hair2")
	skull()
	poly([h(-3.4, 1.4), h(-3.6, -1.4), h(-1.6, -3.7), h(1.4, -3.6), h(3.2, -1.8), h(1.2, -2.2), h(-0.8, -1.4), h(-1.4, 1.2)], "hair")
	var g := _lit()
	dln(h(1.7, -0.7), h(1.7, 0.6), g, 1.1)
	dln(h(1.6, 1.0), h(1.0, 2.6), g, 0.6)
	dln(h(2.0, 1.9), h(2.9, 1.6), dk("skin", 0.45), 0.6)
	dln(h(0.8, -1.5), h(2.6, -1.3), "hair2", 0.7)


func weapon() -> void:
	var ad := (hand - sh).normalized()
	var ch := float(p.get("charge", 0.0))
	# three motes of three colours going round the hand
	for i in 3:
		var a: float = f.t * 6.0 + i * TAU / 3.0
		var q := hand + ad * 1.6 + Vector2(cos(a) * 2.6, sin(a) * 1.4) * (1.0 + ch * 0.6)
		ddot(q, 0.8 + ch * 0.4, [f.pal["glow"], f.pal["hair"], f.pal["gold"]][i])
	if ch > 0.0:
		ddot(hand + ad * 1.6, 1.2 + ch, Color(1, 1, 1, 0.6 * ch))
	f._tip = f._tp(hand + ad * 1.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# the sleeve pushed up, the light running down to the fingers
	ln(from, from.lerp(to, 0.45), dk("coat2", 0.05) if rear else "coat", arm_w + 0.6)
	dln(from.lerp(to, 0.42), from.lerp(to, 0.5), "gold", arm_w + 0.6)
	ln(from.lerp(to, 0.5), to, dk("skin", 0.15) if rear else "skin", arm_w - 0.4)
	dln(from.lerp(to, 0.55), to, _lit(), 0.6)
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")
