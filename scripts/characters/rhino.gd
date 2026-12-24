extends "res://scripts/characters/beast.gd"
## A rhino: a massive grey body in folds of thick hide, short pillar legs, a long head
## held low with two horns on the snout, the front one great and curved.


func _init() -> void:
	blen = 12.0
	bodyh = 7.5
	legh = 7.0
	legw = 4.0
	gait = 11.0
	hoff = Vector2(1.5, 3.0)
	turn = 0.8
	shadow = 18.0
	tall = 12.0
	hefty = true
	hsc = 1.15
	neckw = 1.2
	K = 1.25


func beast_poses() -> Dictionary:
	return {"windup": {"rise": 0.25, "toss": 0.4, "maw": 0.0}, "slash": {"maw": 0.0, "dip": 0.7}, "thrust": {"maw": 0.0, "dip": 0.6},
		"crit_ready": {"rise": 0.3, "toss": 0.5, "maw": 0.3}}


func paw(ft: Vector2, rear: bool) -> void:
	var k: Variant = dk("paw", 0.25) if rear else "paw"
	poly([ft + Vector2(-2.0, -1.8), ft + Vector2(2.0, -1.8), ft + Vector2(2.4, 0.0), ft + Vector2(-2.2, 0.0)], k)
	for x in [-0.8, 0.8]:
		dln(ft + Vector2(x, -1.2), ft + Vector2(x, 0.0), dk("paw", 0.4), 0.4)


func body() -> void:
	poly([Vector2(-blen, cy + 1.0), Vector2(-blen + 2.0, cy - bodyh + 1.0), Vector2(-3.0, cy - bodyh), Vector2(4.0, cy - bodyh - 0.5), Vector2(blen, cy - 2.0),
		Vector2(blen + 0.5, cy + 3.0), Vector2(blen - 3.0, cy + bodyh), Vector2(-blen + 2.0, cy + bodyh), Vector2(-blen - 0.5, cy + 3.0)], "fur")
	# the folds of the hide: over the shoulder and before the haunch
	ribbon([Vector2(4.6, cy - bodyh + 1.0), Vector2(3.4, cy - 1.0), Vector2(4.2, cy + 3.0)], "fur2", 0.7, 0.4)
	ribbon([Vector2(-5.0, cy - bodyh + 1.6), Vector2(-6.2, cy), Vector2(-5.4, cy + 2.6)], "fur2", 0.7, 0.4)
	dln(Vector2(-blen + 3.0, cy + bodyh - 1.2), Vector2(blen - 3.0, cy + bodyh - 0.8), dk("fur", -0.1), 0.6)
	poly([Vector2(0.0, cy - bodyh - 0.2), Vector2(5.0, cy - bodyh - 0.6), Vector2(3.0, cy - bodyh + 1.6)], "fur2")


func tail() -> void:
	var r0 := Vector2(-blen + 0.2, cy - 1.0)
	ribbon([r0, r0 + Vector2(-1.4, 3.0), r0 + Vector2(-1.2, 5.0 + sin(f.t * 3.0) * 0.4)], "fur2", 1.0, 0.6)


func head_() -> void:
	# a long wedge of a head, low, the ear up behind
	poly([R(hc + Vector2(-0.6, -3.6)), R(hc + Vector2(-1.4, -6.0)), R(hc + Vector2(0.8, -3.6))], "fur2")
	poly([R(hc + Vector2(-3.0, -3.0)), R(hc + Vector2(2.0, -3.4)), R(hc + Vector2(7.6, -0.6)), R(hc + Vector2(8.0, 1.8)), R(hc + Vector2(6.0, 2.6)), R(hc + Vector2(-2.6, 2.6))], "fur")
	jaw(hc + Vector2(2.0, 2.4), 5.0)
	# the horns: a great curved one on the nose, a short one behind it
	poly([R(hc + Vector2(5.6, -0.8)), R(hc + Vector2(8.0, -0.6)), R(hc + Vector2(8.6, -6.6)), R(hc + Vector2(7.4, -3.6))], "horn")
	poly([R(hc + Vector2(2.6, -2.8)), R(hc + Vector2(4.6, -2.0)), R(hc + Vector2(3.8, -5.0))], "horn")
	dln(R(hc + Vector2(7.2, -1.0)), R(hc + Vector2(8.2, -5.4)), dk("horn", -0.3), 0.5)
	eye_at(hc + Vector2(1.6, -0.6), 0.6)
	dln(R(hc + Vector2(6.8, 1.0)), R(hc + Vector2(7.6, 0.8)), "fur2", 0.5)
	f._tip = tp(R(hc + Vector2(8.6, -6.6)))
