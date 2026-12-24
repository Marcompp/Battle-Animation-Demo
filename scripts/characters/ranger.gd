extends "res://scripts/characters/bowyer.gd"
## A ranger: a deep green hooded cloak worn long, the face in the shadow of the hood with a
## few dark locks escaping it, a brown leather jerkin and bracers, and a tall yew longbow.


func _init() -> void:
	super()
	bow_len = 11.4
	bow_curve = 3.0


func behind() -> void:
	quiver()
	# the cloak, long behind, the hood's point at the back of the head
	var s := sin(f.t * 2.2) * 0.5
	poly([h(-1.4, -3.4), h(-4.0, -2.0), b(-chest - 0.6, 7.4), hip + Vector2(-3.6 - hf * 0.8, 9.6), hip + Vector2(-5.0 - hf * 1.5 + s, 10.6), hip + Vector2(-7.8 - hf * 1.8 + s, 9.4), b(-chest - 2.4, 1.0), b(-chest - 1.4, 7.0), b(1.0, 8.8)], "cloak")
	dln(b(-chest - 0.8, 6.4), hip + Vector2(-5.6 - hf * 1.4 + s, 9.6), "cloak2", 0.7)


func torso() -> void:
	trunk("tunic")
	poly([b(-waist, 1.0), b(waist, 1.0), b(waist + 1.0 + hf * 0.1, -3.4), b(-waist - 1.0 - hf * 0.3, -3.4)], "tunic")
	dln(b(0.4, 0.6), b(0.6, -3.2), "tunic2", 0.6)
	# lacing down the jerkin
	for i in 3:
		dln(b(0.2, 7.4 - i * 1.6), b(1.4, 6.6 - i * 1.6), "belt", 0.5)
	ln(b(-waist - 0.1, 1.0), b(waist + 0.1, 1.0), "belt", 1.2)
	ddot(b(1.0, 1.0), 0.6, "gold")
	# the cloak's clasp and its edge falling over the front shoulder
	poly([b(-1.0, 9.0), b(chest - 0.2, 8.4), b(chest + 0.2, 6.4), b(1.2, 7.4)], "cloak")
	ddot(b(1.0, 8.4), 0.8, "gold")


func face() -> void:
	skull()
	# the shadow the hood throws over the eyes, and the eyes in it
	dpoly([h(-0.4, -1.8), h(3.4, -1.6), h(3.2, 0.4), h(0.2, 0.4)], dk("skin", 0.55))
	dln(h(1.6, -0.8), h(2.6, -0.8), "eye", 0.9)
	dln(h(1.8, 2.0), h(2.6, 1.9), dk("skin", 0.35), 0.5)
	# locks of hair escaping
	poly([h(2.2, -2.0), h(3.4, -1.4), h(2.6, 0.4), h(2.0, -1.0)], "hair")
	# the hood over the head
	poly([h(-3.8, 2.0), h(-4.0, -1.6), h(-2.0, -4.2), h(1.2, -4.4), h(3.6, -2.6), h(4.0, -1.0), h(1.6, -2.4), h(-0.4, -1.6), h(-1.4, 1.8), h(-2.4, 3.6)], "cloak")
	dln(h(-1.8, -3.6), h(3.2, -2.2), dk("cloak", -0.2), 0.6)
