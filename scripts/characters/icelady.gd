extends "res://scripts/characters/character.gd"
## The icelady: tall, straight-backed, a queen of nothing alive. Skin gone blue with frostbite and
## near black at the fingers, pale ice-blue hair in one long fall, a crown of icicles, and a gown
## that is ice all through: a bodice of facets, a skirt of long hanging blades that ring on the
## ground, a high collar like a frozen splash. (The yuki-onna floats, in cloth; she does not.)


func _init() -> void:
	arm_w = 1.8
	waist = 2.0
	chest = 2.7
	arm_len = 6.6
	arm2_rest = 120
	K = 1.1


func poses() -> Dictionary:
	return {
		"idle": {"lean": -3, "crouch": 0, "stance": 3, "arm": 58, "sword": 0, "arm2": 118},
		"ready": {"lean": 0, "crouch": 0, "stance": 5, "arm": 20, "sword": 0, "arm2": 130},
		"cast": {"lean": -8, "crouch": 0, "stance": 5, "arm": 60, "sword": 0, "arm2": 150},
		"cast_up": {"lean": 2, "crouch": 0, "stance": 6, "arm": -42, "sword": 0, "arm2": 140, "ext": 0.6},
		"crit_ready": {"lean": -8, "crouch": 0, "stance": 4, "arm": -50, "sword": 0, "arm2": -130, "nod": -6},
		"windup": {"lean": -12, "crouch": 1, "stance": 6, "arm": -140, "sword": 0, "arm2": 60},
		"slash": {"lean": 14, "crouch": 2, "stance": 9, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 12, "crouch": 1, "stance": 9, "arm": -4, "sword": 0, "arm2": 150, "ext": 1.0},
		"run": {"lean": 10, "arm": 50, "sword": 0, "arm2": 140, "hair": 3},
		"run2": {"lean": 9, "arm": 54, "sword": 0, "arm2": 134, "hair": 4},
		"jump": {"arm": -60, "sword": 0, "arm2": -120},
		"dodge": {"lean": -18, "arm": 40, "sword": 0, "arm2": 150, "hair": 3},
		"hurt": {"lean": -16, "arm": 64, "sword": 0, "arm2": 150},
		"fallen": {"arm": 86, "sword": 0, "arm2": 160},
	}


func behind() -> void:
	var s := sin(f.t * 1.6) * 0.4
	# the collar, up behind the head like a splash that froze
	for i in 4:
		var r := b(-2.6 + i * 0.7, 7.6)
		var d := up.rotated(deg_to_rad(-64.0 + i * 17.0))
		poly([r - d.orthogonal() * 1.1, r + d * (7.4 - absf(i - 1.0) * 1.0), r + d.orthogonal() * 1.1], "ice2" if i % 2 == 0 else "ice")
	poly([h(0.4, -3.4), h(-3.4, -2.8), h(-4.8, 1.6), h(-5.6 - hf * 0.6, 8.0 + s), h(-7.0 - hf * 1.3, 15.0 + s), h(-5.0 - hf, 14.0), h(-4.0 - hf * 0.8, 17.4 - s), h(-2.0 - hf * 0.4, 9.0), h(0.2, 3.0)], "hair")
	dln(h(-3.4, 1.0), h(-5.4 - hf * 0.9, 12.6), "hair2", 0.9)


func leg(_k: Vector2, _ft: Vector2, _rear: bool) -> void:
	pass


func torso() -> void:
	# the skirt: blades of ice, hung from the waist, the long ones to the ground
	var x1 := maxf(bf.x, minf(ff.x, 12.0)) + 3.0
	var x0 := minf(bf.x, ff.x) - 3.6 - hf * 0.6
	for pass_ in 2:
		var n := 5 if pass_ == 0 else 4
		for i in n:
			var u := (i + (0.0 if pass_ == 0 else 0.5)) / 4.0
			var top := b(lerpf(-waist, waist, u), 1.2)
			var lo := Vector2(lerpf(x0, x1, u), 0.2 if pass_ == 0 else -3.2 - (i % 2) * 1.8)
			var m := top.lerp(lo, 0.55)
			var w := (x1 - x0) * 0.16
			poly([top + Vector2(-1.0, 0), m + Vector2(-w, 0.4), lo, m + Vector2(w, 0.4), top + Vector2(1.0, 0)], ("ice2" if i % 2 == 0 else "ice3") if pass_ == 0 else ("ice" if i % 2 == 0 else "ice2"))
			dln(top, lo, Color(1, 1, 1, 0.75), 0.5)
	# the bodice, cut like a gem
	trunk("ice2")
	dpoly([b(0.0, 8.0), b(chest, 7.2), b(1.0, 4.2)], "ice")
	dpoly([b(-chest, 7.4), b(0.0, 8.0), b(-0.8, 4.0)], "ice3")
	dpoly([b(1.0, 4.2), b(waist, 0.6), b(-0.6, 0.6)], "ice")
	dln(b(0.0, 8.0), b(1.0, 4.2), Color(1, 1, 1, 0.8), 0.5)
	poly([b(-1.6, 9.2), b(1.8, 9.0), b(1.4, 6.8)], "skin")
	ddot(b(0.4, 1.0), 0.9, "gem")


func face() -> void:
	skull()
	# a dark eye under a heavy lid; frost along the jaw; lips gone dark
	dln(h(1.8, -0.7), h(1.8, 0.6), "lip", 1.0)
	dln(h(0.2, 2.5), h(1.4, 2.9), "frost", 0.6)
	dln(h(2.0, 1.9), h(2.8, 1.8), "lip", 0.9)
	poly([h(-3.4, 4.0), h(-3.9, -1.0), h(-2.0, -3.8), h(1.4, -3.9), h(3.3, -2.2), h(1.4, -2.3), h(-0.9, -1.2), h(-1.5, 3.6)], "hair")
	dln(h(-2.4, -2.2), h(0.8, -3.2), "hair2", 0.8)
	# the crown
	for i in 4:
		var r := h(-2.4 + i * 1.6, -3.2)
		var ht: float = [2.2, 3.6, 4.6, 2.6][i]
		poly([r + Vector2(-0.8, 0.2), r + Vector2(-0.9 + i * 0.6, -ht).rotated(nod), r + Vector2(0.8, 0.2)], "ice" if i % 2 == 1 else "ice2")
	dln(h(-3.0, -2.9), h(3.0, -2.8), "gem", 0.8)


func weapon() -> void:
	var ad := (hand - sh).normalized()
	# cold smoking off the fingers
	if not mono:
		for i in 3:
			var u := fmod(f.t * 0.8 + i * 0.33, 1.0)
			ddot(hand + ad * 1.6 + Vector2(-u * 2.0 + sin(u * 6.0 + i) * 0.8, u * 4.6), 0.9 * (1.0 - u), Color(f.pal["frost"], 0.8))
	f._tip = tp(hand + ad * 2.2)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	# bare, going from blue to near black at the fingers; a shard at the shoulder
	ln(from, to, dk("skin", 0.18) if rear else "skin", arm_w)
	ln(from.lerp(to, 0.62), to, dk("bite", 0.2) if rear else "bite", arm_w - 0.1)
	var v := (to - from).normalized()
	for i in 3:
		ln(to, to + v.rotated((i - 1) * 0.35) * 2.2, dk("bite", 0.35), 0.7)
	dot(to, 1.2, "bite")
	poly([from + Vector2(-2.0, 0.6), from + Vector2(-2.8, -3.4), from + Vector2(0.2, -1.6), from + Vector2(1.8, 0.8)], "ice2" if rear else "ice")
