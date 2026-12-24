extends "res://scripts/characters/character.gd"
## The mushroom monster: a walking toadstool. A fat cream stalk with a frilled ring round its
## top, a scowling little face under a huge red cap spotted white, stubby arms with three
## stubby fingers, and short legs that end in roots. It fights by butting with the cap.
## Pose keys: "cap" (1 is its own size) swells the cap, "puff" (0 to 1) lifts its rim as it
## breathes out spores.


func _init() -> void:
	arm_w = 2.3
	leg_w = 3.0
	waist = 4.2
	chest = 3.8
	arm_len = 4.6
	arm2_rest = 110.0
	shadow = 11.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 1, "stance": 4, "arm": 70, "arm2": 105},
		"ready": {"lean": 12, "crouch": 2, "stance": 6, "arm": 30, "arm2": 70},
		"run": {"lean": 22, "arm": 140, "arm2": 160},
		"run2": {"lean": 20, "arm": 130, "arm2": 165},
		"windup": {"lean": -16, "crouch": 3, "arm": -100, "arm2": -120},
		"slash": {"lean": 42, "crouch": 3, "stance": 9, "arm": 140, "arm2": 160},
		"lowwind": {"lean": -18, "crouch": 5, "arm": 120, "arm2": 140},
		"slash_up": {"lean": 18, "crouch": 0, "stance": 7, "arm": -60, "arm2": -110, "nod": -20},
		"thrust_wind": {"lean": -12, "arm": 160, "arm2": 150},
		"thrust": {"lean": 36, "arm": 10, "arm2": 150},
		"crit_ready": {"lean": -6, "crouch": 3, "stance": 6, "arm": -60, "arm2": -120, "cap": 1.15, "puff": 1.0},
		"crit_dash": {"lean": 40, "arm": 150, "arm2": 165},
		"charge": {"lean": 40, "arm": 150, "arm2": 165},
		"hurt": {"lean": -20, "arm": 100, "arm2": 130},
		"dodge": {"lean": -26, "arm": 60, "arm2": 130},
		"jump": {"lean": -6, "arm": -70, "arm2": -110},
		"plunge": {"lean": 30, "arm": 60, "arm2": 40},
		"fallen": {"lean": -40, "arm": 110, "arm2": 150},
	}


## Short legs: everything above the hips sits 4 lower than a man's.
func _skeleton() -> void:
	super()
	var drop := Vector2(0, 4.0)
	hip += drop
	sh += drop
	head += drop
	hand += drop
	back += drop
	var crouch := float(p["crouch"])
	fk = (hip + ff) * 0.5 + Vector2(1.0 + crouch * 0.4, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.4 + crouch * 0.2, 0)


## Stubby legs ending in a spread of roots.
func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("stalk", 0.18) if rear else "stalk"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1.0), q, leg_w - 0.4)
	var rc: Variant = dk("root", 0.2) if rear else "root"
	for i in 3:
		var dx := -2.4 + i * 2.4
		ln(ft + Vector2(dx * 0.3, -1.0), ft + Vector2(dx, 0.3), rc, 0.9)
	poly([ft + Vector2(-1.8, -1.6), ft + Vector2(1.8, -1.6), ft + Vector2(2.2, 0.2), ft + Vector2(-2.2, 0.2)], q)


## The stalk: fat at the bottom, a frilled ring round its neck.
func torso() -> void:
	poly([b(-chest, 8.6), b(chest, 8.6), b(waist + 0.4, 3.0), b(waist, -0.6), b(1.4, -1.8), b(-1.4, -1.8), b(-waist, -0.6), b(-waist - 0.4, 3.0)], "stalk")
	dln(b(waist - 0.6, 1.0), b(chest - 0.4, 7.0), dk("stalk", 0.12), 0.6)
	dln(b(-1.0, 0.4), b(-0.8, 6.6), dk("stalk", 0.08), 0.5)
	var w := sin(f.t * 2.0) * 0.3
	var ring: Array = [b(-chest - 1.4, 7.6), b(chest + 1.4, 7.6)]
	for i in 7:
		var u := i / 6.0
		ring.append(b(lerpf(chest + 1.6, -chest - 1.6, u), 6.0 + (0.0 if i % 2 == 0 else 0.9) + w))
	poly(ring, "ring")


## The scowling face on the top of the stalk, and the cap over it.
func face() -> void:
	dot(h(0.2, 1.0), 3.4, "stalk")
	ddot(h(2.0, 0.6), 0.75, "eye")
	ddot(h(2.3, 0.3), 0.3, Color.WHITE)
	dln(h(1.0, -0.8), h(3.0, -0.2), "eye", 0.6)
	dln(h(1.6, 2.4), h(3.2, 2.0), "mouth", 0.6)
	cap()


## The cap: a wide dome, red with white spots, gills underneath, tipping with the lean.
func cap() -> void:
	var k := float(p.get("cap", 1.0))
	var pf := float(p.get("puff", 0.0))
	var bob := sin(f.t * 2.0) * 0.3
	var c0 := head + up * (2.2 + bob) - fwd * 0.4
	var w := 9.0 * k
	var hgt := 7.0 * k
	var rim := 1.2 + pf * 1.4
	var top: Array = []
	for i in 13:
		var a := PI * i / 12.0
		top.append(c0 + fwd * cos(a) * w + up * sin(a) * hgt * (1.0 - 0.08 * sin(a * 3.0)))
	var under: Array = [c0 - fwd * w, c0 - fwd * w * 0.7 - up * rim, c0 - up * (rim + 0.6), c0 + fwd * w * 0.7 - up * rim, c0 + fwd * w]
	poly(top, "cap")
	poly(under, "gill")
	for i in 5:
		dln(c0 + fwd * (i - 2) * w * 0.3 - up * 0.2, c0 + fwd * (i - 2) * w * 0.22 - up * rim, dk("gill", 0.2), 0.4)
	dpoly([c0 + fwd * w * 0.9 + up * 1.0, c0 + up * hgt * 0.98, c0 + up * hgt * 0.8 + fwd * w * 0.3], dk("cap", 0.12))
	for s: Vector2 in [Vector2(0.2, 0.7), Vector2(0.62, 0.42), Vector2(-0.4, 0.62), Vector2(-0.78, 0.3), Vector2(0.2, 0.3)]:
		ddot(c0 + fwd * s.x * w + up * s.y * hgt, (0.9 + absf(s.x) * 0.3) * k, "spot")
	dln(c0 - fwd * w * 0.3 + up * hgt * 0.8, c0 + fwd * w * 0.2 + up * hgt * 0.95, Color(1, 1, 1, 0.4), 0.7)
	f._tip = tp(c0 + fwd * w + up * 1.5)


## A stubby arm with a round, three-fingered hand.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("stalk", 0.18) if rear else "stalk"
	ln(from, to, q, arm_w)
	dot(to, 1.5, q)
	var d := (to - from).normalized()
	for i in 3:
		ln(to, to + d.rotated((i - 1) * 0.6) * 1.8, q, 0.8)
