extends "res://scripts/characters/character.gd"
## An old sea fisherman: a yellow oilskin coat and sou'wester hat, tall rubber boots, a thick
## grey beard and a pipe, and a long bamboo rod with a reel, its line ending in a red-and-white
## bobber and a big hook. The line is cast like a whip: "lash", "wang", "aim" and "wlen"
## work as for the whip users, and "crack" flashes at the hook.
##
## Pose key "fish" puts a big silver fish in his rear hand, held by the tail.


func _init() -> void:
	arm_w = 2.5
	leg_w = 2.6
	waist = 3.0
	chest = 3.3
	arm2_rest = 100


func poses() -> Dictionary:
	return {
		"idle": {"lean": 6, "crouch": 2, "stance": 5, "arm": 50, "sword": -50, "arm2": 100},
		"ready": {"lean": 10, "crouch": 3, "stance": 7, "arm": 30, "sword": -30, "arm2": 120},
		"windup": {"lean": -10, "arm": -120, "sword": -120, "arm2": 150},
		"slash": {"lean": 22, "arm": 20, "sword": -10, "arm2": 130},
		"lowwind": {"lean": 18, "arm": 110, "sword": 170, "arm2": 150},
		"slash_up": {"lean": -6, "arm": -50, "sword": -70, "arm2": 130},
		"crit_ready": {"lean": -4, "crouch": 1, "stance": 6, "arm": -60, "sword": -70, "arm2": 120},
		"run": {"lean": 22, "arm": 60, "sword": -40, "arm2": 150},
		"run2": {"lean": 21, "arm": 64, "sword": -44, "arm2": 145},
		"dodge": {"lean": -18, "arm": 50, "sword": -50, "arm2": 150},
		"hurt": {"lean": -18, "arm": 70, "sword": -20, "arm2": 150},
		"fallen": {"arm": 90, "sword": 150, "arm2": 160},
	}


func behind() -> void:
	# the back of the sou'wester's brim, long over the neck
	poly([h(-1.6, -1.8), h(-5.2 - hf * 0.2, 0.8), h(-4.4, 2.0), h(-1.6, 0.6)], dk("coat", 0.1))
	# the coat's tail
	poly([b(-waist, 1.0), b(-waist - 1.6 - hf * 0.4, -5.4), b(0.0, -5.4), b(0.0, 0.0)], dk("coat", 0.18))


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var s := 0.2 if rear else 0.0
	ln(hip, k, dk("pants", s), leg_w + 0.2)
	ln(k, ft + Vector2(0, -1), dk("pants", s), leg_w)
	# rubber boots, up to the knee, the tops turned down
	ln(k + (ft - k) * 0.08, ft + Vector2(0, -1), dk("boots", s), leg_w + 0.6)
	dln(k - Vector2(1.6, -0.4), k + Vector2(1.8, 0.4), dk("boots", s - 0.2), 0.8)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("coat")
	poly([b(-0.4, 1.0), b(waist + 0.4, 1.0), b(waist + 1.2 + hf * 0.1, -5.4), b(-0.2, -5.4)], "coat")
	dln(b(1.0, 8.4), b(1.2, -5.2), dk("coat", 0.3), 0.5)
	for i in 3:
		ddot(b(1.8, 6.6 - i * 2.2), 0.4, dk("coat", 0.45))  # toggles
	# a knitted jumper at the throat
	dpoly([b(-1.4, 8.8), b(1.6, 8.8), b(0.4, 7.0)], "tunic")


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	dot(h(0, 0), 3.1, "skin")
	eye()
	dln(h(0.8, -1.4), h(2.6, -1.2), "hair", 0.6)
	dot(h(3.0, 0.6), 0.8, dk("skin", 0.1))  # a big red nose
	# the beard, full and grey
	poly([h(-1.6, 0.6), h(0.6, 1.0), h(3.2, 1.4), h(3.4, 3.0), h(1.8, 4.4), h(-0.6, 3.6), h(-1.8, 2.0)], "hair")
	dln(h(0.4, 2.0), h(0.8, 3.6), dk("hair", 0.2), 0.4)
	# the pipe
	ln(h(2.8, 2.2), h(5.0, 2.6), "grip", 0.6)
	dot(h(5.2, 2.0), 0.8, "grip")
	if not mono:
		var k := fmod(f.t * 0.7, 1.0)
		ddot(h(5.4 - k * 1.2, 0.6 - k * 4.0), 0.4 + k * 0.6, Color(0.9, 0.9, 0.9, 0.6 * (1.0 - k)))
	# the sou'wester, its brim turned down all round
	poly([h(-3.2, -0.8), h(-2.6, -3.4), h(0.0, -4.4), h(2.4, -3.8), h(3.2, -1.8)], "coat")
	poly([h(-3.4, -1.2), h(3.4, -2.0), h(4.6, -1.0), h(-2.6, -0.2)], dk("coat", 0.12))
	dln(h(-2.8, -1.6), h(3.0, -2.2), dk("coat", 0.3), 0.5)


