extends "res://scripts/characters/character.gd"
## A mammoth: fighter.gd's elephant (no rider, no rug) in a shaggy red-brown coat, with a
## domed, hairy head and great tusks that sweep forward and curl up at the tips. The
## elephant's pose keys: "rear", "gore", "toss", "trunk", "gallop", "down".


func _init() -> void:
	hefty = true
	tall = 16.0
	shadow = 22.0


func poses() -> Dictionary:
	return f.ELEPHANT_POSES


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	hf = float(p.get("hair", 0.0)) + sin(f.t * 7.0) * 0.6
	f._pivot = Vector2(-16, 0)
	f._rot += deg_to_rad(float(p.get("rear", 0.0)))
	# the hump and the shag of the back, behind the elephant's own outline
	poly([Vector2(-19, -30), Vector2(-14, -40), Vector2(-4, -43), Vector2(6, -41), Vector2(12, -34), Vector2(-8, -30)], "horse")
	f._elephant(p, col, mono)
	# long hair hanging from the belly and the flanks
	for i in 11:
		var x := -18.0 + i * 3.0
		var sw := sin(f.t * 2.0 + i) * 0.4 - hf * 0.15
		ln(Vector2(x, -18.0), Vector2(x + sw - 0.6, -12.0 + (i % 3) * 0.8), "mane", 1.6)
	for i in 6:
		dln(Vector2(-14.0 + i * 4.4, -38.0 + absf(i - 2.5) * 0.6), Vector2(-15.0 + i * 4.4 - hf * 0.2, -31.0), "horse2", 0.6)
	# the head: a dome of hair on top, and the long tusks
	var neck := Vector2(12, -30)
	var ang := float(p.get("gore", 0.0)) * deg_to_rad(28.0) - float(p.get("toss", 0.0)) * deg_to_rad(30.0)
	var hc := Vector2(18, -30)
	var R := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ang)
	poly([R.call(hc + Vector2(-5, -4)), R.call(hc + Vector2(-2, -10)), R.call(hc + Vector2(3, -9)), R.call(hc + Vector2(5, -4))], "mane")
	for i in 3:
		dln(R.call(hc + Vector2(-2.0 + i * 2.0, -9.0)), R.call(hc + Vector2(-3.0 + i * 2.0 - hf * 0.2, -5.0)), "horse2", 0.6)
	var pts: Array = [R.call(hc + Vector2(4, 4)), R.call(hc + Vector2(9, 9)), R.call(hc + Vector2(16, 9.5)), R.call(hc + Vector2(21, 5)), R.call(hc + Vector2(21.5, 0))]
	ribbon(pts, "ivory", 2.6, 1.2)
	dln(pts[1], pts[3], dk("ivory", -0.3), 0.5)
	f._tip = f._tp(pts[4])
