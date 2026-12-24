extends "res://scripts/battle/select.gd"
## The title screen: where every mode starts, plus the fighter pool, the select screens, the records
## page and the settings. It is up at launch (unless the command line says otherwise) and Esc in a
## battle brings it back. `title_on` (base.gd) says whether it is up; `title_page` picks another page:
## "records", "archive" (finished tournaments) or "archive_view" (one of them). Named title_/_title_.

const TITLE_ROW_H := 9.0
const TITLE_VALUE_X := 140.0
const TITLE_SOON := ["teams"]  # modes still to build (ROADMAP phase 6)
const TITLE_KOTH_SIZES := [5, 10, 20, 50, 0]  # King of the Hill fighter counts (0 = the whole pool)
const TITLE_ROBIN_SIZES := [4, 6, 8, 10, 12, 16]
const TITLE_BRACKET_SIZES := [4, 8, 16, 32, 64, 128, 256, 0]  # 0 = the whole pool
const TITLE_SEEDINGS := ["random", "sim", "pool"]
const TITLE_STEPPED := ["bestof", "koth", "robin", "bracket", "tlen", "legs", "seeding", "stagerule", "speed", "hp", "layout"]  # items Left/Right change
const TITLE_MENU_TOP := 28.0
const TITLE_MENU_BOTTOM := 196.0  # the menu scrolls to keep the cursor between these
const TITLE_LABELS := {
	"resume": "RESUME", "free": "FREE BATTLE", "bestof": "BEST OF X", "koth": "KING OF THE HILL",
	"robin": "ROUND ROBIN", "bracket": "BRACKET", "teams": "TEAMS", "pool": "FIGHTER POOL",
	"select": "CHARACTER SELECT", "stages": "STAGE SELECT", "records": "RECORDS", "demo": "DEMO SCENES",
	"speed": "SPEED", "hp": "HP BAR", "layout": "LAYOUT", "seed": "SEED", "tlen": "TOURNEY FIGHTS",
	"legs": "ROBIN MEETINGS", "seeding": "BRACKET SEEDS", "stagerule": "MODE STAGES", "archive": "ARCHIVE",
	"import": "IMPORT",
}
const TITLE_INFO := {
	"resume": "PICK UP THE SAVED MODE WHERE IT STOPPED",
	"free": "RANDOM BATTLES FROM THE POOL ONE AFTER ANOTHER",
	"bestof": "TWO FIGHTERS ON ONE STAGE FOR X ROUNDS",
	"koth": "WINNER STAYS AND STRIKES FIRST. NO ONE FIGHTS TWICE", "robin": "EVERYONE MEETS EVERYONE. 3 FOR A WIN 1 FOR A DRAW",
	"bracket": "SINGLE ELIMINATION. BYES GO TO THE TOP SEEDS", "teams": "COMING SOON",
	"tlen": "EACH TOURNAMENT FIGHT: ONE BATTLE OR BEST OF X",
	"legs": "HOW MANY TIMES EACH ROBIN PAIRING MEETS",
	"seeding": "RANDOM - SIM WIN RATES - THE ORDER OF THE POOL",
	"stagerule": "STAGES FOR HILL AND TOURNEYS: AS CHOSEN OR A TAG",
	"archive": "FINISHED TOURNAMENTS: TABLES AND REPLAYS",
	"import": "A TOURNAMENT COPIED WITH X: FROM THE CLIPBOARD",
	"pool": "CHOOSE WHO RANDOM FIGHTERS ARE DRAWN FROM",
	"select": "PICK BOTH FIGHTERS BY HAND",
	"stages": "PICK THE STAGE AND ITS LOOK",
	"records": "WINS LOSSES AND DRAWS OF EVERY CLASS",
	"demo": "THE SCRIPTED SCENES: 1-9 PICK ONE IN BATTLE",
	"speed": "GAME SPEED. TAB CHANGES IT IN BATTLE TOO",
	"hp": "HP BAR STYLE. H CHANGES IT IN BATTLE TOO",
	"layout": "SHORTS IS THE TALL PHONE LAYOUT. L IN BATTLE",
	"seed": "TYPE A SEED TO REPLAY A BATTLE. DEL CLEARS IT",
}

