extends "res://scripts/characters/superhero.gd"
## Valor's sidekick: a smaller, younger copy of the superhero in reverse colours, red tights
## with a gold lightning bolt on the chest, gold boots and gloves, a short blue cape, a green
## domino mask and a mop of spiky hair. His poses are the superhero's, keener.


func _init() -> void:
	arm_w = 2.6
	leg_w = 2.6
	waist = 2.4
	chest = 3.6
	K = 0.9


func poses() -> Dictionary:
	var q := super()
	q["idle"] = {"lean": 6, "crouch": 2, "stance": 7, "arm": -30, "arm2": 40, "bob": true}
	q["ready"] = {"lean": 12, "crouch": 4, "stance": 10, "arm": -6, "arm2": 30}
	return q


## Bobs on his toes while he waits (pose key "bob").
func animate(q: Dictionary) -> Dictionary:
	if not q.get("bob", false):
		return q
	var r := q.duplicate()
	r["crouch"] = float(r["crouch"]) + absf(sin(f.t * 5.0)) * 1.4
	return r


func torso() -> void:
	trunk("tunic")
	dln(b(-3.0, 5.0), b(-1.8, 1.0), "tunic2", 1.0)
	poly([b(-waist - 0.2, 0.6), b(waist + 0.2, 0.6), b(waist, -1.6), b(0.4, -2.6), b(-waist, -1.6)], "band2")
	ln(b(-2.6, 0.9), b(2.6, 0.9), "gold", 1.2)
	# the lightning bolt
	poly([b(2.2, 7.6), b(0.0, 4.8), b(1.4, 4.6), b(0.2, 2.0), b(2.8, 5.2), b(1.6, 5.4), b(3.0, 7.6)], "gold")
	ln(b(-3.0, 8.4), b(2.8, 8.2), "cape", 1.4)


func face() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.4)
	dot(h(0, 0), 3.0, "skin")
	# the spikes of hair
	poly([h(-3.4, 1.2), h(-5.0, -1.2), h(-3.4, -2.2), h(-3.8, -4.6), h(-1.6, -3.6), h(-0.6, -6.0), h(0.8, -3.8), h(2.6, -5.2), h(2.6, -3.0), h(4.0, -2.6), h(2.8, -1.6), h(0.2, -1.8), h(-1.6, 0.8)], "hair")
	poly([h(-1.8, -1.2), h(3.4, -1.4), h(3.3, 0.4), h(1.6, 0.6), h(-0.8, 0.0)], "band")
	dln(h(1.7, -0.5), h(2.7, -0.5), "blade_hi", 0.9)
	dln(h(1.8, 1.9), h(2.8, 1.6), "blade_hi", 0.7)
