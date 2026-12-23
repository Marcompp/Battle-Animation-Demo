extends "res://scripts/battle/roster.gd"
## The character select screen (and, at the end, the stage select): a grid of the whole cast, a search box, sorting,
## and a panel with the highlighted fighter's stats and skills. C opens it from a
## battle: pick YOU, then the FOE, and a random battle between the two starts.
## `select_step` (base.gd) says whether it is up, so the scene reload that opens
## and closes it needs no other state. Everything here is named sel_/_sel_/select_.

const SEL_COLS := 8
const SEL_ROWS := 4
const SEL_CELL := Vector2(32, 30)
const SEL_GRID_Y := 14.0
const SEL_PV_SIZE := Vector2(52, 72)  # the big preview box
const SEL_MAX_QUERY := 20
const SEL_SORTS := ["ROSTER", "NAME", "HP", "DMG", "HIT", "CRT", "DEF", "EVA"]  # Tab cycles these
const SEL_STAT_PROPS := {"HP": "max_hp", "DMG": "dmg", "HIT": "hit", "CRT": "crt", "DEF": "def", "EVA": "eva"}
const SEL_TYPEABLE := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -.'"
const SEL_PCT := "101001010100101"  # a % sign, drawn by hand: the pixel font has none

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
	"resolve": "HALF HP: DODGES HALF THE BLOWS", "cancel": "FOE LOSES THEIR NEXT TURN",
	"ward": "HALVES MAGIC DAMAGE", "phase": "PHYSICAL BLOWS DO 1/3 LESS",
	"sever": "BLOW TAKES HALF FOE MAX HP", "deadeye": "MISSES CAN STILL CONNECT",
	"grace": "FULL HP: DODGES HALF THE BLOWS", "meteor": "BLOW DOES 1.5X DAMAGE",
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
	"alert": "FOE FULL HP: DODGES HALF", "predator": "FOE AT HALF: DODGES HALF",
	"dominate": "FOE AT HALF: BLOWS DO HALF", "revive": "BACK AT 1/4 HP, ONCE",
	"seal": "GRAYS OUT THE FOE'S SKILLS", "surge": "SKILLS ROLL AT TRIPLE CHANCE",
	"deathmatch": "BOTH FIGHTERS GET SPITE", "encore": "A BLOW MAY LAND TWICE",
	"hurrah": "ONE LAST ATTACK WHEN SLAIN", "roulette": "A 0-9 NUMBER DECIDES THE BLOW",
	"abscond": "CORNERED: FLEES FOR A DRAW", "detonate": "CORNERED: 2X BLAST AND FALLS",
	"chaos": "RANDOM BUFFS AND DEBUFFS", "dull": "FOE'S CRT HALVED FOR GOOD",
	"omen": "TAKES 1/8 OF FOE'S MAX HP", "blight": "BOTH LOSE 1/8 MAX HP AT START",
}

## Search words on top of what the fighter already says (name, title, weapon, skills,
## and the body flags in SEL_FLAG_WORDS). Keyed by word, so a class belongs to any
## number of them: add a new class to the groups that fit it.
const TAGS := {
	"UNDEAD": ["skeleton", "skelarcher", "skelrider", "skelpirate", "zombie", "mummy", "draugr", "jiangshi", "vampire", "lich", "ghoul", "giantghoul", "ghoulpoderio", "ghoullorde", "dullahan", "horseman", "deathknight", "reaper", "dracolich", "frankenstein"],
	"SPIRIT": ["ghost", "poltergeist", "apparition", "banshee", "genie", "ifrit", "nereid", "pyriad", "nymph", "ghostmage", "kasaobake", "yukionna"],
	"ELF": ["woodelf", "seaelf", "lowelf", "darkelf", "caveelf", "holidayelf", "caveelfsentinel", "lowelfthief", "darkelfrogue", "seaelfwitch", "snowelf", "snowelfknight", "fireelf", "starelf", "greenelf", "chainsawelf", "elfmage", "magister"],
	"DEMON": ["demon", "imp", "succubus", "balrog", "demonlord", "demonrider", "demonguitar", "fiend", "ifrit", "hellbound", "oni", "fury"],
	"GOBLIN": ["goblin", "gobtower", "gobslinger", "spiderrider", "goblinrogue", "goblinduelist", "goblinberserker", "hobgoblin", "kobold", "koboldshaman"],
	"DRAGON": ["dragon", "drake", "dragoon", "wyvern", "wyrm", "lindworm", "dracolich", "lizdrake", "hydra"],
	"DINOSAUR": ["trex", "triceratops", "stegosaur", "ankylosaur", "saurian", "saurianf"],
	"REPTILE": ["lizard", "lizwitch", "lizbandit", "lizdrake", "reptilian", "lamia", "basilisk", "cockatrice", "saurian", "saurianf"],
	"ANIMAL": ["bear", "polarbear", "wolf", "direwolf", "tiger", "wtiger", "lion", "elephant", "ox", "boar", "rhino", "hippo", "shark", "mammoth", "giantrat", "killerrabbit", "kangaroo", "eagle", "giantbat", "giantfrog", "spider", "giantscorpion", "jellyfish", "owly", "apis", "cerberus"],
	"SLIME": ["slime", "slimegirl", "slimey", "slimeshifter", "sludge"],
	"PLANT": ["treant", "dryad", "flower", "cactus", "mandrake", "mushroom", "nymph", "greenelf"],
	"SEA": ["merman", "mermaid", "triton", "tritonrider", "kraken", "abyssal", "nereid", "shark", "jellyfish", "seaserpent", "seaelf", "seaelfwitch", "fishrider", "conch", "deepcaller", "diver", "fisherman"],
	"PIRATE": ["pirate", "buccaneer", "corsair", "skelpirate", "seaelf"],
	"GUN": ["gunslinger", "musketeer", "janissary", "buccaneer", "bayonet", "cowboy", "sheriff", "outlaw", "hitman", "mafiadon", "cangaceiro", "bandeirante", "skelpirate"],
	"KNIGHT": ["armor", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "paladin", "templar", "flail", "horse", "horsesword", "horseknight", "cataphract", "minoknight", "swissguard", "dullahan"],
	"MARTIAL": ["martial", "sumo", "platokles", "jeetkunedo", "drunkenfist", "kungfu", "nunchaku", "boxer", "muaythai", "capoeirista", "luchador", "xiaolin", "monk", "monkeyking", "katar", "bodyguard"],
	"JAPANESE": ["samurai", "ninja", "kunoichi", "sohei", "miko", "onmyoji", "tengu", "kitsune", "yamabushi", "horsesamurai", "onnabugeisha", "oni", "kyubi", "tanuki", "nekomata", "kensei", "komuso", "ikkoikki"],
	"CHINESE": ["wuxia", "nuxia", "hookswords", "xiaolin", "monkeyking", "fangtian", "tiefutu", "meteorhammer", "jiangshi", "chukonu", "wyrm", "kungfu"],
	"NORSE": ["viking", "valkyrie", "einherjar", "berserker", "draugr", "skald", "varangian", "opera"],
	"GREEK": ["hoplite", "amazon", "amazonwarrior", "centaur", "centauress", "gorgon", "cyclops", "demigod", "stratioti", "philosopher", "hekatonkheir", "satyr", "minotaur", "platokles"],
	"ROMAN": ["gladiator", "secutor", "retiarius", "centurion", "praetorian"],
	"EGYPTIAN": ["pharaoh", "mummy", "sphinx", "pharaonguard", "taseti", "scribe", "kopesh"],
}