var _title_rows: Array = []  # the menu's item ids in order ("" = a gap)
var _title_i := 0  # the cursor, an index into _title_rows
var _title_save: Dictionary = {}  # the saved mode RESUME would pick up ({} = none)
var _title_scroll := 0  # the records page's first row
var _title_table := "fights"  # the records page's table: "fights", "matches" or "koth"
var _title_menu_top := 0.0  # how far the menu is scrolled (pixels)
var _title_list: Array = []  # the archive page: [path, tournament] pairs, newest first
var _title_arc_i := 0  # the archive page's cursor
var _title_arc: Dictionary = {}  # the open tournament (archive_view)
var _title_arc_fights: Array = []  # its fights, as replays (_tourney_fights)
var _title_arc_tab := "table"  # archive_view: "table" (table or bracket) or "fights"
var _title_fight_i := 0  # archive_view: the fights list's cursor
var _title_note := ""  # a short message under the menu (export, import)
var _title_note_t := 0.0  # when (in t) it was set


## Open the title: build the menu (RESUME only with a save) and put the cursor on the first mode.
func _title_open() -> void:
	Engine.time_scale = 1.0
	_title_save = _mode_load()
	_title_rows = ["resume"] if not _title_save.is_empty() else []
	_title_rows += ["free", "bestof", "koth", "robin", "bracket", "teams", "",
		"tlen", "legs", "seeding", "stagerule", "",
		"pool", "select", "stages", "records", "archive", "import", "demo", "", "speed", "hp", "layout", "seed"]
	_title_i = 0
	if title_page == "archive":
		_title_open_archive()
	if title_page == "archive_view":
		_title_open_archive()
		if not archive_file.begins_with(ARCHIVE_DIR):
			# a file from elsewhere (--archive FILE): read it straight
			var got = JSON.parse_string(FileAccess.get_file_as_string(archive_file))
			if got is Dictionary and got.has("champ"):
				_title_list.push_front([archive_file, got])
		_title_view(archive_file)


func _title_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed:
		return
	if title_page == "records":
		_title_records_input(ev)
		return
	if title_page == "archive":
		_title_archive_input(ev)
		return
	if title_page == "archive_view":
		_title_view_input(ev)
		return
	var id: String = _title_rows[_title_i]
	match ev.keycode:
		KEY_UP:
			_title_move(-1)
		KEY_DOWN:
			_title_move(1)
		KEY_LEFT:
			_title_change(id, -1)
		KEY_RIGHT:
			_title_change(id, 1)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				_title_pick(id)
		KEY_BACKSPACE:
			if id == "seed" and title_seed != "":
				title_seed = title_seed.left(-1)
				sfx("click")
		KEY_X:
			if id == "resume" and not ev.echo:
				_title_export(_title_save)
		KEY_DELETE:
			if id == "seed" and title_seed != "":
				title_seed = ""
				sfx("click")
		_:
			if id == "seed" and ev.unicode >= 48 and ev.unicode <= 57 and title_seed.length() < 10:
				title_seed += String.chr(ev.unicode)
				if int(title_seed) > 4294967295:
					title_seed = title_seed.left(-1)  # seeds are 32-bit, like randi()
				sfx("click")


## Up/Down: the next item that way, past the gaps, wrapping round.
func _title_move(dir: int) -> void:
	var i := _title_i
	for n in _title_rows.size():
		i = posmod(i + dir, _title_rows.size())
		if _title_rows[i] != "":
			break
	_title_i = i
	sfx("click")


