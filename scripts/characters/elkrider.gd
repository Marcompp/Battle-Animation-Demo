extends "res://scripts/characters/character.gd"
## An elk rider: a wood elf, slight and short, with a long auburn braid and blue knotwork
## tattooed up her arms and across one cheek, in a moss-green jerkin and a short hooded
## cape. The elk does the fighting with its great antlers; she keeps her seat, one hand
## in its mane and the other on the reins.


func _init() -> void:
	mount = "reindeer"
	saddle = Vector2(-1, -26)
	arm_w = 2.1
	chest = 2.9
	waist = 2.5
	arm_len = 5.6


## She rides steady whatever the elk is doing: the shared pose names move the elk (its
## "gore", "toss" and "rear"), and only lean her a little with it.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	var hurt := float(q.get("lean", 0.0)) < -10.0
	r["lean"] = -8.0 if hurt else 6.0 + float(q.get("gore", 0.0)) * 8.0 - float(q.get("toss", 0.0)) * 6.0
	r["crouch"] = 2.0
	r["arm"] = 28.0 + float(q.get("gore", 0.0)) * 14.0
	r["arm2"] = 50.0
	r["sword"] = 0.0
	r["nod"] = float(q.get("gore", 0.0)) * 8.0
	return r


func behind() -> void:
	# the braid, and the cape's tail
	var s := sin(f.t * 3.0) * 0.6
	ribbon([h(-2.6, 1.0), h(-4.0 - hf * 0.3, 4.4 + s), h(-5.0 - hf * 0.6, 8.0 - s), h(-5.4 - hf * 0.8, 10.6)], "hair", 1.6, 0.9)
	poly([b(-chest, 8.2), b(-chest + 1.4, 8.8), b(-chest - 2.0 - hf * 0.6, 1.0 + s), b(-chest - 4.0 - hf, 3.0)], "cape")


func seat() -> void:
	var knee := hip + Vector2(4.2, 1.6)
	var ft := hip + Vector2(3.4, 7.2)
	ln(hip, knee, "pants", leg_w - 0.3)
	ln(knee, ft, "pants", leg_w - 0.5)
	shoe(knee, ft + Vector2(0, 1), false, "boots")
	dln(knee + Vector2(0.2, 1.6), knee + Vector2(-0.4, 4.6), "boots", 1.4)


func torso() -> void:
	trunk("tunic")
	# leaf-cut hem and a cross-laced front
	dpoly([b(-waist, 0.2), b(-1.0, -2.0), b(0.4, 0.0), b(1.6, -1.8), b(waist, 0.2)], "tunic")
	for i in 3:
		dln(b(-0.6, 2.0 + i * 2.0), b(1.0, 3.0 + i * 2.0), "belt", 0.5)
		dln(b(1.0, 2.0 + i * 2.0), b(-0.6, 3.0 + i * 2.0), "belt", 0.5)
	ln(b(-waist, 0.6), b(waist, 0.6), "belt", 1.0)


func face() -> void:
	ear("skin", 4.0, 2.6)
	skull()
	# auburn hair, a long fringe swept to the side
	poly([h(-3.3, 0.8), h(-3.2, -2.2), h(-1.0, -3.5), h(1.8, -3.2), h(3.3, -1.2), h(2.0, -1.6), h(0.4, -0.8), h(-1.6, 1.6)], "hair")
	eye()
	# knotwork on the cheek
	dln(h(0.4, 0.8), h(1.4, 2.0), "tattoo", 0.5)
	dln(h(1.4, 2.0), h(0.4, 2.6), "tattoo", 0.5)
	ddot(h(-0.2, 1.6), 0.4, "tattoo")


func weapon() -> void:
	# the reins: from the front hand to the elk's jaw
	var jaw := Vector2(19, -29)
	dln(hand, hand.lerp(jaw, 0.5) + Vector2(0, 2.0), "rein", 0.6)
	dln(hand.lerp(jaw, 0.5) + Vector2(0, 2.0), jaw, "rein", 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	if not rear:
		# blue knots up the bare arm
		for i in 3:
			var q := from.lerp(to, 0.25 + i * 0.22)
			ddot(q, 0.55, "tattoo")
		dln(from.lerp(to, 0.2), from.lerp(to, 0.8), "tattoo", 0.4)
	poly([from + Vector2(-1.8, -1.0), from + Vector2(1.6, -1.4), from + Vector2(1.4, 1.4), from + Vector2(-1.6, 1.2)], dk("tunic", 0.2) if rear else "tunic")
	dot(to, 1.4, dk("skin", 0.15) if rear else "skin")


## The elk over the reindeer it is drawn from: a dark shaggy neck mane and a second, heavier
## crown of tines, turned with the head as fighter.gd's _reindeer() turns it.
func mount_body() -> void:
	super()
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var N := Vector2(11, -26)
	var ang := gore * deg_to_rad(55.0) - toss * deg_to_rad(28.0)
	var R := func(v: Vector2) -> Vector2: return N + (v - N).rotated(ang)
	# the mane down the throat
	poly([R.call(Vector2(9.0, -27.5)), R.call(Vector2(13.6, -27.0)), R.call(Vector2(13.4, -22.0)), Vector2(12.6, -15.5), Vector2(10.6, -14.0), Vector2(9.4, -17.0)], "mane")
	for i in 3:
		dln(R.call(Vector2(10.2 + i, -25.0)), Vector2(10.4 + i * 0.8, -16.0), dk("mane", 0.3), 0.5)
	# the heavier crown: long tines thrown forward off the beam
	var A := Vector2(14, -34)
	var ant: Variant = "antler"
	ln(R.call(A + Vector2(-3.5, -13)), R.call(A + Vector2(4.5, -19.5)), ant, 1.0)
	ln(R.call(A + Vector2(-4, -6)), R.call(A + Vector2(4.0, -11.0)), ant, 0.9)
	ln(R.call(A + Vector2(1, -17)), R.call(A + Vector2(-1.0, -22.5)), ant, 0.8)
	ln(R.call(A + Vector2(-5.5, -11.5)), R.call(A + Vector2(-9.5, -16.0)), ant, 0.8)
