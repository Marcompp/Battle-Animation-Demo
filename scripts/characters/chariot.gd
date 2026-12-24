extends "res://scripts/characters/character.gd"
## A charioteer: standing in a two-wheeled wicker chariot drawn by a bay horse, in a bronze
## helm with a tall red crest, a scale vest and a white kilt, with a long bronze-headed spear.
## Sickle blades stand out from the wheel hubs. "gallop" spins the wheel and runs the horse.

const BOX := Vector2(-5, -9)  ## where the rider stands: the chariot floor
const WHEEL := Vector2(-6, -6.4)
const WR := 6.4
const PULL := 9.0  ## how far ahead of the chariot the horse is


func _init() -> void:
	arm_w = 2.4
	chest = 3.4
	waist = 2.8
	arm2_rest = 110


func poses() -> Dictionary:
	return {
		"idle": {"arm": 50, "sword": -70},
		"ready": {"arm": 10, "sword": -6},
		"crit_ready": {"arm": -60, "sword": -10},
	}


## The rider stands on the chariot floor, feet planted, whatever the pose does with the legs.
func _skeleton() -> void:
	super()
	var crouch := float(p["crouch"])
	ff = Vector2(3.0, 0)
	bf = Vector2(-4.0, 0)
	fk = (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	bk = (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)
	hip += BOX
	sh += BOX
	head += BOX
	hand += BOX
	back += BOX
	ff += BOX
	bf += BOX
	fk += BOX
	bk += BOX


func behind() -> void:
	# the horse, out ahead in the traces, and the pole from the chariot to its yoke
	# (pose key "rear" rears the horse alone, round its hind hooves; the car stays down)
	var b0: Vector2 = f._base
	var r0: float = f._rot
	var v0: Vector2 = f._pivot
	f._base += Vector2(PULL, 0)
	if float(p.get("rear", 0.0)) != 0.0:
		f._pivot = Vector2(-9, -2)
	f._rot = r0 + deg_to_rad(float(p.get("rear", 0.0)))
	f._horse(p, col, mono)
	f._base = b0
	f._rot = r0
	f._pivot = v0
	ln(Vector2(2.0, -11.0), Vector2(PULL + 6.0, -23.0), "wood2", 1.2)
	dln(Vector2(PULL + 3.0, -24.0), Vector2(PULL + 9.0, -22.6), "gold", 1.0)
	# the crest, a red brush blown back
	var s := sin(f.t * 3.0) * 0.5
	poly([h(-2.6, -4.0), h(1.4, -6.6), h(2.6, -5.0), h(-0.6, -3.4)], "crest")
	poly([h(-2.8, -4.0), h(-5.6 - hf * 0.6, -3.4 + s), h(-7.2 - hf * 1.0, -0.4 + s), h(-3.2, -2.6)], "crest")


func torso() -> void:
	trunk("scale")
	for i in 4:
		for k in 3:
			ddot(b(-2.2 + k * 2.0 + (i % 2) * 1.0, 1.6 + i * 1.7), 0.5, dk("scale", 0.25))
	ln(b(-waist, 0.4), b(waist, 0.4), "belt", 1.2)
	poly([b(-waist, 0.2), b(waist, 0.2), hip + Vector2(3.8, 4.6), hip + Vector2(-4.0 - hf * 0.3, 4.8)], "tunic")
	dln(hip + Vector2(-3.8, 4.4), hip + Vector2(3.6, 4.2), "tunic2", 0.6)


func face() -> void:
	skull()
	eye()
	# a short black beard
	poly([h(-0.4, 1.6), h(3.2, 1.6), h(2.6, 3.6), h(0.4, 3.8)], "hair")
	# the helm: a bronze bowl, a cheek guard and a nose guard
	poly([h(-3.4, 0.6), h(-3.2, -2.2), h(-1.4, -3.8), h(1.6, -3.8), h(3.4, -2.0), h(3.8, -0.8), h(-0.6, -0.8), h(-0.6, 2.4), h(-2.6, 2.4)], "helm")
	ln(h(2.8, -1.0), h(3.0, 0.8), "helm", 0.9)
	dln(h(-3.0, -1.6), h(3.4, -1.4), dk("helm", 0.3), 0.6)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("skin", 0.2) if rear else "skin"
	ln(hip, k, q, leg_w)
	ln(k, ft + Vector2(0, -1), q, leg_w - 0.3)
	ln(k.lerp(ft, 0.4), ft + Vector2(0, -1), dk("helm", 0.2) if rear else "helm", leg_w - 0.1)
	foot(k, ft, rear)


func weapon() -> void:
	if p.get("noweapon", false):
		return  # thrown (_javelin): the hands are empty
	var n := Vector2(sw.y, -sw.x)
	var tip := hand + sw * 24.0
	var e := int(p.get("echo", 0))
	if e > 0 and not mono:
		for i in range(1, e + 1):
			var ec: Color = f.pal["blade"]
			ec.a = 0.4 / i
			ln(hand + sw * (24.0 - i * 5.0), tip + sw * (6.0 - i * 5.0), ec, 1.8)
	ln(hand - sw * 9.0, tip, "grip", 1.1)
	poly([tip + n * 1.3, tip + sw * 2.0 + n * 1.0, tip + sw * 6.0, tip + sw * 2.0 - n * 1.0, tip - n * 1.3], "blade")
	dln(tip + sw * 0.6, tip + sw * 5.4, "blade_hi", 0.5)
	dot(hand - sw * 9.0, 0.8, "blade")
	f._tip = f._tp(tip + sw * 6.0)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.18 if rear else 0.0
	ln(from, to, dk("skin", s), arm_w)
	dln(from.lerp(to, 0.75), from.lerp(to, 0.85), dk("helm", s), arm_w + 0.3)
	dot(to, 1.5, dk("skin", 0.1 + s))
	if not rear:
		dot(from, 1.9, "scale")


func front() -> void:
	var gallop: bool = p.get("gallop", false)
	# the car: a wicker side, a bronze rim along the top
	poly([Vector2(-12, -9), Vector2(2.4, -9), Vector2(3.6, -12.4), Vector2(2.8, -18.4), Vector2(0.4, -17.2), Vector2(-7.0, -15.4), Vector2(-12, -14.4)], "wood")
	for i in 5:
		dln(Vector2(-11.0 + i * 3.0, -9.4), Vector2(-9.6 + i * 3.0, -14.4 - i * 0.6), "wood2", 0.6)
	ln(Vector2(-12, -14.4), Vector2(-7.0, -15.4), "gold", 0.9)
	ln(Vector2(-7.0, -15.4), Vector2(0.4, -17.2), "gold", 0.9)
	ln(Vector2(0.4, -17.2), Vector2(2.8, -18.4), "gold", 0.9)
	ln(Vector2(-12.4, -9), Vector2(3.0, -9), "wood2", 1.2)
	# the wheel, turning, and the blade out of its hub
	var ang: float = f.t * 10.0 if gallop else 0.3
	for i in 3:
		var d := Vector2.from_angle(ang + i * PI / 3.0)
		ln(WHEEL - d * (WR - 0.5), WHEEL + d * (WR - 0.5), "wood2", 0.8)
	for i in 14:
		ln(WHEEL + Vector2.from_angle(i * TAU / 14.0) * WR, WHEEL + Vector2.from_angle((i + 1) * TAU / 14.0) * WR, "wood2", 1.3)
	poly([WHEEL + Vector2(-0.6, -0.8), WHEEL + Vector2(-8.0, -2.6), WHEEL + Vector2(-11.2, -1.0), WHEEL + Vector2(-7.4, 0.2), WHEEL + Vector2(-0.6, 0.8)], "blade")
	dln(WHEEL + Vector2(-2.0, -1.0), WHEEL + Vector2(-10.4, -1.2), "blade_hi", 0.5)
	dot(WHEEL, 1.6, "gold")