## Left/Right on an item with a value: step it, and keep it (SETTINGS_FILE).
func _title_change(id: String, dir: int) -> void:
	match id:
		"bestof":
			var lens := [3, 5, 7]
			title_bo = lens[posmod(lens.find(title_bo) + dir, lens.size())]
		"koth":
			title_koth = TITLE_KOTH_SIZES[posmod(TITLE_KOTH_SIZES.find(title_koth) + dir, TITLE_KOTH_SIZES.size())]
		"robin":
			title_robin = TITLE_ROBIN_SIZES[posmod(TITLE_ROBIN_SIZES.find(title_robin) + dir, TITLE_ROBIN_SIZES.size())]
		"bracket":
			title_bracket = TITLE_BRACKET_SIZES[posmod(TITLE_BRACKET_SIZES.find(title_bracket) + dir, TITLE_BRACKET_SIZES.size())]
		"tlen":
			var lens := [0, 3, 5, 7]
			tourney_len = lens[posmod(lens.find(tourney_len) + dir, lens.size())]
		"legs":
			robin_legs = 3 - robin_legs  # 1 or 2
		"seeding":
			bracket_seeding = TITLE_SEEDINGS[posmod(TITLE_SEEDINGS.find(bracket_seeding) + dir, TITLE_SEEDINGS.size())]
		"stagerule":
			var rules := ["", "random"] + _title_stage_tags()
			stage_rule = rules[posmod(rules.find(stage_rule) + dir, rules.size())]
		"speed":
			game_speed = posmod(game_speed + dir, SPEEDS.size())
		"hp":
			hp_style = posmod(hp_style + dir, HP_STYLES.size())
		"layout":
			shorts = not shorts
		_:
			return
	sfx("click")
	_save_settings()


## Enter: start a mode, or open a screen. Modes still to build just say so.
func _title_pick(id: String) -> void:
	if id in TITLE_SOON or id in ["speed", "hp", "layout", "seed", "tlen", "legs", "seeding", "stagerule"]:
		_title_change(id, 1)
		if id in TITLE_SOON:
			sfx("miss")
		return
	sfx("skill")
	_save_settings()
	match id:
		"records":
			title_page = "records"
			_title_scroll = 0
			return
		"archive":
			_title_open_archive()
			title_page = "archive"
			return
		"import":
			_title_import()
			return
		"resume", "free", "bestof", "koth", "robin", "bracket":
			random_override = 1
			enemy_override = "mix"
			player_override = "mix"
			match_len = title_bo if id == "bestof" else 0
			if id == "koth":
				next_mode = {"kind": "koth", "size": title_koth, "stages": _rule_stages()}
			elif id in ["robin", "bracket"]:
				next_mode = _tourney_mode(id, title_robin if id == "robin" else title_bracket)
			if id == "resume":
				next_mode = _title_save
				match_len = int(_title_save.get("len", 0))  # what follows the resumed match: more like it
			elif title_seed != "":
				battle_seed = int(title_seed)
				replay_seed = true
			start_with = ""
		"demo":
			random_override = 0
			match_len = 0
			start_with = SCENES[0]
		"pool":
			select_step = 3
			select_return = "title"
		"select":
			select_step = 1
			select_return = "title"
		"stages":
			stagesel_on = true
			select_return = "title"
	title_on = false
	get_tree().reload_current_scene()


## The records page: Up/Down and Page Up/Down scroll, Tab swaps battles and matches, Esc goes back.
func _title_records_input(ev: InputEventKey) -> void:
	var rows := _title_record_rows().size()
	match ev.keycode:
		KEY_UP:
			_title_scroll -= 1
		KEY_DOWN:
			_title_scroll += 1
		KEY_PAGEUP:
			_title_scroll -= 20
		KEY_PAGEDOWN:
			_title_scroll += 20
		KEY_TAB:
			_title_table = {"fights": "matches", "matches": "koth", "koth": "fights"}[_title_table]
			_title_scroll = 0
			sfx("click")
		KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				title_page = ""
				sfx("click")
	_title_scroll = clampi(_title_scroll, 0, maxi(0, rows - 20))