## The rod, bending under its own weight, a reel near the grip; then the line off its tip
## (hanging with the bobber and hook, or cast like a whip).
func weapon() -> void:
	var n := Vector2(sw.y, -sw.x)
	var mid := hand + sw * 7.0 + Vector2(0, 0.6)
	var tipp := hand + sw * 13.0 + Vector2(0, 1.8)
	ln(hand - sw * 2.4, hand + sw * 1.4, "grip", 1.3)
	ln(hand + sw * 1.4, mid, "rod", 0.9)
	ln(mid, tipp, "rod", 0.6)
	dot(hand + sw * 0.4 - n * 1.2, 1.0, "steel")  # the reel
	ddot(hand + sw * 0.4 - n * 1.2, 0.4, dk("steel", 0.4))
	var pts: Array = []
	var lash := clampf(float(p.get("lash", 0.0)), 0.0, 1.0)
	if lash < 0.12:
		var s := sin(f.t * 2.0) * 0.4
		pts = [tipp, tipp + Vector2(0.2, 2.4), tipp + Vector2(0.1 - hf * 0.2, 5.0 + s)]
	else:
		var wd := Vector2.from_angle(deg_to_rad(float(p.get("wang", 0.0))))
		if p.has("aim"):
			wd = (Vector2(p["aim"]) - tipp).normalized()
		var hd := sw.slerp(wd, 0.8) if lash > 0.5 else sw
		var length := lerpf(6.0, float(p.get("wlen", 30.0)), lash)
		if p.has("aim"):
			length = lerpf(6.0, (Vector2(p["aim"]) - tipp).length(), lash)
		pts = f._whip_pts(tipp, hd, wd, length, lash, (1.0 - lash) * 3.2)
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "line", 0.6)
	var q: Vector2 = pts[pts.size() - 1]
	# the bobber a little up the line, and the hook at the end
	var bq: Vector2 = pts[maxi(0, pts.size() - 3)]
	dot(bq, 0.8, "band")
	ddot(bq + Vector2(0, -0.4), 0.45, Color(1, 1, 1))
	ln(q, q + Vector2(0, 1.6), "steel", 0.6)
	ln(q + Vector2(0, 1.6), q + Vector2(1.2, 1.2), "steel", 0.6)
	ln(q + Vector2(1.2, 1.2), q + Vector2(1.2, 0.4), "steel", 0.5)
	if p.get("crack", false) and not mono:
		f._star(f._tp(q), 4.0, Color(1.0, 1.0, 0.9, col.a))
	f._tip = f._tp(q)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	var s := 0.15 if rear else 0.0
	ln(from, to, dk("coat", s), arm_w)
	dot(to, 1.4, dk("skin", s))
	if rear and p.get("fish", false):
		fish(to, (to - from).normalized())


## A big silver fish hanging from the fist at q by its tail, its body along d.
func fish(q: Vector2, d: Vector2) -> void:
	var n := d.orthogonal()
	var head_ := q + d * 11.0
	poly([q + n * 1.6 + d * -0.8, q - n * 1.6 + d * -0.8, q + d * 1.2], "scale")  # the tail fin
	poly([q + d * 1.0, q + d * 4.0 + n * 2.2, q + d * 8.0 + n * 2.4, head_ + n * 0.6, head_ - n * 0.6, q + d * 8.0 - n * 2.2, q + d * 4.0 - n * 1.8], "scale")
	dpoly([q + d * 4.0 - n * 1.6, q + d * 8.0 - n * 2.0, head_ - n * 0.4, q + d * 8.0 - n * 0.4], dk("scale", -0.25))
	dln(q + d * 5.0 + n * 2.0, q + d * 7.0 + n * 3.4, dk("scale", 0.25), 0.6)  # the dorsal fin
	ddot(head_ - d * 1.6 + n * 0.6, 0.45, Color(0.05, 0.05, 0.05))
	dln(head_ - d * 3.0 + n * 1.6, head_ - d * 3.4 - n * 1.4, dk("scale", 0.3), 0.4)  # the gill
