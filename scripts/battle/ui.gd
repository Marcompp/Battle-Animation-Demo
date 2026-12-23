extends "res://scripts/battle/scenes.gd"
## The HUD: name/HP windows, skill rows, banners and captions on ui_layer.



func _draw_ui() -> void:
	var L := ui_layer
	# caption + key help (T hides them)
	if not header_hidden:
		L.draw_rect(Rect2(0, 0, W, 20), Color(0, 0, 0.1, 0.45))
		_text(L, caption, Vector2(4, 3), 1, Color(1, 0.95, 0.7))
		var st: String = "B:" + ("MIX " if _stage_mode() == "mix" else "") + STAGE_NAMES[stage]
		var lk := " V:" + look.to_upper()
		if STAGE_LOOKS.has(stage) and caption.length() + st.length() + lk.length() <= 61:
			st += lk  # (left out when a long caption needs the room)
		_text(L, st, Vector2(W - 3 - st.length() * 4, 3), 1, Color(0.75, 0.8, 0.95))
		_text(L, "1-9 SCENE 0 RAND E FOE:" + _enemy_mode().to_upper() + " P YOU:" + _player_mode().to_upper()
			+ " R REDO TAB " + SPEED_NAMES[game_speed], Vector2(4, 12), 1, Color(0.75, 0.8, 0.95))
	# stat windows
	_window(L, enemy, Rect2(2, PANEL_Y + 2, 124, 52), Color("#702030"), Color("#e07070"))
	_window(L, player, Rect2(130, PANEL_Y + 2, 124, 52), Color("#203a78"), Color("#80a8f0"))
	if match_on:
		_draw_match_score(L)
	if skipping > 0:
		# a skipped battle is hidden until its final blow
		L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.03, 0.03, 0.07))
		var said := "SKIPPING MATCH" if skipping == 2 else "SKIPPING"
		_text(L, said, Vector2(roundf((W - (said.length() * 8 - 2)) * 0.5), 100), 2, Color(1, 0.9, 0.4), true)
		return
	if banner_t > 0.0 and fmod(banner_t, 0.25) > 0.06:
		var lines := banner.split("\n")
		for i in lines.size():
			var bw := lines[i].length() * 8 - 2
			_text(L, lines[i], Vector2(roundf((W - bw) * 0.5), 60 + i * 14), 2, Color(1, 0.9, 0.4), true)
	if fade > 0.0:
		L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0, 0, 0, fade))


## Best of X: each side's round score just above its card, at the outer corner. One pip per
## round that side has not lost, in the order they were played: gold for a win, silver for a
## draw (both sides get one). Empty slots follow for the wins still needed.
func _draw_match_score(L: CanvasItem) -> void:
	var need := match_len / 2 + 1
	var y := PANEL_Y - 7.0
	var dark := Color(0.05, 0.03, 0.1)
	for side in 2:
		var foe_side := side == 0  # the foe's score is over the left card, the player's over the right
		var mine := "e" if foe_side else "p"
		var pips: Array = []
		for r: String in match_log:
			if r == mine or r == "d":
				pips.append(r)
		for i in maxi(0, need - (match_e_wins if foe_side else match_p_wins)):
			pips.append("")
		var dir := 1.0 if foe_side else -1.0
		var x := 3.0 if foe_side else W - 3.0 - 6.0
		for i in mini(pips.size(), 14):
			var r := Rect2(x + dir * i * 8.0, y, 6, 6)
			L.draw_rect(r.grow(1), dark)
			var col := Color(0.18, 0.15, 0.28)
			var shine := Color(0, 0, 0, 0)
			if pips[i] == mine:
				col = Color(1.0, 0.85, 0.3)
				shine = Color(1.0, 0.97, 0.7)
			elif pips[i] == "d":
				col = Color(0.7, 0.73, 0.8)
				shine = Color(0.95, 0.97, 1.0)
			L.draw_rect(r, col)
			if shine.a > 0.0:
				L.draw_rect(Rect2(r.position, Vector2(6, 2)), shine)