## The records table as rows [class id, wins, losses, draws, score %], best first (a draw counts
## as half a win; ties go to the class with more battles).
func _title_record_rows() -> Array:
	_load_records()
	var out: Array = []
	var tab: Dictionary = records.get(_title_table, {})
	if _title_table == "koth":
		# [class id, longest reign], longest first
		for id: String in tab:
			if id in CLASSES:
				out.append([id, int(tab[id])])
		out.sort_custom(func(a: Array, b: Array) -> bool: return a[1] > b[1] or (a[1] == b[1] and CLASSES.find(a[0]) < CLASSES.find(b[0])))
		return out
	for id: String in tab:
		if not id in CLASSES:
			continue
		var r: Array = tab[id]
		var n := int(r[0]) + int(r[1]) + int(r[2])
		if n > 0:
			out.append([id, int(r[0]), int(r[1]), int(r[2]), (int(r[0]) + int(r[2]) * 0.5) * 100.0 / n])
	out.sort_custom(func(a: Array, b: Array) -> bool:
		var na: int = a[1] + a[2] + a[3]
		var nb: int = b[1] + b[2] + b[3]
		return a[4] > b[4] or (a[4] == b[4] and na > nb))
	return out


## What an item shows right of its label, or "".
func _title_value(id: String) -> String:
	match id:
		"resume":
			return _mode_label(_title_save)
		"bestof":
			return str(title_bo)
		"koth":
			var n := _pool_ids().size() if title_koth == 0 else mini(title_koth, _pool_ids().size())
			return ("ALL %d" if title_koth == 0 else "%d") % n + " FIGHTERS"
		"robin":
			return "%d FIGHTERS" % mini(title_robin, _pool_ids().size())
		"bracket":
			var nb := _pool_ids().size() if title_bracket == 0 else mini(title_bracket, _pool_ids().size())
			return ("ALL %d" if title_bracket == 0 else "%d") % nb + " FIGHTERS"
		"teams":
			return "SOON"
		"tlen":
			return "ONE BATTLE" if tourney_len == 0 else "BEST OF %d" % tourney_len
		"legs":
			return "ONCE" if robin_legs == 1 else "TWICE"
		"seeding":
			return {"random": "RANDOM", "sim": "SIM WIN RATES", "pool": "POOL ORDER"}[bracket_seeding]
		"stagerule":
			return "AS CHOSEN" if stage_rule == "" else ("ANY STAGE" if stage_rule == "random" else "TAG " + stage_rule)
		"archive":
			return ""
		"pool":
			return "ALL" if fighter_pool.is_empty() else "%d FIGHTERS" % fighter_pool.size()
		"stages":
			return STAGE_NAMES.get(_stage_mode(), "")
		"speed":
			return ["NORMAL", "SLOW", "FAST"][game_speed]
		"hp":
			return "%d HP / %dPX" % HP_STYLES[hp_style]
		"layout":
			return "SHORTS" if shorts else "NORMAL"
		"seed":
			var blink := fmod(t, 1.0) < 0.6
			return (title_seed if title_seed != "" else "RANDOM") + ("_" if blink and _title_rows[_title_i] == "seed" else "")
	return ""


