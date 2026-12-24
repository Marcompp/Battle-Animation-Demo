extends "res://scripts/battle/scenes.gd"
## The HUD: name/HP windows, skill rows, banners and captions on ui_layer.

## One line per skill, shown in the panel (at most 31 characters, font glyphs only).
## Every key of SKILL_COLORS needs one; _check_lists() stops debug runs if not.
const SKILL_INFO := {
	"again": "SOMETIMES STRIKES TWICE", "astra": "5 STRIKES IN A ROW",
	"luna": "BLOW IGNORES FOE DEF", "sol": "BLOW HEALS YOU BY ITS DAMAGE",
	"aegis": "SOMETIMES BLOCKS A BLOW", "wrath": "HALF HP: EVERY HIT CRITS",
	"grudge": "ADDS HALF YOUR MISSING HP", "parry": "SOMETIMES HALVES A BLOW",
	"miracle": "A KILLING BLOW LEAVES 1 HP", "silencer": "THE BLOW IS SIMPLY FATAL",
	"ignis": "ADDS YOUR DEF TO DAMAGE", "leech": "HEALS 1/4 OF DAMAGE DEALT",
	"bane": "LEAVES THE FOE ON 1 HP", "triforce": "3 STRIKES IN A ROW",
	"resolve": "HALF HP: DODGE 2X FOE'S MISS", "cancel": "FOE LOSES THEIR NEXT TURN",
	"ward": "HALVES MAGIC DAMAGE", "phase": "PHYSICAL BLOWS DO 1/3 LESS",
	"sever": "BLOW TAKES HALF FOE MAX HP", "deadeye": "MISSES CAN STILL CONNECT",
	"grace": "FULL HP: DODGE 2X FOE'S MISS", "meteor": "BLOW DOES 1.5X DAMAGE",
	"eclipse": "LUNA PLUS THE FOE'S DEF", "counter": "HURT: THE SAME DAMAGE BACK",
	"lock-in": "HALF HP: 30 MORE HIT", "endure": "FULL HP: SURVIVES ON 1 HP",
	"favor": "HALF HP: SKILLS ROLL DOUBLE", "luck": "FOUR SMALL LUCKY ROLLS",
	"sidestep": "SOMETIMES DODGES A BLOW", "veteran": "HALVES CRITS AGAINST YOU",
	"perfection": "FULL HP: 30 MORE HIT", "all-out": "FULL HP: EVERY HIT CRITS",
	"echo": "AFTERSHOCK OF 1/4 DAMAGE", "topple": "ADDS THE GAP IN MAX HP",
	"bravado": "FULL HP: SKILLS ROLL DOUBLE", "regen": "HURT: MAY HEAL TO FULL",
	"bloodthirst": "FOE AT HALF: EVERY HIT CRITS", "headshot": "A SURE CRIT NO DODGE STOPS",
	"pursuit": "FOE AT HALF: 30 MORE HIT", "grit": "HALF HP: BLOWS DO HALF",
	"desperado": "HALF HP: BLOWS DO 1.5X", "aether": "2 STRIKES: SOL THEN LUNA",
	"rally": "HURT: HEALS 1/4 OF IT", "momentum": "2 EXTRA DAMAGE PER BLOW HIT",
	"petrify": "TURNS THE FOE TO STONE", "terra": "ADDS HALF YOUR CURRENT HP",
	"reversal": "ADDS THE FOE'S OWN DMG", "absorb": "BLOCKS A BLOW AND HEALS",
	"reflect": "BLOCKS AND SENDS IT BACK", "vantage": "YOU STRIKE FIRST",
	"disarm": "FOE'S DAMAGE HALVED FOR GOOD", "hex": "FOE'S HIT CHANCE HALVED",
	"dread": "FULL HP: BLOWS DO HALF", "impact": "FULL HP: BLOWS DO 1.5X",
	"poise": "ONLY ATTACKS CAN HURT YOU", "equality": "HURT: HP EVENED WITH FOE",
	"karma": "ADDS ALL YOUR MISSING HP", "nox": "ADDS YOUR CRT TO DAMAGE",
	"freeze": "MAY FREEZE THE FOE SOLID", "thorn": "HURT: 1/4 OF IT GOES BACK",
	"sap": "TAKES 1/4 OF THE FOE'S HP", "riposte": "A PARRY THAT SENDS HALF BACK",
	"spite": "YOUR BLOWS DO DOUBLE", "focus": "YOUR HIT CHANCE DOUBLES",
	"hype": "YOUR CRT BECOMES 100", "crush": "FOE AT HALF: BLOWS DO 1.5X",
	"finisher": "FOE AT HALF: SKILLS DOUBLE", "shock": "FOE FULL HP: EVERY HIT CRITS",
	"assay": "FOE FULL HP: 30 MORE HIT", "rattle": "FOE FULL HP: BLOWS DO 1.5X",
	"awe": "FOE FULL HP: SKILLS DOUBLE", "mimic": "TAKES THE FOE'S SHAPE",
	"pendulum": "EVERY 2ND BLOW DOES 1.5X", "zen": "FOE FULL HP: BLOWS DO HALF",
	"alert": "FOE FULL HP: DODGE 2X MISS", "predator": "FOE AT HALF: DODGE 2X MISS",
	"dominate": "FOE AT HALF: BLOWS DO HALF", "revive": "BACK AT 1/4 HP, ONCE",
	"seal": "GRAYS OUT THE FOE'S SKILLS", "surge": "SKILLS ROLL AT TRIPLE CHANCE",
	"deathmatch": "BOTH FIGHTERS GET SPITE", "encore": "A BLOW MAY LAND TWICE",
	"hurrah": "ONE LAST ATTACK WHEN SLAIN", "roulette": "A 0-9 NUMBER DECIDES THE BLOW",
	"abscond": "CORNERED: FLEES FOR A DRAW", "detonate": "CORNERED: 2X BLAST AND FALLS",
	"chaos": "RANDOM BUFFS AND DEBUFFS", "dull": "FOE CAN NO LONGER CRIT",
	"omen": "TAKES 1/8 OF FOE'S MAX HP", "blight": "BOTH LOSE 1/8 MAX HP AT START",
	"mirror": "FOE'S SKILL EFFECTS GO BACK", "emulate": "USES THE FOE'S SKILLS TOO",
}


