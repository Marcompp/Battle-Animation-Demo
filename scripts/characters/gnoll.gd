extends "res://scripts/characters/character.gd"
## A gnoll: a hunched hyena-man, lanky and long-armed, in sandy fur with dark spots, a bristling
## black crest from the crown down the back, round ears, and a long black muzzle full of teeth
## that is always half grinning. Ragged hide armour, a necklace of bones, a bushy black-tipped
## tail, and a crescent axe of rough iron on a bone haft.
##
## Pose key "maw" (0 to 1) opens the jaws: for a bite, or a laugh.


func _init() -> void:
	arm_w = 2.2
	leg_w = 2.4
	waist = 2.4
	chest = 3.2
	arm_len = 7.0
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"lean": 16, "crouch": 3, "stance": 6, "arm": 70, "sword": -40, "arm2": 100, "maw": 0.15},
		"ready": {"lean": 22, "crouch": 4, "stance": 8, "arm": 40, "sword": -20, "arm2": 80, "maw": 0.3},
		"windup": {"lean": 4, "arm": -120, "sword": -150, "arm2": 120, "maw": 0.5},
		"slash": {"lean": 34, "arm": 44, "sword": 70, "arm2": 120, "maw": 0.6},
		"lowwind": {"lean": 28, "arm": 120, "sword": 160, "arm2": 70, "maw": 0.3},
		"slash_up": {"lean": 6, "arm": -56, "sword": -80, "arm2": 120, "maw": 0.7},
		"thrust": {"lean": 34, "arm": 14, "sword": 4, "arm2": 120, "maw": 1.0},
		"crit_ready": {"lean": 2, "crouch": 1, "stance": 6, "arm": -80, "sword": -110, "arm2": -60, "maw": 1.0, "nod": -16},
		"run": {"lean": 34, "arm": 100, "sword": 150, "arm2": 70, "maw": 0.4},
		"run2": {"lean": 32, "arm": 90, "sword": 150, "arm2": 110, "maw": 0.4},
		"crit_dash": {"lean": 52, "arm": 100, "sword": 160, "arm2": 90, "maw": 0.8},
		"charge": {"lean": 44, "arm": 20, "sword": 10, "arm2": 110, "maw": 0.8},
		"dodge": {"lean": -12, "arm": 60, "sword": -40, "arm2": 140, "maw": 0.5},
		"hurt": {"lean": -12, "arm": 80, "sword": 110, "arm2": 150, "maw": 0.6},
		"fallen": {"arm": 100, "sword": 150, "arm2": 160, "maw": 0.4},
	}


func behind() -> void:
	# the tail, bushy, its tip black
	var r0 := b(-waist + 0.2, 0.6)
	var w := sin(f.t * 3.4) * 0.8
	ribbon([r0, r0 + Vector2(-2.6 - hf * 0.3, 0.8), r0 + Vector2(-4.4 - hf * 0.6, 2.6 + w), r0 + Vector2(-5.4 - hf * 0.8, 4.4 + w)], "fur", 2.0, 1.6)
	dot(r0 + Vector2(-5.4 - hf * 0.8, 4.4 + w), 1.1, "mane")
	# the crest, bristling down the back of the neck and the spine
	for i in 4:
		var q := b(-chest + 1.0, 9.6 - i * 1.8)
		ln(q, q + Vector2(-1.2 - hf * 0.3, -0.4 + i * 0.1), "mane", 0.9)


## Digitigrade legs: up on the toes, the heel high, the shin angled back.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("fur", 0.2) if rear else "fur"
	var heel := ft + Vector2(-2.2, -3.4)
	ln(hip, k, q, leg_w + 0.4)
	ln(k, heel, q, leg_w - 0.2)
	ln(heel, ft + Vector2(0.4, -0.6), q, leg_w - 0.6)
	poly([ft + Vector2(-0.6, -1.4), ft + Vector2(1.4, -1.2), ft + Vector2(2.6, 0.3), ft + Vector2(-0.8, 0.3)], dk("fur", 0.3) if rear else dk("fur", 0.12))
	if not rear:
		ddot(k.lerp(heel, 0.5), 0.5, "spot")


func torso() -> void:
	trunk("fur")
	# spots
	for v: Vector2 in [Vector2(-1.6, 6.4), Vector2(1.6, 5.0), Vector2(-0.4, 2.8), Vector2(2.2, 7.4)]:
		ddot(b(v.x, v.y), 0.55, "spot")
	# ragged hide armour: a strap over the chest, a skirt of strips
	ln(b(-chest + 0.4, 8.0), b(waist, 1.4), "hide", 1.4)
	poly([b(-waist - 0.4, 1.4), b(waist + 0.4, 1.4), b(waist + 0.8, -2.4), b(1.2, -1.2), b(0.2, -3.0), b(-0.8, -1.4), b(-waist - 0.6, -2.6)], "hide")
	ln(b(-waist - 0.1, 1.2), b(waist + 0.1, 1.2), "belt", 1.0)
	# a necklace of bones
	for i in 5:
		var a := lerpf(-0.8, 0.8, i / 4.0)
		var q := b(0.6 + sin(a) * 2.6, 8.2 - cos(a) * 1.4)
		ln(q, q + Vector2(0.2, 1.0), "bone", 0.6)


