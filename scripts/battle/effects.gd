extends "res://scripts/battle/stages.gd"
## Particles, pops, slashes and other short-lived effects drawn on fx_layer.



func _arc(a: Fighter, from_deg: float, to_deg: float, r: float, col: Color) -> void:
	fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 9, -20), "facing": a.facing,
		"from": from_deg, "to": to_deg, "r": r, "col": col, "life": 1.0, "age": 0.0})


func _sparks(p: Vector2, dir: int, n: int) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(-1.2, 1.2)) * rng.randf_range(60, 160)
		v.x *= dir
		fx.append({"type": "spark", "p": p, "v": v, "col": Color(1, 1, 0.7), "life": 1.0, "age": 0.0})


func _pillars(a: Fighter) -> void:
	for ox in [-12.0, 12.0]:
		fx.append({"type": "pillar", "x": a.position.x + ox, "life": 1.0, "age": 0.0})


func _text_pop(s: String, p: Vector2, col: Color = Color.WHITE) -> void:
	fx.append({"type": "text", "s": s, "p": p, "col": col, "life": 1.0, "age": 0.0})


## Effects that make a sound the frame they appear, by fx type: swings and
## throws sound wherever an animation spawns them, with no call in each one.
const FX_SOUNDS := {
	"arc": "swing", "slice": "swing", "streak": "whoosh",
	"arrow": "arrow", "knife": "knife", "card": "knife", "shuriken": "knife", "quoit": "knife",
	"handaxe": "handaxe", "spinaxe": "handaxe", "javelin": "throw", "harpoon": "throw",
	"bolt": "thunder", "roar": "roar", "coin": "coin", "stone": "throw", "pumpkin": "throw", "loot": "throw",
}

var _hit_ms := -100000  # when impact() last played a hit sound


## Pop the landed blow's damage over the defender (once per blow).
func _damage_pop(d: Fighter) -> void:
	if d.pending_dmg <= 0:
		return
	var crit := d.pending_crit
	if crit:
		crit_at = t
	# blows that skip impact() (echoes, counters, some specials) still sound
	if Time.get_ticks_msec() - _hit_ms > 80:
		sfx("crit" if crit else "hit")
	_number_pop(d, str(d.pending_dmg), Color(1, 0.85, 0.3) if crit else Color.WHITE, 3 if crit else 2)
	d.pending_dmg = 0


## A number that hops up over a fighter's head, bounces once, then fades.
func _number_pop(f: Fighter, s: String, col: Color, sc: int = 2) -> void:
	var w := s.length() * 4 * sc - sc
	var top := -50.0 if f.mounted or f.bear or f.elephant or f.dragon or f.sphinx or f.trex or f.flower or f.gnomemech else -40.0
	fx.append({"type": "number", "s": s, "p": f.position + Vector2(-w / 2.0, top), "y": 0.0, "vy": -110.0,
		"bounced": false, "sc": sc, "col": col, "life": 1.0, "age": 0.0})


func _update_fx(delta: float) -> void:
	var extra: Array = []
	for e in fx:
		if e["age"] == 0.0 and FX_SOUNDS.has(e["type"]):
			sfx(FX_SOUNDS[e["type"]])
		e["age"] += delta
		match e["type"]:
			"custom":
				# drawn by its own function, e["draw"].call(canvas, e), so a critical can
				# keep its effect next to it. "v" moves it; "fade" is how fast it goes, if at all
				if e.has("v"):
					e["p"] += e["v"] * delta
				e["life"] -= delta * float(e.get("fade", 0.0))
			"spark":
				e["p"] += e["v"] * delta
				e["v"] *= 0.9
				e["life"] -= delta * 3.0
			"arc":
				if e["age"] > 0.07:
					e["life"] -= delta * 3.2
			"pillar":
				e["life"] -= delta * 2.5
			"hellfire":
				e["life"] -= delta * 1.6
			"rockspike":
				e["life"] -= delta * 1.4
			"streak":
				e["life"] -= delta * 1.8
			"cut":
				e["life"] -= delta * 2.0
			"claw":
				e["life"] -= delta * 2.0
			"aurora":
				e["life"] -= delta * 0.5
			"dizzy":
				e["life"] -= delta * 0.55
			"shuriken":
				e["p"] += e["v"] * delta
				e["life"] = 1.0 - e["age"] / e["ttl"]
			"parrot":
				if e.has("orbit"):
					var oa: float = e["age"] * 9.0
					e["p"] = e["orbit"] + Vector2(cos(oa) * 9.0, sin(oa) * 3.0)
					e["facing"] = -1 if sin(oa) > 0.0 else 1
			"cloth":
				if e.get("fall", false):
					e["p"] += e["v"] * delta
					e["v"] += Vector2(0, 160) * delta
					if e["p"].y > GROUND - 2.0:
						e["p"].y = GROUND - 2.0
						e["v"] = Vector2.ZERO
						e["life"] -= delta * 1.2
			"puff":
				e["p"] += e["v"] * delta
				e["v"] *= 0.94
				e["life"] -= delta * 0.55
			"confetti":
				e["p"] += e["v"] * delta
				e["v"] = Vector2(e["v"].x * 0.96 + sin(e["age"] * 7.0) * 2.0, minf(e["v"].y + 260.0 * delta, 34.0))
				e["life"] -= delta * 0.5
			"log":
				e["life"] -= delta * 1.1
			"slice":
				e["life"] -= delta * 1.4
			"bite":
				e["life"] -= delta * 2.2
			"roar":
				e["life"] -= delta * 1.8
			"holycross":
				e["life"] -= delta * 1.1
			"text":
				if not e.get("hold", false):
					e["p"] += Vector2(0, -12.0 * delta)
					e["life"] -= delta * 1.2
			"number":
				e["vy"] += 520.0 * delta
				e["y"] += e["vy"] * delta
				if e["y"] >= 0.0:
					e["y"] = 0.0
					e["vy"] = 0.0 if e["bounced"] else -e["vy"] * 0.3
					e["bounced"] = true
				if e["age"] > 0.9:
					e["life"] -= delta * 2.5
			"handaxe", "quoit":
				e["p"] += e["v"] * delta
			"aegis":
				e["life"] -= delta * 1.4
			"parry":
				e["life"] -= delta * 2.2
			"halo":
				e["life"] -= delta * 1.6
			"knife":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30:
					e["life"] = 0.0
			"card":
				e["p"] += e["v"] * delta
				if e.get("fall", false):
					e["v"] = e["v"] * 0.94 + Vector2(0, 6)
					e["life"] -= delta * 1.2
				if e["p"].x < -30 or e["p"].x > W + 30 or e["p"].y > GROUND + 6:
					e["life"] = 0.0
			"orb":
				if e["age"] >= e["dur"]:
					e["life"] = 0.0
			"foxfire":
				if not e.get("hold", false):
					e["life"] -= delta * 4.0
			"tombstone":
				if e.get("fade", false):
					e["rise"] = maxf(0.0, float(e["rise"]) - delta * 2.0)
					if e["rise"] <= 0.0:
						e["life"] = 0.0
			"clod", "flask", "rollinglog", "penny", "brick", "warwagon", "dogteam", "icehole":
				pass
			"surf":
				if not e.get("hold", false):
					e["life"] -= delta * 2.2
					e["h"] *= 0.94
			"airbubble":
				e["p"] += Vector2(sin(e["age"] * 6.0 + e["ph"]) * 14.0, -34.0 - float(e["r"]) * 9.0) * delta
				if e["p"].y < float(e["top"]) + 2.0 or e["age"] > 4.0:
					e["life"] = 0.0
			"curtain", "aircrack", "daisy", "dawn", "reticle", "thornwall", "lionmane", "bowline", "eyegleam", "rungu", "ringpost", "luchacomet", "sharkfin", "bigshark", "draco", "frieze", "splitrock", "swordstar", "bladewheel", "wedge", "claytablet", "starbull", "roda", "dromon", "axerune", "daylightraven", "canopy", "prismcell", "shadowrun", "blackmoon", "seaserpent", "faemote", "faeribbon", "bigdandelion", "faeseed", "stonepillar", "groundrift", "jawtrap", "butterfly", "fluttergale", "orcaxe", "qistream", "paperseal", "burrow", "icefloor":
				pass  # held by the animation too
			"ghostspear":
				if e.get("fade", false):
					e["life"] -= delta * 3.0
			"shard":
				e["p"] += e["v"] * delta
				e["v"] += Vector2(0, 260.0) * delta
				e["rot"] = float(e["rot"]) + float(e["spin"]) * delta
				e["life"] -= delta * 0.9
			"galepetal":
				e["p"] += (e["v"] + Vector2(0, sin(float(e["age"]) * 9.0 + float(e["ph"])) * 34.0)) * delta
				e["v"] *= 0.985
				e["life"] -= delta * 1.5
			"mtbolt":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30 or e["p"].y > GROUND + 2.0:
					e["life"] = 0.0
			"flood", "waterjet", "tallgrass", "gravepit", "corpsemoon", "wyrmpearl", "trolldawn", "blackout", "caveroof", "stalactite", "xmas", "snowman", "fairyring", "corpsebit":
				pass  # the animation holds these until it is done with them
			"rime":
				if e.get("broken", false):
					e["bt"] = float(e.get("bt", 0.0)) + delta
					e["life"] -= delta * 1.5
			"tremor":
				e["r"] += delta * 70.0
				e["life"] -= delta * 1.8
			"riddle":
				if not e.get("hold", false):
					e["life"] -= delta * 2.2
			"ember":
				e["p"] += e["v"] * delta
				e["v"] *= 0.96
				e["life"] -= delta * 1.6
			"bolt":
				e["life"] -= delta * 5.0
			"circle":
				e["life"] -= delta * 1.2
			"tentacle":
				if e.get("auto", false):
					if e["age"] < e["dur"]:
						e["grow"] = minf(1.0, e["grow"] + delta * 7.0)
					else:
						e["grow"] -= delta * 5.0
						if e["grow"] <= 0.0:
							e["life"] = 0.0
			"coin":
				var cv: Vector2 = e["v"]
				var cpp: Vector2 = e["p"]
				cv.y += 300.0 * delta
				cpp += cv * delta
				if cpp.y > GROUND - 1.0 and cv.y > 0.0:
					cpp.y = GROUND - 1.0
					cv = Vector2(cv.x * 0.5, -cv.y * 0.45)
				e["v"] = cv
				e["p"] = cpp
				e["spin"] += delta * 14.0
				e["life"] -= delta * 0.5
			"loot":
				e["spin"] += delta * float(e.get("rate", 0.0))
			"vine":
				if e.get("fade", false):
					e["life"] -= delta * 2.0
			"redmist":
				e["life"] -= delta * float(e.get("decay", 0.5))
			"tide", "coil":
				if e.get("fade", false):
					e["life"] -= delta * 2.5
			"heart", "pie":
				if e.get("fade", false):
					e["life"] -= delta * 2.0
			"droplet":
				var cv7: Vector2 = e["v"]
				e["p"] += cv7 * delta
				cv7.y += 140.0 * delta
				cv7.x *= 0.96
				e["v"] = cv7
				e["life"] -= delta * 0.8
			"biggavel":
				if e.get("fade", false):
					e["life"] -= delta * 2.5
			"scales":
				if e.get("fade", false):
					e["life"] -= delta * 2.0
			"goo":
				if e.get("fade", false):
					e["life"] -= delta * 2.5
			"bonehand":
				if e.get("fade", false):
					e["life"] -= delta * 3.0
			"bone":
				# a loose bone (or skull): tumbles and clatters to rest on the
				# ground, unless an animation is steering it ("drive")
				if not e.get("drive", false):
					var bv: Vector2 = e["v"]
					var bpp: Vector2 = e["p"]
					bv.y += 420.0 * delta
					bpp += bv * delta
					if bpp.y > GROUND - 1.0 and bv.y > 0.0:
						bpp.y = GROUND - 1.0
						bv = Vector2(bv.x * 0.45, -bv.y * 0.3)
						e["spin"] = float(e["spin"]) * 0.5
						if absf(bv.y) < 12.0:
							bv = Vector2(bv.x * 0.6, 0.0)
					e["v"] = bv
					e["p"] = bpp
					e["rot"] = float(e["rot"]) + float(e["spin"]) * delta
				if e.get("fade", false):
					e["life"] -= delta * 2.5
			"ghostscythe":
				if e.get("fade", false):
					e["life"] -= delta * 2.0
			"anvil":
				if e.get("fade", false):
					e["life"] -= delta * 2.0
			"shoe":
				pass
			"hay":
				pass
			"shade":
				if not e.get("hold", false):
					e["life"] -= delta * 2.5
			"roots":
				pass
			"swarm":
				if not e.get("hold", false):
					e["life"] -= delta * 1.5
			"sarco":
				pass
			"linen":
				if not e.get("hold", false):
					e["life"] -= delta * 3.0
			"beam":
				if not e.get("hold", false):
					e["life"] -= delta * 4.0
			"brassprint":
				if e["age"] > 0.4:
					e["life"] -= delta * 3.5
			"lightfist", "henshinring", "piano", "glassbox":
				if e.get("fade", false):
					e["life"] -= delta * 3.0
			"zap":
				e["life"] -= delta * float(e.get("decay", 3.0))
			"airarrow":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30:
					e["life"] = 0.0
			"tracer":
				e["life"] -= delta * 4.5
			"shell":
				e["v"].y += 420.0 * delta
				e["p"] += e["v"] * delta
				e["spin"] += delta * 14.0
				e["life"] -= delta * 1.6
			"hypno":
				e["rot"] += delta * 7.0
				if not e.get("hold", false):
					e["life"] -= delta * 3.0
			"bough":
				if e.get("fade", false):
					e["life"] -= delta * 2.5
			"groundseal":
				e["rot"] += delta * 1.6
				if not e.get("hold", false):
					e["life"] -= delta * 1.1
			"wardsigil":
				e["rot"] += delta * 2.0
				if not e.get("hold", false):
					e["life"] -= delta * 1.3
			"soundring":
				e["r"] += float(e["sp"]) * delta
				e["p"] += e["v"] * delta
				e["life"] -= delta * 1.6
			"mgheart":
				if e.has("v"):
					e["p"] += e["v"] * delta
					e["v"] *= 0.94
					e["life"] -= delta * float(e["decay"])
					e["a"] = e["life"]
			"feather":
				e["p"] += e["v"] * delta
				e["v"] = Vector2(e["v"].x * 0.95, minf(e["v"].y + 70.0 * delta, 14.0))
				e["life"] -= delta * 0.6
			"kiring":
				e["r"] += delta * 90.0
				e["life"] -= delta * 2.2
			"arrow":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30 or e["p"].y > GROUND + 2.0:
					e["life"] = 0.0  # (one shot downward that misses goes into the ground)
			"javelin":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30 or e["p"].y > GROUND + 2.0:
					e["life"] = 0.0
			"wave":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30:
					e["life"] = 0.0
				elif rng.randf() < 0.6:
					extra.append({"type": "spark", "p": e["p"] + Vector2(0, rng.randf_range(-8, 8)),
						"v": Vector2(-e["facing"] * 20.0, rng.randf_range(-10, 10)), "col": Color(1, 0.85, 0.3), "life": 0.7, "age": 0.0})
	fx.append_array(extra)
	fx = fx.filter(func(e): return e["life"] > 0.0)


func _crescent(ci: CanvasItem, c: Vector2, fc: float, a0: float, a1: float, r: float, thick: float, col: Color) -> void:
	if absf(a1 - a0) < 3.0:
		return
	var n := 12
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in n + 1:
		var f := float(i) / n
		var ang := deg_to_rad(lerpf(a0, a1, f))
		var d := Vector2(cos(ang) * fc, sin(ang))
		var th := 0.6 + thick * sin(f * PI)
		outer.append(c + d * r)
		inner.append(c + d * (r - th))
	inner.reverse()
	ci.draw_colored_polygon(outer + inner, col)


func _draw_fx() -> void:
	var L := fx_layer
	for e in fx:
		var life: float = e["life"]
		match e["type"]:
			"custom":
				e["draw"].call(L, e)
			"arc":
				var prog := clampf(e["age"] / 0.07, 0.0, 1.0)
				var a1 := lerpf(e["from"], e["to"], prog)
				var col: Color = e["col"]
				col.a = life
				_crescent(L, e["c"], e["facing"], e["from"], a1, e["r"], 6.0, Color(0.55, 0.75, 1.0, life * 0.7))
				_crescent(L, e["c"], e["facing"], e["from"], a1, e["r"] - 1.0, 4.0, col)
			"spark":
				var col: Color = e["col"]
				col.a = life
				L.draw_line(e["p"], e["p"] - e["v"] * 0.03, col, 1.0)
				L.draw_rect(Rect2(e["p"].floor(), Vector2(1, 1)), col)
			"pillar":
				var w := 7.0 * life
				var x: float = e["x"]
				L.draw_colored_polygon(PackedVector2Array([Vector2(x, GROUND - 64), Vector2(x + w * 0.5, GROUND - 30),
					Vector2(x, GROUND + 2), Vector2(x - w * 0.5, GROUND - 30)]), Color(1, 1, 1, life))
			"rockspike":
				# a jagged spur of rock thrust up out of the ground: it shoots up
				# fast, holds, then sinks back as it fades
				var rx: float = e["x"]
				var rgrow := minf(1.0, e["age"] / 0.08)
				var rh: float = e["h"] * rgrow * minf(1.0, life * 2.0)
				var rw: float = e.get("w", 8.0)
				var rlean: float = e.get("lean", 0.0)
				var rc: Color = e.get("col", Color(0.55, 0.52, 0.48))
				var rpts := PackedVector2Array([Vector2(rx - rw * 0.5, GROUND + 2), Vector2(rx - rw * 0.3 + rlean * 0.4, GROUND - rh * 0.55),
					Vector2(rx + rlean, GROUND - rh), Vector2(rx + rw * 0.25 + rlean * 0.5, GROUND - rh * 0.45), Vector2(rx + rw * 0.5, GROUND + 2)])
				L.draw_colored_polygon(rpts, rc)
				L.draw_line(Vector2(rx - rw * 0.3 + rlean * 0.4, GROUND - rh * 0.55), Vector2(rx + rlean, GROUND - rh), rc.lightened(0.3), 1.0)
				L.draw_line(Vector2(rx + rlean * 0.3, GROUND - rh * 0.2), Vector2(rx + rw * 0.1 + rlean * 0.6, GROUND - rh * 0.6), rc.darkened(0.35), 1.0)
			"icefloor":
				# the ground glazed over from "x0" to "x1": a pale sheet with a
				# bright lip, streaks and winking glints
				var i0 := minf(e["x0"], e["x1"])
				var i1 := maxf(e["x0"], e["x1"])
				var ia := clampf(life, 0.0, 1.0)
				if i1 - i0 > 1.0:
					L.draw_rect(Rect2(i0, GROUND - 1.0, i1 - i0, 5.0), Color(0.6, 0.85, 1.0, 0.65 * ia))
					L.draw_line(Vector2(i0, GROUND - 1.0), Vector2(i1, GROUND - 1.0), Color(0.95, 0.99, 1.0, ia), 1.0)
					var ix := i0 + 5.0
					while ix < i1 - 4.0:
						L.draw_line(Vector2(ix, GROUND + 3.0), Vector2(ix + 4.0, GROUND), Color(1.0, 1.0, 1.0, 0.45 * ia), 1.0)
						if sin(float(e["age"]) * 7.0 + ix) > 0.8:
							L.draw_rect(Rect2(ix, GROUND - 2.0, 2.0, 2.0), Color(1.0, 1.0, 1.0, ia))
						ix += 13.0
			"hellfire":
				# a column of fire roaring up from a split in the ground: dark red
				# outside, orange, then a yellow core, the top licking and jagged
				var hx: float = e["x"]
				var grow := minf(1.0, e["age"] / 0.12)
				var hh: float = e["h"] * grow * (0.55 + 0.45 * life)
				var hw: float = e.get("w", 9.0) * (0.5 + 0.5 * life)
				var ag: float = e["age"]
				var layers := [[1.0, Color(0.55, 0.06, 0.04)], [0.7, Color(1.0, 0.38, 0.08)], [0.38, Color(1.0, 0.85, 0.35)]]
				for ly in layers:
					var sc: float = ly[0]
					var lc: Color = ly[1]
					lc.a = minf(1.0, life * 1.8)
					var pts := PackedVector2Array()
					pts.append(Vector2(hx - hw * sc, GROUND + 1))
					for j in 7:
						var fj := float(j) / 6.0
						var tip := (1.0 if j % 2 == 0 else 0.72) + sin(ag * 23.0 + j * 1.7) * 0.1
						pts.append(Vector2(hx + (fj - 0.5) * 2.0 * hw * sc * 0.75, GROUND - hh * sc * tip * (1.0 - absf(fj - 0.5) * 0.6)))
					pts.append(Vector2(hx + hw * sc, GROUND + 1))
					L.draw_colored_polygon(pts, lc)
				L.draw_line(Vector2(hx - hw * 1.4, GROUND + 1), Vector2(hx + hw * 1.4, GROUND + 1), Color(0.15, 0.02, 0.02, life), 2.0)
			"streak":
				var p: Vector2 = e["p"]
				var hl: float = e["len"] * 0.5
				var th := 0.5 + 1.8 * life
				var sdv: Vector2 = e.get("dir", Vector2.RIGHT)  # along the thrust (level unless aimed)
				var sl := sdv * hl
				var sq := sdv.orthogonal() * th
				L.draw_colored_polygon(PackedVector2Array([p - sl, p + sq, p + sl, p - sq]),
					Color(0.7, 0.85, 1.0, life))
				L.draw_line(p - sl * 0.7, p + sl * 0.7, Color(1, 1, 1, life), 1.0)
			"spinaxe":
				# a thrown axe wheeling end over end: haft and a crescent head
				var sp8: Vector2 = e["p"]
				var sd8 := Vector2.from_angle(float(e["ang"]))
				var sq8 := sd8.orthogonal()
				var pl8: Dictionary = e["pal"]
				L.draw_line(sp8 - sd8 * 7.0, sp8 + sd8 * 7.0, pl8["grip"], 2.0)
				var hc8: Vector2 = sp8 + sd8 * 5.0
				L.draw_colored_polygon(PackedVector2Array([hc8 - sd8 * 2.0, hc8 + sq8 * 1.0 - sd8 * 3.0, hc8 + sq8 * 5.0 - sd8 * 4.0,
					hc8 + sq8 * 5.5 + sd8 * 1.0, hc8 + sq8 * 4.5 + sd8 * 4.0, hc8 + sq8 * 1.0 + sd8 * 2.0]), pl8["blade"])
				L.draw_circle(sp8, 9.0, Color(1.0, 0.85, 0.4, 0.15))
			"holycross":
				# a cross of light that swells and fades
				var cp: Vector2 = e["p"]
				var g := 1.0 + (1.0 - life) * 0.6
				for pass_i in 2:
					var wdt := (6.0 if pass_i == 0 else 3.0) * g
					var cc := Color(1, 0.92, 0.55, 0.35 * life) if pass_i == 0 else Color(1, 1, 0.95, life)
					L.draw_rect(Rect2(cp + Vector2(-wdt * 0.5, -16 * g), Vector2(wdt, 30 * g)), cc)
					L.draw_rect(Rect2(cp + Vector2(-10 * g, -7 * g - wdt * 0.5), Vector2(20 * g, wdt)), cc)
			"roar":
				# sound-wave arcs fanning out ahead of the open jaws
				var rp: Vector2 = e["p"]
				var c0 := 0.0 if e["facing"] > 0 else PI
				var rr := 6.0 + (1.0 - life) * 44.0
				L.draw_arc(rp, rr, c0 - 0.7, c0 + 0.7, 12, Color(1, 0.95, 0.8, life), 2.5)
				L.draw_arc(rp, rr * 0.65, c0 - 0.6, c0 + 0.6, 8, Color(1, 0.95, 0.8, life * 0.6), 1.0)
			"card":
				# a spinning calling card: white face, red pip
				var cp: Vector2 = e["p"]
				var sx := cos(e["age"] * 18.0) * 2.2
				L.draw_colored_polygon(PackedVector2Array([cp + Vector2(-sx, -3), cp + Vector2(sx, -3), cp + Vector2(sx, 3), cp + Vector2(-sx, 3)]), Color(0.98, 0.98, 1, life))
				if absf(sx) > 0.8:
					L.draw_rect(Rect2(cp - Vector2(0.5, 0.5), Vector2(1, 1)), Color(0.8, 0.1, 0.15, life))
			"bite":
				# upper and lower rows of fangs snapping shut
				var p: Vector2 = e["p"]
				var g := 7.0 * (1.0 - minf(1.0, e["age"] * 10.0)) + 1.0
				var tc := Color(1, 0.98, 0.9, life)
				for i in 4:
					var x := -6.0 + i * 4.0
					L.draw_colored_polygon(PackedVector2Array([p + Vector2(x - 1.5, -g - 3), p + Vector2(x + 1.5, -g - 3), p + Vector2(x, -g + 1)]), tc)
					L.draw_colored_polygon(PackedVector2Array([p + Vector2(x + 0.5, g + 3), p + Vector2(x + 3.5, g + 3), p + Vector2(x + 2, g - 1)]), tc)
				L.draw_line(p + Vector2(-8, -g - 3), p + Vector2(8, -g - 3), Color(0.6, 0.1, 0.1, life), 1.0)
				L.draw_line(p + Vector2(-8, g + 3), p + Vector2(8, g + 3), Color(0.6, 0.1, 0.1, life), 1.0)
			"slice":
				# one long cut that opens out fast: level, or along "ang"
				var p: Vector2 = e["p"]
				var g := Vector2.from_angle(float(e.get("ang", 0.0))) * minf(1.0, e["age"] * 14.0) * float(e.get("len", 48.0)) * 0.5
				L.draw_line(p - g * 1.2, p + g * 1.2, Color(0.6, 0.8, 1.0, life * 0.5), 4.0)
				L.draw_line(p - g, p + g, Color(1, 1, 1, life), 2.0)
			"harpoon":
				# the thrown harpoon on its rope, still tied to the rider's hand
				var hf: Fighter = e["f"]
				var hp3: Vector2 = e["p"]
				var hpal: Dictionary = e["pal"]
				var hand3: Vector2 = hf.position + Vector2(hf.facing * 10, float(e.get("hy", -50.0)))  # "hy": how high the hand is
				var hdir := (hp3 - hand3).normalized() if hp3.distance_to(hand3) > 1.0 else Vector2(hf.facing, 0)
				var hpp := Vector2(-hdir.y, hdir.x)
				var sag := hpp * (4.0 if e.get("slack", true) else 0.0)
				L.draw_polyline(PackedVector2Array([hand3, (hand3 + hp3) * 0.5 + sag, hp3 - hdir * 18.0]), hpal["rope"], 1.0)
				L.draw_line(hp3 - hdir * 18.0, hp3, Color(0.07, 0.04, 0.1), 2.5)
				L.draw_line(hp3 - hdir * 18.0, hp3, hpal["grip"], 1.5)
				L.draw_colored_polygon(PackedVector2Array([hp3 - hpp * 1.8, hp3 + hdir * 6.0, hp3 + hpp * 1.8, hp3 - hdir * 1.0]), hpal["blade"])
				L.draw_line(hp3 + hpp * 1.4, hp3 - hdir * 3.0 + hpp * 3.4, hpal["blade"], 1.0)
				L.draw_line(hp3 - hpp * 1.4, hp3 - hdir * 3.0 - hpp * 3.4, hpal["blade"], 1.0)
			"shuriken":
				# a spinning four-pointed throwing star
				var sp4: Vector2 = e["p"]
				var pts4 := PackedVector2Array()
				for i in 8:
					var r4 := 3.4 if i % 2 == 0 else 1.1
					pts4.append(sp4 + Vector2.from_angle(e["age"] * 30.0 + i * TAU / 8.0) * r4)
				L.draw_colored_polygon(pts4, Color(0.78, 0.82, 0.9))
				L.draw_circle(sp4, 0.6, Color(0.1, 0.1, 0.15))
			"log":
				# the substitution log left behind, dropping to the ground
				var lp: Vector2 = e["p"] + Vector2(0, minf(e["age"] * 60.0, 11.0))
				var la := minf(1.0, life * 2.0)
				L.draw_rect(Rect2(lp - Vector2(7, 3), Vector2(14, 6)), Color(0.45, 0.3, 0.17, la))
				L.draw_line(lp + Vector2(-6, -1), lp + Vector2(4, -1), Color(0.33, 0.21, 0.11, la), 1.0)
				L.draw_circle(lp + Vector2(7, 0), 3.0, Color(0.78, 0.62, 0.4, la))
				L.draw_circle(lp + Vector2(7, 0), 1.2, Color(0.55, 0.38, 0.22, la))
			"aegis_wall":
				# a tall painted shield standing on the ground ("h" raises it)
				var pp5: Vector2 = e["p"]
				var ph5: float = 17.0 * e["h"]
				var ppal: Dictionary = e["pal"]
				var pa := minf(1.0, life * 3.0)
				var pc6: Color = ppal["aegis"]
				pc6.a = pa
				var pc7: Color = ppal["aegis2"]
				pc7.a = pa
				L.draw_rect(Rect2(pp5.x - 6.0, pp5.y - ph5 - 1.0, 12.0, ph5 + 1.0), Color(0.07, 0.04, 0.1, pa))
				L.draw_rect(Rect2(pp5.x - 5.0, pp5.y - ph5, 10.0, ph5), pc6)
				if ph5 > 8.0:
					L.draw_rect(Rect2(pp5.x - 1.0, pp5.y - ph5 + 3.0, 2.0, ph5 - 6.0), pc7)
					L.draw_rect(Rect2(pp5.x - 4.0, pp5.y - ph5 * 0.62, 8.0, 2.0), pc7)
			"sunset":
				# the light goes low and orange over the whole field
				L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(1.0, 0.55, 0.15, 0.22 * float(e["a"])))
			"tumbleweed":
				# a dry tangle of brush rolling over and over
				var tp3: Vector2 = e["p"]
				var tsp: float = e["spin"]
				var twc := Color(0.62, 0.48, 0.28)
				L.draw_arc(tp3, 5.0, 0.0, TAU, 14, twc, 1.0)
				for i in 4:
					var ta := tsp + i * PI / 4.0
					L.draw_line(tp3 + Vector2.from_angle(ta) * 5.0, tp3 - Vector2.from_angle(ta) * 5.0, twc.darkened(0.15), 0.8)
				L.draw_arc(tp3, 2.6, tsp, tsp + PI * 1.5, 8, twc.lightened(0.15), 0.8)
			"spotlight":
				# a circus spotlight: a pale cone down from above onto a pool of
				# light on the ground
				var sp2: Vector2 = e["p"]
				var son: float = e["on"]
				if son > 0.01:
					L.draw_colored_polygon(PackedVector2Array([Vector2(sp2.x - 4, 0), Vector2(sp2.x + 4, 0), Vector2(sp2.x + 18, sp2.y),
						Vector2(sp2.x - 18, sp2.y)]), Color(1.0, 0.95, 0.75, 0.16 * son))
					var ell := PackedVector2Array()
					for i in 16:
						var ea2 := i * TAU / 16.0
						ell.append(sp2 + Vector2(cos(ea2) * 19.0, sin(ea2) * 4.0))
					L.draw_colored_polygon(ell, Color(1.0, 0.95, 0.75, 0.3 * son))
			"firehoop":
				# a circus hoop ringed with flickering flame
				var hp2: Vector2 = e["p"]
				var hs: float = e["s"]
				if hs > 0.01:
					var hpts := PackedVector2Array()
					for i in 21:
						var ha := i * TAU / 20.0
						hpts.append(hp2 + Vector2(cos(ha) * 4.5 * hs, sin(ha) * 13.0 * hs))
					L.draw_polyline(hpts, Color(0.55, 0.35, 0.2), 1.6)
					for i in 10:
						var ha2: float = i * TAU / 10.0 + e["age"] * 3.0
						var fq2 := hp2 + Vector2(cos(ha2) * 4.5 * hs, sin(ha2) * 13.0 * hs)
						var fl2: float = 1.6 + sin(e["age"] * 20.0 + i * 1.7) * 0.6
						L.draw_circle(fq2 + Vector2(0, -1.0), fl2 * hs, Color(1.0, 0.55, 0.1, 0.85))
						L.draw_circle(fq2 + Vector2(0, -1.4), fl2 * 0.5 * hs, Color(1.0, 0.95, 0.5, 0.9))
			"pumpkin":
				# a jack-o'-lantern trailing fire: ribbed orange rind, a stem, and
				# a carved grin glowing from within
				var pp: Vector2 = e["p"]
				var fl3: float = e["age"]
				for i in 3:
					L.draw_circle(pp + Vector2(-float(e.get("facing", 1.0)) * (2.0 + i * 2.2), -1.0 - i * 0.6), 2.4 - i * 0.6, Color(1.0, 0.55 + i * 0.12, 0.15, 0.7 - i * 0.18))
				L.draw_circle(pp, 3.6, Color(0.88, 0.47, 0.12))
				L.draw_line(pp + Vector2(-1.2, -3.2), pp + Vector2(-1.2, 3.2), Color(0.7, 0.33, 0.08), 0.6)
				L.draw_line(pp + Vector2(1.2, -3.2), pp + Vector2(1.2, 3.2), Color(0.7, 0.33, 0.08), 0.6)
				L.draw_line(pp + Vector2(0, -3.4), pp + Vector2(0.6, -5.0), Color(0.3, 0.45, 0.15), 1.0)
				var gl := Color(1.0, 0.92, 0.35, 0.8 + 0.2 * sin(fl3 * 30.0))
				L.draw_colored_polygon(PackedVector2Array([pp + Vector2(-2.2, -1.4), pp + Vector2(-0.8, -1.4), pp + Vector2(-1.5, -0.2)]), gl)
				L.draw_colored_polygon(PackedVector2Array([pp + Vector2(0.8, -1.4), pp + Vector2(2.2, -1.4), pp + Vector2(1.5, -0.2)]), gl)
				L.draw_colored_polygon(PackedVector2Array([pp + Vector2(-2.2, 0.8), pp + Vector2(2.2, 0.8), pp + Vector2(1.2, 2.2), pp + Vector2(-1.2, 2.2)]), gl)
			"foxfire":
				# a wisp of blue foxfire: a soft glow, a licking flame, a white heart
				var fp: Vector2 = e["p"]
				var fcl: Color = e.get("col", Color(0.42, 0.72, 1.0))
				var fla := clampf(life, 0.0, 1.0)
				var ffl: float = sin(e["age"] * 22.0 + fp.x) * 0.8
				var fsc: float = e.get("s", 1.0)
				L.draw_circle(fp, 6.0 * fsc, Color(fcl.r, fcl.g, fcl.b, 0.2 * fla))
				L.draw_colored_polygon(PackedVector2Array([fp + Vector2(-2.6, 0.6) * fsc, fp + Vector2(2.6, 0.6) * fsc,
					fp + Vector2(ffl, -7.0) * fsc]), Color(fcl.r, fcl.g, fcl.b, fla))
				L.draw_circle(fp + Vector2(0, 0.6) * fsc, 2.6 * fsc, Color(fcl.r, fcl.g, fcl.b, fla))
				L.draw_circle(fp + Vector2(0, 0.8) * fsc, 1.2 * fsc, Color(0.92, 0.97, 1.0, fla))
			"tombstone":
				# a weathered headstone pushing up out of the ground: a rounded
				# top, a carved cross, moss at the foot; "crack" splits it
				var tsp: Vector2 = e["p"]
				var tsh := 26.0 * float(e["rise"])
				var tsl := clampf(life, 0.0, 1.0)
				if tsh > 0.5:
					var tsw := 7.0
					var tst := GROUND - tsh
					var tpts := PackedVector2Array([Vector2(tsp.x - tsw, GROUND)])
					for k in 9:
						var aa := PI + PI * k / 8.0
						tpts.append(Vector2(tsp.x + cos(aa) * tsw, minf(GROUND, tst + tsw + sin(aa) * tsw)))
					tpts.append(Vector2(tsp.x + tsw, GROUND))
					L.draw_colored_polygon(tpts, Color(0.56, 0.57, 0.6, tsl))
					L.draw_polyline(tpts, Color(0.3, 0.3, 0.34, tsl), 1.0)
					if tsh > 16.0:
						L.draw_line(Vector2(tsp.x, tst + 5.0), Vector2(tsp.x, tst + 15.0), Color(0.32, 0.32, 0.36, tsl), 1.5)
						L.draw_line(Vector2(tsp.x - 3.0, tst + 8.0), Vector2(tsp.x + 3.0, tst + 8.0), Color(0.32, 0.32, 0.36, tsl), 1.5)
					L.draw_circle(Vector2(tsp.x - tsw + 1.5, GROUND - 1.5), 1.6, Color(0.36, 0.5, 0.26, tsl))
					L.draw_circle(Vector2(tsp.x + tsw - 2.0, GROUND - 1.0), 1.2, Color(0.36, 0.5, 0.26, tsl))
					if e.get("crack", false) and tsh > 20.0:
						L.draw_polyline(PackedVector2Array([Vector2(tsp.x + 2.0, tst + 1.0), Vector2(tsp.x - 1.0, tst + 9.0), Vector2(tsp.x + 2.0, tst + 15.0),
							Vector2(tsp.x - 2.0, tst + 22.0)]), Color(0.12, 0.12, 0.14, tsl), 1.0)
			"flask":
				# a thrown round-bottomed flask tumbling end over end, green
				# brew sloshing inside and a trail of bubbles behind it
				var fp: Vector2 = e["p"]
				var fr: float = e["rot"]
				var fn := Vector2.from_angle(fr)
				L.draw_line(fp + fn * 1.5, fp + fn * 5.0, Color(0.8, 0.92, 0.9), 1.6)
				L.draw_circle(fp, 2.8, Color(0.8, 0.92, 0.9))
				L.draw_circle(fp, 2.1, Color(0.48, 0.94, 0.38))
				L.draw_circle(fp + Vector2(-0.8, -0.8), 0.6, Color(1, 1, 1, 0.8))
				for k in 3:
					L.draw_circle(fp - Vector2(float(e.get("dir", 1.0)) * (4.0 + k * 3.0), -sin(e["age"] * 14.0 + k) * 1.5), 0.9 - k * 0.2, Color(0.6, 1.0, 0.5, 0.7 - k * 0.2))
			"clod":
				# a flung clod of grave earth, crumbs trailing off it
				var cp: Vector2 = e["p"]
				var cr: float = e["r"]
				var cc: Color = e.get("col", Color(0.36, 0.25, 0.16))
				L.draw_circle(cp, cr, cc)
				L.draw_circle(cp + Vector2(-cr * 0.3, -cr * 0.3), cr * 0.45, cc.lightened(0.25))
				for k in 3:
					L.draw_circle(cp + Vector2(-float(e.get("dir", 1.0)) * (cr + 1.5 + k * 2.0), sin(e["age"] * 20.0 + k) * 1.5), 0.8, Color(0.4, 0.3, 0.2, 0.8 - k * 0.2))
			"surf":
				# a breaking wave: it swells up behind p and curls over in front
				# of it, foam riding the crest
				var wp: Vector2 = e["p"]
				var wd: float = e["dir"]
				var wh: float = e["h"]
				var wla := clampf(life, 0.0, 1.0)
				if wh > 1.5:
					var top := PackedVector2Array()
					for i in 9:
						var u := i / 8.0
						top.append(Vector2(wp.x - wd * 30.0 * (1.0 - u), GROUND - wh * pow(sin(u * PI * 0.5), 2.0)))
					var wpoly := PackedVector2Array([Vector2(wp.x - wd * 30.0, GROUND)])
					wpoly.append_array(top)
					wpoly.append(Vector2(wp.x + wd * 9.0, GROUND - wh * 0.78))
					wpoly.append(Vector2(wp.x + wd * 4.0, GROUND - wh * 0.45))
					wpoly.append(Vector2(wp.x + wd * 6.0, GROUND))
					L.draw_colored_polygon(wpoly, Color(0.18, 0.48, 0.82, 0.78 * wla))
					L.draw_polyline(top, Color(0.6, 0.85, 1.0, 0.9 * wla), 1.4)
					for i in 5:
						var fq := Vector2(wp.x + wd * (5.0 - i * 2.4), GROUND - wh * (0.96 - i * 0.03)) + Vector2(sin(e["age"] * 18.0 + i) * 0.8, 0)
						L.draw_circle(fq, 1.8 - i * 0.2, Color(0.95, 0.98, 1.0, 0.9 * wla))
			"stone":
				# a sling stone: a small grey pebble with a pale glint; a power
				# shot leaves a whistling streak behind it
				var stp: Vector2 = e["p"]
				if e.get("power", false):
					var sv: Vector2 = e.get("dir", Vector2.RIGHT)
					for i in 4:
						L.draw_circle(stp - sv * (2.0 + i * 2.2), 1.4 - i * 0.25, Color(1.0, 0.95, 0.8, 0.5 - i * 0.11))
				var str2: float = e.get("r", 1.5)
				L.draw_circle(stp, str2, Color(0.55, 0.53, 0.5))
				L.draw_circle(stp + Vector2(-0.3, -0.3) * str2, str2 * 0.47, Color(0.82, 0.8, 0.76))
				if str2 > 2.5:
					L.draw_circle(stp + Vector2(0.35, 0.3) * str2, str2 * 0.25, Color(0.42, 0.4, 0.38))
			"snowball":
				# a lumpy ball of packed snow, rolling as it flies
				var sbp: Vector2 = e["p"]
				var sbr: float = e["r"]
				var sbs: float = e["spin"]
				L.draw_circle(sbp, sbr, Color(0.8, 0.87, 0.96))
				L.draw_circle(sbp + Vector2(-sbr * 0.22, -sbr * 0.22), sbr * 0.74, Color(0.96, 0.98, 1.0))
				for i in 3:
					L.draw_circle(sbp + Vector2.from_angle(sbs + i * 2.1) * sbr * 0.55, maxf(0.8, sbr * 0.16), Color(0.74, 0.82, 0.94))
			"vial":
				# a little glass vial of holy water, tumbling
				var vp: Vector2 = e["p"]
				var vsn: float = e["spin"]
				var vx2 := Vector2.from_angle(vsn) * 1.2
				var vy2 := Vector2.from_angle(vsn + PI / 2.0) * 2.2
				L.draw_colored_polygon(PackedVector2Array([vp - vx2 - vy2, vp + vx2 - vy2, vp + vx2 + vy2, vp - vx2 + vy2]), Color(0.6, 0.85, 1.0, 0.95))
				L.draw_line(vp - vy2, vp - vy2 * 1.6, Color(0.6, 0.4, 0.25), 1.2)
			"tentacle":
				# a tentacle out of the ground: tapering, swaying, curling toward
				# "side" by "curl", suckers along its inner edge
				var tb: Vector2 = e["p"]
				var tg: float = e["grow"]
				if tg > 0.01:
					var tl: float = float(e["len"]) * tg
					var tcol: Color = e["col"]
					var sd: float = e["side"]
					var cu := float(e.get("curl", 1.0))
					var tpts := PackedVector2Array()
					for i in 11:
						var u := i / 10.0
						var bend := sin(u * 2.6 + e["age"] * 4.0 + e["ph"]) * 4.0 * u + sd * u * u * 7.0 * cu
						tpts.append(tb + Vector2(bend, -tl * u * (1.0 - u * u * 0.15 * cu)))
					for i in 10:
						L.draw_line(tpts[i], tpts[i + 1], tcol, lerpf(3.4, 0.6, i / 10.0) * (0.6 + 0.4 * tg))
					for i in range(2, 9, 2):
						L.draw_circle(tpts[i] + Vector2(sd * 0.9, 0), 0.55, tcol.lightened(0.4))
					L.draw_line(tb + Vector2(-4, 0), tb + Vector2(4, 0), Color(0.08, 0.1, 0.08, 0.8), 1.5)
			"eldereye":
				# a vast eye opening in the sky: a sickly yellow, bloodshot
				# white, a green iris and a black slit pupil; "look" turns it
				var ep: Vector2 = e["p"]
				var eo: float = e["open"]
				if eo > 0.01:
					var erx := 30.0
					var ery := 13.0 * eo
					var eps := PackedVector2Array()
					for i in 24:
						var ea := i * TAU / 24.0
						eps.append(ep + Vector2(cos(ea) * erx, sin(ea) * ery))
					L.draw_circle(ep, erx * 1.15, Color(0.3, 0.9, 0.7, 0.12 * eo))
					L.draw_colored_polygon(eps, Color(0.78, 0.8, 0.5, 0.95))
					for i in 6:
						var va := i * 1.05 + 0.3
						L.draw_line(ep + Vector2(cos(va) * erx * 0.92, sin(va) * ery * 0.8), ep + Vector2(cos(va) * erx * 0.5, sin(va) * ery * 0.35),
							Color(0.65, 0.15, 0.15, 0.7), 0.6)
					var elk: Vector2 = e["look"]
					var ir := minf(ery, 10.0)
					L.draw_circle(ep + elk, ir, Color(0.16, 0.38, 0.3, 0.97))
					L.draw_rect(Rect2(ep + elk + Vector2(-1.2, -ir * 0.9), Vector2(2.4, ir * 1.8)), Color(0.02, 0.02, 0.02))
					eps.append(eps[0])
					L.draw_polyline(eps, Color(0.12, 0.05, 0.12), 1.5)
			"toadstool":
				# a giant red-capped toadstool: "grow" 0..1 raises it, "squash" flattens it
				var mp2: Vector2 = e["p"]
				var mg: float = e["grow"]
				var ms: float = e["squash"]
				if mg > 0.01:
					var shh := 12.0 * mg * (1.0 - ms * 0.35)
					var cw2 := 13.0 * mg * (1.0 + ms * 0.25)
					var chh := 8.0 * mg * (1.0 - ms * 0.3)
					L.draw_rect(Rect2(mp2 + Vector2(-3.0 * mg, -shh), Vector2(6.0 * mg, shh)), Color(0.95, 0.9, 0.8))
					L.draw_rect(Rect2(mp2 + Vector2(-3.0 * mg, -shh), Vector2(1.5 * mg, shh)), Color(0.82, 0.76, 0.66))
					var cap := PackedVector2Array()
					for i in 13:
						var a2 := PI + i * PI / 12.0
						cap.append(mp2 + Vector2(cos(a2) * cw2, -shh + sin(a2) * chh))
					L.draw_colored_polygon(cap, Color(0.85, 0.15, 0.12))
					L.draw_line(mp2 + Vector2(-cw2, -shh), mp2 + Vector2(cw2, -shh), Color(0.6, 0.08, 0.08), 1.0)
					for sp in [Vector2(-0.5, -0.45), Vector2(0.1, -0.72), Vector2(0.55, -0.32)]:
						L.draw_circle(mp2 + Vector2(sp.x * cw2, -shh + sp.y * chh), 1.5 * mg, Color(1, 1, 0.95))
			"loot":
				_draw_loot(L, e)
			"vine":
				# the dryad's thorned vine along the bezier a -> b -> c, grown
				# in as far as "grow" (0..1); "bloom" opens roses along it
				var va: Vector2 = e["a"]
				var vb: Vector2 = e["b"]
				var vc: Vector2 = e["c"]
				var vg := clampf(float(e["grow"]), 0.0, 1.0)
				var vl := clampf(life, 0.0, 1.0)
				if vg > 0.01:
					var vn := 14
					var vm := maxi(1, ceili(vn * vg))
					var vp := PackedVector2Array()
					for i in vm + 1:
						var k := minf(float(i) / vn, vg)
						vp.append(va.lerp(vb, k).lerp(vb.lerp(vc, k), k))
					var vw: float = e.get("w", 2.0)
					for i in vm:
						L.draw_line(vp[i], vp[i + 1], Color(0.08, 0.16, 0.06, vl), lerpf(vw, 0.8, float(i) / vn) + 1.0)
					for i in vm:
						L.draw_line(vp[i], vp[i + 1], Color(0.26, 0.52, 0.18, vl), lerpf(vw, 0.8, float(i) / vn))
						if vp[i].distance_to(vp[i + 1]) < 0.3:
							continue
						var vd := (vp[i + 1] - vp[i]).normalized()
						var vnn := Vector2(-vd.y, vd.x) * (1.0 if i % 4 < 2 else -1.0)
						if i % 2 == 1:
							L.draw_colored_polygon(PackedVector2Array([vp[i] - vd, vp[i] + vd, vp[i] + vnn * 2.4]), Color(0.9, 0.86, 0.68, vl))
						elif i % 4 == 2:
							L.draw_colored_polygon(PackedVector2Array([vp[i], vp[i] + vnn * 2.2 + vd * 1.2, vp[i] + vd * 3.2, vp[i] - vnn * 0.4 + vd * 1.4]),
								Color(0.4, 0.72, 0.26, vl))
					var vbl: float = e.get("bloom", 0.0)
					if vbl > 0.0:
						for i in range(3, vm + 1, 4):
							var vr := 2.4 * vbl
							L.draw_circle(vp[i], vr + 0.7, Color(0.45, 0.05, 0.14, vl))
							L.draw_circle(vp[i], vr, Color(0.94, 0.32, 0.48, vl))
							L.draw_circle(vp[i] + Vector2(-0.3, -0.3), vr * 0.45, Color(1.0, 0.76, 0.84, vl))
			"webline":
				# a strand of silk from a to b, sagging, with fine cross threads
				var wa: Vector2 = e["a"]
				var wb: Vector2 = e["b"]
				var wl := clampf(life, 0.0, 1.0)
				var wsg: float = e.get("sag", 4.0)
				var wn := 10
				var wprev := wa
				for i in range(1, wn + 1):
					var wf := float(i) / wn
					var wq := wa.lerp(wb, wf) + Vector2(0, sin(wf * PI) * wsg)
					L.draw_line(wprev, wq, Color(0.55, 0.58, 0.7, 0.5 * wl), 2.2)
					L.draw_line(wprev, wq, Color(0.95, 0.96, 1.0, wl), 1.0)
					if i % 3 == 0:
						L.draw_line(wq + Vector2(-1, -2), wq + Vector2(1, 2), Color(0.9, 0.92, 1.0, 0.7 * wl), 0.6)
					wprev = wq
			"web":
				# a splat of web: spokes and sagging rings round p, "r" across
				var wc: Vector2 = e["p"]
				var wr: float = e["r"]
				var wbl := clampf(life, 0.0, 1.0)
				var wcl := Color(0.95, 0.96, 1.0, 0.9 * wbl)
				for i in 8:
					var wd := Vector2.from_angle(i * TAU / 8.0 + 0.2)
					var wd2 := Vector2.from_angle((i + 1) * TAU / 8.0 + 0.2)
					L.draw_line(wc, wc + wd * wr, wcl, 0.8)
					for k in 3:
						var wrr := wr * (0.35 + k * 0.28)
						var wm := (wd + wd2).normalized() * wrr * 0.78
						L.draw_line(wc + wd * wrr, wc + wm, wcl, 0.7)
						L.draw_line(wc + wm, wc + wd2 * wrr, wcl, 0.7)
			"cocoon":
				# silk wound round the foe from the feet up, as far as "grow"
				var ocp: Vector2 = e["p"]
				var og := clampf(float(e["grow"]), 0.0, 1.0)
				var ow: float = e.get("w", 9.0)
				var oh: float = e.get("h", 36.0)
				var ol := clampf(life, 0.0, 1.0)
				if og > 0.02:
					var opts := PackedVector2Array()
					for i in 9:
						var of := og * i / 8.0
						opts.append(ocp + Vector2(-ow * (0.55 + 0.45 * sin(minf(1.0, of * 1.05) * PI)), 1.0 - oh * of))
					for i in range(8, -1, -1):
						var of := og * i / 8.0
						opts.append(ocp + Vector2(ow * (0.55 + 0.45 * sin(minf(1.0, of * 1.05) * PI)), 1.0 - oh * of))
					L.draw_colored_polygon(opts, Color(0.84, 0.86, 0.93, (0.45 + 0.45 * og) * ol))
					var on := int(og * 11.0)
					for i in on:
						var oy := 1.0 - oh * (i + 0.5) / 11.0
						var oxw := ow * (0.55 + 0.45 * sin((i + 0.5) / 11.0 * PI))
						var osl := 2.0 if i % 2 == 0 else -2.0
						L.draw_line(ocp + Vector2(-oxw, oy - osl), ocp + Vector2(oxw, oy + osl), Color(1, 1, 1, 0.9 * ol), 0.8)
			"film":
				# a shaky old film frame over the whole field: sepia, scratches,
				# corner marks, a blinking REC
				var fa := clampf(life, 0.0, 1.0)
				L.draw_rect(Rect2(0, 20, W, PANEL_Y - 20), Color(0.5, 0.38, 0.18, 0.34 * fa))
				for i in 40:
					var fq := Vector2(rng.randf_range(0, W), rng.randf_range(20, PANEL_Y - 1))
					L.draw_rect(Rect2(fq, Vector2(1, 1)), Color(1, 1, 0.9, 0.4 * fa) if i % 2 == 0 else Color(0.1, 0.05, 0, 0.5 * fa))
				var fx1 := rng.randf_range(10, W - 10)
				L.draw_line(Vector2(fx1, 20), Vector2(fx1 + 1, PANEL_Y), Color(1, 1, 0.9, 0.25 * fa), 1.0)
				var fw := Color(1, 1, 1, 0.9 * fa)
				for fc2 in [Vector2(14, 32), Vector2(W - 14, 32), Vector2(14, PANEL_Y - 8), Vector2(W - 14, PANEL_Y - 8)]:
					var fcv: Vector2 = fc2
					var fsx := 10.0 if fcv.x < W * 0.5 else -10.0
					var fsy := 8.0 if fcv.y < 90.0 else -8.0
					L.draw_line(fcv, fcv + Vector2(fsx, 0), fw, 1.0)
					L.draw_line(fcv, fcv + Vector2(0, fsy), fw, 1.0)
				if fmod(e["age"], 0.5) < 0.3:
					L.draw_circle(Vector2(22, 41), 2.2, Color(1, 0.15, 0.1, fa))
				_text(L, "REC", Vector2(28, 39), 1, fw)
				_text(L, "1967", Vector2(W - 36, 39), 1, fw)
			"rosewindow":
				# a rose window of stained glass, lit from behind: "grow" 0..1 lights
				# it ring by ring from the middle, "crack" 0..1 runs cracks across it
				var wp: Vector2 = e["p"]
				var wr: float = e["r"]
				var wg: float = e["grow"]
				var wc: float = e["crack"]
				var glass := [Color(0.95, 0.25, 0.3), Color(0.25, 0.5, 1.0), Color(1.0, 0.8, 0.25), Color(0.3, 0.85, 0.45), Color(0.75, 0.4, 1.0)]
				var lead := Color(0.1, 0.08, 0.14, clampf(wg * 2.0, 0.0, 1.0))
				L.draw_circle(wp, wr * 1.3, Color(1.0, 0.95, 0.75, 0.1 * wg))
				L.draw_circle(wp, wr, Color(0.1, 0.08, 0.14, 0.85 * clampf(wg * 2.0, 0.0, 1.0)))
				var shim := 0.06 * sin(e["age"] * 5.0)
				for ring in 2:
					# two rings of petals, the outer ones twice as many
					var lit := clampf(wg * 3.0 - 1.0 - ring, 0.0, 1.0)
					if lit <= 0.0:
						continue
					var wn := 8 * (ring + 1)
					var r0 := wr * (0.28 if ring == 0 else 0.62)
					var r1 := wr * (0.58 if ring == 0 else 0.93)
					for i in wn:
						var a0 := TAU * (i + 0.08) / wn
						var a1 := TAU * (i + 0.92) / wn
						var am := (a0 + a1) * 0.5
						var pc: Color = glass[(i * 2 + ring) % glass.size() if ring == 0 else (i + i / 5) % glass.size()]
						pc = pc.lightened(0.12 + shim + 0.5 * wc)
						pc.a = 0.92 * lit
						L.draw_colored_polygon(PackedVector2Array([wp + Vector2.from_angle(a0) * r0, wp + Vector2.from_angle(a0) * (r1 * 0.9), wp + Vector2.from_angle(am) * r1,
							wp + Vector2.from_angle(a1) * (r1 * 0.9), wp + Vector2.from_angle(a1) * r0]), pc)
				var mid := clampf(wg * 3.0, 0.0, 1.0)
				L.draw_circle(wp, wr * 0.24, Color(1.0, 0.95, 0.7, mid))
				L.draw_line(wp + Vector2(0, -wr * 0.2), wp + Vector2(0, wr * 0.2), Color(0.85, 0.3, 0.3, mid), 1.6)
				L.draw_line(wp + Vector2(-wr * 0.14, -wr * 0.05), wp + Vector2(wr * 0.14, -wr * 0.05), Color(0.85, 0.3, 0.3, mid), 1.6)
				L.draw_arc(wp, wr, 0.0, TAU, 40, lead, 2.4)
				L.draw_arc(wp, wr * 0.6, 0.0, TAU, 32, lead, 1.2)
				if wc > 0.0:
					for i in 7:
						var cq := wp
						var ca := TAU * i / 7.0 + 0.3
						for j in 4:
							var cn := cq + Vector2.from_angle(ca + (0.5 if (i + j) % 2 == 0 else -0.5)) * wr * 0.28 * wc
							L.draw_line(cq, cn, Color(1, 1, 1, 0.95), 1.0)
							cq = cn
			"pane":
				# a long splinter of stained glass, glowing, its point along "ang"
				var np: Vector2 = e["p"]
				var nd := Vector2.from_angle(e["ang"])
				var nx := Vector2(-nd.y, nd.x)
				var nl: float = e["len"]
				var nc: Color = e["col"]
				L.draw_line(np - nd * nl * 0.5, np + nd * nl * 0.65, Color(nc.r, nc.g, nc.b, 0.3 * life), 6.0)
				L.draw_colored_polygon(PackedVector2Array([np + nd * nl * 0.6, np + nx * 2.2, np - nd * nl * 0.4, np - nx * 2.2]), Color(0.1, 0.08, 0.14, life))
				L.draw_colored_polygon(PackedVector2Array([np + nd * nl * 0.5, np + nx * 1.5, np - nd * nl * 0.3, np - nx * 1.5]), Color(nc.r, nc.g, nc.b, life))
				L.draw_line(np - nd * nl * 0.2, np + nd * nl * 0.4, nc.lightened(0.6), 0.7)
			"goldpalm":
				# a colossal open palm of golden light, fingers up, "r" its scale
				var gp: Vector2 = e["p"]
				var gr: float = e["r"]
				var ga := clampf(life, 0.0, 1.0)
				var gd := float(e.get("dir", 1))
				var G := func(x: float, y: float) -> Vector2: return gp + Vector2(x * gd, y) * gr
				for pass_i in 2:
					var gc := Color(0.75, 0.42, 0.05, 0.85 * ga) if pass_i == 0 else Color(1.0, 0.82, 0.32, 0.9 * ga)
					var gg := 1.2 if pass_i == 0 else 0.0
					for fi in [[-5.4, -6.0, -7.4, -15.0], [-1.9, -7.4, -2.4, -18.6], [1.8, -7.4, 2.2, -18.0], [5.2, -6.0, 6.6, -14.4], [6.0, 3.0, 11.6, -3.8]]:
						var gq0: Vector2 = G.call(fi[0], fi[1])
						var gq1: Vector2 = G.call(fi[2], fi[3])
						L.draw_line(gq0, gq1, gc, 3.2 * gr + gg * 2.0)
						L.draw_circle(gq1, 1.6 * gr + gg, gc)
					var gb := PackedVector2Array()
					for i in 14:
						var gan := i * TAU / 14.0
						gb.append(G.call(cos(gan) * 7.4, sin(gan) * 8.0) + Vector2(cos(gan) * gd, sin(gan)) * gg)
					L.draw_colored_polygon(gb, gc)
				var gi := Color(1.0, 0.97, 0.8, ga)
				L.draw_arc(G.call(0.0, 0.0), 4.0 * gr, 0.0, TAU, 24, gi, 1.0)
				for i in 8:
					var gan: float = i * TAU / 8.0 + e["age"] * 1.5
					L.draw_line(G.call(cos(gan) * 1.2, sin(gan) * 1.2), G.call(cos(gan) * 4.0, sin(gan) * 4.0), gi, 0.8)
				L.draw_line(G.call(-6.0, -3.6), G.call(5.6, -4.6), Color(0.8, 0.5, 0.1, 0.7 * ga), 0.8)
			"ghostship":
				# a drowned galleon made of green mist: "p" the middle of its
				# waterline, "dir" the way it faces, "a" how far it has faded in
				var gp: Vector2 = e["p"]
				var gd: float = e["dir"]
				var gt: float = e["age"]
				var ga: float = clampf(float(e["a"]), 0.0, 1.0) * clampf(life, 0.0, 1.0)
				var G := func(x: float, y: float) -> Vector2: return gp + Vector2(x * gd, y + sin(gt * 1.6 + x * 0.01) * 1.5)
				var hl := Color(0.1, 0.34, 0.28, 0.85 * ga)
				var rim := Color(0.5, 1.0, 0.75, 0.9 * ga)
				var sl := Color(0.5, 0.95, 0.75, 0.42 * ga)
				for m in [[-30.0, 52.0, 13.0], [0.0, 66.0, 17.0], [28.0, 50.0, 12.0]]:
					var mx: float = m[0]
					var mh: float = m[1]
					var mw: float = m[2]
					L.draw_line(G.call(mx, -12.0), G.call(mx, -mh), rim, 1.2)
					for k in 2:
						var y0: float = -mh + 5.0 + k * (mh - 18.0) * 0.5
						var y1: float = y0 + (mh - 18.0) * 0.44
						# a torn sail, bellied by a wind nobody else can feel
						L.draw_colored_polygon(PackedVector2Array([G.call(mx - mw, y0), G.call(mx + mw, y0), G.call(mx + mw + 5.0, (y0 + y1) * 0.5), G.call(mx + mw * 0.9, y1),
							G.call(mx + mw * 0.3, y1 - 4.0), G.call(mx - mw * 0.2, y1 + 1.0), G.call(mx - mw * 0.9, y1 - 2.0)]), sl)
						L.draw_line(G.call(mx - mw - 1.0, y0), G.call(mx + mw + 1.0, y0), rim, 1.0)
				L.draw_line(G.call(44.0, -17.0), G.call(64.0, -27.0), rim, 1.2)
				L.draw_colored_polygon(PackedVector2Array([G.call(0.0, -66.0), G.call(-13.0, -64.0), G.call(-11.0, -61.0), G.call(-13.0, -57.0), G.call(0.0, -58.0)]), Color(0.05, 0.15, 0.13, 0.9 * ga))
				L.draw_circle(G.call(-5.0, -61.6), 1.6, rim)
				var hull := PackedVector2Array([G.call(-54.0, -26.0), G.call(-36.0, -22.0), G.call(-32.0, -13.0), G.call(28.0, -12.0), G.call(50.0, -18.0), G.call(40.0, 2.0), G.call(-46.0, 2.0)])
				L.draw_colored_polygon(hull, hl)
				hull.append(hull[0])
				L.draw_polyline(hull, rim, 1.0)
				for i in 5:
					var pq: Vector2 = G.call(-26.0 + i * 12.5, -6.0)
					L.draw_rect(Rect2(pq - Vector2(2, 2), Vector2(4, 4)), Color(0.02, 0.08, 0.07, ga))
					L.draw_line(pq, pq + Vector2(gd * 3.5, 0), rim, 1.4)
				for i in 9:
					L.draw_circle(gp + Vector2(-60.0 + i * 15.0 + sin(gt * 1.3 + i) * 5.0, 3.0 + (i % 3) * 2.0), 8.0, Color(0.6, 1.0, 0.85, 0.13 * ga))
			"ghostball":
				# a cannonball with the grave's light round it
				var bq: Vector2 = e["p"]
				var bv: Vector2 = e["v"]
				for i in 4:
					L.draw_circle(bq - bv * (i + 1) * 0.5, 3.4 - i * 0.6, Color(0.4, 1.0, 0.7, 0.35 - i * 0.07))
				L.draw_circle(bq, 4.0, Color(0.45, 1.0, 0.75, 0.9))
				L.draw_circle(bq, 2.8, Color(0.06, 0.1, 0.1))
				L.draw_circle(bq + Vector2(-1, -1), 0.8, Color(0.7, 1.0, 0.85))
			"pirateskull":
				# the skeleton pirate's head, hat and all, off on its own: "rot"
				# tumbles it, "jaw" 0..1 drops the jaw, "dir" the way it looks
				var kp: Vector2 = e["p"]
				var kd: float = e["dir"]
				var kr: float = e["rot"]
				var kj: float = e["jaw"]
				var kl: Dictionary = e["pal"]
				var K := func(x: float, y: float) -> Vector2: return kp + Vector2(x * kd, y).rotated(kr) * 1.35
				for pass_i in 2:
					var ink := pass_i == 0
					var gr := 0.8 if ink else 0.0
					var dark := Color(0.07, 0.04, 0.1)
					L.draw_circle(K.call(-0.3, -0.6), (3.2 + gr) * 1.35, dark if ink else Color(kl["skin"]))
					L.draw_line(K.call(0.4, 1.5), K.call(3.4, 1.3), dark if ink else Color(kl["skin"]), 2.8 + gr * 2.0)
					L.draw_line(K.call(0.0, 2.8 + kj * 2.4), K.call(3.0, 3.1 + kj * 3.0), dark if ink else Color(kl["bone2"]), 2.0 + gr * 2.0)
					if not ink:
						for i in 4:
							L.draw_line(K.call(0.4 + i * 0.8, 3.6 + kj * 2.6), K.call(-0.2 + i * 0.8, 7.0 + kj * 2.6 + (i % 2)), kl["weed"], 1.2)
						for i in 3:
							L.draw_line(K.call(-2.6 - i * 1.8, -4.6 - i * 1.0 + i * i * 0.6), K.call(-4.4 - i * 1.8, -5.6 - i * 0.4 + i * i * 0.6), kl["plume"], 2.6 - i * 0.5)
					L.draw_colored_polygon(PackedVector2Array([K.call(-6.4 - gr, -1.4 + gr), K.call(-4.6, -6.0 - gr), K.call(0.8, -7.0 - gr), K.call(3.4, -5.6 - gr), K.call(6.2 + gr, -3.2), K.call(3.0, -2.2 + gr)]),
						dark if ink else Color(kl["hat"]))
				L.draw_line(K.call(-6.2, -1.5), K.call(3.0, -2.3), kl["gold"], 1.0)
				L.draw_line(K.call(3.0, -2.3), K.call(6.0, -3.2), kl["gold"], 1.0)
				L.draw_circle(K.call(1.0, -4.6), 1.2, kl["skin"])
				L.draw_circle(K.call(1.8, -0.4), 1.6, Color(0.06, 0.04, 0.07))
				L.draw_circle(K.call(1.9, -0.4), 0.9, kl["eye"])
			"thread":
				# a surgeon's thread through every point of "pts"
				var tp8: Array = e["pts"]
				var tc8 := Color(0.95, 0.25, 0.3, clampf(life, 0.0, 1.0))
				for i in range(1, tp8.size()):
					L.draw_line(tp8[i - 1], tp8[i], Color(0.2, 0.03, 0.06, 0.6 * tc8.a), 2.2)
					L.draw_line(tp8[i - 1], tp8[i], tc8, 1.0)
			"needle":
				# a needle in flight, point first along "ang"
				var np: Vector2 = e["p"]
				var nd := Vector2.from_angle(float(e["ang"]))
				var nn := Vector2(-nd.y, nd.x)
				L.draw_line(np - nd * 7.0, np, Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(np - nd * 7.0 + nn, np - nd * 3.0, Color(0.85, 0.9, 0.96), 1.2)
				L.draw_line(np - nd * 3.0, np, Color(1, 1, 1), 1.2)
			"flysword":
				# a sword flying by itself, "p" its middle and "ang" the way it
				# points: the jian, or ("ghost") a blade of nothing but light
				var fs: Vector2 = e["p"]
				var fd9 := Vector2.from_angle(float(e["ang"]))
				var fn9 := Vector2(-fd9.y, fd9.x)
				var fz: float = e.get("s", 1.0)
				var fgh: bool = e.get("ghost", false)
				var fa9 := clampf(life, 0.0, 1.0) * float(e.get("a", 1.0))
				var fc9: Color = e.get("col", Color(0.6, 0.85, 1.0))
				L.draw_line(fs - fd9 * 13.0 * fz, fs + fd9 * 14.0 * fz, Color(fc9.r, fc9.g, fc9.b, 0.32 * fa9), 6.0 * fz)
				if not fgh:
					L.draw_line(fs - fd9 * 12.5 * fz, fs + fd9 * 13.5 * fz, Color(0.07, 0.04, 0.1, fa9), 3.4 * fz)
				L.draw_colored_polygon(PackedVector2Array([fs - fd9 * 7.0 * fz + fn9 * 1.2 * fz, fs + fd9 * 10.0 * fz + fn9 * fz, fs + fd9 * 13.0 * fz, fs + fd9 * 10.0 * fz - fn9 * fz, fs - fd9 * 7.0 * fz - fn9 * 1.2 * fz]),
					Color(0.94, 0.97, 1.0, fa9))
				L.draw_line(fs - fd9 * 7.0 * fz - fn9 * 2.6 * fz, fs - fd9 * 7.0 * fz + fn9 * 2.6 * fz, Color(0.85, 0.9, 1.0, fa9) if fgh else Color(0.8, 0.74, 0.5, fa9), 1.4 * fz)
				L.draw_line(fs - fd9 * 12.0 * fz, fs - fd9 * 7.0 * fz, Color(fc9.r, fc9.g, fc9.b, fa9) if fgh else Color(0.2, 0.28, 0.42, fa9), 1.6 * fz)
			"bamboo":
				# a tall stalk of bamboo: "x" its foot, "h" its height, "grow"
				# 0..1, "bend" how far the tip leans, "cut" 0..1 slides the top
				# off a slanting cut and lets it fall
				var mbh: float = float(e["h"]) * clampf(float(e["grow"]), 0.0, 1.0)
				var mbx: float = e["x"]
				var mbb: float = e["bend"]
				var mbc: float = e["cut"]
				var mbp: float = e["ph"]
				var mbl := clampf(life, 0.0, 1.0)
				var cu := 0.42
				var cg := Color(0.42, 0.66, 0.3, mbl) if int(mbp) % 2 == 0 else Color(0.34, 0.56, 0.28, mbl)
				var Q := func(u: float) -> Vector2:
					var q := Vector2(mbx + mbb * u * u, GROUND + 1.0 - mbh * u + absf(mbb) * 0.25 * u * u)
					if mbc > 0.0 and u > cu:
						q += Vector2(signf(mbb + 0.1) * (6.0 * minf(1.0, mbc * 3.0) + 26.0 * mbc * mbc * u), 4.0 * minf(1.0, mbc * 3.0) + 110.0 * mbc * mbc)
					return q
				for i in 8:
					var u0 := float(i) / 8.0
					var u1 := float(i + 1) / 8.0
					if mbc > 0.0 and u0 < cu and u1 > cu:
						u1 = cu - 0.01
					var q0: Vector2 = Q.call(u0)
					var q1: Vector2 = Q.call(u1)
					L.draw_line(q0, q1, Color(0.08, 0.14, 0.08, mbl), 4.4 - i * 0.22)
					L.draw_line(q0, q1, cg, 2.8 - i * 0.18)
					L.draw_line(q0 + Vector2(-0.7, 0), q1 + Vector2(-0.6, 0), cg.lightened(0.3), 0.7)
					L.draw_line(q1 + Vector2(-2.0, 0), q1 + Vector2(2.0, 0), cg.darkened(0.35), 1.0)
					if i >= 4 and mbh > 20.0:
						for s in [-1.0, 1.0]:
							var lv := Vector2(s * 9.0, 3.5 + sin(float(e["age"]) * 3.0 + i + s + mbp) * 1.6)
							L.draw_colored_polygon(PackedVector2Array([q1, q1 + lv * 0.5 + Vector2(0, -1.6), q1 + lv, q1 + lv * 0.5 + Vector2(0, 1.0)]), cg.lightened(0.1))
			"redmist":
				# the berserker's red mist: the whole field washed in blood-red
				L.draw_rect(Rect2(-8, -8, W + 16, PANEL_Y + 8), Color(0.75, 0.05, 0.05, 0.32 * minf(1.0, life * 2.0)))
			"coin":
				# a spinning gold coin: a disc that narrows to an edge and back
				var cp9: Vector2 = e["p"]
				var cw := 0.6 + absf(cos(e["spin"])) * 1.8
				var ca := minf(1.0, life * 2.5)
				L.draw_rect(Rect2(cp9 - Vector2(cw * 0.5, 1.2), Vector2(cw, 2.4)), Color(1.0, 0.82, 0.25, ca))
				if cw > 1.6:
					L.draw_rect(Rect2(cp9 - Vector2(0.4, 0.8), Vector2(0.8, 0.8)), Color(1, 1, 0.8, ca))
			"ofuda":
				# a paper talisman: a white slip with a red stroke of script
				var op: Vector2 = e["p"]
				var orot: float = e["rot"]
				var oa := minf(1.0, life * 2.0)
				var ox := Vector2.from_angle(orot) * 1.3
				var oy := Vector2.from_angle(orot + PI / 2.0) * 2.8
				var gl: float = e["glow"]
				if gl > 0.0:
					L.draw_circle(op, 4.0 + gl * 3.0, Color(1, 0.95, 0.7, 0.35 * gl * oa))
				L.draw_colored_polygon(PackedVector2Array([op - ox - oy, op + ox - oy, op + ox + oy, op - ox + oy]), Color(0.98, 0.96, 0.9, oa))
				L.draw_line(op - oy * 0.7, op + oy * 0.6, Color(0.8, 0.1, 0.12, oa), 0.7)
			"tether":
				# a copper wire between bow and foe; lightning crawling down it
				var tp0: Vector2 = e["p0"]
				var tp1: Vector2 = e["p1"]
				var zp: float = e["zap"]
				L.draw_line(tp0, tp1, Color(0.85, 0.5, 0.25, minf(1.0, life * 2.0)), 0.8)
				if zp > 0.01:
					var nrm := (tp1 - tp0).normalized().orthogonal()
					var zz := PackedVector2Array()
					for i in 13:
						var u := i / 12.0
						var j := 0.0 if i == 0 or i == 12 else sin(e["age"] * 70.0 + i * 2.3) * 3.5 * zp
						zz.append(tp0.lerp(tp1, u) + nrm * j)
					L.draw_polyline(zz, Color(0.55, 0.8, 1.0, minf(1.0, zp * 1.5)), 1.6)
					L.draw_polyline(zz, Color(1, 1, 1, zp), 0.6)
			"groundseal":
				# a summoning seal laid flat on the ground: a double ring, a
				# five-pointed star and rune ticks, turning slowly
				var gp: Vector2 = e["p"]
				var gr: float = e["r"]
				var go: float = e["rot"]
				var gc: Color = e["col"]
				gc.a = clampf(life, 0.0, 1.0)
				L.draw_set_transform(gp + Vector2(0, -1), 0.0, Vector2(1, 0.35))
				L.draw_circle(Vector2.ZERO, gr, Color(gc.r * 0.4, gc.g * 0.2, gc.b * 0.5, gc.a * 0.35))
				L.draw_arc(Vector2.ZERO, gr, 0.0, TAU, 40, gc, 1.5)
				L.draw_arc(Vector2.ZERO, gr * 0.82, 0.0, TAU, 36, gc, 1.0)
				var gst := PackedVector2Array()
				for i in 6:
					gst.append(Vector2.from_angle(go + ((i * 2) % 5) * TAU / 5.0 - PI / 2.0) * gr * 0.8)
				L.draw_polyline(gst, gc, 1.0)
				for i in 10:
					var gra := -go * 0.7 + i * TAU / 10.0
					L.draw_line(Vector2.from_angle(gra) * gr * 0.84, Vector2.from_angle(gra) * gr * 0.97, gc, 1.0)
				L.draw_set_transform(Vector2.ZERO)
			"shadowhand":
				# a vast shadow hand reaching up out of the ground: a forearm, a
				# palm, four clawed fingers and a thumb that close as "grip" rises
				var shp: Vector2 = e["p"]
				var shr: float = e["rise"]
				var shg: float = e["grip"]
				var dk := Color(0.12, 0.04, 0.18, 0.9)
				var rim := Color(0.7, 0.35, 1.0, 0.9)
				var palm := shp + Vector2(0, -30.0 * shr)
				var arm := PackedVector2Array([shp + Vector2(-7, 0), shp + Vector2(7, 0), palm + Vector2(6, 4), palm + Vector2(-6, 4)])
				L.draw_colored_polygon(arm, rim)
				L.draw_colored_polygon(PackedVector2Array([shp + Vector2(-6, 0), shp + Vector2(6, 0), palm + Vector2(5, 4), palm + Vector2(-5, 4)]), dk)
				L.draw_circle(palm, 7.0 * maxf(shr, 0.2), rim)
				L.draw_circle(palm, 6.0 * maxf(shr, 0.2), dk)
				for k in 2:
					for i in 5:
						var u := i - 2.0
						var fb := palm + Vector2(u * 3.2, -4.0)
						var tip_o := fb + Vector2(u * 2.4, -15.0) * shr
						var tip_c := palm + Vector2(u * 1.6, 9.0)
						if i == 0:
							fb = palm + Vector2(-6.0, 1.0)
							tip_o = fb + Vector2(-8.0, -6.0) * shr
							tip_c = palm + Vector2(-1.0, 7.0)
						var ft := tip_o.lerp(tip_c, shg)
						var fm := fb.lerp(ft, 0.5) + Vector2(0, -5.0 * shg)
						var w2 := 4.4 if k == 0 else 2.8
						var fc2 := rim if k == 0 else dk
						L.draw_line(fb, fm, fc2, w2)
						L.draw_line(fm, ft, fc2, w2 * 0.85)
						if k == 1:
							L.draw_circle(ft, 1.0, Color(0.85, 0.6, 1.0, 0.95))
			"page":
				# a torn page of the grimoire, scrawled with glyphs, catching
				# violet fire as "burn" rises
				# ("gcol" recolours the glyphs and the fire: the magister's pages
				# shine gold instead)
				var pgp: Vector2 = e["p"]
				var pgb: float = e["burn"]
				var pgc: Color = e.get("gcol", Color(0.7, 0.35, 1.0))
				var pga := clampf(life * 3.0, 0.0, 1.0)
				var ux := Vector2.from_angle(e["rot"]) * 2.6
				var uy := Vector2.from_angle(e["rot"] + PI / 2.0) * 3.4
				if pgb > 0.0:
					L.draw_circle(pgp, 5.0 + pgb * 3.0, Color(pgc.r, pgc.g, pgc.b, 0.25 * pgb * pga))
				var ppc := Color(0.9, 0.84, 0.64).lerp(Color(0.35, 0.2, 0.4) if not e.has("gcol") else Color(1.0, 0.98, 0.9), pgb * 0.6)
				ppc.a = pga
				L.draw_colored_polygon(PackedVector2Array([pgp - ux - uy, pgp + ux - uy, pgp + ux + uy, pgp - ux + uy]), ppc)
				for i in 3:
					var gy := uy * (-0.55 + i * 0.5)
					L.draw_line(pgp - ux * 0.6 + gy, pgp + ux * 0.5 + gy, Color(pgc.r * 0.75, pgc.g * 0.55, pgc.b * 0.8, pga), 0.6)
				if pgb > 0.0:
					for i in 5:
						var pfa: float = i * TAU / 5.0 + e["age"] * 6.0
						L.draw_circle(pgp + Vector2.from_angle(pfa) * 3.6, 0.8 + pgb * 1.2, Color(pgc.r, pgc.g, pgc.b, 0.75 * pgb * pga).lightened(0.2))
			"tide":
				# a breaking wave: a sloped back rising to a curling crest at "x"
				# (facing "dir"), "h" tall, foam along its lip and spray
				var tx: float = e["x"]
				var tdir := float(e["dir"])
				var th: float = e["h"]
				var tl := clampf(life, 0.0, 1.0)
				var gy := GROUND + 2.0
				var wave := PackedVector2Array([Vector2(tx - tdir * 70.0, gy), Vector2(tx - tdir * 40.0, gy - th * 0.35), Vector2(tx - tdir * 16.0, gy - th * 0.8),
					Vector2(tx - tdir * 4.0, gy - th), Vector2(tx + tdir * 6.0, gy - th * 0.92), Vector2(tx + tdir * 8.0, gy - th * 0.7),
					Vector2(tx + tdir * 3.0, gy - th * 0.62), Vector2(tx + tdir * 4.0, gy)])
				L.draw_colored_polygon(wave, Color(0.15, 0.45, 0.75, 0.8 * tl))
				var inner := PackedVector2Array([Vector2(tx - tdir * 50.0, gy), Vector2(tx - tdir * 26.0, gy - th * 0.4), Vector2(tx - tdir * 8.0, gy - th * 0.7),
					Vector2(tx, gy)])
				L.draw_colored_polygon(inner, Color(0.3, 0.65, 0.9, 0.7 * tl))
				L.draw_polyline(PackedVector2Array([Vector2(tx - tdir * 16.0, gy - th * 0.8), Vector2(tx - tdir * 4.0, gy - th), Vector2(tx + tdir * 6.0, gy - th * 0.92),
					Vector2(tx + tdir * 8.0, gy - th * 0.7)]), Color(0.92, 0.98, 1.0, tl), 2.0)
				for k in 4:
					var fp := Vector2(tx + tdir * (2.0 + sin(e["age"] * 9.0 + k) * 4.0), gy - th - 2.0 - k * 1.5)
					L.draw_circle(fp, 1.2, Color(0.92, 0.98, 1.0, 0.7 * tl))
			"coil":
				# the lamia's tail wound round the foe: three thick loops at
				# body height, "squeeze" pulling them tight
				var cp: Vector2 = e["p"]
				var cl := clampf(life, 0.0, 1.0)
				var cpal: Dictionary = e["pal"]
				var ctc: Color = cpal["tail"]
				var cbc: Color = cpal["belly"]
				ctc.a = cl
				cbc.a = cl
				var sq := 1.0 - float(e.get("squeeze", 0.0)) * 0.25
				for k in 3:
					var cy := cp.y - 8.0 - k * 9.0
					var rx := (10.0 - k * 0.8) * sq
					L.draw_arc(Vector2(cp.x, cy), rx, deg_to_rad(-10), deg_to_rad(190), 14, ctc, 4.0)
					L.draw_arc(Vector2(cp.x, cy + 1.0), rx, deg_to_rad(20), deg_to_rad(160), 10, cbc, 1.2)
			"heart":
				# a heart (the succubus's kiss); "split" breaks it in two halves
				# that drift apart and fall
				var hp7: Vector2 = e["p"]
				var hs7: float = e["s"]
				var hl7 := clampf(life, 0.0, 1.0)
				var hc7: Color = e["col"]
				var sp7 := float(e.get("split", 0.0))
				L.draw_circle(hp7, hs7 * 1.7, Color(hc7.r, hc7.g, hc7.b, 0.15 * hl7))
				hc7.a = hl7
				for sd7 in [-1.0, 1.0]:
					var o7: Vector2 = hp7 + Vector2(sd7 * sp7 * maxf(6.0, hs7 * 0.8), sp7 * sp7 * 10.0)
					L.draw_circle(o7 + Vector2(sd7 * hs7 * 0.5, -hs7 * 0.35), hs7 * 0.58, hc7)
					L.draw_colored_polygon(PackedVector2Array([o7 + Vector2(sd7 * hs7 * 1.05, -hs7 * 0.15), o7 + Vector2(0, -hs7 * 0.45),
						o7 + Vector2(0, hs7)]), hc7)
			"droplet":
				# a drop of goo (or cream) flying out and falling
				var cc7: Color = e["col"]
				cc7.a = clampf(life * 2.0, 0.0, 1.0)
				L.draw_circle(e["p"], 1.3, cc7)
			"bubble":
				# a great soap-film bubble of goo: a pale skin, a rim, a shine
				var bp7: Vector2 = e["p"]
				var br7: float = e["r"]
				var bw7 := 1.0 + sin(e["age"] * 7.0) * 0.03
				L.draw_circle(bp7, br7 * bw7, Color(0.45, 0.9, 1.0, 0.22))
				L.draw_arc(bp7, br7 * bw7, 0.0, TAU, 32, Color(0.6, 0.95, 1.0, 0.85), 1.0)
				L.draw_arc(bp7, br7 * 0.75, deg_to_rad(200), deg_to_rad(250), 8, Color(1, 1, 1, 0.75), 1.5)
			"bangflag":
				# the joke flag: a stick out of the muzzle and a little white flag
				var fp7: Vector2 = e["p"]
				var fd7 := float(e["dir"])
				var fe7 := clampf(float(e["ext"]), 0.0, 1.0)
				var tip7 := fp7 + Vector2(fd7 * 10.0 * fe7, 0)
				L.draw_line(fp7, tip7, Color(0.75, 0.75, 0.8), 1.0)
				if fe7 > 0.3:
					var fh7 := 9.0 * fe7
					var q7 := PackedVector2Array([tip7, tip7 + Vector2(fd7 * 18.0 * fe7, 0), tip7 + Vector2(fd7 * 18.0 * fe7, fh7), tip7 + Vector2(0, fh7)])
					L.draw_colored_polygon(q7, Color(1, 1, 1))
					q7.append(q7[0])
					L.draw_polyline(q7, Color(0.9, 0.15, 0.15), 1.0)
					for k7 in 4:
						var lx7 := tip7.x + fd7 * (3.0 + k7 * 4.0) * fe7
						L.draw_line(Vector2(lx7, tip7.y + 2.0 * fe7), Vector2(lx7 + fd7 * 2.0 * fe7, tip7.y + 7.0 * fe7), Color(0.9, 0.15, 0.15), 1.0)
			"pie":
				# a cream pie: in flight a tin heaped with cream; "stuck", a
				# dripping mess of cream over the foe's face
				var pp7: Vector2 = e["p"]
				var pa7 := clampf(life, 0.0, 1.0)
				var pd7 := float(e["dir"])
				if e.get("stuck", false):
					L.draw_circle(pp7, 6.0, Color(1, 0.98, 0.92, pa7))
					for k7 in 4:
						L.draw_circle(pp7 + Vector2(-4.5 + k7 * 3.0, 5.0 + (k7 % 2) * 2.0), 1.4, Color(1, 0.98, 0.92, pa7))
					L.draw_line(pp7 + Vector2(-pd7 * 6.0, -4.0), pp7 + Vector2(-pd7 * 7.0, 5.0), Color(0.7, 0.72, 0.78, pa7), 1.5)
				else:
					L.draw_line(pp7 + Vector2(pd7 * 2.0, -5.0), pp7 + Vector2(pd7 * 2.0, 5.0), Color(0.7, 0.72, 0.78, pa7), 2.0)
					L.draw_circle(pp7 + Vector2(pd7 * 3.0, 0), 4.0, Color(1, 0.98, 0.92, pa7))
					L.draw_circle(pp7 + Vector2(pd7 * 5.4, 0), 1.0, Color(0.85, 0.1, 0.2, pa7))
			"biggavel":
				# a vast spectral gavel: handle from "c" at angle "ang", the
				# barrel head across its end
				var gc5: Vector2 = e["c"]
				var gd5 := Vector2.from_angle(float(e["ang"]))
				var gq5 := Vector2(-gd5.y, gd5.x)
				var gl5 := clampf(life, 0.0, 1.0)
				var gh5 := gc5 + gd5 * 36.0
				L.draw_line(gc5 - gd5 * 6.0, gh5, Color(1.0, 0.9, 0.55, 0.35 * gl5), 5.0)
				L.draw_line(gc5 - gd5 * 6.0, gh5, Color(1.0, 0.85, 0.4, 0.8 * gl5), 2.0)
				var q5 := PackedVector2Array([gh5 - gq5 * 11.0 - gd5 * 5.0, gh5 + gq5 * 11.0 - gd5 * 5.0, gh5 + gq5 * 11.0 + gd5 * 5.0,
					gh5 - gq5 * 11.0 + gd5 * 5.0])
				L.draw_colored_polygon(q5, Color(1.0, 0.85, 0.4, 0.45 * gl5))
				q5.append(q5[0])
				L.draw_polyline(q5, Color(1.0, 0.95, 0.75, 0.9 * gl5), 1.0)
				for k5 in [-6.0, 6.0]:
					L.draw_line(gh5 + gq5 * k5 - gd5 * 5.0, gh5 + gq5 * k5 + gd5 * 5.0, Color(1, 0.95, 0.75, 0.8 * gl5), 1.0)
			"scales":
				# the scales of justice: a post, a beam that tips by "tilt", two
				# pans hung on cords
				var sp5: Vector2 = e["p"]
				var sl5 := clampf(life, 0.0, 1.0)
				var sc5 := Color(1.0, 0.85, 0.4, 0.85 * sl5)
				L.draw_circle(sp5 + Vector2(0, 8), 14.0, Color(1.0, 0.9, 0.5, 0.1 * sl5))
				L.draw_line(sp5, sp5 + Vector2(0, 22), sc5, 1.0)
				L.draw_line(sp5 + Vector2(-5, 22), sp5 + Vector2(5, 22), sc5, 1.0)
				L.draw_circle(sp5, 1.4, sc5)
				var bm5 := Vector2.from_angle(float(e["tilt"])) * 13.0
				L.draw_line(sp5 - bm5, sp5 + bm5, sc5, 1.0)
				for s5 in [-1.0, 1.0]:
					var ep5: Vector2 = sp5 + bm5 * s5
					var pc5 := ep5 + Vector2(0, 10)
					L.draw_line(ep5, pc5 + Vector2(-3.5, 0), Color(sc5, 0.6 * sl5), 1.0)
					L.draw_line(ep5, pc5 + Vector2(3.5, 0), Color(sc5, 0.6 * sl5), 1.0)
					L.draw_colored_polygon(PackedVector2Array([pc5 + Vector2(-4, 0), pc5 + Vector2(4, 0), pc5 + Vector2(2.5, 2), pc5 + Vector2(-2.5, 2)]), sc5)
			"goo":
				# the slime's body closed over the foe: a quivering translucent
				# dome with bubbles rising through it
				var gp6: Vector2 = e["p"]
				var gr6: float = e["r"]
				var gl6 := clampf(life, 0.0, 1.0)
				if gr6 > 0.05:
					var ag6: float = e["age"]
					var dome := PackedVector2Array()
					for k6 in 17:
						var aa6 := PI * k6 / 16.0
						var wv6 := 1.0 + sin(ag6 * 9.0 + k6) * 0.04
						dome.append(gp6 + Vector2(cos(aa6) * 17.0 * gr6 * wv6, -sin(aa6) * 44.0 * gr6 * wv6))
					L.draw_colored_polygon(dome, Color(0.35, 0.85, 0.45, 0.45 * gl6))
					dome.append(dome[0])
					L.draw_polyline(dome, Color(0.6, 1.0, 0.65, 0.8 * gl6), 1.0)
					for k6 in 5:
						var bph6 := fmod(ag6 * 0.8 + k6 * 0.2, 1.0)
						L.draw_circle(gp6 + Vector2(sin(k6 * 2.3) * 10.0 * gr6, -4.0 - bph6 * 36.0 * gr6), 1.0 + (k6 % 2) * 0.6,
							Color(0.75, 1.0, 0.8, 0.6 * gl6 * (1.0 - bph6)))
					L.draw_line(gp6 + Vector2(-10.0 * gr6, -34.0 * gr6), gp6 + Vector2(-5.0 * gr6, -40.0 * gr6), Color(1, 1, 1, 0.5 * gl6), 1.5)
			"bonehand":
				# a skeletal arm clawing up out of the ground; "rise" lifts it,
				# "grip" curls the fingers shut
				var bp: Vector2 = e["p"]
				var br: float = e["rise"]
				var bg: float = e["grip"]
				var bl := clampf(life, 0.0, 1.0)
				if br > 0.01:
					var bc := Color(e.get("col", Color(0.86, 0.83, 0.74)), bl)  # a zombie's hands are rotten flesh
					var lean2: float = e.get("lean", 0.0)
					var wr := bp + Vector2(lean2 * br, -13.0 * br)
					L.draw_line(bp + Vector2(-0.8, 0), wr + Vector2(-0.8, 0), bc, 1.0)
					L.draw_line(bp + Vector2(0.8, 0), wr + Vector2(0.8, 0), bc, 1.0)
					L.draw_circle(wr + Vector2(0, -1.0), 1.6, bc)
					for k in 4:
						var fa := deg_to_rad(-140.0 + k * 33.0)
						var f1 := wr + Vector2(0, -1.0) + Vector2.from_angle(fa) * 2.4
						var f2 := f1 + Vector2.from_angle(fa + bg * 1.6 * (1.0 if k < 2 else -1.0)) * 2.4
						L.draw_line(wr + Vector2(0, -1.0), f1, bc, 0.8)
						L.draw_line(f1, f2, bc, 0.8)
					L.draw_line(bp + Vector2(-3, 1), bp + Vector2(3, 1), Color(0.2, 0.15, 0.12, bl), 2.0)
			"bone":
				# a loose bone, knobbed at both ends, or a little grinning skull;
				# a dark outline first so it reads against any stage
				var op: Vector2 = e["p"]
				var ol := clampf(life, 0.0, 1.0)
				var oc: Color = e.get("col", Color(0.9, 0.86, 0.75))
				oc.a = ol
				var ink := Color(0.07, 0.04, 0.1, ol)
				if e.get("skull", false):
					var sr: float = e.get("r", 2.6)
					L.draw_circle(op, sr + 1.0, ink)
					L.draw_circle(op, sr, oc)
					var sf := Vector2.from_angle(float(e["rot"]))
					L.draw_circle(op + sf * sr * 0.75 + Vector2(0, sr * 0.5), sr * 0.55, oc)
					L.draw_circle(op + sf * sr * 0.35 - Vector2(0, sr * 0.1), sr * 0.32, Color(0.06, 0.04, 0.07, ol))
					var sg: Color = e.get("glow", Color(0.45, 1.0, 0.7))
					L.draw_rect(Rect2((op + sf * sr * 0.35 - Vector2(0.5, 0.6)).floor(), Vector2(1, 1)), Color(sg.r, sg.g, sg.b, ol))
				else:
					var bh := Vector2.from_angle(float(e["rot"])) * float(e.get("len", 7.0)) * 0.5
					var bpv := Vector2(-bh.y, bh.x).normalized() * 0.9
					L.draw_line(op - bh, op + bh, ink, 3.0)
					for s in [-1.0, 1.0]:
						L.draw_circle(op + bh * s + bpv, 1.6, ink)
						L.draw_circle(op + bh * s - bpv, 1.6, ink)
					L.draw_line(op - bh, op + bh, oc, 1.4)
					for s in [-1.0, 1.0]:
						L.draw_circle(op + bh * s + bpv, 1.0, oc)
						L.draw_circle(op + bh * s - bpv, 1.0, oc)
			"ghostscythe":
				# a vast spectral scythe swung across the field: a long pale snath
				# from "c" at angle "ang", its crescent blade leading the sweep
				var gc: Vector2 = e["c"]
				var gd := Vector2.from_angle(float(e["ang"]))
				var gp := Vector2(-gd.y, gd.x) * float(e["sweep"])
				var gl := clampf(life, 0.0, 1.0)
				var tip := gc + gd * 64.0
				L.draw_line(gc, tip, Color(0.55, 1.0, 0.95, 0.3 * gl), 4.0)
				L.draw_line(gc, tip, Color(0.85, 1.0, 1.0, 0.7 * gl), 1.0)
				var outer := PackedVector2Array()
				var inner := PackedVector2Array()
				for k in 16:
					var f := k / 15.0
					outer.append(tip + gp * (f * 38.0) - gd * (sin(f * PI) * 11.0 + f * 8.0))
					inner.append(tip + gp * (f * 33.0) - gd * (sin(f * PI) * 3.0 + f * 8.0))
				for k in 16:
					L.draw_line(outer[k], inner[k], Color(0.6, 1.0, 0.95, 0.4 * gl), 3.0)
				L.draw_polyline(outer, Color(0.55, 1.0, 0.95, 0.45 * gl), 4.0)
				L.draw_polyline(outer, Color(0.9, 1.0, 1.0, 0.9 * gl), 1.0)
				L.draw_polyline(inner, Color(0.55, 1.0, 0.95, 0.35 * gl), 1.0)
			"anvil":
				# an iron anvil: a block base, a waist, a broad face and a horn;
				# "hot" lays a glowing ingot on it
				var ap2: Vector2 = e["p"]
				var af: float = e["facing"]
				var al := clampf(life, 0.0, 1.0)
				var ic2 := Color(0.24, 0.25, 0.28, al)
				L.draw_rect(Rect2(ap2 + Vector2(-5, -4), Vector2(10, 4)), ic2)
				L.draw_rect(Rect2(ap2 + Vector2(-2.5, -8), Vector2(5, 4)), ic2)
				L.draw_rect(Rect2(ap2 + Vector2(-6, -11), Vector2(12, 3)), ic2)
				L.draw_colored_polygon(PackedVector2Array([ap2 + Vector2(af * 6, -11), ap2 + Vector2(af * 12, -10), ap2 + Vector2(af * 6, -8)]), ic2)
				L.draw_line(ap2 + Vector2(-6, -11), ap2 + Vector2(6, -11), Color(0.5, 0.52, 0.56, al), 1.0)
				var ht: float = e.get("hot", 0.0)
				if ht > 0.01:
					L.draw_circle(ap2 + Vector2(0, -12.5), 4.0, Color(1.0, 0.5, 0.15, 0.25 * ht * al))
					L.draw_rect(Rect2(ap2 + Vector2(-3, -13), Vector2(6, 2)), Color(1.0, 0.55, 0.2, ht * al))
			"shoe":
				# a red-hot horseshoe, spinning
				var sp4: Vector2 = e["p"]
				var sa4: float = e["spin"]
				L.draw_circle(sp4, 5.0, Color(1.0, 0.5, 0.15, 0.25))
				L.draw_arc(sp4, 3.0, sa4 + 0.5, sa4 + TAU - 0.5, 10, Color(1.0, 0.55, 0.2), 1.6)
				L.draw_arc(sp4, 3.0, sa4 + 0.9, sa4 + TAU - 0.9, 8, Color(1.0, 0.9, 0.5), 0.6)
			"hay":
				# a tumbling bale of hay bound with twine
				var hp3: Vector2 = e["p"]
				var hs3: float = e["spin"]
				var hx := Vector2.from_angle(hs3) * 7.0
				var hy := Vector2.from_angle(hs3 + PI / 2.0) * 4.5
				L.draw_colored_polygon(PackedVector2Array([hp3 - hx - hy, hp3 + hx - hy, hp3 + hx + hy, hp3 - hx + hy]), Color(0.9, 0.76, 0.35))
				L.draw_line(hp3 - hx * 0.4 - hy, hp3 - hx * 0.4 + hy, Color(0.55, 0.4, 0.2), 1.0)
				L.draw_line(hp3 + hx * 0.4 - hy, hp3 + hx * 0.4 + hy, Color(0.55, 0.4, 0.2), 1.0)
				for k in 4:
					var sk2 := hp3 - hx + hx * (0.3 + k * 0.45) - hy
					L.draw_line(sk2, sk2 + Vector2.from_angle(hs3 - 1.8 + k * 0.3) * 2.0, Color(1.0, 0.88, 0.5), 1.0)
			"shade":
				# a possessing spirit: a hooded black wraith with burning eyes,
				# clawing arms, its ragged tail streaming down into the host
				var hp2: Vector2 = e["p"]
				var sa2 := clampf(life, 0.0, 1.0) * float(e.get("rise", 1.0))
				var w0 := sin(float(e["age"]) * 9.0) * 1.5
				var dk := Color(0.1, 0.03, 0.16, 0.85 * sa2)
				var rimc := Color(0.55, 0.25, 0.8, 0.7 * sa2)
				var up2 := PackedVector2Array([hp2 + Vector2(-6, -11), hp2 + Vector2(-3, -17), hp2 + Vector2(3, -17), hp2 + Vector2(6, -11),
					hp2 + Vector2(7, 1), hp2 + Vector2(-7, 1)])
				L.draw_colored_polygon(up2, dk)
				for k in 3:
					var tx2 := -5.0 + k * 5.0
					var tail := PackedVector2Array([hp2 + Vector2(tx2 - 2.5, 0), hp2 + Vector2(tx2 + 2.5, 0),
						hp2 + Vector2(tx2 + w0 * (1.0 if k % 2 == 0 else -1.0), 11.0 + k % 2 * 3.0)])
					L.draw_colored_polygon(tail, dk)
				L.draw_polyline(up2 + PackedVector2Array([up2[0]]), rimc, 1.0)
				L.draw_line(hp2 + Vector2(-6, -6), hp2 + Vector2(-13, -12 + w0 * 2.0), dk, 2.0)
				L.draw_line(hp2 + Vector2(6, -6), hp2 + Vector2(13, -12 - w0 * 2.0), dk, 2.0)
				L.draw_rect(Rect2(hp2 + Vector2(-3, -12), Vector2(2, 1)), Color(1.0, 0.25, 0.2, sa2))
				L.draw_rect(Rect2(hp2 + Vector2(1, -12), Vector2(2, 1)), Color(1.0, 0.25, 0.2, sa2))
				L.draw_rect(Rect2(hp2 + Vector2(-1, -9), Vector2(2, 2.0 + absf(w0))), Color(0, 0, 0, sa2))
			"roots":
				# thorned roots bursting from the ground round the foe; "grow"
				# raises them, "squeeze" bends them in to coil round the body
				var rp3: Vector2 = e["p"]
				var gr: float = e["grow"]
				var sq: float = e["squeeze"]
				var la3 := clampf(life, 0.0, 1.0)
				if gr > 0.01:
					for k in 6:
						var side := -1.0 if k % 2 == 0 else 1.0
						var bx := rp3.x + side * (7.0 + floorf(k * 0.5) * 4.0)
						var hgt := (26.0 + k * 3.5) * gr
						var prev3 := Vector2(bx, GROUND + 1)
						for j in range(1, 9):
							var f3 := j / 8.0
							var curl := sin(f3 * PI * 1.5 + k) * 3.0 * (1.0 - sq * 0.6)
							var tx3 := rp3.x + side * (2.0 + 2.0 * (1.0 - sq)) * (1.0 if j % 2 == 0 else -0.6 * sq)
							var q3 := Vector2(lerpf(bx, tx3, f3 * (0.35 + sq * 0.65)) + curl, GROUND + 1 - hgt * f3)
							var wdt := lerpf(4.0, 1.0, f3)
							L.draw_line(prev3, q3, Color(0.3, 0.2, 0.11, la3), wdt)
							L.draw_line(prev3 + Vector2(-0.5, 0), q3 + Vector2(-0.5, 0), Color(0.5, 0.36, 0.2, la3), maxf(1.0, wdt * 0.35))
							if j % 3 == 1:
								L.draw_line(q3, q3 + Vector2(side * 2.0, -1.5), Color(0.8, 0.75, 0.6, la3), 1.0)
							if j == 5 or j == 8:
								L.draw_circle(q3 + Vector2(-side * 1.8, 0), 1.6, Color(0.36, 0.7, 0.3, la3))
							prev3 = q3
			"swarm":
				# a cloud of locusts: dark specks buzzing round a centre, wings flickering
				var sc: Vector2 = e["p"]
				var sr: float = e["r"]
				var sa := clampf(life, 0.0, 1.0)
				var ag: float = e["age"]
				for i in int(e["n"]):
					var h1 := fmod(sin(i * 12.9898) * 43758.5453, 1.0)
					var h2 := fmod(sin(i * 78.233) * 12345.678, 1.0)
					var sp := Vector2(cos(ag * (3.0 + h1 * 5.0) + h2 * 20.0) * sr * (0.3 + absf(h1) * 0.7),
						sin(ag * (4.0 + h2 * 4.0) + h1 * 20.0) * sr * 0.6 * (0.3 + absf(h2) * 0.7))
					var lp2 := (sc + sp).floor()
					L.draw_rect(Rect2(lp2, Vector2(2, 1)), Color(0.18, 0.15, 0.08, sa))
					if int(ag * 30.0 + i) % 2 == 0:
						L.draw_rect(Rect2(lp2 + Vector2(0, -1), Vector2(1, 1)), Color(0.75, 0.7, 0.45, 0.8 * sa))
			"sarco":
				# a mummiform gold coffin standing upright; its lid swings aside by "open"
				var sp2: Vector2 = e["p"]
				var so: float = e["open"]
				var sal := clampf(life, 0.0, 1.0) * float(e.get("a", 1.0))
				var outline := [Vector2(-5, 0), Vector2(5, 0), Vector2(8, -20), Vector2(9, -32), Vector2(7, -38), Vector2(7, -44),
					Vector2(4, -48), Vector2(-4, -48), Vector2(-7, -44), Vector2(-7, -38), Vector2(-9, -32), Vector2(-8, -20)]
				var rim := PackedVector2Array()
				for v in outline:
					rim.append(sp2 + v)
				rim.append(rim[0])
				L.draw_polyline(rim, Color(0.55, 0.4, 0.12, sal), 2.0)
				var lo2: Vector2 = sp2 + Vector2(float(e["side"]) * so * 22.0, 0)
				var lid := PackedVector2Array()
				for v in outline:
					lid.append(lo2 + v)
				L.draw_colored_polygon(lid, Color(0.9, 0.72, 0.25, sal))
				L.draw_polyline(lid + PackedVector2Array([lid[0]]), Color(0.45, 0.32, 0.1, sal), 1.0)
				# nemes stripes, the face, crossed arms, a band of glyphs
				for k in 4:
					L.draw_line(lo2 + Vector2(-6.5 + k * 0.2, -38 - k * 2.0), lo2 + Vector2(-3.5, -40 - k * 2.0), Color(0.16, 0.28, 0.62, sal), 1.0)
					L.draw_line(lo2 + Vector2(6.5 - k * 0.2, -38 - k * 2.0), lo2 + Vector2(3.5, -40 - k * 2.0), Color(0.16, 0.28, 0.62, sal), 1.0)
				L.draw_circle(lo2 + Vector2(0, -41), 3.0, Color(0.85, 0.6, 0.35, sal))
				L.draw_rect(Rect2(lo2 + Vector2(-2, -42), Vector2(1, 1)), Color(0.05, 0.05, 0.1, sal))
				L.draw_rect(Rect2(lo2 + Vector2(1, -42), Vector2(1, 1)), Color(0.05, 0.05, 0.1, sal))
				L.draw_line(lo2 + Vector2(-7, -30), lo2 + Vector2(7, -26), Color(0.16, 0.28, 0.62, sal), 1.5)
				L.draw_line(lo2 + Vector2(7, -30), lo2 + Vector2(-7, -26), Color(0.16, 0.28, 0.62, sal), 1.5)
				for k in 4:
					L.draw_rect(Rect2(lo2 + Vector2(-1, -20 + k * 4), Vector2(2, 2)), Color(0.16, 0.28, 0.62, sal))
			"linen":
				# a strip of mummy's linen streaming from a to b, rippling
				var la2: Vector2 = e["a"]
				var lb2: Vector2 = e["b"]
				var ll := clampf(life, 0.0, 1.0)
				var prev2 := la2
				for k in range(1, 13):
					var f2 := k / 12.0
					var nrm := (lb2 - la2).normalized().orthogonal()
					var q2 := la2.lerp(lb2, f2) + nrm * sin(f2 * PI * 3.0 + e["age"] * 14.0) * 2.0 * (1.0 - f2)
					L.draw_line(prev2, q2, Color(0.92, 0.88, 0.76, ll), 2.0)
					prev2 = q2
			"beam":
				# a ray of light: a soft halo, the coloured ray, a white-hot core
				var ba: Vector2 = e["a"]
				var bb: Vector2 = e["b"]
				var bwd: float = e["w"]
				var bcl: Color = e["col"]
				var la := clampf(life, 0.0, 1.0)
				L.draw_line(ba, bb, Color(bcl.r, bcl.g, bcl.b, 0.3 * la), bwd * 2.4)
				L.draw_line(ba, bb, Color(bcl.r, bcl.g, bcl.b, la), bwd)
				L.draw_line(ba, bb, Color(1, 1, 0.92, la), maxf(1.0, bwd * 0.4))
				L.draw_circle(ba, bwd * 0.9, Color(1, 1, 0.9, la))
				L.draw_circle(bb, bwd * 1.3, Color(bcl.r, bcl.g, bcl.b, 0.6 * la))
			"rollinglog":
				_draw_rollinglog(L, e)
			"penny":
				# a spinning copper, edge-on every half turn
				var pc: Vector2 = e["p"]
				var pw := 0.6 + 2.4 * absf(sin(float(e["age"]) * 26.0))
				L.draw_rect(Rect2(pc - Vector2(pw + 1.0, 3.5), Vector2(pw * 2.0 + 2.0, 7)), Color(0.07, 0.04, 0.1))
				L.draw_rect(Rect2(pc - Vector2(pw, 2.5), Vector2(pw * 2.0, 5)), Color(0.95, 0.62, 0.3))
				L.draw_rect(Rect2(pc - Vector2(pw * 0.5, 1.5), Vector2(maxf(1.0, pw * 0.5), 2)), Color(1.0, 0.92, 0.7))
			"brick":
				L.draw_set_transform(e["p"], float(e["rot"]), Vector2.ONE)
				L.draw_rect(Rect2(-5, -3.5, 10, 7), Color(0.07, 0.04, 0.1))
				L.draw_rect(Rect2(-4, -2.5, 8, 5), Color(0.74, 0.3, 0.2))
				L.draw_rect(Rect2(-4, -2.5, 8, 1), Color(0.9, 0.46, 0.33))
				L.draw_set_transform(Vector2.ZERO)
			"brassprint":
				_draw_brassprint(L, e)
			"lightfist":
				_draw_lightfist(L, e)
			"henshinring":
				_draw_henshinring(L, e)
			"piano":
				_draw_piano(L, e)
			"glassbox":
				_draw_glassbox(L, e)
			"zap":
				_draw_zap(L, e)
			"airarrow":
				# the mime's arrow: there is nothing there but the air it parts
				var ap: Vector2 = e["p"]
				var av: Vector2 = e["v"].normalized()
				for i in 4:
					L.draw_line(ap - av * (i * 5.0), ap - av * (i * 5.0 + 2.5), Color(1, 1, 1, life * (0.7 - i * 0.15)), 1.0)
				L.draw_line(ap, ap - av * 2.5 + av.orthogonal() * 2.0, Color(1, 1, 1, life * 0.7), 1.0)
				L.draw_line(ap, ap - av * 2.5 - av.orthogonal() * 2.0, Color(1, 1, 1, life * 0.7), 1.0)
			"warwagon":
				_draw_warwagon(L, e)
			"dogteam":
				_draw_dogteam(L, e)
			"icehole":
				_draw_icehole(L, e)
			"lawstar":
				# the sheriff's badge writ large: rays, then a gold five-point star
				var sc: Vector2 = e["p"]
				var sr: float = e["r"]
				var sa: float = e["a"]
				if sr >= 2.0 and sa > 0.0:
					for i in 10:
						var rd := Vector2.from_angle(i * PI / 5.0 - PI / 2.0 + e["age"] * 0.8)
						L.draw_line(sc + rd * sr * 1.15, sc + rd * sr * 1.7, Color(1.0, 0.9, 0.5, 0.6 * sa), 1.0)
					var pts := PackedVector2Array()
					for i in 10:
						pts.append(sc + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (sr if i % 2 == 0 else sr * 0.45))
					L.draw_colored_polygon(pts, Color(0.95, 0.75, 0.2, sa))
					pts.append(pts[0])
					L.draw_polyline(pts, Color(1.0, 0.97, 0.75, sa), 1.0)
					L.draw_arc(sc, sr * 0.24, 0.0, TAU, 12, Color(0.6, 0.4, 0.1, sa), 1.0)
			"shell":
				# a spent shotgun shell, red with a brass head, tumbling
				var hp2: Vector2 = e["p"]
				var hd := Vector2.from_angle(e["spin"])
				L.draw_line(hp2 - hd * 2.0, hp2 + hd * 2.0, Color(0.8, 0.2, 0.15), 2.0)
				L.draw_line(hp2 - hd * 2.0, hp2 - hd * 0.8, Color(0.95, 0.75, 0.3), 2.0)
			"tracer":
				# a bullet's line through the air, at any angle
				var ta: Vector2 = e["a"]
				var tb: Vector2 = e["b"]
				var tl := clampf(life, 0.0, 1.0)
				L.draw_line(ta, tb, Color(1.0, 0.85, 0.5, 0.5 * tl), 2.0)
				L.draw_line(ta.lerp(tb, 0.15), tb, Color(1, 1, 0.95, tl), 1.0)
			"hypno":
				# rings of gold and violet rolling outward from the eye
				var hc: Vector2 = e["p"]
				var hr: float = e["r"]
				var ho: float = e["rot"]
				var hl := clampf(life, 0.0, 1.0)
				for k in 3:
					var rr := 2.0 + fmod(hr * (0.3 + k * 0.33) + e["age"] * 16.0, hr)
					L.draw_arc(hc, rr, ho + k * 2.0, ho + k * 2.0 + PI * 1.3, 16, Color(1.0, 0.8, 0.3, 0.85 * hl), 1.0)
					L.draw_arc(hc, rr, ho + k * 2.0 + PI * 1.4, ho + k * 2.0 + PI * 2.2, 10, Color(0.85, 0.45, 1.0, 0.7 * hl), 1.0)
			"bough":
				# a gnarled bough reaching in from above, a few leaves on it
				var bp: Vector2 = e["p"]
				var bfc: float = e["facing"]
				var bal := minf(1.0, e["age"] * 5.0) * clampf(life, 0.0, 1.0)
				var root := bp + Vector2(bfc * 60.0, -46.0)
				var wood := Color(0.52, 0.36, 0.22, bal)
				L.draw_line(root, bp + Vector2(-bfc * 12.0, 3.0), wood, 4.0)
				L.draw_line(root.lerp(bp, 0.4), root.lerp(bp, 0.4) + Vector2(-bfc * 10.0, -14.0), wood, 2.0)
				L.draw_line(bp + Vector2(-bfc * 4.0, 1.0), bp + Vector2(-bfc * 12.0, -6.0), wood, 1.5)
				for lv in [Vector2(-bfc * 12.0, -7.0), Vector2(-bfc * 14.0, 3.0), Vector2(bfc * 20.0, -22.0),
						Vector2(bfc * 8.0, -26.0), Vector2(bfc * 30.0, -30.0), Vector2(-bfc * 2.0, -19.0)]:
					L.draw_circle(bp + lv, 3.4, Color(0.3, 0.62, 0.26, bal))
					L.draw_circle(bp + lv + Vector2(-0.8, -0.8), 1.6, Color(0.52, 0.82, 0.38, bal))
			"jug":
				# a clay ale jug, tumbling
				var jp: Vector2 = e["p"]
				var js: float = e["spin"]
				L.draw_line(jp, jp + Vector2.from_angle(js - PI / 2.0) * 4.0, Color(0.5, 0.28, 0.16), 1.6)
				L.draw_circle(jp, 2.6, Color(0.6, 0.35, 0.2))
				L.draw_circle(jp + Vector2(-0.8, -0.8), 0.9, Color(0.78, 0.52, 0.32))
			"wardsigil":
				# a seal of warding: a double ring, a six-pointed star and rune
				# ticks, all turning slowly
				var wp: Vector2 = e["p"]
				var wr: float = e["r"] * (1.0 + (0.0 if e.get("hold", false) else (1.0 - life) * 0.3))
				var wo: float = e["rot"]
				var wc := Color(0.8, 0.7, 1.0, clampf(life, 0.0, 1.0))
				L.draw_arc(wp, wr, 0.0, TAU, 28, wc, 1.0)
				L.draw_arc(wp, wr * 0.78, 0.0, TAU, 24, wc, 0.6)
				for k in 2:
					var tri := PackedVector2Array()
					for i in 4:
						tri.append(wp + Vector2.from_angle(wo + k * PI / 3.0 + i * TAU / 3.0) * wr * 0.76)
					L.draw_polyline(tri, Color(1.0, 0.9, 0.6, wc.a), 0.8)
				for i in 8:
					var ra := -wo * 0.7 + i * TAU / 8.0
					L.draw_line(wp + Vector2.from_angle(ra) * wr * 0.82, wp + Vector2.from_angle(ra) * wr * 0.96, wc, 0.8)
			"note":
				# a music note: a tilted head, a stem and a flag (or a beamed pair)
				var np: Vector2 = e["p"]
				var ns: float = e["s"]
				var nc: Color = e["col"]
				nc.a = minf(1.0, life * 2.0)
				var stems := [np]
				if e.get("pair", false):
					stems.append(np + Vector2(ns * 2.8, -ns * 0.6))
				for sp6 in stems:
					var q: Vector2 = sp6
					L.draw_colored_polygon(PackedVector2Array([q + Vector2(-ns, 0.2), q + Vector2(-ns * 0.4, -ns * 0.8),
						q + Vector2(ns, -0.4), q + Vector2(ns * 0.4, ns * 0.7)]), nc)
					L.draw_line(q + Vector2(ns * 0.8, -0.3), q + Vector2(ns * 0.8, -ns * 3.4), nc, 0.8)
				if stems.size() == 2:
					var b0: Vector2 = stems[0]
					var b1: Vector2 = stems[1]
					L.draw_line(b0 + Vector2(ns * 0.8, -ns * 3.4), b1 + Vector2(ns * 0.8, -ns * 3.4), nc, 1.2)
				else:
					L.draw_line(np + Vector2(ns * 0.8, -ns * 3.4), np + Vector2(ns * 2.0, -ns * 2.0), nc, 0.8)
			"soundring":
				# a ripple of sound: a bright arc (or a whole ring) spreading out
				var rp7: Vector2 = e["p"]
				var rr7: float = e["r"]
				var rc7: Color = e["col"]
				rc7.a = clampf(life, 0.0, 1.0)
				var rd7: int = e["dir"]
				if rd7 == 0:
					L.draw_arc(rp7, rr7, 0.0, TAU, 32, rc7, 1.4)
				else:
					var a7 := 0.0 if rd7 > 0 else PI
					L.draw_arc(rp7, rr7, a7 - 0.7, a7 + 0.7, 10, rc7, 1.4)
			"stave":
				# five wavy lines of a music stave, unrolling toward the foe
				var sx0: float = e["x0"]
				var sx1: float = e["x1"]
				var sy: float = e["y"]
				var sph: float = e["ph"]
				if absf(sx1 - sx0) > 2.0:
					for j in 5:
						var pts7 := PackedVector2Array()
						for i in 17:
							var xx := lerpf(sx0, sx1, i / 16.0)
							var yy := lerpf(sy, sy, 0.0) + sin(xx * 0.08 + sph) * 4.0 + (j - 2) * 2.0 - 4.0
							pts7.append(Vector2(xx, yy))
						L.draw_polyline(pts7, Color(1.0, 0.95, 0.8, 0.75), 0.8)
			"mgstar":
				# a spinning five-pointed star with a soft glow
				if float(e.get("k", 1.0)) > 0.0:
					var sc5: Vector2 = e["p"]
					var sr5: float = e["r"]
					var srt: float = e["rot"]
					var c5: Color = e["col"]
					L.draw_circle(sc5, sr5 * 1.7, Color(c5.r, c5.g, c5.b, 0.25))
					var pts5 := PackedVector2Array()
					for i in 10:
						pts5.append(sc5 + Vector2.from_angle(srt - PI / 2.0 + i * PI / 5.0) * (sr5 if i % 2 == 0 else sr5 * 0.45))
					L.draw_colored_polygon(pts5, c5)
					L.draw_circle(sc5, sr5 * 0.28, Color(1, 1, 1, 0.9))
			"mgheart":
				# a heart of pink light, a paler heart inside
				var hp5: Vector2 = e["p"]
				var hs: float = e["s"]
				var ha: float = clampf(float(e["a"]), 0.0, 1.0)
				if hs > 0.3:
					for k in 2:
						var ss := hs * (1.0 if k == 0 else 0.55)
						var hc5 := Color(1.0, 0.35, 0.65, ha) if k == 0 else Color(1.0, 0.8, 0.9, ha)
						var o5 := hp5 + Vector2(0, -hs * 0.12 * k)
						L.draw_circle(o5 + Vector2(-ss * 0.5, -ss * 0.3), ss * 0.56, hc5)
						L.draw_circle(o5 + Vector2(ss * 0.5, -ss * 0.3), ss * 0.56, hc5)
						L.draw_colored_polygon(PackedVector2Array([o5 + Vector2(-ss * 1.04, -ss * 0.12), o5 + Vector2(ss * 1.04, -ss * 0.12),
							o5 + Vector2(0, ss * 1.1)]), hc5)
			"mgbeam":
				# a beam of pink light with a white-hot core
				var bx0: float = e["x0"]
				var bx1: float = e["x1"]
				var by: float = e["y"]
				var bw5: float = e["w"]
				var ba: float = clampf(float(e["a"]), 0.0, 1.0)
				var xa := minf(bx0, bx1)
				L.draw_rect(Rect2(xa, by - bw5 * 1.6, absf(bx1 - bx0), bw5 * 3.2), Color(1.0, 0.45, 0.75, 0.35 * ba))
				L.draw_rect(Rect2(xa, by - bw5, absf(bx1 - bx0), bw5 * 2.0), Color(1.0, 0.55, 0.8, 0.8 * ba))
				L.draw_rect(Rect2(xa, by - bw5 * 0.4, absf(bx1 - bx0), bw5 * 0.8), Color(1, 1, 1, ba))
			"mgrays":
				# a pink glow behind the transformation, light rays wheeling round
				var rp5: Vector2 = e["p"]
				var ra: float = clampf(float(e["a"]), 0.0, 1.0)
				var rr: float = e["rot"]
				L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(1.0, 0.55, 0.8, 0.22 * ra))
				for i in 12:
					var an := rr + i * TAU / 12.0
					L.draw_colored_polygon(PackedVector2Array([rp5, rp5 + Vector2.from_angle(an - 0.09) * 220.0,
						rp5 + Vector2.from_angle(an + 0.09) * 220.0]), Color(1.0, 0.9, 0.95, (0.22 if i % 2 == 0 else 0.12) * ra))
				L.draw_circle(rp5, 16.0, Color(1, 1, 1, 0.3 * ra))
			"mgribbon":
				# three bands of light spiralling round the spinning figure
				var bp5: Vector2 = e["p"]
				var ph5: float = e["ph"]
				for j in 3:
					var pts6 := PackedVector2Array()
					for i in 13:
						var an2 := ph5 + j * 2.1 + i * 0.12 * PI
						pts6.append(bp5 + Vector2(cos(an2) * 11.0, -8.0 - j * 11.0 + sin(an2) * 3.0))
					var rc6: Color = [Color(1.0, 0.6, 0.85), Color(1.0, 0.95, 0.7), Color(0.7, 0.9, 1.0)][j]
					L.draw_polyline(pts6, rc6, 1.6)
			"feather":
				# a loose feather rocking side to side as it falls
				var fp: Vector2 = e["p"]
				var fa: float = sin(e["age"] * 6.0 + e["ph"]) * 0.7
				var fcol: Color = e["col"]
				fcol.a = minf(1.0, life * 2.0)
				var fdv := Vector2.from_angle(fa + 0.3)
				L.draw_line(fp - fdv * 2.0, fp + fdv * 2.0, fcol, 1.4)
				L.draw_line(fp - fdv * 2.6, fp + fdv * 1.0, Color(0.95, 0.92, 0.85, fcol.a), 0.5)
			"kiring":
				# a burst of ki: a swelling pale-blue ring
				var kc := Color(0.6, 0.9, 1.0, life)
				L.draw_arc(e["p"], e["r"], 0.0, TAU, 28, kc, 2.0 * life + 0.5)
				L.draw_arc(e["p"], e["r"] * 0.6, 0.0, TAU, 20, Color(1, 1, 1, life * 0.6), 1.0)
			"bomb":
				# a round black bomb with a short fuse
				var bp4: Vector2 = e["p"]
				L.draw_circle(bp4, 3.6, Color(0.12, 0.12, 0.14))
				L.draw_circle(bp4 + Vector2(-1.2, -1.2), 1.0, Color(0.5, 0.5, 0.56))
				var fd := Vector2.from_angle(float(e["spin"]) - PI * 0.5)
				L.draw_line(bp4 + fd * 3.0, bp4 + fd * 5.0, Color(0.75, 0.65, 0.45), 1.0)
			"moon":
				# a pale crescent with a soft halo
				var mp: Vector2 = e["p"]
				var ma: float = e["a"]
				L.draw_circle(mp, 15.0, Color(0.85, 0.85, 1.0, 0.08 * ma))
				L.draw_circle(mp, 10.0, Color(0.9, 0.9, 1.0, 0.12 * ma))
				L.draw_circle(mp, 7.0, Color(0.98, 0.96, 0.85, ma))
				L.draw_circle(mp + Vector2(3.0, -1.5), 6.2, Color(0.05, 0.03, 0.12, ma))
			"bat":
				# a little black bat, wings beating
				var bp2: Vector2 = e["p"]
				var fl2 := sin(e["age"] * 28.0 + e["flap"])
				var ba3 := minf(1.0, life * 3.0)
				for pass2 in 2:
					# a pale violet rim first, so they read against the night
					var bc3 := Color(0.55, 0.42, 0.7, ba3 * 0.8) if pass2 == 0 else Color(0.1, 0.05, 0.13, ba3)
					var bw3 := 1.0 if pass2 == 0 else 0.0
					L.draw_circle(bp2, 2.0 + bw3, bc3)
					L.draw_circle(bp2 + Vector2(0, -1.8), 1.2 + bw3 * 0.6, bc3)
					for sx in [-1.0, 1.0]:
						L.draw_line(bp2, bp2 + Vector2(sx * 4.5, -3.5 * fl2), bc3, 1.8 + bw3)
						L.draw_line(bp2 + Vector2(sx * 4.5, -3.5 * fl2), bp2 + Vector2(sx * 7.5, 1.0 - 2.0 * fl2), bc3, 1.4 + bw3)
				L.draw_rect(Rect2(bp2 + Vector2(0.3, -2.2), Vector2(1, 1)), Color(1, 0.2, 0.3, ba3))
			"bandage":
				# a mummy's linen strip lashing out from a to b ("f" 0..1 how far
				# it has reached, wavering); with "ring" a band wound round a body
				var lin := Color("#d8ccaa")
				var bal := clampf(life, 0.0, 1.0)
				if e.get("ring", false):
					var rc: Vector2 = e["p"]
					var rrx: float = e["rx"]
					var prev := rc + Vector2(rrx, 0)
					for i in range(1, 13):
						var ra := i * TAU / 12.0
						var q := rc + Vector2(cos(ra) * rrx, sin(ra) * 2.0 - cos(ra) * 1.2)
						if sin(ra) > -0.2:
							L.draw_line(prev, q, Color(0.07, 0.04, 0.1, bal), 2.6)
							L.draw_line(prev, q, Color(lin, bal), 1.6)
						prev = q
				else:
					var ba: Vector2 = e["a"]
					var bb: Vector2 = e["b"]
					var bf: float = e["f"]
					var bn := (bb - ba).normalized().orthogonal()
					var bpts := PackedVector2Array()
					for i in 9:
						var f := i / 8.0 * bf
						bpts.append(ba.lerp(bb, f) + bn * sin(f * 14.0 + e["age"] * 12.0) * 1.6 * (1.0 - f * 0.5))
					L.draw_polyline(bpts, Color(0.07, 0.04, 0.1, bal), 2.8)
					L.draw_polyline(bpts, Color(lin, bal), 1.6)
			"papercrane":
				# a shikigami: a folded paper bird, wings beating; "fc" faces it,
				# "glow" lights it up for the strike
				var pcp: Vector2 = e["p"]
				var pfc: float = e.get("fc", 1.0)
				var pa := minf(1.0, life * 2.0)
				var flap := sin(float(e["age"]) * 22.0 + float(e.get("ph", 0.0))) * 4.0
				var pgl: float = e.get("glow", 0.0)
				if pgl > 0.0:
					L.draw_circle(pcp, 6.0, Color(0.65, 0.85, 1.0, 0.35 * pgl * pa))
				var pw := Color(0.98, 0.96, 0.9, pa)
				var ps := Color(0.78, 0.76, 0.72, pa)
				L.draw_colored_polygon(PackedVector2Array([pcp + Vector2(-pfc * 2.0, 1.4), pcp + Vector2(-pfc * 6.0, -flap - 1.0), pcp + Vector2(pfc * 1.0, 0.0)]), ps)
				L.draw_colored_polygon(PackedVector2Array([pcp + Vector2(-pfc * 4.0, 0.0), pcp + Vector2(pfc * 4.0, 0.0), pcp + Vector2(0, 2.0)]), pw)
				L.draw_line(pcp + Vector2(pfc * 3.0, 0.0), pcp + Vector2(pfc * 5.0, -3.0), pw, 1.0)
				L.draw_line(pcp + Vector2(-pfc * 3.0, 0.0), pcp + Vector2(-pfc * 5.0, -2.4), pw, 1.0)
				L.draw_colored_polygon(PackedVector2Array([pcp + Vector2(-pfc * 1.0, 0.4), pcp + Vector2(-pfc * 4.6, flap - 1.6), pcp + Vector2(pfc * 1.6, 0.0)]), pw)
				L.draw_rect(Rect2(pcp + Vector2(pfc * 4.4 - 0.5, -3.4), Vector2(1, 1)), Color(0.8, 0.1, 0.12, pa))
			"root":
				# a treant's root clawing up out of the ground and curling over;
				# "rise" (0..1) grows it, "lean" bends it toward the foe
				var rx: float = e["x"]
				var rr: float = e["rise"]
				var rlean: float = e.get("lean", 1.0)
				if rr > 0.02:
					var rpts := PackedVector2Array()
					for i in 6:
						var f := i / 5.0
						rpts.append(Vector2(rx + sin(f * 2.4) * 4.0 * rlean * f, GROUND + 1.0 - f * 20.0 * rr))
					for i in 5:
						L.draw_line(rpts[i], rpts[i + 1], Color(0.07, 0.04, 0.1), 3.6 - i * 0.5)
					for i in 5:
						L.draw_line(rpts[i], rpts[i + 1], Color("#6e4e30"), 2.4 - i * 0.4)
					L.draw_circle(rpts[5], 1.4, Color("#4a9a3a"))
			"pole":
				# the pole dancer's chrome pole, planted upright; "h" grows it in
				var px3: float = e["x"]
				var ph: float = 46.0 * float(e["h"])
				L.draw_line(Vector2(px3, GROUND + 1), Vector2(px3, GROUND - ph), Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(Vector2(px3, GROUND + 1), Vector2(px3, GROUND - ph), Color(0.78, 0.8, 0.86), 1.4)
				L.draw_line(Vector2(px3 - 0.5, GROUND - 2), Vector2(px3 - 0.5, GROUND - ph + 2), Color(1, 1, 1, 0.8), 0.5)
				var gl := fmod(e["age"] * 40.0, maxf(ph, 1.0))
				L.draw_circle(Vector2(px3, GROUND - gl), 1.0, Color(1, 1, 1, 0.9))
			"rose":
				# a red rose on its stem, tumbling end over end
				var rp3: Vector2 = e["p"]
				var rd3 := Vector2.from_angle(e["spin"])
				L.draw_line(rp3 - rd3 * 4.0, rp3 + rd3 * 1.0, Color(0.16, 0.42, 0.16), 1.0)
				L.draw_circle(rp3 + rd3 * 2.0, 1.9, Color("#d0183a"))
				L.draw_circle(rp3 + rd3 * 2.3, 0.8, Color("#f06080"))
			"rest":
				# a forked musket rest planted in the ground; "h" grows it in,
				# and the musket can be left lying in the fork
				var rx2: float = e["x"]
				var rh: float = 22.0 * e["h"]
				var ra := minf(1.0, life * 2.0)
				var wd := Color(0.42, 0.27, 0.13, ra)
				var top := Vector2(rx2, GROUND - rh)
				L.draw_line(Vector2(rx2, GROUND), top, wd, 1.4)
				L.draw_line(top, top + Vector2(-2.2, -3.0), wd, 1.0)
				L.draw_line(top, top + Vector2(2.2, -3.0), wd, 1.0)
				if e["musket"]:
					var fc3: int = e["facing"]
					L.draw_line(top + Vector2(-fc3 * 14.0, 2.0), top + Vector2(fc3 * 3.0, -1.0), Color(0.42, 0.24, 0.12, ra), 2.0)
					L.draw_line(top + Vector2(-fc3 * 2.0, -1.4), top + Vector2(fc3 * 16.0, -2.6), Color(0.35, 0.37, 0.4, ra), 1.2)
			"cloth":
				# the musketeer's cape, flung through the air
				var cp3: Vector2 = e["p"]
				var cw3 := sin(e["age"] * 12.0) * 2.0
				var ccol: Color = e["col"]
				ccol.a = minf(1.0, life * 2.0)
				L.draw_colored_polygon(PackedVector2Array([cp3 + Vector2(-9, -4 + cw3), cp3 + Vector2(9, -5 - cw3),
					cp3 + Vector2(10, 5 + cw3), cp3 + Vector2(0, 8), cp3 + Vector2(-10, 6 - cw3)]), ccol)
			"puff":
				# a ball of gunsmoke, swelling and thinning out
				var pr2: float = e["r"] * (1.0 + e["age"] * 1.6)
				var pc2 := Color(0.82, 0.82, 0.86, life * 0.55)
				var pc3 := Color(0.92, 0.92, 0.95, life * 0.5)
				if e.has("col"):
					pc2 = Color(e["col"], life * 0.5)
					pc3 = Color(Color(e["col"]).lightened(0.25), life * 0.4)
				L.draw_circle(e["p"], pr2, pc2)
				L.draw_circle(e["p"] + Vector2(-pr2 * 0.3, -pr2 * 0.3), pr2 * 0.6, pc3)
			"rope":
				# a rope hanging from the rigging above, held by the fighter
				var rf: Fighter = e["f"]
				var rend: Vector2 = e["end"] if e.has("end") else rf.position + Vector2(rf.facing * 1.0, -35.0)
				var re: Vector2 = Vector2(e["a"]).lerp(rend, e["drop"])
				L.draw_line(e["a"], re, Color(0.35, 0.25, 0.14), 1.6)
				L.draw_line(e["a"] + Vector2(0.5, 0), re + Vector2(0.5, 0), Color(0.62, 0.48, 0.3), 0.6)
			"parrot":
				# a parrot in flight: tail, body, flapping wing, red head and beak
				var qp: Vector2 = e["p"]
				var qf: int = e["facing"]
				var qpal: Dictionary = e["pal"]
				var fl3 := sin(e["age"] * 34.0)
				L.draw_line(qp + Vector2(-qf * 1.5, 1.0), qp + Vector2(-qf * 6.5, 4.0), qpal["parrot2"], 1.6)
				L.draw_line(qp + Vector2(-qf * 1.5, 1.0), qp + Vector2(-qf * 6.0, 5.5), Color(0.2, 0.4, 0.9), 1.0)
				L.draw_circle(qp, 2.6, qpal["parrot"])
				L.draw_colored_polygon(PackedVector2Array([qp + Vector2(-qf * 1.5, -1.0), qp + Vector2(-qf * 4.0, -4.0 - fl3 * 4.0),
					qp + Vector2(qf * 1.2, -0.8)]), Color(qpal["parrot"]).darkened(0.25))
				var qh := qp + Vector2(qf * 2.4, -2.2)
				L.draw_circle(qh, 1.9, qpal["parrot2"])
				L.draw_colored_polygon(PackedVector2Array([qh + Vector2(qf * 1.4, -0.8), qh + Vector2(qf * 3.4, 0.4), qh + Vector2(qf * 1.4, 1.0)]), qpal["beak"])
				L.draw_rect(Rect2(qh + Vector2(qf * 0.6 - 0.5, -1.0), Vector2(1, 1)), Color(0.05, 0.05, 0.05))
			"confetti":
				# a fluttering paper scrap
				var cc: Color = e["col"]
				cc.a = minf(1.0, life * 2.0)
				var cw := absf(cos(e["age"] * e["spin"])) * 1.6 + 0.4
				L.draw_rect(Rect2(e["p"] - Vector2(cw * 0.5, 0.6), Vector2(cw, 1.4)), cc)
			"juggle":
				# knives tumbling in a cascade over the juggler's hands
				var jf: Fighter = e["f"]
				var jpal: Dictionary = e["pal"]
				var jn: int = e["n"]
				var jc := jf.position + Vector2(jf.facing * 5.0, -36.0)
				for i in jn:
					var ph: float = e["age"] * 6.5 + i * TAU / maxf(jn, 1)
					var jp := jc + Vector2(cos(ph) * 7.0, -absf(sin(ph)) * 11.0 + 6.0)
					var kd := Vector2.from_angle(e["age"] * 16.0 + i * 1.7)
					L.draw_line(jp - kd * 3.8, jp + kd * 3.8, Color(0.07, 0.04, 0.1, jf.alpha), 2.4)
					L.draw_line(jp - kd * 3.3, jp - kd * 0.4, jpal["grip"], 1.3)
					L.draw_line(jp - kd * 0.4, jp + kd * 3.3, jpal["blade"], 1.3)
			"dizzy":
				# little stars circling the head of a foe who just got bonked
				var df: Fighter = e["f"]
				var hp2: Vector2 = df.position + Vector2(0, e["dy"])
				var ca := minf(1.0, life * 2.0) * df.alpha
				for i in 3:
					var sa: float = e["age"] * 7.0 + i * TAU / 3.0
					var sp := hp2 + Vector2(cos(sa) * 9.0, sin(sa) * 2.5)
					var cl := Color(1, 0.9, 0.3, ca)
					L.draw_line(sp + Vector2(-2.2, 0), sp + Vector2(2.2, 0), cl, 1.0)
					L.draw_line(sp + Vector2(0, -2.2), sp + Vector2(0, 2.2), cl, 1.0)
					L.draw_rect(Rect2(sp - Vector2(0.5, 0.5), Vector2(1, 1)), Color(1, 1, 1, ca))
			"aurora":
				# shimmering ribbons of northern lights across the sky
				var aa := minf(1.0, e["age"] * 2.5) * life
				for b in 3:
					var pts := PackedVector2Array()
					for i in 33:
						var x := i * W / 32.0
						pts.append(Vector2(x, 18.0 + b * 9.0 + sin(x * 0.045 + e["age"] * 2.0 + b * 1.7) * 6.0))
					var cl: Color = [Color(0.3, 1.0, 0.6), Color(0.4, 0.9, 1.0), Color(0.8, 0.5, 1.0)][b]
					cl.a = 0.4 * aa
					L.draw_polyline(pts, cl, 5.0 - b)
			"airbubble":
				# a little bubble of air under water
				var ab: Vector2 = e["p"]
				var abr: float = e["r"]
				L.draw_circle(ab, abr, Color(0.7, 0.92, 1.0, 0.35))
				L.draw_arc(ab, abr, 0.0, TAU, 10, Color(0.88, 0.98, 1.0, 0.85), 0.7)
			"curtain":
				_draw_stage_curtain(L, e)
			"aircrack":
				_draw_aircrack(L, e)
			"shard":
				# a splinter of broken air, flashing as it turns over
				var shp: Vector2 = e["p"]
				var shr: float = e["rot"]
				var shs: float = e["s"]
				var shc := Color(0.75, 0.9, 1.0).lerp(Color.WHITE, absf(sin(shr * 2.0)))
				if e.has("col"):
					shc = Color(e["col"]).lightened(0.3 * absf(sin(shr * 2.0)))
				shc.a = clampf(life * 1.4, 0.0, 0.95)
				L.draw_colored_polygon(PackedVector2Array([shp + Vector2.from_angle(shr) * shs, shp + Vector2.from_angle(shr + 2.3) * shs * 0.6,
					shp + Vector2.from_angle(shr - 1.9) * shs * 0.8]), shc)
			"ghostspear":
				# a valkyrie's spear of pale light, its point along "dir"
				var gsp: Vector2 = e["p"]
				var gsd: Vector2 = e["dir"]
				var gsn := gsd.orthogonal()
				var gsa := float(e["a"]) * clampf(life, 0.0, 1.0)
				L.draw_line(gsp - gsd * 34.0, gsp, Color(0.5, 0.8, 1.0, 0.35 * gsa), 4.0)
				L.draw_line(gsp - gsd * 34.0, gsp - gsd * 6.0, Color(0.85, 0.96, 1.0, gsa), 1.4)
				L.draw_colored_polygon(PackedVector2Array([gsp, gsp - gsd * 7.0 + gsn * 2.6, gsp - gsd * 10.0, gsp - gsd * 7.0 - gsn * 2.6]), Color(1, 1, 1, gsa))
				for s: float in [-1.0, 1.0]:
					L.draw_colored_polygon(PackedVector2Array([gsp - gsd * 11.0, gsp - gsd * 17.0 + gsn * s * 6.0, gsp - gsd * 15.0]), Color(0.75, 0.92, 1.0, 0.8 * gsa))
			"daisy":
				# a perfectly ordinary little flower
				var dyg: float = e["grow"]
				var dyp: Vector2 = e["p"]
				var dyw := sin(float(e["age"]) * 14.0) * 1.2 * float(e["wig"]) + sin(float(e["age"]) * 2.0)
				var dyh := dyp + Vector2(dyw, -13.0 * dyg)
				var dys := PackedVector2Array([dyp, dyp + Vector2(-1.5, -6.0 * dyg), dyh])
				L.draw_polyline(dys, Color(0.1, 0.22, 0.08), 3.0)
				L.draw_polyline(dys, Color(0.35, 0.7, 0.25), 1.4)
				L.draw_line(dyp + Vector2(-1, -4.0 * dyg), dyp + Vector2(4, -7.0) * dyg, Color(0.35, 0.7, 0.25), 1.6)
				for i in 7:
					L.draw_circle(dyh + Vector2.from_angle(i * TAU / 7.0) * 3.2 * dyg, 2.5 * dyg, Color(0.3, 0.2, 0.3))
				for i in 7:
					L.draw_circle(dyh + Vector2.from_angle(i * TAU / 7.0) * 3.2 * dyg, 1.8 * dyg, Color(1, 1, 0.96))
				L.draw_circle(dyh, 1.9 * dyg, Color(1.0, 0.8, 0.2))
			"quoit":
				_draw_quoit(L, e)
			"wedge":
				_draw_wedge(L, e)
			"claytablet":
				_draw_claytablet(L, e)
			"starbull":
				_draw_starbull(L, e)
			"roda":
				_draw_roda(L, e)
			"dromon":
				_draw_dromon(L, e)
			"axerune":
				_draw_axerune(L, e)
			"faemote":
				_draw_faemote(L, e)
			"faeribbon":
				_draw_faeribbon(L, e)
			"bigdandelion":
				_draw_bigdandelion(L, e)
			"faeseed":
				_faeseed(L, e["p"], e["v"], 3.0, e["col"], life)
			"stonepillar":
				_draw_stonepillar(L, e)
			"groundrift":
				_draw_groundrift(L, e)
			"jawtrap":
				_draw_jawtrap(L, e)
			"butterfly":
				_draw_butterfly(L, e)
			"fluttergale":
				_draw_fluttergale(L, e)
			"galepetal":
				_draw_galepetal(L, e)
			"wyrmpearl":
				_draw_wyrmpearl(L, e)
			"trolldawn":
				_draw_trolldawn(L, e)
			"blackout":
				_draw_blackout(L, e)
			"caveroof":
				_draw_caveroof(L, e)
			"xmas":
				_draw_xmas(L, e)
			"fairyring":
				_draw_fairyring(L, e)
			"corpsebit":
				_draw_corpsebit(L, e)
			"snowman":
				_draw_snowman(L, e)
			"stalactite":
				_draw_stalactite(L, e["p"], e["s"], 5.0)
			"orcaxe":
				_draw_orcaxe(L, e)
			"qistream":
				_draw_qistream(L, e)
			"paperseal":
				_draw_paperseal(L, e)
			"burrow":
				_draw_burrow(L, e)
			"canopy":
				_draw_canopy(L, e)
			"seaserpent":
				_draw_seaserpent(L, e)
			"prismcell":
				_draw_prismcell(L, e)
			"shadowrun":
				_draw_shadowrun(L, e)
			"blackmoon":
				_draw_blackmoon(L, e)
			"daylightraven":
				_draw_daylightraven(L, e)
			"ringpost":
				_draw_ringpost(L, e)
			"luchacomet":
				_draw_luchacomet(L, e) 
			"sharkfin":
				_draw_sharkfin(L, e)
			"bigshark":
				_draw_bigshark(L, e)
			"draco":
				_draw_draco(L, e)
			"frieze":
				_draw_frieze(L, e)
			"splitrock":
				_draw_splitrock(L, e)
			"swordstar":
				_draw_swordstar(L, e)
			"bladewheel":
				_draw_bladewheel(L, e)
			"thornwall":
				_draw_thornwall(L, e)
			"lionmane":
				_draw_lionmane(L, e)
			"bowline":
				_draw_bowline(L, e)
			"eyegleam":
				_draw_eyegleam(L, e)
			"rungu":
				# the Maasai throwing club, end over end
				var rgp: Vector2 = e["p"]
				var rgv := Vector2.from_angle(float(e["age"]) * 22.0 * float(e["spin"]))
				L.draw_line(rgp - rgv * 7.0, rgp + rgv * 5.0, Color(0.07, 0.04, 0.1), 4.0)
				L.draw_circle(rgp + rgv * 6.0, 4.0, Color(0.07, 0.04, 0.1))
				L.draw_line(rgp - rgv * 6.0, rgp + rgv * 5.0, e["pal"]["grip"], 2.0)
				L.draw_circle(rgp + rgv * 6.0, 3.0, e["pal"]["grip"])
			"dawn":
				_draw_dawn(L, e)
			"mtbolt":
				# a bolt out of a magitek gun: a hot core in a coloured streak
				var mbp: Vector2 = e["p"]
				var mbd := Vector2(e["v"]).normalized()
				var mbc: Color = e["col"]
				var mbw := 2.0 if e["big"] else 1.0
				L.draw_line(mbp - mbd * 13.0 * mbw, mbp, Color(mbc.r, mbc.g, mbc.b, 0.35), 4.0 * mbw)
				L.draw_line(mbp - mbd * 9.0 * mbw, mbp, mbc, 2.2 * mbw)
				L.draw_line(mbp - mbd * 5.0 * mbw, mbp, Color(1, 1, 0.9), 1.1 * mbw)
			"reticle":
				# the trooper's targeting ring: four brackets round a turning
				# ring, a new mark lit for every lock
				var rtp: Vector2 = e["p"]
				var rtr: float = e["r"]
				var rtk: int = e["lock"]
				var rtc := Color(1.0, 0.8, 0.3) if rtk == 0 else Color(1.0, 0.3, 0.25)
				var rta: float = float(e["age"]) * (2.0 if rtk == 0 else 4.0)
				for i in 4:
					var ra0 := rta + i * TAU / 4.0
					L.draw_arc(rtp, rtr * 0.72, ra0, ra0 + 0.9, 8, rtc, 1.0)
					var sgn := Vector2(1 if i % 2 == 0 else -1, 1 if i < 2 else -1)
					var cor := rtp + sgn * rtr
					L.draw_line(cor, cor - Vector2(sgn.x * 6.0, 0), rtc, 1.4)
					L.draw_line(cor, cor - Vector2(0, sgn.y * 6.0), rtc, 1.4)
				L.draw_line(rtp - Vector2(3, 0), rtp + Vector2(3, 0), rtc, 1.0)
				L.draw_line(rtp - Vector2(0, 3), rtp + Vector2(0, 3), rtc, 1.0)
				for i in rtk:
					L.draw_rect(Rect2(rtp + Vector2(-7 + i * 5, -rtr - 6), Vector2(4, 3)), rtc)
			"flood":
				_draw_flood(L, e)
			"waterjet":
				# a hard jet of water from a to b, "w" wide, breaking into foam
				var ja: Vector2 = e["a"]
				var jb: Vector2 = e["b"]
				var jw: float = e["w"]
				if jw > 0.2 and ja.distance_to(jb) > 1.0:
					var jn := (jb - ja).normalized().orthogonal()
					var jt: float = e["age"] * 40.0
					L.draw_line(ja, jb, Color(0.12, 0.4, 0.7, 0.75), jw + 2.0)
					L.draw_line(ja, jb, Color(0.4, 0.75, 1.0, 0.9), jw)
					for k in 3:
						var jo := jn * sin(jt * 0.5 + k * 2.1) * jw * 0.35
						var js := fmod(jt * 0.04 + k * 0.33, 1.0)
						L.draw_line(ja.lerp(jb, js * 0.7) + jo, ja.lerp(jb, minf(1.0, js * 0.7 + 0.3)) + jo, Color(0.92, 0.98, 1.0, 0.9), 1.0)
					for k in 7:
						L.draw_circle(jb + Vector2.from_angle(k * 0.9 + jt) * jw * 0.6, 1.4 + (k % 3) * 0.7, Color(0.92, 0.98, 1.0, 0.8))
			"tallgrass":
				_draw_tallgrass(L, e)
			"gravepit":
				_draw_gravepit(L, e)
			"corpsemoon":
				_draw_corpsemoon(L, e)
			"rime":
				_draw_rime(L, e)
			"tremor":
				# rings running out along the ground, seen at a low angle
				for k in 2:
					var tr: float = e["r"] * (1.0 - k * 0.4)
					var ring := PackedVector2Array()
					for i in 25:
						ring.append(e["p"] + Vector2(cos(i / 24.0 * TAU) * tr, sin(i / 24.0 * TAU) * tr * 0.25))
					var rc: Color = e["col"]
					rc.a = clampf(life, 0.0, 1.0) * (0.8 - k * 0.3)
					L.draw_polyline(ring, rc, 1.5)
			"riddle":
				# a burning question mark, swelling in and bobbing; it bursts
				# outward as it fades
				var ql: float = clampf(life, 0.0, 1.0)
				var qr: float = e["r"] * minf(1.0, e["age"] * 5.0) * (1.6 - 0.6 * ql)
				var qp: Vector2 = e["p"] + Vector2(0, sin(e["age"] * 4.0) * 1.5)
				var qc: Color = e["col"]
				for pass_i in 2:
					var c2 := Color(0.12, 0.05, 0.1, ql) if pass_i == 0 else Color(qc.r, qc.g, qc.b, ql)
					var qw := 5.0 if pass_i == 0 else 2.6
					L.draw_arc(qp + Vector2(0, -qr * 0.55), qr * 0.55, -PI, PI * 0.5, 18, c2, qw)
					L.draw_line(qp + Vector2(0, -1.0), qp + Vector2(0, qr * 0.45), c2, qw)
					L.draw_circle(qp + Vector2(0, qr * 0.95), qw * 0.55, c2)
			"claw":
				# three parallel rakes drawn in along the swipe
				var p: Vector2 = e["p"]
				var g := minf(1.0, e["age"] * 14.0)
				var cd: Vector2 = e["d"]
				var cpp := Vector2(-cd.y, cd.x)
				for i in 3:
					var o := cpp * (i - 1) * 4.0
					L.draw_line(p + o - cd * 10.0, p + o - cd * 10.0 + cd * 20.0 * g, Color(1, 0.9, 0.9, life), 2.0)
					L.draw_line(p + o - cd * 9.0, p + o - cd * 9.0 + cd * 18.0 * g, Color(0.9, 0.2, 0.25, life * 0.8), 0.8)
			"cut":
				var p: Vector2 = e["p"]
				var g := minf(1.0, e["age"] * 12.0) * 14.0
				L.draw_line(p + Vector2(-g, -g), p + Vector2(g, g), Color(1, 1, 1, life), 2.0)
				L.draw_line(p + Vector2(g, -g), p + Vector2(-g, g), Color(0.8, 0.9, 1, life), 1.0)
			"wave":
				var p: Vector2 = e["p"]
				var fc: float = e["facing"]
				_crescent(L, p, fc, -75, 75, 11, 5.0, Color(1, 0.75, 0.15, life))
				_crescent(L, p + Vector2(fc, 0), fc, -60, 60, 10, 2.5, Color(1, 1, 0.75, life))
			"handaxe":
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				var ad := Vector2.from_angle(e["age"] * 20.0 * e["spin"])
				if e.get("kpinga", false):
					_draw_kpinga(L, p, ad, pal)
					continue
				var ap := Vector2(-ad.y, ad.x)
				var T := p + ad * 5.0
				L.draw_line(p - ad * 8.0, p + ad * 8.0, Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(p - ad * 7.0, p + ad * 7.0, pal["grip"], 2.0)
				if e.get("star", false):
					# the Chasqui's star-headed mace, end over end
					for i in 6:
						var sv := ad.rotated(i * TAU / 6.0)
						var sn := Vector2(-sv.y, sv.x)
						L.draw_colored_polygon(PackedVector2Array([T + sn * 2.2, T + sv * 6.5, T - sn * 2.2]), pal["blade"])
					L.draw_circle(T, 2.4, pal["blade_hi"])
					continue
				L.draw_colored_polygon(PackedVector2Array([T - ad * 3.0 + ap, T + ad * 2.0 + ap, T + ad * 4.5 + ap * 7.0, T - ad * 5.5 + ap * 7.0]), pal["blade"])
			"scythe":
				# the thrown reaper's scythe, spinning end over end in a pale blur
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				var ad := Vector2.from_angle(e["age"] * 16.0 * e["spin"])
				var ap: Vector2 = Vector2(-ad.y, ad.x) * e["facing"]
				L.draw_arc(p, 17.0, 0.0, TAU, 28, Color(0.6, 1.0, 0.95, 0.22), 2.0)
				var h := p - ad * 4.0
				L.draw_line(h - ad * 9.0, h + ad * 15.5, Color(0.07, 0.04, 0.1), 2.5)
				L.draw_line(h - ad * 9.0, h + ad * 15.5, pal["grip"], 1.5)
				var T := h + ad * 15.0
				L.draw_colored_polygon(PackedVector2Array([T + ad * 1.5, T + ap * 5.0 + ad * 1.6, T + ap * 10.0 + ad * 0.2,
					T + ap * 14.0 - ad * 4.0, T + ap * 9.5 - ad * 1.6, T + ap * 5.0 - ad * 0.6, T - ad * 0.8]), pal["blade"])
				L.draw_line(T + ap * 5.0 - ad * 0.6, T + ap * 9.5 - ad * 1.6, pal["blade_hi"], 0.7)
				L.draw_line(T + ap * 9.5 - ad * 1.6, T + ap * 13.5 - ad * 3.8, pal["blade_hi"], 0.6)
				L.draw_circle(T, 1.1, pal["gold"])
			"parry":
				# crossed glints and a ring where the blades meet
				var cp: Vector2 = e["p"]
				var r := 3.0 + (1.0 - life) * 9.0
				L.draw_arc(cp, r, 0.0, TAU, 16, Color(1, 1, 0.85, life), 1.0)
				var ln := 4.0 + life * 5.0
				L.draw_line(cp + Vector2(-ln, -ln), cp + Vector2(ln, ln), Color(1, 1, 1, life), 1.5)
				L.draw_line(cp + Vector2(-ln, ln), cp + Vector2(ln, -ln), Color(1, 1, 1, life), 1.5)
			"halo":
				# a golden ring over the head with a soft column of light
				var hp: Vector2 = e["p"]
				var a := minf(1.0, life * 1.5)
				L.draw_rect(Rect2(hp.x - 9, hp.y, 18, GROUND - hp.y), Color(1, 0.95, 0.6, 0.18 * a))
				L.draw_arc(hp, 6.0, 0.0, TAU, 20, Color(1, 0.9, 0.4, a), 2.0)
				L.draw_arc(hp, 6.0, 0.0, TAU, 20, Color(1, 1, 0.9, a * 0.8), 1.0)
			"aegis":
				# a tall shield of light that swells as it fades
				var sp: Vector2 = e["p"]
				var sz := 1.0 + (1.0 - life) * 0.3
				var pts := PackedVector2Array()
				for v in [Vector2(0, -15), Vector2(7, -11), Vector2(7, 3), Vector2(0, 12), Vector2(-7, 3), Vector2(-7, -11)]:
					pts.append(sp + v * sz)
				# (Absorb / Reflect tint it with their skill color)
				var pcol: Color = e.get("col", Color(0.45, 0.8, 1.0))
				L.draw_colored_polygon(pts, Color(pcol.r, pcol.g, pcol.b, 0.35 * life))
				pts.append(pts[0])
				var pedge := pcol.lerp(Color.WHITE, 0.7) if e.has("col") else Color(0.85, 0.97, 1.0)
				L.draw_polyline(pts, Color(pedge.r, pedge.g, pedge.b, life), 1.5)
				L.draw_line(sp + Vector2(0, -10) * sz, sp + Vector2(0, 7) * sz, Color(1, 1, 1, 0.6 * life), 1.0)
			"knife":
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				var kd: Vector2 = e["v"].normalized()
				L.draw_line(p - kd * 4.0, p + kd * 4.0, Color(0.07, 0.04, 0.1), 2.6)
				L.draw_line(p - kd * 3.5, p - kd * 0.5, pal["grip"], 1.4)
				L.draw_line(p - kd * 0.5, p + kd * 3.5, pal["blade"], 1.4)
				L.draw_line(p - kd * 8.0, p - kd * 4.0, Color(1, 1, 1, 0.35), 1.0)
			"orb":
				# quadratic bezier a -> b -> c, with a short fading tail
				for j in range(4, -1, -1):
					var k := clampf(e["age"] / e["dur"] - j * 0.04, 0.0, 1.0)
					var op: Vector2 = e["a"].lerp(e["b"], k).lerp(e["b"].lerp(e["c"], k), k)
					var r: float = (3.2 if e["big"] else 2.4) * (1.0 - j * 0.18)
					var oc: Color = e.get("col", Color(0.8, 0.4, 1.0))
					var od := oc.darkened(0.65)
					od.a = 0.6 * (1.0 - j * 0.2)
					L.draw_circle(op, r + 1.0, od)
					oc.a = 1.0 - j * 0.2
					L.draw_circle(op, r, oc)
					if j == 0:
						L.draw_circle(op, r * 0.45, Color(1, 0.9, 1, 1))
			"ember":
				var ec := Color(1, 0.95, 0.4).lerp(Color(0.9, 0.2, 0.05), 1.0 - life)
				if e.has("col"):
					var ecb: Color = e["col"]
					ec = ecb.lightened(0.5).lerp(ecb.darkened(0.5), 1.0 - life)
				ec.a = minf(1.0, life * 1.5)
				L.draw_circle(e["p"], e["r"] * (0.4 + 0.6 * life), ec)
			"bolt":
				var pts: PackedVector2Array = e["pts"]
				L.draw_polyline(pts, Color(1, 1, 0.55, life), 3.0)
				L.draw_polyline(pts, Color(1, 1, 1, life), 1.0)
				L.draw_circle(pts[pts.size() - 1], 6.0 * life, Color(1, 1, 0.7, life * 0.7))
			"circle":
				var cc: Color = e["col"]
				cc.a = life
				var cp: Vector2 = e["p"]
				L.draw_set_transform(cp + Vector2(0, -1), 0.0, Vector2(1, 0.35))
				L.draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 32, cc, 1.5)
				L.draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 32, cc, 1.0)
				for i in 6:
					var ang: float = e["age"] * 3.0 + i * TAU / 6.0
					L.draw_rect(Rect2(Vector2.from_angle(ang) * 12.5 - Vector2(1, 1), Vector2(2, 2)), cc)
				L.draw_set_transform(Vector2.ZERO)
			"arrow":
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				var fc: float = e["facing"]
				var k: float = e.get("k", 1.7 if e.get("siege", false) else 1.0)  # a greatbow's bolt is far heavier
				var ax := Vector2(fc, 0)
				if e.has("dirv"):
					ax = e["dirv"]
				var ay := Vector2(-ax.y, ax.x) * fc
				if e["power"]:
					L.draw_circle(p, 4.0 * k, e.get("glow", Color(1, 1, 0.7, 0.5)))
				if e.get("dart", false):
					# a blowgun dart: a thin splinter with a tuft of kapok at the back
					# and a tip wet with poison
					L.draw_line(p - ax * 9.0, p, Color(0.07, 0.04, 0.1), 2.0)
					L.draw_line(p - ax * 8.0, p, pal["bamboo"], 0.8)
					L.draw_circle(p - ax * 8.5, 2.2, Color(0.07, 0.04, 0.1))
					L.draw_circle(p - ax * 8.5, 1.5, pal["fluff"])
					L.draw_line(p - ax * 2.0, p + ax * 1.5, pal["blade"], 1.2)
				elif e.get("bone", false):
					# a rib torn loose and loosed as an arrow: a pale curved shaft,
					# a knob at the nock and a splintered point
					var rq := PackedVector2Array()
					for i in 6:
						var f := i / 5.0
						rq.append(p - ax * (16.0 * (1.0 - f)) + ay * sin(f * PI) * 1.8)
					L.draw_polyline(rq, Color(0.07, 0.04, 0.1), 3.0)
					L.draw_circle(rq[0], 2.0, Color(0.07, 0.04, 0.1))
					L.draw_polyline(rq, pal["blade"], 1.4)
					L.draw_circle(rq[0], 1.2, pal["blade"])
					L.draw_colored_polygon(PackedVector2Array([p - ay * 1.4, p + ax * 4.0, p + ay * 1.4]), pal["blade"])
				else:
					L.draw_line(p - ax * 14 * k, p, Color(0.07, 0.04, 0.1), 2.5 * k)
					L.draw_line(p - ax * 13 * k, p, pal["grip"], 1.0 * k)
					L.draw_line(p - ax * 13 * k - ay * 2 * k, p - ax * 10 * k, Color.WHITE, 1.0)
					L.draw_line(p - ax * 13 * k + ay * 2 * k, p - ax * 10 * k, Color.WHITE, 1.0)
					L.draw_colored_polygon(PackedVector2Array([p - ay * 1.5 * k, p + ax * 4 * k, p + ay * 1.5 * k]), pal["blade"])
			"javelin":
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				# "ang" tips one that has stuck in something: below 0 lets the butt sag
				var fc := Vector2(float(e["facing"]), 0).rotated(float(e.get("ang", 0.0)) * float(e["facing"]))
				var fn := Vector2(-fc.y, fc.x) * 2.0
				L.draw_line(p - fc * 17.0, p + fc * 12.0, Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(p - fc * 16.0, p + fc * 11.0, pal["grip"], 1.5)
				L.draw_colored_polygon(PackedVector2Array([p + fc * 10.0 - fn, p + fc * 17.0, p + fc * 10.0 + fn]), pal["blade"])
			"text":
				var tc: Color = e["col"]
				tc.a = life
				_text(L, e["s"], e["p"].round(), 2, tc, true)
			"number":
				var nc: Color = e["col"]
				nc.a = life
				_text(L, e["s"], (e["p"] + Vector2(0, e["y"])).round(), e["sc"], nc, true)
	if flash > 0.0:
		L.draw_rect(Rect2(-8, -8, W + 16, PANEL_Y + 8), Color(1, 1, 1, flash * 0.75))


## The Vandal's plunder, flung from the sling ("kind"): a marble bust of
## some emperor, a gold goblet, a candlestick, or the whole loot sack;
## "spin" turns it as it flies.
func _draw_loot(L: CanvasItem, e: Dictionary) -> void:
	var c: Vector2 = e["p"]
	var sp: float = e.get("spin", 0.0)
	var al: float = clampf(e["life"] * 3.0, 0.0, 1.0)
	var R := func(x: float, y: float) -> Vector2: return c + Vector2(x, y).rotated(sp)
	match String(e.get("kind", "bust")):
		"crab":
			# an indignant crab
			var cr := Color(0.92, 0.34, 0.22, al)
			for s in [-1.0, 1.0]:
				for i in 3:
					L.draw_line(R.call(s * 2.0, 0.6), R.call(s * (4.4 - i * 0.5), 1.4 + i * 1.1), cr.darkened(0.2), 0.8)
				L.draw_line(R.call(s * 2.4, -0.8), R.call(s * 4.4, -2.4), cr, 1.0)
				L.draw_circle(R.call(s * 4.6, -3.4), 1.5, cr)
				L.draw_line(R.call(s * 0.9, -1.4), R.call(s * 1.0, -3.2), cr, 0.6)
				L.draw_circle(R.call(s * 1.0, -3.2), 0.6, Color(0.08, 0.04, 0.06, al))
			L.draw_colored_polygon(PackedVector2Array([R.call(-3.4, -0.4), R.call(-1.8, -2.0), R.call(1.8, -2.0), R.call(3.4, -0.4), R.call(1.8, 1.8), R.call(-1.8, 1.8)]), cr)
		"boot":
			# an old boot, the sole coming away
			var bt := Color(0.42, 0.29, 0.19, al)
			L.draw_colored_polygon(PackedVector2Array([R.call(-3.0, -5.0), R.call(0.8, -5.0), R.call(1.0, -0.6), R.call(4.6, 0.6), R.call(5.0, 2.8), R.call(-3.0, 2.8)]), bt)
			L.draw_line(R.call(-3.2, -4.6), R.call(1.0, -4.6), bt.lightened(0.25), 1.2)
			L.draw_line(R.call(-3.2, 3.2), R.call(4.4, 4.2), Color(0.2, 0.13, 0.1, al), 1.2)
			L.draw_line(R.call(0.2, -2.6), R.call(1.8, -2.2), Color(0.85, 0.8, 0.65, al), 0.6)
		"bust":
			var mb := Color(0.92, 0.9, 0.86, al)
			var ms := Color(0.7, 0.68, 0.66, al)
			L.draw_colored_polygon(PackedVector2Array([R.call(-3.4, 2.4), R.call(3.4, 2.4), R.call(2.6, 4.6), R.call(-2.6, 4.6)]), ms)
			L.draw_colored_polygon(PackedVector2Array([R.call(-1.4, 0.6), R.call(1.6, 0.6), R.call(1.4, 2.6), R.call(-1.2, 2.6)]), mb)
			L.draw_circle(R.call(0.0, -1.6), 3.0, mb)
			L.draw_colored_polygon(PackedVector2Array([R.call(2.4, -2.4), R.call(4.0, -0.8), R.call(2.6, -0.4)]), mb)
			L.draw_circle(R.call(-1.0, -0.8), 1.2, Color(ms.r, ms.g, ms.b, 0.6 * al))
			for i in 4:
				L.draw_circle(R.call(-2.4 + i * 1.2, -4.0 + absf(i - 1.5) * 0.5), 0.7, Color(0.45, 0.62, 0.3, al))  # a laurel wreath
		"goblet":
			var gd := Color(1.0, 0.8, 0.25, al)
			L.draw_colored_polygon(PackedVector2Array([R.call(-2.2, -2.6), R.call(2.2, -2.6), R.call(1.2, 0.2), R.call(-1.2, 0.2)]), gd)
			L.draw_line(R.call(0.0, 0.2), R.call(0.0, 2.2), gd, 0.8)
			L.draw_line(R.call(-1.4, 2.4), R.call(1.4, 2.4), gd, 0.9)
			L.draw_circle(R.call(-0.8, -1.8), 0.5, Color(1, 1, 0.85, al))
			L.draw_circle(R.call(0.4, -1.0), 0.5, Color(0.85, 0.15, 0.2, al))
		"candle":
			var cd := Color(0.95, 0.78, 0.3, al)
			L.draw_line(R.call(0.0, -3.6), R.call(0.0, 3.0), cd, 1.0)
			L.draw_line(R.call(-1.8, 3.2), R.call(1.8, 3.2), cd, 1.0)
			L.draw_line(R.call(-1.4, -3.6), R.call(1.4, -3.6), cd, 0.8)
			L.draw_line(R.call(0.0, -3.8), R.call(0.0, -5.6), Color(0.96, 0.94, 0.88, al), 1.0)
		"coin":
			# a flipped coin, turning edge-on and back
			var cw := 0.5 + absf(cos(sp * 3.0)) * 1.8
			L.draw_rect(Rect2(c - Vector2(cw * 0.5, 1.3), Vector2(cw, 2.6)), Color(1.0, 0.82, 0.25, al))
			if cw > 1.6:
				L.draw_rect(Rect2(c - Vector2(0.4, 0.8), Vector2(0.8, 0.8)), Color(1, 1, 0.8, al))
		"caber":
			# a highland caber: a long trimmed pine trunk, bark rings, pale ends
			var bk := Color(0.5, 0.33, 0.18, al)
			L.draw_colored_polygon(PackedVector2Array([R.call(-17.0, -2.4), R.call(17.0, -2.0), R.call(17.0, 2.0), R.call(-17.0, 2.4)]), bk)
			for i in 4:
				L.draw_line(R.call(-11.0 + i * 7.0, -2.2), R.call(-11.6 + i * 7.0, 2.2), Color(0.36, 0.23, 0.12, al), 0.8)
			L.draw_circle(R.call(17.0, 0.0), 2.0, Color(0.82, 0.66, 0.42, al))
			L.draw_circle(R.call(-17.0, 0.0), 2.4, Color(0.82, 0.66, 0.42, al))
		"pine":
			# a whole pine tree, "p" the foot of its trunk and the crown along
			# +x before the turn: spin -90 degrees stands it upright
			var gw: float = e.get("grow", 1.0)  # 0..1 as it shoots up
			var N := func(x: float, y: float) -> Vector2: return R.call(x * gw, y * gw)
			var tk := Color(0.42, 0.27, 0.15, al)
			L.draw_line(N.call(0.0, 0.0), N.call(22.0, 0.0), Color(0.1, 0.06, 0.06, al), 5.0 * gw)
			L.draw_line(N.call(0.0, 0.0), N.call(22.0, 0.0), tk, 3.2 * gw)
			for s in [-1.0, 0.0, 1.0]:
				L.draw_line(N.call(0.5, 0.0), N.call(-4.0 + absf(s), s * 4.0), tk, 1.4)
			for k in 4:
				var bx := 12.0 + k * 10.5
				var bw := 12.5 - k * 2.3
				L.draw_colored_polygon(PackedVector2Array([N.call(bx - 1.2, -bw - 1.2), N.call(bx + 17.5, 0.0), N.call(bx - 1.2, bw + 1.2)]), Color(0.05, 0.12, 0.08, al))
				L.draw_colored_polygon(PackedVector2Array([N.call(bx, -bw), N.call(bx + 16.0, 0.0), N.call(bx, bw)]), Color(0.16, 0.4, 0.22, al))
				L.draw_colored_polygon(PackedVector2Array([N.call(bx, -bw), N.call(bx + 16.0, 0.0), N.call(bx + 2.0, -bw * 0.3)]), Color(0.27, 0.55, 0.3, al))
		"turret":
			# the gnome's sentry gun, "p" its feet: "open" 0 is a brass box, 1
			# stands on three legs with the barrel out; "hot" lights the coils
			var td: float = e.get("dir", 1.0)
			var op: float = e.get("open", 0.0)
			var hot: float = e.get("hot", 0.0)
			var T := func(x: float, y: float) -> Vector2: return c + Vector2(x * td, y - op * 7.0).rotated(sp)
			var tb := Color(0.8, 0.6, 0.2, al)
			var ti := Color(0.3, 0.32, 0.37, al)
			var tg := Color(0.5, 1.0, 0.85, al)
			if op > 0.05:
				for lx in [-6.0, 1.0, 6.0]:
					L.draw_line(T.call(lx * 0.3, -1.0), c + Vector2(lx * op * td, 0.0), Color(0.07, 0.04, 0.1, al), 3.0)
					L.draw_line(T.call(lx * 0.3, -1.0), c + Vector2(lx * op * td, 0.0), ti, 1.6)
				var rc: float = e.get("kick", 0.0)
				L.draw_line(T.call(3.0 - rc, -5.0), T.call(4.0 + op * 10.0 - rc, -5.0), Color(0.07, 0.04, 0.1, al), 4.2)
				L.draw_line(T.call(3.0 - rc, -5.0), T.call(4.0 + op * 10.0 - rc, -5.0), ti, 2.6)
				for k in 2:
					L.draw_line(T.call(6.6 + k * 3.0 - rc, -7.0), T.call(6.6 + k * 3.0 - rc, -3.0), tb.lerp(tg, hot), 1.4)
				if hot > 0.0:
					L.draw_circle(T.call(15.0, -5.0), 2.0 + hot * 5.0, Color(0.5, 1.0, 0.85, 0.4 * hot * al))
					L.draw_circle(T.call(15.0, -5.0), 1.0 + hot * 2.0, Color(0.95, 1.0, 1.0, hot * al))
			L.draw_colored_polygon(PackedVector2Array([T.call(-6.0, 1.0), T.call(6.0, 1.0), T.call(6.0, -9.6), T.call(-6.0, -9.6)]), Color(0.07, 0.04, 0.1, al))
			L.draw_colored_polygon(PackedVector2Array([T.call(-5.0, 0.0), T.call(5.0, 0.0), T.call(5.0, -8.6), T.call(-5.0, -8.6)]), tb)
			L.draw_line(T.call(-5.0, -8.0), T.call(5.0, -8.0), Color(1.0, 0.86, 0.5, al), 1.0)
			L.draw_circle(T.call(0.0, -4.4), 2.4, ti)
			L.draw_circle(T.call(0.0, -4.4), 1.5, tg)
		"rock":
			var rr: float = e.get("r", 5.0)
			L.draw_circle(c, rr, Color(0.5, 0.48, 0.45, al))
			L.draw_circle(R.call(-rr * 0.3, -rr * 0.3), rr * 0.5, Color(0.7, 0.68, 0.64, al))
			L.draw_circle(R.call(rr * 0.4, rr * 0.25), rr * 0.25, Color(0.36, 0.34, 0.32, al))
		"ironfist":
			# the magitek golem's fist in flight: an iron block, a brass cuff,
			# rivet knuckles, and the rocket's flame out of the wrist ("back":
			# the jet fires forward, braking on the way home)
			var fd: float = e.get("dir", 1.0)
			var big: float = 2.1 if e.get("big", false) else 1.75  # the golem is drawn 1.75x
			var F := func(x: float, y: float) -> Vector2: return c + Vector2(x * fd, y) * big
			var jx: float = 7.0 if e.get("back", false) else -7.0
			var fl := 0.8 + sin(e["age"] * 50.0) * 0.2
			L.draw_colored_polygon(PackedVector2Array([F.call(-3.4, -1.8), F.call(-3.4 + jx * fl * 0.9, 0.0), F.call(-3.4, 1.8)]) if jx < 0.0 else
				PackedVector2Array([F.call(3.4, -1.8), F.call(3.4 + jx * fl * 0.9, 0.0), F.call(3.4, 1.8)]), Color(1.0, 0.55, 0.15, al))
			L.draw_colored_polygon(PackedVector2Array([F.call(-3.4, -1.0), F.call(-3.4 + jx * fl * 0.5, 0.0), F.call(-3.4, 1.0)]) if jx < 0.0 else
				PackedVector2Array([F.call(3.4, -1.0), F.call(3.4 + jx * fl * 0.5, 0.0), F.call(3.4, 1.0)]), Color(1.0, 0.95, 0.6, al))
			var ic := Color(0.42, 0.44, 0.47, al)
			L.draw_colored_polygon(PackedVector2Array([F.call(-2.6, -2.6), F.call(3.0, -2.8), F.call(3.2, 2.6), F.call(-2.4, 2.8)]), ic)
			L.draw_line(F.call(-2.4, -2.6), F.call(-2.2, 2.8), Color(0.78, 0.59, 0.18, al), 1.6)
			for k in 3:
				L.draw_circle(F.call(2.3, -1.6 + k * 1.6), 0.5, Color(0.62, 0.65, 0.7, al))
		"binding":
			# the jitte officer's cord wound round the foe: three turns of rope
			# pinning the arms, its loose end trailing
			var rc := Color(0.78, 0.69, 0.5, al)
			for k in 3:
				var y := -6.0 + k * 5.0
				L.draw_arc(c + Vector2(0, y), 6.0, PI * 0.1, PI * 0.9, 10, rc, 1.2)
				L.draw_arc(c + Vector2(0, y), 6.0, PI * 1.1, PI * 1.9, 10, Color(rc.r * 0.7, rc.g * 0.7, rc.b * 0.7, al * 0.8), 0.8)
			L.draw_line(c + Vector2(5.0, 6.0), c + Vector2(7.0, 12.0 + sin(e["age"] * 4.0)), rc, 0.8)
		"blade":
			# a sword knocked out of the foe's hands, cartwheeling away
			L.draw_line(R.call(-4.0, 0.0), R.call(-1.0, 0.0), Color(0.3, 0.2, 0.12, al), 1.6)
			L.draw_line(R.call(-1.0, -2.0), R.call(-1.0, 2.0), Color(0.8, 0.7, 0.4, al), 1.0)
			L.draw_line(R.call(-0.6, 0.0), R.call(10.0, 0.0), Color(0.85, 0.88, 0.92, al), 1.6)
			L.draw_line(R.call(0.0, -0.4), R.call(9.0, -0.4), Color(1, 1, 1, al * 0.7), 0.5)
		"fish":
			# a whole herring, of all things
			var fb := Color(0.55, 0.7, 0.82, al)
			L.draw_colored_polygon(PackedVector2Array([R.call(5.0, 0.0), R.call(1.6, -2.2), R.call(-3.0, -0.8), R.call(-3.0, 0.8), R.call(1.6, 2.2)]), fb)
			L.draw_colored_polygon(PackedVector2Array([R.call(-2.6, 0.0), R.call(-5.4, -2.4), R.call(-4.6, 0.0), R.call(-5.4, 2.4)]), fb.darkened(0.2))
			L.draw_circle(R.call(3.2, -0.6), 0.6, Color(0.05, 0.05, 0.08, al))
		"sack":
			var sk := Color(0.62, 0.48, 0.3, al)
			L.draw_circle(R.call(0.0, 0.6), 4.0, sk)
			L.draw_colored_polygon(PackedVector2Array([R.call(-1.6, -2.6), R.call(1.6, -2.6), R.call(1.0, -4.8), R.call(-1.0, -4.8)]), sk)
			L.draw_line(R.call(-1.4, -2.8), R.call(1.4, -2.8), Color(0.35, 0.25, 0.15, al), 0.8)
			L.draw_circle(R.call(-1.2, 0.0), 1.2, Color(0.72, 0.58, 0.38, al))
			L.draw_circle(R.call(0.4, -4.6), 0.7, Color(1.0, 0.8, 0.25, al))


## The diver's sea, filling the field up to the height "top": blue water over
## everything, shafts of light leaning through it, a bright rolling surface.
func _draw_flood(L: CanvasItem, e: Dictionary) -> void:
	var top: float = e["top"]
	var floor_y := PANEL_Y
	if top >= floor_y - 1.0:
		return
	var ft: float = e["age"]
	var line := PackedVector2Array()
	for i in 34:
		var x := -10.0 + i * 8.4
		line.append(Vector2(x, top + sin(x * 0.06 + ft * 2.6) * 1.8 + sin(x * 0.13 - ft * 3.4) * 0.9))
	var body := line.duplicate()
	body.append(Vector2(W + 12, floor_y))
	body.append(Vector2(-12, floor_y))
	var deep := Color(0.02, 0.14, 0.38, 0.44)
	var cols := PackedColorArray()
	for i in line.size():
		cols.append(Color(0.1, 0.45, 0.72, 0.27))
	cols.append(deep)
	cols.append(deep)
	L.draw_polygon(body, cols)
	var tall := floor_y - top
	for i in 5:
		var sx := 18.0 + i * 54.0 + sin(ft * 0.7 + i * 1.8) * 10.0
		var sa := 0.07 + 0.04 * sin(ft * 1.3 + i * 2.3)
		L.draw_colored_polygon(PackedVector2Array([Vector2(sx, top + 2), Vector2(sx + 12, top + 2), Vector2(sx + 12 - tall * 0.2, floor_y), Vector2(sx - 12 - tall * 0.3, floor_y)]),
			Color(0.75, 0.95, 1.0, sa))
	L.draw_polyline(line, Color(0.85, 0.98, 1.0, 0.9), 1.6)


## Tall grass across the whole field, taller than a crouching fighter: "grow"
## (0..1) brings it up, it parts and shakes round "rx" as hard as "rush", and
## "eye" (0..1) opens a pair of tiger's eyes in it at "ep".
func _draw_tallgrass(L: CanvasItem, e: Dictionary) -> void:
	var grow: float = e["grow"]
	if grow < 0.02:
		return
	var gt: float = e["age"]
	var rx: float = e["rx"]
	var rush: float = e["rush"]
	for row in 2:
		var base := GROUND + 1.0 + row * 8.0
		for i in 66:
			var h := absf(fmod(sin(i * 12.9898 + row * 78.233) * 43758.5453, 1.0))
			var x := -6.0 + i * 4.1 + h * 3.0 + row * 2.0
			var tall := (30.0 + h * 20.0) * grow
			var near := clampf(1.0 - absf(x - rx) / 20.0, 0.0, 1.0) * rush
			var lean := sin(gt * 1.6 + x * 0.05) * 3.0 + (x - rx) * near * 0.7 + sin(gt * 34.0 + i) * 3.0 * near
			var tip := Vector2(x + lean + (h - 0.5) * 6.0, base - tall * (1.0 - near * 0.25))
			var mid := Vector2(x + lean * 0.35, base - tall * 0.55)
			var gc := Color(0.2, 0.32, 0.12).lerp(Color(0.5, 0.56, 0.2), h) if row == 0 else Color(0.3, 0.42, 0.14).lerp(Color(0.72, 0.7, 0.3), h)
			L.draw_line(Vector2(x, base + 4.0), mid, gc.darkened(0.25), 2.6)
			L.draw_line(mid, tip, gc, 1.5)
	var eye: float = e["eye"]
	if eye > 0.01:
		var ep: Vector2 = e["ep"]
		for s in [-1.0, 1.0]:
			var c := ep + Vector2(s * 5.0, 0)
			L.draw_circle(c, 6.0, Color(1.0, 0.6, 0.1, 0.2 * eye))
			var o := 2.6 * eye
			L.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 3.8, 1.2), c + Vector2(0, -o), c + Vector2(s * 3.8, -1.6), c + Vector2(0, o)]), Color(1.0, 0.78, 0.15))
			L.draw_line(c + Vector2(0, -o * 0.8), c + Vector2(0, o * 0.8), Color(0.1, 0.04, 0.02), 1.2)


## Earth broken open at "p", "w" to each side: "open" (0..1) heaves up the rim.
## "hand" (0..1) is the draugr's, reaching up out of it on the "side" he is on
## (-1 left, 1 right), and "grip" (0..1) shuts the fingers.
func _draw_gravepit(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"] + Vector2(0, 2.0)
	var w: float = e["w"]
	var open: float = e["open"]
	var hand: float = e["hand"]
	if hand > 0.02:
		var s: float = e["side"]
		var grip: float = e["grip"]
		var skin := Color("#5a86ac")
		var dark := Color(0.07, 0.08, 0.14)
		var root := p + Vector2(s * 9.0, 0)
		var wrist := root + Vector2(-s * 1.5, -11.0 * hand)
		L.draw_line(root, wrist, dark, 6.5)
		L.draw_circle(wrist, 4.4, dark)
		# the fingers reach over towards the ankle, then close on it
		var tips := []
		for k in 4:
			var an := lerpf(-1.75 + k * 0.42, -0.75 + k * 0.42, grip)
			var dv := Vector2(-s * cos(an), sin(an))
			var dv2 := Vector2(-s * cos(an + 0.3 + grip * 1.1), sin(an + 0.3 + grip * 1.1))
			var q := wrist + dv * 5.5 * hand
			tips.append([q, q + dv2 * 4.5 * hand])
		for t: Array in tips:
			L.draw_line(wrist, t[0], dark, 3.4)
			L.draw_line(t[0], t[1], dark, 3.2)
		L.draw_line(root, wrist, skin, 4.5)
		L.draw_line(root + Vector2(-s * 1.4, 0), wrist + Vector2(-s * 1.4, 0), skin.lightened(0.25), 1.0)
		L.draw_line(root.lerp(wrist, 0.35), root.lerp(wrist, 0.55), Color("#e0b040"), 5.0)
		L.draw_circle(wrist, 3.2, skin)
		for t: Array in tips:
			L.draw_line(wrist, t[0], skin, 1.9)
			L.draw_line(t[0], t[1], skin.lightened(0.12), 1.7)
			L.draw_circle(t[1], 0.9, Color("#2c211a"))
	if open < 0.03:
		return
	# the near lip of it, in front of whoever is standing in there
	var lip := PackedVector2Array([p + Vector2(-w, 1.0)])
	for i in 11:
		var f := i / 10.0 * 2.0 - 1.0
		lip.append(p + Vector2(f * w, -(1.0 - f * f) * 2.5 * open - absf(sin(i * 2.6)) * 2.6 * open))
	lip.append(p + Vector2(w, 1.0))
	lip.append(p + Vector2(w * 0.6, 3.5))
	lip.append(p + Vector2(-w * 0.6, 3.5))
	L.draw_colored_polygon(lip, Color(0.24, 0.17, 0.13))
	L.draw_polyline(lip.slice(1, 12), Color(0.47, 0.35, 0.25), 1.2)
	for i in 8:
		var f := i / 7.0 * 2.0 - 1.0
		var q := p + Vector2(f * (w + 3.0), 0.5 - absf(sin(i * 4.1)) * 2.0 * open)
		var r := (1.4 + absf(sin(i * 1.9)) * 1.5) * open
		L.draw_circle(q, r + 0.7, Color(0.12, 0.08, 0.07))
		L.draw_circle(q, r, Color(0.4, 0.29, 0.21) if i % 2 else Color(0.31, 0.23, 0.18))


## A full moon coming out from behind the clouds: "a" is how much of it there
## is, "part" (0..1) how far the clouds have drawn aside.
func _draw_corpsemoon(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["a"]
	var part: float = e["part"]
	if a < 0.01:
		return
	for k in 3:
		L.draw_circle(p, 18.0 + k * 7.0 * (0.4 + part), Color(0.6, 0.85, 1.0, 0.09 * a * (0.3 + part)))
	L.draw_circle(p, 14.0, Color(0.86, 0.95, 1.0, a))
	for c: Array in [[-4.0, -3.0, 3.2], [4.5, 2.0, 2.6], [-1.5, 6.0, 2.0], [5.0, -6.0, 1.6]]:
		L.draw_circle(p + Vector2(c[0], c[1]), c[2], Color(0.66, 0.78, 0.88, a))
	for s: float in [-1.0, 1.0]:
		var c := p + Vector2(s * (7.0 + part * 30.0), s * 3.0)
		for i in 5:
			L.draw_circle(c + Vector2((i - 2) * 7.0, sin(i * 2.0 + s) * 2.0), 8.5 - absf(i - 2.0) * 1.8, Color(0.1, 0.12, 0.2, a * (1.0 - part * 0.45)))


## Ice closing over a foe standing at "p", "w" to each side and "h" high:
## "grow" (0..1) is how far up it has climbed. Once "broken" is set it flies to
## pieces.
func _draw_rime(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	var h: float = e["h"]
	if e.get("broken", false):
		var bt: float = e.get("bt", 0.0)
		var al := clampf(float(e["life"]) * 1.5, 0.0, 1.0)
		for i in 18:
			var r0 := absf(fmod(sin(i * 12.9898) * 43758.5453, 1.0))
			var r1 := absf(fmod(sin(i * 78.233) * 12543.123, 1.0))
			var q := p + Vector2((r0 - 0.5) * 2.0 * w, -r1 * h) + Vector2((r0 - 0.5) * 220.0, -60.0 - r1 * 90.0) * bt + Vector2(0, 300.0 * bt * bt)
			q.y = minf(q.y, GROUND + 1.0)
			var sz := 2.0 + r1 * 4.0
			var an := r0 * TAU + bt * 9.0 * (r1 - 0.5)
			L.draw_colored_polygon(PackedVector2Array([q + Vector2.from_angle(an) * sz, q + Vector2.from_angle(an + 2.0) * sz * 0.6, q + Vector2.from_angle(an + 3.9) * sz * 0.7]),
				Color(0.65, 0.9, 1.0, 0.85 * al) if i % 3 else Color(0.95, 1.0, 1.0, al))
		return
	var grow: float = e["grow"]
	if grow < 0.03:
		return
	# a cluster of crystals, the middle ones tallest
	for i in 7:
		var f := (i - 3) / 3.0
		var tall := h * grow * (1.0 - absf(f) * 0.42 + (0.07 if i % 2 == 0 else 0.0))
		var x := p.x + f * w * 0.8
		var cw := w * 0.36
		var lean := f * 3.0
		var pts := PackedVector2Array([Vector2(x - cw, p.y + 2.0), Vector2(x - cw + lean, p.y - tall * 0.82), Vector2(x + lean * 1.5, p.y - tall),
			Vector2(x + cw + lean, p.y - tall * 0.76), Vector2(x + cw, p.y + 2.0)])
		L.draw_colored_polygon(pts, Color(0.45, 0.78, 1.0, 0.08))
		L.draw_polyline(pts, Color(0.82, 0.96, 1.0, 0.32), 1.0)
		L.draw_line(Vector2(x - cw * 0.4, p.y - 2.0), Vector2(x - cw * 0.4 + lean, p.y - tall * 0.75), Color(1, 1, 1, 0.14), 1.0)


## A theatre's red curtain over the field: "top" (0..1) lowers the swagged
## border, "shut" (0..1) draws the two halves together.
func _draw_stage_curtain(L: CanvasItem, e: Dictionary) -> void:
	var shut: float = e["shut"]
	var top: float = e["top"]
	var h := PANEL_Y
	var ct: float = e["age"]
	var red := Color(0.62, 0.07, 0.12)
	var dark := Color(0.36, 0.03, 0.08)
	var gold := Color(0.95, 0.76, 0.3)
	if shut > 0.01:
		var wd := (W * 0.5 + 3.0) * shut
		for s in 2:
			# each half is a row of folds, bunched up when it is drawn back
			var edge := -2.0 if s == 0 else W + 2.0
			var d := 1.0 if s == 0 else -1.0
			for i in 9:
				var x0 := edge + d * wd * i / 9.0
				var x1 := edge + d * wd * (i + 1) / 9.0
				var bot := h - 1.0 + sin(ct * 3.0 + i * 1.3) * 0.8
				L.draw_colored_polygon(PackedVector2Array([Vector2(x0, -8), Vector2(x1 + d, -8), Vector2(x1 + d, bot), Vector2(x0, bot)]), red if i % 2 == 0 else red.lerp(dark, 0.45))
				L.draw_line(Vector2(x0, -8), Vector2(x0, bot), dark, 1.4)
				L.draw_line(Vector2(lerpf(x0, x1, 0.45), -8), Vector2(lerpf(x0, x1, 0.45), bot), red.lightened(0.16), 1.0)
			var inner := edge + d * wd
			L.draw_line(Vector2(inner, -8), Vector2(inner, h - 1.0), gold, 1.6)
			L.draw_line(Vector2(edge, h - 4.0), Vector2(inner, h - 4.0), gold, 2.0)
	if top > 0.0:
		# the border: five swags, fringed in gold
		var y := lerpf(-30.0, 0.0, top)
		L.draw_rect(Rect2(-8, y - 12.0, W + 16, 17), red)
		for i in 5:
			var cx := W * (i + 0.5) / 5.0
			var pts := PackedVector2Array()
			for k in 11:
				var a := PI * k / 10.0
				pts.append(Vector2(cx + cos(a) * W * 0.102, y + 4.0 + sin(a) * 13.0))
			L.draw_colored_polygon(pts, red if i % 2 == 0 else red.lerp(dark, 0.3))
			L.draw_polyline(pts, gold, 1.6)
			L.draw_arc(Vector2(cx, y + 2.0), 9.0, 0.5, PI - 0.5, 8, dark, 1.0)


## The air cracking like a pane of glass round "p": "grow" (0..1) runs the
## cracks outward; "seed" keeps them the same from frame to frame.
func _draw_aircrack(L: CanvasItem, e: Dictionary) -> void:
	var grow: float = e["grow"]
	if grow <= 0.0:
		return
	var c: Vector2 = e["p"]
	var r := RandomNumberGenerator.new()
	r.seed = int(e["seed"])
	var arms := []
	for i in 9:
		var ang := i * TAU / 9.0 + r.randf_range(-0.25, 0.25)
		var pts := PackedVector2Array([c])
		var q := c
		for k in 5:
			ang += r.randf_range(-0.35, 0.35)
			var ln := r.randf_range(7.0, 15.0)
			var f := clampf(grow * 5.0 - k, 0.0, 1.0)
			if f <= 0.0:
				continue  # (still drawing from r, so the rest stays put)
			q += Vector2.from_angle(ang) * ln * f
			pts.append(q)
		arms.append(pts)
	for pts: PackedVector2Array in arms:
		if pts.size() > 1:
			L.draw_polyline(pts, Color(0.1, 0.15, 0.3, 0.6), 2.4)
			L.draw_polyline(pts, Color(0.95, 0.99, 1.0, 0.95), 1.0)
	# the rings that join them up
	for k: int in [1, 3]:
		for i in arms.size():
			var p0: PackedVector2Array = arms[i]
			var p1: PackedVector2Array = arms[(i + 1) % arms.size()]
			if p0.size() > k + 1 and p1.size() > k + 1 and (i + k) % 4 != 0:
				L.draw_line(p0[k], p1[k], Color(0.95, 0.99, 1.0, 0.7), 0.8)


## The sun coming up on the paladin's side of the field: "rise" (0..1) lifts it
## over the horizon at "p", "a" is how strong the light is.
func _draw_dawn(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["a"]
	var c: Vector2 = e["p"]
	var up: float = e["rise"]
	if up < 0.05 or a <= 0.0:
		return
	var sc := c + Vector2(0, 26.0 - up * 58.0)
	for i in 14:
		var ang := -PI * (i + 0.5) / 14.0 + sin(float(e["age"]) * 0.5) * 0.06
		var v := Vector2.from_angle(ang)
		var n := v.orthogonal() * (17.0 if i % 2 == 0 else 10.0) * up
		var ln := 210.0 * up
		L.draw_polygon(PackedVector2Array([sc, sc + v * ln - n, sc + v * ln + n]),
			PackedColorArray([Color(1.0, 0.85, 0.4, 0.3 * a), Color(1.0, 0.8, 0.4, 0.0), Color(1.0, 0.8, 0.4, 0.0)]))
	for k in 3:
		# the disc, cut off at the horizon while it is still coming up
		var r := 34.0 - k * 6.0
		if sc.y - r > c.y - 2.0:
			continue
		var low := asin(clampf((c.y - sc.y) / r, -1.0, 1.0))
		var pts := PackedVector2Array()
		for i in 25:
			pts.append(sc + Vector2.from_angle(lerpf(low, -PI - low, i / 24.0)) * r)
		if low > PI * 0.49:
			pts.remove_at(24)  # a whole circle: the ends meet
		L.draw_colored_polygon(pts, Color(1.0, 0.82 + k * 0.06, 0.4 + k * 0.2, 0.17 * a))


## The Agojie's wall of acacia thorn at "x": "grow" (0..1) is how much of it
## has come up, "shake" (decays) rattles it.
func _draw_thornwall(L: CanvasItem, e: Dictionary) -> void:
	var g: float = e["grow"]
	if g < 0.03:
		return
	var sh: float = e["shake"]
	e["shake"] = maxf(0.0, sh - 0.06)
	var x: float = e["x"] + sin(float(e["age"]) * 60.0) * sh * 1.5
	for pass_i in 2:
		for i in 15:
			var h := absf(fmod(sin(i * 12.9898 + 4.1) * 43758.5453, 1.0))
			var h2 := absf(fmod(sin(i * 78.233 + 1.7) * 24634.634, 1.0))
			var a := Vector2(x + (h - 0.5) * 22.0, GROUND + 2.0 - (i % 5) * 9.0 * g)
			var b := a + Vector2((h2 - 0.5) * 30.0, -(10.0 + h * 12.0) * g)
			b.y = maxf(b.y, GROUND - 48.0 * g)
			var m := (a + b) * 0.5 + Vector2((h - 0.5) * 12.0, 3.0 - h2 * 6.0)
			var c := Color(0.07, 0.04, 0.1) if pass_i == 0 else Color(0.42, 0.3, 0.2).lerp(Color(0.6, 0.46, 0.3), h2)
			var w := 4.0 if pass_i == 0 else 2.0
			L.draw_line(a, m, c, w)
			L.draw_line(m, b, c, w * 0.8)
			if pass_i == 0:
				continue
			for k in 4:
				var q := a.lerp(m, k / 2.0) if k < 2 else m.lerp(b, (k - 1) / 2.0)
				var s := 1.0 if (i + k) % 2 == 0 else -1.0
				L.draw_line(q, q + Vector2(s * 4.2, -2.6) * g, Color(0.95, 0.9, 0.76), 1.0)
			L.draw_circle(b, 2.4 * g, Color(0.36, 0.48, 0.2))
			L.draw_circle(m + Vector2(2, -2), 1.8 * g, Color(0.5, 0.62, 0.28))


## Where f's eye is on screen (from the last drawn frame).
func _eye_pt(f: Fighter) -> Vector2:
	if f._eye.length() < 6.0:
		return f.position + Vector2(f.facing * 18.0, -24.0)  # a beast that keeps no eye point
	return f.position + Vector2(f.facing * f._eye.x, f._eye.y) * Fighter.S * f.size


## The mane the Maasai warrior sees on the foe "f": tufts all round the head
## and two round ears; "grow" is 0..1.
func _draw_lionmane(L: CanvasItem, e: Dictionary) -> void:
	var f: Fighter = e["f"]
	var g: float = e["grow"]
	if g < 0.03 or f.alpha < 0.05:
		return
	var k := Fighter.S * f.size
	var c := f.position + Vector2(f.facing * (f._eye.x - 1.6), f._eye.y + 0.4) * k
	if f._eye.length() < 6.0:
		c = f.position + Vector2(f.facing * 18.0, -24.0)  # a beast that keeps no eye point
	var r := 4.4 * k
	if f.trex or f.dragon:
		r *= 2.0  # a head that size wants a mane to match
	for pass_i in 2:
		var gr := 1.0 - pass_i
		for i in 18:
			var v := Vector2.from_angle(i * TAU / 18.0)
			var n := Vector2(-v.y, v.x)
			var ln := r + ((6.0 if i % 2 == 0 else 4.4) + sin(float(e["age"]) * 5.0 + i) * 0.5) * g
			var col := Color(0.07, 0.04, 0.1) if pass_i == 0 else (Color(0.72, 0.38, 0.12) if i % 2 == 0 else Color(0.92, 0.6, 0.2))
			L.draw_colored_polygon(PackedVector2Array([c + v * (r - 0.6 - gr) + n * (1.6 + gr), c + v * (r - 0.6 - gr) - n * (1.6 + gr), c + v * (ln + gr * 1.6)]), col)
		for s: float in [-1.0, 1.0]:
			L.draw_circle(c + Vector2(s * r * 0.9, -r * 1.25), (2.3 + gr) * g, Color(0.07, 0.04, 0.1) if pass_i == 0 else Color(0.92, 0.6, 0.2))


## The bowmen of Ta-Seti, standing in two ranks around "x" and reaching back
## from it: "rise" (0..1) brings them up out of the ground, "draw" (0..1) bends
## their bows at the sky.
func _draw_bowline(L: CanvasItem, e: Dictionary) -> void:
	var fc: float = e["facing"]
	var rise: float = e["rise"]
	var dr: float = e["draw"]
	for row in 2:
		for i in 9:
			var x: float = float(e["x"]) + fc * (44.0 - i * 17.0 - row * 8.0)
			if x < -10.0 or x > W + 10.0:
				continue
			var y := GROUND - 3.0 - (1 - row) * 7.0 + (1.0 - rise) * 12.0
			var c := Color(0.95, 0.7, 0.3, (0.34 if row == 0 else 0.5) * rise)
			var hd := Vector2(x, y - 30.0)
			L.draw_line(Vector2(x - 3, y), Vector2(x, y - 13), c, 2.6)
			L.draw_line(Vector2(x + 4, y), Vector2(x, y - 13), c, 2.6)
			L.draw_line(Vector2(x, y - 13), Vector2(x - fc, y - 26), c, 5.0)
			L.draw_circle(hd, 3.4, c)
			L.draw_line(hd + Vector2(-fc, -3), hd + Vector2(-fc * 3.5, -10), c, 1.8)
			var ax := Vector2.from_angle(lerpf(-0.2, -1.01, dr)) * Vector2(fc, 1)
			var ay := Vector2(-ax.y, ax.x)
			var s := Vector2(x - fc, y - 23)
			var h := s + ax * 10.0
			L.draw_line(s, h, c, 2.0)
			var pts := PackedVector2Array()
			for k in 9:
				var u := -1.0 + k * 0.25
				pts.append(h + ay * u * 14.0 + ax * (4.0 * (1.0 - u * u) - 1.0))
			L.draw_polyline(pts, c, 1.6)
			var st := h - ax * (2.0 + dr * 8.0)
			L.draw_line(pts[0], st, c, 0.8)
			L.draw_line(pts[8], st, c, 0.8)


## The glint the Ta-Seti sees in the eye of the foe "f": a point of light with
## four thin rays; "k" (0..1) is how bright it has got.
func _draw_eyegleam(L: CanvasItem, e: Dictionary) -> void:
	var k: float = e["k"]
	if k < 0.03:
		return
	var c := _eye_pt(e["f"])
	var r := (12.0 + sin(float(e["age"]) * 14.0) * 1.5) * k
	L.draw_circle(c, 4.5 * k, Color(1.0, 0.82, 0.4, 0.3))
	for i in 4:
		var v := Vector2.from_angle(i * PI * 0.5)
		var n := Vector2(-v.y, v.x) * 1.3
		L.draw_colored_polygon(PackedVector2Array([c + n, c + v * r, c - n]), Color(1.0, 0.95, 0.75, k))
	L.draw_circle(c, 1.5, Color(1, 1, 1, k))


## One of the Nihang's steel quoits at "p", spinning flat: "tilt" (0..1) is how
## far open its ring is seen.
func _draw_quoit(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var tl := absf(sin(float(e["age"]) * 9.0)) * 0.35 + 0.3
	for pass_i in 2:
		var pts := PackedVector2Array()
		for i in 17:
			var a := i * TAU / 16.0
			pts.append(p + Vector2(cos(a) * 7.5, sin(a) * 7.5 * tl))
		L.draw_polyline(pts, Color(0.07, 0.04, 0.1) if pass_i == 0 else Color(0.82, 0.88, 0.96), 4.0 if pass_i == 0 else 2.0)
	var g := float(e["age"]) * 26.0
	L.draw_circle(p + Vector2(cos(g) * 7.5, sin(g) * 7.5 * tl), 1.5, Color.WHITE)


## A corner of the Luchador's ring at "x": the post, its pad and three ropes
## running off to the side "side"; "rise" (0..1) brings it up, "dip" (decays)
## sags the ropes.
func _draw_ringpost(L: CanvasItem, e: Dictionary) -> void:
	var r: float = e["rise"]
	if r < 0.03:
		return
	var dip: float = e["dip"]
	e["dip"] = maxf(0.0, dip - 0.05)
	var x: float = e["x"]
	var side: float = e["side"]
	var ink := Color(0.07, 0.04, 0.1)
	var base := GROUND + 2.0 + (1.0 - r) * 46.0
	for i in 3:
		var y := base - 14.0 - i * 13.0
		if y > GROUND + 2.0:
			continue
		var pts := PackedVector2Array()
		for k in 5:
			pts.append(Vector2(x + side * k * 10.0, y + sin(k / 4.0 * PI) * (1.5 + sin(dip * 24.0) * dip * 5.0)))
		L.draw_polyline(pts, ink, 4.0)
		L.draw_polyline(pts, [Color(0.95, 0.3, 0.25), Color(0.96, 0.95, 0.9), Color(0.3, 0.5, 0.95)][i], 2.0)
	var h := minf(46.0, 46.0 * r)
	L.draw_rect(Rect2(x - 4.0, GROUND + 2.0 - h, 8.0, h), ink)
	L.draw_rect(Rect2(x - 3.0, GROUND + 3.0 - h, 6.0, h - 1.0), Color(0.62, 0.66, 0.74))
	L.draw_rect(Rect2(x - 3.0, GROUND + 3.0 - h, 2.0, h - 1.0), Color(0.85, 0.88, 0.94))
	if r > 0.5:
		L.draw_rect(Rect2(x - 5.0, base - 45.0, 10.0, 9.0), ink)
		L.draw_rect(Rect2(x - 4.0, base - 44.0, 8.0, 7.0), Color(1.0, 0.78, 0.25))


## The comet the Luchador comes down as: a burning head at "p" and a tail of
## fire streaming back against "v".
func _draw_luchacomet(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var d := (e["v"] as Vector2).normalized()
	var n := Vector2(-d.y, d.x)
	var g: float = e["age"]
	var layers := [[17.0, 92.0, Color(0.3, 0.5, 1.0, 0.35)], [13.0, 70.0, Color(1.0, 0.5, 0.15, 0.5)], [8.5, 46.0, Color(1.0, 0.85, 0.4, 0.65)]]
	for k in 3:
		var w: float = layers[k][0]
		var ln: float = float(layers[k][1]) * (1.0 + sin(g * 40.0 + k * 2.0) * 0.1)
		L.draw_colored_polygon(PackedVector2Array([p + n * w, p - n * w, p - d * ln + n * sin(g * 30.0 + k) * 4.0]), layers[k][2])
		L.draw_circle(p, w, layers[k][2])


## A shark's fin cutting the water at "x", "up" (0..1) out of it, its wake
## trailing behind the way it is going ("dir").
func _draw_sharkfin(L: CanvasItem, e: Dictionary) -> void:
	var up: float = e["up"]
	if up < 0.03:
		return
	var dir: float = e["dir"]
	var b := Vector2(float(e["x"]), float(e["y"]))
	var h := 17.0 * up
	var pts := PackedVector2Array([b + Vector2(dir * 9.0, 0), b + Vector2(dir * 3.0, -h * 0.7), b + Vector2(-dir * 5.0, -h), b + Vector2(-dir * 4.0, -h * 0.45), b + Vector2(-dir * 6.5, 0)])
	L.draw_colored_polygon(pts, Color(0.3, 0.38, 0.48))
	L.draw_line(b + Vector2(dir * 7.0, -1), b + Vector2(-dir * 3.0, -h * 0.9), Color(0.55, 0.64, 0.74), 1.5)
	pts.append(pts[0])
	L.draw_polyline(pts, Color(0.05, 0.05, 0.12), 1.5)
	for i in 4:
		var w := b + Vector2(-dir * (7.0 + i * 8.0), 1.0 + sin(float(e["age"]) * 14.0 + i) * 0.8)
		L.draw_line(w, w - Vector2(dir * (7.0 - i), 0), Color(0.92, 0.98, 1.0, 0.85 - i * 0.18), 2.0 - i * 0.3)
	L.draw_line(b + Vector2(dir * 9.0, 0), b + Vector2(dir * 13.0, -2.0), Color(0.95, 1.0, 1.0, 0.9), 1.6)


## A great shark standing on its tail, nose at "p" pointing straight up: "open"
## (0..1) is its mouth, "facing" the side its belly is on.
func _draw_bigshark(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var f: float = e["facing"]
	var op: float = e["open"]
	var a: float = e["life"]
	var ink := Color(0.05, 0.05, 0.12, a)
	var back := Color(0.3, 0.4, 0.52, a)
	var pale := Color(0.88, 0.93, 0.96, a)
	var P := func(x: float, y: float) -> Vector2: return p + Vector2(x * f, y)
	var gape := op * 9.0
	# the back half with the snout, the belly half with the jaw
	var backp := PackedVector2Array([P.call(-4.0 - gape, 0.0), P.call(-11.0 - gape * 0.7, 12.0), P.call(-17.0, 34.0), P.call(-18.0, 60.0), P.call(-12.0, 96.0), P.call(0.0, 96.0), P.call(0.0, 26.0), P.call(-2.0 - gape * 0.5, 16.0)])
	var bell := PackedVector2Array([P.call(5.0 + gape, 7.0), P.call(2.0 + gape * 0.4, 17.0), P.call(0.0, 26.0), P.call(0.0, 96.0), P.call(10.0, 96.0), P.call(15.0, 60.0), P.call(14.0, 34.0), P.call(10.0 + gape * 0.8, 15.0)])
	var fin := PackedVector2Array([P.call(-16.0, 40.0), P.call(-30.0, 62.0), P.call(-17.0, 58.0)])
	var pec := PackedVector2Array([P.call(8.0, 44.0), P.call(24.0, 68.0), P.call(9.0, 60.0)])
	L.draw_colored_polygon(fin, back)
	L.draw_colored_polygon(pec, back.darkened(0.15))
	L.draw_colored_polygon(PackedVector2Array([P.call(-4.0 - gape * 0.8, 6.0), P.call(4.0 + gape * 0.8, 10.0), P.call(1.0, 30.0)]), Color(0.55, 0.12, 0.18, a))
	L.draw_colored_polygon(backp, back)
	L.draw_colored_polygon(bell, pale)
	for poly: PackedVector2Array in [backp, bell, fin, pec]:
		poly.append(poly[0])
		L.draw_polyline(poly, ink, 1.5)
	for i in 4:
		var u := P.call(-3.0 - gape * lerpf(0.95, 0.5, i / 3.0), 3.0 + i * 4.0) as Vector2
		L.draw_colored_polygon(PackedVector2Array([u, u + Vector2(0, 3.4), u + Vector2(f * 4.0, 1.6)]), Color(1, 1, 1, a))
		var l := P.call(4.0 + gape * lerpf(0.95, 0.4, i / 3.0), 8.0 + i * 3.2) as Vector2
		L.draw_colored_polygon(PackedVector2Array([l, l + Vector2(0, 3.0), l + Vector2(-f * 3.6, 1.4)]), Color(1, 1, 1, a))
	L.draw_circle(P.call(-9.0 - gape * 0.4, 19.0), 2.2, ink)
	L.draw_circle(P.call(-9.4 - gape * 0.4, 18.4), 0.8, Color(1, 1, 1, a))
	for i in 3:
		L.draw_line(P.call(-7.0, 33.0 + i * 4.0), P.call(-1.0, 35.0 + i * 4.0), ink, 1.2)


## The draco, the Dacians' wolf-headed standard, flying free: "pts" is where
## its head has lately been (newest first) and its long cloth body follows
## them; "open" (0..1) is its mouth.
func _draw_draco(L: CanvasItem, e: Dictionary) -> void:
	var pts: Array = e["pts"]
	if pts.size() < 3:
		return
	var ink := Color(0.07, 0.04, 0.1)
	var g: float = e["age"]
	var n := pts.size()
	for pass_i in 2:
		for i in range(n - 2, 0, -1):
			var f := i / float(n)
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var sway := Vector2(0, sin(g * 13.0 - i * 0.7) * 3.0 * f)
			var w := lerpf(11.0, 2.0, f)
			L.draw_line(a + sway, b + sway, ink if pass_i == 0 else (Color(0.82, 0.2, 0.18) if (i / 3) % 2 == 0 else Color(0.95, 0.72, 0.25)), w + (3.0 if pass_i == 0 else 0.0))
	var h: Vector2 = pts[0]
	var d := (h - (pts[2] as Vector2)).normalized()
	if d.length() < 0.5:
		d = Vector2(1, 0)
	var u := Vector2(d.y, -d.x)
	if u.y > 0.0:
		u = -u
	var op: float = e["open"]
	var up := PackedVector2Array([h - d * 9.0 + u * 6.0, h - d * 2.0 + u * 8.0, h + d * 15.0 + u * (3.0 + op * 5.0), h + d * 14.0 + u * (0.5 + op * 4.0), h - d * 4.0])
	var lo := PackedVector2Array([h - d * 9.0 - u * 4.0, h - d * 4.0, h + d * 11.0 - u * (1.0 + op * 6.0), h + d * 9.0 - u * (4.0 + op * 6.0), h - d * 3.0 - u * 6.0])
	var ear := PackedVector2Array([h - d * 8.0 + u * 5.0, h - d * 12.0 + u * 14.0, h - d * 2.0 + u * 7.0])
	var bz := Color(0.85, 0.66, 0.3)
	for poly: PackedVector2Array in [ear, lo, up]:
		L.draw_colored_polygon(poly, bz)
		poly.append(poly[0])
		L.draw_polyline(poly, ink, 1.5)
	for i in 3:
		var q := h + d * (4.0 + i * 3.6) + u * (0.2 + op * (1.6 + i))
		L.draw_colored_polygon(PackedVector2Array([q - d * 1.4, q + d * 1.4, q - u * 3.4]), Color(1, 1, 0.94))
	L.draw_circle(h + d * 1.0 + u * 4.6, 1.8, Color(0.8, 0.1, 0.1))
	L.draw_circle(h + d * 1.4 + u * 5.0, 0.7, Color.WHITE)


## One carved man of the frieze at p (his feet), facing f: "arm" and "wp" are
## the angles of his arm and weapon, "lean" tips him over; "cap" gives him the
## Dacian's peaked cap, otherwise a crested helmet ("split" opens it in two).
func _frieze_man(L: CanvasItem, p: Vector2, f: float, arm: float, wp: float, lean: float, cap: bool, split: bool, legs: bool, c: Color) -> void:
	var dn := Vector2(sin(lean) * f, -cos(lean))
	var fw := Vector2(cos(lean) * f, sin(lean))
	var hip := p + dn * 15.0
	var sh := hip + dn * 14.0
	var hd := sh + dn * 7.0
	if legs:
		L.draw_line(p + Vector2(-5, 0), hip, c, 4.5)
		L.draw_line(p + Vector2(f * 7.0, 0), hip, c, 4.5)
	L.draw_colored_polygon(PackedVector2Array([hip - fw * 5.5 - dn * 5.0, hip + fw * 5.5 - dn * 5.0, sh + fw * 6.0, sh - fw * 6.0]), c)
	L.draw_circle(hd, 4.6, c)
	var ad := Vector2(cos(arm) * f, sin(arm))
	var hn := sh + ad * 11.0
	L.draw_line(sh, hn, c, 4.0)
	var wd := Vector2(cos(wp) * f, sin(wp))
	if cap:
		L.draw_colored_polygon(PackedVector2Array([hd - fw * 5.0 + dn * 1.0, hd - fw * 2.0 + dn * 9.0, hd + fw * 5.0 + dn * 8.0, hd + fw * 5.0 + dn * 1.0]), c)
		var q := hn + wd * 8.0
		L.draw_line(hn - wd * 6.0, q, c, 2.6)
		for i in 5:
			var e := q + wd.rotated(f * (0.1 + i * 0.26)) * 5.0
			L.draw_line(q, e, c, 3.0)
			q = e
	elif split:
		for s: float in [-1.0, 1.0]:
			L.draw_colored_polygon(PackedVector2Array([hd + fw * s * 5.0 + dn * 5.0, hd + fw * s * 11.0 + dn * 8.0, hd + fw * s * 8.0 + dn * 13.0, hd + fw * s * 4.0 + dn * 10.0]), c)
		L.draw_line(hn, hn + wd * 12.0, c, 2.4)
	else:
		L.draw_line(hd - fw * 5.0 + dn * 4.0, hd + fw * 4.0 + dn * 8.0, c, 4.0)
		L.draw_line(hn, hn + wd * 12.0, c, 2.4)
		var sc := sh + fw * 8.0 - dn * 5.0
		L.draw_colored_polygon(PackedVector2Array([sc + Vector2(-4, -11), sc + Vector2(4, -11), sc + Vector2(4, 11), sc + Vector2(-4, 11)]), c)


## The story of the fight, carved on a marble column and filling the screen:
## "cover" (0..1) brings it in, "turn" (0..2) winds it from scene to scene, "crack"
## (0..1) breaks it. "foot" is 0 for a foe on foot, 1 for a rider, 2 a beast.
func _draw_frieze(L: CanvasItem, e: Dictionary) -> void:
	var cv: float = e["cover"]
	if cv < 0.02:
		return
	var f: float = e["facing"]
	var top := 22.0
	var bot := lerpf(top, GROUND + 14.0, cv)
	var stone := Color(0.84, 0.81, 0.74)
	var lit := Color(0.96, 0.94, 0.88)
	var shade := Color(0.58, 0.54, 0.5)
	L.draw_rect(Rect2(-8, top, W + 16, bot - top), stone)
	for i in 8:
		# the round of the column: darker toward both sides
		var ew := 8.0 * (8 - i)
		L.draw_rect(Rect2(-8, top, ew, bot - top), Color(0.35, 0.3, 0.32, 0.06))
		L.draw_rect(Rect2(W + 8 - ew, top, ew, bot - top), Color(0.35, 0.3, 0.32, 0.06))
	if cv >= 0.98:
		var tn: float = e["turn"]
		for k in 3:
			var cx := W * 0.5 + f * (k - tn) * (W + 20.0)
			if absf(cx - W * 0.5) > W + 30.0:
				continue
			var y := GROUND - 8.0 - (cx - W * 0.5) * 0.06
			for pass_i in 3:
				# a shadow, a lit edge, then the figure itself
				var o: Vector2 = [Vector2(2, 2), Vector2(-1, -1), Vector2.ZERO][pass_i]
				var c: Color = [shade, lit, Color(0.76, 0.72, 0.65)][pass_i]
				var a := Vector2(cx - f * 34.0, y) + o
				var b := Vector2(cx + f * 30.0, y) + o
				var foot := int(e["foot"])
				if foot == 1:
					b += Vector2(0, -16)
				var arm: float = [0.5, -2.2, 0.35][k]
				var wp: float = [-0.9, -2.4, 0.2][k]
				if k == 2:
					a.x += f * 16.0
				_frieze_man(L, a, f, arm, wp, [0.0, -0.22, 0.4][k], true, false, true, c)
				if foot > 0:
					# a four-legged body, under the rider or on its own
					var hb := Vector2(cx + f * 34.0, y - 20.0) + o
					for s: float in [-13.0, -8.0, 9.0, 14.0]:
						L.draw_line(hb + Vector2(s, 0), hb + Vector2(s * 1.1, 20), c, 4.0)
					L.draw_line(hb + Vector2(-13, 0), hb + Vector2(13, 0), c, 14.0)
					L.draw_line(hb + Vector2(-f * 12, -2), hb + Vector2(-f * 22, -15), c, 8.0)
					L.draw_line(hb + Vector2(-f * 21, -15), hb + Vector2(-f * 30, -10), c, 6.0)
				if foot < 2:
					_frieze_man(L, b, -f, [0.4, 0.2, 2.2][k], [-1.2, -0.3, 2.6][k], [0.0, -0.1, -0.55][k], false, k == 2, foot == 0, c)
			# trees and a fortress wall, to fill the corners
			for s: float in [-1.0, 1.0]:
				var tp := Vector2(cx + s * 100.0, y)
				L.draw_line(tp, tp + Vector2(0, -44), shade, 5.0)
				for i in 3:
					L.draw_circle(tp + Vector2((i - 1) * 8.0, -50.0 - (i % 2) * 8.0), 9.0, shade)
					L.draw_circle(tp + Vector2((i - 1) * 8.0 - 1.0, -51.0 - (i % 2) * 8.0), 8.0, Color(0.76, 0.72, 0.65))
			var by := y - 92.0
			for i in 11:
				L.draw_rect(Rect2(cx - 124.0 + i * 24.0, by - (i % 2) * 2.0, 18, 8), shade)
				L.draw_rect(Rect2(cx - 125.0 + i * 24.0, by - 1.0 - (i % 2) * 2.0, 18, 8), lit)
		# the band's two slanting borders
		for y: float in [top + 12.0, GROUND + 2.0]:
			L.draw_line(Vector2(-8, y + f * 6.0), Vector2(W + 8, y - f * 6.0), shade, 6.0)
			L.draw_line(Vector2(-8, y + f * 6.0 - 2.0), Vector2(W + 8, y - f * 6.0 - 2.0), lit, 2.0)
	var ck: float = e["crack"]
	if ck > 0.01:
		var c0 := Vector2(W * 0.5 + f * 24.0, 88.0)
		for i in 9:
			var v := Vector2.from_angle(i * TAU / 9.0 + 0.3)
			var q := c0
			for k in 5:
				if k / 5.0 > ck:
					break
				var nx := q + v.rotated(sin(i * 7.3 + k * 3.1) * 0.7) * 27.0
				nx.y = clampf(nx.y, top, bot)
				L.draw_line(q, nx, Color(0.1, 0.06, 0.1), 3.0 - k * 0.4)
				q = nx
	L.draw_line(Vector2(-8, top), Vector2(W + 8, top), Color(0.07, 0.04, 0.1), 3.0)
	L.draw_line(Vector2(-8, bot), Vector2(W + 8, bot), Color(0.07, 0.04, 0.1), 3.0)


## The Hwarang's boulder, standing at "x" with its foot at "y": "cut" (0..1)
## draws the line of the stroke down it, "part" (0..1) lets the halves fall away.
func _draw_splitrock(L: CanvasItem, e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var pt: float = e["part"]
	var a: float = e["life"]
	var ink := Color(0.07, 0.04, 0.1, a)
	# the outline of each half, from the top of the cut round to its foot
	var halves := [[-1.0, [Vector2(-2, -62), Vector2(-13, -58), Vector2(-22, -42), Vector2(-21, -24), Vector2(-27, -8), Vector2(-25, 0), Vector2(1, 0)]],
		[1.0, [Vector2(-2, -62), Vector2(9, -56), Vector2(16, -44), Vector2(22, -30), Vector2(21, -14), Vector2(26, 0), Vector2(1, 0)]]]
	for hv: Array in halves:
		var s: float = hv[0]
		var piv := Vector2(x + s * 24.0, y)
		var rot := s * pt * 1.15
		var T := func(v: Vector2) -> Vector2: return piv + (Vector2(x, y) + v - piv).rotated(rot) + Vector2(s * pt * 6.0, 0)
		var pts := PackedVector2Array()
		for v: Vector2 in hv[1]:
			pts.append(T.call(v))
		L.draw_colored_polygon(pts, Color(0.46, 0.47, 0.52, a) if s < 0.0 else Color(0.38, 0.39, 0.45, a))
		L.draw_line(T.call(Vector2(s * 8.0, -50)), T.call(Vector2(s * 15.0, -34)), Color(0.64, 0.66, 0.7, a), 2.0)
		L.draw_line(T.call(Vector2(s * 12.0, -22)), T.call(Vector2(s * 19.0, -10)), Color(0.27, 0.28, 0.34, a), 2.0)
		L.draw_circle(T.call(Vector2(s * 12.0, -56)), 4.0, Color(0.35, 0.5, 0.28, a))
		L.draw_circle(T.call(Vector2(s * 18.0, -44)), 2.6, Color(0.42, 0.58, 0.32, a))
		pts.append(pts[0])
		if pt > 0.0:
			L.draw_polyline(pts, ink, 1.6)
	if pt <= 0.0:
		var rim := PackedVector2Array()
		for v: Vector2 in halves[0][1]:
			rim.append(Vector2(x, y) + v)
		rim.reverse()
		for i in range(1, 7):
			rim.append(Vector2(x, y) + (halves[1][1][i] as Vector2))
		L.draw_polyline(rim, ink, 1.6)
	var ct: float = e["cut"]
	if ct > 0.0 and pt < 0.4:
		var c0 := Vector2(x - 2, y - 66)
		L.draw_line(c0, c0.lerp(Vector2(x + 1, y), ct), Color(0.7, 0.92, 1.0, 0.6), 5.0)
		L.draw_line(c0, c0.lerp(Vector2(x + 1, y), ct), Color.WHITE, 2.0)


## The star that comes down to the Hwarang's sword, at "p".
func _draw_swordstar(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r := 9.0 + sin(float(e["age"]) * 20.0) * 2.0
	L.draw_line(p, p - Vector2(e["tail"]), Color(0.6, 0.85, 1.0, 0.4), 4.0)
	L.draw_circle(p, r * 0.8, Color(0.6, 0.85, 1.0, 0.35))
	for i in 4:
		var v := Vector2.from_angle(i * TAU / 4.0)
		var n := Vector2(-v.y, v.x)
		L.draw_colored_polygon(PackedVector2Array([p + n * 2.0, p + v * r * 1.4, p - n * 2.0]), Color(0.95, 0.98, 1.0))


## The Nihang's blade whirled so fast it is a wheel of steel round "p", "r"
## across.
func _draw_bladewheel(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	if r < 2.0:
		return
	var g := float(e["age"]) * 24.0 * float(e["facing"])
	L.draw_circle(p, r, Color(0.7, 0.82, 1.0, 0.16))
	for k in 3:
		var a0 := g + k * TAU / 3.0
		for i in 7:
			var a := a0 - i * 0.16 * float(e["facing"])
			L.draw_line(p + Vector2.from_angle(a) * r * 0.2, p + Vector2.from_angle(a) * r, Color(0.88, 0.94, 1.0, 0.75 - i * 0.1), 2.2 - i * 0.2)
	L.draw_arc(p, r, 0.0, TAU, 28, Color(1, 1, 1, 0.6), 1.5)


## One wedge of cuneiform at "p", its nail head at the back and its tail
## pointing along "ang"; "grow" (0..1) presses it in, "s" is its size.
func _draw_wedge(L: CanvasItem, e: Dictionary) -> void:
	var g: float = float(e["grow"]) * float(e.get("s", 1.0))
	if g < 0.05:
		return
	var p: Vector2 = e["p"]
	var d := Vector2.from_angle(float(e["ang"]))
	var n := Vector2(-d.y, d.x)
	var a := clampf(float(e["life"]) * 1.5, 0.0, 1.0)
	L.draw_circle(p, 6.0 * g, Color(1.0, 0.75, 0.3, 0.2 * a))
	for b: Array in [[1.4, Color(0.4, 0.16, 0.06, a)], [0.0, Color(1.0, 0.9, 0.5, a)]]:
		var o: float = b[0]
		L.draw_colored_polygon(PackedVector2Array([p - d * (4.0 * g + o) - n * (3.4 * g + o), p - d * (2.4 * g), p - d * (4.0 * g + o) + n * (3.4 * g + o), p + d * (7.0 * g + o * 1.5)]), b[1])


## A clay tablet in the air, its centre at "p", "s" times its usual 16 x 20,
## turned by "rot"; "glow" (0..1) lights its writing.
func _draw_claytablet(L: CanvasItem, e: Dictionary) -> void:
	var s: float = e["s"]
	if s < 0.08:
		return
	var gl: float = e.get("glow", 0.0)
	L.draw_set_transform(e["p"], float(e["rot"]), Vector2(s, s))
	if gl > 0.02:
		L.draw_circle(Vector2.ZERO, 15.0, Color(1.0, 0.85, 0.4, 0.22 * gl))
	var pts := PackedVector2Array([Vector2(-8, -7), Vector2(-6, -10), Vector2(6, -10), Vector2(8, -7), Vector2(8, 7), Vector2(6, 10), Vector2(-6, 10), Vector2(-8, 7)])
	L.draw_colored_polygon(pts, Color(0.78, 0.53, 0.35))
	L.draw_line(Vector2(-6, 8.6), Vector2(6, 8.6), Color(0.6, 0.36, 0.22), 2.0)
	L.draw_line(Vector2(-7, -6), Vector2(-5.4, -8.8), Color(0.92, 0.7, 0.5), 1.0)
	var mk := Color(0.4, 0.2, 0.12).lerp(Color(1.0, 0.95, 0.65), gl)
	for r in 5:
		L.draw_line(Vector2(-7, -5.0 + r * 3.2), Vector2(7, -5.0 + r * 3.2), Color(0.66, 0.42, 0.27), 0.6)
		for k in 5:
			var q := Vector2(-5.8 + k * 2.6, -7.6 + r * 3.2)
			if (r * 5 + k * 3) % 4 == 0:
				L.draw_line(q + Vector2(0.4, 0), q + Vector2(0.4, 2.0), mk, 1.0)
			else:
				L.draw_line(q + Vector2(0, 0.9), q + Vector2(1.8, 1.2), mk, 1.0)
	pts.append(pts[0])
	L.draw_polyline(pts, Color(0.07, 0.04, 0.1), 1.2 / maxf(s, 0.5))
	L.draw_set_transform(Vector2.ZERO)


## The Bull of Heaven, a constellation standing on "p": "drawn" (0..1) joins up
## its stars, "solid" (0..1) fills in the beast between them, "gallop" counts
## its strides and "dip" (0..1) lowers the horns.
func _draw_starbull(L: CanvasItem, e: Dictionary) -> void:
	var f: float = e["facing"]
	var p: Vector2 = e["p"]
	var a := clampf(float(e["life"]), 0.0, 1.0)
	var dp: float = e["dip"]
	var go: float = e["gallop"]
	var hd := Vector2(0, dp * 12.0)
	var lg := func(i: float) -> Vector2: return Vector2(cos(go * TAU + i) * 9.0, -maxf(0.0, sin(go * TAU + i)) * 6.0) if go > 0.0 else Vector2.ZERO
	# the outline, nose to tail and back along the belly
	var body: Array[Vector2] = [Vector2(45, -26) + hd, Vector2(40, -38) + hd, Vector2(30, -46) + hd, Vector2(14, -54), Vector2(-4, -46), Vector2(-28, -44), Vector2(-38, -34),
		Vector2(-34, -20), Vector2(-12, -17), Vector2(10, -16), Vector2(24, -22), Vector2(36, -20) + hd]
	var lines: Array[PackedVector2Array] = []
	var hoofs: Array[Array] = [[Vector2(-34, -22), 0.0], [Vector2(-24, -20), 1.3], [Vector2(10, -18), 3.0], [Vector2(20, -20), 4.2]]
	var loop := PackedVector2Array()
	for v in body:
		loop.append(p + Vector2(v.x * f, v.y))
	for h: Array in hoofs:
		var top: Vector2 = h[0]
		var ft: Vector2 = Vector2(top.x, 0) + lg.call(h[1])
		var knee := (top + ft) * 0.5 + Vector2(3, 0)
		lines.append(PackedVector2Array([p + Vector2(top.x * f, top.y), p + Vector2(knee.x * f, knee.y), p + Vector2(ft.x * f, ft.y)]))
	var tl := sin(float(e["age"]) * 6.0) * 4.0
	lines.append(PackedVector2Array([p + Vector2(-38 * f, -34), p + Vector2(-48 * f, -30 + tl), p + Vector2((-52 - tl) * f, -16)]))
	for s: Array in [[Vector2(38, -42), Vector2(50, -46), Vector2(54, -60)], [Vector2(31, -46), Vector2(36, -58), Vector2(46, -66)]]:
		var hn := PackedVector2Array()
		for v: Vector2 in s:
			hn.append(p + Vector2((v.x + hd.x) * f, v.y + hd.y))
		lines.append(hn)
	var solid: float = e["solid"]
	if solid > 0.01:
		L.draw_colored_polygon(loop, Color(0.12, 0.16, 0.42, 0.85 * solid * a))
		for i in lines.size():
			L.draw_polyline(lines[i], Color(0.2, 0.25, 0.55, 0.85 * solid * a) if i < 5 else Color(1.0, 0.85, 0.45, solid * a), 7.0 if i < 4 else 4.0)
	loop.append(loop[0])
	lines.push_front(loop)
	# gold lines, star to star, as far as it has been drawn
	var total := 0
	for l in lines:
		total += l.size() - 1
	var left := float(e["drawn"]) * total
	var gold := Color(1.0, 0.85, 0.45, a)
	for l in lines:
		for i in l.size() - 1:
			if left <= 0.0:
				return
			var k := minf(left, 1.0)
			L.draw_line(l[i], l[i].lerp(l[i + 1], k), gold, 1.4)
			var tw := 1.6 + sin(float(e["age"]) * 9.0 + i * 2.1) * 0.5
			L.draw_circle(l[i], tw + 1.2, Color(1.0, 0.9, 0.6, 0.35 * a))
			L.draw_circle(l[i], tw, Color(1, 1, 0.95, a))
			left -= 1.0
	var eye := p + Vector2(37 * f, -35 + hd.y)
	L.draw_circle(eye, 2.6, Color(1.0, 0.3, 0.2, a))
	L.draw_circle(eye, 1.2, Color(1, 1, 0.8, a))


## The ring of people round a capoeira game, seen from just outside it: their
## backs along the bottom of the screen, hands clapping on the beat, and at the
## side "side" a man playing the berimbau. "rise" is 0..1, "beat" counts claps.
func _draw_roda(L: CanvasItem, e: Dictionary) -> void:
	var r: float = e["rise"]
	if r < 0.03:
		return
	var ink := Color(0.07, 0.04, 0.1)
	var bt: float = e["beat"]
	var clap := absf(sin(bt * PI))
	var skins: Array[Color] = [Color(0.45, 0.27, 0.17), Color(0.75, 0.5, 0.34), Color(0.32, 0.2, 0.14), Color(0.6, 0.38, 0.24)]
	var tops: Array[Color] = [Color(0.95, 0.94, 0.9), Color(0.96, 0.8, 0.2), Color(0.95, 0.94, 0.9), Color(0.2, 0.62, 0.32)]
	for i in 9:
		var x := 10.0 + i * 29.5
		var y := GROUND + 24.0 + (1.0 - r) * 46.0 - absf(i - 4) * 1.6 - clap * (1.5 if i % 2 == 0 else 0.6)
		var sk := skins[(i * 3) % 4]
		for s: float in [-1.0, 1.0]:
			var h := Vector2(x + s * (2.0 + (1.0 - clap) * 5.0), y - 13.0)
			L.draw_line(Vector2(x + s * 7.0, y + 2.0), h, ink, 4.6)
			L.draw_line(Vector2(x + s * 7.0, y + 2.0), h, sk, 2.6)
			L.draw_circle(h, 2.2, sk)
		L.draw_circle(Vector2(x, y + 9.0), 10.0, ink)
		L.draw_circle(Vector2(x, y + 9.5), 8.8, tops[(i * 5 + 1) % 4])
		L.draw_circle(Vector2(x, y - 2.0), 6.2, ink)
		L.draw_circle(Vector2(x, y - 2.0), 5.0, Color(0.12, 0.08, 0.08) if i % 3 != 1 else Color(0.95, 0.94, 0.9))
	# the berimbau: a bow, a gourd and a stick
	var sd: float = e["side"]
	var bp := Vector2((14.0 if sd < 0.0 else W - 14.0) + sd * (1.0 - r) * 40.0, GROUND - 4.0)
	for w: float in [1.2, 0.0]:
		var c := func(k: Color) -> Color: return ink if w > 0.0 else k
		L.draw_line(bp + Vector2(-3, 0), bp + Vector2(0, -14), c.call(Color(0.95, 0.94, 0.9)), 4.0 + w * 2.0)
		L.draw_line(bp + Vector2(4, 0), bp + Vector2(0, -14), c.call(Color(0.95, 0.94, 0.9)), 4.0 + w * 2.0)
		L.draw_line(bp + Vector2(0, -14), bp + Vector2(0, -26), c.call(Color(0.96, 0.8, 0.2)), 8.0 + w * 2.0)
		L.draw_circle(bp + Vector2(0, -32), 4.2 + w, c.call(Color(0.32, 0.2, 0.14)))
		L.draw_rect(Rect2(bp + Vector2(-4.0 - w, -38.0 - w), Vector2(8.0 + w * 2.0, 3.6 + w * 2.0)), c.call(Color(0.95, 0.94, 0.9)))
		var pts := PackedVector2Array()
		for i in 9:
			var u := i / 8.0
			pts.append(bp + Vector2(-sd * (7.0 + sin(u * PI) * 7.0), lerpf(-2.0, -54.0, u)))
		L.draw_polyline(pts, c.call(Color(0.62, 0.4, 0.2)), 1.6 + w * 2.0)
		L.draw_circle(bp + Vector2(-sd * 8.0, -18.0), 3.8 + w, c.call(Color(0.85, 0.6, 0.3)))
		if w == 0.0:
			L.draw_line(pts[0], pts[8], Color(0.9, 0.93, 1.0), 0.8)
		var hnd := bp + Vector2(-sd * (3.0 + clap * 3.5), -24.0)
		L.draw_line(bp + Vector2(0, -24), hnd, c.call(Color(0.32, 0.2, 0.14)), 2.6 + w * 2.0)
		L.draw_line(hnd + Vector2(0, 3), hnd + Vector2(-sd * 3.0, -7), c.call(Color(0.9, 0.75, 0.45)), 1.0 + w * 2.0)


## The bow of a Byzantine war galley, its beak at "x" and the rest of it off
## behind: red and gold, an eye painted on it, and on the foredeck a bronze
## lion's head that breathes fire. "heat" (0..1) lights the lion's mouth.
func _draw_dromon(L: CanvasItem, e: Dictionary) -> void:
	var f: float = e["facing"]
	var x: float = e["x"]
	var ink := Color(0.07, 0.04, 0.1)
	var b := Vector2(x, GROUND + sin(float(e["age"]) * 2.4) * 1.5)
	var P := func(px: float, py: float) -> Vector2: return b + Vector2(px * f, py)
	var hull := PackedVector2Array([P.call(-170, -34), P.call(-30, -26), P.call(-8, -30), P.call(0, -38), P.call(2, -28), P.call(-4, -12), P.call(14, -5), P.call(-10, 2), P.call(-20, 10), P.call(-170, 10)])
	L.draw_colored_polygon(hull, Color(0.52, 0.16, 0.14))
	for i in 3:
		L.draw_line(P.call(-170, -24.0 + i * 9.0), P.call(-12.0 - i * 2.0, -18.0 + i * 8.0), Color(0.36, 0.1, 0.1), 1.4)
	L.draw_line(P.call(-170, -33), P.call(-30, -25), Color(0.95, 0.75, 0.3), 2.6)
	L.draw_line(P.call(-30, -25), P.call(-8, -29), Color(0.95, 0.75, 0.3), 2.6)
	L.draw_colored_polygon(PackedVector2Array([P.call(-4, -12), P.call(15, -5), P.call(-10, 0)]), Color(0.85, 0.66, 0.3))
	hull.append(hull[0])
	L.draw_polyline(hull, ink, 1.6)
	# the painted eye that sees the way
	L.draw_circle(P.call(-17, -13), 5.4, ink)
	L.draw_circle(P.call(-17, -13), 4.4, Color(0.97, 0.95, 0.88))
	L.draw_circle(P.call(-16, -13), 2.2, Color(0.15, 0.35, 0.7))
	# the siphon: a barrel on a stand, a lion's head for a muzzle
	var ht: float = e["heat"]
	var bz := Color(0.85, 0.62, 0.28)
	L.draw_line(P.call(-36, -26), P.call(-30, -37), ink, 4.0)
	L.draw_line(P.call(-46, -41), P.call(-22, -38), ink, 9.0)
	L.draw_line(P.call(-46, -41), P.call(-22, -38), bz.darkened(0.2), 6.6)
	for i in 8:
		var v := Vector2.from_angle(i * TAU / 8.0)
		var q: Vector2 = P.call(-19, -38) + v * 6.0
		L.draw_circle(q, 3.8, ink)
	for i in 8:
		L.draw_circle(P.call(-19, -38) + Vector2.from_angle(i * TAU / 8.0) * 5.6, 2.8, Color(0.7, 0.42, 0.16))
	L.draw_circle(P.call(-17, -38), 5.4, bz)
	L.draw_colored_polygon(PackedVector2Array([P.call(-16, -41), P.call(-8, -40), P.call(-9, -37.6), P.call(-15, -37)]), bz)
	L.draw_colored_polygon(PackedVector2Array([P.call(-15, -35), P.call(-9, -34.6), P.call(-11, -32.6), P.call(-16, -33)]), bz)
	L.draw_circle(P.call(-11, -36.2), 2.0, Color(0.2, 0.05, 0.05).lerp(Color(1.0, 0.8, 0.3), ht))
	if ht > 0.02:
		L.draw_circle(P.call(-9, -36.2), 7.0 * ht, Color(1.0, 0.6, 0.2, 0.4 * ht))
	L.draw_circle(P.call(-15, -40), 0.9, ink)


## One Norse rune, hanging in the air where the axe cut it: "id" is 0-6, "draw"
## (0..1) cuts its strokes one after another, "hot" (0..1) makes it blaze.
func _draw_axerune(L: CanvasItem, e: Dictionary) -> void:
	var shapes: Array = [
		[[0, -9, 0, 9], [-4.5, -4, 4.5, 4], [4.5, -4, -4.5, 4]],
		[[0, -9, 0, 9], [-4, -2.5, 4, 2.5]],
		[[-1, -9, -1, 9], [-1, -9, 4.5, -3]],
		[[-2, -9, -2, 9], [-2, -2, 4.5, -8], [-2, 4, 4.5, -2]],
		[[0, -9, 0, 9], [0, -9, -5, -3], [0, -9, 5, -3]],
		[[0, -9, 0, 9], [-4, -2.5, 4, 2.5]],
		[[0, -9, 0, 9], [4, -2.5, -4, 2.5]]]
	var st: Array = shapes[int(e["id"]) % 7]
	var p: Vector2 = e["p"]
	var s: float = e.get("s", 1.0)
	var hot: float = e["hot"]
	var a := clampf(float(e["life"]), 0.0, 1.0)
	var left := float(e["draw"]) * st.size()
	for pass_i in 3:
		var lf := left
		for l: Array in st:
			if lf <= 0.0:
				break
			var q0 := p + Vector2(l[0], l[1]) * s
			var q1 := q0.lerp(p + Vector2(l[2], l[3]) * s, minf(lf, 1.0))
			if pass_i == 0:
				L.draw_line(q0, q1, Color(1.0, 0.35, 0.12, (0.2 + hot * 0.3) * a), 7.0 + hot * 3.0)
			elif pass_i == 1:
				L.draw_line(q0, q1, Color(0.85, 0.25, 0.1, a), 3.6)
			else:
				L.draw_line(q0, q1, Color(1.0, 0.75, 0.4, a).lerp(Color(1, 1, 0.9, a), hot), 1.6)
			lf -= 1.0


## Raven with the daylight in his beak, flying at "p": "span" (0..1) is how far
## the wings are spread, "sun" the radius of the light he carries.
func _draw_daylightraven(L: CanvasItem, e: Dictionary) -> void:
	var f: float = e["facing"]
	var p: Vector2 = e["p"]
	var a := clampf(float(e["life"]), 0.0, 1.0)
	var sp: float = e["span"]
	var fl := sin(float(e["age"]) * 9.0)
	var P := func(x: float, y: float) -> Vector2: return p + Vector2(x * f, y)
	var sun: Vector2 = P.call(35, 1)
	var sr: float = e["sun"]
	if sr > 0.3:
		for i in 12:
			var v := Vector2.from_angle(i * TAU / 12.0 + float(e["age"]) * 0.7)
			var n := Vector2(-v.y, v.x)
			var ln := sr * (4.4 if i % 2 == 0 else 3.0)
			L.draw_colored_polygon(PackedVector2Array([sun + n * sr * 0.5, sun + v * ln, sun - n * sr * 0.5]), Color(1.0, 0.88, 0.45, 0.35 * a))
		L.draw_circle(sun, sr * 2.2, Color(1.0, 0.9, 0.5, 0.25 * a))
		L.draw_circle(sun, sr * 1.5, Color(1.0, 0.92, 0.6, 0.4 * a))
	if sp > 0.03:
		var bk := Color(0.1, 0.08, 0.14, a)
		var rim := Color(1.0, 0.82, 0.45, 0.8 * a)
		var red := Color(0.8, 0.22, 0.17, a)
		var teal := Color(0.24, 0.7, 0.63, a)
		for s: float in [-1.0, 1.0]:
			# the far wing, then the near one, feathers spread
			var lift := (-26.0 - s * 6.0) * sp * (0.4 + 0.6 * fl)
			var el: Vector2 = P.call(-4 + s * 8.0, lift * 0.7)
			var tip: Vector2 = P.call(-18.0 - sp * 22.0 + s * 14.0, lift * 1.5)
			for k in 5:
				var q := tip.lerp(el, k / 5.0)
				var ft := q + Vector2(-f * (14.0 - k * 1.5) * sp, 9.0 + k * 1.2)
				L.draw_line(q, ft, rim, 6.6)
				L.draw_line(q, ft, bk, 5.0)
			# two triangles: as one shape it folds over itself mid-flap. A flat one can't be filled
			var root_a: Vector2 = P.call(12, -3)
			var root_b: Vector2 = P.call(-12, 4)
			for tri: Array in [[root_a, el, root_b], [el, tip, root_b]]:
				if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) > 2.0:
					L.draw_colored_polygon(PackedVector2Array(tri), bk)
			L.draw_polyline(PackedVector2Array([P.call(12, -3), el, tip]), rim, 1.4)
			L.draw_line(P.call(4, -2), el.lerp(tip, 0.3), red, 2.4)
			L.draw_circle(el.lerp(P.call(0, 0), 0.4), 2.6, teal)
		L.draw_colored_polygon(PackedVector2Array([P.call(-16, 2), P.call(-36, -2), P.call(-38, 4), P.call(-36, 9), P.call(-14, 7)]), bk)
		L.draw_line(P.call(-12, 3), P.call(12, 1), bk, 13.0)
		L.draw_circle(P.call(18, -2), 7.4, bk)
		L.draw_colored_polygon(PackedVector2Array([P.call(22, -7), P.call(32, -4), P.call(35, 0), P.call(23, 0)]), bk)
		L.draw_colored_polygon(PackedVector2Array([P.call(22, 1), P.call(33, 2), P.call(22, 4)]), bk)
		L.draw_polyline(PackedVector2Array([P.call(10, -8), P.call(18, -10), P.call(23, -7), P.call(32, -4)]), rim, 1.2)
		L.draw_circle(P.call(19, -3), 3.0, Color(0.97, 0.95, 0.9, a))
		L.draw_circle(P.call(20, -3), 1.6, bk)
		L.draw_line(P.call(13, -7), P.call(22, -7.4), teal, 1.6)
	if sr > 0.3:
		L.draw_circle(sun, sr, Color(1.0, 0.86, 0.4, a))
		L.draw_circle(sun, sr * 0.65, Color(1, 1, 0.9, a))


## The bough the Wood Elf shoots from: it swings in from the edge of the
## screen behind her. "p" is where she stands on it, "grow" 0..1 how far in it
## has come, "bob" how far it sags under her.
func _draw_canopy(L: CanvasItem, e: Dictionary) -> void:
	var f: float = e["facing"]
	var g: float = e["grow"]
	var p: Vector2 = Vector2(e["p"]) + Vector2(-f * (1.0 - g) * 190.0, -(1.0 - g) * 40.0)
	var bob: float = e["bob"]
	var bark := Color(0.36, 0.24, 0.16)
	var lit := Color(0.58, 0.42, 0.26)
	for m in 3:
		var prev := p + Vector2(-f * 150.0, 15.0)
		for i in range(1, 11):
			var k := i / 10.0
			var w := lerpf(13.0, 3.0, k)
			var q := p + Vector2(f * lerpf(-150.0, 26.0, k), w * 0.5 + 8.0 * (1.0 - k) * (1.0 - k) + bob * k * k)
			if m == 0:
				L.draw_line(prev, q, Color(0.07, 0.04, 0.1), w + 2.0)
			elif m == 1:
				L.draw_line(prev, q, bark, w)
			else:
				L.draw_line(prev - Vector2(0, w * 0.3), q - Vector2(0, w * 0.3), lit, maxf(1.0, w * 0.25))
			prev = q
	for i in 15:
		var k := i / 14.0
		var sway := sin(float(e["age"]) * 3.0 + i * 1.7) * 1.2
		var c := p + Vector2(f * lerpf(-140.0, 36.0, k) + sway, 14.0 + (i * 7) % 9 + bob * k)
		var r := 6.0 + (i * 5) % 4
		L.draw_circle(c, r + 1.0, Color(0.07, 0.1, 0.1))
		L.draw_circle(c, r, Color(0.2, 0.46, 0.2) if i % 2 == 0 else Color(0.26, 0.56, 0.24))
		L.draw_circle(c + Vector2(-1.5, -2.0), r * 0.5, Color(0.5, 0.78, 0.34))


## Where the sea serpent's path is at u (0 = out of the ground, 1 = back in it).
func _serpent_at(e: Dictionary, u: float) -> Vector2:
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var f: float = e["facing"]
	var top := minf(a.y, b.y) - 112.0
	return a.bezier_interpolate(Vector2(a.x - f * 26.0, top), Vector2(b.x - f * 4.0, top - 6.0), b, u)


## The sea serpent the corsair calls up, all of it water: "s" is how far along
## its path the head is (past 1 the body follows it down), "jaw" 0..1.
func _draw_seaserpent(L: CanvasItem, e: Dictionary) -> void:
	var s: float = e["s"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var age: float = e["age"]
	var f: float = e["facing"]
	var n := 30
	var body := 0.85
	for lay in 3:
		for i in range(n, -1, -1):
			var u := s - body * i / n
			if u < 0.0 or u > 1.0:
				continue
			var k := float(i) / n
			var q := _serpent_at(e, u)
			var r := 8.5 * (1.0 - k * 0.8) + sin(age * 14.0 - i * 0.8) * 0.5
			if lay == 0:
				L.draw_circle(q, r + 1.4, Color(0.05, 0.16, 0.36, la))
				if i % 3 == 1:
					var d := (_serpent_at(e, minf(1.0, u + 0.02)) - _serpent_at(e, maxf(0.0, u - 0.02))).normalized()
					var fin := Vector2(d.y, -d.x) * f
					L.draw_line(q, q + (fin - d * 0.7) * (r + 6.0), Color(0.45, 0.95, 0.9, la), 2.4)
			elif lay == 1:
				L.draw_circle(q, r, Color(0.14, 0.5, 0.78, la).lerp(Color(0.2, 0.75, 0.85, la), k))
			else:
				L.draw_circle(q + Vector2(-r * 0.3, -r * 0.35), r * 0.42, Color(0.62, 0.95, 1.0, 0.85 * la))
	if s > 0.02 and s < 1.0:
		var h := _serpent_at(e, s)
		var d := (h - _serpent_at(e, maxf(0.0, s - 0.03))).normalized()
		var up := Vector2(d.y, -d.x) * f
		var jaw: float = e["jaw"]
		var t1 := (d + up * 0.5 * jaw).normalized()
		var t2 := (d - up * 0.9 * jaw).normalized()
		for i in 3:
			L.draw_line(h - d * 4.0 + up * (6.0 - i * 5.0), h - d * (17.0 - i * 2.0) + up * (14.0 - i * 9.0), Color(0.45, 0.95, 0.9, la), 2.4)
		for m in 2:
			var ol := 1.5 if m == 0 else 0.0
			var c := Color(0.05, 0.16, 0.36, la) if m == 0 else Color(0.22, 0.66, 0.86, la)
			L.draw_circle(h, 9.5 + ol, c)
			L.draw_line(h + up * 3.0, h + up * 3.0 + t1 * (16.0 + ol), c, 7.0 + ol * 2.0)
			L.draw_line(h - up * 4.0, h - up * 4.0 + t2 * (13.0 + ol), c, 4.6 + ol * 2.0)
		for i in 3:
			var fa := h + t1 * (7.0 + i * 4.0)
			L.draw_line(fa, fa - up * 4.0, Color(1, 1, 1, la), 1.6)
		L.draw_circle(h + up * 4.5 + d * 3.0, 2.6, Color(1.0, 0.95, 0.6, la))
		L.draw_circle(h + up * 4.5 + d * 3.6, 1.2, Color(0.1, 0.05, 0.1, la))
	# foam where it leaves the ground and where it goes back in
	for spot: Array in [[e["a"], s > 0.0 and s - body < 0.05], [e["b"], s >= 0.95 and s - body < 1.0]]:
		if spot[1]:
			for i in 9:
				var q: Vector2 = Vector2(spot[0]) + Vector2((i - 4) * 3.4, -2.0 - absf(sin(age * 17.0 + i * 2.1)) * 8.0 * (1.0 - absf(i - 4) / 6.0))
				L.draw_circle(q, 3.0 - absf(i - 4) * 0.3, Color(0.92, 0.98, 1.0, 0.9 * la))


## One of the Low-Elf's spare cells, spinning in the air; "lit" 0..1.
func _draw_prismcell(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var lit: float = e["lit"]
	var w := 3.6 * (0.45 + 0.55 * absf(cos(float(e["age"]) * 7.0)))
	if lit > 0.0:
		L.draw_circle(p, 10.0 * lit, Color(c.r, c.g, c.b, 0.3))
	for m in 2:
		var o := 1.4 if m == 0 else 0.0
		var cc := Color(0.07, 0.04, 0.1) if m == 0 else c.darkened(0.25 * (1.0 - lit))
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -6.0 - o), p + Vector2(w + o, 0), p + Vector2(0, 6.0 + o), p + Vector2(-w - o, 0)]), cc)
	L.draw_line(p + Vector2(-w * 0.2, -4.0), p + Vector2(-w * 0.2, 3.0), Color(1, 1, 0.95), 1.2)


## The Dark Elf's shadow on the ground, stretched from x0 to x1.
func _draw_shadowrun(L: CanvasItem, e: Dictionary) -> void:
	var x0: float = e["x0"]
	var x1: float = e["x1"]
	if absf(x1 - x0) < 4.0:
		return
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var n := 12
	for m in 2:
		var pts := PackedVector2Array()
		for i in n + 1:
			var k := float(i) / n
			var thick := sin(clampf(k, 0.04, 0.96) * PI)
			pts.append(Vector2(lerpf(x0, x1, k), GROUND + 1.0 - (3.4 - m * 1.2 + sin(k * 17.0 + float(e["age"]) * 12.0) * 0.8) * thick))
		for i in range(n, -1, -1):
			var k := float(i) / n
			pts.append(Vector2(lerpf(x0, x1, k), GROUND + 2.0 + (3.2 - m * 0.8) * sin(clampf(k, 0.04, 0.96) * PI)))
		L.draw_colored_polygon(pts, Color(0.5, 0.25, 0.8, 0.7 * la) if m == 0 else Color(0.05, 0.02, 0.1, 0.9 * la))


## The black moon: a dark crescent as tall as the foe, rimmed in violet light.
## "grow" 0..1 draws it from horn to horn; "r" is its size.
func _draw_blackmoon(L: CanvasItem, e: Dictionary) -> void:
	var g := clampf(float(e["grow"]), 0.0, 1.0)
	if g < 0.06:
		return
	var p: Vector2 = e["p"]
	var f: float = e["facing"]
	var r: float = e["r"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var a1 := lerpf(-150.0, 80.0, g)
	for i in 3:
		_crescent(L, p, f, -150.0, a1, r + 5.0 - i * 2.0, r * 0.42 + 6.0 - i * 2.0, Color(0.62, 0.3, 1.0, (0.2 + i * 0.2) * la))
	_crescent(L, p, f, -150.0, a1, r, r * 0.42, Color(0.05, 0.02, 0.1, la))
	_crescent(L, p, f, -150.0, a1, r, 1.4, Color(0.95, 0.85, 1.0, la))


## A light of the Fairy's at "p" (or the Fairy herself, flying as one): a
## glow of radius "r" round a twinkling star.
func _draw_faemote(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var c: Color = e["col"]
	var r: float = e["r"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var tw := 1.0 + 0.25 * sin(float(e["age"]) * 24.0)
	L.draw_circle(p, r * 2.0 * tw, Color(c.r, c.g, c.b, 0.2 * la))
	L.draw_circle(p, r * 1.2, Color(c.r, c.g, c.b, 0.45 * la))
	for v: Vector2 in [Vector2(0, 1), Vector2(1, 0)]:
		var n := v.orthogonal() * r * 0.3
		L.draw_colored_polygon(PackedVector2Array([p + v * r * 1.9 * tw, p + n, p - v * r * 1.9 * tw, p - n]), Color(1, 1, 1, 0.95 * la))


## Where the Fairy's ribbon is after "u" turns round the foe, climbing from the
## feet at "p" and swinging out "r" to each side. The z returned is below 0
## where it passes behind them.
func _ribbon_at(e: Dictionary, u: float) -> Vector3:
	var p: Vector2 = e["p"]
	var an := u * TAU
	var r: float = e["r"]
	return Vector3(p.x - float(e["facing"]) * cos(an) * r, p.y - 5.0 - float(e["h"]) * u / 3.0 + sin(an) * r * 0.24, sin(an))


## The ribbon of light round the foe: "turns" (0..3) is how much of it has been
## wound, "bow" (0..1) ties the bow on the front of it, "end" is where the
## loose end is held.
func _draw_faeribbon(L: CanvasItem, e: Dictionary) -> void:
	var c: Color = e["col"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var n := int(float(e["turns"]) * 16.0)
	for m in 3:
		for i in n:
			var a := _ribbon_at(e, i / 16.0)
			var b := _ribbon_at(e, (i + 1) / 16.0)
			var back := a.z < -0.1
			if back and m > 0:
				continue  # behind them: only a dim glimpse of it
			var w: float = [7.0, 4.0, 1.4][m]
			var cc: Color = [Color(c.r, c.g, c.b, 0.12 if back else 0.4), c, Color.WHITE][m]
			L.draw_line(Vector2(a.x, a.y), Vector2(b.x, b.y), Color(cc, cc.a * la), w)
	var bow: float = e["bow"]
	if bow <= 0.05:
		return
	var p: Vector2 = e["p"]
	var k := Vector2(p.x, p.y - 5.0 - float(e["h"]) * 0.62)
	var q: Vector2 = e["end"]
	L.draw_line(k, q, Color(c, 0.5 * la), 4.0)
	L.draw_line(k, q, Color(1, 1, 1, 0.9 * la), 1.2)
	for m in 2:
		var o := 1.6 if m == 0 else 0.0
		var cc := Color(0.1, 0.25, 0.3, la) if m == 0 else Color(c.lightened(0.25), la)
		for s: float in [-1.0, 1.0]:
			var sw := sin(float(e["age"]) * 9.0 + s) * 1.2
			# a tail, then the loop over it
			L.draw_colored_polygon(PackedVector2Array([k + Vector2(-s, 0), k + Vector2(s * (5.0 - o), 14.0 + o + sw) * bow, k + Vector2(s * 8.5, 11.0 + o + sw) * bow, k + Vector2(s * (12.0 + o), 13.0 + o + sw) * bow, k + Vector2(s * 3.0, 0)]), cc)
			L.draw_colored_polygon(PackedVector2Array([k, k + Vector2(s * 9.0, -10.0 - o) * bow, k + Vector2(s * (19.0 + o), -7.0 - o) * bow, k + Vector2(s * (19.0 + o), 3.0 + o) * bow, k + Vector2(s * 9.0, 4.0 + o) * bow]), cc)
			if m == 1:
				L.draw_colored_polygon(PackedVector2Array([k + Vector2(s * 4.0, -2.0) * bow, k + Vector2(s * 11.0, -6.0) * bow, k + Vector2(s * 15.0, -3.0) * bow, k + Vector2(s * 11.0, 0.5) * bow]), Color(c.darkened(0.4), la))
	L.draw_circle(k, 4.2 * bow, Color(0.1, 0.25, 0.3, la))
	L.draw_circle(k, 3.0 * bow, Color(1, 1, 1, la))


## A dandelion clock as big as a tree: "foot" the bottom of the stalk, "p" the
## middle of the head, "r" its size, "left" (0..1) how much of it is still on.
func _draw_bigdandelion(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var f: Vector2 = e["foot"]
	if p.distance_to(f) < 2.0:
		return
	var r: float = e["r"]
	var c: Color = e["col"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var left: float = e["left"]
	for k in 2:
		var cc := Color(0.07, 0.14, 0.08, la) if k == 0 else Color(0.42, 0.8, 0.36, la)
		L.draw_polyline(PackedVector2Array([f, f.lerp(p, 0.35) + Vector2(2.5, 0), f.lerp(p, 0.7) + Vector2(1.5, 0), p]), cc, 4.6 if k == 0 else 2.4)
	L.draw_circle(p, r * 1.35 * (0.5 + 0.5 * left), Color(c.r, c.g, c.b, 0.16 * la))
	L.draw_circle(p, r * 0.95 * left, Color(1, 1, 1, 0.22 * la))
	var n := 46
	for i in n:
		if fmod(i * 0.618, 1.0) >= left:
			continue
		var v := Vector2.from_angle(i * 2.39996 + float(e["age"]) * 0.15) * r * sqrt((i + 6.0) / (n + 6.0))
		L.draw_line(p + v * 0.15, p + v, Color(0.85, 1.0, 0.92, 0.5 * la), 1.0)
		_faeseed(L, p + v, v.normalized(), 2.6, c, la)
	L.draw_circle(p, maxf(2.0, r * 0.16), Color(0.5, 0.36, 0.2, la))


## One dandelion seed's tuft at p, opening towards v.
func _faeseed(L: CanvasItem, p: Vector2, v: Vector2, s: float, c: Color, a: float) -> void:
	for k: float in [-0.9, -0.3, 0.3, 0.9]:
		L.draw_line(p, p + v.rotated(k) * s, Color(1, 1, 1, 0.95 * a), 1.0)
	L.draw_rect(Rect2(p.floor(), Vector2(1, 1)), Color(c, a))


## The column of rock the Cyclops knocks up out of the ground at "x", "h" high
## and "w" wide.
func _draw_stonepillar(L: CanvasItem, e: Dictionary) -> void:
	var h: float = e["h"]
	if h < 4.0:
		return
	var x: float = e["x"]
	var w: float = e["w"]
	var y := GROUND - h
	var body := PackedVector2Array([Vector2(x - w * 0.62, GROUND + 3.0), Vector2(x - w * 0.46, GROUND - h * 0.35), Vector2(x - w * 0.52, GROUND - h * 0.7), Vector2(x - w * 0.5, y + 1.0),
		Vector2(x + w * 0.5, y + 2.0), Vector2(x + w * 0.44, GROUND - h * 0.6), Vector2(x + w * 0.52, GROUND - h * 0.3), Vector2(x + w * 0.64, GROUND + 3.0)])
	L.draw_colored_polygon(body, Color(0.52, 0.45, 0.4))
	L.draw_colored_polygon(PackedVector2Array([Vector2(x + w * 0.1, y + 2.0), body[4], body[5], body[6], body[7], Vector2(x + w * 0.2, GROUND + 3.0)]), Color(0.38, 0.32, 0.31))
	L.draw_line(Vector2(x - w * 0.46, y + 2.0), Vector2(x + w * 0.46, y + 2.5), Color(0.74, 0.67, 0.58), 2.4)
	for i in int(h / 10.0):
		var q := GROUND - 6.0 - i * 10.0
		var o := -w * 0.3 if i % 2 == 0 else w * 0.02
		L.draw_line(Vector2(x + o, q), Vector2(x + o + w * 0.3, q - 2.6), Color(0.28, 0.23, 0.24), 1.2)
	body.append(body[0])
	L.draw_polyline(body, Color(0.07, 0.04, 0.1), 1.6)


## The split the Ogre's axe opens along the ground, from "x" both ways:
## "grow" (0..1) runs it out, "len" is how far, "facing" which way the Ogre is.
func _draw_groundrift(L: CanvasItem, e: Dictionary) -> void:
	var g: float = e["grow"]
	if g < 0.05:
		return
	var x: float = e["x"]
	var ln: float = e["len"]
	var la := clampf(float(e["life"]) * 1.5, 0.0, 1.0)
	var n := 12
	for i in 6:
		# slabs tipped up behind it
		var s := -1.0 if i % 2 == 0 else 1.0
		var q := Vector2(x + s * (12.0 + i * 5.5) * g, GROUND + 1.0)
		var h := (17.0 - i * 1.9) * g * (0.4 if s != float(e["facing"]) else 1.0)  # low on the Ogre's own side
		var pts := PackedVector2Array([q + Vector2(-s * 5.0, 2), q + Vector2(s * 1.0, -h), q + Vector2(s * 7.0, -h * 0.75), q + Vector2(s * 5.0, 2)])
		L.draw_colored_polygon(pts, Color(0.46, 0.38, 0.32, la))
		L.draw_line(pts[1], pts[2], Color(0.72, 0.62, 0.5, la), 1.6)
		pts.append(pts[0])
		L.draw_polyline(pts, Color(0.07, 0.04, 0.1, la), 1.2)
	for m in 2:
		var top := PackedVector2Array()
		var low := PackedVector2Array()
		for i in n + 1:
			var k := i / float(n) * 2.0 - 1.0
			var wd := (1.0 - k * k) * (6.0 if m == 0 else 4.2) * g + 0.4
			var j := (2.2 if i % 2 == 0 else -1.8) * (1.0 - absf(k))
			top.append(Vector2(x + k * ln * g, GROUND + 3.0 + j - wd))
			low.append(Vector2(x + k * ln * g, GROUND + 3.0 + j + wd * 0.7))
		low.reverse()
		L.draw_colored_polygon(top + low, Color(0.5, 0.4, 0.3, la) if m == 0 else Color(0.06, 0.03, 0.06, la))


## The Hobgoblin's iron trap at "p", on the ground: "open" 1 is flat, 0 is
## shut. "s" is its size. A chain runs from it to "chain", if it has one.
func _draw_jawtrap(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var s: float = e["s"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var ink := Color(0.07, 0.04, 0.1, la)
	if e.has("chain"):
		var q: Vector2 = e["chain"]
		var n := maxi(2, int(p.distance_to(q) / 4.0))
		for i in n:
			var c := p.lerp(q, (i + 0.5) / n) + Vector2(0, sin((i + 0.5) / n * PI) * 3.0)
			L.draw_circle(c, 2.0, ink)
			L.draw_circle(c, 1.1, Color(0.62, 0.65, 0.72, la))
	L.draw_line(p + Vector2(-s * 0.8, 0.5), p + Vector2(s * 0.8, 0.5), ink, 4.4)
	L.draw_line(p + Vector2(-s * 0.7, 0.5), p + Vector2(s * 0.7, 0.5), Color(0.45, 0.47, 0.54, la), 2.4)
	for sd: float in [-1.0, 1.0]:
		# each jaw is half a hoop, hinged at the plate; teeth along its inside
		var hinge := p + Vector2(sd * s * 0.2, 0)
		var tilt := lerpf(0.1, 1.45, float(e["open"])) * sd
		var arc := PackedVector2Array()
		for i in 8:
			var k := i / 7.0
			arc.append(hinge + Vector2(sd * sin(k * PI) * s * 0.75, -k * s * 1.7).rotated(tilt))
		L.draw_polyline(arc, ink, 5.4)
		for i in range(1, 8):
			var v := (arc[i] - arc[i - 1]).normalized()
			var m := (arc[i] + arc[i - 1]) * 0.5
			var tip := m + v.orthogonal() * sd * 5.4
			L.draw_colored_polygon(PackedVector2Array([m - v * 2.2, tip, m + v * 2.2]), Color(0.9, 0.92, 0.96, la))
			L.draw_line(m - v * 2.2, tip, ink, 0.8)
		L.draw_polyline(arc, Color(0.56, 0.58, 0.66, la), 3.0)


## A butterfly at "p", "s" px across a wing, beating as it goes (slowly if
## "rest" is set).
func _draw_butterfly(L: CanvasItem, e: Dictionary) -> void:
	var la := clampf(float(e["life"]), 0.0, 1.0)
	_butterfly(L, e["p"], float(e["s"]), float(e["age"]) * (5.0 if e.get("rest", false) else 22.0), e["col"], la)


func _butterfly(L: CanvasItem, p: Vector2, s: float, beat: float, c: Color, la: float) -> void:
	var w := s * (0.3 + 0.7 * absf(cos(beat)))
	L.draw_circle(p, s * 1.5, Color(c.r, c.g, c.b, 0.16 * la))
	for sd: float in [-1.0, 1.0]:
		for m in 2:
			var o := 0.8 if m == 0 else 0.0
			var cc := Color(0.1, 0.07, 0.25, la) if m == 0 else Color(c, la)
			L.draw_colored_polygon(PackedVector2Array([p, p + Vector2(sd * (w * 0.5), -s - o), p + Vector2(sd * (w + o), -s * 0.9 - o), p + Vector2(sd * (w * 0.9 + o), -s * 0.1)]), cc)
			L.draw_colored_polygon(PackedVector2Array([p, p + Vector2(sd * (w * 0.8 + o), s * 0.1), p + Vector2(sd * (w * 0.6 + o), s * 0.9 + o)]), cc.lightened(0.25 * m))
	L.draw_line(p + Vector2(0, -s * 0.5), p + Vector2(0, s * 0.5), Color(1, 1, 1, la), 1.0)


## The storm one wingbeat can raise: a funnel of wind standing at "p", "r" wide
## at the top and "h" high, full of butterflies. "grow" 0..1.
func _draw_fluttergale(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var g := clampf(float(e["grow"]), 0.0, 1.0)
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var h := float(e["h"]) * g
	if h < 4.0:
		return
	var age: float = e["age"]
	for i in 9:
		# the wind: broken hoops, wider as they climb
		var k := i / 8.0
		var r := lerpf(5.0, float(e["r"]), pow(k, 0.8)) * g
		var c := p + Vector2(sin(age * 5.0 + k * 4.0) * 5.0 * k, -h * k)
		for j in 2:
			var a0 := age * (15.0 - k * 5.0) + i * 1.3 + j * PI
			var pts := PackedVector2Array()
			for n in 9:
				var an := a0 + n * 0.26
				pts.append(c + Vector2(cos(an) * r, sin(an) * r * 0.26))
			var front := sin(a0 + 1.0) > 0.0
			L.draw_polyline(pts, Color(0.75, 0.88, 1.0, (0.75 if front else 0.3) * la), 2.6 if front else 1.4)
	for i in 16:
		var k := fmod(i * 0.618 + age * 0.35, 1.0)
		var r := lerpf(7.0, float(e["r"]) + 5.0, pow(k, 0.8)) * g
		var an := age * 9.0 + i * 2.4
		var q := p + Vector2(sin(age * 5.0 + k * 4.0) * 5.0 * k + cos(an) * r, -h * k + sin(an) * r * 0.28)
		var c: Color = [Color(0.5, 0.72, 1.0), Color(1.0, 0.86, 0.42), Color(0.85, 0.62, 1.0)][i % 3]
		_butterfly(L, q, 4.4 if sin(an) > 0.0 else 3.0, age * 22.0 + i, c, la * (1.0 if sin(an) > 0.0 else 0.55))


## A petal on the Fairy Lady's wind.
func _draw_galepetal(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var v := Vector2.from_angle(float(e["age"]) * 9.0 + float(e["ph"])) * 3.4
	var n := v.orthogonal() * (0.2 + 0.35 * absf(sin(float(e["age"]) * 7.0 + float(e["ph"]))))
	var c := Color(e["col"], clampf(float(e["life"]) * 2.0, 0.0, 1.0))
	L.draw_colored_polygon(PackedVector2Array([p - v, p + n, p + v, p - n]), c)
	L.draw_line(p - v * 0.5, p + v * 0.5, Color(1, 1, 1, 0.6 * c.a), 1.0)


## The Orc's axe out of his hand: "p" is the eye of the head, "ang" which way
## the haft points (degrees, for someone facing right), "s" the scale. At -90
## the edge faces straight at the foe, with the haft hanging down.
func _draw_orcaxe(L: CanvasItem, e: Dictionary) -> void:
	var f: float = e["facing"]
	var pl: Dictionary = e["pal"]
	var s: float = e["s"]
	var d := Vector2.from_angle(deg_to_rad(float(e["ang"])))
	var n := Vector2(-d.y, d.x)
	d.x *= f
	n.x *= f
	d *= s
	n *= s
	var c: Vector2 = e["p"]
	var ink := Color(0.07, 0.04, 0.1)
	var edge := PackedVector2Array([c - d * 8.0 + n * 6.2, c - d * 5.0 + n * 8.6, c - d * 1.0 + n * 9.8, c + d * 3.4 + n * 9.2, c + d * 8.4 + n * 5.6])
	var head := PackedVector2Array([c + d * 2.6 - n * 1.2, c - d * 2.4 - n * 1.2, c - d * 2.6 + n * 3.0]) + edge + PackedVector2Array([c + d * 2.8 + n * 3.2])
	var spike := PackedVector2Array([c - d * 1.4 - n * 0.8, c + d * 1.4 - n * 0.8, c + d * 0.2 - n * 5.6])
	L.draw_line(c - d * 18.6, c + d * 3.2, ink, 4.6)
	L.draw_polyline(head + PackedVector2Array([head[0]]), ink, 2.4)
	L.draw_polyline(spike + PackedVector2Array([spike[0]]), ink, 2.4)
	L.draw_line(c - d * 18.0, c + d * 2.6, pl["grip"], 2.5)
	L.draw_colored_polygon(spike, pl["blade"])
	L.draw_colored_polygon(head, pl["blade"])
	L.draw_polyline(edge, pl["blade_hi"], 1.4)
	L.draw_line(c - d * 1.2 + n * 3.4, c - d * 2.2 + n * 6.6, pl["paint"], 1.2)
	L.draw_line(c + d * 1.0 + n * 3.4, c + d * 1.8 + n * 6.8, pl["paint"], 1.2)


## The breath of life going out of "a" and into "b", drawn out in three
## strands; "k" 0..1 is how far it has got.
func _draw_qistream(L: CanvasItem, e: Dictionary) -> void:
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var k := clampf(float(e["k"]), 0.0, 1.0)
	if k < 0.05 or a.distance_to(b) < 2.0:
		return
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var c: Color = e["col"]
	var age: float = e["age"]
	var n := (b - a).normalized().orthogonal()
	for m in 3:
		for s in 3:
			var pts := PackedVector2Array()
			for i in 15:
				var u := i / 14.0 * k
				var swell := sin(u * PI)
				pts.append(a.lerp(b, u) + n * sin(u * 9.0 - age * 16.0 + s * 2.1) * 5.5 * swell - Vector2(0, swell * 8.0))
			L.draw_polyline(pts, [Color(c.r, c.g, c.b, 0.22 * la), Color(c, 0.8 * la), Color(1, 1, 1, la)][m], [6.0, 2.6, 1.0][m])
	for i in 5:
		var u := fmod(age * 1.6 + i * 0.2, 1.0)
		if u < k:
			L.draw_circle(a.lerp(b, u) - Vector2(0, sin(u * PI) * 8.0), 3.4 * (1.0 - u * 0.4), Color(1, 1, 1, 0.75 * la))


## The Jiangshi's paper seal, off his face: "rot" turns it.
func _draw_paperseal(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var d := Vector2.from_angle(float(e["rot"]) + PI * 0.5) * 5.6
	var n := d.orthogonal().normalized() * 2.4
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var pts := PackedVector2Array([p - d - n, p - d + n, p + d + n, p + d - n])
	L.draw_colored_polygon(pts, Color(1.0, 0.88, 0.35, la))
	pts.append(pts[0])
	L.draw_polyline(pts, Color(0.07, 0.04, 0.1, la), 1.0)
	L.draw_line(p - d * 0.7, p + d * 0.7, Color(0.8, 0.1, 0.1, la), 1.2)
	for i in 3:
		var q := p + d * (i - 1) * 0.45
		L.draw_line(q - n * 0.6, q + n * 0.6, Color(0.8, 0.1, 0.1, la), 1.0)


## Earth heaved up by the gnome's machine as it goes by underneath: a mound at
## "x", "h" high, with a furrow of turned soil behind it from "x0".
func _draw_burrow(L: CanvasItem, e: Dictionary) -> void:
	var x: float = e["x"]
	var x0: float = e["x0"]
	var h: float = e["h"]
	var la := clampf(float(e["life"]), 0.0, 1.0)
	var ink := Color(0.07, 0.04, 0.1, la)
	var n := int(absf(x - x0) / 7.0)
	for i in n:
		var q := Vector2(lerpf(x0, x, float(i) / n), GROUND + 1.5)
		var r := 3.4 + (i * 7) % 3
		L.draw_circle(q, r + 1.0, ink)
		L.draw_circle(q, r, Color(0.4, 0.28, 0.2, la))
		L.draw_circle(q + Vector2(-1, -1.2), r * 0.5, Color(0.58, 0.43, 0.3, la))
	if h < 2.0:
		return
	for m in 2:
		var o := 1.4 if m == 0 else 0.0
		var pts := PackedVector2Array()
		for i in 11:
			var k := i / 10.0
			var bump := sin(k * PI) * h + (sin(i * 2.3 + float(e["age"]) * 40.0) * 1.6 if i > 0 and i < 10 else 0.0)
			pts.append(Vector2(x + (k - 0.5) * (h * 2.4 + o * 2.0), GROUND + 3.0 - bump - o))
		pts.append(Vector2(x + h * 0.9, GROUND + 5.0 + o))
		pts.append(Vector2(x - h * 0.9, GROUND + 5.0 + o))
		L.draw_colored_polygon(pts, ink if m == 0 else Color(0.46, 0.32, 0.22, la))
	for i in 4:
		L.draw_circle(Vector2(x + (i - 1.5) * h * 0.45, GROUND - h * (0.35 + 0.15 * (i % 2))), h * 0.16, Color(0.66, 0.5, 0.36, la))


## The Wyrm's pearl, let go of: a white orb "r" across with flames licking
## back off it.
func _draw_wyrmpearl(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var ag: float = e["age"]
	L.draw_circle(p, r * 3.2 + sin(ag * 12.0) * 0.8, Color(1.0, 0.6, 0.25, 0.2))
	for i in 7:
		var v := Vector2.from_angle(i * TAU / 7.0 + ag * 3.0)
		var n := v.orthogonal()
		var ln := r * (2.0 + 0.5 * sin(ag * 17.0 + i * 2.0))
		L.draw_colored_polygon(PackedVector2Array([p + v * r * 0.8 + n * r * 0.6, p + v * ln + n * r * 0.9, p + v * r * 0.8 - n * r * 0.6]), Color(1.0, 0.5, 0.2, 0.85))
	L.draw_circle(p, r + 1.0, Color(0.07, 0.04, 0.1))
	L.draw_circle(p, r, Color(0.86, 0.94, 1.0))
	L.draw_circle(p + Vector2(-r, -r) * 0.3, r * 0.4, Color.WHITE)


## Sunrise on the Troll: the sun at "p", rays turning round it and a warm light
## over everything. "a" (0..1) is how far it is up.
func _draw_trolldawn(L: CanvasItem, e: Dictionary) -> void:
	var a: float = e["a"]
	if a < 0.02:
		return
	var p: Vector2 = e["p"] + Vector2(0, (1.0 - a) * 30.0)
	L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(1.0, 0.7, 0.3, 0.1 * a))
	for i in 14:
		var v := Vector2.from_angle(i * TAU / 14.0 + float(e["age"]) * 0.25)
		var n := v.orthogonal() * (13.0 if i % 2 == 0 else 8.0)
		L.draw_polygon(PackedVector2Array([p + v * 10.0, p + v * 190.0 + n * 2.0, p + v * 190.0 - n * 2.0]),
			PackedColorArray([Color(1.0, 0.95, 0.6, 0.36 * a), Color(1.0, 0.85, 0.4, 0.0), Color(1.0, 0.85, 0.4, 0.0)]))
	L.draw_circle(p, 22.0, Color(1.0, 0.8, 0.35, 0.35 * a))
	L.draw_circle(p, 15.0, Color(1.0, 0.92, 0.6, 0.8 * a))
	L.draw_circle(p, 10.0, Color(1.0, 1.0, 0.92, a))


## The Cave Elf's dark: "a" is how black it is, "eyes" ([where, how open]) her
## eyes in it, "cuts" the strokes of her blades ("a" to "b", "k" fades them).
func _draw_blackout(L: CanvasItem, e: Dictionary) -> void:
	L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.015, 0.01, 0.03, float(e["a"])))
	var glow := Color(0.45, 1.0, 0.92)
	var eyes: Array = e["eyes"]
	if eyes.size() == 2 and float(eyes[1]) > 0.02:
		var p: Vector2 = eyes[0]
		var o: float = eyes[1]
		L.draw_circle(p, 9.0, Color(glow.r, glow.g, glow.b, 0.10 * o))
		for s: float in [-1.0, 1.0]:
			var c := p + Vector2(s * 3.6, 0)
			L.draw_colored_polygon(PackedVector2Array([c + Vector2(-2.6, -0.4 * s * o), c + Vector2(0, -1.9 * o - 0.1), c + Vector2(2.6, 0.4 * s * o), c + Vector2(0, 1.3 * o + 0.1)]), glow)
			L.draw_rect(Rect2(c - Vector2(0.5, 1.0 * o), Vector2(1, 2.0 * o)), Color(0.02, 0.1, 0.12))
	for c: Dictionary in e["cuts"]:
		var k: float = c["k"]
		if k < 0.03:
			continue
		var a: Vector2 = c["a"]
		var b: Vector2 = c["b"]
		var n := (b - a).normalized().orthogonal()
		var m := a.lerp(b, 0.5) + n * 5.0
		for w: Array in [[3.4, Color(glow, 0.5 * k)], [1.4, Color(1, 1, 1, k)]]:
			L.draw_colored_polygon(PackedVector2Array([a, m + n * float(w[0]) * k, b, m - n * float(w[0]) * k]), w[1])


## A hanging point of rock, its tip at "p" and "s" long.
func _draw_stalactite(L: CanvasItem, p: Vector2, s: float, w: float) -> void:
	L.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 2), p + Vector2(-w - 1.0, -s), p + Vector2(w + 1.0, -s)]), Color(0.07, 0.04, 0.1))
	L.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-w, -s), p + Vector2(w, -s)]), Color(0.42, 0.36, 0.42))
	L.draw_colored_polygon(PackedVector2Array([p, p + Vector2(-w, -s), p + Vector2(-w * 0.2, -s)]), Color(0.62, 0.55, 0.6))
	for i in 2:
		var y := -s * (0.35 + i * 0.3)
		L.draw_line(p + Vector2(y / s * w, y), p + Vector2(-y / s * w * 0.6, y + 1.5), Color(0.28, 0.23, 0.3), 1.0)


## The cave's roof over the field, let down from the top of the screen by
## "grow" (0..1): rock, stalactites, and crystals shining among them.
func _draw_caveroof(L: CanvasItem, e: Dictionary) -> void:
	var g: float = e["grow"]
	if g < 0.02:
		return
	var y0 := -44.0 + 58.0 * g
	for i in 15:
		var x := -4.0 + i * 19.0
		var ln := 14.0 + absf(sin(i * 2.4)) * 18.0
		_draw_stalactite(L, Vector2(x, y0 + ln), ln + 4.0, 5.0 + absf(sin(i * 1.7)) * 3.0)
		if i % 3 == 1:
			var c := Vector2(x + 9.0, y0 + 2.0)
			L.draw_circle(c + Vector2(0, 5), 8.0, Color(0.4, 1.0, 0.9, 0.16 + 0.06 * sin(float(e["age"]) * 4.0 + i)))
			for k in 3:
				var v := Vector2((k - 1) * 4.0, 9.0 - absf(k - 1) * 3.0)
				L.draw_colored_polygon(PackedVector2Array([c + Vector2(-2, 0), c + Vector2(2, 0), c + v]), Color(0.35, 0.85, 0.82) if k != 1 else Color(0.7, 1.0, 0.95))
	var rim := PackedVector2Array([Vector2(-8, -8)])
	for i in 24:
		rim.append(Vector2(-8.0 + i * 12.0, maxf(-7.0, y0 + sin(i * 1.9) * 3.0)))
	rim.append(Vector2(W + 8, -8))
	if y0 > 0.0:
		L.draw_colored_polygon(rim, Color(0.3, 0.25, 0.32))
		L.draw_polyline(rim.slice(1, 25), Color(0.5, 0.43, 0.5), 1.0)


## What the Holiday Elf slings: a glass "bauble" ("hue" picks its colour), or a
## lump of "coal", "hot" (0..1) when it has caught. "r" is its size.
func _draw_xmas(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var ag: float = e["age"]
	var ink := Color(0.07, 0.04, 0.1)
	if e["kind"] == "bauble":
		var c: Color = [Color("#e03038"), Color("#f0b830"), Color("#30a850")][int(e["hue"])]
		var v := Vector2.from_angle(ag * 13.0)
		L.draw_circle(p, r + 1.0, ink)
		L.draw_line(p, p + v * (r + 2.2), ink, 3.2)
		L.draw_line(p, p + v * (r + 1.5), Color("#ffe08a"), 1.6)
		L.draw_circle(p, r, c)
		L.draw_line(p - v.orthogonal() * r * 0.9, p + v.orthogonal() * r * 0.9, c.lightened(0.45), maxf(0.8, r * 0.3))
		L.draw_circle(p + Vector2(-r, -r) * 0.35, r * 0.28, Color.WHITE)
		return
	var hot: float = e["hot"]
	if hot > 0.0:
		for i in 9:
			var v := Vector2.from_angle(i * TAU / 9.0 + ag * 2.0)
			var n := v.orthogonal() * r * 0.5
			var ln := r * (1.2 + hot * (0.8 + 0.4 * sin(ag * 21.0 + i * 2.3)))
			L.draw_colored_polygon(PackedVector2Array([p + v * r * 0.6 + n, p + v * ln + Vector2(0, -2.0 * hot), p + v * r * 0.6 - n]), Color(1.0, 0.45 + 0.3 * (i % 2), 0.12, 0.9 * hot))
	for m in 2:
		var pts := PackedVector2Array()
		for i in 8:
			pts.append(p + Vector2.from_angle(i * TAU / 8.0 + ag * 5.0) * (r * (0.82 + 0.22 * absf(sin(i * 2.7))) + (1.0 if m == 0 else 0.0)))
		L.draw_colored_polygon(pts, ink if m == 0 else Color(0.2, 0.18, 0.22).lerp(Color(0.5, 0.12, 0.06), hot * 0.6))
	for i in 3:
		var v := Vector2.from_angle(i * 2.1 + ag * 5.0)
		L.draw_line(p + v * r * 0.15, p + v * r * 0.7, Color(0.42, 0.4, 0.46).lerp(Color(1.0, 0.7, 0.2), hot), 1.2)


## The snowman the foe turns into, standing at "p": "n" (0..4) is how many
## snowballs have stuck: the base, the body, the head, then the hat and face.
func _draw_snowman(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var n: float = e["n"]
	var s: float = e["s"]
	var fc: float = e["facing"]  # which way the nose points
	var ink := Color(0.07, 0.04, 0.1)
	var balls := [[Vector2(0, -11), 13.0], [Vector2(0, -27), 10.0], [Vector2(0, -41), 7.6]]
	for pass_i in 2:
		for i in mini(3, int(n)):
			var c: Vector2 = p + (balls[i][0] as Vector2) * s
			var r: float = float(balls[i][1]) * s
			if pass_i == 0:
				L.draw_circle(c, r + 1.0, ink)
			else:
				L.draw_circle(c, r, Color(0.78, 0.86, 0.96))
				L.draw_circle(c + Vector2(-r, -r) * 0.16, r * 0.8, Color(0.97, 0.99, 1.0))
	if n < 4.0:
		return
	var h := p + Vector2(0, -41) * s
	for k in 3:
		L.draw_circle(p + Vector2(fc * 4.0, -20.0 - k * 5.0) * s, 1.3, ink)
	for k in 2:
		L.draw_circle(h + Vector2(fc * (1.0 + k * 3.6), -1.8) * s, 1.2, ink)
	L.draw_colored_polygon(PackedVector2Array([h + Vector2(fc * 3.0, -0.6) * s, h + Vector2(fc * 12.0, 1.4) * s, h + Vector2(fc * 3.0, 2.2) * s]), Color(1.0, 0.5, 0.15))
	for side: float in [-1.0, 1.0]:
		var a := p + Vector2(side * 9.0, -29.0) * s
		L.draw_line(a, a + Vector2(side * 10.0, -6.0) * s, Color(0.35, 0.22, 0.14), 1.6)
		L.draw_line(a + Vector2(side * 6.5, -4.0) * s, a + Vector2(side * 7.5, -9.0) * s, Color(0.35, 0.22, 0.14), 1.2)
	# a scarf and a top hat
	L.draw_line(p + Vector2(-7.0, -34.5) * s, p + Vector2(7.0, -34.5) * s, Color(0.88, 0.19, 0.22), 3.4)
	L.draw_line(p + Vector2(-fc * 4.0, -34.0) * s, p + Vector2(-fc * 5.5, -25.0) * s, Color(0.88, 0.19, 0.22), 3.0)
	L.draw_rect(Rect2(h + Vector2(-5.0, -16.0) * s, Vector2(10.0, 10.0) * s), Color(0.16, 0.14, 0.2))
	L.draw_rect(Rect2(h + Vector2(-5.0, -8.6) * s, Vector2(10.0, 2.0) * s), Color(0.2, 0.65, 0.3))
	L.draw_rect(Rect2(h + Vector2(-8.0, -6.8) * s, Vector2(16.0, 1.8) * s), Color(0.16, 0.14, 0.2))


## The Zebra Rider's knife in flight, "ad" the way its haft points just now.
func _draw_kpinga(L: CanvasItem, p: Vector2, ad: Vector2, pal: Dictionary) -> void:
	var n := ad.orthogonal()
	var ink := Color(0.07, 0.04, 0.1)
	L.draw_line(p - ad * 11.0, p, ink, 4.0)
	var blades := [[p - n * 2.0, p + ad * 7.0 + n * 4.0, p + ad * 16.0 + n * 5.0, p + ad * 7.0 - n * 2.0], [p - ad * 2.0, p + ad * 1.6, p + n * 8.0 + ad * 3.0, p + n * 13.0 + ad * 6.0, p + n * 8.0 - ad * 2.0], [p + ad * 2.0, p + ad * 6.0, p - n * 10.0 + ad * 9.0, p - n * 5.0 + ad * 3.0]]
	for b: Array in blades:
		var pts := PackedVector2Array(b)
		pts.append(b[0])
		L.draw_polyline(pts, ink, 2.6)
	L.draw_line(p - ad * 10.0, p, pal["grip"], 2.2)
	for b: Array in blades:
		L.draw_colored_polygon(PackedVector2Array(b), pal["blade"])
		L.draw_line(b[1], b[2], pal["blade_hi"], 1.0)


## The Fairy Knight's ring round "p", "rx" by "ry": "grow" (0..1) brings the
## toadstools up, "lines" are the strokes flown across it so far ({"a", "b"}),
## and "lit" (0..2) is how brightly all of it burns.
func _draw_fairyring(L: CanvasItem, e: Dictionary) -> void:
	var c: Vector2 = e["p"]
	var g: float = e["grow"]
	var lit: float = e["lit"]
	var r := Vector2(e["rx"], e["ry"])
	var glow := Color(0.6, 1.0, 0.75)
	var rim := PackedVector2Array()
	for i in 33:
		var a := i * TAU / 32.0
		rim.append(c + Vector2(cos(a), sin(a)) * r)
	if lit > 0.0:
		# light standing up out of the circle
		for i in 32:
			var h := (26.0 + 12.0 * sin(i * 1.7 + float(e["age"]) * 9.0)) * lit
			var up := Vector2(0, -h)
			L.draw_polygon(PackedVector2Array([rim[i], rim[i + 1], rim[i + 1] + up, rim[i] + up]),
				PackedColorArray([Color(glow, 0.34 * minf(1.0, lit)), Color(glow, 0.34 * minf(1.0, lit)), Color(glow, 0.0), Color(glow, 0.0)]))
	L.draw_polyline(rim, Color(glow, 0.35 * g), 4.0)
	L.draw_polyline(rim, Color(0.9, 1.0, 0.92, 0.8 * g), 1.0)
	for l: Dictionary in e["lines"]:
		L.draw_line(l["a"], l["b"], Color(glow, 0.4 * g), 5.0)
		L.draw_line(l["a"], l["b"], Color(0.95, 1.0, 0.9, 0.95 * g), 1.6)
	var ink := Color(0.07, 0.04, 0.1)
	for k: int in [0, 1, 4, 2, 3]:
		var a := deg_to_rad(-90.0 + k * 72.0)
		var q := c + Vector2(cos(a), sin(a)) * r
		# each one a little later than the last, springing past its height
		var u := clampf(g * 1.8 - k * 0.16, 0.0, 1.0)
		var s := (u + sin(u * PI) * 0.35) * (1.0 + sin(a) * 0.15)
		if s < 0.05:
			continue
		for m in 2:
			var o := 1.0 if m == 0 else 0.0
			L.draw_line(q, q + Vector2(0, -8.0) * s, ink if m == 0 else Color(0.98, 0.94, 0.84), (3.4 + o * 2.0) * s)
			L.draw_colored_polygon(PackedVector2Array([q + Vector2(-7.0 - o, -6.6 + o) * s, q + Vector2(-5.2 - o, -11.6 - o) * s, q + Vector2(0, -14.0 - o) * s, q + Vector2(5.2 + o, -11.6 - o) * s, q + Vector2(7.0 + o, -6.6 + o) * s]),
				ink if m == 0 else Color(0.8, 0.22, 0.42))
		for v: Vector2 in [Vector2(-3.4, -9.2), Vector2(0.6, -11.6), Vector2(3.8, -8.6)]:
			L.draw_circle(q + v * s, 1.3 * s, Color(1.0, 0.97, 0.86))


## A piece of the Abomination on its own: "kind" is "head", "torso", "arm",
## "arm2", "leg" or "leg2", "rot" its turn in degrees; "crawl" works the fingers.
func _draw_corpsebit(L: CanvasItem, e: Dictionary) -> void:
	var pal: Dictionary = e["pal"]
	var fc: float = e["facing"]
	var ink := Color(0.07, 0.04, 0.1)
	var ag: float = e["age"]
	L.draw_set_transform(e["p"], deg_to_rad(float(e["rot"])) * fc, Vector2(fc, 1) * 1.6)
	for m in 2:
		var o := 0.8 if m == 0 else 0.0
		var pick := func(k: String) -> Color: return ink if m == 0 else pal[k]
		match e["kind"]:
			"head":
				L.draw_circle(Vector2(-0.4, -1.0), 3.9 + o, pick.call("skin"))
				L.draw_rect(Rect2(Vector2(-2.0, 0.6) - Vector2(o, o), Vector2(6.4, 3.2) + Vector2(o, o) * 2.0), pick.call("skin4"))
				if m == 1:
					L.draw_colored_polygon(PackedVector2Array([Vector2(-4.2, 0.2), Vector2(-4.0, -3.4), Vector2(-1.4, -5.2), Vector2(0.4, -4.6), Vector2(-2.2, -2.6)]), pal["hair"])
					L.draw_line(Vector2(0.4, -4.6), Vector2(0.5, 0.8), pal["stitch"], 0.7)
					L.draw_circle(Vector2(2.4, -1.2), 1.7, Color(1, 1, 0.9))
					L.draw_circle(Vector2(2.9, -1.1), 0.8, ink)
					L.draw_circle(Vector2(-1.2, -0.8), 0.8, pal["eye"])
					for i in 2:
						L.draw_line(Vector2(1.4 + i * 1.6, 2.0), Vector2(1.4 + i * 1.6, 0.2), pal["bone"], 1.0)
			"torso":
				L.draw_rect(Rect2(Vector2(-5.4, -6.0) - Vector2(o, o), Vector2(10.8, 11.0) + Vector2(o, o) * 2.0), pick.call("skin"))
				if m == 1:
					L.draw_rect(Rect2(-5.4, -6.0, 5.4, 5.2), pal["skin2"])
					L.draw_rect(Rect2(0.4, 0.0, 5.0, 5.0), pal["skin3"])
					L.draw_line(Vector2(-5.4, -0.8), Vector2(5.4, -0.2), pal["stitch"], 0.7)
					L.draw_line(Vector2(0.2, -6.0), Vector2(0.2, 5.0), pal["stitch"], 0.7)
					for i in 3:
						L.draw_line(Vector2(-4.4 + i * 1.8, -1.8), Vector2(-4.4 + i * 1.8, 0.4), pal["stitch"], 0.7)
					L.draw_circle(Vector2(2.8, -3.2), 1.6, pal["stitch"])
					L.draw_circle(Vector2(2.8, -3.2), 1.0, pal["glow"])
					L.draw_line(Vector2(-5.4, 4.4), Vector2(5.4, 4.4), pal["rope"], 1.2)
			"arm", "arm2":
				# upper end up, fingers down
				var big: bool = e["kind"] == "arm"
				var wd := 4.6 if big else 2.8
				L.draw_line(Vector2(0, -6.0), Vector2(0, 0.4), pick.call("skin2" if big else "skin4"), wd + o * 2.0)
				L.draw_line(Vector2(0, 0.0), Vector2(0, 5.4), pick.call("skin" if big else "skin4"), wd + o * 2.0)
				L.draw_circle(Vector2(0, -6.4), wd * 0.5 + o, pick.call("meat"))
				L.draw_circle(Vector2(0, 6.4), wd * 0.6 + o, pick.call("skin" if big else "skin4"))
				var wig := sin(ag * 26.0) * 0.5 * float(e.get("crawl", 0.0))
				for i in 3:
					var v := Vector2((i - 1) * 1.8, 3.4).rotated(wig * (1.0 if i % 2 == 0 else -1.0))
					L.draw_line(Vector2(0, 7.0), Vector2(0, 7.0) + v, pick.call("skin" if big else "skin4"), 1.3 + o * 2.0)
				if m == 1:
					L.draw_line(Vector2(-wd * 0.5, 0.2), Vector2(wd * 0.5, 0.2), pal["stitch"], 0.8)
					L.draw_line(Vector2(0, -6.6), Vector2(0, -8.6), pal["bone"], 1.1)
			"leg", "leg2":
				var bare: bool = e["kind"] == "leg"
				L.draw_line(Vector2(0, -6.0), Vector2(0.8, 0.0), pick.call("skin3" if bare else "pants2"), 4.2 + o * 2.0)
				L.draw_line(Vector2(0.8, 0.0), Vector2(0, 6.0), pick.call("skin2" if bare else "pants2"), 3.6 + o * 2.0)
				L.draw_rect(Rect2(Vector2(-1.8, 5.0) - Vector2(o, o), Vector2(6.0, 2.6) + Vector2(o, o) * 2.0), pick.call("skin2" if bare else "boots"))
				L.draw_circle(Vector2(0, -6.6), 1.8 + o, pick.call("meat"))
				if m == 1:
					L.draw_line(Vector2(0, -6.8), Vector2(0, -8.8), pal["bone"], 1.1)
					if bare:
						L.draw_line(Vector2(-1.2, 0.2), Vector2(2.8, -0.2), pal["stitch"], 0.8)
	L.draw_set_transform(Vector2.ZERO)


## The lumberjack's log, rolling end-on: "p" is the middle of the near end, "r"
## its radius and "rot" how far it has rolled (radians); the far end trails off
## up and away from "facing".
func _draw_rollinglog(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var rot: float = e["rot"]
	var away := Vector2(-float(e["facing"]) * r * 1.5, -r * 0.45)
	var ink := Color(0.07, 0.04, 0.1)
	var bark := Color(0.43, 0.27, 0.16)
	for m in 2:
		# the trunk: the near end swept back to the far one
		var o := 1.0 if m == 0 else 0.0
		var c := ink if m == 0 else bark
		var n := away.normalized().orthogonal() * (r + o)
		L.draw_circle(p + away, r + o, c)
		L.draw_colored_polygon(PackedVector2Array([p + n, p + away + n, p + away - n, p - n]), c)
		L.draw_circle(p, r + o, c)
	# furrows in the bark, going round with it: only the ones on the near side show
	var side := away.normalized().orthogonal()
	for i in 7:
		var a := rot + i * TAU / 7.0
		var rim := Vector2.from_angle(a) * r * 0.97
		if rim.dot(away) > 0.0 or absf(rim.dot(side)) > r * 0.75:
			L.draw_line(p + rim, p + rim + away * 0.9, bark.darkened(0.35) if i % 2 == 0 else bark.lightened(0.15), 1.0)
	# the sawn end: pale wood, rings, and a split to show it turning
	L.draw_circle(p, r * 0.84, Color(0.9, 0.72, 0.45))
	L.draw_arc(p, r * 0.62, 0.0, TAU, 16, Color(0.7, 0.48, 0.26), 1.0)
	L.draw_arc(p, r * 0.34, 0.0, TAU, 12, Color(0.7, 0.48, 0.26), 1.0)
	for i in 3:
		var v := Vector2.from_angle(rot + i * 2.2)
		L.draw_line(p + v * r * 0.1, p + v * r * (0.8 if i == 0 else 0.5), Color(0.5, 0.31, 0.17), 1.0)


## The mark the knuckleduster leaves: four rings and the bar across the palm,
## stamped in hot brass at "p", "r" across from the middle.
func _draw_brassprint(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var r: float = e["r"] * (1.0 + 0.7 * pow(maxf(0.0, 1.0 - e["age"] / 0.1), 2.0))
	var rr := r * 0.27
	for m in 3:
		var c: Color = [Color(0.2, 0.06, 0.02, a), Color(1.0, 0.7, 0.16, a), Color(1.0, 0.97, 0.75, a)][m]
		var w: float = [6.0, 3.6, 1.2][m]
		for i in 4:
			var x := (i - 1.5) * r * 0.52
			L.draw_arc(p + Vector2(x, absf(i - 1.5) * r * 0.09 - r * 0.2), rr, 0.0, TAU, 18, c, w)
		var bar := PackedVector2Array()
		for i in 9:
			var f := i / 8.0 * 2.0 - 1.0
			bar.append(p + Vector2(f * r * 0.86, r * 0.5 - f * f * r * 0.12))
		L.draw_polyline(bar, c, w + 1.0)
		for s in [-1.0, 1.0]:
			L.draw_line(p + Vector2(s * r * 0.86, r * 0.38), p + Vector2(s * r * 0.72, 0), c, w)


## The Hussite war wagon, side on: "p" is the ground under its middle, "rot" how
## far the wheels have turned. A wall of planks with three loopholes, and the
## black banner of the chalice at the back.
func _draw_warwagon(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var fc: float = e["facing"]
	var rot: float = e["rot"]
	var ag: float = e["age"]
	var ink := Color(0.07, 0.04, 0.1)
	var wood := Color(0.58, 0.39, 0.22)
	L.draw_set_transform(p, 0.0, Vector2(fc, 1))
	# banner
	L.draw_line(Vector2(-25, -30), Vector2(-25, -66), ink, 3.0)
	L.draw_line(Vector2(-25, -30), Vector2(-25, -65), Color(0.75, 0.55, 0.32), 1.0)
	var top := PackedVector2Array()
	var bot := PackedVector2Array()
	for i in 6:
		var y := sin(ag * 9.0 - i * 0.9) * i * 0.4
		top.append(Vector2(-25 - i * 3.6, -65 + y))
		bot.append(Vector2(-25 - i * 3.6, -50 + y))
	bot.reverse()
	L.draw_colored_polygon(top + bot, Color(0.16, 0.14, 0.2))
	var cy := -58.0 + sin(ag * 9.0 - 2.4)
	L.draw_colored_polygon(PackedVector2Array([Vector2(-38, cy - 4), Vector2(-31, cy - 4), Vector2(-33, cy), Vector2(-36, cy)]), Color(0.9, 0.22, 0.18))
	L.draw_line(Vector2(-34.5, cy), Vector2(-34.5, cy + 4), Color(0.9, 0.22, 0.18), 1.0)
	L.draw_line(Vector2(-37, cy + 4), Vector2(-32, cy + 4), Color(0.9, 0.22, 0.18), 1.0)
	# the wall of planks, and the board slung under the bed
	L.draw_rect(Rect2(-30, -37, 60, 28), ink)
	for i in 3:
		L.draw_rect(Rect2(-29, -36 + i * 7, 58, 6), wood.lightened(0.08 * (1 - i)))
		L.draw_line(Vector2(-29, -30 + i * 7), Vector2(29, -30 + i * 7), wood.darkened(0.45), 1.0)
	L.draw_rect(Rect2(-29, -15, 58, 5), wood.darkened(0.3))
	L.draw_rect(Rect2(-9, -10, 18, 6), ink)
	L.draw_rect(Rect2(-8, -9, 16, 4), wood.darkened(0.2))
	for x in [-27.0, -10.0, 8.0, 25.0]:
		L.draw_rect(Rect2(x, -37, 3, 23), wood.darkened(0.35))
		L.draw_rect(Rect2(x + 1, -34, 1, 1), Color(0.8, 0.82, 0.86))
	for x in [-18.0, 0.0, 17.0]:
		L.draw_rect(Rect2(x - 3, -28, 6, 5), ink)
		L.draw_line(Vector2(x, -25.5), Vector2(x + 5, -25.5), Color(0.5, 0.55, 0.62), 2.0)
	# the wheels
	for x in [-19.0, 19.0]:
		var c := Vector2(x, -9)
		L.draw_circle(c, 9.5, ink)
		L.draw_arc(c, 7.5, 0.0, TAU, 20, Color(0.7, 0.5, 0.28), 2.0)
		for k in 4:
			var v := Vector2.from_angle(rot * fc + k * PI / 4.0) * 7.0
			L.draw_line(c - v, c + v, Color(0.62, 0.43, 0.24), 1.0)
		L.draw_circle(c, 2.0, Color(0.5, 0.55, 0.62))
	L.draw_set_transform(Vector2.ZERO)


## One husky of the dog team, its feet at p: "ph" drives the legs, c is its coat.
func _draw_sleddog(L: CanvasItem, p: Vector2, ph: float, c: Color) -> void:
	var ink := Color(0.07, 0.04, 0.1)
	var pale := Color(0.95, 0.95, 0.92)
	p.y -= absf(sin(ph)) * 2.0
	for m in 2:
		var o := 1.0 if m == 0 else 0.0
		var k := ink if m == 0 else c
		# the curled tail, then legs, then body and head
		for q: Array in [[Vector2(-8, -10), 1.8], [Vector2(-9.6, -12.4), 1.9], [Vector2(-8, -14.2), 1.7]]:
			L.draw_circle(p + q[0], q[1] + o, k)
		for q: Array in [[-5.5, 0.0], [-3.5, 0.9], [4.0, 3.1], [5.6, 4.0]]:
			var hipv := p + Vector2(q[0], -5.5)
			L.draw_line(hipv, p + Vector2(float(q[0]) + sin(ph + float(q[1])) * 4.5, -maxf(0.0, cos(ph + float(q[1]))) * 2.0), ink if m == 0 else pale.darkened(0.12), 1.6 + o * 2.0)
		L.draw_circle(p + Vector2(-4.6, -7.4), 3.0 + o, k)
		L.draw_circle(p + Vector2(3.8, -8.0), 3.5 + o, k)
		L.draw_rect(Rect2(p + Vector2(-5 - o, -10.4 - o), Vector2(9 + o * 2, 5.6 + o * 2)), k)
		L.draw_line(p + Vector2(5, -10), p + Vector2(8.6, -12.6), k, 4.0 + o * 2.0)
		L.draw_circle(p + Vector2(9.0, -13.0), 2.7 + o, k)
		L.draw_line(p + Vector2(10.4, -12.2), p + Vector2(13.4, -11.8), ink if m == 0 else pale, 2.0 + o * 2.0)
		L.draw_colored_polygon(PackedVector2Array([p + Vector2(6.4 - o, -14.6), p + Vector2(7.4, -18.4 - o), p + Vector2(9.4 + o, -15.0)]), k)
	L.draw_line(p + Vector2(1.4, -4.9), p + Vector2(5.0, -5.4), pale, 2.0)
	L.draw_rect(Rect2((p + Vector2(13.4, -13)).floor(), Vector2(1, 1)), ink)
	L.draw_rect(Rect2((p + Vector2(10, -14)).floor(), Vector2(1, 1)), Color(0.35, 0.75, 1.0))
	L.draw_line(p + Vector2(1.6, -11.2), p + Vector2(3.4, -4.6), Color(0.85, 0.22, 0.2), 1.4)
	if sin(ph * 0.5) > 0.0:
		L.draw_line(p + Vector2(11, -10.8), p + Vector2(11.4, -9), Color(1.0, 0.5, 0.55), 1.0)


## The hunter's sled and her four dogs. "p" is the ground under the front of the
## sled; she stands about 27 px behind it, and the dogs run up to 52 px ahead.
func _draw_dogteam(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var ph: float = p.x * 0.16
	var ink := Color(0.07, 0.04, 0.1)
	var wood := Color(0.72, 0.52, 0.32)
	var line := Color(0.85, 0.78, 0.62)
	L.draw_set_transform(p, 0.0, Vector2(e["facing"], 1))
	var dogs := [[38.0, -3.0, Color(0.36, 0.38, 0.46), 1.2], [19.0, -3.0, Color(0.62, 0.42, 0.28), 2.6], [33.0, 1.0, Color(0.88, 0.88, 0.9), 0.0], [14.0, 1.0, Color(0.5, 0.54, 0.62), 3.9]]
	for q: Array in dogs:
		L.draw_line(Vector2(0, -6), Vector2(float(q[0]) - 2.0, -8.0 + float(q[1])), line, 1.0)
		_draw_sleddog(L, Vector2(q[0], q[1]), absf(ph) * 2.0 + float(q[3]), q[2])
	# the sled: long runners turned up in front, a low bed, the handles behind
	for m in 2:
		var w := 3.0 if m == 0 else 1.0
		var c := ink if m == 0 else wood
		L.draw_polyline(PackedVector2Array([Vector2(-32, 0), Vector2(0, 0), Vector2(5, -3), Vector2(6, -7)]), c, w + 0.5)
		L.draw_line(Vector2(-27, -6), Vector2(6, -6), c, w + 0.8)
		for x in [-24.0, -12.0, -1.0]:
			L.draw_line(Vector2(x, 0), Vector2(x, -6), c, w)
		L.draw_polyline(PackedVector2Array([Vector2(-24, -6), Vector2(-27, -20), Vector2(-24, -21)]), c, w)
	for i in 5:
		L.draw_line(Vector2(-25 + i * 6, -7), Vector2(-22 + i * 6, -7), line, 1.0)
	L.draw_set_transform(Vector2.ZERO)


## Ice breaking under somebody's feet: cracks run from "from" to the hole at "p"
## ("run" 0..1), then it opens ("open" 0..1), "w" half across. Only the near lip
## is drawn, over whoever is standing in it.
func _draw_icehole(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var w: float = e["w"]
	var run: float = e["run"]
	var open: float = e["open"]
	var a: float = e["a"]
	var ice := Color(0.8, 0.93, 1.0, a)
	var deep := Color(0.1, 0.24, 0.42, a)
	# the sheet of ice, spreading with the cracks
	var x0: float = e["from"]
	var x1 := lerpf(x0, p.x + signf(p.x - x0) * (w + 12.0), run)
	if absf(x1 - x0) > 2.0:
		L.draw_colored_polygon(PackedVector2Array([Vector2(x0, GROUND + 3), Vector2(lerpf(x0, x1, 0.2), GROUND), Vector2(lerpf(x0, x1, 0.85), GROUND),
			Vector2(x1, GROUND + 3), Vector2(lerpf(x0, x1, 0.8), GROUND + 8), Vector2(lerpf(x0, x1, 0.25), GROUND + 7)]), Color(ice.r, ice.g, ice.b, 0.75 * a))
		var n := 9
		var last := Vector2(x0, GROUND + 4)
		for i in range(1, n + 1):
			var q := Vector2(lerpf(x0, x1, float(i) / n), GROUND + 4 + (2.4 if i % 2 == 0 else -2.0))
			L.draw_line(last, q, deep, 1.0)
			if i % 2 == 0:
				L.draw_line(q, q + Vector2(4, 2.5), deep, 1.0)
			last = q
	if open < 0.03:
		return
	var b := p + Vector2(0, 2.0)
	var wt := PackedVector2Array()
	for i in 13:
		var f := i / 12.0 * 2.0 - 1.0
		wt.append(b + Vector2(f * w, -(1.0 - f * f) * 2.0 * open))
	for i in 13:
		var f := 1.0 - i / 12.0 * 2.0
		wt.append(b + Vector2(f * w, 0.5 + (1.0 - f * f) * 5.0 * open))
	L.draw_colored_polygon(wt, deep)
	L.draw_line(b + Vector2(-w * 0.6, 1.5), b + Vector2(-w * 0.1, 1.5), Color(0.45, 0.7, 0.9, a), 1.0)
	L.draw_line(b + Vector2(w * 0.2, 2.8), b + Vector2(w * 0.6, 2.8), Color(0.45, 0.7, 0.9, a), 1.0)
	# slabs tipped up round the edge
	for i in 7:
		var f := i / 6.0 * 2.0 - 1.0
		var q := b + Vector2(f * (w + 2.0), 1.0 + (1.0 - f * f) * 5.0)
		var h := (2.5 + absf(sin(i * 2.3)) * (4.0 if absf(f) > 0.6 else 1.5)) * open
		L.draw_colored_polygon(PackedVector2Array([q + Vector2(-4.5, 1), q + Vector2(-3.0 + f * 3.0, -h - 0.5), q + Vector2(2.0 + f * 3.0, -h * 0.7 - 0.5), q + Vector2(4.5, 1)]), ice)
		L.draw_line(q + Vector2(-4.0, 1.5), q + Vector2(4.0, 1.5), Color(0.45, 0.66, 0.85, a), 1.0)


## The Henshin hero's fist of light: a clenched fist of glowing energy, "r" its
## scale (1 is about 16 px across), pointing along "facing", its knuckles at "p".
func _draw_lightfist(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"]
	var fc: float = e["facing"]
	var a: float = e["life"]
	var gc: Color = e.get("col", Color(0.45, 1.0, 0.82))
	L.draw_set_transform(p, 0.0, Vector2(fc, 1) * r)
	L.draw_circle(Vector2(-7, 0), 13.0, Color(gc.r, gc.g, gc.b, 0.18 * a))
	for m in 2:
		var c := Color(gc.r, gc.g, gc.b, 0.55 * a) if m == 0 else Color(1.0, 1.0, 0.95, 0.9 * a)
		var g := 1.6 if m == 0 else 0.0
		# the back of the hand and wrist, the four knuckles, the thumb across
		L.draw_colored_polygon(PackedVector2Array([Vector2(-16 - g, -4 - g), Vector2(-6, -7 - g), Vector2(-2 + g, -6 - g), Vector2(-2 + g, 6 + g),
			Vector2(-6, 7 + g), Vector2(-16 - g, 4 + g)]), c)
		for i in 4:
			L.draw_circle(Vector2(-1.5, -5.0 + i * 3.4), 2.0 + g, c)
		L.draw_colored_polygon(PackedVector2Array([Vector2(-9, 2 - g), Vector2(-3 + g, 3 - g), Vector2(-3 + g, 6 + g), Vector2(-9, 6 + g)]), c)
	for i in 3:
		L.draw_line(Vector2(-4, -3.3 + i * 3.4), Vector2(-1, -3.3 + i * 3.4), Color(gc.r, gc.g, gc.b, 0.8 * a), 0.6)
	for i in 3:
		var y := -4.0 + i * 4.0
		L.draw_line(Vector2(-20 - i * 4, y), Vector2(-34 - i * 6, y), Color(gc.r, gc.g, gc.b, 0.5 * a), 1.0)
	L.draw_set_transform(Vector2.ZERO)


## One of the rings the Henshin hero's kick passes through: a gold circle with
## a crest of three points, edge-on a little ("r" its radius).
func _draw_henshinring(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var r: float = e["r"] * minf(1.0, float(e["age"]) / 0.08)
	var a: float = e["life"]
	if r < 1.0:
		return
	var sq := 0.45
	var pts := PackedVector2Array()
	for i in 25:
		var ang := i / 24.0 * TAU
		pts.append(p + Vector2(cos(ang) * r * sq, sin(ang) * r))
	L.draw_polyline(pts, Color(1.0, 0.6, 0.15, 0.6 * a), 3.0)
	L.draw_polyline(pts, Color(1.0, 0.95, 0.6, a), 1.0)
	for k in 3:
		var ang := float(e["age"]) * 2.0 + k * TAU / 3.0
		var q := p + Vector2(cos(ang) * r * sq * 0.6, sin(ang) * r * 0.6)
		L.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -2.5), q + Vector2(1.2, 0), q + Vector2(0, 2.5), q + Vector2(-1.2, 0)]), Color(1, 0.9, 0.5, a))


## A grand piano that is not there, seen side on: an outline in white, as the
## mime would have it. "p" is the floor under its middle, "a" how clearly it
## shows; "rope" hangs it from the top of the screen; "broken" (0..1) smashes it.
func _draw_piano(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = float(e["a"]) * e["life"]
	if a <= 0.01:
		return
	var br: float = e.get("broken", 0.0)
	var fc: float = e["facing"]
	L.draw_set_transform(p, 0.0, Vector2(fc, 1))
	var ln := Color(1, 1, 1, 0.75 * a)
	var fill := Color(0.85, 0.92, 1.0, 0.12 * a)
	if e.get("rope", false) and br <= 0.0:
		for y in range(-24, int(-p.y) - 8, -5):
			L.draw_line(Vector2(0, y), Vector2(0, y - 3), Color(1, 1, 1, 0.45 * a), 1.0)
		L.draw_line(Vector2(0, -24), Vector2(-14, -15), Color(1, 1, 1, 0.45 * a), 1.0)
		L.draw_line(Vector2(0, -24), Vector2(14, -15), Color(1, 1, 1, 0.45 * a), 1.0)
	var sag := br * 6.0
	# the case: the straight side, the long curve of the tail, the lid
	var body := PackedVector2Array([Vector2(-18, -15 + sag), Vector2(10, -15 + sag * 0.5), Vector2(16, -13), Vector2(19, -9), Vector2(17, -6),
		Vector2(-18, -6 + sag * 0.5)])
	L.draw_colored_polygon(body, fill)
	body.append(body[0])
	L.draw_polyline(body, ln, 1.0)
	L.draw_line(Vector2(-18, -15 + sag), Vector2(8 - br * 6.0, -27 + br * 16.0), ln, 1.0)
	L.draw_line(Vector2(-6, -15 + sag * 0.7), Vector2(-4, -21 + br * 8.0), Color(1, 1, 1, 0.5 * a), 1.0)
	# keys along the front, and three legs
	for i in 7:
		L.draw_line(Vector2(-18 + i * 1.6, -8 + sag * 0.5), Vector2(-18 + i * 1.6, -6 + sag * 0.5), Color(1, 1, 1, 0.5 * a), 1.0)
	for x in [-15.0, 4.0, 15.0]:
		var bend := br * (6.0 if x < 0.0 else -5.0)
		L.draw_line(Vector2(x, -6), Vector2(x + bend, 0), ln, 1.0)
	L.draw_set_transform(Vector2.ZERO)


## The mime's glass box round the foe: "p" the floor under its middle, "w" half
## its width, "h" its height. "panes" (0..4) how many sides have been found by
## hand so far (front, top, back, the lid), "squeeze" (0..1) presses it in.
func _draw_glassbox(L: CanvasItem, e: Dictionary) -> void:
	var p: Vector2 = e["p"]
	var a: float = e["life"]
	var sq: float = e.get("squeeze", 0.0)
	var w: float = float(e["w"]) * (1.0 - sq * 0.35)
	var h: float = float(e["h"]) * (1.0 - sq * 0.25)
	var n: int = int(e["panes"])
	var fc: float = e["facing"]
	var ln := Color(1, 1, 1, 0.8 * a)
	var fill := Color(0.75, 0.9, 1.0, 0.13 * a)
	var near := p.x - fc * w
	var far := p.x + fc * w
	var top := p.y - h
	var dp := Vector2(fc * 3.0, -3.0)  # the depth of it, seen a little from above
	if n >= 1:
		L.draw_colored_polygon(PackedVector2Array([Vector2(near, p.y), Vector2(near, top), Vector2(near, top) + dp, Vector2(near, p.y) + dp]), fill)
		L.draw_line(Vector2(near, p.y), Vector2(near, top), ln, 1.0)
		L.draw_line(Vector2(near, top) + dp, Vector2(near, p.y) + dp, Color(1, 1, 1, 0.45 * a), 1.0)
		L.draw_line(Vector2(near - fc * 1.0, p.y - h * 0.7), Vector2(near - fc * 1.0, p.y - h * 0.45), Color(1, 1, 1, 0.9 * a), 1.0)
	if n >= 2:
		L.draw_colored_polygon(PackedVector2Array([Vector2(near, top), Vector2(far, top), Vector2(far, top) + dp, Vector2(near, top) + dp]), fill)
		L.draw_line(Vector2(near, top), Vector2(far, top), ln, 1.0)
		L.draw_line(Vector2(near, top) + dp, Vector2(far, top) + dp, Color(1, 1, 1, 0.45 * a), 1.0)
	if n >= 3:
		L.draw_line(Vector2(far, top), Vector2(far, p.y), ln, 1.0)
		L.draw_line(Vector2(far, top) + dp, Vector2(far, p.y) + dp, Color(1, 1, 1, 0.45 * a), 1.0)
	if n >= 4:
		L.draw_colored_polygon(PackedVector2Array([Vector2(near, p.y), Vector2(far, p.y), Vector2(far, top), Vector2(near, top)]), fill)
	var cr: float = e.get("crack", 0.0)
	if cr > 0.0:
		var c := Vector2(p.x, p.y - h * 0.55)
		for i in 7:
			var v := Vector2.from_angle(i * TAU / 7.0 + 0.4)
			var q := c + v * Vector2(w, h * 0.5) * cr * (0.7 + 0.3 * sin(i * 3.1))
			L.draw_line(c, c.lerp(q, 0.5) + v.orthogonal() * 1.5, ln, 1.0)
			L.draw_line(c.lerp(q, 0.5) + v.orthogonal() * 1.5, q, ln, 1.0)


## Electricity arcing from "a" to "b", a fresh jagged path every frame.
func _draw_zap(L: CanvasItem, e: Dictionary) -> void:
	var a: Vector2 = e["a"]
	var b: Vector2 = e["b"]
	var life: float = e["life"]
	var n := 7
	var side := (b - a).normalized().orthogonal()
	for k in 2:
		var pts := PackedVector2Array()
		for i in n + 1:
			var f := float(i) / n
			var j := 0.0 if i == 0 or i == n else rng.randf_range(-4.0, 4.0)
			pts.append(a.lerp(b, f) + side * j)
		L.draw_polyline(pts, Color(0.5, 0.9, 1.0, 0.7 * life), 2.0 if k == 0 else 1.0)
		L.draw_polyline(pts, Color(1, 1, 1, life), 1.0)