## The title's drawing on ui_layer: a header, the menu with the cursor, and a line about the item.
func _draw_title() -> void:
	var L := ui_layer
	L.draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.04, 0.09))
	if title_page == "records":
		_draw_title_records(L)
		return
	if title_page == "archive":
		_draw_title_archive(L)
		return
	if title_page == "archive_view":
		_draw_title_view(L)
		return
	L.draw_rect(Rect2(0, 0, W, 22), Color("#203a78").darkened(0.2))
	L.draw_rect(Rect2(0, 21, W, 1), Color("#80a8f0"))
	var head := "BATTLE ANIM DEMO"
	_text(L, head, Vector2(roundf((W - (head.length() * 8 - 2)) * 0.5), 6), 2, Color(1, 0.9, 0.4), true)
	# scroll so the cursor's row stays between TITLE_MENU_TOP and TITLE_MENU_BOTTOM
	var cy := 0.0
	for i in _title_i:
		cy += 5.0 if _title_rows[i] == "" else TITLE_ROW_H
	if cy - _title_menu_top < 0:
		_title_menu_top = cy
	elif cy - _title_menu_top > TITLE_MENU_BOTTOM - TITLE_MENU_TOP - TITLE_ROW_H:
		_title_menu_top = cy - (TITLE_MENU_BOTTOM - TITLE_MENU_TOP - TITLE_ROW_H)
	var y := TITLE_MENU_TOP - _title_menu_top
	var pulse := 0.5 + 0.5 * sin(t * 10.0)
	for i in _title_rows.size():
		var id: String = _title_rows[i]
		if id == "":
			y += 5.0
			continue
		if y < TITLE_MENU_TOP - 1 or y > TITLE_MENU_BOTTOM - TITLE_ROW_H + 1:
			y += TITLE_ROW_H
			continue
		var soon := id in TITLE_SOON
		var col := Color(0.45, 0.45, 0.55) if soon else Color(0.85, 0.9, 1.0)
		if id == "resume":
			col = Color(0.5, 1.0, 0.6)
		if i == _title_i:
			L.draw_rect(Rect2(8, y - 2, W - 16, TITLE_ROW_H), Color("#203a78"))
			L.draw_rect(Rect2(8, y - 2, W - 16, TITLE_ROW_H), Color("#80a8f0").lerp(Color.WHITE, 0.4 * pulse), false, 1.0)
			col = col.lerp(Color.WHITE, 0.5)
		_text(L, TITLE_LABELS[id], Vector2(14, y), 1, col)
		var v := _title_value(id)
		if v != "":
			var vx := TITLE_VALUE_X if id != "resume" else 60.0
			_text(L, v, Vector2(vx, y), 1, Color(1, 0.9, 0.4) if not soon else col)
			if i == _title_i and id in TITLE_STEPPED:
				_title_arrow(L, Vector2(vx - 6, y), -1)
				_title_arrow(L, Vector2(vx + v.length() * 4 + 2, y), 1)
		y += TITLE_ROW_H
	if _title_menu_top > 0:
		_title_arrow_v(L, Vector2(W - 10, TITLE_MENU_TOP - 4), -1)
	if y > TITLE_MENU_BOTTOM:
		_title_arrow_v(L, Vector2(W - 10, TITLE_MENU_BOTTOM - 3), 1)
	var info: String = TITLE_INFO.get(_title_rows[_title_i], "")
	if _title_note != "" and t - _title_note_t < 3.0:
		info = _title_note
	elif _title_rows[_title_i] == "resume":
		info = "PICK UP WHERE IT STOPPED.  X COPIES IT"
	_text(L, info, Vector2(roundf((W - (info.length() * 4 - 1)) * 0.5), H - 22), 1, Color(0.75, 0.8, 0.95))
	_text(L, "UP/DOWN CHOOSE  LEFT/RIGHT CHANGE  ENTER GO", Vector2(4, H - 9), 1, Color(0.45, 0.5, 0.65))


## A little 3x5 arrow at pos pointing left (dir -1) or right (1): Left/Right change this value.
## (The pixel font has no < or >.)
func _title_arrow(L: CanvasItem, pos: Vector2, dir: int) -> void:
	for i in 3:
		var x := pos.x + (i if dir > 0 else 2 - i)
		L.draw_rect(Rect2(x, pos.y + i, 1, 5 - 2 * i), Color.WHITE)


