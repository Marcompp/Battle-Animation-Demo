extends "res://scripts/battle/select.gd"
## The title screen: where every mode starts, plus the fighter pool, the select screens, the records
## page and the settings. It is up at launch (unless the command line says otherwise) and Esc in a
## battle brings it back. `title_on` (base.gd) says whether it is up; `title_page` picks the records
## page instead of the menu. Everything here is named title_/_title_.

const TITLE_ROW_H := 9.0
const TITLE_VALUE_X := 140.0
const TITLE_SOON := ["robin", "bracket", "teams"]  # modes still to build (ROADMAP phases 5 and 6)
const TITLE_KOTH_SIZES := [5, 10, 20, 50, 0]  # King of the Hill fighter counts (0 = the whole pool)
const TITLE_STEPPED := ["bestof", "koth", "speed", "hp", "layout"]  # items Left/Right change
const TITLE_LABELS := {
	"resume": "RESUME", "free": "FREE BATTLE", "bestof": "BEST OF X", "koth": "KING OF THE HILL",
	"robin": "ROUND ROBIN", "bracket": "BRACKET", "teams": "TEAMS", "pool": "FIGHTER POOL",
	"select": "CHARACTER SELECT", "stages": "STAGE SELECT", "records": "RECORDS", "demo": "DEMO SCENES",
	"speed": "SPEED", "hp": "HP BAR", "layout": "LAYOUT", "seed": "SEED",
}
const TITLE_INFO := {
	"resume": "PICK UP THE SAVED MODE WHERE IT STOPPED",
	"free": "RANDOM BATTLES FROM THE POOL ONE AFTER ANOTHER",
	"bestof": "TWO FIGHTERS ON ONE STAGE FOR X ROUNDS",
	"koth": "WINNER STAYS AND STRIKES FIRST. NO ONE FIGHTS TWICE", "robin": "COMING SOON", "bracket": "COMING SOON", "teams": "COMING SOON",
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
var _title_table := "fights"  # the records page's table: "fights" or "matches"


## Open the title: build the menu (RESUME only with a save) and put the cursor on the first mode.
func _title_open() -> void:
	Engine.time_scale = 1.0
	_title_save = _mode_load()
	_title_rows = ["resume"] if not _title_save.is_empty() else []
	_title_rows += ["free", "bestof", "koth", "robin", "bracket", "teams", "",
		"pool", "select", "stages", "records", "demo", "", "speed", "hp", "layout", "seed"]
	_title_i = 0


func _title_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed:
		return
	if title_page == "records":
		_title_records_input(ev)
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
	if id in TITLE_SOON or id in ["speed", "hp", "layout", "seed"]:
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
		"resume", "free", "bestof", "koth":
			random_override = 1
			enemy_override = "mix"
			player_override = "mix"
			match_len = title_bo if id == "bestof" else 0
			if id == "koth":
				next_mode = {"kind": "koth", "size": title_koth}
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
		"robin", "bracket", "teams":
			return "SOON"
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
	L.draw_rect(Rect2(0, 0, W, 22), Color("#203a78").darkened(0.2))
	L.draw_rect(Rect2(0, 21, W, 1), Color("#80a8f0"))
	var head := "BATTLE ANIM DEMO"
	_text(L, head, Vector2(roundf((W - (head.length() * 8 - 2)) * 0.5), 6), 2, Color(1, 0.9, 0.4), true)
	var y := 28.0
	var pulse := 0.5 + 0.5 * sin(t * 10.0)
	for i in _title_rows.size():
		var id: String = _title_rows[i]
		if id == "":
			y += 5.0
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
	var info: String = TITLE_INFO.get(_title_rows[_title_i], "")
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
