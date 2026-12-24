extends "res://scripts/characters/character.gd"
## A stand user: a tall young man in a long dark coat worn open over a white shirt, a gold
## chain, slicked-up black hair, hands in his pockets, and his stand: a spirit guardian a
## head taller than him, indigo-skinned and broad, with gold vambraces, a crested gold
## circlet, glowing eyes and a long white scarf, its body fading into aura below the waist.
##
## The stand is drawn see-through and is left out of the outline and flash. Pose keys:
## "stand" (0 to 1) how much of it shows; "sx", "sy" where its hip is, from his, in figure
## units (it rests behind his shoulder); "spose" what it does: "guard", "punch" (with
## "spunch" 0 to 1 for the arm going out), "rush" (a blur of fists) or "hammer" (both
## fists brought down from overhead, "spunch" 0 to 1).


const SZ := 1.25  ## the stand's size against his


func _init() -> void:
	arm_w = 2.3
	waist = 2.7
	chest = 3.3
	arm2_rest = 96


func poses() -> Dictionary:
	return {
		# hands in the pockets
		"idle": {"lean": -2, "crouch": 0, "stance": 4, "arm": 96, "sword": 90, "stand": 0.0},
		"ready": {"lean": 2, "crouch": 1, "stance": 6, "arm": 94, "sword": 90, "stand": 0.35},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 6, "arm": 0, "sword": 0, "stand": 1.0, "spose": "guard"},
		"run": {"lean": 16, "arm": 100, "sword": 90},
		"run2": {"lean": 15, "arm": 98, "sword": 90},
		"windup": {"lean": -4, "arm": 96, "sword": 90},
		"slash": {"lean": 6, "arm": 0, "sword": 0},
		"slash_up": {"lean": 0, "arm": -20, "sword": -20},
		"lowwind": {"lean": 0, "arm": 96, "sword": 90},
		"thrust": {"lean": 6, "arm": 0, "sword": 0},
		"thrust_wind": {"lean": -2, "arm": 96, "sword": 90},
		"jump": {"arm": 96, "sword": 90},
		"dodge": {"arm": 96, "sword": 90},
		"hurt": {"arm": 70, "sword": 90, "arm2": 140},
		"fallen": {"arm": 90, "sword": 90, "arm2": 160},
	}


func behind() -> void:
	# the coat's tails, out behind
	var s := sin(f.t * 2.4) * 0.5
	poly([b(-chest + 0.4, 7.4), b(-waist, 0.0), hip + Vector2(-4.0 - hf * 0.8, 7.6 + s), hip + Vector2(-1.0 - hf * 0.4, 8.6), b(0.0, 0.0)], dk("coat", 0.15))
	if float(p.get("sx", -9.0)) <= 6.0:
		stand()


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.2)
	foot(k, ft, rear)


func torso() -> void:
	trunk("tunic")
	# the open coat over the shirt, long at the front too
	poly([b(-chest, 7.6), b(-chest + 1.0, 8.8), b(0.2, 8.8), b(-0.4, 0.0), hip + Vector2(-0.8, 6.0 - hf * 0.1), hip + Vector2(-waist - 1.2 - hf * 0.4, 6.4), b(-waist, 0.0)], "coat")
	poly([b(chest - 0.4, 7.6), b(chest - 1.0, 8.8), b(2.2, 8.8), b(1.8, 0.0), hip + Vector2(2.4, 5.6), hip + Vector2(waist + 1.0, 5.4), b(waist, 0.0)], "coat")
	dln(b(0.2, 8.8), b(-0.6, 6.6), dk("coat", -0.25), 0.6)  # the high collar's edge
	ln(b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), "belt", 1.0)
	# the gold chain looped across
	for i in 5:
		var k := i / 4.0
		ddot(b(lerpf(-1.4, 2.0, k), 6.4 - sin(k * PI) * 2.2), 0.45, "gold")


func face() -> void:
	skull()
	dln(h(1.6, -0.6), h(1.6, 0.4), "eye", 0.9)
	dln(h(0.8, -1.2), h(2.8, -1.4), "hair", 0.8)  # a level, unbothered brow
	dln(h(2.2, 1.9), h(2.8, 1.9), dk("skin", 0.3), 0.5)
	# the hair, slicked up and back into a high crest
	poly([h(-3.4, 1.4), h(-3.8, -1.4), h(-2.4, -4.2), h(1.0, -5.0), h(4.4, -4.0), h(3.0, -2.8), h(1.2, -2.6), h(-0.6, -1.6), h(-1.2, 1.2)], "hair")
	dln(h(-1.6, -3.6), h(2.8, -4.0), dk("hair", -0.3), 0.5)


func weapon() -> void:
	f._tip = f._tp(hand)


func front() -> void:
	if float(p.get("sx", -9.0)) > 6.0:
		stand()


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	dot(to, 1.4, dk("skin", 0.15 + s))


## A point on the stand: x forward and y up from its hip, at its size.
func sp(o: Vector2, x: float, y: float) -> Vector2:
	return o + Vector2(x, -y) * SZ


