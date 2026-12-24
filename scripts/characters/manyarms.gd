extends "res://scripts/characters/character.gd"
## Shared by the fighters with more than two arms (the hekatonkheir, the asura, the god of
## combat): the extra arms, fanned out from the shoulders on both sides. Not a character of
## its own: there is no class "manyarms".
##
## Pose keys: "fan" (0 to 1, how wide the extra arms spread at rest), "fists" (0 to 1, all of
## them punch along the front arm), "flurry" (true: they pump in and out, one after another),
## "hold" (0 to 1, all of them raised overhead, as if lifting something).

## The angles (degrees) the extra arms rest at, on the near side, and on the far side; and
## how far down the trunk their shoulders go.
var rest_near: Array = [-60.0, -20.0, 25.0, 60.0, 95.0]
var rest_far: Array = [-120.0, -150.0, 170.0, 135.0, 110.0]
var drop := 1.2
var top := 7.6  ## where the highest extra shoulder is, on the trunk
var xlen := 1.0  ## their length, as a share of arm_len
var xw := 2.0  ## their thickness


## The extra arms of one side. Drawn behind the body (both sides, far first), they fan out
## round the figure as on a many-armed statue, and the face and chest stay clear.
func extra_arms(rear: bool) -> void:
	var rest: Array = rest_far if rear else rest_near
	var fan := clampf(float(p.get("fan", 0.6)), 0.0, 1.0)
	var fists := clampf(float(p.get("fists", 0.0)), 0.0, 1.0)
	var hold := clampf(float(p.get("hold", 0.0)), 0.0, 1.0)
	var flurry: bool = p.get("flurry", false)
	var aim := float(p["arm"])
	var n := rest.size()
	for i in n:
		var root := b(-0.6 if rear else 0.6, top - i * drop)
		var a0: float = lerpf(lerpf(aim + 40.0, aim - 40.0, 0.5), float(rest[i]), lerpf(0.6, 1.0, fan))
		var a := lerpf(a0, aim + (i - (n - 1) * 0.5) * 9.0, fists)
		a = lerpf(a, -90.0 + (i - (n - 1) * 0.5) * 16.0, hold)
		var L := arm_len * xlen
		if flurry:
			L *= 0.7 + 0.45 * absf(sin(f.t * 22.0 + i * 1.9 + (1.0 if rear else 0.0)))
		var to := root + Vector2.from_angle(deg_to_rad(a)) * L
		extra_arm(root, to, rear, i)


## One extra arm from "root" to the fist at "to". Override it to dress them.
func extra_arm(root: Vector2, to: Vector2, rear: bool, i: int) -> void:
	var el := root.lerp(to, 0.5) + (to - root).orthogonal().normalized() * 0.6
	var q: Variant = dk("skin2", 0.1 * (i % 2)) if rear else dk("skin", 0.1 * (i % 2))
	var edge := dk("skin2", 0.45)
	dln(root, el, edge, xw + 0.8)
	dln(el, to, edge, xw + 0.6)
	ln(root, el, q, xw)
	ln(el, to, q, xw - 0.2)
	dot(to, 1.5, edge if not mono else q)
	dot(to, 1.2, dk("skin", 0.2) if rear else "skin")
