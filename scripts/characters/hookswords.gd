extends "res://scripts/characters/character.gd"
## A hook sword fighter: shaved head and a short queue, a black beard, an orange vest
## and a long red sash. A tiger hook in each hand: a straight blade that curls over at the
## tip, with a crescent moon for a guard. "sword2" aims the rear one; "noweapon" leaves
## the front hand empty, "noweapon2" the rear one.


func _init() -> void:
	arm_w = 2.8
	leg_w = 3.0
	waist = 2.8
	chest = 3.7
	arm2_rest = 150


func poses() -> Dictionary:
	return {
		"idle": {"lean": 2, "crouch": 2, "stance": 7, "arm": 40, "arm2": 130, "sword": -58, "sword2": 150},
		"ready": {"lean": 8, "crouch": 4, "stance": 10, "arm": 20, "arm2": -150, "sword": -30, "sword2": -40},
		"run": {"arm": 100, "sword": 165, "arm2": 140, "sword2": 175},
		"run2": {"arm": 95, "sword": 170, "arm2": 145, "sword2": 180},
		"windup": {"lean": -8, "crouch": 3, "stance": 9, "arm": -120, "arm2": -150, "sword": -130, "sword2": -150},
		"slash": {"lean": 26, "arm": 34, "arm2": 10, "sword": 40, "sword2": -10},
		"lowwind": {"arm": 110, "arm2": 130, "sword": 140, "sword2": 160},
		"slash_up": {"lean": -4, "arm": -40, "arm2": 20, "sword": -58, "sword2": -30},
		"thrust": {"arm": 0, "arm2": 8, "sword": -2, "sword2": 6},
		"crit_ready": {"lean": 0, "crouch": 4, "stance": 10, "arm": -24, "arm2": -148, "sword": -66, "sword2": -110},
		"jump": {"arm": -40, "sword": -70, "arm2": -140, "sword2": -100},
		"hurt": {"arm": 60, "sword": 20, "arm2": 150, "sword2": 130},
		"fallen": {"arm": 70, "sword": 4, "arm2": 160, "sword2": 170},
	}


func behind() -> void:
	var s := sin(f.t * 2.6) * 0.6
	var r := h(-2.8, -1.0)
	ribbon([r, r + Vector2(-2.0 - hf * 0.7, 2.0), r + Vector2(-2.4 - hf * 1.4 + s, 6.0 - hf * 0.6)], "hair", 1.5, 1.0)
	ln(r + Vector2(-2.4 - hf * 1.4 + s, 6.0 - hf * 0.6), r + Vector2(-2.6 - hf * 1.6 + s, 7.2 - hf * 0.6), "band", 1.4)
	if not p.get("noweapon2", false):
		tiger_hook(back, Vector2.from_angle(deg_to_rad(float(p.get("sword2", 170.0)))))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	super(k, ft, rear)
	ln(k.lerp(ft, 0.4), ft + Vector2(0, -1.4), dk("wrap", 0.2) if rear else "wrap", leg_w - 0.4)


func torso() -> void:
	trunk("skin")
	poly([b(-chest, 7.4), b(-chest + 1.0, 8.7), b(0.6, 8.7), b(0.2, 4.0), b(0.8, 0.0), b(-waist, 0.0)], "tunic")
	poly([b(2.2, 8.7), b(chest, 7.2), b(waist, 0.0), b(1.9, 0.0), b(2.0, 4.0)], "tunic")
	dln(b(0.6, 8.6), b(0.2, 4.0), "gold", 0.7)
	dln(b(0.2, 4.0), b(0.8, 0.0), "gold", 0.7)
	ln(b(-2.9, 0.6), b(2.9, 0.6), "band", 2.2)
	var s := sin(f.t * 3.2) * 0.5
	ribbon([b(-1.6, 0.2), hip + Vector2(-3.6 - hf * 0.8, 3.6), hip + Vector2(-4.6 - hf * 1.7 + s, 7.4 - hf * 0.6)], "band", 1.8, 1.2)


func face() -> void:
	skull()
	poly([h(-3.2, 0.8), h(-3.4, -1.2), h(-2.4, -2.4), h(-1.6, -1.2), h(-2.0, 0.8)], "hair")
	poly([h(-0.6, 1.4), h(1.2, 1.5), h(3.2, 1.2), h(3.0, 3.2), h(1.4, 4.4), h(0.0, 3.0)], "hair")
	dln(h(1.6, 2.1), h(2.8, 2.0), dk("skin", 0.25), 0.6)
	eye()
	dln(h(0.8, -1.6), h(2.8, -1.1), "hair", 0.9)


## A hook sword held at u, pointing along d. Returns the end of the hook.
func tiger_hook(u: Vector2, d: Vector2) -> Vector2:
	var n := Vector2(-d.y, d.x)  # the edge side
	var top := u + d * 12.0
	ln(u - d * 3.6, u + d * 1.0, "grip", 1.4)
	poly([u - d * 3.2 + n * 0.8, u - d * 3.2 - n * 0.8, u - d * 5.6], "blade")
	ln(u + d * 1.0, top, "blade", 1.5)
	ln(top, top + d * 1.9 + n * 1.1, "blade", 1.5)
	ln(top + d * 1.9 + n * 1.1, top + d * 1.4 + n * 3.2, "blade", 1.4)
	ln(top + d * 1.4 + n * 3.2, top - d * 0.9 + n * 3.8, "blade", 1.0)
	# the moon over the knuckles
	ln(u - d * 2.6 + n * 3.8, u - d * 1.2 + n * 2.6, "blade", 1.0)
	ln(u - d * 1.2 + n * 2.6, u + d * 1.2 + n * 2.6, "blade", 1.6)
	ln(u + d * 1.2 + n * 2.6, u + d * 2.6 + n * 3.8, "blade", 1.0)
	dln(u + d * 1.4 + n * 0.5, top + n * 0.5, "blade_hi", 0.6)
	return top + d * 1.8 + n * 1.4


func weapon() -> void:
	if p.get("noweapon", false):
		f._tip = f._tp(hand)
		return
	f._tip = f._tp(tiger_hook(hand, sw))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.15) if rear else "skin"
	ln(from, to, q, arm_w)
	ln(from.lerp(to, 0.6), from.lerp(to, 0.9), dk("wrap", 0.2) if rear else "wrap", 2.7)
	dot(to, 1.6, q)