## The stand, where the pose keys put it.
func stand() -> void:
	var al := float(p.get("stand", 0.0))
	if al <= 0.02 or mono:
		return
	var o := hip + Vector2(float(p.get("sx", -9.0)), -float(p.get("sy", 4.0)))
	o.y += sin(f.t * 2.2) * 0.6
	var body: Color = f.pal["stand"]
	var body2: Color = f.pal["stand2"]
	var gold: Color = f.pal["gold"]
	var glow: Color = f.pal["glow"]
	var scarf: Color = f.pal["scarf"]
	body.a = al * 0.8
	body2.a = al * 0.8
	gold.a = al * 0.9
	glow.a = al
	scarf.a = al * 0.8
	var aura: Color = glow
	aura.a = al * 0.18
	var mode := String(p.get("spose", "guard"))
	var k := clampf(float(p.get("spunch", 0.0)), 0.0, 1.0)
	var s := sin(f.t * 3.0) * 0.4
	# a haze round all of it, and the body tapering away below into aura
	dpoly([sp(o, -6, 16), sp(o, 6, 16), sp(o, 7, 2), sp(o, 2, -7), sp(o, -1, -10 + s), sp(o, -5, -3)], aura)
	dpoly([sp(o, -2.4, 0.4), sp(o, 2.6, 0.4), sp(o, 1.0, -4.0), sp(o, -1.6 - hf * 0.2, -8.0 + s), sp(o, -2.6, -3.2)], body2)
	# the scarf, streaming back from the neck
	var sw2 := sin(f.t * 4.0) * 0.8
	for i in 3:
		dln(sp(o, -1.2 - i * 2.4 - hf * 0.3 * i, 11.0 - i * 1.8 + sw2 * i * 0.3), sp(o, -3.6 - i * 2.4 - hf * 0.3 * (i + 1), 9.2 - i * 1.8 - sw2 * (i + 1) * 0.3), scarf, (1.8 - i * 0.35) * SZ)
	# the fists, by mode, and the rear arm first
	var sh_r := sp(o, -2.6, 8.6)
	var sh_f := sp(o, 2.4, 8.6)
	var fr := sp(o, 4.0, 9.4)
	var ffist := sp(o, 6.2, 6.4)
	match mode:
		"punch":
			ffist = sp(o, lerpf(5.0, 13.0, k), 8.2)
			fr = sp(o, 1.6, 6.6)
		"hammer":
			var top := sp(o, 2.0, 19.0)
			var bot := sp(o, 11.0, 3.0)
			var q := top.lerp(bot, k * k)
			fr = q + Vector2(-0.8, 0)
			ffist = q + Vector2(0.8, 0)
		"rush":
			fr = sp(o, 8.0 + sin(f.t * 41.0) * 3.0, 9.0 + cos(f.t * 37.0) * 2.0)
			ffist = sp(o, 10.0 + cos(f.t * 47.0) * 3.0, 6.0 + sin(f.t * 43.0) * 2.0)
	_s_arm(sh_r, fr, body2, gold)
	# the trunk: a broad chest over a narrow waist
	dpoly([sp(o, -4.0, 9.4), sp(o, -3.2, 10.4), sp(o, 3.4, 10.4), sp(o, 4.2, 9.0), sp(o, 2.6, 0.6), sp(o, -2.6, 0.6)], body)
	dln(sp(o, 0.2, 9.6), sp(o, 0.4, 2.4), body2, 0.6 * SZ)
	dln(sp(o, -2.8, 7.0), sp(o, 3.2, 7.0), body2, 0.5 * SZ)
	dln(sp(o, -2.6, 1.4), sp(o, 2.6, 1.4), gold, 0.9 * SZ)
	# the head: the circlet and its crest, the eyes, no mouth
	var hd := sp(o, 0.8, 13.0)
	ddot(hd, 2.8 * SZ, body)
	dpoly([hd + Vector2(-2.4, -1.6) * SZ, hd + Vector2(2.6, -2.0) * SZ, hd + Vector2(2.2, -1.0) * SZ, hd + Vector2(-2.4, -0.6) * SZ], gold)
	dpoly([hd + Vector2(-0.6, -2.0) * SZ, hd + Vector2(0.6, -2.2) * SZ, hd + Vector2(-2.4 - hf * 0.2, -6.0) * SZ], gold)
	ddot(hd + Vector2(1.6, 0.0) * SZ, 0.7 * SZ, glow)
	dln(hd + Vector2(1.6, 0.0) * SZ, hd + Vector2(3.0, -0.2) * SZ, glow, 0.5)
	if mode == "rush":
		# more fists than there are arms, in a blur
		for i in 5:
			var t: float = f.t * 30.0 + i * 1.7
			var fp := sp(o, 9.0 + sin(t) * 4.0 + i * 0.6, 4.0 + i * 1.6 + cos(t * 1.3))
			var faint: Color = body
			faint.a = al * 0.35
			dln(sp(o, 2.4, 8.6), fp, faint, 1.8 * SZ)
			ddot(fp, 1.6 * SZ, Color(gold, al * 0.5))
	_s_arm(sh_f, ffist, body, gold)


## One of the stand's arms, shoulder to fist, a gold vambrace on the forearm.
func _s_arm(from: Vector2, to: Vector2, c: Color, gold: Color) -> void:
	dln(from, to, c, 2.4 * SZ)
	dln(from.lerp(to, 0.6), from.lerp(to, 0.88), gold, 2.7 * SZ)
	ddot(to, 1.9 * SZ, c)
