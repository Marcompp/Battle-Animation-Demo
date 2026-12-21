extends "res://scripts/characters/character.gd"
## A sled rider: a holiday elf, small and pale, dark green hair under a red stocking cap with
## a white bobble, in a red suit trimmed with white fur. She sits in a little red sleigh with
## gold scrollwork and a sack of presents in the back, the reins in both hands; the reindeer
## in the traces does the fighting with its antlers.


func _init() -> void:
	mount = "reindeer"
	saddle = Vector2(-24, -11)
	arm_w = 2.1
	chest = 2.9
	waist = 2.6
	arm_len = 5.6


## The reindeer does not rear in the traces (it would tip the sleigh up off its runners).
func poses() -> Dictionary:
	return {"crit_ready": {"rear": 0.0, "toss": 1.0}, "jump": {"rear": 0.0}}


## She sits steady in the sleigh, reins out in front: the shared poses move the reindeer.
func animate(q: Dictionary) -> Dictionary:
	var r := q.duplicate()
	var hurt := float(q.get("lean", 0.0)) < -10.0
	var cheer: bool = q.get("cheer", false)
	r["lean"] = -10.0 if hurt else 4.0
	r["crouch"] = 0.0
	r["arm"] = -70.0 if cheer else 10.0
	r["arm2"] = 0.0
	r["sword"] = 0.0
	return r


func seat() -> void:
	# sitting: thigh forward along the seat, shin down into the footwell (hidden by the front)
	var knee := hip + Vector2(5.0, -0.6)
	ln(hip, knee, "tunic", leg_w)
	ln(knee, knee + Vector2(1.0, 5.0), "pants", leg_w - 0.3)


func torso() -> void:
	trunk("tunic")
	# fur down the front and round the hem, and a black belt with a gold buckle
	dln(b(1.4, 8.4), b(1.6, -1.0), "fur", 1.2)
	ln(b(-waist - 0.2, -0.6), b(waist + 0.2, -0.6), "fur", 1.4)
	ln(b(-waist, 1.8), b(waist, 1.8), "belt", 1.2)
	dpoly([b(0.6, 2.6), b(2.2, 2.6), b(2.2, 1.0), b(0.6, 1.0)], "gold")


func face() -> void:
	ear("skin", 3.4, 2.2)
	skull()
	# dark green hair, a fringe under the cap
	poly([h(-3.3, 1.6), h(-3.4, -1.0), h(1.0, -2.0), h(3.2, -0.8), h(1.6, -0.6), h(-1.2, 0.2), h(-1.8, 2.6)], "hair")
	eye()
	ddot(h(2.4, 1.4), 0.6, Color(1.0, 0.5, 0.5, 0.6))
	# the stocking cap: a fur brim and a long red tail flopping back to a bobble
	var s := sin(f.t * 3.0) * 0.6
	var tail := [h(0.6, -3.0), h(-2.8, -5.0), h(-5.6 - hf * 0.4, -4.2 + s), h(-7.6 - hf * 0.8, -1.6 + s)]
	poly([h(-3.4, -1.4), h(-2.2, -3.8), h(0.6, -4.4), h(3.0, -2.4), h(3.4, -1.4)], "coat")
	ribbon(tail, "coat", 2.6, 1.2)
	ln(h(-3.6, -1.2), h(3.6, -1.2), "fur", 1.4)
	dot(tail[3] + Vector2(-0.6, 0.8), 1.3, "fur")


func weapon() -> void:
	# the reins out to the reindeer's head
	var jaw := Vector2(19, -29)
	var mid := hand.lerp(jaw, 0.5) + Vector2(0, 3.0)
	dln(hand, mid, "rein", 0.6)
	dln(mid, jaw, "rein", 0.6)
	ddot(mid + Vector2(-4, 0.6), 0.6, "gold")
	ddot(mid + Vector2(4, -0.6), 0.6, "gold")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("tunic", 0.2) if rear else "tunic", arm_w)
	ln(from.lerp(to, 0.82), to, "fur", arm_w + 0.3)
	dot(to, 1.4, dk("glove", 0.2) if rear else "glove")


## The sleigh: the back of it and the sack go in behind her, then the reindeer in its
## traces. The front of the sleigh is drawn over her legs in front().
func mount_body() -> void:
	# the sack of presents, bulging over the back
	poly([Vector2(-33, -10), Vector2(-35, -17), Vector2(-32, -22), Vector2(-28, -21), Vector2(-27, -14), Vector2(-28, -10)], "sack")
	dln(Vector2(-31.6, -21.4), Vector2(-29.6, -23.4), "belt", 0.8)
	dpoly([Vector2(-33.4, -18), Vector2(-30.6, -18), Vector2(-30.6, -15.4), Vector2(-33.4, -15.4)], "gift")
	dln(Vector2(-32, -18), Vector2(-32, -15.4), "gold", 0.5)
	dpoly([Vector2(-30.4, -23), Vector2(-28.0, -23), Vector2(-28.0, -20.8), Vector2(-30.4, -20.8)], "gift2")
	# the high back of the sleigh and its seat
	poly([Vector2(-34, -2.5), Vector2(-35, -12), Vector2(-33, -15), Vector2(-30.5, -14), Vector2(-30, -2.5)], "sled")
	poly([Vector2(-31, -8), Vector2(-17, -8), Vector2(-17, -3), Vector2(-31, -3)], dk("sled", 0.25))
	# the traces from the sleigh to the reindeer's harness
	dln(Vector2(-14, -7), Vector2(-6, -21), "rein", 0.7)
	dln(Vector2(-14, -5), Vector2(4, -20), "rein", 0.7)
	super()


func front() -> void:
	# the front of the sleigh: a red box over her legs, its prow curling up and forward
	poly([Vector2(-31, -2.5), Vector2(-31, -8.5), Vector2(-20, -9.0), Vector2(-15, -10.5), Vector2(-12.5, -14), Vector2(-11, -12.5),
		Vector2(-12.5, -8.5), Vector2(-15, -4.0), Vector2(-17, -2.5)], "sled")
	dln(Vector2(-30, -7.6), Vector2(-18, -7.8), "gold", 0.6)
	dln(Vector2(-27, -5.4), Vector2(-24, -4.0), "gold", 0.5)
	dln(Vector2(-24, -4.0), Vector2(-21, -5.6), "gold", 0.5)
	ddot(Vector2(-12.0, -13.2), 0.8, "gold")
	# the runners, curling up at the front
	ln(Vector2(-35, -0.6), Vector2(-14, -0.6), "runner", 1.0)
	ln(Vector2(-14, -0.6), Vector2(-11, -2.6), "runner", 1.0)
	ln(Vector2(-11, -2.6), Vector2(-11.6, -5.0), "runner", 0.9)
	ln(Vector2(-29, -2.5), Vector2(-29, -0.6), "runner", 0.8)
	ln(Vector2(-19, -2.5), Vector2(-19, -0.6), "runner", 0.8)