## Search words for stages, by word (see TAGS for the characters'). OUTDOOR is added to any stage
## that is not INDOOR, UNDERGROUND or SPACE. A new stage goes in the groups that fit it.
const STAGE_TAGS := {
	"INDOOR": ["castle", "throne", "foyer", "library", "tavern", "dungeon", "cathedral", "clocktower", "dojo", "haunted", "ballroom", "courthouse", "warroom", "treasurevault", "classroom", "magicschool", "gallery", "museum", "manorkitchen", "mirrorhall", "duelinghall", "ritualchamber", "nightclub", "theater", "flyloft", "aquarium", "planetarium", "logcabin", "attic", "winecellar", "prisoncell", "diner", "arcade", "hospital", "greenhouse", "sanctum", "forge", "magitekfoundry", "steamfactory", "alchemylab", "spiderparlor", "wizardtower", "toybox", "funhouse", "escher", "hideout", "banquet", "musicbox", "submarine", "backrooms", "ancientlibrary", "demoncastle", "hauntedcastle", "icepalace", "coralpalace", "lakepalace", "trainstation", "catwalk"],
	"UNDERGROUND": ["cave", "crystal", "mine", "catacombs", "dungeon", "icecave", "sandpit", "tentaclepit", "fleshcave", "slimebirth", "labyrinth", "crystalcity", "magitekundercity", "shadyundercity", "leviathan", "tomb", "demonsubway"],
	"SPACE": ["spacestation", "moon", "asteroids", "eventhorizon", "planetarium"],
	"WATER": ["underwater", "beach", "ship", "coralreef", "sunkenship", "piratecove", "lighthouse", "ghostship", "coralpalace", "lakepalace", "foggylake", "frozenlake", "stream", "watermirror", "lilypond", "submarine", "maelstrom", "iceberg", "searock", "oilrig", "fishingdocks", "karstriver", "glowshore", "diveheart", "styx", "underworldocean", "islandturtle", "beachresort", "aquarium", "canalcity", "sunkentemple", "leviathan"],
	"SNOW": ["snow", "frozenlake", "icepalace", "glacier", "snowvillage", "tundra", "icecave", "northpole", "christmasplaza", "underworldfreeze", "taiga", "icewall", "frozenkingdom", "iceberg", "snowglobe"],
	"FIRE": ["volcano", "volcanofort", "volcanoisland", "burningtown", "caldera", "wildfire", "bonfire", "firearena", "demoncastle", "underworldwastes", "punishment", "marae", "dragonlair"],
	"SKY": ["skyisle", "airship", "skytemple", "skycastle", "skyport", "underisle", "cloudsea", "cloudterraces", "heavensgate", "babel", "olympus", "bifrost", "valhalla", "tornadoeye", "dreamscape", "skyscraper", "skyline", "rooftops", "traintop"],
	"CITY": ["town", "western", "alley", "bazaar", "nightbazaar", "canalcity", "favela", "gnometown", "elvencity", "crystalcity", "succubuscity", "magitekcity", "skyline", "rooftops", "swamptown", "snowvillage", "burningtown", "dungeonpunk", "demonsubway", "novisvania", "shadyundercity", "farmtown", "cathedralsquare", "christmasplaza", "carnaval", "festival"],
	"FOREST": ["forest", "pineforest", "jungle", "autumn", "hauntedforest", "mushroomforest", "taiga", "bamboo", "sakura", "treehouse", "faerie", "eldertree", "worldtree"],
	"DESERT": ["desert", "pyramid", "oasis", "canyon", "sandpit", "nightbazaar", "tomb", "saltflats", "mamlukcitadel", "caatinga", "kraal", "savannah"],
	"SPOOKY": ["graveyard", "haunted", "hauntedforest", "hauntedcastle", "hauntedlighthouse", "hauntedhouse", "ghoulwastes", "necropolis", "catacombs", "tomb", "ghostship", "backrooms", "hospital", "chapelyard", "bloodswamp", "punishment", "giantskeleton", "whitevoid"],
	"UNDERWORLD": ["succubuscity", "underworldwastes", "underworldfreeze", "bloodswamp", "underworldocean", "styx", "punishment", "demonsubway", "ritualchamber"],
	"FANTASY": ["faerie", "fairykingdom", "fairychimneys", "elvencity", "wonderland", "worldtree", "eldertree", "wizardtower", "magicschool", "mushroomforest", "gnometown", "dragonlair", "dragonvalley", "giantchess", "toybox", "candymountain", "witchhut", "banquet"],
	"SCIFI": ["spacestation", "magitekfoundry", "magitekcity", "magitekundercity", "cyberspace", "ufocornfield", "asteroids", "eventhorizon"],
	"ASIAN": ["bamboo", "sakura", "shaolin", "dojo", "foxshrine", "ninjavillage", "onsen", "dohyo", "tengupeak", "oniisland", "greatwall", "riceterraces", "angkor", "terracotta", "alamut", "cloister"],
	"BATTLE": ["arena", "colosseum", "warzone", "battlefield", "castlesiege", "ramparts", "legioncamp", "cagematch", "deathcage", "firearena", "bullring", "stands", "duelinghall", "dohyo", "bladefield"],
	"ANCIENT": ["ruins", "pyramid", "tomb", "sunkentemple", "swamptemple", "aztectemple", "angkor", "stonehenge", "easterisland", "olympus", "terracotta", "ancientlibrary", "colosseum"],
	"HOLIDAY": ["northpole", "christmasplaza", "candymountain", "festival", "carnaval"],
}

