extends Node2D
## A procedurally drawn swordsman. Poses are snapped key-frames (no tweening),
## the way SNES-era battle animations hold each cel for a few frames.
## All pose angles are in degrees, for a fighter facing right:
## 0 = forward, 90 = down, -90 = up, 180 = behind.

const S := 1.35  # draw scale of the figure
const PIVOT := Vector2(0, -13)

const POSES := {
	"idle":       {"lean": 4,   "crouch": 1, "stance": 4,  "arm": 60,   "sword": -50},
	"ready":      {"lean": 14,  "crouch": 3, "stance": 7,  "arm": 35,   "sword": -15},
	"run":        {"lean": 32,  "crouch": 3, "stance": 8,  "arm": 120,  "sword": 165, "hair": 4},
	"run2":       {"lean": 30,  "crouch": 1, "stance": 2,  "arm": 115,  "sword": 172, "hair": 5},
	"windup":     {"lean": -8,  "crouch": 2, "stance": 8,  "arm": -125, "sword": -155, "hair": 2},
	"slash":      {"lean": 30,  "crouch": 5, "stance": 11, "arm": 40,   "sword": 65,  "hair": 4},
	"lowwind":    {"lean": 22,  "crouch": 5, "stance": 10, "arm": 110,  "sword": 150, "hair": 3},
	"slash_up":   {"lean": -4,  "crouch": 1, "stance": 8,  "arm": -55,  "sword": -75, "hair": 3},
	"hurt":       {"lean": -22, "crouch": 3, "stance": 6,  "arm": 85,   "sword": 125, "hair": -2},
	"dodge":      {"lean": -32, "crouch": 4, "stance": 9,  "arm": 55,   "sword": -25, "hair": 6},
	"crit_ready": {"lean": 0,   "crouch": 0, "stance": 3,  "arm": -80,  "sword": -90},
	"crit_dash":  {"lean": 48,  "crouch": 6, "stance": 13, "arm": 150,  "sword": 178, "hair": 7},
	"jump":       {"lean": -10, "crouch": 0, "stance": 2,  "arm": -70,  "sword": -85, "hair": 2},
	"plunge":     {"lean": 32,  "crouch": 0, "stance": 4,  "arm": 50,   "sword": 95,  "hair": -4},
	"through":    {"lean": 42,  "crouch": 6, "stance": 13, "arm": 15,   "sword": 8,   "hair": 7},
	"flick":      {"lean": 2,   "crouch": 1, "stance": 6,  "arm": 75,   "sword": 110, "hair": 1},
	"thrust_wind": {"lean": -6, "crouch": 3, "stance": 9,  "arm": 165,  "sword": 0,   "hair": 1},
	"thrust":     {"lean": 26,  "crouch": 4, "stance": 13, "arm": 10,   "sword": 0,   "hair": 4},
	"charge":     {"lean": 40,  "crouch": 5, "stance": 12, "arm": 30,   "sword": 2,   "hair": 6},
	"crouch_low": {"lean": 12,  "crouch": 7, "stance": 9,  "arm": 140,  "sword": 170, "hair": 1},
	"fallen":     {"lean": -38, "crouch": 7, "stance": 8,  "arm": 100,  "sword": 150, "hair": -3},
}

var facing := 1
var home_facing := 1
var home_x := 0.0
var ground_y := 150.0
var pose: Dictionary = {}
var pal: Dictionary = {}
var display_name := ""
var weapon := ""
var max_hp := 30
var hp := 30
var shown_hp := 30
var pending_dmg := 0         # damage of the blow in flight, popped as a number when it lands
var pending_crit := false
var dmg := 8
var hit := 80
var crt := 10
var skills: Dictionary = {}  # skill name -> proc chance %
var base_skills: Dictionary = {}  # restored on every reset (demo scenes may add skills)
var shielded := false  # Pavise is blocking the current blow
var parried := false   # Parry is halving the current blow
var miracled := false  # Miracle is holding on at 1 HP through the current blow
var proc_name := ""
# body / weapon build
var weapon_type := "sword"  # "sword", "axe", "spear", "bow", "staff" or "tome"
var reach := 34.0  # striking distance with this weapon
var helmet := false
var hood := false
var mounted := false   # rides a horse (drawn under the rider)
var camel := false     # the mount is a camel: taller, one hump, long curved neck
var drake := false     # the mount is a small flightless dragon running on two legs
var bear := false      # not a person at all: a bear that fights with its fangs
var wolf := false      # a wolf: drawn lean and long-legged, moves like the bear
var werewolf := false  # upright wolf-man: wolf head, mane, tail, claws for a weapon
var dragon := false    # a winged dragon that fights with its fangs; bear pose keys + wing/fly
var mask := false      # a cloth mask over the lower face, its tail streaming behind
var assassin := false  # has the assassin's own criticals
var gryphon := false   # the flying mount is a gryphon: eagle front, lion hindquarters
var phantom := false   # phantom thief: vanishes past the attacker to dodge
var top_hat := false   # a tall silk hat
var domino := false    # a white domino mask across the eyes
var elephant := false  # rides an elephant, and the elephant does the fighting
var front_pad := 0.0   # extra room attackers keep from this unit's body
var winged := false    # the mount is a pegasus: wings, and it hovers
var armored := false   # full plate: closed helm, tower shield, thick limbs
var horns := false     # horned great-helm (armored only)
var viking := false    # nasal helm, braids, fur collar and a painted round shield
var brigand := false   # bald with a topknot, shaggy beard, fur pelt on the shoulders
var corsair := false   # tricorn, sash, earring; curved cutlass; a flintlock for "pistol"
var reaper := false    # hooded skull, tattered black robe; wields a scythe
var thestral := false  # the winged mount is a thestral: skeletal black horse, bat wings, white eyes
var psychic := false   # levitates; the axe hangs ahead of the open palm, held by the mind
var gladiator := false # crested grille helm, bare chest, arm guard, greave, small bronze round shield
var reindeer := false  # rides a reindeer, and the reindeer fights with its antlers
var fish := false     # the mount is a giant fish swimming through the air
var harpoon := false  # the spear is a barbed harpoon with a rope tied to the butt
var ninja := false    # hooded shinobi: eye slit, headband tails, ninjato, empty scabbard on the back
var clones: Array = []  # shadow clones placed by the battle: {pos, pose, facing, a}
var minotaur := false  # bull-headed: horns, muzzle with a nose ring, tufted tail; gores with the horns
var jester := false  # belled two-point cap, white face paint, red/gold motley, ruff; a knife in each hand
var pirate := false  # bandana, eyepatch, beard, striped shirt, peg leg, a parrot on the shoulder; a saber
var parrot_away := false  # the parrot has left the shoulder (the battle draws it in flight)
var caparison := false  # the horse wears a long cloth drape with gold trim and an emblem
var dragoon := false    # dragon-crested helm with a snouted visor, pauldron; a pennant on the lance
var valkyrie := false  # winged helm with a nasal, two braids, a breastplate
var shamshir := false  # turban and veil; a deeply curved shamshir and a round painted shield
var janissary := false  # tall white bork cap with a back flap, mustache; a yatagan, and a matchlock
                         # musket slung on the back (pose key "musket" brings it to the hands, "butt" reverses it)
var musketeer := false  # plumed cavalier hat, tabard with a cross, cuffed boots; a rapier, and a musket
                         # on the back ("musket" pose key brings it to the hands; "doff" lifts the hat off)
var musket_away := false  # the musket has been left elsewhere (not drawn on the back)
var hover := 6.0       # pegasus float height (drawn only; shadow stays down)
var robe := false  # long skirt down to the ankles
var broom := false      # sits side-saddle on a flying broom (hovers)
var witch_hat := false  # tall pointed hat with a wide brim
var wand := false       # casts with a wand instead of a tome
var dancer := false     # sash ribbons, raised free arm, skirt flares ("flare" pose key)
var mitre := false      # priest: two-peaked mitre and a gold stole
var samurai := false    # topknot and headband, kimono collar; wears a scabbard ("katana")
var spells: Array = []  # tome users cycle through these
var spell_i := 0
var long_hair := true
var cape := true
var bulk := 0.0  # extra torso width
var def := 0  # only matters for Luna, which ignores it
var proc_t := 0.0  # >0 while a skill proc is being shown
var flash := 0.0
var alpha := 1.0
var glint := 0.0
var trail := false
var stance := "neutral"   # neutral / low / high / dodged -> picks the next strike
var reacting := false
var ghost_col := Color(0.6, 0.85, 1.0)
var ghosts: Array = []
var t := 0.0

var _rot := 0.0
var _pivot := PIVOT
var _base := Vector2.ZERO
var _tip := Vector2.ZERO


func _ready() -> void:
	scale = Vector2.ONE * S
	set_pose("idle")


## Spear users hold their weapon differently in the "resting" poses.
const SPEAR_POSES := {
	"idle":  {"lean": 2,  "crouch": 1, "stance": 4, "arm": 80,  "sword": -82},
	"ready": {"lean": 10, "crouch": 3, "stance": 8, "arm": 140, "sword": -8},
	"run":   {"lean": 30, "crouch": 3, "stance": 8, "arm": 130, "sword": -5, "hair": 4},
	"run2":  {"lean": 28, "crouch": 1, "stance": 2, "arm": 125, "sword": -3, "hair": 5},
}


## The holy staff is long: the smite ends with the head forward-down at the
## foe instead of buried in the ground.
const HOLY_POSES := {
	"slash": {"lean": 28, "crouch": 5, "stance": 11, "arm": 35, "sword": 28, "hair": 4},
}


## Fencers stand side-on, en garde: rapier point forward, free hand raised.
const RAPIER_POSES := {
	"idle":  {"lean": 0,  "crouch": 1, "stance": 6,  "arm": 60,  "sword": -55},
	"ready": {"lean": 4,  "crouch": 3, "stance": 11, "arm": 15,  "sword": -12},
	"thrust_wind": {"lean": -4, "crouch": 4, "stance": 9, "arm": 160, "sword": -4, "hair": 1},
	"thrust": {"lean": 22, "crouch": 5, "stance": 15, "arm": 5,  "sword": -2,  "hair": 4},
}


## Samurai: "sheathed" puts the katana in its scabbard with the hand on the
## hilt, and "out" (0..1) is how much blade shows while drawing or sheathing.
## At rest they stand sheathed; "ready" is a two-handed guard, blade forward.
## The minotaur fights with her head: strikes are gores (head driven down
## and forward) and hooks (head tossed up); the arms stay free, fists balled.
const HORN_POSES := {
	"ready":      {"lean": 18, "crouch": 4, "stance": 9,  "arm": 40,  "sword": 60},
	"windup":     {"lean": -14, "crouch": 2, "stance": 8, "arm": -110, "sword": -100, "hair": 2},
	"slash":      {"lean": 58, "crouch": 7, "stance": 14, "arm": 70,  "sword": 80,  "hair": 5},
	"lowwind":    {"lean": 44, "crouch": 8, "stance": 11, "arm": 100, "sword": 100, "hair": 3},
	"slash_up":   {"lean": -18, "crouch": 1, "stance": 9, "arm": -40, "sword": -60, "hair": 4},
	"thrust_wind": {"lean": -8, "crouch": 4, "stance": 9, "arm": 130, "sword": 120, "hair": 1},
	"thrust":     {"lean": 55, "crouch": 6, "stance": 15, "arm": 60,  "sword": 70,  "hair": 5},
	"charge":     {"lean": 60, "crouch": 6, "stance": 13, "arm": 110, "sword": 120, "hair": 7},
	"crit_ready": {"lean": -10, "crouch": 1, "stance": 5, "arm": -90, "sword": -90},
}


const KATANA_POSES := {
	"idle":    {"lean": 6,  "crouch": 2, "stance": 6,  "arm": 70, "sword": -20, "sheathed": true},
	"ready":   {"lean": 8,  "crouch": 3, "stance": 9,  "arm": 40, "sword": -35},
	"iai":     {"lean": 20, "crouch": 7, "stance": 13, "arm": 70, "sword": -20, "sheathed": true, "hair": 2},
	"iai_cut": {"lean": 34, "crouch": 7, "stance": 16, "arm": -5, "sword": -4,  "hair": 8},
	"sheathe": {"lean": 4,  "crouch": 2, "stance": 6,  "arm": 70, "sword": -20, "sheathed": true, "out": 1.0},
}


## A bear reads the shared pose names as body language:
## rise (rear up on the hind legs, 0..1), maw (jaw open, 0..1), lunge (px
## forward), dip (head lowered, 0..1), paw (forepaw raised, 0..1),
## gallop (bounding run), down (collapsed).
const BEAR_POSES := {
	"idle": {}, "ready": {"maw": 0.1},
	"run": {"gallop": true}, "run2": {"gallop": true},
	"windup": {"rise": 0.75, "maw": 0.6, "paw": 1.0},
	"slash": {"lunge": 7, "maw": 1.0, "dip": 0.6},
	"lowwind": {"lunge": -3, "dip": 1.0, "maw": 0.3},
	"slash_up": {"lunge": 5, "maw": 1.0, "rise": 0.3},
	"hurt": {"lunge": -3, "rise": 0.25, "maw": 0.3},
	"dodge": {"lunge": -6, "rise": 0.15},
	"crit_ready": {"rise": 1.0, "maw": 1.0, "paw": 1.0},
	"crit_dash": {"gallop": true, "maw": 0.5},
	"jump": {"rise": 0.5, "maw": 0.7, "paw": 1.0},
	"plunge": {"lunge": 8, "maw": 1.0, "dip": 0.5},
	"through": {"gallop": true, "maw": 1.0, "lunge": 4},
	"flick": {"maw": 0.2},
	"thrust_wind": {"lunge": -4, "maw": 0.4},
	"thrust": {"lunge": 8, "maw": 1.0},
	"charge": {"gallop": true, "maw": 0.7},
	"crouch_low": {"lunge": -2, "dip": 1.0},
	"fallen": {"down": 1.0},
}


## The flail's ball hangs on its chain unless a swing flings it out along
## the haft: "fling" (0..1) per pose; "chain" (degrees) sets it outright.
const FLAIL_FLING := {
	"slash": {"fling": 1.0}, "slash_up": {"fling": 1.0}, "thrust": {"fling": 1.0},
	"windup": {"fling": 0.6}, "lowwind": {"fling": 0.5}, "plunge": {"fling": 1.0},
	"through": {"fling": 0.9}, "flick": {"fling": 0.8}, "jump": {"fling": 0.5},
	"crit_dash": {"fling": 0.4}, "charge": {"fling": 0.3}, "thrust_wind": {"fling": 0.4},
}


## The elephant (and the reindeer) fights, the rider just holds on. Keys: rear (degrees, the
## whole animal tips back), ox (lunge), gore (head down, tusks forward, 0..1),
## toss (head flung up, 0..1), trunk (trunk raised, 0..1), gallop, down.
const ELEPHANT_POSES := {
	"idle": {}, "ready": {"trunk": 0.1},
	"run": {"gallop": true}, "run2": {"gallop": true},
	"windup": {"toss": 1.0, "trunk": 1.0, "ox": -3},
	"slash": {"gore": 1.0, "ox": 8},
	"lowwind": {"gore": 0.6, "ox": -3},
	"slash_up": {"toss": 1.0, "ox": 6},
	"hurt": {"toss": 0.5, "ox": -3},
	"dodge": {"ox": -6, "toss": 0.3},
	"crit_ready": {"rear": -24.0, "trunk": 1.0, "toss": 0.6},
	"crit_dash": {"gallop": true, "gore": 0.5},
	"jump": {"rear": -14.0, "trunk": 1.0},
	"plunge": {"gore": 1.0, "ox": 8},
	"through": {"gallop": true, "gore": 0.5},
	"flick": {}, "thrust_wind": {"gore": 0.4, "ox": -4},
	"thrust": {"gore": 1.0, "ox": 10},
	"charge": {"gallop": true, "gore": 0.7},
	"crouch_low": {"gore": 0.5},
	"fallen": {"down": 1.0},
}


## Tome users hold the book in front; "open" spreads its pages while casting.
const TOME_POSES := {
	"idle":    {"lean": 2,  "crouch": 1, "stance": 4, "arm": 70,  "sword": 0},
	"ready":   {"lean": 4,  "crouch": 2, "stance": 5, "arm": 35,  "sword": 0},
	"cast":    {"lean": -4, "crouch": 2, "stance": 7, "arm": -5,  "sword": 0, "open": true, "hair": 2},
	"cast_up": {"lean": -8, "crouch": 1, "stance": 7, "arm": -60, "sword": 0, "open": true, "hair": 3},
}

## Bow users: "sword" is the aim direction, "draw" the string pull (0..1) and
## "nock" whether an arrow sits on the string.
const BOW_POSES := {
	"idle":  {"lean": 2, "crouch": 1, "stance": 4, "arm": 0, "sword": 70, "draw": 0.0},
	"ready": {"lean": 4, "crouch": 2, "stance": 6, "arm": 0, "sword": 15, "draw": 0.2, "nock": true},
	"aim":   {"lean": 0, "crouch": 2, "stance": 7, "arm": 0, "sword": 0,  "draw": 1.0, "nock": true},
}


func set_pose(n: String, extra: Dictionary = {}) -> void:
	if weapon_type == "tome" and TOME_POSES.has(n):
		pose = TOME_POSES[n].duplicate()
	elif weapon_type == "bow" and BOW_POSES.has(n):
		pose = BOW_POSES[n].duplicate()
	elif weapon_type == "holystaff" and HOLY_POSES.has(n):
		pose = HOLY_POSES[n].duplicate()
	elif weapon_type == "katana" and KATANA_POSES.has(n):
		pose = KATANA_POSES[n].duplicate()
	elif weapon_type == "horn" and HORN_POSES.has(n):
		pose = HORN_POSES[n].duplicate()
	elif weapon_type == "rapier" and RAPIER_POSES.has(n):
		pose = RAPIER_POSES[n].duplicate()
	elif weapon_type == "spear" and SPEAR_POSES.has(n):
		pose = SPEAR_POSES[n].duplicate()
	else:
		pose = POSES[n].duplicate()
	if bear or wolf or dragon:
		pose.merge(BEAR_POSES.get(n, {}), true)
	elif elephant or reindeer:
		pose.merge(ELEPHANT_POSES.get(n, {}), true)
	if weapon_type == "flail":
		pose.merge(FLAIL_FLING.get(n, {}), true)
	pose.merge(extra, true)


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 5.0)
	glint = maxf(0.0, glint - delta * 1.5)
	proc_t = maxf(0.0, proc_t - delta)
	if trail:
		ghosts.append({"pos": position, "pose": pose.duplicate(), "facing": facing, "life": 1.0})
	for g in ghosts:
		g["life"] -= delta * 4.0
	ghosts = ghosts.filter(func(g): return g["life"] > 0.0)
	queue_redraw()


