extends "res://scripts/characters/character.gd"
## A bugbear: the biggest of the goblin kin, hulking and hunched, covered in shaggy brown fur.
## Round bear's ears, a broad flat nose, small yellow eyes under a heavy brow, two tusks up out
## of the underjaw; long arms with clawed hands, big bare feet. A ragged hide jerkin and belt,
## an empty sack tied at the hip, and a spiked morningstar. It fights by stealth: it creeps up.
##
## Pose keys: "nosack" (the sack is off the belt: it is in the critical, over someone's head),
## "roar" (0 to 1, the jaw dropped).


func _init() -> void:
	arm_w = 3.0
	leg_w = 3.1
	waist = 3.4
	chest = 4.2
	arm_len = 7.2
	arm2_rest = 100
	K = 1.12
	tall = 4.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 14, "crouch": 2, "stance": 5, "arm": 75, "sword": 85, "arm2": 100},
		"ready": {"lean": 20, "crouch": 3, "stance": 7, "arm": 25, "sword": -45, "arm2": 110},
		"run": {"lean": 30, "arm": 100, "sword": 160, "arm2": 140, "hair": 4},
		"run2": {"lean": 28, "arm": 105, "sword": 165, "arm2": 135, "hair": 5},
		"crit_ready": {"lean": 4, "crouch": 1, "stance": 6, "arm": -100, "sword": -125, "arm2": -60, "roar": 1.0},
		"crouch_low": {"lean": 34, "crouch": 7, "stance": 9, "arm": 70, "sword": 160, "arm2": 120},
		"hurt": {"lean": -16, "arm": 80, "sword": 120, "arm2": 150, "roar": 0.4},
		"dodge": {"lean": -18, "arm": 60, "sword": 90, "arm2": 150},
		"slash": {"lean": 34, "roar": 0.6},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


## The sack at the hip, behind, and the shaggy fur down the back.
func behind() -> void:
	if not p.get("nosack", false):
		var at := b(-waist - 0.6, 0.6)
		poly([at + Vector2(-0.6, 0.0), at + Vector2(1.0, 0.2), at + Vector2(1.8, 3.4), at + Vector2(0.8, 5.4), at + Vector2(-2.0, 5.2), at + Vector2(-2.6, 3.0)], "sack")
		dln(at + Vector2(-1.8, 3.4), at + Vector2(0.6, 4.6), "sack2", 0.5)
		ln(at + Vector2(-0.4, 0.2), at + Vector2(0.8, 0.4), "belt", 0.8)
	for i in 3:
		var at := b(-chest + 0.2, 7.6 - i * 2.6)
		poly([at + up * 1.0, at - fwd * (1.8 + hf * 0.2), at - up * 1.2], "fur")


## Legs in fur, big bare feet with claws.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("fur", 0.2) if rear else "fur"
	ln(hip, k, q, leg_w + 0.4)
	ln(k, ft + Vector2(0, -1.0), q, leg_w)
	var fc: Variant = dk("fur2", 0.2) if rear else "fur2"
	poly([ft + Vector2(-1.8, -2.2), ft + Vector2(1.4, -2.2), ft + Vector2(3.6, -0.6), ft + Vector2(3.6, 0.3), ft + Vector2(-2.0, 0.3)], fc)
	for i in 3:
		dln(ft + Vector2(2.6 + i * 0.4, -0.6 + i * 0.2), ft + Vector2(3.6 + i * 0.4, -0.2 + i * 0.2), "tusk", 0.4)