## Fighter flags that say what the body is: the search words each one adds.
const SEL_FLAG_WORDS := {
	"mounted": "MOUNTED", "camel": "MOUNTED", "drake": "MOUNTED", "elephant": "MOUNTED", "reindeer": "MOUNTED",
	"fish": "MOUNTED FLYING", "gryphon": "MOUNTED WINGED FLYING", "winged": "MOUNTED WINGED FLYING", "thestral": "MOUNTED WINGED FLYING",
	"harpy": "WINGED FLYING", "dragon": "WINGED FLYING BEAST", "demon": "WINGED", "imp": "WINGED FLYING", "succubus": "WINGED",
	"balrog": "WINGED", "armored": "ARMORED", "bear": "BEAST", "wolf": "BEAST", "werewolf": "BEAST", "lizard": "BEAST",
}
## Words a weapon type adds (every type also searches as itself).
const SEL_WEAPON_WORDS := {
	"bow": "RANGED ARCHER", "magitek": "RANGED GUN MAGITEK", "tome": "MAGIC CASTER",
	"fang": "BEAST", "claw": "BEAST", "horn": "BEAST", "tail": "BEAST", "fist": "UNARMED BRAWLER",
}

var _sel_list: Array = []  # class ids shown, "mix" (random) first
var _sel_i := 0  # the cursor, an index into _sel_list
var _sel_scroll := 0  # the first visible grid row
var _sel_cells: Array = []  # the 32 grid cells (Node2D), each with one child: the fit node
var _sel_top: Node2D  # draws the cursor frame and scroll bar above the cells
var _sel_pv: Node2D  # the big preview box
var _sel_pv_fit: Node2D
var _sel_cur: Fighter  # the grid fighter under the cursor (the only animated one)
var _sel_pv_fighter: Fighter
var _sel_loading := false
var _sel_words := {}  # id -> the string that search looks through
var _sel_tags := {}  # id -> the words shown on the panel's tag line


## Open the screen: measure every fighter once (so each fits its cell), then build the grid.
func _select_open() -> void:
	Engine.time_scale = 1.0
	_sel_loading = true
	await _sel_measure()
	for f: Fighter in foes.values() + allies.values():
		f.process_mode = Node.PROCESS_MODE_DISABLED  # only the highlighted ones animate
	_sel_make_nodes()
	_sel_loading = false
	_sel_rebuild(select_id)


## Draw every fighter once, into one big transparent viewport, and keep each one's
## bounding box in select_fit. Giants then shrink to their cell and small fighters
## stay readable, with nothing to keep up to date by hand. A headless run draws
## nothing, so it skips this and the figures use a fixed scale.
func _sel_measure() -> void:
	if not select_fit.is_empty() or DisplayServer.get_name() == "headless":
		return
	var cell := 144
	var cols := 14
	var feet := 124.0
	var rows := ceili(CLASSES.size() / float(cols))
	var vp := SubViewport.new()
	vp.size = Vector2i(cols * cell, rows * cell)
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	for n in CLASSES.size():
		var f: Fighter = foes[CLASSES[n]]
		f.get_parent().remove_child(f)
		vp.add_child(f)
		f.position = Vector2((n % cols) * cell + cell * 0.5, floorf(n / float(cols)) * cell + feet)
		f.ground_y = f.position.y
		f.visible = true
	for i in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	var fit := {}
	if img != null and not img.is_empty():
		for n in CLASSES.size():
			var r := Rect2i((n % cols) * cell, floori(n / float(cols)) * cell, cell, cell)
			var used := img.get_region(r).get_used_rect()
			if used.size.x > 0:
				fit[CLASSES[n]] = Rect2(Vector2(used.position) - Vector2(cell * 0.5, feet), Vector2(used.size))
	for id: String in CLASSES:
		var f: Fighter = foes[id]
		vp.remove_child(f)
		add_child(f)
		f.visible = false
	vp.queue_free()
	if fit.is_empty():
		fit[""] = Rect2()  # tried and failed: do not try again, use the fixed scale
	select_fit = fit


