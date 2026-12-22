extends "res://scripts/characters/character.gd"
## Shared by the batch 11 harpies (cupid, harpyknight, garuda): wings for arms, with hands
## at the wrist and the flight feathers hanging from the forearm; a folded wing over the
## back; feathered thighs over a bird's yellow shanks and black talons. Pose key "fly"
## (0 to 1) lifts the figure off the ground, tucks the talons up and spreads both wings.
## Not a character of its own: there is no class "harpykin".

var wing_len := 1.0  ## the back wings' size, as a scale
var feather_k := "wing"  ## the palette key of the arms' flight feathers


func _skeleton() -> void:
	super()
	var fl := float(p.get("fly", 0.0))
	if fl > 0.0:
		var lift := Vector2(0, -fl * (5.0 + sin(f.t * 9.0) * 1.2))
		for v in ["hip", "sh", "head", "hand", "back", "ff", "bf", "fk", "bk"]:
			set(v, get(v) + lift)
		ff += Vector2(-1.0, -1.4) * fl  # the talons tuck up
		bf += Vector2(1.0, -1.0) * fl


func behind() -> void:
	var fl := float(p.get("fly", 0.0))
	wing(sh - fwd * 1.2, flap(0.0), fl, true)
	hair_back()


## How far a wing's tip swings, px: a slow breath on the ground, a fast beat in the air.
func flap(ph: float) -> float:
	var fl := float(p.get("fly", 0.0))
	return sin(f.t * (16.0 if fl > 0.0 else 2.0) + ph) * (6.0 if fl > 0.0 else 1.0)


## Hair, or anything else, behind the far wing's shoulder.
func hair_back() -> void:
	pass


## A feathered wing from the shoulder, back and up; "fl" spreads it, "flap" swings its tip.
func wing(root: Vector2, fp: float, fl: float, rear: bool) -> void:
	var k: Variant = dk("wing", 0.2) if rear else "wing"
	var s := wing_len
	var tip := root + Vector2(-9.0 - fl * 3.0, -5.0 - fp - fl * 4.0) * s
	var mid := root + Vector2(-5.0, -2.0 - fp * 0.5) * s
	poly([root + Vector2(0, 1.2), mid + Vector2(0, -1.0), tip, mid + Vector2(-2.4, 5.0) * s, root + Vector2(-2.0, 5.0)], k)
	for i in 3:
		dln(mid + Vector2(-0.6 * i, 1.0 + i * 1.2) * s, mid + Vector2(-3.6 - i, 4.6 + i * 0.6) * s, dk("wing", 0.35), 0.5)
	ddot(tip, 0.7, "wing2")


func leg(k: Vector2, ft: Vector2, rear: bool) -> void:
	# a feathered thigh, then the bird's shank and toes
	ln(hip, k, dk("wing", 0.2) if rear else "wing", leg_w + 1.2)
	var q: Variant = dk("talon", 0.15) if rear else "talon"
	ln(k, ft + Vector2(0, -0.8), q, leg_w - 0.5)
	for v: Vector2 in [Vector2(2.6, 0.2), Vector2(1.0, 0.4), Vector2(-1.6, 0.2)]:
		ln(ft + Vector2(0, -0.6), ft + v, q, 0.8)
		dln(ft + v, ft + v + Vector2(signf(v.x) * 0.6, 0.4), "claw", 0.6)


func arm(from: Vector2, to: Vector2, rear: bool) -> void:
	ln(from, to, dk("skin", 0.15) if rear else "skin", arm_w)
	# the flight feathers hang from the forearm
	var v := (to - from).normalized()
	var k: Variant = dk(feather_k, 0.2) if rear else feather_k
	var m := from.lerp(to, 0.35)
	poly([m, to - v * 0.6, to - v * 0.6 + Vector2(-1.2, 4.6), m + Vector2(-2.6, 5.8), from + Vector2(-1.2, 3.0)], k)
	dln(m + Vector2(-0.8, 2.6), to + Vector2(-1.4, 3.6), dk(feather_k, 0.35), 0.5)
	dot(to, 1.2, dk("skin", 0.15) if rear else "skin")


func front() -> void:
	var fl := float(p.get("fly", 0.0))
	if fl > 0.0:
		wing(sh + fwd * 0.4, flap(0.6), fl, false)