func _draw_ui() -> void:
	var L := ui_layer
	if shorts:
		_draw_shorts_ui(L)
		return
	# caption + key help (T hides them)
	if not header_hidden:
		L.draw_rect(Rect2(0, 0, W, 20), Color(0, 0, 0.1, 0.45))
		_text(L, caption, Vector2(4, 3), 1, Color(1, 0.95, 0.7))
		var st: String = "B:" + ("MIX " if _stage_mode() == "mix" else "") + STAGE_NAMES[stage]
		var lk := " V:" + ("MIX " if _look_rolls() else "") + look.to_upper()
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
	if run_mode.get("kind", "") == "koth":
		_draw_reign(L, PANEL_Y - 8.0)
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
	if not standings.is_empty():
		_draw_standings(L, 0.0)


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
	_draw_hp_stats(L, f, x, y)


## A card's HP number and bars (centred on row y + 24) and its HIT / DMG / CRT row (at y + 36).
func _draw_hp_stats(L: CanvasItem, f: Fighter, x: float, y: float) -> void:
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
		_text(L, label, Vector2(sx, y), 1, _skill_col(f, k, Color(0.75, 0.8, 0.95)))
		sx -= 4


## A skill label's colour: plain, gray once Sealed or spent, green after a Surge (for %-chance
## skills), and flashing in its SKILL_COLORS colour while it procs. Emulate flashes for a borrowed skill.
func _skill_col(f: Fighter, k: String, plain: Color) -> Color:
	var sc := plain
	if not f.skills.has(k):
		sc = Color(0.4, 0.4, 0.45)  # grayed out: Sealed, or a spent Revive
	elif f.surged and int(f.skills[k]) > 0:
		sc = BUFF_COL
	var borrowed: bool = k == "emulate" and not f.skills.has(f.proc_name) and not f.grayed.has(f.proc_name)
	if f.proc_t > 0.0 and (f.proc_name == k or borrowed):
		sc = SKILL_COLORS[k] if fmod(f.proc_t, 0.2) > 0.07 else Color.WHITE
	return sc