## Build the nodes once: 32 clipped grid cells (so a wing or tail cannot spill into the
## next cell), the preview box, and the top layer.
func _sel_make_nodes() -> void:
	for n in SEL_COLS * SEL_ROWS:
		var cell := Node2D.new()
		cell.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
		cell.position = Vector2((n % SEL_COLS) * SEL_CELL.x, SEL_GRID_Y + floorf(n / float(SEL_COLS)) * SEL_CELL.y)
		cell.add_child(Node2D.new())
		cell.draw.connect(_sel_draw_cell.bind(cell))
		add_child(cell)
		_sel_cells.append(cell)
	_sel_pv = Node2D.new()
	_sel_pv.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	_sel_pv.position = Vector2(4, 140)
	_sel_pv_fit = Node2D.new()
	_sel_pv.add_child(_sel_pv_fit)
	_sel_pv.draw.connect(_sel_draw_pv)
	add_child(_sel_pv)
	_sel_top = Node2D.new()
	_sel_top.draw.connect(_sel_draw_top)
	add_child(_sel_top)


## Does this class match every search term? Terms are separated by spaces and each must
## appear somewhere in the fighter's words (name, title, id, weapon, skills, tags).
func _sel_matches(id: String, terms: PackedStringArray) -> bool:
	if terms.is_empty():
		return true
	var words := _sel_words_of(id)
	for term in terms:
		if not words.contains(term):
			return false
	return true


## Everything search looks through for one class, in capitals.
func _sel_words_of(id: String) -> String:
	if not _sel_words.has(id):
		var f: Fighter = foes[id]
		var bag: Array = [f.display_name, f.class_title, id, f.weapon, f.weapon_type]
		bag.append_array(f.skills.keys())
		bag.append_array(_sel_tags_of(id))
		_sel_words[id] = " " + " ".join(bag).to_upper() + " "
	return _sel_words[id]


## The extra words for one class: its TAGS groups, then what its body and weapon say
## (MOUNTED, WINGED, RANGED, MAGIC, MELEE, BEAST...).
func _sel_tags_of(id: String) -> Array:
	if _sel_tags.has(id):
		return _sel_tags[id]
	var f: Fighter = foes[id]
	var out: Array = []
	for tag: String in TAGS:
		if id in TAGS[tag]:
			out.append(tag)
	for flag: String in SEL_FLAG_WORDS:
		if f.get(flag):
			_sel_add_words(out, SEL_FLAG_WORDS[flag])
	_sel_add_words(out, SEL_WEAPON_WORDS.get(f.weapon_type, ""))
	if CRITS.get(id, {}).has("ranged"):
		_sel_add_words(out, "RANGED")
	if not f.spells.is_empty():
		_sel_add_words(out, "MAGIC")
	if not ("RANGED" in out or "MAGIC" in out):
		_sel_add_words(out, "MELEE")
	_sel_tags[id] = out
	return out


func _sel_add_words(out: Array, words: String) -> void:
	for w in words.split(" ", false):
		if not w in out:
			out.append(w)


## Rebuild the list from the search and the sort, and put the cursor back on keep
## (or on the first match, the one after RANDOM, if keep is gone).
func _sel_rebuild(keep: String) -> void:
	var terms := select_query.to_upper().split(" ", false)
	var ids: Array = []
	for id: String in CLASSES:
		if _sel_matches(id, terms):
			ids.append(id)
	var key: String = SEL_SORTS[select_sort]
	if key == "NAME":
		ids.sort_custom(func(a: String, b: String) -> bool:
			var x: String = foes[a].display_name
			var y: String = foes[b].display_name
			return x < y or (x == y and CLASSES.find(a) < CLASSES.find(b)))
	elif key != "ROSTER":
		var prop: String = SEL_STAT_PROPS[key]
		ids.sort_custom(func(a: String, b: String) -> bool:
			var x: int = foes[a].get(prop)
			var y: int = foes[b].get(prop)
			return x > y or (x == y and CLASSES.find(a) < CLASSES.find(b)))  # biggest first
	_sel_list = ["mix"] + ids
	var at := _sel_list.find(keep)
	_sel_i = at if at >= 0 else mini(1, _sel_list.size() - 1)
	_sel_scroll = 0
	_sel_show()


## Put the right fighters in the cells for the cursor and scroll position, and
## redraw. Only the fighter under the cursor animates.
func _sel_show() -> void:
	var rows := ceili(_sel_list.size() / float(SEL_COLS))
	var row := floori(_sel_i / float(SEL_COLS))
	if row < _sel_scroll:
		_sel_scroll = row
	elif row >= _sel_scroll + SEL_ROWS:
		_sel_scroll = row - SEL_ROWS + 1
	_sel_scroll = clampi(_sel_scroll, 0, maxi(0, rows - SEL_ROWS))
	select_id = _sel_list[_sel_i]
	for n in SEL_COLS * SEL_ROWS:
		var cell: Node2D = _sel_cells[n]
		var fit: Node2D = cell.get_child(0)
		for f: Fighter in fit.get_children():
			_sel_stow(f)
		var i := _sel_scroll * SEL_COLS + n
		cell.visible = i < _sel_list.size()
		cell.set_meta("id", _sel_list[i] if cell.visible else "")
		if cell.visible and _sel_list[i] != "mix":
			_sel_place(foes[_sel_list[i]], fit, Rect2(3, 3, 25, 24), 0.5, 0.4)
		cell.queue_redraw()
	if _sel_pv_fighter != null:
		_sel_stow(_sel_pv_fighter)
		_sel_pv_fighter = null
	if select_id != "mix":
		_sel_cur = foes[select_id]
		_sel_cur.process_mode = Node.PROCESS_MODE_INHERIT
		_sel_cur.set_pose("ready")
		_sel_pv_fighter = allies[select_id]
		_sel_place(_sel_pv_fighter, _sel_pv_fit, Rect2(2, 2, SEL_PV_SIZE.x - 4, SEL_PV_SIZE.y - 4), 1.3, 0.9)
		_sel_pv_fighter.process_mode = Node.PROCESS_MODE_INHERIT
		_sel_pv_fighter.set_pose("ready")
	else:
		_sel_cur = null
	_sel_pv.queue_redraw()
	_sel_top.queue_redraw()


