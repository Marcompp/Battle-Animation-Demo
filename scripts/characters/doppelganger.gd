extends "res://scripts/characters/character.gd"
## The doppelganger in its true form: the faceless stalker's build (very tall on long, long
## legs, long arms, a long smooth head), but with nothing on and nothing to it. It is all
## smooth white, with no face, no fingers to speak of, only three claws. It has two white horns
## swept back and white bat wings. Pose keys: "spread" (0 to 1) opens the wings wide, "wrap"
## (0 to 1) folds them forward round the body.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.3
	chest = 3.0
	arm_len = 8.0
	arm2_rest = 85.0
	tall = 4.0
	K = 1.1


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 1, "stance": 5, "arm": 78, "arm2": 96},
		"ready": {"lean": 14, "crouch": 3, "stance": 8, "arm": 30, "arm2": 55, "spread": 0.2},
		"run": {"lean": 30, "arm": 150, "arm2": 160, "spread": 0.5},
		"run2": {"lean": 28, "arm": 140, "arm2": 165, "spread": 0.5},
		"windup": {"lean": -6, "arm": -130, "arm2": 150, "spread": 0.6},
		"slash": {"lean": 30, "arm": 50, "arm2": -15, "spread": 0.3},
		"lowwind": {"lean": 22, "arm": 125, "arm2": 40},
		"slash_up": {"lean": -6, "arm": -60, "arm2": 120, "spread": 0.6},
		"thrust_wind": {"arm": 168, "arm2": 30},
		"thrust": {"arm": 4, "arm2": 155, "ext": 1.8},
		"flick": {"arm": -30, "arm2": 150, "ext": 1.0},
		"crit_ready": {"lean": 2, "crouch": 2, "stance": 7, "arm": -45, "arm2": -135, "spread": 1.0},
		"crit_dash": {"arm": 160, "arm2": 170, "spread": 0.9},
		"charge": {"arm": 20, "arm2": 160, "spread": 0.7},
		"through": {"arm": 10, "arm2": 170, "spread": 0.8},
		"hurt": {"arm": 95, "arm2": 125, "spread": 0.3},
		"dodge": {"arm": 50, "arm2": 125, "spread": 0.8},
		"jump": {"arm": -50, "arm2": -125, "spread": 1.0},
		"plunge": {"lean": 34, "arm": 55, "arm2": 30, "spread": 0.9},
		"fallen": {"arm": 110, "arm2": 150, "spread": 0.0},
	}


## The faceless stalker's long legs: everything above the hips stands 3 higher.
func _skeleton() -> void:
	super()
	var lift := Vector2(0, -3.0)
	hip += lift
	sh += lift
	head += lift
	hand += lift
	back += lift
	if float(p.get("kick", 0.0)) > 0.0:
		ff += lift
	var crouch := float(p["crouch"])
	fk = (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)


## Both wings go behind the body, unless they are wrapping round it: then the near one comes
## in front (weapon()).
func behind() -> void:
	wing(b(-1.6, 7.6), true)
	if float(p.get("wrap", 0.0)) <= 0.3:
		wing(b(-0.4, 8.0), false)


## A bat wing from the shoulder blade, the fiend's, in white: arm bone, four fingers, membrane
## scalloped between them. "spread" opens it out and up; "wrap" brings it forward and down
## round the body.
func wing(root: Vector2, rear: bool) -> void:
	var sp := float(p.get("spread", 0.0))
	var wr0 := clampf(float(p.get("wrap", 0.0)), 0.0, 1.0)
	var bt := sin(f.t * (12.0 if sp > 0.7 else 1.6)) * (0.16 if sp > 0.7 else 0.04)
	var a := lerpf(lerpf(-132.0, -158.0, sp), -40.0, wr0) + bt * 57.0 + (10.0 if rear else 0.0)
	var d := Vector2.from_angle(deg_to_rad(a))
	var L := lerpf(lerpf(8.0, 12.0, sp), 9.0, wr0)
	var wr := root + d * L
	var fs: Array[Vector2] = []
	for i in 4:
		var turn := lerpf(0.4 - i * (0.55 + sp * 0.12), 0.9 + i * 0.42, wr0)
		fs.append(wr + d.rotated(turn) * (7.0 + sp * 7.0 + wr0 * 4.0 - i * 1.0))
	var bk2 := root + d.rotated(-2.0) * 5.0
	var mem: Variant = "wing2" if rear else "wing"
	var pts: Array = [root, wr, fs[0]]
	for i in 3:
		pts.append(wr.lerp((fs[i] + fs[i + 1]) * 0.5, 0.62))
		pts.append(fs[i + 1])
	pts.append(bk2)
	poly(pts, mem)
	var bone: Variant = dk("skin2", 0.15) if rear else "skin2"
	ln(root, wr, bone, 1.4)
	for q in fs:
		ln(wr, q, bone, 0.7)
	poly([wr + Vector2(-0.6, 0.0), wr + Vector2(0.6, 0.0), wr + d * 2.0], "horn")


## Long bare legs, white to the toes, the feet narrow and pointed.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = "skin2" if rear else "skin"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.4)
	var pts: Array = []
	for v: Vector2 in [Vector2(-1.2, -1.6), Vector2(1.0, -1.6), Vector2(3.6, -0.3), Vector2(3.4, 0.3), Vector2(-1.4, 0.3)]:
		pts.append(ft + v)
	poly(pts, q)


## A bare body without a mark on it but the faintest shading of ribs and hips.
func torso() -> void:
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.8), b(chest - 1.0, 8.8), b(chest, 7.2), b(waist, 0.6), b(waist - 0.2, -1.4), b(-waist + 0.2, -1.4), b(-waist, 0.6)], "skin")
	for i in 3:
		dln(b(0.4, 5.6 - i * 1.3), b(chest - 0.6, 5.4 - i * 1.3), dk("skin", 0.08), 0.5)
	dln(b(waist - 0.6, 0.8), b(waist - 1.6, -1.0), dk("skin", 0.1), 0.5)


## The long smooth head with nothing on it, only the faintest hollows where a face ought to
## be, and two horns swept back.
func face() -> void:
	ln(b(0.2, 8.4), head, "skin", 2.0)
	dot(h(0.2, 0.6), 2.8, "skin")
	dot(h(-0.2, -0.8), 2.6, "skin")
	ddot(h(1.8, -0.4), 0.9, dk("skin", 0.06))
	ddot(h(1.8, 1.8), 0.6, dk("skin", 0.05))
	ribbon([h(0.8, -2.4), h(0.6, -5.2), h(-1.2, -7.4), h(-3.8, -8.0)], "horn", 1.7, 0.4)
	ribbon([h(-0.8, -2.2), h(-1.4, -4.8), h(-3.2, -6.6), h(-5.6, -6.8)], dk("horn", 0.2), 1.4, 0.3)


## The near wing, while it wraps round, goes between the head and the front arm.
func weapon() -> void:
	if float(p.get("wrap", 0.0)) > 0.3:
		wing(b(0.2, 8.0), false)


## A long smooth arm ending in three white claws.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "skin2" if rear else "skin"
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.7
	ln(from, el, q, arm_w)
	ln(el, to, q, arm_w - 0.3)
	dot(to, 1.3, q)
	var d := (to - from).normalized()
	for i in 3:
		var base := to + d.orthogonal() * (i - 1) * 0.8
		var mid := base + d * 1.8 + d.orthogonal() * 0.2
		var tip := mid + d.rotated(0.55) * 1.6
		ln(base, mid, "claw", 0.6)
		ln(mid, tip, "claw", 0.45)
	if not rear:
		f._tip = tp(to + d * 3.4)