## The furred trunk, a hide jerkin strapped over it, the belt.
func torso() -> void:
	trunk("fur")
	poly([b(-chest + 0.6, 8.0), b(chest - 0.4, 7.8), b(waist + 0.2, 0.4), b(waist - 0.6, -1.4), b(-waist + 0.6, -1.4), b(-waist - 0.2, 0.4)], "tunic")
	for i in 3:
		dln(b(-waist + 0.8 + i * 2.0, -1.2), b(-waist + 1.2 + i * 2.0, -0.2), dk("tunic", 0.3), 0.6)  # the ragged hem
	dln(b(chest - 1.0, 7.6), b(-waist + 0.6, 1.0), dk("tunic", 0.35), 0.8)  # a strap across
	ln(b(-waist - 0.1, 0.8), b(waist + 0.1, 1.0), "belt", 1.4)
	ddot(b(1.0, 0.9), 0.6, "gold")
	# fur standing up at the shoulders and the neck
	poly([b(-chest + 0.6, 8.2), b(-1.0, 10.2), b(0.6, 8.6), b(2.0, 10.0), b(chest - 0.6, 8.2)], "fur")


## A round furry head pushed forward: ears, a heavy brow, a broad muzzle, tusks.
func face() -> void:
	var roar := clampf(float(p.get("roar", 0.0)), 0.0, 1.0)
	ln(b(0.6, 8.4), head, "fur", 3.2)
	dot(h(-1.6, -2.8), 1.4, "fur")
	ddot(h(-1.5, -2.7), 0.7, "skin")
	dot(h(0, 0), 3.4, "fur")
	# the muzzle and the dropping jaw
	poly([h(1.4, -0.4), h(4.4, 0.2), h(4.6, 1.6), h(3.4, 2.0), h(1.4, 2.0)], "skin")
	poly([h(1.2, 1.8), h(4.0, 1.8 + roar * 1.2), h(3.6, 3.0 + roar * 1.6), h(1.2, 3.0)], dk("skin", 0.12))
	if roar > 0.2:
		dpoly([h(1.8, 2.0), h(4.0, 1.9), h(3.6, 1.9 + roar * 1.4)], "nose")
	poly([h(3.2, 2.4 + roar * 1.2), h(3.7, 0.9 + roar * 1.0), h(3.9, 2.4 + roar * 1.2)], "tusk")
	dot(h(4.3, 0.4), 0.8, "nose")
	# a heavy brow and a small yellow eye under it, shaggy cheeks
	dln(h(0.6, -1.6), h(3.0, -1.0), "fur2", 1.0)
	if p.get("squint", false):
		dln(h(1.4, -0.6), h(2.6, -0.4), "nose", 0.6)
	else:
		ddot(h(2.0, -0.5), 0.6, "eye")
		ddot(h(2.1, -0.5), 0.25, "nose")
	poly([h(-0.6, 1.0), h(1.4, 2.6), h(0.0, 3.6), h(-1.8, 2.4)], "fur2")
	f._eye = tp(h(2.0, -0.5))


## The morningstar: a stout haft and an iron ball studded with spikes.
func weapon() -> void:
	ln(hand - sw * 2.4, hand + sw * 9.0, "grip", 1.4)
	dln(hand + sw * 1.0, hand + sw * 2.6, "belt", 1.6)
	var ball := hand + sw * 11.0
	for i in 8:
		var a := TAU * i / 8.0 + 0.2
		var v := Vector2.from_angle(a)
		poly([ball + v.orthogonal() * 0.7 + v * 1.8, ball - v.orthogonal() * 0.7 + v * 1.8, ball + v * 3.8], "spike")
	dot(ball, 2.5, "iron")
	ddot(ball + Vector2(-0.8, -0.8), 0.7, dk("iron", -0.4))
	f._tip = tp(ball + sw * 3.0)


## Long furry arms and big clawed hands.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("fur", 0.2) if rear else "fur"
	ln(from, to, q, arm_w)
	var el := from.lerp(to, 0.5)
	poly([el + Vector2(-1.2, -1.0), el + Vector2(-2.4 - hf * 0.2, 0.6), el + Vector2(0.4, 0.8)], q)
	dot(to, 1.9, dk("fur2", 0.2) if rear else "fur2")
	var d := (to - from).normalized()
	for i in 3:
		dln(to + d * 1.4 + d.orthogonal() * (i - 1) * 0.8, to + d * 2.4 + d.orthogonal() * (i - 1) * 1.0, "tusk", 0.4)