## Shorts layout (L): the tall 256x455 frame. ui_layer moves with the fight, so y = 0 is the
## fight's top edge: the match info sits above it (from -SHORTS_TOP), and the two fighter cards
## and every skill's one-line description below it (from PANEL_Y, where the usual cards go).
func _draw_shorts_ui(L: CanvasItem) -> void:
	var bottom := SHORTS_H - SHORTS_TOP
	var bg := Color(0.04, 0.04, 0.09)
	L.draw_rect(Rect2(-8, -SHORTS_TOP - 8, W + 16, SHORTS_TOP + 8), bg)
	# the stages are drawn for the usual cards, which cover them from PANEL_Y down
	L.draw_rect(Rect2(-8, PANEL_Y, W + 16, bottom - PANEL_Y + 8), bg)
	L.draw_rect(Rect2(0, -1, W, 1), Color(0.3, 0.3, 0.45))
	L.draw_rect(Rect2(0, PANEL_Y, W, 1), Color(0.3, 0.3, 0.45))
	if not header_hidden:
		_draw_shorts_header(L)
	var cy := PANEL_Y + 3.0
	_shorts_card(L, enemy, Rect2(2, cy, 124, 56), Color("#702030"), Color("#e07070"))
	_shorts_card(L, player, Rect2(130, cy, 124, 56), Color("#203a78"), Color("#80a8f0"))
	_draw_shorts_skills(L, cy + 60, bottom - 2)
	if skipping > 0:
		L.draw_rect(Rect2(-8, -SHORTS_TOP - 8, W + 16, SHORTS_H + 16), Color(0.03, 0.03, 0.07))
		var said := "SKIPPING MATCH" if skipping == 2 else "SKIPPING"
		_text(L, said, Vector2(roundf((W - (said.length() * 8 - 2)) * 0.5), 100), 2, Color(1, 0.9, 0.4), true)
		return
	if banner_t > 0.0 and fmod(banner_t, 0.25) > 0.06:
		var lines := banner.split("\n")
		# bigger than the cards' names (3x), unless a line would not fit the width
		for i in lines.size():
			var sc := 3 if lines[i].length() * 12 - 3 <= W - 2.0 * BANNER_PAD else 2
			var bw := lines[i].length() * 4 * sc - sc
			_text(L, lines[i], Vector2(roundf((W - bw) * 0.5), 54 + i * 20), sc, Color(1, 0.9, 0.4), true)
	if fade > 0.0:
		L.draw_rect(Rect2(-8, -SHORTS_TOP - 8, W + 16, SHORTS_H + 16), Color(0, 0, 0, fade))
	if not standings.is_empty():
		_draw_standings(L, 0.0)


