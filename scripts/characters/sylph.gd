extends "res://scripts/characters/character.gd"
## A sylph, a nymph of the air (sister to the pyriad and the nereid): hair that is a small
## tornado, standing on her head and turning, a dragonfly's two pairs of wings, pale mint skin
## and a scrap of dress in pale green and white, bare feet that seldom touch the ground.
## "twist" (0 to 1) makes the tornado grow; "flap" speeds the wings.


func _init() -> void:
	arm_w = 1.8
	leg_w = 2.1
	waist = 2.0
	chest = 2.6
	arm2_rest = 140


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 0, "stance": 2, "arm": 44, "sword": 0, "arm2": 140},
		"ready": {"lean": 6, "crouch": 0, "stance": 4, "arm": 10, "sword": 0, "arm2": 160},
		"cast": {"lean": -8, "crouch": 0, "stance": 4, "arm": -110, "sword": 0, "arm2": -70, "twist": 0.4},
		"cast_up": {"lean": 14, "crouch": 0, "stance": 5, "arm": -6, "sword": 0, "arm2": 170, "ext": 0.8, "twist": 0.2},
		"crit_ready": {"lean": -6, "crouch": 0, "stance": 3, "arm": -60, "sword": 0, "arm2": -120, "twist": 0.7},
		"windup": {"lean": -14, "crouch": 0, "stance": 5, "arm": -140, "sword": 0, "arm2": -50, "twist": 0.4},
		"slash": {"lean": 22, "crouch": 0, "stance": 6, "arm": 20, "sword": 0, "arm2": 170},
		"thrust": {"lean": 30, "crouch": 0, "stance": 6, "arm": 0, "sword": 0, "arm2": 170, "ext": 1.0},
		"run": {"lean": 30, "crouch": 0, "stance": 4, "arm": 20, "sword": 0, "arm2": 160, "hair": 4},
		"run2": {"lean": 29, "crouch": 0, "stance": 3, "arm": 26, "sword": 0, "arm2": 150, "hair": 5},
		"jump": {"arm": -70, "sword": 0, "arm2": -110},
		"dodge": {"lean": -22, "crouch": 0, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "crouch": 0, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160, "down": 1.0},
	}


## She hangs a little off the ground, toes down, unless she is beaten.
func _skeleton() -> void:
	super()
	if float(p.get("down", 0.0)) > 0.0:
		return
	var lift := Vector2(0, -3.4 + sin(f.t * 2.6) * 0.9)
	hip += lift
	sh += lift
	head += lift
	hand += lift
	back += lift
	var tr := -hf * 0.7 - maxf(0.0, float(p["lean"])) * 0.16
	ff = hip + Vector2(1.6 + tr * 0.6, 11.0)
	bf = hip + Vector2(-2.4 + tr, 9.4)
	fk = hip.lerp(ff, 0.5) + Vector2(1.6, 0)
	bk = hip.lerp(bf, 0.5) + Vector2(1.4, 0)


## One long wing from r at "deg" degrees.
func _wing(r: Vector2, deg: float, ln_: float, w: float, near: bool) -> void:
	var v := Vector2.from_angle(deg_to_rad(deg))
	var n := v.orthogonal()
	var rim := [r, r + v * ln_ * 0.3 + n * w * 0.5, r + v * ln_ * 0.78 + n * w, r + v * ln_, r + v * ln_ * 0.85 - n * w * 0.55, r + v * ln_ * 0.3 - n * w * 0.3]
	poly(rim, Color(f.pal["wing"], 0.8 if near else 0.55))
	for i in rim.size():
		dln(rim[i], rim[(i + 1) % rim.size()], "wingrim", 0.6)
	dln(r, r + v * ln_ * 0.95, "wingrim", 0.5)
	dln(r + v * ln_ * 0.4, r + v * ln_ * 0.75 + n * w * 0.8, "wingrim", 0.4)
	ddot(r + v * ln_ * 0.88 + n * w * 0.2, 0.9, "gold")


func behind() -> void:
	var beat := sin(f.t * (34.0 if float(p.get("down", 0.0)) <= 0.0 else 0.0)) * 8.0
	var r := b(-1.8, 6.6)
	_wing(r, -128.0 + beat, 15.0, 3.4, false)
	_wing(r, 172.0 - beat, 11.0, 3.0, false)
	_wing(r, -148.0 - beat, 17.0, 3.8, true)
	_wing(r, 152.0 + beat, 12.0, 3.2, true)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.18) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft, q, leg_w - 0.3)
	if float(p.get("down", 0.0)) > 0.0:
		shoe(k, ft, rear, "skin")
	else:
		ln(ft, ft + Vector2(0.6, 2.2), q, 1.2)  # toes pointed