## The records page: rank, class, W L D and score, best first.
func _draw_title_records(L: CanvasItem) -> void:
	L.draw_rect(Rect2(0, 0, W, 13), Color("#203a78").darkened(0.2))
	L.draw_rect(Rect2(0, 12, W, 1), Color("#80a8f0"))
	_text(L, "RECORDS - " + {"fights": "BATTLES", "matches": "BEST OF X MATCHES", "koth": "LONGEST REIGNS"}[_title_table], Vector2(4, 4), 1, Color.WHITE)
	var rows := _title_record_rows()
	var count := "%d CLASSES" % rows.size()
	_text(L, count, Vector2(W - 4 - count.length() * 4, 4), 1, Color(0.75, 0.8, 0.95))
	var y := 18.0
	_text(L, "CLASS", Vector2(22, y), 1, Color(0.5, 0.55, 0.7))
	var heads := [["WINS IN A ROW", 190]] if _title_table == "koth" else [["W", 166], ["L", 186], ["D", 206], ["PCT", 226]]
	for c in heads:
		_text(L, c[0], Vector2(c[1], y), 1, Color(0.5, 0.55, 0.7))
	y += 10.0
	if rows.is_empty():
		_text(L, "NO RECORDS YET", Vector2(roundf((W - 55) * 0.5), 100), 1, Color(1, 0.9, 0.4))
	for n in range(_title_scroll, mini(rows.size(), _title_scroll + 20)):
		var r: Array = rows[n]
		var col := Color(0.85, 0.9, 1.0) if n % 2 == 0 else Color(0.7, 0.75, 0.9)
		_text(L, "%3d" % (n + 1), Vector2(4, y), 1, Color(0.5, 0.55, 0.7))
		var title: String = (foes[r[0]] as Fighter).class_title
		_text(L, title.left(34), Vector2(22, y), 1, col)
		if _title_table == "koth":
			_text(L, "%3d" % r[1], Vector2(226, y), 1, Color(1, 0.9, 0.4))
			y += 9.0
			continue
		for j in 3:
			_text(L, "%4d" % r[j + 1], Vector2(158 + j * 20, y), 1, col)
		_text(L, "%3d" % roundi(r[4]), Vector2(226, y), 1, Color(1, 0.9, 0.4))
		y += 9.0
	_text(L, "UP/DOWN SCROLL  TAB NEXT TABLE  ESC BACK", Vector2(4, H - 9), 1, Color(0.45, 0.5, 0.65))



## A little 5x3 arrow at pos pointing up (dir -1) or down (1): the menu goes on that way.
func _title_arrow_v(L: CanvasItem, pos: Vector2, dir: int) -> void:
	for i in 3:
		var y := pos.y + (i if dir > 0 else 2 - i)
		L.draw_rect(Rect2(pos.x + i, y, 5 - 2 * i, 1), Color(0.6, 0.65, 0.8))


## A short message in the title's info line for 3 seconds.
func _title_say(s: String) -> void:
	_title_note = s
	_title_note_t = t


## A new tournament's settings, from the title's: "robin" or "bracket", n fighters.
func _tourney_mode(kind: String, n: int) -> Dictionary:
	var m := {"kind": kind, "size": n, "len": tourney_len, "stages": _rule_stages()}
	if kind == "robin":
		m["legs"] = robin_legs
	else:
		m["seeding"] = bracket_seeding
	return m


## The stages stage_rule allows, for a new mode: [] (as chosen: the stage select's pick), every
## stage ("random"), or those with the tag (by the stage select's tags, implied ones included).
func _rule_stages() -> Array:
	if stage_rule == "":
		return []
	var out: Array = []
	for id: String in STAGE_MODES:
		if id != "mix" and (stage_rule == "random" or stage_rule in _ss_tags_of(id)):
			out.append(id)
	return out


## Every stage tag in use, A to Z, for MODE STAGES.
func _title_stage_tags() -> Array:
	var tags := {}
	for id: String in STAGE_MODES:
		if id != "mix":
			for tag: String in _ss_tags_of(id):
				tags[tag] = true
	var out := tags.keys()
	out.sort()
	return out


## Copy a tournament (finished or not) to the clipboard as JSON, and keep a file of it in user://exports.
func _title_export(mode: Dictionary) -> void:
	if mode.is_empty():
		return
	var text := JSON.stringify(mode)
	DisplayServer.clipboard_set(text)
	DirAccess.make_dir_recursive_absolute("user://exports")
	var path := "user://exports/%d_%s.json" % [int(Time.get_unix_time_from_system()), mode["kind"]]
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(text)
	sfx("coin")
	_title_say("COPIED. ALSO SAVED IN USER://EXPORTS")