## Shorts header: the stage, the round (Best of X) and the two classes, foe on the left as in the fight.
func _draw_shorts_header(L: CanvasItem) -> void:
	var top := -SHORTS_TOP
	var st: String = STAGE_NAMES[stage]
	_text(L, st, Vector2(roundf((W - (st.length() * 4 - 1)) * 0.5), top + 6), 1, Color(0.6, 0.65, 0.8))
	if run_mode.get("kind", "") in ["robin", "bracket"]:
		var cap := _tourney_caption(run_mode)
		var head := "ROUND ROBIN" if run_mode["kind"] == "robin" else "BRACKET"
		var sub := cap.substr(cap.find(" - ") + 3)
		_text(L, head, Vector2(roundf((W - (head.length() * 8 - 2)) * 0.5), top + 16), 2, Color(1, 0.9, 0.4), true)
		_text(L, sub, Vector2(roundf((W - (sub.length() * 4 - 1)) * 0.5), top + 30), 1, Color(0.75, 0.8, 0.95))
	if run_mode.get("kind", "") == "koth":
		var kh := "KING OF THE HILL"
		_text(L, kh, Vector2(roundf((W - (kh.length() * 8 - 2)) * 0.5), top + 16), 2, Color(1, 0.9, 0.4), true)
		var fn := "FIGHT %d/%d" % [mini(int(run_mode["done"]) + 1, int(run_mode["fights"])), int(run_mode["fights"])]
		_text(L, fn, Vector2(roundf((W - (fn.length() * 4 - 1)) * 0.5), top + 30), 1, Color(0.75, 0.8, 0.95))
	if match_on:
		var rd := "SUDDEN DEATH" if match_round > match_len else "ROUND %d/%d" % [maxi(match_round, 1), match_len]
		_text(L, rd, Vector2(roundf((W - (rd.length() * 8 - 2)) * 0.5), top + 16), 2, Color(1, 0.9, 0.4), true)
		var bo := "BEST OF %d" % match_len
		_text(L, bo, Vector2(roundf((W - (bo.length() * 4 - 1)) * 0.5), top + 30), 1, Color(0.75, 0.8, 0.95))
	var ny := top + 44.0
	# big names if both fit beside the VS (with 6px either side of it); else the longer goes small, then both
	var titles: Array = [enemy.class_title, player.class_title]
	var scs := [2, 2]
	var big := 0 if titles[0].length() >= titles[1].length() else 1
	for tries in 3:
		var used := 8.0 + 26.0
		for side in 2:
			used += titles[side].length() * 4 * scs[side] - scs[side]
		if used <= W:
			break
		scs[big if tries == 0 else 1 - big] = 1
	var ends := [4.0, W - 4.0]  # the left name's right edge and the right name's left edge
	for side in 2:
		var title: String = titles[side]
		var sc: int = scs[side]
		var w := title.length() * 4 * sc - sc
		var col := Color("#ff9090") if side == 0 else Color("#a0c0ff")
		var x := 4.0 if side == 0 else W - 4.0 - w
		var y := ny + 2.0 if sc == 2 else ny + 5.0
		_text(L, title, Vector2(x, y), sc, col, true)
		ends[side] = x + w if side == 0 else x
	# the VS goes midway between the names, so a long name on one side borrows room from a short one
	_text(L, "VS", Vector2(roundf((ends[0] + ends[1] - 14) * 0.5), ny + 2), 2, Color(1, 1, 1), true)
	if match_on:
		_draw_shorts_pips(L, ny + 16)
	if run_mode.get("kind", "") == "koth":
		_draw_reign(L, ny + 16)


## Shorts: each side's Best of X round score under its class name, as in _draw_match_score.
func _draw_shorts_pips(L: CanvasItem, y: float) -> void:
	var need := match_len / 2 + 1
	for side in 2:
		var foe_side := side == 0
		var mine := "e" if foe_side else "p"
		var pips: Array = []
		for r: String in match_log:
			if r == mine or r == "d":
				pips.append(r)
		for i in maxi(0, need - (match_e_wins if foe_side else match_p_wins)):
			pips.append("")
		var dir := 1.0 if foe_side else -1.0
		var x := 4.0 if foe_side else W - 4.0 - 6.0
		for i in mini(pips.size(), 14):
			var r := Rect2(x + dir * i * 8.0, y, 6, 6)
			L.draw_rect(r.grow(1), Color(0.05, 0.03, 0.1))
			var col := Color(0.18, 0.15, 0.28)
			if pips[i] == mine:
				col = Color(1.0, 0.85, 0.3)
			elif pips[i] == "d":
				col = Color(0.7, 0.73, 0.8)
			L.draw_rect(r, col)
			if pips[i] != "":
				L.draw_rect(Rect2(r.position, Vector2(6, 2)), col.lightened(0.5))


## Shorts: one fighter's card, with a big name and no skill row (the skills are listed below).
func _shorts_card(L: CanvasItem, f: Fighter, r: Rect2, fill: Color, edge: Color) -> void:
	L.draw_rect(r, fill.darkened(0.35))
	L.draw_rect(Rect2(r.position, Vector2(r.size.x, r.size.y * 0.5)), fill)
	var e := edge
	if active == f:
		e = e.lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 12.0))
	L.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
	L.draw_rect(r.grow(-1), e, false, 1.0)
	var x := r.position.x + 6
	var y := r.position.y + 5
	if f.display_name.length() * 8 - 2 <= r.size.x - 12:
		_text(L, f.display_name, Vector2(x, y), 2, Color.WHITE, true)
	else:
		_text(L, f.display_name, Vector2(x, y + 3), 1, Color.WHITE)
	_text(L, f.weapon, Vector2(x, y + 13), 1, Color(0.8, 0.8, 0.9))
	_draw_shorts_card_skills(L, f, r, x, y)
	_draw_hp_stats(L, f, x, y + 3)


