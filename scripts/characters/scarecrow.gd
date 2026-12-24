extends "res://scripts/characters/character.gd"
## A scarecrow: a burlap sack for a head with a stitched grin and carved eyes that glow
## orange, a wide floppy straw hat, a patched blue coat with straw sticking out at the
## collar, cuffs and ankles, a rope belt, and a long harvest scythe held in both hands.


func _init() -> void:
	arm_w = 2.0
	leg_w = 2.2
	waist = 2.4
	chest = 3.2


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 4, "arm": 50, "sword": -100},
		"ready": {"lean": 12, "crouch": 3, "stance": 7, "arm": 30, "sword": -40},
		"crit_ready": {"lean": -4, "crouch": 0, "stance": 4, "arm": -80, "sword": -110},
		"windup": {"lean": -10, "crouch": 2, "stance": 8, "arm": -125, "sword": -170},
		"slash": {"lean": 28, "crouch": 5, "stance": 11, "arm": 40, "sword": 80},
		"lowwind": {"lean": 22, "crouch": 5, "stance": 10, "arm": 110, "sword": 170},
		"slash_up": {"lean": -4, "crouch": 1, "stance": 8, "arm": -55, "sword": -90},
		"run": {"lean": 24, "arm": 100, "sword": 170, "hair": 4},
		"run2": {"lean": 22, "arm": 96, "sword": 174, "hair": 5},
		"hurt": {"lean": -20, "arm": 85, "sword": 125},
		"fallen": {"arm": 100, "sword": 150},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 4.0)


func behind() -> void:
	# the coat tails
	poly([b(-waist, 1.6), b(-waist - 1.6 - hf * 0.5, -5.6), b(-waist + 1.6, -4.6)], dk("coat", 0.15))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 0.2)
	ln(k, ft + Vector2(0, -1.4), q, leg_w)
	straw(ft + Vector2(0.2, -1.6), Vector2(0, 1), 1.4)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	poly([b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), b(waist + 0.4, -1.6), b(-waist - 0.4, -1.6)], "coat")
	# a red patch, stitched on crooked
	dpoly([b(0.6, 5.6), b(2.6, 5.8), b(2.4, 3.8), b(0.4, 3.8)], "patch")
	for i in 3:
		dln(b(0.4 + i * 0.9, 5.9), b(0.6 + i * 0.9, 5.4), "stitch", 0.35)
	# the rope belt
	dln(b(-waist, 0.6), b(waist, 0.4), "straw2", 0.8)
	dln(b(waist - 0.6, 0.4), b(waist - 0.2, -1.4), "straw2", 0.5)
	straw(b(0.2, 8.6), Vector2(0, -1), 1.6)


func face() -> void:
	ln(b(0.2, 8.0), head, "sack2", 1.6)
	poly([h(-2.8, -1.8), h(-1.0, -3.2), h(2.0, -3.0), h(3.4, -1.0), h(3.2, 1.6), h(1.8, 3.2), h(-1.0, 3.0), h(-3.0, 1.2)], "sack")
	# carved eyes, glowing, and a stitched grin
	dpoly([h(0.8, -1.4), h(2.2, -1.2), h(1.4, 0.0)], "eye")
	dpoly([h(2.6, -1.2), h(3.3, -1.1), h(3.0, -0.1)], "eye")
	dln(h(0.2, 1.4), h(3.2, 1.2), "stitch", 0.5)
	for i in 4:
		dln(h(0.6 + i * 0.7, 0.9), h(0.6 + i * 0.7, 1.7), "stitch", 0.35)
	# where the sack is tied at the neck
	dln(h(-1.6, 2.8), h(1.6, 3.2), "straw2", 0.7)
	# the hat: a wide floppy brim and a crumpled, tipped crown
	poly([h(-5.6, -1.4), h(-2.0, -3.2), h(3.0, -3.4), h(6.4, -2.0), h(5.8, -1.2), h(2.0, -2.2), h(-2.0, -2.0), h(-5.0, -0.4)], "hat")
	poly([h(-2.2, -2.8), h(-1.6, -5.6), h(0.4, -7.0), h(1.4, -5.2), h(2.6, -3.0)], "hat")
	dln(h(-2.0, -3.0), h(2.6, -3.2), "patch", 0.7)
	dln(h(-1.2, -5.4), h(1.0, -4.8), "hat2", 0.4)


## The scythe: a long snath, and the blade jutting forward off its top, curving down.
func weapon() -> void:
	var top := hand + sw * 12.0
	ln(hand - sw * 10.0, top, "grip", 1.3)
	var fl := -1.0 if p.get("upflip", false) else 1.0  # turned round on the upswing, so the blade leads
	var fd := Vector2(-sw.y, sw.x) * fl
	ln(top - sw * 0.6, top + sw * 0.8, "gold", 1.6)
	var tip := blade(top, fd, 11.0, 2.0, -3.4 * fl)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = "arm2" if rear else "arm"
	ln(from, to, q, arm_w)
	straw(to, (to - from).normalized(), 1.2)
	dot(to, 1.3, dk("sack", 0.15) if rear else "sack")


## A tuft of straw at u, sticking out along d.
func straw(u: Vector2, d: Vector2, length: float) -> void:
	for k in 3:
		var a := d.rotated((k - 1) * 0.5 + sin(f.t * 3.0 + k) * 0.08)
		ln(u, u + a * length * (1.0 if k == 1 else 0.8), "straw" if k != 1 else "straw2", 0.5)