func _window(L: CanvasItem, f: Fighter, r: Rect2, fill: Color, edge: Color) -> void:
	L.draw_rect(r, fill.darkened(0.35))
	L.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), fill)
	var e := edge
	if active == f:
		e = e.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12.0))
	L.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
	L.draw_rect(r.grow(-1), e, false, 1.0)
	var x := r.position.x + 6
	var y := r.position.y + 5
	_text(L, f.display_name, Vector2(x, y), 1, Color.WHITE)
	_draw_skills(L, f, r, x, y)
	_text(L, f.weapon, Vector2(x, y + 8), 1, Color(0.8, 0.8, 0.9))
	# HP bars: a fixed width per HP, `per` HP to a bar. The bottom bar holds
	# the first `per`, bars above hold the rest; damage drains the top first.
	# The stack is centred vertically on the HP row.
	var per: int = HP_STYLES[hp_style][0]
	var px: int = HP_STYLES[hp_style][1]
	var bx := x + 36
	if per * px > 76:
		# too long to fit beside the "HP" label: drop it and slide everything left
		bx = x + 18
		_text(L, "%2d" % f.shown_hp, Vector2(x, y + 19), 2, Color.WHITE, true)
	else:
		_text(L, "HP", Vector2(x, y + 22), 1, Color(1, 0.9, 0.5))
		_text(L, "%2d" % f.shown_hp, Vector2(x + 10, y + 19), 2, Color.WHITE, true)
	var ratio := float(f.shown_hp) / f.max_hp
	var bc := Color("#58e070") if ratio > 0.5 else (Color("#f0d040") if ratio > 0.25 else Color("#f05040"))
	var n := maxi(1, ceili(float(f.max_hp) / per))
	var bh := 6 if n <= 2 else 4
	var total := n * bh + (n - 1)
	var top := roundf(y + 24 - total * 0.5)
	for row in n:
		var i := n - 1 - row  # 0 = bottom bar
		var cap := mini(per, f.max_hp - per * i)
		var bar := Rect2(bx, top + row * (bh + 1), cap * px, bh)
		L.draw_rect(bar.grow(1), Color(0.05, 0.03, 0.1))
	for row in n:
		var i := n - 1 - row
		var cap := mini(per, f.max_hp - per * i)
		var bar := Rect2(bx, top + row * (bh + 1), cap * px, bh)
		L.draw_rect(bar, Color(0.25, 0.1, 0.1))
		var filled := clampf(float(f.shown_hp) - per * i, 0.0, cap)
		if filled > 0.0:
			L.draw_rect(Rect2(bar.position, Vector2(filled * px, bh)), bc)
			L.draw_rect(Rect2(bar.position, Vector2(filled * px, 2)), bc.lightened(0.4))
		for nx in range(px, int(bar.size.x), px):
			L.draw_rect(Rect2(bar.position.x + nx, bar.position.y, 1, bh), Color(0, 0, 0, 0.25))
	# DMG is what a plain hit does to the current foe, after their DEF.
	# Hex / Disarm / Dull halve HIT / DMG / CRT: the number turns red, flashing white as it drops.
	# Focus / Spite / Hype raise HIT / DMG / CRT: the same, in green
	var foe: Fighter = player if f == enemy else enemy
	var plain_col := Color(0.85, 0.9, 1.0)
	_text(L, "HIT%3d" % _hit_chance(f, foe), Vector2(x, y + 36), 1, _status_col(f.hexed, f.focused, f.hex_t, plain_col))
	_text(L, "DMG%3d" % _status_dmg(f, _hit_dmg(f, foe)), Vector2(x + 28, y + 36), 1, _status_col(f.disarmed, f.spited, f.disarm_t, plain_col))
	_text(L, "CRT%3d" % _crt(f), Vector2(x + 56, y + 36), 1, _status_col(f.dulled, f.hyped, f.hype_t, plain_col))


const DEBUFF_COL := Color(1.0, 0.35, 0.3)
const BUFF_COL := Color(0.45, 1.0, 0.5)

## A HUD stat's colour: red while lowered, green while raised, and flickering
## white while it has just changed.
func _status_col(down: bool, up: bool, pulse: float, plain: Color) -> Color:
	if not down and not up:
		return plain if pulse <= 0.0 or fmod(pulse, 0.2) <= 0.1 else Color.WHITE
	# flicker white while the pulse runs, then settle on red (or green)
	if pulse > 0.0 and fmod(pulse, 0.2) > 0.1:
		return Color.WHITE
	return DEBUFF_COL if down else BUFF_COL


# Skill list, right-aligned. Up to 3 skills go on the name row; the 4th and
# later go on the weapon row below. Grayed-out skills keep their place, dimmed;
# %-chance skills turn green after a Surge. A top-row skill also moves down if the
# row would run into the name. Each label flashes while its skill procs.
const SKILLS_TOP_ROW := 3

func _draw_skills(L: CanvasItem, f: Fighter, r: Rect2, x: float, y: float) -> void:
	var keys: Array = f.skills.keys() if f.skill_row.is_empty() else f.skill_row
	var top: Array = keys.slice(0, SKILLS_TOP_ROW)
	var bottom: Array = keys.slice(SKILLS_TOP_ROW)
	# wrap: the top row must leave a 4px gap after the name
	var room := r.end.x - 5 - (x + f.display_name.length() * 4 + 4)
	while top.size() > 1 and _skill_row_width(top) > room:
		bottom.push_front(top.pop_back())
	_draw_skill_row(L, f, top, r.end.x - 5, y)
	_draw_skill_row(L, f, bottom, r.end.x - 5, y + 8)


func _skill_row_width(keys: Array) -> int:
	var w := 0
	for k in keys:
		w += String(k).length() * 4 + 4
	return w - 4 if w > 0 else 0


func _draw_skill_row(L: CanvasItem, f: Fighter, keys: Array, right: float, y: float) -> void:
	var sx := right
	for i in range(keys.size() - 1, -1, -1):
		var k: String = keys[i]
		var label := k.to_upper()
		sx -= label.length() * 4
		var sc := Color(0.75, 0.8, 0.95)
		if not f.skills.has(k):
			sc = Color(0.4, 0.4, 0.45)  # grayed out: Sealed, or a spent Revive
		elif f.surged and int(f.skills[k]) > 0:
			sc = BUFF_COL
		if f.proc_t > 0.0 and f.proc_name == k:
			sc = SKILL_COLORS[k] if fmod(f.proc_t, 0.2) > 0.07 else Color.WHITE
		_text(L, label, Vector2(sx, y), 1, sc)
		sx -= 4