## Shorts card: the skill names, right-aligned in up to three rows (y, y + 7, y + 14) beside the
## tall name and the weapon. Each row is filled in order while it keeps a 4px gap from what is to
## its left; whatever is left over goes on the last row.
func _draw_shorts_card_skills(L: CanvasItem, f: Fighter, r: Rect2, x: float, y: float) -> void:
	var keys: Array = f.skills.keys() if f.skill_row.is_empty() else f.skill_row
	var big := f.display_name.length() * 8 - 2 <= r.size.x - 12
	var name_w := f.display_name.length() * (8 if big else 4) - (2 if big else 1)
	var lefts := [name_w, name_w if big else f.weapon.length() * 4 - 1, f.weapon.length() * 4 - 1]
	if not big:
		lefts[0] = 0  # a small name sits on row 2's height, beside nothing on row 1
	var rows: Array = [[], [], []]
	var row := 0
	for k in keys:
		while row < 2 and _skill_row_width(rows[row] + [k]) > r.end.x - 5 - (x + lefts[row] + 4):
			row += 1
		rows[row].append(k)
	for i in 3:
		_draw_skill_row(L, f, rows[i], r.end.x - 5, y + i * 7)


## Shorts: each fighter's skills in a column under its own card, two half lines per skill: its
## name in its SKILL_COLORS colour (flashing as in the cards when it procs), then its SKILL_INFO
## line. Grayed out once Sealed or spent. The rows close up when a fighter has many skills.
func _draw_shorts_skills(L: CanvasItem, top: float, bottom: float) -> void:
	for side in 2:
		var f: Fighter = enemy if side == 0 else player
		var keys: Array = f.skills.keys() if f.skill_row.is_empty() else f.skill_row
		if keys.is_empty():
			continue
		var x := 3.0 if side == 0 else 131.0
		var mark := Color("#e07070") if side == 0 else Color("#80a8f0")
		var step := clampf(floorf((bottom - top) / keys.size()), 14.0, 20.0)  # one skill: 2 lines and a gap
		var y := top
		for k: String in keys:
			if y + 13 > bottom:
				break
			var on := f.skills.has(k)
			L.draw_rect(Rect2(x, y, 2, 5), mark if on else Color(0.4, 0.4, 0.45))
			_text(L, k.to_upper(), Vector2(x + 4, y), 1, _skill_col(f, k, SKILL_COLORS.get(k, Color.WHITE)))
			_text(L, SKILL_INFO.get(k, ""), Vector2(x, y + 7), 1, Color(0.75, 0.8, 0.95) if on else Color(0.4, 0.4, 0.45))
			y += step

## King of the Hill: KING and the reign so far at y, on the champion's side (nothing in the first fight).
func _draw_reign(L: CanvasItem, y: float) -> void:
	var champ: String = run_mode.get("champ", "")
	if champ == "" or not champ in [player.cls, enemy.cls]:
		return
	var said := "KING  %d WIN%s" % [int(run_mode["streak"]), "" if int(run_mode["streak"]) == 1 else "S"]
	var w := said.length() * 4 - 1
	var x := 4.0 if champ == enemy.cls else W - 4.0 - w
	_text(L, said, Vector2(x, y), 1, Color(1, 0.85, 0.3), true)


