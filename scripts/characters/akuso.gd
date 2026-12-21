extends "res://scripts/characters/character.gd"
## An akuso, one of the warrior monks who went bad: red lacquered armour, a straw cone hat,
## a kabuki villain's face, and seven weapons stood up on his back besides the naginata in
## his hands. "tools" is how many are still there. "arms" (0 to 1) opens six more arms
## behind him, a weapon in each: "swing" (0 to 1) brings them all down, "strike" (an index)
## only the one.

## Each weapon as strokes along x from the hand: from, to, palette key, width.
const TOOLS := [
	[[Vector2(-3, 0), Vector2(11, 0), "grip", 1.3], [Vector2(11, -3.4), Vector2(11, 3.4), "wood", 3.6]],  # mallet
	[[Vector2(-3, 0), Vector2(10, 0), "grip", 1.2], [Vector2(10, 0), Vector2(12, 3), "blade", 1.6], [Vector2(12, 3), Vector2(10, 7), "blade", 1.2]],  # sickle
	[[Vector2(-3, 0), Vector2(13, 0), "grip", 1.2], [Vector2(9, 2), Vector2(13, 2), "blade", 3.6]],  # axe
	[[Vector2(-3, 0), Vector2(3, 0), "grip", 1.3], [Vector2(3, 1), Vector2(14, 1), "blade", 2.8]],  # saw
	[[Vector2(-3, 0), Vector2(11, 0), "grip", 1.2], [Vector2(11, -3), Vector2(11, 3), "blade", 1.2], [Vector2(11, -3), Vector2(15, -3), "blade", 1.1], [Vector2(11, 0), Vector2(15, 0), "blade", 1.1], [Vector2(11, 3), Vector2(15, 3), "blade", 1.1]],  # rake
	[[Vector2(-3, 0), Vector2(15, 0), "iron", 2.2], [Vector2(8, 0), Vector2(14, 0), "gold", 1.0]],  # iron staff
	[[Vector2(-3, 0), Vector2(2, 0), "grip", 1.3], [Vector2(2, 0), Vector2(16, 0), "blade", 1.6]],  # sword
]


func _init() -> void:
	arm_w = 3.1
	leg_w = 3.4
	waist = 3.4
	chest = 4.3


func poses() -> Dictionary:
	return {
		"idle": {"lean": 0, "crouch": 2, "stance": 8, "arm": 22, "sword": -80, "arm2": 120},
		"ready": {"lean": 8, "crouch": 4, "stance": 11, "arm": 60, "sword": -28},
		"run": {"arm": 110, "sword": -30},
		"run2": {"arm": 106, "sword": -28},
		"windup": {"arm": -100, "sword": -150},
		"slash": {"arm": 30, "sword": 26},
		"lowwind": {"arm": 110, "sword": 158},
		"slash_up": {"arm": -36, "sword": -56},
		"thrust_wind": {"arm": 120, "sword": -4},
		"thrust": {"arm": 14, "sword": -2},
		"crit_ready": {"lean": -4, "crouch": 3, "stance": 11, "arm": -8, "sword": -70, "arm2": 150},
		"jump": {"arm": -90, "sword": -130},
		"hurt": {"arm": 70, "sword": -30},
		"fallen": {"arm": 60, "sword": -4},
	}


func _skeleton() -> void:
	super()
	both_hands(-9.0, 7.0)


## Weapon number i, held at u and pointing along d.
func tool(i: int, u: Vector2, d: Vector2) -> void:
	var n := Vector2(-d.y, d.x)
	for s: Array in TOOLS[i]:  # an outline, or the blades run together
		dln(u + d * (s[0].x - 0.6) + n * s[0].y, u + d * (s[1].x + 0.6) + n * s[1].y, Color(0.07, 0.04, 0.1), s[3] + 1.4)
	for s: Array in TOOLS[i]:
		ln(u + d * s[0].x + n * s[0].y, u + d * s[1].x + n * s[1].y, s[2], s[3])


