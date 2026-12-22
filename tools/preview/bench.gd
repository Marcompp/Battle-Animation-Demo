extends "res://scripts/battle/battle.gd"
## Plays attacks directly, without the battle rules. Arguments: film|check, folder, ids (commas),
## and for a check, optionally, only these of the FOES (commas).
## film: a contact sheet of each critical, <folder>/<id>_far.png and _close.png (needs a window).
## check: every attack (and a dodge of their own), from both sides, against each of FOES. Prints
## the timing, and a word in capitals for anything left wrong (the folder is not used).
const FOES := ["sword", "horse", "trex", "gnome"]
var frames: Array = []
var filming := false
var fcount := 0
var hit_at := -1
var fr := 0

func _main() -> void:
	var args := OS.get_cmdline_user_args()
	game_speed = 0
	fade = 0.0
	_pick_stage()
	await get_tree().process_frame
	var ids: Array = Array(args[2].split(","))
	if args[0] == "film":
		DirAccess.make_dir_recursive_absolute(args[1])
		RenderingServer.frame_post_draw.connect(_grab)
		for id in ids:
			for k in ["far", "close"]:
				await _one(id, k, "sword", true)
				_sheet(args[1] + "/" + id + "_" + k + ".png")
	else:
		OS.low_processor_usage_mode_sleep_usec = 1  # or headless Godot naps between frames
		for id in ids:
			for foe in (Array(args[3].split(",")) if args.size() > 3 else FOES):
				for left in [true, false]:
					for k in ["far", "close", "melee_n", "melee_l", "ranged", "ranged_miss"]:
						await _one(id, k, foe, left)
					if CRITS.get(id, {}).has("dodge"):
						await _one(foe, "dodged", id, left)  # the foe attacks, and misses
	print("DONE ", args[2])
	get_tree().quit()

func _one(id: String, k: String, foe: String, left: bool) -> void:
	for f in foes.values() + allies.values():
		f.visible = false
	fx.clear()
	var a: Fighter = allies[id] if left else foes[id]
	var d: Fighter = foes[foe] if left else allies[foe]
	player = a if left else d
	enemy = d if left else a
	for f in [a, d]:
		f.visible = true
		f.position = Vector2(f.home_x, GROUND)
		f.facing = f.home_facing
		f.hp = 200; f.shown_hp = 200
		f.stance = "neutral"
		f.set_pose("ready")
		f.reacting = false
	if k == "close":
		a.position.x = d.position.x - a.facing * (_reach(a, d) + 4)
	dim = 0.0
	var miss := k in ["ranged_miss", "dodged"]
	if not miss:
		d.hp -= 10; d.pending_dmg = 10; d.pending_crit = true
	fr = 0; hit_at = -1; frames = []; filming = true
	var start := fr
	var done := [false]
	var run := func():
		var shooter: bool = not CRITS.has(id) or (CRITS[id].has("ranged") and a.weapon_type in ["bow", "magitek", "tome"])
		if shooter and k != "dodged":
			# casters and archers: exchange() picks the animation ("current" is what an archer goes by)
			current = "counter" if k == "close" else "crit"
			await exchange(a, d, "ranged", "crit" if k in ["far", "close"] else ("miss" if miss else "hit"))
		elif k in ["far", "close"]:
			await Callable(self, CRITS[id][k]).call(a, d)
		elif k == "dodged": await anim_melee(a, d, "miss")
		elif k == "melee_n": await anim_melee(a, d, "hit")
		elif k == "melee_l":
			a.stance = "low"
			await anim_melee(a, d, "hit")
		else: await anim_ranged(a, d, "miss" if miss else "hit")
		done[0] = true
	run.call()
	while not done[0] and fr < 500:
		await tick
		fr += 1
		if hit_at < 0 and d.pending_dmg == 0 and not miss:
			hit_at = fr
	var total := fr
	filming = false
	for i in 60: await tick
	var bad := ""
	if total >= 500: bad += " HANG"
	if d.shown_hp != d.hp: bad += " HPSTUCK"
	if d.reacting: bad += " REACTING"
	for f in [a, d]:
		if absf(f.position.y - GROUND) > 0.6: bad += " YOFF"
		if f.position.x < 10 or f.position.x > W - 10: bad += " XOFF%d" % int(f.position.x)
	if a.trail or a.modulate != Color.WHITE or absf(dim) > 0.01 \
		or [a, d].any(func(f): return f.alpha < 1.0 or not f.clones.is_empty()): bad += " LEFTOVER"
	if absf(a.position.x - d.position.x) < 12: bad += " OVERLAP"
	if (a.position.x < d.position.x) != (a.facing > 0): bad += " FACING"
	if fx.any(func(e): return e["type"] in ["custom", "lightfist"]): bad += " FXLEFT"
	if bad != "" or (k in ["far", "close"] and foe == "sword" and left):
		print("%s %s vs %s %s: hit %d (after charge %d) total %d%s" % [id, k, foe, "L" if left else "R", hit_at, hit_at - 65, total, bad])

func _grab() -> void:
	if not filming: return
	fcount += 1
	if fr < 54 or fcount % 4 != 0: return
	var im := get_viewport().get_texture().get_image()
	var s := float(im.get_width()) / W
	frames.append(im.get_region(Rect2i(0, int(18 * s), im.get_width(), int(146 * s))))

func _sheet(path: String) -> void:
	if frames.is_empty(): return
	var cols := 5
	var w := 384
	var h := int(w * 146.0 / 256.0)
	var out := Image.create(cols * w, ceili(frames.size() / float(cols)) * h, false, Image.FORMAT_RGB8)
	for i in frames.size():
		var im: Image = frames[i]
		im.resize(w, h, Image.INTERPOLATE_NEAREST)
		im.convert(Image.FORMAT_RGB8)
		out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(i % cols * w, i / cols * h))
	out.save_png(path)
