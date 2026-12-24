extends "res://scripts/characters/character.gd"
## Shared by the floating spirits (ghost, poltergeist, genie): no legs, a tail of mist that
## the body tapers into, and a slow bob "float_h" units off the ground. Not a character of
## its own: there is no class "spirit".

var float_h := 5.0  ## how far the figure floats over the ground
var tail_len := 9.0  ## from the hip to the tip of the tail


func _init() -> void:
	wisps = true  # a spirit's own _init() calls super() first


## Draws the figure lifted off the ground, bobbing.
func draw(pose: Dictionary, c0: Color, flat: bool) -> void:
	f._base.y -= float_h + sin(f.t * 2.4) * 0.9
	super(pose, c0, flat)


func leg(_k: Vector2, _ft: Vector2, _rear: bool) -> void:
	pass


## The tail the body tapers into: down from the waist, w wide there, curling back to a
## point that trails behind with movement.
func tail(k: Variant, w: float) -> void:
	var s := sin(f.t * 3.0)
	var m1 := hip + Vector2(0.8 - hf * 0.3, tail_len * 0.4)
	var m2 := hip + Vector2(-1.4 - hf * 0.6, tail_len * 0.78 + s * 0.4)
	var tp := hip + Vector2(-4.6 - hf, tail_len + s)
	poly([b(-w, 0.8), b(w, 0.8), m1 + Vector2(w * 0.85, 0), m2 + Vector2(w * 0.45, 0.3), tp, m2 + Vector2(-w * 0.4, -0.6), m1 + Vector2(-w * 0.9, -0.4)], k)
