extends "res://scripts/characters/gunner.gd"
## The enigma: from a distance, a tall man in a felt fedora (the hitman's and the don's hat,
## from gunner.gd) and a long buttoned overcoat with the collar up. Closer, the face is an iron
## mask with two round holes and a grille, and the gloves end in claws, like the
## doppelganger's. He does not move like a man: animate() snaps his head to odd angles and
## holds it there, and his run-up comes in stop-motion jumps (_b17_jerk_in). Pose key "still"
## stops the tics; "limp" (0 to 1) lets the arms hang dead.


func _init() -> void:
	arm_w = 2.1
	leg_w = 2.3
	waist = 2.5
	chest = 3.1
	arm_len = 7.2
	arm2_rest = 92
	tall = 3.0
	K = 1.08


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 0, "stance": 4, "arm": 88, "arm2": 94},
		"ready": {"lean": 10, "crouch": 2, "stance": 7, "arm": 46, "arm2": 70},
		"run": {"lean": 26, "crouch": 3, "arm": 120, "arm2": 150},
		"run2": {"lean": 24, "crouch": 1, "arm": 110, "arm2": 160},
		"windup": {"lean": -8, "arm": -130, "arm2": 150},
		"slash": {"lean": 30, "arm": 48, "arm2": -10, "ext": 0.8},
		"lowwind": {"lean": 22, "arm": 128, "arm2": 40},
		"slash_up": {"lean": -6, "arm": -62, "arm2": 120},
		"thrust_wind": {"arm": 168, "arm2": 30},
		"thrust": {"arm": 4, "arm2": 150, "ext": 1.6},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 5, "arm": 100, "arm2": 80, "nod": 40, "still": true},
		"crit_dash": {"arm": 150, "arm2": 170},
		"hurt": {"arm": 95, "arm2": 120},
		"dodge": {"arm": 60, "arm2": 120},
		"jump": {"arm": -60, "arm2": -120},
		"fallen": {"arm": 110, "arm2": 150},
	}


## Every so often the head snaps to a new, wrong angle and stays there; now and then the
## whole body jerks. Poses that tilt the head themselves, or say "still", are left alone.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	var lp := float(r.get("limp", 0.0))
	if lp > 0.0:
		r["arm"] = lerpf(float(r["arm"]), 92.0, lp)
		r["arm2"] = lerpf(float(r.get("arm2", 92.0)), 96.0, lp)
	if r.get("still", false):
		return r
	var k := floorf(f.t * 1.6)
	var h1 := fposmod(sin(k * 12.9898) * 43758.5453, 1.0)
	var h2 := fposmod(sin(k * 78.233) * 12543.123, 1.0)
	if not r.has("nod") and h1 > 0.45:
		r["nod"] = (h2 - 0.5) * 80.0
	if h1 > 0.88 and absf(float(r["lean"])) < 20.0:
		r["lean"] = float(r["lean"]) + (h2 - 0.5) * 18.0
	return r


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.1)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.3)
	shoe(k, ft, rear, "boots")


## The overcoat to the shins, belted, double-breasted, the collar turned up round the mask.
func torso() -> void:
	skirt("coat", 4.6)
	dln(Vector2(hip.x + 0.6, hip.y + 1.0), Vector2(hip.x + 1.6, -4.8), dk("coat", 0.25), 0.5)  # where it parts
	trunk("coat")
	dln(b(1.0, 8.2), b(0.6, 0.0), dk("coat", 0.25), 0.5)
	for i in 3:
		ddot(b(1.8, 6.4 - i * 2.0), 0.45, "gold")
		ddot(b(-0.2, 6.4 - i * 2.0), 0.45, "gold")
	ln(b(-waist - 0.2, 1.2), b(waist + 0.2, 1.2), "belt", 1.1)
	ddot(b(waist - 0.6, 1.2), 0.6, "gold")
	poly([b(-chest + 0.4, 7.6), b(-2.0, 11.2), b(-0.4, 10.4), b(0.4, 8.2)], dk("coat", 0.12))
	poly([b(chest - 0.4, 7.4), b(2.6, 10.6), b(1.4, 10.2), b(0.4, 8.2)], "coat")


## The iron mask: two round holes, a grille below, rivets; then the hat.
func face() -> void:
	ln(b(0.2, 8.0), head, "mask2", 2.0)
	dot(h(0, 0), 3.1, "mask")
	poly([h(0.6, -2.8), h(3.4, -1.6), h(3.8, 1.0), h(3.0, 3.0), h(0.8, 3.2)], "mask")
	dln(h(0.6, -2.6), h(0.6, 3.0), "mask2", 0.5)
	ddot(h(2.6, -0.6), 0.85, "eye")
	ddot(h(1.2, -0.5), 0.65, "eye")
	ddot(h(2.6, -0.6), 0.3, "glint")
	for i in 3:
		dln(h(1.4 + i * 0.7, 1.4), h(1.4 + i * 0.7, 2.6), "mask2", 0.35)
	ddot(h(0.9, -2.0), 0.3, "mask2")
	ddot(h(0.9, 2.6), 0.3, "mask2")
	brim_hat("hat", "band", 4.8, 2.8, 0.8)
	dpoly([h(-4.6, -2.0), h(-2.4, -2.1), h(-2.4, -1.6), h(-4.6, -1.4)], dk("hat", 0.25))


## A coat sleeve to the wrist, a dark glove, three long claws.
func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	var el := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * -0.6
	ln(from, el, dk("coat", s), arm_w + 0.3)
	ln(el, to, dk("coat", s), arm_w + 0.1)
	dot(to, 1.4, dk("glove", s))
	var d := (to - from).normalized()
	for i in 3:
		var base := to + d.orthogonal() * (i - 1) * 0.8
		var mid := base + d * 2.0 + d.orthogonal() * 0.2
		var tip := mid + d.rotated(0.5) * 1.8
		ln(base, mid, dk("blade", s), 0.6)
		ln(mid, tip, dk("blade", s), 0.45)
	if not rear:
		f._tip = tp(to + d * 3.6)