## Between a mode's fights (_mode_standings): a box at y with the standings so far. Best of X: the
## round just played, each side's class and wins, and every round so far as pips.
func _draw_standings(L: CanvasItem, y: float) -> void:
	var kind: String = standings["kind"]
	if kind == "robin" or (kind == "bracket" and (standings.get("round_done", false) or standings.get("over", false))):
		if kind == "robin":
			_draw_robin_table(L, standings)
		else:
			_draw_bracket(L, standings)
		return
	var r := Rect2(24, y + 62, W - 48, 84)
	L.draw_rect(r, Color(0.06, 0.06, 0.14))
	L.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
	L.draw_rect(r.grow(-1), Color(0.75, 0.8, 0.95), false, 1.0)
	var m := standings
	if m["kind"] == "bestof":
		var head := "AFTER ROUND %d" % int(m["done"])
		_text(L, head, Vector2(roundf((W - (head.length() * 4 - 1)) * 0.5), r.position.y + 8), 1, Color(0.75, 0.8, 0.95))
		var rows := [[enemy.class_title, int(m["e_wins"]), Color("#ff9090"), "e"], [player.class_title, int(m["p_wins"]), Color("#a0c0ff"), "p"]]
		for i in 2:
			var ry := r.position.y + 22 + i * 18
			var title: String = rows[i][0]
			var sc := 2 if title.length() * 8 - 2 <= 140 else 1
			_text(L, title, Vector2(r.position.x + 8, ry + (0 if sc == 2 else 3)), sc, rows[i][2], true)
			_text(L, str(rows[i][1]), Vector2(r.end.x - 16, ry), 2, Color.WHITE, true)
		# every round so far: the winner's colour, gray for a draw
		var rounds: Array = m["log"]
		var px := roundf((W - (rounds.size() * 10 - 4)) * 0.5)
		for i in rounds.size():
			var col := Color(0.7, 0.73, 0.8)
			if rounds[i] == "e":
				col = Color("#e07070")
			elif rounds[i] == "p":
				col = Color("#80a8f0")
			L.draw_rect(Rect2(px + i * 10, r.position.y + 64, 6, 6), col)
		var need := "FIRST TO %d" % (int(m["len"]) / 2 + 1)
		_text(L, need, Vector2(roundf((W - (need.length() * 4 - 1)) * 0.5), r.position.y + 74), 1, Color(0.5, 0.55, 0.7))
	elif m["kind"] == "bracket":
		var last: Dictionary = m.get("last", {})
		var head := _bracket_round_name(m, (m["rounds"] as Array).size() - 1)
		_text(L, head, Vector2(roundf((W - (head.length() * 4 - 1)) * 0.5), r.position.y + 8), 1, Color(0.75, 0.8, 0.95))
		if not last.is_empty():
			var wt: String = (foes[last["w"]] as Fighter).class_title
			var lt: String = (foes[last["b"] if last["w"] == last["a"] else last["a"]] as Fighter).class_title
			var sc := 2 if wt.length() * 8 - 2 <= r.size.x - 16 else 1
			_text(L, wt, Vector2(r.position.x + 8, r.position.y + 20), sc, Color.WHITE, true)
			_text(L, "GOES THROUGH. OUT: " + lt.left(28), Vector2(r.position.x + 8, r.position.y + 34), 1, Color(0.75, 0.8, 0.95))
		var nxt := _bracket_next(m)
		if not nxt.is_empty():
			_text(L, "NEXT", Vector2(r.position.x + 8, r.position.y + 52), 1, Color(0.5, 0.55, 0.7))
			_text(L, (foes[nxt["a"]] as Fighter).class_title.left(40), Vector2(r.position.x + 8, r.position.y + 61), 1, Color("#a0c0ff"))
			_text(L, "VS " + (foes[nxt["b"]] as Fighter).class_title.left(37), Vector2(r.position.x + 8, r.position.y + 70), 1, Color("#ff9090"))
	elif m["kind"] == "koth":
		var over := bool(m["over"])
		var head := "THE HILL IS DONE" if over else "AFTER FIGHT %d/%d" % [int(m["done"]), int(m["fights"])]
		_text(L, head, Vector2(roundf((W - (head.length() * 4 - 1)) * 0.5), r.position.y + 8), 1, Color(0.75, 0.8, 0.95))
		var champ: String = m["champ"]
		var ct: String = (foes[champ] as Fighter).class_title
		var sc := 2 if ct.length() * 8 - 2 <= r.size.x - 16 else 1
		_text(L, "KING", Vector2(r.position.x + 8, r.position.y + 20), 1, Color(1, 0.85, 0.3))
		_text(L, ct, Vector2(r.position.x + 8, r.position.y + 28 + (0 if sc == 2 else 2)), sc, Color.WHITE, true)
		var reign := "%d WIN%s IN A ROW" % [int(m["streak"]), "" if int(m["streak"]) == 1 else "S"]
		_text(L, reign, Vector2(r.position.x + 8, r.position.y + 41), 1, Color(1, 0.9, 0.4))
		var best: Array = m["best"]
		if best[0] != "":
			var bl := "LONGEST: %s %d" % [(foes[best[0]] as Fighter).class_title, int(best[1])]
			_text(L, bl.left(52), Vector2(r.position.x + 8, r.position.y + 53), 1, Color(0.75, 0.8, 0.95))
		if not over:
			var nxt: String = m["e"] if champ == m["p"] else m["p"]
			var nl := "NEXT: %s" % (foes[nxt] as Fighter).class_title
			_text(L, nl.left(52), Vector2(r.position.x + 8, r.position.y + 63), 1, Color(0.6, 0.65, 0.8))
			var left := "%d STILL TO FIGHT" % ((m["order"] as Array).size() - int(m["next"]) + 1)
			_text(L, left, Vector2(r.position.x + 8, r.position.y + 73), 1, Color(0.5, 0.55, 0.7))