func _draw() -> void:
	# ground shadow stays on the floor during jumps
	var gy := (ground_y - position.y) / S
	draw_set_transform(Vector2(0, gy), 0.0, Vector2(1, 0.3))
	draw_circle(Vector2.ZERO, 22.0 if elephant else (17.0 if mounted or bear else (20.0 if dragon else (13.0 if wolf else (12.0 if broom else 9.0)))), Color(0, 0, 0, 0.28 * alpha))

	for g in ghosts:
		var gc := ghost_col
		gc.a = g["life"] * 0.35 * alpha
		_figure(g["pose"], (g["pos"] - position) / S, g["facing"], gc, true)
	for c in clones:
		var ca: float = c["a"]
		if ca > 0.01:
			var coff: Vector2 = (c["pos"] - position) / S
			for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
				_figure(c["pose"], coff + o / S, c["facing"], Color(0.07, 0.04, 0.1, ca), true)
			_figure(c["pose"], coff, c["facing"], Color(1, 1, 1, ca), false)

	if alpha > 0.01:
		var oc := Color(0.07, 0.04, 0.1, alpha)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_figure(pose, o / S, facing, oc, true)
		_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, alpha), false)
		if flash > 0.0:
			_figure(pose, Vector2.ZERO, facing, Color(1, 1, 1, flash * alpha), true)
		if glint > 0.0:
			_star(_tip, 2.0 + glint * 6.0, Color(1, 1, 0.85, minf(1.0, glint * 1.5)))
	draw_set_transform(Vector2.ZERO)


func _c(k: String, col: Color, mono: bool) -> Color:
	if mono:
		return col
	var c: Color = pal[k]
	c.a *= col.a
	return c


