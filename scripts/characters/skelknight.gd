extends "res://scripts/characters/character.gd"
## A skeleton knight: the old skeleton's bones inside what is left of a knight's harness. An
## open-faced helm rusted at the rim with a tattered crimson plume, half a breastplate with a
## hole through it and the ribs behind, one good pauldron, a torn surcoat and cape, a split shield
## and a notched longsword. Between the plates there is only bone.
##
## Pose keys: "guard" (0 to 1) brings the shield round in front, "horse" (true) seats him on
## the ghost of his charger, "crank" (degrees) turns the sword arm round at the shoulder.


func _init() -> void:
	bones = true
	arm_w = 1.6
	waist = 2.6
	chest = 3.7
	arm2_rest = 60


func poses() -> Dictionary:
	return {
		"idle": {"lean": 3, "crouch": 1, "stance": 5, "arm": 66, "sword": 60, "arm2": 50},
		"ready": {"lean": 10, "crouch": 2, "stance": 8, "arm": 20, "sword": -40, "arm2": 30},
		"run": {"arm": 108, "sword": -60, "arm2": 30, "guard": 0.6},
		"run2": {"arm": 102, "sword": -56, "arm2": 30, "guard": 0.6},
		"windup": {"arm": -118, "sword": -140, "arm2": 30},
		"slash": {"arm": 30, "sword": 42, "arm2": 120},
		"lowwind": {"arm": 112, "sword": 146, "arm2": 30},
		"slash_up": {"arm": -44, "sword": -62, "arm2": 120},
		"thrust_wind": {"arm": 166, "sword": 0, "arm2": 30},
		"thrust": {"arm": 4, "sword": 0, "arm2": 120},
		"charge": {"arm": 120, "sword": -50, "arm2": 30, "guard": 1.0},
		"crit_ready": {"lean": -2, "crouch": 0, "stance": 5, "arm": -50, "sword": -88, "arm2": 40},
		"jump": {"arm": -100, "sword": -120, "arm2": 30},
		"dodge": {"arm": 90, "sword": 40, "guard": 1.0},
		"hurt": {"arm": 70, "sword": 30, "arm2": 130, "jaw": 0.7},
		"fallen": {"arm": 80, "sword": 10, "arm2": 150, "jaw": 1.0},
	}


func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	mount = "horse" if pose.get("horse", false) else ""
	super(pose, c0, flat)


func animate(q: Dictionary) -> Dictionary:
	if not q.has("crank"):
		return q
	var r := q.duplicate()
	r["arm"] = float(q["crank"])
	r["sword"] = float(q["crank"]) - 10.0
	return r


## The charger's ghost: the same horse as the living riders', half there.
func mount_body() -> void:
	f._horse(p, Color(col, col.a * 0.62), mono)


func seat() -> void:
	var knee := hip + Vector2(4.5, 1.5)
	leg(knee, hip + Vector2(3.5, 8.5), false)


## A heater shield like the living knight's, but split at one corner and hung with rust.
func shield(at: Vector2) -> void:
	poly([at + Vector2(-3.8, -4.8), at + Vector2(0.4, -4.6), at + Vector2(1.2, -2.6), at + Vector2(2.2, -4.8), at + Vector2(3.8, -4.6), at + Vector2(3.6, 0.8), at + Vector2(1.9, 3.8), at + Vector2(0, 5.6), at + Vector2(-2.0, 3.8), at + Vector2(-3.7, 0.8)], "steel2")
	dpoly([at + Vector2(-2.9, -3.8), at + Vector2(0.0, -3.7), at + Vector2(1.0, -1.4), at + Vector2(2.6, -3.6), at + Vector2(2.7, 0.5), at + Vector2(1.4, 2.9), at + Vector2(0, 4.2), at + Vector2(-1.5, 2.9), at + Vector2(-2.8, 0.5)], "shield")
	# what is left of the device: a pale cross
	dln(at + Vector2(-0.4, -3.2), at + Vector2(-0.2, 3.4), "emblem", 1.1)
	dln(at + Vector2(-2.6, -0.8), at + Vector2(2.4, -0.6), "emblem", 1.1)
	ddot(at + Vector2(2.4, 1.0), 0.7, "rust")
	ddot(at + Vector2(-2.6, -3.4), 0.7, "rust")