## Move a fighter into a cell (or the preview box) scaled to fit the box, centred.
## The fit node's scale and position do the fitting: the fighter keeps its own.
func _sel_place(f: Fighter, fit: Node2D, box: Rect2, max_k: float, fallback_k: float) -> void:
	var bb: Rect2 = select_fit.get(f.cls, Rect2())
	var k := fallback_k
	var mid := Vector2(0, -26)
	if bb.size.x > 0.0 and bb.size.y > 0.0:
		k = minf(max_k, minf(box.size.x / bb.size.x, box.size.y / bb.size.y))
		mid = bb.get_center()
	fit.scale = Vector2.ONE * k
	fit.position = box.get_center() - mid * k
	f.get_parent().remove_child(f)
	fit.add_child(f)
	f.position = Vector2.ZERO
	f.ground_y = 0.0
	f.facing = 1
	f.scale = Vector2.ONE * Fighter.S * f.size  # (its _process, which sets this, is off)
	f.visible = true
	f.queue_redraw()


## Take a fighter back out of the grid, hidden and still.
func _sel_stow(f: Fighter) -> void:
	f.get_parent().remove_child(f)
	add_child(f)
	f.visible = false
	f.process_mode = Node.PROCESS_MODE_DISABLED
	f.set_pose("idle")


## Keys while the screen is up: arrows and page keys move, typing searches, Tab sorts,
## Enter picks, Esc goes back.
func _select_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed or _sel_loading:
		return
	var k: int = ev.keycode
	var last := _sel_list.size() - 1
	var page := SEL_COLS * SEL_ROWS
	match k:
		KEY_LEFT:
			_sel_goto(_sel_i - 1)
		KEY_RIGHT:
			_sel_goto(_sel_i + 1)
		KEY_UP:
			if _sel_i >= SEL_COLS:
				_sel_goto(_sel_i - SEL_COLS)
		KEY_DOWN:
			if floori(_sel_i / float(SEL_COLS)) < floori(last / float(SEL_COLS)):
				_sel_goto(mini(_sel_i + SEL_COLS, last))
		KEY_PAGEUP:
			_sel_goto(_sel_i - page)
		KEY_PAGEDOWN:
			_sel_goto(_sel_i + page)
		KEY_HOME:
			_sel_goto(0)
		KEY_END:
			_sel_goto(last)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				_sel_confirm()
		KEY_ESCAPE:
			if not ev.echo:
				_sel_back()
		KEY_BACKSPACE:
			if select_query != "":
				select_query = select_query.left(-1)
				_sel_rebuild(select_id)
		KEY_DELETE:
			if select_query != "":
				select_query = ""
				_sel_rebuild(select_id)
		KEY_TAB:
			select_sort = posmod(select_sort + (-1 if ev.shift_pressed else 1), SEL_SORTS.size())
			sfx("click")
			_sel_rebuild(select_id)
		_:
			if ev.unicode > 32 or (ev.unicode == 32 and select_query != "" and not select_query.ends_with(" ")):
				var ch := String.chr(ev.unicode).to_upper()
				if SEL_TYPEABLE.contains(ch) and not ev.ctrl_pressed and not ev.alt_pressed and select_query.length() < SEL_MAX_QUERY:
					select_query += ch
					_sel_rebuild(select_id)


## Move the cursor to index i (kept in range), with a click if it moved.
func _sel_goto(i: int) -> void:
	i = clampi(i, 0, _sel_list.size() - 1)
	if i != _sel_i:
		_sel_i = i
		sfx("click")
		_sel_show()


## Enter: the first time it picks YOU, the second the FOE, which starts the battle.
func _sel_confirm() -> void:
	var id: String = _sel_list[_sel_i]
	sfx("skill")
	if select_step == 1:
		select_pick = id
		select_step = 2
		for c: Node2D in _sel_cells:
			c.queue_redraw()
		_sel_top.queue_redraw()
	else:
		player_override = select_pick
		enemy_override = id
		random_override = 1  # random battles between these two, one after another
		start_with = ""
		select_step = 0
		get_tree().reload_current_scene()


## Esc: back from the foe to the YOU pick, or out of the screen into the battle it came from.
func _sel_back() -> void:
	sfx("click")
	if select_step == 2:
		select_step = 1
		for c: Node2D in _sel_cells:
			c.queue_redraw()
		var at := _sel_list.find(select_pick)
		if at >= 0:
			_sel_goto(at)
		_sel_top.queue_redraw()
	else:
		select_step = 0
		start_with = select_return
		get_tree().reload_current_scene()


func _sel_edge() -> Color:
	return Color("#e07070") if select_step == 2 else Color("#80a8f0")


func _sel_fill() -> Color:
	return Color("#702030") if select_step == 2 else Color("#203a78")


