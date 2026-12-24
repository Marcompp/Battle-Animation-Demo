extends "res://scripts/battle/battle.gd"
## Paints stages with two fighters standing in them, and no battle. Arguments: folder, stage
## ids (commas), then optionally "looks" (a row for each look the stage has, not just "day")
## and a whole number for the zoom (default 2).
## Writes <folder>/stage_<id>.png: one row per look, five moments along each row. A critical
## lands (crit_at) between the third and the fourth, so a stage that reacts to one shows it.
const BEFORE := [0.2, 1.5, 3.0]  # seconds into the stage
const AFTER := [0.25, 1.2]       # seconds after the critical


func _main() -> void:
	var args := OS.get_cmdline_user_args()
	var folder: String = args[0]
	var ids: Array = Array(args[1].split(","))
	var with_looks := "looks" in args
	var zoom := 2
	for a: String in args.slice(2):
		if a.is_valid_int():
			zoom = int(a)
	fade = 0.0
	ui_layer.visible = false
	for f: Fighter in foes.values() + allies.values():
		f.visible = false
	enemy = foes["sword"]
	player = allies["hero"]
	for f: Fighter in [enemy, player]:
		f.visible = true
		f.position = Vector2(f.home_x, GROUND)
		f.facing = f.home_facing
		f.set_pose("ready")
	DirAccess.make_dir_recursive_absolute(folder)
	for id: String in ids:
		if not id in STAGE_MODES or id == "mix":
			print("UNKNOWN STAGE ", id)
			continue
		var rows: Array = []
		for l: String in (_looks_of(id) if with_looks else ["day"]):
			stage = id
			_set_look(l)
			t = 0.0
			crit_at = -100.0
			var row: Array = []
			var at := 0.0
			for s: float in BEFORE:
				await _wait_s(s - at)
				at = s
				row.append(await _shot())
			crit_at = t
			at = 0.0
			for s: float in AFTER:
				await _wait_s(s - at)
				at = s
				row.append(await _shot())
			rows.append(row)
		_sheet(rows, zoom, folder + "/stage_" + id + ".png")
		print("STAGE ", id)
	print("DONE ", args[1])
	get_tree().quit()


## Waits this many seconds of game time, a frame at a time.
func _wait_s(s: float) -> void:
	for i in maxi(1, roundi(s * 60.0)):
		await get_tree().process_frame


## The next frame as drawn.
func _shot() -> Image:
	await RenderingServer.frame_post_draw
	return get_viewport().get_texture().get_image()


## Lays the shots out, a row per look, each zoomed without smoothing, and saves the sheet.
func _sheet(rows: Array, zoom: int, path: String) -> void:
	var w := W * zoom
	var h := 224 * zoom
	var gap := 2
	var out := Image.create(rows[0].size() * (w + gap) - gap, rows.size() * (h + gap) - gap, false, Image.FORMAT_RGB8)
	out.fill(Color(1, 0, 1))
	for r in rows.size():
		for c in rows[r].size():
			var im: Image = rows[r][c]
			im.convert(Image.FORMAT_RGB8)
			im.resize(w, h, Image.INTERPOLATE_NEAREST)
			out.blit_rect(im, Rect2i(0, 0, w, h), Vector2i(c * (w + gap), r * (h + gap)))
	out.save_png(path)