## IMPORT: a tournament from the clipboard. A finished one goes in the archive, an unfinished one
## becomes the saved mode (RESUME). One from other rules, or naming classes that are gone, is refused.
func _title_import() -> void:
	var got = JSON.parse_string(DisplayServer.clipboard_get())
	if not got is Dictionary or not got.get("kind", "") in ["bestof", "koth", "robin", "bracket"]:
		sfx("miss")
		_title_say("NO TOURNAMENT IN THE CLIPBOARD")
		return
	if int(got.get("rules", 0)) != RULES_VERSION:
		sfx("miss")
		_title_say("MADE UNDER OTHER RULES: SEEDS WOULD NOT REPLAY")
		return
	for id in got.get("fighters", []) + got.get("order", []):
		if not id in CLASSES:
			sfx("miss")
			_title_say("IT NAMES A CLASS THAT IS GONE")
			return
	if bool(got.get("over", false)):
		_archive_mode(got)
		_title_say("ADDED TO THE ARCHIVE")
	else:
		_mode_save(got)
		_title_open()
		_title_say("READY TO RESUME")
	sfx("coin")


## The archive page's list: every finished tournament in ARCHIVE_DIR, newest first.
func _title_open_archive() -> void:
	_title_list.clear()
	var dir := ARCHIVE_DIR + ("_headless" if DisplayServer.get_name() == "headless" else "")
	var names := DirAccess.get_files_at(dir) if DirAccess.dir_exists_absolute(dir) else PackedStringArray()
	var files := Array(names)
	files.sort()
	files.reverse()
	for n: String in files:
		if not n.ends_with(".json"):
			continue
		var got = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + n))
		if got is Dictionary and got.has("champ") and got.get("champ", "") in CLASSES:
			_title_list.append([dir + "/" + n, got])
	_title_arc_i = clampi(_title_arc_i, 0, maxi(0, _title_list.size() - 1))


## Open one archived tournament (archive_view).
func _title_view(path: String) -> void:
	for pair: Array in _title_list:
		if pair[0] == path:
			_title_arc = pair[1]
	if _title_arc.is_empty():
		title_page = "archive"
		return
	archive_file = path
	_title_arc_fights = _tourney_fights(_title_arc)
	_title_fight_i = clampi(_title_fight_i, 0, maxi(0, _title_arc_fights.size() - 1))
	bracket_col = 0
	bracket_top = 0
	if _title_arc["kind"] == "bracket":
		# start on the last five rounds, so the champion shows (Left zooms out to earlier ones)
		var cols := 1
		var n: int = _title_arc["slots"]
		while n > 1:
			n /= 2
			cols += 1
		bracket_col = maxi(0, cols - 5)
	title_page = "archive_view"


func _title_archive_input(ev: InputEventKey) -> void:
	match ev.keycode:
		KEY_UP:
			_title_arc_i = maxi(0, _title_arc_i - 1)
		KEY_DOWN:
			_title_arc_i = mini(_title_list.size() - 1, _title_arc_i + 1)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo and not _title_list.is_empty():
				sfx("skill")
				_title_arc_tab = "table"
				_title_view(_title_list[_title_arc_i][0])
		KEY_ESCAPE:
			if not ev.echo:
				title_page = ""
				sfx("click")


## archive_view: Tab swaps the table (or bracket) and the fights list; on the list Enter replays the
## fight; on a bracket the arrows pan and zoom; X copies the tournament; Esc goes back.
func _title_view_input(ev: InputEventKey) -> void:
	var k := ev.keycode
	if k == KEY_ESCAPE and not ev.echo:
		title_page = "archive"
		sfx("click")
	elif k == KEY_TAB:
		_title_arc_tab = "fights" if _title_arc_tab == "table" else "table"
		sfx("click")
	elif k == KEY_X and not ev.echo:
		_title_export(_title_arc)
	elif _title_arc_tab == "fights":
		if k == KEY_UP:
			_title_fight_i = maxi(0, _title_fight_i - 1)
		elif k == KEY_DOWN:
			_title_fight_i = mini(_title_arc_fights.size() - 1, _title_fight_i + 1)
		elif k == KEY_PAGEUP:
			_title_fight_i = maxi(0, _title_fight_i - 18)
		elif k == KEY_PAGEDOWN:
			_title_fight_i = mini(_title_arc_fights.size() - 1, _title_fight_i + 18)
		elif (k == KEY_ENTER or k == KEY_KP_ENTER) and not ev.echo and not _title_arc_fights.is_empty():
			sfx("skill")
			next_mode = _title_arc_fights[_title_fight_i].duplicate()
			next_mode["back"] = archive_file
			random_override = 1
			title_on = false
			get_tree().reload_current_scene()
	elif _title_arc["kind"] == "bracket":
		_bracket_pan(_title_arc, k)