func behind() -> void:
	for i in int(p.get("tools", 7)):
		var d := (up * 1.0).rotated(deg_to_rad(-112.0 + i * 17.0))
		tool(i, b(-2.6, 4.2) + d * 1.5, d)
	var open := float(p.get("arms", 0.0))
	if open > 0.0:
		for i in 6:
			var k := float(p.get("swing", 0.0))
			if int(p.get("strike", -1)) == i:
				k = 1.0
			var rest := lerpf(-90.0, -196.0 + i * 33.0, open)
			var d := Vector2.from_angle(deg_to_rad(lerpf(rest, -34.0 + i * 13.0, k)))
			var s := b(-1.0 + (i % 2) * 1.4, 6.8)
			var e := s + d * 8.5 * open
			ln(s, e, dk("red", 0.25), 2.8)
			ln(s + d * 4.5 * open, e, dk("skin", 0.12), 2.1)
			dot(e, 1.6, "skin")
			tool(i, e, d)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# baggy to the knee, bound below it
	var q: Variant = dk("pants", 0.2) if rear else "pants"
	ln(hip, k, q, leg_w + 1.0)
	dot(k, 2.5, q)
	ln(k, ft + Vector2(0, -1), dk("wrap", 0.2) if rear else "wrap", 2.3)
	foot(k, ft, rear)


func torso() -> void:
	trunk("red")
	for i in 3:
		dln(b(-3.6, 5.8 - i * 1.9), b(3.9, 5.6 - i * 1.9), "red2", 0.8)
		dln(b(-3.6, 5.2 - i * 1.9), b(3.8, 5.0 - i * 1.9), "gold", 0.4)
	# the skirt plates
	for i in 3:
		var x := -3.4 + i * 2.5
		poly([b(x, 0.8), b(x + 2.3, 0.8), hip + Vector2(x * 1.3 + 2.8 - hf * 0.1, 4.8), hip + Vector2(x * 1.3 - 0.4 - hf * 0.2, 4.8)], "red" if i != 1 else "red2")
		dln(hip + Vector2(x * 1.3 - 0.2, 4.2), hip + Vector2(x * 1.3 + 2.4, 4.2), "gold", 0.6)
	ln(b(-3.6, 0.9), b(3.7, 0.9), "wrap", 1.5)
	# beads as big as plums
	for i in 5:
		ddot(b(-2.6 + i * 1.4, 7.8 - sin(i / 4.0 * PI) * 2.2), 0.95, "bead")


func face() -> void:
	skull()
	poly([h(-3.4, 0.0), h(-3.2, -2.6), h(0.0, -2.6), h(-0.8, 1.6), h(-1.6, 4.0), h(-3.8, 3.4)], "wrap")
	# the paint, and a beard like a brush
	dln(h(0.6, -1.9), h(3.0, -1.0), "paint", 0.9)
	dln(h(0.2, 0.7), h(1.6, 1.6), "paint", 0.9)
	dln(h(1.7, -0.5), h(1.7, 0.5), "eye", 0.9)
	poly([h(-0.4, 1.9), h(2.0, 2.0), h(3.4, 1.6), h(4.4, 3.4), h(3.0, 3.6), h(2.8, 5.2), h(1.4, 4.2), h(0.2, 4.8)], "hair")
	poly([h(-8.4, -0.5), h(-0.4, -9.2), h(0.8, -9.2), h(8.6, -1.5), h(6.0, -0.9), h(0.0, -1.8), h(-6.0, 0.1)], "hat")
	for x: float in [-4.6, -0.4, 4.4]:
		dln(h(0.2, -8.6), h(x, -1.8 + absf(x) * 0.16), "hat2", 0.7)
	dln(h(-7.8, -0.5), h(0.0, -2.2), "hat2", 0.8)
	dln(h(0.0, -2.2), h(8.0, -1.4), "hat2", 0.8)


func weapon() -> void:
	if p.get("noweapon", false):
		return
	var u := hand + sw * 10.0
	ln(hand - sw * 12.0, u, "grip", 1.5)
	ln(u - sw * 1.4, u + sw * 0.4, "gold", 2.2)
	f._tip = f._tp(blade(u, sw, 10.0, 2.3, 2.6))


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var q: Variant = dk("red", 0.25) if rear else "red"
	ln(from, to, "red2", arm_w)
	ln(from.lerp(to, 0.55), to, dk("iron", 0.1), 2.5)
	dot(to, 1.8, dk("skin", 0.15) if rear else "skin")
	# the shoulder plate, hanging square
	var o := -0.6 if rear else 0.4
	poly([from + Vector2(-2.6 + o, -1.6), from + Vector2(2.4 + o, -1.6), from + Vector2(2.9 + o, 3.8), from + Vector2(-3.1 + o, 3.8)], q)
	for i in 2:
		dln(from + Vector2(-2.7 + o, 0.6 + i * 1.7), from + Vector2(2.5 + o, 0.6 + i * 1.7), "gold", 0.5)