func behind() -> void:
	var s := sin(f.t * 2.6) * 0.5
	# the cape, in tatters
	poly([b(-chest + 1.4, 8.4), b(-chest - 1.2, 6.0), b(-chest - 2.4 - hf * 0.5, 0.0), b(-chest - 4.0 - hf * 1.0, -6.6 + s), b(-chest - 2.2 - hf * 0.8, -4.8), b(-chest - 1.4 - hf * 0.7, -8.0 - s), b(-chest + 0.2, -4.4), b(-chest + 1.0, -6.6), b(-0.6, 1.0)], "cape")
	dln(b(-chest - 0.6, 5.6), b(-chest - 2.2 - hf * 0.7, -3.8), dk("cape", 0.3), 0.6)
	# the plume, half its hairs gone
	ribbon([h(-0.8, -4.4), h(-3.6 - hf * 0.4, -5.2 + s), h(-6.2 - hf * 0.8, -3.6 + s)], "plume", 1.9, 0.8)
	ribbon([h(-1.2, -4.2), h(-3.8 - hf * 0.3, -3.8), h(-5.4 - hf * 0.6, -1.0 - s)], "plume", 1.2, 0.6)
	if float(p.get("guard", 0.0)) < 0.5:
		shield(back + Vector2(-0.4, 0.8))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = "bone2" if rear else "bone"
	ln(hip, k, q, 1.5)
	ln(k, ft + Vector2(0, -1), q, 1.3)
	dot(k, 1.2, q)
	# a greave on each shin, and the front thigh's plate
	var u := k.lerp(ft, 0.25)
	ln(u, k.lerp(ft, 0.8), dk("steel", 0.3) if rear else "steel", 2.7)
	if not rear:
		ddot(k.lerp(ft, 0.6), 0.6, "rust")
	shoe(k, ft, rear, "steel2")


func torso() -> void:
	# the skeleton's own trunk first; it shows below the breastplate and through the hole in it
	f._skel_torso(hip, sh, fwd, up, col, mono)
	poly([b(-chest, 7.2), b(-chest + 0.8, 8.8), b(chest - 1.0, 8.8), b(chest + 0.4, 6.8), b(chest - 0.4, 4.6), b(0.4, 4.0), b(-waist + 0.2, 4.6), b(-chest + 0.2, 6.0)], "steel")
	dpoly([b(0.6, 6.8), b(2.6, 7.0), b(2.8, 5.2), b(1.4, 4.8), b(0.4, 5.4)], "hollow")
	for i in 2:
		dln(b(0.7, 6.4 - i * 0.9), b(2.7, 6.1 - i * 0.9), "bone", 0.6)
	dln(b(-chest + 0.8, 7.6), b(-0.4, 8.0), "steel_hi", 0.7)
	dln(b(-1.8, 5.0), b(-1.0, 6.4), "rust", 0.9)
	# the surcoat's rags under the belt
	var s := sin(f.t * 3.0) * 0.4
	poly([b(-waist - 0.2, 0.8), b(waist + 0.2, 0.8), b(waist + 1.0, -4.4), b(1.4, -2.8 + s), b(0.4, -5.8), b(-0.8, -3.2 - s), b(-waist - 1.0 - hf * 0.4, -5.4)], "tunic")
	ln(b(-waist - 0.2, 0.9), b(waist + 0.2, 0.9), "belt", 1.2)


func face() -> void:
	f._skull(head, p, hf, col, mono)
	# the helm: a rounded crown down to the nape, the face left open, a brow band and a nasal
	poly([h(-3.8, 1.8), h(-4.2, -0.6), h(-3.6, -3.2), h(-1.4, -5.1), h(1.4, -5.1), h(3.4, -3.8), h(4.2, -2.1), h(-0.6, -2.0), h(-1.8, -0.6), h(-2.2, 1.8)], "steel")
	dln(h(-0.8, -2.1), h(4.1, -2.2), "rust", 0.8)
	dln(h(-2.6, -3.7), h(1.0, -4.5), "steel_hi", 0.7)
	ddot(h(-3.0, 0.4), 0.6, "rust")


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.8, hand + sw * 1.0, "grip", 1.3)
	dot(hand - sw * 3.4, 1.1, "gold")
	ln(hand + sw * 1.4 - n * 2.9, hand + sw * 1.4 + n * 2.9, "gold", 1.3)
	f._tip = f._tp(blade(hand + sw * 1.8, sw, 15.5, 2.3))
	dln(hand + sw * 3.0, hand + sw * 11.0, "steel2", 0.6)
	ddot(hand + sw * 7.0 - n * 0.6, 0.6, "rust")
	ddot(hand + sw * 11.6 + n * 0.5, 0.6, "rust")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	f._bone_arm(from, to, c("bone2" if rear else "bone"))
	var s := 0.3 if rear else 0.0
	ln(from.lerp(to, 0.62), from.lerp(to, 0.86), dk("steel", s), 2.2)  # the vambrace
	dot(to, 1.3, "bone2" if rear else "bone")
	if not rear:
		# the pauldron he still has
		dot(from + Vector2(-0.8, 0.4), 1.9, "steel2")
		ddot(from + Vector2(-1.1, -0.1), 0.9, "steel")


func front() -> void:
	var g := float(p.get("guard", 0.0))
	if g >= 0.5:
		shield(b(4.8 + g, 5.0))
