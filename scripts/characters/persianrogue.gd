extends "res://scripts/characters/character.gd"
## A Persian rogue: bare chest under a purple vest, a small white turban with a red
## feather, billowing white trousers, a teal sash and slippers that curl at the toe.
## His scimitar is broad and very curved. "hip" plants the rear hand on it.


func _init() -> void:
	arm_w = 2.4
	waist = 2.4
	chest = 3.2
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": -2, "crouch": 0, "stance": 5, "arm": 44, "arm2": 70, "sword": -40, "hip": true},
		"ready": {"lean": 10, "crouch": 4, "stance": 10, "arm": 24, "arm2": -140, "sword": -34},
		"windup": {"lean": -10, "arm": -122, "sword": -140, "arm2": 10},
		"slash": {"arm": 34, "sword": 44, "arm2": -160},
		"slash_up": {"arm": -42, "sword": -60, "arm2": 150},
		"crit_ready": {"lean": -6, "crouch": 1, "stance": 6, "arm": -30, "sword": -62, "arm2": 70, "hip": true},
		"jump": {"lean": 6, "arm": -36, "sword": -56, "arm2": 170, "kick": 0.5, "kang": 40.0},
		"hurt": {"arm": 60, "sword": 30},
		"fallen": {"arm": 85, "sword": 14, "arm2": 165},
	}


func _skeleton() -> void:
	super()
	if p.get("hip", false):
		back = b(-2.6, 1.2)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# full in the leg, tied at the ankle
	var q: Variant = dk("pants", 0.18) if rear else "pants"
	var an := ft + (k - ft).normalized() * 1.8
	var lo := k.lerp(an, 0.6)
	poly([hip + Vector2(-2.0, 0), hip + Vector2(2.2, 0), k + Vector2(3.0, 0.4), lo + Vector2(2.6, 0), an + Vector2(1.0, 0), an + Vector2(-1.0, 0), lo + Vector2(-2.6 - hf * 0.3, 0), k + Vector2(-2.6, 0)], q)
	dln(k + Vector2(0.4, -1.4), k.lerp(an, 0.7) + Vector2(0.8, 0), dk("pants", 0.22), 0.7)
	foot(k, ft, rear)
	ln(ft + Vector2(2.6, -0.6), ft + Vector2(4.0, -2.0), dk("boots", 0.2) if rear else "boots", 1.0)


func torso() -> void:
	trunk("skin")
	dln(b(0.4, 6.2), b(2.4, 6.0), dk("skin", 0.2), 0.6)
	dln(b(1.2, 3.8), b(1.4, 2.4), dk("skin", 0.2), 0.6)
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.8), b(0.4, 8.8), b(-0.8, 5.0), b(-1.0, 1.0), b(-waist - 0.2, 1.0)], "tunic")
	poly([b(2.2, 8.8), b(chest + 0.2, 7.2), b(waist + 0.2, 2.0), b(2.2, 2.0)], "tunic")
	dln(b(0.4, 8.6), b(-0.8, 5.0), "gold", 0.8)
	dln(b(-0.8, 5.0), b(-1.0, 1.4), "gold", 0.8)
	ln(b(-2.5, 0.6), b(2.5, 0.6), "belt", 2.4)
	var s := sin(f.t * 3.0) * 0.5
	ribbon([b(-1.8, 0.0), hip + Vector2(-3.4 - hf * 0.7, 3.4), hip + Vector2(-4.0 - hf * 1.5 + s, 6.8 - hf * 0.5)], "belt", 1.7, 1.1)


func face() -> void:
	skull()
	poly([h(-3.2, 1.4), h(-3.3, -1.0), h(-0.8, -1.6), h(-1.4, 1.6)], "hair")
	dln(h(1.2, 2.4), h(2.7, 2.1), "hair", 0.9)  # a thin beard along the jaw
	dln(h(0.0, 2.6), h(1.2, 2.9), "hair", 0.8)
	eye()
	poly([h(-3.9, -0.8), h(-4.0, -3.0), h(-1.8, -4.9), h(1.4, -4.9), h(3.6, -3.2), h(3.4, -1.4)], "cloth")
	dln(h(-3.4, -2.6), h(3.0, -1.8), dk("cloth", 0.2), 0.7)
	dln(h(-1.8, -4.4), h(3.2, -2.8), dk("cloth", 0.2), 0.7)
	ddot(h(2.4, -3.0), 1.0, "gold")
	ribbon([h(2.2, -3.8), h(1.4 - hf * 0.2, -7.0), h(-1.0 - hf * 0.6, -8.6)], "band", 1.4, 1.0)


func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	ln(hand - sw * 2.2, hand + sw * 1.0, "grip", 1.4)
	dot(hand - sw * 2.4 - n * 0.8, 0.9, "gold")
	ln(hand + sw * 1.2 - n * 1.8, hand + sw * 1.2 + n * 1.8, "gold", 1.1)
	# widest two thirds of the way up
	var u := hand + sw * 1.4
	var tip := u + sw * 13.0 + n * 5.0
	poly([u + n * 0.8, u + sw * 6.0 + n * 1.4, tip, u + sw * 11.0 + n * 0.2, u + sw * 8.0 - n * 1.4, u + sw * 4.0 - n * 1.2, u - n * 0.8], "blade")
	dln(u + sw * 4.0 - n * 1.0, u + sw * 8.0 - n * 1.2, "blade_hi", 0.7)
	dln(u + sw * 8.0 - n * 1.2, u + sw * 11.0 + n * 0.4, "blade_hi", 0.7)
	dln(u + sw * 11.0 + n * 0.4, tip, "blade_hi", 0.7)
	f._tip = f._tp(tip)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	if rear and p.get("hip", false):
		var e := from.lerp(to, 0.5) - fwd * 3.6
		ln(from, e, q, arm_w)
		ln(e, to, q, 2.2)
		return
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.66), from.lerp(to, 0.84), "gold", 2.5)
	dot(to, 1.5, q)