func torso() -> void:
	var s := sin(f.t * 5.0) * 0.5
	poly([b(-waist - 0.2, 1.4), b(waist + 0.2, 1.4), b(waist + 2.2 - hf * 0.1, -4.0 + s), b(1.6, -3.0), b(0.4 - hf * 0.2, -5.8 - s), b(-1.0, -3.4), b(-waist - 2.4 - hf * 0.5, -5.0 + s)], "tunic")
	dln(b(-0.4, 0.8), b(0.2 - hf * 0.2, -5.0), "tunic2", 0.7)
	dln(b(1.2, 0.8), b(waist + 1.4, -3.4), "tunic2", 0.7)
	trunk("tunic")
	poly([b(-chest, 8.6), b(chest, 8.4), b(chest - 0.4, 6.8), b(-chest + 0.4, 6.8)], "skin")
	dln(b(-waist, 1.4), b(waist, 1.4), "tunic2", 0.9)
	# a sash of wind round her, never still
	if not mono:
		for i in 2:
			var a: float = f.t * 5.0 + i * PI
			dln(b(cos(a) * 5.0, 2.0 + sin(a) * 1.2), b(cos(a + 0.9) * 5.0, 2.0 + sin(a + 0.9) * 1.2), Color(1, 1, 1, 0.55), 0.7)


func face() -> void:
	skull()
	dln(h(1.8, -0.8), h(1.8, 0.6), "eye", 1.1)
	dln(h(0.9, -1.4), h(2.6, -1.3), dk("skin", 0.35), 0.5)
	dln(h(2.0, 1.8), h(2.8, 1.7), "lip", 0.7)
	_twister()
	ear("skin", 3.4, 2.2)


## The tornado: rings of air stacked on her crown, each wider than the last, each turning.
func _twister() -> void:
	var k := 1.0 + clampf(float(p.get("twist", 0.0)), 0.0, 1.0) * 1.1
	var n := 7
	# her own hair, swept up off the nape and brow into the foot of it
	poly([h(-2.6, 3.4), h(-4.2 - hf * 0.3, 2.0), h(-4.1, -1.6), h(-2.8, -4.2), h(2.4, -4.4), h(3.6, -2.2), h(2.9, -1.3), h(0.8, -2.0), h(-0.9, -0.6), h(-1.2, 1.4)], "hair")
	dln(h(-3.4, 1.8), h(-2.0, -3.4), "hair2", 0.8)
	dln(h(-1.6, -0.6), h(1.6, -3.4), "hair2", 0.7)
	var prev := h(-0.2, -3.4)
	for i in n:
		var u := (i + 1.0) / n
		var c0 := h(-0.2, -3.4) + Vector2(-u * u * (4.0 + hf * 0.9) + sin(f.t * 4.0 + u * 5.0) * (0.6 + u * 1.3), -u * 9.6 * k)
		var w := (2.3 + u * u * 4.4) * (0.85 + 0.15 * k)
		var tilt := 0.5 + sin(f.t * 3.0 + i) * 0.5
		poly([c0 + Vector2(-w, -0.9 + tilt), c0 + Vector2(-w * 0.4, -1.5), c0 + Vector2(w * 0.4, -1.5), c0 + Vector2(w, -0.9 - tilt), c0 + Vector2(w * 0.7, 0.9), prev + Vector2(w * 0.4, 0), prev + Vector2(-w * 0.4, 0), c0 + Vector2(-w * 0.7, 0.9)], "hair" if i % 2 == 0 else "hair2")
		var a: float = f.t * 11.0 + i * 1.9
		dln(c0 + Vector2(cos(a) * w * 0.9, -0.2), c0 + Vector2(cos(a + 1.1) * w * 0.9, 0.4), Color(1, 1, 1, 0.9), 0.7)
		prev = c0
	# a leaf caught in it
	var la: float = f.t * 6.0
	ddot(prev + Vector2(cos(la) * 6.4, 1.6 + sin(la) * 1.0), 0.8, "leaf")


func weapon() -> void:
	var ad := (hand - sh).normalized()
	for i in 2:
		var a: float = f.t * 9.0 + i * PI
		ddot(hand + ad * 1.8 + Vector2(cos(a) * 1.8, sin(a) * 0.8), 0.6, Color(1, 1, 1, 0.8))
	f._tip = f._tp(hand + ad * 1.8)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	dln(from.lerp(to, 0.74), from.lerp(to, 0.82), "gold", 1.7)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")