## The round robin table, filling the fight area: rank, class, played, W D L and points (the leader
## gold), and beside it the matchups grid: row fighter's result against each column fighter, green a
## win, red a loss, gray a draw (with two meetings, the latest).
func _draw_robin_table(L: CanvasItem, m: Dictionary) -> void:
	L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.04, 0.04, 0.09))
	var rows := _robin_table(m)
	var fights: Array = m["fights"]
	var played := fights.filter(func(f: Dictionary) -> bool: return f["r"] != "").size()
	var head := "ROUND ROBIN - %d OF %d FOUGHT" % [played, fights.size()]
	if m.get("over", false):
		head = "ROUND ROBIN - FINAL TABLE"
	_text(L, head, Vector2(4, 4), 1, Color.WHITE)
	var n := rows.size()
	var rh := clampf(floorf(190.0 / maxf(1, n)), 7.0, 11.0)
	var y := 16.0
	for c in [["P", 104], ["W", 118], ["D", 132], ["L", 146], ["PTS", 158]]:
		_text(L, c[0], Vector2(c[1], y), 1, Color(0.5, 0.55, 0.7))
	y += 9.0
	var champ: String = m.get("champ", "")
	for i in n:
		var r: Array = rows[i]
		var col := Color(1, 0.9, 0.4) if (r[0] == champ or (champ == "" and i == 0 and played > 0)) else Color(0.85, 0.9, 1.0)
		_text(L, "%2d" % (i + 1), Vector2(2, y), 1, Color(0.5, 0.55, 0.7))
		_text(L, (foes[r[0]] as Fighter).class_title.left(21), Vector2(14, y), 1, col)
		for j in 4:
			_text(L, "%2d" % r[j + 1], Vector2(102 + j * 14, y), 1, col)
		_text(L, "%3d" % r[5], Vector2(160, y), 1, col)
		y += rh
	# the grid, in table order
	var cell := clampf(floorf(76.0 / maxf(1, n)), 4.0, 9.0)
	var gx := W - 4 - cell * n
	var gy := 25.0
	var at := {}
	for i in n:
		at[rows[i][0]] = i
	L.draw_rect(Rect2(gx - 1, gy - 1, cell * n + 1, cell * n + 1), Color(0.1, 0.1, 0.18))
	for f: Dictionary in fights:
		if f["r"] == "" or f.get("playoff", false):
			continue
		for side in [["p", f["p"], f["e"]], ["e", f["e"], f["p"]]]:
			var col := Color(0.6, 0.62, 0.7)
			if f["r"] == side[0]:
				col = Color("#58e070")
			elif f["r"] != "d":
				col = Color("#e05050")
			L.draw_rect(Rect2(gx + at[side[2]] * cell, gy + at[side[1]] * cell, cell - 1, cell - 1), col)
	for i in n:
		L.draw_rect(Rect2(gx + i * cell, gy + i * cell, cell - 1, cell - 1), Color(0.2, 0.2, 0.3))
	_text(L, "MATCHUPS", Vector2(gx, gy + cell * n + 3), 1, Color(0.5, 0.55, 0.7))


## The next unplayed bracket match, or {} once the bracket is done.
func _bracket_next(m: Dictionary) -> Dictionary:
	var rounds: Array = m["rounds"]
	for x: Dictionary in rounds[rounds.size() - 1]:
		if x["w"] == "":
			return x
	return {}


