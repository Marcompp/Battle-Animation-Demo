extends "res://scripts/characters/lion.gd"
## A manticore: a lion's body and mane in red, leathery bat wings folded up off the back,
## and a scorpion's segmented tail that arches over it to a black stinger.
##
## Pose keys besides the beast's: "sting" (0 to 1) swings the tail over the head to stab
## forward; "spread" (0 to 1) opens the wings.


func _init() -> void:
	super()
	shadow = 17.0
	tall = 12.0


func beast_poses() -> Dictionary:
	return {
		"windup": {"sting": 0.3, "spread": 0.6}, "thrust_wind": {"sting": 0.2},
		"thrust": {"sting": 1.0}, "crit_ready": {"spread": 1.0, "sting": 0.3, "rise": 0.5, "toss": 0.9},
		"run": {"spread": 0.4}, "run2": {"spread": 0.5}, "jump": {"spread": 1.0}, "plunge": {"spread": 0.8},
		"dodge": {"spread": 0.7},
	}


## The wings, up off the shoulders behind the body.
func behind() -> void:
	var s := clampf(float(p.get("spread", 0.15)), 0.0, 1.0) * (1.0 - down)
	var beat := sin(f.t * 9.0) * 0.12 * s
	for rear in [true, false]:
		var root := Vector2(-1.0 if rear else 1.0, cy - bodyh + 0.6)
		var a := deg_to_rad(lerpf(-100.0, -140.0, s)) + beat + (0.15 if rear else 0.0)
		var L := 9.0 + s * 6.0
		var wrist := root + Vector2.from_angle(a) * L * 0.55
		var tip := wrist + Vector2.from_angle(a - 0.5 + s * 0.3) * L * 0.6
		var k: Variant = dk("membrane", 0.25) if rear else "membrane"
		var back_ := root + Vector2(-6.0 - s * 4.0, 1.0)
		poly([root, wrist, tip, tip.lerp(back_, 0.4) + Vector2(1.0, 1.5), back_], k)
		ln(root, wrist, dk("fur2", 0.2) if rear else "fur2", 1.0)
		ln(wrist, tip, dk("fur2", 0.2) if rear else "fur2", 0.7)
		dln(wrist, tip.lerp(back_, 0.45), "fur2", 0.5)


## The scorpion tail: segments arching up over the back, the sting at the end.
func tail() -> void:
	var s := clampf(float(p.get("sting", 0.0)), 0.0, 1.0)
	var r0 := Vector2(-blen + 0.5, cy - bodyh * 0.5)
	var rest := [Vector2(0, 0), Vector2(-3.0, -3.4), Vector2(-4.0, -8.0), Vector2(-2.4, -12.4), Vector2(1.6, -14.6), Vector2(5.6, -14.0), Vector2(7.8, -11.0)]
	var stab := [Vector2(0, 0), Vector2(-2.0, -5.0), Vector2(0.0, -11.0), Vector2(5.0, -15.4), Vector2(11.0, -16.0), Vector2(16.0, -13.0), Vector2(19.0, -8.6)]
	var pts: Array = []
	for i in 7:
		pts.append(r0 + (rest[i] as Vector2).lerp(stab[i], s) + Vector2(sin(f.t * 2.0 + i * 0.5) * 0.12 * i, 0))
	for i in pts.size() - 1:
		ln(pts[i], pts[i + 1], "fur2" if i % 2 == 0 else "fur", 2.2 - i * 0.15)
	var tip: Vector2 = pts[6]
	var v: Vector2 = (tip - pts[5]).normalized()
	poly([tip + v.orthogonal() * 1.4, tip + v * 3.8 + v.orthogonal() * -1.0, tip - v.orthogonal() * 1.2], "stinger")
	if s > 0.5:
		f._tip = tp(tip + v * 3.8)
	sting_pt = tip + v * 3.8


var sting_pt := Vector2.ZERO  ## where the stinger's point was last drawn


func head_() -> void:
	super()
	if float(p.get("sting", 0.0)) > 0.5:
		f._tip = tp(sting_pt)