func _figure(p: Dictionary, off: Vector2, fc: int, col: Color, mono: bool) -> void:
	draw_set_transform(off, 0.0, Vector2(fc, 1))
	_rot = deg_to_rad(float(p.get("rot", 0.0)))
	_base = Vector2(float(p.get("ox", 0.0)), float(p.get("oy", 0.0)))
	_pivot = PIVOT
	if mounted:
		# rearing tips horse and rider back around the hind hooves
		_pivot = Vector2(-9, -2)
		# (a tall camel only half-rears, or its head would leave the screen)
		_rot += deg_to_rad(float(p.get("rear", 0.0)) * (0.55 if camel else 1.0))
	if winged or broom or psychic or fish:
		_base.y -= hover + sin(t * 3.0) * 1.2 + (4.0 if p.get("gallop", false) else 0.0)
	if bear:
		_bear(p, col, mono)
		return
	if wolf:
		_wolf(p, col, mono)
		return
	if dragon:
		_dragon(p, col, mono)
		return
	if elephant or reindeer:
		# the rider keeps a steady seat whatever the mount is doing
		var rp: Dictionary = POSES["ready"].duplicate()
		for k in p:
			if not POSES["ready"].has(k):
				rp[k] = p[k]
		rp["lean"] = 6
		rp["arm"] = 20
		rp["noweapon"] = true
		p = rp
	var lean := deg_to_rad(float(p["lean"]))
	var crouch := float(p["crouch"])
	var st := float(p["stance"])
	var hf := float(p.get("hair", 0.0)) + sin(t * 7.0) * 0.6
	var cf := hf * 0.6
	var up := Vector2(0, -1).rotated(lean)
	var fwd := Vector2(1, 0).rotated(lean)
	var hip := Vector2(-1, -25 + crouch * 0.3) if mounted else Vector2(0, -11 + crouch)
	if broom:
		hip = Vector2(0, -12 + crouch * 0.3)
	elif camel:
		hip = Vector2(-2, -35 + crouch * 0.3)  # perched on the hump
	elif drake:
		hip = Vector2(-4, -28 + crouch * 0.3)  # saddle behind the shoulders
	elif elephant:
		hip = Vector2(-3, -42 + crouch * 0.3)  # high on the elephant's back
	var sh := hip + up * 8.0
	var head := sh + up * 4.2 + fwd * 0.4
	var ff := Vector2(st, 0)
	var bf := Vector2(-st * 0.8, 0)
	var fk := (hip + ff) * 0.5 + Vector2(1.5 + crouch * 0.5, 0)
	var bk := (hip + bf) * 0.5 + Vector2(0.5 + crouch * 0.3, 0)
	var arm_d := Vector2.from_angle(deg_to_rad(float(p["arm"])))
	var hand := sh + fwd * 0.5 + arm_d * 6.0
	var sw_d := Vector2.from_angle(deg_to_rad(float(p["sword"])))
	var perp := Vector2(-sw_d.y, sw_d.x)
	var back_hand := hand
	if weapon_type == "bow":
		# bow arm points along the aim; the string hand pulls back toward the chest
		hand = sh + fwd * 0.5 + sw_d * 6.0
		back_hand = hand - sw_d * (2.5 + float(p.get("draw", 0.0)) * 5.5)
	var bw := bulk
	var lw := 1.0 if armored else 0.0
	# katana: the scabbard rides at the belt, mouth forward, tip back and down
	var sheathed := weapon_type == "katana" and bool(p.get("sheathed", false))
	var saya_m := hip + fwd * 2.5 + up * 1.5
	var saya_d := Vector2.from_angle(deg_to_rad(160.0) + lean)
	var tsuba := saya_m - saya_d * 12.0 * float(p.get("out", 0.0))
	if sheathed:
		hand = tsuba - saya_d * 1.8  # hand on the hilt, ready to draw
		back_hand = saya_m + saya_d * 1.2  # thumb on the scabbard mouth
	elif weapon_type == "katana":
		back_hand = hand - sw_d * 2.6  # two-handed grip
	if armored and not weapon_type in ["bow", "tome"]:
		back_hand = sh + fwd * 4.0 + Vector2(0, 3.5)  # shield arm held across the body
	elif viking or gladiator or shamshir:
		# round shield held out front; "bash" punches it forward at the foe
		var bash := float(p.get("bash", 0.0))
		back_hand = sh + fwd * (4.0 + bash * 5.0) + Vector2(0, 3.5 - bash * 2.0)
	elif corsair and p.get("pistol", false):
		back_hand = sh + fwd * 8.5 + up * 1.0  # flintlock levelled at the foe
	elif musketeer and p.get("musket", false):
		back_hand = hand + sw_d * 6.5  # free hand forward on the barrel
	elif musketeer and p.get("doff", false):
		back_hand = sh + fwd * 1.5 + up * 5.0  # the hat swept off and held up
	elif weapon_type == "rapier":
		back_hand = sh - fwd * 4.5 + up * 3.0  # free hand raised behind, en garde
	elif psychic:
		back_hand = sh + up * 6.0 + fwd * 2.6  # two fingers to the temple, concentrating
	elif dancer:
		back_hand = sh - fwd * 3.0 + up * 6.0  # free arm lifted high, palm to the sky
	elif pirate and p.get("rope", false):
		back_hand = sh + up * 6.5 + fwd * 0.6  # free hand up on the rope
	elif janissary and p.get("musket", false):
		back_hand = hand + sw_d * 6.5  # free hand forward on the barrel
	elif jester:
		# the off-hand knife, held reverse-grip; it follows the sword arm a little
		back_hand = sh + fwd * 2.0 + (arm_d * 4.5 + Vector2(0, 3.0)).rotated(0.6)
	if dancer:
		# silk sash ribbons streaming from the waist and the raised hand
		var w1 := sin(t * 5.0) * 1.5
		var w2 := sin(t * 5.0 + 1.3) * 2.0
		var rc := _c("ribbon", col, mono)
		var rc2 := _c("ribbon2", col, mono)
		_line(hip - fwd * 2.0, hip + Vector2(-8.0 - hf, 3.5 + w1), rc, 1.4)
		_line(hip + Vector2(-8.0 - hf, 3.5 + w1), hip + Vector2(-14.0 - hf * 1.5, 1.5 + w2), rc, 1.2)
		_line(hip - fwd * 1.5, hip + Vector2(-7.0 - hf, 6.0 + w2), rc2, 1.2)
		_line(hip + Vector2(-7.0 - hf, 6.0 + w2), hip + Vector2(-12.0 - hf * 1.5, 7.5 + w1), rc2, 1.0)
		_line(back_hand, back_hand + Vector2(-5.0 - hf, 2.0 + w1), rc2, 1.0)
		_line(back_hand + Vector2(-5.0 - hf, 2.0 + w1), back_hand + Vector2(-10.0 - hf * 1.4, 1.0 + w2), rc2, 0.9)

	if mounted:
		if camel:
			_camel(p, col, mono)
		elif drake:
			_drake(p, col, mono)
		elif elephant:
			_elephant(p, col, mono)
		elif reindeer:
			_reindeer(p, col, mono)
		elif fish:
			_fish(p, col, mono)
		elif gryphon:
			_gryphon(p, col, mono)
		else:
			_horse(p, col, mono)
	elif broom:
		_broom(hip, p, col, mono)
	# long hair flowing behind
	if long_hair:
		_poly([head + Vector2(0.5, -3.4), head + Vector2(-3.4, -1.5), head + Vector2(-5.5 - hf, 6.5),
			head + Vector2(-2.0 - hf * 0.5, 7.5), head + Vector2(-0.5, 1.5)], _c("hair", col, mono))
	if armored and weapon_type in ["bow", "tome"]:
		# an archer in plate slings a smaller tower shield across the back
		var bc := sh.lerp(hip, 0.4) - fwd * 4.0
		var bv := up * 6.0
		var bx := fwd * 3.0
		_poly([bc - bx + bv, bc + bx + bv, bc + bx - bv * 0.6, bc - bv * 1.05, bc - bx - bv * 0.6], _c("gold", col, mono))
		_poly([bc - bx * 0.7 + bv * 0.82, bc + bx * 0.7 + bv * 0.82, bc + bx * 0.7 - bv * 0.5,
			bc - bv * 0.86, bc - bx * 0.7 - bv * 0.5], _c("shield", col, mono))
		_line(bc + bv * 0.5, bc - bv * 0.5, _c("gold", col, mono), 1.0)
	if minotaur:
		# a thin bull's tail ending in a dark tuft
		var tsw2 := sin(t * 3.0) * 1.5
		var te := hip - fwd * 6.0 + Vector2(-hf * 0.3, 5.0 + tsw2)
		_line(hip - fwd * 1.5, te, _c("skin", col, mono), 0.9)
		_circ(te + Vector2(-0.3, 0.6), 1.3, _c("hair", col, mono))
	if werewolf:
		# bushy tail swinging behind the hips
		var tsw := sin(t * 4.0) * 1.2
		_poly([hip - fwd * 1.5, hip - fwd * 5.0 + Vector2(-hf * 0.3, 2.0 + tsw), hip - fwd * 10.0 + Vector2(-hf, 5.0 + tsw),
			hip - fwd * 8.5 + Vector2(-hf, 7.0 + tsw), hip - fwd * 3.0 + Vector2(0, 3.0)], _c("hair", col, mono))
	if (janissary or (musketeer and not musket_away)) and not p.get("musket", false):
		# the musket slung across the back, muzzle up over the shoulder
		var mtop := sh - fwd * 1.8 + up * 7.5
		var mbot := hip - fwd * 4.2 - up * 0.5
		_line(mtop, mtop.lerp(mbot, 0.62), _c("barrel", col, mono), 1.1)
		_line(mtop.lerp(mbot, 0.45), mbot, _c("stock", col, mono), 2.0)
	if ninja:
		# the empty scabbard slung across the back, its mouth over the shoulder
		_line(sh - fwd * 3.5 + up * 3.5, hip + fwd * 2.0 - up * 0.5, _c("saya", col, mono), 1.6)
		_line(sh - fwd * 3.5 + up * 3.5, sh - fwd * 3.0 + up * 2.6, _c("gold", col, mono), 2.0)
	# back arm
	_line(sh - fwd * 1.5, back_hand, _c("arm2", col, mono), 2.0 + bw * 0.4)
	if jester and not p.get("noweapon", false):
		var kd2 := Vector2.from_angle(deg_to_rad(float(p["sword"]) + 120.0))
		_dagger(back_hand, kd2, Vector2(-kd2.y, kd2.x), col, mono, 0)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if werewolf:
		_claws(back_hand + fwd * 0.8, col, mono)
	if corsair and p.get("pistol", false):
		_line(back_hand - fwd * 0.5, back_hand + fwd * 6.0 + up * 0.4, _c("gun", col, mono), 1.5)
		_line(back_hand, back_hand - fwd * 1.8 - up * 2.6, _c("grip", col, mono), 1.6)
		_circ(back_hand, 1.1, _c("skin", col, mono))
	if weapon_type == "bow":
		_circ(back_hand, 1.2, _c("skin", col, mono))
	if mounted or broom:
		# seated: only the near leg shows, thigh forward, shin down the flank
		var knee := hip + Vector2(4.5, 1.5)
		var foot := hip + Vector2(3.5, 7.5)
		_line(hip, knee, _c("pants", col, mono), 2.6)
		_line(knee, foot, _c("pants", col, mono), 2.4)
		if robe:
			_poly([hip - fwd * 3.0, hip + fwd * 3.2, knee + Vector2(1.5, 3.5), hip + Vector2(-4.5 - cf, 7.0)], _c("coat", col, mono))
		_boot(foot + Vector2(0, 1), _c("boots", col, mono))
	else:
		# back leg
		var bpk := "pants2" if jester else "pants"
		_line(hip, bk, _c(bpk, col, mono), 2.6 + lw)
		_line(bk, bf + Vector2(0, -1), _c(bpk, col, mono), 2.4 + lw)
		_boot(bf, _c("boots", col, mono))
		if musketeer:
			_line(bk.lerp(bf, 0.3), bf + Vector2(0, -1), _c("boots", col, mono), 2.6)
			_line(bk.lerp(bf, 0.3) - Vector2(1.7, 0), bk.lerp(bf, 0.3) + Vector2(1.7, 0), _c("boots", col, mono), 1.5)
		if jester:
			_curl_toe(bf, col, mono)
		# coat skirt (a robe reaches the ankles and covers both legs)
		var rl := 2.5 if robe else 0.0
		var fl := float(p.get("flare", 0.0))  # spinning lifts the hem outward
		var skirt := [hip - fwd * 3.2, hip + fwd * 3.2, hip + Vector2(4.5 + rl * 0.4 + fl, 7.5 + rl - fl * 0.5),
			hip + Vector2(-6.0 - cf - rl * 0.4 - fl, 8.5 + rl - fl * 0.5)]
		if jester:
			# a dagged hem: alternating red and gold points
			var hb := hip + Vector2(-6.0 - cf, 6.0)
			var hfr := hip + Vector2(4.5, 5.5)
			_poly([hip - fwd * 3.2, hip + fwd * 3.2, hfr, hb], _c("coat", col, mono))
			for i in 4:
				var u0 := float(i) / 4.0
				var u1 := float(i + 1) / 4.0
				var um := (u0 + u1) * 0.5
				_poly([hfr.lerp(hb, u0), hfr.lerp(hb, u1), hfr.lerp(hb, um) + Vector2(-cf * 0.2, 3.4)],
					_c("tunic" if i % 2 == 0 else "tunic2", col, mono))
		else:
			_poly(skirt, _c("coat", col, mono))
		# front leg
		_line(hip, fk, _c("pants", col, mono), 2.6 + lw)
		if pirate:
			# a wooden peg below the knee
			_line(fk, fk.lerp(ff, 0.25), _c("pants", col, mono), 2.4)
			_line(fk.lerp(ff, 0.2), ff + Vector2(0, -0.3), _c("peg", col, mono), 1.3)
			_line(fk.lerp(ff, 0.22) - Vector2(1.0, 0), fk.lerp(ff, 0.22) + Vector2(1.0, 0), _c("peg", col, mono), 1.0)
		else:
			_line(fk, ff + Vector2(0, -1), _c("pants", col, mono), 2.4 + lw)
		if gladiator:
			_line(fk.lerp(ff, 0.15), ff + Vector2(0, -1.8), _c("helm", col, mono), 2.9)  # bronze greave
		if armored:
			_circ(fk, 1.8, _c("helm", col, mono))  # knee cop
		if not pirate:
			_boot(ff, _c("boots", col, mono))
		if musketeer:
			_line(fk.lerp(ff, 0.3), ff + Vector2(0, -1), _c("boots", col, mono), 2.6)
			_line(fk.lerp(ff, 0.3) - Vector2(1.7, 0), fk.lerp(ff, 0.3) + Vector2(1.7, 0), _c("boots", col, mono), 1.5)
		if jester:
			_curl_toe(ff, col, mono)
		if robe:
			_poly(skirt, _c("coat", col, mono))
	# torso + coat back panel + belt
	_poly([hip - fwd * (2.6 + bw * 0.6), hip + fwd * (2.6 + bw * 0.6), sh + fwd * (3.0 + bw), sh - fwd * (3.0 + bw)], _c("tunic", col, mono))
	if cape:
		_poly([sh - fwd * 3.2, sh - fwd * 0.5, hip - fwd * 1.0, hip + Vector2(-6.0 - cf, 8.5), hip - fwd * 3.5], _c("coat", col, mono))
	_line(hip - fwd * (2.8 + bw * 0.6) + up, hip + fwd * (2.8 + bw * 0.6) + up, _c("belt", col, mono), 1.5)
	if reaper:
		# the robe hangs in tatters, its rags streaming behind
		var rg := _c("coat", col, mono)
		var w3 := sin(t * 5.0)
		_poly([hip - fwd * 1.0, hip + Vector2(-9.0 - cf * 1.4, 11.0 + w3), hip + Vector2(-5.0 - cf, 8.0)], rg)
		_poly([hip - fwd * 2.5, hip + Vector2(-13.0 - cf * 1.6, 6.5 + w3 * 1.3), hip + Vector2(-7.0 - cf, 5.0)], rg)
		_poly([sh - fwd * 2.5, sh + Vector2(-9.0 - cf * 1.2, 3.0 - w3), sh.lerp(hip, 0.5) - fwd * 3.0], rg)
	if dragoon:
		# a steel pauldron edged in gold
		_circ(sh + fwd * 0.3 + up * 0.3, 2.9, _c("helm", col, mono))
		_line(sh - fwd * 2.2 - up * 1.4, sh + fwd * 2.6 - up * 1.4, _c("gold", col, mono), 0.8)
	if musketeer:
		# the tabard: blue, hanging past the belt, a white cross on the front
		var tb2 := _c("tabard", col, mono)
		var cx2 := _c("cross", col, mono)
		_poly_safe([sh - fwd * (2.4 + bw * 0.6) + up * 0.3, sh + fwd * (2.8 + bw), hip + fwd * (2.8 + bw * 0.6) - up * 4.0,
			hip - fwd * (2.2 + bw * 0.5) - up * 4.5], tb2)
		var cc3 := sh.lerp(hip, 0.45) + fwd * 0.4
		_line(cc3 + up * 3.2, cc3 - up * 3.6, cx2, 1.0)
		_line(cc3 - fwd * 2.2 + up * 0.6, cc3 + fwd * 2.4 + up * 0.6, cx2, 1.0)
	if janissary:
		# a wide sash wound round the waist
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 1.4, hip + fwd * (3.0 + bw * 0.6) + up * 1.4, _c("belt", col, mono), 2.4)
		_line(hip - fwd * 1.5 + up * 1.2, hip - fwd * 3.2 + Vector2(-0.6 - hf * 0.2, 5.5), _c("belt", col, mono), 1.1)
	if pirate:
		# sailor's stripes across the shirt
		for i in 3:
			var sp2 := hip.lerp(sh, 0.3 + i * 0.25)
			var sw6 := 2.7 + bw * 0.6 + i * 0.12
			_line(sp2 - fwd * sw6, sp2 + fwd * sw6, _c("tunic2", col, mono), 0.9)
	if jester:
		# motley: the front half of the doublet in gold, then a white ruff
		_poly([hip, hip + fwd * (2.6 + bw * 0.6), sh + fwd * (3.0 + bw), sh], _c("tunic2", col, mono))
		_circ(sh.lerp(hip, 0.55) + fwd * 1.3, 0.7, _c("gold", col, mono))
		for i in 5:
			_circ(sh + up * 0.6 + Vector2.from_angle(lean + PI * (0.1 + i * 0.2)) * Vector2(3.2, 1.2), 1.2, _c("ruff", col, mono))
	if samurai:
		# white under-collar crossing the kimono front
		_line(sh + fwd * 0.4 + up * 0.4, sh.lerp(hip, 0.45) + fwd * 2.2, _c("collar", col, mono), 1.0)
	if mitre:
		# stole hanging down the front of the robe
		_line(sh + fwd * 1.8, hip + fwd * 2.2 + Vector2(0, 7.0), _c("gold", col, mono), 1.2)
	if armored:
		# pauldron, then the tower shield on the far arm, in front of the body
		_circ(sh + fwd * 0.3, 3.2, _c("helm", col, mono))
	if armored and not weapon_type in ["bow", "tome"]:
		var sc := back_hand
		var sv := up * 7.0
		var sx := fwd * 4.2
		_poly([sc - sx + sv, sc + sx + sv, sc + sx - sv * 0.6, sc - sv * 1.05, sc - sx - sv * 0.6], _c("gold", col, mono))
		_poly([sc - sx * 0.75 + sv * 0.85, sc + sx * 0.75 + sv * 0.85, sc + sx * 0.75 - sv * 0.5,
			sc - sv * 0.88, sc - sx * 0.75 - sv * 0.5], _c("shield", col, mono))
		_line(sc + sv * 0.55, sc - sv * 0.55, _c("gold", col, mono), 1.0)
		_line(sc - sx * 0.45 + sv * 0.15, sc + sx * 0.45 + sv * 0.15, _c("gold", col, mono), 1.0)
	if brigand:
		# a ragged fur pelt slung over the shoulders
		_circ(sh - fwd * 1.2 + up * 0.4, 3.4, _c("fur", col, mono))
		_circ(sh + fwd * 1.4 + up * 0.2, 2.4, _c("fur", col, mono))
	if corsair:
		# red sash knotted at the hip, its ends swinging
		var sw2 := sin(t * 4.0) * 0.8
		_line(hip - fwd * 1.0 + up, hip - fwd * 3.5 + Vector2(-1.0 - hf * 0.3, 5.0 + sw2), _c("sash", col, mono), 1.4)
		_line(hip - fwd * 0.5 + up, hip - fwd * 2.0 + Vector2(-0.5 - hf * 0.2, 6.5 - sw2), _c("sash", col, mono), 1.1)
	if gladiator:
		# wide bronze belt, a leather strap over the shoulder, then the small
		# round parma: bronze rim, painted face, boss
		_line(hip - fwd * (3.0 + bw * 0.6) + up * 1.2, hip + fwd * (3.0 + bw * 0.6) + up * 1.2, _c("helm", col, mono), 2.4)
		_line(sh - fwd * 2.4, hip + fwd * 2.2 + up * 2.0, _c("strap", col, mono), 0.9)
		var gc := back_hand
		_circ(gc, 4.9, _c("helm", col, mono))
		_circ(gc, 4.0, _c("shield", col, mono))
		_circ(gc, 1.6, _c("gold", col, mono))
		_circ(gc + Vector2(-0.4, -0.4), 0.6, _c("blade_hi", col, mono))
	if valkyrie:
		# a breastplate over the tunic, gold-rimmed
		var bp := hip.lerp(sh, 0.4)
		_poly([sh - fwd * (2.2 + bw * 0.6), sh + fwd * (3.2 + bw), bp + fwd * (3.0 + bw * 0.8), bp - fwd * (1.8 + bw * 0.5)], _c("plate", col, mono))
		_line(bp - fwd * (1.8 + bw * 0.5), bp + fwd * (3.0 + bw * 0.8), _c("gold", col, mono), 0.7)
		_line(sh + up * 0.2 - fwd * 1.0, sh + up * 0.2 + fwd * 2.6, _c("gold", col, mono), 0.6)
	if shamshir:
		# a round shield: brass rim, painted face with a star of brass rays, boss
		var rc2 := back_hand
		_circ(rc2, 5.4, _c("gold", col, mono))
		_circ(rc2, 4.6, _c("shield", col, mono))
		for i in 8:
			_line(rc2 + Vector2.from_angle(i * TAU / 8.0) * 1.6, rc2 + Vector2.from_angle(i * TAU / 8.0) * 4.2, _c("shield2", col, mono), 0.6)
		_circ(rc2, 1.6, _c("gold", col, mono))
		_circ(rc2 + Vector2(-0.4, -0.4), 0.6, _c("blade_hi", col, mono))
	if viking:
		# fur collar, then the round shield: iron rim, painted boards, iron boss
		_circ(sh - fwd * 0.8 + up * 0.5, 3.0, _c("fur", col, mono))
		var rc := back_hand
		_circ(rc, 6.4, _c("rim", col, mono))
		_circ(rc, 5.5, _c("shield", col, mono))
		var q := Vector2(3.9, 3.9).rotated(_rot)
		_line(rc - q, rc + q, _c("shield2", col, mono), 2.2)
		_line(rc - Vector2(-q.y, q.x), rc + Vector2(-q.y, q.x), _c("shield2", col, mono), 2.2)
		_circ(rc, 1.8, _c("helm", col, mono))
		_circ(rc + Vector2(-0.5, -0.5), 0.7, _c("blade_hi", col, mono))
	# head
	_circ(head, 3.3, _c("skin", col, mono))
	if armored:
		# closed great-helm with a visor slit and a crest
		_poly([head + Vector2(-2.0, -3.8), head + Vector2(-7.0 - hf, -1.0), head + Vector2(-2.6, -1.8)], _c("band", col, mono))
		_circ(head + Vector2(-0.2, -0.3), 3.9, _c("helm", col, mono))
		_poly([head + Vector2(-3.4, 0.0), head + Vector2(3.9, -0.6), head + Vector2(3.6, 3.6), head + Vector2(-2.8, 3.8)], _c("helm", col, mono))
		_line(head + Vector2(0.3, 0.2), head + Vector2(3.8, -0.1), _c("eye", col, mono), 1.0)
		if horns:
			# a curved horn on each side of the helm, the far one darker
			var hc := _c("horn", col, mono)
			_line(head + Vector2(-2.6, -2.6), head + Vector2(-5.0, -6.0), hc.darkened(0.25), 1.6)
			_line(head + Vector2(-5.0, -6.0), head + Vector2(-3.6, -9.0), hc.darkened(0.25), 1.1)
			_line(head + Vector2(1.6, -3.2), head + Vector2(3.6, -6.8), hc, 1.7)
			_line(head + Vector2(3.6, -6.8), head + Vector2(2.4, -9.8), hc, 1.1)
	elif mitre:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.2, -2.4), head + Vector2(3.0, -2.8), head + Vector2(2.6, -7.6),
			head + Vector2(0.3, -5.8), head + Vector2(-2.3, -8.6)], _c("helm", col, mono))
		_line(head + Vector2(-3.2, -2.6), head + Vector2(3.0, -3.0), _c("gold", col, mono), 1.2)
		_line(head + Vector2(0.1, -3.4), head + Vector2(-0.1, -6.2), _c("gold", col, mono), 0.9)
		_line(head + Vector2(-1.0, -5.0), head + Vector2(1.0, -5.2), _c("gold", col, mono), 0.9)
	elif top_hat:
		# hair, then a tall silk hat with a band, tipped back a touch
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.0, -2.6), head + Vector2(2.6, -3.2), head + Vector2(2.0, -10.0), head + Vector2(-3.4, -9.4)], _c("helm", col, mono))
		_line(head + Vector2(-3.0, -3.8), head + Vector2(2.5, -4.4), _c("band", col, mono), 1.3)
		_line(head + Vector2(-5.2, -2.4), head + Vector2(4.6, -3.4), _c("helm", col, mono), 1.4)
	elif witch_hat:
		# hair, then a wide brim and a tall cone that bends back in the wind
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-3.6, -2.2), head + Vector2(3.4, -3.0), head + Vector2(-0.6, -6.0),
			head + Vector2(-5.0 - hf * 0.6, -12.0), head + Vector2(-2.6, -5.5)], _c("helm", col, mono))
		_line(head + Vector2(-3.3, -3.0), head + Vector2(3.0, -3.6), _c("band", col, mono), 1.2)
		_line(head + Vector2(-6.5, -2.0), head + Vector2(6.2, -3.2), _c("helm", col, mono), 1.4)
	elif samurai:
		# topknot folded forward over the crown, a headband with streaming tails
		var hc4 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -1.0), 3.0, hc4)
		_line(head + Vector2(-1.2, -3.6), head + Vector2(1.6, -4.8), hc4, 1.6)
		_circ(head + Vector2(-0.9, -3.8), 0.8, _c("band", col, mono))
		var bc2 := _c("band", col, mono)
		_line(head + Vector2(-3.2, -1.4), head + Vector2(3.1, -1.8), bc2, 1.1)
		_line(head + Vector2(-3.0, -1.2), head + Vector2(-7.5 - hf, 0.5 + sin(t * 6.0)), bc2, 1.0)
		_line(head + Vector2(-3.0, -1.0), head + Vector2(-6.5 - hf, 2.5 + sin(t * 6.0 + 1.0)), bc2, 0.9)
	elif minotaur:
		# a bull's head that tilts with her lunge: ear, forelock, muzzle with a
		# gold nose ring, and two curving horns, the far one darker
		var lr := lean * 0.6
		var H := func(v: Vector2) -> Vector2: return head + v.rotated(lr)
		var fur := _c("skin", col, mono)
		var hn := _c("horn", col, mono)
		# a lyre of horns: the near one sweeps back then hooks up and forward,
		# the far one sweeps forward then hooks up and back
		var hseg := [Vector2(-0.4, -3.0), Vector2(-3.0, -4.6), Vector2(-3.4, -7.4), Vector2(-1.4, -9.4)]
		var fseg := [Vector2(1.0, -3.0), Vector2(3.6, -4.4), Vector2(4.4, -7.0), Vector2(3.0, -9.0)]
		for i in 3:
			_line(H.call(fseg[i]), H.call(fseg[i + 1]), hn.darkened(0.3), 1.7 - i * 0.45)
		_poly([H.call(Vector2(-2.4, -1.4)), H.call(Vector2(-6.2, -0.2)), H.call(Vector2(-2.8, 0.8))], fur)
		_circ(H.call(Vector2(0, 0)), 3.7, fur)
		_poly([H.call(Vector2(1.4, -1.4)), H.call(Vector2(5.8, -0.2)), H.call(Vector2(6.2, 3.0)), H.call(Vector2(1.4, 3.8))], _c("muzzle", col, mono))
		_poly([H.call(Vector2(-1.2, -3.4)), H.call(Vector2(1.6, -3.2)), H.call(Vector2(0.4, -1.2))], _c("hair", col, mono))
		for i in 3:
			_line(H.call(hseg[i]), H.call(hseg[i + 1]), hn, 2.0 - i * 0.5)
		if not mono:
			_circ(H.call(Vector2(5.4, 1.0)), 0.5, Color(0.15, 0.08, 0.06, col.a))
			_line(H.call(Vector2(1.0, -1.4)), H.call(Vector2(2.6, -1.6)), Color(0.1, 0.05, 0.05, col.a), 0.5)
		_circ(H.call(Vector2(5.9, 3.2)), 1.0, _c("gold", col, mono))
		_circ(H.call(Vector2(5.9, 3.2)), 0.45, _c("muzzle", col, mono))
		_tip = _tp(H.call(fseg[3]))
	elif musketeer and not p.get("doff", false):
		# goatee and mustache, then the wide-brimmed hat with a sweeping plume
		var mh2 := _c("hair", col, mono)
		_line(head + Vector2(1.8, 1.3), head + Vector2(3.9, 2.0), mh2, 0.8)
		_line(head + Vector2(2.4, 2.4), head + Vector2(2.8, 4.0), mh2, 0.9)
		_musk_hat(head + Vector2(-0.2, -2.0), col, mono, hf)
	elif musketeer:
		_line(head + Vector2(1.8, 1.3), head + Vector2(3.9, 2.0), _c("hair", col, mono), 0.8)
		_line(head + Vector2(2.4, 2.4), head + Vector2(2.8, 4.0), _c("hair", col, mono), 0.9)
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_musk_hat(back_hand + Vector2(0, -1.0), col, mono, hf)
	elif janissary:
		# the bork: a tall white felt cap folding back into a long flap down the
		# back, a gold band and a brass plume-holder at the brow; a mustache
		var bk2 := _c("helm", col, mono)
		_poly([head + Vector2(-0.8, -8.8), head + Vector2(-2.8, -9.0), head + Vector2(-6.4 - hf * 0.5, -2.0 + sin(t * 4.0) * 0.5),
			head + Vector2(-5.8 - hf * 0.5, 3.4), head + Vector2(-3.4, 1.0), head + Vector2(-2.6, -4.0)], bk2.darkened(0.1))
		_poly([head + Vector2(-3.2, -1.2), head + Vector2(3.0, -1.8), head + Vector2(2.4, -6.6), head + Vector2(0.4, -9.6),
			head + Vector2(-2.2, -8.8), head + Vector2(-2.8, -4.0)], bk2)
		_line(head + Vector2(-3.2, -1.5), head + Vector2(3.0, -2.1), _c("gold", col, mono), 1.3)
		_poly([head + Vector2(1.2, -2.0), head + Vector2(2.6, -2.2), head + Vector2(2.3, -6.4), head + Vector2(1.6, -6.4)], _c("gold", col, mono))
		var mh := _c("hair", col, mono)
		_line(head + Vector2(1.8, 1.3), head + Vector2(4.4, 2.4), mh, 0.9)
		_line(head + Vector2(1.8, 1.3), head + Vector2(0.0, 2.6), mh, 0.8)
	elif valkyrie:
		# two braids hanging behind, a silver cap with a nasal, and a white
		# wing swept back off the side of the helm
		var hv := _c("hair", col, mono)
		for b in 2:
			for k in 4:
				_circ(head + Vector2(-2.4 - b * 1.1 - k * (0.3 + hf * 0.12), 1.0 + k * 1.5 + b * 0.3), 0.95 - k * 0.08, hv)
		_circ(head + Vector2(-0.9, -0.8), 3.0, hv)
		var hm2 := _c("helm", col, mono)
		_poly([head + Vector2(-3.5, -0.8), head + Vector2(3.4, -1.6), head + Vector2(2.6, -3.9), head + Vector2(-0.4, -4.7),
			head + Vector2(-3.1, -3.3)], hm2)
		_line(head + Vector2(-3.5, -0.9), head + Vector2(3.4, -1.7), _c("gold", col, mono), 0.9)
		_line(head + Vector2(2.4, -1.6), head + Vector2(2.7, 1.0), hm2, 0.9)
		var wc2 := _c("wing", col, mono)
		_poly([head + Vector2(-1.0, -3.2), head + Vector2(-4.0 - hf * 0.3, -9.0), head + Vector2(-4.4, -6.0),
			head + Vector2(-7.0 - hf * 0.3, -6.8), head + Vector2(-5.0, -4.0), head + Vector2(-7.2 - hf * 0.3, -3.6),
			head + Vector2(-2.6, -1.6)], wc2)
		_line(head + Vector2(-1.4, -2.6), head + Vector2(-4.2 - hf * 0.3, -8.0), wc2.darkened(0.15), 0.5)
	elif shamshir:
		# a white turban, its tail streaming, with a red jewel at the front
		var tb := _c("helm", col, mono)
		_line(head + Vector2(-3.0, -1.6), head + Vector2(-7.6 - hf, 0.6 + sin(t * 6.0)), tb, 1.3)
		_circ(head + Vector2(-0.5, -1.8), 3.5, tb)
		_poly([head + Vector2(-3.9, -1.2), head + Vector2(3.5, -2.0), head + Vector2(2.4, -5.6), head + Vector2(-0.8, -6.6),
			head + Vector2(-3.7, -4.6)], tb)
		_line(head + Vector2(-3.6, -2.8), head + Vector2(3.1, -3.6), tb.darkened(0.18), 0.6)
		_line(head + Vector2(-2.8, -4.6), head + Vector2(2.2, -5.0), tb.darkened(0.18), 0.6)
		_circ(head + Vector2(2.9, -2.9), 0.9, _c("gem", col, mono))
	elif dragoon:
		# a dragon-crested helm: swept-back fins, a snouted visor with a slit,
		# a chin guard and a gold ridge
		var hm := _c("helm", col, mono)
		var dg2 := _c("gold", col, mono)
		_poly([head + Vector2(-1.5, -3.2), head + Vector2(-8.4 - hf * 0.4, -5.6), head + Vector2(-3.6, -1.4)], dg2)
		_poly([head + Vector2(-2.2, -1.4), head + Vector2(-8.6 - hf * 0.4, -1.2), head + Vector2(-3.4, 0.4)], dg2.darkened(0.3))
		_circ(head + Vector2(-0.3, -0.6), 3.7, hm)
		_poly([head + Vector2(0.8, -2.9), head + Vector2(5.8, -0.6), head + Vector2(4.8, 1.2), head + Vector2(1.0, 0.8)], hm)
		_poly([head + Vector2(-1.2, 0.8), head + Vector2(3.6, 1.0), head + Vector2(2.6, 3.4), head + Vector2(-0.6, 3.4)], hm)
		_line(head + Vector2(1.6, -0.5), head + Vector2(4.8, -0.1), _c("eye", col, mono), 0.7)
		_line(head + Vector2(-2.8, -3.6), head + Vector2(2.4, -3.2), dg2, 0.9)
	elif pirate:
		# scruffy beard, a polka-dot bandana knotted behind, a gold earring,
		# and a patch over the near eye
		var hc6 := _c("hair", col, mono)
		_poly([head + Vector2(-1.4, 0.6), head + Vector2(3.6, 0.6), head + Vector2(3.4, 3.4), head + Vector2(1.4, 5.2),
			head + Vector2(-0.6, 4.2), head + Vector2(-1.8, 2.6)], hc6)
		var bd := _c("band", col, mono)
		_line(head + Vector2(-3.0, -1.2), head + Vector2(-7.0 - hf, 0.4 + sin(t * 6.0)), bd, 1.1)
		_line(head + Vector2(-3.0, -0.8), head + Vector2(-6.0 - hf, 2.4 + sin(t * 6.0 + 1.0)), bd, 1.0)
		_poly([head + Vector2(-3.5, -0.4), head + Vector2(3.5, -1.4), head + Vector2(2.6, -3.6),
			head + Vector2(-0.4, -4.1), head + Vector2(-3.2, -2.8)], bd)
		_circ(head + Vector2(-1.4, -2.4), 0.5, _c("ruff", col, mono))
		_circ(head + Vector2(1.4, -2.8), 0.5, _c("ruff", col, mono))
		_circ(head + Vector2(-0.8, 1.6), 0.6, _c("gold", col, mono))
		_line(head + Vector2(-3.2, -1.8), head + Vector2(2.0, -0.4), _c("patch", col, mono), 0.5)
		_circ(head + Vector2(2.0, -0.3), 1.0, _c("patch", col, mono))
	elif jester:
		# a two-pointed cap with a bell on each tip, the points flopping as
		# the jester moves; white face paint with a red diamond under the eye
		var sw5 := sin(t * 5.0)
		var cr := _c("tunic", col, mono)
		var cg := _c("tunic2", col, mono)
		var bt1 := head + Vector2(-8.0 - hf * 0.8, -1.0 + sw5 * 0.8)
		var bt2 := head + Vector2(6.4 + hf * 0.15, -4.4 - sw5 * 0.6)
		_poly([head + Vector2(-2.8, -1.8), head + Vector2(-0.2, -3.8), head + Vector2(-5.5 - hf * 0.5, -6.6 + sw5 * 0.4), bt1], cr)
		_poly([head + Vector2(-0.6, -3.8), head + Vector2(2.9, -2.4), bt2, head + Vector2(3.6, -8.2 - sw5 * 0.3)], cg)
		_circ(bt1, 1.1, _c("gold", col, mono))
		_circ(bt2, 1.1, _c("gold", col, mono))
		_line(head + Vector2(-3.4, -1.6), head + Vector2(3.4, -2.2), _c("gold", col, mono), 1.1)
		if not mono:
			_poly([head + Vector2(1.6, 0.3), head + Vector2(2.2, 1.2), head + Vector2(1.6, 2.4), head + Vector2(1.0, 1.2)], Color(0.8, 0.1, 0.2, col.a))
			_line(head + Vector2(2.0, 2.6), head + Vector2(3.4, 2.1), Color(0.75, 0.1, 0.2, col.a), 0.6)
	elif ninja:
		# headband knotted behind with two streaming tails, then the hood wrap
		# with only a slit of face showing
		var bc3 := _c("band", col, mono)
		_line(head + Vector2(-3.0, -1.0), head + Vector2(-8.0 - hf, 0.0 + sin(t * 6.0)), bc3, 1.0)
		_line(head + Vector2(-3.0, -0.6), head + Vector2(-7.0 - hf, 2.0 + sin(t * 6.0 + 1.0)), bc3, 0.9)
		_circ(head + Vector2(-0.3, -0.3), 3.7, _c("helm", col, mono))
		_poly([head + Vector2(0.4, -1.5), head + Vector2(3.8, -1.8), head + Vector2(3.7, -0.1), head + Vector2(0.5, 0.1)], _c("skin", col, mono))
		_line(head + Vector2(-3.4, -2.4), head + Vector2(3.0, -2.8), bc3, 0.9)
	elif psychic:
		# hair lifting off the scalp in the psychic field; a circlet with a gem
		var hc5 := _c("hair", col, mono)
		var fl2 := sin(t * 3.0)
		_poly([head + Vector2(-2.8, -1.5), head + Vector2(-6.5 - hf * 0.3, -5.0 + fl2), head + Vector2(-3.0, -4.0),
			head + Vector2(-2.6, -7.2 - fl2 * 0.5), head + Vector2(-0.6, -4.6), head + Vector2(1.0, -6.6 + fl2),
			head + Vector2(2.6, -2.6)], hc5)
		_circ(head + Vector2(-0.9, -1.0), 3.0, hc5)
		_line(head + Vector2(-3.2, -2.0), head + Vector2(3.1, -2.4), _c("gold", col, mono), 0.9)
		_circ(head + Vector2(2.7, -2.4), 0.9, _c("gem", col, mono))
	elif reaper:
		# a deep cowl drooping into a point; a bare skull looks out of it
		var hd := _c("helm", col, mono)
		var bone := _c("skin", col, mono)
		_poly([head + Vector2(-1.5, -3.8), head + Vector2(-8.5 - hf * 0.6, 2.0 + sin(t * 5.0) * 0.6), head + Vector2(-3.5, 2.8)], hd)
		_circ(head + Vector2(-0.5, -0.4), 4.1, hd)
		_circ(head + Vector2(1.4, 0.4), 2.4, bone)
		_poly([head + Vector2(0.4, 1.8), head + Vector2(3.6, 1.6), head + Vector2(3.2, 3.4), head + Vector2(0.8, 3.5)], bone)
		if not mono:
			_circ(head + Vector2(1.9, -0.2), 1.0, Color(0.04, 0.02, 0.06, col.a))
			_line(head + Vector2(1.0, 2.5), head + Vector2(3.3, 2.3), Color(0.25, 0.2, 0.22, col.a), 0.5)
		_line(head + Vector2(-1.2, -3.9), head + Vector2(3.4, -2.2), hd, 1.4)
	elif hood:
		# pointed hood falling back, face framed in front, a wisp of fringe
		_circ(head + Vector2(-0.5, -0.6), 3.8, _c("helm", col, mono))
		_poly([head + Vector2(-2.0, -3.4), head + Vector2(-7.5 - hf * 0.5, 0.5), head + Vector2(-3.6, 0.8)], _c("helm", col, mono))
		_circ(head + Vector2(1.4, 0.8), 2.0, _c("skin", col, mono))
		_line(head + Vector2(0.2, -1.6), head + Vector2(2.8, -1.0), _c("hair", col, mono), 1.0)
	elif werewolf:
		# shaggy mane, pointed ears, long snout; the jaw drops with "maw"
		var fur := _c("skin", col, mono)
		var mn := _c("hair", col, mono)
		var m := float(p.get("maw", 0.0))
		_poly([head + Vector2(-1.5, -3.4), head + Vector2(-7.0 - hf, 0.5), head + Vector2(-5.0 - hf * 0.5, 4.5),
			head + Vector2(-1.0, 3.5)], mn)
		_poly([head + Vector2(-2.6, -2.0), head + Vector2(-2.0, -7.2), head + Vector2(0.2, -2.8)], mn)
		_poly([head + Vector2(0.2, -2.8), head + Vector2(1.6, -7.0), head + Vector2(2.6, -2.2)], fur)
		_circ(head + Vector2(0.4, -0.2), 3.3, fur)
		if m > 0.2 and not mono:
			_poly([head + Vector2(2.2, 0.8), head + Vector2(7.2, 0.6), head + Vector2(6.4, 1.6 + m * 2.4)], Color(0.45, 0.08, 0.1, col.a))
			for i in 2:
				var tx := head + Vector2(4.2 + i * 1.8, 0.6)
				_poly([tx, tx + Vector2(0.9, 0), tx + Vector2(0.45, 1.6)], Color(1, 0.98, 0.9, col.a))
		_poly([head + Vector2(1.6, -1.8), head + Vector2(7.6, -0.6), head + Vector2(7.6, 0.7), head + Vector2(2.0, 0.9)], fur)
		_circ(head + Vector2(7.4, -0.4), 0.7, _c("mane", col, mono))
		_poly([head + Vector2(2.0, 1.2), head + Vector2(6.6, 1.2 + m * 2.0), head + Vector2(6.0, 2.2 + m * 2.4), head + Vector2(1.6, 2.8)], _c("belly", col, mono))
		_line(head + Vector2(0.6, -1.6), head + Vector2(2.8, -1.3), mn, 0.9)
	elif brigand:
		# shaved scalp with a topknot, heavy brow, a big shaggy beard
		_circ(head + Vector2(-0.4, -0.6), 3.5, _c("skin", col, mono))
		_line(head + Vector2(-1.0, -3.8), head + Vector2(-3.5 - hf * 0.4, -6.0), _c("hair", col, mono), 1.6)
		_circ(head + Vector2(-0.8, -3.8), 1.2, _c("band", col, mono))
		_poly([head + Vector2(-1.6, 1.0), head + Vector2(3.8, 0.6), head + Vector2(3.0, 4.0),
			head + Vector2(0.6, 6.4), head + Vector2(-1.8, 3.4)], _c("hair", col, mono))
		_line(head + Vector2(0.6, -1.4), head + Vector2(3.4, -1.0), _c("hair", col, mono), 0.9)
	elif corsair:
		# hair tied back, gold earring, then a black tricorn with gold trim
		var hc3 := _c("hair", col, mono)
		_circ(head + Vector2(-0.9, -0.6), 3.0, hc3)
		_line(head + Vector2(-2.8, 0.8), head + Vector2(-5.0 - hf * 0.4, 3.0), hc3, 1.4)
		_circ(head + Vector2(-0.6, 1.6), 0.8, _c("gold", col, mono))
		_poly([head + Vector2(-5.8, -1.8), head + Vector2(-2.0, -3.0), head + Vector2(2.0, -3.2),
			head + Vector2(5.6, -2.2), head + Vector2(2.4, -4.0), head + Vector2(0.8, -6.6),
			head + Vector2(-1.8, -6.0), head + Vector2(-3.6, -4.0)], _c("helm", col, mono))
		_line(head + Vector2(-5.8, -1.9), head + Vector2(5.6, -2.3), _c("gold", col, mono), 0.9)
	elif gladiator:
		# a tall red crest sweeping back, bronze bowl and brim, grille visor
		var hm := _c("helm", col, mono)
		_poly([head + Vector2(-0.5, -4.0), head + Vector2(2.6, -6.0), head + Vector2(1.0, -8.6),
			head + Vector2(-3.5, -8.6 - hf * 0.2), head + Vector2(-6.8 - hf * 0.6, -5.4), head + Vector2(-3.0, -3.8)], _c("band", col, mono))
		_circ(head + Vector2(-0.3, -0.6), 3.7, hm)
		_line(head + Vector2(-5.0, -0.4), head + Vector2(4.6, -1.4), hm, 1.3)
		_poly([head + Vector2(0.6, -1.4), head + Vector2(4.0, -1.7), head + Vector2(3.8, 3.0), head + Vector2(0.8, 3.2)], _c("grille", col, mono))
		_line(head + Vector2(1.9, -1.5), head + Vector2(1.9, 3.1), hm, 0.5)
		_line(head + Vector2(3.0, -1.6), head + Vector2(3.0, 3.0), hm, 0.5)
		_line(head + Vector2(0.7, 1.0), head + Vector2(3.9, 0.9), hm, 0.5)
	elif viking:
		# a thick braid down the back, then a conical iron helm with a nasal
		var hc2 := _c("hair", col, mono)
		_line(head + Vector2(-2.6, 0.5), head + Vector2(-3.8 - hf * 0.3, 4.5), hc2, 1.8)
		_line(head + Vector2(-3.8 - hf * 0.3, 4.5), head + Vector2(-4.2 - hf * 0.6, 9.0), hc2, 1.5)
		_circ(head + Vector2(-4.2 - hf * 0.6, 9.4), 0.9, _c("band", col, mono))
		_circ(head + Vector2(-0.9, -0.4), 3.0, hc2)
		_poly([head + Vector2(-3.7, -1.0), head + Vector2(3.6, -1.6), head + Vector2(2.4, -4.2),
			head + Vector2(-0.2, -6.6), head + Vector2(-3.0, -4.0)], _c("helm", col, mono))
		_line(head + Vector2(-3.8, -1.2), head + Vector2(3.8, -1.8), _c("gold", col, mono), 1.1)
		_line(head + Vector2(-0.2, -6.2), head + Vector2(-0.6, -1.6), _c("gold", col, mono), 0.8)
		_line(head + Vector2(2.9, -1.6), head + Vector2(3.1, 1.2), _c("helm", col, mono), 1.1)
	elif helmet:
		# plume, steel cap with brim, open face
		_poly([head + Vector2(-0.5, -4.2), head + Vector2(-6.5 - hf, -3.0), head + Vector2(-1.5, -2.4)], _c("band", col, mono))
		_circ(head + Vector2(-0.4, -0.8), 3.5, _c("helm", col, mono))
		_line(head + Vector2(-3.8, 0.2), head + Vector2(3.6, -0.6), _c("helm", col, mono), 1.4)
		_circ(head + Vector2(1.3, 0.9), 1.9, _c("skin", col, mono))
	else:
		_circ(head + Vector2(-0.9, -1.0), 3.0, _c("hair", col, mono))
		_poly([head + Vector2(-1, -3.6), head + Vector2(2.8, -2.2), head + Vector2(1.2, -0.8)], _c("hair", col, mono))
		_line(head + Vector2(-3.0, -1.6), head + Vector2(3.0, -1.6), _c("band", col, mono), 1.0)
	if pirate and not parrot_away:
		# the parrot riding the back shoulder, bobbing
		var pp := sh - fwd * 3.8 + up * 1.6 + Vector2(0, sin(t * 4.0) * 0.25)
		_line(pp + Vector2(-0.8, 0.8), pp + Vector2(-2.6, 5.0), _c("parrot2", col, mono), 1.1)
		_poly([pp + Vector2(-1.6, 1.4), pp + Vector2(1.2, 1.0), pp + Vector2(1.2, -1.2), pp + Vector2(-1.0, -1.4)], _c("parrot", col, mono))
		_line(pp + Vector2(-1.2, -0.6), pp + Vector2(0.6, 0.8), _c("parrot", col, mono).darkened(0.3), 0.8)
		_circ(pp + Vector2(0.6, -2.0), 1.25, _c("parrot2", col, mono))
		_poly([pp + Vector2(1.6, -2.5), pp + Vector2(2.8, -1.7), pp + Vector2(1.7, -1.2)], _c("beak", col, mono))
		if not mono:
			draw_rect(Rect2(_tp(pp + Vector2(0.7, -2.5)), Vector2(1, 1)), Color(0.05, 0.05, 0.05, col.a))
	if domino:
		# white domino mask across the eyes, the eye glinting through
		_poly([head + Vector2(-1.0, -1.6), head + Vector2(3.8, -1.9), head + Vector2(3.6, 0.4), head + Vector2(-0.8, 0.6)], _c("mask", col, mono))
	if mask:
		# mask over nose and mouth, knotted behind with two trailing ends
		var mc := _c("mask" if pal.has("mask") else "band", col, mono)
		_poly([head + Vector2(-2.6, 0.4), head + Vector2(3.6, 0.2), head + Vector2(3.2, 3.2), head + Vector2(-2.2, 3.4)], mc)
		_line(head + Vector2(-2.8, 1.2), head + Vector2(-8.0 - hf, 2.5 + sin(t * 6.0)), mc, 1.2)
		_line(head + Vector2(-2.8, 1.8), head + Vector2(-7.0 - hf, 4.5 + sin(t * 6.0 + 1.0)), mc, 1.0)
	if not mono and not armored and not pirate and not dragoon:
		draw_rect(Rect2(_tp(head + Vector2(1.6, -0.4)), Vector2(1, 1)), _c("eye", col, mono))
	if (janissary or musketeer) and p.get("musket", false):
		_musket(hand, sw_d, perp, col, mono, bool(p.get("butt", false)), bool(p.get("match", false)))
	elif p.get("noweapon", false):
		_tip = _tp(hand)
	elif weapon_type == "tome" and wand:
		_wand(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "tome":
		_tome(hand, bool(p.get("open", false)), col, mono)
	elif weapon_type == "staff":
		_staff(hand, sw_d, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "bow":
		_bow(hand, back_hand, sw_d, perp, col, mono, bool(p.get("nock", false)))
	elif weapon_type == "spear":
		_spear(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe" and psychic:
		# held by the mind: the axe hangs in the air ahead of the open palm,
		# tethered to it by faint wavering strands
		var fp := hand + sw_d * 6.0 + perp * sin(t * 4.0) * 0.6
		if not mono:
			var pc: Color = pal["gem"]
			pc.a = col.a * (0.5 + 0.2 * sin(t * 8.0))
			for i in 3:
				var w4 := perp * sin(t * 9.0 + i * 2.0) * 0.9
				_line(hand.lerp(fp, i / 3.0) + w4, hand.lerp(fp, (i + 0.6) / 3.0) - w4, pc, 0.8)
			pc.a = col.a * 0.22
			_circ(fp + sw_d * 11.0 + perp * 3.0, 5.5, pc)
		_axe(fp, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "axe":
		_axe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "dagger":
		_dagger(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "holystaff":
		_holystaff(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "rapier":
		_rapier(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "horn":
		pass  # the horns are the weapon; _tip was set at the head
	elif weapon_type == "flail":
		_flail(hand, sw_d, p, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "scythe":
		_scythe(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "claw":
		_talons(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	elif weapon_type == "katana":
		_saya(saya_m, saya_d, col, mono)
		if sheathed:
			var g := _c("gold", col, mono)
			if tsuba.distance_to(saya_m) > 0.5:
				_line(saya_m, tsuba, _c("blade", col, mono), 1.6)
			_line(tsuba - saya_d * 0.6, tsuba - saya_d * 5.0, _c("grip", col, mono), 1.9)
			_circ(tsuba, 1.4, g)
			_tip = _tp(saya_m)  # a glint at the scabbard mouth before the draw
		else:
			_katana(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	else:
		_sword(hand, sw_d, perp, col, mono, int(p.get("echo", 0)))
	if psychic and not mono:
		# motes of the psychic field circling the body
		var mc2: Color = pal["gem"]
		mc2.a = col.a * 0.8
		for i in 3:
			var ang := t * 2.5 + i * TAU / 3.0
			_circ(hip.lerp(sh, 0.5) + Vector2(cos(ang) * 9.0, sin(ang) * 3.5 - 2.0), 0.7, mc2)
	# front arm + hand
	_line(sh + fwd * 0.5, hand, _c("arm", col, mono), 2.2 + bw * 0.4)
	_circ(hand, 1.3 + bw * 0.2, _c("skin", col, mono))


func _axe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# haft, then a flared head on the cutting side (+perp) and a back spike
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 13.0, ec, 2.0)
	_line(hand - sw_d * 3.0, hand + sw_d * 13.0, _c("grip", col, mono), 1.8)
	var T := hand + sw_d * 11.0
	_poly([T - sw_d * 2.5 + perp * 0.8, T + sw_d * 1.5 + perp * 0.8, T + sw_d * 3.5 + perp * 5.5, T - sw_d * 4.5 + perp * 5.5], _c("blade", col, mono))
	_poly([T - sw_d * 1.2 - perp * 0.8, T + sw_d * 1.2 - perp * 0.8, T - perp * 3.0], _c("blade", col, mono))
	if not mono:
		_line(T + sw_d * 3.2 + perp * 5.2, T - sw_d * 4.2 + perp * 5.2, _c("blade_hi", col, mono), 0.8)
	_tip = _tp(T + perp * 3.0)


func _wand(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	var d := Vector2(1, -0.55).normalized()
	_line(hand - d * 1.5, hand + d * 7.5, _c("grip", col, mono), 1.2)
	var tip := hand + d * 8.0
	if open and not mono:
		draw_circle(_tp(tip), 3.5, Color(0.85, 0.5, 1.0, 0.35 * col.a))
	_circ(tip, 1.0, _c("gold", col, mono))
	_tip = _tp(tip)


## A flying broom under the rider: the stick runs beneath the hip, the
## bristles fan out behind and flutter faster in flight.
func _broom(hip: Vector2, p: Dictionary, col: Color, mono: bool) -> void:
	var fly: bool = p.get("gallop", false)
	var fl := sin(t * (20.0 if fly else 6.0)) * (1.5 if fly else 0.6)
	var a := hip + Vector2(13, -0.5)
	var b := hip + Vector2(-12, 2.0)
	_line(a, b, _c("grip", col, mono), 1.6)
	var sc := _c("straw", col, mono)
	_poly([b + Vector2(1, -1.5), b + Vector2(1, 1.5), b + Vector2(-8, 4.0 + fl), b + Vector2(-10, 1.0 + fl * 0.5),
		b + Vector2(-9, -2.5 + fl * 0.3)], sc)
	_line(b + Vector2(0.5, -1.8), b + Vector2(0.5, 1.8), _c("band", col, mono), 1.2)
	if not mono:
		_line(b + Vector2(-2, 0), b + Vector2(-8, 1.5 + fl * 0.5), sc.darkened(0.25), 0.8)


func _tome(hand: Vector2, open: bool, col: Color, mono: bool) -> void:
	if open:
		if not mono:
			draw_circle(_tp(hand + Vector2(0.5, -1)), 6.0, Color(1, 1, 0.8, 0.25 * col.a))
		_poly([hand + Vector2(-4.5, -2.6), hand + Vector2(5.5, -2.6), hand + Vector2(5.5, 2.4), hand + Vector2(-4.5, 2.4)], _c("grip", col, mono))
		_poly([hand + Vector2(-3.8, -2.0), hand + Vector2(0.5, -1.0), hand + Vector2(0.5, 1.8), hand + Vector2(-3.8, 1.4)], _c("blade", col, mono))
		_poly([hand + Vector2(0.5, -1.0), hand + Vector2(4.8, -2.0), hand + Vector2(4.8, 1.4), hand + Vector2(0.5, 1.8)], _c("blade", col, mono))
		_tip = _tp(hand + Vector2(0.5, -4))
	else:
		_poly([hand + Vector2(-1.5, -3.5), hand + Vector2(3.0, -3.5), hand + Vector2(3.0, 2.5), hand + Vector2(-1.5, 2.5)], _c("grip", col, mono))
		_line(hand + Vector2(2.6, -3.0), hand + Vector2(2.6, 2.0), _c("blade", col, mono), 0.8)
		_line(hand + Vector2(-1.5, -0.5), hand + Vector2(3.0, -0.5), _c("gold", col, mono), 0.8)
		_tip = _tp(hand + Vector2(0.5, -3.5))


func _staff(hand: Vector2, sw_d: Vector2, col: Color, mono: bool, echo: int) -> void:
	# quarterstaff gripped at the middle: it reaches out on both sides
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 24.0))
				var ec: Color = pal["grip"]
				ec.a = col.a * 0.4 / i
				_line(hand - ed * 13.0, hand + ed * 15.0, ec, 1.6)
	_line(hand - sw_d * 13.0, hand + sw_d * 15.0, _c("grip", col, mono), 1.8)
	_line(hand + sw_d * 13.0, hand + sw_d * 15.5, _c("gold", col, mono), 2.2)
	_line(hand - sw_d * 11.0, hand - sw_d * 13.5, _c("gold", col, mono), 2.2)
	_tip = _tp(hand + sw_d * 15.5)


func _bow(hand: Vector2, string_hand: Vector2, aim: Vector2, perp: Vector2, col: Color, mono: bool, nock: bool) -> void:
	# limbs curve forward from the grip; the string runs tip -> string hand -> tip
	var pts: Array = []
	for i in 9:
		var k := -1.0 + i * 0.25
		pts.append(hand + perp * 8.5 * k + aim * 3.0 * (1.0 - k * k))
	var bc := _c("grip", col, mono)
	for i in 8:
		_line(pts[i], pts[i + 1], bc, 1.5)
	var sc := col if mono else Color(0.92, 0.9, 0.8, col.a)
	_line(pts[0], string_hand, sc, 0.6)
	_line(pts[8], string_hand, sc, 0.6)
	if nock:
		_line(string_hand, string_hand + aim * 13.0, _c("grip", col, mono), 0.9)
		_poly([string_hand + aim * 13.0 + perp * 1.2, string_hand + aim * 15.5, string_hand + aim * 13.0 - perp * 1.2], _c("blade", col, mono))
		_tip = _tp(string_hand + aim * 15.5)
	else:
		_tip = _tp(pts[0])


func _spear(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft gripped near its middle, leaf-shaped steel tip
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 20.0, ec, 1.6)
	_line(hand - sw_d * 9.0, hand + sw_d * 17.0, _c("grip", col, mono), 1.5)
	var T := hand + sw_d * 17.0
	_poly([T - perp * 1.6, T + sw_d * 5.0, T + perp * 1.6, T - sw_d * 1.0], _c("blade", col, mono))
	_line(T - perp * 2.0, T + perp * 2.0, _c("gold", col, mono), 1.0)
	if not mono:
		_line(T, T + sw_d * 4.0, _c("blade_hi", col, mono), 0.8)
	if dragoon:
		# a pennant streaming back from below the lance head
		var pw := sin(t * 8.0) * 0.8
		_poly([T - sw_d * 1.5, T - sw_d * 6.5, T - sw_d * (9.0 + pw) + perp * (3.2 + pw * 0.5)], _c("band", col, mono))
	if harpoon:
		# swept-back barbs, and a loop of rope hanging off the butt
		var bc := _c("blade", col, mono)
		_line(T - sw_d * 0.5 + perp * 1.4, T - sw_d * 3.2 + perp * 3.2, bc, 0.9)
		_line(T - sw_d * 0.5 - perp * 1.4, T - sw_d * 3.2 - perp * 3.2, bc, 0.9)
		var rc := _c("rope", col, mono)
		var bt := hand - sw_d * 9.0
		var sw3 := sin(t * 4.0) * 0.6
		_line(bt, bt + Vector2(-2.0, 4.0 + sw3), rc, 0.8)
		_line(bt + Vector2(-2.0, 4.0 + sw3), bt + Vector2(1.0, 7.0), rc, 0.8)
	_tip = _tp(T + sw_d * 5.0)


## A flail: a short haft, a chain of iron links and a spiked ball. The ball
## hangs, or flies out along the haft by "fling"; "chain" fixes its angle.
func _flail(hand: Vector2, sw_d: Vector2, p: Dictionary, col: Color, mono: bool, echo: int) -> void:
	var top := hand + sw_d * 7.0
	var cd: Vector2
	if p.has("chain"):
		cd = Vector2.from_angle(deg_to_rad(float(p["chain"])))
	else:
		var hang := Vector2(0.15, 1.0).normalized().rotated(sin(t * 3.0) * 0.12)
		cd = hang.slerp(sw_d, clampf(float(p.get("fling", 0.0)), 0.0, 1.0))
	var ln := 10.0
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			var ec: Color = pal["iron"]
			ec.a = col.a * 0.45 / i
			_circ(top + cd.rotated(deg_to_rad(-i * 26.0)) * ln, 2.6, ec)
	_line(hand - sw_d * 2.5, top, _c("grip", col, mono), 1.8)
	_circ(top, 0.9, _c("gold", col, mono))
	for i in range(1, 5):
		_circ(top + cd * ln * i / 5.0, 0.55, _c("blade", col, mono))
	var B := top + cd * ln
	var sc := _c("blade", col, mono)
	for k in 6:
		var sd := Vector2.from_angle(k * TAU / 6.0 + 0.3)
		_line(B, B + sd * 3.9, sc, 0.9)
	_circ(B, 2.6, _c("iron", col, mono))
	if not mono:
		_circ(B + Vector2(-0.8, -0.8), 0.8, _c("blade_hi", col, mono))
	_tip = _tp(B)


## The reaper's scythe: a long snath held near its middle, the crescent blade
## at the top hooking forward and down toward the wielder.
func _scythe(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 16.0))
				var ep := Vector2(-ed.y, ed.x)
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.4 / i
				var et := hand + ed * 15.0
				_line(et, et + ep * 8.0, ec, 2.0)
				_line(et + ep * 8.0, et + ep * 13.0 - ed * 4.0, ec, 1.4)
	_line(hand - sw_d * 9.0, hand + sw_d * 15.5, _c("grip", col, mono), 1.5)
	_line(hand + sw_d * 4.0, hand + sw_d * 4.0 + perp * 2.2, _c("grip", col, mono), 1.0)
	var T := hand + sw_d * 15.0
	_poly([T + sw_d * 1.5, T + perp * 5.0 + sw_d * 1.6, T + perp * 10.0 + sw_d * 0.2, T + perp * 14.0 - sw_d * 4.0,
		T + perp * 9.5 - sw_d * 1.6, T + perp * 5.0 - sw_d * 0.6, T - sw_d * 0.8], _c("blade", col, mono))
	if not mono:
		_line(T + perp * 5.0 - sw_d * 0.6, T + perp * 9.5 - sw_d * 1.6, _c("blade_hi", col, mono), 0.7)
		_line(T + perp * 9.5 - sw_d * 1.6, T + perp * 13.5 - sw_d * 3.8, _c("blade_hi", col, mono), 0.6)
	_circ(T, 1.1, _c("gold", col, mono))
	_tip = _tp(T + perp * 14.0 - sw_d * 4.0)


## Werewolf claws: three long hooked talons off the front hand; motion
## blur echoes fan out the way a sword's do.
func _talons(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s2 in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s2 * i * 20.0))
				var ec := Color(0.95, 0.92, 0.85, col.a * 0.4 / i)
				_line(hand, hand + ed * 8.0, ec, 2.0)
	var cc := _c("blade", col, mono)
	for i in 3:
		var o := perp * (i - 1) * 1.3
		var mid := hand + o + sw_d * 4.0
		_line(hand + o, mid, cc, 1.0)
		_line(mid, mid + sw_d * 3.0 + perp * 1.0, cc, 0.8)
	_tip = _tp(hand + sw_d * 7.0)


func _sword(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# sword (with optional motion-blur echoes)
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 22.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 16.0, ec, 2.0)
	if janissary:
		# a yatagan: the blade bows forward toward the edge; eared bone grip
		var prev3 := hand
		for i in range(1, 7):
			var k := i / 6.0
			var q := hand + sw_d * 15.0 * k + perp * (2.6 * k * k - 1.4 * k)
			_line(prev3, q, _c("blade", col, mono), 1.8)
			if not mono and i > 1:
				_line(prev3 - perp * 0.5, q - perp * 0.5, _c("blade_hi", col, mono), 0.6)
			prev3 = q
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.7)
		_line(hand - sw_d * 3.0, hand - sw_d * 4.0 + perp * 1.4, _c("grip", col, mono), 1.0)
		_line(hand - sw_d * 3.0, hand - sw_d * 4.0 - perp * 1.4, _c("grip", col, mono), 1.0)
		_line(hand + perp * 1.2, hand - perp * 1.2, _c("gold", col, mono), 1.3)
		_tip = _tp(prev3)
		return
	if shamshir:
		# a deeply curved shamshir: the curve grows toward the tip; down-turned
		# quillons and a pistol grip
		var prev2 := hand
		for i in range(1, 8):
			var k := i / 7.0
			var q := hand + sw_d * 16.0 * k - perp * 6.0 * k * k * k
			_line(prev2, q, _c("blade", col, mono), 1.9 if k < 0.85 else 1.3)
			if not mono and i > 1:
				_line(prev2 + perp * 0.55, q + perp * 0.55, _c("blade_hi", col, mono), 0.6)
			prev2 = q
		_line(hand - sw_d * 2.8, hand, _c("grip", col, mono), 1.8)
		_line(hand - sw_d * 2.8, hand - sw_d * 3.6 + perp * 1.0, _c("grip", col, mono), 1.6)
		_line(hand + perp * 2.4 + sw_d * 0.9, hand + perp * 0.4, _c("gold", col, mono), 1.1)
		_line(hand - perp * 2.4 + sw_d * 0.9, hand - perp * 0.4, _c("gold", col, mono), 1.1)
		_tip = _tp(prev2)
		return
	if corsair or pirate:
		# curved cutlass: the blade sweeps back toward the spine, a knuckle-bow guard
		# (the pirate's saber is longer and more curved, with a brass cup)
		var bl := 17.5 if pirate else 15.0
		var cv := 4.4 if pirate else 3.2
		if pirate:
			_circ(hand + sw_d * 0.4, 1.9, _c("gold", col, mono))
		var prev := hand
		for i in range(1, 7):
			var k := i / 6.0
			var q := hand + sw_d * bl * k - perp * cv * k * k
			_line(prev, q, _c("blade", col, mono), 2.4 - k * 0.8)
			if not mono and i > 1:
				_line(prev + perp * 0.6, q + perp * 0.6, _c("blade_hi", col, mono), 0.7)
			prev = q
		_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.8)
		_line(hand + perp * 2.0, hand - sw_d * 3.2 + perp * 1.6, _c("gold", col, mono), 0.9)
		_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.5)
		_tip = _tp(prev)
		return
	_line(hand, hand + sw_d * 16.0, _c("blade", col, mono), 2.0)
	if not mono:
		_line(hand + sw_d * 2.0 + perp * 0.5, hand + sw_d * 15.0 + perp * 0.5, _c("blade_hi", col, mono), 0.8)
	_line(hand - sw_d * 3.0, hand, _c("grip", col, mono), 1.8)
	if ninja:
		# a square iron guard on the straight ninjato
		_poly([hand + perp * 1.7 + sw_d * 0.6, hand + perp * 1.7 - sw_d * 0.8, hand - perp * 1.7 - sw_d * 0.8,
			hand - perp * 1.7 + sw_d * 0.6], _c("gold", col, mono))
	else:
		_line(hand + perp * 2.2, hand - perp * 2.2, _c("gold", col, mono), 1.5)
	_tip = _tp(hand + sw_d * 16.0)


func _holystaff(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long shaft held near the butt, a gold ring head with a gem and two
	# small wings; swung like a mace
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["gold"]
				ec.a = col.a * 0.4 / i
				_line(hand, hand + ed * 17.0, ec, 1.6)
	_line(hand - sw_d * 4.0, hand + sw_d * 14.0, _c("grip", col, mono), 1.6)
	var h := hand + sw_d * 17.0
	var g := _c("gold", col, mono)
	_line(h - sw_d * 3.0 + perp * 2.6, h - sw_d * 4.5 + perp * 4.5, g, 1.0)
	_line(h - sw_d * 3.0 - perp * 2.6, h - sw_d * 4.5 - perp * 4.5, g, 1.0)
	_circ(h, 3.0, g)
	_circ(h, 1.7, _c("gem", col, mono))
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(-0.6, -0.8)), Vector2(1, 1)), Color(1, 1, 1, col.a))
	_tip = _tp(h)


func _rapier(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long needle blade, swept guard looping over the hand
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 14.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 19.0, ec, 1.0)
	_line(hand, hand + sw_d * 19.0, _c("blade", col, mono), 1.1)
	if not mono:
		_line(hand + sw_d * 2.0, hand + sw_d * 12.0, _c("blade_hi", col, mono), 0.6)
	_line(hand - sw_d * 2.5, hand, _c("grip", col, mono), 1.6)
	var g := _c("gold", col, mono)
	_line(hand + sw_d * 1.2 + perp * 2.0, hand - sw_d * 1.5 + perp * 2.4, g, 0.9)
	_line(hand - sw_d * 1.5 + perp * 2.4, hand - sw_d * 2.6, g, 0.9)
	_line(hand + perp * 1.8, hand - perp * 1.8, g, 1.1)
	_tip = _tp(hand + sw_d * 19.0)


func _saya(m: Vector2, sd: Vector2, col: Color, mono: bool) -> void:
	# lacquered scabbard: a collar at the mouth, a cap at the tip
	_line(m, m + sd * 16.0, _c("saya", col, mono), 1.8)
	_line(m - sd * 0.2, m + sd * 1.2, _c("gold", col, mono), 2.2)
	_circ(m + sd * 16.0, 0.9, _c("gold", col, mono))


func _katana(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# long, gently curved single edge; round guard; long two-hand grip
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 20.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 18.0, ec, 1.8)
	var prev := hand + sw_d * 0.8
	for i in range(1, 7):
		var k := i / 6.0
		var q := hand + sw_d * (0.8 + 17.2 * k) - perp * 1.5 * k * k
		_line(prev, q, _c("blade", col, mono), 1.9 - k * 0.6)
		if not mono and i > 1:
			_line(prev + perp * 0.5, q + perp * 0.5, _c("blade_hi", col, mono), 0.6)
		prev = q
	_line(hand - sw_d * 4.5, hand + sw_d * 0.3, _c("grip", col, mono), 1.9)
	_circ(hand + sw_d * 0.8, 1.5, _c("gold", col, mono))
	_tip = _tp(prev)


func _dagger(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, echo: int) -> void:
	# short, slim blade with a small crossguard
	if echo > 0 and not mono:
		for i in range(1, echo + 1):
			for s in [-1, 1]:
				var ed := sw_d.rotated(deg_to_rad(s * i * 26.0))
				var ec: Color = pal["blade"]
				ec.a = col.a * 0.45 / i
				_line(hand, hand + ed * 9.0, ec, 1.6)
	_line(hand, hand + sw_d * 9.0, _c("blade", col, mono), 1.6)
	if not mono:
		_line(hand + sw_d * 1.5 + perp * 0.4, hand + sw_d * 8.0 + perp * 0.4, _c("blade_hi", col, mono), 0.7)
	_line(hand - sw_d * 2.0, hand, _c("grip", col, mono), 1.6)
	_line(hand + perp * 1.6, hand - perp * 1.6, _c("gold", col, mono), 1.2)
	_tip = _tp(hand + sw_d * 9.0)


func _tp(v: Vector2) -> Vector2:
	return _base + _pivot + (v - _pivot).rotated(_rot)


## The horse: pose keys "gallop" (bool, legs cycle) and "rear" (degrees,
## negative lifts the forehand; front legs tuck while rearing).
func _horse(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var flow := (3.0 if gallop else 0.0) + sin(t * 6.0) * 0.8
	# a pegasus in flight tucks its forelegs and trails its hind legs
	var fly := winged and gallop
	var flap := sin(t * (16.0 if gallop else 5.0))
	if thestral:
		_batwing(flap + 0.35, _c("wing2", col, mono), _c("bone", col, mono))
	elif winged:
		_wing(flap + 0.35, _c("wing2", col, mono))
	# tail and far-side legs
	_poly([Vector2(-12, -21), Vector2(-19 - flow, -13 + flow * 0.3), Vector2(-16 - flow, -10), Vector2(-12.5, -17)], mc)
	if fly:
		_hleg_trail(Vector2(-8, -15), hc2, col, mono)
	else:
		_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop and not fly, rearing or fly, hc2, col, mono)
	# body, neck, head, ear, mane, saddle blanket
	_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -24), Vector2(6, -24), Vector2(11, -21),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	_poly([Vector2(6, -22), Vector2(11, -32), Vector2(15, -31), Vector2(12, -18)], hc)
	_poly([Vector2(11, -33), Vector2(15, -34), Vector2(20, -28), Vector2(18, -25.5), Vector2(13, -28)], hc)
	_poly([Vector2(12, -33), Vector2(13, -36.5), Vector2(14.5, -33)], hc)
	_line(Vector2(7, -23), Vector2(12, -33), mc, 1.8)
	_poly([Vector2(-6, -24.5), Vector2(4, -24.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	if caparison:
		# a long drape over the barrel, scalloped hem, gold trim and an emblem;
		# a little cloth hood over the head
		var dc := _c("drape", col, mono)
		var dg := _c("gold", col, mono)
		var dw := sin(t * 5.0) * 0.4 + (0.8 if p.get("gallop", false) else 0.0)
		_poly([Vector2(-13, -21.5), Vector2(-4, -23.6), Vector2(6, -23.6), Vector2(11.5, -21.0), Vector2(12, -14.5),
			Vector2(9, -12.2 - dw), Vector2(6, -13.8), Vector2(3, -12.0 - dw), Vector2(0, -13.8), Vector2(-3, -12.0 - dw),
			Vector2(-6, -13.8), Vector2(-9, -12.2 - dw), Vector2(-12.5, -14.0), Vector2(-14.5 - dw, -17.0)], dc)
		_line(Vector2(-12.6, -14.0), Vector2(12, -14.0), dg, 0.7)
		_line(Vector2(-13, -21.4), Vector2(-4, -23.5), dg, 0.8)
		_line(Vector2(-4, -23.5), Vector2(6, -23.5), dg, 0.8)
		_circ(Vector2(0.5, -18.5), 1.9, dg)
		_circ(Vector2(0.5, -18.5), 1.0, _c("drape2", col, mono))
		_poly([Vector2(12.5, -33.4), Vector2(15.5, -34.0), Vector2(17.8, -30.6), Vector2(14.0, -29.0)], dc)
		_line(Vector2(12.5, -33.4), Vector2(14.0, -29.0), dg, 0.6)
	if thestral:
		# gaunt: ribs, spine knobs and a bony ridge down the long face
		var rb := _c("rib", col, mono)
		for i in 4:
			_line(Vector2(-5.0 + i * 3.0, -19.0), Vector2(-4.0 + i * 3.0, -14.5), rb, 0.8)
		_circ(Vector2(-9, -22), 0.9, rb)
		_circ(Vector2(-11, -20.5), 0.8, rb)
		_line(Vector2(12.5, -33), Vector2(19, -28), rb, 0.8)
		_line(Vector2(8, -22), Vector2(12.5, -31), rb, 0.7)
		if not mono:
			_circ(Vector2(16, -30.3), 1.2, Color(0.75, 1.0, 1.0, col.a * 0.35))
			_circ(Vector2(16, -30.3), 0.8, Color(1, 1, 1, col.a))
	elif not mono:
		draw_rect(Rect2(_tp(Vector2(16, -30.5)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near-side legs
	if fly:
		_hleg_trail(Vector2(-10, -15), hc, col, mono)
	else:
		_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop and not fly, rearing or fly, hc, col, mono)
	if thestral:
		_batwing(flap, _c("wing", col, mono), _c("bone", col, mono))
	elif winged:
		_wing(flap, _c("wing", col, mono))


## A dromedary: long knobbly legs, a single hump under a fringed saddle
## blanket, and a neck that dips forward before rising to the head.
func _camel(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.6 if gallop else 0.0
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var mc := _c("mane", col, mono)
	var sway := sin(t * 6.0) * 0.8
	# tail and far-side legs (a camel paces: both legs on one side move together)
	_line(Vector2(-12, -28), Vector2(-14.5, -21 + sway), hc2, 1.2)
	_circ(Vector2(-14.5, -20.5 + sway), 1.3, mc)
	_hleg(Vector2(-8, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	_hleg(Vector2(7, -23), ph + 0.5, gallop, false, hc2, col, mono, 23.0)
	# barrel, hump, neck, head, ear
	_poly([Vector2(-13, -26), Vector2(-11, -30), Vector2(-6, -33), Vector2(-1, -38), Vector2(4, -33),
		Vector2(9, -31), Vector2(11, -27), Vector2(8, -22), Vector2(-9, -22)], hc)
	_poly([Vector2(7, -31), Vector2(12, -25), Vector2(16, -25.5), Vector2(19, -32), Vector2(21, -39),
		Vector2(18, -40), Vector2(16, -33), Vector2(12, -28.5)], hc)
	_poly([Vector2(17, -41), Vector2(22, -42), Vector2(27.5, -38.5), Vector2(27, -36.5), Vector2(21, -37)], hc)
	_poly([Vector2(17.5, -41), Vector2(18, -43.5), Vector2(19.5, -41.5)], hc2)
	# saddle blanket draped over the hump, with a fringe
	_poly([Vector2(-7, -34.5), Vector2(-1, -39.5), Vector2(5, -34.5), Vector2(5, -29), Vector2(-7, -29)], _c("coat", col, mono))
	_line(Vector2(-7, -29), Vector2(5, -29), _c("band", col, mono), 1.2)
	if not mono:
		for i in 5:
			_line(Vector2(-6 + i * 2.6, -28.5), Vector2(-6 + i * 2.6, -26.5 + sway * 0.3), _c("band", col, mono), 0.8)
		draw_rect(Rect2(_tp(Vector2(23, -40)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
		# bridle rope to the rider's hands
		_line(Vector2(25, -38), Vector2(5, -40), _c("band", col, mono), 0.7)
	# near-side legs
	_hleg(Vector2(-10, -23), ph, gallop, false, hc, col, mono, 23.0)
	_hleg(Vector2(5, -23), ph, gallop, false, hc, col, mono, 23.0)


## The bear, drawn whole: hind legs stay planted while the forequarters rear up
## around the hips; the lower jaw swings open to bite.
func _bear(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.0 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var paw := float(p.get("paw", 0.0))
	var down := float(p.get("down", 0.0))
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var muzzle := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 2.5) * 0.5
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 4.0
	var r0 := _rot
	var leg := 10.0 - down * 6.0
	# hind legs stay on the ground
	_pivot = Vector2(-12, -8)
	_bleg(Vector2(-10, -10), ph + 0.5, gallop, leg, fur2, col, mono)
	# forequarters rear up around the hips
	_rot = r0 - rise * deg_to_rad(50.0)
	var raised := paw > 0.0 and rise > 0.3
	if raised:
		_line(Vector2(7, -14), Vector2(14, -18), fur2, 4.2)
		_claws(Vector2(14, -18), col, mono)
	else:
		_bleg(Vector2(8, -10), ph, gallop, leg, fur2, col, mono)
	# body with a shoulder hump, short tail
	_circ(Vector2(-17, -18), 2.0, fur)
	_poly([Vector2(-18, -14), Vector2(-15, -23), Vector2(-6, -26 + breath), Vector2(2, -29 + breath),
		Vector2(9, -26), Vector2(12, -19), Vector2(11, -11), Vector2(3, -8), Vector2(-14, -8)], fur)
	_poly([Vector2(-12, -9), Vector2(3, -9), Vector2(8, -12), Vector2(-4, -12.5)], fur2)
	# head: skull, ears, snout, jaw
	var h := Vector2(15, -21 + dip * 5.0)
	_circ(h + Vector2(-1, 0), 5.5, fur)
	_circ(h + Vector2(-4, -5), 1.8, fur)
	_circ(h + Vector2(0, -5.5), 1.8, fur)
	if not mono:
		_circ(h + Vector2(-4, -5), 0.8, dark)
	var hinge := h + Vector2(2, 1.5)
	var jd := Vector2(1, 0).rotated(maw * 0.6)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		# mouth interior and fangs show once the jaw drops
		_poly([hinge, hinge + Vector2(8, 0.5), hinge + jd * 7.5 + jp * 1.0], Color(0.45, 0.08, 0.1, col.a))
		for i in 2:
			var tx := hinge + Vector2(4.5 + i * 2.5, 0.5)
			_poly([tx, tx + Vector2(1.0, 0), tx + Vector2(0.5, 1.8)], Color(1, 0.98, 0.9, col.a))
			var bx := hinge + jd * (4.0 + i * 2.5)
			_poly([bx, bx + jd * 1.0, bx + jd * 0.5 - jp * 1.6], Color(1, 0.98, 0.9, col.a))
	_poly([h + Vector2(2, -2.5), h + Vector2(10.5, -0.5), h + Vector2(10.5, 1.5), h + Vector2(2, 2)], muzzle)
	_circ(h + Vector2(10.3, -0.3), 1.2, dark)
	_poly([hinge, hinge + jd * 7.5, hinge + jd * 7.0 + jp * 2.2, hinge + jp * 2.5], muzzle)
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(2.5, -2.2)), Vector2(1, 1)), Color(0.05, 0.02, 0.02, col.a))
	_tip = _tp(hinge + Vector2(7, 0))
	# near forepaw
	if raised:
		_line(Vector2(5, -14), Vector2(13, -14), fur, 4.6)
		_claws(Vector2(13, -14), col, mono)
	else:
		_bleg(Vector2(6, -10), ph + 0.5, gallop, leg, fur, col, mono)
	# near hind leg, planted
	_rot = r0
	_pivot = Vector2(-12, -8)
	_bleg(Vector2(-12, -10), ph, gallop, leg, fur, col, mono)


## The dragon: a heavy scaled body on four clawed legs, bat wings, a long
## neck with a horned head, a spade-tipped tail. Bear pose keys, plus
## wing (0 folded .. 1 spread) and fly (wings beating).
func _dragon(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var fly: bool = p.get("fly", false)
	var ph := t * 2.6 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var down := float(p.get("down", 0.0))
	var wing := float(p.get("wing", 0.6 if gallop else 0.2))
	if fly:
		wing = 0.55 + sin(t * 14.0) * 0.45
	wing = clampf(wing - down, 0.0, 1.0)
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var belly := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var mem := _c("wing", col, mono)
	var horn := _c("horn", col, mono)
	var breath := sin(t * 2.0) * 0.6
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 5.0
	var r0 := _rot
	var leg := 11.0 - down * 7.0
	if fly:
		leg *= 0.75
	_pivot = Vector2(-10, -10)
	# long tail with a spade tip
	var tw := sin(t * 2.2) * 2.0
	var tail := [Vector2(-14, -17), Vector2(-22, -15), Vector2(-30, -11 + tw * 0.5), Vector2(-37, -9 + tw)]
	for i in 3:
		_line(tail[i], tail[i + 1], sc, 4.5 - i * 1.3)
	_poly([tail[3] + Vector2(1, -1), tail[3] + Vector2(-4, -3.5), tail[3] + Vector2(-6, 0.5), tail[3] + Vector2(-1, 2)], sc2)
	# far legs
	_bleg(Vector2(-9, -11), ph + 0.5, gallop, leg, sc2, col, mono)
	_rot = r0 - rise * deg_to_rad(38.0)
	_bleg(Vector2(8, -11), ph, gallop, leg, sc2, col, mono)
	# far wing, darker, behind the body
	var shp := Vector2(2, -25)
	var wa := lerpf(deg_to_rad(-150.0), deg_to_rad(-105.0), wing)
	var wl := lerpf(14.0, 24.0, wing)
	var elbow := shp + Vector2.from_angle(wa) * wl * 0.55
	var wtip := shp + Vector2.from_angle(wa + 0.35) * wl
	var wback := Vector2(-12, -22)
	_fan([shp, elbow, wtip, wtip.lerp(wback, 0.45) + Vector2(0, 2.5), wback], mem.darkened(0.3))
	_line(shp, elbow, sc2, 1.6)
	_line(elbow, wtip, sc2, 1.1)
	# body: deep chest, belly plates, spikes down the spine
	_poly([Vector2(-15, -14), Vector2(-12, -21), Vector2(-2, -24 + breath), Vector2(7, -26 + breath),
		Vector2(13, -22), Vector2(13, -14), Vector2(7, -10), Vector2(-4, -10), Vector2(-13, -11)], sc)
	_poly([Vector2(-8, -10.5), Vector2(7, -10.5), Vector2(12, -14), Vector2(12, -17), Vector2(5, -13), Vector2(-6, -12.5)], belly)
	for i in 4:
		var bp := Vector2(-10 + i * 5.0, -22.5 - i * 1.0 + breath)
		_poly([bp + Vector2(-1.5, 0.8), bp + Vector2(-0.5, -3.0), bp + Vector2(1.8, 0.8)], dark)
	# neck and horned head
	var lift := -dip * 9.0
	var neck0 := Vector2(9, -23)
	var h := Vector2(20, -36 - lift * 0.0 + dip * 9.0)
	var nmid := neck0.lerp(h, 0.5) + Vector2(-2.5, -1.5)
	_poly([Vector2(6, -26), nmid + Vector2(-2.5, -1.5), h + Vector2(-3, -2), h + Vector2(0, 2.5), nmid + Vector2(2.5, 2.5), Vector2(13, -18)], sc)
	_line(Vector2(11, -18), nmid + Vector2(2.2, 2.4), belly, 1.6)
	_line(nmid + Vector2(2.2, 2.4), h + Vector2(0.5, 2.5), belly, 1.4)
	for i in 2:
		var sp := neck0.lerp(h, 0.3 + i * 0.3) + Vector2(-3.5, -2.5)
		_poly([sp + Vector2(-1, 0.6), sp + Vector2(-1.4, -2.6), sp + Vector2(1.2, 0.2)], dark)
	_line(h + Vector2(-2, -3), h + Vector2(-8, -7), horn, 1.6)
	_line(h + Vector2(-8, -7), h + Vector2(-10, -5.5), horn, 1.0)
	_circ(h, 4.2, sc)
	var hinge := h + Vector2(3, 1.5)
	var jd := Vector2(1, 0.12).normalized().rotated(maw * 0.6)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		var ut := h + Vector2(11.5, -0.8)
		_poly([hinge, ut, hinge + jd * 8.0 + jp * 1.0], Color(0.5, 0.1, 0.06, col.a))
		for i in 3:
			var tx := h + Vector2(5.0 + i * 2.2, 0.0)
			_poly([tx, tx + Vector2(1.0, 0), tx + Vector2(0.5, 2.0)], Color(1, 0.98, 0.88, col.a))
			var bx := hinge + jd * (3.5 + i * 2.0)
			_poly([bx, bx + jd * 1.0, bx + jd * 0.5 - jp * 1.8], Color(1, 0.98, 0.88, col.a))
	_poly([h + Vector2(1, -3.2), h + Vector2(11.5, -1.6), h + Vector2(11.8, 0.2), h + Vector2(2, 1.5)], sc)
	_poly([h + Vector2(4, -3.4), h + Vector2(7, -3.0), h + Vector2(5, -2.0)], dark)  # brow ridge
	_circ(h + Vector2(11.2, -1.0), 0.7, dark)
	_poly([hinge, hinge + jd * 8.0, hinge + jd * 7.5 + jp * 2.0, hinge + jp * 2.4], belly)
	_line(h + Vector2(0, -3), h + Vector2(-6, -8.5), horn, 1.9)
	_line(h + Vector2(-6, -8.5), h + Vector2(-7, -11.5), horn, 1.2)
	if not mono:
		draw_rect(Rect2(_tp(h + Vector2(3.5, -2.2)), Vector2(1, 1)), Color(1, 0.85, 0.2, col.a))
	_tip = _tp(h + Vector2(11.5, 0.0))
	# near wing over the body
	var wa2 := wa + 0.12
	var elbow2 := shp + Vector2(1, 1) + Vector2.from_angle(wa2) * wl * 0.55
	var wtip2 := shp + Vector2(1, 1) + Vector2.from_angle(wa2 + 0.35) * wl
	var wb2 := Vector2(-9, -19)
	_fan([shp + Vector2(1, 1), elbow2, wtip2, wtip2.lerp(wb2, 0.4) + Vector2(1, 3), wtip2.lerp(wb2, 0.75) + Vector2(0, 1.5), wb2], mem)
	_line(shp + Vector2(1, 1), elbow2, sc2, 1.8)
	_line(elbow2, wtip2, sc2, 1.2)
	_line(elbow2, wtip2.lerp(wb2, 0.4) + Vector2(1, 3), sc2, 0.8)
	_circ(elbow2, 1.0, horn)
	# near legs
	_bleg(Vector2(6, -11), ph + 0.5, gallop, leg, sc, col, mono)
	_rot = r0
	_pivot = Vector2(-10, -10)
	_bleg(Vector2(-11, -11), ph, gallop, leg, sc, col, mono)


## The wolf: lean deep-chested body, long legs, pointed ears, a long snout
## and a bushy tail. Same pose keys as the bear, plus howl (head thrown up).
func _wolf(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.6 if gallop else 0.0
	var rise := float(p.get("rise", 0.0))
	var maw := float(p.get("maw", 0.0))
	var dip := float(p.get("dip", 0.0))
	var howl := float(p.get("howl", 0.0))
	var down := float(p.get("down", 0.0))
	var fur := _c("horse", col, mono)
	var fur2 := _c("horse2", col, mono)
	var pale := _c("belly", col, mono)
	var dark := _c("mane", col, mono)
	var breath := sin(t * 3.0) * 0.4
	_base.x += float(p.get("lunge", 0.0))
	_base.y += down * 5.0
	var r0 := _rot
	var leg := 12.0 - down * 8.0
	_pivot = Vector2(-9, -10)
	# bushy tail, streaming out in a run
	var tw := sin(t * 5.0) * 1.2 + (3.0 if gallop else 0.0)
	_poly([Vector2(-11, -19), Vector2(-17, -17 + tw * 0.3), Vector2(-24, -14 + tw), Vector2(-22, -11.5 + tw),
		Vector2(-16, -13), Vector2(-11, -15)], fur)
	_circ(Vector2(-23, -13 + tw), 1.3, pale)
	# far legs
	_wleg(Vector2(-8, -13), ph + 0.5, gallop, leg, fur2, col, mono)
	_rot = r0 - rise * deg_to_rad(45.0)
	_wleg(Vector2(7, -13), ph, gallop, leg, fur2, col, mono)
	# deep chest, tucked waist
	_poly([Vector2(-12, -17), Vector2(-10, -21), Vector2(-2, -22 + breath), Vector2(6, -23.5 + breath),
		Vector2(10, -21), Vector2(10, -14), Vector2(5, -12), Vector2(-4, -14.5), Vector2(-11, -13)], fur)
	_poly([Vector2(4, -14), Vector2(9.5, -15), Vector2(9, -12.5), Vector2(4, -12)], pale)
	_poly([Vector2(-1, -22.5), Vector2(6, -24), Vector2(3, -21), Vector2(-2, -21)], fur2)  # darker saddle of fur
	# head: neck, skull, ears, snout, jaw
	var ha := -howl * deg_to_rad(55.0) + dip * deg_to_rad(20.0)
	var neck := Vector2(8, -21)
	var H := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ha)
	_poly([Vector2(5, -22), H.call(Vector2(11, -27)), H.call(Vector2(14, -25)), Vector2(10, -17)], fur)
	var h: Vector2 = H.call(Vector2(13, -26))
	_circ(h, 3.4, fur)
	_poly([H.call(Vector2(11, -28.5)), H.call(Vector2(11.5, -33)), H.call(Vector2(13.5, -29))], fur)
	_poly([H.call(Vector2(9, -28)), H.call(Vector2(9, -32)), H.call(Vector2(11, -28.5))], fur2)
	var hinge: Vector2 = H.call(Vector2(15, -24.5))
	var jd: Vector2 = (H.call(Vector2(22, -24.5)) - hinge).normalized().rotated(maw * 0.55)
	var jp := Vector2(-jd.y, jd.x)
	if maw > 0.15 and not mono:
		var up_tip: Vector2 = H.call(Vector2(21.5, -25.5))
		_poly([hinge, up_tip, hinge + jd * 6.0 + jp * 0.8], Color(0.45, 0.08, 0.1, col.a))
		for i in 2:
			var tx: Vector2 = H.call(Vector2(17.5 + i * 2.2, -25))
			_poly([tx, tx + (up_tip - hinge).normalized(), tx + jp * 1.4], Color(1, 0.98, 0.9, col.a))
	_poly([H.call(Vector2(14, -27.5)), H.call(Vector2(21.5, -26)), H.call(Vector2(21.5, -24.8)), H.call(Vector2(14.5, -24.5))], fur)
	_circ(H.call(Vector2(21.6, -25.8)), 0.9, dark)
	_poly([hinge, hinge + jd * 6.0, hinge + jd * 5.5 + jp * 1.6, hinge + jp * 1.8], pale)
	if not mono:
		draw_rect(Rect2(_tp(H.call(Vector2(14.5, -27.6))), Vector2(1, 1)), Color(0.95, 0.75, 0.2, col.a))
	_tip = _tp(hinge + jd * 6.0)
	# near legs
	_wleg(Vector2(5, -13), ph + 0.5, gallop, leg, fur, col, mono)
	_rot = r0
	_pivot = Vector2(-9, -10)
	_wleg(Vector2(-10, -13), ph, gallop, leg, fur, col, mono)


func _wleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 6.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var knee := top + Vector2(sw * 0.5 - 1.0, ln * 0.5)
	var foot := top + Vector2(sw, ln - lift)
	_line(top, knee, c, 2.6)
	_line(knee, foot, c, 1.8)
	_line(foot, foot + Vector2(2.0, 0), c, 1.6)


func _bleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 5.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 3.0 if gallop else 0.0
	var foot := top + Vector2(sw, ln - lift)
	_line(top, foot, c, 4.4)
	_poly([foot + Vector2(-2.2, -1.2), foot + Vector2(3.2, -1.2), foot + Vector2(3.6, 1.0), foot + Vector2(-2.2, 1.0)], c)
	_claws(foot + Vector2(3.4, 0.3), col, mono)


func _claws(at: Vector2, col: Color, mono: bool) -> void:
	if mono:
		return
	var cc := Color(0.92, 0.88, 0.78, col.a)
	for i in 3:
		_line(at + Vector2(0, -1.2 + i * 1.1), at + Vector2(1.6, -0.8 + i * 1.1), cc, 0.8)


## A gryphon: white-feathered eagle head, chest and taloned forelegs, a tawny
## lion's body, hind legs and tufted tail, and broad brown wings.
func _gryphon(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var fly := gallop  # in the air the legs fold up
	var lion := _c("horse", col, mono)
	var lion2 := _c("horse2", col, mono)
	var fe := _c("feather", col, mono)
	var tal := _c("beak", col, mono)
	var flap := sin(t * (16.0 if gallop else 5.0))
	_wing(flap + 0.35, _c("wing2", col, mono))
	# lion tail with a dark tuft
	var sw := sin(t * 4.0) * 1.5
	_line(Vector2(-12, -20), Vector2(-17, -15 + sw * 0.5), lion, 1.6)
	_line(Vector2(-17, -15 + sw * 0.5), Vector2(-21, -18 + sw), lion, 1.3)
	_circ(Vector2(-21.5, -18.5 + sw), 1.8, _c("mane", col, mono))
	# far legs
	if fly:
		_hleg_trail(Vector2(-8, -15), lion2, col, mono)
	else:
		_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, lion2, col, mono)
	_tleg(Vector2(8, -15), ph, fly, tal.darkened(0.2), col, mono)
	# lion body, feathered chest and neck
	_poly([Vector2(-13, -17), Vector2(-11, -22), Vector2(-4, -24), Vector2(6, -24), Vector2(11, -21),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], lion)
	_poly([Vector2(3, -24), Vector2(10, -23), Vector2(12, -16), Vector2(7, -13.5), Vector2(4, -15)], fe)
	_poly([Vector2(6, -22), Vector2(10, -31), Vector2(15, -31), Vector2(13, -19)], fe)
	# eagle head: ear tufts, hooked beak, fierce eye
	_poly([Vector2(10, -33), Vector2(6, -36.5), Vector2(11, -34.5)], fe)
	_circ(Vector2(13.5, -31.5), 3.6, fe)
	_poly([Vector2(15.5, -33.5), Vector2(20.5, -32.5), Vector2(20, -29.5), Vector2(18.5, -30.5), Vector2(15.5, -29.5)], tal)
	if not mono:
		draw_rect(Rect2(_tp(Vector2(14.5, -32.8)), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
		_line(Vector2(13, -33.8), Vector2(16, -33.6), lion2, 0.8)  # brow
	_poly([Vector2(-6, -24.5), Vector2(4, -24.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	# near legs
	if fly:
		_hleg_trail(Vector2(-10, -15), lion, col, mono)
	else:
		_hleg(Vector2(-10, -15), ph, gallop, false, lion, col, mono)
	_tleg(Vector2(6, -15), ph + 0.5, fly, tal, col, mono)
	_wing(flap, _c("wing", col, mono))


## An eagle's foreleg: scaly shin and three hooked talons (tucked in flight).
func _tleg(top: Vector2, phase: float, tucked: bool, c: Color, col: Color, mono: bool) -> void:
	var swing := sin(phase * TAU) * 4.0
	var knee := top + Vector2(1.5 + swing * 0.3, 7)
	var foot := top + Vector2(swing, 14.5)
	if tucked:
		knee = top + Vector2(4, 5)
		foot = top + Vector2(2, 9)
	_line(top, knee, _c("feather", col, mono), 2.6)
	_line(knee, foot, c, 1.5)
	for i in 3:
		_line(foot, foot + Vector2(1.0 + i * 1.0, 1.2 - i * 0.2).rotated(-0.3 + i * 0.3) * 1.4, c, 0.9)


## The elephant: pillar legs, a great domed body under a fringed rug, a big
## ear flap, a long curling trunk and ivory tusks. The head group swings
## down to gore and up to toss around the neck.
func _elephant(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 2.4 if gallop else 0.0
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var trunk := float(p.get("trunk", 0.0))
	var down := float(p.get("down", 0.0))
	var hide := _c("horse", col, mono)
	var hide2 := _c("horse2", col, mono)
	var ivory := Color(0.96, 0.93, 0.82, col.a) if not mono else col
	_base.y += down * 5.0
	var leg := 17.0 - down * 9.0
	# tail
	var sw := sin(t * 3.0) * 1.0
	_line(Vector2(-19, -30), Vector2(-22, -20 + sw), hide2, 1.0)
	_circ(Vector2(-22, -19.5 + sw), 1.0, _c("mane", col, mono))
	# far legs
	_eleg(Vector2(-13, -17), ph + 0.5, gallop, leg, hide2)
	_eleg(Vector2(9, -17), ph, gallop, leg, hide2)
	# body
	_poly([Vector2(-21, -22), Vector2(-19, -33), Vector2(-9, -39), Vector2(5, -39), Vector2(13, -35),
		Vector2(16, -26), Vector2(12, -16), Vector2(-17, -15)], hide)
	# rug with gold fringe
	_poly([Vector2(-12, -39.5), Vector2(4, -39.5), Vector2(6, -28), Vector2(-13, -28)], _c("coat", col, mono))
	_line(Vector2(-13, -28), Vector2(6, -28), _c("gold", col, mono), 1.2)
	if not mono:
		for i in 6:
			_line(Vector2(-12 + i * 3.4, -27.5), Vector2(-12 + i * 3.4, -25.8), _c("gold", col, mono), 0.8)
		_circ(Vector2(-3, -33.5), 1.6, _c("gold", col, mono))
	# head group, swung around the neck
	var neck := Vector2(12, -30)
	var ang := gore * deg_to_rad(28.0) - toss * deg_to_rad(30.0)
	var hc := Vector2(18, -30)
	var R := func(v: Vector2) -> Vector2: return neck + (v - neck).rotated(ang)
	# ear flap behind the head
	_poly([R.call(Vector2(11, -37)), R.call(Vector2(16, -39)), R.call(Vector2(18, -29)), R.call(Vector2(14, -22)), R.call(Vector2(9, -26))], hide2)
	_circ(R.call(hc), 7.0, hide)
	# trunk: hangs and curls forward, or lifts high to trumpet
	var t0: Vector2 = R.call(hc + Vector2(5, 2))
	var t1: Vector2 = R.call(hc + Vector2(9, 8 - trunk * 10.0))
	var t2: Vector2 = R.call(hc + Vector2(9 + trunk * 5.0 + sin(t * 2.0) * 0.6, 19 - trunk * 32.0))
	var prev := t0
	for i in 6:
		var k := float(i + 1) / 6.0
		var q := t0.lerp(t1, k).lerp(t1.lerp(t2, k), k)
		_line(prev, q, hide, 3.4 - k * 1.8)
		prev = q
	# tusks
	var tb: Vector2 = R.call(hc + Vector2(4, 4))
	var tm: Vector2 = R.call(hc + Vector2(10, 7))
	var tt: Vector2 = R.call(hc + Vector2(15, 4))
	_line(tb, tm, ivory, 2.0)
	_line(tm, tt, ivory, 1.5)
	_tip = _tp(tt)
	if not mono:
		draw_rect(Rect2(_tp(R.call(hc + Vector2(2.5, -2.5))), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near ear edge and near legs
	_eleg(Vector2(-16, -17), ph, gallop, leg, hide)
	_eleg(Vector2(6, -17), ph + 0.5, gallop, leg, hide)


## A reindeer: stocky, with a pale ruff under the neck, a white scut, and a
## great rack of branching antlers. The head swings around the neck like the
## elephant's: "gore" drops it to lower the antlers forward, "toss" flings it up.
func _reindeer(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var ph := t * 3.2 if gallop else 0.0
	var gore := float(p.get("gore", 0.0))
	var toss := float(p.get("toss", 0.0))
	var down := float(p.get("down", 0.0))
	var hc := _c("horse", col, mono)
	var hc2 := _c("horse2", col, mono)
	var ruff := _c("belly", col, mono)
	var ant := _c("antler", col, mono)
	_base.y += down * 4.0
	var rearing := float(p.get("rear", 0.0)) != 0.0
	# white scut and far legs
	_poly([Vector2(-12, -21), Vector2(-15.5, -20), Vector2(-14.5, -17.5), Vector2(-12, -18)], ruff)
	_hleg(Vector2(-8, -15), ph + 0.5, gallop, false, hc2, col, mono)
	_hleg(Vector2(8, -15), ph, gallop, rearing, hc2, col, mono)
	# head group, swung around the neck
	var N := Vector2(11, -26)
	var ang := gore * deg_to_rad(55.0) - toss * deg_to_rad(28.0)
	var R := func(v: Vector2) -> Vector2: return N + (v - N).rotated(ang)
	var A := Vector2(14, -34)
	# far antler, darker, behind everything else
	_antler(R, A + Vector2(-1.8, 0.6), ant.darkened(0.3))
	# body, neck, ruff, blanket
	_poly([Vector2(-13, -17), Vector2(-11, -23), Vector2(-4, -25), Vector2(6, -25), Vector2(11, -22),
		Vector2(12, -16), Vector2(6, -13), Vector2(-8, -13)], hc)
	_poly([R.call(Vector2(5, -23)), R.call(Vector2(10, -31)), R.call(Vector2(15, -30)), Vector2(12, -18)], hc)
	_poly([R.call(Vector2(9.5, -26)), R.call(Vector2(13.5, -25)), Vector2(12.5, -16), Vector2(8.5, -17.5)], ruff)
	_poly([Vector2(-6, -25.5), Vector2(4, -25.5), Vector2(4, -19), Vector2(-6, -19)], _c("coat", col, mono))
	_line(Vector2(-6, -20), Vector2(4, -20), _c("gold", col, mono), 1.0)
	# head: skull, ear, muzzle, nose
	_poly([R.call(Vector2(12, -33.5)), R.call(Vector2(10, -36)), R.call(Vector2(13.5, -34.5))], hc2)
	_circ(R.call(Vector2(15, -31)), 3.2, hc)
	_poly([R.call(Vector2(15, -33.5)), R.call(Vector2(21, -30.5)), R.call(Vector2(21, -28)), R.call(Vector2(15.5, -28))], hc)
	if not mono:
		_circ(R.call(Vector2(21, -29.4)), 0.9, Color(0.1, 0.07, 0.06, col.a))
		draw_rect(Rect2(_tp(R.call(Vector2(16, -32.3))), Vector2(1, 1)), Color(0.05, 0.03, 0.03, col.a))
	# near antler
	_tip = _tp(_antler(R, A, ant))
	# near legs
	_hleg(Vector2(-10, -15), ph, gallop, false, hc, col, mono)
	_hleg(Vector2(6, -15), ph + 0.5, gallop, rearing, hc, col, mono)


## One antler: a main beam sweeping back then up and forward, tines off the
## front, and a flat brow tine jutting over the face. Returns the top tip.
func _antler(R: Callable, A: Vector2, c: Color) -> Vector2:
	var b1: Vector2 = R.call(A + Vector2(-4, -6))
	var b2: Vector2 = R.call(A + Vector2(-3.5, -13))
	var b3: Vector2 = R.call(A + Vector2(1, -17))
	var a0: Vector2 = R.call(A)
	_line(a0, b1, c, 1.5)
	_line(b1, b2, c, 1.3)
	_line(b2, b3, c, 1.1)
	_line(b1, R.call(A + Vector2(1, -9)), c, 1.0)
	_line(R.call(A + Vector2(-3.8, -10)), R.call(A + Vector2(-7.5, -12.5)), c, 0.9)
	_line(b2, R.call(A + Vector2(2, -14)), c, 0.9)
	_line(b3, R.call(A + Vector2(-2, -19)), c, 0.8)
	_poly([R.call(A + Vector2(0, -1)), R.call(A + Vector2(4.5, -4.5)), R.call(A + Vector2(5, -3)), R.call(A + Vector2(1, 0))], c)
	return b3


## A giant fish swimming through the air: forked tail and fins that beat
## faster when it surges ("gallop"), a pale belly, scales, a big round eye,
## and a stream of bubbles from the mouth.
func _fish(p: Dictionary, col: Color, mono: bool) -> void:
	var swim: bool = p.get("gallop", false)
	var flap := sin(t * (14.0 if swim else 4.0))
	var bc := _c("horse", col, mono)
	var bc2 := _c("horse2", col, mono)
	var bel := _c("belly", col, mono)
	var fin := _c("fin", col, mono)
	_poly([Vector2(-13, -19), Vector2(-21, -27 + flap * 2.0), Vector2(-18.5, -19), Vector2(-21, -11 + flap * 2.0)], fin)
	_poly([Vector2(5, -16), Vector2(1, -10 + flap), Vector2(3, -15)], fin.darkened(0.25))
	_poly([Vector2(-14, -19), Vector2(-9, -25), Vector2(0, -27), Vector2(9, -25), Vector2(15, -21),
		Vector2(16, -18), Vector2(13, -14), Vector2(4, -11), Vector2(-6, -12), Vector2(-12, -16)], bc)
	_poly([Vector2(-10, -14), Vector2(-4, -12), Vector2(5, -11.5), Vector2(13, -14.5), Vector2(10, -15.5), Vector2(0, -15)], bel)
	_poly([Vector2(-11, -22.5), Vector2(-9, -29 + flap * 0.5), Vector2(-4, -26.5)], fin)
	if not mono:
		for i in 3:
			for j in 2:
				var sp := Vector2(-8.0 + i * 5.0, -22.0 + j * 4.0)
				_line(sp, sp + Vector2(1.4, 1.4), bc2, 0.7)
	_line(Vector2(9, -23.5), Vector2(8, -15.5), bc2, 0.8)
	_line(Vector2(15.5, -18.5), Vector2(13, -18), bc2, 0.8)
	_circ(Vector2(12, -21), 1.7, col if mono else Color(0.97, 0.97, 0.92, col.a))
	if not mono:
		_circ(Vector2(12.6, -21), 0.9, Color(0.05, 0.05, 0.1, col.a))
	_poly([Vector2(-6, -26.8), Vector2(4, -26.8), Vector2(4, -22), Vector2(-6, -22)], _c("coat", col, mono))
	_poly([Vector2(6, -15), Vector2(0, -8 + flap * 1.5), Vector2(3, -14)], fin)
	if not mono:
		for i in 3:
			var ph := fmod(t * 0.7 + i * 0.33, 1.0)
			_circ(Vector2(17.5 + i * 1.2 + sin(t * 3.0 + i) * 1.0, -19.0 - ph * 14.0), 0.6 + ph * 0.6,
				Color(0.8, 0.95, 1.0, col.a * (1.0 - ph)))


func _eleg(top: Vector2, phase: float, gallop: bool, ln: float, c: Color) -> void:
	var swing := sin(phase * TAU) * 3.5 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 2.0 if gallop else 0.0
	var foot := top + Vector2(swing, ln - lift)
	_line(top, foot, c, 5.6)
	_poly([foot + Vector2(-3.2, -2), foot + Vector2(3.2, -2), foot + Vector2(3.4, 0.6), foot + Vector2(-3.4, 0.6)], c)


## A drake: a small flightless dragon on two strong digitigrade legs, with
## stubby forearms, a horned head, a spiked ridge and a long counterweight tail.
## Pose key "tuck" pulls the legs up mid-leap.
func _drake(p: Dictionary, col: Color, mono: bool) -> void:
	var gallop: bool = p.get("gallop", false)
	var tuck: bool = p.get("tuck", false)
	var ph := t * 3.4 if gallop else 0.0
	var sc := _c("horse", col, mono)
	var sc2 := _c("horse2", col, mono)
	var bone := _c("mane", col, mono)
	var belly := _c("belly", col, mono)
	var sway := sin(t * 4.0) * 1.2 + (2.0 if gallop else 0.0)
	# tail: thick at the hips, tapering to a tip held off the ground
	_poly([Vector2(-8, -25), Vector2(-17, -21 + sway * 0.4), Vector2(-27, -15 + sway), Vector2(-28, -13.5 + sway),
		Vector2(-17, -16 + sway * 0.4), Vector2(-8, -17)], sc)
	for i in 3:
		var tp := Vector2(-11 - i * 5.5, -23.5 + i * 2.6 + sway * (0.2 + i * 0.25))
		_poly([tp + Vector2(-1.8, 0.6), tp + Vector2(-0.5, -3.0), tp + Vector2(1.6, 0.4)], bone)
	# far leg
	_dleg(Vector2(-2, -20), ph + 0.5, gallop, tuck, sc2, col, mono)
	# far forearm
	_line(Vector2(8, -20), Vector2(10, -16), sc2, 1.4)
	# body, belly, neck, head, jaw, horns, ridge
	_poly([Vector2(-10, -22), Vector2(-7, -27), Vector2(2, -28), Vector2(9, -26), Vector2(11, -21),
		Vector2(6, -16), Vector2(-6, -15.5)], sc)
	_poly([Vector2(-5, -16.5), Vector2(6, -17), Vector2(10, -21), Vector2(7, -19.5), Vector2(-4, -18.5)], belly)
	_poly([Vector2(6, -27), Vector2(11, -34), Vector2(15, -33.5), Vector2(12, -24), Vector2(9, -22)], sc)
	_poly([Vector2(12, -38), Vector2(17, -38.5), Vector2(22.5, -35.5), Vector2(22, -33.5), Vector2(16, -32.5), Vector2(11, -33.5)], sc)
	var open := float(p.get("maw", 0.0))  # jaw drops open to breathe fire
	_poly([Vector2(14, -32.5), Vector2(21, -33 + open * 0.5), Vector2(20, -31 + open), Vector2(14, -31)], belly)
	_poly([Vector2(12.5, -37.5), Vector2(8, -41.5), Vector2(10.5, -36.5)], bone)
	_poly([Vector2(14.5, -38.2), Vector2(11.5, -42.5), Vector2(15.5, -38.0)], bone)
	for i in 4:
		var rp := Vector2(-6 + i * 4.0, -27.5 - (0.5 if i == 1 else 0.0))
		if i == 3:
			rp = Vector2(9.5, -31.0)
		_poly([rp + Vector2(-1.6, 0.4), rp + Vector2(-0.6, -2.8), rp + Vector2(1.4, 0.3)], bone)
	if not mono:
		draw_rect(Rect2(_tp(Vector2(17, -36.5)), Vector2(1, 1)), Color(1.0, 0.8, 0.2, col.a))
	# saddle with a girth strap, then the near leg and forearm
	_poly([Vector2(-8, -28.5), Vector2(1, -28.5), Vector2(2, -25), Vector2(-8, -24.5)], _c("coat", col, mono))
	_line(Vector2(-3, -25), Vector2(-2, -16.5), _c("belt", col, mono), 1.0)
	_dleg(Vector2(-4, -20), ph, gallop, tuck, sc, col, mono)
	_line(Vector2(7, -20), Vector2(10, -15.5), sc, 1.6)
	_line(Vector2(10, -15.5), Vector2(11.5, -15.5), bone, 1.0)


## A drake leg: thigh forward to the knee, shin back to the hock, then a long
## clawed foot to the ground.
func _dleg(top: Vector2, phase: float, gallop: bool, tuck: bool, c: Color, col: Color, mono: bool) -> void:
	var sw := sin(phase * TAU) * 6.0 if gallop else 0.0
	var lift := maxf(0.0, cos(phase * TAU)) * 4.0 if gallop else 0.0
	var knee := top + Vector2(5 + sw * 0.5, 7)
	var hock := top + Vector2(-1 + sw * 0.8, 14 - lift * 0.5)
	var toe := top + Vector2(4 + sw, 20 - lift)
	if tuck:
		knee = top + Vector2(7, 3)
		hock = top + Vector2(2, 8)
		toe = top + Vector2(8, 10)
	_line(top, knee, c, 3.4)
	_line(knee, hock, c, 2.2)
	_line(hock, toe, c, 1.6)
	_line(toe, toe + Vector2(1.5, 0.3), col if mono else Color(0.9, 0.85, 0.7, col.a), 1.0)


## A feathered wing rooted at the withers; flap in -1..1 (up..down).
func _wing(flap: float, c: Color) -> void:
	var root := Vector2(-3, -23)
	var a := deg_to_rad(-128.0 + flap * 45.0)  # -128 = swept up and back
	var d := Vector2.from_angle(a)
	var n := Vector2(-d.y, d.x)
	var tip := root + d * 25.0
	_poly([root + Vector2(-5, 0), root + Vector2(5, 0), root + d * 11.0 + n * 4.0,
		tip + n * 1.5, tip - n * 1.5, root + d * 19.0 - n * 6.0, root + d * 14.0 - n * 4.5,
		root + d * 9.0 - n * 6.5, root + d * 5.0 - n * 4.0], c)
	_line(root, tip, c.darkened(0.12), 1.0)


## A leathery bat wing: an arm bone to the wrist, three finger bones fanning
## out, and the membrane scalloped between them.
func _batwing(flap: float, c: Color, bc: Color) -> void:
	var root := Vector2(-3, -23)
	var d := Vector2.from_angle(deg_to_rad(-128.0 + flap * 45.0))
	var wrist := root + d * 12.0
	var f1 := wrist + d.rotated(-0.45) * 14.0
	var f2 := wrist + d.rotated(0.45) * 12.0
	var f3 := wrist + d.rotated(1.25) * 10.0
	var s1 := wrist.lerp((f1 + f2) * 0.5, 0.6)
	var s2 := wrist.lerp((f2 + f3) * 0.5, 0.6)
	var back := root + d.rotated(1.9) * 6.0
	_fan([root, wrist, f1, s1, f2, s2, f3, back], c)
	_line(root, wrist, bc, 1.3)
	_line(wrist, f1, bc, 0.9)
	_line(wrist, f2, bc, 0.8)
	_line(wrist, f3, bc, 0.7)
	_circ(wrist, 0.9, bc)


func _hleg_trail(top: Vector2, c: Color, col: Color, mono: bool) -> void:
	var knee := top + Vector2(-4, 6)
	var foot := top + Vector2(-9, 9)
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	_line(foot, foot + Vector2(-1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


func _hleg(top: Vector2, phase: float, gallop: bool, tucked: bool, c: Color, col: Color, mono: bool, ln := 15.0) -> void:
	var swing := sin(phase * TAU) * 5.0 if gallop else 0.0
	var foot := top + Vector2(swing, ln)
	if gallop:
		foot.y -= maxf(0.0, cos(phase * TAU)) * 3.0
	var knee := top + Vector2(swing * 0.5 + 1.0, ln * 0.5)
	if tucked:
		knee = top + Vector2(4, 5)
		foot = top + Vector2(2, 9)
	_line(top, knee, c, 2.4)
	_line(knee, foot, c, 1.8)
	if ln > 15.0:
		_circ(knee, 1.3, c)  # knobbly camel knee
	_line(foot, foot + Vector2(1.5, 0), col if mono else Color(0.15, 0.1, 0.08, col.a), 1.6)


## A triangle fan from pts[0]: safe for shapes that may fold over themselves
## (wing membranes), where one polygon would fail to triangulate.
func _fan(pts: Array, col: Color) -> void:
	for i in range(1, pts.size() - 1):
		var a: Vector2 = pts[0]
		var b: Vector2 = pts[i]
		var c: Vector2 = pts[i + 1]
		if absf((b - a).cross(c - a)) > 0.05:
			_poly([a, b, c], col)


func _poly(pts: Array, col: Color) -> void:
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(_tp(v))
	draw_colored_polygon(pv, col)


## Like _poly, but for shapes that can fold over in extreme poses: if the outline
## crosses itself, its convex hull is drawn instead of failing triangulation.
func _poly_safe(pts: Array, col: Color) -> void:
	var pv := PackedVector2Array()
	for v in pts:
		pv.append(_tp(v))
	if Geometry2D.triangulate_polygon(pv).is_empty():
		pv = Geometry2D.convex_hull(pv)
		if pv.size() < 4:
			return
	draw_colored_polygon(pv, col)


func _line(a: Vector2, b: Vector2, col: Color, w: float) -> void:
	var ta := _tp(a)
	var tb := _tp(b)
	draw_line(ta, tb, col, w)
	if w >= 1.8:
		draw_circle(ta, w * 0.5, col)
		draw_circle(tb, w * 0.5, col)


func _circ(c: Vector2, r: float, col: Color) -> void:
	draw_circle(_tp(c), r, col)


## The musketeer's hat, its brim centred on c: a wide brim tipped up a little
## at the front, a low crown with a gold band, and a long two-colour plume.
func _musk_hat(c: Vector2, col: Color, mono: bool, hf: float) -> void:
	var hc7 := _c("helm", col, mono)
	_poly_safe([c + Vector2(1.0, -3.4), c + Vector2(-3.2, -6.6), c + Vector2(-8.6 - hf, -4.6 + sin(t * 5.0) * 0.6),
		c + Vector2(-6.4 - hf, -2.8), c + Vector2(-1.4, -3.0)], _c("plume2", col, mono))
	_poly_safe([c + Vector2(1.4, -3.0), c + Vector2(-2.0, -5.6), c + Vector2(-7.0 - hf, -3.4 + sin(t * 5.0) * 0.6),
		c + Vector2(-5.0 - hf, -1.6), c + Vector2(-0.6, -2.4)], _c("plume", col, mono))
	_poly_safe([c + Vector2(-2.7, -0.4), c + Vector2(2.5, -0.9), c + Vector2(2.0, -4.0), c + Vector2(-2.2, -3.8)], hc7)
	_line(c + Vector2(-2.6, -1.0), c + Vector2(2.4, -1.5), _c("gold", col, mono), 0.8)
	_poly_safe([c + Vector2(-6.2, 0.4), c + Vector2(5.0, -0.6), c + Vector2(5.8, -2.2), c + Vector2(4.6, -0.2), c + Vector2(-5.8, 1.3)], hc7)


## A matchlock musket held in both hands along sw_d (butt-first if "butt"):
## wooden stock, long iron barrel, brass lock; "match" makes the slow match glow.
func _musket(hand: Vector2, sw_d: Vector2, perp: Vector2, col: Color, mono: bool, butt: bool, lit: bool) -> void:
	var md := -sw_d if butt else sw_d
	var sc3 := _c("stock", col, mono)
	_poly([hand - md * 5.0 + perp * 1.4, hand - md * 5.0 - perp * 0.6, hand + md * 3.5 - perp * 0.3, hand + md * 3.5 + perp * 0.8], sc3)
	_line(hand + md * 3.0, hand + md * 14.0, sc3, 1.3)
	_line(hand + md * 2.0 - perp * 0.5, hand + md * 22.0 - perp * 0.5, _c("barrel", col, mono), 1.1)
	_circ(hand + md * 2.6 - perp * 0.2, 0.8, _c("gold", col, mono))
	if lit and not mono:
		_circ(hand + md * 2.2 - perp * 1.3, 0.7, Color(1.0, 0.55 + 0.3 * sin(t * 30.0), 0.1, col.a))
	_tip = _tp(hand + md * 22.0 - perp * 0.5)


## A jester's shoe: the toe curls up into a point with a little bell on it.
func _curl_toe(f: Vector2, col: Color, mono: bool) -> void:
	_line(f + Vector2(2.2, -1.0), f + Vector2(4.2, -2.0), _c("boots", col, mono), 1.1)
	_line(f + Vector2(4.2, -2.0), f + Vector2(4.0, -3.4), _c("boots", col, mono), 0.9)
	_circ(f + Vector2(3.6, -3.8), 0.8, _c("gold", col, mono))


func _boot(f: Vector2, col: Color) -> void:
	_poly([f + Vector2(-1.5, -2.5), f + Vector2(2.5, -2.5), f + Vector2(2.5, 0), f + Vector2(-1.5, 0)], col)


func _star(c: Vector2, s: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s * 0.22, 0), c + Vector2(0, s), c + Vector2(-s * 0.22, 0)]), col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s, 0), c + Vector2(0, -s * 0.22), c + Vector2(s, 0), c + Vector2(0, s * 0.22)]), col)