func _draw_title_archive(L: CanvasItem) -> void:
	L.draw_rect(Rect2(0, 0, W, 13), Color("#203a78").darkened(0.2))
	L.draw_rect(Rect2(0, 12, W, 1), Color("#80a8f0"))
	_text(L, "ARCHIVE - FINISHED TOURNAMENTS", Vector2(4, 4), 1, Color.WHITE)
	if _title_list.is_empty():
		_text(L, "NONE YET", Vector2(roundf((W - 31) * 0.5), 100), 1, Color(1, 0.9, 0.4))
	var first := clampi(_title_arc_i - 10, 0, maxi(0, _title_list.size() - 21))
	var y := 18.0
	for i in range(first, mini(_title_list.size(), first + 21)):
		var m: Dictionary = _title_list[i][1]
		if i == _title_arc_i:
			L.draw_rect(Rect2(2, y - 2, W - 4, 9), Color("#203a78"))
		var what := ("ROBIN %d" if m["kind"] == "robin" else "BRACKET %d") % (m["fighters"] as Array).size()
		var when := String(m.get("ended", "")).replace("T", " ").left(16).replace("-", "/")
		_text(L, when, Vector2(4, y), 1, Color(0.5, 0.55, 0.7))
		_text(L, what, Vector2(72, y), 1, Color(0.85, 0.9, 1.0))
		_text(L, (foes[m["champ"]] as Fighter).class_title.left(26), Vector2(148, y), 1, Color(1, 0.9, 0.4))
		y += 9.0
	_text(L, "UP/DOWN CHOOSE  ENTER OPEN  ESC BACK", Vector2(4, H - 9), 1, Color(0.45, 0.5, 0.65))


## One archived tournament: its table or bracket, or the list of its fights to replay.
func _draw_title_view(L: CanvasItem) -> void:
	var m := _title_arc
	if _title_arc_tab == "table":
		if m["kind"] == "robin":
			_draw_robin_table(L, m)
		else:
			_draw_bracket(L, m)
		var help := "TAB FIGHTS  X COPY  ESC BACK" + ("  ARROWS PAN AND ZOOM" if m["kind"] == "bracket" else "")
		L.draw_rect(Rect2(0, H - 11, W, 11), Color(0.04, 0.04, 0.09))
		_text(L, help, Vector2(4, H - 9), 1, Color(0.45, 0.5, 0.65))
		return
	L.draw_rect(Rect2(0, 0, W, 13), Color("#203a78").darkened(0.2))
	L.draw_rect(Rect2(0, 12, W, 1), Color("#80a8f0"))
	_text(L, "FIGHTS - ENTER REPLAYS ONE FROM ITS SEED", Vector2(4, 4), 1, Color.WHITE)
	var first := clampi(_title_fight_i - 9, 0, maxi(0, _title_arc_fights.size() - 20))
	var y := 18.0
	for i in range(first, mini(_title_arc_fights.size(), first + 20)):
		var f: Dictionary = _title_arc_fights[i]
		if i == _title_fight_i:
			L.draw_rect(Rect2(2, y - 2, W - 4, 9), Color("#203a78"))
		var pa: String = (foes[f["p"]] as Fighter).class_title
		var ea: String = (foes[f["e"]] as Fighter).class_title
		_text(L, String(f["label"]).left(13), Vector2(4, y), 1, Color(0.5, 0.55, 0.7))
		_text(L, pa.left(20), Vector2(60, y), 1, Color("#a0c0ff") if f["r"] == "p" else Color(0.6, 0.62, 0.7))
		_text(L, ea.left(20), Vector2(152, y), 1, Color("#ff9090") if f["r"] == "e" else Color(0.6, 0.62, 0.7))
		y += 9.0
	_text(L, "WINNER IN COLOUR.  TAB TABLE  ESC BACK", Vector2(4, H - 9), 1, Color(0.45, 0.5, 0.65))