## One grid cell's backdrop (the fighter is its child, drawn over it). RANDOM has a label.
func _sel_draw_cell(cell: Node2D) -> void:
	var id: String = cell.get_meta("id", "")
	var col := Color("#1c2244")
	if select_step == 2 and id == select_pick:
		col = Color("#2a4a9a")  # the YOU pick
	cell.draw_rect(Rect2(1, 1, 29, 28), col.darkened(0.2))
	cell.draw_rect(Rect2(1, 1, 29, 14), col)
	if id == "mix":
		_text(cell, "RND", Vector2(10, 12), 1, Color(1, 0.9, 0.4))


## The big preview box behind the highlighted fighter.
func _sel_draw_pv() -> void:
	_sel_pv.draw_rect(Rect2(Vector2.ZERO, SEL_PV_SIZE), _sel_fill().darkened(0.45))
	_sel_pv.draw_rect(Rect2(0, 0, SEL_PV_SIZE.x, SEL_PV_SIZE.y * 0.5), _sel_fill().darkened(0.2))
	if select_id == "mix":
		_text(_sel_pv, "RND", Vector2(8, 28), 3, Color(1, 0.9, 0.4), true)


## Above the cells: the cursor's pulsing frame, a YOU tag on the first pick, the scroll bar.
func _sel_draw_top() -> void:
	if _sel_loading or _sel_cells.is_empty():
		return
	var pulse := 0.5 + 0.5 * sin(t * 12.0)
	var n := _sel_i - _sel_scroll * SEL_COLS
	if n >= 0 and n < _sel_cells.size() and (_sel_cells[n] as Node2D).visible:
		var r := Rect2((_sel_cells[n] as Node2D).position, Vector2(31, 30))
		_sel_top.draw_rect(r, Color(0.05, 0.03, 0.1), false, 1.0)
		_sel_top.draw_rect(r.grow(-1), _sel_edge().lerp(Color.WHITE, 0.3 + 0.6 * pulse), false, 1.0)
	if select_step == 2:
		for c: Node2D in _sel_cells:
			if c.visible and c.get_meta("id", "") == select_pick:
				_text(_sel_top, "YOU", c.position + Vector2(3, 3), 1, Color.WHITE, true)
	var rows := ceili(_sel_list.size() / float(SEL_COLS))
	if rows > SEL_ROWS:
		var track := SEL_ROWS * SEL_CELL.y
		_sel_top.draw_rect(Rect2(W - 2, SEL_GRID_Y, 2, track), Color(0, 0, 0, 0.5))
		_sel_top.draw_rect(Rect2(W - 2, SEL_GRID_Y + track * _sel_scroll / rows, 2, track * SEL_ROWS / rows), _sel_edge())


## The select screen's own drawing, on ui_layer in place of the battle's HUD:
## header (what to pick, the search, the count), and the panel for the fighter under the cursor.
func _draw_select() -> void:
	var L := ui_layer
	var edge := _sel_edge()
	L.draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.04, 0.09))
	L.draw_rect(Rect2(0, 0, W, 13), _sel_fill().darkened(0.2))
	L.draw_rect(Rect2(0, 12, W, 1), edge)
	_text(L, "CHOOSE FOE" if select_step == 2 else "CHOOSE YOU", Vector2(4, 4), 1, Color.WHITE)
	if _sel_loading or _sel_list.is_empty():
		_text(L, "LOADING...", Vector2(roundf((W - 40) * 0.5), 100), 1, Color(1, 0.9, 0.4))
		return
	var blink := fmod(t, 1.0) < 0.6
	_text(L, "FIND:" + select_query + ("_" if blink else ""), Vector2(52, 4), 1, Color(1, 0.95, 0.7))
	if select_query == "":
		_text(L, "TYPE TO SEARCH", Vector2(80, 4), 1, Color(0.5, 0.55, 0.7))
	var count := "TAB:%s %d/%d" % [SEL_SORTS[select_sort], _sel_list.size() - 1, CLASSES.size()]
	_text(L, count, Vector2(W - 4 - count.length() * 4, 4), 1, Color(0.75, 0.8, 0.95))
	if _sel_list.size() == 1:
		_text(L, "NO MATCHES", Vector2(roundf((W - 40) * 0.5), 60), 1, Color(1, 0.5, 0.4))
	# the panel
	L.draw_rect(Rect2(0, 135, W, H - 135), _sel_fill().darkened(0.5))
	L.draw_rect(Rect2(0, 135, W, 1), edge)
	var id: String = _sel_list[_sel_i]
	var tx := 62.0
	if id == "mix":
		_text(L, "RANDOM", Vector2(tx, 141), 2, Color.WHITE, true)
		_text(L, "A NEW FIGHTER EVERY BATTLE", Vector2(tx, 160), 1, Color(0.8, 0.85, 1.0))
		_text(L, "ANYONE IN THE CAST MAY TURN UP", Vector2(tx, 170), 1, Color(0.6, 0.65, 0.8))
		_draw_select_help(L, 218)
		return
	var f: Fighter = foes[id]
	_text(L, f.display_name, Vector2(tx, 140), 2, Color.WHITE, true)
	_text(L, f.class_title + " - " + f.weapon, Vector2(tx, 152), 1, Color(0.8, 0.85, 1.0))
	var sorted: String = SEL_SORTS[select_sort]
	var stats := [["HP", f.max_hp], ["DMG", f.dmg], ["HIT", f.hit], ["CRT", f.crt], ["DEF", f.def], ["EVA", f.eva]]
	for i in stats.size():
		var lab: String = stats[i][0]
		var hot := lab == sorted
		_text(L, lab, Vector2(tx + i * 31, 161), 1, Color(1, 0.9, 0.4) if hot else Color(0.55, 0.6, 0.8))
		_text(L, str(stats[i][1]), Vector2(tx + i * 31 + lab.length() * 4 + 3, 161), 1, Color(1, 0.9, 0.4) if hot else Color.WHITE)
	_text(L, " ".join(_sel_tags_of(id)).left(47), Vector2(tx, 168), 1, Color(0.5, 0.55, 0.7))
	var y := 176.0
	if f.skills.is_empty():
		_text(L, "NO SKILLS", Vector2(tx, y), 1, Color(0.5, 0.55, 0.7))
	for k: String in f.skills:
		var col: Color = SKILL_COLORS.get(k, Color.WHITE)
		_text(L, k.to_upper(), Vector2(tx, y), 1, col)
		var chance := int(f.skills[k])
		if chance > 0:
			var s := str(chance)
			_text(L, s, Vector2(tx + 46, y), 1, Color.WHITE)
			var gx := tx + 46 + s.length() * 4
			for j in SEL_PCT.length():
				if SEL_PCT[j] == "1":
					L.draw_rect(Rect2(gx + (j % 3), y + floorf(j / 3.0), 1, 1), Color.WHITE)
		_text(L, SKILL_INFO.get(k, ""), Vector2(tx + 66, y), 1, Color(0.7, 0.75, 0.9))
		y += 8.0
	if f.skills.size() <= 5:
		_draw_select_help(L, 218)


