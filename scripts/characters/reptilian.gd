extends "res://scripts/characters/character.gd"
## A reptilian: a lean, stooping lizard-man of the deep caves, teal-scaled with a pale belly,
## a big bald head with great slit eyes and a fin of a crest, a long tail, a loincloth and
## a bone necklace. It fights with telekinesis: when it casts ("open"), its clawed hands and
## its eyes glow with psychic light.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.4
	waist = 2.4
	chest = 2.9
	arm_len = 6.4
	arm2_rest = 120


func poses() -> Dictionary:
	return {
		"idle": {"lean": 14, "crouch": 3, "nod": -10, "arm": 60},
		"ready": {"lean": 18, "crouch": 4, "nod": -14, "arm": 30, "arm2": 70},
		"cast": {"lean": 6, "crouch": 3, "arm": -10, "arm2": 20, "nod": -6},
		"cast_up": {"lean": -2, "crouch": 2, "arm": -70, "arm2": -110, "nod": 8},
		"crit_ready": {"lean": -2, "crouch": 2, "stance": 7, "arm": -80, "arm2": -120, "nod": 10, "open": true},
	}


func behind() -> void:
	var r0 := b(-waist + 0.4, 0.4)
	var s := sin(f.t * 2.6) * 0.8
	ribbon([r0, r0 + Vector2(-3.6 - hf * 0.2, 3.0), r0 + Vector2(-7.0 - hf * 0.5, 7.0 + s * 0.4), r0 + Vector2(-10.0 - hf * 0.8, 10.4 + s)], "skin", 2.6, 0.6)


func torso() -> void:
	trunk("skin")
	dpoly([b(-chest + 1.0, 7.0), b(chest - 0.6, 7.0), b(waist - 0.6, 1.4), b(-waist + 1.0, 1.4)], "belly")
	for i in 3:
		dln(b(-chest + 1.4, 6.0 - i * 1.6), b(chest - 1.0, 6.0 - i * 1.6), dk("belly", 0.15), 0.4)
	poly([b(-waist - 0.2, 1.2), b(waist + 0.2, 1.2), b(waist + 0.4, -2.6), b(-waist + 0.4, -2.2)], "tunic")
	ln(b(-waist, 1.2), b(waist, 1.2), "belt", 0.9)
	for i in 4:
		ddot(b(-1.8 + i * 1.3, 8.0 - absf(i - 1.5) * 0.4), 0.5, "bone")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.2)
	# a big round skull, a short flat snout
	poly([h(-3.2, 1.4), h(-3.6, -1.6), h(-1.8, -3.8), h(1.2, -3.8), h(3.4, -2.0), h(4.8, 0.2), h(4.6, 1.8), h(2.0, 2.6), h(-1.4, 2.6)], "skin")
	dln(h(1.4, 1.8), h(4.6, 1.2), dk("skin", 0.45), 0.5)
	ddot(h(4.2, 0.0), 0.3, dk("skin", 0.5))
	# the crest: a fin from the brow back over the skull
	poly([h(-0.6, -3.6), h(-1.2, -6.2), h(-3.2, -5.4), h(-4.6, -2.8), h(-3.4, -2.0)], "crest")
	for i in 3:
		dln(h(-1.0 - i * 1.0, -3.4), h(-1.4 - i * 1.2, -5.6 + i * 0.4), dk("crest", 0.3), 0.4)
	# the great eye, a slit pupil; it glows when it casts
	var lit: bool = p.get("open", false)
	dpoly([h(0.6, -1.4), h(1.8, -2.4), h(3.2, -1.6), h(2.8, -0.2), h(1.2, 0.0)], "glow" if lit else "eye")
	dln(h(2.0, -2.2), h(2.0, -0.2), "pupil", 0.5)
	if lit and not mono:
		dot(h(2.0, -1.2), 2.6, Color(0.8, 0.5, 1.0, 0.22))


func weapon() -> void:
	pass


## A thin scaly arm, a three-clawed hand; glowing when it casts.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(from, to, q, arm_w)
	dot(to, 1.3, q)
	var d := (to - from).normalized()
	var n := Vector2(d.y, -d.x)
	for i in 3:
		ln(to, to + d * 2.0 + n * (i - 1) * 1.0, q, 0.6)
	if p.get("open", false) and not mono:
		dot(to + d * 1.0, 2.8, Color(0.8, 0.5, 1.0, 0.3))
		dot(to + d * 1.0, 1.2, Color(0.95, 0.85, 1.0, 0.8))
	if not rear:
		f._tip = tp(to + d * 1.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w)
	poly([ft + Vector2(-1.4, -1.8), ft + Vector2(1.2, -1.6), ft + Vector2(3.6, -0.2), ft + Vector2(3.6, 0.3), ft + Vector2(-1.6, 0.3)], q)
	dln(ft + Vector2(3.2, 0.0), ft + Vector2(4.2, 0.3), "claw", 0.4)
