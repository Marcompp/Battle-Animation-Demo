extends "res://scripts/characters/kensei.gd"
## A pure one: a ghoul washed clean of what it was and reborn in the White City. A calm figure
## with spotless white skin and pale eyes, ink-black hair straight to the waist, a white kimono
## edged in blue and a katana in a white scabbard, worn and drawn like the kensei's. All that is
## left of the ghoul is a sliver of its mask at the temple, the red mark on it now blue.


func _init() -> void:
	super()
	wisps = true  # a spirit still
	waist = 2.5
	chest = 3.0


## The sword is a katana but strikes as magic (weapon_type "magic"), so the sheathed rest pose that
## the "katana" type would give is set here.
func poses() -> Dictionary:
	var r: Dictionary = super()
	r["idle"].merge({"sword": -20, "sheathed": true}, true)
	return r


func behind() -> void:
	# the hair, a straight black fall down the back
	var s := sin(f.t * 1.8) * 0.5
	poly([h(-0.8, -3.6), h(-3.6, -2.2), h(-4.4 - hf * 0.4, 2.0), b(-chest - 2.0 - hf * 0.8, 3.6), b(-chest - 2.6 - hf * 1.3 + s, -1.6), b(-chest - 0.4 - hf * 0.9 + s, -2.4), b(-chest + 0.8, 3.0), h(-0.4, 3.4)], "hair")
	dln(h(-3.0, -1.0), b(-chest - 1.8 - hf * 1.0 + s, -0.6), "hair2", 0.5)
	# the sleeve of the sash, two long blue ends
	ribbon([b(-waist, 1.2), b(-waist - 2.6 - hf * 0.5, -2.0), b(-waist - 3.2 - hf * 1.0 + s, -6.0)], "band", 1.0, 0.7)


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	var q: Variant = dk("pants", 0.16) if rear else "pants"
	var lo := ft + Vector2(0, -1.4)
	poly([hip + Vector2(-1.8, 0), hip + Vector2(2.0, 0), k + Vector2(2.4, 0), lo + Vector2(3.0, 0), lo + Vector2(-3.0 - hf * 0.3, 0), k + Vector2(-2.2, 0)], q)
	dln(hip + Vector2(0.6, 1), lo + Vector2(0.6, -0.8), dk("pants", 0.2), 0.6)
	dln(lo + Vector2(-2.8 - hf * 0.3, -0.5), lo + Vector2(2.8, -0.5), "band", 0.9)
	shoe(k, ft, rear, "boots")


func torso() -> void:
	trunk("tunic")
	dln(b(-0.8, 8.6), b(1.6, 4.0), "band", 1.0)
	dln(b(2.4, 8.4), b(0.2, 5.2), "band", 1.0)
	dln(b(-2.4, 6.4), b(-2.0, 2.4), "tunic2", 0.7)
	ln(b(-2.7, 0.9), b(2.7, 0.9), "band", 1.8)
	ln(b(1.8, 1.0), b(-7.6, -2.8), "saya", 1.6)
	dln(b(-6.6, -2.4), b(-7.6, -2.8), "band", 1.4)


func face() -> void:
	skull()
	ddot(h(1.8, -0.1), 0.85, "eye")
	dln(h(1.0, -1.0), h(2.7, -0.8), "hair2", 0.5)
	dln(h(-0.2, 2.6), h(1.4, 3.0), dk("skin", 0.14), 0.6)
	dln(h(2.0, 1.7), h(2.8, 1.7), dk("skin", 0.3), 0.5)
	# a straight parted fringe and a lock to the jaw
	poly([h(-3.4, 1.8), h(-3.6, -1.6), h(-1.6, -3.9), h(1.4, -3.8), h(3.2, -2.0), h(3.0, -1.2), h(1.2, -2.2), h(-0.2, -1.4), h(-0.6, 0.4), h(-0.8, 3.8), h(-2.0, 4.0)], "hair")
	# the sliver of mask, worn at the temple
	poly([h(-2.8, -3.8), h(-0.6, -4.8), h(0.8, -3.2), h(-0.4, -1.6), h(-1.8, -1.8)], "mask")
	dln(h(-1.2, -4.2), h(-0.6, -2.0), "band", 0.6)
	ddot(h(0.0, -3.1), 0.5, "hair")


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	super(from, to, rear)
	var v := (to - from).normalized()
	var n := Vector2(v.y, -v.x)
	dln(from.lerp(to, 0.68) + n * 1.4, from.lerp(to, 0.6) - n * 2.5, "band", 0.9)