func _draw_select_help(L: CanvasItem, y: float) -> void:
	_text(L, "ARROWS MOVE  TAB SORT  ENTER PICK  ESC BACK", Vector2(4, y), 1, Color(0.45, 0.5, 0.65))


# ---- the stage select screen (S): the live stage behind, a searchable list below

var _ss_list: Array = []  # stage ids shown, "mix" (random) first
var _ss_i := 0
var _ss_scroll := 0
var _ss_words := {}  # id -> the string that search looks through
const SS_ROWS := 6


## Open the stage select: two fighters stand on the stage, and the list drives which stage
## (and which look of it) is drawn. Stages build what they need as they are shown, so
## changing `stage` live is safe.
func _stagesel_open() -> void:
	Engine.time_scale = 1.0
	_pick_enemy()
	reset()
	_ss_rebuild(stagesel_id)
	look = stagesel_look


## Everything search looks through for one stage: its name, id and the looks it has.
func _ss_words_of(id: String) -> String:
	if not _ss_words.has(id):
		_ss_words[id] = " " + (STAGE_NAMES[id] + " " + id + " " + " ".join(_looks_of(id)) + " " + " ".join(_ss_tags_of(id))).to_upper() + " "
	return _ss_words[id]


## A stage's tags: its STAGE_TAGS groups, with OUTDOOR first unless it is indoors, underground or in space.
func _ss_tags_of(id: String) -> Array:
	var out: Array = []
	for tag: String in STAGE_TAGS:
		if id in STAGE_TAGS[tag]:
			out.append(tag)
	if not ("INDOOR" in out or "UNDERGROUND" in out or "SPACE" in out):
		out.push_front("OUTDOOR")
	return out


## Rebuild the list from the search and put the cursor back on keep (or on the first match).
func _ss_rebuild(keep: String) -> void:
	var terms := stagesel_query.to_upper().split(" ", false)
	var ids: Array = []
	for id: String in STAGE_MODES:
		if id == "mix":
			continue
		var ok := true
		for term in terms:
			if not _ss_words_of(id).contains(term):
				ok = false
				break
		if ok:
			ids.append(id)
	_ss_list = ["mix"] + ids
	var at := _ss_list.find(keep)
	_ss_i = at if at >= 0 else mini(1, _ss_list.size() - 1)
	_ss_show(true)


## Show the stage under the cursor (a new stage starts on its "day" look).
func _ss_show(new_stage: bool) -> void:
	var id: String = _ss_list[_ss_i]
	if new_stage:
		stagesel_look = "day"
	stagesel_id = id
	stage = "plains" if id == "mix" else id
	_set_look(stagesel_look if stagesel_look in _looks_of(stage) else "day")
	stagesel_look = look
	if _ss_i < _ss_scroll:
		_ss_scroll = _ss_i
	elif _ss_i >= _ss_scroll + SS_ROWS:
		_ss_scroll = _ss_i - SS_ROWS + 1
	_ss_scroll = clampi(_ss_scroll, 0, maxi(0, _ss_list.size() - SS_ROWS))


func _ss_goto(i: int) -> void:
	i = clampi(i, 0, _ss_list.size() - 1)
	if i != _ss_i:
		_ss_i = i
		sfx("click")
		_ss_show(true)


