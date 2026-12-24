extends "res://scripts/characters/character.gd"
## A Japanese school delinquent: a tall black pompadour, a long black school coat with a stiff
## stand collar worn over the shoulders like a cape, its empty sleeves hanging, a white
## bandage wrapped round the belly, baggy black trousers, white shoes, and a length of lead
## pipe. A toothpick. "nocoat" is after he has thrown the coat.


func _init() -> void:
	arm_w = 2.5
	leg_w = 2.8
	waist = 2.6
	chest = 3.4


func poses() -> Dictionary:
	return {
		"idle": {"lean": -4, "crouch": 1, "stance": 6, "arm": -110, "sword": 170, "arm2": 100},
		"ready": {"lean": 6, "crouch": 3, "stance": 9, "arm": 30, "sword": -50, "arm2": 110},
		"run": {"arm": 100, "sword": -70, "arm2": 150},
		"run2": {"arm": 96, "sword": -66, "arm2": 160},
		"windup": {"arm": -120, "sword": -150, "arm2": 60},
		"slash": {"arm": 40, "sword": 60, "arm2": 150},
		"lowwind": {"arm2": 60},
		"slash_up": {"arm2": 140},
		"thrust_wind": {"arm2": 60},
		"thrust": {"arm2": 150},
		"crit_ready": {"lean": -6, "crouch": 1, "stance": 7, "arm": -110, "sword": 170, "arm2": 100},
		"jump": {"arm": -90, "sword": -120, "arm2": 40},
		"dodge": {"arm": 80, "sword": -40, "arm2": 150},
		"hurt": {"arm": 70, "sword": 20, "arm2": 150},
		"fallen": {"arm": 80, "sword": 30, "arm2": 160},
	}


func behind() -> void:
	if p.get("nocoat", false):
		return
	# the coat, hung from the shoulders, flapping behind
	var s := sin(f.t * 2.4) * 0.8
	var u := b(-chest - 0.4, 8.8)
	var v := b(chest - 0.2, 8.8)
	var lo := hip + Vector2(-4.6 - hf * 1.8 + s, 9.6 - hf * 0.6)
	var lo2 := hip + Vector2(1.6 - hf * 0.9 + s * 0.5, 9.8 - hf * 0.3)
	poly([u, v, v.lerp(lo2, 0.5) + fwd * 1.0, lo2, lo.lerp(lo2, 0.5) + Vector2(0, 0.6), lo, u.lerp(lo, 0.5) - fwd * 1.4], "coat")
	dln(u.lerp(v, 0.3), lo.lerp(lo2, 0.3), dk("coat", -0.2), 0.7)
	# the empty rear sleeve
	ribbon([u + fwd * 0.4, u + Vector2(-1.4 - hf * 0.5, 4.0), u + Vector2(-1.8 - hf * 1.0 + s, 8.4)], dk("coat", 0.1), 2.0, 1.8)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# baggy to the ankle, gathered at it
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	var lo := ft + Vector2(0, -1.6)
	poly([hip + Vector2(-2.0, 0), hip + Vector2(2.2, 0), k + Vector2(2.8, 0), lo + Vector2(1.4, 0), lo + Vector2(-1.4, 0), k + Vector2(-2.6, 0)], q)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("shirt")
	dln(b(0.6, 8.6), b(1.0, 5.0), dk("shirt", 0.2), 0.6)
	# the bandage wrap round the belly
	poly([b(-waist - 0.2, 4.6), b(waist + 0.2, 4.6), b(waist + 0.2, 0.4), b(-waist - 0.2, 0.4)], "wrap")
	for i in 3:
		dln(b(-waist, 1.4 + i * 1.2), b(waist, 1.6 + i * 1.2), dk("wrap", 0.2), 0.5)
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.2)


func face() -> void:
	skull()
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.0), "hair", 0.7)  # a scowl
	dln(h(1.6, 2.0), h(5.0, 1.4), "pick", 0.5)  # the toothpick
	# the pompadour: up and out over the brow
	poly([h(-3.4, 1.2), h(-3.6, -2.0), h(-2.0, -4.6), h(1.4, -6.0), h(5.4, -5.4), h(6.6, -4.0), h(4.0, -3.2), h(2.6, -2.0), h(0.4, -1.8), h(-1.6, 1.0)], "hair")
	dln(h(-1.0, -4.0), h(4.8, -4.8), dk("hair", -0.4), 0.6)


func front() -> void:
	if p.get("nocoat", false):
		return
	# the stand collar and the near shoulder of the coat, and its empty sleeve
	poly([b(-1.6, 10.0), b(2.4, 9.8), b(chest + 0.6, 8.6), b(chest + 0.8, 6.0), b(-chest - 0.4, 6.6), b(-chest - 0.4, 8.8)], "coat")
	ddot(b(chest + 0.2, 7.4), 0.6, "gold")
	var s := sin(f.t * 2.4 + 1.0) * 0.6
	var top := b(chest + 0.4, 7.0)
	ribbon([top, top + Vector2(0.6 - hf * 0.4, 4.0), top + Vector2(0.2 - hf * 0.9 + s, 8.4)], "coat", 2.2, 2.0)


## The pipe: a length of grey lead pipe with a joint at the end.
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 12.0
	ln(hand - sw * 2.0, tip, "pipe", 1.8)
	dln(hand - sw * 1.6 + n * 0.5, tip + n * 0.5, dk("pipe", -0.35), 0.5)
	ln(tip - sw * 1.0, tip + sw * 0.6, dk("pipe", 0.25), 2.6)
	f._tip = f._tp(tip + sw * 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("shirt", s), arm_w)
	dot(to, 1.5, dk("skin", s))
