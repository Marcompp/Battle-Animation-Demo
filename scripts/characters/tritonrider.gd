extends "res://scripts/characters/triton.gd"
## A triton fish rider: the triton's fish head and fins, astride a giant piranha that swims
## through the air. The piranha does the biting: a deep silver body with a red belly, a
## jutting underbite full of triangle teeth ("maw" opens it), and a black-edged tail. He
## rides with a hand on its dorsal fin and the other raised, egging it on.


func _init() -> void:
	super()
	mount = "fish"
	saddle = Vector2(-3, -30)
	arm2_rest = 70


func poses() -> Dictionary:
	return {
		"idle": {"arm": -30},
		"ready": {"arm": -50, "maw": 0.15},
		"run": {"arm": -60}, "run2": {"arm": -60},
		"windup": {"arm": -90, "maw": 0.9, "lean": -6},
		"slash": {"arm": 10, "maw": 0.0, "lunge": 5, "lean": 16},
		"lowwind": {"maw": 0.8},
		"slash_up": {"maw": 0.0, "lunge": 4},
		"thrust_wind": {"maw": 0.7},
		"thrust": {"maw": 0.0, "lunge": 6},
		"charge": {"arm": -70, "maw": 0.6},
		"crit_ready": {"arm": -100, "maw": 1.0},
		"hurt": {"arm": 120, "maw": 0.4, "lunge": -3},
		"dodge": {"lunge": -6},
	}


## He keeps his seat however the fish twists; only his free arm follows the pose.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	var hurt := float(q.get("lean", 0.0)) < -10.0
	r["lean"] = -10.0 if hurt else clampf(float(q.get("lean", 0.0)), -6.0, 14.0)
	r["crouch"] = 2.0
	return r


func seat() -> void:
	var knee := hip + Vector2(4.4, 1.6)
	var ft := hip + Vector2(3.0, 7.0)
	ln(hip, knee, "skin", leg_w)
	ln(knee, ft, "skin", leg_w - 0.4)
	foot(knee, ft, false)
	var s := sin(f.t * 3.0) * 0.4
	for i in 3:
		var x := -waist + 0.6 + i * 2.0
		ln(b(x, 0.4), b(x - 0.4 - hf * 0.15, -3.2 + s * (i % 2)), "kelp" if i % 2 == 0 else dk("kelp", 0.2), 1.3)


func weapon() -> void:
	# no harpoon: the free hand is open, claws spread
	var d := (hand - sh).normalized()
	for k in 3:
		dln(hand, hand + d.rotated(deg_to_rad(-30.0 + k * 30.0)) * 2.0, "fin", 0.5)


## The piranha, swimming in the air under him.
func mount_body() -> void:
	var swim: bool = p.get("gallop", false)
	var flap := sin(f.t * (14.0 if swim else 4.0))
	var maw := clampf(float(p.get("maw", 0.0)), 0.0, 1.0)
	f._base.x += float(p.get("lunge", 0.0))
	# tail and far fins
	poly([Vector2(-13, -20), Vector2(-21, -28 + flap * 2.0), Vector2(-19.5, -20), Vector2(-21, -12 + flap * 2.0)], "fin")
	dln(Vector2(-20.4, -27 + flap * 2.0), Vector2(-19.2, -20), dk("fin", -0.3), 0.5)
	poly([Vector2(2, -13), Vector2(-1, -8 + flap), Vector2(4, -12.5)], dk("fin", 0.25))
	# the deep body: high arched back, heavy jowl
	poly([Vector2(-14, -20), Vector2(-9, -26), Vector2(-1, -29), Vector2(7, -28.5), Vector2(12, -26), Vector2(15, -22.5),
		Vector2(15.5, -20), Vector2(12, -15), Vector2(5, -12.5), Vector2(-4, -12.5), Vector2(-11, -15.5)], "horse")
	# the red belly up to the jaw
	poly([Vector2(-10, -15.5), Vector2(-3, -13), Vector2(5, -13), Vector2(12, -15.5), Vector2(13, -18.5), Vector2(4, -17), Vector2(-5, -17.5)], "redbelly")
	# glinting scales
	for i in 9:
		var row := floorf(i / 5.0)
		var q := Vector2(-9.0 + (i % 5) * 4.0 + row * 2.0, -24.0 + row * 3.4)
		ddot(q, 0.4, dk("horse", -0.25))
	dln(Vector2(-12, -19.5), Vector2(9, -20), dk("horse", 0.25), 0.5)
	# dorsal fin, which he holds
	poly([Vector2(-6, -27.5), Vector2(-3, -33 + flap * 0.4), Vector2(1, -29)], "fin")
	# the head: the upper jaw, and the underbite dropping open with its row of teeth
	var hinge := Vector2(11.5, -19.0)
	var jd := Vector2(1, -0.05).rotated(maw * 1.05)
	var jn := Vector2(-jd.y, jd.x)
	if maw > 0.1:
		dpoly([hinge, Vector2(16.5, -21.5), hinge + jd * 6.0 + jn * 1.0], Color(0.45, 0.06, 0.08))
		for i in 3:
			var tp := Vector2(13.0 + i * 1.3, -21.0 - i * 0.15)
			dpoly([tp, tp + Vector2(1.0, 0), tp + Vector2(0.5, 1.2)], "tooth")
	poly([hinge, hinge + jd * 6.4 + jn * 0.4, hinge + jd * 6.0 + jn * 2.6, hinge + jn * 3.4 - jd * 1.0], "redbelly")
	for i in 4:
		var tq := hinge + jd * (1.6 + i * 1.3) - jn * 0.2
		dpoly([tq, tq + jd * 1.0, tq + jd * 0.5 - jn * 1.4], "tooth")
	poly([Vector2(10, -22.5), Vector2(16.5, -22.0), Vector2(16.5, -20.6), Vector2(11, -19.6)], "horse")
	# a mean little eye, and gill lines
	ddot(Vector2(11.4, -24.4), 1.1, "iris")
	ddot(Vector2(11.6, -24.4), 0.5, "eye")
	dln(Vector2(12.0, -25.8), Vector2(10.2, -25.4), dk("horse", 0.5), 0.6)
	dln(Vector2(7.4, -25.0), Vector2(8.6, -16.0), dk("horse", 0.35), 0.6)
	dln(Vector2(6.0, -24.0), Vector2(7.0, -17.0), dk("horse", 0.25), 0.5)
	# near pectoral fin
	poly([Vector2(5, -18), Vector2(-1, -16 + flap * 1.4), Vector2(0, -14 + flap * 1.2), Vector2(5.5, -16.5)], "fin")
	f._tip = f._tp(hinge + jd * 6.4)