## Keys on the stage select: up/down (and page keys) move, left/right change the look,
## typing searches, Enter picks the stage, Esc goes back to the battle.
func _stagesel_input(e: InputEvent) -> void:
	var ev := e as InputEventKey
	if ev == null or not ev.pressed or _ss_list.is_empty():
		return
	match ev.keycode:
		KEY_UP:
			_ss_goto(_ss_i - 1)
		KEY_DOWN:
			_ss_goto(_ss_i + 1)
		KEY_PAGEUP:
			_ss_goto(_ss_i - SS_ROWS)
		KEY_PAGEDOWN:
			_ss_goto(_ss_i + SS_ROWS)
		KEY_HOME:
			_ss_goto(0)
		KEY_END:
			_ss_goto(_ss_list.size() - 1)
		KEY_LEFT, KEY_RIGHT:
			var all := _looks_of(stage)
			if all.size() > 1:
				sfx("click")
				stagesel_look = all[posmod(all.find(look) + (1 if ev.keycode == KEY_RIGHT else -1), all.size())]
				_ss_show(false)
		KEY_ENTER, KEY_KP_ENTER:
			if not ev.echo:
				sfx("skill")
				if stagesel_id != "mix":
					stage_override = stagesel_id
					look_override = "" if look == "day" else look
				else:
					stage_override = "mix"
					look_override = ""
				_stagesel_leave()
		KEY_ESCAPE:
			if not ev.echo:
				sfx("click")
				_stagesel_leave()
		KEY_BACKSPACE:
			if stagesel_query != "":
				stagesel_query = stagesel_query.left(-1)
				_ss_rebuild(stagesel_id)
		KEY_DELETE:
			if stagesel_query != "":
				stagesel_query = ""
				_ss_rebuild(stagesel_id)
		_:
			if ev.unicode > 32 or (ev.unicode == 32 and stagesel_query != "" and not stagesel_query.ends_with(" ")):
				var ch := String.chr(ev.unicode).to_upper()
				if SEL_TYPEABLE.contains(ch) and not ev.ctrl_pressed and not ev.alt_pressed and stagesel_query.length() < SEL_MAX_QUERY:
					stagesel_query += ch
					_ss_rebuild(stagesel_id)


## Back to the battle the screen was opened from.
func _stagesel_leave() -> void:
	stagesel_on = false
	start_with = select_return
	get_tree().reload_current_scene()


## The stage select's drawing on ui_layer, over the live stage: a title bar and a list panel.
func _draw_stagesel() -> void:
	var L := ui_layer
	var edge := Color("#80a8f0")
	var id: String = _ss_list[_ss_i]
	L.draw_rect(Rect2(0, 0, W, 13), Color(0.05, 0.08, 0.2, 0.9))
	L.draw_rect(Rect2(0, 12, W, 1), edge)
	_text(L, "CHOOSE STAGE", Vector2(4, 4), 1, Color.WHITE)
	_text(L, "FIND:" + stagesel_query + ("_" if fmod(t, 1.0) < 0.6 else ""), Vector2(64, 4), 1, Color(1, 0.95, 0.7))
	if stagesel_query == "":
		_text(L, "TYPE A NAME OR A LOOK", Vector2(92, 4), 1, Color(0.5, 0.55, 0.7))
	var count := "%d/%d" % [_ss_list.size() - 1, STAGE_MODES.size() - 1]
	_text(L, count, Vector2(W - 4 - count.length() * 4, 4), 1, Color(0.75, 0.8, 0.95))
	if id == "mix":
		L.draw_rect(Rect2(0, 13, W, 153), Color(0.02, 0.02, 0.06, 0.8))
		_text(L, "RANDOM STAGE", Vector2(roundf((W - 96) * 0.5), 70), 2, Color.WHITE, true)
		_text(L, "A NEW STAGE EVERY BATTLE", Vector2(roundf((W - 96) * 0.5), 90), 1, Color(0.8, 0.85, 1.0))
	if _ss_list.size() == 1:
		_text(L, "NO MATCHES", Vector2(roundf((W - 40) * 0.5), 40), 1, Color(1, 0.5, 0.4), true)
	# the list panel
	L.draw_rect(Rect2(0, 166, W, H - 166), Color(0.03, 0.03, 0.08, 0.93))
	L.draw_rect(Rect2(0, 166, W, 1), edge)
	for row in SS_ROWS:
		var i := _ss_scroll + row
		if i >= _ss_list.size():
			break
		var y := 170.0 + row * 8
		var sid: String = _ss_list[i]
		var name: String = "RANDOM" if sid == "mix" else STAGE_NAMES[sid]
		if i == _ss_i:
			L.draw_rect(Rect2(3, y - 2, 124, 8), Color("#203a78"))
			L.draw_rect(Rect2(3, y - 2, 1, 8), Color(1, 0.9, 0.4))
		_text(L, name.left(30), Vector2(7, y), 1, Color.WHITE if i == _ss_i else Color(0.6, 0.65, 0.8))
	if _ss_list.size() > SS_ROWS:
		var th := 48.0 * SS_ROWS / _ss_list.size()
		L.draw_rect(Rect2(129, 168, 1, 48), Color(1, 1, 1, 0.12))
		L.draw_rect(Rect2(129, 168 + 48.0 * _ss_scroll / _ss_list.size(), 1, maxf(th, 3.0)), edge)
	var tx := 136.0
	_text(L, "STAGE %d" % _ss_i if id != "mix" else "RANDOM", Vector2(tx, 170), 1, Color(1, 0.9, 0.4))
	if id != "mix":
		var x := tx
		var all := _looks_of(id)
		for l: String in all:
			var s := l.to_upper()
			_text(L, s, Vector2(x, 180), 1, Color(1, 0.9, 0.4) if l == look else Color(0.5, 0.55, 0.7))
			x += s.length() * 4 + 4
		var line := ""
		var y := 190.0
		for w: String in _ss_tags_of(id):
			if line.length() + w.length() + 1 > 30:
				_text(L, line, Vector2(tx, y), 1, Color(0.5, 0.55, 0.7))
				line = ""
				y += 8.0
			line += (" " if line != "" else "") + w
		_text(L, line, Vector2(tx, y), 1, Color(0.5, 0.55, 0.7))
		_text(L, "LEFT/RIGHT: LOOK" if all.size() > 1 else "ONE LOOK ONLY", Vector2(tx, 206), 1, Color(0.6, 0.65, 0.8))
	_text(L, "ENTER PICK  ESC BACK", Vector2(tx, 214), 1, Color(0.45, 0.5, 0.65))
