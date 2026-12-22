extends "res://scripts/characters/character.gd"
## The slime shifter: the old slime's quivering dome of goo (fighter.gd's _slime, with slime
## and wolf set in the roster for its moves), in light purple. Its goo never quite settles. Rings
## ripple down it as if it were trying on shapes, and a pale four-pointed nucleus turns slowly
## at its heart. Bear pose keys as for the slime: rise, dip, lunge, maw, paw, gallop, down.


func _init() -> void:
	shadow = 11.0


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	f._slime(p, col, mono)
	if mono:
		return
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var lean := float(p.get("lunge", 0.0)) * 0.9
	var hh := (15.0 + rise * 7.0 - dip * 4.0) * (1.0 - down * 0.8)
	var ww := (10.0 - rise * 1.6 + dip * 2.4) * (1.0 + down * 0.7)
	# rings rippling down the goo
	for i in 2:
		var ph := fmod(f.t * 0.45 + i * 0.5, 1.0)
		var y := -hh * (0.92 - ph * 0.8)
		var half := ww * sqrt(maxf(0.0, 1.0 - pow(y / -hh, 2.0))) * 0.92
		var cr := Color(0.95, 0.85, 1.0, 0.35 * sin(ph * PI))
		f._line(Vector2(-half + lean * 0.5, y), Vector2(half + lean * 0.5, y), cr, 0.6)
	# the nucleus, turning
	var nc := Vector2(1.0 + lean * 0.5, -hh * 0.42)
	var sp: float = f.t * 0.8
	var star: Array = []
	for k in 8:
		var r := 2.4 if k % 2 == 0 else 0.9
		star.append(nc + Vector2.from_angle(sp + k * PI / 4.0) * r)
	var core: Color = f.pal["core"]
	f._poly_safe(star, Color(core, 0.75 * col.a))
	f._circ(nc, 0.7, Color(1, 1, 1, 0.8 * col.a))