## The bracket, filling the fight area: one column per round from bracket_col, up to 16 entries of
## that round from bracket_top, each later column at double spacing, with lines from each pair to
## the winner. Winners bright, losers dim, the next match framed, the champion in gold at the end.
func _draw_bracket(L: CanvasItem, m: Dictionary) -> void:
	L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.04, 0.04, 0.09))
	var rounds: Array = m["rounds"]
	var slots: int = m["slots"]
	var cols := 1
	var n := slots
	while n > 1:
		n /= 2
		cols += 1
	var head := "BRACKET - " + ("CHAMPION" if m.get("over", false) else _bracket_round_name(m, rounds.size() - 1))
	_text(L, head, Vector2(4, 3), 1, Color.WHITE)
	var entries0 := slots >> bracket_col
	var hint := "%d FIGHTERS" % (m["fighters"] as Array).size()
	if bracket_top > 0 or bracket_top + 16 < entries0:
		hint = ("UP " if bracket_top > 0 else "") + ("DOWN " if bracket_top + 16 < entries0 else "") + "FOR MORE"
	_text(L, hint, Vector2(W - 4 - hint.length() * 4, 3), 1, Color(0.5, 0.55, 0.7))
	var nxt := _bracket_next(m)
	var rh := 12.0
	var cw := 50.0
	var y0 := 18.0
	for ci in range(0, cols - bracket_col):
		var c := bracket_col + ci
		var x := 2.0 + ci * cw
		if x + 44 > W:
			break  # (a column that would be cut off: Right zooms in to it)
		var entries := slots >> c
		var span := 1 << ci  # this column's spacing, in rows of the first column shown
		for k in entries:
			var u := (k + 0.5) * span - 0.5 - bracket_top
			if u < -0.5 or u > 15.5:
				continue
			var y := y0 + u * rh
			var id := ""
			var known := false
			var won := false
			if c < rounds.size():
				var mt: Dictionary = rounds[c][k / 2]
				id = mt["a"] if k % 2 == 0 else mt["b"]
				known = true
				won = mt["w"] != "" and mt["w"] == id
				if mt == nxt:
					L.draw_rect(Rect2(x - 1, y - 2, cw - 4, 9), Color("#203a78"))
			elif c == cols - 1 and m.get("over", false):
				id = m["champ"]
				known = true
				won = true
			var label := "..." if not known else ("BYE" if id == "" else (foes[id] as Fighter).class_title.left(11))
			var col := Color(0.45, 0.45, 0.55)
			if known and id != "":
				col = Color(1, 0.9, 0.4) if (c == cols - 1) else (Color.WHITE if won or (c < rounds.size() and rounds[c][k / 2]["w"] == "") else Color(0.5, 0.5, 0.6))
			_text(L, label, Vector2(x, y), 1, col)
			# the line from this pair to the next column
			if c < cols - 1 and k % 2 == 0 and x + cw < W + cw:
				var y2 := y + span * rh
				var lx := x + cw - 5
				var lc := Color(0.3, 0.3, 0.45)
				L.draw_rect(Rect2(lx, y + 2, 1, y2 - y + 1), lc)
				L.draw_rect(Rect2(lx - 3, y + 2, 3, 1), lc)
				L.draw_rect(Rect2(lx - 3, y2 + 2, 3, 1), lc)
				L.draw_rect(Rect2(lx, (y + y2) * 0.5 + 2, 4, 1), lc)


## Arrow keys on the bracket view: Up/Down pan (4 entries), Left/Right zoom out to earlier rounds
## or in to later ones. Returns whether the key was one of them.
func _bracket_pan(m: Dictionary, k: int) -> bool:
	var slots: int = m["slots"]
	var cols := 1
	var n := slots
	while n > 1:
		n /= 2
		cols += 1
	match k:
		KEY_UP:
			bracket_top -= 4
		KEY_DOWN:
			bracket_top += 4
		KEY_LEFT:
			if bracket_col > 0:
				bracket_col -= 1
				bracket_top *= 2
		KEY_RIGHT:
			if bracket_col < cols - 2:
				bracket_col += 1
				bracket_top /= 2
		_:
			return false
	bracket_top = clampi(bracket_top, 0, maxi(0, (slots >> bracket_col) - 16))
	return true