func face() -> void:
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.2)
	ln(b(0.2, 8.0), head, "fur", 2.6)
	dot(h(-0.4, 0.0), 3.0, "fur")
	# the lower jaw, hinged under the ear, dropping with "maw"
	var ja := deg_to_rad(maw * 26.0)
	var J := func(x: float, y: float) -> Vector2: return h(0.4, 1.4) + Vector2(x, y).rotated(ja + nod)
	poly([J.call(0.0, 0.0), J.call(5.2, -0.2), J.call(5.0, 1.0), J.call(0.4, 1.6)], "muzzle")
	if maw > 0.2:
		dpoly([h(1.2, 1.0), h(5.8, 0.8), J.call(4.8, -0.2), J.call(0.6, 0.2)], "mouth")
		for i in 3:
			ddot(J.call(1.8 + i * 1.2, -0.1), 0.35, "bone")
	# the muzzle: long, heavy, black at the end
	poly([h(0.4, -1.4), h(3.2, -0.8), h(6.2, 0.0), h(6.4, 1.2), h(0.6, 1.4)], "fur")
	poly([h(3.6, -0.6), h(6.2, 0.0), h(6.4, 1.2), h(3.6, 1.4)], "muzzle")
	ddot(h(6.0, 0.2), 0.5, Color(0.05, 0.05, 0.05))
	for i in 3:
		ddot(h(2.4 + i * 1.3, 1.5), 0.35, "bone")  # the upper teeth
	# a mad little eye, a dark mask round it
	ddot(h(1.4, -0.9), 0.9, "muzzle")
	ddot(h(1.6, -0.9), 0.45, "eye")
	# round ears
	poly([h(-1.0, -2.6), h(-2.2, -5.0), h(-0.4, -5.6), h(0.6, -3.0)], "fur")
	dpoly([h(-0.8, -3.0), h(-1.6, -4.8), h(-0.4, -5.0), h(0.2, -3.2)], "spot")
	# the crest on the crown
	for i in 3:
		ln(h(-2.6 + i * 0.6, -2.4 + i * 0.2), h(-3.6 + i * 0.4 - hf * 0.3, -4.0 + i * 0.4), "mane", 1.0)
	f._eye = tp(h(1.6, -0.9))


## The axe: a knobbly bone haft bound with hide, a crescent head of rough iron.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x) * (-1.0 if p.get("upflip", false) else 1.0)  # (turned round on the upswing, so the edge leads)
	ln(hand - sw * 2.4, hand + sw * 7.0, "bone", 1.2)
	dot(hand - sw * 2.6, 0.9, "bone")
	dln(hand + sw * 1.4, hand + sw * 2.6, "hide", 1.4)
	# the head sits on the haft's end, its crescent edge facing the foe (the -n side)
	var hb := hand + sw * 6.2
	var edge := [hb - n * 1.0 + sw * 3.4, hb - n * 3.0 + sw * 2.6, hb - n * 4.2 + sw * 0.8, hb - n * 4.4 - sw * 1.0, hb - n * 3.4 - sw * 2.8, hb - n * 1.2 - sw * 3.4]
	poly([hb + n * 0.8 + sw * 0.8] + edge + [hb - n * 0.6 - sw * 1.0, hb + n * 0.8 - sw * 0.6], "blade")
	for i in edge.size() - 1:
		dln(edge[i], edge[i + 1], "blade_hi", 0.5)
	dpoly([hb - n * 0.4 + sw * 0.4, hb - n * 2.0 + sw * 0.0, hb - n * 0.4 - sw * 0.6], dk("blade", 0.35))  # the binding
	f._tip = tp(hb - n * 4.4)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("fur", 0.2) if rear else "fur"
	ln(from, to, q, arm_w)
	dln(from.lerp(to, 0.3), from.lerp(to, 0.4), "spot", arm_w - 0.4)
	dot(to, 1.4, dk("muzzle", 0.0) if not rear else dk("muzzle", 0.2))
	var d := (to - from).normalized()
	for k in 2:
		dln(to + d.rotated(deg_to_rad(-20.0 + 40.0 * k)) * 1.0, to + d.rotated(deg_to_rad(-20.0 + 40.0 * k)) * 2.0, "bone", 0.4)
