extends "res://scripts/characters/character.gd"
## The mirror slime: a drop of quicksilver somewhere between Gloop and Pudlet in size, with
## Pudlet's curl on top and big eyes. Its skin is chrome: a pale sky over a dark horizon over
## the lit ground, all of it bending as it wobbles. Bear pose keys as for the other slimes
## (fighter.gd's _slime): rise, dip, lunge, maw, paw, gallop, down.


func _init() -> void:
	shadow = 10.0


func draw(pose: Dictionary, cc: Color, flat: bool) -> void:
	p = animate(pose)
	col = cc
	mono = flat
	var rise := float(p.get("rise", 0.0))
	var dip := float(p.get("dip", 0.0))
	var maw := float(p.get("maw", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var lean := float(p.get("lunge", 0.0)) * 0.9
	var wob := sin(f.t * 5.5) * 0.5
	var sq := 0.0
	if p.get("gallop", false):
		var ph := fmod(f.t * 2.2, 1.0)
		f._base.y -= sin(ph * PI) * 6.0
		sq = 1.0 - sin(ph * PI)
	var hh := (15.0 + rise * 7.0 - dip * 4.0 - sq * 3.0 + wob) * (1.0 - down * 0.8)
	var ww := (10.4 - rise * 1.6 + dip * 2.4 + sq * 2.0 - wob * 0.6) * (1.0 + down * 0.7)
	poly(dome(1.0, 0.0, hh, ww, lean) + [Vector2(-ww * 0.94, 0.6)], "tunic2")
	var cs := sin(f.t * 3.0) * 0.8
	if down < 0.5:
		# the curl on top
		poly([Vector2(-2.2 + lean * 0.8, -hh + 1.4), Vector2(2.6 + lean * 0.8, -hh + 1.2), Vector2(1.0 + lean + cs, -hh - 2.4), Vector2(-1.6 + lean + cs * 1.4, -hh - 4.0)], "goo")
	var pod := Vector2(ww + lean, -hh * 0.45)
	if paw > 0.05:
		var ps := Vector2(ww * 0.6 + lean * 0.6, -hh * 0.45)
		pod = ps + Vector2(9.0 * paw, -7.0 * paw)
		ln(ps, pod, "tunic2", 4.0)
		dln(ps, pod, "goo", 2.2)
		dot(pod, 2.4, "tunic2")
		ddot(pod + Vector2(-0.3, -0.4), 1.4, "blade_hi")
	f._tip = f._tp(pod)
	f._eye = f._tp(Vector2(ww * 0.22 + lean * 0.8, -hh * 0.55))
	if mono:
		return
	# the sky in the top of it, down to a horizon that slops about
	var hz := 0.34 + sin(f.t * 1.6) * 0.03
	poly(dome(0.9, hz, hh, ww, lean), "goo")
	poly(dome(0.8, hz + 0.24, hh, ww, lean), "coat")
	# the lit ground below the dark band
	var g := hh * 0.17
	poly([Vector2(-ww * 0.84, -0.4), Vector2(ww * 0.84, -0.4), Vector2(ww * 0.86, -g * 0.7), Vector2(ww * 0.3 + lean * 0.2, -g * 1.25), Vector2(-ww * 0.4 + lean * 0.2, -g * 1.1), Vector2(-ww * 0.86, -g * 0.7)], "ground")
	# light lying on it
	ln(Vector2(-ww * 0.62 + lean * 0.5, -hh * 0.6), Vector2(-ww * 0.26 + lean * 0.8, -hh * 0.87), "blade_hi", 1.7)
	dot(Vector2(-ww * 0.7 + lean * 0.4, -hh * 0.46), 0.7, "blade_hi")
	ln(Vector2(ww * 0.8 + lean * 0.3, -hh * 0.3), Vector2(ww * 0.74 + lean * 0.5, -hh * 0.52), "goo", 0.8)
	if down < 0.5:
		dot(Vector2(ww * 0.98, 0.2), 0.8, "goo")
		dot(Vector2(-ww * 1.02, 0.3), 0.6, "goo")
	eyes(hh, ww, lean, maw)


## The dome's outline at "k" of its size, above the height "lo" (a share of hh), left to right
## over the top.
func dome(k: float, lo: float, hh: float, ww: float, lean: float) -> Array:
	var a0 := asin(clampf(pow(lo / k, 1.25), 0.0, 0.98))
	var out: Array = []
	for i in 17:
		var a := lerpf(PI - a0, a0, i / 16.0)
		var sn := sin(a)
		out.append(Vector2(cos(a) * ww * k * (1.0 - 0.12 * sn) + lean * sn * sn, -pow(sn, 0.8) * hh * k))
	if lo <= 0.0:
		out.append(Vector2(ww * 0.94, 0.6))
	return out


## Two big dark eyes with a shine in each, and a small mouth.
func eyes(hh: float, ww: float, lean: float, maw: float) -> void:
	var e1 := Vector2(ww * 0.1 + lean * 0.8, -hh * 0.64)
	for e: Vector2 in [e1, e1 + Vector2(4.8, 0.2)]:
		dot(e, 1.7, "eye")
		dot(e + Vector2(-0.5, -0.6), 0.65, Color(1, 1, 1))
	var m := e1 + Vector2(2.4, 2.8)
	if maw > 0.1:
		dot(m + Vector2(0, 0.4 + maw * 0.6), 0.9 + maw * 1.1, "eye")
	else:
		ln(m + Vector2(-1.3, 0.0), m + Vector2(0.0, 0.7), "eye", 0.6)
		ln(m + Vector2(0.0, 0.7), m + Vector2(1.3, 0.0), "eye", 0.6)
