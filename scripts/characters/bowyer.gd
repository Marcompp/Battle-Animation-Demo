extends "res://scripts/characters/character.gd"
## Shared by the batch 20 archers (ranger, hunter, trapper): a wooden bow, a quiver on the
## back. The bow's pose keys are the green elf's: "draw" (0 to 1) pulls the string back and
## "nock" puts an arrow on it. "knife" (true) puts a knife in the rear hand.
## Palette: "wood", "string", "quiver", "fletch", plus the usual "blade".

var bow_len := 9.4  ## half the bow's length
var bow_curve := 3.4  ## how deep its belly is
var recurve := false  ## tips that curl forward (the trapper's)


func _init() -> void:
	arm_w = 2.1
	leg_w = 2.4
	waist = 2.3
	chest = 2.9
	arm2_rest = 120


func poses() -> Dictionary:
	return archer_poses()


## The poses every archer shares; a file adds its own over these.
func archer_poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 6, "arm": 40, "sword": 40, "arm2": 100},
		"ready": {"lean": 8, "crouch": 4, "stance": 9, "arm": 14, "sword": 10, "draw": 0.25, "nock": true},
		"aim": {"lean": -4, "crouch": 5, "stance": 10, "arm": 0, "sword": 0, "draw": 1.0, "nock": true},
		"run": {"lean": 40, "crouch": 5, "arm": 130, "sword": 120, "arm2": 160, "nod": -24},
		"run2": {"lean": 38, "crouch": 3, "arm": 126, "sword": 124, "arm2": 150, "nod": -24},
		"crit_ready": {"lean": 0, "crouch": 4, "stance": 9, "arm": -30, "sword": -40, "draw": 0.3, "nock": true},
		"jump": {"arm": -20, "sword": -10, "draw": 0.3, "nock": true},
		"dodge": {"arm": 40, "sword": 30, "arm2": 150},
		"hurt": {"arm": 60, "sword": 40, "arm2": 150},
		"fallen": {"arm": 70, "sword": 60, "arm2": 160},
	}


func _skeleton() -> void:
	super()
	if held():
		back = hand - sw * (2.0 + 9.0 * float(p.get("draw", 0.0)))


## Whether the rear hand is on the string.
func held() -> bool:
	return not p.get("knife", false) and (p.get("nock", false) or float(p.get("draw", 0.0)) > 0.0)


## The quiver slung across the back, fletchings showing over the shoulder.
func quiver() -> void:
	ln(b(-1.0, 1.6), b(-4.2, 8.6), "quiver", 3.0)
	dln(b(-1.6, 3.0), b(-3.4, 6.8), dk("quiver", 0.3), 0.6)
	for i in 3:
		ln(b(-4.6 + i * 0.9, 8.8), b(-5.6 + i * 1.1, 11.4), "fletch", 1.0)


## The bow in the front hand, with an arrow on the string if "nock".
func bow() -> void:
	var n := Vector2(sw.y, -sw.x)
	var pull := float(p.get("draw", 0.0))
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + n * (bow_len - pull * 0.8) * k + sw * (bow_curve * (1.0 - k * k) - pull * 1.4 * k * k))
	for i in 8:
		ln(pts[i], pts[i + 1], "wood", 1.5 if i in [3, 4] else 1.2)
	if recurve:
		ln(pts[0], pts[0] + sw * 1.8 - n * 0.4, "wood", 1.0)
		ln(pts[8], pts[8] + sw * 1.8 + n * 0.4, "wood", 1.0)
	dln(pts[3], pts[5], dk("wood", 0.35), 1.6)  # the grip's wrapping
	var mid: Vector2 = back if held() else (pts[0] + pts[8]) * 0.5
	ln(pts[0], mid, "string", 0.5)
	ln(pts[8], mid, "string", 0.5)
	f._tip = f._tp(pts[0])
	if p.get("nock", false) and held():
		ln(back, back + sw * 14.0, "wood", 0.8)
		poly([back + sw * 14.0 + n * 1.2, back + sw * 16.8, back + sw * 14.0 - n * 1.2], "blade")
		ln(back + sw * 0.4 + n, back + sw * 2.4 + n * 0.4, "fletch", 0.8)
		ln(back + sw * 0.4 - n, back + sw * 2.4 - n * 0.4, "fletch", 0.8)
		f._tip = f._tp(back + sw * 16.8)


## A broad hunting knife in the rear hand, pointing along d.
func knife(u: Vector2, d: Vector2) -> void:
	var n := Vector2(d.y, -d.x)
	ln(u - d * 1.6, u + d * 1.0, "grip", 1.4)
	ln(u + d * 1.0 + n * 1.4, u + d * 1.0 - n * 1.4, "steel", 0.8)
	poly([u + d * 1.2 + n * 1.0, u + d * 6.0 + n * 1.1, u + d * 8.4, u + d * 5.0 - n * 0.9, u + d * 1.2 - n * 0.9], "blade")
	dln(u + d * 1.6 + n * 0.5, u + d * 7.6, "blade_hi", 0.5)


func weapon() -> void:
	bow()
	if p.get("knife", false):
		knife(back, Vector2.from_angle(deg_to_rad(float(p.get("arm2", 0.0)))))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	ln(k.lerp(ft, 0.2), ft + Vector2(0, -1), dk("boots", s), leg_w + 0.5)
	dln(k.lerp(ft, 0.25) - Vector2(1.4, 0), k.lerp(ft, 0.25) + Vector2(1.6, 0), dk("boots", s + 0.3), 0.6)
	shoe(k, ft, rear, "boots")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("tunic", s), arm_w)
	ln(from.lerp(to, 0.62), to, dk("glove", s), arm_w + 0.3)
	dot(to, 1.4, dk("glove", s))
