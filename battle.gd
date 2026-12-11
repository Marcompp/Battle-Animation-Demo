extends Node2D
## Battle-scene director in the style of 16-bit tactics-RPG battle animations:
## snappy key-frame poses, dash-in melee, slash arcs, white hit flashes,
## screen shake, HP that drains tick by tick, critical wind-ups with
## afterimages, a "go-through" critical counter, and a ranged wind blade.
##
## Keys: 1-9 pick a scene, 0 toggles random-only mode, E cycles the foe, B cycles the stage, R replays, TAB toggles slow motion.

signal tick

const Fighter = preload("res://fighter.gd")

const W := 256
const H := 224
const GROUND := 150.0
const PANEL_Y := 168.0
# health bar presets to compare: [HP in one full bar, bar pixels per HP]; H cycles
const HP_STYLES := [[35, 2], [30, 3], [40, 2]]

const REACH := 34.0      # default striking distance (each fighter has .reach)
const RUN_SLACK := 8.0   # farther than reach + this -> run up first

const SKILL_COLORS := {
	"adept": Color(1, 0.85, 0.3), "astra": Color(0.6, 0.85, 1.0),
	"luna": Color(0.8, 0.8, 1.0), "sol": Color(1, 0.7, 0.3),
	"pavise": Color(0.45, 0.85, 1.0), "wrath": Color(1.0, 0.35, 0.3),
	"vengeance": Color(0.9, 0.45, 1.0), "parry": Color(0.85, 0.95, 1.0),
	"miracle": Color(1.0, 0.95, 0.55), "silencer": Color(0.75, 0.55, 1.0),
	"ignis": Color(1.0, 0.5, 0.2), "leech": Color(0.95, 0.3, 0.4),
	"bane": Color(0.6, 0.35, 0.8), "triforce": Color(1.0, 0.9, 0.4),
	"resolve": Color(0.55, 1.0, 0.5), "cancel": Color(0.3, 0.95, 0.9),
	"ward": Color(0.75, 0.65, 1.0),
	"sever": Color(0.9, 0.2, 0.35), "deadeye": Color(1.0, 0.55, 0.55),
	"grace": Color(1.0, 0.8, 0.95), "meteor": Color(1.0, 0.45, 0.1),
	"eclipse": Color(0.45, 0.4, 0.8), "counter": Color(0.4, 0.6, 1.0),
	"lock-in": Color(0.9, 1.0, 0.4),
	"endure": Color(1.0, 0.7, 0.45), "favor": Color(0.5, 1.0, 0.85),
	"sidestep": Color(0.7, 0.95, 1.0), "veteran": Color(0.8, 0.7, 0.5),
	"perfection": Color(1.0, 1.0, 0.75), "all-out": Color(1.0, 0.4, 0.55),
	"echo": Color(0.65, 0.75, 1.0), "topple": Color(0.85, 0.6, 0.3),
	"bravado": Color(1.0, 0.85, 0.5),
}

const SCENES := ["chain", "dodge", "crit", "counter", "ranged", "random", "aftercut", "adept", "skills", "skills2", "skills3", "skills4", "skills5", "skills6", "skills7", "skills8", "skills9", "skills10", "skills11", "skills12"]
const TITLES := {
	"chain": "1 HIT CHAIN",
	"dodge": "2 DODGE AND RUN-UP",
	"crit": "3 FAR CRITICAL - DASH",
	"counter": "4 CLOSE CRITICAL - CROSS CUT",
	"ranged": "5 RANGED",
	"random": "6 RANDOM BATTLE",
	"aftercut": "7 CROSS CUT - BATTLE GOES ON",
	"adept": "8 SKILL PROC - ADEPT",
	"skills": "9 SKILLS - LUNA SOL ASTRA",
	"skills2": "9 SKILLS - PAVISE WRATH VENGEANCE",
	"skills3": "9 SKILLS - PARRY MIRACLE",
	"skills4": "9 SKILLS - SILENCER",
	"skills5": "9 SKILLS - IGNIS LEECH BANE TRIFORCE",
	"skills6": "9 SKILLS - RESOLVE CANCEL",
	"skills7": "9 SKILLS - WARD",
	"skills8": "9 SKILLS - GRACE DEADEYE SEVER METEOR",
	"skills9": "9 SKILLS - LOCK-IN COUNTER ECLIPSE",
	"skills10": "9 SKILLS - ENDURE VETERAN SIDESTEP",
	"skills11": "9 SKILLS - ALL-OUT PERFECTION FAVOR",
	"skills12": "9 SKILLS - BRAVADO TOPPLE ECHO",
}

## Random-only mode: loop random battles forever and skip the scripted demos.
## Turn it on with the "Random Only" checkbox on the Battle node (Inspector),
## the 0 key at runtime, or by launching with `godot -- --random`.
@export var random_only := false

static var start_with := ""
static var slow := false
static var random_override := -1  # -1 = use export/cmdline, 0/1 = set by the 0 key

## Which fighter stands on the enemy side: "sword" (Vorn), "axe" (Brakk),
## "spear" (Halde), "bow" (Wynn), "staff" (Pell), "mage" (Serin), "horse"
## (Brenn, a lance knight), "horsesword" (Kael), "horseaxe" (Rusk),
## "horsebow" (Nessa), "horsestaff" (Tamsin), "camel" (Adeya, a staff-wielding
## camel rider), "drake" (Torvik, an axe rider on a flightless drake), "pegasus" (Skye), "armor" (Thorne), "rogue"
## (Vex), "fencer" (Luce), "witch" (Hesper), "dancer" (Amara), "priest"
## (Osric), "armoraxe" (Gorm), "armorbow" (Bastia), "armorsword" (Odran), "armorstaff" (Marek), "armormage" (Isolde), "bear" (Ursok,
## a bear that bites), "assassin" (Shae), "gryphon" (Galen, a sword
## knight on a gryphon), "phantom" (Roux, a phantom thief),
## "elephant" (Kesh, whose elephant gores with its tusks),
## "wolf" (Ashfang), "viking" (Sigrun, sword and round shield),
## "dragon" (Vaernyx, fangs and fire), "werewolf" (Fenrik, claws), "reaper" (Morvain, a scythe
## on a thestral; a 3% Silencer and Leech), "psychic" (Nyssa, an axe
## wielded by telekinesis), "gladiator" (Cassian, spear and round shield),
## "reindeer" (Tuva, whose reindeer fights with its antlers), "flail" (Baldric,
## a plate knight with a flail), "fishrider" (Marel, a harpoon from the back
## of a giant flying fish), "ninja" (Hayate, ninjato, shuriken and shadow clones),
## "minotaur" (Astera, who gores with her horns), "jester" (Jinx, juggling knives and acrobatics), "pirate" (Brannock, saber, peg leg and parrot), "horsemage" (Liora, a mage knight casting from
## horseback), "dragoon" (Draven, a lance on a drake), "valkyrie"
## (Hilde, a sword on a pegasus), "camelsword" (Tariq, shamshir and shield on a camel),
## "janissary" (Kasim, yatagan and matchlock musket), "musketeer" (Gaspard, rapier and musket), "nightlady" (Selene, a lady of the night with a whip), "lizard" (Sserra, a lizardfolk who bites), "goblin" (Snik, a goblin with a rusty axe), "bearrider" (Bjorn, a spear from bearback), "crossbow" (Ulric, a crossbowman), "bayonet" (Holt, a fusilier with a fixed bayonet), "martial" (Lin, a martial artist with punches and kicks), "gunslinger" (Della, two revolvers), "birdrider" (Wren, a sword from the back of a giant running bird), "magigirl" (Mira, a magical girl with a star wand), "wolfrider" (Talla, a bow from wolfback), "bard" (Orla, a bard whose lute casts spells), "inquisitor" (Severin, sword and lantern; Ward halves magic), "artificer" (Brixa, a repeating crossbow on clockwork wings), "merchant" (Gilbert, an axe and a fat purse), "miko" (Sayo, a shrine maiden's bow; Ward and Miracle), "elder" (Old Tobias, a gnarled staff), "gnome" (Pip, a garden gnome with an axe), "birdarcher" (Iona, a bow from the back of a giant running bird), "zulu" (Themba, iklwa spear and cowhide shield), "mistress" (Cordelia, a bullwhip; Grace), "kunoichi" (Ayame, a kusarigama), "sohei" (Genkai, a warrior monk with a naginata), "deepcaller" (Nhala, an eldritch caster on an anglerfish), "plaguedoc" (Corvus, a plague doctor with a scythe), "witchhunter" (Mathilde, a crossbow; Ward), "ringmaster" (Augustus, a ringmaster with a whip), "yeti" (Kangri, a yeti who fights with his fists), "occultist" (Malachai, a grimoire of forbidden rites), "monk" (Brother Anselm, a brawling friar who fights with his fists), "gazer" (Vorloth, a floating eye that casts with its gaze), "landsknecht" (Jorg, a flamberge zweihander), "cowboy" (Dusty, a six-shooter and a lasso from horseback), "adventurer" (Vera, an explorer with a whip and a torch), "kobold" (Skrik, a kobold with a dagger), "lord" (Alaric, a young lord with a royal spear), "pharaoh" (Sethepra, a pharaoh with a was-sceptre), "brigand" (Grusk, axe), "corsair" (Morwen, cutlass and flintlock), "samurai" (Kaito,
## katana and quickdraw), "hero" (Corin) or "mix" (random every
## battle). E cycles it.
@export_enum("sword", "axe", "spear", "bow", "staff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "assassin", "gryphon", "phantom", "elephant", "wolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "pirate", "horsemage", "dragoon", "valkyrie", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "samurai", "hero", "mix") var enemy_class := "mix"
static var enemy_override := ""
const ENEMY_MODES := ["sword", "axe", "spear", "bow", "staff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "assassin", "gryphon", "phantom", "elephant", "wolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "pirate", "horsemage", "dragoon", "valkyrie", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "samurai", "hero", "mix"]
## Who the player controls (right side), same names as above; default Corin.
## P cycles it.
@export_enum("hero", "sword", "axe", "spear", "bow", "staff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "assassin", "gryphon", "phantom", "elephant", "wolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "pirate", "horsemage", "dragoon", "valkyrie", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "samurai", "mix") var player_class := "hero"
static var player_override := ""
const PLAYER_MODES := ["hero", "sword", "axe", "spear", "bow", "staff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "assassin", "gryphon", "phantom", "elephant", "wolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "pirate", "horsemage", "dragoon", "valkyrie", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "samurai", "mix"]
const CLASSES := ["hero", "sword", "axe", "spear", "bow", "staff", "mage", "horse", "horsesword", "horseaxe", "horsebow", "horsestaff", "camel", "drake", "pegasus", "armor", "rogue", "fencer", "witch", "dancer", "priest", "armoraxe", "armorbow", "armorsword", "armorstaff", "armormage", "bear", "assassin", "gryphon", "phantom", "elephant", "wolf", "viking", "brigand", "corsair", "dragon", "werewolf", "reaper", "psychic", "gladiator", "reindeer", "flail", "fishrider", "ninja", "minotaur", "jester", "pirate", "horsemage", "dragoon", "valkyrie", "camelsword", "janissary", "musketeer", "nightlady", "lizard", "goblin", "bearrider", "crossbow", "bayonet", "martial", "gunslinger", "birdrider", "magigirl", "wolfrider", "bard", "inquisitor", "artificer", "merchant", "miko", "elder", "gnome", "birdarcher", "zulu", "mistress", "kunoichi", "sohei", "deepcaller", "plaguedoc", "witchhunter", "ringmaster", "yeti", "occultist", "monk", "gazer", "landsknecht", "cowboy", "adventurer", "kobold", "lord", "pharaoh", "samurai"]
## Battle backdrop: "plains", "desert", "snow" (a snowy mountain pass),
## "forest", "colosseum", "castle" (a torch-lit hall), "cave", "volcano",
## "bridge" (a rope bridge over a canyon), "swamp", "throne" (the throne room),
## "town", "beach", "ship" (the deck of a ship at sea), "garden" (a hedge
## garden), "foyer" (a mansion foyer), "graveyard", "ruins" (temple ruins),
## "skyisle" (a floating island), "frozenlake" (under the aurora), "bamboo",
## "sakura" (cherry blossoms), "autumn", "dungeon", "library", "tavern", "mine",
## "underwater", "airship", "crystal" (a crystal cave), "wheat", "pyramid",
## "crossroads", "western", "abyss", "battlefield" (an old battlefield),
## "ramparts" (castle ramparts), "tomb" (a pharaoh's tomb), "pineforest",
## "catacombs", "warzone" (a battle in full swing), "bifrost" (the rainbow
## bridge), "valhalla", "dojo", "jungle", "icepalace", "haunted" (a haunted
## mansion), "traintop" (on a speeding train), "alley", "spacestation",
## "coralreef", "clocktower" (inside the clockwork), "cathedral", "starfountain"
## (a fountain under the stars), "faerie" (a faerie glade), "volcanofort"
## (a volcano fortress), "oasis" (a desert oasis), "sunkenship", "arena" (a
## night tournament ring), "hauntedforest", "skytemple", "glacier", "bazaar"
## (a market bazaar), "shaolin" (a shaolin temple courtyard),
## "succubuscity" (a neon cyberpunk city in the underworld), "piratecove",
## "mushroomforest", "canyon" (a desert canyon), "lighthouse", "fairykingdom",
## "ghostship" (a haunted pirate ship), "volcanoisland", "skycastle", "circus",
## "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple",
## "clifftop" (a cliff overlook), "crystalcity" (an underworld city of crystal
## towers), "gnometown", "dragonlair", "ancientlibrary", "nightbazaar" (a
## desert bazaar at night), "sandpit" (a cave pit under the desert), "leviathan"
## (inside a leviathan), "babel" (the tower of babel), "elvencity", "tundra"
## (a frozen tundra), "steamfactory" (a steampunk factory), "wizardtower",
## "hauntedlighthouse", "skyport" (a sky pirate port), "coralpalace", "ropebridge"
## (over a misty ravine), "farmtown", "taiga" (taiga woods) or "mix" (random
## every battle). B cycles it.
@export_enum("plains", "desert", "snow", "forest", "colosseum", "castle", "cave", "volcano", "bridge", "swamp", "throne", "town", "beach", "ship", "garden", "foyer", "graveyard", "ruins", "skyisle", "frozenlake", "bamboo", "sakura", "autumn", "dungeon", "library", "tavern", "mine", "underwater", "airship", "crystal", "wheat", "pyramid", "crossroads", "western", "abyss", "battlefield", "ramparts", "tomb", "pineforest", "catacombs", "warzone", "bifrost", "valhalla", "dojo", "jungle", "icepalace", "haunted", "traintop", "alley", "spacestation", "coralreef", "clocktower", "cathedral", "starfountain", "faerie", "volcanofort", "oasis", "sunkenship", "arena", "hauntedforest", "skytemple", "glacier", "bazaar", "shaolin", "succubuscity", "piratecove", "mushroomforest", "canyon", "lighthouse", "fairykingdom", "ghostship", "volcanoisland", "skycastle", "circus", "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple", "clifftop", "crystalcity", "gnometown", "dragonlair", "ancientlibrary", "nightbazaar", "sandpit", "leviathan", "babel", "elvencity", "tundra", "steamfactory", "wizardtower", "hauntedlighthouse", "skyport", "coralpalace", "ropebridge", "farmtown", "taiga", "mix") var stage_choice := "plains"
static var stage_override := ""
static var hp_style := 0  # index into HP_STYLES
const STAGE_MODES := ["plains", "desert", "snow", "forest", "colosseum", "castle", "cave", "volcano", "bridge", "swamp", "throne", "town", "beach", "ship", "garden", "foyer", "graveyard", "ruins", "skyisle", "frozenlake", "bamboo", "sakura", "autumn", "dungeon", "library", "tavern", "mine", "underwater", "airship", "crystal", "wheat", "pyramid", "crossroads", "western", "abyss", "battlefield", "ramparts", "tomb", "pineforest", "catacombs", "warzone", "bifrost", "valhalla", "dojo", "jungle", "icepalace", "haunted", "traintop", "alley", "spacestation", "coralreef", "clocktower", "cathedral", "starfountain", "faerie", "volcanofort", "oasis", "sunkenship", "arena", "hauntedforest", "skytemple", "glacier", "bazaar", "shaolin", "succubuscity", "piratecove", "mushroomforest", "canyon", "lighthouse", "fairykingdom", "ghostship", "volcanoisland", "skycastle", "circus", "underworldwastes", "hauntedcastle", "snowvillage", "swamptemple", "clifftop", "crystalcity", "gnometown", "dragonlair", "ancientlibrary", "nightbazaar", "sandpit", "leviathan", "babel", "elvencity", "tundra", "steamfactory", "wizardtower", "hauntedlighthouse", "skyport", "coralpalace", "ropebridge", "farmtown", "taiga", "mix"]
var stage := "plains"
var foes := {}
var allies := {}

var player: Fighter
var enemy: Fighter
var fx_layer := Node2D.new()
var ui_layer := Node2D.new()
var fx: Array = []
var flash := 0.0
var dim := 0.0
var fade := 1.0
var shake := 0.0
var t := 0.0
var caption := ""
var current := "chain"
var banner := ""
var banner_t := 0.0
var active: Object = null
var rng := RandomNumberGenerator.new()
var cancelled := {}  # Fighter -> true: their next attack is cancelled (Cancel)
var landed := false  # some blow of the current turn connected


# ---------------------------------------------------------------- setup

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.04, 0.04, 0.08))
	Engine.time_scale = 0.3 if slow else 1.0
	rng.randomize()
	# the whole cast exists twice: facing right on the foe side, facing left
	# on the player side, so any class can fight any class (mirrors too)
	foes = _roster(80.0, 1)
	allies = _roster(176.0, -1)
	enemy = foes["sword"]
	player = allies["hero"]
	add_child(fx_layer)
	add_child(ui_layer)
	fx_layer.draw.connect(_draw_fx)
	ui_layer.draw.connect(_draw_ui)
	_main()


## Build one of every fighter at x, facing fc. Corin is "hero".
func _roster(x: float, fc: int) -> Dictionary:
	var vorn := _make("VORN", "IRON BLADE", 30, 14, 72, 6, x, fc, Color(1.0, 0.6, 0.7), {
		"hair": Color("#20202a"), "skin": Color("#d9a878"), "tunic": Color("#6a2e6e"),
		"tunic2": Color("#4a1e4e"), "coat": Color("#4f6b2e"), "pants": Color("#3a3a30"),
		"boots": Color("#2e2a22"), "belt": Color("#a07030"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#f0f0f0"), "gold": Color("#a08040"), "grip": Color("#3a2a1a"),
		"band": Color("#b03030"), "eye": Color("#100808")})
	vorn.skills = {"wrath": 0, "adept": 20, "luna": 15, "lock-in": 0}
	vorn.def = 4
	vorn.eva = -2
	var brakk := _make("BRAKK", "STEEL AXE", 38, 18, 64, 8, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#3a2414"), "skin": Color("#c88a5a"), "arm": Color("#c88a5a"),
		"arm2": Color("#a06c44"), "tunic": Color("#6a4a2a"), "tunic2": Color("#4a321c"),
		"coat": Color("#9a7a48"), "pants": Color("#3a4a5a"), "boots": Color("#3a2a1a"),
		"belt": Color("#c0a040"), "blade": Color("#b8c0c8"), "blade_hi": Color("#f4f4f4"),
		"gold": Color("#a08040"), "grip": Color("#7a4a22"), "band": Color("#c03020"),
		"eye": Color("#100808")})
	brakk.weapon_type = "axe"
	brakk.long_hair = false
	brakk.cape = false
	brakk.bulk = 1.2
	brakk.skills = {"adept": 15, "vengeance": 20}
	brakk.def = 6
	brakk.eva = -7
	var halde := _make("HALDE", "STEEL SPEAR", 34, 17, 78, 10, x, fc, Color(0.6, 1.0, 0.85), {
		"hair": Color("#5a3a1a"), "skin": Color("#e0b088"), "arm": Color("#56627a"),
		"arm2": Color("#424c60"), "tunic": Color("#7a8aa0"), "tunic2": Color("#56627a"),
		"coat": Color("#2a6a5a"), "pants": Color("#3a3a4a"), "boots": Color("#2a2a30"),
		"belt": Color("#b09040"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c0a040"), "grip": Color("#8a6038"), "band": Color("#d04040"),
		"helm": Color("#9aa8b8"), "eye": Color("#100808")})
	halde.weapon_type = "spear"
	halde.reach = 46.0
	halde.helmet = true
	halde.long_hair = false
	halde.cape = false
	halde.bulk = 0.4
	halde.skills = {"pavise": 12, "luna": 12}
	halde.def = 7
	halde.eva = -3
	var wynn := _make("WYNN", "LONGBOW", 28, 15, 85, 12, x, fc, Color(0.75, 1.0, 0.6), {
		"hair": Color("#a0482a"), "skin": Color("#f0c49c"), "tunic": Color("#3d6a34"),
		"tunic2": Color("#2a4c24"), "coat": Color("#7a5a34"), "pants": Color("#4a3a2a"),
		"boots": Color("#3a2a1a"), "belt": Color("#c09040"), "blade": Color("#d8dde4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c0a040"), "grip": Color("#8a5a2a"),
		"band": Color("#e0d070"), "eye": Color("#102010")})
	wynn.weapon_type = "bow"
	wynn.skills = {"adept": 15, "astra": 10, "resolve": 0}
	wynn.def = 3
	wynn.eva = 4
	var pell := _make("PELL", "OAK STAFF", 33, 15, 82, 14, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#1a1612"), "skin": Color("#d8a070"), "arm": Color("#d8a070"),
		"arm2": Color("#b07c50"), "tunic": Color("#d08a3a"), "tunic2": Color("#a8682a"),
		"coat": Color("#5a3a6a"), "pants": Color("#e0d0b0"), "boots": Color("#4a3a2a"),
		"belt": Color("#5a3a6a"), "blade": Color("#d0c0a0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c0c8d0"), "grip": Color("#9a6a38"), "band": Color("#3060c0"),
		"eye": Color("#100808")})
	pell.weapon_type = "staff"
	pell.reach = 38.0
	pell.long_hair = false
	pell.cape = false
	pell.bulk = 0.6
	pell.skills = {"adept": 25, "sol": 10, "triforce": 12}
	pell.def = 5
	pell.eva = 1
	var serin := _make("SERIN", "FIRE TOME", 26, 17, 80, 8, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#d0d0e0"), "skin": Color("#f0d0b0"), "tunic": Color("#5a3a8a"),
		"tunic2": Color("#3e2864"), "coat": Color("#4a2e78"), "pants": Color("#2a2030"),
		"boots": Color("#2a2030"), "belt": Color("#e0c060"), "blade": Color("#f0ead0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#8a2a2a"),
		"band": Color("#e0c060"), "helm": Color("#4a2e78"), "eye": Color("#201030")})
	serin.weapon_type = "tome"
	serin.hood = true
	serin.robe = true
	serin.long_hair = false
	serin.cape = false
	serin.spells = ["fire", "thunder", "wind"]
	serin.skills = {"meteor": 24, "sol": 10, "triforce": 12}
	serin.def = 2
	serin.eva = 3
	var brenn := _make("BRENN", "STEEL LANCE", 36, 18, 75, 6, x, fc, Color(1.0, 0.7, 0.6), {
		"hair": Color("#4a2a18"), "skin": Color("#e8b890"), "tunic": Color("#a83a3a"),
		"tunic2": Color("#7a2828"), "coat": Color("#3a5aa8"), "pants": Color("#4a3a2a"),
		"boots": Color("#2a2018"), "belt": Color("#e0c060"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#8a6038"),
		"band": Color("#f0f0f0"), "helm": Color("#c0c8d0"), "eye": Color("#100808"),
		"horse": Color("#8a5a32"), "horse2": Color("#6a4224"), "mane": Color("#2a1a10")})
	brenn.weapon_type = "spear"
	brenn.mounted = true
	brenn.reach = 48.0
	brenn.front_pad = 12.0
	brenn.helmet = true
	brenn.long_hair = false
	brenn.skills = {"adept": 10, "sol": 10}
	brenn.def = 6
	brenn.eva = -5
	# cavalry for the other weapons: same horse build, own gear and coat
	var kael := _make("KAEL", "STEEL BLADE", 34, 17, 80, 10, x, fc, Color(0.7, 0.8, 1.0), {
		"hair": Color("#e0c070"), "skin": Color("#f0c098"), "tunic": Color("#2a5a9a"),
		"tunic2": Color("#1e4272"), "coat": Color("#e0e0e8"), "pants": Color("#3a3a4a"),
		"boots": Color("#2a2a30"), "belt": Color("#e0c060"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#3a2a1a"),
		"band": Color("#3060c0"), "eye": Color("#100808"),
		"horse": Color("#b8b8c0"), "horse2": Color("#8a8a94"), "mane": Color("#4a4a52")})
	kael.mounted = true
	kael.reach = 47.0
	kael.front_pad = 12.0
	kael.skills = {"adept": 15, "parry": 15}
	kael.def = 6
	kael.eva = -2
	var rusk := _make("RUSK", "STEEL AXE", 40, 20, 68, 6, x, fc, Color(1.0, 0.7, 0.4), {
		"hair": Color("#6a2a14"), "skin": Color("#c88a5a"), "arm": Color("#c88a5a"),
		"arm2": Color("#a06c44"), "tunic": Color("#5a6a2a"), "tunic2": Color("#424e1e"),
		"coat": Color("#8a5a2a"), "pants": Color("#3a3024"), "boots": Color("#2a2018"),
		"belt": Color("#c0a040"), "blade": Color("#b8c0c8"), "blade_hi": Color("#f4f4f4"),
		"gold": Color("#a08040"), "grip": Color("#7a4a22"), "band": Color("#c0a040"),
		"eye": Color("#100808"),
		"horse": Color("#2a2420"), "horse2": Color("#1a1612"), "mane": Color("#5a4a3a")})
	rusk.weapon_type = "axe"
	rusk.mounted = true
	rusk.reach = 47.0
	rusk.front_pad = 12.0
	rusk.bulk = 1.2
	rusk.long_hair = false
	rusk.cape = false
	rusk.skills = {"vengeance": 20, "luna": 10}
	rusk.def = 6
	rusk.eva = -7
	var nessa := _make("NESSA", "SHORTBOW", 30, 16, 85, 10, x, fc, Color(0.8, 1.0, 0.6), {
		"hair": Color("#1a1a22"), "skin": Color("#e0b088"), "tunic": Color("#8a3a5a"),
		"tunic2": Color("#6a2a44"), "coat": Color("#c8a060"), "pants": Color("#4a3a2a"),
		"boots": Color("#3a2a1a"), "belt": Color("#e0c060"), "blade": Color("#d8dde4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#8a5a2a"),
		"band": Color("#e0d070"), "eye": Color("#102010"),
		"horse": Color("#c89a5a"), "horse2": Color("#a07840"), "mane": Color("#f0e0c0")})
	nessa.weapon_type = "bow"
	nessa.mounted = true
	nessa.front_pad = 12.0
	nessa.skills = {"adept": 20, "astra": 10}
	nessa.def = 4
	nessa.eva = 2
	var tamsin := _make("TAMSIN", "IRON STAFF", 32, 16, 82, 12, x, fc, Color(1.0, 0.9, 0.6), {
		"hair": Color("#8a5a2a"), "skin": Color("#e8b890"), "tunic": Color("#2a7a6a"),
		"tunic2": Color("#1e5a4e"), "coat": Color("#a03a2a"), "pants": Color("#e0d0b0"),
		"boots": Color("#4a3a2a"), "belt": Color("#a03a2a"), "blade": Color("#c0c8d0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c0c8d0"), "grip": Color("#6a6e78"),
		"band": Color("#e0c060"), "eye": Color("#100808"),
		"horse": Color("#7a3a22"), "horse2": Color("#5a2a18"), "mane": Color("#f0f0f0")})
	tamsin.weapon_type = "staff"
	tamsin.mounted = true
	tamsin.reach = 49.0
	tamsin.front_pad = 12.0
	tamsin.skills = {"adept": 25, "pavise": 10}
	tamsin.def = 5
	tamsin.eva = 1
	var adeya := _make("ADEYA", "DUNE STAFF", 34, 16, 80, 12, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#1a1210"), "skin": Color("#b07a50"), "tunic": Color("#2a4a8a"),
		"tunic2": Color("#1e3668"), "coat": Color("#b0402a"), "pants": Color("#e8dcc0"),
		"boots": Color("#6a4a2a"), "belt": Color("#e0b040"), "blade": Color("#e0c070"),
		"blade_hi": Color("#fff0c0"), "gold": Color("#e0b040"), "grip": Color("#7a5030"),
		"band": Color("#e0b040"), "helm": Color("#e8e0d0"), "eye": Color("#100808"),
		"horse": Color("#c8a070"), "horse2": Color("#a07c50"), "mane": Color("#7a5a38")})
	adeya.weapon_type = "staff"
	adeya.mounted = true
	adeya.camel = true
	adeya.hood = true  # desert head wrap
	adeya.long_hair = false
	adeya.reach = 54.0
	adeya.front_pad = 16.0
	adeya.skills = {"sol": 15, "adept": 15}
	adeya.def = 5
	adeya.eva = 0
	var torvik := _make("TORVIK", "BEARDED AXE", 40, 20, 70, 8, x, fc, Color(1.0, 0.6, 0.35), {
		"hair": Color("#c8c0b0"), "skin": Color("#d8a07a"), "tunic": Color("#3a3a44"),
		"tunic2": Color("#28282f"), "coat": Color("#6a2a1a"), "pants": Color("#4a3a2a"),
		"boots": Color("#2a2018"), "belt": Color("#a07a3a"), "blade": Color("#c0c8d0"),
		"blade_hi": Color("#f4f4f4"), "gold": Color("#c09040"), "grip": Color("#5a3a1e"),
		"band": Color("#c03a1a"), "helm": Color("#7a7e88"), "eye": Color("#100808"),
		"horse": Color("#4a7a3a"), "horse2": Color("#33582a"), "mane": Color("#e8dcb0"),
		"belly": Color("#c8b070")})
	torvik.weapon_type = "axe"
	torvik.mounted = true
	torvik.drake = true
	torvik.helmet = true
	torvik.long_hair = false
	torvik.bulk = 1.1
	torvik.reach = 46.0
	torvik.front_pad = 12.0
	torvik.skills = {"vengeance": 15, "luna": 12}
	torvik.def = 6
	torvik.eva = -6
	var galen := _make("GALEN", "STEEL SWORD", 32, 17, 84, 12, x, fc, Color(0.85, 0.75, 0.5), {
		"hair": Color("#6a3a1a"), "skin": Color("#e8b890"), "tunic": Color("#2a6a7a"),
		"tunic2": Color("#1e4e5a"), "coat": Color("#a83a2a"), "pants": Color("#3a3a44"),
		"boots": Color("#3a2a1a"), "belt": Color("#e0c060"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#3a2a1a"),
		"band": Color("#e8e0c0"), "helm": Color("#b8c0c8"), "eye": Color("#100808"),
		"horse": Color("#c8a060"), "horse2": Color("#9a7a44"), "mane": Color("#5a3a1e"),
		"feather": Color("#f0ece0"), "beak": Color("#e8b830"),
		"wing": Color("#a87a48"), "wing2": Color("#7a5630")})
	galen.mounted = true
	galen.winged = true
	galen.gryphon = true
	galen.helmet = true
	galen.long_hair = false
	galen.reach = 44.0
	galen.front_pad = 12.0
	galen.cape = false
	galen.skills = {"adept": 15, "luna": 15}
	galen.def = 6
	galen.eva = 0
	var skye := _make("SKYE", "SLIM LANCE", 28, 15, 85, 12, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#e8c060"), "skin": Color("#f0c8a0"), "tunic": Color("#3a8a8a"),
		"tunic2": Color("#286868"), "coat": Color("#e8e8f0"), "pants": Color("#e0e0e8"),
		"boots": Color("#8a5a3a"), "belt": Color("#e0c060"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#a07040"),
		"band": Color("#c83040"), "helm": Color("#c0c8d0"), "eye": Color("#102030"),
		"horse": Color("#f4f4fa"), "horse2": Color("#c4c8dc"), "mane": Color("#8ab0e0"),
		"wing": Color("#e4ecfc"), "wing2": Color("#a8b8dc")})
	skye.weapon_type = "spear"
	skye.mounted = true
	skye.winged = true
	skye.reach = 46.0
	skye.front_pad = 12.0
	skye.cape = false
	skye.skills = {"adept": 20, "astra": 12}
	skye.def = 4
	skye.eva = 3
	var thorne := _make("THORNE", "HEAVY LANCE", 35, 19, 70, 3, x, fc, Color(0.8, 0.85, 1.0), {
		"hair": Color("#3a2a20"), "skin": Color("#d8a880"), "tunic": Color("#8890a0"),
		"tunic2": Color("#5a6070"), "coat": Color("#6a7080"), "pants": Color("#6a7080"),
		"boots": Color("#40444e"), "belt": Color("#c0a040"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d0b048"), "grip": Color("#6a4a30"),
		"band": Color("#c03030"), "helm": Color("#a8b0c0"), "eye": Color("#101018"),
		"arm": Color("#8890a0"), "arm2": Color("#5a6070"), "shield": Color("#2a4a8a")})
	thorne.weapon_type = "spear"
	thorne.armored = true
	thorne.bulk = 1.6
	thorne.reach = 40.0
	thorne.front_pad = 3.0
	thorne.long_hair = false
	thorne.cape = false
	thorne.skills = {"pavise": 25, "sol": 12}
	thorne.def = 9
	thorne.eva = -11
	var vex := _make("VEX", "KNIVES", 26, 14, 90, 20, x, fc, Color(0.75, 0.6, 1.0), {
		"hair": Color("#2a2030"), "skin": Color("#e0b898"), "tunic": Color("#4a3a5a"),
		"tunic2": Color("#352a42"), "coat": Color("#2a2a38"), "pants": Color("#30303c"),
		"boots": Color("#1e1a20"), "belt": Color("#8a6a40"), "blade": Color("#d8dce8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#a08050"), "grip": Color("#3a2a20"),
		"band": Color("#a02838"), "helm": Color("#3a2a4a"), "eye": Color("#e8d040")})
	vex.weapon_type = "dagger"
	vex.hood = true
	vex.reach = 24.0
	vex.long_hair = false
	vex.cape = true
	vex.bulk = 0.8
	vex.skills = {"wrath": 0, "adept": 25, "luna": 12}
	vex.def = 3
	vex.eva = 9
	var luce := _make("LUCE", "RAPIER", 27, 15, 95, 18, x, fc, Color(1.0, 0.75, 0.85), {
		"hair": Color("#b04030"), "skin": Color("#f0c8a8"), "tunic": Color("#ecebf2"),
		"tunic2": Color("#c8c8d8"), "coat": Color("#2a6a4a"), "pants": Color("#2a3a3a"),
		"boots": Color("#3a2a22"), "belt": Color("#d0b048"), "blade": Color("#dce4f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#5a2a2a"),
		"band": Color("#2a6a4a"), "helm": Color("#c0c8d0"), "eye": Color("#103020"),
		"arm": Color("#ecebf2"), "arm2": Color("#c8c8d8")})
	luce.weapon_type = "rapier"
	luce.reach = 36.0
	luce.cape = true
	luce.bulk = 0.85
	luce.skills = {"astra": 15, "adept": 15, "parry": 20}
	luce.def = 4
	luce.eva = 8
	var kaito := _make("KAITO", "KATANA", 29, 17, 90, 22, x, fc, Color(0.85, 0.9, 1.0), {
		"hair": Color("#1a1418"), "skin": Color("#eec8a0"), "tunic": Color("#2c3a6a"),
		"tunic2": Color("#1e2850"), "coat": Color("#3a3440"), "pants": Color("#3a3440"),
		"boots": Color("#d8d0c0"), "belt": Color("#a02828"), "blade": Color("#e4e8f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#5a5048"), "grip": Color("#202028"),
		"band": Color("#f0f0f0"), "eye": Color("#201010"), "saya": Color("#6a1a1a"),
		"collar": Color("#f0ece4")})
	kaito.weapon_type = "katana"
	kaito.samurai = true
	kaito.robe = true  # wide hakama
	kaito.reach = 36.0
	kaito.long_hair = false
	kaito.cape = false
	kaito.bulk = 0.7
	kaito.skills = {"parry": 15, "luna": 15, "sever": 25}
	kaito.def = 4
	kaito.eva = 8
	var corin := _make("CORIN", "STEEL BLADE", 32, 16, 88, 18, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#6b3e26"), "skin": Color("#f2c79a"), "tunic": Color("#2b4c9a"),
		"tunic2": Color("#1d3370"), "coat": Color("#c43c3c"), "pants": Color("#3a3048"),
		"boots": Color("#5a3a22"), "belt": Color("#e0b040"), "blade": Color("#dfe8f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#6a3a20"),
		"band": Color("#e8e8e8"), "eye": Color("#1a1020")})
	corin.skills = {"adept": 30, "astra": 12, "sol": 15}
	corin.def = 5
	corin.eva = 4
	var hesper := _make("HESPER", "HEX WAND", 24, 18, 82, 10, x, fc, Color(0.8, 0.5, 1.0), {
		"hair": Color("#1e1a2a"), "skin": Color("#f0d0b4"), "tunic": Color("#4a2a6a"),
		"tunic2": Color("#351e4e"), "coat": Color("#4a2a6a"), "pants": Color("#20202a"),
		"boots": Color("#2a1a1a"), "belt": Color("#a040c0"), "blade": Color("#e8e0f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#f0d060"), "grip": Color("#6a4a2a"),
		"band": Color("#a040c0"), "helm": Color("#24202e"), "eye": Color("#40a040"),
		"straw": Color("#d8b860")})
	hesper.weapon_type = "tome"
	hesper.wand = true
	hesper.broom = true
	hesper.witch_hat = true
	hesper.robe = true
	hesper.long_hair = true
	hesper.cape = false
	hesper.hover = 9.0
	hesper.bulk = 0.85
	hesper.spells = ["hex", "fire"]
	hesper.skills = {"cancel": 15, "leech": 0, "vengeance": 15}
	hesper.def = 2
	hesper.eva = 5
	var amara := _make("AMARA", "SILK SABRE", 25, 14, 92, 15, x, fc, Color(1.0, 0.7, 0.8), {
		"hair": Color("#e8a040"), "skin": Color("#c89070"), "tunic": Color("#f0c040"),
		"tunic2": Color("#c89a28"), "coat": Color("#e05a6a"), "pants": Color("#c89070"),
		"boots": Color("#f0c040"), "belt": Color("#40b0a0"), "blade": Color("#e0e8f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#f0c040"), "grip": Color("#6a2a3a"),
		"band": Color("#40b0a0"), "eye": Color("#201010"), "arm": Color("#c89070"),
		"arm2": Color("#b07c60"), "ribbon": Color("#f080a0"), "ribbon2": Color("#40b0a0")})
	amara.weapon_type = "sabre"
	amara.dancer = true
	amara.robe = true
	amara.long_hair = true
	amara.cape = false
	amara.bulk = 0.75
	amara.skills = {"adept": 30, "astra": 10, "miracle": 25, "grace": 0}
	amara.def = 3
	amara.eva = 8
	var osric := _make("OSRIC", "HOLY STAFF", 30, 16, 85, 6, x, fc, Color(1.0, 0.95, 0.6), {
		"hair": Color("#8a6a4a"), "skin": Color("#e8c0a0"), "tunic": Color("#f0eee6"),
		"tunic2": Color("#d0ccc0"), "coat": Color("#f0eee6"), "pants": Color("#d0ccc0"),
		"boots": Color("#8a6a40"), "belt": Color("#e0c050"), "blade": Color("#f0f0f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c048"), "grip": Color("#a07a48"),
		"band": Color("#e8c048"), "helm": Color("#f4f2ea"), "eye": Color("#203040"),
		"gem": Color("#50a0e0")})
	osric.weapon_type = "holystaff"
	osric.mitre = true
	osric.robe = true
	osric.long_hair = false
	osric.cape = false
	osric.reach = 38.0
	osric.skills = {"sol": 30, "pavise": 15, "miracle": 35, "favor": 0}
	osric.def = 5
	osric.eva = -1
	var gorm := _make("GORM", "WAR AXE", 42, 21, 62, 4, x, fc, Color(1.0, 0.6, 0.5), {
		"hair": Color("#2a1a14"), "skin": Color("#c89070"), "tunic": Color("#5a5e68"),
		"tunic2": Color("#3a3e48"), "coat": Color("#7a2a2a"), "pants": Color("#4a4e58"),
		"boots": Color("#2a2a30"), "belt": Color("#8a6a3a"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#f0f0f0"), "gold": Color("#9a7a40"), "grip": Color("#4a3020"),
		"band": Color("#a02a2a"), "helm": Color("#6e7280"), "eye": Color("#100808"),
		"arm": Color("#5a5e68"), "arm2": Color("#3a3e48"), "shield": Color("#7a2a2a"),
		"horn": Color("#e8dcc0")})
	gorm.weapon_type = "axe"
	gorm.armored = true
	gorm.horns = true
	gorm.bulk = 1.7
	gorm.reach = 36.0
	gorm.front_pad = 3.0
	gorm.long_hair = false
	gorm.cape = false
	gorm.skills = {"pavise": 15, "vengeance": 15}
	gorm.def = 8
	gorm.eva = -12
	var bastia := _make("BASTIA", "GREATBOW", 40, 19, 60, 3, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#d8c8a0"), "skin": Color("#d8a888"), "tunic": Color("#6a7470"),
		"tunic2": Color("#46504c"), "coat": Color("#2e5a46"), "pants": Color("#56605c"),
		"boots": Color("#2a302e"), "belt": Color("#7a5a30"), "blade": Color("#d0d4d8"),
		"blade_hi": Color("#f4f4f4"), "gold": Color("#b8943a"), "grip": Color("#6a4424"),
		"band": Color("#2e7a56"), "helm": Color("#7c8884"), "eye": Color("#0c1010"),
		"arm": Color("#6a7470"), "arm2": Color("#46504c"), "shield": Color("#2e5a46"),
		"horn": Color("#e8dcc0")})
	bastia.weapon_type = "bow"
	bastia.armored = true
	bastia.bulk = 1.6
	bastia.front_pad = 3.0
	bastia.long_hair = false
	bastia.cape = false
	bastia.skills = {"pavise": 15, "luna": 20, "deadeye": 15}
	bastia.def = 8
	bastia.eva = -12
	var odran := _make("ODRAN", "BROADSWORD", 37, 19, 74, 6, x, fc, Color(0.7, 0.8, 1.0), {
		"hair": Color("#3a2a1a"), "skin": Color("#e0b090"), "tunic": Color("#8a94a4"),
		"tunic2": Color("#5e6878"), "coat": Color("#24386a"), "pants": Color("#6a7484"),
		"boots": Color("#3a404c"), "belt": Color("#c0a050"), "blade": Color("#dce2ea"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d0b050"), "grip": Color("#2a1e14"),
		"band": Color("#f0f0f0"), "helm": Color("#a8b2c0"), "eye": Color("#100808"),
		"arm": Color("#8a94a4"), "arm2": Color("#5e6878"), "shield": Color("#24386a"),
		"horn": Color("#e8dcc0")})
	odran.armored = true
	odran.bulk = 1.6
	odran.reach = 36.0
	odran.front_pad = 3.0
	odran.long_hair = false
	odran.cape = false
	odran.skills = {"pavise": 15, "parry": 20}
	odran.def = 8
	odran.eva = -9
	var marek := _make("MAREK", "WARDEN STAFF", 37, 18, 76, 8, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#5a3a1a"), "skin": Color("#c89070"), "tunic": Color("#9a7a48"),
		"tunic2": Color("#6e5430"), "coat": Color("#2e5a3a"), "pants": Color("#7a6040"),
		"boots": Color("#3a2e20"), "belt": Color("#5a3a1a"), "blade": Color("#c8b080"),
		"blade_hi": Color("#fff0c0"), "gold": Color("#d8b860"), "grip": Color("#5a3a1e"),
		"band": Color("#2e5a3a"), "helm": Color("#d0a860"), "eye": Color("#100808"),
		"arm": Color("#9a7a48"), "arm2": Color("#6e5430"), "shield": Color("#2e5a3a"),
		"horn": Color("#e8dcc0")})
	marek.weapon_type = "staff"
	marek.armored = true
	marek.bulk = 1.6
	marek.reach = 40.0
	marek.front_pad = 3.0
	marek.long_hair = false
	marek.cape = false
	marek.skills = {"pavise": 15, "adept": 20}
	marek.def = 8
	marek.eva = -7
	var isolde := _make("ISOLDE", "THUNDER TOME", 33, 18, 76, 6, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#e0d8f0"), "skin": Color("#f0c8a8"), "tunic": Color("#6a6480"),
		"tunic2": Color("#4a4460"), "coat": Color("#4a2a6a"), "pants": Color("#5a5470"),
		"boots": Color("#2a2434"), "belt": Color("#d0b050"), "blade": Color("#f0ead0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b858"), "grip": Color("#a03050"),
		"band": Color("#b080e0"), "helm": Color("#8a84a4"), "eye": Color("#201030"),
		"arm": Color("#6a6480"), "arm2": Color("#4a4460"), "shield": Color("#4a2a6a"),
		"horn": Color("#e8dcc0")})
	isolde.weapon_type = "tome"
	isolde.armored = true
	isolde.bulk = 1.5
	isolde.front_pad = 3.0
	isolde.long_hair = false
	isolde.cape = false
	isolde.spells = ["thunder", "fire"]
	isolde.skills = {"pavise": 12, "ignis": 12}
	isolde.def = 7
	isolde.eva = -6
	var ursok := _make("URSOK", "FANGS", 48, 20, 65, 8, x, fc, Color(1.0, 0.7, 0.45), {
		"hair": Color("#4a2e1a"), "skin": Color("#6a4228"), "tunic": Color("#6a4228"),
		"tunic2": Color("#4a2e1a"), "coat": Color("#6a4228"), "pants": Color("#4a2e1a"),
		"boots": Color("#2a1a10"), "belt": Color("#4a2e1a"), "blade": Color("#f0e8d8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#f0e8d8"), "grip": Color("#4a2e1a"),
		"band": Color("#6a4228"), "eye": Color("#100808"),
		"horse": Color("#6a4228"), "horse2": Color("#4a2e1a"), "belly": Color("#b08860"),
		"mane": Color("#1a1010")})
	ursok.weapon_type = "fang"
	ursok.bear = true
	ursok.reach = 54.0  # the head reaches well past the body
	ursok.front_pad = 18.0
	ursok.skills = {"wrath": 0, "vengeance": 20, "leech": 0}
	ursok.def = 4
	ursok.eva = -9
	var shae := _make("SHAE", "SHADOW KNIFE", 28, 16, 92, 25, x, fc, Color(0.7, 0.55, 1.0), {
		"hair": Color("#d0d0e0"), "skin": Color("#e8c0a0"), "tunic": Color("#26242e"),
		"tunic2": Color("#1a1820"), "coat": Color("#1e1c26"), "pants": Color("#22202a"),
		"boots": Color("#141218"), "belt": Color("#5a4a6a"), "blade": Color("#b8a8e0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#7a6a9a"), "grip": Color("#2a2030"),
		"band": Color("#3a3448"), "mask": Color("#8a1a2a"), "eye": Color("#c8a0ff")})
	shae.weapon_type = "dagger"
	shae.assassin = true
	shae.mask = true
	shae.reach = 24.0
	shae.long_hair = true
	shae.cape = false
	shae.bulk = 0.6
	shae.skills = {"silencer": 15, "adept": 20}
	shae.def = 3
	shae.eva = 10
	var roux := _make("ROUX", "CANE BLADE", 27, 15, 90, 20, x, fc, Color(0.9, 0.85, 1.0), {
		"hair": Color("#1a1420"), "skin": Color("#f0c8a8"), "tunic": Color("#f0f0f4"),
		"tunic2": Color("#c8c8d4"), "coat": Color("#1a1a24"), "pants": Color("#1e1e28"),
		"boots": Color("#141418"), "belt": Color("#c8a040"), "blade": Color("#e0e4ec"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b040"), "grip": Color("#1a1a24"),
		"band": Color("#b01830"), "helm": Color("#16161e"), "mask": Color("#f8f8ff"),
		"eye": Color("#3060c0"), "arm": Color("#1a1a24"), "arm2": Color("#121218")})
	roux.weapon_type = "dagger"
	roux.phantom = true
	roux.top_hat = true
	roux.domino = true
	roux.reach = 28.0
	roux.long_hair = false
	roux.cape = true
	roux.bulk = 0.6
	roux.skills = {"adept": 25, "astra": 12, "bane": 8}
	roux.def = 4
	roux.eva = 7
	var kesh := _make("KESH", "TUSKS", 52, 21, 66, 5, x, fc, Color(1.0, 0.8, 0.55), {
		"hair": Color("#1a1210"), "skin": Color("#a87050"), "tunic": Color("#e0a030"),
		"tunic2": Color("#b07820"), "coat": Color("#a02840"), "pants": Color("#f0e8d8"),
		"boots": Color("#5a3a1a"), "belt": Color("#3060a0"), "blade": Color("#f0ead8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c050"), "grip": Color("#5a3a1a"),
		"band": Color("#3060a0"), "helm": Color("#f0e8d8"), "eye": Color("#100808"),
		"horse": Color("#8a8a92"), "horse2": Color("#6a6a74"), "mane": Color("#3a3a40")})
	kesh.weapon_type = "tusk"
	kesh.mounted = true
	kesh.elephant = true
	kesh.hood = true  # wrapped turban
	kesh.long_hair = false
	kesh.cape = false
	kesh.reach = 58.0
	kesh.front_pad = 22.0
	kesh.skills = {"vengeance": 15, "pavise": 12}
	kesh.def = 5
	kesh.eva = -12
	var ashfang := _make("ASHFANG", "FANGS", 30, 17, 86, 18, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#5a5e68"), "skin": Color("#7a7e88"), "tunic": Color("#7a7e88"),
		"tunic2": Color("#5a5e68"), "coat": Color("#7a7e88"), "pants": Color("#5a5e68"),
		"boots": Color("#2a2c30"), "belt": Color("#5a5e68"), "blade": Color("#f0e8d8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#f0e8d8"), "grip": Color("#5a5e68"),
		"band": Color("#7a7e88"), "eye": Color("#e8c040"),
		"horse": Color("#7a7e88"), "horse2": Color("#55585f"), "belly": Color("#d8d8d0"),
		"mane": Color("#1a1a1e")})
	ashfang.weapon_type = "fang"
	ashfang.wolf = true
	ashfang.reach = 46.0
	ashfang.front_pad = 14.0
	ashfang.skills = {"adept": 25, "astra": 10, "leech": 0}
	ashfang.def = 3
	ashfang.eva = 6
	var sigrun := _make("SIGRUN", "NORSE BLADE", 36, 18, 80, 10, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#e8c060"), "skin": Color("#f0c8a8"), "tunic": Color("#3a5a7a"),
		"tunic2": Color("#28405a"), "coat": Color("#6a4a2e"), "pants": Color("#5a4a3a"),
		"boots": Color("#3a2a1e"), "belt": Color("#8a6a3a"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#f4f4f4"), "gold": Color("#b08a40"), "grip": Color("#4a3020"),
		"band": Color("#a02a2a"), "helm": Color("#7a7e88"), "eye": Color("#2a5a8a"),
		"fur": Color("#8a6a48"), "rim": Color("#4a4e58"), "shield": Color("#a82a24"),
		"shield2": Color("#e8dcc0")})
	sigrun.viking = true
	sigrun.bulk = 0.6
	sigrun.long_hair = false
	sigrun.front_pad = 4.0
	sigrun.skills = {"pavise": 18, "vengeance": 15}
	sigrun.def = 6
	sigrun.eva = -2
	var grusk := _make("GRUSK", "BEARDED AXE", 40, 19, 62, 12, x, fc, Color(1.0, 0.6, 0.35), {
		"hair": Color("#5a2a14"), "skin": Color("#c88a5a"), "arm": Color("#c88a5a"),
		"arm2": Color("#a06c44"), "tunic": Color("#4a3a2a"), "tunic2": Color("#32261a"),
		"coat": Color("#5a4a34"), "pants": Color("#4a3a30"), "boots": Color("#2a2018"),
		"belt": Color("#6a4a2a"), "blade": Color("#a8b0b8"), "blade_hi": Color("#e8e8e8"),
		"gold": Color("#7a6a50"), "grip": Color("#5a3a1a"), "band": Color("#a83020"),
		"eye": Color("#100808"), "fur": Color("#5a4636")})
	grusk.weapon_type = "axe"
	grusk.brigand = true
	grusk.long_hair = false
	grusk.cape = false
	grusk.bulk = 1.6
	grusk.skills = {"wrath": 0, "vengeance": 20}
	grusk.def = 4
	grusk.eva = -4
	var morwen := _make("MORWEN", "CUTLASS", 32, 17, 84, 14, x, fc, Color(0.5, 0.9, 1.0), {
		"hair": Color("#2a1a1a"), "skin": Color("#d8a07a"), "tunic": Color("#e8e0d0"),
		"tunic2": Color("#c0b8a8"), "coat": Color("#2a3a6a"), "pants": Color("#3a3028"),
		"boots": Color("#1e1a16"), "belt": Color("#2a1e14"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#4a2a18"),
		"band": Color("#b02028"), "helm": Color("#1a1a20"), "eye": Color("#100808"),
		"arm": Color("#2a3a6a"), "arm2": Color("#1e2a50"), "sash": Color("#b02028"),
		"gun": Color("#5a5e66")})
	morwen.corsair = true
	morwen.long_hair = false
	morwen.cape = false
	morwen.skills = {"adept": 20, "luna": 15}
	morwen.def = 3
	morwen.eva = 4
	var vaernyx := _make("VAERNYX", "FANGS", 54, 21, 72, 10, x, fc, Color(1.0, 0.55, 0.3), {
		"hair": Color("#2a1010"), "skin": Color("#8a2a24"), "tunic": Color("#8a2a24"),
		"tunic2": Color("#5a1a18"), "coat": Color("#8a2a24"), "pants": Color("#5a1a18"),
		"boots": Color("#2a1010"), "belt": Color("#5a1a18"), "blade": Color("#f0e8d8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c060"), "grip": Color("#5a1a18"),
		"band": Color("#8a2a24"), "eye": Color("#f0c040"),
		"horse": Color("#9a2e26"), "horse2": Color("#621c18"), "belly": Color("#e0b068"),
		"mane": Color("#2a0e0c"), "wing": Color("#c05a34"), "horn": Color("#e8dcc0")})
	vaernyx.weapon_type = "fang"
	vaernyx.dragon = true
	vaernyx.reach = 60.0
	vaernyx.front_pad = 22.0
	vaernyx.skills = {"ignis": 18}
	vaernyx.def = 5
	vaernyx.eva = -10
	var fenrik := _make("FENRIK", "CLAWS", 40, 19, 80, 15, x, fc, Color(0.7, 0.75, 1.0), {
		"hair": Color("#3a3a44"), "skin": Color("#6a6670"), "arm": Color("#6a6670"),
		"arm2": Color("#4e4a54"), "tunic": Color("#5a5660"), "tunic2": Color("#423e48"),
		"coat": Color("#4a4650"), "pants": Color("#3a3040"), "boots": Color("#4e4a54"),
		"belt": Color("#2a2228"), "blade": Color("#f0ead8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#a8a090"), "grip": Color("#3a3a44"), "band": Color("#3a3a44"),
		"eye": Color("#f0d040"), "belly": Color("#a8a4a8"), "mane": Color("#141018")})
	fenrik.weapon_type = "claw"
	fenrik.werewolf = true
	fenrik.long_hair = false
	fenrik.cape = false
	fenrik.bulk = 1.3
	fenrik.skills = {"astra": 12, "leech": 0}
	fenrik.def = 4
	fenrik.eva = 0
	var morvain := _make("MORVAIN", "DEATH SCYTHE", 34, 19, 75, 12, x, fc, Color(0.6, 1.0, 0.95), {
		"hair": Color("#1a1622"), "skin": Color("#e4dcc4"), "arm": Color("#1e1a26"),
		"arm2": Color("#14111a"), "tunic": Color("#1e1a26"), "tunic2": Color("#14111a"),
		"coat": Color("#18141f"), "pants": Color("#1e1a26"), "boots": Color("#0e0c12"),
		"belt": Color("#5a4e6a"), "blade": Color("#c4cad6"), "blade_hi": Color("#ffffff"),
		"gold": Color("#7a7088"), "grip": Color("#3a2c24"), "band": Color("#1e1a26"),
		"helm": Color("#221e2c"), "eye": Color("#a8fff4"),
		"horse": Color("#22222a"), "horse2": Color("#141418"), "mane": Color("#3a3a46"),
		"wing": Color("#2c2a34"), "wing2": Color("#1a1920"), "rib": Color("#55535f"), "bone": Color("#6e6c7a")})
	morvain.weapon_type = "scythe"
	morvain.mounted = true
	morvain.winged = true
	morvain.thestral = true
	morvain.reaper = true
	morvain.reach = 46.0
	morvain.front_pad = 12.0
	morvain.long_hair = false
	morvain.bulk = 0.4
	morvain.skills = {"silencer": 3, "leech": 0}
	morvain.def = 5
	morvain.eva = -1
	var nyssa := _make("NYSSA", "IRON AXE", 28, 16, 82, 12, x, fc, Color(0.85, 0.55, 1.0), {
		"hair": Color("#d8c8f0"), "skin": Color("#f0d0c0"), "tunic": Color("#3a2a6a"),
		"tunic2": Color("#281c4c"), "coat": Color("#2e2258"), "pants": Color("#2e2258"),
		"boots": Color("#1e1638"), "belt": Color("#d0a840"), "blade": Color("#c8d0dc"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#6a4a30"),
		"band": Color("#e0c050"), "gem": Color("#e070ff"), "eye": Color("#c040e0")})
	nyssa.weapon_type = "axe"
	nyssa.psychic = true
	nyssa.hover = 4.0
	nyssa.robe = true
	nyssa.cape = false
	nyssa.long_hair = false
	nyssa.reach = 40.0
	nyssa.skills = {"grace": 0, "adept": 15, "cancel": 15}
	nyssa.def = 2
	nyssa.eva = 5
	var cassian := _make("CASSIAN", "HASTA", 36, 15, 82, 14, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#3a2414"), "skin": Color("#d8a070"), "arm": Color("#c4bca8"),
		"arm2": Color("#b8845a"), "tunic": Color("#d8a070"), "tunic2": Color("#b8845a"),
		"coat": Color("#f0e8d4"), "pants": Color("#d8a070"), "boots": Color("#7a4e2a"),
		"belt": Color("#c8a048"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#f0d070"), "grip": Color("#7a5a38"), "band": Color("#c82828"),
		"helm": Color("#c8a048"), "grille": Color("#2a2018"), "shield": Color("#a82820"),
		"strap": Color("#6a4424"), "eye": Color("#ffffff")})
	cassian.weapon_type = "spear"
	cassian.gladiator = true
	cassian.long_hair = false
	cassian.cape = false
	cassian.bulk = 0.8
	cassian.reach = 46.0
	cassian.skills = {"adept": 20, "pavise": 12}
	cassian.def = 6
	cassian.eva = -1
	var tuva := _make("TUVA", "ANTLERS", 38, 16, 80, 10, x, fc, Color(0.75, 0.95, 1.0), {
		"hair": Color("#2a1a12"), "skin": Color("#f0c8a8"), "tunic": Color("#2a50a8"),
		"tunic2": Color("#1e3a80"), "coat": Color("#c83030"), "pants": Color("#1e2a50"),
		"boots": Color("#8a6a4a"), "belt": Color("#e8c040"), "blade": Color("#d8c8a8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#5a3a1a"),
		"band": Color("#c83030"), "helm": Color("#c83030"), "eye": Color("#100808"),
		"horse": Color("#8a7258"), "horse2": Color("#6a5642"), "mane": Color("#e8e0d0"),
		"belly": Color("#ece6d8"), "antler": Color("#dccaa6")})
	tuva.weapon_type = "antler"
	tuva.mounted = true
	tuva.reindeer = true
	tuva.hood = true
	tuva.long_hair = false
	tuva.cape = false
	tuva.reach = 52.0
	tuva.front_pad = 16.0
	tuva.skills = {"adept": 18, "pavise": 10, "miracle":15}
	tuva.def = 6
	tuva.eva = -3
	var baldric := _make("BALDRIC", "MORNINGSTAR", 40, 18, 72, 8, x, fc, Color(1.0, 0.9, 0.6), {
		"hair": Color("#6a4a2a"), "skin": Color("#e0b090"), "tunic": Color("#a0a8b8"),
		"tunic2": Color("#6a7282"), "coat": Color("#7a8292"), "pants": Color("#7a8292"),
		"boots": Color("#4a4e58"), "belt": Color("#d0a840"), "blade": Color("#b8c0cc"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b848"), "grip": Color("#6a4a30"),
		"band": Color("#f0c838"), "helm": Color("#c4ccd8"), "eye": Color("#101018"),
		"arm": Color("#a0a8b8"), "arm2": Color("#6a7282"), "shield": Color("#a82424"),
		"iron": Color("#3a3c46")})
	baldric.weapon_type = "flail"
	baldric.armored = true
	baldric.bulk = 1.6
	baldric.reach = 40.0
	baldric.front_pad = 3.0
	baldric.long_hair = false
	baldric.cape = false
	baldric.skills = {"pavise": 15, "luna": 10}
	baldric.def = 8
	baldric.eva = -8
	var marel := _make("MAREL", "HARPOON", 32, 15, 82, 12, x, fc, Color(0.55, 0.85, 1.0), {
		"hair": Color("#e8c890"), "skin": Color("#e0b088"), "tunic": Color("#2a9a8a"),
		"tunic2": Color("#1e7266"), "coat": Color("#c89a58"), "pants": Color("#2a4a5a"),
		"boots": Color("#3a2a20"), "belt": Color("#c89a58"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c89a58"), "grip": Color("#8a6a40"),
		"band": Color("#e8d040"), "eye": Color("#102030"), "rope": Color("#e0d0a8"),
		"horse": Color("#3a8ac0"), "horse2": Color("#286890"), "mane": Color("#e8803a"),
		"belly": Color("#d8eef0"), "fin": Color("#e8803a")})
	marel.weapon_type = "spear"
	marel.mounted = true
	marel.fish = true
	marel.harpoon = true
	marel.hover = 8.0
	marel.reach = 48.0
	marel.front_pad = 14.0
	marel.cape = false
	marel.skills = {"astra": 10, "adept": 15, "cancel": 12}
	marel.def = 5
	marel.eva = 1
	var hayate := _make("HAYATE", "NINJATO", 26, 14, 90, 22, x, fc, Color(0.55, 0.5, 0.75), {
		"hair": Color("#1a1a24"), "skin": Color("#e8c0a0"), "tunic": Color("#22222e"),
		"tunic2": Color("#16161f"), "coat": Color("#1c1c26"), "pants": Color("#22222e"),
		"boots": Color("#2e2e3a"), "belt": Color("#8a2020"), "blade": Color("#d4dae4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#4a4a54"), "grip": Color("#3a3a4a"),
		"band": Color("#a02424"), "helm": Color("#1c1c26"), "eye": Color("#101010"),
		"saya": Color("#2e1c1c")})
	hayate.ninja = true
	hayate.long_hair = false
	hayate.cape = false
	hayate.skills = {"adept": 25, "astra": 10, "resolve": 0, "grace": 0}
	hayate.def = 3
	hayate.eva = 9
	var astera := _make("ASTERA", "HORNS", 46, 18, 74, 10, x, fc, Color(1.0, 0.7, 0.5), {
		"hair": Color("#2a1810"), "skin": Color("#8a5434"), "arm": Color("#8a5434"),
		"arm2": Color("#6a3e24"), "tunic": Color("#5a3a22"), "tunic2": Color("#3e2816"),
		"coat": Color("#a83228"), "pants": Color("#7a4a2e"), "boots": Color("#241612"),
		"belt": Color("#d0a040"), "blade": Color("#f0e8d4"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c050"), "grip": Color("#5a3a22"), "band": Color("#a83228"),
		"horn": Color("#efe4c8"), "muzzle": Color("#c89a7a"), "eye": Color("#140806")})
	astera.weapon_type = "horn"
	astera.minotaur = true
	astera.cape = false
	astera.bulk = 1.6
	astera.reach = 30.0
	astera.front_pad = 2.0
	astera.skills = {"wrath": 0, "vengeance": 15}
	astera.def = 4
	astera.eva = -6
	var jinx := _make("JINX", "JUGGLING KNIVES", 27, 14, 88, 20, x, fc, Color(1.0, 0.75, 0.35), {
		"hair": Color("#3a2030"), "skin": Color("#f4ece6"), "tunic": Color("#c0283a"),
		"tunic2": Color("#e8b830"), "coat": Color("#c0283a"), "pants": Color("#c0283a"),
		"pants2": Color("#e8b830"), "boots": Color("#3a2a5a"), "belt": Color("#3a2a5a"),
		"blade": Color("#dce0ea"), "blade_hi": Color("#ffffff"), "gold": Color("#f4d35a"),
		"grip": Color("#5a2a6a"), "band": Color("#c0283a"), "eye": Color("#202040"),
		"ruff": Color("#f4f4f8")})
	jinx.weapon_type = "dagger"
	jinx.jester = true
	jinx.reach = 24.0
	jinx.long_hair = false
	jinx.cape = false
	jinx.skills = {"astra": 15, "luna": 10, "resolve": 0}
	jinx.def = 3
	jinx.eva = 8
	var brannock := _make("BRANNOCK", "SABER", 34, 16, 80, 14, x, fc, Color(0.55, 1.0, 0.6), {
		"hair": Color("#3a2416"), "skin": Color("#d8a07a"), "tunic": Color("#f0ece0"),
		"tunic2": Color("#2a3a6a"), "coat": Color("#5a3a24"), "pants": Color("#4a4038"),
		"boots": Color("#1e1a16"), "belt": Color("#2a1e14"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8a838"), "grip": Color("#3a2418"),
		"band": Color("#c02a2a"), "eye": Color("#100808"), "arm": Color("#f0ece0"),
		"arm2": Color("#d0cabc"), "peg": Color("#8a6438"), "patch": Color("#141010"),
		"ruff": Color("#f4f0e8"), "parrot": Color("#2ea84a"), "parrot2": Color("#d83030"),
		"beak": Color("#f0c040")})
	brannock.pirate = true
	brannock.long_hair = false
	brannock.cape = false
	brannock.bulk = 0.6
	brannock.skills = {"astra": 12, "vengeance": 15}
	brannock.def = 5
	brannock.eva = 1
	var liora := _make("LIORA", "THUNDER TOME", 30, 17, 82, 10, x, fc, Color(0.85, 0.75, 1.0), {
		"hair": Color("#e8d49a"), "skin": Color("#f0c8a8"), "tunic": Color("#5a3a8a"),
		"tunic2": Color("#3e2864"), "coat": Color("#ece6f4"), "pants": Color("#3a2a4a"),
		"boots": Color("#2a2030"), "belt": Color("#e0c060"), "blade": Color("#f0ead0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#2a4a9a"),
		"band": Color("#e0c060"), "eye": Color("#201030"),
		"horse": Color("#ecebf0"), "horse2": Color("#c4c2cc"), "mane": Color("#b8b0d0"),
		"drape": Color("#4a2e78"), "drape2": Color("#8ad0ff")})
	liora.weapon_type = "tome"
	liora.mounted = true
	liora.caparison = true
	liora.reach = 47.0
	liora.front_pad = 12.0
	liora.spells = ["thunder", "fire", "wind"]
	liora.skills = {"sol": 12, "eclipse": 10}
	liora.def = 3
	liora.eva = 3
	var draven := _make("DRAVEN", "WYRM LANCE", 38, 18, 78, 12, x, fc, Color(0.6, 0.75, 1.0), {
		"hair": Color("#2a2a34"), "skin": Color("#e0b090"), "tunic": Color("#2a3a6a"),
		"tunic2": Color("#1e2a50"), "coat": Color("#7a1a22"), "pants": Color("#2a2a34"),
		"boots": Color("#1e1e24"), "belt": Color("#c0a040"), "blade": Color("#d4dae4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8a040"), "grip": Color("#3a2a20"),
		"band": Color("#b02028"), "helm": Color("#4a5468"), "eye": Color("#0a0a10"),
		"horse": Color("#2e4a8a"), "horse2": Color("#20366a"), "mane": Color("#d8c890"),
		"belly": Color("#c8b880")})
	draven.weapon_type = "spear"
	draven.mounted = true
	draven.drake = true
	draven.dragoon = true
	draven.long_hair = false
	draven.bulk = 0.8
	draven.reach = 50.0
	draven.front_pad = 12.0
	draven.skills = {"adept": 15, "luna": 12}
	draven.def = 7
	draven.eva = -4
	var hilde := _make("HILDE", "SKY BLADE", 30, 16, 84, 14, x, fc, Color(0.95, 0.9, 0.6), {
		"hair": Color("#f0d890"), "skin": Color("#f0c8a8"), "tunic": Color("#3a5a9a"),
		"tunic2": Color("#2a4274"), "coat": Color("#e8eef8"), "pants": Color("#d8dce8"),
		"boots": Color("#8a6a3a"), "belt": Color("#e0c060"), "blade": Color("#e0e6f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#5a3a20"),
		"band": Color("#e0c060"), "helm": Color("#c8d0dc"), "eye": Color("#103050"),
		"plate": Color("#d8dee8"),
		"horse": Color("#c8cede"), "horse2": Color("#9aa2b8"), "mane": Color("#f0e0a0"),
		"wing": Color("#fffaf0"), "wing2": Color("#e0c878")})
	hilde.mounted = true
	hilde.winged = true
	hilde.valkyrie = true
	hilde.long_hair = false
	hilde.cape = false
	hilde.reach = 44.0
	hilde.front_pad = 12.0
	hilde.skills = {"miracle":15, "astra": 10, "sol": 15}
	hilde.def = 5
	hilde.eva = 2
	var tariq := _make("TARIQ", "SHAMSHIR", 36, 17, 80, 12, x, fc, Color(1.0, 0.85, 0.55), {
		"hair": Color("#1a1210"), "skin": Color("#b07a50"), "tunic": Color("#e8dcc0"),
		"tunic2": Color("#c8b898"), "coat": Color("#2a6a6a"), "pants": Color("#e8dcc0"),
		"boots": Color("#6a4a2a"), "belt": Color("#c03a2a"), "blade": Color("#e0e4ea"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#3a2418"),
		"band": Color("#c03a2a"), "helm": Color("#f0ece0"), "eye": Color("#100808"),
		"mask": Color("#2a6a6a"), "gem": Color("#c02a40"), "shield": Color("#2a6a6a"),
		"shield2": Color("#e0b040"),
		"horse": Color("#a8784a"), "horse2": Color("#86603a"), "mane": Color("#6a4a2a")})
	tariq.mounted = true
	tariq.camel = true
	tariq.shamshir = true
	tariq.mask = true
	tariq.long_hair = false
	tariq.cape = false
	tariq.reach = 50.0
	tariq.front_pad = 16.0
	tariq.skills = {"pavise": 12, "adept": 15}
	tariq.def = 6
	tariq.eva = -2
	var kasim := _make("KASIM", "YATAGAN", 34, 16, 82, 14, x, fc, Color(0.6, 0.75, 1.0), {
		"hair": Color("#2a1a10"), "skin": Color("#d8a07a"), "tunic": Color("#b83030"),
		"tunic2": Color("#8a2020"), "coat": Color("#2a4a8a"), "pants": Color("#e8e0d0"),
		"boots": Color("#a82424"), "belt": Color("#e0b040"), "blade": Color("#dce2ea"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#ece4d4"),
		"band": Color("#e0b040"), "helm": Color("#f2eee4"), "eye": Color("#100808"),
		"arm": Color("#2a4a8a"), "arm2": Color("#1e3668"), "stock": Color("#6a3e1e"),
		"barrel": Color("#5a5e66")})
	kasim.janissary = true
	kasim.long_hair = false
	kasim.cape = false
	kasim.bulk = 0.5
	kasim.skills = {"adept": 15, "luna": 12}
	kasim.def = 5
	kasim.eva = 1
	var gaspard := _make("GASPARD", "RAPIER", 30, 15, 88, 16, x, fc, Color(0.6, 0.7, 1.0), {
		"hair": Color("#3a2416"), "skin": Color("#f0c8a0"), "tunic": Color("#e8e4dc"),
		"tunic2": Color("#c8c4bc"), "coat": Color("#1e2e6a"), "pants": Color("#3a3040"),
		"boots": Color("#2a1e16"), "belt": Color("#8a6a3a"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#3a2a20"),
		"band": Color("#d8b050"), "helm": Color("#2a2026"), "eye": Color("#100808"),
		"tabard": Color("#2a4aa8"), "cross": Color("#eef0f6"), "plume": Color("#f4f0f0"),
		"plume2": Color("#c02838"), "stock": Color("#6a3e1e"), "barrel": Color("#5a5e66")})
	gaspard.weapon_type = "rapier"
	gaspard.musketeer = true
	gaspard.long_hair = true
	gaspard.cape = true
	gaspard.skills = {"parry": 15, "adept": 15, "veteral": 0}
	gaspard.def = 4
	gaspard.eva = 5
	var selene := _make("SELENE", "VELVET WHIP", 26, 15, 86, 18, x, fc, Color(0.85, 0.5, 0.9), {
		"hair": Color("#1a1018"), "skin": Color("#f0d0c0"), "tunic": Color("#8a1030"),
		"tunic2": Color("#b01838"), "coat": Color("#2c0e3c"), "pants": Color("#2c0e3c"),
		"boots": Color("#140810"), "belt": Color("#140810"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#2a1410"),
		"band": Color("#8a1030"), "eye": Color("#c890e0"), "arm": Color("#160c18"),
		"arm2": Color("#0e0810"), "mask": Color("#120a14"), "corset": Color("#120a14"),
		"lacing": Color("#d0183a"), "boa": Color("#5a2070"), "rose": Color("#d0183a"),
		"leaf": Color("#2a6a2a"), "whip": Color("#3a1e14")})
	selene.weapon_type = "whip"
	selene.nightlady = true
	selene.robe = true
	selene.long_hair = true
	selene.cape = false
	selene.bulk = 0.75
	selene.reach = 50.0
	selene.skills = {"astra": 12, "eclipse": 12, "cancel": 15, "grace": 0}
	selene.def = 3
	selene.eva = 7
	var sserra := _make("SSERRA", "FANGS", 32, 16, 80, 14, x, fc, Color(0.6, 1.0, 0.6), {
		"hair": Color("#2e6a3a"), "skin": Color("#3e8a4a"), "arm": Color("#3e8a4a"),
		"arm2": Color("#2e6a3a"), "tunic": Color("#3e8a4a"), "tunic2": Color("#2e6a3a"),
		"coat": Color("#7a5a32"), "pants": Color("#3e8a4a"), "boots": Color("#2e6a3a"),
		"belt": Color("#5a3a1e"), "blade": Color("#f0ead8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b040"), "grip": Color("#5a3a1e"), "band": Color("#e07a2a"),
		"eye": Color("#f0d030"), "crest": Color("#e07a2a"), "belly": Color("#d8d0a0")})
	sserra.weapon_type = "fang"
	sserra.lizard = true
	sserra.long_hair = false
	sserra.cape = false
	sserra.bulk = 0.9
	sserra.reach = 28.0
	sserra.front_pad = 2.0
	sserra.skills = {"sol": 15, "adept": 12}
	sserra.def = 5
	sserra.eva = 1
	var snik := _make("SNIK", "RUSTY AXE", 24, 13, 78, 20, x, fc, Color(0.75, 1.0, 0.4), {
		"hair": Color("#2a2a1a"), "skin": Color("#7aa040"), "arm": Color("#7aa040"),
		"arm2": Color("#5a7a2e"), "tunic": Color("#6a5236"), "tunic2": Color("#4a3a26"),
		"coat": Color("#5a4630"), "pants": Color("#4a3e2e"), "boots": Color("#5a7a2e"),
		"belt": Color("#5a4630"), "blade": Color("#9a8676"), "blade_hi": Color("#c8b8a4"),
		"gold": Color("#8a6a3a"), "grip": Color("#5a3a1e"), "band": Color("#6a5236"),
		"eye": Color("#f0e040"), "ear": Color("#c07060"), "rope": Color("#b09a6a")})
	snik.weapon_type = "axe"
	snik.goblin = true
	snik.size = 0.78
	snik.long_hair = false
	snik.cape = false
	snik.bulk = 0.8
	snik.reach = 28.0
	snik.skills = {"adept": 20, "wrath": 0, "bane": 5, "endure": 0}
	snik.def = 3
	snik.eva = 15
	var bjorn := _make("BJORN", "BOAR SPEAR", 40, 18, 76, 10, x, fc, Color(0.95, 0.8, 0.55), {
		"hair": Color("#c08a4a"), "skin": Color("#e8b898"), "tunic": Color("#4a5a3a"),
		"tunic2": Color("#364428"), "coat": Color("#6a4a2e"), "pants": Color("#3a3028"),
		"boots": Color("#2a2018"), "belt": Color("#8a6a3a"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8a050"), "grip": Color("#5a3a20"),
		"band": Color("#a03020"), "eye": Color("#100808"), "pelt": Color("#5a3a24"),
		"horse": Color("#6a4428"), "horse2": Color("#4a2e1a"), "belly": Color("#b08a60"),
		"mane": Color("#1a1010")})
	bjorn.weapon_type = "spear"
	bjorn.mounted = true
	bjorn.bearmount = true
	bjorn.long_hair = false
	bjorn.cape = false
	bjorn.bulk = 1.1
	bjorn.reach = 50.0
	bjorn.front_pad = 12.0
	bjorn.skills = {"pavise": 10, "luna": 12}
	bjorn.def = 7
	bjorn.eva = -5
	var ulric := _make("ULRIC", "ARBALEST", 30, 17, 84, 12, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#6a4a2a"), "skin": Color("#e8c0a0"), "tunic": Color("#8a3a2a"),
		"tunic2": Color("#6a2a1e"), "coat": Color("#5a5a3a"), "pants": Color("#4a4030"),
		"boots": Color("#3a2a1a"), "belt": Color("#6a4a2a"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#b89040"), "grip": Color("#7a5230"),
		"band": Color("#8a3a2a"), "helm": Color("#8a929e"), "eye": Color("#100808"),
		"barrel": Color("#5a606a"), "pavise": Color("#2a4a8a"), "pavise2": Color("#e8d060")})
	ulric.weapon_type = "bow"
	ulric.crossbow = true
	ulric.long_hair = false
	ulric.cape = false
	ulric.skills = {"cancel": 12, "luna": 15}
	ulric.def = 5
	ulric.eva = 2
	var holt := _make("HOLT", "BAYONET", 32, 16, 82, 12, x, fc, Color(1.0, 0.6, 0.55), {
		"hair": Color("#e8e4dc"), "skin": Color("#f0c8a8"), "tunic": Color("#b82a2a"),
		"tunic2": Color("#8a1e1e"), "coat": Color("#b82a2a"), "pants": Color("#e8e4dc"),
		"boots": Color("#1a1616"), "belt": Color("#e8e4dc"), "blade": Color("#d8dee6"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#6a3e1e"),
		"band": Color("#2a3a8a"), "helm": Color("#1a1618"), "eye": Color("#100808"),
		"cross": Color("#f4f2ec"), "gaiter": Color("#1e1c1e"), "stock": Color("#6a3e1e"),
		"barrel": Color("#6a6e76")})
	holt.weapon_type = "spear"
	holt.bayonet = true
	holt.long_hair = false
	holt.cape = false
	holt.reach = 44.0
	holt.skills = {"adept": 15, "vengeance": 12}
	holt.def = 5
	holt.eva = 1
	var lin := _make("LIN", "FISTS", 30, 15, 90, 18, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#141018"), "skin": Color("#eec49c"), "arm": Color("#eec49c"),
		"arm2": Color("#d4a882"), "tunic": Color("#e8862a"), "tunic2": Color("#b8601a"),
		"coat": Color("#e8862a"), "pants": Color("#2a2228"), "boots": Color("#eec49c"),
		"belt": Color("#141014"), "blade": Color("#f0f0f0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b040"), "grip": Color("#3a2a20"), "band": Color("#d02028"),
		"eye": Color("#100808"), "wrap": Color("#f2ede2")})
	lin.weapon_type = "fist"
	lin.martial = true
	lin.long_hair = false
	lin.cape = false
	lin.bulk = 0.85
	lin.reach = 24.0
	lin.skills = {"astra": 15, "adept": 15, "counter": 12}
	lin.def = 4
	lin.eva = 6
	var della := _make("DELLA", "TWIN REVOLVERS", 28, 16, 88, 16, x, fc, Color(1.0, 0.85, 0.55), {
		"hair": Color("#8a4a22"), "skin": Color("#eec09a"), "tunic": Color("#e8dcc0"),
		"tunic2": Color("#c8bca0"), "coat": Color("#b08a5a"), "pants": Color("#3a4660"),
		"boots": Color("#5a3a22"), "belt": Color("#6a4224"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#8a5a2e"),
		"band": Color("#c02828"), "helm": Color("#6a4a2e"), "eye": Color("#100808"),
		"vest": Color("#4a3426"), "barrel": Color("#6a7078")})
	della.weapon_type = "bow"
	della.gunslinger = true
	della.long_hair = true
	della.cape = true
	della.bulk = 0.85
	della.skills = {"adept": 25, "astra": 15, "deadeye": 20}
	della.def = 4
	della.eva = 5
	var wren := _make("WREN", "WIND SABRE", 32, 16, 86, 14, x, fc, Color(0.7, 0.95, 0.8), {
		"hair": Color("#3a2416"), "skin": Color("#e8c09c"), "tunic": Color("#3a7a4a"),
		"tunic2": Color("#2a5a36"), "coat": Color("#8a5a30"), "pants": Color("#5a4a36"),
		"boots": Color("#3a2a1a"), "belt": Color("#6a4424"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#4a2e1a"),
		"band": Color("#e8a030"), "eye": Color("#100808"),
		"horse": Color("#4a5e8a"), "horse2": Color("#34446a"), "mane": Color("#d83a3a"),
		"belly": Color("#d8d0b8"), "talon": Color("#d8943a"), "beak": Color("#e8c050")})
	wren.mounted = true
	wren.birdmount = true
	wren.long_hair = false
	wren.cape = false
	wren.reach = 47.0
	wren.front_pad = 12.0
	wren.skills = {"adept": 20, "parry": 12}
	wren.def = 5
	var mira := _make("MIRA", "STAR WAND", 24, 15, 85, 16, x, fc, Color(1.0, 0.6, 0.85), {
		"hair": Color("#f07ab0"), "skin": Color("#f8dcc8"), "tunic": Color("#fafafa"),
		"tunic2": Color("#ffd0e4"), "coat": Color("#ff7ab8"), "pants": Color("#fff0f6"),
		"boots": Color("#e8306a"), "belt": Color("#ff7ab8"), "blade": Color("#ffffff"),
		"blade_hi": Color("#ffffff"), "gold": Color("#ffd040"), "grip": Color("#fafafa"),
		"band": Color("#e8306a"), "eye": Color("#3050c0"), "frill": Color("#ffffff"),
		"bow": Color("#e8304a"), "gem": Color("#ff4a8a")})
	mira.weapon_type = "tome"
	mira.wand = true
	mira.magigirl = true
	mira.long_hair = false
	mira.cape = false
	mira.bulk = 0.8
	mira.spells = ["starlight"]
	mira.skills = {"meteor": 20, "sol": 12, "astra": 10, "miracle": 25}
	mira.def = 2
	mira.eva = 8
	var talla := _make("TALLA", "HUNTING BOW", 30, 16, 86, 14, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#2a1a10"), "skin": Color("#d8a880"), "tunic": Color("#5a6a3a"),
		"tunic2": Color("#46522c"), "coat": Color("#6a5238"), "pants": Color("#4a3a2a"),
		"boots": Color("#2a2018"), "belt": Color("#7a5a36"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8a050"), "grip": Color("#7a5230"),
		"band": Color("#3a70c0"), "eye": Color("#100808"), "hood": Color("#3e4c4c"),
		"fur": Color("#b0a28a"), "paint": Color("#3a70c0"),
		"horse": Color("#6a6258"), "horse2": Color("#4a443c"), "belly": Color("#c8c0b0"),
		"mane": Color("#1a1814")})
	talla.weapon_type = "bow"
	talla.mounted = true
	talla.wolfmount = true
	talla.long_hair = false
	talla.cape = false
	talla.reach = 40.0
	talla.front_pad = 10.0
	talla.skills = {"adept": 15, "vengeance": 12}
	talla.def = 4
	talla.eva = 6
	var orla := _make("ORLA", "LUTE", 26, 14, 88, 12, x, fc, Color(0.9, 0.75, 1.0), {
		"hair": Color("#b84a20"), "skin": Color("#f0c8a8"), "tunic": Color("#2a6a8a"),
		"tunic2": Color("#e8c050"), "coat": Color("#8a2a4a"), "pants": Color("#3a2a3a"),
		"boots": Color("#5a3a22"), "belt": Color("#5a3a22"), "blade": Color("#ffffff"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#5a3a22"),
		"band": Color("#e0b040"), "eye": Color("#203050"), "hat": Color("#8a2a4a"),
		"plume": Color("#f4f0ea"), "lute": Color("#c08040")})
	orla.weapon_type = "tome"
	orla.wand = true
	orla.bard = true
	orla.long_hair = false
	orla.cape = true
	orla.bulk = 0.85
	orla.spells = ["song"]
	orla.skills = {"resolve": 20, "sol": 12, "cancel": 12}
	orla.def = 2
	orla.eva = 6
	var severin := _make("SEVERIN", "OATH BLADE", 36, 16, 82, 10, x, fc, Color(1.0, 0.8, 0.55), {
		"hair": Color("#a8a8a8"), "skin": Color("#e0b898"), "tunic": Color("#2a2a30"),
		"tunic2": Color("#1e1e24"), "coat": Color("#1a1a20"), "pants": Color("#24242a"),
		"boots": Color("#141418"), "belt": Color("#3a3a42"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#3a2418"),
		"band": Color("#3a3a42"), "helm": Color("#16161a"), "eye": Color("#100808"),
		"stole": Color("#a01e24"), "collar": Color("#f0f0ea"), "iron": Color("#3a3c42")})
	severin.inquisitor = true
	severin.robe = true
	severin.long_hair = false
	severin.cape = false
	severin.skills = {"ward": 0, "sol": 10, "counter": 12}
	severin.def = 6
	severin.eva = 2
	var brixa := _make("BRIXA", "REPEATER", 28, 15, 88, 14, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#e0b060"), "skin": Color("#f0c8a8"), "tunic": Color("#e8dcc8"),
		"tunic2": Color("#c8b8a0"), "coat": Color("#6a4026"), "pants": Color("#4a3a30"),
		"boots": Color("#3a2418"), "belt": Color("#3a2418"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8a040"), "grip": Color("#7a5030"),
		"band": Color("#6a4026"), "helm": Color("#7a4a2a"), "eye": Color("#203040"),
		"barrel": Color("#5a606a"), "wing": Color("#d8c8a0"), "copper": Color("#c06a3a"),
		"lens": Color("#60c8c8")})
	brixa.weapon_type = "bow"
	brixa.crossbow = true
	brixa.artificer = true
	brixa.hover = 7.0
	brixa.long_hair = false
	brixa.cape = false
	brixa.bulk = 0.85
	brixa.skills = {"adept": 15, "meteor": 20, "cancel":15, "lock-in": 0}
	brixa.def = 4
	brixa.eva = 8
	var gilbert := _make("GILBERT", "TRADE AXE", 38, 17, 76, 12, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#5a3418"), "skin": Color("#f0c098"), "tunic": Color("#2a5a3a"),
		"tunic2": Color("#1e4228"), "coat": Color("#6a1e3a"), "pants": Color("#3a2a20"),
		"boots": Color("#2a1a10"), "belt": Color("#4a2a18"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#6a4424"),
		"band": Color("#e8c040"), "helm": Color("#6a1e3a"), "eye": Color("#100808"),
		"fur": Color("#d8ccb4"), "purse": Color("#8a5a2a"), "plume": Color("#f0e8d0")})
	gilbert.weapon_type = "axe"
	gilbert.merchant = true
	gilbert.long_hair = false
	gilbert.cape = false
	gilbert.bulk = 1.3
	gilbert.reach = 32.0
	gilbert.skills = {"adept": 12, "luna": 12}
	gilbert.def = 5
	var sayo := _make("SAYO", "YUMI", 28, 15, 88, 12, x, fc, Color(1.0, 0.7, 0.7), {
		"hair": Color("#14121a"), "skin": Color("#f4dcc8"), "tunic": Color("#f6f4f0"),
		"tunic2": Color("#d8d4cc"), "coat": Color("#c8202a"), "pants": Color("#c8202a"),
		"boots": Color("#f0ece4"), "belt": Color("#c8202a"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#6a3a1e"),
		"band": Color("#c8202a"), "eye": Color("#201418"), "ribbon": Color("#f8f6f0")})
	sayo.weapon_type = "bow"
	sayo.miko = true
	sayo.robe = true
	sayo.long_hair = true
	sayo.cape = false
	sayo.bulk = 0.8
	sayo.skills = {"ward": 0, "miracle": 25, "grace": 0}
	sayo.def = 3
	sayo.eva = 6
	var tobias := _make("TOBIAS", "GNARLED STAFF", 30, 16, 90, 15, x, fc, Color(0.85, 0.9, 1.0), {
		"hair": Color("#e8e8e4"), "skin": Color("#e0b898"), "tunic": Color("#6a6a5a"),
		"tunic2": Color("#545446"), "coat": Color("#5a4a3a"), "pants": Color("#4a4034"),
		"boots": Color("#3a2c20"), "belt": Color("#b09a6a"), "blade": Color("#c8b890"),
		"blade_hi": Color("#ffffff"), "gold": Color("#a89060"), "grip": Color("#6a4a2a"),
		"band": Color("#b09a6a"), "eye": Color("#201818"), "beard": Color("#f0f0ec")})
	tobias.weapon_type = "staff"
	tobias.elder = true
	tobias.robe = true
	tobias.long_hair = false
	tobias.cape = false
	tobias.bulk = 0.75
	tobias.reach = 38.0
	tobias.skills = {"astra": 12, "miracle": 15}
	tobias.def = 3
	tobias.eva = 10
	var pip := _make("PIP", "HATCHET", 26, 14, 82, 18, x, fc, Color(1.0, 0.55, 0.5), {
		"hair": Color("#e8e8e4"), "skin": Color("#f0c0a0"), "tunic": Color("#3a5aa8"),
		"tunic2": Color("#2a4280"), "coat": Color("#5a3a20"), "pants": Color("#6a4a2a"),
		"boots": Color("#3a2a18"), "belt": Color("#3a2a18"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#7a5230"),
		"band": Color("#c82a2a"), "helm": Color("#d02a24"), "eye": Color("#100808"),
		"beard": Color("#f4f4f0"), "nose": Color("#e88a7a")})
	pip.weapon_type = "axe"
	pip.gnome = true
	pip.size = 0.72
	pip.long_hair = false
	pip.cape = false
	pip.bulk = 0.9
	pip.reach = 28.0
	pip.skills = {"miracle": 20, "topple": 10, "pavise": 15, "endure": 0}
	pip.def = 4
	pip.eva = 14
	var iona := _make("IONA", "WINDBOW", 30, 16, 86, 14, x, fc, Color(0.6, 0.95, 0.9), {
		"hair": Color("#1a1410"), "skin": Color("#c89070"), "tunic": Color("#8a4a2a"),
		"tunic2": Color("#6a3820"), "coat": Color("#a08060"), "pants": Color("#5a4430"),
		"boots": Color("#2a2018"), "belt": Color("#6a4424"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#7a5230"),
		"band": Color("#2a8a8a"), "eye": Color("#100808"),
		"horse": Color("#c8904a"), "horse2": Color("#9a6a34"), "mane": Color("#2a8a8a"),
		"belly": Color("#f0e6d0"), "talon": Color("#5a4a3a"), "beak": Color("#e8c050")})
	iona.weapon_type = "bow"
	iona.mounted = true
	iona.birdmount = true
	iona.long_hair = false
	iona.cape = false
	iona.reach = 40.0
	iona.front_pad = 12.0
	iona.skills = {"adept": 15, "meteor": 25, "astra": 15}
	iona.def = 4
	iona.eva = 4
	var themba := _make("THEMBA", "IKLWA", 36, 17, 84, 14, x, fc, Color(1.0, 0.85, 0.6), {
		"hair": Color("#120c0a"), "skin": Color("#5a3626"), "arm": Color("#5a3626"),
		"arm2": Color("#4a2c1e"), "tunic": Color("#5a3626"), "tunic2": Color("#4a2c1e"),
		"coat": Color("#6a4a2e"), "pants": Color("#5a3626"), "boots": Color("#4a2c1e"),
		"belt": Color("#3a2618"), "blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c8a050"), "grip": Color("#6a4424"), "band": Color("#c8a050"),
		"eye": Color("#f0e8dc"), "fur": Color("#9a7440"), "fur2": Color("#3a2614"),
		"tail": Color("#f4f0e6"), "bead": Color("#e8e0d0"), "bead2": Color("#c83a2a"),
		"hide": Color("#f0ece4"), "hide2": Color("#2a1e18"), "lace": Color("#c8b890")})
	themba.weapon_type = "spear"
	themba.zulu = true
	themba.long_hair = false
	themba.cape = false
	themba.bulk = 0.9
	themba.reach = 32.0
	themba.front_pad = 4.0
	themba.skills = {"pavise": 15, "sol": 12}
	themba.def = 6
	themba.eva = 4
	var cordelia := _make("CORDELIA", "BULLWHIP", 28, 15, 88, 16, x, fc, Color(0.85, 0.45, 0.7), {
		"hair": Color("#1c1418"), "skin": Color("#ecd0c0"), "tunic": Color("#1a1420"),
		"tunic2": Color("#2a2030"), "coat": Color("#4a1838"), "pants": Color("#4a1838"),
		"boots": Color("#100c10"), "belt": Color("#100c10"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#2a1410"),
		"band": Color("#7a1a48"), "eye": Color("#100808"), "helm": Color("#141018"),
		"veil": Color("#0c080c"), "collar": Color("#f0ece8"), "whip": Color("#2a1a12"),
		"arm": Color("#1a1420"), "arm2": Color("#120e16")})
	cordelia.weapon_type = "whip"
	cordelia.mistress = true
	cordelia.robe = true
	cordelia.long_hair = false
	cordelia.cape = false
	cordelia.bulk = 0.75
	cordelia.reach = 50.0
	cordelia.skills = {"grace": 0, "luna": 12, "cancel": 15}
	cordelia.def = 3
	cordelia.eva = 10
	var ayame := _make("AYAME", "KUSARIGAMA", 26, 14, 90, 20, x, fc, Color(0.75, 0.55, 0.95), {
		"hair": Color("#141018"), "skin": Color("#f0d0b8"), "tunic": Color("#2a2238"),
		"tunic2": Color("#4a3e5e"), "coat": Color("#2a2238"), "pants": Color("#2a2238"),
		"boots": Color("#1a1420"), "belt": Color("#b02030"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#6a6a74"), "grip": Color("#5a3a24"),
		"band": Color("#d02838"), "eye": Color("#101010"), "whip": Color("#8a8e98"),
		"mask": Color("#1a1420"), "iron": Color("#4a4c54")})
	ayame.weapon_type = "whip"
	ayame.kunoichi = true
	ayame.long_hair = false
	ayame.cape = false
	ayame.bulk = 0.75
	ayame.reach = 48.0
	ayame.skills = {"grace": 0, "adept": 20, "bane": 8}
	ayame.def = 3
	ayame.eva = 12
	var genkai := _make("GENKAI", "NAGINATA", 34, 17, 82, 12, x, fc, Color(1.0, 0.85, 0.6), {
		"hair": Color("#2a1e18"), "skin": Color("#e0b090"), "tunic": Color("#2a2428"),
		"tunic2": Color("#e8e4dc"), "coat": Color("#2a2428"), "pants": Color("#2a2428"),
		"boots": Color("#d8c8a8"), "belt": Color("#d8d4cc"), "blade": Color("#d4dae4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#8a6a3a"), "grip": Color("#3a2418"),
		"band": Color("#e8e4dc"), "eye": Color("#101010"), "hood": Color("#f0ece4"),
		"kesa": Color("#8a5a2a"), "bead": Color("#5a3a20"),
		"arm": Color("#2a2428"), "arm2": Color("#1e1a1e")})
	genkai.weapon_type = "spear"
	genkai.sohei = true
	genkai.robe = true
	genkai.long_hair = false
	genkai.cape = false
	genkai.bulk = 1.1
	genkai.reach = 50.0
	genkai.skills = {"resolve": 0, "sol": 15, "miracle": 15}
	genkai.def = 6
	genkai.eva = 2
	var nhala := _make("NHALA", "DROWNED TOME", 30, 17, 80, 12, x, fc, Color(0.4, 1.0, 0.8), {
		"hair": Color("#101814"), "skin": Color("#8ab49a"), "tunic": Color("#2a4a44"),
		"tunic2": Color("#1e3632"), "coat": Color("#3a2a30"), "pants": Color("#2a3a36"),
		"boots": Color("#18201e"), "belt": Color("#5a4a2a"), "blade": Color("#c8d8c0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#7a8a50"), "grip": Color("#1e3a34"),
		"band": Color("#3a6a5a"), "eye": Color("#7affe0"), "glow": Color("#7affe0"),
		"hood": Color("#24403a"), "kelp": Color("#4a6a2a"), "lure": Color("#8affd8"),
		"horse": Color("#26323a"), "horse2": Color("#161e24"), "mane": Color("#3a4a4a"),
		"belly": Color("#4a5a56"), "fin": Color("#34464a")})
	nhala.weapon_type = "tome"
	nhala.mounted = true
	nhala.fish = true
	nhala.deepcaller = true
	nhala.hover = 8.0
	nhala.reach = 47.0
	nhala.front_pad = 14.0
	nhala.long_hair = false
	nhala.cape = false
	nhala.spells = ["abyss"]
	nhala.skills = {"bane": 10, "leech": 0}
	nhala.def = 3
	nhala.eva = 4
	var corvus := _make("CORVUS", "HARVEST SCYTHE", 34, 18, 80, 14, x, fc, Color(0.65, 1.0, 0.5), {
		"hair": Color("#141212"), "skin": Color("#d8ccb0"), "tunic": Color("#24201e"),
		"tunic2": Color("#181414"), "coat": Color("#1a1818"), "pants": Color("#1a1818"),
		"boots": Color("#120e0c"), "belt": Color("#5a3a22"), "blade": Color("#b8bcc4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#9a8a5a"), "grip": Color("#3a2a1e"),
		"band": Color("#5a3a22"), "eye": Color("#c83a2a"), "helm": Color("#141212"),
		"mask": Color("#d8ccb0"), "lens": Color("#c83a2a"), "censer": Color("#8a7a4a"),
		"arm": Color("#1a1818"), "arm2": Color("#121010")})
	corvus.weapon_type = "scythe"
	corvus.plaguedoc = true
	corvus.robe = true
	corvus.long_hair = false
	corvus.cape = false
	corvus.bulk = 0.9
	corvus.reach = 44.0
	corvus.skills = {"sol": 15, "bane": 8}
	corvus.def = 4
	corvus.eva = 4
	var mathilde := _make("MATHILDE", "SILVER ARBALEST", 30, 17, 86, 14, x, fc, Color(0.8, 0.9, 1.0), {
		"hair": Color("#c0bcb4"), "skin": Color("#e8c8a8"), "tunic": Color("#4a3626"),
		"tunic2": Color("#3a2a1e"), "coat": Color("#2e2420"), "pants": Color("#2a2420"),
		"boots": Color("#1a1410"), "belt": Color("#2a1e16"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8ccd4"), "grip": Color("#5a3a22"),
		"band": Color("#c8ccd4"), "helm": Color("#2a2220"), "eye": Color("#3a5a8a"),
		"barrel": Color("#5a606a"), "scarf": Color("#8a1e1e"), "vial": Color("#8ad0ff"),
		"pavise": Color("#2a4a8a"), "pavise2": Color("#e8d060")})
	mathilde.weapon_type = "bow"
	mathilde.crossbow = true
	mathilde.witchhunter = true
	mathilde.long_hair = true
	mathilde.cape = false
	mathilde.skills = {"ward": 0, "luna": 12, "meteor": 25}
	mathilde.def = 5
	mathilde.eva = 4
	var augustus := _make("AUGUSTUS", "SHOW WHIP", 30, 15, 86, 16, x, fc, Color(1.0, 0.75, 0.3), {
		"hair": Color("#2a1a12"), "skin": Color("#f0c8a8"), "tunic": Color("#c8202a"),
		"tunic2": Color("#8a1418"), "coat": Color("#c8202a"), "pants": Color("#f0ece4"),
		"boots": Color("#141010"), "belt": Color("#141010"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#3a2414"),
		"band": Color("#c8202a"), "helm": Color("#141014"), "eye": Color("#100808"),
		"whip": Color("#3a2014"), "collar": Color("#f8f6f0"),
		"arm": Color("#c8202a"), "arm2": Color("#8a1418")})
	augustus.weapon_type = "whip"
	augustus.ringmaster = true
	augustus.long_hair = false
	augustus.cape = false
	augustus.bulk = 0.9
	augustus.reach = 50.0
	augustus.skills = {"cancel": 15, "adept": 15, "counter": 15, "vengeance": 12}
	augustus.def = 4
	augustus.eva = 8
	var kangri := _make("KANGRI", "HUGE FISTS", 42, 18, 76, 12, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#e8eef4"), "skin": Color("#e8eef4"), "arm": Color("#e8eef4"),
		"arm2": Color("#b8c6d6"), "tunic": Color("#e8eef4"), "tunic2": Color("#b4c2d4"),
		"coat": Color("#d4dee8"), "pants": Color("#d4dee8"), "boots": Color("#5e7288"),
		"belt": Color("#c4d0de"), "blade": Color("#f0f0f0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c8b48a"), "grip": Color("#3a2a20"), "band": Color("#5e7288"),
		"eye": Color("#0a1018"), "wrap": Color("#dfe7ef"), "muzzle": Color("#5a7088"),
		"horn": Color("#c8b48a")})
	kangri.weapon_type = "fist"
	kangri.yeti = true
	kangri.long_hair = false
	kangri.cape = false
	kangri.size = 1.25
	kangri.bulk = 1.6
	kangri.reach = 26.0
	kangri.skills = {"counter": 12, "vengeance": 15}
	kangri.def = 6
	kangri.eva = 0
	var malachai := _make("MALACHAI", "GRIMOIRE", 26, 18, 82, 12, x, fc, Color(0.75, 0.4, 1.0), {
		"hair": Color("#14101a"), "skin": Color("#e8dcd8"), "tunic": Color("#1a1420"),
		"tunic2": Color("#6a2a9a"), "coat": Color("#1e1824"), "pants": Color("#141018"),
		"boots": Color("#100c10"), "belt": Color("#6a2a9a"), "blade": Color("#d8ccaa"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c0c4cc"), "grip": Color("#201418"),
		"band": Color("#a050e0"), "helm": Color("#1e1824"), "eye": Color("#c070ff")})
	malachai.weapon_type = "tome"
	malachai.occultist = true
	malachai.robe = true
	malachai.long_hair = false
	malachai.cape = false
	malachai.spells = ["occult", "hex"]
	malachai.skills = {"eclipse": 12, "counter": 20, "leech": 0, "vengeance": 12}
	malachai.def = 2
	malachai.eva = 4
	var anselm := _make("ANSELM", "BARE FISTS", 36, 16, 86, 14, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#a8a098"), "skin": Color("#f0c098"), "arm": Color("#7a5232"),
		"arm2": Color("#5e3e24"), "tunic": Color("#7a5232"), "tunic2": Color("#5e3e24"),
		"coat": Color("#7a5232"), "pants": Color("#5e3e24"), "boots": Color("#a07a4a"),
		"belt": Color("#d8c08a"), "blade": Color("#f0f0f0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#8a5a2e"), "grip": Color("#3a2a20"), "band": Color("#5e3e24"),
		"eye": Color("#100808"), "wrap": Color("#efe6d2"), "jug": Color("#9a5a32"),
		"nose": Color("#d8806a")})
	anselm.weapon_type = "fist"
	anselm.monk = true
	anselm.robe = true
	anselm.long_hair = false
	anselm.cape = false
	anselm.bulk = 1.3
	anselm.reach = 24.0
	anselm.skills = {"miracle": 20, "astra": 12}
	anselm.def = 5
	anselm.eva = 4
	var vorloth := _make("VORLOTH", "GAZE", 30, 17, 84, 12, x, fc, Color(1.0, 0.8, 0.3), {
		"hair": Color("#4e2c5c"), "skin": Color("#7a4a8a"), "skin2": Color("#4e2c5c"), "tunic": Color("#7a4a8a"),
		"tunic2": Color("#4e2c5c"), "coat": Color("#7a4a8a"), "pants": Color("#4e2c5c"), "boots": Color("#4e2c5c"),
		"belt": Color("#4e2c5c"), "blade": Color("#f0e0a0"), "blade_hi": Color("#ffffff"), "gold": Color("#f0b020"),
		"grip": Color("#4e2c5c"), "band": Color("#f0b020"), "eye": Color("#120808"),
		"tent": Color("#94609e"), "sucker": Color("#e0b0d4"), "sclera": Color("#f4ecd8"), "iris": Color("#f0b020"),
		"pupil": Color("#120808"), "spine": Color("#e8dcc0"), "vein": Color("#c83040")})
	vorloth.weapon_type = "tome"
	vorloth.gazer = true
	vorloth.long_hair = false
	vorloth.cape = false
	vorloth.hover = 5.0
	vorloth.size = 1.15
	vorloth.spells = ["gaze", "hex"]
	vorloth.skills = {"luna": 15, "cancel": 10}
	vorloth.def = 3
	vorloth.eva = 6
	var jorg := _make("JORG", "ZWEIHANDER", 38, 19, 80, 12, x, fc, Color(1.0, 0.5, 0.35), {
		"hair": Color("#c0682a"), "skin": Color("#eebc98"), "tunic": Color("#c82828"), "tunic2": Color("#f0c830"),
		"coat": Color("#c82828"), "pants": Color("#f0c830"), "pants2": Color("#c82828"), "arm": Color("#c82828"),
		"arm2": Color("#9a1c1c"), "boots": Color("#3a2a1a"), "belt": Color("#3a2414"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#b89040"), "grip": Color("#4a2c18"), "band": Color("#c82828"),
		"helm": Color("#2a2630"), "plume": Color("#f4f2ea"), "plume2": Color("#d83030"), "shirt": Color("#f4f0e4"),
		"eye": Color("#100808")})
	jorg.weapon_type = "sword"
	jorg.landsknecht = true
	jorg.long_hair = false
	jorg.cape = false
	jorg.bulk = 1.0
	jorg.reach = 40.0
	jorg.skills = {"wrath": 15, "astra": 10}
	jorg.def = 6
	jorg.eva = 2
	var dusty := _make("DUSTY", "SIX-SHOOTER", 32, 16, 86, 14, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#5a3a22"), "skin": Color("#e0a880"), "tunic": Color("#d8c8a8"), "tunic2": Color("#b8a888"),
		"coat": Color("#8a2a22"), "pants": Color("#6a4426"), "boots": Color("#3a2414"), "belt": Color("#5a3a1e"),
		"blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"), "gold": Color("#c8ccd4"), "grip": Color("#e8e0d0"),
		"band": Color("#c02828"), "helm": Color("#c8a878"), "hatband": Color("#4a3020"), "eye": Color("#100808"),
		"vest": Color("#4a3020"), "barrel": Color("#5a6068"), "rope": Color("#d0b070"),
		"horse": Color("#8a5232"), "horse2": Color("#6a3c22"), "mane": Color("#2a1a10"), "patch": Color("#f2ece0"),
		"saddle": Color("#5a3a1e")})
	dusty.weapon_type = "bow"
	dusty.mounted = true
	dusty.cowboy = true
	dusty.gunslinger = true
	dusty.long_hair = false
	dusty.cape = false
	dusty.bulk = 0.8
	dusty.front_pad = 12.0
	dusty.skills = {"deadeye": 15, "adept": 15}
	dusty.def = 4
	dusty.eva = 4
	var vera := _make("VERA", "BULLWHIP", 30, 15, 88, 15, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#9a4a22"), "skin": Color("#e8b890"), "tunic": Color("#d8c49a"), "tunic2": Color("#a89060"),
		"coat": Color("#b8a274"), "pants": Color("#7a5a3a"), "boots": Color("#3a2414"), "belt": Color("#6a4224"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "gold": Color("#c8a050"), "grip": Color("#3a2414"),
		"band": Color("#3a7a5a"), "helm": Color("#ece2c6"), "hatband": Color("#8a7650"), "scarf": Color("#3a7a5a"),
		"whip": Color("#4a2a16"), "arm": Color("#d8c49a"), "arm2": Color("#b8a274"), "eye": Color("#100808")})
	vera.weapon_type = "whip"
	vera.adventurer = true
	vera.long_hair = false
	vera.cape = false
	vera.bulk = 0.6
	vera.reach = 50.0
	vera.skills = {"adept": 15, "resolve": 20}
	vera.def = 3
	vera.eva = 10
	var skrik := _make("SKRIK", "SHIV", 22, 12, 86, 22, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#a8401e"), "skin": Color("#c8582a"), "arm": Color("#c8582a"), "arm2": Color("#9a4020"),
		"tunic": Color("#c8582a"), "tunic2": Color("#9a4020"), "coat": Color("#6a4a2a"), "pants": Color("#b44c24"),
		"boots": Color("#7a3418"), "belt": Color("#5a3a1e"), "blade": Color("#b8b0a0"), "blade_hi": Color("#e8e4d8"),
		"gold": Color("#b88a3a"), "grip": Color("#4a2e1a"), "band": Color("#6a4a2a"), "eye": Color("#f0d040"),
		"crest": Color("#6a2410"), "belly": Color("#e8a86a"), "horn": Color("#e8dcc0"), "wax": Color("#f4ecd0")})
	skrik.weapon_type = "dagger"
	skrik.kobold = true
	skrik.size = 0.72
	skrik.long_hair = false
	skrik.cape = false
	skrik.bulk = 0.4
	skrik.reach = 24.0
	skrik.skills = {"adept": 20, "echo": 0, "astra":12, "endure: 0"}
	skrik.def = 2
	skrik.eva = 20
	var alaric := _make("ALARIC", "ROYAL SPEAR", 34, 17, 88, 12, x, fc, Color(0.6, 0.8, 1.0), {
		"hair": Color("#1e2440"), "skin": Color("#f0c8a0"), "tunic": Color("#2a4a9a"), "tunic2": Color("#1e3470"),
		"coat": Color("#2a4a9a"), "pants": Color("#e8e0cc"), "boots": Color("#3a2a20"), "belt": Color("#c8a040"),
		"blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#2a3a7a"),
		"band": Color("#2a4a9a"), "eye": Color("#100808"), "gem": Color("#e02840"), "plate": Color("#b8c4d0"),
		"ermine": Color("#f4f2ec"), "arm": Color("#2a4a9a"), "arm2": Color("#1e3470")})
	alaric.weapon_type = "spear"
	alaric.lord = true
	alaric.long_hair = false
	alaric.cape = true
	alaric.reach = 46.0
	alaric.skills = {"sol": 15, "luna": 10}
	alaric.def = 7
	alaric.eva = 6
	var sethepra := _make("SETHEPRA", "WAS SCEPTRE", 32, 15, 84, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#1a1410"), "skin": Color("#b8743e"), "arm": Color("#b8743e"), "arm2": Color("#965c30"),
		"tunic": Color("#b8743e"), "tunic2": Color("#965c30"), "coat": Color("#f4f0e2"), "pants": Color("#b8743e"),
		"boots": Color("#c8a040"), "belt": Color("#e8c040"), "blade": Color("#e8c040"), "blade_hi": Color("#fff4c0"),
		"gold": Color("#e8c040"), "grip": Color("#2a4aa0"), "band": Color("#2a4aa0"), "eye": Color("#100808"),
		"helm": Color("#2a4aa0"), "lapis": Color("#2a4aa0")})
	sethepra.weapon_type = "staff"
	sethepra.pharaoh = true
	sethepra.robe = false
	sethepra.long_hair = false
	sethepra.cape = false
	sethepra.skills = {"miracle": 15, "bane": 8}
	sethepra.def = 4
	sethepra.eva = 6
	wren.eva = 2
	var r := {"hero": corin, "werewolf": fenrik, "reaper": morvain, "psychic": nyssa, "gladiator": cassian, "reindeer": tuva, "flail": baldric, "fishrider": marel, "ninja": hayate, "minotaur": astera, "jester": jinx, "pirate": brannock, "horsemage": liora, "dragoon": draven, "valkyrie": hilde, "janissary": kasim, "musketeer": gaspard, "nightlady": selene, "lizard": sserra, "goblin": snik, "bearrider": bjorn, "crossbow": ulric, "martial": lin, "gunslinger": della, "birdrider": wren, "magigirl": mira, "wolfrider": talla, "bard": orla, "inquisitor": severin, "artificer": brixa, "merchant": gilbert, "miko": sayo, "elder": tobias, "gnome": pip, "birdarcher": iona, "zulu": themba, "mistress": cordelia, "kunoichi": ayame, "sohei": genkai, "deepcaller": nhala, "plaguedoc": corvus, "witchhunter": mathilde, "ringmaster": augustus, "yeti": kangri, "occultist": malachai, "monk": anselm, "gazer": vorloth, "landsknecht": jorg, "cowboy": dusty, "adventurer": vera, "kobold": skrik, "lord": alaric, "pharaoh": sethepra, "bayonet": holt, "camelsword": tariq, "dragon": vaernyx, "brigand": grusk, "corsair": morwen, "viking": sigrun, "wolf": ashfang, "elephant": kesh, "phantom": roux, "assassin": shae, "bear": ursok, "armormage": isolde, "armoraxe": gorm, "armorbow": bastia, "armorsword": odran, "armorstaff": marek, "witch": hesper, "dancer": amara, "priest": osric, "sword": vorn, "axe": brakk, "spear": halde, "bow": wynn, "staff": pell,
		"mage": serin, "horse": brenn, "pegasus": skye, "horsesword": kael, "horseaxe": rusk, "horsebow": nessa, "horsestaff": tamsin, "camel": adeya, "drake": torvik, "gryphon": galen, "armor": thorne, "rogue": vex, "fencer": luce, "samurai": kaito}
	for f in r.values():
		f.base_skills = f.skills.duplicate()
		f.visible = false
	return r


func _make(n: String, wpn: String, hp: int, dmg: int, hit: int, crt: int, x: float, fc: int, gcol: Color, pal: Dictionary) -> Fighter:
	var f := Fighter.new()
	f.display_name = n
	f.weapon = wpn
	f.max_hp = hp
	f.dmg = dmg
	f.hit = hit
	f.crt = crt
	f.home_x = x
	f.home_facing = fc
	f.ground_y = GROUND
	f.ghost_col = gcol
	if not pal.has("arm"):
		pal["arm"] = pal["tunic"]
		pal["arm2"] = pal["tunic2"]
	f.pal = pal
	add_child(f)
	return f


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		if k >= KEY_1 and k <= KEY_9:
			random_override = 0
			start_with = SCENES[k - KEY_1]
			if k == KEY_9 and not random_only:
				# 9 again steps through the skill demos
				if current == "skills":
					start_with = "skills2"
				elif current == "skills2":
					start_with = "skills3"
				elif current == "skills3":
					start_with = "skills4"
				elif current == "skills4":
					start_with = "skills5"
				elif current == "skills5":
					start_with = "skills6"
				elif current == "skills6":
					start_with = "skills7"
				elif current == "skills7":
					start_with = "skills8"
				elif current == "skills8":
					start_with = "skills9"
				elif current == "skills9":
					start_with = "skills10"
				elif current == "skills10":
					start_with = "skills11"
				elif current == "skills11":
					start_with = "skills12"
			get_tree().reload_current_scene()
		elif k == KEY_0:
			random_override = 0 if random_only else 1
			get_tree().reload_current_scene()
		elif k == KEY_E:
			var cur: String = enemy_override if enemy_override != "" else enemy_class
			enemy_override = ENEMY_MODES[(ENEMY_MODES.find(cur) + 1) % ENEMY_MODES.size()]
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_P:
			var cur: String = player_override if player_override != "" else player_class
			player_override = PLAYER_MODES[(PLAYER_MODES.find(cur) + 1) % PLAYER_MODES.size()]
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_B:
			var cur: String = _stage_mode()
			stage_override = STAGE_MODES[(STAGE_MODES.find(cur) + 1) % STAGE_MODES.size()]
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_R:
			start_with = current
			get_tree().reload_current_scene()
		elif k == KEY_H:
			hp_style = (hp_style + 1) % HP_STYLES.size()
			banner = "HP BAR %d HP / %dPX" % HP_STYLES[hp_style]
			banner_t = 1.2
		elif k == KEY_TAB:
			slow = not slow
			Engine.time_scale = 0.3 if slow else 1.0


func _process(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta * 3.5)
	shake = maxf(0.0, shake - delta * 20.0)
	position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake)).round() if shake > 0.3 else Vector2.ZERO
	banner_t = maxf(0.0, banner_t - delta)
	_update_fx(delta)
	queue_redraw()
	fx_layer.queue_redraw()
	ui_layer.queue_redraw()
	tick.emit()


## Wait a number of 60fps frames (respects slow motion). Awaiting our own
## signal means pending coroutines simply die when the scene is reloaded.
func wait(frames: float) -> void:
	var target := frames / 60.0 - 0.0001
	var el := 0.0
	while el < target:
		await tick
		el += get_process_delta_time()


# ---------------------------------------------------------------- scenes

func _main() -> void:
	if random_override != -1:
		random_only = random_override == 1
	elif "--random" in OS.get_cmdline_user_args():
		random_only = true
	if random_only:
		while true:
			await run_scene("random")
	var idx := 0
	if start_with != "":
		idx = SCENES.find(start_with)
		start_with = ""
	while true:
		await run_scene(SCENES[idx])
		idx = (idx + 1) % SCENES.size()


func _enemy_mode() -> String:
	return enemy_override if enemy_override != "" else enemy_class


func _player_mode() -> String:
	return player_override if player_override != "" else player_class


func _stage_mode() -> String:
	return stage_override if stage_override != "" else stage_choice


func _pick_stage() -> void:
	stage = _stage_mode()
	if stage == "mix":
		stage = STAGE_MODES[rng.randi_range(0, STAGE_MODES.size() - 2)]


func _pick_enemy() -> void:
	var mode := _enemy_mode()
	if mode == "mix":
		mode = CLASSES[rng.randi_range(0, CLASSES.size() - 1)]
	enemy = foes[mode]
	for f in foes.values():
		f.visible = f == enemy
	mode = _player_mode()
	if mode == "mix":
		mode = CLASSES[rng.randi_range(0, CLASSES.size() - 1)]
	player = allies[mode]
	for f in allies.values():
		f.visible = f == player
	# mirror match: the foe's copy wears alternate colors so the two read apart
	if not enemy.has_meta("base_pal"):
		enemy.set_meta("base_pal", enemy.pal.duplicate())
	enemy.pal = enemy.get_meta("base_pal").duplicate()
	if enemy.display_name == player.display_name:
		for k in ["tunic", "tunic2", "coat", "arm", "arm2", "band", "pants", "shield", "mane"]:
			if enemy.pal.has(k):
				var c: Color = enemy.pal[k]
				enemy.pal[k] = Color.from_hsv(fmod(c.h + 0.45, 1.0), c.s, c.v * 0.9, c.a)


func reset() -> void:
	for f in [player, enemy]:
		f.hp = f.max_hp
		f.shown_hp = f.max_hp
		f.alpha = 1.0
		f.position = Vector2(f.home_x, GROUND)
		f.facing = f.home_facing
		f.trail = false
		f.ghosts.clear()
		f.clones.clear()
		f.parrot_away = false
		f.musket_away = false
		f.modulate = Color.WHITE
		if f.musketeer:
			f.cape = true
		f.stance = "neutral"
		f.reacting = false
		f.shielded = false
		f.parried = false
		f.warded = false
		f.miracled = false
		f.endured = false
		f.skills = f.base_skills.duplicate()
		f.set_pose("idle")
		if not f.spells.is_empty():
			f.spell_i = 0
			f.weapon = String(f.spells[0]).to_upper() + (" WAND" if f.wand else " TOME")
	dim = 0.0
	active = null
	cancelled.clear()
	fx.clear()


## A scene is ONE continuous battle: attack -> counter -> follow-up, each
## blow chaining from wherever the units ended up. Nobody walks home.
func run_scene(sc: String) -> void:
	current = sc
	_pick_enemy()
	if sc == "skills7" and enemy.weapon_type != "tome":
		# Ward only answers magic: the mage steps in for this demo
		enemy.visible = false
		enemy = foes["mage"]
		enemy.visible = true
	_pick_stage()
	reset()
	if sc == "ranged" or enemy.weapon_type == "bow" or player.weapon_type == "bow":
		# bows only fight at range, so archer battles start far apart
		enemy.position.x = 56.0
		player.position.x = 200.0
	caption = "0 RANDOM BATTLES ONLY" if random_only else TITLES[sc]
	await _tween_fade(0.0, 20)
	await wait(30)
	var plan: Array = []
	match sc:
		"chain":
			plan = [[player, enemy, "melee", "hit"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"dodge":
			plan = [[player, enemy, "melee", "miss"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"crit":
			plan = [[player, enemy, "melee", "hit"], [enemy, player, "melee", "miss"], [player, enemy, "melee", "crit"]]
		"counter":
			plan = [[enemy, player, "melee", "hit"], [player, enemy, "melee", "crit"], [enemy, player, "melee", "hit"]]
		"ranged":
			if enemy.weapon_type in ["axe", "spear", "bow", "tome", "dagger", "whip", "flail"]:
				# these can answer at range (hand axe / javelin / bow / knives /
				# a whip or flail chain stretched out across the field);
				# swords (no wind blade) and staves cannot counter
				plan = [[player, enemy, "ranged", "hit"], [enemy, player, "ranged", "hit"], [player, enemy, "ranged", "miss"]]
			else:
				plan = [[player, enemy, "ranged", "hit"], [player, enemy, "ranged", "miss"]]
		"aftercut":
			# after the cross cut Corin stands behind Vorn facing away: Vorn
			# turns to hit back, then Corin turns when his turn comes around
			plan = [[enemy, player, "melee", "hit"], [player, enemy, "melee", "crit"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "miss"],
				[enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		"adept":
			plan = [[player, enemy, "melee", "hit", {"adept": "hit"}],
				[enemy, player, "melee", "hit", {"adept": "hit"}],
				[player, enemy, "melee", "hit"]]
		"skills":
			plan = [[enemy, player, "melee", "hit", {"skill": "luna"}],
				[player, enemy, "melee", "hit", {"skill": "sol"}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "astra", "astra": ["hit", "miss", "hit", "hit", "hit"]}]]
		"skills2":
			# Corin starts wounded and carries Wrath + Vengeance for this demo;
			# the foe carries Pavise (only, so the panel stays readable)
			player.skills = {"wrath": 0, "vengeance": 20}
			if not enemy.skills.has("pavise"):
				enemy.skills = {"pavise": 20}
			player.hp = 15
			player.shown_hp = 15
			plan = [[player, enemy, "melee", "hit", {"pavise": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "vengeance"}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "wrath"}]]
		"skills3":
			# Corin carries Parry + Miracle and starts low enough that a
			# critical would kill: Parry halves a hit, then Miracle holds on
			player.skills = {"parry": 20, "miracle": 30}
			player.hp = mini(player.max_hp, maxi(4, _hit_dmg(enemy, player) * 2))
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit", {"parry": true}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "crit", {"miracle": true}],
				[player, enemy, "melee", "hit"]]
		"skills4":
			# Silencer: the player trades two blows, then the third one is
			# simply fatal (the assassin, Shae, carries it as a signature)
			if not player.skills.has("silencer"):
				player.skills = {"silencer": 15}
			plan = [[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"skill": "silencer"}]]
		"skills5":
			# Corin carries Ignis + Triforce, the foe Leech + Bane: Ignis opens,
			# Leech drinks some back, Bane drops Corin to 1 HP, and Triforce answers
			player.skills = {"ignis": 15, "triforce": 12}
			enemy.skills = {"leech": 0, "bane": 8}
			plan = [[player, enemy, "melee", "hit", {"skill": "ignis"}],
				[enemy, player, "melee", "hit", {"skill": "leech"}],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit", {"skill": "bane"}],
				[player, enemy, "melee", "hit", {"skill": "triforce", "triforce": ["hit", "hit", "hit"]}]]
		"skills7":
			# Ward (the inquisitor's signature): magic does half damage. The
			# mage's spells, even a critical, are halved; a blade is not
			if not player.skills.has("ward"):
				player.skills = {"ward": 0}
			plan = [[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "crit"],
				[player, enemy, "melee", "hit"]]
		"skills6":
			# Corin starts at half HP with Resolve + Cancel: Resolve slips the
			# first blow, a Cancel hit then seals the foe's next attack, and
			# the last blow shows Resolve is a chance, not a wall
			player.skills = {"resolve": 0, "cancel": 20}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[enemy, player, "melee", "hit", {"resolve": true}],
				[player, enemy, "melee", "hit", {"cancel": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit"],
				[enemy, player, "melee", "hit"]]
		"skills8":
			# Corin carries Sever + Meteor, the foe Grace + Deadeye: Grace slips
			# Corin's opener at full HP, Deadeye turns a miss into a hit, Sever
			# halves the foe's HP, and a Meteor critical finishes
			player.skills = {"sever": 15, "meteor": 10}
			enemy.skills = {"grace": 0, "deadeye": 15}
			plan = [[player, enemy, "melee", "hit", {"grace": true}],
				[enemy, player, "melee", "miss", {"deadeye": true}],
				[player, enemy, "melee", "hit", {"skill": "sever"}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "crit", {"skill": "meteor"}]]
		"skills9":
			# Corin starts at half HP with Lock-In + Eclipse, the foe has
			# Counter: Lock-In turns a miss into a hit, Counter throws that
			# damage back, then Eclipse lands
			player.skills = {"lock-in": 0, "eclipse": 6}
			enemy.skills = {"counter": 15}
			player.hp = player.max_hp / 2
			player.shown_hp = player.hp
			plan = [[player, enemy, "melee", "miss", {"lock-in": true, "counter": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"skill": "eclipse"}]]
		"skills10":
			# Corin carries Endure + Sidestep, the foe Veteran + Eclipse: an
			# Eclipse critical that would kill Corin from full HP is Endured,
			# Veteran turns Corin's critical into a plain hit, and Sidestep
			# slips the follow-up at 1 HP
			player.skills = {"endure": 0, "sidestep": 12}
			enemy.skills = {"veteran": 0, "eclipse": 6}
			plan = [[enemy, player, "melee", "crit", {"skill": "eclipse"}],
				[player, enemy, "melee", "crit", {"veteran": true}],
				[enemy, player, "melee", "hit", {"sidestep": true}],
				[player, enemy, "melee", "hit"]]
		"skills11":
			# Corin carries All-Out + Perfection (both need full HP), the foe
			# Favor + Luna: All-Out makes a critical, Perfection saves a miss,
			# and the foe, below half HP, gets Luna through Favor
			player.skills = {"all-out": 0, "perfection": 0}
			enemy.skills = {"favor": 0, "luna": 12}
			plan = [[player, enemy, "melee", "hit", {"all-out": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "miss", {"perfection": true}],
				[enemy, player, "melee", "hit", {"skill": "luna", "favor": true}]]
		"skills12":
			# Corin carries Bravado + Topple + Echo: at full HP Bravado gets
			# Topple through (the max-HP gap, against a bigger foe),
			# then Echo's aftershocks follow his hits
			player.skills = {"bravado": 0, "topple": 15, "echo": 0}
			plan = [[player, enemy, "melee", "hit", {"skill": "topple", "bravado": true}],
				[enemy, player, "melee", "hit"],
				[player, enemy, "melee", "hit", {"echo": true}],
				[enemy, player, "melee", "miss"],
				[player, enemy, "melee", "hit", {"echo": true}]]
		"random":
			# trade blows until someone falls (the loop below stops on a death)
			for i in 100:
				var a: Fighter = player if i % 2 == 0 else enemy
				var d: Fighter = enemy if a == player else player
				plan.append([a, d, "melee", "roll"])  # rolled when the turn starts
	# crit scenes show the more interesting crit set: the player's own class,
	# or, when the player is a plain sword user, the foe's
	var doer: Fighter = player
	if _cls(player) == "sword" and _cls(enemy) != "sword":
		doer = enemy
	if sc in ["crit", "counter"] and _cls(doer) != "sword":
		if not random_only:
			caption = {
				"axe": {"crit": "3 FAR AXE CRITICAL - LEAP SLAM", "counter": "4 CLOSE AXE CRITICAL - WHIRLWIND"},
				"spear": {"crit": "3 FAR SPEAR CRITICAL - CHARGE", "counter": "4 CLOSE SPEAR CRITICAL - FLURRY"},
				"bow": {"crit": "3 ARCHER CRITICAL - CHARGED SHOT", "counter": "4 ARCHER CRITICAL - CHARGED SHOT"},
				"staff": {"crit": "3 FAR STAFF CRITICAL - POLE VAULT", "counter": "4 CLOSE STAFF CRITICAL - SPIN FLURRY"},
				"tome": {"crit": "3 MAGE CRITICAL - EMPOWERED SPELL", "counter": "4 MAGE CRITICAL - EMPOWERED SPELL"},
				"holystaff": {"crit": "3 FAR PRIEST CRITICAL - BLESSED RUSH", "counter": "4 CLOSE PRIEST CRITICAL - PENANCE"},
				"dancer": {"crit": "3 FAR DANCER CRITICAL - SWORD DANCE", "counter": "4 CLOSE DANCER CRITICAL - BLADE WALTZ"},
				"witch": {"crit": "3 WITCH CRITICAL - EMPOWERED SPELL", "counter": "4 WITCH CRITICAL - EMPOWERED SPELL"},
				"horse": {"crit": "3 FAR CAVALRY CRITICAL - CHARGE", "counter": "4 CLOSE CAVALRY CRITICAL - REARING STOMP"},
				"horsesword": {"crit": "3 FAR CAVALIER CRITICAL - RIDING CROSS CUT", "counter": "4 CLOSE CAVALIER CRITICAL - SADDLE SLASH"},
				"horseaxe": {"crit": "3 FAR AXE RIDER CRITICAL - TRAMPLING CLEAVE", "counter": "4 CLOSE AXE RIDER CRITICAL - REARING CLEAVE"},
				"horsebow": {"crit": "3 HORSE ARCHER CRITICAL - RIDING VOLLEY", "counter": "4 HORSE ARCHER CRITICAL - RIDING VOLLEY"},
				"drake": {"crit": "3 FAR DRAKE CRITICAL - POUNCING CLEAVE", "counter": "4 CLOSE DRAKE CRITICAL - SCORCHING MAW"},
				"camel": {"crit": "3 FAR CAMEL CRITICAL - SANDSTORM CHARGE", "counter": "4 CLOSE CAMEL CRITICAL - DUNE CYCLONE"},
				"horsestaff": {"crit": "3 FAR STAFF RIDER CRITICAL - GALLOP SWEEP", "counter": "4 CLOSE STAFF RIDER CRITICAL - HOOF AND STAFF"},
				"pegasus": {"crit": "3 FAR PEGASUS CRITICAL - SKY DIVE", "counter": "4 CLOSE PEGASUS CRITICAL - TRIPLE STRIKE"},
				"elephant": {"crit": "3 FAR ELEPHANT CRITICAL - STAMPEDE", "counter": "4 CLOSE ELEPHANT CRITICAL - EARTHQUAKE STOMP"},
				"phantom": {"crit": "3 FAR PHANTOM THIEF CRITICAL - SLEIGHT OF HAND", "counter": "4 CLOSE PHANTOM THIEF CRITICAL - STOLEN MOMENT"},
				"assassin": {"crit": "3 FAR ASSASSIN CRITICAL - THOUSAND CUTS", "counter": "4 CLOSE ASSASSIN CRITICAL - DEATH MARK"},
				"gryphon": {"crit": "3 FAR GRYPHON CRITICAL - TALON STOOP", "counter": "4 CLOSE GRYPHON CRITICAL - TEMPEST WINGS"},
				"brigand": {"crit": "3 FAR BRIGAND CRITICAL - HURL AND HACK", "counter": "4 CLOSE BRIGAND CRITICAL - PILLAGE"},
				"corsair": {"crit": "3 FAR CORSAIR CRITICAL - BROADSIDE", "counter": "4 CLOSE CORSAIR CRITICAL - CUTLASS FLOURISH"},
				"viking": {"crit": "3 FAR VIKING CRITICAL - SHIELD RUSH", "counter": "4 CLOSE VIKING CRITICAL - BERSERKER FURY"},
				"werewolf": {"crit": "3 FAR WEREWOLF CRITICAL - MOONLIT POUNCE", "counter": "4 CLOSE WEREWOLF CRITICAL - RENDING FRENZY"},
				"horsemage": {"crit": "3 FAR MAGE KNIGHT CRITICAL - ARCANE CAVALCADE", "counter": "4 CLOSE MAGE KNIGHT CRITICAL - STARFALL RING"},
				"wolfrider": {"crit": "3 FAR WOLF RIDER CRITICAL - HOWLING HUNT", "counter": "4 CLOSE WOLF RIDER CRITICAL - FANG AND ARROW"},
				"merchant": {"crit": "3 FAR MERCHANT CRITICAL - GOLD RUSH", "counter": "4 CLOSE MERCHANT CRITICAL - HARD BARGAIN"},
				"miko": {"crit": "3 MIKO CRITICAL - SACRED ARROW", "counter": "4 MIKO CRITICAL - PURIFICATION"},
				"elder": {"crit": "3 FAR ELDER CRITICAL - SPRY AFTER ALL", "counter": "4 CLOSE ELDER CRITICAL - ONE TAP"},
				"gnome": {"crit": "3 FAR GNOME CRITICAL - TOADSTOOL BOUNCE", "counter": "4 CLOSE GNOME CRITICAL - LAWN ORNAMENT"},
				"birdarcher": {"crit": "3 BIRD ARCHER CRITICAL - SKYFALL VOLLEY", "counter": "4 BIRD ARCHER CRITICAL - FEATHER VEIL"},
				"plaguedoc": {"crit": "3 FAR PLAGUE DOCTOR CRITICAL - MIASMA", "counter": "4 CLOSE PLAGUE DOCTOR CRITICAL - HOUSE CALL"},
				"witchhunter": {"crit": "3 WITCH HUNTER CRITICAL - SILVER BOLT", "counter": "4 WITCH HUNTER CRITICAL - HOLY WATER"},
				"ringmaster": {"crit": "3 FAR RINGMASTER CRITICAL - MAIN EVENT", "counter": "4 CLOSE RINGMASTER CRITICAL - SHOWSTOPPER"},
				"yeti": {"crit": "3 FAR YETI CRITICAL - AVALANCHE", "counter": "4 CLOSE YETI CRITICAL - ABOMINABLE SLAM"},
				"occultist": {"crit": "3 FAR OCCULTIST CRITICAL - THE SUMMONING", "counter": "4 CLOSE OCCULTIST CRITICAL - FORBIDDEN PAGE"},
				"monk": {"crit": "3 FAR MONK CRITICAL - HOLY SPIRITS", "counter": "4 CLOSE MONK CRITICAL - SEVEN PENANCES"},
				"gazer": {"crit": "3 FAR GAZER CRITICAL - WITHERING GAZE", "counter": "4 CLOSE GAZER CRITICAL - STARE DOWN"},
				"landsknecht": {"crit": "3 FAR LANDSKNECHT CRITICAL - DOUBLE PAY", "counter": "4 CLOSE LANDSKNECHT CRITICAL - MORDHAU"},
				"cowboy": {"crit": "3 COWBOY CRITICAL - ROPE AND RIDE", "counter": "4 COWBOY CRITICAL - RICOCHET"},
				"adventurer": {"crit": "3 FAR ADVENTURER CRITICAL - SWING ACROSS", "counter": "4 CLOSE ADVENTURER CRITICAL - SPIN THE TOP"},
				"kobold": {"crit": "3 FAR KOBOLD CRITICAL - KOBOLD SWARM", "counter": "4 CLOSE KOBOLD CRITICAL - DIRTY TRICK"},
				"lord": {"crit": "3 FAR LORD CRITICAL - SOVEREIGN LANCE", "counter": "4 CLOSE LORD CRITICAL - ROYAL DECREE"},
				"pharaoh": {"crit": "3 FAR PHARAOH CRITICAL - PLAGUE OF LOCUSTS", "counter": "4 CLOSE PHARAOH CRITICAL - ETERNAL REST"},
				"deepcaller": {"crit": "3 FAR DEEP CALLER CRITICAL - CALL OF THE DEEP", "counter": "4 CLOSE DEEP CALLER CRITICAL - THE LURE"},
				"kunoichi": {"crit": "3 FAR KUNOICHI CRITICAL - WHIRLWIND SNARE", "counter": "4 CLOSE KUNOICHI CRITICAL - SHADOW SICKLE"},
				"sohei": {"crit": "3 FAR SOHEI CRITICAL - BELL OF THE MOUNTAIN", "counter": "4 CLOSE SOHEI CRITICAL - WATERWHEEL"},
				"mistress": {"crit": "3 FAR MISTRESS CRITICAL - MAKE THEM DANCE", "counter": "4 CLOSE MISTRESS CRITICAL - KNEEL"},
				"zulu": {"crit": "3 FAR ZULU CRITICAL - HORNS OF THE BUFFALO", "counter": "4 CLOSE ZULU CRITICAL - SHIELD HOOK"},
				"artificer": {"crit": "3 ARTIFICER CRITICAL - CLOCKWORK BARRAGE", "counter": "4 ARTIFICER CRITICAL - LIGHTNING TETHER"},
				"inquisitor": {"crit": "3 FAR INQUISITOR CRITICAL - BRAND OF JUDGEMENT", "counter": "4 CLOSE INQUISITOR CRITICAL - VERDICT"},
				"bard": {"crit": "3 FAR BARD CRITICAL - CRESCENDO", "counter": "4 CLOSE BARD CRITICAL - DISCORD"},
				"magigirl": {"crit": "3 FAR MAGICAL GIRL CRITICAL - STARFALL TRANSFORMATION", "counter": "4 CLOSE MAGICAL GIRL CRITICAL - HEART BURST"},
				"birdrider": {"crit": "3 FAR BIRD RIDER CRITICAL - GALE STRIDE", "counter": "4 CLOSE BIRD RIDER CRITICAL - BEAK AND BLADE"},
				"gunslinger": {"crit": "3 GUNSLINGER CRITICAL - FAN THE HAMMER", "counter": "4 GUNSLINGER CRITICAL - HIGH NOON"},
				"martial": {"crit": "3 FAR MARTIAL ARTIST CRITICAL - SOARING KICK", "counter": "4 CLOSE MARTIAL ARTIST CRITICAL - RISING STORM"},
				"crossbow": {"crit": "3 CROSSBOW CRITICAL - PAVISE SHOT", "counter": "4 CROSSBOW CRITICAL - FIRE QUARREL"},
				"bayonet": {"crit": "3 FAR FUSILIER CRITICAL - FIRE AND CHARGE", "counter": "4 CLOSE FUSILIER CRITICAL - BUTT AND BAYONET"},
				"lizard": {"crit": "3 FAR LIZARDFOLK CRITICAL - SWAMP RUSH", "counter": "4 CLOSE LIZARDFOLK CRITICAL - VENOM FANG"},
				"goblin": {"crit": "3 FAR GOBLIN CRITICAL - BOMB AND BASH", "counter": "4 CLOSE GOBLIN CRITICAL - HEAD HACKER"},
				"bearrider": {"crit": "3 FAR BEAR RIDER CRITICAL - URSINE CHARGE", "counter": "4 CLOSE BEAR RIDER CRITICAL - MAUL AND SPEAR"},
				"nightlady": {"crit": "3 FAR NIGHT LADY CRITICAL - MOONLIT LASH", "counter": "4 CLOSE NIGHT LADY CRITICAL - MIDNIGHT WALTZ"},
				"musketeer": {"crit": "3 FAR MUSKETEER CRITICAL - VOLLEY AND ADVANCE", "counter": "4 CLOSE MUSKETEER CRITICAL - CAPE AND RIPOSTE"},
				"janissary": {"crit": "3 FAR JANISSARY CRITICAL - THUNDER VOLLEY", "counter": "4 CLOSE JANISSARY CRITICAL - POINT BLANK"},
				"valkyrie": {"crit": "3 FAR VALKYRIE CRITICAL - STORMWING DIVE", "counter": "4 CLOSE VALKYRIE CRITICAL - WINGED JUDGMENT"},
				"camelsword": {"crit": "3 FAR CAMEL WARRIOR CRITICAL - DESERT MIRAGE", "counter": "4 CLOSE CAMEL WARRIOR CRITICAL - CRESCENT MOON"},
				"dragoon": {"crit": "3 FAR DRAGOON CRITICAL - SKYFALL LANCE", "counter": "4 CLOSE DRAGOON CRITICAL - WYRMFIRE LANCE"},
				"pirate": {"crit": "3 FAR PIRATE CRITICAL - BOARDING SWING", "counter": "4 CLOSE PIRATE CRITICAL - PARROT AMBUSH"},
				"jester": {"crit": "3 FAR JESTER CRITICAL - KNIFE CASCADE", "counter": "4 CLOSE JESTER CRITICAL - GRAND FINALE"},
				"minotaur": {"crit": "3 FAR MINOTAUR CRITICAL - LABYRINTH CHARGE", "counter": "4 CLOSE MINOTAUR CRITICAL - HORN TOSS"},
				"ninja": {"crit": "3 FAR NINJA CRITICAL - SHADOW STRIKE", "counter": "4 CLOSE NINJA CRITICAL - SHADOW CLONES"},
				"fishrider": {"crit": "3 FAR FISH RIDER CRITICAL - TIDAL HARPOON", "counter": "4 CLOSE FISH RIDER CRITICAL - MAELSTROM"},
				"flail": {"crit": "3 FAR FLAIL KNIGHT CRITICAL - IRON COMET", "counter": "4 CLOSE FLAIL KNIGHT CRITICAL - CHAIN STORM"},
				"reindeer": {"crit": "3 FAR REINDEER CRITICAL - AURORA CHARGE", "counter": "4 CLOSE REINDEER CRITICAL - ANTLER FURY"},
				"gladiator": {"crit": "3 FAR GLADIATOR CRITICAL - LION'S LEAP", "counter": "4 CLOSE GLADIATOR CRITICAL - CROWD PLEASER"},
				"psychic": {"crit": "3 FAR PSYCHIC CRITICAL - MIND HURL", "counter": "4 CLOSE PSYCHIC CRITICAL - PSYCHIC CRUSH"},
				"reaper": {"crit": "3 FAR REAPER CRITICAL - REAPING CRESCENT", "counter": "4 CLOSE REAPER CRITICAL - GRIM HARVEST"},
				"dragon": {"crit": "3 FAR DRAGON CRITICAL - SKYFALL FANGS", "counter": "4 CLOSE DRAGON CRITICAL - INFERNO MAW"},
				"wolf": {"crit": "3 FAR WOLF CRITICAL - HUNTING LEAP", "counter": "4 CLOSE WOLF CRITICAL - PACK FRENZY"},
				"bear": {"crit": "3 FAR BEAR CRITICAL - MAULING CHARGE", "counter": "4 CLOSE BEAR CRITICAL - SAVAGE MAUL"},
				"armormage": {"crit": "3 ARMOR MAGE CRITICAL - RAMPART PILLARS", "counter": "4 ARMOR MAGE CRITICAL - RAMPART PILLARS"},
				"armorstaff": {"crit": "3 FAR ARMOR STAFF CRITICAL - IRON TEMPEST", "counter": "4 CLOSE ARMOR STAFF CRITICAL - POLE QUAKE"},
				"armorsword": {"crit": "3 FAR ARMOR SWORD CRITICAL - IRONCLAD RUSH", "counter": "4 CLOSE ARMOR SWORD CRITICAL - BASTION STRIKE"},
				"armorbow": {"crit": "3 ARMOR ARCHER CRITICAL - SIEGE SHOT", "counter": "4 ARMOR ARCHER CRITICAL - SIEGE SHOT"},
				"armoraxe": {"crit": "3 FAR ARMOR AXE CRITICAL - FORTRESS CLEAVE", "counter": "4 CLOSE ARMOR AXE CRITICAL - EARTHSPLITTER"},
				"armor": {"crit": "3 FAR ARMOR CRITICAL - FORTRESS CHARGE", "counter": "4 CLOSE ARMOR CRITICAL - IRON CRUSH"},
				"dagger": {"crit": "3 FAR ROGUE CRITICAL - VANISH STEP", "counter": "4 CLOSE ROGUE CRITICAL - DAGGER FLURRY"},
				"rapier": {"crit": "3 FAR FENCER CRITICAL - FLECHE", "counter": "4 CLOSE FENCER CRITICAL - FLOURISH PIERCE"},
				"katana": {"crit": "3 FAR SAMURAI CRITICAL - QUICKDRAW", "counter": "4 CLOSE SAMURAI CRITICAL - SWALLOW RETURN"},
			}[_cls(doer)][sc]
		if sc == "crit" and (doer.weapon_type in ["spear", "dagger", "rapier", "katana", "sabre", "holystaff"] or doer.bear or doer.wolf or doer.dragon or doer.werewolf or doer.pirate or doer.janissary or doer.nightlady or doer.lizard or doer.goblin or doer.martial or doer.magigirl or doer.bard or doer.inquisitor or doer.merchant or doer.elder or doer.gnome or doer.zulu or doer.mistress or doer.kunoichi or doer.plaguedoc or doer.ringmaster or doer.yeti or doer.monk or doer.landsknecht or doer.adventurer or doer.pharaoh or ((doer.armored or doer.mounted) and doer.weapon_type != "bow")):
			# after a dodge the units are still (nearly) "close" for these, so
			# the far crit would barely travel: open with it straight
			# from the starting positions instead
			plan = [[player, enemy, "melee", "crit"], [enemy, player, "melee", "hit"], [player, enemy, "melee", "hit"]]
		if doer == enemy:
			for s in plan:
				var tmp = s[0]
				s[0] = s[1]
				s[1] = tmp
	for s in plan:
		if await _turn(s):
			break
	active = null
	await wait(70)
	await _tween_fade(1.0, 24)
	await wait(10)


## One attack turn.
## 0. In random battles the to-hit roll happens as the turn starts. A miss
##    can still become a hit: LOCK-IN (passive) adds +30 HIT at half HP or
##    less, PERFECTION the same at full HP, then DEADEYE may roll to make it
##    connect anyway. A hit then rolls CRT: ALL-OUT doubles it at full HP,
##    the defender's VETERAN halves it (it does not stop Wrath).
##    FAVOR: at half HP or less, every %-chance skill rolls at double chance.
##    BRAVADO: the same, at full HP.
## 1. Activation skills (Silencer > Astra > Triforce > Bane > Eclipse > Sever >
##    Meteor > Topple > Luna > Ignis > Vengeance > Sol, at most one) are
##    checked when an attack that will connect begins. A skill that would do
##    nothing here does not roll at all, so the next one in line gets the
##    chance (see _wasted).
##      ASTRA: five strikes in a row, each rolled to hit and chaining stances.
##      TRIFORCE: like Astra, but three strikes.
##      BANE:  the blow leaves the defender on 1 HP. It never procs when a
##             normal blow would do as much, or would kill.
##      ECLIPSE: like Luna, and adds the defender's DEF on top.
##      SEVER: the blow takes half the defender's max HP, so it finishes a
##             foe at half HP or less. It never procs when a normal blow
##             would do as much.
##      METEOR: 1.5x damage (a Meteor critical is 3x).
##      TOPPLE: adds how much more max HP the defender has (giant slayer:
##              nothing against a foe no bigger than the attacker).
##      LUNA:  ignores the defender's DEF.
##      IGNIS: adds the attacker's own DEF to the damage.
##      VENGEANCE: adds half the attacker's missing HP to the damage.
##      SOL:   heals the attacker by the damage dealt.
##      SILENCER: the blow is simply fatal (only Pavise can stop it).
##    LEECH is passive: every blow that deals damage heals the
##    attacker by a quarter of it (at least 1), Astra and Adept strikes too.
##    ECHO is passive too: every blow that deals damage is followed by an
##    aftershock of a quarter of it (at least 1). Pavise, Parry and Miracle
##    do not stop it, and it can kill.
##    WRATH is not a roll: at half HP or less every hit becomes a critical.
##    PAVISE belongs to the defender: it can nullify any connecting blow
##    (rolled per strike, so also inside Astra and Adept).
##    PARRY, also the defender's: the weapon catches the blow, half damage.
##    MIRACLE, the defender's last resort: a blow that would kill leaves
##    them on 1 HP instead (only if they have more than 1 HP left).
##    RESOLVE, the defender's too: at half HP or less, half the blows that
##    would connect are dodged instead (rolled per strike).
##    GRACE: the same, but only while the defender is at full HP.
##    SIDESTEP: a %-chance dodge at any HP.
##    DEADEYE also rolls against a Resolve/Grace/Sidestep dodge and cancels it.
##    ENDURE: not a roll. A blow that would kill a defender who was at full
##    HP leaves them on 1 HP instead (Silencer ignores it, as it does Miracle).
##    COUNTER, the defender's: after a blow that hurts them (and they
##    survive), the same damage goes straight back to the attacker.
## 2. Afterwards ADEPT may grant one immediate extra attack (no re-proc).
## 3. Finally, if any blow of the turn connected, CANCEL may seal the
##    defender's next attack: that turn is skipped. One pending Cancel at most.
## Random battles roll procs for real; scripted scenes only proc when the plan
## entry forces it through its options dictionary (5th element):
##   {"skill": "luna"}, {"skill": "astra", "astra": [outcomes...]},
##   {"skill": "triforce", "triforce": [outcomes...]}, {"adept": "hit"},
##   {"skill": "wrath"} (still needs the HP condition), {"pavise": true},
##   {"parry": true}, {"miracle": true} (still needs a lethal blow),
##   {"resolve": true} / {"grace": true} / {"lock-in": true} (still need the HP
##   condition), {"deadeye": true} (on a "miss"), {"counter": true}, {"cancel": true},
##   {"perfection": true} (on a "miss"), {"all-out": true} (on a "hit"),
##   {"veteran": true} (on a "crit"), {"sidestep": true}, {"favor": true}
##   (pops Favor with the forced skill, still needs the HP condition),
##   {"bravado": true} (likewise), {"echo": true}
func _turn(s: Array) -> bool:
	var a: Fighter = s[0]
	var d: Fighter = s[1]
	var kind: String = s[2]
	var outcome: String = s[3]
	var opts: Dictionary = s[4] if s.size() > 4 else {}
	var rolling := current == "random"
	if cancelled.has(a):
		cancelled.erase(a)
		await _cancelled(a, d)
		return false
	landed = false
	if outcome == "roll":
		outcome = await _attack_roll(a, d)
	elif outcome == "miss" and opts.get("lock-in", false) and _locked_in(a):
		await _skill_proc(a, "lock-in")
		outcome = "hit"
	elif outcome == "miss" and opts.get("perfection", false) and _perfect(a):
		await _skill_proc(a, "perfection")
		outcome = "hit"
	elif outcome == "hit" and opts.get("all-out", false) and _all_out(a):
		await _skill_proc(a, "all-out")
		outcome = "crit"
	elif outcome == "crit" and opts.get("veteran", false) and d.skills.has("veteran"):
		await _veteran(d)
		outcome = "hit"
	elif outcome == "miss" and opts.get("deadeye", false) and a.skills.has("deadeye"):
		await _skill_proc(a, "deadeye")
		outcome = "hit"
	var skill: String = opts.get("skill", "")
	# Wrath: at half HP or less, every hit becomes a critical
	if outcome == "hit" and a.skills.has("wrath") and a.hp * 2 <= a.max_hp and (rolling or skill == "wrath"):
		await _skill_proc(a, "wrath")
		outcome = "crit"
	if skill == "wrath":
		skill = ""
	if skill == "" and rolling and outcome != "miss":
		# what this blow would do with no skill, to keep Bane / Sever from
		# procing when they would do less, or turn a kill into a non-kill
		var plain := _hit_dmg(a, d) * (2 if outcome == "crit" else 1)
		for k in ["silencer", "astra", "triforce", "bane", "eclipse", "sever", "meteor", "topple", "luna", "ignis", "vengeance", "sol"]:
			if a.skills.has(k) and not _wasted(a, d, k, plain) and _proc(a, k):
				skill = k
				break
	if skill != "" and opts.get("favor", false) and _favored(a):
		_boost_pop(a, "favor")
	if skill != "" and opts.get("bravado", false) and _bravado(a):
		_boost_pop(a, "bravado")
	if skill != "":
		await _skill_proc(a, skill)
	var died := false
	if skill == "astra":
		died = await _astra(a, d, kind, outcome, opts.get("astra", []))
	elif skill == "triforce":
		died = await _astra(a, d, kind, outcome, opts.get("triforce", []), 3)
	else:
		var mods := {skill: true} if skill != "" else {}
		for k in ["pavise", "parry", "miracle", "resolve", "grace", "sidestep", "deadeye", "counter", "echo"]:
			if opts.get(k, false):
				mods[k] = true
		died = await exchange(a, d, kind, outcome, mods)
	if died:
		return true
	var adept: bool = opts.has("adept") or _proc(a, "adept")
	if adept:
		await _skill_proc(a, "adept")
		var out: String
		if opts.has("adept"):
			out = opts["adept"]
		else:
			out = await _attack_roll(a, d)
		if await exchange(a, d, kind, out):
			return true
	if landed and a.skills.has("cancel") and not cancelled.has(d) and (opts.get("cancel", false)
			or _proc(a, "cancel")):
		await _cancel_seal(a, d)
		cancelled[d] = true
	return false


## Cancel procs: a seal closes around the defender.
func _cancel_seal(a: Fighter, d: Fighter) -> void:
	_proc_label(a, "cancel")
	a.glint = 1.0
	fx.append({"type": "circle", "p": d.position, "col": SKILL_COLORS["cancel"], "life": 1.0, "age": 0.0})
	d.flash = 0.6
	await wait(30)


## A cancelled turn: the unit starts to attack, the seal snaps, they reel back.
func _cancelled(a: Fighter, d: Fighter) -> void:
	active = a
	await _face(a, d)
	var dir := 1.0 if d.position.x > a.position.x else -1.0
	a.set_pose("ready")
	for i in 4:
		a.position.x += dir * 2
		await wait(2)
	a.set_pose("windup")
	await wait(8)
	fx.append({"type": "circle", "p": a.position, "col": SKILL_COLORS["cancel"], "life": 1.0, "age": 0.0})
	_text_pop("CANCEL", a.position + Vector2(-11, -58), SKILL_COLORS["cancel"])
	d.proc_t = 1.2
	d.proc_name = "cancel"  # light the skill on its owner's panel
	a.flash = 0.8
	flash = 0.3
	shake = 1.5
	a.set_pose("hurt")
	for i in 4:
		a.position.x -= dir * 2
		await wait(2)
	await wait(18)
	a.set_pose("ready")
	await wait(12)


## Astra: five consecutive strikes (Triforce: three). Crits are folded into
## plain hits so the flurry keeps flowing; each strike still chains from the
## current stance.
func _astra(a: Fighter, d: Fighter, kind: String, first: String, plan: Array, count: int = 5) -> bool:
	a.trail = true
	var col := Color(0.7, 0.9, 1.0) if count == 5 else SKILL_COLORS["triforce"]
	for i in count:
		var out := first
		if i > 0 and i < plan.size():
			out = String(plan[i])
		elif i > 0 and current != "random":
			out = "hit"
		elif i > 0:
			out = await _attack_roll(a, d)
		if out == "crit":
			out = "hit"
		_text_pop(str(i + 1), a.position + Vector2(-3, -48), col)
		if await exchange(a, d, kind, out):
			a.trail = false
			return true
	a.trail = false
	return false


func _skill_proc(a: Fighter, skill: String) -> void:
	_proc_label(a, skill)
	a.glint = 1.0
	a.flash = 0.7
	if skill in ["wrath", "vengeance", "ignis", "meteor"]:
		# a burst of embers in the skill's color rising off the attacker
		for i in 18:
			fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-26, 0)),
				"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 90)), "col": SKILL_COLORS[skill],
				"life": 1.0, "age": 0.0})
	await wait(26)


func _proc_label(f: Fighter, skill: String) -> void:
	var label := skill.to_upper()
	f.proc_t = 1.2
	f.proc_name = skill
	_text_pop(label, f.position + Vector2(-label.length() * 4 + 1, -58), SKILL_COLORS.get(skill, Color(1, 0.85, 0.3)))


func _heal(a: Fighter, amount: int, col: Color = Color(1, 0.9, 0.4)) -> void:
	var gained := mini(a.max_hp, a.hp + amount) - a.hp
	a.hp += gained
	if gained > 0:
		_number_pop(a, str(gained), Color(0.45, 1.0, 0.5))
	a.glint = 0.8
	for i in 12:
		fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(-24, 0)),
			"v": Vector2(0, -rng.randf_range(30, 70)), "col": col, "life": 1.0, "age": 0.0})
	while a.shown_hp < a.hp:
		a.shown_hp += 1
		a.flash = 0.35
		await wait(2)


## Leech: red motes drift from the victim to the attacker, then a small heal.
func _leech(a: Fighter, d: Fighter, amount: int) -> void:
	var from := d.position + Vector2(0, -16)
	var to := a.position + Vector2(0, -16)
	for i in 14:
		var p := from + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8))
		# sparks keep 90% of their speed per frame, so total travel ~= v / 6
		fx.append({"type": "spark", "p": p, "v": (to - p) * 6.0 + Vector2(0, rng.randf_range(-40, 40)),
			"col": SKILL_COLORS["leech"], "life": 1.0, "age": 0.0})
	await wait(20)
	await _heal(a, amount, SKILL_COLORS["leech"])


## The to-hit roll of a random-battle blow, made as it starts: HIT less the
## defender's evasion, and only a blow that hits can roll its CRT into a
## critical. A miss can still connect through Lock-In (+30 HIT at half HP
## or less) or Deadeye, and the skill that saved it pops up.
func _attack_roll(a: Fighter, d: Fighter) -> String:
	var r := rng.randi_range(0, 99)
	var chance := _hit_chance(a, d)
	if r >= chance:
		if _locked_in(a) and r < chance + 30:
			await _skill_proc(a, "lock-in")
		elif _perfect(a) and r < chance + 30:
			await _skill_proc(a, "perfection")
		elif _proc(a, "deadeye"):
			await _skill_proc(a, "deadeye")
		else:
			return "miss"
	# CRT: All-Out doubles it, the defender's Veteran halves it; each pops up
	# only on a roll it actually changed
	var allout := _all_out(a)
	var vet := d.skills.has("veteran")
	var base := a.crt / (2 if vet else 1)
	var crit := a.crt * (2 if allout else 1) / (2 if vet else 1)
	var rc := rng.randi_range(0, 99)
	if rc < crit:
		if allout and rc >= base:
			await _skill_proc(a, "all-out")
		return "crit"
	if vet and rc < a.crt * (2 if allout else 1):
		await _veteran(d)
	return "hit"


func _locked_in(a: Fighter) -> bool:
	return a.skills.has("lock-in") and a.hp * 2 <= a.max_hp


func _perfect(a: Fighter) -> bool:
	return a.skills.has("perfection") and a.hp >= a.max_hp


func _all_out(a: Fighter) -> bool:
	return a.skills.has("all-out") and a.hp >= a.max_hp


func _favored(f: Fighter) -> bool:
	return f.skills.has("favor") and f.hp * 2 <= f.max_hp


func _bravado(f: Fighter) -> bool:
	return f.skills.has("bravado") and f.hp >= f.max_hp


## Rolls one of a fighter's %-chance skills (random battles only; scripted
## scenes force their procs). Favor (half HP or less) and Bravado (full HP)
## double the chance, and pop up when only the doubling made it trigger.
func _proc(f: Fighter, k: String) -> bool:
	if current != "random" or not f.skills.has(k):
		return false
	var p := int(f.skills[k])
	var r := rng.randi_range(0, 99)
	if r < p:
		return true
	if r < p * 2:
		if _favored(f):
			_boost_pop(f, "favor")
			return true
		if _bravado(f):
			_boost_pop(f, "bravado")
			return true
	return false


func _boost_pop(f: Fighter, k: String) -> void:
	var label := k.to_upper()
	_text_pop(label, f.position + Vector2(-label.length() * 2 + 1, -66), SKILL_COLORS[k])


## True when an activation skill would do nothing for this blow, so it does
## not roll and the next skill in line gets the chance. `plain` is what the
## blow does with no skill. (A damage skill still rolls on a blow that would
## kill anyway: Parry and the like can still stand in the way.)
func _wasted(a: Fighter, d: Fighter, k: String, plain: int) -> bool:
	match k:
		"bane":
			return plain >= d.hp - 1  # would do no more, or turn a kill into 1 HP
		"sever":
			return plain >= d.max_hp / 2
		"vengeance", "sol":
			return a.hp >= a.max_hp  # nothing missing to add / to heal
		"topple":
			return _topple_bonus(a, d) <= 0
		"luna":
			return d.def <= 0 or a.weapon_type == "tome"  # magic already ignores DEF
		"eclipse":
			return d.def <= 0
		"ignis":
			return a.def <= 0
	return false


## Topple: how much more max HP the defender has (never negative).
func _topple_bonus(a: Fighter, d: Fighter) -> int:
	return maxi(0, d.max_hp - a.max_hp)


## Veteran: the defender reads the blow, and a critical becomes a plain hit.
func _veteran(d: Fighter) -> void:
	_proc_label(d, "veteran")
	d.glint = 1.0
	await wait(20)


## Chance to hit after the defender's evasion.
func _hit_chance(a: Fighter, d: Fighter) -> int:
	return clampi(a.hit - d.eva, 0, 100)


## Damage of a plain connecting hit after the defender's DEF (at least 1).
## Magic (tome and wand casters) ignores DEF.
func _hit_dmg(a: Fighter, d: Fighter) -> int:
	if a.weapon_type == "tome":
		return a.dmg
	return maxi(1, a.dmg - d.def)


## One blow. Returns true if someone died (the defender, or the attacker to
## a Counter). The next blow starts as soon
## as the HP has finished scrolling and the defender has finished reacting.
func exchange(a: Fighter, d: Fighter, kind: String, outcome: String, mods: Dictionary = {}) -> bool:
	active = a
	# Resolve (half HP or less) / Grace (full HP): the defender dodges half
	# the blows that land, unless the attacker's Deadeye answers it
	# (Sidestep: a %-chance dodge at any HP)
	var full := d.hp >= d.max_hp  # for Grace and Endure: full HP as the blow begins
	var evade := ""
	if outcome != "miss":
		if d.skills.has("resolve") and d.hp * 2 <= d.max_hp and (mods.has("resolve")
				or (current == "random" and rng.randi_range(0, 99) < 50)):
			evade = "resolve"
		elif d.skills.has("grace") and full and (mods.has("grace")
				or (current == "random" and rng.randi_range(0, 99) < 50)):
			evade = "grace"
		elif d.skills.has("sidestep") and (mods.has("sidestep") or _proc(d, "sidestep")):
			evade = "sidestep"
	if evade != "":
		if a.skills.has("deadeye") and (mods.has("deadeye") or _proc(a, "deadeye")):
			_proc_label(a, "deadeye")
			a.glint = 1.0
			await wait(16)
		else:
			_proc_label(d, evade)
			d.glint = 1.0
			await wait(16)
			outcome = "miss"
			mods = mods.duplicate()
			mods.erase("silencer")  # a dodged Silencer is just a dodge, not the kill animation
	if outcome != "miss":
		landed = true
	var amount := 0
	if outcome != "miss":
		# DEF soaks the blow before a crit doubles it; Luna pierces it entirely
		var base := a.dmg if mods.has("luna") else _hit_dmg(a, d)
		if mods.has("eclipse"):
			base = a.dmg + d.def  # pierces DEF, then turns it against them
		if mods.has("ignis"):
			base += a.def
		if mods.has("topple"):
			base += _topple_bonus(a, d)
		amount = base * 2 if outcome == "crit" else base
		if mods.has("meteor"):
			amount = amount * 3 / 2
	if mods.has("vengeance") and amount > 0:
		amount += (a.max_hp - a.hp) / 2
	if amount > 0 and d.skills.has("pavise") and (mods.has("pavise") or _proc(d, "pavise")):
		amount = 0
		d.shielded = true
	if mods.has("silencer") and amount > 0:
		amount = d.hp  # no Parry, no Miracle: the blow is fatal
	if amount > 0 and not mods.has("silencer") and d.skills.has("ward") and a.weapon_type == "tome":
		amount = maxi(1, amount / 2)  # Ward: magic only ever does half
		d.warded = true
	if amount > 0 and not mods.has("silencer") and d.skills.has("parry") and (mods.has("parry") or _proc(d, "parry")):
		amount = maxi(1, amount / 2)
		d.parried = true
	if mods.has("bane") and amount > 0 and d.hp > 1:
		amount = maxi(amount, d.hp - 1)  # after Parry: a parried Bane still bites to 1 HP
	if mods.has("sever") and amount > 0 and d.hp > 1:
		amount = maxi(amount, d.max_hp / 2)  # half their max HP: fatal at half HP or less
	# Endure (no roll) is checked first, so it does not waste a Miracle
	if amount >= d.hp and d.hp > 1 and not mods.has("silencer") and d.skills.has("endure") and full:
		amount = d.hp - 1
		d.miracled = true
		d.endured = true
	if amount >= d.hp and d.hp > 1 and not mods.has("silencer") and d.skills.has("miracle") and (mods.has("miracle")
			or _proc(d, "miracle")):
		amount = d.hp - 1
		d.miracled = true
	var dealt := mini(amount, d.hp)
	d.hp = maxi(0, d.hp - amount)
	d.pending_dmg = dealt
	d.pending_crit = outcome == "crit" or mods.has("silencer")
	await _face(a, d)
	var dims := mods.has("luna") or mods.has("bane") or mods.has("eclipse") or mods.has("sever")
	if dims:
		await _tween_dim(0.5, 8)
	if a.weapon_type == "bow" or d.weapon_type == "bow":
		kind = "ranged"  # nobody closes in on (or with) an archer
	if a.bear or a.wolf or a.dragon or a.werewolf or a.elephant or a.reindeer or a.minotaur or a.lizard or a.monk:
		kind = "melee"  # a bear has nothing to throw: it always closes in
	if mods.has("silencer") and a.reaper:
		await anim_reaper_silencer(a, d)
	elif mods.has("silencer"):
		await anim_silencer(a, d)
	elif a.weapon_type == "tome":
		# magic works at any range: cast from where you stand
		if outcome == "crit" and not (a.magigirl or a.bard or a.deepcaller or a.occultist or a.gazer):
			await _crit_charge(a)
		if outcome == "crit" and a.bard:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_discord(a, d)
			else:
				await anim_crescendo(a, d)
		elif outcome == "crit" and a.magigirl:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_heart_burst(a, d)
			else:
				await anim_starfall_transformation(a, d)
		elif outcome == "crit" and a.gazer:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_stare_down(a, d)
			else:
				await anim_withering_gaze(a, d)
		elif outcome == "crit" and a.occultist:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_forbidden_page(a, d)
			else:
				await anim_the_summoning(a, d)
		elif outcome == "crit" and a.deepcaller:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_the_lure(a, d)
			else:
				await anim_call_of_the_deep(a, d)
		elif outcome == "crit" and a.armored:
			await _rampart_pillars(a, d)
		elif outcome == "crit" and a.mounted:
			if absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK:
				await anim_starfall_ring(a, d)
			else:
				await anim_arcane_cavalcade(a, d)
		else:
			await _cast(a, d, outcome)
		if outcome == "crit":
			_tween_dim(0.0, 12)
	elif kind == "ranged":
		if outcome == "crit" and not (a.weapon_type == "bow" and (a.miko or a.wolfmount or a.artificer or a.birdmount or a.witchhunter or a.cowboy)):
			await _crit_charge(a)
		await anim_ranged(a, d, outcome)
		if outcome == "crit":
			_tween_dim(0.0, 12)
	elif outcome == "crit":
		# the crit is chosen by distance (and weapon)
		# a dagger's lunge is short: anything within sword range counts as close
		var close := absf(d.position.x - a.position.x) <= maxf(_reach(a, d), REACH) + RUN_SLACK
		if a.kobold:
			if close:
				await anim_dirty_trick(a, d)
			else:
				await anim_kobold_swarm(a, d)
		elif a.lord:
			if close:
				await anim_royal_decree(a, d)
			else:
				await anim_sovereign_lance(a, d)
		elif a.pharaoh:
			if close:
				await anim_eternal_rest(a, d)
			else:
				await anim_plague_of_locusts(a, d)
		elif a.landsknecht:
			if close:
				await anim_mordhau(a, d)
			else:
				await anim_double_pay(a, d)
		elif a.adventurer:
			if close:
				await anim_spin_the_top(a, d)
			else:
				await anim_swing_across(a, d)
		elif a.plaguedoc:
			if close:
				await anim_house_call(a, d)
			else:
				await anim_miasma(a, d)
		elif a.monk:
			if close:
				await anim_seven_penances(a, d)
			else:
				await anim_holy_spirits(a, d)
		elif a.yeti:
			if close:
				await anim_abominable_slam(a, d)
			else:
				await anim_avalanche(a, d)
		elif a.ringmaster:
			if close:
				await anim_showstopper(a, d)
			else:
				await anim_main_event(a, d)
		elif a.kunoichi:
			if close:
				await anim_shadow_sickle(a, d)
			else:
				await anim_whirlwind_snare(a, d)
		elif a.sohei:
			if close:
				await anim_waterwheel(a, d)
			else:
				await anim_bell_of_the_mountain(a, d)
		elif a.mistress:
			if close:
				await anim_kneel(a, d)
			else:
				await anim_make_them_dance(a, d)
		elif a.gnome:
			if close:
				await anim_lawn_ornament(a, d)
			else:
				await anim_toadstool_bounce(a, d)
		elif a.zulu:
			if close:
				await anim_shield_hook(a, d)
			else:
				await anim_horns_of_the_buffalo(a, d)
		elif a.merchant:
			if close:
				await anim_hard_bargain(a, d)
			else:
				await anim_gold_rush(a, d)
		elif a.elder:
			if close:
				await anim_one_tap(a, d)
			else:
				await anim_spry_after_all(a, d)
		elif a.inquisitor:
			if close:
				await anim_verdict(a, d)
			else:
				await anim_brand_of_judgement(a, d)
		elif a.martial:
			if close:
				await anim_rising_storm(a, d)
			else:
				await anim_soaring_kick(a, d)
		elif a.bayonet:
			if close:
				await anim_butt_and_bayonet(a, d)
			else:
				await anim_fire_and_charge(a, d)
		elif a.lizard:
			if close:
				await anim_venom_fang(a, d)
			else:
				await anim_swamp_rush(a, d)
		elif a.goblin:
			if close:
				await anim_head_hacker(a, d)
			else:
				await anim_bomb_and_bash(a, d)
		elif a.birdmount:
			if close:
				await anim_beak_and_blade(a, d)
			else:
				await anim_gale_stride(a, d)
		elif a.bearmount:
			if close:
				await anim_maul_and_spear(a, d)
			else:
				await anim_ursine_charge(a, d)
		elif a.nightlady:
			if close:
				await anim_midnight_waltz(a, d)
			else:
				await anim_moonlit_lash(a, d)
		elif a.musketeer:
			if close:
				await anim_cape_riposte(a, d)
			else:
				await anim_volley_advance(a, d)
		elif a.janissary:
			if close:
				await anim_point_blank(a, d)
			else:
				await anim_thunder_volley(a, d)
		elif a.valkyrie:
			if close:
				await anim_winged_judgment(a, d)
			else:
				await anim_stormwing_dive(a, d)
		elif a.shamshir:
			if close:
				await anim_crescent_moon(a, d)
			else:
				await anim_desert_mirage(a, d)
		elif a.dragoon:
			if close:
				await anim_wyrmfire_lance(a, d)
			else:
				await anim_skyfall_lance(a, d)
		elif a.pirate:
			if close:
				await anim_parrot_ambush(a, d)
			else:
				await anim_boarding_swing(a, d)
		elif a.jester:
			if close:
				await anim_grand_finale(a, d)
			else:
				await anim_knife_cascade(a, d)
		elif a.minotaur:
			if close:
				await anim_horn_toss(a, d)
			else:
				await anim_labyrinth_charge(a, d)
		elif a.ninja:
			if close:
				await anim_shadow_clones(a, d)
			else:
				await anim_shadow_strike(a, d)
		elif a.fish:
			if close:
				await anim_maelstrom(a, d)
			else:
				await anim_tidal_harpoon(a, d)
		elif a.weapon_type == "flail":
			if close:
				await anim_chain_storm(a, d)
			else:
				await anim_iron_comet(a, d)
		elif a.gladiator:
			if close:
				await anim_crowd_pleaser(a, d)
			else:
				await anim_lions_leap(a, d)
		elif a.psychic:
			if close:
				await anim_psychic_crush(a, d)
			else:
				await anim_mind_hurl(a, d)
		elif a.reaper:
			if close:
				await anim_grim_harvest(a, d)
			else:
				await anim_reaping_crescent(a, d)
		elif a.werewolf:
			if close:
				await anim_rending_frenzy(a, d)
			else:
				await anim_moonlit_pounce(a, d)
		elif a.dragon:
			if close:
				await anim_inferno_maw(a, d)
			else:
				await anim_skyfall_fangs(a, d)
		elif a.brigand:
			if close:
				await anim_pillage(a, d)
			else:
				await anim_hurl_and_hack(a, d)
		elif a.corsair:
			if close:
				await anim_cutlass_flourish(a, d)
			else:
				await anim_broadside(a, d)
		elif a.viking:
			if close:
				await anim_berserker_fury(a, d)
			else:
				await anim_shield_rush(a, d)
		elif a.wolf:
			if close:
				await anim_wolf_frenzy(a, d)
			else:
				await anim_wolf_lunge(a, d)
		elif a.bear:
			if close:
				await anim_bear_maul(a, d)
			else:
				await anim_bear_charge(a, d)
		elif a.weapon_type == "holystaff":
			if close:
				await anim_penance(a, d)
			else:
				await anim_blessed_rush(a, d)
		elif a.dancer:
			if close:
				await anim_blade_waltz(a, d)
			else:
				await anim_sword_dance(a, d)
		elif a.weapon_type == "katana":
			if close:
				await anim_swallow_return(a, d)
			else:
				await anim_quickdraw(a, d)
		elif a.weapon_type == "rapier":
			if close:
				await anim_rapier_flourish(a, d)
			else:
				await anim_fleche(a, d)
		elif a.reindeer:
			if close:
				await anim_antler_fury(a, d)
			else:
				await anim_aurora_charge(a, d)
		elif a.elephant:
			if close:
				await anim_elephant_stomp(a, d)
			else:
				await anim_elephant_stampede(a, d)
		elif a.phantom:
			if close:
				await anim_stolen_moment(a, d)
			else:
				await anim_sleight_of_hand(a, d)
		elif a.assassin:
			if close:
				await anim_death_mark(a, d)
			else:
				await anim_thousand_cuts(a, d)
		elif a.weapon_type == "dagger":
			if close:
				await anim_dagger_flurry(a, d)
			else:
				await anim_vanish_step(a, d)
		elif a.armored:
			if close:
				await anim_armor_crush(a, d)
			else:
				await anim_armor_charge(a, d)
		elif a.gryphon:
			if close:
				await anim_gryphon_tempest(a, d)
			else:
				await anim_gryphon_stoop(a, d)
		elif a.winged:
			if close:
				await anim_peg_triple(a, d)
			else:
				await anim_peg_dive(a, d)
		elif a.drake:
			if close:
				await anim_drake_maw(a, d)
			else:
				await anim_drake_pounce(a, d)
		elif a.mounted:
			if close:
				await anim_horse_stomp(a, d)
			else:
				await anim_horse_charge(a, d)
		elif a.weapon_type == "staff":
			if close:
				await anim_staff_flurry(a, d)
			else:
				await anim_staff_vault(a, d)
		elif a.weapon_type == "spear":
			if close:
				await anim_spear_flurry(a, d)
			else:
				await anim_spear_charge(a, d)
		elif a.weapon_type == "axe":
			if close:
				await anim_axe_whirl(a, d)
			else:
				await anim_axe_slam(a, d)
		elif close:
			await anim_crit_through(a, d)
		else:
			await anim_crit_rush(a, d)
	else:
		await anim_melee(a, d, outcome)
	if dims:
		_tween_dim(0.0, 12)
	while d.shown_hp > d.hp or d.reacting:
		await wait(1)
	d.pending_dmg = 0
	d.shielded = false
	d.parried = false
	d.warded = false
	if d.miracled:
		d.miracled = false
		await _miracle_glow(d, SKILL_COLORS["endure"] if d.endured else Color(1, 0.95, 0.6))
		d.endured = false
	if mods.has("sol") and dealt > 0 and a.hp < a.max_hp:
		await _heal(a, dealt)
	# Leech is passive: every blow that deals damage drinks a quarter of it back
	# (scripted scenes only show it when the plan forces it)
	if a.skills.has("leech") and dealt > 0 and a.hp < a.max_hp and (current == "random" or mods.has("leech")):
		_proc_label(a, "leech")
		await _leech(a, d, maxi(1, dealt / 4))
	# Echo is passive: an aftershock of a quarter of the blow; it can kill
	if a.skills.has("echo") and dealt > 0 and d.hp > 0 and (current == "random" or mods.has("echo")):
		await _echo(a, d, maxi(1, dealt / 4))
	if dealt > 0 and d.hp > 0 and d.skills.has("counter") and (mods.has("counter") or _proc(d, "counter")):
		if await _counter(d, a, dealt):
			return true
	if d.hp <= 0:
		await die(d)
		return true
	await wait(6)
	return false


## Echo: a pale ring and a second, smaller impact on the defender.
func _echo(a: Fighter, d: Fighter, amount: int) -> void:
	_proc_label(a, "echo")
	await wait(8)
	fx.append({"type": "circle", "p": d.position, "col": SKILL_COLORS["echo"], "life": 1.0, "age": 0.0})
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), rng.randf_range(-26, -6)),
			"v": Vector2(rng.randf_range(-50, 50), rng.randf_range(-50, 20)), "col": SKILL_COLORS["echo"],
			"life": 1.0, "age": 0.0})
	var dealt := mini(amount, d.hp)
	d.hp -= dealt
	d.pending_dmg = dealt
	d.pending_crit = false
	d.flash = 0.8
	flash = 0.2
	shake = 1.5
	await _drain(d)
	await wait(6)


## Counter: the defender throws the blow's damage straight back. Returns true
## if that kills the attacker.
func _counter(d: Fighter, a: Fighter, amount: int) -> bool:
	_proc_label(d, "counter")
	d.glint = 1.0
	var from := d.position + Vector2(0, -16)
	var to := a.position + Vector2(0, -16)
	for i in 16:
		var p := from + Vector2(rng.randf_range(-4, 4), rng.randf_range(-10, 10))
		# sparks keep 90% of their speed per frame, so total travel ~= v / 6
		fx.append({"type": "spark", "p": p, "v": (to - p) * 6.0 + Vector2(0, rng.randf_range(-30, 30)),
			"col": SKILL_COLORS["counter"], "life": 1.0, "age": 0.0})
	await wait(14)
	var dealt := mini(amount, a.hp)
	a.hp -= dealt
	a.pending_dmg = dealt
	a.pending_crit = false
	a.flash = 1.0
	flash = 0.3
	shake = 2.0
	a.set_pose("hurt")
	await _drain(a)
	if a.hp <= 0:
		await die(a)
		return true
	await wait(10)
	a.set_pose("ready")
	await wait(6)
	return false


# ---------------------------------------------------------------- animations

## Turn toward the target if it is behind us (e.g. after a cross cut).
func _face(a: Fighter, d: Fighter) -> void:
	var want := 1 if d.position.x > a.position.x else -1
	if want == a.facing:
		return
	a.set_pose("idle")
	await wait(3)
	a.facing = want
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(5)


## Melee: run up only if out of reach, then pick the strike from the stance
## the attacker is currently holding.
func anim_melee(a: Fighter, d: Fighter, outcome: String) -> void:
	await _close_in(a, d)
	if a.weapon_type == "whip":
		await _whip_lash(a, d, outcome)
	elif a.lizard:
		await _lizard_bite(a, d, outcome)
	elif a.yeti or a.monk:
		await _yeti_strike(a, d, outcome)
	elif a.martial:
		await _martial_strike(a, d, outcome)
	elif a.weapon_type in ["spear", "rapier"] and a.stance != "low":
		await _thrust(a, d, outcome)
	elif a.stance == "low":
		await _upstrike(a, d, outcome)
	else:
		await _downstrike(a, d, outcome)


## Striking distance from a to d: the weapon's reach plus room for d's body
## (a horse takes up more space than a person on foot).
func _reach(a: Fighter, d: Fighter) -> float:
	return a.reach + d.front_pad


func _close_in(a: Fighter, d: Fighter) -> void:
	if absf(d.position.x - a.position.x) <= _reach(a, d) + RUN_SLACK:
		return
	if a.stance == "neutral":
		a.set_pose("ready")
		await wait(6)
	var target_x := d.position.x - a.facing * _reach(a, d)
	var k := 0
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 4.0 if a.armored else 8.0)
		if a.mounted:
			a.set_pose("ready", {"gallop": true})
		elif a.armored:
			# slow, heavy march: a stride, then a thud on every footfall
			a.set_pose("ready", {"stance": 3 if k % 2 == 0 else 9, "crouch": 4 if k % 2 == 0 else 2})
			if k % 2 == 1:
				shake = maxf(shake, 1.5)
		else:
			a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(2)
	a.stance = "neutral"
	a.set_pose("ready")
	await wait(3)


func _downstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	# sword already raised after an upward strike -> very short wind-up
	var windup: int = {"neutral": 8, "dodged": 6, "high": 3}.get(a.stance, 8)
	var axe := a.weapon_type == "axe"
	if axe:
		windup += 4  # axes are slower to lift
	elif a.weapon_type == "dagger":
		windup = maxi(2, windup - 3)  # daggers are quick
	if a.dancer and a.stance != "high":
		await _pirouette(a, 4)
		windup = 3
	if a.weapon_type == "staff" and a.stance != "high":
		# signature double twirl before the overhead strike
		for i in 8:
			a.set_pose("ready", {"sword": -15 + (i + 1) * 90, "arm": 40, "echo": 1})
			await wait(1)
		windup = 4
	a.set_pose("windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	_arc(a, -110, 75 if axe else 70, {"axe": 25, "staff": 24, "dagger": 14, "holystaff": 25, "scythe": 28, "flail": 27}.get(a.weapon_type, 20), Color.WHITE)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Spear: a lunging thrust takes the place of the downward strike. It leaves
## the spear low, so the next attack from there is the rising sweep.
func _thrust(a: Fighter, d: Fighter, outcome: String) -> void:
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("thrust_wind")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("thrust")
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x += a.facing * 6.0  # lunge only when the target is past reach
	_streak_fx(a.position + Vector2(a.facing * 26, -17), 30.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Whip: overhead lash, or from a low stance a rising sidearm one; either way
## the whip unfurls over a few frames and the popper cracks at the foe.
func _whip_lash(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 8, "dodged": 6, "high": 4, "low": 5}.get(a.stance, 8)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var pn := "slash_up" if rising else "slash"
	for i in 3:
		a.set_pose(pn, {"lash": 0.45 + 0.18 * i})
		await wait(1)
	a.set_pose(pn, {"lash": 1.0, "crack": true, "echo": 1})
	await wait(1)
	_sparks(_whip_tip(a), a.facing, 4)
	if outcome != "miss":
		impact(a, d, false)
	await wait(2)
	a.set_pose(pn, {"lash": 0.85})
	a.stance = "high" if rising else "low"
	await wait(12)


## Whip or flail at range: the lash (or the chain) pays out right across the
## field to the foe, strikes, and is reeled back in.
func _long_reach(a: Fighter, d: Fighter, outcome: String) -> void:
	var whip := a.weapon_type == "whip"
	var rising := a.stance == "low"
	var key := "lash" if whip else "reach"
	var aim := _aim_pt(a, d)  # where they stand now, even if they then dodge
	a.glint = 0.8
	a.set_pose("lowwind" if rising else "windup")
	await wait(10)
	var pn := "slash_up" if rising else "slash"
	var n := 9
	for i in n:
		var f := float(i + 1) / n
		a.set_pose(pn, {"aim": aim, key: f * f * (3.0 - 2.0 * f), "fling": 1.0})
		if outcome == "miss" and i == n - 4:
			_dodge(d, _away(a, d))
		await wait(1)
	a.set_pose(pn, {"aim": aim, key: 1.0, "fling": 1.0, "crack": true})
	await wait(1)
	var tip := _whip_tip(a)
	_sparks(tip, a.facing, 6 if outcome == "crit" else 4)
	if whip:
		_text_pop("CRACK!", tip + Vector2(-12, -26), Color(1, 0.6, 0.8))
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(4)
	for i in 7:
		a.set_pose(pn, {"aim": aim, key: 1.0 - float(i + 1) / 7.0 * 0.9, "fling": 1.0})
		await wait(1)
	a.set_pose("ready")
	a.stance = "high" if rising else "low"
	await wait(8)


## A point at chest height on d, in a's figure space.
func _aim_pt(a: Fighter, d: Fighter) -> Vector2:
	var dy := -30.0 if d.mounted else (-22.0 if d.dragon or d.bear else -18.0)
	return Vector2((d.position.x - a.position.x) * a.facing, d.position.y + dy - a.position.y) / Fighter.S


## Lizardfolk: rear back with the jaws open, then a darting bite that snaps
## shut on the foe (or, from low, a rising snap at the throat).
func _lizard_bite(a: Fighter, d: Fighter, outcome: String) -> void:
	var rising := a.stance == "low"
	var windup: int = {"neutral": 7, "dodged": 5, "high": 3}.get(a.stance, 7)
	a.set_pose("lowwind" if rising else "windup")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	var pn := "slash_up" if rising else "slash"
	a.set_pose(pn)
	await wait(2)
	a.set_pose(pn, {"jaw": 0.0})
	if outcome != "miss":
		_bite_fx(d)
		impact(a, d, false)
	a.stance = "high" if rising else "low"
	await wait(14)


## Martial artist: from guard, a jab and a hard cross; from a low stance
## (after the punches) a high kick.
func _martial_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.stance == "low":
		a.set_pose("lowwind")
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(5)
		a.set_pose("slash_up", {"echo": 1})
		_arc(a, 70, -70, 20, Color.WHITE)
		if outcome != "miss":
			impact(a, d, false)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 6, "dodged": 5, "high": 3}.get(a.stance, 6)
	a.set_pose("windup", {"arm": 120})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("slash")
	if outcome != "miss":
		d.flash = 0.4
	await wait(3)
	a.set_pose("windup")
	await wait(2)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(a.facing * 16, -20), 14.0)
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "low"
	await wait(14)


## Martial artist at range: draws in breath, then a two-palm thrust that sends
## a ball of ki streaking across the field.
func _ki_blast(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	var big := outcome == "crit"
	a.set_pose("windup", {"crouch": 6})
	var c := a.position + Vector2(-dir * 4, -18)
	for i in 14:
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": c + Vector2.from_angle(ang) * 14.0, "v": -Vector2.from_angle(ang) * 60.0,
			"col": Color(0.6, 0.9, 1.0), "life": 0.5, "age": 0.0})
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	var p0 := a.position + Vector2(dir * 14, -19)
	var p1 := d.position + Vector2(-dir * 4, -20)
	var dur := absf(p1.x - p0.x) / 260.0
	fx.append({"type": "orb", "a": p0, "b": (p0 + p1) * 0.5, "c": p1, "dur": dur, "big": true,
		"col": Color(0.55, 0.85, 1.0), "life": 1.0, "age": 0.0})
	if outcome == "miss":
		await wait(int(dur * 60.0 * 0.6))
		_dodge(d, _away(a, d))
		await wait(int(dur * 60.0 * 0.4) + 4)
	else:
		await wait(int(dur * 60.0))
		fx.append({"type": "kiring", "p": p1, "r": 4.0, "life": 1.0, "age": 0.0})
		impact(a, d, big)
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## A foe too big to be spun or tossed around like a person.
func _hefty(d: Fighter) -> bool:
	return d.mounted or d.bear or d.wolf or d.dragon or d.elephant or d.armored


## Green venom droplets spattering from a bite.
func _venom(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(20, 110)), "col": Color(0.5, 1.0, 0.3),
			"life": 1.0, "age": 0.0})


## Where the whip's popper is on screen (from the last drawn frame).
func _whip_tip(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S


## A point on d in a's figure space, for a whip wrapped round them.
func _wrap_pt(a: Fighter, d: Fighter) -> Vector2:
	var dy := -32.0 if d.mounted else (-22.0 if d.dragon or d.bear else -15.0)
	return Vector2((d.position.x - a.position.x) * a.facing, d.position.y + dy - a.position.y) / Fighter.S


## Rose petals drifting down slowly (confetti physics, crimson and pink).
func _rose_petals(p: Vector2, n: int) -> void:
	var cols := [Color("#d0183a"), Color("#a01030"), Color("#f06080"), Color("#ffd0e0")]
	for i in n:
		fx.append({"type": "confetti", "p": p + Vector2(rng.randf_range(-8, 8), rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(40, 120)), "col": cols[i % cols.size()],
			"spin": rng.randf_range(5, 11), "life": 1.0, "age": 0.0})


## Night falls over the field: the stage darkens and a crescent moon rises.
func _nightfall() -> Dictionary:
	var moon := {"type": "moon", "p": Vector2(W * 0.5, 50), "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(moon)
	for i in 14:
		dim = lerpf(dim, 0.85, 0.25)
		moon["a"] = float(i + 1) / 14.0
		moon["p"].y = 58.0 - 8.0 * moon["a"]
		await wait(1)
	return moon


func _nightlift(moon: Dictionary) -> void:
	for i in 14:
		moon["a"] = 1.0 - float(i + 1) / 14.0
		await wait(1)
	moon["life"] = 0.0
	await _tween_dim(0.0, 12)


func _streak_fx(p: Vector2, length: float) -> void:
	fx.append({"type": "streak", "p": p, "len": length, "life": 1.0, "age": 0.0})


func _upstrike(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("lowwind")
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(7 if a.weapon_type == "axe" else 4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, {"axe": 24, "spear": 27, "staff": 24, "dagger": 14, "holystaff": 25, "scythe": 28, "flail": 27}.get(a.weapon_type, 19), Color(0.9, 0.95, 1.0))
	if outcome != "miss":
		impact(a, d, false)
	a.stance = "high"
	await wait(14)


func _crit_charge(a: Fighter) -> void:
	a.set_pose("crit_ready")
	await wait(8)
	a.glint = 1.0
	for i in 2:
		flash = 0.8
		await wait(7)
	_pillars(a)
	await _tween_dim(0.6, 10)
	await wait(14)


func anim_crit_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(4)
	a.trail = true
	a.set_pose("crit_dash")
	var target_x := d.position.x - dir * (_reach(a, d) - 2.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		await wait(1)
	# flurry of alternating slashes
	for k in 3:
		a.set_pose("windup" if k % 2 == 0 else "lowwind")
		await wait(2)
		if k % 2 == 0:
			a.set_pose("slash")
			_arc(a, -110, 70, 20, Color.WHITE)
		else:
			a.set_pose("slash_up")
			_arc(a, 80, -90, 19, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	# leap, spin, plunge
	a.set_pose("jump", {"echo": 2})
	for i in 8:
		a.position.y -= 5.0
		await wait(1)
	for i in 10:
		a.set_pose("jump", {"echo": 2, "rot": (i + 1) * 36})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	await wait(4)
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 10.0)
		await wait(1)
	a.set_pose("slash", {"echo": 1})
	_arc(a, -120, 85, 24, Color(1, 1, 0.9))
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.set_pose("slash")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Close-range critical (cross cut): dash THROUGH the target and the cut lands
## late. The attacker stays on the far side; whoever attacks next turns around.
func anim_crit_through(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(6)
	await _dash_streak(a, clampf(d.position.x + dir * 44.0, 20.0, W - 20.0))
	a.set_pose("flick")
	await wait(26)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	a.stance = "low"
	await wait(20)
	await _tween_dim(0.0, 12)


func _dash_streak(a: Fighter, end_x: float) -> void:
	a.set_pose("through")
	a.trail = true
	var start_x := a.position.x
	var n := 5
	for i in n:
		var x := lerpf(start_x, end_x, float(i + 1) / n)
		fx.append({"type": "streak", "p": Vector2((a.position.x + x) * 0.5, GROUND - 17), "len": absf(x - a.position.x) * 0.8, "life": 1.0, "age": 0.0})
		a.position.x = x
		await wait(1)
	a.trail = false
	await wait(4)


## Ranged: no run-up. Swing direction also follows the current stance.
func anim_ranged(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.weapon_type == "axe":
		await _hand_axe(a, d, outcome)
		return
	if a.weapon_type == "spear":
		await _javelin(a, d, outcome)
		return
	if a.weapon_type == "bow":
		await _shoot(a, d, outcome)
		return
	if a.weapon_type == "dagger":
		await _throw_knives(a, d, outcome)
		return
	if a.janissary or a.musketeer or a.bayonet:
		await _musket_shot(a, d, outcome)
		return
	if a.weapon_type in ["whip", "flail"]:
		await _long_reach(a, d, outcome)
		return
	if a.yeti:
		await _snowball_throw(a, d, outcome)
		return
	if a.martial:
		await _ki_blast(a, d, outcome)
		return
	a.glint = 0.8
	if a.stance == "low":
		a.set_pose("lowwind")
		await wait(10)
		a.set_pose("slash_up")
		_arc(a, 80, -90, 19, Color(1, 0.95, 0.6))
		a.stance = "high"
	else:
		a.set_pose("windup")
		await wait(14)
		a.set_pose("slash")
		_arc(a, -110, 70, 20, Color(1, 0.95, 0.6))
		a.stance = "low"
	var w := {"type": "wave", "p": a.position + Vector2(a.facing * 16, -18), "v": Vector2(a.facing * 180.0, 0), "facing": a.facing, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 44.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(10)


## Throwing knives: a quick flick sends a fan of knives (five on a crit).
func _throw_knives(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup")
	a.glint = 0.6
	await wait(8)
	a.set_pose("slash")
	a.stance = "low"
	var n := 5 if outcome == "crit" else 3
	var knives: Array = []
	for i in n:
		var w := {"type": "card" if a.phantom else "knife", "p": a.position + Vector2(a.facing * 12, -22 + (i - (n - 1) * 0.5) * 3.0),
			"v": Vector2(a.facing * 230.0, (i - (n - 1) * 0.5) * 6.0), "pal": a.pal, "life": 1.0, "age": 0.0}
		fx.append(w)
		knives.append(w)
		await wait(2)
	var lead: Dictionary = knives[0]
	var target := d.position.x
	var dodged := false
	while (target - lead["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - lead["p"].x) < 44.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		for w in knives:
			w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(10)
	a.set_pose("ready")
	a.stance = "neutral"


## Fencer far-range critical: the fleche, a sprinting lunge that crosses the
## field in a blink and lands point-first.
func anim_fleche(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"crouch": 6})
	a.glint = 0.8
	await wait(12)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	while absf(tx - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 14.0)
		a.set_pose("thrust", {"lean": 34, "echo": 1})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 18), 20.0)
		await wait(1)
	a.set_pose("thrust", {"lean": 30, "echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 56.0)
	impact(a, d, true)
	a.glint = 1.6
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fencer close-range critical: a salute, a circular flourish of the blade,
## then a single precise thrust.
func anim_rapier_flourish(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# salute: blade upright before the face
	a.set_pose("ready", {"lean": -2, "arm": -50, "sword": -90, "stance": 6})
	a.glint = 1.0
	await wait(14)
	a.trail = true
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": -90 + (i + 1) * 30, "echo": 2})
		await wait(1)
	_arc(a, -170, 170, 20, Color(1.0, 0.85, 0.9))
	a.set_pose("thrust_wind")
	await wait(8)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 44.0)
	impact(a, d, true)
	a.glint = 1.6
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Samurai: slide the katana home. From wherever the blade is, it comes to
## the scabbard mouth, then sinks in a step at a time (`step` frames each).
func _sheathe(a: Fighter, step: int) -> void:
	for o in [1.0, 0.75, 0.5, 0.25]:
		a.set_pose("sheathe", {"out": o})
		await wait(step)
	a.set_pose("sheathe", {"out": 0.0})


## Samurai far-range critical: QUICKDRAW. Sheathe, sink into the iai stance
## and hold perfectly still while petals drift by. A glint at the scabbard
## mouth, one white frame, and the samurai is already past the foe with the
## blade out. Nothing happens. They flick the blood off and slowly sheathe,
## and only when the guard clicks home does the cut open.
func anim_quickdraw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _sheathe(a, 2)
	await wait(4)
	a.set_pose("iai")
	await _tween_dim(0.75, 14)
	for i in 3:
		_petals(Vector2(a.position.x + dir * rng.randf_range(12, 60), GROUND - rng.randf_range(28, 48)), 1)
		await wait(10)
	a.glint = 1.0
	await wait(18)
	# the draw: no in-between frames at all
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * 46.0, 20.0, W - 20.0)
	flash = 1.0
	a.position.x = x1
	a.set_pose("iai_cut")
	fx.append({"type": "streak", "p": Vector2((x0 + x1) * 0.5, GROUND - 19), "len": absf(x1 - x0), "life": 1.0, "age": 0.0})
	await wait(42)
	a.set_pose("flick")  # chiburi: shake the blade clean
	await wait(10)
	await _sheathe(a, 6)
	await wait(4)
	a.glint = 0.6
	fx.append({"type": "slice", "p": d.position + Vector2(0, -19), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Samurai close-range critical: SWALLOW RETURN. From the sheathed stance a
## rising draw-cut, and on the very next frames the blade turns back down
## along the same line. Then a slow, calm sheathe.
func anim_swallow_return(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _sheathe(a, 2)
	a.set_pose("iai")
	await _tween_dim(0.6, 10)
	a.glint = 1.0
	await wait(20)
	a.position.x += dir * 4.0
	a.set_pose("slash_up", {"echo": 2, "lean": 10})
	_arc(a, 100, -100, 24, Color(0.85, 0.95, 1.0))
	_light_hit(a, d)
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 80, 25, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(28)
	await _sheathe(a, 5)
	a.glint = 0.5
	await wait(10)
	a.set_pose("idle")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Dancer pirouette: the facing flips every two frames (a turn seen from the
## side), skirt flared and arm raised. Even counts end facing the same way.
func _pirouette(a: Fighter, flips: int) -> void:
	for i in flips:
		a.facing = -a.facing
		a.set_pose("ready", {"arm": -35, "sword": -100, "flare": 4.0, "hair": 5})
		if i % 2 == 0:
			_petals(a.position + Vector2(0, -14), 2)
		await wait(2)


func _petals(p: Vector2, n: int) -> void:
	for i in n:
		var c: Color = [Color("#f080a0"), Color("#ffd0e0"), Color("#40b0a0"), Color("#ffffff")][rng.randi_range(0, 3)]
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-8, 8)),
			"v": Vector2(rng.randf_range(-50, 50), -rng.randf_range(10, 60)), "col": c, "life": 1.0, "age": 0.0})


## Dancer far-range critical: she spins across the field in a stream of
## petals, then leaps into a turning slash.
func anim_sword_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 14.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		a.facing = dir if int(k / 2.0) % 2 == 0 else -dir
		a.set_pose("ready", {"arm": -35, "sword": -100, "flare": 5.0, "hair": 6})
		if k % 2 == 0:
			_petals(a.position + Vector2(0, -14), 2)
		k += 1
		await wait(1)
	a.facing = dir
	var x0 := a.position.x
	var tx2 := d.position.x - dir * (_reach(a, d) - 6.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx2, f)
		a.position.y = GROUND - sin(f * PI) * 28.0
		if f < 0.65:
			a.set_pose("jump", {"rot": 360.0 * f / 0.65, "flare": 5.0, "echo": 1})
		else:
			a.set_pose("windup", {"flare": 4.0, "echo": 1})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2, "flare": 3.0})
	_arc(a, -120, 75, 22, Color(1.0, 0.8, 0.9))
	impact(a, d, true)
	_petals(d.position + Vector2(0, -18), 16)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dancer close-range critical: three beats, each a full turn into a cut;
## the last one lands heavy.
func anim_blade_waltz(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	for beat in 3:
		await _pirouette(a, 4)
		if beat % 2 == 0:
			a.set_pose("slash", {"echo": 2, "flare": 3.0})
			_arc(a, -120, 70, 20, Color(1.0, 0.8, 0.9))
		else:
			a.set_pose("slash_up", {"echo": 2, "flare": 3.0})
			_arc(a, 80, -90, 20, Color(0.8, 1.0, 0.95))
		_petals(d.position + Vector2(0, -18), 6)
		if beat < 2:
			_light_hit(a, d)
			await wait(6)
		else:
			impact(a, d, true)
	_petals(d.position + Vector2(0, -18), 14)
	await wait(22)
	a.trail = false
	a.stance = "high"
	await _tween_dim(0.0, 12)


func _holy_sparks(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-5, 5), rng.randf_range(-5, 5)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(1, 0.95, 0.6) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})


## Priest far-range critical: the staff head kindles, he charges, and an
## overhead smite cracks the ground in a fan of rays.
func anim_blessed_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low", {"arm": -60, "sword": -90})  # a brief prayer, staff upright
	a.glint = 1.5
	_holy_sparks(a.position + Vector2(dir * 6, -40), 10)
	await wait(14)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 2 == 0 else "run2", {"arm": -40, "sword": -110})
		a.glint = 1.0
		k += 1
		await wait(2)
	a.set_pose("windup", {"echo": 1})
	await wait(8)
	a.set_pose("slash", {"echo": 2, "crouch": 7})
	_arc(a, -120, 80, 27, Color(1, 0.95, 0.7))
	impact(a, d, true)
	shake = 8.0
	for i in 5:
		fx.append({"type": "pillar", "x": d.position.x + (i - 2) * 9.0, "life": 1.0, "age": 0.0})
	_dust(d.position + Vector2(-dir * 6, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Priest close-range critical: butt jab, rising swing, then an overhead
## smite that leaves a blazing cross on the foe.
func anim_penance(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust", {"echo": 1})
	_light_hit(a, d)
	await wait(7)
	a.set_pose("lowwind")
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 25, Color(1, 0.95, 0.7))
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.5
	await wait(10)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -120, 80, 27, Color(1, 0.95, 0.7))
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Puff of smoke for the rogue's vanish.
func _smoke(p: Vector2) -> void:
	for i in 40:
		var g := rng.randf_range(0.65, 0.9)
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-7, 7), -rng.randf_range(0, 24)),
			"v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(10, 60)), "col": Color(g, g * 0.95, g * 1.1),
			"life": 1.0, "age": 0.0})


## Rogue far-range critical: vanish in a puff of smoke, reappear behind the
## foe and stab them in the back. The rogue stays there, facing the foe's
## back; the foe turns around when their turn comes.
func anim_vanish_step(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	_smoke(a.position)
	a.alpha = 0.0
	shake = 1.0
	await wait(22)
	a.position.x = clampf(d.position.x + dir * (a.reach + 2.0), 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("windup")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 16, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Rogue close-range critical: a blur of alternating stabs, then a final cut.
func anim_dagger_flurry(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.trail = true
	# darting step into knife range
	var tx := d.position.x - a.facing * _reach(a, d)
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run")
		await wait(1)
	for k in 6:
		if k % 2 == 0:
			a.set_pose("thrust", {"echo": 1})
		else:
			a.set_pose("slash_up", {"echo": 1})
		_light_hit(a, d)
		await wait(3)
		a.set_pose("ready")
		await wait(2)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 16, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Hand axe: throw a spinning axe that flies to the target and comes back.
func _hand_axe(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("windup")
	a.glint = 0.6
	await wait(12)
	a.set_pose("slash", {"noweapon": true})
	a.stance = "low"
	var w := {"type": "handaxe", "p": a.position + Vector2(a.facing * 12, -22), "v": Vector2(a.facing * 170.0, 0),
		"spin": float(a.facing), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 44.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	w["v"] = -w["v"]
	while (w["p"].x - a.position.x) * a.facing > 10.0:
		await wait(1)
	w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(10)


## Bow: draw, release, arrow flies. A crit is a long charged draw that looses
## a glowing arrow with a streaking trail.
func _shoot(a: Fighter, d: Fighter, outcome: String) -> void:
	if a.witchhunter and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_holy_water(a, d)
		else:
			await anim_silver_bolt(a, d)
		return
	if a.birdmount and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_feather_veil(a, d)
		else:
			await anim_skyfall_volley(a, d)
		return
	if a.miko and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_purification(a, d)
		else:
			await anim_sacred_arrow(a, d)
		return
	if a.wolfmount and outcome == "crit":
		if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
			await anim_fang_and_arrow(a, d)
		else:
			await anim_howling_hunt(a, d)
		return
	if a.cowboy:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_ricochet(a, d)
			else:
				await anim_rope_and_ride(a, d)
		else:
			await _cow_shot(a, d, outcome)
		return
	if a.gunslinger:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_high_noon(a, d)
			else:
				await anim_fan_the_hammer(a, d)
		else:
			await _gun_shot(a, d, outcome)
		return
	if a.artificer:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_lightning_tether(a, d)
			else:
				await anim_clockwork_barrage(a, d)
		else:
			# the repeater reloads itself: a hiss of steam and a clack
			await _crossbow_shot(a, d, outcome, true)
			_steam(a)
			a.set_pose("ready", {"spanned": true, "loaded": true})
			await wait(8)
		return
	if a.crossbow:
		if outcome == "crit":
			if current == "counter" or (current != "crit" and rng.randi_range(0, 1) == 1):
				await anim_fire_quarrel(a, d)
			else:
				await anim_pavise_shot(a, d)
		else:
			await _crossbow_shot(a, d, outcome)
		return
	var crit := outcome == "crit"
	var siege := crit and a.armored
	if crit and a.mounted:
		await _riding_volley(a, d, outcome)
		return
	if siege:
		# armored archer: plants the feet with two heavy stomps first
		for i in 2:
			a.set_pose("ready")
			await wait(8)
			a.set_pose("aim", {"draw": 0.0})
			shake = maxf(shake, 2.5)
			_dust(a.position)
			await wait(10)
	a.set_pose("aim", {"draw": 0.35})
	await wait(6)
	a.set_pose("aim")
	if crit:
		a.glint = 1.0
	await wait(40 if siege else (22 if crit else 10))
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	var w := {"type": "arrow", "p": a.position + Vector2(a.facing * 18, -54.0 if a.birdmount else (-40.0 if a.wolfmount else -19.0)), "v": Vector2(a.facing * (420.0 if siege else (360.0 if crit else 280.0)), 0),
		"facing": float(a.facing), "power": crit, "siege": siege, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	if siege:
		# the release kicks like a ballista: recoil, a shockwave and a jolt
		shake = maxf(shake, 3.0)
		flash = maxf(flash, 0.4)
		fx.append({"type": "wave", "p": a.position + Vector2(a.facing * 16, -19), "v": Vector2(a.facing * 120.0, 0), "facing": a.facing, "life": 1.0, "age": 0.0})
		create_tween().tween_property(a, "position:x", a.position.x - a.facing * 6.0, 0.15)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 6.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 60.0:
			_dodge(d, _away(a, d))
			dodged = true
		if crit:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, crit)
		if siege and not d.shielded:
			_knock(d, a.facing, 14.0)
	await wait(12)
	a.set_pose("ready")
	await wait(6)


const SPELL_COLORS := {"fire": Color(1, 0.55, 0.2), "thunder": Color(1, 1, 0.5), "wind": Color(0.5, 1, 0.6),
	"hex": Color(0.8, 0.4, 1.0), "starlight": Color(1.0, 0.6, 0.85), "song": Color(0.6, 0.9, 1.0),
	"abyss": Color(0.3, 0.9, 0.7), "occult": Color(0.7, 0.35, 1.0), "gaze": Color(1.0, 0.75, 0.2)}


## Armored mage critical: two heavy stomps to anchor the plate, then the tome
## opens over a sigil and pillars of light burst from the ground in a line,
## marching out to the foe and erupting around them.
func _rampart_pillars(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.weapon = "RAMPART TOME"
	for i in 2:
		a.set_pose("idle")
		await wait(8)
		a.set_pose("ready", {"crouch": 5})
		shake = maxf(shake, 2.5)
		_dust(a.position)
		await wait(10)
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": Color(0.85, 0.75, 1.0), "life": 1.0, "age": 0.0})
	a.glint = 1.0
	await wait(24)
	a.set_pose("cast_up")
	flash = 0.3
	var x0 := a.position.x + dir * 22.0
	var n := 5
	for i in n:
		var x := lerpf(x0, d.position.x - dir * 10.0, float(i) / (n - 1))
		fx.append({"type": "pillar", "x": x, "life": 1.0, "age": 0.0})
		_dust(Vector2(x, GROUND))
		shake = maxf(shake, 2.5)
		await wait(4)
	# the last burst rings the foe
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 10.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": Color(0.85, 0.75, 1.0), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	await wait(20)
	a.set_pose("ready")
	await wait(4)


## Mage: casts from wherever they stand (no run-up), cycling through their
## spells. The spell lands on the target's spot, so a dodge steps out of it.
func _cast(a: Fighter, d: Fighter, outcome: String) -> void:
	var crit := outcome == "crit"
	var spell: String = a.spells[a.spell_i % a.spells.size()]
	a.spell_i += 1
	a.weapon = spell.to_upper() + (" WAND" if a.wand else ("" if a.gazer else " TOME"))
	a.set_pose("cast")
	fx.append({"type": "circle", "p": a.position, "col": SPELL_COLORS[spell], "life": 1.0, "age": 0.0})
	a.glint = 0.8
	await wait(26 if crit else 18)
	a.set_pose("cast_up")
	var tp := d.position
	if outcome == "miss":
		_dodge(d, _away(a, d))
	match spell:
		"fire":
			await _spell_fire(tp, crit)
		"thunder":
			await _spell_thunder(tp, crit)
		"wind":
			await _spell_wind(tp, a.facing, crit)
		"hex":
			await _spell_hex(a.position + Vector2(a.facing * 12, -30), tp, crit)
		"starlight":
			await _spell_starlight(a.position + Vector2(a.facing * 14, -32), tp, crit)
		"song":
			await _spell_song(a, tp, crit)
		"abyss":
			await _spell_abyss(tp, crit)
		"occult":
			await _spell_occult(tp, crit)
		"gaze":
			await _spell_gaze(a, tp, crit)
	if outcome != "miss":
		impact(a, d, crit)
	await wait(16)
	a.set_pose("ready")
	await wait(4)


func _spell_fire(p: Vector2, big: bool) -> void:
	for i in (14 if big else 9):
		for k in (6 if big else 4):
			fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-9, 9), rng.randf_range(-4, 2)),
				"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 110)),
				"r": rng.randf_range(2.0, 4.5) * (1.4 if big else 1.0), "life": 1.0, "age": 0.0})
		await wait(1)


func _spell_thunder(p: Vector2, big: bool) -> void:
	for k in (3 if big else 2):
		var pts := PackedVector2Array()
		var x := p.x + rng.randf_range(-6, 6)
		var y := -10.0
		while y < p.y - 14.0:
			pts.append(Vector2(x, y))
			y += rng.randf_range(10, 18)
			x += rng.randf_range(-7, 7)
		pts.append(Vector2(p.x, p.y - 12.0))
		fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})
		flash = 0.6
		shake = 2.0
		await wait(5)


## Hex: orbs of dark light leave the wand, arc high and converge on the
## target, then burst.
func _spell_hex(from: Vector2, p: Vector2, big: bool) -> void:
	var n := 5 if big else 3
	var to := p + Vector2(0, -18)
	for i in n:
		var mid := (from + to) * 0.5 + Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 55))
		fx.append({"type": "orb", "a": from, "b": mid, "c": to, "dur": 0.38, "big": big, "life": 1.0, "age": 0.0})
		await wait(4)
	await wait(18)
	for i in (26 if big else 16):
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(0.85, 0.5, 1.0), "life": 1.0, "age": 0.0})
	flash = 0.4 if big else 0.2


func _spell_wind(p: Vector2, fc: int, big: bool) -> void:
	for k in (5 if big else 3):
		var c := p + Vector2(rng.randf_range(-6, 6), -18 + rng.randf_range(-8, 8))
		var a0 := rng.randf_range(-180, 180)
		fx.append({"type": "arc", "c": c, "facing": fc, "from": a0, "to": a0 + 200.0,
			"r": rng.randf_range(12, 18), "col": Color(0.6, 1, 0.65), "life": 1.0, "age": 0.0})
		for i in 4:
			fx.append({"type": "spark", "p": c, "v": Vector2.from_angle(rng.randf() * TAU) * 70.0,
				"col": Color(0.7, 1, 0.7), "life": 0.8, "age": 0.0})
		await wait(3)


## Javelin: thrown straight; it does not come back (a spare is drawn after).
func _javelin(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("thrust_wind")
	a.glint = 0.6
	await wait(12)
	a.set_pose("thrust", {"noweapon": true})
	a.stance = "low"
	var w := {"type": "javelin", "p": a.position + Vector2(a.facing * 14, -20), "v": Vector2(a.facing * 230.0, 0),
		"facing": float(a.facing), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var target := d.position.x
	var dodged := false
	while (target - w["p"].x) * a.facing > 8.0:
		if outcome == "miss" and not dodged and absf(target - w["p"].x) < 50.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, outcome == "crit")
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(6)


func _cls(f: Fighter) -> String:
	if f.kobold:
		return "kobold"
	if f.lord:
		return "lord"
	if f.pharaoh:
		return "pharaoh"
	if f.gazer:
		return "gazer"
	if f.landsknecht:
		return "landsknecht"
	if f.cowboy:
		return "cowboy"
	if f.adventurer:
		return "adventurer"
	if f.plaguedoc:
		return "plaguedoc"
	if f.witchhunter:
		return "witchhunter"
	if f.ringmaster:
		return "ringmaster"
	if f.yeti:
		return "yeti"
	if f.occultist:
		return "occultist"
	if f.monk:
		return "monk"
	if f.deepcaller:
		return "deepcaller"
	if f.kunoichi:
		return "kunoichi"
	if f.sohei:
		return "sohei"
	if f.mistress:
		return "mistress"
	if f.gnome:
		return "gnome"
	if f.zulu:
		return "zulu"
	if f.birdmount and f.weapon_type == "bow":
		return "birdarcher"
	if f.magigirl:
		return "magigirl"
	if f.bard:
		return "bard"
	if f.inquisitor:
		return "inquisitor"
	if f.artificer:
		return "artificer"
	if f.merchant:
		return "merchant"
	if f.miko:
		return "miko"
	if f.elder:
		return "elder"
	if f.wolfmount:
		return "wolfrider"
	if f.elephant:
		return "elephant"
	if f.reindeer:
		return "reindeer"
	if f.weapon_type == "flail":
		return "flail"
	if f.fish:
		return "fishrider"
	if f.ninja:
		return "ninja"
	if f.minotaur:
		return "minotaur"
	if f.jester:
		return "jester"
	if f.pirate:
		return "pirate"
	if f.mounted and f.weapon_type == "tome":
		return "horsemage"
	if f.dragoon:
		return "dragoon"
	if f.valkyrie:
		return "valkyrie"
	if f.janissary:
		return "janissary"
	if f.musketeer:
		return "musketeer"
	if f.nightlady:
		return "nightlady"
	if f.lizard:
		return "lizard"
	if f.crossbow:
		return "crossbow"
	if f.martial:
		return "martial"
	if f.gunslinger:
		return "gunslinger"
	if f.bayonet:
		return "bayonet"
	if f.goblin:
		return "goblin"
	if f.birdmount:
		return "birdrider"
	if f.bearmount:
		return "bearrider"
	if f.shamshir:
		return "camelsword"
	if f.phantom:
		return "phantom"
	if f.assassin:
		return "assassin"
	if f.bear:
		return "bear"
	if f.wolf:
		return "wolf"
	if f.dragon:
		return "dragon"
	if f.werewolf:
		return "werewolf"
	if f.viking:
		return "viking"
	if f.brigand:
		return "brigand"
	if f.corsair:
		return "corsair"
	if f.reaper:
		return "reaper"
	if f.psychic:
		return "psychic"
	if f.gladiator:
		return "gladiator"
	if f.armored and f.weapon_type == "axe":
		return "armoraxe"
	if f.armored and f.weapon_type == "tome":
		return "armormage"
	if f.armored and f.weapon_type == "staff":
		return "armorstaff"
	if f.armored and f.weapon_type == "sword":
		return "armorsword"
	if f.armored and f.weapon_type == "bow":
		return "armorbow"
	if f.dancer:
		return "dancer"
	if f.broom:
		return "witch"
	if f.armored:
		return "armor"
	if f.gryphon:
		return "gryphon"
	if f.winged:
		return "pegasus"
	if f.camel:
		return "camel"
	if f.drake:
		return "drake"
	if f.mounted:
		return "horse" if f.weapon_type == "spear" else "horse" + f.weapon_type
	return f.weapon_type


## Armor far-range critical: an unstoppable march that speeds up step by
## step, a shield bash, then a heavy lance thrust.
func anim_armor_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 4.0)
	var step := 5.0
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, step)
		a.set_pose("ready", {"stance": 3 if k % 2 == 0 else 9, "crouch": 5 if k % 2 == 0 else 2, "lean": 18})
		shake = maxf(shake, 2.0 + step * 0.2)
		_dust(a.position + Vector2(-dir * 4, 0))
		step = minf(step + 1.5, 12.0)
		k += 1
		await wait(4)
	# shield bash
	a.set_pose("ready", {"lean": 26, "ox": 5})
	_light_hit(a, d)
	shake = 4.0
	await wait(8)
	if a.weapon_type == "axe":
		# fortress cleave: the axe comes down over the shield
		a.set_pose("windup", {"echo": 1})
		await wait(9)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -120, 75, 28, Color(1, 0.9, 0.8))
		impact(a, d, true)
		shake = 9.0
		_dust(d.position + Vector2(-dir * 6, 0))
	elif a.weapon_type == "staff":
		# iron tempest: the staff whirls three times off the bash, then a
		# two-handed overhead smash that shakes the ground
		for w in 3:
			for j in 4:
				a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2, "lean": 20})
				await wait(1)
			_arc(a, -170, 170, 20, Color.WHITE)
			_light_hit(a, d)
		a.set_pose("windup", {"echo": 1})
		await wait(7)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -115, 75, 26, Color(1, 0.95, 0.8))
		impact(a, d, true)
		shake = 9.0
		_dust(d.position + Vector2(-dir * 6, 0))
	elif a.weapon_type == "sword":
		# ironclad rush: a rising cut off the bash, then the heavy downstroke
		a.set_pose("lowwind")
		await wait(4)
		a.set_pose("slash_up", {"echo": 2})
		_arc(a, 75, -85, 24, Color.WHITE)
		_light_hit(a, d)
		await wait(6)
		a.set_pose("windup", {"echo": 1})
		await wait(7)
		a.set_pose("slash", {"echo": 2, "crouch": 6})
		_arc(a, -115, 75, 26, Color(0.9, 0.95, 1.0))
		impact(a, d, true)
		shake = 8.0
		_dust(d.position + Vector2(-dir * 6, 0))
	else:
		a.set_pose("thrust_wind")
		await wait(6)
		a.set_pose("thrust", {"echo": 2})
		_streak_fx(a.position + Vector2(dir * 30, -20), 50.0)
		impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Armor close-range critical: the lance is raised overhead and brought down
## with the full weight of the armor, shaking the ground.
func anim_armor_crush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	if a.weapon_type == "sword":
		await _bastion_strike(a, d)
		return
	if a.weapon_type == "staff":
		await _pole_quake(a, d)
		return
	for i in 3:
		a.set_pose("windup", {"crouch": 2 - i})
		await wait(3)
	a.set_pose("windup", {"crouch": -2, "echo": 1})
	a.glint = 1.0
	await wait(16)
	a.set_pose("slash", {"crouch": 6, "arm": 35, "sword": 28, "echo": 2})
	_arc(a, -110, 80, 30, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 10.0
	_dust(a.position + Vector2(dir * 26, 0))
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Armor staff close critical: the staff is raised high and driven into the
## ground; a tremor runs along the earth and throws the foe up, and the staff
## sweeps up to meet them.
func _pole_quake(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("windup", {"sword": -95, "arm": -95})
	a.glint = 1.0
	await wait(16)
	# plant: the staff tip slams straight down in front
	a.set_pose("ready", {"sword": 95, "arm": 70, "crouch": 6, "lean": 20, "echo": 1})
	shake = 6.0
	flash = 0.4
	_dust(a.position + Vector2(dir * 12, 0))
	await wait(3)
	# the tremor travels to the foe
	var x0 := a.position.x + dir * 12.0
	var steps := 5
	for i in steps:
		var x := lerpf(x0, d.position.x + dir * 24.0, float(i + 1) / steps)  # rolls on past the foe
		_dust(Vector2(x, GROUND))
		shake = maxf(shake, 3.0)
		await wait(2)
	# thrown off their feet, then the rising sweep
	_light_hit(a, d)
	var y0 := d.position.y
	for i in 6:
		d.position.y = y0 - sin(float(i + 1) / 6.0 * PI * 0.5) * 10.0
		await wait(1)
	a.set_pose("lowwind")
	await wait(2)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 75, -90, 26, Color(1, 0.95, 0.8))
	impact(a, d, true)
	for i in 5:
		d.position.y = lerpf(y0 - 10.0, y0, float(i + 1) / 5.0)
		await wait(1)
	d.position.y = y0
	shake = 7.0
	_dust(d.position)
	await wait(22)
	a.trail = false
	a.stance = "high"
	await _tween_dim(0.0, 12)


## Armor sword close critical: brace behind the tower shield, slam it into the
## foe so they stagger back, then one stride and a piercing thrust.
func _bastion_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("ready", {"crouch": 6, "lean": 4, "sword": -70, "arm": -30})
	a.glint = 1.0
	await wait(16)
	a.set_pose("ready", {"lean": 30, "ox": 6, "crouch": 3})
	_light_hit(a, d)
	shake = 5.0
	fx.append({"type": "pavise", "p": a.position + Vector2(dir * 14, -18), "life": 1.0, "age": 0.0})
	await _knock(d, dir, 30.0)
	d.reacting = false
	await wait(4)
	# one heavy stride to close the gap again
	var tx := d.position.x - dir * (_reach(a, d) + 4.0)
	a.set_pose("ready", {"stance": 9, "crouch": 4, "lean": 20})
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 4.0)
		await wait(1)
	shake = 2.0
	_dust(a.position)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 28, -20), 48.0)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pegasus far-range critical: climb high above the field, hang there, then
## dive steeply onto the foe, lance first.
func anim_peg_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 14.0 * f
		a.position.y = GROUND - 50.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("ready", {"gallop": true, "rot": -14.0 * f})
		await wait(1)
	a.set_pose("thrust_wind", {"gallop": true})
	a.glint = 1.0
	await wait(14)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	n = 9
	for i in n:
		var f := float(i + 1) / n
		var px := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("thrust", {"gallop": true, "rot": 26.0, "echo": 2})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -24), 18.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 34, -30), 56.0)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position + Vector2(-dir * 4, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gryphon far critical: climb high, then stoop like a hawk straight through
## the target, cutting on the way past, and pull up on the far side.
func anim_gryphon_stoop(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 12.0 * f
		a.position.y = GROUND - 54.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("windup", {"gallop": true, "rot": -12.0 * f})
		await wait(1)
	a.glint = 1.0
	await wait(12)
	# the stoop: a steep dive that bottoms out at the target and carries on past
	var sx := a.position.x
	var sy := a.position.y
	var ex := clampf(d.position.x + dir * 58.0, 24.0, W - 24.0)
	var cut := false
	n = 12
	for i in n:
		var f := float(i + 1) / n
		var px := a.position
		a.position = Vector2(lerpf(sx, ex, f), lerpf(sy, GROUND - 4.0, sqrt(f)))
		var past := (a.position.x - d.position.x) * dir > -10.0
		a.set_pose("through" if past else "windup", {"gallop": true, "rot": 20.0 * (1.0 - f), "echo": 1})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -24), 20.0)
		if past and not cut:
			cut = true
			_arc(a, -100, 70, 24, Color.WHITE)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready", {"gallop": true})
	await wait(4)
	a.set_pose("flick")
	await wait(20)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gryphon close critical: rise on beating wings, a gust that staggers the foe,
## a rake of the talons, then the rider's heavy downward cut.
func anim_gryphon_tempest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 8:
		a.position.y = GROUND - 2.0 * (i + 1)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	# the wingbeat gust
	for k in 3:
		for j in 3:
			_streak_fx(a.position + Vector2(dir * (26 + k * 8), -10 - j * 10), 26.0)
		await wait(3)
	_light_hit(a, d)
	_knock(d, dir, 6.0)
	await wait(4)
	# talons rake
	a.set_pose("ready", {"gallop": true, "rot": 14.0})
	for r in [15.0, 18.0, 21.0]:
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 18, -8), "facing": dir, "from": -70.0, "to": 60.0,
			"r": r, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("windup", {"gallop": true})
	await wait(6)
	a.set_pose("slash", {"gallop": true, "echo": 2})
	_arc(a, -110, 75, 26, Color.WHITE)
	impact(a, d, true)
	await wait(10)
	for i in 8:
		a.position.y = minf(GROUND, a.position.y + 2.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(8)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pegasus close-range critical: rise on a wingbeat, then three lightning
## thrusts, the last one heavy.
func anim_peg_triple(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 6:
		a.position.y = GROUND - 2.0 * (i + 1)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	await wait(4)
	for k in 3:
		a.set_pose("thrust_wind", {"gallop": true})
		await wait(4 if k < 2 else 7)
		a.set_pose("thrust", {"gallop": true, "echo": 2})
		_streak_fx(a.position + Vector2(dir * 34, -30 + (k - 1) * 4), 44.0)
		if k < 2:
			_light_hit(a, d)
			await wait(5)
		else:
			impact(a, d, true)
	await wait(10)
	a.set_pose("thrust")
	for i in 6:
		a.position.y = minf(GROUND, a.position.y + 2.0)
		await wait(1)
	a.position.y = GROUND
	await wait(6)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Rear the horse up over a few frames and hold it.
func _rear(a: Fighter, frames_up: int, hold: int) -> void:
	for i in frames_up:
		a.set_pose("ready", {"rear": -38.0 * (i + 1) / frames_up})
		await wait(1)
	shake = 1.5
	await wait(hold)


## Cavalry far-range critical: the horse rears, then a full gallop into a
## heavy lance thrust.
func anim_horse_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	await _rear(a, 8, 10)
	for i in 5:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	a.trail = true
	if a.weapon_type == "sword":
		await _ride_through(a, d)
		return
	# a lance drives in deep; shorter weapons pull up at their own reach
	var target_x := d.position.x - dir * (_reach(a, d) - (8.0 if a.weapon_type == "spear" else 0.0))
	var spin := 0
	while absf(target_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 11.0)
		if a.weapon_type == "axe":
			a.set_pose("windup", {"gallop": true})  # axe held high all the way in
		elif a.weapon_type == "staff":
			a.set_pose("ready", {"gallop": true, "sword": spin * 90 + 45, "arm": 30, "echo": 2})  # twirling
			spin += 1
		else:
			a.set_pose("charge", {"gallop": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 16.0)
		if a.camel and spin % 2 == 0:
			_dust(a.position - Vector2(dir * 10, 0))  # a sandstorm kicked up behind
		await wait(1)
	await _horse_finish(a, d, 1)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Toss the target up off the ground and let them crash back down.
func _toss_up(d: Fighter, height: float, frames: int) -> void:
	var y0 := GROUND
	for i in frames:
		var k := float(i + 1) / frames
		d.position.y = y0 - sin(k * PI) * height
		await wait(1)
	d.position.y = y0
	shake = maxf(shake, 5.0)
	_dust(d.position)


## Elephant far critical: a trumpeting rear, then a thundering charge that
## ends in a goring thrust and a toss of the tusks that flings the foe up.
func anim_elephant_stampede(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	shake = 4.0
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 40, -60), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 10, 0))
			shake = maxf(shake, 3.0)
		k += 1
		await wait(1)
	a.set_pose("thrust_wind")
	await wait(5)
	a.set_pose("thrust")
	_streak_fx(a.position + Vector2(dir * 40, -26), 40.0)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up")
	impact(a, d, true)
	await _toss_up(d, 30.0, 14)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Elephant close critical: rear up high and bring the forefeet down like a
## landslide; the ground bucks, the foe is thrown, and the tusks drive in.
func anim_elephant_stomp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 10:
		a.set_pose("ready", {"rear": -30.0 * (i + 1) / 10.0, "trunk": 1.0, "toss": 0.6})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 38, -62), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(14)
	for i in 4:
		a.set_pose("ready", {"rear": -30.0 + (i + 1) * 7.5, "gore": 0.5})
		await wait(1)
	shake = 10.0
	flash = 0.5
	for x in [-24.0, -8.0, 8.0, 24.0, 40.0]:
		_dust(a.position + Vector2(dir * x, 0))
	_toss_up(d, 12.0, 8)
	await wait(10)
	a.set_pose("thrust_wind")
	await wait(4)
	a.set_pose("thrust")
	_streak_fx(a.position + Vector2(dir * 40, -26), 40.0)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Phantom thief far critical: a sweep of the cape and the thief is gone; a
## rain of calling cards falls on the foe, the last ones blazing, and the
## thief reappears behind them with a bow.
func anim_sleight_of_hand(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(4)
	_smoke(a.position)
	_cards_burst(a.position + Vector2(0, -20), 8)
	a.alpha = 0.0
	await wait(16)
	# the card rain
	for i in 18:
		fx.append({"type": "card", "p": Vector2(d.position.x + rng.randf_range(-16, 16), -10.0),
			"v": Vector2(rng.randf_range(-15, 15), rng.randf_range(260, 320)), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		await wait(2)
	await wait(8)
	a.position.x = clampf(d.position.x + dir * 34.0, 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("slash", {"echo": 2})
	a.alpha = 1.0
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	_cards_burst(d.position + Vector2(0, -20), 10)
	impact(a, d, true)
	await wait(16)
	a.set_pose("idle", {"lean": 24})  # a showman's bow
	await wait(14)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Phantom thief close critical: the cape flares, and the thief blinks from one
## side of the foe to the other, cutting each time, then lands where they
## started as if nothing happened.
func anim_stolen_moment(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		var side := -dir if k % 2 == 0 else dir
		_smoke(a.position)
		a.alpha = 0.0
		await wait(3)
		a.position.x = clampf(d.position.x - side * 26.0, 20.0, W - 20.0)
		a.facing = side
		a.alpha = 1.0
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 1})
		_arc(a, -100 if k % 2 == 0 else 80, 70 if k % 2 == 0 else -90, 18, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	_smoke(a.position)
	a.alpha = 0.0
	await wait(6)
	a.position.x = home
	a.facing = dir
	a.alpha = 1.0
	a.set_pose("flick")
	await wait(18)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	_cards_burst(d.position + Vector2(0, -20), 10)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## SILENCER: time seems to stop. The field darkens, the assassin melts away,
## reappears behind the target and is already past them; one thin line of
## light, a silent beat, and the target falls.
func anim_silencer(a: Fighter, d: Fighter) -> void:
	await _tween_dim(0.9, 16)
	a.glint = 1.0
	await wait(10)
	for i in 6:
		a.alpha = 1.0 - float(i + 1) / 6.0
		await wait(1)
	await wait(10)
	var away := _away(a, d)
	a.position.x = clampf(d.position.x + away * 28.0, 20.0, W - 20.0)
	a.facing = away  # already past them, back turned: the cut is done
	a.set_pose("through")
	a.alpha = 1.0
	fx.append({"type": "streak", "p": d.position + Vector2(0, -18), "len": 70.0, "life": 1.0, "age": 0.0})
	await wait(34)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	await wait(10)
	a.facing = -away
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Assassin far critical: a dash straight through the target that leaves
## afterimages; a beat later the cuts open one after another.
func anim_thousand_cuts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_dash")
	await wait(6)
	await _dash_streak(a, clampf(d.position.x + dir * 40.0, 20.0, W - 20.0))
	a.set_pose("flick")
	await wait(16)
	for i in 3:
		fx.append({"type": "cut", "p": d.position + Vector2(rng.randf_range(-5, 5), -12 - i * 6), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	a.stance = "low"
	await wait(20)
	await _tween_dim(0.0, 12)


## Assassin close critical: a flip over the target's head, landing behind them,
## and a stab down into the back.
func anim_death_mark(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var x0 := a.position.x
	var x1 := clampf(d.position.x + dir * 22.0, 20.0, W - 20.0)
	var n := 14
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 40.0
		a.set_pose("jump", {"rot": -dir * k * 360.0})
		await wait(1)
	a.position.y = GROUND
	a.facing = -dir
	a.set_pose("crouch_low")
	await wait(6)
	a.set_pose("plunge", {"echo": 2})
	_streak_fx(d.position + Vector2(0, -20), 30.0)
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fangs closing on the target: rows of teeth snap together.
func _bite_fx(d: Fighter) -> void:
	fx.append({"type": "bite", "p": d.position + Vector2(0, -20 if not d.mounted else -28), "life": 1.0, "age": 0.0})


## Brigand far critical: he hurls his axe end over end into the foe, charges
## in bare-handed, wrenches it free and brings it down with both hands.
func anim_hurl_and_hack(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"lean": -10})
	await wait(10)
	a.set_pose("slash", {"noweapon": true})
	var w := {"type": "handaxe", "p": a.position + Vector2(dir * 12, -22), "v": Vector2(dir * 220.0, 0),
		"spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		await wait(1)
	w["v"] = Vector2.ZERO
	w["spin"] = 0.0  # it bites in and stays there
	_light_hit(a, d)
	shake = 4.0
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 8 < 4 else "run2", {"noweapon": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 16), 14.0)
		k += 1
		await wait(1)
	# wrench it out...
	w["life"] = 0.0
	a.set_pose("slash_up")
	_sparks(d.position + Vector2(-dir * 5, -20), dir, 6)
	d.flash = 0.6
	await wait(5)
	a.set_pose("windup", {"lean": -14, "crouch": 1})
	a.glint = 1.0
	await wait(12)
	# ...and down with both hands
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 75, 25, Color(1, 0.85, 0.7))
	impact(a, d, true)
	shake = 9.0
	_dust(d.position + Vector2(-dir * 8, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Brigand close critical: a brutal headbutt, two wild chops, then an
## overhead blow that cracks the ground.
func anim_pillage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -12})
	await wait(8)
	a.set_pose("ready", {"lean": 38, "ox": 6, "crouch": 4})
	_light_hit(a, d)
	shake = 4.0
	_sparks(d.position + Vector2(-dir * 4, -30), dir, 6)
	await _knock(d, dir, 10.0)
	d.reacting = false
	a.position.x = home + dir * 5.0
	a.trail = true
	for sw in [["windup", "slash", -110, 75], ["lowwind", "slash_up", 80, -90]]:
		a.set_pose(sw[0])
		await wait(4)
		a.set_pose(sw[1])
		_arc(a, sw[2], sw[3], 24, Color(1, 0.8, 0.6))
		_light_hit(a, d)
		await wait(6)
	a.set_pose("windup", {"lean": -16})
	a.glint = 1.0
	await wait(14)
	a.set_pose("slash", {"echo": 2, "crouch": 7})
	_arc(a, -120, 85, 26, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	for i in 3:
		_dust(d.position + Vector2(-dir * (6 + i * 8), 0))
	await wait(24)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Corsair far critical: the flintlock comes up and fires across the field,
## then she dashes through the smoke and cuts.
func anim_broadside(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"pistol": true, "lean": 0, "arm": 150})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 20, -24)
	flash = 0.9
	shake = 3.0
	for i in 12:
		var g := rng.randf_range(0.7, 0.9)
		fx.append({"type": "spark", "p": muzzle + Vector2(dir * rng.randf_range(0, 6), rng.randf_range(-3, 3)),
			"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(5, 30)), "col": Color(g, g, g),
			"life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	await wait(2)
	_light_hit(a, d)
	await wait(14)
	a.set_pose("crit_dash")
	await wait(4)
	await _dash_streak(a, d.position.x - dir * _reach(a, d))
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color(0.85, 0.95, 1.0))
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Corsair close critical: a showy twirl of the cutlass, a kick of sand into
## the foe's eyes, then a crossing double cut.
func anim_cutlass_flourish(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 10:
		a.set_pose("ready", {"sword": -90 + i * 72, "arm": 120})
		await wait(2)
	a.set_pose("lowwind", {"lean": -6})
	await wait(4)
	_dust(a.position + Vector2(dir * 10, 0))
	_dust(d.position + Vector2(-dir * 4, -10))
	d.flash = 0.4
	await wait(10)
	a.trail = true
	a.set_pose("windup")
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 19, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Viking far critical: shield up, a headlong charge, the boss slammed into
## the foe to stagger them, then a rising cut through the opening.
func anim_shield_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 1.0, "lean": 18, "crouch": 5})
	await wait(10)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("run" if k % 8 < 4 else "run2", {"bash": 1.0, "lean": 20})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 16), 14.0)
		k += 1
		await wait(1)
	# the slam
	a.set_pose("ready", {"bash": 1.6, "lean": 30, "ox": 4, "crouch": 4})
	_light_hit(a, d)
	shake = 6.0
	_dust(a.position + Vector2(dir * 8, 0))
	_sparks(a.position + Vector2(dir * 16, -18), dir, 10)
	await _knock(d, dir, 26.0)
	d.reacting = false
	await wait(3)
	# step into the opening and cut upward
	tx = d.position.x - dir * _reach(a, d)
	a.set_pose("lowwind")
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		await wait(1)
	await wait(4)
	a.set_pose("slash_up")
	_arc(a, 80, -90, 20, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Viking close critical: she bites the rim of her shield as the battle-fury
## takes her, then hacks three times and smashes the shield boss home.
func anim_berserker_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": -0.4, "crouch": 6, "lean": 6, "arm": 150})
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": a.position + Vector2(rng.randf_range(-9, 9), rng.randf_range(-30, -4)),
				"v": Vector2(rng.randf_range(-10, 10), rng.randf_range(-40, -20)), "r": 2.5, "life": 1.0, "age": 0.0})
		a.position.x += 1.0 if i % 2 == 0 else -1.0
		await wait(2)
	a.set_pose("windup", {"crouch": 4})
	for i in 2:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -24), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	a.trail = true
	var swings := [["windup", "slash", -110, 70], ["slash", "slash_up", 80, -90], ["windup", "slash", -110, 70]]
	for sw in swings:
		a.set_pose(sw[0])
		await wait(3)
		a.set_pose(sw[1])
		_arc(a, sw[2], sw[3], 20, Color(1, 0.7, 0.5))
		_light_hit(a, d)
		await wait(5)
	a.set_pose("ready", {"bash": 1.6, "lean": 28, "ox": 5, "crouch": 4})
	_sparks(a.position + Vector2(dir * 16, -18), dir, 10)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Two jets of steam snorted from the minotaur's nostrils.
func _snort(a: Fighter) -> void:
	var nose := a.position + Vector2(a.facing * 11, -26)
	for i in 10:
		fx.append({"type": "spark", "p": nose, "v": Vector2(a.facing * rng.randf_range(30, 80), rng.randf_range(10, 40)),
			"col": Color(0.92, 0.92, 0.95), "life": 1.0, "age": 0.0})


## Minotaur far critical: she paws the ground and snorts, bellows, then
## charges head-down across the field and gores the foe up into the air.
func anim_labyrinth_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("lowwind")
		_dust(a.position + Vector2(-dir * 4, 0))
		await wait(5)
		a.set_pose("ready")
		_snort(a)
		await wait(6)
	a.set_pose("crit_ready")
	shake = 3.0
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 18, -34), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(16)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 26, -20), 36.0)
	_light_hit(a, d)
	await wait(4)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 70, -80, 22, Color(1, 0.95, 0.85))
	impact(a, d, true)
	await _toss_up(d, 34.0, 16)
	await wait(18)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Minotaur close critical: three hooks of the horns, a stamp that bucks the
## ground, then she gets her head under the foe and flings them clean over
## her shoulders to crash down behind her.
func anim_horn_toss(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 3:
		a.set_pose("lowwind" if k % 2 == 0 else "windup")
		await wait(3)
		a.set_pose("slash_up" if k % 2 == 0 else "slash", {"echo": 1})
		if k % 2 == 0:
			_arc(a, 70, -80, 20, Color.WHITE)
		else:
			_arc(a, -100, 70, 20, Color.WHITE)
		_light_hit(a, d)
		await wait(5)
	a.set_pose("crit_ready")
	_snort(a)
	await wait(6)
	a.set_pose("ready")
	shake = 6.0
	_dust(a.position + Vector2(dir * 6, 0))
	_dust(d.position)
	_toss_up(d, 6.0, 6)
	await wait(8)
	# head under the foe, and over the top they go
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	d.reacting = true
	var x0 := d.position.x
	var lx := clampf(a.position.x - dir * 34.0, 20.0, W - 20.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		d.position.x = lerpf(x0, lx, f)
		d.position.y = GROUND - sin(f * PI) * 52.0
		d.set_pose("hurt", {"rot": -dir * 360.0 * f})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("hurt")
	d.reacting = false
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 8, 0))
	await wait(10)
	d.facing = 1 if a.position.x > d.position.x else -1  # back on their feet, facing her
	d.set_pose("ready")
	await wait(14)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Ninja dodge: a puff of smoke and the blow lands on a wooden log; the
## ninja is already crouched a step further back.
func _log_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	_smoke(d.position)
	fx.append({"type": "log", "p": d.position + Vector2(0, -12), "life": 1.0, "age": 0.0})
	d.alpha = 0.0
	await wait(8)
	d.position.x = clampf(d.position.x + away * 22.0, 20.0, W - 20.0)
	d.set_pose("crouch_low")
	d.alpha = 1.0
	await wait(10)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## A shuriken flung from one point to another; it hits when it arrives.
func _shuriken(a: Fighter, d: Fighter, from: Vector2, to: Vector2) -> void:
	var ttl := maxf(0.08, from.distance_to(to) / 320.0)
	fx.append({"type": "shuriken", "p": from, "v": (to - from) / ttl, "ttl": ttl, "life": 1.0, "age": 0.0})
	await wait(ttl * 60.0)
	_light_hit(a, d)


## The pose dictionary a fighter would take for a pose name (for clones).
func _pose_of(f: Fighter, n: String, extra: Dictionary = {}) -> Dictionary:
	var keep: Dictionary = f.pose
	f.set_pose(n, extra)
	var p: Dictionary = f.pose.duplicate()
	f.pose = keep
	return p


## Ninja far critical: a leap back that flings three volleys of shuriken,
## a smoke bomb, and the ninja drops out of the sky onto the foe, cuts, and
## flips back out of reach.
func anim_shadow_strike(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("jump")
	for i in 8:
		a.position.y -= 4.0
		a.position.x = clampf(a.position.x - dir * 1.5, 20.0, W - 20.0)
		await wait(1)
	for k in 3:
		a.set_pose("flick")
		for j in 2:
			_shuriken(a, d, a.position + Vector2(dir * 8, -26), d.position + Vector2(0, -12 - j * 9 + k * 3))
		await wait(5)
		a.set_pose("jump")
		await wait(3)
	await wait(14)
	a.trail = false
	_smoke(a.position + Vector2(0, 12))
	a.alpha = 0.0
	await wait(14)
	a.position = Vector2(clampf(d.position.x - dir * 10.0, 20.0, W - 20.0), GROUND - 56.0)
	a.set_pose("plunge", {"echo": 2})
	a.alpha = 1.0
	a.glint = 1.0
	await wait(6)
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 11.0)
		await wait(1)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 85, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# backflip out of reach
	var x0 := a.position.x
	var tx := clampf(d.position.x - dir * (_reach(a, d) + 4.0), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 22.0
		a.set_pose("jump", {"rot": -36.0 * (i + 1)})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low")
	await wait(8)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Ninja close critical: a hand sign, and two shadow clones burst out of the
## smoke, one behind the foe and one in the air above. They take turns, then
## all three cut together and the clones vanish.
func anim_shadow_clones(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(10)
	var bx := clampf(d.position.x + dir * 30.0, 20.0, W - 20.0)
	var c1 := {"pos": Vector2(bx, GROUND), "pose": _pose_of(a, "ready"), "facing": -dir, "a": 0.0}
	var c2 := {"pos": Vector2(d.position.x - dir * 6.0, GROUND - 46.0), "pose": _pose_of(a, "jump"), "facing": dir, "a": 0.0}
	a.clones = [c1, c2]
	_smoke(c1["pos"])
	_smoke(c2["pos"] + Vector2(0, 14))
	for i in 6:
		c1["a"] = float(i + 1) / 6.0
		c2["a"] = c1["a"]
		await wait(1)
	await wait(8)
	# the clone behind cuts first, then the real one
	c1["pose"] = _pose_of(a, "slash", {"echo": 2})
	fx.append({"type": "arc", "c": c1["pos"] + Vector2(-dir * 9, -20), "facing": -dir, "from": -110.0, "to": 70.0,
		"r": 20.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	# the clone above drops onto the foe
	c2["pose"] = _pose_of(a, "plunge", {"echo": 2})
	var cp: Vector2 = c2["pos"]
	while cp.y < GROUND - 8.0:
		cp.y = move_toward(cp.y, GROUND - 8.0, 10.0)
		c2["pos"] = cp
		await wait(1)
	_light_hit(a, d)
	await wait(6)
	# all three together
	c1["pose"] = _pose_of(a, "windup")
	c2["pose"] = _pose_of(a, "lowwind")
	a.set_pose("windup")
	await wait(7)
	c1["pose"] = _pose_of(a, "slash", {"echo": 3})
	c2["pose"] = _pose_of(a, "slash_up", {"echo": 3})
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	_smoke(c1["pos"])
	_smoke(c2["pos"])
	a.clones = []
	await wait(12)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Jester dodge: a back handspring out of the way, landing in a crouch.
func _tumble_dodge(d: Fighter, away: int) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	var x0 := d.position.x
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position.x = clampf(x0 + away * 26.0 * f, 20.0, W - 20.0)
		d.position.y = GROUND - sin(f * PI) * 14.0
		d.set_pose("jump", {"rot": -360.0 * f, "stance": 6})
		await wait(1)
	d.position.y = GROUND
	d.set_pose("crouch_low")
	await wait(8)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## A single knife thrown from one point to another; it hits when it arrives.
func _thrown_knife(a: Fighter, d: Fighter, from: Vector2, to: Vector2) -> void:
	var ttl := maxf(0.08, from.distance_to(to) / 300.0)
	var w := {"type": "knife", "p": from, "v": (to - from) / ttl, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	await wait(ttl * 60.0)
	w["life"] = 0.0
	_light_hit(a, d)


## Confetti bursting up from a point.
func _confetti(p: Vector2, n: int) -> void:
	var cols := [Color(0.9, 0.2, 0.3), Color(0.95, 0.8, 0.25), Color(0.4, 0.7, 1.0), Color(0.5, 0.9, 0.5), Color(1, 1, 1)]
	for i in n:
		fx.append({"type": "confetti", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(60, 150)), "col": cols[i % cols.size()],
			"spin": rng.randf_range(6, 14), "life": 1.0, "age": 0.0})


## A run of forward handsprings, from where the fighter stands to tx.
func _handsprings(a: Fighter, tx: float, n: int) -> void:
	var x0 := a.position.x
	for k in n:
		for i in 12:
			var f := float(i + 1) / 12.0
			a.position.x = lerpf(x0, tx, (k + f) / n)
			a.position.y = GROUND - sin(f * PI) * 11.0
			a.set_pose("jump", {"rot": 360.0 * f, "stance": 7})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
	a.set_pose("crouch_low")


## Jester far critical: juggles three knives, then five, and flings them one
## after another at the foe; a run of handsprings across the field, a high
## somersault, and both knives come down on the foe.
func anim_knife_cascade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var jg := {"type": "juggle", "f": a, "n": 3, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(jg)
	for i in 14:
		if i == 7:
			jg["n"] = 5
			a.glint = 1.0
		a.set_pose("ready", {"arm": -35 if i % 2 == 0 else -65, "sword": -70, "lean": 0, "noweapon": true})
		await wait(5)
	for k in 5:
		jg["n"] = 4 - k
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"noweapon": k < 4})
		_thrown_knife(a, d, a.position + Vector2(dir * 10, -30), d.position + Vector2(0, -24 + k * 3))
		await wait(6)
	jg["life"] = 0.0
	await wait(12)
	var tx := clampf(d.position.x - dir * 46.0, 20.0, W - 20.0)
	if absf(tx - a.position.x) > 30.0:
		await _handsprings(a, tx, clampi(int(absf(tx - a.position.x) / 40.0), 1, 3))
		await wait(3)
	# high somersault, coming down knives-first onto the foe
	var x0 := a.position.x
	var x1 := clampf(d.position.x - dir * 8.0, 20.0, W - 20.0)
	for i in 18:
		var f := float(i + 1) / 18.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI * 0.55) * 46.0
		a.set_pose("jump", {"rot": 360.0 * f, "stance": 2})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.glint = 1.0
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 9.0)
		await wait(1)
	_arc(a, -120, 85, 18, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# backflip out of reach
	var bx := a.position.x
	var btx := clampf(d.position.x - dir * (_reach(a, d) + 16.0), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(bx, btx, f)
		a.position.y = GROUND - sin(f * PI) * 18.0
		a.set_pose("jump", {"rot": -360.0 * f})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("crouch_low")
	await wait(8)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Jester close critical: a spinning pirouette of cuts, a vault into a
## handstand on the foe's head, a spring up into a double somersault that
## ends knives-first, and a deep bow in a shower of confetti.
func anim_grand_finale(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# pirouette: two spinning cuts
	for k in 2:
		for i in 6:
			a.facing = -dir if i % 2 == 0 else dir
			a.set_pose("slash", {"echo": 2, "lean": 6})
			await wait(1)
		a.facing = dir
		a.set_pose("slash" if k == 0 else "slash_up", {"echo": 3})
		_arc(a, -110 if k == 0 else 80, 75 if k == 0 else -90, 16, Color.WHITE)
		_light_hit(a, d)
		await wait(6)
	# vault into a handstand on the foe's head, legs split
	var x0 := a.position.x
	var top := GROUND - (46.0 if d.mounted else 34.0)
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = lerpf(x0, d.position.x, f)
		a.position.y = lerpf(GROUND, top, f) - sin(f * PI) * 14.0
		a.set_pose("jump", {"rot": 180.0 * f, "arm": -90, "sword": -90, "stance": 2.0 + 8.0 * f})
		await wait(1)
	d.flash = 0.4
	d.set_pose("hurt")
	shake = 1.0
	_text_pop("HUP!", d.position + Vector2(-dir * 24 - 8, -44), Color(1, 0.9, 0.4))
	for i in 3:
		a.set_pose("jump", {"rot": 180.0, "arm": -90, "sword": -90, "stance": 10.0 - i, "lean": 0})
		await wait(5)
	# spring up into a double somersault
	a.glint = 1.0
	var y0 := a.position.y
	for i in 20:
		var f := float(i + 1) / 20.0
		a.position.y = y0 - sin(f * PI * 0.5) * 34.0
		a.set_pose("jump", {"rot": 180.0 + 540.0 * f, "stance": 2})
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	var lx := clampf(d.position.x - dir * (_reach(a, d) + 8.0), 20.0, W - 20.0)
	var sx := a.position.x
	var sy := a.position.y
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.x = lerpf(sx, lx, f)
		a.position.y = lerpf(sy, GROUND, f * f)
		await wait(1)
	a.position.y = GROUND
	_arc(a, -120, 85, 18, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# take a bow
	a.set_pose("ready", {"lean": 38, "crouch": 4, "arm": 120, "sword": 160, "stance": 7})
	_confetti(a.position + Vector2(0, -36), 30)
	await wait(8)
	_confetti(a.position + Vector2(-dir * 14, -32), 22)
	await wait(36)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pirate far critical: a rope drops from the rigging; he leaps for it and
## swings across the field, boots first into the foe, lets go and comes down
## with the saber.
func anim_boarding_swing(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ax := (a.position.x + d.position.x) * 0.5
	var h := absf(a.position.x - ax)
	var rl := maxf(80.0, h / sin(deg_to_rad(40.0)))
	var anchor := Vector2(ax, GROUND - 6.0 - rl)
	var rope := {"type": "rope", "a": anchor, "f": a, "drop": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rope)
	a.set_pose("ready", {"arm": -40, "sword": -60})
	for i in 10:
		rope["drop"] = float(i + 1) / 10.0
		await wait(1)
	_text_pop("ARR!", a.position + Vector2(-10, -50), Color(1, 0.85, 0.4))
	await wait(10)
	# leap up onto the rope
	var phi0 := asin(clampf((a.position.x - ax) / rl, -1.0, 1.0))
	var start := anchor + Vector2(sin(phi0), cos(phi0)) * rl
	var p0 := a.position
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = p0.lerp(start, f) - Vector2(0, sin(f * PI) * 6.0)
		a.set_pose("jump", {"rope": true, "arm": 150, "sword": 170})
		await wait(1)
	# the swing: fastest at the bottom, slowing as he climbs toward the foe
	var tx := d.position.x - dir * 15.0
	var u := 0.0
	var phi := phi0
	while (anchor.x + sin(phi) * rl - tx) * dir < 0.0 and u < 1.0:
		u += 1.0 / 30.0
		phi = phi0 * cos(PI * u)
		a.position = anchor + Vector2(sin(phi), cos(phi)) * rl
		a.set_pose("jump", {"rope": true, "arm": 150, "sword": 170, "stance": 7, "rot": rad_to_deg(-phi) * dir})
		if absf(phi) < 0.08:
			_dust(Vector2(a.position.x, GROUND))
		await wait(1)
	# boots first into the foe
	a.set_pose("plunge", {"rope": true, "stance": 12, "lean": -20, "rot": rad_to_deg(-phi) * dir})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("THUD", d.position + Vector2(-10, -46))
	await wait(6)
	# let go and come down with the saber
	rope["end"] = a.position + Vector2(a.facing * 1.0, -35.0)
	var rp := a.position
	var lx := clampf(d.position.x - dir * (_reach(a, d) - 4.0), 20.0, W - 20.0)
	a.set_pose("windup")
	a.glint = 1.0
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = Vector2(lerpf(rp.x, lx, f), lerpf(rp.y, GROUND, f * f) - sin(f * PI) * 8.0)
		rope["drop"] = 1.0 - f * 0.6
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3})
	_arc(a, -115, 75, 22, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	for i in 6:
		rope["drop"] = 0.4 * (1.0 - float(i + 1) / 6.0)
		await wait(1)
	rope["life"] = 0.0
	await wait(10)
	a.set_pose("crit_ready")
	await wait(14)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pirate close critical: a whistle, and the parrot flies off his shoulder
## into the foe's face, pecking; while the foe flails at it, the saber cuts
## twice and then once more, hard. The parrot comes home.
func anim_parrot_ambush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -6})
	_text_pop("SQUAWK!", a.position + Vector2(-dir * 12 - 14, -52), Color(0.5, 1, 0.55))
	a.parrot_away = true
	var pr := {"type": "parrot", "p": a.position + Vector2(-dir * 5.0, -31.0), "facing": dir, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(pr)
	var p0: Vector2 = pr["p"]
	var tgt := d.position + Vector2(-dir * 3.0, -40.0)
	for i in 18:
		var f := float(i + 1) / 18.0
		pr["p"] = p0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 18.0)
		await wait(1)
	# pecking at the face
	for k in 3:
		pr["p"] = tgt + Vector2(dir * 2.0, 7.0)
		_light_hit(a, d)
		d.set_pose("hurt")
		for j in 4:
			fx.append({"type": "spark", "p": tgt + Vector2(0, 6), "v": Vector2(rng.randf_range(-60, 60), rng.randf_range(-70, 10)),
				"col": Color(0.2, 0.75, 0.3) if j % 2 == 0 else Color(0.9, 0.2, 0.2), "life": 1.0, "age": 0.0})
		await wait(4)
		pr["p"] = tgt + Vector2(-dir * 4.0, -3.0)
		await wait(6)
	# the parrot circles the foe's head while the saber goes to work
	pr["orbit"] = d.position + Vector2(0, -42.0)
	d.set_pose("ready", {"arm": -100, "sword": -120, "lean": -14})
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 21, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(5)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 21, Color.WHITE)
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup", {"lean": -14})
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 24, Color.WHITE)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(14)
	# the parrot flies home
	pr.erase("orbit")
	var q0: Vector2 = pr["p"]
	pr["facing"] = -dir
	for i in 14:
		var f := float(i + 1) / 14.0
		var home := a.position + Vector2(-dir * 5.0, -31.0)
		pr["p"] = q0.lerp(home, f) - Vector2(0, sin(f * PI) * 14.0)
		await wait(1)
	pr["life"] = 0.0
	a.parrot_away = false
	a.set_pose("crit_ready")
	_text_pop("ARR!", a.position + Vector2(-10, -50), Color(1, 0.85, 0.4))
	await wait(16)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A spell orb from the caster's tome that arcs onto the foe and stings.
func _mage_orb(a: Fighter, d: Fighter, col: Color) -> void:
	var from := a.position + Vector2(a.facing * 12, -40 if a.mounted else -26)
	var to := d.position + Vector2(0, -18)
	var mid := (from + to) * 0.5 + Vector2(0, -rng.randf_range(24, 40))
	fx.append({"type": "orb", "a": from, "b": mid, "c": to, "dur": 0.3, "big": false, "col": col, "life": 1.0, "age": 0.0})
	await wait(18)
	_light_hit(a, d)
	for i in 6:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
			"col": col, "life": 1.0, "age": 0.0})


## The spell a mage knight casts next (and its tome's name on the panel).
func _next_spell(a: Fighter) -> String:
	var spell: String = a.spells[a.spell_i % a.spells.size()]
	a.spell_i += 1
	a.weapon = spell.to_upper() + " TOME"
	return spell


## Mage knight far critical: the horse rears as the tome opens; a gallop
## toward the foe with three orbs flung from the saddle, then the horse
## pulls up rearing and the full spell comes down on the foe.
func anim_arcane_cavalcade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var spell := _next_spell(a)
	var col: Color = SPELL_COLORS[spell]
	await _rear(a, 8, 4)
	a.set_pose("cast_up", {"rear": -38.0})
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	a.glint = 1.0
	await wait(12)
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	a.trail = true
	var target_x := d.position.x - dir * 72.0
	var bolts := 0
	var k := 0
	while (target_x - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 5.0)
		a.set_pose("cast", {"gallop": true})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 12.0)
		k += 1
		if k % 5 == 0 and bolts < 3:
			bolts += 1
			_mage_orb(a, d, col)
		await wait(1)
	a.trail = false
	while bolts < 3:
		bolts += 1
		a.set_pose("cast", {"gallop": true})
		_mage_orb(a, d, col)
		await wait(6)
	# pull up rearing, and the full spell
	await _rear(a, 6, 2)
	a.set_pose("cast_up", {"rear": -38.0})
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(14)
	match spell:
		"fire":
			await _spell_fire(d.position, true)
		"thunder":
			await _spell_thunder(d.position, true)
		"wind":
			await _spell_wind(d.position, dir, true)
		_:
			await _spell_hex(a.position + Vector2(dir * 12, -40), d.position, true)
	impact(a, d, true)
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	shake = maxf(shake, 2.0)
	_dust(a.position + Vector2(dir * 12, 0))
	await wait(16)
	a.set_pose("ready")
	await wait(4)


## Mage knight close critical: the horse rears high, a ring of sigil-orbs
## rises around the foe and converges on them, and as the hooves come down
## pillars of light burst up around the foe.
func anim_starfall_ring(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var spell := _next_spell(a)
	var col: Color = SPELL_COLORS[spell]
	await _rear(a, 10, 4)
	a.set_pose("cast_up", {"rear": -38.0})
	a.glint = 1.0
	fx.append({"type": "circle", "p": a.position, "col": col, "life": 1.0, "age": 0.0})
	fx.append({"type": "circle", "p": d.position, "col": col, "life": 1.0, "age": 0.0})
	await wait(8)
	var c := d.position + Vector2(0, -18)
	for i in 6:
		var ang := i * TAU / 6.0
		var from := d.position + Vector2(cos(ang) * 18.0, sin(ang) * 4.0)
		var mid := c + Vector2(cos(ang) * 28.0, -32.0)
		fx.append({"type": "orb", "a": from, "b": mid, "c": c, "dur": 0.5, "big": true, "col": col, "life": 1.0, "age": 0.0})
		await wait(3)
	await wait(22)
	# hooves down: the burst
	for i in 5:
		a.set_pose("cast", {"rear": -38.0 + (i + 1) * 7.6})
		await wait(1)
	shake = 7.0
	flash = 0.8
	_dust(a.position + Vector2(dir * 14, 0))
	_dust(d.position)
	for i in 3:
		fx.append({"type": "pillar", "x": d.position.x + (i - 1) * 11.0, "life": 1.0, "age": 0.0})
	for i in 26:
		fx.append({"type": "spark", "p": c, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 140),
			"col": col, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.set_pose("ready")
	await wait(4)


## Dragoon far critical: the drake coils and springs straight up out of
## sight; its shadow slides across to the foe, and drake and rider come
## plummeting down lance-first.
func anim_skyfall_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("thrust_wind", {"rear": -i * 1.5})
		await wait(1)
	await wait(6)
	_dust(a.position)
	_dust(a.position + Vector2(dir * 10, 0))
	shake = 3.0
	var x0 := a.position.x
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.y = lerpf(GROUND, -80.0, 1.0 - (1.0 - f) * (1.0 - f))
		a.set_pose("jump", {"tuck": true, "rear": -12.0})
		for k in 2:
			fx.append({"type": "spark", "p": a.position + Vector2(rng.randf_range(-14, 14), rng.randf_range(0, 10)),
				"v": Vector2(0, rng.randf_range(80, 160)), "col": Color(1, 1, 1), "life": 1.0, "age": 0.0})
		await wait(1)
	await wait(2)
	# only the shadow on the ground, gliding over to the foe, and a glint
	# high in the sky above it
	var tx := clampf(d.position.x - dir * 42.0, 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, tx, f * f * (3.0 - 2.0 * f))
		if i % 3 == 0:
			fx.append({"type": "spark", "p": Vector2(a.position.x, 34.0), "v": Vector2.ZERO, "col": Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
		await wait(1)
	for i in 4:
		fx.append({"type": "spark", "p": Vector2(a.position.x + rng.randf_range(-2, 2), 34.0), "v": Vector2(0, 40), "col": Color(1, 1, 0.85), "life": 1.0, "age": 0.0})
		await wait(1)
	# the plunge
	a.set_pose("plunge", {"tuck": true, "rear": 16.0, "arm": 35, "sword": 48, "echo": 2})
	a.glint = 1.0
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 17.0)
		await wait(1)
	flash = 1.0
	impact(a, d, true)
	shake = 9.0
	for ox in [-16.0, 0.0, 16.0]:
		_dust(Vector2(a.position.x + ox, GROUND))
	_dust(d.position)
	await wait(18)
	# hop back out to lance reach
	var bx := a.position.x
	var btx := clampf(d.position.x - dir * _reach(a, d), 20.0, W - 20.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(bx, btx, f)
		a.position.y = GROUND - sin(f * PI) * 14.0
		a.set_pose("ready", {"tuck": true})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("ready")
	await wait(10)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragoon close critical: the drake breathes fire down the length of the
## lance, the rider stabs three times through the flames, then the drake
## lunges and the burning lance goes in deep.
func anim_wyrmfire_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"maw": 0.0, "rear": -10.0})
	await wait(8)
	a.glint = 1.0
	for i in 16:
		a.set_pose("thrust_wind", {"maw": 3.0, "rear": 2.0})
		var mouth := a.position + Vector2(dir * 22, -34)
		for k in 3:
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * rng.randf_range(90, 170), rng.randf_range(-10, 40)),
				"r": rng.randf_range(2.0, 4.0), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		await wait(1)
	var hit := d.position + Vector2(-dir * 6, -22)
	for k in 3:
		a.set_pose("thrust", {"echo": 2, "maw": 1.0})
		for j in 6:
			fx.append({"type": "ember", "p": hit, "v": Vector2(dir * rng.randf_range(20, 80), -rng.randf_range(10, 70)),
				"r": rng.randf_range(1.8, 3.2), "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
		a.set_pose("thrust_wind", {"maw": 0.5})
		await wait(4)
	# the drake lunges, the lance driven home in a burst of fire
	a.set_pose("thrust_wind", {"rear": -14.0, "maw": 1.0})
	await wait(8)
	var x0 := a.position.x
	for i in 3:
		a.position.x += dir * 3.0
		a.set_pose("thrust", {"echo": 3, "rear": 6.0, "maw": 2.0})
		await wait(1)
	_spell_fire(d.position, true)
	impact(a, d, true)
	shake = 7.0
	await wait(22)
	for i in 6:
		a.position.x = lerpf(x0 + dir * 9.0, x0, float(i + 1) / 6.0)
		a.set_pose("ready")
		await wait(1)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## A lightning bolt from the top of the screen down to a point.
func _bolt_to(p: Vector2) -> void:
	var pts := PackedVector2Array()
	var x := p.x + rng.randf_range(-8, 8)
	var y := -10.0
	while y < p.y - 8.0:
		pts.append(Vector2(x, y))
		y += rng.randf_range(10, 18)
		x += rng.randf_range(-7, 7)
	pts.append(p)
	fx.append({"type": "bolt", "pts": pts, "life": 1.0, "age": 0.0})


## Valkyrie far critical: the pegasus climbs high, she raises her sword and
## lightning strikes the blade; a crackling dive down onto the foe, and the
## storm comes down with the cut.
func anim_stormwing_dive(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var x0 := a.position.x
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.x = x0 - dir * 12.0 * f
		a.position.y = GROUND - 40.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("crit_ready", {"gallop": true, "rot": -10.0 * f})
		await wait(1)
	await wait(6)
	for k in 2:
		_bolt_to(a.position + Vector2(dir * 4, -66))
		flash = 0.7
		shake = 2.5
		a.glint = 1.0
		await wait(6)
	for i in 10:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 4, -60), "v": Vector2.from_angle(rng.randf() * TAU) * 60.0,
			"col": Color(1, 1, 0.6), "life": 1.0, "age": 0.0})
	a.set_pose("windup", {"gallop": true})
	await wait(10)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 10:
		var f := float(i + 1) / 10.0
		var px := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("windup", {"gallop": true, "rot": 22.0})
		_streak_fx((px + a.position) * 0.5 + Vector2(0, -26), 18.0)
		fx.append({"type": "spark", "p": a.position + Vector2(-dir * 4, -40), "v": Vector2(-dir * 60, rng.randf_range(-30, 30)),
			"col": Color(1, 1, 0.6), "life": 1.0, "age": 0.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -32), "facing": dir, "from": -115.0, "to": 75.0,
		"r": 26.0, "col": Color(1, 1, 0.7), "life": 1.0, "age": 0.0})
	_spell_thunder(d.position, true)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Valkyrie close critical: the wings beat and a gale of feathers staggers
## the foe; three cuts from the hover, a rising cut that lifts the foe off
## their feet, and the last blow lands under a beam of light.
func anim_winged_judgment(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var y0 := a.position.y
	for k in 3:
		a.set_pose("ready", {"gallop": true, "rear": -12.0})
		a.position.y = y0 - 6.0
		for j in 6:
			fx.append({"type": "spark", "p": a.position + Vector2(dir * 10, -30 + rng.randf_range(-10, 10)),
				"v": Vector2(dir * rng.randf_range(110, 190), rng.randf_range(-30, 30)), "col": Color(1, 0.98, 0.9), "life": 1.0, "age": 0.0})
		d.set_pose("hurt")
		_knock(d, _away(a, d), 2.0)
		await wait(5)
		a.position.y = y0 - 2.0
		await wait(4)
	var cuts := [["windup", "slash", -110.0, 70.0], ["lowwind", "slash_up", 80.0, -90.0], ["windup", "slash", -110.0, 70.0]]
	for c in cuts:
		a.set_pose(c[0], {"gallop": true})
		await wait(4)
		a.set_pose(c[1], {"gallop": true, "echo": 2})
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": c[2], "to": c[3],
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	# the rising cut lifts the foe; she rises with them
	a.set_pose("lowwind", {"gallop": true})
	await wait(6)
	a.set_pose("slash_up", {"gallop": true, "echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": 80.0, "to": -100.0,
		"r": 26.0, "col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_toss_up(d, 30.0, 30)
	for i in 10:
		a.position.y = lerpf(y0, y0 - 26.0, float(i + 1) / 10.0)
		await wait(1)
	a.set_pose("windup", {"gallop": true})
	a.glint = 1.0
	await wait(4)
	# judgment
	fx.append({"type": "pillar", "x": d.position.x, "life": 1.0, "age": 0.0})
	a.set_pose("slash", {"gallop": true, "echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -120.0, "to": 80.0,
		"r": 28.0, "col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	for i in 10:
		a.position.y = lerpf(y0 - 26.0, y0, float(i + 1) / 10.0)
		a.set_pose("ready", {"gallop": true})
		await wait(1)
	a.position.y = y0
	a.set_pose("ready")
	await wait(8)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Sand whipped up around a point, blowing in a direction.
func _sand(p: Vector2, dir: int, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-16, 16), -rng.randf_range(0, 36)),
			"v": Vector2(dir * rng.randf_range(60, 160), rng.randf_range(-30, 20)),
			"col": Color(0.86, 0.72, 0.46) if i % 3 else Color(0.95, 0.86, 0.62), "life": 1.0, "age": 0.0})


## Camel warrior far critical: a sandstorm rises around the rider; the camel
## charges through it trailing mirages, two shamshir cuts, then the shield
## slams into the foe and the last cut follows.
func anim_desert_mirage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	for i in 16:
		_sand(a.position, dir if i % 2 == 0 else -dir, 5)
		if i % 4 == 0:
			_dust(a.position + Vector2(rng.randf_range(-14, 14), 0))
		await wait(1)
	a.trail = true
	var target_x := d.position.x - dir * _reach(a, d)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		a.set_pose("windup", {"gallop": true})
		_sand(a.position, -dir, 4)
		await wait(1)
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -110.0, "to": 70.0,
		"r": 24.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": 80.0, "to": -90.0,
		"r": 24.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(6)
	a.trail = false
	a.set_pose("ready", {"bash": 1.0})
	_light_hit(a, d)
	_bonk(d)
	await wait(8)
	a.set_pose("windup", {"bash": 0.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -125.0, "to": 80.0,
		"r": 28.0, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_sand(d.position, dir, 14)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Camel warrior close critical: a shield bash that rings the foe's head,
## the camel spits in their face, then the shamshir draws a crescent moon
## upward and comes down through it.
func anim_crescent_moon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	a.set_pose("ready", {"bash": 1.0})
	_light_hit(a, d)
	_bonk(d)
	await wait(12)
	a.set_pose("ready", {"bash": 0.0})
	await wait(4)
	# the camel spits
	_text_pop("PTOO!", a.position + Vector2(dir * 30 - 10, -62), Color(0.75, 0.9, 1.0))
	var mouth := a.position + Vector2(dir * 36, -50)
	var face := d.position + Vector2(-dir * 2, -32)
	a.set_pose("ready", {"rear": 6.0})
	fx.append({"type": "orb", "a": mouth, "b": (mouth + face) * 0.5 + Vector2(0, -8), "c": face, "dur": 0.22,
		"big": true, "col": Color(0.82, 0.92, 0.8), "life": 1.0, "age": 0.0})
	await wait(14)
	a.set_pose("ready")
	for i in 12:
		fx.append({"type": "spark", "p": face, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90),
			"col": Color(0.85, 0.95, 0.88), "life": 1.0, "age": 0.0})
	d.set_pose("hurt")
	d.flash = 0.3
	await wait(10)
	# the crescent
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash_up", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": 100.0, "to": -110.0,
		"r": 34.0, "col": Color(1, 0.85, 0.4), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	await wait(8)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36), "facing": dir, "from": -125.0, "to": 85.0,
		"r": 30.0, "col": Color(1, 0.9, 0.6), "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(22)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Musket muzzle: flash, sparks and a rolling cloud of gunsmoke.
func _muzzle_blast(p: Vector2, dir: int, big: bool) -> void:
	flash = 0.9 if big else 0.5
	shake = maxf(shake, 3.5 if big else 2.0)
	for i in (12 if big else 7):
		fx.append({"type": "spark", "p": p, "v": Vector2(dir * rng.randf_range(60, 180), rng.randf_range(-40, 40)),
			"col": Color(1, rng.randf_range(0.5, 0.9), 0.2), "life": 1.0, "age": 0.0})
	for i in (6 if big else 3):
		fx.append({"type": "puff", "p": p + Vector2(dir * rng.randf_range(0, 10), rng.randf_range(-3, 3)),
			"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(4, 18)), "r": rng.randf_range(2.5, 4.5),
			"life": 1.0, "age": 0.0})


## The janissary's ranged attack: shoulder the musket, the match glows, fire.
func _musket_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 0, "match": true})
	await wait(14)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, outcome == "crit")
	a.position.x -= dir * 2.0
	if outcome == "miss":
		_dodge(d, _away(a, d))
		await wait(4)
	else:
		var hit_x := d.position.x - dir * 6.0
		fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
		await wait(2)
		impact(a, d, outcome == "crit")
	await wait(16)
	a.position.x += dir * 2.0
	a.set_pose("ready")
	a.stance = "neutral"


## Janissary far critical: down on one knee, the musket levelled, the slow
## match fizzing; a thunderous shot that leaves a wall of smoke, and the
## janissary charges out of the smoke, yatagan first.
func anim_thunder_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 4, "crouch": 8, "stance": 10, "match": true})
	await wait(8)
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(dir * 4, -14), "v": Vector2(rng.randf_range(-20, 20), -rng.randf_range(20, 50)),
				"col": Color(1, 0.7, 0.2), "life": 1.0, "age": 0.0})
		await wait(1)
	var muzzle := a.position + Vector2(dir * 28, -16)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 6 - 10, -20), Color(1, 0.8, 0.4))
	for i in 4:
		fx.append({"type": "puff", "p": muzzle + Vector2(dir * (8 + i * 8), rng.randf_range(-4, 2)),
			"v": Vector2(dir * 10, -6), "r": 5.0, "life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y - 4), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	for i in 3:
		a.position.x -= dir * 2.0
		await wait(1)
	_light_hit(a, d)
	_knock(d, _away(a, d), 6.0)
	await wait(18)
	# up, the musket back over the shoulder, yatagan out: through the smoke
	a.set_pose("crit_dash")
	await wait(6)
	a.trail = true
	var tx := d.position.x - dir * _reach(a, d)
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash")
		if rng.randf() < 0.5:
			fx.append({"type": "puff", "p": a.position + Vector2(rng.randf_range(-6, 6), -rng.randf_range(8, 26)),
				"v": Vector2(-dir * 20, -4), "r": 3.0, "life": 0.7, "age": 0.0})
		await wait(1)
	a.trail = false
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 85, -95, 22, Color(1, 0.95, 0.8))
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.stance = "high"
	await _tween_dim(0.0, 12)


## Janissary close critical: a butt-stroke with the musket, two quick yatagan
## cuts, then a step back and the musket goes off point-blank.
func anim_point_blank(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"musket": true, "butt": true, "arm": -30, "sword": -40})
	await wait(8)
	a.set_pose("slash", {"musket": true, "butt": true, "arm": 30, "sword": 20})
	_light_hit(a, d)
	_text_pop("THWACK", d.position + Vector2(-14, -46), Color(1, 0.9, 0.5))
	_knock(d, _away(a, d), 4.0)
	await wait(10)
	a.set_pose("windup")
	await wait(4)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -110, 70, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 20, Color.WHITE)
	_light_hit(a, d)
	await wait(6)
	# step back, level the musket at the foe
	for i in 4:
		a.position.x -= dir * 1.5
		a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 0, "match": true})
		await wait(1)
	a.glint = 1.0
	await wait(12)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(-8, -22), Color(1, 0.8, 0.4))
	for i in 5:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(8, 30)),
			"v": Vector2(dir * rng.randf_range(5, 25), -rng.randf_range(4, 14)), "r": 5.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	for i in 3:
		a.position.x -= dir * 2.0
		await wait(1)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Musketeer far critical: he plants a forked rest, lays the musket in it and
## fires; leaving the musket in the fork, he draws the rapier, salutes, and
## fences his way in: advance, advance, and a flurry of thrusts.
func anim_volley_advance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var rest := {"type": "rest", "x": a.position.x + dir * 15.0, "facing": dir, "h": 0.0, "musket": false, "life": 1.0, "age": 0.0}
	fx.append(rest)
	a.set_pose("ready", {"musket": true, "arm": 50, "sword": -70, "lean": 0})
	for i in 6:
		rest["h"] = float(i + 1) / 6.0
		await wait(1)
	_dust(Vector2(rest["x"], GROUND))
	await wait(6)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 2, "match": true})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 28, -22)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 4 - 10, -20), Color(1, 0.8, 0.4))
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	for i in 2:
		a.position.x -= dir * 1.5
		await wait(1)
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	await wait(14)
	# the musket stays in the fork; the rapier comes out with a salute
	rest["musket"] = true
	a.musket_away = true
	a.set_pose("crit_ready")
	a.glint = 1.0
	await wait(12)
	a.set_pose("ready")
	await wait(4)
	# advance, advance...
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var x0 := a.position.x
	var steps := 3
	for k in steps:
		var sx2 := a.position.x
		var ex := lerpf(x0, tx, float(k + 1) / steps)
		for i in 5:
			var f := float(i + 1) / 5.0
			a.position.x = lerpf(sx2, ex, f)
			a.position.y = GROUND - sin(f * PI) * 3.0
			a.set_pose("ready", {"stance": 6.0 + 5.0 * f})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position + Vector2(dir * 6, 0))
		await wait(3)
	# ...and the flurry
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"echo": 2})
		fx.append({"type": "streak", "p": a.position + Vector2(dir * 24, -21 + (k - 1) * 3), "len": 22.0, "life": 1.0, "age": 0.0})
		if k < 2:
			_light_hit(a, d)
		await wait(4)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	rest["life"] = 0.0
	a.musket_away = false
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Musketeer close critical: the cape whirls off his shoulders over the foe's
## head; while they fight free of it, a riposte flurry, a beat on their blade,
## and the finishing thrust. Then a bow with the hat swept off.
func anim_cape_riposte(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(6)
	a.cape = false
	var cl := {"type": "cloth", "p": a.position + Vector2(-dir * 2, -24), "col": a.pal["coat"], "life": 1.0, "age": 0.0}
	fx.append(cl)
	var c0: Vector2 = cl["p"]
	var c1 := d.position + Vector2(0, -34)
	a.set_pose("slash", {"noweapon": false})
	for i in 10:
		var f := float(i + 1) / 10.0
		cl["p"] = c0.lerp(c1, f) - Vector2(0, sin(f * PI) * 12.0)
		await wait(1)
	d.set_pose("ready", {"arm": -100, "sword": -120, "lean": -10})
	d.flash = 0.3
	for k in 3:
		a.set_pose("thrust_wind")
		await wait(3)
		a.set_pose("thrust", {"echo": 2})
		_light_hit(a, d)
		cl["p"] = c1 + Vector2(rng.randf_range(-2, 2), rng.randf_range(-1, 1))
		await wait(4)
	# the beat: rapier knocks the foe's blade aside in a spray of sparks
	a.set_pose("slash_up", {"echo": 1})
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 8, -24), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
			"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	shake = 2.0
	await wait(8)
	# the cape slides off; the finishing thrust
	cl["fall"] = true
	cl["v"] = Vector2(dir * 20, 0)
	a.set_pose("thrust_wind")
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3})
	fx.append({"type": "streak", "p": a.position + Vector2(dir * 26, -21), "len": 28.0, "life": 1.0, "age": 0.0})
	fx.append({"type": "cut", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(16)
	# a bow, hat in hand
	a.set_pose("ready", {"doff": true, "lean": 26, "crouch": 3, "arm": 120, "sword": 150})
	await wait(30)
	a.set_pose("ready")
	cl["life"] = 0.0
	a.cape = true
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Night lady far critical: night falls and a crescent moon rises; bats burst
## from behind her and swarm the foe; her whip snakes out and wraps round them,
## she hauls them in stumbling, and a last crack sends them flying.
func anim_moonlit_lash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var moon: Dictionary = await _nightfall()
	# the bats: out from behind her skirts, a fluttering stream at the foe
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0, "kiss": true, "blow": 1.0})
	var bats := []
	for i in 8:
		var b := {"type": "bat", "p": a.position + Vector2(-dir * 4, -16), "flap": rng.randf() * TAU, "life": 1.0, "age": 0.0}
		bats.append(b)
		fx.append(b)
	var src := a.position + Vector2(-dir * 4, -16)
	var dst := d.position + Vector2(-dir * 2, -22)
	for fr in 40:
		for i in bats.size():
			var f := clampf((fr - i * 2.5) / 22.0, 0.0, 1.0)
			var b: Dictionary = bats[i]
			var wob := sin(f * PI * 3.0 + i) * (6.0 + i)
			if f >= 1.0:
				# swirl past the foe and away into the night sky
				b["p"] += Vector2(dir * 1.5, -2.6)
			else:
				b["p"] = src.lerp(dst, f) + Vector2(0, -sin(f * PI) * (16.0 + i * 3.0) + wob)
		if fr in [14, 20, 26]:
			_light_hit(a, d)
			d.set_pose("hurt")
		await wait(1)
	for b in bats:
		b["life"] = 0.0
	d.set_pose("ready")
	# the lash: whip coils back, snakes out and wraps round the foe
	a.set_pose("windup")
	await wait(8)
	for i in 4:
		a.set_pose("slash", {"lash": 0.4 + 0.15 * i, "wlen": 34.0 + i * 12.0, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_text_pop("CRACK!", d.position + Vector2(-12, -48), Color(1, 0.6, 0.8))
	_light_hit(a, d)
	await wait(10)
	# haul them in: she leans back on the whip and they stumble toward her
	var x0 := d.position.x
	var x1 := a.position.x + dir * 54.0
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position.x = lerpf(x0, x1, 1.0 - pow(1.0 - f, 2.0))
		d.set_pose("hurt", {"lean": 18})
		a.set_pose("ready", {"lean": -18, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
		if i % 4 == 0:
			_dust(d.position)
		await wait(1)
	# let go, wind up overhead, and the finishing crack
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0})
	d.set_pose("ready")
	await wait(6)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(22)
	a.set_pose("ready")
	await _nightlift(moon)
	a.stance = "neutral"


## Night lady close critical: the whip wraps round the foe and with a pull she
## twirls them like a dance partner; dizzy, they get a blown kiss, a rose that
## bursts into petals, and a last crack of the whip.
func anim_midnight_waltz(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var moon: Dictionary = await _nightfall()
	# a quick flick: the whip wraps round them
	a.set_pose("lowwind")
	await wait(6)
	for i in 2:
		a.set_pose("slash_up", {"lash": 0.5 + 0.25 * i})
		await wait(1)
	a.set_pose("slash_up", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(8)
	# the twirl: a pull, and the foe spins round and round, unwinding
	var big := d.mounted or d.bear or d.wolf or d.dragon or d.elephant
	var dface := d.facing
	for i in 18:
		a.set_pose("ready", {"lean": -14, "stance": 9, "arm": 140 - i * 4, "sword": 160, "wrap": _wrap_pt(a, d)})
		if not big and i % 3 == 0:
			d.facing = -d.facing
			_rose_petals(d.position + Vector2(0, -20), 2)
		elif big:
			d.position.x += (1.5 if i % 2 == 0 else -1.5)
		d.set_pose("hurt", {"lean": 4, "hair": 6})
		await wait(1)
	d.facing = dface
	a.set_pose("ready", {"lash": 0.0})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	d.set_pose("ready", {"lean": -6})
	# step back and blow a kiss: a rose flies from her fingers
	var bx0 := a.position.x
	for i in 8:
		a.position.x = lerpf(bx0, bx0 - dir * 12.0, float(i + 1) / 8.0)
		a.set_pose("ready", {"kiss": true, "blow": 0.0})
		await wait(1)
	await wait(8)
	a.set_pose("ready", {"kiss": true, "blow": 1.0, "lean": 18})
	var rose := {"type": "rose", "p": a.position + Vector2(dir * 10, -22), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rose)
	var r0: Vector2 = rose["p"]
	var r1 := d.position + Vector2(-dir * 2, -22)
	for i in 12:
		var f := float(i + 1) / 12.0
		rose["p"] = r0.lerp(r1, f) - Vector2(0, sin(f * PI) * 8.0)
		rose["spin"] = f * TAU * 2.0
		await wait(1)
	rose["life"] = 0.0
	_rose_petals(r1, 16)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(10)
	# the finishing crack
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	_rose_petals(d.position + Vector2(0, -24), 10)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(24)
	a.set_pose("ready")
	await _nightlift(moon)
	a.stance = "neutral"


## Lizardfolk far critical: a hiss and a flick of the tongue, then she drops
## to all fours and scuttles across the field, leaps jaws-first onto the foe
## and clamps on in a death roll before letting go with a final bite.
func anim_swamp_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"tongue": true, "jaw": 0.35, "tail": 0.6})
	_text_pop("HSSSS!", a.position + Vector2(-14, -48), Color(0.6, 1.0, 0.5))
	await wait(18)
	# scuttle on all fours, body wriggling, tail swinging
	var tx := d.position.x - dir * (_reach(a, d) + 10.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"lean": 72, "crouch": 8, "stance": 6 if k % 2 == 0 else 13, "arm": 95 if k % 2 == 0 else 70,
			"sword": 100, "rot": 3.0 if k % 2 == 0 else -3.0, "tail": 0.4, "jaw": 0.3})
		if k % 2 == 0:
			_dust(a.position + Vector2(-dir * 4, 0))
		k += 1
		await wait(1)
	# the leap, jaws wide
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 9:
		var f := float(i + 1) / 9.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 16.0
		a.set_pose("slash", {"jaw": 1.0, "tail": 0.8})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"jaw": 0.0, "tail": 0.5})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(6)
	# the death roll: clamped on, both spin over
	var spin := not _hefty(d)
	for r in 2:
		for i in 10:
			var ang := float(i + 1) / 10.0 * 360.0
			a.set_pose("slash", {"jaw": 0.0, "rot": ang * dir, "tail": 1.0})
			if spin:
				d.set_pose("hurt", {"rot": ang * dir})
			else:
				d.position.x += 1.5 if i % 2 == 0 else -1.5
			if i % 3 == 0:
				fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), -2), "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(40, 110)),
					"col": Color(0.55, 0.45, 0.3), "life": 1.0, "age": 0.0})
			await wait(1)
		_light_hit(a, d)
		shake = 3.0
	# let go with one last snap
	d.set_pose("hurt")
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"jaw": 1.0, "echo": 2})
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0, "echo": 2})
	_bite_fx(d)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lizardfolk close critical: a venomous bite that turns the foe sickly green,
## a spin that brings the tail cracking round across them, and a last bite
## full of venom.
func anim_venom_fang(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"tongue": true, "jaw": 0.35})
	await wait(12)
	# the venom bite
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash")
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0})
	_bite_fx(d)
	_venom(d.position + Vector2(-dir * 4, -20), 10)
	_light_hit(a, d)
	d.modulate = Color(0.6, 1.0, 0.55)
	d.set_pose("hurt")
	await wait(14)
	# spin: the tail comes round and lashes across them
	for i in 3:
		a.facing = -a.facing
		a.set_pose("ready", {"tail": 0.6 + i * 0.2, "lean": 20})
		await wait(2)
	a.facing = -dir
	a.set_pose("slash", {"tail": 1.0, "lean": 30, "jaw": 0.2})
	_arc(a, -60, 90, 26, Color(0.7, 1.0, 0.6))
	_light_hit(a, d)
	shake = 3.0
	_knock(d, _away(a, d), 4.0)
	await wait(10)
	a.facing = dir
	a.set_pose("ready", {"tongue": true, "jaw": 0.3})
	await wait(8)
	# the last bite, dripping venom
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"jaw": 1.0, "echo": 2})
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x += dir * 6.0
	await wait(2)
	a.set_pose("slash", {"jaw": 0.0, "echo": 2})
	_bite_fx(d)
	_venom(d.position + Vector2(-dir * 4, -20), 16)
	impact(a, d, true)
	for i in 20:
		d.modulate = Color(0.6, 1.0, 0.55).lerp(Color.WHITE, float(i + 1) / 20.0)
		await wait(1)
	d.modulate = Color.WHITE
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Goblin far critical: cackling, he lights a round bomb and lobs it; while the
## foe reels in the blast and the soot, he scurries in and hacks away in a
## frenzy, ending with a leaping two-handed chop.
func anim_bomb_and_bash(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HEHEHE!", a.position + Vector2(-14, -40), Color(0.8, 1.0, 0.4))
	var bomb := {"type": "bomb", "p": a.position + Vector2(-dir * 6, -16), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(bomb)
	a.set_pose("windup")
	for i in 14:
		bomb["p"] = a.position + Vector2(-dir * 7, -24 + sin(i * 0.8) * 1.0)
		if i % 2 == 0:
			_fuse_spark(bomb)
		await wait(1)
	# the lob
	a.set_pose("slash", {"noweapon": false})
	var b0: Vector2 = bomb["p"]
	var b1 := d.position + Vector2(-dir * 4, -3)
	for i in 18:
		var f := float(i + 1) / 18.0
		bomb["p"] = b0.lerp(b1, f) - Vector2(0, sin(f * PI) * 40.0)
		bomb["spin"] = f * TAU * 2.0
		_fuse_spark(bomb)
		await wait(1)
	for i in 5:
		_fuse_spark(bomb)
		await wait(1)
	# BOOM
	bomb["life"] = 0.0
	var bp: Vector2 = b1
	flash = 1.0
	shake = 6.0
	for i in 22:
		fx.append({"type": "spark", "p": bp, "v": Vector2.from_angle(rng.randf_range(-PI, 0)) * rng.randf_range(60, 200),
			"col": Color(1, rng.randf_range(0.4, 0.9), 0.15), "life": 1.0, "age": 0.0})
	for i in 6:
		fx.append({"type": "puff", "p": bp + Vector2(rng.randf_range(-10, 10), -rng.randf_range(0, 12)),
			"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 50)), "r": rng.randf_range(2.5, 4.0),
			"life": 0.7, "age": 0.0})
	_text_pop("BOOM!", bp + Vector2(-12, -42), Color(1, 0.7, 0.3))
	_light_hit(a, d)
	d.modulate = Color(0.45, 0.42, 0.42)
	d.set_pose("hurt")
	await wait(14)
	# scurry in on quick little feet
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(1)
	# the frenzy
	for i in 4:
		a.set_pose("windup" if i % 2 == 0 else "lowwind")
		await wait(2)
		a.set_pose("slash" if i % 2 == 0 else "slash_up", {"echo": 1})
		_arc(a, -110 if i % 2 == 0 else 80, 70 if i % 2 == 0 else -90, 18, Color.WHITE)
		_light_hit(a, d)
		await wait(3)
	# the leaping chop
	var y0 := a.position.y
	for i in 7:
		var f := float(i + 1) / 7.0
		a.position.y = y0 - sin(f * PI * 0.5) * 14.0
		a.set_pose("windup", {"lean": -14})
		await wait(1)
	a.glint = 1.0
	for i in 3:
		a.position.y = lerpf(y0 - 14.0, y0, float(i + 1) / 3.0)
		a.set_pose("slash", {"echo": 2})
		await wait(1)
	a.position.y = y0
	_arc(a, -110, 75, 24, Color.WHITE)
	impact(a, d, true)
	await wait(4)
	for i in 16:
		d.modulate = Color(0.45, 0.42, 0.42).lerp(Color.WHITE, float(i + 1) / 16.0)
		await wait(1)
	d.modulate = Color.WHITE
	await wait(6)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


func _fuse_spark(bomb: Dictionary) -> void:
	var fp: Vector2 = bomb["p"] + Vector2.from_angle(float(bomb["spin"]) - PI * 0.5) * 3.5
	fx.append({"type": "spark", "p": fp, "v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 60)),
		"col": Color(1, rng.randf_range(0.6, 1.0), 0.3), "life": 0.6, "age": 0.0})


## Goblin close critical: he springs up onto the foe's head and hacks away at
## them from there, brings the axe down two-handed, then backflips off and
## lands with a cheeky taunt.
func anim_head_hacker(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var top := GROUND - (50.0 if d.mounted else (40.0 if d.bear or d.dragon else 33.0))
	var x0 := a.position.x
	var x1 := d.position.x - dir * 2.0
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = lerpf(GROUND, top, f) - sin(f * PI) * 18.0
		a.set_pose("jump", {"rot": -f * 30.0 * dir})
		await wait(1)
	a.position.y = top
	a.set_pose("crouch_low")
	d.set_pose("hurt", {"lean": -10})
	d.flash = 0.5
	shake = 2.0
	await wait(6)
	# hack, hack, hack
	for i in 3:
		a.set_pose("windup", {"crouch": 7})
		await wait(3)
		a.set_pose("slash", {"crouch": 7, "lean": 50, "echo": 1})
		_light_hit(a, d)
		d.position.x += 2.0 if i % 2 == 0 else -2.0
		await wait(3)
	# the big two-handed chop
	a.set_pose("windup", {"crouch": 4, "lean": -16})
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"crouch": 7, "lean": 60, "echo": 3})
	impact(a, d, true)
	await wait(6)
	# backflip off, and a taunt
	var bx0 := a.position.x
	var bx1 := d.position.x - dir * 36.0
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(bx0, bx1, f)
		a.position.y = lerpf(top, GROUND, f) - sin(f * PI) * 20.0
		a.set_pose("jump", {"rot": -f * 360.0 * dir})
		await wait(1)
	a.position.y = GROUND
	_dust(a.position)
	a.set_pose("crit_ready", {"lean": -6})
	_text_pop("NYEH!", a.position + Vector2(-10, -38), Color(0.8, 1.0, 0.4))
	await wait(20)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bear rider far critical: the bear rears up roaring, drops to all fours and
## charges; it crashes in jaws first, and the rider drives the spear home over
## its head.
func anim_ursine_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("ready", {"rear": -34.0 * (i + 1) / 8.0, "maw": 1.0})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 36, -54), "facing": dir, "life": 1.0, "age": 0.0})
	shake = 3.0
	await wait(20)
	for i in 4:
		a.set_pose("ready", {"rear": -34.0 * (1.0 - float(i + 1) / 4.0), "maw": 0.6})
		await wait(1)
	shake = 3.5
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(4)
	# the charge
	var tx := d.position.x - dir * (_reach(a, d) - 6.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 10.0)
		a.set_pose("thrust_wind", {"gallop": true, "maw": 0.7})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 10, 0))
		k += 1
		await wait(1)
	# jaws first...
	a.set_pose("thrust_wind", {"maw": 1.0, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(6)
	# ...and the spear driven home
	a.glint = 1.0
	a.set_pose("thrust", {"maw": 0.4, "lunge": 8, "echo": 3})
	_streak_fx(a.position + Vector2(dir * 34, -36), 34.0)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bear rider close critical: the bear rears and slams its forepaws down on the
## foe, then bites; the rider whirls the spear overhead and plunges it down.
func anim_maul_and_spear(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 8:
		a.set_pose("ready", {"rear": -30.0 * (i + 1) / 8.0, "maw": 1.0})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 34, -52), "facing": dir, "life": 1.0, "age": 0.0})
	shake = 2.5
	await wait(12)
	# the slam
	for i in 3:
		a.set_pose("ready", {"rear": -30.0 * (1.0 - float(i + 1) / 3.0), "maw": 0.8, "lunge": 4.0 * (i + 1) / 3.0})
		await wait(1)
	shake = 6.0
	_dust(d.position + Vector2(-dir * 10, 0))
	_dust(d.position + Vector2(dir * 6, 0))
	_claw_fx(a, d, true)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	# the bite
	a.set_pose("ready", {"maw": 1.0, "lunge": 8})
	await wait(3)
	a.set_pose("ready", {"maw": 0.0, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	await wait(8)
	# the rider whirls the spear and plunges it down
	for i in 10:
		a.set_pose("ready", {"arm": -60, "sword": -90 + (i + 1) * 72, "echo": 1, "maw": 0.3})
		await wait(1)
	a.set_pose("windup", {"maw": 0.3})
	a.glint = 1.0
	await wait(6)
	a.set_pose("plunge", {"echo": 3, "maw": 0.8, "lunge": 6})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gold coins flung from p: they spin, arc, bounce on the floor and fade.
func _coins(p: Vector2, n: int, vx: float, vy: float) -> void:
	for i in n:
		fx.append({"type": "coin", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
			"v": Vector2(vx * rng.randf_range(0.6, 1.3) + rng.randf_range(-30, 30), vy * rng.randf_range(0.7, 1.2)),
			"spin": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0})


## Merchant far critical: a fistful of gold flung high over the foe, whose
## eyes follow it ("?!"), and while they gawp he charges and comes down on
## them with the axe; the coins jump off the floor with the blow.
func anim_gold_rush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup", {"sack": true})
	await wait(8)
	a.set_pose("slash_up", {"sack": true})
	_text_pop("CATCH!", a.position + Vector2(dir * 8 - 14, -52), Color(1.0, 0.85, 0.4))
	var dx := absf(d.position.x - a.position.x)
	_coins(a.position + Vector2(dir * 6, -30), 14, dir * dx * 1.1, -170.0)
	await wait(14)
	d.set_pose("idle")
	_text_pop("OOH!", d.position + Vector2(-14, -52), Color(1, 1, 1))
	await wait(16)
	var tx := d.position.x - dir * (_reach(a, d) + 14.0)
	a.trail = true
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash")
		await wait(1)
	var x0 := a.position.x
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = x0 + dir * f * 14.0
		a.position.y = GROUND - sin(f * PI * 0.8) * 22.0
		a.set_pose("windup")
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.position.y = GROUND
	a.trail = false
	_arc(a, -110, 75, 25, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	_coins(d.position + Vector2(0, -2), 10, 0.0, -150.0)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Merchant close critical: a swing of the heavy money sack bursts it over
## the foe's head in a shower of gold, then the axe comes down: "SOLD!"
func anim_hard_bargain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind", {"sack": true})
	await wait(10)
	a.set_pose("slash_up", {"sack": true})
	_light_hit(a, d)
	d.set_pose("hurt")
	_coins(d.position + Vector2(-dir * 4, -30), 16, dir * 60.0, -140.0)
	shake = 2.5
	await wait(16)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 75, 25, Color(1.0, 0.9, 0.5))
	impact(a, d, true)
	_text_pop("SOLD!", a.position + Vector2(dir * 10 - 14, -56), Color(1.0, 0.85, 0.4))
	for i in 3:
		_coins(Vector2(d.position.x + rng.randf_range(-20, 20), -10.0), 4, 0.0, 40.0)
		await wait(4)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## The miko's paper talisman (ofuda): a small white slip with red script.
func _ofuda(p: Vector2) -> Dictionary:
	var o := {"type": "ofuda", "p": p, "rot": rng.randf_range(-0.4, 0.4), "glow": 0.0, "life": 1.0, "age": 0.0}
	fx.append(o)
	return o


## Miko critical (scene 3): she draws slowly while six talismans circle her;
## they fall in behind the arrow, and it flies as a shaft of white light.
func anim_sacred_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("aim", {"draw": 0.3})
	var c := a.position + Vector2(0, -24)
	var slips := []
	for i in 6:
		slips.append(_ofuda(c))
	for k in 36:
		for i in 6:
			var an := k * 0.18 + i * TAU / 6.0
			slips[i]["p"] = c + Vector2(cos(an) * 16.0, sin(an) * 7.0)
			slips[i]["rot"] = sin(an) * 0.4
		if k == 18:
			a.set_pose("aim")
			a.glint = 1.0
		await wait(1)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	flash = 0.8
	var from := a.position + Vector2(dir * 18, -19)
	var to := d.position + Vector2(-dir * 4, -20)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "power": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(4, int(absf(to.x - from.x) / 11.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		_streak_fx(w["p"] - Vector2(dir * 12, 0), 28.0)
		for j in 6:
			var lag := clampf(float(i + 1) / n - (j + 1) * 0.08, 0.0, 1.0)
			slips[j]["p"] = from.lerp(to, lag) + Vector2(0, sin(i * 0.8 + j) * 3.0)
		await wait(1)
	w["life"] = 0.0
	for o in slips:
		o["life"] = 0.0
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	_holy_sparks(d.position + Vector2(0, -20), 14)
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Miko critical (scene 4): three talismans flicked across one by one stick to
## the foe; two sharp claps, and they flare and burst in purifying light.
func anim_purification(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var slips := []
	var spots := [Vector2(-dir * 3, -26), Vector2(dir * 1, -18), Vector2(-dir * 1, -32)]
	for k in 3:
		a.set_pose("slash", {"draw": 0.0, "nock": false})
		var from := a.position + Vector2(dir * 10, -24)
		var o := _ofuda(from)
		slips.append(o)
		for i in 8:
			o["p"] = from.lerp(d.position + spots[k], float(i + 1) / 8.0)
			o["rot"] += 0.6
			await wait(1)
		o["rot"] = rng.randf_range(-0.3, 0.3)
		_light_hit(a, d)
		d.set_pose("hurt")
		a.set_pose("ready")
		await wait(6)
	await _tween_dim(0.55, 8)
	for k in 2:
		a.set_pose("ready", {"arm": -30, "sword": 80})
		await wait(6)
		a.set_pose("ready")
		_text_pop("CLAP", a.position + Vector2(-8, -48 - k * 8), Color(1, 1, 1))
		flash = 0.3
		for o in slips:
			o["glow"] = 0.5 + k * 0.5
		await wait(10)
	for o in slips:
		o["life"] = 0.0
	flash = 1.0
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -24), "life": 1.0, "age": 0.0})
	for k in 3:
		_holy_sparks(d.position + spots[k], 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Elder far critical: he hobbles forward, one creaking step at a time, stops,
## straightens with a crack of the back... and is suddenly everywhere at once:
## three blinding strikes from all sides and a bonk on the crown. Then he
## stoops again and coughs.
func anim_spry_after_all(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 3:
		a.set_pose("ready", {"lean": 16, "stance": 3})
		await wait(8)
		a.position.x += dir * 4.0
		a.set_pose("ready", {"lean": 14, "stance": 6})
		await wait(10)
	a.set_pose("idle", {"lean": -6})
	_text_pop("CRACK", a.position + Vector2(-12, -48), Color(1, 0.9, 0.7))
	shake = 1.5
	await wait(16)
	a.glint = 1.0
	a.trail = true
	var spots := [d.position.x - dir * 28.0, d.position.x + dir * 28.0, d.position.x - dir * 26.0]
	for k in 3:
		var tx: float = spots[k]
		var x0 := a.position.x
		for i in 4:
			a.position.x = lerpf(x0, tx, float(i + 1) / 4.0)
			a.set_pose("crit_dash")
			await wait(1)
		a.facing = 1 if d.position.x > a.position.x else -1
		a.set_pose("slash" if k % 2 == 0 else "slash_up", {"echo": 2})
		_light_hit(a, d)
		d.set_pose("hurt")
		await wait(4)
	a.facing = dir
	var x1 := a.position.x
	for i in 8:
		a.position.y = GROUND - sin(float(i + 1) / 8.0 * PI * 0.5) * 22.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("plunge", {"echo": 3})
	a.position.y = GROUND
	a.trail = false
	impact(a, d, true)
	_text_pop("BONK", d.position + Vector2(-10, -54), Color(1, 1, 0.8))
	await wait(22)
	a.set_pose("idle")
	await wait(10)
	_text_pop("COUGH", a.position + Vector2(-12, -46), Color(0.85, 0.85, 0.85))
	a.position.x = x1
	await wait(18)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Elder close critical: very, very slowly he extends the staff and touches
## the foe's brow ("TAP.")... a long silence... and then the blow lands all at
## once, rings of force throwing them back.
func anim_one_tap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 30:
		var f := float(i + 1) / 30.0
		a.set_pose("thrust_wind" if f < 0.3 else "thrust", {"lean": lerpf(12.0, 4.0, f)})
		await wait(1)
	var tp := d.position + Vector2(-dir * 2, -34)
	fx.append({"type": "spark", "p": tp, "v": Vector2.ZERO, "col": Color(1, 1, 1), "life": 1.0, "age": 0.0})
	_text_pop("TAP.", a.position + Vector2(dir * 10 - 8, -52), Color(1, 1, 1))
	await wait(40)
	a.set_pose("ready")
	await wait(6)
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": tp, "r": 3.0 + j * 5.0, "sp": 120.0 + j * 30.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(1.0, 0.95, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_knock(d, dir, 16.0)
	await wait(28)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gnome far critical: a giant toadstool pops out of the ground ("POP"); he
## hops onto its cap, sinks it flat, and it flings him ("BOING!") in a high
## arc clear across, to come down axe-first on the foe.
func anim_toadstool_bounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var mp := a.position + Vector2(dir * 24, 0)
	var ts := {"type": "toadstool", "p": mp, "grow": 0.0, "squash": 0.0, "life": 1.0, "age": 0.0}
	fx.append(ts)
	_dust(mp)
	for i in 8:
		var g := float(i + 1) / 8.0
		ts["grow"] = g + sin(g * PI) * 0.2
		await wait(1)
	ts["grow"] = 1.0
	_text_pop("POP", mp + Vector2(-8, -36), Color(1, 0.6, 0.6))
	await wait(12)
	# hop up onto the cap
	var x0 := a.position.x
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.x = lerpf(x0, mp.x, f)
		a.position.y = GROUND - sin(f * PI) * 12.0 - f * 20.0
		a.set_pose("jump")
		await wait(1)
	# sink the cap flat...
	for i in 5:
		ts["squash"] = float(i + 1) / 5.0
		a.position.y = GROUND - 20.0 + float(ts["squash"]) * 5.0
		a.set_pose("crouch_low")
		await wait(1)
	await wait(4)
	_text_pop("BOING!", mp + Vector2(-16, -48), Color(1, 0.9, 0.5))
	shake = 2.0
	# ...and it flings him across
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var x1 := a.position.x
	var y1 := a.position.y
	a.trail = true
	a.glint = 1.0
	for i in 22:
		var f := float(i + 1) / 22.0
		ts["squash"] = maxf(0.0, 1.0 - f * 3.0)
		a.position.x = lerpf(x1, tx, f)
		a.position.y = lerpf(y1, GROUND, f) - sin(f * PI) * 60.0
		if f < 0.75:
			a.set_pose("windup")
		else:
			a.set_pose("plunge", {"echo": 3})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	_arc(a, -110, 75, 22, Color(1, 0.9, 0.6))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	# the toadstool sinks back into the ground
	for i in 8:
		ts["grow"] = 1.0 - float(i + 1) / 8.0
		await wait(1)
	ts["life"] = 0.0
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gnome close critical: he goes perfectly still, like a garden ornament.
## The foe leans in for a closer look ("...") and he springs: "BOO!", a chop
## to the shins and a leaping, rising cleave.
func anim_lawn_ornament(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 0, "crouch": 0, "stance": 3, "arm": 80, "sword": -60})
	await wait(16)
	_text_pop("...", d.position + Vector2(-6, -54), Color(1, 1, 1))
	await wait(18)
	for i in 12:
		d.set_pose("ready", {"lean": 14.0 + i * 1.5})
		await wait(1)
	await wait(14)
	_text_pop("BOO!", a.position + Vector2(dir * 6 - 10, -44), Color(1, 0.6, 0.5))
	d.set_pose("hurt")
	shake = 2.0
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash", {"echo": 2})
	_light_hit(a, d)
	_sparks(d.position + Vector2(-dir * 4, -8), dir, 3)
	await wait(6)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(5)
	a.trail = true
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position.y = GROUND - sin(f * PI) * 26.0
		a.set_pose("slash_up", {"echo": 3})
		if i == 2:
			_arc(a, 80, -100, 22, Color(1, 0.9, 0.6))
			impact(a, d, true)
			_toss_up(d, 18.0, 22)
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	_dust(a.position)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird archer far critical: the bird screeches and leaps, wings beating, and
## hangs at the top of the jump while the rider looses down from the sky, two
## quick shafts and one glowing one, before they glide back to earth.
func anim_skyfall_volley(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color(a.pal["horse"]).lightened(0.2)
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"flare": (i + 1) / 6.0, "rear": -10.0 * (i + 1) / 6.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	shake = 2.0
	_feathers(a.position + Vector2(-dir * 2, -32), 6, plume)
	await wait(16)
	# the leap
	_dust(a.position)
	a.trail = true
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.y = GROUND - sin(f * PI * 0.5) * 46.0
		a.set_pose("aim", {"tuck": true, "flare": 0.5 + 0.5 * sin(f * TAU * 2.0), "draw": 0.3, "sword": 20})
		await wait(1)
	a.trail = false
	a.glint = 1.0
	# hanging in the air, loosing down
	for j in 3:
		for i in 5:
			a.position.y = GROUND - 46.0 + sin(i * PI / 2.5) * 2.0
			a.set_pose("aim", {"tuck": true, "flare": 0.5 + 0.5 * sin(i * PI / 2.5), "draw": 0.6, "sword": 25})
			await wait(1)
		a.set_pose("aim", {"tuck": true, "flare": 1.0, "draw": 0.0, "nock": false, "sword": 25})
		if j < 2:
			_loose(a, d, false)
		else:
			flash = 0.6
			await _loose(a, d, true)
			_feathers(a.position + Vector2(0, -30), 5, plume)
		await wait(4)
	# glide back down
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position.y = lerpf(GROUND - 46.0, GROUND, f * f)
		a.set_pose("ready", {"flare": 1.0 - f * 0.7, "tuck": f < 0.8})
		await wait(1)
	a.position.y = GROUND
	shake = 2.0
	_dust(a.position)
	await wait(20)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird archer close critical: the bird darts in and flares its wings in the
## foe's face in a burst of feathers; it wheels back out of reach, and the
## rider shoots through the drifting cloud, once quick and once true.
func anim_feather_veil(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color(a.pal["horse"]).lightened(0.2)
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("ready", {"gallop": true, "lean": 6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.trail = false
	for i in 4:
		a.set_pose("ready", {"flare": (i + 1) / 4.0, "rear": -8.0 * (i + 1) / 4.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	_feathers(d.position + Vector2(-dir * 6, -30), 16, plume)
	_light_hit(a, d)
	d.set_pose("hurt")
	shake = 2.0
	await wait(8)
	# wheel back out of reach, the bow coming up
	var x0 := a.position.x
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = x0 - dir * f * 34.0
		a.set_pose("aim", {"gallop": true, "draw": 0.4, "flare": 0.6 * (1.0 - f)})
		await wait(1)
	a.glint = 1.0
	a.set_pose("aim", {"draw": 0.6})
	await wait(8)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	await _loose(a, d, false)
	await wait(6)
	a.set_pose("aim", {"draw": 0.7})
	await wait(10)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	flash = 0.6
	await _loose(a, d, true)
	_feathers(d.position + Vector2(0, -28), 6, plume)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Zulu warrior far critical: three heavy beats of the spear haft on the
## cowhide shield ("DUM"), then the charge: two great horns of force sweep
## round to pin the foe, the shield slams into them, and the iklwa goes in.
func anim_horns_of_the_buffalo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for j in 3:
		a.set_pose("ready", {"arm": -60, "sword": -100, "bash": 0.2})
		await wait(6)
		a.set_pose("ready", {"arm": 50, "sword": 150, "bash": 0.5})
		var sp := a.position + Vector2(dir * 8, -24)
		fx.append({"type": "soundring", "p": sp, "r": 3.0, "sp": 70.0 + j * 20.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(1.0, 0.9, 0.7), "life": 1.0, "age": 0.0})
		_text_pop("DUM", a.position + Vector2(dir * 10 - 8 + j * 3, -50 - j * 6), Color(1, 0.9, 0.7))
		shake = 1.5 + j * 0.8
		await wait(8)
	await wait(6)
	# the horns close round the foe
	var hc := d.position + Vector2(0, -22)
	for s2 in [-1, 1]:
		fx.append({"type": "arc", "c": hc, "facing": dir * s2, "from": -160.0, "to": 20.0, "r": 30.0,
			"col": Color(1.0, 0.85, 0.55), "life": 1.0, "age": 0.0})
	d.set_pose("hurt")
	await wait(8)
	# the charge, shield first
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"bash": 0.6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k += 1
		await wait(1)
	a.set_pose("ready", {"bash": 1.0, "lean": 24})
	_light_hit(a, d)
	_knock(d, dir, 3.0)
	shake = 3.0
	await wait(5)
	a.set_pose("thrust_wind", {"bash": 0.6})
	a.glint = 1.0
	await wait(6)
	a.set_pose("thrust", {"echo": 3, "bash": 0.3})
	a.trail = false
	impact(a, d, true)
	shake = 5.0
	_dust(d.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Zulu warrior close critical: the edge of the tall shield hooks behind the
## foe's guard and wrenches it aside, and the short stabbing spear drives into
## the opening under the arm; then he steps back behind the shield.
func anim_shield_hook(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"bash": 1.0, "lean": 22})
	_light_hit(a, d)
	d.set_pose("hurt")
	shake = 2.0
	await wait(5)
	# the wrench: shield swept aside, the foe pulled off balance
	for i in 6:
		var f := float(i + 1) / 6.0
		a.set_pose("ready", {"bash": 1.0 - f * 0.9, "lean": 22.0 - f * 18.0})
		await wait(1)
	_knock(d, -dir, 3.0)
	d.set_pose("dodge")
	a.set_pose("thrust_wind", {"bash": 0.0})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3, "bash": 0.2})
	impact(a, d, true)
	shake = 4.5
	await wait(14)
	# withdraw the blade and step back behind the shield
	var x0 := a.position.x
	for i in 6:
		a.position.x = x0 - dir * (i + 1) * 1.0
		a.set_pose("ready", {"bash": 0.5})
		await wait(1)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A figure-space point on the ground just in front of d's feet, for the
## whip to crack at (off: pixels further toward or past them).
func _feet_pt(a: Fighter, d: Fighter, off: float) -> Vector2:
	return Vector2((d.position.x - a.position.x) * a.facing - 6.0 + off, d.position.y - 1.0 - a.position.y) / Fighter.S


## A startled little hop, no landing shake.
func _hop(d: Fighter, height: float, frames: int) -> void:
	var y0 := GROUND
	for i in frames:
		var k := float(i + 1) / frames
		d.position.y = y0 - sin(k * PI) * height
		d.set_pose("jump" if k < 0.8 else "ready")
		await wait(1)
	d.position.y = y0


## Mistress far critical: she walks in, unhurried; the whip cracks at the
## foe's feet once, twice, three times and they hop each time ("DANCE!");
## then she raises it overhead for the real blow.
func anim_make_them_dance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) + 8.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 2.5)
		a.set_pose("ready" if (k / 6) % 2 == 0 else "idle")
		k += 1
		await wait(1)
	a.set_pose("ready")
	await wait(8)
	for j in 3:
		a.set_pose("windup")
		await wait(5)
		var fp := _feet_pt(a, d, (j - 1) * 5.0)
		for i in 3:
			a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": fp})
			await wait(1)
		a.set_pose("slash", {"lash": 1.0, "aim": fp, "crack": true})
		await wait(1)
		var gp := _whip_tip(a)
		_sparks(gp, dir, 5)
		_dust(Vector2(gp.x, GROUND))
		shake = maxf(shake, 1.5)
		_text_pop("CRACK", Vector2(gp.x - 12, GROUND - 46 - j * 6), Color(1, 0.75, 0.8))
		_hop(d, 9.0, 10)
		await wait(4)
		a.set_pose("slash", {"lash": 0.8})
		await wait(8)
	_text_pop("DANCE!", a.position + Vector2(dir * 6 - 14, -54), Color(1, 0.6, 0.75))
	await wait(14)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(10)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(4)
	a.set_pose("slash", {"lash": 0.85})
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Mistress close critical: a low snap wraps the whip round the foe's ankles
## and a yank takes their feet out from under them; "KNEEL." A pause, and one
## precise crack.
func anim_kneel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(6)
	var fp := _feet_pt(a, d, 7.0)
	for i in 2:
		a.set_pose("slash_up", {"lash": 0.5 + 0.25 * i})
		await wait(1)
	a.set_pose("slash_up", {"wrap": fp})
	_light_hit(a, d)
	await wait(8)
	# the yank
	for i in 6:
		a.set_pose("ready", {"lean": -4.0 - i * 3.0, "stance": 10, "arm": 150, "sword": 170, "wrap": _feet_pt(a, d, 7.0)})
		await wait(1)
	d.set_pose("fallen")
	_knock(d, -dir, 3.0)
	shake = 3.0
	_dust(d.position)
	await wait(6)
	a.set_pose("ready", {"lash": 0.0})
	_text_pop("KNEEL.", a.position + Vector2(dir * 6 - 14, -54), Color(1, 0.6, 0.75))
	await wait(30)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kunoichi far critical: she whirls the weighted chain overhead, faster and
## faster, and lets it fly; it wraps round the foe, she hauls them in as she
## runs to meet them, and the sickle cuts across as they come together.
func anim_whirlwind_snare(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var ang := -90.0
	for i in 30:
		ang += 20.0 + i * 1.4
		a.set_pose("crit_ready", {"lash": 0.6, "wang": ang, "wlen": 20.0})
		await wait(1)
	a.set_pose("windup")
	await wait(4)
	for i in 4:
		a.set_pose("slash", {"lash": 0.4 + 0.15 * i, "wlen": 34.0 + i * 14.0, "echo": 1})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(8)
	# haul them in, running to meet them
	var ax0 := a.position.x
	var dx0 := d.position.x
	var meet := (ax0 + dx0) * 0.5
	a.trail = true
	for i in 12:
		var f := float(i + 1) / 12.0
		d.position.x = lerpf(dx0, meet + dir * 13.0, f * f)
		a.position.x = lerpf(ax0, meet - dir * 13.0, f)
		d.set_pose("hurt", {"lean": 18})
		a.set_pose("crit_dash", {"wrap": _wrap_pt(a, d)})
		if i % 4 == 0:
			_dust(d.position)
		await wait(1)
	a.trail = false
	a.glint = 1.0
	a.set_pose("windup", {"lash": 0.0})
	await wait(3)
	a.set_pose("slash", {"lash": 0.0})
	_arc(a, -110, 75, 20, Color(0.85, 0.9, 1.0))
	impact(a, d, true)
	shake = 4.0
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kunoichi close critical: a smoke bomb and she is gone; she steps out of a
## second cloud behind the foe, swings the weight into the back of their head
## ("CLONK"), hooks the sickle across, and vanishes back to where she stood.
func anim_shadow_sickle(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var hx := a.position.x
	await _crit_charge(a)
	a.set_pose("crouch_low", {"lash": 0.0})
	await wait(5)
	_smoke(a.position)
	a.alpha = 0.0
	shake = 1.0
	await wait(16)
	a.position.x = clampf(d.position.x + dir * 22.0, 20.0, W - 20.0)
	a.facing = -dir
	_smoke(a.position)
	a.set_pose("lowwind", {"lash": 0.0})
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(3)
	for i in 3:
		a.set_pose("slash_up", {"lash": 0.5 + 0.2 * i, "wlen": 26.0})
		await wait(1)
	a.set_pose("slash_up", {"lash": 1.0, "wlen": 26.0, "crack": true})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("CLONK", d.position + Vector2(-12, -50), Color(0.85, 0.9, 1.0))
	await wait(8)
	a.set_pose("windup", {"lash": 0.0})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"lash": 0.0})
	_arc(a, -110, 75, 20, Color(0.85, 0.9, 1.0))
	impact(a, d, true)
	await wait(20)
	_smoke(a.position)
	a.alpha = 0.0
	await wait(14)
	a.position.x = hx
	a.facing = dir
	_smoke(a.position)
	a.set_pose("ready")
	for i in 4:
		a.alpha = (i + 1) / 4.0
		await wait(1)
	await wait(14)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A temple bell tolling over the field: rings of bronze sound.
func _bell_toll(p: Vector2) -> void:
	for j in 3:
		fx.append({"type": "soundring", "p": p, "r": 4.0 + j * 6.0, "sp": 90.0 + j * 25.0, "dir": 0, "v": Vector2.ZERO,
			"col": Color(0.95, 0.75, 0.4), "life": 1.0, "age": 0.0})
	_text_pop("GONG", p + Vector2(-12, -8), Color(1.0, 0.85, 0.5))
	shake = maxf(shake, 2.5)


## Sohei far critical: a great temple bell tolls twice; he charges with the
## naginata whirling like a wheel, leaps, and brings it down in a great sweep.
func anim_bell_of_the_mountain(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 0})
	for j in 2:
		_bell_toll(a.position + Vector2(0, -66))
		await wait(22)
	a.set_pose("ready")
	await wait(4)
	var tx := d.position.x - dir * (_reach(a, d) + 8.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 7.0)
		a.set_pose("charge", {"arm": 40.0, "sword": float((k * 45) % 360)})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k += 1
		await wait(1)
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position.x += dir * 1.0
		a.position.y = GROUND - sin(f * PI * 0.5) * 18.0
		a.set_pose("windup")
		await wait(1)
	a.glint = 1.0
	await wait(2)
	a.position.y = GROUND
	a.trail = false
	a.set_pose("slash", {"echo": 3})
	_arc(a, -120, 80, 30, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	shake = 6.0
	_dust(d.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Sohei close critical: a low sweep at the legs that pops the foe off their
## feet, the naginata spun round twice like a water wheel, and a rising cut.
func anim_waterwheel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(5)
	a.set_pose("through", {"echo": 2, "sword": 25.0})
	_light_hit(a, d)
	_hop(d, 12.0, 14)
	await wait(6)
	for i in 16:
		a.set_pose("ready", {"arm": i * 45.0, "sword": i * 45.0 + 90.0})
		if i in [5, 11]:
			_light_hit(a, d)
			d.set_pose("hurt")
			_sparks(d.position + Vector2(-dir * 4, -24), dir, 3)
		await wait(1)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(5)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -100, 30, Color(1.0, 0.9, 0.7))
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Abyss: tentacles burst out of the ground under the foe, lash, and sink
## back down.
func _spell_abyss(p: Vector2, big: bool) -> void:
	var n := 4 if big else 2
	for i in n:
		var bx := p.x + (i - (n - 1) * 0.5) * 9.0 + rng.randf_range(-2, 2)
		fx.append({"type": "tentacle", "p": Vector2(bx, GROUND), "len": rng.randf_range(26, 36) * (1.2 if big else 1.0),
			"grow": 0.0, "side": 1.0 if bx < p.x else -1.0, "curl": 1.2, "ph": rng.randf() * TAU,
			"col": Color(0.3, 0.5, 0.42), "auto": true, "dur": 0.55, "life": 1.0, "age": 0.0})
		_dust(Vector2(bx, GROUND))
		shake = maxf(shake, 1.5)
		await wait(3)
	await wait(6)


## Deep caller far critical: the sky darkens and a vast eye opens above the
## field and turns to look at the foe; a ring of tentacles bursts from the
## ground round them, squeezes three times, and the abyss takes its due.
func anim_call_of_the_deep(a: Fighter, d: Fighter) -> void:
	await _crit_charge(a)
	a.set_pose("cast", {"lure": 0.5})
	a.glint = 1.0
	var eye := {"type": "eldereye", "p": Vector2(W * 0.5, 42), "open": 0.0, "look": Vector2.ZERO, "life": 1.0, "age": 0.0}
	fx.append(eye)
	shake = 1.0
	for i in 30:
		eye["open"] = (i + 1) / 30.0
		await wait(1)
	var lk := Vector2(clampf((d.position.x - W * 0.5) * 0.15, -14.0, 14.0), 3.0)
	for i in 12:
		eye["look"] = Vector2.ZERO.lerp(lk, (i + 1) / 12.0)
		await wait(1)
	d.set_pose("hurt")
	await wait(16)
	a.set_pose("cast_up", {"lure": 1.0})
	var tents := []
	for i in 6:
		var bx := d.position.x - 20.0 + i * 8.0
		var tt := {"type": "tentacle", "p": Vector2(bx, GROUND), "len": 34.0 + (i % 3) * 8.0, "grow": 0.0,
			"side": 1.0 if bx < d.position.x else -1.0, "curl": 1.4, "ph": rng.randf() * TAU,
			"col": Color(0.28, 0.48, 0.4), "life": 1.0, "age": 0.0}
		fx.append(tt)
		tents.append(tt)
		_dust(Vector2(bx, GROUND))
		shake = maxf(shake, 2.0)
		await wait(2)
	for i in 10:
		for tt in tents:
			tt["grow"] = minf(1.0, float(tt["grow"]) + 0.12)
		await wait(1)
	for j in 3:
		for tt in tents:
			tt["curl"] = 2.3
		_light_hit(a, d)
		d.set_pose("hurt")
		shake = 2.5
		await wait(6)
		for tt in tents:
			tt["curl"] = 1.2
		await wait(6)
	flash = 0.8
	impact(a, d, true)
	shake = 6.0
	await wait(16)
	for i in 12:
		for tt in tents:
			tt["grow"] = maxf(0.0, float(tt["grow"]) - 0.09)
		eye["open"] = 1.0 - (i + 1) / 12.0
		await wait(1)
	for tt in tents:
		tt["life"] = 0.0
	eye["life"] = 0.0
	a.set_pose("ready")
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Deep caller close critical: the anglerfish's lure swells and sways; the
## foe's eyes glaze over and they drift toward the light, step by step...
## until the jaws snap shut on them.
func anim_the_lure(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 20:
		a.set_pose("ready", {"lure": (i + 1) / 20.0})
		await wait(1)
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(12)
	var x0 := d.position.x
	var tx := a.position.x + dir * 40.0
	if (x0 - tx) * dir > 0.0:
		for i in 24:
			d.position.x = lerpf(x0, tx, (i + 1) / 24.0)
			d.set_pose("idle" if (i / 6) % 2 == 0 else "ready", {"lean": 10})
			a.set_pose("ready", {"lure": 1.0})
			await wait(1)
	await wait(14)
	a.set_pose("ready", {"lure": 0.2, "gallop": true})
	a.position.x += dir * 8.0
	_bite_fx(d)
	_text_pop("CHOMP", d.position + Vector2(-14, -52), Color(0.55, 1.0, 0.85))
	impact(a, d, true)
	shake = 5.0
	await wait(10)
	a.position.x -= dir * 8.0
	a.set_pose("ready")
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A puff of the plague doctor's green miasma.
func _plague_puff(p: Vector2, r: float) -> void:
	fx.append({"type": "puff", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-3, 3)),
		"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(2, 10)), "r": r,
		"col": Color(0.45, 0.75, 0.3), "life": 1.0, "age": 0.0})


## Plague doctor far critical: he swings the censer and a green fog pours out
## and rolls across the field; the foe chokes in it ("COUGH"), and he strides
## out of the murk to reap them.
func anim_miasma(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 20:
		a.set_pose("ready", {"lean": 6.0 + sin(i * 0.6) * 6.0})
		if i % 2 == 0:
			_plague_puff(a.position + Vector2(-dir * 4, -14), 3.0)
		await wait(1)
	for i in 30:
		if i % 2 == 0:
			var q := a.position.lerp(d.position, float(i) / 30.0)
			_plague_puff(Vector2(q.x, GROUND - rng.randf_range(4, 26)), rng.randf_range(4.0, 6.5))
		await wait(1)
	d.set_pose("hurt", {"lean": 20})
	_text_pop("COUGH", d.position + Vector2(-14, -50), Color(0.7, 0.95, 0.55))
	_light_hit(a, d)
	await wait(12)
	_text_pop("COUGH", d.position + Vector2(-6, -60), Color(0.7, 0.95, 0.55))
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) + 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 4.0)
		a.set_pose("ready" if (k / 5) % 2 == 0 else "idle", {"lean": 12})
		if k % 3 == 0:
			_plague_puff(a.position + Vector2(0, -rng.randf_range(4, 20)), 4.0)
		k += 1
		await wait(1)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 75, 28, Color(0.7, 1.0, 0.6))
	impact(a, d, true)
	for i in 6:
		_plague_puff(d.position + Vector2(rng.randf_range(-10, 10), -rng.randf_range(6, 26)), 4.5)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Plague doctor close critical: he leans in, beak to the patient's face, and
## considers ("HMM..."); the diagnosis ("TERMINAL.") and the treatment, a
## rising sweep of the scythe.
func anim_house_call(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": 32})
	d.set_pose("ready", {"lean": -10})
	await wait(12)
	_text_pop("HMM...", a.position + Vector2(dir * 8 - 14, -54), Color(0.75, 1.0, 0.65))
	for i in 3:
		a.set_pose("ready", {"lean": 30.0 + (i % 2) * 6.0})
		await wait(9)
	await wait(10)
	_text_pop("TERMINAL.", a.position + Vector2(dir * 8 - 22, -64), Color(1.0, 0.55, 0.5))
	await wait(24)
	a.set_pose("lowwind")
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -100, 28, Color(0.7, 1.0, 0.6))
	impact(a, d, true)
	shake = 4.0
	await wait(10)
	for i in 4:
		_plague_puff(a.position + Vector2(-dir * 4, -14), 3.0)
		await wait(3)
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A heavy blessed bolt from the crossbow straight into d.
func _holy_bolt(a: Fighter, d: Fighter) -> void:
	var from := a.position + Vector2(a.facing * 20, -19)
	var to := d.position + Vector2(-a.facing * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / 14.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	w["life"] = 0.0
	impact(a, d, true)
	fx.append({"type": "holycross", "p": d.position + Vector2(0, -20), "life": 1.0, "age": 0.0})
	for i in 12:
		fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(0.85, 0.95, 1.0) if i % 2 == 0 else Color(1, 1, 0.85), "life": 1.0, "age": 0.0})


## Witch hunter far critical: the bolt is dipped in holy water, a warding
## seal turns in the air before the bow, and the blessed bolt is loosed
## through it to pin the foe in a burst of holy light.
func anim_silver_bolt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"spanned": true, "loaded": false})
	await wait(8)
	for i in 6:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -22), "v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 50)),
			"col": Color(0.7, 0.9, 1.0), "life": 0.8, "age": 0.0})
	a.set_pose("ready", {"spanned": true, "loaded": true})
	await wait(10)
	a.set_pose("aim")
	var sig := {"type": "wardsigil", "p": a.position + Vector2(dir * 30, -19), "r": 9.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sig)
	a.glint = 1.0
	await wait(30)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	flash = 0.6
	shake = 2.0
	sig["hold"] = false
	await _holy_bolt(a, d)
	_knock(d, dir, 8.0)
	await wait(22)
	await _span(a, 2)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Witch hunter close critical: a vial of holy water flung into the foe's
## face bursts in a hiss of white fire ("HISS"); before they can recover,
## the crossbow comes up for a point-blank blessed bolt.
func anim_holy_water(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -6})
	await wait(6)
	var v := {"type": "vial", "p": a.position + Vector2(dir * 4, -26), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(v)
	var p0: Vector2 = v["p"]
	var p1 := d.position + Vector2(-dir * 2, -26)
	for i in 12:
		var f := float(i + 1) / 12.0
		v["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 12.0)
		v["spin"] = f * TAU * 1.5 * dir
		await wait(1)
	v["life"] = 0.0
	for i in 18:
		fx.append({"type": "spark", "p": p1, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 110),
			"col": Color(0.75, 0.9, 1.0) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("HISS", d.position + Vector2(-10, -52), Color(0.8, 0.92, 1.0))
	await wait(12)
	a.set_pose("aim")
	a.glint = 1.0
	await wait(8)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	flash = 0.5
	await _holy_bolt(a, d)
	_knock(d, dir, 6.0)
	await wait(20)
	await _span(a, 2)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Ringmaster far critical: "SHOWTIME!" A spotlight snaps on over the foe
## and a hoop of fire rises in front of them; two cracks at their heels make
## them hop, the third wraps round them and hauls them flying through the
## hoop. "TA-DA!" and confetti.
func anim_main_event(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"lash": 0.7, "wang": -95.0})
	_text_pop("SHOWTIME!", a.position + Vector2(dir * 6 - 22, -60), Color(1.0, 0.85, 0.3))
	await wait(12)
	var spot := {"type": "spotlight", "p": d.position, "on": 0.0, "life": 1.0, "age": 0.0}
	fx.append(spot)
	for i in 6:
		spot["on"] = (i + 1) / 6.0
		await wait(1)
	var hp := d.position + Vector2(-dir * 24, -16)
	var hoop := {"type": "firehoop", "p": hp, "s": 0.0, "life": 1.0, "age": 0.0}
	fx.append(hoop)
	for i in 8:
		hoop["s"] = (i + 1) / 8.0
		await wait(1)
	await wait(10)
	for j in 2:
		a.set_pose("windup")
		await wait(5)
		var fp := _feet_pt(a, d, 8.0)
		for i in 3:
			a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": fp})
			await wait(1)
		a.set_pose("slash", {"lash": 1.0, "aim": fp, "crack": true})
		await wait(1)
		_sparks(_whip_tip(a), dir, 5)
		shake = maxf(shake, 1.5)
		_hop(d, 10.0, 10)
		await wait(12)
	a.set_pose("windup")
	await wait(5)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	await wait(6)
	var x0 := d.position.x
	var x1 := hp.x - dir * 16.0
	spot["p"] = Vector2(hp.x, GROUND)
	for i in 14:
		var f := float(i + 1) / 14.0
		d.position.x = lerpf(x0, x1, f)
		d.position.y = GROUND - sin(f * PI) * 14.0
		d.set_pose("jump")
		a.set_pose("ready", {"lean": -16, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
		if i == 7:
			for k in 10:
				fx.append({"type": "ember", "p": hp + Vector2(rng.randf_range(-4, 4), rng.randf_range(-12, 12)),
					"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(20, 70)), "r": rng.randf_range(1.5, 3.0), "life": 1.0, "age": 0.0})
		await wait(1)
	d.position.y = GROUND
	a.set_pose("ready", {"lash": 0.0})
	impact(a, d, true)
	_confetti(d.position + Vector2(0, -30), 24)
	_text_pop("TA-DA!", a.position + Vector2(dir * 6 - 16, -60), Color(1.0, 0.85, 0.3))
	for i in 10:
		hoop["s"] = 1.0 - (i + 1) / 10.0
		spot["on"] = 1.0 - (i + 1) / 10.0
		await wait(1)
	hoop["life"] = 0.0
	spot["life"] = 0.0
	await wait(18)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Ringmaster close critical: a sweep of the top hat and a flock of white
## doves bursts out in the foe's face ("VOILA!"); a flurry of whip cracks in
## the confusion, the big finish, and a deep bow.
func anim_showstopper(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("idle", {"lean": 10})
	_text_pop("VOILA!", a.position + Vector2(dir * 6 - 14, -62), Color(1.0, 0.85, 0.3))
	_feathers(a.position + Vector2(dir * 4, -46), 16, Color(1, 1, 1))
	for i in 6:
		_feathers(a.position.lerp(d.position, 0.5 + i * 0.08) + Vector2(0, -36), 3, Color(1, 1, 1))
		await wait(2)
	d.set_pose("hurt")
	await wait(6)
	for j in 4:
		var up := j % 2 == 1
		a.set_pose("lowwind" if up else "windup")
		await wait(3)
		for i in 2:
			a.set_pose("slash_up" if up else "slash", {"lash": 0.6 + 0.3 * i})
			await wait(1)
		a.set_pose("slash_up" if up else "slash", {"lash": 1.0, "crack": true})
		await wait(1)
		_sparks(_whip_tip(a), dir, 3)
		_light_hit(a, d)
		d.set_pose("hurt")
		await wait(3)
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	_confetti(d.position + Vector2(0, -30), 18)
	await wait(14)
	a.set_pose("idle", {"lean": 38, "lash": 0.0})
	_text_pop("THANK YOU!", a.position + Vector2(dir * 6 - 26, -56), Color(1.0, 0.85, 0.3))
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A puff of steam from the artificer's boiler stack.
func _steam(a: Fighter) -> void:
	fx.append({"type": "puff", "p": a.position + Vector2(-a.facing * 5, -36.0 - a.hover * 1.35),
		"v": Vector2(-a.facing * rng.randf_range(4, 14), -rng.randf_range(14, 26)), "r": 1.8, "life": 0.8, "age": 0.0})


## The muzzle of a hovering artificer's crossbow.
func _art_tip(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * 20, -19.0 - a.hover * 1.35)


## One bolt from the artificer into d: a light hit, or with power an
## overcharged bolt crackling with lightning and a heavy one.
func _art_bolt(a: Fighter, d: Fighter, power: bool) -> void:
	var from := _art_tip(a)
	var to := d.position + Vector2(-a.facing * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": power, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / 12.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		if power:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
			fx.append({"type": "spark", "p": w["p"], "v": Vector2(rng.randf_range(-40, 40), rng.randf_range(-40, 40)),
				"col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	w["life"] = 0.0
	if power:
		impact(a, d, true)
		for i in 14:
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 140),
				"col": Color(0.6, 0.85, 1.0) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	else:
		_light_hit(a, d)
		d.set_pose("hurt")


## Artificer critical (scene 3): the wings whir up to full speed and she
## climbs, venting steam; the drum-fed repeater looses five bolts in a rattle,
## then the boiler pours everything into one overcharged bolt.
func anim_clockwork_barrage(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var h0 := a.hover
	await _crit_charge(a)
	for i in 16:
		a.hover = h0 + 12.0 * (i + 1) / 16.0
		a.set_pose("aim", {"gallop": true})
		if i % 3 == 0:
			_steam(a)
		await wait(1)
	_text_pop("FULL STEAM!", a.position + Vector2(dir * 8 - 26, -66), Color(1.0, 0.8, 0.5))
	await wait(10)
	for i in 5:
		a.set_pose("aim", {"gallop": true, "spanned": false, "loaded": false})
		_art_bolt(a, d, false)
		a.position.x -= dir * 1.0
		shake = maxf(shake, 1.2)
		await wait(3)
		a.set_pose("aim", {"gallop": true})
		_steam(a)
		await wait(3)
	a.position.x += dir * 5.0
	await wait(10)
	a.glint = 1.0
	_text_pop("OVERCHARGE!", a.position + Vector2(dir * 8 - 26, -66), Color(0.6, 0.85, 1.0))
	for i in 18:
		a.set_pose("aim", {"gallop": true})
		fx.append({"type": "spark", "p": _art_tip(a), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(20, 60),
			"col": Color(0.6, 0.85, 1.0), "life": 0.8, "age": 0.0})
		if i % 4 == 0:
			_steam(a)
		await wait(1)
	a.set_pose("aim", {"gallop": true, "spanned": false, "loaded": false})
	flash = 1.0
	shake = 3.0
	await _art_bolt(a, d, true)
	await wait(16)
	for i in 12:
		a.hover = lerpf(h0 + 12.0, h0, float(i + 1) / 12.0)
		a.set_pose("ready")
		await wait(1)
	a.hover = h0
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Artificer critical (scene 4): a harpoon bolt trailing a copper wire bites
## into the foe; she cranks the dynamo on her back, sparks climbing the
## boiler, and a bolt of lightning runs down the wire into them.
func anim_lightning_tether(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("aim")
	await wait(8)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	var from := _art_tip(a)
	var to := d.position + Vector2(-dir * 4, -22)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(dir), "power": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var teth := {"type": "tether", "p0": from, "p1": from, "zap": 0.0, "life": 1.0, "age": 0.0}
	fx.append(teth)
	var n := maxi(3, int(absf(to.x - from.x) / 10.0))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		teth["p1"] = w["p"]
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(10)
	# the dynamo
	for i in 24:
		a.set_pose("ready", {"crank": i * 60.0, "spanned": false, "loaded": false, "gallop": i > 12})
		teth["p0"] = _art_tip(a)
		teth["zap"] = float(i + 1) / 24.0 * 0.35
		if i % 3 == 0:
			fx.append({"type": "spark", "p": a.position + Vector2(-dir * 5, -32.0 - a.hover * 1.35),
				"v": Vector2(rng.randf_range(-40, 40), -rng.randf_range(20, 60)), "col": Color(0.6, 0.85, 1.0), "life": 0.8, "age": 0.0})
		if i % 6 == 0:
			_steam(a)
		await wait(1)
	_text_pop("ZZZAP!", a.position + Vector2(dir * 30 - 14, -62), Color(0.6, 0.9, 1.0))
	a.set_pose("aim", {"spanned": false, "loaded": false})
	teth["p0"] = _art_tip(a)
	teth["zap"] = 1.0
	flash = 1.0
	shake = 5.0
	impact(a, d, true)
	for i in 18:
		d.flash = 0.8 if i % 2 == 0 else 0.0
		if i % 2 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), rng.randf_range(-36, -4)),
				"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 90), "col": Color(0.6, 0.85, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	teth["life"] = 0.0
	w["life"] = 0.0
	fx.append({"type": "puff", "p": d.position + Vector2(0, -30), "v": Vector2(0, -16), "r": 2.4, "life": 0.8, "age": 0.0})
	await wait(16)
	a.set_pose("ready", {"spanned": true, "loaded": true})
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Inquisitor far critical: the lantern comes up and its flame flares; a
## trail of burning sigils marches across the ground and a pyre erupts under
## the foe, then he strides through the flames and cuts them down.
func anim_brand_of_judgement(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"lantern": (i + 1) / 6.0})
		await wait(1)
	a.glint = 1.0
	fx.append({"type": "wardsigil", "p": a.position + Vector2(dir * 10, -44), "r": 7.0, "rot": 0.0, "life": 1.0, "age": 0.0})
	_text_pop("REPENT!", a.position + Vector2(dir * 8 - 16, -60), Color(1.0, 0.75, 0.4))
	await wait(18)
	var x0 := a.position.x + dir * 18.0
	var x1 := d.position.x
	for i in 5:
		var xx := lerpf(x0, x1, float(i + 1) / 5.0)
		fx.append({"type": "circle", "p": Vector2(xx, GROUND), "col": Color(1.0, 0.6, 0.2), "life": 1.0, "age": 0.0})
		_spell_fire(Vector2(xx, GROUND), false)
		shake = maxf(shake, 1.5)
		await wait(5)
	_spell_fire(d.position, true)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("crit_dash", {"lantern": 0.3})
		await wait(1)
	a.trail = false
	a.set_pose("windup", {"lantern": 0.6})
	await wait(5)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -110, 70, 21, Color(1.0, 0.8, 0.5))
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Inquisitor close critical: he holds up the lantern and a seal of runes
## closes round the foe, holding them fast ("GUILTY!"); then a leap and the
## sentence comes down overhead, and the seal bursts in golden light.
func anim_verdict(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lantern": 1.0})
	a.glint = 1.0
	await wait(6)
	var seal := {"type": "wardsigil", "p": d.position + Vector2(0, -32 if d.mounted else -22), "r": 3.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for i in 14:
		seal["r"] = 3.0 + 11.0 * (i + 1) / 14.0
		await wait(1)
	d.set_pose("hurt")
	d.flash = 0.6
	_text_pop("GUILTY!", a.position + Vector2(dir * 8 - 18, -56), Color(1.0, 0.85, 0.5))
	await wait(20)
	a.set_pose("windup", {"lantern": 0.3})
	await wait(5)
	for i in 8:
		a.position.y = GROUND - sin(float(i + 1) / 8.0 * PI * 0.5) * 18.0
		a.set_pose("jump", {"lantern": 0.3})
		await wait(1)
	a.set_pose("plunge", {"echo": 3, "lantern": 0.3})
	for i in 3:
		a.position.y = GROUND - 18.0 * (1.0 - float(i + 1) / 3.0)
		await wait(1)
	a.position.y = GROUND
	seal["life"] = 0.0
	flash = 1.0
	_holy_sparks(d.position + Vector2(0, -20), 16)
	impact(a, d, true)
	shake = 6.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## One arrow loosed by a (from the rider's bow height) straight into d: a
## light hit, or with power a glowing shot and a heavy one.
func _loose(a: Fighter, d: Fighter, power: bool) -> void:
	var from := a.position + Vector2(a.facing * 18, -54.0 if a.birdmount else -40.0)
	var to := d.position + Vector2(-a.facing * 4, -26)
	var w := {"type": "arrow", "p": from, "v": Vector2.ZERO, "facing": float(a.facing), "power": power, "pal": a.pal, "life": 1.0, "age": 0.0}
	if a.birdmount:
		w["dirv"] = (to - from).normalized()  # shot from the saddle, angled down at the foe
	fx.append(w)
	var n := maxi(3, int(absf(to.x - from.x) / (10.0 if power else 8.0)))
	for i in n:
		w["p"] = from.lerp(to, float(i + 1) / n)
		if power:
			_streak_fx(w["p"] - Vector2(a.facing * 10, 0), 22.0)
		await wait(1)
	w["life"] = 0.0
	if power:
		impact(a, d, true)
	else:
		_light_hit(a, d)
		d.set_pose("hurt")


## Wolf rider far critical: the wolf throws back its head and howls, then
## races in while the rider looses arrow after arrow from its back; a bound,
## and as the wolf lands the rider draws to the ear for one glowing shot.
func anim_howling_hunt(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"howl": (i + 1) / 6.0, "maw": 0.8})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 22, -42), "facing": dir, "life": 1.0, "age": 0.0})
	_text_pop("AWOOO!", a.position + Vector2(dir * 14 - 16, -56), Color(0.8, 0.9, 1.0))
	shake = 2.0
	await wait(26)
	a.set_pose("ready", {"maw": 0.3})
	await wait(4)
	# the run, loosing on the move
	a.trail = true
	var tx := d.position.x - dir * 74.0
	var k := 0
	var shots := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("aim", {"gallop": true, "maw": 0.5})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		if k % 5 == 2 and shots < 3:
			_loose(a, d, false)
			shots += 1
		k += 1
		await wait(1)
	# the bound
	var x0 := a.position.x
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = x0 + dir * f * 16.0
		a.position.y = GROUND - sin(f * PI) * 22.0
		a.set_pose("aim", {"gallop": true, "maw": 0.7, "draw": 0.4})
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	shake = 3.0
	_dust(a.position + Vector2(dir * 6, 0))
	a.set_pose("aim", {"maw": 0.4, "lunge": -3})
	a.glint = 1.0
	await wait(16)
	a.set_pose("aim", {"draw": 0.0, "nock": false, "maw": 0.4})
	flash = 0.6
	await _loose(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Wolf rider close critical: the wolf bounds in and sinks its fangs in,
## worrying the foe twice; it springs back off them, and before it lands the
## rider puts an arrow in point-blank.
func anim_fang_and_arrow(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	a.trail = true
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("ready", {"gallop": true, "maw": 0.8})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.trail = false
	a.set_pose("ready", {"maw": 1.0, "lunge": 8})
	await wait(2)
	a.set_pose("ready", {"maw": 0.1, "lunge": 8})
	_bite_fx(d)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(5)
	for j in 2:
		a.set_pose("ready", {"maw": 0.2, "lunge": 8, "dip": 0.8})
		_knock(d, dir, 1.5)
		await wait(4)
		a.set_pose("ready", {"maw": 0.2, "lunge": 7, "dip": -0.3})
		await wait(4)
	_light_hit(a, d)
	# spring back, the bow coming up
	var x0 := a.position.x
	a.glint = 1.0
	for i in 12:
		var f := float(i + 1) / 12.0
		a.position.x = x0 - dir * f * 30.0
		a.position.y = GROUND - sin(f * PI) * 18.0
		a.set_pose("aim", {"gallop": true, "maw": 0.4})
		if i == 6:
			a.set_pose("aim", {"draw": 0.0, "nock": false, "maw": 0.4})
			flash = 0.6
			_loose(a, d, true)
		await wait(1)
	a.position.y = GROUND
	shake = 2.0
	_dust(a.position)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


const NOTE_COLS := [Color(0.6, 0.9, 1.0), Color(1.0, 0.85, 0.4), Color(0.85, 0.6, 1.0)]


## A ripple of sound: an arc of rings that travels from p in direction dir
## (0 for a full ring that swells in place).
func _sound_ring(p: Vector2, dir: int, sp: float, col: Color) -> void:
	fx.append({"type": "soundring", "p": p, "r": 4.0, "sp": sp, "dir": dir, "v": Vector2(dir * 90.0, 0), "col": col, "life": 1.0, "age": 0.0})


## Song: music notes leave the lute one after another and bob along a wave to
## the target, each one bursting in a little ring of sound.
func _spell_song(a: Fighter, p: Vector2, big: bool) -> void:
	var from := a.position + Vector2(a.facing * 10, -24)
	var to := p + Vector2(0, -20)
	var n := 6 if big else 3
	var notes := []
	for i in n:
		var nt := {"type": "note", "p": from, "s": 1.6 if big else 1.3, "col": NOTE_COLS[i % 3], "pair": i % 2 == 1,
			"k": -i * 0.22, "ph": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	_sound_ring(from, a.facing, 50.0, NOTE_COLS[0])
	var done := false
	var fr := 0
	while not done:
		done = true
		fr += 1
		if fr % 8 == 0 and fr < 30:
			_sound_ring(from, a.facing, 50.0, NOTE_COLS[fr / 8 % 3])
		for nt in notes:
			nt["k"] += 0.05
			var k := clampf(nt["k"], 0.0, 1.0)
			nt["p"] = from.lerp(to, k) + Vector2(0, sin(k * TAU * 1.5 + nt["ph"]) * 7.0 * (1.0 - k))
			if nt["k"] < 1.0:
				done = false
			elif nt["life"] > 0.0:
				nt["life"] = 0.0
				_sound_ring(to, 0, 60.0, nt["col"])
				flash = maxf(flash, 0.15)
		await wait(1)


## Bard far critical: she strikes up a tune and a five-line stave unrolls
## from the lute across the field, notes riding it; the rings of sound grow
## louder and wider... then one fortissimo chord and the whole stave bursts on
## the foe.
func anim_crescendo(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	a.glint = 1.0
	await wait(10)
	await _tween_dim(0.5, 8)
	var from := a.position + Vector2(dir * 10, -24)
	var to := d.position + Vector2(0, -24)
	var stave := {"type": "stave", "x0": from.x, "x1": from.x, "y": from.y, "ph": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(stave)
	var riders := []
	for i in 30:
		var f := float(i + 1) / 30.0
		stave["x1"] = lerpf(from.x, to.x, f)
		stave["y"] = lerpf(from.y, to.y, f)
		stave["ph"] += 0.25
		if i % 6 == 0:
			var nt := {"type": "note", "p": from, "s": 1.4, "col": NOTE_COLS[(i / 6) % 3], "pair": (i / 6) % 2 == 0, "life": 1.0, "age": 0.0}
			fx.append(nt)
			riders.append([nt, f])
		for r in riders:
			var nt2: Dictionary = r[0]
			var u: float = clampf(f - r[1] + 0.05, 0.0, 1.0) * 1.4
			var xx := lerpf(from.x, to.x, minf(u, f))
			nt2["p"] = Vector2(xx, lerpf(from.y, to.y, minf(u, f)) + sin(xx * 0.08 + stave["ph"]) * 4.0 - 4.0)
		if i % 5 == 0:
			_sound_ring(from, dir, 60.0 + i * 3.0, NOTE_COLS[i % 3])
		await wait(1)
	# louder...
	for j in 3:
		a.set_pose("cast", {"strum": true, "lean": -4 - j * 2})
		_sound_ring(from, dir, 90.0 + j * 30.0, NOTE_COLS[j % 3])
		for r in riders:
			r[0]["s"] = 1.4 + j * 0.4
		shake = 1.0 + j
		await wait(8)
	# fortissimo
	a.set_pose("cast_up", {"strum": true})
	_text_pop("FORTISSIMO!", a.position + Vector2(dir * 10 - 30, -52), Color(1.0, 0.9, 0.5))
	await wait(6)
	for r in riders:
		r[0]["life"] = 0.0
	stave["life"] = 0.0
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": to, "r": 4.0 + j * 6.0, "sp": 110.0 + j * 30.0, "dir": 0, "v": Vector2.ZERO,
			"col": NOTE_COLS[j], "life": 1.0, "age": 0.0})
	impact(a, d, true)
	_knock(d, dir, 8.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


## Bard close critical: a sweet lullaby; soft notes drift over the foe, who
## sways, dazed... then she wrenches out a harsh, jangling chord, and the blast
## of discord throws them back.
func anim_discord(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast", {"strum": true})
	_text_pop("LA LA LA", a.position + Vector2(dir * 6 - 18, -46), Color(0.85, 0.75, 1.0))
	var notes := []
	for i in 4:
		var nt := {"type": "note", "p": a.position + Vector2(dir * 10, -26), "s": 1.3, "col": NOTE_COLS[i % 3], "pair": i % 2 == 0,
			"ph": i * 1.6, "life": 1.0, "age": 0.0}
		fx.append(nt)
		notes.append(nt)
	var x0 := d.position.x
	for i in 50:
		for j in notes.size():
			var nt: Dictionary = notes[j]
			var f := clampf((i - j * 6) / 26.0, 0.0, 1.0)
			var tgt := d.position + Vector2(sin(i * 0.12 + nt["ph"]) * 10.0, -44.0 - j * 3.0)
			nt["p"] = (a.position + Vector2(dir * 10, -26)).lerp(tgt, f)
		d.position.x = x0 + sin(i * 0.15) * 2.0
		if i == 22:
			fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
			d.set_pose("hurt")
		await wait(1)
	d.position.x = x0
	await _tween_dim(0.5, 8)
	# the discord
	a.set_pose("cast_up", {"strum": true, "lean": -10})
	a.glint = 1.0
	await wait(8)
	for nt in notes:
		nt["col"] = Color(1.0, 0.3, 0.3)
		nt["s"] = 2.0
	_text_pop("TWANNG!", a.position + Vector2(dir * 18 - 18, -56), Color(1.0, 0.45, 0.4))
	a.set_pose("cast", {"strum": true, "lean": 6})
	flash = 1.0
	shake = 6.0
	for j in 3:
		fx.append({"type": "soundring", "p": a.position + Vector2(dir * 12, -26), "r": 4.0 + j * 5.0, "sp": 120.0 + j * 25.0,
			"dir": dir, "v": Vector2(dir * 160.0, 0), "col": Color(1.0, 0.4 + j * 0.2, 0.35), "life": 1.0, "age": 0.0})
	await wait(5)
	for nt in notes:
		nt["life"] = 0.0
	impact(a, d, true)
	_knock(d, dir, 12.0)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"


const STAR_COLS := [Color(1.0, 0.85, 0.3), Color(1.0, 0.55, 0.8), Color(0.6, 0.85, 1.0)]


## A shower of pink, gold and blue sparkles bursting from p.
func _twinkle(p: Vector2, n: int) -> void:
	for i in n:
		var v := Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(40, 120)
		fx.append({"type": "spark", "p": p, "v": v, "col": STAR_COLS[i % 3], "life": 1.0, "age": 0.0})


## Starlight: spinning stars leave the wand one after another, arc up and
## come down on the target, each one bursting in sparkles.
func _spell_starlight(from: Vector2, p: Vector2, big: bool) -> void:
	var to := p + Vector2(0, -18)
	var n := 6 if big else 3
	var stars := []
	for i in n:
		var st := {"type": "mgstar", "p": from, "r": 3.2 if big else 2.6, "rot": 0.0, "col": STAR_COLS[i % 3],
			"a0": from, "m": (from + to) * 0.5 + Vector2(rng.randf_range(-14, 14), -rng.randf_range(24, 50)),
			"k": -i * 0.2, "life": 1.0, "age": 0.0}
		fx.append(st)
		stars.append(st)
	var done := false
	while not done:
		done = true
		for st in stars:
			st["k"] += 0.06
			var k := clampf(st["k"], 0.0, 1.0)
			var a0: Vector2 = st["a0"]
			var m: Vector2 = st["m"]
			st["p"] = a0.lerp(m, k).lerp(m.lerp(to, k), k)
			st["rot"] += 0.35
			if st["k"] < 1.0:
				done = false
			elif st["life"] > 0.0:
				st["life"] = 0.0
				_twinkle(to, 4)
				flash = maxf(flash, 0.2)
		await wait(1)


## Magical girl far critical: the transformation. Rays of light open behind
## her, she rises spinning as a white silhouette wrapped in ribbons of light,
## and lands in a burst of sparkles, fully powered; then she raises the wand
## and calls down a giant falling star onto the foe.
func anim_starfall_transformation(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var y0 := a.position.y
	var rays := {"type": "mgrays", "p": a.position + Vector2(0, -24), "a": 0.0, "rot": 0.0, "life": 1.0, "age": 0.0}
	fx.append(rays)
	a.set_pose("cast_up")
	a.glint = 1.0
	for i in 12:
		rays["a"] = float(i + 1) / 12.0
		rays["rot"] += 0.03
		await wait(1)
	await _tween_dim(0.5, 8)
	# rise and spin in the ribbons
	var rib := {"type": "mgribbon", "p": a.position, "ph": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(rib)
	for i in 40:
		var f := float(i + 1) / 40.0
		a.position.y = y0 - sin(f * PI) * 14.0
		rib["p"] = a.position
		rib["ph"] += 0.35
		rays["rot"] += 0.04
		rays["p"] = a.position + Vector2(0, -24)
		a.flash = 1.0
		if i % 4 == 0:
			a.facing = -a.facing
		a.set_pose("cast_up", {"twirl": i * 30.0, "flare": 2.5})
		if i % 5 == 0:
			_twinkle(a.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-40, -5)), 2)
		await wait(1)
	a.facing = dir
	a.position.y = y0
	rib["life"] = 0.0
	# the reveal
	flash = 1.0
	shake = 2.0
	_twinkle(a.position + Vector2(0, -24), 18)
	a.set_pose("cast", {"twirl": -20.0})
	_text_pop("STARLIGHT!", a.position + Vector2(dir * 8 - 22, -50), Color(1.0, 0.7, 0.9))
	await wait(20)
	for i in 8:
		rays["a"] = 1.0 - float(i + 1) / 8.0
		await wait(1)
	rays["life"] = 0.0
	# the falling star
	a.set_pose("cast_up", {"twirl": -40.0})
	a.glint = 1.0
	await wait(8)
	var to := d.position + Vector2(0, -16)
	var from := Vector2(d.position.x - dir * 70.0, -30.0)
	var big := {"type": "mgstar", "p": from, "r": 11.0, "rot": 0.0, "col": STAR_COLS[0], "life": 1.0, "age": 0.0}
	fx.append(big)
	for i in 20:
		var f := float(i + 1) / 20.0
		big["p"] = from.lerp(to, f * f)
		big["rot"] += 0.25
		if i % 2 == 0:
			fx.append({"type": "spark", "p": big["p"], "v": Vector2(rng.randf_range(-30, 30), rng.randf_range(-40, -10)),
				"col": STAR_COLS[i % 3], "life": 1.0, "age": 0.0})
		await wait(1)
	big["life"] = 0.0
	flash = 1.0
	shake = 6.0
	_twinkle(to, 24)
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"


## Magical girl close critical: she twirls the wand and traces a heart in the
## air between them; it swells, glows... and bursts into a beam of pink light
## straight through the foe, scattering little hearts.
func anim_heart_burst(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("cast")
	a.glint = 1.0
	for i in 14:
		a.set_pose("cast", {"twirl": (i + 1) * 40.0})
		if i % 3 == 0:
			_twinkle(a.position + Vector2(dir * 14, -34), 2)
		await wait(1)
	await _tween_dim(0.5, 8)
	var hp := a.position + Vector2(dir * 18, -24)
	var heart := {"type": "mgheart", "p": hp, "s": 0.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(heart)
	a.set_pose("cast", {"twirl": -30.0})
	for i in 14:
		heart["s"] = 7.0 * sin(float(i + 1) / 14.0 * PI * 0.5)
		if i % 2 == 0:
			_twinkle(hp + Vector2.from_angle(i * 0.9) * 7.0, 1)
		await wait(1)
	_text_pop("HEART...", a.position + Vector2(dir * 8 - 18, -50), Color(1.0, 0.7, 0.9))
	for i in 12:
		heart["s"] = 7.0 + sin(i * 1.1) * 0.8
		await wait(1)
	# the burst
	a.set_pose("cast_up", {"twirl": -60.0})
	_text_pop("BURST!", a.position + Vector2(dir * 30 - 14, -68), Color(1.0, 0.55, 0.8))
	var x1 := d.position.x + dir * 120.0
	var beam := {"type": "mgbeam", "x0": hp.x, "x1": x1, "y": hp.y, "w": 2.0, "a": 1.0, "life": 1.0, "age": 0.0}
	fx.append(beam)
	flash = 1.0
	shake = 5.0
	impact(a, d, true)
	for i in 8:
		var v := Vector2.from_angle(rng.randf_range(0.0, TAU)) * rng.randf_range(30, 70)
		fx.append({"type": "mgheart", "p": d.position + Vector2(0, -18), "s": 2.0, "a": 1.0, "v": v, "decay": 1.2, "life": 1.0, "age": 0.0})
	for i in 24:
		var f := float(i + 1) / 24.0
		beam["w"] = 2.0 + sin(minf(f * 2.0, 1.0) * PI * 0.5) * 6.0 * (1.0 - f * 0.6)
		beam["a"] = 1.0 - maxf(0.0, f - 0.6) / 0.4
		heart["s"] = 7.0 * (1.0 - f)
		await wait(1)
	beam["life"] = 0.0
	heart["life"] = 0.0
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## A handful of loose feathers drifting down from p.
func _feathers(p: Vector2, n: int, col: Color) -> void:
	for i in n:
		fx.append({"type": "feather", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-40, 40), rng.randf_range(-50, -10)), "col": col,
			"ph": rng.randf_range(0.0, TAU), "life": 1.0, "age": 0.0})


## A sword arc centred on a mounted rider's hand height.
func _ride_arc(a: Fighter, from_deg: float, to_deg: float) -> void:
	fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 10, -40), "facing": a.facing,
		"from": from_deg, "to": to_deg, "r": 22.0, "col": Color(0.9, 0.95, 1.0), "life": 1.0, "age": 0.0})


## Bird rider far critical: the bird flares its wings and screeches, sprints
## across in a blur of long legs, then leaps over the foe's guard; the rider
## cuts down as they land, and the talons rake on the way in.
func anim_gale_stride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var plume := Color("#4a5e8a").lightened(0.2)
	await _crit_charge(a)
	for i in 6:
		a.set_pose("ready", {"flare": (i + 1) / 6.0, "rear": -10.0 * (i + 1) / 6.0})
		await wait(1)
	_text_pop("KREEE!", a.position + Vector2(dir * 18 - 16, -80), Color(1, 0.8, 0.5))
	shake = 2.0
	_feathers(a.position + Vector2(-dir * 2, -32), 6, plume)
	await wait(18)
	a.set_pose("ready", {"flare": 0.3})
	await wait(4)
	# the sprint
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 30.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 12.0)
		a.set_pose("ready", {"gallop": true, "lean": 6, "flare": 0.2})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	# the leap, wings beating
	_dust(a.position + Vector2(dir * 4, 0))
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 6.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 28.0
		a.set_pose("windup", {"tuck": true, "flare": 0.5 + 0.5 * sin(f * TAU * 3.0)})
		if i == 6:
			_feathers(a.position + Vector2(0, -30), 4, plume)
		await wait(1)
	a.position.y = GROUND
	a.trail = false
	# land: talons first, then the sword comes down
	a.set_pose("windup", {"rake": 1.0, "flare": 1.0})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	shake = 4.0
	_dust(a.position + Vector2(dir * 6, 0))
	await wait(5)
	a.glint = 1.0
	a.set_pose("slash", {"echo": 3, "flare": 0.6})
	_ride_arc(a, -100, 70)
	impact(a, d, true)
	_feathers(a.position + Vector2(0, -32), 5, plume)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Bird rider close critical: three quick pecks of the hooked beak, a talon
## kick that throws the foe up, and the rider's rising cut catches them in the
## air.
func anim_beak_and_blade(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready")
	await wait(4)
	for j in 3:
		for i in 3:
			a.set_pose("ready", {"peck": (i + 1) / 3.0, "lean": -4})
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt")
		_sparks(d.position + Vector2(-dir * 4, -24 + j * 3), dir, 2)
		for i in 3:
			a.set_pose("ready", {"peck": 1.0 - (i + 1) / 3.0})
			await wait(1)
		await wait(3)
	# the talon kick
	for i in 4:
		a.set_pose("ready", {"rake": (i + 1) / 4.0, "rear": -10.0 * (i + 1) / 4.0, "flare": (i + 1) / 4.0})
		await wait(1)
	_claw_fx(a, d, false)
	_light_hit(a, d)
	shake = 3.0
	_toss_up(d, 26.0, 26)
	await wait(5)
	# the rising cut
	a.set_pose("lowwind", {"rake": 0.4, "rear": -6})
	a.glint = 1.0
	await wait(4)
	a.set_pose("slash_up", {"echo": 3, "flare": 0.8})
	_ride_arc(a, 80, -100)
	impact(a, d, true)
	_feathers(a.position + Vector2(0, -34), 5, Color("#4a5e8a").lightened(0.2))
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## One revolver shot from a at d: a muzzle flash, a bullet streak across to
## them (unless it misses), and a jerk of recoil. back: the off-hand gun.
func _bang(a: Fighter, d: Fighter, back: bool, hit: bool) -> void:
	var dir := a.facing
	var mz := a.position + Vector2(dir * 18, -23.0 if back else -20.0)
	flash = maxf(flash, 0.3)
	shake = maxf(shake, 1.2)
	for i in 5:
		fx.append({"type": "spark", "p": mz, "v": Vector2(dir * rng.randf_range(50, 130), rng.randf_range(-30, 30)),
			"col": Color(1, rng.randf_range(0.6, 0.95), 0.3), "life": 0.6, "age": 0.0})
	fx.append({"type": "puff", "p": mz + Vector2(dir * 3, 0), "v": Vector2(dir * 14, -8), "r": 2.0, "life": 0.6, "age": 0.0})
	var hx := d.position.x - dir * 5.0
	if not hit:
		hx = d.position.x + dir * 30.0
	fx.append({"type": "streak", "p": Vector2((mz.x + hx) * 0.5, mz.y), "len": absf(hx - mz.x), "life": 0.7, "age": 0.0})
	if hit:
		_sparks(Vector2(hx, mz.y), dir, 3)


## Gunslinger's shot: both guns come up level, the front one fires, then the
## second one for the hit.
func _gun_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	a.set_pose("aim")
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_bang(a, d, false, outcome != "miss")
	_text_pop("BANG", a.position + Vector2(a.facing * 6 - 10, -40), Color(1, 0.85, 0.5))
	if outcome != "miss":
		d.flash = 0.5
	await wait(5)
	_bang(a, d, true, outcome != "miss")
	if outcome != "miss":
		impact(a, d, false)
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## Gunslinger critical (scene 3): a lightning quick-draw from the hip, and the
## off hand fans the hammer: six shots in a blink, then a twirl of the gun and
## back into the holster.
func anim_fan_the_hammer(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("idle")
	await wait(14)
	a.glint = 1.0
	await wait(10)
	# the draw
	a.set_pose("aim", {"both": false, "fan": 0.0, "crouch": 4, "stance": 10})
	flash = 0.4
	await wait(3)
	_text_pop("BANG BANG BANG!", a.position + Vector2(dir * 10 - 30, -44), Color(1, 0.85, 0.5))
	for i in 6:
		a.set_pose("aim", {"both": false, "fan": 1.0, "crouch": 4, "stance": 10, "lean": -2})
		_bang(a, d, false, true)
		a.position.x -= dir * 0.6
		if i < 5:
			d.flash = 0.6
			d.set_pose("hurt")
			_knock(d, dir, 2.0)
		await wait(2)
		a.set_pose("aim", {"both": false, "fan": 0.0, "crouch": 4, "stance": 10})
		await wait(2)
	impact(a, d, true)
	await wait(16)
	# the twirl, and back in the holster
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")
	await wait(10)
	a.stance = "neutral"


## Gunslinger critical (scene 4): high noon. The light turns to a sunset
## orange, a tumbleweed rolls across between them, a long stare... then both
## guns clear leather in one flash and fire together. She blows the smoke
## from the barrel.
func anim_high_noon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var sun := {"type": "sunset", "a": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sun)
	a.set_pose("idle")
	for i in 16:
		sun["a"] = float(i + 1) / 16.0
		await wait(1)
	var tw := {"type": "tumbleweed", "p": Vector2(-dir * 20.0 + (W if dir < 0 else 0.0), GROUND - 5.0), "spin": 0.0, "life": 1.0, "age": 0.0}
	if dir > 0:
		tw["p"].x = -20.0
	else:
		tw["p"].x = W + 20.0
	fx.append(tw)
	var tx0: float = tw["p"].x
	var tx1: float = W + 20.0 if dir > 0 else -20.0
	for i in 60:
		var f := float(i + 1) / 60.0
		tw["p"] = Vector2(lerpf(tx0, tx1, f), GROUND - 5.0 - absf(sin(f * PI * 5.0)) * 6.0)
		tw["spin"] = f * TAU * 4.0 * dir
		await wait(1)
	tw["life"] = 0.0
	await wait(10)
	a.glint = 1.0
	_text_pop("...", a.position + Vector2(-4, -40), Color(1, 0.9, 0.7))
	await wait(24)
	# the draw: both guns, one flash
	a.set_pose("aim", {"crouch": 3, "stance": 10})
	flash = 1.0
	_bang(a, d, false, true)
	_bang(a, d, true, true)
	_text_pop("BANG!", a.position + Vector2(dir * 8 - 12, -44), Color(1, 0.85, 0.5))
	impact(a, d, true)
	await wait(30)
	# blow the smoke off the barrel
	a.set_pose("ready", {"arm": -50, "sword": -80, "both": false})
	for i in 14:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": a.position + Vector2(dir * 7, -36), "v": Vector2(rng.randf_range(-4, 4), -14), "r": 1.6, "life": 0.7, "age": 0.0})
		await wait(1)
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")
	for i in 12:
		sun["a"] = 1.0 - float(i + 1) / 12.0
		await wait(1)
	sun["life"] = 0.0
	a.stance = "neutral"


## A crossbow bolt from a to d: loose with a thunk and a kick, the bolt flies
## flat and fast; then the reload (crossbow nose down, foot in the stirrup,
## the string hauled back) unless no_reload.
func _crossbow_shot(a: Fighter, d: Fighter, outcome: String, no_reload: bool = false) -> void:
	var dir := a.facing
	a.set_pose("aim")
	await wait(10)
	a.set_pose("aim", {"spanned": false, "loaded": false})
	shake = maxf(shake, 1.2)
	a.position.x -= dir * 1.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 20, -19.0 - (a.hover * 1.35 if a.artificer else 0.0)), "v": Vector2(dir * 380.0, 0),
		"facing": float(dir), "power": false, "siege": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var dodged := false
	while (d.position.x - w["p"].x) * dir > 6.0:
		if outcome == "miss" and not dodged and absf(d.position.x - w["p"].x) < 60.0:
			_dodge(d, _away(a, d))
			dodged = true
		await wait(1)
	if outcome != "miss":
		w["life"] = 0.0
		impact(a, d, false)
	a.position.x += dir * 1.5
	await wait(6)
	if not no_reload:
		await _span(a, 3)
	a.set_pose("ready")
	await wait(4)


## Reload: nose down with a foot in the stirrup, the string pulled back to the
## nut (cranks of the windlass, each with a click), then a fresh bolt.
func _span(a: Fighter, cranks: int) -> void:
	for i in cranks * 4:
		a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 6, "lean": 22, "spanned": false, "loaded": false,
			"crank": i * 90.0})
		if i % 4 == 3:
			_text_pop("CLICK", a.position + Vector2(-10, -40 - (i / 4) * 6), Color(0.85, 0.85, 0.9))
		await wait(2)
	a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 6, "lean": 22, "spanned": true, "loaded": false})
	await wait(6)
	a.set_pose("ready", {"spanned": true, "loaded": true})
	await wait(4)


## Crossbow critical (scene 3): a tall painted pavise is planted in front of
## him; kneeling behind it he cranks the windlass to full draw, rests the
## crossbow on its top and looses a heavy quarrel that pins the foe back.
func anim_pavise_shot(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var pv := {"type": "pavise_wall", "p": a.position + Vector2(dir * 14, 0), "h": 0.0, "facing": dir, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(pv)
	for i in 8:
		pv["h"] = float(i + 1) / 8.0
		await wait(1)
	shake = 2.5
	_dust(pv["p"])
	await wait(8)
	# down behind it, cranking hard
	a.set_pose("aim", {"crouch": 8, "stance": 10, "spanned": false, "loaded": false})
	await wait(6)
	for i in 16:
		a.set_pose("ready", {"arm": 70, "sword": 95, "crouch": 9, "stance": 10, "lean": 24, "spanned": false, "loaded": false,
			"crank": i * 70.0})
		if i % 5 == 4:
			_text_pop("CLICK", a.position + Vector2(-10, -38 - (i / 5) * 6), Color(0.85, 0.85, 0.9))
		await wait(2)
	a.set_pose("aim", {"crouch": 8, "stance": 10, "sword": -4})
	a.glint = 1.0
	await wait(24)
	# the heavy quarrel
	a.set_pose("aim", {"crouch": 8, "stance": 10, "sword": -4, "spanned": false, "loaded": false})
	shake = 4.0
	flash = 0.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 22, -19), "v": Vector2(dir * 460.0, 0),
		"facing": float(dir), "power": true, "siege": true, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	fx.append({"type": "wave", "p": a.position + Vector2(dir * 20, -15), "v": Vector2(dir * 120.0, 0), "facing": dir, "life": 1.0, "age": 0.0})
	while (d.position.x - w["p"].x) * dir > 6.0:
		_streak_fx(w["p"] - Vector2(dir * 12, 0), 24.0)
		await wait(1)
	w["life"] = 0.0
	impact(a, d, true)
	if not d.shielded:
		_knock(d, dir, 16.0)
	await wait(24)
	pv["life"] = 0.0
	await _span(a, 1)
	a.set_pose("ready")
	a.stance = "neutral"


## Crossbow critical (scene 4): he lights a pitch-soaked bolt from a tinder
## pot, takes careful aim through the smoke and looses a fire quarrel that
## streaks across trailing flame and bursts on the foe.
func anim_fire_quarrel(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("aim", {"sword": 70, "arm": 60})
	await wait(6)
	var tip := a.position + Vector2(dir * 14, -6)
	for i in 14:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": tip + Vector2(rng.randf_range(-2, 2), 0),
				"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 60)), "r": rng.randf_range(1.5, 2.5), "life": 1.0, "age": 0.0})
		await wait(1)
	_text_pop("FWOOSH", a.position + Vector2(-14, -42), Color(1, 0.7, 0.3))
	a.set_pose("aim")
	a.glint = 1.0
	var aimtip := a.position + Vector2(dir * 26, -21)
	for i in 20:
		if i % 2 == 0:
			fx.append({"type": "ember", "p": aimtip, "v": Vector2(-dir * 10, -rng.randf_range(20, 50)), "r": 1.8, "life": 1.0, "age": 0.0})
		await wait(1)
	# loose
	a.set_pose("aim", {"spanned": false, "loaded": false})
	shake = 2.5
	var w := {"type": "arrow", "p": a.position + Vector2(dir * 20, -19), "v": Vector2(dir * 340.0, 0),
		"facing": float(dir), "power": true, "siege": false, "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		fx.append({"type": "ember", "p": w["p"] - Vector2(dir * 8, 0), "v": Vector2(-dir * 20, -rng.randf_range(5, 25)),
			"r": rng.randf_range(1.6, 2.8), "life": 1.0, "age": 0.0})
		await wait(1)
	w["life"] = 0.0
	flash = 0.8
	shake = 5.0
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(-dir * 4, -20), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 160),
			"col": Color(1, rng.randf_range(0.4, 0.85), 0.15), "life": 1.0, "age": 0.0})
	_spell_fire(d.position + Vector2(0, -4), true)
	impact(a, d, true)
	await wait(30)
	await _span(a, 1)
	a.set_pose("ready")
	a.stance = "neutral"


## Fusilier far critical: down on one knee for a volley, the smoke rolls out,
## "CHARGE!", and he comes through it at a dead run, bayonet levelled, to
## drive it home.
func anim_fire_and_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"musket": true, "arm": 0, "sword": 0, "lean": 4, "crouch": 8, "stance": 10, "match": true})
	await wait(16)
	var muzzle := a.position + Vector2(dir * 28, -16)
	_muzzle_blast(muzzle, dir, true)
	_text_pop("BOOM!", muzzle + Vector2(dir * 6 - 10, -20), Color(1, 0.8, 0.4))
	for i in 4:
		fx.append({"type": "puff", "p": muzzle + Vector2(dir * (8 + i * 8), rng.randf_range(-4, 2)),
			"v": Vector2(dir * 10, -6), "r": 4.0, "life": 1.0, "age": 0.0})
	var hit_x := d.position.x - dir * 6.0
	fx.append({"type": "streak", "p": Vector2((muzzle.x + hit_x) * 0.5, muzzle.y - 4), "len": absf(hit_x - muzzle.x), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(16)
	# fix... CHARGE!
	a.set_pose("ready")
	_text_pop("CHARGE!", a.position + Vector2(-16, -42), Color(1, 0.85, 0.5))
	a.glint = 1.0
	await wait(12)
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 9.0)
		a.set_pose("charge", {"stance": 6 if k % 2 == 0 else 13, "crouch": 4 if k % 2 == 0 else 6})
		if k % 3 == 0:
			_dust(a.position + Vector2(-dir * 4, 0))
		k += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 3})
	a.position.x += dir * 4.0
	_streak_fx(a.position + Vector2(dir * 28, -17), 30.0)
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Fusilier close critical: a butt-stroke to the jaw with the musket stock, a
## low sweep that takes the foe off their feet, and the bayonet driven down.
func anim_butt_and_bayonet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# butt-stroke: stock swung up and forward into the jaw
	a.set_pose("ready", {"arm": 120, "sword": 30, "lean": -6})
	await wait(6)
	a.set_pose("ready", {"arm": -30, "sword": 160, "lean": 22, "stance": 12, "echo": 1})
	_light_hit(a, d)
	shake = 3.0
	d.set_pose("hurt", {"lean": -24})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(12)
	# the low sweep
	a.set_pose("ready", {"arm": 100, "sword": -170, "lean": 10, "crouch": 7})
	await wait(5)
	a.set_pose("ready", {"arm": 60, "sword": 170, "lean": 30, "crouch": 8, "stance": 13, "echo": 2})
	_light_hit(a, d)
	_dust(d.position)
	var hefty := _hefty(d)
	if not hefty:
		d.set_pose("fallen")
	else:
		d.set_pose("hurt", {"lean": -30})
	await wait(12)
	# the bayonet driven down
	var y0 := a.position.y
	for i in 6:
		a.position.y = y0 - sin(float(i + 1) / 6.0 * PI * 0.5) * 10.0
		a.set_pose("windup", {"arm": -100, "sword": -60})
		await wait(1)
	a.glint = 1.0
	await wait(4)
	for i in 3:
		a.position.y = lerpf(y0 - 10.0, y0, float(i + 1) / 3.0)
		a.set_pose("ready", {"arm": 60, "sword": 60 if not hefty else 20, "lean": 30, "crouch": 6, "echo": 3})
		await wait(1)
	a.position.y = y0
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Violet occult flames licking up from around a point.
func _occult_flames(p: Vector2, n: int, spread: float) -> void:
	for i in n:
		fx.append({"type": "ember", "p": p + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-3, 2)),
			"v": Vector2(rng.randf_range(-15, 15), -rng.randf_range(40, 110)), "r": rng.randf_range(1.6, 3.6),
			"col": Color(0.7, 0.35, 1.0), "life": 1.0, "age": 0.0})


## Occult: a seal flares on the ground under the foe and violet fire pours
## up out of it.
func _spell_occult(p: Vector2, big: bool) -> void:
	fx.append({"type": "groundseal", "p": p, "r": 14.0 if big else 11.0, "rot": 0.0, "col": Color(0.75, 0.4, 1.0),
		"life": 1.0, "age": 0.0})
	await wait(8)
	for i in (12 if big else 8):
		_occult_flames(p, 3 if big else 2, 9.0)
		await wait(1)


## Occultist far critical: the grimoire opens and he begins the rite
## ("VENI..."); the world darkens and a summoning seal draws itself under
## the foe, runes rising off it. "VENI!" A vast shadow hand reaches up out of
## the seal, closes round them, squeezes, and crushes.
func anim_the_summoning(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast")
	a.glint = 1.0
	_text_pop("VENI...", a.position + Vector2(dir * 4 - 14, -50), Color(0.8, 0.6, 1.0))
	await _tween_dim(0.6, 16)
	var seal := {"type": "groundseal", "p": d.position, "r": 2.0, "rot": 0.0, "col": Color(0.75, 0.4, 1.0),
		"hold": true, "life": 1.0, "age": 0.0}
	fx.append(seal)
	for i in 24:
		seal["r"] = lerpf(2.0, 22.0, (i + 1) / 24.0)
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-18, 18), 0),
				"v": Vector2(0, -rng.randf_range(40, 80)), "col": Color(0.8, 0.55, 1.0), "life": 1.0, "age": 0.0})
		await wait(1)
	_text_pop("VENI!", a.position + Vector2(dir * 4 - 12, -58), Color(0.9, 0.7, 1.0))
	a.set_pose("cast_up")
	shake = 3.0
	var hand := {"type": "shadowhand", "p": d.position + Vector2(0, 1), "rise": 0.0, "grip": 0.0, "life": 1.0, "age": 0.0}
	fx.append(hand)
	for i in 14:
		var f := float(i + 1) / 14.0
		hand["rise"] = 1.0 - (1.0 - f) * (1.0 - f)
		if i % 2 == 0:
			_occult_flames(d.position, 2, 10.0)
		await wait(1)
	await wait(8)
	for i in 8:
		hand["grip"] = (i + 1) / 8.0
		await wait(1)
	d.set_pose("hurt")
	_light_hit(a, d)
	for k in 2:
		await wait(10)
		shake = 3.0
		d.flash = 0.6
		d.set_pose("hurt")
		_occult_flames(d.position + Vector2(0, -16), 4, 8.0)
	await wait(10)
	impact(a, d, true)
	shake = 8.0
	_occult_flames(d.position + Vector2(0, -10), 24, 12.0)
	for i in 10:
		var f2 := float(i + 1) / 10.0
		hand["rise"] = 1.0 - f2
		hand["grip"] = 1.0 - f2 * 0.3
		await wait(1)
	hand["life"] = 0.0
	seal["hold"] = false
	await wait(24)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Occultist close critical: he tears a page out of the grimoire; it catches
## violet fire in his fingers, he flings it onto the foe's chest where it
## sticks, and "...BURN." It goes up in a burst of violet flame.
func anim_forbidden_page(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast")
	await wait(10)
	_text_pop("RIIP", a.position + Vector2(dir * 8 - 10, -46), Color(0.92, 0.86, 0.7))
	var pg := {"type": "page", "p": a.position + Vector2(dir * 10, -26), "rot": 0.0, "burn": 0.0, "life": 1.0, "age": 0.0}
	fx.append(pg)
	a.set_pose("ready", {"arm": -30})
	for i in 18:
		pg["burn"] = (i + 1) / 18.0 * 0.5
		pg["p"] += Vector2(0, -0.3)
		pg["rot"] = sin(i * 0.4) * 0.3
		if i % 3 == 0:
			_occult_flames(pg["p"], 1, 2.0)
		await wait(1)
	# flung onto the foe
	a.set_pose("cast", {"lean": 14, "stance": 11})
	var p0: Vector2 = pg["p"]
	var p1 := d.position + Vector2(-dir * 3, -22)
	for i in 7:
		pg["p"] = p0.lerp(p1, (i + 1) / 7.0)
		pg["rot"] = (i + 1) * 0.9 * dir
		await wait(1)
	pg["rot"] = 0.0
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(6)
	_text_pop("...BURN.", a.position + Vector2(dir * 4 - 18, -50), Color(0.85, 0.6, 1.0))
	for i in 22:
		pg["burn"] = 0.5 + (i + 1) / 22.0 * 0.5
		pg["p"] = d.position + Vector2(-dir * 3, -22)
		if i % 2 == 0:
			_occult_flames(pg["p"], 1, 3.0)
		await wait(1)
	pg["life"] = 0.0
	flash = 1.0
	impact(a, d, true)
	shake = 7.0
	_occult_flames(p1, 30, 10.0)
	await wait(26)
	a.set_pose("ready")
	await _tween_dim(0.0, 12)


## Monk far critical: a long pull from the abbey's ale jug ("GLUG GLUG"),
## "AHH!", the jug tossed over his shoulder to smash; then he hitches up his
## habit, charges and lands one enormous haymaker.
func anim_holy_spirits(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"jug": true})
	await wait(10)
	a.set_pose("idle", {"jug": true, "swig": true, "lean": -14})
	_text_pop("GLUG GLUG", a.position + Vector2(dir * 4 - 20, -48), Color(1.0, 0.85, 0.5))
	await wait(30)
	a.set_pose("ready", {"lean": 8})
	_text_pop("AHH!", a.position + Vector2(dir * 4 - 10, -56), Color(1.0, 0.9, 0.6))
	var jg := {"type": "jug", "p": a.position + Vector2(-dir * 2, -30), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(jg)
	var j0: Vector2 = jg["p"]
	var j1 := Vector2(a.position.x - dir * 40.0, GROUND - 2.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		jg["p"] = j0.lerp(j1, f) - Vector2(0, sin(f * PI) * 18.0)
		jg["spin"] = -f * TAU * 1.5 * dir
		await wait(1)
	jg["life"] = 0.0
	for i in 10:
		fx.append({"type": "spark", "p": j1, "v": Vector2(rng.randf_range(-60, 60), -rng.randf_range(30, 100)),
			"col": Color(0.65, 0.38, 0.22) if i % 2 == 0 else Color(1.0, 0.85, 0.45), "life": 1.0, "age": 0.0})
	a.glint = 1.0
	shake = 2.0
	await wait(10)
	# the charge
	var tx := d.position.x - dir * _reach(a, d)
	var k := 0
	while (tx - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, tx, 6.0)
		a.set_pose("run" if (k / 3) % 2 == 0 else "run2", {"flare": 2.0})
		if k % 6 == 0:
			_dust(a.position)
		k += 1
		await wait(1)
	# the haymaker
	a.set_pose("windup", {"arm": 150, "lean": -10})
	await wait(7)
	a.set_pose("thrust", {"echo": 3})
	_streak_fx(a.position + Vector2(dir * 16, -22), 18.0)
	impact(a, d, true)
	_knock(d, dir, 8.0)
	shake = 8.0
	await wait(26)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Monk close critical: six punches, each counted off in Roman numerals,
## then a gathered breath and the seventh, an uppercut that lifts the foe off
## their feet. "VII!"
func anim_seven_penances(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var nums := ["I", "II", "III", "IV", "V", "VI"]
	# one count over the foe's head, ticking up with each blow
	var tp := d.position + Vector2(-dir * 6 - 6, -46)
	var tally := {"type": "text", "s": "", "p": tp, "col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0}
	fx.append(tally)
	for i in 6:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 2, "arm": -6.0 + (i % 3) * 6.0})
		tally["s"] = nums[i]
		tally["p"] = tp
		tally["life"] = 1.0
		_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 3)
		d.flash = 0.5
		d.set_pose("hurt")
		shake = 1.5
		await wait(5)
		a.set_pose("ready")
		await wait(2)
	a.set_pose("thrust_wind", {"crouch": 8})
	a.glint = 1.0
	await wait(12)
	a.set_pose("flick", {"echo": 3})
	tally["s"] = "VII!"
	tally["p"] = tp + Vector2(0, -16)
	tally["life"] = 1.0
	tally["col"] = Color(1.0, 0.8, 0.3)
	impact(a, d, true)
	if not _hefty(d):
		await _toss_up(d, 30.0, 20)
	await wait(22)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## A point in a's node space (what the "grab" and "rope" pose keys take).
func _node_pt(a: Fighter, p: Vector2) -> Vector2:
	return Vector2((p.x - a.position.x) * a.facing, p.y - a.position.y) / (Fighter.S * a.size)


## Gaze: the eye fixes on the foe and a ray of golden light lances out.
func _spell_gaze(a: Fighter, p: Vector2, big: bool) -> void:
	var from := _fist_pt(a)
	var to := p + Vector2(-a.facing * 3, -18)
	var w := 3.0 if big else 2.0
	var bm := {"type": "beam", "a": from, "b": from, "w": w, "col": Color(1.0, 0.75, 0.2), "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	for i in 5:
		bm["b"] = from.lerp(to, (i + 1) / 5.0)
		await wait(1)
	for i in (14 if big else 9):
		bm["w"] = w + sin(i * 1.7) * 0.7
		if i % 2 == 0:
			fx.append({"type": "spark", "p": to, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": Color(1.0, 0.85, 0.4), "life": 1.0, "age": 0.0})
		await wait(1)
	bm["hold"] = false


## Gazer far critical: the world dims and the great eye opens wide; light
## pours into it from all around until the iris blazes, then a withering ray
## burns across the field and holds on the foe, ash streaming off them.
func anim_withering_gaze(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("cast", {"stare": 0.0})
	_text_pop("...", a.position + Vector2(-4, -60), Color(1.0, 0.85, 0.4))
	await _tween_dim(0.75, 12)
	for i in 30:
		a.set_pose("cast", {"stare": (i + 1) / 30.0})
		var ep := _fist_pt(a)
		var ang := rng.randf() * TAU
		fx.append({"type": "spark", "p": ep + Vector2.from_angle(ang) * rng.randf_range(18, 30),
			"v": -Vector2.from_angle(ang) * rng.randf_range(70, 120), "col": Color(1.0, 0.8, 0.3), "life": 0.8, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	shake = 4.0
	flash = 0.8
	var from := _fist_pt(a)
	var bm := {"type": "beam", "a": from, "b": from, "w": 3.0, "col": Color(1.0, 0.7, 0.15), "hold": true, "life": 1.0, "age": 0.0}
	fx.append(bm)
	var to := d.position + Vector2(-dir * 3, -20.0 if not d.mounted else -32.0)
	for i in 5:
		bm["b"] = from.lerp(to, (i + 1) / 5.0)
		bm["w"] = 3.0 + i
		await wait(1)
	d.set_pose("hurt")
	for i in 36:
		to = d.position + Vector2(-dir * 3, -20.0 if not d.mounted else -32.0)
		bm["b"] = to
		bm["w"] = 7.0 + sin(i * 1.3) * 1.5
		shake = maxf(shake, 2.0)
		d.flash = 0.6 if i % 4 < 2 else 0.0
		if i % 2 == 0:
			fx.append({"type": "spark", "p": to + Vector2(rng.randf_range(-6, 6), rng.randf_range(-10, 10)),
				"v": Vector2(dir * rng.randf_range(10, 50), -rng.randf_range(30, 90)),
				"col": Color(0.55, 0.5, 0.48) if i % 4 == 0 else Color(1.0, 0.6, 0.2), "life": 1.0, "age": 0.0})
		if i % 9 == 0:
			_knock(d, dir, 2.0)
		await wait(1)
	impact(a, d, true)
	bm["hold"] = false
	for i in 16:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -rng.randf_range(4, 34)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(20, 60)), "col": Color(0.5, 0.46, 0.44), "life": 1.0, "age": 0.0})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Gazer close critical: the front tentacles whip out and coil round the
## foe, reel them up to the eye ("SKREEE!"), and hold them there while rings
## of light roll out of the iris; the foe sags, spellbound, and the eye
## flares point-blank before it lets them drop.
func anim_stare_down(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	var dy := -30.0 if d.mounted else -16.0
	var start := a.position + Vector2(dir * 8, -16)
	for i in 6:
		a.set_pose("ready", {"grab": _node_pt(a, start.lerp(d.position + Vector2(0, dy), (i + 1) / 6.0))})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var d0 := d.position
	var near := Vector2(a.position.x + dir * 27.0, GROUND - 10.0)
	if hefty:
		near = Vector2(lerpf(d0.x, a.position.x, 0.3), GROUND)
	_text_pop("SKREEE!", a.position + Vector2(dir * 4 - 18, -62), Color(1.0, 0.8, 0.4))
	for i in 14:
		var f := float(i + 1) / 14.0
		d.position = d0.lerp(near, f * f * (3.0 - 2.0 * f))
		d.set_pose("hurt")
		a.set_pose("ready", {"grab": _node_pt(a, d.position + Vector2(0, dy))})
		await wait(1)
	var hy := {"type": "hypno", "p": _fist_pt(a), "r": 4.0, "rot": 0.0, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(hy)
	await _tween_dim(0.5, 8)
	for i in 40:
		a.set_pose("cast", {"grab": _node_pt(a, d.position + Vector2(0, dy)), "stare": (i + 1) / 40.0})
		hy["p"] = _fist_pt(a)
		hy["r"] = lerpf(4.0, 16.0, (i + 1) / 40.0)
		if i == 18:
			d.set_pose("hurt", {"lean": -8, "arm": 100, "sword": 140})
			fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
		await wait(1)
	flash = 1.0
	shake = 5.0
	var from := _fist_pt(a)
	var bm := {"type": "beam", "a": from, "b": d.position + Vector2(-dir * 2, dy - 2.0), "w": 9.0, "col": Color(1.0, 0.75, 0.2),
		"life": 1.0, "age": 0.0}
	fx.append(bm)
	impact(a, d, true)
	hy["hold"] = false
	await wait(10)
	a.set_pose("ready")
	if not hefty:
		var y0 := d.position.y
		for i in 6:
			d.position.y = lerpf(y0, GROUND, (i + 1) / 6.0)
			await wait(1)
		d.position.y = GROUND
		shake = 2.0
		_dust(d.position)
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Landsknecht far critical: the drum rolls ("RUM-PUM-PUM!") and he stamps
## in time with the great sword on his shoulder, bellows, and charges; at
## the foe he whirls the zweihander round in a full turn, cut and rising
## cut, and the pay comes pouring out ("DOUBLE PAY!").
func anim_double_pay(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("RUM-PUM-PUM!", a.position + Vector2(dir * 4 - 26, -60), Color(1.0, 0.85, 0.5))
	for i in 4:
		a.set_pose("idle", {"arm": -110, "sword": -140, "stance": 4 + (i % 2) * 4, "lean": 0})
		shake = 1.2
		_dust(a.position + Vector2(dir * (2 if i % 2 == 0 else -4), 0))
		await wait(9)
	_text_pop("FOR DOUBLE PAY!", a.position + Vector2(dir * 4 - 34, -66), Color(1.0, 0.75, 0.3))
	a.set_pose("crit_ready", {"arm": -110, "sword": -140})
	await wait(14)
	a.trail = true
	a.set_pose("charge", {"arm": -120, "sword": -150})
	var target_x := d.position.x - dir * (_reach(a, d) + 2.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 7.0)
		await wait(1)
	a.trail = false
	a.set_pose("windup", {"echo": 1})
	await wait(4)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -80, 70, 26, Color(1, 0.9, 0.6))
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(5)
	# the turn: round he goes with the blade
	a.facing = -dir
	a.set_pose("slash", {"lean": 10, "echo": 2})
	await wait(3)
	a.facing = dir
	a.set_pose("lowwind", {"echo": 1})
	await wait(4)
	a.set_pose("slash_up", {"echo": 3})
	_arc(a, 80, -90, 26, Color(1, 0.9, 0.6))
	impact(a, d, true)
	for i in 14:
		fx.append({"type": "coin", "p": d.position + Vector2(rng.randf_range(-4, 4), -22),
			"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(90, 170)), "spin": rng.randf() * TAU, "life": 1.0, "age": 0.0})
	_text_pop("DOUBLE PAY!", a.position + Vector2(dir * 4 - 26, -62), Color(1.0, 0.85, 0.3))
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Landsknecht close critical: he tosses the zweihander up, catches it by
## the blade ("MORDHAU!"), steps in and brings the crossguard down on the
## foe like a war hammer; then flips it back and leans on it, point down.
func anim_mordhau(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"arm": -30, "sword": -90})
	await wait(6)
	# the flip
	for i in 8:
		a.set_pose("ready", {"arm": -40, "sword": -90 + (i + 1) * 22.5, "mord": i >= 4})
		await wait(1)
	a.glint = 1.0
	_text_pop("MORDHAU!", a.position + Vector2(dir * 4 - 20, -60), Color(1.0, 0.85, 0.5))
	a.set_pose("windup", {"mord": true})
	await wait(14)
	# a step in: the cross only reaches half as far as the point
	var x1 := d.position.x - dir * 24.0
	if (x1 - a.position.x) * dir > 0.0:
		for i in 4:
			a.position.x = lerpf(a.position.x, x1, 0.5 if i < 3 else 1.0)
			await wait(1)
	a.set_pose("slash", {"mord": true, "echo": 2})
	await wait(1)
	_text_pop("CLANG!", d.position + Vector2(-16, -52), Color(1, 1, 0.8))
	for i in 10:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -30), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
			"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 8.0
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	await wait(20)
	# flip it back and lean on it
	for i in 4:
		a.set_pose("ready", {"arm": 20, "sword": 65 - (i + 1) * 40, "mord": i < 2})
		await wait(1)
	a.set_pose("idle", {"arm": 70, "sword": 90, "lean": 6})
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Roughly where the cowboy's gun hand is: aim from it.
func _cow_aim(a: Fighter, d: Fighter) -> float:
	var h := a.position + Vector2(a.facing * 8, -46)
	var to := d.position + Vector2(0, -22.0 if not d.mounted else -34.0)
	return rad_to_deg(atan2(to.y - h.y, absf(to.x - h.x) + 0.01))


## One shot from the cowboy's six-shooter: a flash at the muzzle and a
## tracer down to the foe (or past them).
func _cow_bang(a: Fighter, d: Fighter, hit: bool) -> void:
	var dir := a.facing
	var mz := _whip_tip(a)
	flash = maxf(flash, 0.3)
	shake = maxf(shake, 1.2)
	for i in 5:
		fx.append({"type": "spark", "p": mz, "v": Vector2(dir * rng.randf_range(50, 130), rng.randf_range(-30, 30)),
			"col": Color(1, rng.randf_range(0.6, 0.95), 0.3), "life": 0.6, "age": 0.0})
	fx.append({"type": "puff", "p": mz + Vector2(dir * 3, 0), "v": Vector2(dir * 14, -8), "r": 2.0, "life": 0.6, "age": 0.0})
	var to := d.position + Vector2(-dir * 5, -22.0 if not d.mounted else -34.0)
	if not hit:
		to = d.position + Vector2(dir * 30, -30)
	fx.append({"type": "tracer", "a": mz, "b": to, "life": 1.0, "age": 0.0})
	if hit:
		_sparks(to, dir, 3)


## The cowboy's shot: the six-shooter comes up from the saddle, one shot,
## the kick of the recoil.
func _cow_shot(a: Fighter, d: Fighter, outcome: String) -> void:
	var ang := _cow_aim(a, d)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(10)
	if outcome == "miss":
		_dodge(d, _away(a, d))
	_cow_bang(a, d, outcome != "miss")
	_text_pop("BANG", a.position + Vector2(a.facing * 6 - 10, -62), Color(1, 0.85, 0.5))
	a.set_pose("aim", {"sword": ang - 30, "arm": ang - 12})
	if outcome != "miss":
		impact(a, d, false)
	await wait(4)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(4)


## A twirl of the six-shooter round the finger, and back in the holster.
func _cow_twirl(a: Fighter) -> void:
	for i in 12:
		a.set_pose("ready", {"arm": 20, "sword": 30 + (i + 1) * 60, "echo": 1})
		await wait(1)
	a.set_pose("idle")


## Cowboy critical (scene 3): the horse rears ("YEEHAW!"), the lasso spins
## up overhead and sails out over the foe; the horse sits back on its haunches,
## the rope snaps taut and the foe is yanked off their feet and flung down
## in front of the horse, and the six-shooter finishes it.
func anim_rope_and_ride(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	for i in 8:
		a.set_pose("ready", {"rear": -(i + 1) * 3.0})
		await wait(1)
	_text_pop("YEEHAW!", a.position + Vector2(dir * 4 - 18, -76), Color(1, 0.85, 0.5))
	await wait(12)
	for i in 6:
		a.set_pose("ready", {"rear": -24.0 + (i + 1) * 4.0})
		await wait(1)
	shake = 2.0
	_dust(a.position + Vector2(dir * 12, 0))
	await _tween_dim(0.5, 10)
	a.set_pose("ready", {"rope": "twirl"})
	await wait(40)
	var dy := -34.0 if d.mounted else -20.0
	var h0 := a.position + Vector2(dir * 10, -52)
	var tgt := d.position + Vector2(0, dy)
	for i in 12:
		var f := float(i + 1) / 12.0
		var pt := h0.lerp(tgt, f) - Vector2(0, sin(f * PI) * 22.0)
		a.set_pose("thrust", {"rope": _node_pt(a, pt), "loop": lerpf(5.5, 3.8, f), "sag": 0.0})
		await wait(1)
	for i in 4:
		a.set_pose("thrust", {"rope": _node_pt(a, tgt + Vector2(0, i)), "loop": lerpf(3.8, 2.8, (i + 1) / 4.0), "sag": 0.0})
		await wait(1)
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var hefty := _hefty(d)
	for i in 6:
		a.set_pose("ready", {"rope": _node_pt(a, d.position + Vector2(0, dy)), "loop": 2.8, "sag": 0.0, "rear": -(i + 1) * 3.5})
		await wait(1)
	var d0 := d.position
	var land := a.position.x + dir * 48.0
	if hefty:
		land = lerpf(d0.x, a.position.x, 0.25)
	for i in 16:
		var f := float(i + 1) / 16.0
		d.position = Vector2(lerpf(d0.x, land, f), GROUND - (0.0 if hefty else sin(f * PI) * 30.0))
		d.set_pose("hurt" if hefty else "dodge")
		a.set_pose("ready", {"rope": _node_pt(a, d.position + Vector2(0, dy)), "loop": 2.8, "sag": 1.0 + f * 3.0, "rear": -21.0 + f * 21.0})
		if hefty and i % 3 == 0:
			_dust(d.position)
		await wait(1)
	d.position.y = GROUND
	d.set_pose("hurt")
	shake = 4.0
	_dust(d.position)
	await wait(6)
	var ang := _cow_aim(a, d)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(8)
	flash = 1.0
	_cow_bang(a, d, true)
	_text_pop("BANG!", a.position + Vector2(dir * 8 - 12, -64), Color(1, 0.85, 0.5))
	impact(a, d, true)
	a.set_pose("aim", {"sword": ang - 30, "arm": ang - 12})
	await wait(4)
	a.set_pose("aim", {"sword": ang, "arm": ang})
	await wait(24)
	await _cow_twirl(a)
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Cowboy critical (scene 4): "HEADS OR TAILS?" A coin flicked high off the
## thumb; the six-shooter tracks it up and fires. PING! The bullet glances
## off the coin and comes down into the foe. A breath of smoke off the barrel.
func anim_ricochet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	a.set_pose("idle")
	await wait(10)
	a.glint = 1.0
	_text_pop("HEADS OR TAILS?", Vector2(clampf(a.position.x - 32.0, 4.0, W - 66.0), a.position.y - 74.0), Color(1, 0.85, 0.5))
	await _tween_dim(0.5, 10)
	await wait(10)
	var coin := {"type": "coin", "p": a.position + Vector2(dir * 10, -46), "v": Vector2(dir * 18.0, -200.0), "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(coin)
	a.set_pose("ready", {"arm": -40})
	await wait(6)
	for i in 26:
		var cp: Vector2 = coin["p"]
		var hp := a.position + Vector2(dir * 8, -50)
		var ang := maxf(-85.0, rad_to_deg(atan2(cp.y - hp.y, absf(cp.x - hp.x) + 0.01)))
		a.set_pose("aim", {"sword": ang, "arm": maxf(ang, -70.0)})
		await wait(1)
	var c2: Vector2 = coin["p"]
	coin["life"] = 0.0
	var mz := _whip_tip(a)
	flash = 0.6
	shake = 1.5
	fx.append({"type": "tracer", "a": mz, "b": c2, "life": 1.0, "age": 0.0})
	fx.append({"type": "puff", "p": mz, "v": Vector2(0, -10), "r": 2.0, "life": 0.6, "age": 0.0})
	_text_pop("PING!", c2 + Vector2(-10, -14), Color(1, 1, 0.7))
	for i in 12:
		fx.append({"type": "spark", "p": c2, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 110),
			"col": Color(1.0, 0.85, 0.3) if i % 2 == 0 else Color(1, 1, 1), "life": 1.0, "age": 0.0})
	await wait(4)
	var to := d.position + Vector2(-dir * 3, -22.0 if not d.mounted else -34.0)
	fx.append({"type": "tracer", "a": c2, "b": to, "life": 1.0, "age": 0.0})
	flash = 1.0
	impact(a, d, true)
	await wait(26)
	a.set_pose("ready", {"arm": -50, "sword": -80})
	for i in 14:
		if i % 3 == 0:
			fx.append({"type": "puff", "p": _whip_tip(a), "v": Vector2(rng.randf_range(-4, 4), -14), "r": 1.6, "life": 0.7, "age": 0.0})
		await wait(1)
	await _cow_twirl(a)
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Adventurer far critical: the whip lashes up and wraps round a bough
## overhead; she leaps, swings down across the field on it boots first into
## the foe, lets go at the bottom of the arc and lands in a crouch.
func anim_swing_across(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var A := Vector2(d.position.x - dir * 24.0, 34.0)
	var bough := {"type": "bough", "p": A, "facing": float(dir), "life": 1.0, "age": 0.0}
	fx.append(bough)
	await wait(8)
	var GO := Vector2(dir * 2.0, -34.0)  # the whip hand while hanging, from the feet
	var L := GROUND - 2.0 + GO.y - A.y
	var s0 := (A.x - a.position.x) * dir / L
	if s0 > 0.9:
		# too far to reach in one swing: run in first
		s0 = 0.9
		var rx := A.x - dir * L * s0
		a.set_pose("run")
		while absf(rx - a.position.x) > 0.5:
			a.position.x = move_toward(a.position.x, rx, 5.0)
			a.set_pose("run" if int(a.position.x / 10.0) % 2 == 0 else "run2")
			await wait(1)
	s0 = maxf(s0, 0.3)
	var th0 := asin(s0)
	a.set_pose("windup")
	await wait(6)
	for i in 3:
		a.set_pose("slash_up", {"lash": 0.5 + 0.2 * i, "aim": _node_pt(a, A)})
		await wait(1)
	a.set_pose("slash_up", {"wrap": _node_pt(a, A)})
	_text_pop("HYAH!", a.position + Vector2(dir * 4 - 12, -56), Color(1, 0.85, 0.5))
	for i in 6:
		fx.append({"type": "spark", "p": A, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 80),
			"col": Color(0.5, 0.35, 0.2), "life": 1.0, "age": 0.0})
	shake = 1.5
	await wait(12)
	# the leap up onto the arc
	var p0 := a.position
	var g0 := A + Vector2(-dir * sin(th0), cos(th0)) * L - GO
	for i in 8:
		var f := float(i + 1) / 8.0
		a.position = p0.lerp(g0, f) - Vector2(0, sin(f * PI) * 6.0)
		a.set_pose("jump", {"wrap": _node_pt(a, A)})
		await wait(1)
	# the swing
	a.trail = true
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		var th := lerpf(th0, 0.0, f * f * (3.0 - 2.0 * f))
		a.position = A + Vector2(-dir * sin(th), cos(th)) * L - GO
		if th > 0.2:
			a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 0.5, "kang": 40.0})
		else:
			a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 1.0, "kang": 5.0, "lean": -14})
		await wait(1)
	impact(a, d, true)
	_text_pop("WHAM!", d.position + Vector2(-14, -50), Color(1, 1, 0.8))
	a.set_pose("jump", {"wrap": _node_pt(a, A), "kick": 1.0, "kang": 5.0, "lean": -14})
	await wait(3)
	a.trail = false
	# she rebounds off the kick, swinging back up, then lets go
	for i in 8:
		var f := float(i + 1) / 8.0
		var th := 0.4 * sin(f * PI * 0.5)
		a.position = A + Vector2(-dir * sin(th), cos(th)) * L - GO
		a.set_pose("jump", {"wrap": _node_pt(a, A)})
		await wait(1)
	a.set_pose("jump", {"lash": 0.2})
	var y0 := a.position.y
	for i in 7:
		var f := float(i + 1) / 7.0
		a.position.y = lerpf(y0, GROUND, f * f)
		a.position.x -= dir * 1.0
		await wait(1)
	a.position.y = GROUND
	bough["fade"] = true
	a.set_pose("crouch_low", {"lash": 0.0})
	_dust(a.position)
	await wait(14)
	a.set_pose("ready")
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Adventurer close critical: "GOT YOU!" The whip wraps round the foe; she
## hauls back hard and the unwinding whip spins them like a top; while
## they reel, one big crack.
func anim_spin_the_top(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("windup")
	await wait(5)
	for i in 3:
		a.set_pose("slash", {"lash": 0.5 + 0.2 * i, "aim": _wrap_pt(a, d)})
		await wait(1)
	a.set_pose("slash", {"wrap": _wrap_pt(a, d)})
	_light_hit(a, d)
	d.set_pose("hurt")
	_text_pop("GOT YOU!", a.position + Vector2(dir * 4 - 18, -58), Color(1, 0.85, 0.5))
	await wait(12)
	a.set_pose("ready", {"lean": -16, "stance": 10, "arm": 150, "sword": 170, "wrap": _wrap_pt(a, d)})
	await wait(5)
	a.set_pose("ready", {"lean": -22, "stance": 12, "arm": 165, "sword": 175, "lash": 0.35, "wang": 175.0})
	shake = 2.0
	var f0 := d.facing
	for i in 28:
		d.facing = 1 if (i / 2) % 2 == 0 else -1
		d.set_pose("dodge" if i % 4 < 2 else "hurt")
		if i % 3 == 0:
			fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-8, 8), -1),
				"v": Vector2(rng.randf_range(-70, 70), -rng.randf_range(10, 40)), "col": Color(0.78, 0.65, 0.42), "life": 1.0, "age": 0.0})
		await wait(1)
	d.facing = f0
	d.set_pose("hurt", {"lean": -10})
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	for i in 3:
		a.set_pose("slash", {"lash": 0.45 + 0.18 * i, "echo": 2})
		await wait(1)
	a.set_pose("slash", {"lash": 1.0, "crack": true, "echo": 3})
	await wait(1)
	_sparks(_whip_tip(a), dir, 8)
	impact(a, d, true)
	await wait(28)
	a.set_pose("ready", {"lash": 0.0})
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kobold far critical: "YIP YIP YIP!" Three more kobolds come scurrying in
## from all sides and the whole pack mobs the foe, stabbing in turn; the last
## leaps on top, and then they scatter, the real one hopping back home.
func anim_kobold_swarm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	_text_pop("YIP YIP YIP!", a.position + Vector2(dir * 4 - 26, -44), Color(1.0, 0.7, 0.35))
	await wait(14)
	var tx := d.position.x
	var x0 := a.position.x
	var starts := [Vector2(clampf(tx + dir * 110.0, -20.0, W + 20.0), GROUND), Vector2(clampf(tx + dir * 80.0, -20.0, W + 20.0), GROUND),
		Vector2(clampf(x0 - dir * 70.0, -20.0, W + 20.0), GROUND)]
	var spots := [Vector2(tx + dir * 15.0, GROUND), Vector2(tx + dir * 25.0, GROUND), Vector2(tx - dir * 26.0, GROUND)]
	var cl := []
	for i in 3:
		var sp: Vector2 = starts[i]
		cl.append({"pos": sp, "pose": _pose_of(a, "run"), "facing": 1 if tx > sp.x else -1, "a": 1.0})
	a.clones = cl
	var a0 := a.position
	var a1 := Vector2(tx - dir * 15.0, GROUND)
	for i in 18:
		var f := float(i + 1) / 18.0
		var rp := "run" if (i / 3) % 2 == 0 else "run2"
		for k in 3:
			cl[k]["pos"] = (starts[k] as Vector2).lerp(spots[k], f)
			cl[k]["pose"] = _pose_of(a, rp)
		a.position = a0.lerp(a1, f)
		a.set_pose(rp)
		await wait(1)
	for k in 3:
		cl[k]["pose"] = _pose_of(a, "ready")
	a.set_pose("ready")
	await wait(4)
	# the mob: everyone stabs in turn, round and round
	for r in 2:
		for k in 4:
			if k < 3:
				cl[k]["pose"] = _pose_of(a, "thrust", {"echo": 1})
			else:
				a.set_pose("thrust", {"echo": 1})
			_light_hit(a, d)
			d.set_pose("hurt")
			await wait(3)
			if k < 3:
				cl[k]["pose"] = _pose_of(a, "ready")
			else:
				a.set_pose("ready")
	_text_pop("STAB STAB!", d.position + Vector2(-20, -44), Color(1, 1, 0.8))
	# one leaps on the foe's head and they all go in together
	var top: Dictionary = cl[1]
	var tp0: Vector2 = top["pos"]
	for i in 6:
		var f := float(i + 1) / 6.0
		top["pos"] = tp0.lerp(Vector2(tx + dir * 3.0, GROUND - 30.0), f) - Vector2(0, sin(f * PI) * 8.0)
		top["pose"] = _pose_of(a, "jump")
		await wait(1)
	for k in 3:
		cl[k]["pose"] = _pose_of(a, "plunge" if k == 1 else "thrust", {"echo": 2})
	a.set_pose("thrust", {"echo": 2})
	impact(a, d, true)
	await wait(14)
	# scatter
	_text_pop("YIP!", a.position + Vector2(-6, -40), Color(1.0, 0.7, 0.35))
	var from := []
	for k in 3:
		from.append(cl[k]["pos"])
		cl[k]["facing"] = 1 if (starts[k] as Vector2).x > (from[k] as Vector2).x else -1
	var a2 := a.position
	a.facing = -dir
	for i in 18:
		var f := float(i + 1) / 18.0
		var rp2 := "run" if (i / 3) % 2 == 0 else "run2"
		for k in 3:
			var pk: Vector2 = (from[k] as Vector2).lerp(starts[k], f)
			pk.y = minf(pk.y, GROUND) if k != 1 else lerpf(GROUND - 30.0, GROUND, minf(1.0, f * 3.0))
			cl[k]["pos"] = Vector2((from[k] as Vector2).lerp(starts[k], f).x, pk.y)
			cl[k]["pose"] = _pose_of(a, rp2)
		a.position = a2.lerp(Vector2(x0, GROUND), f)
		a.set_pose(rp2)
		await wait(1)
	a.clones = []
	a.position = Vector2(x0, GROUND)
	a.facing = dir
	a.set_pose("ready")
	await wait(12)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Kobold close critical: a handful of dirt flung in the foe's eyes ("HEH
## HEH!"), a dive between their legs, three quick stabs from behind, a hop
## up for one in the back, and a scamper back round.
func anim_dirty_trick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var x0 := a.position.x
	await _crit_charge(a)
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash_up")
	for i in 16:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 8, -14),
			"v": Vector2(dir * rng.randf_range(90, 180), -rng.randf_range(30, 110)), "col": Color(0.6, 0.45, 0.25), "life": 1.0, "age": 0.0})
	_text_pop("HEH HEH!", a.position + Vector2(dir * 4 - 16, -40), Color(1.0, 0.7, 0.35))
	await wait(4)
	d.flash = 0.4
	d.set_pose("hurt", {"lean": -18, "arm": -60})
	await wait(12)
	# through the legs
	var x1 := clampf(d.position.x + dir * 20.0, 14.0, W - 14.0)
	a.trail = true
	a.set_pose("crit_dash", {"crouch": 8, "lean": 60})
	while absf(x1 - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, x1, 8.0)
		await wait(1)
	a.trail = false
	a.facing = -dir
	a.set_pose("ready")
	await wait(4)
	for i in 3:
		a.set_pose("thrust", {"echo": 1})
		_light_hit(a, d)
		d.set_pose("hurt")
		if i == 0:
			_text_pop("STAB STAB STAB!", d.position + Vector2(-30, -46), Color(1, 1, 0.8))
		await wait(4)
		a.set_pose("ready")
		await wait(2)
	# the hop and the one in the back
	for i in 5:
		a.position.y = GROUND - sin((i + 1) / 5.0 * PI * 0.5) * 14.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("plunge", {"echo": 2})
	impact(a, d, true)
	for i in 5:
		a.position.y = lerpf(GROUND - 14.0, GROUND, (i + 1) / 5.0)
		await wait(1)
	a.position.y = GROUND
	await wait(16)
	# and back round the long way, with a hop over
	var p0 := a.position
	a.facing = dir
	a.set_pose("jump")
	for i in 16:
		var f := float(i + 1) / 16.0
		a.position = Vector2(lerpf(p0.x, x0, f), GROUND - sin(f * PI) * 34.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(10)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lord far critical: the royal spear raised high, a ring of light ("FOR THE
## REALM!"); hurled the length of the field trailing gold, it runs the foe
## through, and comes back to his hand in a flash.
func anim_sovereign_lance(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -110, "sword": -85})
	_text_pop("FOR THE REALM!", a.position + Vector2(dir * 4 - 28, -62), Color(1.0, 0.9, 0.5))
	for i in 20:
		var ang := float(i) / 20.0 * TAU
		fx.append({"type": "spark", "p": _fist_pt(a) + Vector2.from_angle(ang) * 10.0, "v": -Vector2.from_angle(ang) * 30.0,
			"col": Color(1.0, 0.88, 0.4), "life": 0.8, "age": 0.0})
		await wait(1)
	a.glint = 1.0
	await wait(6)
	a.set_pose("thrust_wind", {"lean": -10})
	await wait(10)
	a.set_pose("thrust", {"noweapon": true, "echo": 2})
	shake = 2.0
	var w := {"type": "javelin", "p": a.position + Vector2(dir * 16, -22), "v": Vector2(dir * 330.0, 0), "facing": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	while (d.position.x - w["p"].x) * dir > 6.0:
		fx.append({"type": "spark", "p": w["p"] - Vector2(dir * 14, rng.randf_range(-1, 1)), "v": Vector2(-dir * 20, rng.randf_range(-15, 15)),
			"col": Color(1.0, 0.85, 0.35), "life": 0.7, "age": 0.0})
		await wait(1)
	impact(a, d, true)
	for i in 14:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -20), "v": Vector2(dir * rng.randf_range(40, 140), rng.randf_range(-70, 70)),
			"col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
	await wait(4)
	w["life"] = 0.0
	await wait(14)
	# it returns: a flash of gold and the spear is in his hand again
	flash = 0.5
	a.set_pose("ready")
	a.glint = 1.0
	for i in 10:
		fx.append({"type": "spark", "p": a.position + Vector2(dir * 6, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30, 70),
			"col": Color(1.0, 0.9, 0.5), "life": 0.8, "age": 0.0})
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Lord close critical: "KNEEL!" A low sweep of the shaft takes the foe's
## legs and drops them to one knee; he vaults up on the spear and drives it
## down on them.
func anim_royal_decree(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("KNEEL!", a.position + Vector2(dir * 4 - 12, -60), Color(1.0, 0.9, 0.5))
	a.set_pose("lowwind")
	await wait(8)
	a.set_pose("slash", {"sword": 110, "arm": 70, "crouch": 7, "echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -6), "facing": dir, "from": 40.0, "to": 150.0,
		"r": 18.0, "col": Color(1.0, 0.9, 0.6), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	d.set_pose("hurt", {"crouch": 8, "lean": 24, "stance": 9})
	shake = 2.0
	_dust(d.position)
	await wait(14)
	# the vault
	var p0 := a.position
	var p1 := Vector2(d.position.x - dir * 14.0, GROUND - 30.0)
	a.set_pose("jump", {"sword": -70, "arm": -70})
	for i in 10:
		var f := float(i + 1) / 10.0
		a.position = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 8.0)
		await wait(1)
	a.glint = 1.0
	await wait(4)
	a.set_pose("plunge", {"echo": 3, "sword": 75})
	for i in 4:
		a.position.y = lerpf(GROUND - 30.0, GROUND - 6.0, (i + 1) / 4.0)
		await wait(1)
	impact(a, d, true)
	for i in 12:
		fx.append({"type": "spark", "p": d.position + Vector2(0, -16), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 120),
			"col": Color(1.0, 0.9, 0.5), "life": 1.0, "age": 0.0})
	await wait(6)
	for i in 4:
		a.position.y = lerpf(GROUND - 6.0, GROUND, (i + 1) / 4.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("ready")
	await wait(24)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Pharaoh far critical: the sceptre raised ("BEHOLD!"), the sky darkens and
## a cloud of locusts pours off the ankh, sweeps across the field and
## swallows the foe, biting and biting, before it lifts away.
func anim_plague_of_locusts(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -105, "sword": -90})
	_text_pop("BEHOLD!", a.position + Vector2(dir * 4 - 14, -62), Color(1.0, 0.85, 0.4))
	await _tween_dim(0.65, 12)
	var sw := {"type": "swarm", "p": _fist_pt(a), "r": 2.0, "n": 50, "hold": true, "life": 1.0, "age": 0.0}
	fx.append(sw)
	for i in 24:
		sw["r"] = lerpf(2.0, 14.0, (i + 1) / 24.0)
		sw["p"] = _fist_pt(a) + Vector2(0, -4)
		await wait(1)
	a.set_pose("thrust", {"sword": 0})
	var s0: Vector2 = sw["p"]
	var s1 := d.position + Vector2(0, -20)
	for i in 20:
		var f := float(i + 1) / 20.0
		sw["p"] = s0.lerp(s1, f) - Vector2(0, sin(f * PI) * 16.0)
		sw["r"] = lerpf(14.0, 18.0, f)
		await wait(1)
	for i in 40:
		sw["p"] = d.position + Vector2(0, -20)
		if i % 8 == 0:
			_light_hit(a, d)
			d.set_pose("hurt" if (i / 8) % 2 == 0 else "dodge")
		await wait(1)
	impact(a, d, true)
	sw["hold"] = false
	for i in 20:
		sw["p"] += Vector2(0, -2.0)
		sw["r"] += 1.5
		await wait(1)
	a.set_pose("ready")
	await wait(16)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Pharaoh close critical: "SLEEP." A gold sarcophagus rises from the sand
## behind the foe, its lid swung open; strips of linen stream from the ankh
## and haul them inside; the lid slams (CLANG); a long moment; it opens
## again and they stagger out, and the coffin sinks back into the sand.
func anim_eternal_rest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	a.set_pose("crit_ready", {"arm": -105, "sword": -90})
	_text_pop("SLEEP.", a.position + Vector2(dir * 4 - 12, -62), Color(1.0, 0.85, 0.4))
	var cx := clampf(d.position.x + dir * 16.0, 16.0, W - 16.0)
	var sc := {"type": "sarco", "p": Vector2(cx, GROUND + 50.0), "open": 1.0, "side": float(dir), "life": 1.0, "age": 0.0}
	if hefty:
		sc["p"] = Vector2(d.position.x, GROUND + 50.0)
		sc["open"] = 0.0
	fx.append(sc)
	for i in 16:
		sc["p"] = Vector2(sc["p"].x, lerpf(GROUND + 50.0, GROUND, (i + 1) / 16.0))
		if i % 2 == 0:
			_dust(Vector2(sc["p"].x, GROUND))
		shake = maxf(shake, 1.5)
		await wait(1)
	await wait(8)
	if hefty:
		# too big to put away: the coffin topples onto them instead
		a.set_pose("thrust", {"sword": 0})
		for i in 6:
			sc["p"] = Vector2(sc["p"].x, GROUND - 6.0 * (i + 1) / 6.0)
			await wait(1)
		impact(a, d, true)
		_text_pop("CLANG!", d.position + Vector2(-14, -58), Color(1, 1, 0.8))
	else:
		# the linen
		a.set_pose("thrust", {"sword": 0})
		var strips := []
		for k in 3:
			var ln := {"type": "linen", "a": _fist_pt(a), "b": _fist_pt(a), "hold": true, "life": 1.0, "age": 0.0}
			strips.append(ln)
			fx.append(ln)
		for i in 8:
			for k in 3:
				strips[k]["a"] = _fist_pt(a)
				strips[k]["b"] = (_fist_pt(a) as Vector2).lerp(d.position + Vector2(0, -10.0 - k * 7.0), (i + 1) / 8.0)
			await wait(1)
		_light_hit(a, d)
		d.set_pose("hurt", {"arm": 90, "sword": 100, "lean": 0})
		await wait(8)
		var d0 := d.position
		for i in 10:
			d.position.x = lerpf(d0.x, cx, (i + 1) / 10.0)
			for k in 3:
				strips[k]["a"] = _fist_pt(a)
				strips[k]["b"] = d.position + Vector2(0, -10.0 - k * 7.0)
			await wait(1)
		for k in 3:
			strips[k]["hold"] = false
		# the lid slams
		for i in 6:
			sc["open"] = 1.0 - (i + 1) / 6.0
			await wait(1)
		d.alpha = 0.0
		shake = 5.0
		flash = 0.4
		_text_pop("CLANG!", Vector2(cx - 14, GROUND - 64), Color(1, 1, 0.8))
		await wait(30)
		impact(a, d, true)
		for i in 3:
			shake = 3.0
			await wait(8)
		# out they come
		for i in 6:
			sc["open"] = (i + 1) / 6.0
			await wait(1)
		d.alpha = 1.0
		d.set_pose("hurt")
		var d1 := d.position
		for i in 8:
			d.position.x = lerpf(d1.x, d0.x, (i + 1) / 8.0)
			await wait(1)
	await wait(14)
	# and back into the sand
	for i in 14:
		sc["p"] = Vector2(sc["p"].x, lerpf(GROUND, GROUND + 50.0, (i + 1) / 14.0))
		if i % 3 == 0:
			_dust(Vector2(sc["p"].x, GROUND))
		await wait(1)
	sc["life"] = 0.0
	a.set_pose("ready")
	await wait(12)
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Where the fist is on screen (from the last drawn frame).
func _fist_pt(a: Fighter) -> Vector2:
	return a.position + Vector2(a.facing * a._tip.x, a._tip.y) * Fighter.S * a.size


## Snow bursting off a blow: white and ice-blue flecks and a soft cloud.
func _snow_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)),
			"v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 130),
			"col": Color(0.95, 0.98, 1.0) if i % 3 != 0 else Color(0.7, 0.85, 1.0), "life": 1.0, "age": 0.0})


## Snow sifting down over the field between the two fighters.
func _snowfall(a: Fighter, d: Fighter, n: int) -> void:
	var mx := (a.position.x + d.position.x) * 0.5
	for i in n:
		fx.append({"type": "confetti", "p": Vector2(mx + rng.randf_range(-120, 120), GROUND - rng.randf_range(60, 150)),
			"v": Vector2(rng.randf_range(-10, 10), rng.randf_range(4, 18)), "spin": rng.randf_range(2.0, 6.0),
			"col": Color(0.95, 0.98, 1.0), "life": 1.0, "age": 0.0})


## Yeti in melee: a wide haymaker from high, a rising uppercut from low;
## either way snow bursts off the fur on the hit.
func _yeti_strike(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	if a.stance == "low":
		a.set_pose("thrust_wind", {"crouch": 7})
		if outcome == "miss":
			_dodge(d, _away(a, d))
		await wait(7)
		a.set_pose("flick", {"echo": 2})
		if outcome != "miss":
			impact(a, d, false)
			if a.yeti:
				_snow_burst(d.position + Vector2(-dir * 4, -22), 6)
		a.stance = "high"
		await wait(14)
		return
	var windup: int = {"neutral": 9, "dodged": 7, "high": 5}.get(a.stance, 9)
	a.set_pose("windup", {"arm": 150, "lean": -10})
	if outcome == "miss":
		_dodge(d, _away(a, d))
	await wait(windup)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 18, -26), 16.0)
	if outcome != "miss":
		impact(a, d, false)
		if a.yeti:
			_snow_burst(d.position + Vector2(-dir * 4, -20), 6)
	a.stance = "low"
	await wait(14)


## Yeti at range: he scoops up snow, packs it, and lobs a snowball.
func _snowball_throw(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	a.set_pose("slash", {"crouch": 8, "lean": 34, "arm": 60})
	_snow_burst(a.position + Vector2(dir * 10, -2), 5)
	await wait(8)
	a.set_pose("thrust_wind")
	await wait(1)
	var sb := {"type": "snowball", "p": _fist_pt(a), "r": 3.0, "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sb)
	await wait(8)
	a.set_pose("thrust", {"echo": 1})
	var p0: Vector2 = sb["p"]
	var p1 := d.position + Vector2(-dir * 3, -20)
	if outcome == "miss":
		_dodge(d, _away(a, d))
		p1 = d.position + Vector2(dir * 14, -2)
	var n := maxi(10, int(absf(p1.x - p0.x) / 8.0))
	for i in n:
		var f := float(i + 1) / n
		sb["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 16.0)
		sb["spin"] = f * TAU * dir
		await wait(1)
	sb["life"] = 0.0
	_snow_burst(p1, 12)
	if outcome != "miss":
		impact(a, d, outcome == "crit")
	await wait(14)
	a.set_pose("ready")
	a.stance = "neutral"


## Yeti far critical: a roar that shakes snow out of the sky; he beats his
## chest, tears a boulder of packed snow out of the ground, heaves it
## overhead and hurls it, and it bursts over the foe like an avalanche.
func anim_avalanche(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready", {"arm": -100, "lean": -12})
	_text_pop("ROOOAR!", a.position + Vector2(dir * 4 - 20, -74), Color(0.8, 0.93, 1.0))
	shake = 5.0
	_snowfall(a, d, 30)
	await wait(16)
	# chest beats, snow shaken loose from the fur
	for i in 4:
		a.set_pose("ready", {"arm": 75.0 if i % 2 == 0 else 105.0, "lean": -8})
		shake = 2.0
		_snow_burst(a.position + Vector2(dir * 4, -38), 3)
		await wait(6)
	# both fists into the ground, and up comes a boulder of snow
	a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 60})
	await wait(1)
	var r := 4.0
	var sb := {"type": "snowball", "p": a.position + Vector2(dir * 12, -4), "r": r, "spin": 0.0, "life": 1.0, "age": 0.0}
	fx.append(sb)
	_snow_burst(a.position + Vector2(dir * 12, -2), 10)
	shake = 3.0
	await wait(8)
	a.set_pose("crit_ready", {"arm": -95, "crouch": 4})
	await wait(1)
	var g0: Vector2 = sb["p"]
	var top := _fist_pt(a)
	for i in 16:
		var f := float(i + 1) / 16.0
		r = lerpf(4.0, 12.0, f)
		sb["r"] = r
		sb["p"] = g0.lerp(top - Vector2(0, r - 2.0), f)
		if i % 4 == 0:
			_snow_burst(sb["p"] + Vector2(rng.randf_range(-r, r), r), 2)
		await wait(1)
	_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -90), Color(0.8, 0.93, 1.0))
	await wait(10)
	# the heave
	a.set_pose("thrust_wind", {"lean": -16})
	await wait(1)
	sb["p"] = _fist_pt(a) - Vector2(0, r - 2.0)
	await wait(8)
	a.set_pose("thrust", {"echo": 2, "lean": 30})
	var p0: Vector2 = sb["p"]
	var p1 := d.position + Vector2(-dir * 4, -22)
	var n := maxi(14, int(absf(p1.x - p0.x) / 7.0))
	for i in n:
		var f := float(i + 1) / n
		sb["p"] = p0.lerp(p1, f) - Vector2(0, sin(f * PI) * 24.0)
		sb["spin"] = f * TAU * 1.5 * dir
		await wait(1)
	sb["life"] = 0.0
	impact(a, d, true)
	shake = 9.0
	_snow_burst(p1, 40)
	for i in 5:
		fx.append({"type": "puff", "p": d.position + Vector2(rng.randf_range(-14, 14), -rng.randf_range(4, 30)),
			"v": Vector2(rng.randf_range(-30, 30), -rng.randf_range(5, 20)), "r": 3.5,
			"col": Color(0.94, 0.97, 1.0), "life": 1.0, "age": 0.0})
	_snowfall(a, d, 20)
	await wait(30)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Yeti close critical: he grabs the foe in both fists, hoists them high
## over his head with a roar and slams them down into the snow. Anything too
## big to lift gets both fists brought down on it like a hammer instead.
func anim_abominable_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	var hefty := _hefty(d)
	# the lunging grab
	a.set_pose("thrust", {"echo": 1, "arm": -10})
	_light_hit(a, d)
	d.set_pose("hurt")
	await wait(8)
	var d0 := d.position
	if not hefty:
		a.set_pose("crit_ready", {"arm": -95, "lean": -10})
		await wait(1)
		# held flat overhead: the foe's hips (their pivot) just above his fists
		var over := Vector2(a.position.x - dir * 2.0, _fist_pt(a).y - 16.0 - Fighter.PIVOT.y * Fighter.S * d.size)
		for i in 14:
			var f := float(i + 1) / 14.0
			d.position = d0.lerp(over, f) - Vector2(0, sin(f * PI) * 6.0)
			d.set_pose("hurt", {"rot": -90.0 * f})
			await wait(1)
		_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -96), Color(0.8, 0.93, 1.0))
		shake = 2.0
		await wait(14)
		# and down
		a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 40, "echo": 2})
		for i in 6:
			d.position = over.lerp(d0, float(i + 1) / 6.0)
			d.set_pose("hurt", {"rot": -90.0})
			await wait(1)
		d.position = d0
		d.set_pose("hurt")
	else:
		# too big to lift: both fists raised high, brought down like a hammer
		a.set_pose("crit_ready", {"arm": -100, "lean": -14})
		a.glint = 1.0
		_text_pop("HRRAAGH!", a.position + Vector2(dir * 4 - 22, -80), Color(0.8, 0.93, 1.0))
		await wait(16)
		a.set_pose("slash", {"crouch": 10, "lean": 40, "arm": 40, "echo": 2})
		await wait(2)
	impact(a, d, true)
	shake = 9.0
	_snow_burst(d.position + Vector2(0, -4), 30)
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 10, 0))
	_snowfall(a, d, 14)
	await wait(28)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Martial artist far critical: a kiai, a sprint, and a soaring flying kick
## from far out; she lands in a blur of punches and finishes with a palm
## strike that bursts in a ring of ki.
func anim_soaring_kick(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	_text_pop("HYAAH!", a.position + Vector2(-14, -40), Color(1, 0.85, 0.5))
	a.set_pose("crit_ready")
	await wait(10)
	# the sprint
	var launch := d.position.x - dir * (_reach(a, d) + 56.0)
	var k := 0
	while (launch - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, launch, 8.0)
		a.set_pose("run" if k % 2 == 0 else "run2")
		k += 1
		await wait(1)
	# the leap and the flying kick
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) + 2.0)
	for i in 14:
		var f := float(i + 1) / 14.0
		a.position.x = lerpf(x0, x1, f)
		a.position.y = GROUND - sin(f * PI) * 24.0
		if f < 0.35:
			a.set_pose("jump")
		else:
			a.set_pose("slash_up", {"kick": 1.0, "kang": 12.0, "lean": -34, "arm": -110, "echo": 1})
			if i % 2 == 0:
				_streak_fx(a.position + Vector2(-dir * 6, -14), 18.0)
		await wait(1)
	a.position.y = GROUND
	_light_hit(a, d)
	shake = 3.0
	_knock(d, dir, 4.0)
	await wait(3)
	a.set_pose("ready")
	await wait(4)
	# the flurry
	if absf(d.position.x - a.position.x) > _reach(a, d):
		a.position.x = d.position.x - dir * _reach(a, d)
	for i in 12:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 3, "arm": -8.0 + (i % 3) * 8.0})
		if i % 2 == 0:
			_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 2)
			d.flash = 0.5
			d.set_pose("hurt")
		await wait(1)
	# the palm strike
	a.set_pose("windup", {"crouch": 6})
	a.glint = 1.0
	await wait(8)
	a.set_pose("thrust", {"echo": 3, "crouch": 6, "stance": 14})
	fx.append({"type": "kiring", "p": d.position + Vector2(-dir * 4, -20), "r": 5.0, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Martial artist close critical: a blur of punches, a spinning back kick, an
## uppercut that launches the foe into the air, and she leaps after them to
## bring an axe kick down and slam them into the ground.
func anim_rising_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for i in 10:
		a.set_pose("slash" if i % 2 == 0 else "thrust", {"echo": 3, "arm": -6.0 + (i % 3) * 6.0})
		if i % 2 == 0:
			_sparks(d.position + Vector2(-dir * 5, -20 + rng.randf_range(-5, 5)), dir, 2)
			d.flash = 0.5
			d.set_pose("hurt")
		await wait(1)
	# the spinning back kick
	a.set_pose("ready")
	await wait(2)
	a.facing = -dir
	a.set_pose("ready", {"lean": 6})
	await wait(3)
	a.set_pose("slash_up", {"kick": 1.0, "kang": 176.0, "lean": 24, "arm": 40})
	_light_hit(a, d)
	shake = 3.0
	await wait(8)
	a.facing = dir
	a.set_pose("ready", {"crouch": 7})
	await wait(5)
	# the uppercut, and the foe goes up
	var hefty := _hefty(d)
	a.set_pose("flick", {"echo": 2})
	_light_hit(a, d)
	_text_pop("HAH!", a.position + Vector2(-8, -40), Color(1, 0.85, 0.5))
	if not hefty:
		_toss_up(d, 34.0, 22)
	await wait(4)
	# up after them, the heel raised high...
	var y0 := a.position.y
	for i in 8:
		a.position.y = y0 - sin(float(i + 1) / 8.0 * PI * 0.5) * 30.0
		a.set_pose("jump")
		await wait(1)
	a.set_pose("slash_up", {"kick": 1.0, "kang": -80.0, "lean": -10, "arm": -100})
	a.glint = 1.0
	await wait(4)
	# ...and down
	for i in 6:
		a.position.y = lerpf(y0 - 30.0, y0, float(i + 1) / 6.0)
		a.set_pose("plunge", {"echo": 1})
		await wait(1)
	a.position.y = y0
	if not hefty:
		d.position.y = GROUND
	_dust(d.position)
	_dust(d.position + Vector2(-dir * 10, 0))
	impact(a, d, true)
	await wait(24)
	a.set_pose("ready")
	a.stance = "neutral"
	await _tween_dim(0.0, 12)


## Spray of water flung up from a point.
func _splash(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-5, 5), rng.randf_range(-4, 4)),
			"v": Vector2(rng.randf_range(-100, 100), -rng.randf_range(40, 150)),
			"col": Color(0.55, 0.85, 1.0) if rng.randf() < 0.7 else Color(0.95, 1.0, 1.0), "life": 1.0, "age": 0.0})


## Fish rider far critical: the harpoon is hurled on its rope and bites into
## the foe; the rider hauls them in hand over hand while the fish surges
## forward, then drives the harpoon home in a burst of spray.
func anim_tidal_harpoon(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust_wind", {"gallop": true})
	a.glint = 1.0
	await wait(10)
	a.set_pose("thrust", {"noweapon": true, "gallop": true})
	var hand := a.position + Vector2(dir * 10, -50)
	var w := {"type": "harpoon", "f": a, "p": hand, "pal": a.pal, "slack": true, "life": 1.0, "age": 0.0}
	fx.append(w)
	var dy := -30.0 if d.mounted else -22.0
	var n := 8
	for i in n:
		w["p"] = hand.lerp(d.position + Vector2(-dir * 4, dy), float(i + 1) / n)
		await wait(1)
	_light_hit(a, d)
	_splash(d.position + Vector2(-dir * 4, dy), 8)
	w["slack"] = false
	await wait(8)
	# haul them in
	d.reacting = true
	var pull_to := a.position.x + dir * (_reach(a, d) - 6.0)
	var k := 0
	while (d.position.x - pull_to) * dir > 0.5:
		d.position.x = move_toward(d.position.x, pull_to, 6.0)
		w["p"] = d.position + Vector2(-dir * 4, dy)
		a.set_pose("ready", {"noweapon": true, "gallop": true, "arm": 150 if k % 6 < 3 else 120})
		if k % 3 == 0:
			_dust(d.position)
		k += 1
		await wait(1)
	d.reacting = false
	w["life"] = 0.0
	a.set_pose("thrust_wind", {"gallop": true, "echo": 1, "sword": 20})
	await wait(5)
	a.set_pose("thrust", {"gallop": true, "echo": 2, "sword": 24})
	_streak_fx(a.position + Vector2(dir * 34, -26), 50.0)
	impact(a, d, true)
	_splash(d.position + Vector2(-dir * 4, dy), 22)
	shake = 7.0
	await wait(22)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Fish rider close critical: a whirlpool of spray spins up around the foe,
## three lightning harpoon jabs through it, then the fish wheels round and
## slaps them away with its tail.
func anim_maelstrom(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var dy := -30.0 if d.mounted else -20.0
	for k in 4:
		fx.append({"type": "arc", "c": d.position + Vector2(0, dy), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 12.0 + k * 4.0, "col": Color(0.45, 0.8, 1.0), "life": 1.0, "age": 0.0})
		_splash(d.position + Vector2(0, -4), 6)
		await wait(4)
	for k in 3:
		a.set_pose("thrust_wind", {"gallop": true, "sword": 16})
		await wait(3)
		a.set_pose("thrust", {"gallop": true, "echo": 2, "sword": 20.0 + (k - 1) * 8.0})
		_streak_fx(a.position + Vector2(dir * 32, -28 + (k - 1) * 5), 34.0)
		_light_hit(a, d)
		_splash(d.position + Vector2(-dir * 4, dy), 5)
		await wait(4)
	# the fish wheels round and its tail slaps the foe away
	a.position.x += dir * 12.0
	a.facing = -dir
	a.set_pose("ready", {"gallop": true})
	await wait(5)
	impact(a, d, true)
	_splash(d.position + Vector2(0, dy), 24)
	shake = 8.0
	await wait(10)
	a.facing = dir
	a.position.x -= dir * 12.0
	a.set_pose("ready")
	await wait(14)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## BONK: the foe sees stars for a moment.
func _bonk(d: Fighter) -> void:
	_text_pop("BONK!", d.position + Vector2(-10, -54 if d.mounted else -46), Color(1, 0.9, 0.3))
	fx.append({"type": "dizzy", "f": d, "dy": -46.0 if d.mounted else -36.0, "life": 1.0, "age": 0.0})


## Flail knight far critical: the flail whirls overhead faster and faster
## as the knight marches in, then comes down like a falling star: the ground
## shakes, the foe bounces, and sees stars.
func anim_iron_comet(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	var ang := -90.0
	for i in 18:
		ang += 20.0 + i * 2.5
		a.set_pose("crit_ready", {"chain": ang, "echo": 2 if i > 8 else 1})
		if i % 6 == 5:
			fx.append({"type": "arc", "c": a.position + Vector2(dir, -44), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 14.0, "col": Color(1, 0.9, 0.7), "life": 1.0, "age": 0.0})
		await wait(1)
	var tx := d.position.x - dir * (_reach(a, d) - 2.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5 or k < 8:
		a.position.x = move_toward(a.position.x, tx, 5.0)
		ang += 55.0
		a.set_pose("crit_ready", {"chain": ang, "echo": 2})
		if k % 4 == 0:
			fx.append({"type": "arc", "c": a.position + Vector2(dir, -44), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 14.0, "col": Color(1, 0.9, 0.7), "life": 1.0, "age": 0.0})
			shake = maxf(shake, 1.5)
		k += 1
		await wait(1)
	a.set_pose("windup", {"chain": -150.0, "echo": 2})
	a.glint = 1.0
	await wait(6)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -140, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 10.0
	flash = 0.6
	for x in [-14.0, 0.0, 14.0]:
		_dust(d.position + Vector2(x, 0))
	_toss_up(d, 14.0, 10)
	_bonk(d)
	await wait(34)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Flail knight close critical: a figure-eight storm of four alternating
## swings, a shove of the shield, then the flail held high overhead and one
## mighty bonk that leaves the foe seeing stars.
func anim_chain_storm(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		if k % 2 == 0:
			a.set_pose("windup")
			await wait(2)
			a.set_pose("slash", {"echo": 2})
			_arc(a, -120, 75, 26, Color.WHITE)
		else:
			a.set_pose("lowwind")
			await wait(2)
			a.set_pose("slash_up", {"echo": 2})
			_arc(a, 80, -95, 26, Color.WHITE)
		_light_hit(a, d)
		await wait(4)
	a.position.x += dir * 5.0
	a.set_pose("charge", {"chain": 100.0})
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	shake = 3.0
	await wait(6)
	a.position.x -= dir * 5.0
	a.set_pose("crit_ready", {"chain": -90.0})
	a.glint = 1.0
	await wait(12)
	a.set_pose("slash", {"echo": 3})
	_arc(a, -150, 80, 30, Color(1, 0.9, 0.7))
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_bonk(d)
	await wait(36)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Snow kicked up off the ground.
func _snow(p: Vector2) -> void:
	for i in 14:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(30, 90)), "col": Color(0.92, 0.96, 1.0),
			"life": 1.0, "age": 0.0})


## Reindeer far critical: a bellow under a flaring aurora, a charge across
## the field throwing up snow, antlers lowered into the foe, then a toss of
## the head that flings them into the air.
func anim_aurora_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	fx.append({"type": "aurora", "life": 1.0, "age": 0.0})
	a.set_pose("crit_ready")
	shake = 3.0
	for i in 2:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -52), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await wait(10)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, tx, 8.0)
		a.set_pose("charge")
		if k % 3 == 0:
			_snow(a.position + Vector2(-dir * 8, 0))
		k += 1
		await wait(1)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 32, -24), 40.0)
	_light_hit(a, d)
	await wait(5)
	a.set_pose("slash_up")
	impact(a, d, true)
	_snow(d.position)
	await _toss_up(d, 32.0, 16)
	await wait(18)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Reindeer close critical: pawing the snow, three raking sweeps of the
## antlers, then a rear and a crash down antlers-first.
func anim_antler_fury(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 3:
		a.set_pose("ready", {"rear": -8.0, "gore": 0.3})
		_snow(a.position + Vector2(dir * 12, 0))
		await wait(4)
		a.set_pose("ready", {"gore": 0.3})
		await wait(4)
	var seq := [["lowwind", "slash"], ["lowwind", "slash_up"], ["thrust_wind", "thrust"]]
	for k in 3:
		a.set_pose(seq[k][0])
		await wait(3)
		a.set_pose(seq[k][1], {"echo": 1})
		_claw_fx(a, d, k % 2 == 0)
		_light_hit(a, d)
		await wait(5)
	for i in 10:
		a.set_pose("ready", {"rear": -32.0 * (i + 1) / 10.0, "toss": 0.8})
		await wait(1)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -56), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(12)
	for i in 4:
		a.set_pose("ready", {"rear": -32.0 + (i + 1) * 8.0, "gore": 0.25 * (i + 1)})
		await wait(1)
	a.set_pose("thrust", {"echo": 2})
	shake = 9.0
	for x in [-10.0, 10.0, 30.0]:
		_snow(a.position + Vector2(dir * x, 0))
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The crowd loves it: red and white petals showering down over the arena.
func _crowd_petals(frames: int) -> void:
	for i in frames:
		for j in 3:
			fx.append({"type": "spark", "p": Vector2(rng.randf_range(10, W - 10), rng.randf_range(0, 90)),
				"v": Vector2(rng.randf_range(-40, 40), rng.randf_range(120, 220)),
				"col": Color(0.9, 0.15, 0.2) if rng.randf() < 0.6 else Color(1, 0.95, 0.9), "life": 1.0, "age": 0.0})
		await wait(1)


## Gladiator far critical: a salute to the crowd, spear raised and beaten on
## the shield; a sprint kicking up sand, then a leap that comes down spear
## first onto the foe.
func anim_lions_leap(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	for k in 2:
		a.set_pose("crit_ready", {"bash": 1.0})
		_sparks(a.position + Vector2(dir * 6, -30), dir, 5)
		shake = 1.5
		await wait(6)
		a.set_pose("crit_ready", {"bash": 0.0})
		await wait(5)
	a.trail = true
	var run_to := d.position.x - dir * 62.0
	var k2 := 0
	while (run_to - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, run_to, 9.0)
		a.set_pose("run" if k2 % 6 < 3 else "run2")
		if k2 % 4 == 0:
			_dust(a.position + Vector2(-dir * 6, 0))
		k2 += 1
		await wait(1)
	a.trail = false  # the leap is near vertical: afterimages would stack into a column
	a.set_pose("crouch_low")
	await wait(4)
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 16.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 48.0
		if f < 0.5:
			a.set_pose("jump", {"echo": 1})
		else:
			a.set_pose("plunge", {"sword": 60, "echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("plunge", {"sword": 45, "echo": 1})
	_streak_fx(d.position + Vector2(-dir * 4, -20), 40.0)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position + Vector2(-8, 0))
	_dust(d.position + Vector2(8, 0))
	await wait(16)
	a.trail = false
	a.set_pose("crit_ready")
	await _crowd_petals(20)
	await wait(10)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Gladiator close critical: a shield bash, two quick jabs high and low, the
## spear spun end over end, a heavy finishing thrust, and a salute while the
## crowd showers the arena with petals.
func anim_crowd_pleaser(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("ready", {"bash": 1.0})
	_sparks(d.position + Vector2(-dir * 6, -20), dir, 8)
	_light_hit(a, d)
	_knock(d, _away(a, d), 4.0)
	shake = 3.0
	await wait(7)
	for k in 2:
		a.set_pose("thrust_wind", {"echo": 1})
		await wait(2)
		a.set_pose("thrust", {"echo": 1, "sword": -10 if k == 0 else 12})
		_streak_fx(a.position + Vector2(dir * 26, -21 + k * 9), 28.0)
		_light_hit(a, d)
		await wait(4)
	for j in 8:
		a.set_pose("ready", {"sword": j * 45 + 45, "arm": 30, "echo": 2})
		if j % 4 == 3:
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -18), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			_light_hit(a, d)
		await wait(1)
	a.set_pose("thrust_wind", {"echo": 2})
	a.glint = 1.0
	await wait(7)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 60.0)
	impact(a, d, true)
	await wait(14)
	a.trail = false
	a.set_pose("crit_ready")
	await _crowd_petals(20)
	await wait(10)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


const PSI_COL := Color(0.88, 0.55, 1.0)


## A mote of the psychic field, drifting off a point.
func _psi_mote(p: Vector2) -> void:
	fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)),
		"v": Vector2(rng.randf_range(-30, 30), rng.randf_range(-40, 10)), "col": PSI_COL, "life": 1.0, "age": 0.0})


## Psychic far critical: the axe tears loose from the palm and flies at the
## foe, carves three passes around them, climbs, hangs blade-down, and drops
## like a guillotine before flying home to the hand.
func anim_mind_hurl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("thrust", {"noweapon": true})
	var w := {"type": "handaxe", "p": a.position + Vector2(dir * 16, -26), "v": Vector2.ZERO,
		"spin": float(dir), "pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var c := d.position + Vector2(0, -20)
	var p0: Vector2 = w["p"]
	var n := 10
	for i in n:
		var f := float(i + 1) / n
		w["p"] = p0.lerp(c + Vector2(-dir * 16, 0), f) + Vector2(0, -sin(f * PI) * 14.0)
		_psi_mote(w["p"])
		await wait(1)
	# three carving passes around the foe
	var a0 := PI if dir == 1 else 0.0
	for k in 3:
		for j in 8:
			var ang := a0 + dir * (j + 1) * TAU / 8.0
			w["p"] = c + Vector2(cos(ang) * 16.0, sin(ang) * 12.0)
			_psi_mote(w["p"])
			if j == 1:
				fx.append({"type": "cut", "p": c + Vector2(rng.randf_range(-4, 4), -4 + k * 4), "life": 1.0, "age": 0.0})
				_light_hit(a, d)
			await wait(1)
	# climb above the foe and hang there, blade down
	var top := c + Vector2(0, -46)
	p0 = w["p"]
	for i in 8:
		w["p"] = p0.lerp(top, float(i + 1) / 8.0)
		_psi_mote(w["p"])
		await wait(1)
	w["spin"] = 0.0
	a.set_pose("crit_ready", {"noweapon": true})
	for i in 14:
		_psi_mote(top + Vector2(0, 4))
		await wait(1)
	# the drop
	a.set_pose("slash", {"noweapon": true})
	for i in 5:
		w["p"] = top.lerp(c + Vector2(0, 4), float(i + 1) / 5.0)
		_streak_fx(w["p"] + Vector2(0, -10), 6.0)
		await wait(1)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position)
	for i in 10:
		_psi_mote(w["p"])
	await wait(16)
	# home to the hand
	w["spin"] = float(dir)
	p0 = w["p"]
	var home := a.position + Vector2(dir * 16, -26)
	for i in 10:
		w["p"] = p0.lerp(home, float(i + 1) / 10.0) + Vector2(0, -sin(float(i + 1) / 10.0 * PI) * 12.0)
		await wait(1)
	w["life"] = 0.0
	a.set_pose("ready")
	a.stance = "neutral"
	await wait(8)
	await _tween_dim(0.0, 12)


## Psychic close critical: the foe is lifted off the ground and held
## quivering in the air while the axe whirls overhead; then the palm comes
## down, slamming them into the earth as the axe cleaves after them.
func anim_psychic_crush(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crit_ready")
	d.reacting = true
	d.set_pose("hurt")
	var gy := d.position.y
	for i in 16:
		d.position.y = gy - 30.0 * (i + 1) / 16.0
		_psi_mote(d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)))
		if i % 5 == 0:
			fx.append({"type": "arc", "c": d.position + Vector2(0, -16), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 15.0 + i * 0.4, "col": PSI_COL, "life": 1.0, "age": 0.0})
		await wait(1)
	# held aloft, quivering, while the axe whirls in the air
	for k in 2:
		for j in 6:
			a.set_pose("crit_ready", {"sword": -90.0 + (j + 1) * 60.0, "echo": 2})
			d.position.x += 1.0 if j % 2 == 0 else -1.0
			_psi_mote(d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)))
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 4, -42), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 20.0, "col": PSI_COL, "life": 1.0, "age": 0.0})
	a.set_pose("windup")
	a.glint = 1.0
	await wait(6)
	# the slam
	a.set_pose("slash", {"echo": 3})
	_arc(a, -130, 80, 30, PSI_COL)
	_arc(a, -130, 80, 26, Color.WHITE)
	for i in 4:
		d.position.y = minf(gy, d.position.y + 9.0)
		await wait(1)
	d.position.y = gy
	d.reacting = false
	d.set_pose("ready")
	_dust(d.position)
	_dust(d.position + Vector2(dir * 6, 0))
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Pale motes of a soul tugged loose, drifting up off the target.
func _soul_wisps(d: Fighter, n: int) -> void:
	for i in n:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-6, 6), rng.randf_range(-28, -8)),
			"v": Vector2(rng.randf_range(-12, 12), -rng.randf_range(90, 200)), "col": Color(0.7, 1.0, 0.95),
			"life": 1.0, "age": 0.0})


## Pale motes shed by the spinning thrown scythe.
func _scythe_wake(p: Vector2, col: Color) -> void:
	for i in 2:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)),
			"v": Vector2(rng.randf_range(-15, 15), rng.randf_range(-30, 5)), "col": col, "life": 1.0, "age": 0.0})


## The thrown scythe reaping through the foe in passing.
func _scythe_cut(a: Fighter, d: Fighter, p: Vector2) -> void:
	fx.append({"type": "cut", "p": p, "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_soul_wisps(d, 4)


## A huge reaping crescent from the rider's seat: pale outer edge, white core.
func _reap_arc(a: Fighter, from_deg: float, to_deg: float, r: float) -> void:
	for k in 2:
		fx.append({"type": "arc", "c": a.position + Vector2(a.facing * 10, -36), "facing": a.facing,
			"from": from_deg, "to": to_deg, "r": r + 6.0 * (1 - k),
			"col": Color(0.6, 1.0, 0.95) if k == 0 else Color.WHITE, "life": 1.0, "age": 0.0})


## Reaper far critical: the scythe is hurled end over end as a pale spinning
## crescent. It reaps through the foe, swings round behind them and reaps
## again on the way home, while the thestral charges in to catch it and
## finish with one huge reaping sweep.
func anim_reaping_crescent(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var wisp := Color(0.65, 1.0, 0.95)
	await _crit_charge(a)
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.0
	await wait(12)
	# the throw
	a.set_pose("slash", {"noweapon": true})
	shake = 2.0
	var p0 := a.position + Vector2(dir * 14, -38)
	var w := {"type": "scythe", "p": p0, "v": Vector2.ZERO, "spin": float(dir), "facing": float(dir),
		"pal": a.pal, "life": 1.0, "age": 0.0}
	fx.append(w)
	var c := d.position + Vector2(0, -28 if d.mounted else -20)
	var far := c + Vector2(dir * 34, -10)
	var cut := false
	var n := 14
	for i in n:
		var f := float(i + 1) / n
		w["p"] = p0.lerp(far, f) + Vector2(0, -sin(f * PI) * 10.0)
		_scythe_wake(w["p"], wisp)
		if not cut and (w["p"].x - c.x) * dir >= 0.0:
			cut = true
			_scythe_cut(a, d, c)
		await wait(1)
	# it swings round behind the foe
	a.set_pose("crit_ready", {"noweapon": true})
	var hang: Vector2 = w["p"]
	for i in 6:
		w["p"] = hang + Vector2(dir * sin(float(i + 1) / 6.0 * PI) * 6.0, -float(i + 1))
		_scythe_wake(w["p"], wisp)
		await wait(1)
	# ...and comes home through the foe while the thestral charges to meet it
	a.trail = true
	var back: Vector2 = w["p"]
	var sx := a.position.x
	var tx := d.position.x - dir * _reach(a, d)
	cut = false
	n = 14
	for i in n:
		var f := float(i + 1) / n
		var px := a.position.x
		a.position.x = lerpf(sx, tx, f)
		a.set_pose("ready", {"gallop": true, "noweapon": true})
		_streak_fx(Vector2((px + a.position.x) * 0.5, GROUND - 24), 16.0)
		var hand := a.position + Vector2(dir * 14, -38)
		w["p"] = back.lerp(hand, f) + Vector2(0, sin(f * PI) * 12.0)
		_scythe_wake(w["p"], wisp)
		if not cut and (w["p"].x - c.x) * dir <= 0.0:
			cut = true
			_scythe_cut(a, d, c + Vector2(0, 6))
		await wait(1)
	if not cut:
		_scythe_cut(a, d, c + Vector2(0, 6))
	# the catch, and the harvest
	w["life"] = 0.0
	a.set_pose("windup", {"echo": 1})
	a.glint = 1.0
	_sparks(a.position + Vector2(dir * 14, -38), dir, 4)
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 30.0)
	impact(a, d, true)
	shake = 8.0
	_dust(d.position + Vector2(-dir * 4, 0))
	_soul_wisps(d, 18)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Reaper close critical: the thestral rears with a shriek while the scythe
## whirls overhead, then three reaps: a hook that drags the foe in, a rising
## cut, and the great downward harvest.
func anim_grim_harvest(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _rear(a, 8, 2)
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 26, -40), "facing": dir, "life": 1.0, "age": 0.0})
	for k in 2:
		for j in 6:
			a.set_pose("ready", {"rear": -38.0, "sword": -90.0 + (j + 1) * 60.0, "arm": -70, "echo": 2})
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 4, -50), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 22.0, "col": Color(0.6, 1.0, 0.95), "life": 1.0, "age": 0.0})
	for i in 3:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 12.67})
		await wait(1)
	_dust(a.position + Vector2(dir * 18, 0))
	shake = 3.0
	# the hook: reach past the foe and drag them in
	a.set_pose("through", {"echo": 1})
	await wait(4)
	a.set_pose("flick", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -34), "facing": dir, "from": 5.0, "to": 115.0,
		"r": 28.0, "col": Color(0.85, 1.0, 0.95), "life": 1.0, "age": 0.0})
	_light_hit(a, d)
	_knock(d, -_away(a, d), 6.0)
	await wait(7)
	# the rising cut
	a.set_pose("lowwind")
	await wait(3)
	a.set_pose("slash_up", {"echo": 2})
	_arc(a, 80, -90, 28, Color(0.9, 1.0, 1.0))
	_light_hit(a, d)
	await wait(6)
	# the harvest
	a.set_pose("windup")
	a.glint = 1.0
	await wait(8)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 28.0)
	impact(a, d, true)
	_soul_wisps(d, 18)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The reaper's SILENCER: the world goes black and still. The rider melts
## into the dark and rises again behind the foe, scythe already raised; one
## slow reaping pull, a pale soul drifts up, and the foe falls.
func anim_reaper_silencer(a: Fighter, d: Fighter) -> void:
	await _tween_dim(0.95, 20)
	a.glint = 1.0
	await wait(14)
	for i in 8:
		a.alpha = 1.0 - float(i + 1) / 8.0
		await wait(1)
	await wait(16)
	var away := _away(a, d)
	a.position.x = clampf(d.position.x + away * 40.0, 24.0, W - 24.0)
	a.facing = 1 if d.position.x > a.position.x else -1
	a.set_pose("windup", {"gallop": true})
	for i in 10:
		a.alpha = float(i + 1) / 10.0
		await wait(1)
	a.glint = 1.0
	await wait(24)
	a.set_pose("slash", {"echo": 3})
	_reap_arc(a, -130, 85, 30.0)
	_streak_fx(d.position + Vector2(0, -22), 50.0)
	await wait(30)
	impact(a, d, true)
	d.shown_hp = d.hp  # no countdown: the bar simply empties
	flash = 1.0
	for k in 6:
		_soul_wisps(d, 12)
		await wait(4)
	await wait(14)
	a.set_pose("ready")
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Claw marks raked across the foe; diagonal down (dn) or up.
func _claw_fx(a: Fighter, d: Fighter, dn: bool) -> void:
	var dir := float(a.facing)
	var cd := Vector2(dir, 1.0 if dn else -1.0).normalized()
	fx.append({"type": "claw", "p": d.position + Vector2(-dir * 2, -20), "d": cd, "life": 1.0, "age": 0.0})


## Werewolf far critical: it howls at the darkening sky, then bounds in on
## all-fours leaps and lands on the foe with both claws raking down.
func anim_moonlit_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"lean": -24, "arm": -70, "sword": -100, "maw": 1.0})
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 8, -38), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await _tween_dim(0.75, 10)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * _reach(a, d)
	for hop in 2:
		var hs := lerpf(x0, x1, hop * 0.5)
		var he := lerpf(x0, x1, (hop + 1) * 0.5)
		a.set_pose("crouch_low", {"maw": 0.6})
		await wait(4)
		var n := 9
		for i in n:
			var k := float(i + 1) / n
			a.position.x = lerpf(hs, he, k)
			a.position.y = GROUND - sin(k * PI) * (18.0 if hop == 0 else 30.0)
			a.set_pose("thrust" if hop == 0 else "windup", {"maw": 1.0})
			await wait(1)
		a.position.y = GROUND
		_dust(a.position)
	a.set_pose("slash", {"echo": 2, "maw": 1.0})
	_claw_fx(a, d, true)
	_light_hit(a, d)
	await wait(5)
	a.set_pose("slash_up", {"echo": 2, "maw": 1.0})
	_claw_fx(a, d, false)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Werewolf close critical: a blur of alternating swipes, each leaving claw
## marks, then it seizes the foe and bites down.
func anim_rending_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for i in 5:
		var dn := i % 2 == 0
		a.set_pose("windup" if dn else "lowwind", {"maw": 0.6})
		await wait(2)
		a.position.x = home + dir * 3.0
		a.set_pose("slash" if dn else "slash_up", {"echo": 1, "maw": 1.0})
		_claw_fx(a, d, dn)
		_light_hit(a, d)
		await wait(4)
		a.position.x = home
	a.set_pose("crouch_low", {"maw": 0.4})
	await wait(8)
	a.position.x = home + dir * 8.0
	a.set_pose("thrust", {"maw": 1.0, "lean": 30})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragon far critical: wings beat and it climbs into the sky, hangs there,
## then folds its wings and drops jaws-first onto the foe.
func anim_skyfall_fangs(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"wing": 1.0, "maw": 0.6, "rise": 0.3})
	fx.append({"type": "roar", "p": a.position + Vector2(dir * 30, -46), "facing": dir, "life": 1.0, "age": 0.0})
	await wait(12)
	a.trail = true
	_dust(a.position)
	var x0 := a.position.x
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		a.position.x = x0 - dir * 10.0 * f
		a.position.y = GROUND - 56.0 * (1.0 - pow(1.0 - f, 2.0))
		a.set_pose("ready", {"fly": true, "rise": 0.2})
		if i % 6 == 0:
			_dust(Vector2(a.position.x, GROUND))
		await wait(1)
	for i in 14:
		a.set_pose("ready", {"fly": true, "maw": 0.4})
		a.position.y = GROUND - 56.0 + sin(i * 0.45) * 2.0
		await wait(1)
	a.glint = 1.0
	await wait(6)
	var sx := a.position.x
	var sy := a.position.y
	var tx := d.position.x - dir * (_reach(a, d) - 4.0)
	n = 9
	for i in n:
		var f := float(i + 1) / n
		var pp := a.position
		a.position = Vector2(lerpf(sx, tx, f), lerpf(sy, GROUND, f * f))
		a.set_pose("plunge", {"wing": 0.0, "maw": 1.0, "dip": 1.0})
		_streak_fx((pp + a.position) * 0.5 + Vector2(0, -26), 18.0)
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"maw": 1.0, "wing": 0.8})
	_bite_fx(d)
	impact(a, d, true)
	shake = 10.0
	_dust(a.position)
	_dust(a.position + Vector2(dir * 16, 0))
	await wait(26)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Dragon close critical: it rears up with wings flared and breathes a
## torrent of fire over the foe, then lunges down and clamps its jaws shut.
func anim_inferno_maw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"rise": 0.7, "wing": 1.0, "maw": 0.3})
	await wait(12)
	for i in 22:
		a.set_pose("ready", {"rise": 0.45, "wing": 1.0, "maw": 1.0, "dip": 0.4})
		var mouth := a.position + Vector2(dir * 40, -44)
		for k in 4:
			var vx := rng.randf_range(170, 280)
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * vx, vx * rng.randf_range(0.3, 0.6)),
				"r": rng.randf_range(3.0, 5.5), "life": 1.0, "age": 0.0})
		if i % 5 == 4:
			_light_hit(a, d)
		shake = maxf(shake, 1.5)
		await wait(1)
	a.set_pose("windup", {"wing": 0.8})
	await wait(8)
	a.trail = true
	a.set_pose("plunge", {"wing": 0.5, "maw": 1.0, "dip": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Wolf far critical: a howl, a low sprint, then a long leap through the air
## jaws first; it lands on the foe with a savage bite.
func anim_wolf_lunge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("ready", {"howl": 1.0, "maw": 0.8, "rise": 0.2})
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 20, -40), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(6)
	await wait(6)
	a.trail = true
	var lx := d.position.x - dir * (_reach(a, d) + 40.0)
	while (lx - a.position.x) * dir > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, lx, 11.0)
		a.set_pose("run", {"dip": 0.6})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 12), 16.0)
		await wait(1)
	# the leap
	var x0 := a.position.x
	var x1 := d.position.x - dir * (_reach(a, d) - 2.0)
	var n := 12
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 26.0
		a.set_pose("jump", {"maw": 1.0, "rise": 0.4 - k * 0.6})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash")
	_bite_fx(d)
	impact(a, d, true)
	shake = 6.0
	_dust(a.position + Vector2(dir * 10, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Wolf close critical: darting in and out, snapping high and low, then a
## lunge for the throat.
func anim_wolf_frenzy(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var home := a.position.x
	await _crit_charge(a)
	a.trail = true
	for k in 3:
		a.set_pose("thrust_wind", {"dip": 1.0 if k % 2 == 0 else 0.0})
		await wait(3)
		a.position.x = home + dir * 8.0
		a.set_pose("thrust", {"dip": 1.0 if k % 2 == 0 else 0.0, "rise": 0.0 if k % 2 == 0 else 0.35})
		_bite_fx(d)
		_light_hit(a, d)
		await wait(4)
		a.position.x = home
	a.set_pose("crouch_low")
	await wait(8)
	for i in 6:
		a.position.y = GROUND - sin(float(i + 1) / 6.0 * PI) * 12.0
		a.position.x = home + dir * 8.0 * (i + 1) / 6.0
		a.set_pose("jump", {"maw": 1.0})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash_up", {"maw": 1.0})
	_bite_fx(d)
	impact(a, d, true)
	await wait(22)
	a.position.x = home
	a.set_pose("ready")
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Bear far critical: a roar, then a bounding charge; the bear rears up at the
## end of it and crashes down jaws first.
func anim_bear_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# roar
	a.set_pose("crit_ready")
	shake = 4.0
	for i in 3:
		fx.append({"type": "roar", "p": a.position + Vector2(dir * 10, -48), "facing": dir, "life": 1.0, "age": 0.0})
		await wait(5)
	a.trail = true
	var tx := d.position.x - dir * (_reach(a, d) + 6.0)
	var k := 0
	while absf(tx - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, tx, 10.0)
		a.set_pose("run")
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 14), 14.0)
		if k % 3 == 0:
			_dust(a.position)
			shake = maxf(shake, 2.0)
		k += 1
		await wait(1)
	a.set_pose("windup")
	await wait(8)
	a.set_pose("slash")
	_bite_fx(d)
	impact(a, d, true)
	shake = 9.0
	_dust(d.position)
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Bear close critical: rear up roaring, two raking paw swipes, then a
## crushing bite.
func anim_bear_maul(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for i in 2:
		a.set_pose("windup")
		await wait(6)
		a.set_pose("slash_up", {"paw": 1.0, "rise": 0.45})
		for r in [16.0, 19.0, 22.0]:
			_arc(a, -60 if i == 0 else 60, 60 if i == 0 else -60, r, Color(1, 0.92, 0.8))
		_light_hit(a, d)
		await wait(6)
	a.set_pose("thrust_wind")
	await wait(6)
	a.set_pose("thrust")
	_bite_fx(d)
	impact(a, d, true)
	shake = 8.0
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Drake far critical: the drake coils back on its haunches, then leaps in a
## high arc at the enemy; the rider raises the axe in flight and cleaves on landing.
func anim_drake_pounce(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	# coil: rock back onto the tail
	for i in 8:
		a.set_pose("windup", {"rear": -i * 1.5})
		await wait(1)
	await wait(6)
	a.trail = true
	var x0 := a.position.x
	var x1 := d.position.x - dir * _reach(a, d)
	_dust(a.position)
	shake = 2.0
	var n := 22
	for i in n:
		var k := float(i + 1) / n
		a.position.x = lerpf(x0, x1, k)
		a.position.y = GROUND - sin(k * PI) * 52.0
		a.set_pose("windup", {"tuck": k < 0.8, "rear": 10.0 - k * 16.0})
		await wait(1)
	a.position.y = GROUND
	# landing: the cleave comes down with the full weight of the drake
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 75.0,
		"r": 27.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
	impact(a, d, true)
	shake = 7.0
	_dust(a.position)
	_dust(d.position)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Drake close critical: the drake rears its head and breathes a gout of
## flame over the enemy, then the rider cleaves through the smoke.
func anim_drake_maw(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("ready", {"maw": 0.0, "rear": -10.0})
	await wait(8)
	for i in 14:
		a.set_pose("ready", {"maw": 3.0, "rear": 4.0})
		var mouth := a.position + Vector2(dir * 22, -34)
		for k in 3:
			fx.append({"type": "ember", "p": mouth, "v": Vector2(dir * rng.randf_range(90, 170), rng.randf_range(-20, 35)),
				"r": rng.randf_range(2.0, 4.0), "life": 1.0, "age": 0.0})
		if i % 4 == 3:
			_light_hit(a, d)
		await wait(1)
	a.set_pose("windup")
	await wait(6)
	a.set_pose("slash", {"echo": 2})
	fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 70.0,
		"r": 26.0, "col": Color(1, 0.8, 0.5), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(24)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## The finishing blow of a cavalry critical, by weapon.
func _horse_finish(a: Fighter, d: Fighter, echo: int) -> void:
	var dir := a.facing
	match a.weapon_type:
		"axe":
			a.set_pose("windup", {"echo": echo})
			await wait(6)
			a.set_pose("slash", {"echo": echo + 1})
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -110.0, "to": 70.0,
				"r": 26.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			impact(a, d, true)
			shake = 5.0
			_dust(d.position)
		"sword":
			a.set_pose("windup")
			await wait(3)
			a.set_pose("slash", {"echo": echo})
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": -100.0, "to": 70.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			impact(a, d, true)
		"staff":
			a.set_pose("thrust_wind", {"echo": 1})
			await wait(4)
			a.set_pose("thrust", {"echo": echo})
			_streak_fx(a.position + Vector2(dir * 30, -30), 48.0)
			impact(a, d, true)
		_:
			if echo > 1:
				a.set_pose("thrust_wind")
				await wait(5)
			a.set_pose("thrust", {"echo": echo})
			_streak_fx(a.position + Vector2(dir * 34, -30), 60.0 if echo == 1 else 52.0)
			impact(a, d, true)


## Sword cavalry far critical: gallop straight through the target, cutting
## on the way past, and pull up on the far side (turning later as needed).
func _ride_through(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	var end_x := clampf(d.position.x + dir * 56.0, 24.0, W - 24.0)
	var cut := false
	while absf(end_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, end_x, 13.0)
		var past := (a.position.x - d.position.x) * dir > -14.0
		a.set_pose("through" if past else "windup", {"gallop": true, "echo": 1 if past else 0})
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 18.0)
		if past and not cut:
			cut = true
			fx.append({"type": "arc", "c": d.position + Vector2(0, -22), "facing": dir, "from": -100.0, "to": 70.0,
				"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		await wait(1)
	a.set_pose("ready")
	await wait(4)
	a.set_pose("flick")
	await wait(22)
	fx.append({"type": "cut", "p": d.position + Vector2(0, -18), "life": 1.0, "age": 0.0})
	impact(a, d, true)
	await wait(20)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Horse archer critical: rear, then gallop forward loosing three arrows on
## the run; the last one is the charged shot.
func _riding_volley(a: Fighter, d: Fighter, outcome: String) -> void:
	var dir := a.facing
	await _rear(a, 8, 6)
	for i in 4:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 9.5})
		await wait(1)
	a.trail = true
	var stop_x := d.position.x - dir * 90.0
	var arrows: Array = []
	for k in 3:
		for f in 6:
			var x0 := a.position.x
			if (stop_x - a.position.x) * dir > 0.0:
				a.position.x = move_toward(a.position.x, stop_x, 6.0)
				_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 24), 10.0)
			a.set_pose("aim", {"gallop": true, "draw": 0.2 + f * 0.15})
			await wait(1)
		var last := k == 2
		if last:
			a.glint = 1.0
			await wait(8)
		a.set_pose("aim", {"gallop": true, "draw": 0.0, "nock": false})
		var w := {"type": "arrow", "p": a.position + Vector2(dir * 18, -31), "v": Vector2(dir * (380.0 if last else 320.0), 0),
			"facing": float(dir), "power": last, "pal": a.pal, "life": 1.0, "age": 0.0}
		fx.append(w)
		arrows.append(w)
	a.set_pose("aim", {"draw": 0.0, "nock": false})
	var dodged := false
	while not arrows.is_empty():
		for w in arrows.duplicate():
			if outcome == "miss" and not dodged and absf(d.position.x - w["p"].x) < 60.0:
				_dodge(d, _away(a, d))
				dodged = true
			if w["power"]:
				_streak_fx(w["p"] - Vector2(dir * 10, 0), 22.0)
			if (d.position.x - w["p"].x) * dir <= 6.0:
				arrows.erase(w)
				if outcome == "miss":
					continue
				w["life"] = 0.0
				if w["power"]:
					impact(a, d, true)
				else:
					_light_hit(a, d)
		await wait(1)
	a.trail = false
	await wait(12)
	a.set_pose("ready")
	await wait(6)


## Cavalry close-range critical: rear up, slam the hooves down, then thrust.
func anim_horse_stomp(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	await _rear(a, 10, 8)
	for i in 3:
		a.set_pose("ready", {"rear": -38.0 + (i + 1) * 12.67})
		await wait(1)
	a.set_pose("ready")
	_dust(a.position + Vector2(dir * 18, 0))
	_light_hit(a, d)
	shake = 4.0
	await wait(6)
	if a.weapon_type == "staff":
		# the staff whirls from the saddle before the finishing jab
		for k in 3:
			for j in 4:
				a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2})
				await wait(1)
			fx.append({"type": "arc", "c": a.position + Vector2(dir * 10, -36 if a.camel else -30), "facing": dir, "from": -170.0, "to": 170.0,
				"r": 19.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
			_light_hit(a, d)
			if a.camel:
				_dust(d.position)  # the whirl whips up the sand
	elif a.weapon_type == "sword":
		# a rising cut first, then the downward finisher
		a.set_pose("lowwind")
		await wait(3)
		a.set_pose("slash_up", {"echo": 2})
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -30), "facing": dir, "from": 70.0, "to": -80.0,
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
		await wait(5)
	await _horse_finish(a, d, 2)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Staff far-range critical: sprint in, plant the staff, vault through the air
## with a spin and come down in an overhead smash.
func anim_staff_vault(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("crit_dash")
	var run_to := d.position.x - dir * 72.0
	while (run_to - a.position.x) * dir > 0.5:
		a.position.x = move_toward(a.position.x, run_to, 9.0)
		await wait(1)
	a.set_pose("crouch_low", {"arm": 60, "sword": 75})  # staff planted ahead
	await wait(5)
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 12.0)
	var n := 18
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI) * 42.0
		if f < 0.6:
			a.set_pose("jump", {"rot": 360.0 * f / 0.6, "sword": 90, "echo": 1})
		else:
			a.set_pose("windup", {"echo": 2})
		await wait(1)
	a.position.y = GROUND
	a.set_pose("slash", {"echo": 2})
	_arc(a, -130, 90, 27, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 8.0
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Staff close-range critical: four whirling spins, then a straight jab.
func anim_staff_flurry(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 4:
		for j in 4:
			a.set_pose("ready", {"sword": j * 90 + 45, "arm": 30, "echo": 2})
			await wait(1)
		fx.append({"type": "arc", "c": a.position + Vector2(dir * 8, -18), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 19.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
	a.set_pose("thrust_wind", {"echo": 1})
	await wait(5)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 28, -17), 44.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Spear far-range critical: crouch, then a sprinting lance charge that ends in
## a piercing thrust.
func anim_spear_charge(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(6)
	a.trail = true
	a.set_pose("charge")
	var target_x := d.position.x - dir * (_reach(a, d) - 12.0)
	while absf(target_x - a.position.x) > 0.5:
		var x0 := a.position.x
		a.position.x = move_toward(a.position.x, target_x, 10.0)
		_streak_fx(Vector2((x0 + a.position.x) * 0.5, GROUND - 17), 14.0)
		await wait(1)
	a.set_pose("thrust", {"echo": 1})
	_streak_fx(a.position + Vector2(dir * 30, -17), 60.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Spear close-range critical: six rapid jabs, then one heavy thrust.
func anim_spear_flurry(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	for k in 6:
		a.set_pose("thrust_wind", {"echo": 1})
		await wait(2)
		a.set_pose("thrust", {"echo": 1, "sword": rng.randf_range(-8, 8)})
		_streak_fx(a.position + Vector2(dir * 26, -17 + rng.randf_range(-6, 6)), 24.0)
		_light_hit(a, d)
		await wait(2)
	a.set_pose("thrust_wind", {"echo": 2})
	await wait(6)
	a.set_pose("thrust", {"echo": 2})
	_streak_fx(a.position + Vector2(dir * 30, -17), 52.0)
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Axe far-range critical: crouch, somersault high across the field, then slam
## the axe down onto the target.
func anim_axe_slam(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.set_pose("crouch_low")
	await wait(8)
	a.trail = true
	var x0 := a.position.x
	var tx := d.position.x - dir * (_reach(a, d) - 10.0)
	var n := 16
	for i in n:
		var f := float(i + 1) / n
		a.position.x = lerpf(x0, tx, f)
		a.position.y = GROUND - sin(f * PI * 0.5) * 48.0
		a.set_pose("windup", {"rot": 360.0 * f, "echo": 1})
		await wait(1)
	a.set_pose("windup", {"echo": 2})
	await wait(5)
	a.set_pose("plunge", {"echo": 2})
	while a.position.y < GROUND:
		a.position.y = move_toward(a.position.y, GROUND, 12.0)
		await wait(1)
	a.set_pose("slash", {"echo": 1})
	_arc(a, -130, 90, 28, Color(1, 0.95, 0.85))
	impact(a, d, true)
	shake = 9.0
	_dust(a.position + Vector2(dir * 14, 0))
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


## Axe close-range critical: step in, whirlwind spin three times, then a
## final overhead chop.
func anim_axe_whirl(a: Fighter, d: Fighter) -> void:
	var dir := a.facing
	await _crit_charge(a)
	a.trail = true
	a.set_pose("crit_dash")
	var target_x := d.position.x - dir * (_reach(a, d) - 4.0)
	while absf(target_x - a.position.x) > 0.5:
		a.position.x = move_toward(a.position.x, target_x, 9.0)
		await wait(1)
	for k in 3:
		for j in 4:
			a.facing = dir if j < 2 else -dir
			a.set_pose("slash" if j % 2 == 0 else "lowwind", {"echo": 1})
			await wait(2)
		fx.append({"type": "arc", "c": a.position + Vector2(0, -16), "facing": dir, "from": -170.0, "to": 170.0,
			"r": 22.0, "col": Color.WHITE, "life": 1.0, "age": 0.0})
		_light_hit(a, d)
	a.facing = dir
	a.set_pose("windup", {"echo": 1})
	await wait(5)
	a.set_pose("slash", {"echo": 2})
	_arc(a, -120, 85, 26, Color(1, 1, 0.9))
	impact(a, d, true)
	await wait(22)
	a.trail = false
	a.stance = "low"
	await _tween_dim(0.0, 12)


func _dust(p: Vector2) -> void:
	for i in 16:
		fx.append({"type": "spark", "p": p + Vector2(rng.randf_range(-6, 6), 0),
			"v": Vector2(rng.randf_range(-90, 90), -rng.randf_range(20, 70)), "col": Color(0.78, 0.65, 0.42), "life": 1.0, "age": 0.0})


func impact(a: Fighter, d: Fighter, heavy: bool) -> void:
	if a.weapon_type == "holystaff" and not d.shielded:
		_holy_sparks(d.position + Vector2(0, -18), 12 if heavy else 6)
	if d.warded:
		# Ward: a seal of runes flares up in front and the spell breaks on it;
		# half of it still gets through (the hit itself plays on below)
		d.warded = false
		_proc_label(d, "ward")
		d.glint = 1.0
		fx.append({"type": "wardsigil", "p": d.position + Vector2(-_away(a, d) * 9, -32 if d.mounted else -22), "r": 9.0,
			"rot": 0.0, "life": 1.0, "age": 0.0})
		for i in 8:
			fx.append({"type": "spark", "p": d.position + Vector2(-_away(a, d) * 9, -22), "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 100),
				"col": SKILL_COLORS["ward"], "life": 1.0, "age": 0.0})
	if d.shielded:
		# Pavise: a barrier takes the blow, nothing gets through
		var away := _away(a, d)
		_proc_label(d, "pavise")
		d.glint = 1.0
		flash = 0.3
		shake = 2.0
		fx.append({"type": "pavise", "p": d.position + Vector2(-away * 10, -18), "life": 1.0, "age": 0.0})
		for i in 12:
			fx.append({"type": "spark", "p": d.position + Vector2(-away * 10, -18 + rng.randf_range(-8, 8)),
				"v": Vector2(-away * rng.randf_range(40, 110), rng.randf_range(-60, 30)), "col": Color(0.7, 0.92, 1.0),
				"life": 1.0, "age": 0.0})
		_knock(d, away, 2.0)
		return
	if d.parried and not d.reacting:
		# Parry: the defender's weapon meets the blow; a ringing clash
		var pa := _away(a, d)
		var cp := d.position + Vector2(-pa * 9, -22 if not d.mounted else -32)
		_proc_label(d, "parry")
		d.set_pose("ready", {"sword": -60, "arm": -20})
		d.glint = 1.0
		d.flash = 0.5
		flash = 0.35
		shake = 2.5
		fx.append({"type": "parry", "p": cp, "life": 1.0, "age": 0.0})
		for i in 10:
			fx.append({"type": "spark", "p": cp, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(50, 120),
				"col": Color(1, 1, 0.8), "life": 1.0, "age": 0.0})
		_knock(d, pa, 4.0)
		_drain(d)
		return
	elif d.parried:
		_light_hit(a, d)
		return
	if d.miracled:
		_proc_label(d, "endure" if d.endured else "miracle")
	d.flash = 1.0
	flash = 1.0 if heavy else 0.55
	var axe := a.weapon_type == "axe"
	shake = 6.0 if heavy else (4.5 if axe else 3.0)
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 16 if heavy else 9)
	_knock(d, away, 10.0 if heavy else (6.0 if axe else 4.0))
	_drain(d)


## Miracle: a halo and rising motes of light keep the defender on their feet.
func _miracle_glow(d: Fighter, col: Color = Color(1, 0.95, 0.6)) -> void:
	var top := -46.0 if d.mounted else -36.0
	fx.append({"type": "halo", "p": d.position + Vector2(0, top), "life": 1.0, "age": 0.0})
	d.glint = 1.0
	flash = 0.5
	for i in 30:
		fx.append({"type": "spark", "p": d.position + Vector2(rng.randf_range(-10, 10), rng.randf_range(-30, 0)),
			"v": Vector2(rng.randf_range(-10, 10), -rng.randf_range(30, 80)), "col": col,
			"life": 1.0, "age": 0.0})
	d.set_pose("idle")
	await wait(30)
	d.set_pose("ready")
	await wait(8)


func _light_hit(a: Fighter, d: Fighter) -> void:
	d.flash = 0.8
	flash = 0.25
	shake = 1.5
	var away := _away(a, d)
	_sparks(d.position + Vector2(-away * 5, -18), away, 5)


## A hit only flashes and nudges the defender; they keep their stance/pose.
func _knock(d: Fighter, push: int, px: float) -> void:
	if d.armored:
		px *= 0.5  # plate barely budges
	d.reacting = true
	for i in int(px / 2.0):
		d.position.x = clampf(d.position.x + push * 2, 20.0, W - 20.0)
		await wait(1)
	d.reacting = false


func _drain(d: Fighter) -> void:
	_damage_pop(d)
	while d.shown_hp > d.hp:
		d.shown_hp -= 1
		await wait(2)


## A dodge is a backstep; the unit stays where it lands.
## Direction pointing from the attacker to the defender (knockback/backstep).
func _away(a: Fighter, d: Fighter) -> int:
	return 1 if d.position.x > a.position.x else -1


func _dodge(d: Fighter, away: int) -> void:
	if d.phantom and active != null and active != d:
		var a: Fighter = active
		var room := 34.0 + (16.0 if a.mounted or a.bear or a.wolf or a.dragon or a.werewolf else 0.0)
		var nx := clampf(a.position.x - away * room, 20.0, W - 20.0)
		if absf(nx - a.position.x) >= room - 2.0:
			await _phantom_dodge(d, a, nx)
			return
	if d.ninja:
		await _log_dodge(d, away)
		return
	if d.jester:
		await _tumble_dodge(d, away)
		return
	d.reacting = true
	d.set_pose("dodge")
	_text_pop("MISS", d.position + Vector2(-8, -48))
	for i in 4:
		d.position.x = clampf(d.position.x + away * 3, 20.0, W - 20.0)
		await wait(1)
	await wait(14)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## Phantom thief dodge: gone in a puff of smoke, and back on the far side of
## the attacker, tipping the hat. Everyone turns around afterwards as needed.
func _phantom_dodge(d: Fighter, a: Fighter, nx: float) -> void:
	d.reacting = true
	_text_pop("MISS", d.position + Vector2(-8, -48))
	d.set_pose("crouch_low")
	_smoke(d.position)
	d.alpha = 0.0
	await wait(10)
	d.position.x = nx
	d.facing = 1 if a.position.x > nx else -1
	_smoke(d.position)
	d.set_pose("flick", {"noweapon": false})
	for i in 4:
		d.alpha = (i + 1) / 4.0
		await wait(1)
	_cards_burst(d.position + Vector2(0, -20), 6)
	await wait(12)
	d.set_pose("ready")
	d.stance = "dodged"
	d.reacting = false


## A little flurry of calling cards scattering from a point.
func _cards_burst(p: Vector2, n: int) -> void:
	for i in n:
		fx.append({"type": "card", "p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(40, 90),
			"life": 1.0, "age": 0.0, "fall": true})


func die(d: Fighter) -> void:
	await wait(14)
	d.set_pose("fallen")
	for i in 10:
		d.flash = 1.0 if i % 2 == 0 else 0.0
		await wait(3)
	var n := 40
	for i in n:
		d.alpha = 1.0 - float(i + 1) / n
		d.flash = 0.6
		await wait(1)
	d.alpha = 0.0
	banner = d.display_name + " DEFEATED"
	banner_t = 2.2
	await wait(40)


func _tween_dim(target: float, frames: int) -> void:
	var start := dim
	for i in frames:
		dim = lerpf(start, target, float(i + 1) / frames)
		await wait(1)


func _tween_fade(target: float, frames: int) -> void:
	var start := fade
	for i in frames:
		fade = lerpf(start, target, float(i + 1) / frames)
		await wait(1)

# ---------------------------------------------------------------- effects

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


## Pop the landed blow's damage over the defender (once per blow).
func _damage_pop(d: Fighter) -> void:
	if d.pending_dmg <= 0:
		return
	var crit := d.pending_crit
	_number_pop(d, str(d.pending_dmg), Color(1, 0.85, 0.3) if crit else Color.WHITE, 3 if crit else 2)
	d.pending_dmg = 0


## A number that hops up over a fighter's head, bounces once, then fades.
func _number_pop(f: Fighter, s: String, col: Color, sc: int = 2) -> void:
	var w := s.length() * 4 * sc - sc
	var top := -50.0 if f.mounted or f.bear or f.elephant or f.dragon else -40.0
	fx.append({"type": "number", "s": s, "p": f.position + Vector2(-w / 2.0, top), "y": 0.0, "vy": -110.0,
		"bounced": false, "sc": sc, "col": col, "life": 1.0, "age": 0.0})


func _update_fx(delta: float) -> void:
	var extra: Array = []
	for e in fx:
		e["age"] += delta
		match e["type"]:
			"spark":
				e["p"] += e["v"] * delta
				e["v"] *= 0.9
				e["life"] -= delta * 3.0
			"arc":
				if e["age"] > 0.07:
					e["life"] -= delta * 3.2
			"pillar":
				e["life"] -= delta * 2.5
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
			"handaxe":
				e["p"] += e["v"] * delta
			"pavise":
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
			"tracer":
				e["life"] -= delta * 4.5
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
				if e["p"].x < -30 or e["p"].x > W + 30:
					e["life"] = 0.0
			"javelin":
				e["p"] += e["v"] * delta
				if e["p"].x < -30 or e["p"].x > W + 30:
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
			"streak":
				var p: Vector2 = e["p"]
				var hl: float = e["len"] * 0.5
				var th := 0.5 + 1.8 * life
				L.draw_colored_polygon(PackedVector2Array([p + Vector2(-hl, 0), p + Vector2(0, -th), p + Vector2(hl, 0), p + Vector2(0, th)]),
					Color(0.7, 0.85, 1.0, life))
				L.draw_line(p + Vector2(-hl * 0.7, 0), p + Vector2(hl * 0.7, 0), Color(1, 1, 1, life), 1.0)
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
				# one level horizontal cut that opens out fast
				var p: Vector2 = e["p"]
				var g := minf(1.0, e["age"] * 14.0) * 24.0
				L.draw_line(p + Vector2(-g * 1.2, 0), p + Vector2(g * 1.2, 0), Color(0.6, 0.8, 1.0, life * 0.5), 4.0)
				L.draw_line(p + Vector2(-g, 0), p + Vector2(g, 0), Color(1, 1, 1, life), 2.0)
			"harpoon":
				# the thrown harpoon on its rope, still tied to the rider's hand
				var hf: Fighter = e["f"]
				var hp3: Vector2 = e["p"]
				var hpal: Dictionary = e["pal"]
				var hand3: Vector2 = hf.position + Vector2(hf.facing * 10, -50)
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
			"pavise_wall":
				# a tall painted shield standing on the ground ("h" raises it)
				var pp5: Vector2 = e["p"]
				var ph5: float = 17.0 * e["h"]
				var ppal: Dictionary = e["pal"]
				var pa := minf(1.0, life * 3.0)
				var pc6: Color = ppal["pavise"]
				pc6.a = pa
				var pc7: Color = ppal["pavise2"]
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
				var pgp: Vector2 = e["p"]
				var pgb: float = e["burn"]
				var ux := Vector2.from_angle(e["rot"]) * 2.6
				var uy := Vector2.from_angle(e["rot"] + PI / 2.0) * 3.4
				if pgb > 0.0:
					L.draw_circle(pgp, 5.0 + pgb * 3.0, Color(0.7, 0.35, 1.0, 0.25 * pgb))
				L.draw_colored_polygon(PackedVector2Array([pgp - ux - uy, pgp + ux - uy, pgp + ux + uy, pgp - ux + uy]),
					Color(0.9, 0.84, 0.64).lerp(Color(0.35, 0.2, 0.4), pgb * 0.6))
				for i in 3:
					var gy := uy * (-0.55 + i * 0.5)
					L.draw_line(pgp - ux * 0.6 + gy, pgp + ux * 0.5 + gy, Color(0.55, 0.2, 0.8), 0.6)
				if pgb > 0.0:
					for i in 5:
						var pfa: float = i * TAU / 5.0 + e["age"] * 6.0
						L.draw_circle(pgp + Vector2.from_angle(pfa) * 3.6, 0.8 + pgb * 1.2, Color(0.8, 0.5, 1.0, 0.75 * pgb))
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
				var ap := Vector2(-ad.y, ad.x)
				var T := p + ad * 5.0
				L.draw_line(p - ad * 8.0, p + ad * 8.0, Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(p - ad * 7.0, p + ad * 7.0, pal["grip"], 2.0)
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
			"pavise":
				# a tall shield of light that swells as it fades
				var sp: Vector2 = e["p"]
				var sz := 1.0 + (1.0 - life) * 0.3
				var pts := PackedVector2Array()
				for v in [Vector2(0, -15), Vector2(7, -11), Vector2(7, 3), Vector2(0, 12), Vector2(-7, 3), Vector2(-7, -11)]:
					pts.append(sp + v * sz)
				L.draw_colored_polygon(pts, Color(0.45, 0.8, 1.0, 0.35 * life))
				pts.append(pts[0])
				L.draw_polyline(pts, Color(0.85, 0.97, 1.0, life), 1.5)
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
				var k: float = 1.7 if e.get("siege", false) else 1.0  # a greatbow's bolt is far heavier
				var ax := Vector2(fc, 0)
				if e.has("dirv"):
					ax = e["dirv"]
				var ay := Vector2(-ax.y, ax.x) * fc
				if e["power"]:
					L.draw_circle(p, 4.0 * k, Color(1, 1, 0.7, 0.5))
				L.draw_line(p - ax * 14 * k, p, Color(0.07, 0.04, 0.1), 2.5 * k)
				L.draw_line(p - ax * 13 * k, p, pal["grip"], 1.0 * k)
				L.draw_line(p - ax * 13 * k - ay * 2 * k, p - ax * 10 * k, Color.WHITE, 1.0)
				L.draw_line(p - ax * 13 * k + ay * 2 * k, p - ax * 10 * k, Color.WHITE, 1.0)
				L.draw_colored_polygon(PackedVector2Array([p - ay * 1.5 * k, p + ax * 4 * k, p + ay * 1.5 * k]), pal["blade"])
			"javelin":
				var p: Vector2 = e["p"]
				var pal: Dictionary = e["pal"]
				var fc: float = e["facing"]
				L.draw_line(p - Vector2(fc * 17, 0), p + Vector2(fc * 12, 0), Color(0.07, 0.04, 0.1), 3.0)
				L.draw_line(p - Vector2(fc * 16, 0), p + Vector2(fc * 11, 0), pal["grip"], 1.5)
				L.draw_colored_polygon(PackedVector2Array([p + Vector2(fc * 10, -2), p + Vector2(fc * 17, 0), p + Vector2(fc * 10, 2)]), pal["blade"])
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


# ---------------------------------------------------------------- background

const SKY := ["#3050a8", "#3c60b4", "#4a70c0", "#5a82cc", "#6c94d6", "#80a6de", "#96b8e6", "#acc8ec"]
const FIELD := [["#6cb04a", 6], ["#62a845", 8], ["#589e40", 10], ["#4e923a", 12], ["#448634", 14], ["#3c7c2e", 30]]
const STAGE_NAMES := {"plains": "PLAINS", "desert": "DESERT", "snow": "SNOWY PEAK", "forest": "FOREST",
	"colosseum": "COLOSSEUM", "castle": "CASTLE", "cave": "CAVE", "volcano": "VOLCANO", "bridge": "BRIDGE",
	"swamp": "SWAMP", "throne": "THRONE ROOM", "town": "TOWN", "beach": "BEACH", "ship": "SHIP", "garden": "GARDEN", "foyer": "FOYER",
	"graveyard": "GRAVEYARD", "ruins": "RUINS", "skyisle": "SKY ISLES", "frozenlake": "FROZEN LAKE", "bamboo": "BAMBOO GROVE", "sakura": "CHERRY GROVE", "autumn": "AUTUMN WOODS", "dungeon": "DUNGEON", "library": "LIBRARY", "tavern": "TAVERN", "mine": "MINE", "underwater": "UNDERWATER", "airship": "AIRSHIP", "crystal": "CRYSTAL CAVE",
	"wheat": "WHEAT FIELD", "pyramid": "PYRAMIDS", "crossroads": "CROSSROADS", "western": "WESTERN TOWN", "abyss": "ABYSS", "battlefield": "OLD BATTLEFIELD", "ramparts": "RAMPARTS",
	"tomb": "PHARAOH TOMB", "pineforest": "PINE FOREST", "catacombs": "CATACOMBS", "warzone": "WAR ZONE", "bifrost": "BIFROST", "valhalla": "VALHALLA", "dojo": "DOJO",
	"jungle": "JUNGLE", "icepalace": "ICE PALACE", "haunted": "HAUNTED MANSION", "traintop": "TRAIN ROOF", "alley": "ALLEY",
	"spacestation": "SPACE STATION", "coralreef": "CORAL REEF", "clocktower": "CLOCK TOWER", "cathedral": "CATHEDRAL", "starfountain": "STAR FOUNTAIN", "faerie": "FAERIE GLADE",
	"volcanofort": "VOLCANO FORTRESS", "oasis": "DESERT OASIS", "sunkenship": "SUNKEN SHIP", "arena": "ARENA",
	"hauntedforest": "HAUNTED FOREST", "skytemple": "SKY TEMPLE", "glacier": "GLACIER", "bazaar": "MARKET BAZAAR", "shaolin": "SHAOLIN TEMPLE",
	"succubuscity": "SUCCUBUS CITY",
	"piratecove": "PIRATE COVE", "mushroomforest": "MUSHROOM FOREST", "canyon": "DESERT CANYON", "lighthouse": "LIGHTHOUSE", "fairykingdom": "FAIRY KINGDOM",
	"ghostship": "GHOST SHIP", "volcanoisland": "VOLCANO ISLAND", "skycastle": "SKY CASTLE", "circus": "CIRCUS", "underworldwastes": "UNDERWORLD WASTES",
	"hauntedcastle": "HAUNTED CASTLE", "snowvillage": "SNOWY VILLAGE", "swamptemple": "SWAMP TEMPLE", "clifftop": "CLIFF OVERLOOK", "crystalcity": "CRYSTAL UNDERCITY", "gnometown": "GNOME TOWN",
	"dragonlair": "DRAGON LAIR", "ancientlibrary": "ANCIENT LIBRARY", "nightbazaar": "NIGHT BAZAAR", "sandpit": "SAND PIT", "leviathan": "LEVIATHAN BELLY", "babel": "TOWER OF BABEL",
	"elvencity": "ELVEN CITY", "tundra": "FROZEN TUNDRA", "steamfactory": "STEAM FACTORY", "wizardtower": "WIZARD TOWER",
	"hauntedlighthouse": "HAUNTED LIGHTHOUSE", "skyport": "SKY PIRATE PORT", "coralpalace": "CORAL PALACE", "ropebridge": "ROPE BRIDGE", "farmtown": "FARM TOWN", "taiga": "TAIGA WOODS", "mix": "MIX"}


func _draw() -> void:
	match stage:
		"desert": _bg_desert()
		"snow": _bg_snow()
		"forest": _bg_forest()
		"colosseum": _bg_colosseum()
		"castle": _bg_castle()
		"cave": _bg_cave()
		"volcano": _bg_volcano()
		"bridge": _bg_bridge()
		"swamp": _bg_swamp()
		"throne": _bg_throne()
		"town": _bg_town()
		"beach": _bg_beach()
		"ship": _bg_ship()
		"garden": _bg_garden()
		"foyer": _bg_foyer()
		"graveyard": _bg_graveyard()
		"ruins": _bg_ruins()
		"skyisle": _bg_skyisle()
		"frozenlake": _bg_frozenlake()
		"bamboo": _bg_bamboo()
		"sakura": _bg_sakura()
		"autumn": _bg_autumn()
		"dungeon": _bg_dungeon()
		"library": _bg_library()
		"tavern": _bg_tavern()
		"mine": _bg_mine()
		"underwater": _bg_underwater()
		"airship": _bg_airship()
		"crystal": _bg_crystal()
		"wheat": _bg_wheat()
		"pyramid": _bg_pyramid()
		"crossroads": _bg_crossroads()
		"western": _bg_western()
		"abyss": _bg_abyss()
		"battlefield": _bg_battlefield()
		"ramparts": _bg_ramparts()
		"tomb": _bg_tomb()
		"pineforest": _bg_pineforest()
		"catacombs": _bg_catacombs()
		"warzone": _bg_warzone()
		"bifrost": _bg_bifrost()
		"valhalla": _bg_valhalla()
		"dojo": _bg_dojo()
		"jungle": _bg_jungle()
		"icepalace": _bg_icepalace()
		"haunted": _bg_haunted()
		"traintop": _bg_traintop()
		"alley": _bg_alley()
		"spacestation": _bg_spacestation()
		"coralreef": _bg_coralreef()
		"clocktower": _bg_clocktower()
		"cathedral": _bg_cathedral()
		"starfountain": _bg_starfountain()
		"faerie": _bg_faerie()
		"volcanofort": _bg_volcanofort()
		"oasis": _bg_oasis()
		"sunkenship": _bg_sunkenship()
		"arena": _bg_arena()
		"hauntedforest": _bg_hauntedforest()
		"skytemple": _bg_skytemple()
		"glacier": _bg_glacier()
		"bazaar": _bg_bazaar()
		"shaolin": _bg_shaolin()
		"succubuscity": _bg_succubuscity()
		"piratecove": _bg_piratecove()
		"mushroomforest": _bg_mushroomforest()
		"canyon": _bg_canyon()
		"lighthouse": _bg_lighthouse()
		"fairykingdom": _bg_fairykingdom()
		"ghostship": _bg_ghostship()
		"volcanoisland": _bg_volcanoisland()
		"skycastle": _bg_skycastle()
		"circus": _bg_circus()
		"underworldwastes": _bg_underworldwastes()
		"hauntedcastle": _bg_hauntedcastle()
		"snowvillage": _bg_snowvillage()
		"swamptemple": _bg_swamptemple()
		"clifftop": _bg_clifftop()
		"crystalcity": _bg_crystalcity()
		"gnometown": _bg_gnometown()
		"dragonlair": _bg_dragonlair()
		"ancientlibrary": _bg_ancientlibrary()
		"nightbazaar": _bg_nightbazaar()
		"sandpit": _bg_sandpit()
		"leviathan": _bg_leviathan()
		"babel": _bg_babel()
		"elvencity": _bg_elvencity()
		"tundra": _bg_tundra()
		"steamfactory": _bg_steamfactory()
		"wizardtower": _bg_wizardtower()
		"hauntedlighthouse": _bg_hauntedlighthouse()
		"skyport": _bg_skyport()
		"coralpalace": _bg_coralpalace()
		"ropebridge": _bg_ropebridge()
		"farmtown": _bg_farmtown()
		"taiga": _bg_taiga()
		_: _bg_plains()
	if dim > 0.0:
		draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.02, 0.0, 0.08, dim))


## Horizontal bands from the top of the screen, a checker dither on each seam.
func _sky(cols: Array) -> void:
	for i in cols.size():
		var y0 := -8.0 if i == 0 else i * 12.0
		draw_rect(Rect2(-8, y0, W + 16, i * 12.0 + 12.0 - y0), Color(cols[i]))
		if i > 0:
			var prev := Color(cols[i - 1])
			for x in range(-8, W + 8, 2):
				draw_rect(Rect2(x + (i % 2), i * 12, 1, 1), prev)


## Ground bands from y=100 down, getting taller toward the viewer.
func _floor(bands: Array) -> void:
	var y := 100.0
	for band in bands:
		draw_rect(Rect2(-8, y, W + 16, band[1]), Color(band[0]))
		y += band[1]


func _poly(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)


func _clouds(lit: Color, shade: Color) -> void:
	for i in 4:
		var cx := fmod(i * 83.0 + t * (4.0 + i * 1.5), W + 80.0) - 40.0
		var cy := 18.0 + i * 13.0
		for j in 3:
			draw_circle(Vector2(cx + j * 8.0, cy + 1.0), 6.0 - absf(j - 1) * 1.5, shade)
			draw_circle(Vector2(cx + j * 8.0, cy - 1.0), 6.0 - absf(j - 1) * 1.5, lit)


func _bg_plains() -> void:
	_sky(SKY)
	_clouds(Color("#f4f8ff"), Color("#c8d8f0"))
	# far mountains, near hills
	_poly([Vector2(-8, 100), Vector2(-8, 80), Vector2(30, 62), Vector2(62, 78), Vector2(100, 58),
		Vector2(140, 76), Vector2(180, 64), Vector2(220, 80), Vector2(264, 66), Vector2(264, 100)], Color("#6a7fb8"))
	_poly([Vector2(-8, 104), Vector2(-8, 90), Vector2(40, 84), Vector2(90, 92), Vector2(150, 82),
		Vector2(210, 90), Vector2(264, 86), Vector2(264, 104)], Color("#3f7a4c"))
	_floor(FIELD)
	for i in 34:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e6a26"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#2e6a26"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.72, 0.7, 0.4, 0.35))


# ---- desert: hot sky, a white sun, mesas, rolling dunes, wind-blown sand

func _bg_desert() -> void:
	_sky(["#d8804e", "#e09058", "#e8a064", "#eeb072", "#f2c082", "#f4cc92", "#f6d8a2", "#f8e2b2"])
	draw_circle(Vector2(196, 30), 19.0, Color(1, 0.95, 0.75, 0.35))
	draw_circle(Vector2(196, 30), 14.0, Color("#fff6d8"))
	# heat-hazed mesas
	_poly([Vector2(-8, 100), Vector2(-8, 74), Vector2(10, 74), Vector2(14, 70), Vector2(46, 70), Vector2(52, 78),
		Vector2(70, 86), Vector2(118, 86), Vector2(126, 66), Vector2(150, 66), Vector2(156, 76), Vector2(176, 88),
		Vector2(220, 88), Vector2(228, 72), Vector2(264, 72), Vector2(264, 100)], Color("#c47c5a"))
	for x in [14, 126, 228]:
		draw_rect(Rect2(x, 70 if x != 126 else 66, 1, 14), Color("#a86448"))
		draw_rect(Rect2(x + 10, 72 if x != 126 else 68, 1, 12), Color("#a86448"))
	# dunes: two rolling sine ridges
	for layer in 2:
		var pts: Array = [Vector2(-8, 106)]
		var base := 92.0 + layer * 6.0
		for x in range(-8, W + 16, 8):
			pts.append(Vector2(x, base + sin(x * 0.035 + layer * 2.2) * 4.0 + sin(x * 0.09 + layer) * 1.5))
		pts.append(Vector2(W + 8, 106))
		_poly(pts, Color("#dcae68") if layer == 0 else Color("#e6ba72"))
	_floor([["#e8c07a", 6], ["#e2b872", 8], ["#dcb06a", 10], ["#d4a662", 12], ["#cc9c5a", 14], ["#c49254", 30]])
	# sand ripples
	for i in 30:
		var rx := float((i * 61) % W)
		var ry := 106.0 + float((i * 29) % 60)
		draw_line(Vector2(rx, ry), Vector2(rx + 4, ry - 1), Color("#b88848"), 1.0)
		draw_line(Vector2(rx + 4, ry - 1), Vector2(rx + 8, ry), Color("#b88848"), 1.0)
	# a cactus and some bleached rocks on the far sand
	_cactus(234.0, 104.0)
	_cactus(22.0, 100.0)
	for r in [[44, 160], [214, 164], [128, 112]]:
		draw_circle(Vector2(r[0], r[1]), 3.0, Color("#9c7448"))
		draw_circle(Vector2(r[0] - 1, r[1] - 1), 2.0, Color("#d8c0a0"))
	# blowing sand
	for i in 12:
		var sx := fmod(i * 47.0 + t * (60.0 + i * 7.0), W + 40.0) - 20.0
		var sy := 104.0 + float((i * 23) % 64) + sin(t * 3.0 + i) * 2.0
		draw_line(Vector2(sx, sy), Vector2(sx + 6, sy), Color(1, 0.95, 0.8, 0.45), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.42, 0.22, 0.25))


func _cactus(x: float, base: float) -> void:
	var c := Color("#4e8a4a")
	var d := Color("#2e5e34")
	draw_rect(Rect2(x - 2, base - 16, 5, 16), d)
	draw_rect(Rect2(x - 2, base - 16, 3, 16), c)
	draw_rect(Rect2(x - 7, base - 11, 3, 6), c)
	draw_rect(Rect2(x - 7, base - 6, 6, 2), c)
	draw_rect(Rect2(x + 5, base - 13, 3, 6), c)
	draw_rect(Rect2(x + 2, base - 8, 6, 2), d)


# ---- snowy mountain: cold sky, snow-capped peaks, pines, falling snow

func _bg_snow() -> void:
	_sky(["#506ea0", "#5e7cac", "#6e8cb8", "#7e9cc4", "#90acd0", "#a2bcda", "#b4cae4", "#c6d8ee"])
	_clouds(Color("#e8eef8"), Color("#b4c4dc"))
	# far range, then near range, each peak capped with snow
	for p in [[20, 40, 50, 96], [86, 22, 62, 96], [160, 34, 54, 96], [236, 26, 60, 96]]:
		_peak(p[0], p[1], p[2], p[3], Color("#7a8eb8"), Color("#6478a4"), Color("#eef4fc"))
	for p in [[-4, 62, 46, 104], [60, 58, 44, 104], [128, 66, 50, 104], [200, 54, 48, 104], [264, 64, 40, 104]]:
		_peak(p[0], p[1], p[2], p[3], Color("#5a6e98"), Color("#485a82"), Color("#f4f8ff"))
	# pine line along the foot of the mountains
	for i in 22:
		var px := -6.0 + i * 12.5 + float((i * 7) % 5)
		_pine(px, 104.0, 14.0 + float((i * 5) % 7), Color("#2c4a5a"), Color("#e8f0fa"))
	_floor([["#f2f6fc", 6], ["#e8eef8", 8], ["#dee6f4", 10], ["#d2dcee", 12], ["#c6d2e8", 14], ["#bac8e2", 30]])
	# drifts and tracks in the snow
	for i in 26:
		var dx := float((i * 59) % W)
		var dy := 108.0 + float((i * 31) % 58)
		draw_line(Vector2(dx, dy), Vector2(dx + 5, dy), Color("#a8b8d4"), 1.0)
		draw_rect(Rect2(dx + 1, dy - 1, 3, 1), Color.WHITE)
	# falling snow, big flakes in front drift faster
	for i in 48:
		var big := i % 4 == 0
		var fall := 10.0 + (i % 5) * 3.0 + (8.0 if big else 0.0)
		var fx_ := fmod(i * 61.0 + t * 6.0 + sin(t * 1.3 + i) * 5.0, W + 16.0) - 8.0
		var fy := fmod(i * 37.0 + t * fall, float(H) + 8.0) - 4.0
		draw_rect(Rect2(roundf(fx_), roundf(fy), 2 if big else 1, 2 if big else 1), Color(1, 1, 1, 0.9))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.55, 0.62, 0.8, 0.3))


func _peak(x: float, top: float, half: float, base: float, rock: Color, shade: Color, snow: Color) -> void:
	_poly([Vector2(x - half, base), Vector2(x, top), Vector2(x + half, base)], rock)
	_poly([Vector2(x, top), Vector2(x + half, base), Vector2(x + half * 0.15, base)], shade)
	var d := (base - top) * 0.3
	var s := half * 0.3
	_poly([Vector2(x - s, top + d), Vector2(x, top), Vector2(x + s, top + d), Vector2(x + s * 0.5, top + d * 0.75),
		Vector2(x + s * 0.1, top + d * 1.1), Vector2(x - s * 0.4, top + d * 0.8)], snow)


func _pine(x: float, base: float, h: float, col: Color, snow: Color) -> void:
	draw_rect(Rect2(x - 1, base - 3, 2, 3), Color("#3a2a24"))
	for j in 3:
		var w := h * (0.42 - j * 0.1)
		var yb := base - 2.0 - j * h * 0.26
		_poly([Vector2(x - w, yb), Vector2(x, yb - h * 0.42), Vector2(x + w, yb)], col)
		draw_line(Vector2(x - w * 0.7, yb - h * 0.1), Vector2(x, yb - h * 0.42), snow, 1.0)


# ---- forest: layered tree lines, big trunks, canopy, light shafts, leaves

func _bg_forest() -> void:
	_sky(["#78a8b8", "#84b2c0", "#90bcc6", "#9cc4cc", "#a8ccd0", "#b2d2d2", "#bcd8d2", "#c4dcd0"])
	# far tree line
	for i in 24:
		var x := -8.0 + i * 12.0
		var r := 8.0 + float((i * 5) % 4)
		draw_circle(Vector2(x, 76.0 + float((i * 3) % 5)), r, Color("#6a9a8a"))
	draw_rect(Rect2(-8, 78, W + 16, 22), Color("#6a9a8a"))
	# mid tree line with visible trunks
	for i in 14:
		var x := -4.0 + i * 20.0 + float((i * 7) % 6)
		draw_rect(Rect2(x - 2, 84, 4, 18), Color("#4a5a40"))
	for i in 20:
		var x := -8.0 + i * 14.0
		var y := 82.0 + float((i * 7) % 6)
		draw_circle(Vector2(x, y), 10.0, Color("#3e7050"))
		draw_circle(Vector2(x - 2, y - 3), 5.0, Color("#4a7e58"))
	_floor([["#5e8e3c", 6], ["#568438", 8], ["#4e7a34", 10], ["#466e30", 12], ["#3e642a", 14], ["#365826", 30]])
	# undergrowth, mushrooms and flowers
	for i in 30:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 41) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 3), Color("#2a5020"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 3), Color("#2a5020"), 1.0)
	for m in [[36, 158], [222, 154], [118, 110], [150, 166]]:
		draw_rect(Rect2(m[0], m[1] - 2, 1, 2), Color("#e8e0c8"))
		draw_rect(Rect2(m[0] - 1, m[1] - 4, 3, 2), Color("#c83a30"))
		draw_rect(Rect2(m[0], m[1] - 4, 1, 1), Color.WHITE)
	for f in [[60, 112], [196, 118], [16, 134], [244, 140], [100, 170]]:
		draw_rect(Rect2(f[0], f[1], 2, 2), Color("#f0e070"))
	# big foreground trunks framing the stage
	for tr in [[-2, 22], [234, 26]]:
		var x0: float = tr[0]
		var tw: float = tr[1]
		draw_rect(Rect2(x0, -8, tw, 118), Color("#4a3426"))
		draw_rect(Rect2(x0 + 3, -8, 4, 118), Color("#6a4c34"))
		draw_rect(Rect2(x0 + tw - 5, -8, 5, 118), Color("#34241a"))
		for k in 5:
			draw_line(Vector2(x0 + 9 + (k % 2) * 4, 10 + k * 20), Vector2(x0 + 9 + (k % 2) * 4, 18 + k * 20), Color("#34241a"), 1.0)
		_poly([Vector2(x0 - 6, 110), Vector2(x0, 98), Vector2(x0 + tw, 98), Vector2(x0 + tw + 8, 110)], Color("#4a3426"))
	# canopy overhang
	for i in 22:
		var x := -10.0 + i * 13.0
		var y := 2.0 + float((i * 11) % 9) + (8.0 if i % 3 == 1 else 0.0)
		draw_circle(Vector2(x, y), 12.0, Color("#244a2a"))
	for i in 22:
		var x := -4.0 + i * 13.0
		draw_circle(Vector2(x, float((i * 7) % 6)), 9.0, Color("#30603a"))
	# swaying light shafts
	for i in 3:
		var lx := 60.0 + i * 70.0 + sin(t * 0.6 + i * 2.0) * 4.0
		_poly([Vector2(lx, 10), Vector2(lx + 12, 10), Vector2(lx + 44, 150), Vector2(lx + 22, 150)], Color(1, 0.98, 0.7, 0.07))
	# falling leaves
	for i in 10:
		var ly := fmod(i * 41.0 + t * (12.0 + (i % 3) * 4.0), 170.0)
		var lx := fmod(i * 67.0 + sin(t * 1.7 + i) * 10.0 + t * 4.0, W + 16.0) - 8.0
		var lc := Color("#d89a3a") if i % 2 == 0 else Color("#8ab83e")
		var flip := sin(t * 5.0 + i) > 0.0
		draw_rect(Rect2(roundf(lx), roundf(ly), 2 if flip else 1, 1 if flip else 2), lc)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.3, 0.15, 0.25))


# ---- colosseum: tiered stone stands, a cheering crowd, banners, sand floor

func _bg_colosseum() -> void:
	_sky(["#3a68b8", "#4676c2", "#5484cc", "#6492d4", "#76a2dc", "#88b2e4", "#9cc0ea", "#b0ceee"])
	_clouds(Color("#f8faff"), Color("#cad8ee"))
	# flags waving on top of the wall
	for i in 5:
		var fx_ := 20.0 + i * 54.0
		draw_line(Vector2(fx_, 10), Vector2(fx_, 26), Color("#5a4a3a"), 1.0)
		var w1 := sin(t * 6.0 + i) * 1.5
		var fc := Color("#c03030") if i % 2 == 0 else Color("#e0b030")
		_poly([Vector2(fx_ + 1, 10), Vector2(fx_ + 11, 12 + w1), Vector2(fx_ + 1, 16)], fc)
	# top tier: arcade of arches
	draw_rect(Rect2(-8, 26, W + 16, 22), Color("#c8b08c"))
	draw_rect(Rect2(-8, 26, W + 16, 2), Color("#e0cca8"))
	for x in range(-4, W + 8, 16):
		draw_rect(Rect2(x, 34, 8, 14), Color("#5c4636"))
		draw_circle(Vector2(x + 4, 34), 4.0, Color("#5c4636"))
		draw_rect(Rect2(x + 9, 30, 2, 18), Color("#a89070"))
	# middle tier: the crowd
	draw_rect(Rect2(-8, 48, W + 16, 26), Color("#9a8060"))
	var crowd := [Color("#d8a878"), Color("#b07850"), Color("#e8c098"), Color("#8a5a3a"), Color("#c89060")]
	var shirts := [Color("#c04040"), Color("#4060b0"), Color("#e0d0a0"), Color("#50904a"), Color("#a060a0"), Color("#d09030")]
	for row in 3:
		for i in 44:
			var cx := float(i * 6 + (row % 2) * 3) - 4.0
			var bob := 0.0
			if sin(t * 9.0 + i * 1.7 + row * 2.3) > 0.6:
				bob = -1.0
			var cy := 52.0 + row * 8.0 + bob
			draw_rect(Rect2(cx - 2, cy + 2, 4, 4), shirts[(i * 7 + row * 3) % shirts.size()])
			draw_rect(Rect2(cx - 1, cy, 2, 2), crowd[(i * 3 + row) % crowd.size()])
		draw_rect(Rect2(-8, 57 + row * 8, W + 16, 1), Color("#7a6248"))
	# podium wall with hanging banners
	draw_rect(Rect2(-8, 74, W + 16, 28), Color("#b8a07c"))
	draw_rect(Rect2(-8, 74, W + 16, 3), Color("#d8c4a0"))
	for row in 3:
		var yy := 80 + row * 7
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#98805e"))
		for x in range(-8 + (row % 2) * 10, W + 8, 20):
			draw_rect(Rect2(x, yy, 1, 7), Color("#98805e"))
	for i in 4:
		var bx := 26.0 + i * 64.0
		var bc := Color("#a82c2c") if i % 2 == 0 else Color("#2c4ca0")
		_poly([Vector2(bx, 77), Vector2(bx + 14, 77), Vector2(bx + 14, 96), Vector2(bx + 7, 92), Vector2(bx, 96)], bc)
		draw_rect(Rect2(bx, 77, 14, 2), Color("#e8c050"))
		draw_rect(Rect2(bx + 5, 82, 4, 4), Color("#e8c050"))
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#6a5440"))
	_floor([["#e4cc94", 6], ["#dcc48a", 8], ["#d4ba80", 10], ["#ccb076", 12], ["#c2a66c", 14], ["#b89c62", 30]])
	for i in 28:
		var sx := float((i * 71) % W)
		var sy := 106.0 + float((i * 43) % 60)
		draw_rect(Rect2(sx, sy, 2, 1), Color("#a88a58"))
	# raked circle marks in the sand
	draw_arc(Vector2(128, 150), 60.0, PI + 0.3, TAU - 0.3, 32, Color(0.6, 0.48, 0.3, 0.3), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.55, 0.4, 0.22, 0.25))


# ---- castle interior: stone walls, arched windows, pillars, torches, carpet

func _bg_castle() -> void:
	# masonry wall
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#5a5672"))
	for row in 11:
		var yy := -2 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#423e56"))
		draw_rect(Rect2(-8, yy + 1, W + 16, 1), Color("#68648a"))
		for x in range(-8 + (row % 2) * 10, W + 8, 20):
			draw_rect(Rect2(x, yy, 1, 10), Color("#423e56"))
	# tall arched windows with a moonlit sky, and their light on the floor
	for wx in [40.0, 128.0, 216.0]:
		_poly([Vector2(wx - 9, 86), Vector2(wx + 9, 86), Vector2(wx + 40, 166), Vector2(wx - 4, 166)], Color(0.6, 0.7, 1.0, 0.06))
		draw_rect(Rect2(wx - 12, 26, 24, 56), Color("#3a364c"))
		draw_circle(Vector2(wx, 26), 12.0, Color("#3a364c"))
		draw_rect(Rect2(wx - 9, 26, 18, 54), Color("#22305e"))
		draw_circle(Vector2(wx, 26), 9.0, Color("#22305e"))
		draw_rect(Rect2(wx - 9, 50, 18, 30), Color("#2c3e72"))
		for st in 3:
			draw_rect(Rect2(wx - 6 + st * 5, 32 + (st * 13) % 14, 1, 1), Color("#e8ecff"))
		draw_rect(Rect2(wx - 1, 18, 2, 62), Color("#3a364c"))
		draw_rect(Rect2(wx - 9, 46, 18, 2), Color("#3a364c"))
		draw_rect(Rect2(wx - 13, 80, 26, 4), Color("#7a7698"))
	# pillars
	for px in [0.0, 84.0, 172.0, 256.0]:
		draw_rect(Rect2(px - 8, -8, 16, 112), Color("#6e6a8e"))
		draw_rect(Rect2(px - 6, -8, 3, 112), Color("#8a86a8"))
		draw_rect(Rect2(px + 4, -8, 4, 112), Color("#504c6a"))
		draw_rect(Rect2(px - 10, 4, 20, 4), Color("#8a86a8"))
		draw_rect(Rect2(px - 10, 96, 20, 6), Color("#8a86a8"))
		draw_rect(Rect2(px - 10, 100, 20, 2), Color("#504c6a"))
	# banners between the windows
	for bx in [62.0, 194.0]:
		_poly([Vector2(bx - 7, 14), Vector2(bx + 7, 14), Vector2(bx + 7, 50), Vector2(bx, 44), Vector2(bx - 7, 50)], Color("#8a2030"))
		draw_rect(Rect2(bx - 8, 12, 16, 2), Color("#c8a040"))
		_poly([Vector2(bx, 22), Vector2(bx + 4, 28), Vector2(bx, 34), Vector2(bx - 4, 28)], Color("#e0b848"))
	# flickering torches on the pillars
	for tx in [84.0, 172.0]:
		var fl := sin(t * 23.0 + tx) * 0.6 + sin(t * 37.0) * 0.4
		draw_circle(Vector2(tx, 56), 14.0 + fl, Color(1, 0.6, 0.2, 0.12))
		draw_rect(Rect2(tx - 2, 60, 4, 6), Color("#3a2a20"))
		draw_rect(Rect2(tx - 3, 59, 6, 2), Color("#6a5a50"))
		draw_circle(Vector2(tx, 56 - fl * 0.5), 3.0 + fl * 0.5, Color("#f08030"))
		draw_circle(Vector2(tx, 57), 1.8, Color("#ffe080"))
	# flagstone floor with perspective joints
	_floor([["#625a76", 6], ["#5c5470", 8], ["#564e6a", 10], ["#504864", 12], ["#4a425e", 14], ["#443c58", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#3a3450"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 30.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#3a3450"), 1.0)
	# red carpet down the hall
	draw_rect(Rect2(-8, 136, W + 16, 22), Color("#8a2030"))
	draw_rect(Rect2(-8, 138, W + 16, 1), Color("#d0a040"))
	draw_rect(Rect2(-8, 155, W + 16, 1), Color("#d0a040"))
	draw_rect(Rect2(-8, 136, W + 16, 2), Color("#a83040"))
	for x in range(-4, W + 8, 16):
		_poly([Vector2(x, 147), Vector2(x + 3, 144), Vector2(x + 6, 147), Vector2(x + 3, 150)], Color("#6a1828"))
	draw_rect(Rect2(-8, 102, W + 16, 3), Color(0, 0, 0, 0.25))


func _ellipse(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts: Array = []
	for i in 16:
		var a := TAU * i / 16.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	_poly(pts, col)


# ---- cave: rock pillars, stalactites, glowing crystals, dripping water

func _bg_cave() -> void:
	_sky(["#120e1c", "#161224", "#1a162a", "#1e1a30", "#221e36", "#26203a", "#2a243e", "#2e2842"])
	# lumpy back wall
	for i in 26:
		var rx := float((i * 47) % (W + 20)) - 10.0
		var ry := 24.0 + float((i * 31) % 70)
		draw_circle(Vector2(rx, ry), 9.0 + float(i % 4) * 2.0, Color("#2a2440") if i % 2 == 0 else Color("#241e38"))
		draw_circle(Vector2(rx - 2, ry - 3), 4.0, Color("#332c4a"))
	# rock columns
	for x in [52.0, 204.0]:
		_poly([Vector2(x - 12, -8), Vector2(x + 12, -8), Vector2(x + 5, 48), Vector2(x + 10, 104), Vector2(x - 10, 104), Vector2(x - 5, 48)], Color("#3a3252"))
		_poly([Vector2(x + 4, -8), Vector2(x + 12, -8), Vector2(x + 5, 48), Vector2(x + 10, 104), Vector2(x + 3, 104)], Color("#2c2642"))
	# ceiling and stalactites
	draw_rect(Rect2(-8, -8, W + 16, 12), Color("#3a3252"))
	var tips: Array = []
	for i in 14:
		var x := float(i * 19 + (i * 7) % 9) - 4.0
		var ln := 14.0 + float((i * 13) % 20)
		_poly([Vector2(x - 6, 2), Vector2(x + 6, 2), Vector2(x, ln)], Color("#3a3252"))
		_poly([Vector2(x - 6, 2), Vector2(x - 2, 2), Vector2(x, ln)], Color("#4a4266"))
		tips.append(Vector2(x, ln))
	_floor([["#3a3046", 6], ["#362c42", 8], ["#32283e", 10], ["#2e2440", 12], ["#2a2036", 14], ["#261c32", 30]])
	# stalagmites along the back edge and loose rocks
	for m in [[16, 104, 14], [98, 102, 10], [150, 103, 12], [244, 105, 16]]:
		var mx: float = m[0]
		var mb: float = m[1]
		var mh: float = m[2]
		_poly([Vector2(mx - 6, mb), Vector2(mx, mb - mh), Vector2(mx + 6, mb)], Color("#40385a"))
		_poly([Vector2(mx - 6, mb), Vector2(mx, mb - mh), Vector2(mx - 2, mb)], Color("#4e4670"))
	for r in [[40, 162], [214, 158], [124, 114], [70, 120]]:
		draw_circle(Vector2(r[0], r[1]), 3.0, Color("#1e1830"))
		draw_circle(Vector2(r[0] - 1, r[1] - 1), 2.0, Color("#4a4260"))
	# glowing crystal clusters
	var cr := [[28.0, 112.0, Color("#60e0f0")], [232.0, 118.0, Color("#c070f0")], [132.0, 104.0, Color("#60e0f0")], [190.0, 106.0, Color("#c070f0")]]
	for i in cr.size():
		var c: Array = cr[i]
		var col: Color = c[2]
		var gl := 0.14 + 0.08 * sin(t * 2.0 + i * 1.3)
		draw_circle(Vector2(c[0], c[1] - 4), 16.0, Color(col.r, col.g, col.b, gl))
		_crystal(c[0] - 4, c[1], 7.0, col)
		_crystal(c[0] + 3, c[1], 10.0, col)
		_crystal(c[0], c[1] + 1, 6.0, col)
	# water dripping from a few tips
	for i in 4:
		var tip: Vector2 = tips[i * 3 + 1]
		var land := 108.0 + i * 12.0
		var ph := fmod(t + i * 0.7, 2.4)
		if ph < 1.0:
			draw_rect(Rect2(tip.x, tip.y, 1, 1 + int(ph * 2.0)), Color(0.6, 0.8, 1.0, 0.8))
		else:
			var dy := tip.y + (ph - 1.0) * (ph - 1.0) * 120.0
			if dy < land:
				draw_rect(Rect2(tip.x, dy, 1, 2), Color(0.6, 0.8, 1.0, 0.8))
			elif dy < land + 20.0:
				var sp := (dy - land) * 0.2
				draw_rect(Rect2(tip.x - 1 - sp, land - sp * 0.5, 1, 1), Color(0.6, 0.8, 1.0, 0.6))
				draw_rect(Rect2(tip.x + 1 + sp, land - sp * 0.5, 1, 1), Color(0.6, 0.8, 1.0, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.5, 0.7, 0.12))


func _crystal(x: float, base: float, h: float, col: Color) -> void:
	_poly([Vector2(x - 2, base), Vector2(x - 2, base - h + 3), Vector2(x, base - h), Vector2(x + 2, base - h + 3), Vector2(x + 2, base)], col.darkened(0.3))
	_poly([Vector2(x - 2, base), Vector2(x - 2, base - h + 3), Vector2(x, base - h), Vector2(x, base)], col)
	draw_rect(Rect2(x - 1, base - h + 3, 1, 2), Color.WHITE)


# ---- volcano: an erupting cone, lava flows, a lava river, rising embers

func _bg_volcano() -> void:
	_sky(["#1c0808", "#280c0a", "#36100c", "#46160e", "#581e10", "#6a2612", "#7e3014", "#923a16"])
	_clouds(Color("#4a3434"), Color("#2a1c1c"))
	var pulse := 0.5 + 0.5 * sin(t * 2.5)
	draw_circle(Vector2(128, 32), 34.0, Color(1, 0.4, 0.1, 0.10 + pulse * 0.06))
	# the cone
	_poly([Vector2(24, 104), Vector2(110, 30), Vector2(146, 30), Vector2(232, 104)], Color("#3a2420"))
	_poly([Vector2(146, 30), Vector2(232, 104), Vector2(150, 104), Vector2(136, 30)], Color("#2a1a18"))
	_ellipse(Vector2(128, 30), 18.0, 3.0, Color("#ff7020"))
	_ellipse(Vector2(128, 30), 12.0, 1.5, Color("#ffd040"))
	# lava running down the slopes
	for fl in [[Vector2(118, 31), Vector2(112, 44), Vector2(116, 58), Vector2(104, 74), Vector2(98, 96)],
			[Vector2(138, 31), Vector2(146, 48), Vector2(140, 62), Vector2(156, 82), Vector2(162, 100)]]:
		draw_polyline(PackedVector2Array(fl), Color("#d84010"), 3.0)
		draw_polyline(PackedVector2Array(fl), Color("#ffb030"), 1.0)
	# eruption
	for i in 18:
		var ph := fmod(t * 0.8 + i * 0.37, 1.6)
		var vx := float((i * 37) % 21 - 10) * 18.0
		var ex := 128.0 + vx * ph
		var ey := 28.0 - ph * 70.0 + ph * ph * 52.0
		if ey < 100.0:
			var ec := Color("#ffe060").lerp(Color("#c02010"), ph / 1.6)
			draw_rect(Rect2(roundf(ex), roundf(ey), 2, 2), ec)
	# dark ridges in front
	_poly([Vector2(-8, 106), Vector2(-8, 76), Vector2(20, 82), Vector2(44, 94), Vector2(70, 98), Vector2(70, 106)], Color("#241614"))
	_poly([Vector2(264, 106), Vector2(264, 72), Vector2(240, 80), Vector2(214, 92), Vector2(186, 98), Vector2(186, 106)], Color("#241614"))
	_floor([["#3a2a28", 6], ["#342624", 8], ["#2e2220", 10], ["#2a1e1c", 12], ["#261a18", 14], ["#221616", 30]])
	# lava river along the back of the field
	draw_rect(Rect2(-8, 101, W + 16, 7), Color("#c83c10"))
	draw_rect(Rect2(-8, 102, W + 16, 2), Color("#f07020"))
	for i in 14:
		var lx := fmod(i * 29.0 + t * 10.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(lx), 102 + (i % 3) * 2, 5, 1), Color("#ffd050"))
	draw_rect(Rect2(-8, 108, W + 16, 1), Color("#1a1010"))
	# glowing cracks in the basalt
	var ga := 0.6 + 0.3 * sin(t * 3.0)
	for ck in [[Vector2(10, 128), Vector2(22, 124), Vector2(30, 130), Vector2(44, 127)],
			[Vector2(200, 118), Vector2(212, 122), Vector2(220, 117), Vector2(236, 121)],
			[Vector2(110, 164), Vector2(124, 160), Vector2(132, 166), Vector2(150, 162)],
			[Vector2(60, 112), Vector2(70, 115), Vector2(78, 112)]]:
		draw_polyline(PackedVector2Array(ck), Color(1, 0.45, 0.1, ga), 1.0)
	# embers
	for i in 22:
		var ey := 180.0 - fmod(i * 37.0 + t * (18.0 + (i % 4) * 5.0), 190.0)
		var ex := float((i * 53) % W) + sin(t * 2.0 + i) * 4.0
		draw_rect(Rect2(roundf(ex), roundf(ey), 1, 1), Color(1, 0.6 + (i % 3) * 0.1, 0.2, 0.85))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.8, 0.3, 0.1, 0.12))


# ---- bridge: a plank-and-rope bridge over a canyon with a waterfall

func _bg_bridge() -> void:
	_sky(["#3c64b0", "#4870b8", "#567ec2", "#668ccc", "#789cd4", "#8cacdc", "#a0bce4", "#b6cce8"])
	_clouds(Color("#f4f8ff"), Color("#c8d8f0"))
	_poly([Vector2(-8, 96), Vector2(40, 70), Vector2(84, 84), Vector2(128, 62), Vector2(176, 80), Vector2(220, 66), Vector2(264, 82), Vector2(264, 96)], Color("#7a8cbc"))
	# canyon walls receding to the river far below
	draw_rect(Rect2(-8, 88, W + 16, 92), Color("#6a5448"))
	_poly([Vector2(-8, 88), Vector2(264, 88), Vector2(264, 94), Vector2(-8, 94)], Color("#5a8a44"))
	_poly([Vector2(40, 94), Vector2(216, 94), Vector2(170, 128), Vector2(86, 128)], Color("#4e3e38"))
	_poly([Vector2(70, 94), Vector2(186, 94), Vector2(154, 126), Vector2(102, 126)], Color("#3c302e"))
	for i in 8:
		var sy := 98.0 + i * 4.0
		draw_line(Vector2(40 + i * 6, sy), Vector2(48 + i * 6, sy), Color("#7a6252"), 1.0)
		draw_line(Vector2(208 - i * 6, sy), Vector2(216 - i * 6, sy), Color("#5a463c"), 1.0)
	# river
	_poly([Vector2(98, 124), Vector2(158, 124), Vector2(176, 140), Vector2(80, 140)], Color("#3e72a8"))
	for i in 8:
		var rx := 90.0 + fmod(i * 17.0 + t * 14.0, 80.0)
		draw_rect(Rect2(roundf(rx), 127 + (i % 4) * 3, 4, 1), Color("#a0c8f0"))
	# waterfall off the left wall
	draw_rect(Rect2(84, 94, 8, 34), Color("#6aa0d8"))
	for i in 6:
		var wy := 94.0 + fmod(i * 7.0 + t * 40.0, 34.0)
		draw_rect(Rect2(85 + (i % 3) * 2, roundf(wy), 1, 4), Color("#e0f0ff"))
	draw_circle(Vector2(88, 128), 5.0 + sin(t * 8.0), Color(1, 1, 1, 0.5))
	# near cliffs framing the bridge
	_poly([Vector2(-8, 36), Vector2(10, 40), Vector2(26, 60), Vector2(30, 100), Vector2(38, 180), Vector2(-8, 180)], Color("#7a6250"))
	_poly([Vector2(-8, 36), Vector2(10, 40), Vector2(14, 46), Vector2(-8, 44)], Color("#5a8a44"))
	_poly([Vector2(264, 40), Vector2(246, 44), Vector2(230, 64), Vector2(226, 100), Vector2(218, 180), Vector2(264, 180)], Color("#5e4a3e"))
	_poly([Vector2(264, 40), Vector2(246, 44), Vector2(242, 50), Vector2(264, 48)], Color("#4e7a3c"))
	# back rope rail
	var posts := [20.0, 66.0, 112.0, 158.0, 204.0, 246.0]
	for i in posts.size() - 1:
		var a: float = posts[i]
		var b: float = posts[i + 1]
		for yo in [128.0, 137.0]:
			var pts: Array = []
			for k in 9:
				var x := lerpf(a, b, k / 8.0)
				pts.append(Vector2(x, yo + sin(PI * k / 8.0) * 3.0))
			draw_polyline(PackedVector2Array(pts), Color("#a08860"), 1.0)
		for k in 4:
			var vx := lerpf(a, b, (k + 1) / 5.0)
			draw_line(Vector2(vx, 128 + sin(PI * (k + 1) / 5.0) * 3.0), Vector2(vx, 144), Color("#8a7450"), 1.0)
	for px in posts:
		draw_rect(Rect2(px - 1, 124, 3, 22), Color("#4a3420"))
		draw_rect(Rect2(px - 1, 124, 1, 22), Color("#6a5030"))
	# deck
	draw_rect(Rect2(-8, 144, W + 16, 9), Color("#8a6a44"))
	draw_rect(Rect2(-8, 144, W + 16, 1), Color("#b08c5c"))
	for x in range(-6, W + 8, 7):
		draw_rect(Rect2(x, 145, 1, 8), Color("#5a4228"))
	draw_rect(Rect2(-8, 153, W + 16, 4), Color("#4a3420"))
	draw_rect(Rect2(-8, 157, W + 16, 11), Color("#2e2420"))
	for px in posts:
		draw_rect(Rect2(px - 1, 153, 3, 12), Color("#3a2818"))
	# birds over the canyon
	for i in 3:
		var bx := fmod(i * 90.0 + t * (12.0 + i * 3.0), W + 40.0) - 20.0
		var by := 30.0 + i * 12.0 + sin(t * 1.5 + i) * 3.0
		var wf := 1.0 if sin(t * 10.0 + i * 2.0) > 0.0 else -1.0
		draw_line(Vector2(bx - 3, by - wf), Vector2(bx, by), Color("#303848"), 1.0)
		draw_line(Vector2(bx, by), Vector2(bx + 3, by - wf), Color("#303848"), 1.0)


# ---- swamp: murky water, dead trees with moss, fog, lily pads, fireflies

func _bg_swamp() -> void:
	_sky(["#44523e", "#4c5a46", "#54624c", "#5c6a52", "#647258", "#6c7a5e", "#748262", "#7c8a66"])
	draw_circle(Vector2(70, 34), 12.0, Color(0.95, 0.95, 0.8, 0.35))
	# far dead trees
	for d in [[18.0, 98.0, 46.0], [90.0, 96.0, 38.0], [150.0, 98.0, 50.0], [236.0, 97.0, 42.0]]:
		_deadtree(d[0], d[1], d[2], Color("#3a4636"), 2.0)
	# back water with reflections
	draw_rect(Rect2(-8, 94, W + 16, 12), Color("#3a4e3c"))
	for i in 12:
		var wx := fmod(i * 23.0 + t * 3.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(wx), 96 + (i % 4) * 2, 6, 1), Color("#6a8064"))
	# drifting fog
	for i in 7:
		var fxp := fmod(i * 47.0 + t * (5.0 + i), W + 80.0) - 40.0
		_ellipse(Vector2(fxp, 92.0 + (i % 3) * 5.0), 30.0, 5.0, Color(0.85, 0.9, 0.8, 0.13))
	_floor([["#56663a", 6], ["#505e38", 8], ["#4a5634", 10], ["#444e30", 12], ["#3e482c", 14], ["#384228", 30]])
	# pools of murky water with lily pads
	for pd in [[40.0, 124.0, 26.0, 6.0], [214.0, 132.0, 30.0, 7.0], [130.0, 166.0, 34.0, 6.0]]:
		_ellipse(Vector2(pd[0], pd[1]), pd[2], pd[3], Color("#2e4236"))
		_ellipse(Vector2(pd[0] - 4, pd[1] - 1), pd[2] * 0.6, pd[3] * 0.4, Color("#3a5244"))
		draw_circle(Vector2(pd[0] + pd[2] * 0.4, pd[1] + 1), 3.0, Color("#5a9a3e"))
		draw_rect(Rect2(pd[0] + pd[2] * 0.4, pd[1], 3, 1), Color("#2e4236"))
		draw_circle(Vector2(pd[0] - pd[2] * 0.5, pd[1] - 1), 2.0, Color("#6aaa4a"))
	# bubbles popping up in the pools
	for i in 3:
		var ph := fmod(t * 0.7 + i * 0.4, 1.0)
		var pd: Vector2 = [Vector2(40, 124), Vector2(214, 132), Vector2(130, 166)][i]
		draw_arc(pd + Vector2(6 - i * 4, 0), 1.0 + ph * 3.0, 0.0, TAU, 8, Color(0.7, 0.8, 0.6, 1.0 - ph), 1.0)
	# reeds and cattails
	for i in 16:
		var rx := float((i * 37) % 60) - 4.0 if i < 8 else W - float((i * 41) % 60) + 4.0
		var rb := 112.0 + float((i * 13) % 50)
		var rh := 10.0 + float(i % 4) * 3.0
		var sw := sin(t * 1.5 + i) * 1.0
		draw_line(Vector2(rx, rb), Vector2(rx + sw, rb - rh), Color("#6a7a3a"), 1.0)
		if i % 3 == 0:
			draw_rect(Rect2(rx + sw - 1, rb - rh - 1, 2, 4), Color("#6a4428"))
	# a gnarled tree in front on each side
	_deadtree(4.0, 120.0, 90.0, Color("#2a3024"), 4.0)
	_deadtree(250.0, 118.0, 84.0, Color("#2a3024"), 4.0)
	# fireflies
	for i in 12:
		var on := sin(t * 3.0 + i * 1.9)
		if on > 0.2:
			var fx2 := float((i * 59) % W) + sin(t * 0.8 + i) * 8.0
			var fy := 70.0 + float((i * 29) % 80) + cos(t * 1.1 + i) * 5.0
			draw_circle(Vector2(fx2, fy), 2.5, Color(0.8, 1.0, 0.4, 0.15 * on))
			draw_rect(Rect2(roundf(fx2), roundf(fy), 1, 1), Color(0.9, 1.0, 0.5, on))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.25, 0.1, 0.25))


func _deadtree(x: float, base: float, h: float, col: Color, w: float) -> void:
	_poly([Vector2(x - w, base), Vector2(x - w * 0.4, base - h), Vector2(x + w * 0.4, base - h), Vector2(x + w, base)], col)
	var moss := Color(0.55, 0.65, 0.4, 0.7)
	for j in 4:
		var by := base - h * (0.45 + j * 0.15)
		var dir := 1.0 if j % 2 == 0 else -1.0
		var tip := Vector2(x + dir * h * (0.3 - j * 0.04), by - h * 0.12)
		draw_line(Vector2(x, by), tip, col, maxf(1.0, w * 0.5))
		draw_line(tip, tip + Vector2(dir * 3, -4), col, 1.0)
		var mx := (x + tip.x) * 0.5
		var sw := sin(t * 1.2 + j + x) * 0.8
		draw_line(Vector2(mx, by - h * 0.06), Vector2(mx + sw, by - h * 0.06 + 6 + j), moss, 1.0)
		draw_line(tip, tip + Vector2(sw, 4), moss, 1.0)


# ---- throne room: a gilded throne on a dais, chandeliers, rose window, marble

func _bg_throne() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#4a1c2c"))
	# damask pattern on the wall
	for row in 10:
		for col in 18:
			var dx := col * 16 + (row % 2) * 8 - 4
			var dy := row * 10 + 4
			_poly([Vector2(dx, dy - 2), Vector2(dx + 2, dy), Vector2(dx, dy + 2), Vector2(dx - 2, dy)], Color("#5a2436"))
	draw_rect(Rect2(-8, 82, W + 16, 20), Color("#6a5a68"))
	draw_rect(Rect2(-8, 82, W + 16, 2), Color("#c8a040"))
	# rose window above the throne, light pouring down
	_poly([Vector2(118, 22), Vector2(138, 22), Vector2(170, 104), Vector2(86, 104)], Color(1, 0.9, 0.6, 0.07))
	draw_circle(Vector2(128, 22), 14.0, Color("#c8a040"))
	draw_circle(Vector2(128, 22), 12.0, Color("#30306a"))
	var glass := [Color("#d04040"), Color("#4070d0"), Color("#e0c040"), Color("#40a060")]
	for i in 8:
		var a := TAU * i / 8.0
		draw_circle(Vector2(128, 22) + Vector2(cos(a), sin(a)) * 7.5, 3.0, glass[i % 4])
		draw_line(Vector2(128, 22), Vector2(128, 22) + Vector2(cos(a), sin(a)) * 12.0, Color("#c8a040"), 1.0)
	draw_circle(Vector2(128, 22), 3.0, Color("#f0e0a0"))
	# marble columns
	for cx in [18.0, 62.0, 194.0, 238.0]:
		draw_rect(Rect2(cx - 7, -8, 14, 110), Color("#d0c8d8"))
		draw_rect(Rect2(cx - 5, -8, 2, 110), Color("#f0eaf4"))
		draw_rect(Rect2(cx + 3, -8, 4, 110), Color("#a098b0"))
		for k in 3:
			draw_rect(Rect2(cx - 2 + k * 2, -8, 1, 110), Color(0.6, 0.55, 0.7, 0.4))
		draw_rect(Rect2(cx - 9, 6, 18, 4), Color("#c8a040"))
		draw_rect(Rect2(cx - 9, 94, 18, 8), Color("#b0a8c0"))
	# tapestries flanking the throne
	for bx in [94.0, 162.0]:
		_poly([Vector2(bx - 8, 40), Vector2(bx + 8, 40), Vector2(bx + 8, 80), Vector2(bx, 74), Vector2(bx - 8, 80)], Color("#3a2a7a"))
		draw_rect(Rect2(bx - 9, 38, 18, 2), Color("#c8a040"))
		draw_circle(Vector2(bx, 56), 4.0, Color("#e0b848"))
		draw_circle(Vector2(bx, 56), 2.0, Color("#3a2a7a"))
	# dais and throne
	draw_rect(Rect2(98, 92, 60, 4), Color("#8a7a98"))
	draw_rect(Rect2(90, 96, 76, 4), Color("#9a8aa8"))
	draw_rect(Rect2(82, 100, 92, 4), Color("#aa9ab8"))
	draw_rect(Rect2(102, 92, 52, 12), Color("#8a2030"))
	_poly([Vector2(114, 46), Vector2(120, 40), Vector2(124, 44), Vector2(128, 34), Vector2(132, 44), Vector2(136, 40), Vector2(142, 46)], Color("#e0b848"))
	draw_rect(Rect2(114, 46, 28, 42), Color("#c8962c"))
	draw_rect(Rect2(118, 50, 20, 30), Color("#9a2030"))
	draw_rect(Rect2(118, 50, 20, 2), Color("#b83040"))
	draw_rect(Rect2(110, 72, 6, 16), Color("#c8962c"))
	draw_rect(Rect2(140, 72, 6, 16), Color("#c8962c"))
	draw_rect(Rect2(110, 72, 6, 2), Color("#f0d070"))
	draw_rect(Rect2(140, 72, 6, 2), Color("#f0d070"))
	draw_rect(Rect2(116, 78, 24, 6), Color("#b02838"))
	draw_rect(Rect2(115, 46, 1, 42), Color("#f0d070"))
	draw_circle(Vector2(128, 40), 1.5, Color("#e04060"))
	# marble checker floor in perspective
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		var s0 := 0.45 + 0.55 * (y0 - 100.0) / 80.0
		var s1 := 0.45 + 0.55 * (y1 - 100.0) / 80.0
		for i in range(-8, 8):
			var a := 128.0 + i * 24.0
			var b := a + 24.0
			var col := Color("#c8c0d4") if (i + r) % 2 == 0 else Color("#6e6286")
			_poly([Vector2(128 + (a - 128) * s0, y0), Vector2(128 + (b - 128) * s0, y0),
				Vector2(128 + (b - 128) * s1, y1), Vector2(128 + (a - 128) * s1, y1)], col)
	# royal carpet from the throne toward the viewer
	_poly([Vector2(112, 104), Vector2(144, 104), Vector2(164, 180), Vector2(92, 180)], Color("#8a2030"))
	draw_line(Vector2(115, 104), Vector2(97, 180), Color("#d0a040"), 1.0)
	draw_line(Vector2(141, 104), Vector2(159, 180), Color("#d0a040"), 1.0)
	# chandeliers
	for cx in [40.0, 216.0]:
		var sw := sin(t * 1.2 + cx) * 1.0
		draw_line(Vector2(cx, -8), Vector2(cx + sw, 18), Color("#5a4a30"), 1.0)
		draw_rect(Rect2(cx + sw - 12, 18, 24, 2), Color("#c8a040"))
		for k in 4:
			var kx: float = cx + sw - 10 + k * 6.5
			draw_rect(Rect2(kx, 14, 2, 4), Color("#f0ead8"))
			var fl := sin(t * 20.0 + k * 1.7 + cx) * 0.5
			draw_circle(Vector2(kx + 1, 12 - fl), 1.5 + fl * 0.4, Color("#ffd060"))
		draw_circle(Vector2(cx + sw, 14), 18.0, Color(1, 0.8, 0.4, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.3, 0.15))


# ---- town: a street of timbered houses, chimney smoke, bunting, cobbles

func _bg_town() -> void:
	_sky(["#4a7ac4", "#5686cc", "#6492d4", "#74a0da", "#86aee0", "#98bce6", "#acc8ea", "#c0d4ee"])
	_clouds(Color("#f8faff"), Color("#cad8ee"))
	# distant rooftops and a church spire
	_poly([Vector2(-8, 70), Vector2(10, 60), Vector2(28, 70), Vector2(46, 58), Vector2(66, 70), Vector2(150, 70), Vector2(170, 56), Vector2(190, 70),
		Vector2(212, 62), Vector2(232, 70), Vector2(264, 64), Vector2(264, 100), Vector2(-8, 100)], Color("#8a9ac4"))
	draw_rect(Rect2(118, 30, 20, 40), Color("#8a9ac4"))
	_poly([Vector2(116, 30), Vector2(128, 6), Vector2(140, 30)], Color("#7a88b4"))
	draw_line(Vector2(128, 0), Vector2(128, 6), Color("#7a88b4"), 1.0)
	draw_line(Vector2(126, 2), Vector2(130, 2), Color("#7a88b4"), 1.0)
	draw_circle(Vector2(128, 40), 3.0, Color("#e8e0c0"))
	# the street of houses
	var houses := [[-8, 44, 42, "#e8dcc0", "#a84a3a"], [38, 36, 50, "#d8c8a0", "#5a6a8a"], [76, 40, 38, "#f0e4cc", "#8a4a30"],
		[118, 34, 46, "#d0b890", "#a84a3a"], [154, 42, 40, "#e8d8b8", "#4a6a5a"], [198, 36, 48, "#dcc8a8", "#8a4a30"], [236, 36, 40, "#efe0c4", "#5a6a8a"]]
	for i in houses.size():
		var hs: Array = houses[i]
		_house(float(hs[0]), float(hs[1]), float(hs[2]), Color(hs[3]), Color(hs[4]), i)
	# bunting strung across the street
	var pts: Array = []
	for k in 17:
		var x := -8.0 + k * 17.0
		pts.append(Vector2(x, 46.0 + sin(PI * k / 16.0) * 10.0))
	draw_polyline(PackedVector2Array(pts), Color("#5a4a3a"), 1.0)
	var flagc := [Color("#d04040"), Color("#e0c040"), Color("#4070d0"), Color("#50a050")]
	for k in 16:
		var p: Vector2 = (pts[k] + pts[k + 1]) * 0.5
		var w1 := sin(t * 5.0 + k) * 1.0
		_poly([p + Vector2(-3, 0), p + Vector2(3, 0), p + Vector2(w1, 6)], flagc[k % 4])
	# sidewalk, then cobbles
	draw_rect(Rect2(-8, 100, W + 16, 4), Color("#c0b4a4"))
	draw_rect(Rect2(-8, 104, W + 16, 1), Color("#7a6e60"))
	_floor([["#c0b4a4", 4], ["#a89888", 8], ["#a09080", 10], ["#988878", 12], ["#908070", 14], ["#887868", 32]])
	var y := 105.0
	var hgt := 3.0
	while y < 168.0:
		var cw := hgt * 2.0
		var off := fmod(y * 1.7, cw)
		var x := -8.0 - off
		while x < W + 8:
			draw_rect(Rect2(x, y, cw - 1, hgt - 1), Color(1, 1, 1, 0.06))
			draw_rect(Rect2(x + cw - 1, y, 1, hgt), Color(0.3, 0.25, 0.2, 0.35))
			x += cw
		draw_rect(Rect2(-8, y + hgt - 1, W + 16, 1), Color(0.3, 0.25, 0.2, 0.35))
		y += hgt
		hgt = minf(hgt + 0.7, 8.0)
	# barrels and crates by the doors
	for bx in [30.0, 230.0]:
		draw_rect(Rect2(bx - 5, 92, 10, 11), Color("#8a5a30"))
		draw_rect(Rect2(bx - 5, 94, 10, 1), Color("#4a4a50"))
		draw_rect(Rect2(bx - 5, 100, 10, 1), Color("#4a4a50"))
		draw_rect(Rect2(bx - 4, 92, 2, 11), Color("#a87444"))
	draw_rect(Rect2(140, 94, 10, 9), Color("#a07a48"))
	draw_line(Vector2(140, 94), Vector2(150, 103), Color("#6a4c2c"), 1.0)
	draw_line(Vector2(150, 94), Vector2(140, 103), Color("#6a4c2c"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.25, 0.2, 0.15))


func _house(x: float, w: float, h: float, wall: Color, roof: Color, i: int) -> void:
	var top := 100.0 - h
	draw_rect(Rect2(x, top, w, h), wall)
	# half-timbering
	var beam := Color("#5a3e28")
	draw_rect(Rect2(x, top, 2, h), beam)
	draw_rect(Rect2(x + w - 2, top, 2, h), beam)
	draw_rect(Rect2(x, top + h * 0.45, w, 2), beam)
	draw_line(Vector2(x + 2, top + h * 0.45), Vector2(x + w * 0.3, top), beam, 1.0)
	draw_line(Vector2(x + w - 2, top + h * 0.45), Vector2(x + w * 0.7, top), beam, 1.0)
	# chimney with smoke
	var chx := x + w * (0.25 if i % 2 == 0 else 0.7)
	draw_rect(Rect2(chx, top - 14, 5, 12), Color("#8a6a5a"))
	draw_rect(Rect2(chx - 1, top - 15, 7, 2), Color("#6a5048"))
	for k in 3:
		var ph := fmod(t * 0.5 + k * 0.33 + i * 0.21, 1.0)
		draw_circle(Vector2(chx + 2.5 + ph * 8.0 + sin(t + k) * 1.5, top - 16 - ph * 22.0), 2.0 + ph * 3.0, Color(0.9, 0.9, 0.92, 0.5 * (1.0 - ph)))
	# gabled roof
	_poly([Vector2(x - 3, top + 1), Vector2(x + w * 0.5, top - h * 0.4), Vector2(x + w + 3, top + 1)], roof)
	_poly([Vector2(x + w * 0.5, top - h * 0.4), Vector2(x + w + 3, top + 1), Vector2(x + w * 0.5, top + 1)], roof.darkened(0.2))
	draw_line(Vector2(x - 3, top + 1), Vector2(x + w * 0.5, top - h * 0.4), roof.lightened(0.25), 1.0)
	# windows: upper floor pair, a door below
	var win := Color("#f0d878") if (i % 3 == 0) else Color("#4a6088")
	for k in 2:
		var wx := x + w * (0.22 + k * 0.42)
		draw_rect(Rect2(wx - 1, top + h * 0.16 - 1, 8, 9), beam)
		draw_rect(Rect2(wx, top + h * 0.16, 6, 7), win)
		draw_rect(Rect2(wx + 2.5, top + h * 0.16, 1, 7), beam)
	var dx := x + w * 0.5 - 4
	draw_rect(Rect2(dx - 1, 100 - 15, 10, 15), beam)
	draw_rect(Rect2(dx, 100 - 14, 8, 14), Color("#7a4a2a"))
	draw_rect(Rect2(dx + 6, 100 - 7, 1, 1), Color("#e0c060"))
	if i % 2 == 1:
		draw_rect(Rect2(x + 3, 100 - 12, 6, 6), win)
		draw_rect(Rect2(x + 2, 100 - 6, 8, 2), Color("#6a8a3a"))
		draw_rect(Rect2(x + 3, 100 - 7, 1, 1), Color("#e05050"))
		draw_rect(Rect2(x + 6, 100 - 7, 1, 1), Color("#f0e060"))


# ---- beach: open sea, rolling surf, palms, shells, gulls

func _bg_beach() -> void:
	_sky(["#2e78d0", "#3a86d8", "#4892de", "#58a0e4", "#6aaee8", "#7ebcec", "#94caf0", "#aad6f2"])
	_clouds(Color("#ffffff"), Color("#cfe0f4"))
	draw_circle(Vector2(56, 26), 16.0, Color(1, 1, 0.85, 0.3))
	draw_circle(Vector2(56, 26), 11.0, Color("#fffbe0"))
	_ocean(68.0, 0.0)
	# far island
	_poly([Vector2(176, 70), Vector2(188, 62), Vector2(204, 60), Vector2(222, 64), Vector2(232, 70)], Color("#5a8a7a"))
	draw_line(Vector2(196, 61), Vector2(198, 54), Color("#4a7a6a"), 1.0)
	_poly([Vector2(192, 55), Vector2(198, 53), Vector2(204, 56), Vector2(198, 54)], Color("#4a7a6a"))
	# wet sand, then surf washing in and out
	_floor([["#e6d098", 6], ["#ecd8a4", 8], ["#f0dcaa", 10], ["#ecd6a2", 12], ["#e6ce98", 14], ["#dec48e", 30]])
	draw_rect(Rect2(-8, 92, W + 16, 14), Color("#c8b07a"))
	var reach := 100.0 + sin(t * 0.9) * 4.0
	var pts: Array = [Vector2(-8, 90)]
	for x in range(-8, W + 16, 8):
		pts.append(Vector2(x, reach + sin(x * 0.07 + t * 1.3) * 1.5))
	pts.append(Vector2(W + 8, 90))
	_poly(pts, Color("#5ab0d8"))
	for k in range(1, pts.size() - 1):
		var q: Vector2 = pts[k]
		draw_rect(Rect2(q.x, q.y - 1, 8, 1), Color("#f4fbff"))
	draw_rect(Rect2(-8, 89, W + 16, 3), Color("#e8f6ff"))
	# shells, starfish, footprints
	for sh in [[36.0, 130.0], [206.0, 158.0], [150.0, 120.0]]:
		draw_rect(Rect2(sh[0], sh[1], 3, 2), Color("#f4e8f0"))
		draw_rect(Rect2(sh[0] + 1, sh[1] - 1, 1, 1), Color("#e8a0b0"))
	var sf := Vector2(232, 126)
	for k in 5:
		var a := TAU * k / 5.0 - PI / 2.0
		draw_line(sf, sf + Vector2(cos(a), sin(a)) * 3.0, Color("#e86a40"), 1.0)
	for k in 6:
		draw_rect(Rect2(60 + k * 9, 160 - k * 2 + (k % 2) * 3, 2, 1), Color("#c4aa76"))
	# a crab scuttling
	var cx := 110.0 + sin(t * 0.7) * 40.0
	draw_rect(Rect2(cx - 3, 112, 6, 3), Color("#d04830"))
	draw_rect(Rect2(cx - 5, 111, 2, 2), Color("#d04830"))
	draw_rect(Rect2(cx + 3, 111, 2, 2), Color("#d04830"))
	draw_rect(Rect2(cx - 1, 111, 1, 1), Color.BLACK)
	draw_rect(Rect2(cx + 1, 111, 1, 1), Color.BLACK)
	# palms framing the beach
	_palm(4.0, 124.0, 1.0)
	_palm(252.0, 128.0, -1.0)
	_gulls(Color("#f4f4f4"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.45, 0.25, 0.15))


## Sea from y0 to 100, horizon raised/lowered by bob (for a rocking ship).
func _ocean(y0: float, bob: float) -> void:
	var cols := ["#2a5a9a", "#2a64a6", "#2c6eb0", "#3078ba", "#3484c4"]
	var hy := y0 + bob
	for i in cols.size():
		draw_rect(Rect2(-8, hy + i * 7, W + 16, 110 - hy - i * 7), Color(cols[i]))
	for i in 30:
		var row := i % 5
		var wx := fmod(i * 41.0 + t * (6.0 + row * 2.0) * (1.0 if row % 2 == 0 else -1.0), W + 24.0) - 12.0
		if wx < -12.0:
			wx += W + 24.0
		draw_rect(Rect2(roundf(wx), roundf(hy + 3 + row * 7), 3 + row, 1), Color(0.85, 0.93, 1.0, 0.7))
	draw_rect(Rect2(-8, hy, W + 16, 1), Color("#8ab4e0"))


func _palm(x: float, base: float, lean: float) -> void:
	var top := Vector2(x + lean * 14.0, base - 70.0)
	var seg := 9
	for k in seg:
		var a := Vector2(x, base).lerp(top, float(k) / seg) + Vector2(lean * sin(PI * k / seg) * 5.0, 0)
		draw_rect(Rect2(a.x - 3, a.y - 8, 6, 8), Color("#8a6a44") if k % 2 == 0 else Color("#7a5a38"))
	var sw := sin(t * 1.4 + x) * 2.0
	for k in 6:
		var a := -PI + k * PI / 5.0
		var tip := top + Vector2(cos(a) * 26.0, sin(a) * 8.0 + 14.0 + sw * (1.0 if k % 2 == 0 else -1.0))
		var mid := top + Vector2(cos(a) * 13.0, sin(a) * 8.0 - 2.0)
		draw_polyline(PackedVector2Array([top, mid, tip]), Color("#2e7a3a"), 4.0)
		draw_polyline(PackedVector2Array([top, mid, tip]), Color("#4aa050"), 1.0)
	draw_circle(top + Vector2(-2, 3), 2.5, Color("#6a4a2a"))
	draw_circle(top + Vector2(2, 4), 2.5, Color("#6a4a2a"))


func _gulls(col: Color) -> void:
	for i in 3:
		var bx := fmod(i * 90.0 + t * (12.0 + i * 3.0), W + 40.0) - 20.0
		var by := 26.0 + i * 11.0 + sin(t * 1.5 + i) * 3.0
		var wf := 1.0 if sin(t * 10.0 + i * 2.0) > 0.0 else -1.0
		draw_line(Vector2(bx - 3, by - wf), Vector2(bx, by), col, 1.0)
		draw_line(Vector2(bx, by), Vector2(bx + 3, by - wf), col, 1.0)


# ---- ship: the deck of a sailing ship rocking on the open sea

func _bg_ship() -> void:
	_sky(["#3a6cb8", "#4678c0", "#5486c8", "#6494d0", "#76a2d8", "#8ab2de", "#9ec0e4", "#b2cee8"])
	_clouds(Color("#f8faff"), Color("#cad8ee"))
	# the horizon rises and falls as the ship rolls
	var bob := sin(t * 0.9) * 4.0
	_ocean(60.0, bob)
	var sx := fmod(200.0 - t * 2.0, W + 60.0) - 30.0
	_poly([Vector2(sx - 8, 58 + bob), Vector2(sx + 8, 58 + bob), Vector2(sx + 6, 61 + bob), Vector2(sx - 6, 61 + bob)], Color("#5a5060"))
	_poly([Vector2(sx, 48 + bob), Vector2(sx + 6, 57 + bob), Vector2(sx, 57 + bob)], Color("#e8e8f0"))
	# mainmast, sails and rigging
	var mx := 128.0
	for rg in [[Vector2(mx, -8), Vector2(-8, 82)], [Vector2(mx, -8), Vector2(264, 82)], [Vector2(mx, 20), Vector2(20, 84)], [Vector2(mx, 20), Vector2(236, 84)]]:
		draw_line(rg[0], rg[1], Color("#4a3a2a"), 1.0)
	draw_rect(Rect2(mx - 3, -8, 6, 108), Color("#7a5634"))
	draw_rect(Rect2(mx - 3, -8, 2, 108), Color("#9a7044"))
	var bil := sin(t * 1.3) * 2.0
	for sl in [[2.0, 34.0, 26.0], [40.0, 74.0, 34.0]]:
		var y0: float = sl[0]
		var y1: float = sl[1]
		var hw: float = sl[2]
		draw_rect(Rect2(mx - hw - 2, y0 - 2, hw * 2 + 4, 2), Color("#6a4a2c"))
		_poly([Vector2(mx - hw, y0), Vector2(mx + hw, y0), Vector2(mx + hw + 2, y1 + bil), Vector2(mx, y1 + 4 + bil),
			Vector2(mx - hw - 2, y1 + bil)], Color("#f0e8d4"))
		_poly([Vector2(mx + hw * 0.3, y0), Vector2(mx + hw, y0), Vector2(mx + hw + 2, y1 + bil), Vector2(mx + hw * 0.35, y1 + 2 + bil)], Color("#d8ccb0"))
	var wv := sin(t * 6.0) * 1.5
	_poly([Vector2(mx + 3, -6), Vector2(mx + 16, -4 + wv), Vector2(mx + 3, 0)], Color("#c03030"))
	# bulwark rail
	draw_rect(Rect2(-8, 82, W + 16, 20), Color("#6a4a2c"))
	draw_rect(Rect2(-8, 82, W + 16, 3), Color("#9a7044"))
	for x in range(-4, W + 8, 12):
		draw_rect(Rect2(x, 87, 4, 13), Color("#4a321c"))
		draw_rect(Rect2(x, 87, 1, 13), Color("#7a5634"))
	draw_rect(Rect2(-8, 100, W + 16, 3), Color("#3a2818"))
	# deck planks
	_floor([["#a07a4a", 6], ["#9a7446", 8], ["#946e42", 10], ["#8c683e", 12], ["#86623a", 14], ["#7e5c36", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#5a4024"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 26.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.5, 103), Vector2(xb, 180), Color(0.3, 0.2, 0.1, 0.5), 1.0)
	draw_rect(Rect2(mx - 6, 100, 12, 6), Color("#5a3e24"))
	# barrels, coiled rope
	for bx in [16.0, 240.0]:
		draw_rect(Rect2(bx - 6, 92, 12, 14), Color("#8a5a30"))
		draw_rect(Rect2(bx - 6, 95, 12, 1), Color("#3a3a40"))
		draw_rect(Rect2(bx - 6, 102, 12, 1), Color("#3a3a40"))
		draw_rect(Rect2(bx - 4, 92, 2, 14), Color("#a87444"))
	_ellipse(Vector2(200, 112), 8.0, 3.0, Color("#b89a68"))
	_ellipse(Vector2(200, 112), 5.0, 2.0, Color("#8a7048"))
	_ellipse(Vector2(200, 112), 2.0, 1.0, Color("#b89a68"))
	_gulls(Color("#f4f4f4"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.2, 0.1, 0.15))


# ---- hedge garden: clipped hedges, topiaries, a fountain, gravel path

func _bg_garden() -> void:
	_sky(["#4a80cc", "#568cd2", "#6498d8", "#74a6de", "#86b4e4", "#98c0e8", "#aacceb", "#bcd6ee"])
	_clouds(Color("#ffffff"), Color("#cfe0f4"))
	# back hedge wall with an arch in the middle
	draw_rect(Rect2(-8, 52, W + 16, 50), Color("#2e6a36"))
	for x in range(-8, W + 8, 6):
		draw_circle(Vector2(x + 3, 52 + float((x * 7) % 3)), 4.0, Color("#3a7a40"))
	for i in 40:
		draw_rect(Rect2(float((i * 37) % W), 58.0 + float((i * 23) % 40), 2, 1), Color("#4a8a4c"))
	draw_rect(Rect2(116, 66, 24, 36), Color("#8ab0d8"))
	draw_circle(Vector2(128, 66), 12.0, Color("#8ab0d8"))
	draw_rect(Rect2(116, 84, 24, 18), Color("#6a9a5a"))
	draw_arc(Vector2(128, 66), 13.0, PI, TAU, 16, Color("#245a2c"), 2.0)
	# topiaries
	for tp in [[24.0, "cone"], [76.0, "ball"], [180.0, "ball"], [232.0, "cone"]]:
		var tx: float = tp[0]
		draw_rect(Rect2(tx - 7, 92, 14, 10), Color("#b07050"))
		draw_rect(Rect2(tx - 8, 90, 16, 3), Color("#c88a68"))
		if tp[1] == "cone":
			_poly([Vector2(tx - 10, 90), Vector2(tx, 50), Vector2(tx + 10, 90)], Color("#2a6030"))
			_poly([Vector2(tx - 10, 90), Vector2(tx, 50), Vector2(tx - 3, 90)], Color("#3a7a3e"))
		else:
			draw_rect(Rect2(tx - 1, 76, 2, 14), Color("#5a3e28"))
			draw_circle(Vector2(tx, 82), 7.0, Color("#2a6030"))
			draw_circle(Vector2(tx, 66), 10.0, Color("#2a6030"))
			draw_circle(Vector2(tx - 3, 63), 5.0, Color("#3a7a3e"))
			draw_circle(Vector2(tx - 2, 80), 3.0, Color("#3a7a3e"))
	# lawn borders and gravel path
	_floor([["#5aa048", 6], ["#d8ccae", 8], ["#d2c6a6", 10], ["#ccbe9e", 12], ["#c4b694", 14], ["#5a9a44", 30]])
	draw_rect(Rect2(-8, 106, W + 16, 1), Color("#4a7a3a"))
	draw_rect(Rect2(-8, 150, W + 16, 1), Color("#b0a284"))
	draw_rect(Rect2(-8, 151, W + 16, 2), Color("#4a8a3a"))
	for i in 50:
		var gx := float((i * 53) % W)
		var gy := 108.0 + float((i * 31) % 42)
		draw_rect(Rect2(gx, gy, 1, 1), Color("#a89a7c") if i % 2 == 0 else Color("#eee4cc"))
	# flower beds along the back and front edges
	var fc := [Color("#e04858"), Color("#f0d040"), Color("#f0f0f0"), Color("#d060c0")]
	for i in 40:
		var fx3 := float(i * 7) - 4.0
		draw_rect(Rect2(fx3, 101.0 + float(i % 3), 2, 2), fc[i % 4])
		draw_rect(Rect2(fx3 + 3, 158.0 + float((i * 2) % 4), 2, 2), fc[(i + 2) % 4])
	# fountain behind the fighters
	_ellipse(Vector2(128, 104), 22.0, 5.0, Color("#b8b4bc"))
	_ellipse(Vector2(128, 103), 18.0, 3.5, Color("#5a94c8"))
	draw_rect(Rect2(125, 82, 6, 21), Color("#c8c4cc"))
	_ellipse(Vector2(128, 82), 8.0, 2.0, Color("#c8c4cc"))
	for k in 8:
		var ph := fmod(t * 1.2 + k * 0.125, 1.0)
		var side := -1.0 if k % 2 == 0 else 1.0
		var jx := 128.0 + side * ph * 12.0
		var jy := 76.0 - ph * 10.0 + ph * ph * 32.0
		draw_rect(Rect2(roundf(jx), roundf(jy), 1, 2), Color(0.85, 0.95, 1.0, 0.9))
	draw_rect(Rect2(127, 72, 2, 10), Color(0.85, 0.95, 1.0, 0.8))
	# butterflies
	for i in 3:
		var bx := 40.0 + i * 80.0 + sin(t * 0.7 + i * 2.0) * 20.0
		var by := 96.0 + cos(t * 1.1 + i) * 10.0
		var wf := 2 if sin(t * 14.0 + i) > 0.0 else 1
		var bc := Color("#f0f0f0") if i == 1 else Color("#f0a030")
		draw_rect(Rect2(bx - wf, by, wf, 2), bc)
		draw_rect(Rect2(bx + 1, by, wf, 2), bc)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.35, 0.2, 0.15))


# ---- mansion foyer: grand staircase, portraits, a clock, parquet, rug

func _bg_foyer() -> void:
	# wallpaper above wood paneling
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3e5a4a"))
	for x in range(-8, W + 8, 8):
		draw_rect(Rect2(x, -8, 1, 66), Color("#4a6a58"))
	draw_rect(Rect2(-8, 58, W + 16, 44), Color("#5a3a24"))
	draw_rect(Rect2(-8, 58, W + 16, 3), Color("#8a6040"))
	for x in range(-4, W + 8, 24):
		draw_rect(Rect2(x + 3, 64, 18, 32), Color("#4a2e1c"))
		draw_rect(Rect2(x + 3, 64, 18, 1), Color("#2e1c10"))
		draw_rect(Rect2(x + 3, 95, 18, 1), Color("#6a4a30"))
	# grand staircase rising to a balcony
	draw_rect(Rect2(-8, 18, W + 16, 6), Color("#6a4428"))
	draw_rect(Rect2(-8, 18, W + 16, 1), Color("#9a6a40"))
	for x in range(-6, W + 8, 6):
		draw_rect(Rect2(x, 8, 2, 10), Color("#8a5e38"))
	draw_rect(Rect2(-8, 6, W + 16, 3), Color("#9a6a40"))
	for k in 10:
		var sy := 24.0 + k * 8.0
		var hw := 30.0 + k * 4.0
		draw_rect(Rect2(128 - hw, sy, hw * 2, 8), Color("#7a2030"))
		draw_rect(Rect2(128 - hw, sy, hw * 2, 1), Color("#a83040"))
		draw_rect(Rect2(128 - hw, sy + 7, hw * 2, 1), Color("#4a1420"))
		draw_rect(Rect2(128 - hw - 3, sy, 3, 8), Color("#5a3a24"))
		draw_rect(Rect2(128 + hw, sy, 3, 8), Color("#5a3a24"))
	for side in [-1.0, 1.0]:
		draw_line(Vector2(128 + side * 32, 16), Vector2(128 + side * 70, 96), Color("#9a6a40"), 2.0)
		for k in 9:
			var bx: float = 128 + side * (34 + k * 4.0)
			var by := 24.0 + k * 8.0
			draw_line(Vector2(bx, by - 6), Vector2(bx, by + 2), Color("#8a5e38"), 1.0)
		draw_rect(Rect2(128 + side * 72 - 3, 88, 6, 14), Color("#8a5e38"))
		draw_circle(Vector2(128 + side * 72, 87), 3.5, Color("#c8a040"))
	# portraits
	for pr in [[34.0, 28.0, Color("#8a5a40")], [222.0, 28.0, Color("#40506a")]]:
		var px: float = pr[0]
		var py: float = pr[1]
		draw_rect(Rect2(px - 12, py - 2, 24, 30), Color("#c8a040"))
		draw_rect(Rect2(px - 10, py, 20, 26), Color("#2a2420"))
		draw_rect(Rect2(px - 6, py + 14, 12, 12), pr[2])
		draw_circle(Vector2(px, py + 10), 4.0, Color("#d8b090"))
		draw_rect(Rect2(px - 4, py + 5, 8, 3), Color("#3a2a20"))
	# grandfather clock with a swinging pendulum
	var cx := 196.0
	draw_rect(Rect2(cx - 7, 52, 14, 50), Color("#4a2a18"))
	draw_rect(Rect2(cx - 8, 50, 16, 4), Color("#6a4028"))
	draw_circle(Vector2(cx, 60), 5.0, Color("#f0e8d0"))
	var hand := t * 0.5
	draw_line(Vector2(cx, 60), Vector2(cx, 60) + Vector2(sin(hand), -cos(hand)) * 4.0, Color.BLACK, 1.0)
	draw_line(Vector2(cx, 60), Vector2(cx, 60) + Vector2(sin(hand / 12.0), -cos(hand / 12.0)) * 2.5, Color.BLACK, 1.0)
	draw_rect(Rect2(cx - 4, 68, 8, 26), Color("#1e1410"))
	var sw := sin(t * PI) * 0.35
	var bob := Vector2(cx, 70) + Vector2(sin(sw), cos(sw)) * 18.0
	draw_line(Vector2(cx, 70), bob, Color("#c8a040"), 1.0)
	draw_circle(bob, 2.5, Color("#e0b848"))
	# potted fern
	draw_rect(Rect2(56, 92, 10, 10), Color("#a85a3a"))
	for k in 5:
		var a := -PI * 0.9 + k * PI * 0.2
		draw_line(Vector2(61, 92), Vector2(61, 92) + Vector2(cos(a), sin(a)) * 12.0, Color("#3a8a3e"), 2.0)
	# parquet floor
	_floor([["#9a6a3e", 6], ["#94643a", 8], ["#8c5e36", 10], ["#865832", 12], ["#7e522e", 14], ["#764c2a", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y1 - 1, W + 16, 1), Color("#5a3a20"))
		var s0 := 0.45 + 0.55 * (y0 - 100.0) / 80.0
		var s1 := 0.45 + 0.55 * (y1 - 100.0) / 80.0
		for i in range(-16, 16):
			var a := 128.0 + i * 12.0 + (6.0 if r % 2 == 1 else 0.0)
			draw_line(Vector2(128 + (a - 128) * s0, y0), Vector2(128 + (a - 128) * s1, y1), Color("#5a3a20"), 1.0)
	# oriental rug
	_poly([Vector2(70, 112), Vector2(186, 112), Vector2(212, 170), Vector2(44, 170)], Color("#8a2a2a"))
	_poly([Vector2(76, 116), Vector2(180, 116), Vector2(202, 166), Vector2(54, 166)], Color("#2a3a6a"))
	_poly([Vector2(82, 120), Vector2(174, 120), Vector2(192, 162), Vector2(64, 162)], Color("#9a3030"))
	_poly([Vector2(128, 126), Vector2(150, 140), Vector2(128, 156), Vector2(106, 140)], Color("#d0a040"))
	_poly([Vector2(128, 132), Vector2(140, 140), Vector2(128, 150), Vector2(116, 140)], Color("#2a3a6a"))
	for x in range(46, 212, 4):
		draw_rect(Rect2(x, 170, 1, 2), Color("#e8dcc0"))
	# chandelier glow
	var fl := sin(t * 18.0) * 0.5
	draw_circle(Vector2(128, 10), 28.0 + fl, Color(1, 0.85, 0.5, 0.08))
	draw_line(Vector2(128, -8), Vector2(128, 6), Color("#5a4a30"), 1.0)
	_ellipse(Vector2(128, 8), 16.0, 3.0, Color("#c8a040"))
	for k in 5:
		var kx := 116.0 + k * 6.0
		draw_rect(Rect2(kx, 2, 1, 4), Color("#f0ead8"))
		draw_circle(Vector2(kx + 0.5, 1 - fl), 1.3, Color("#ffd060"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.15))


# ---- shared bits for the later stages

func _stars(n: int, ymax: float) -> void:
	for i in n:
		var sx := float((i * 73) % W)
		var sy := float((i * 41) % int(ymax))
		var tw := 0.5 + 0.5 * sin(t * (1.5 + (i % 5) * 0.4) + i)
		draw_rect(Rect2(sx, sy, 1, 1), Color(1, 1, 0.9, 0.3 + tw * 0.7))


func _torch(x: float, y: float) -> void:
	var fl := sin(t * 23.0 + x) * 0.6 + sin(t * 37.0) * 0.4
	draw_circle(Vector2(x, y), 14.0 + fl, Color(1, 0.6, 0.2, 0.12))
	draw_rect(Rect2(x - 2, y + 4, 4, 6), Color("#3a2a20"))
	draw_rect(Rect2(x - 3, y + 3, 6, 2), Color("#6a5a50"))
	draw_circle(Vector2(x, y - fl * 0.5), 3.0 + fl * 0.5, Color("#f08030"))
	draw_circle(Vector2(x, y + 1), 1.8, Color("#ffe080"))


func _lantern(x: float, top: float, ln: float) -> void:
	var sw := sin(t * 1.3 + x) * 2.0
	var p := Vector2(x + sw, top + ln)
	draw_line(Vector2(x, top), p, Color("#3a2a20"), 1.0)
	var fl := sin(t * 19.0 + x) * 0.5
	draw_circle(p + Vector2(0, 5), 13.0 + fl, Color(1, 0.75, 0.35, 0.10))
	draw_rect(Rect2(p.x - 3, p.y, 6, 2), Color("#2a2a30"))
	draw_rect(Rect2(p.x - 3, p.y + 2, 6, 7), Color("#ffd070"))
	draw_rect(Rect2(p.x - 3, p.y + 2, 1, 7), Color("#2a2a30"))
	draw_rect(Rect2(p.x + 2, p.y + 2, 1, 7), Color("#2a2a30"))
	draw_rect(Rect2(p.x - 3, p.y + 9, 6, 1), Color("#2a2a30"))


## A broad-crowned tree: trunk, a few limbs, and a cloud of leaf circles.
func _leafytree(x: float, base: float, h: float, trunk: Color, leaves: Array) -> void:
	_poly([Vector2(x - 4, base), Vector2(x - 2, base - h * 0.55), Vector2(x + 2, base - h * 0.55), Vector2(x + 4, base)], trunk)
	draw_line(Vector2(x, base - h * 0.45), Vector2(x - h * 0.22, base - h * 0.7), trunk, 2.0)
	draw_line(Vector2(x, base - h * 0.5), Vector2(x + h * 0.25, base - h * 0.72), trunk, 2.0)
	for k in 14:
		var a := float(k) * 2.4
		var rr := h * 0.28 * (0.3 + 0.7 * float((k * 7) % 10) / 10.0)
		var c := Vector2(x + cos(a) * rr, base - h * 0.72 + sin(a) * rr * 0.6)
		draw_circle(c, h * 0.14, leaves[k % leaves.size()])


func _falling(n: int, cols: Array, ymax: float) -> void:
	for i in n:
		var ly := fmod(i * 41.0 + t * (12.0 + (i % 3) * 4.0), ymax)
		var lx := fmod(i * 67.0 + sin(t * 1.7 + i) * 10.0 + t * 6.0, W + 16.0) - 8.0
		var flip := sin(t * 5.0 + i) > 0.0
		draw_rect(Rect2(roundf(lx), roundf(ly), 2 if flip else 1, 1 if flip else 2), cols[i % cols.size()])


# ---- graveyard at night: full moon, chapel, iron fence, tombstones, wisps

func _bg_graveyard() -> void:
	_sky(["#0c0a1e", "#120e28", "#181430", "#1e1838", "#241c40", "#2a2046", "#30264c", "#382c52"])
	_stars(40, 70.0)
	draw_circle(Vector2(200, 30), 24.0, Color(0.9, 0.9, 1.0, 0.08))
	draw_circle(Vector2(200, 30), 13.0, Color("#f0eedc"))
	draw_circle(Vector2(196, 27), 3.0, Color("#d8d4c0"))
	draw_circle(Vector2(205, 34), 2.0, Color("#d8d4c0"))
	_poly([Vector2(-8, 100), Vector2(-8, 80), Vector2(40, 72), Vector2(90, 78), Vector2(140, 70), Vector2(190, 80), Vector2(264, 74), Vector2(264, 100)], Color("#1a1a2c"))
	# chapel on the hill
	draw_rect(Rect2(40, 54, 26, 22), Color("#14121e"))
	_poly([Vector2(37, 55), Vector2(53, 42), Vector2(69, 55)], Color("#14121e"))
	draw_rect(Rect2(50, 32, 6, 12), Color("#14121e"))
	_poly([Vector2(49, 33), Vector2(53, 22), Vector2(57, 33)], Color("#14121e"))
	draw_rect(Rect2(51, 62, 4, 6), Color("#e8c060"))
	draw_circle(Vector2(53, 65), 6.0, Color(1, 0.8, 0.3, 0.12))
	_deadtree(150.0, 98.0, 54.0, Color("#14121e"), 3.0)
	_deadtree(238.0, 98.0, 40.0, Color("#14121e"), 3.0)
	# wrought-iron fence
	for x in range(-8, W + 8, 6):
		draw_line(Vector2(x, 86), Vector2(x, 101), Color("#0e0c16"), 1.0)
		_poly([Vector2(x - 1, 86), Vector2(x, 83), Vector2(x + 1, 86)], Color("#0e0c16"))
	draw_rect(Rect2(-8, 89, W + 16, 1), Color("#0e0c16"))
	draw_rect(Rect2(-8, 98, W + 16, 1), Color("#0e0c16"))
	_floor([["#2a3a34", 6], ["#26342e", 8], ["#22302a", 10], ["#1e2a26", 12], ["#1a2622", 14], ["#16221e", 30]])
	for i in 30:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#0e1a14"), 1.0)
	# tombstones
	for g in [[18.0, 108.0, 0], [44.0, 106.0, 1], [112.0, 105.0, 0], [140.0, 107.0, 2], [212.0, 106.0, 1], [242.0, 108.0, 0], [24.0, 166.0, 2], [232.0, 168.0, 0]]:
		var gx: float = g[0]
		var gb: float = g[1]
		var kind: int = g[2]
		_ellipse(Vector2(gx, gb + 1), 8.0, 2.0, Color("#2a2420"))
		if kind == 1:
			draw_rect(Rect2(gx - 1, gb - 15, 3, 15), Color("#6a6a7a"))
			draw_rect(Rect2(gx - 5, gb - 12, 11, 3), Color("#6a6a7a"))
			draw_rect(Rect2(gx + 1, gb - 15, 1, 15), Color("#4a4a5a"))
		else:
			var hgt := 11.0 if kind == 0 else 7.0
			draw_rect(Rect2(gx - 5, gb - hgt, 10, hgt), Color("#6a6a7a"))
			draw_circle(Vector2(gx, gb - hgt), 5.0, Color("#6a6a7a"))
			draw_rect(Rect2(gx + 3, gb - hgt, 2, hgt), Color("#4a4a5a"))
			draw_rect(Rect2(gx - 2, gb - hgt - 1, 4, 1), Color("#4a4a5a"))
			draw_rect(Rect2(gx - 1, gb - hgt - 3, 2, 5), Color("#4a4a5a"))
	# low fog
	for i in 7:
		var fxp := fmod(i * 47.0 + t * (4.0 + i), W + 80.0) - 40.0
		_ellipse(Vector2(fxp, 104.0 + (i % 3) * 6.0), 32.0, 4.0, Color(0.7, 0.75, 0.9, 0.10))
	# will-o'-wisps
	for i in 4:
		var wx := 40.0 + i * 60.0 + sin(t * 0.6 + i * 2.0) * 16.0
		var wy := 96.0 + cos(t * 0.9 + i) * 8.0
		var a := 0.5 + 0.5 * sin(t * 2.0 + i)
		draw_circle(Vector2(wx, wy), 5.0, Color(0.5, 1.0, 0.9, 0.12 * a + 0.05))
		draw_circle(Vector2(wx, wy), 1.5, Color(0.7, 1.0, 0.95, 0.5 + 0.5 * a))
	_gulls(Color("#0a0810"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.1, 0.2, 0.2))


# ---- temple ruins: a stepped pyramid in the jungle, broken columns, vines

func _bg_ruins() -> void:
	_sky(["#3e78c0", "#4a84c6", "#5890cc", "#689cd2", "#7aaad8", "#8eb6dc", "#a2c2e0", "#b6cee2"])
	_clouds(Color("#ffffff"), Color("#cfe0f4"))
	# stepped pyramid: five tiers stacked flush, a stair up the middle, a shrine on top
	for i in 5:
		var w := 110.0 - i * 20.0
		var ty := 76.0 - i * 8.0
		draw_rect(Rect2(128 - w * 0.5, ty, w, 8), Color("#7a9494"))
		draw_rect(Rect2(128 + w * 0.5 - 8, ty, 8, 8), Color("#62807e"))
		draw_rect(Rect2(128 - w * 0.5, ty, w, 1), Color("#90a8a6"))
	draw_rect(Rect2(124, 44, 8, 40), Color("#86a0a0"))
	for k in 10:
		draw_rect(Rect2(124, 46 + k * 4, 8, 1), Color("#6a8484"))
	draw_rect(Rect2(120, 34, 16, 10), Color("#7a9494"))
	draw_rect(Rect2(118, 32, 20, 3), Color("#90a8a6"))
	draw_rect(Rect2(132, 34, 4, 10), Color("#62807e"))
	draw_rect(Rect2(125, 37, 6, 7), Color("#2e3c3c"))
	for i in 26:
		var x := -8.0 + i * 11.0
		draw_circle(Vector2(x, 80.0 + float((i * 5) % 6)), 10.0, Color("#3e7a52"))
		draw_circle(Vector2(x - 3, 77.0 + float((i * 5) % 6)), 5.0, Color("#4e8a5e"))
	draw_rect(Rect2(-8, 84, W + 16, 18), Color("#3e7a52"))
	# columns, some whole, some snapped
	for c in [[20.0, 0.0], [62.0, 52.0], [196.0, 36.0], [236.0, 0.0]]:
		_column(c[0], 102.0, c[1])
	# a slab of lintel resting on the tall ones
	draw_rect(Rect2(6, 14, 30, 7), Color("#c8bca0"))
	draw_rect(Rect2(6, 19, 30, 2), Color("#9a8e74"))
	draw_rect(Rect2(224, 14, 40, 7), Color("#c8bca0"))
	draw_rect(Rect2(224, 19, 40, 2), Color("#9a8e74"))
	# stone-slab floor with grass in the seams
	_floor([["#b8ac8c", 6], ["#b0a484", 8], ["#a89c7c", 10], ["#a09474", 12], ["#988c6c", 14], ["#908464", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y1 - 1, W + 16, 1), Color("#5a8a3a"))
		var s0 := 0.45 + 0.55 * (y0 - 100.0) / 80.0
		var s1 := 0.45 + 0.55 * (y1 - 100.0) / 80.0
		for i in range(-8, 9):
			var a := 128.0 + i * 28.0 + (14.0 if r % 2 == 1 else 0.0)
			draw_line(Vector2(128 + (a - 128) * s0, y0), Vector2(128 + (a - 128) * s1, y1), Color("#6a7a4a"), 1.0)
	for ck in [[Vector2(40, 120), Vector2(46, 126), Vector2(44, 132)], [Vector2(210, 140), Vector2(218, 144), Vector2(224, 142)]]:
		draw_polyline(PackedVector2Array(ck), Color("#6a5e48"), 1.0)
	# a toppled drum of column and rubble
	_ellipse(Vector2(150, 112), 4.0, 6.0, Color("#a89c80"))
	draw_rect(Rect2(126, 106, 24, 12), Color("#c8bca0"))
	draw_rect(Rect2(126, 115, 24, 3), Color("#9a8e74"))
	_ellipse(Vector2(126, 112), 4.0, 6.0, Color("#d8ccb0"))
	for r in [[90.0, 108.0], [166.0, 110.0], [30.0, 150.0], [220.0, 162.0]]:
		draw_rect(Rect2(r[0], r[1], 4, 3), Color("#a89c80"))
		draw_rect(Rect2(r[0], r[1], 4, 1), Color("#d8ccb0"))
	_falling(4, [Color("#6aa84a")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.35, 0.2, 0.15))


## A fluted stone column; broken > 0 snaps it off that far below the top.
func _column(x: float, base: float, broken: float) -> void:
	var top := 20.0 + broken
	draw_rect(Rect2(x - 7, top, 14, base - top), Color("#c8bca0"))
	draw_rect(Rect2(x - 5, top, 2, base - top), Color("#e0d6bc"))
	draw_rect(Rect2(x + 3, top, 4, base - top), Color("#9a8e74"))
	draw_rect(Rect2(x - 1, top, 1, base - top), Color("#a89c80"))
	draw_rect(Rect2(x - 9, base - 5, 18, 5), Color("#b0a488"))
	if broken > 0.0:
		_poly([Vector2(x - 7, top), Vector2(x - 3, top - 5), Vector2(x, top - 2), Vector2(x + 4, top - 7), Vector2(x + 7, top - 1), Vector2(x + 7, top + 1), Vector2(x - 7, top + 1)], Color("#c8bca0"))
	else:
		draw_rect(Rect2(x - 9, top - 4, 18, 4), Color("#b0a488"))
	# hanging vines, drawn pixel by pixel (snapped) so they sway without gaps
	for k in 3:
		var vx := x - 6.0 + k * 5.0
		var ln := 14 + (k * 11 + int(x)) % 20
		var sw := sin(t * 1.1 + k + x) * 1.5
		for j in ln:
			var px := roundf(vx + sw * float(j * j) / float(ln * ln))
			draw_rect(Rect2(px, top - 2 + j, 1, 1), Color("#3a7a3a"))
			if j % 5 == 4:
				draw_rect(Rect2(px + (1.0 if (j / 5) % 2 == 0 else -2.0), top - 2 + j, 2, 1), Color("#5aa04a"))


# ---- sky isles: standing on a floating island above a sea of clouds

func _bg_skyisle() -> void:
	_sky(["#2458b8", "#2c64c0", "#3872c8", "#4680d0", "#568ed6", "#689cdc", "#7caae2", "#92b8e8"])
	for i in 3:
		var cx := fmod(i * 97.0 + t * (2.0 + i), W + 80.0) - 40.0
		for j in 3:
			draw_circle(Vector2(cx + j * 8.0, 16.0 + i * 10.0), 6.0 - absf(j - 1) * 1.5, Color("#f4f8ff"))
	# distant floating isles with waterfalls
	for il in [[40.0, 44.0, 20.0], [200.0, 32.0, 28.0], [128.0, 60.0, 12.0]]:
		var ix: float = il[0]
		var iy: float = il[1] + sin(t * 0.8 + il[0]) * 2.0
		var iw: float = il[2]
		_poly([Vector2(ix - iw, iy), Vector2(ix + iw, iy), Vector2(ix + iw * 0.4, iy + iw * 0.6), Vector2(ix, iy + iw * 1.1), Vector2(ix - iw * 0.5, iy + iw * 0.5)], Color("#7a7090"))
		_poly([Vector2(ix, iy), Vector2(ix + iw, iy), Vector2(ix + iw * 0.4, iy + iw * 0.6), Vector2(ix, iy + iw * 1.1)], Color("#62587a"))
		_ellipse(Vector2(ix, iy), iw + 1.0, 3.0, Color("#5aa060"))
		draw_circle(Vector2(ix - iw * 0.4, iy - 3), iw * 0.2, Color("#3e8048"))
		var fx_ := ix + iw * 0.6
		for k in 4:
			var wy := fmod(k * 6.0 + t * 20.0, 30.0)
			draw_rect(Rect2(fx_, iy + 1 + wy, 1, 3), Color(0.85, 0.95, 1.0, 1.0 - wy / 30.0))
	# sea of clouds below
	for i in 26:
		var cx := fmod(i * 23.0 + t * 3.0, W + 40.0) - 20.0
		draw_circle(Vector2(cx, 92.0 + float((i * 7) % 6)), 10.0 + float(i % 3) * 2.0, Color("#e8eef8") if i % 2 == 0 else Color("#f8faff"))
	draw_rect(Rect2(-8, 96, W + 16, 6), Color("#f0f4fc"))
	# our island: grass top with a rocky rim at the back
	_floor([["#6cbc54", 6], ["#62b04e", 8], ["#58a448", 10], ["#4e9842", 12], ["#468c3c", 14], ["#3e8036", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#8a7a6a"))
	for i in 34:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e7026"), 1.0)
	for f in [[30, 120], [210, 116], [60, 160], [200, 166], [130, 108]]:
		draw_rect(Rect2(f[0], f[1], 2, 2), Color("#f0f0ff"))
		draw_rect(Rect2(f[0] + 4, f[1] + 2, 2, 2), Color("#f0c0e0"))
	# a weathered waystone
	draw_rect(Rect2(16, 86, 8, 18), Color("#8a8aa0"))
	draw_rect(Rect2(16, 86, 2, 18), Color("#a8a8c0"))
	var gl := 0.5 + 0.5 * sin(t * 2.0)
	draw_rect(Rect2(19, 92, 2, 6), Color(0.5, 0.9, 1.0, 0.5 + gl * 0.5))
	draw_circle(Vector2(20, 95), 6.0, Color(0.5, 0.9, 1.0, 0.1 * gl))
	# wind streaks
	for i in 6:
		var wx := fmod(i * 53.0 + t * 90.0, W + 60.0) - 30.0
		var wy := 20.0 + float((i * 29) % 70)
		draw_line(Vector2(wx, wy), Vector2(wx + 14, wy), Color(1, 1, 1, 0.35), 1.0)
	_gulls(Color("#f4f4f4"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.4, 0.2, 0.15))


# ---- frozen lake under the aurora

func _bg_frozenlake() -> void:
	_sky(["#081420", "#0c1c2c", "#102434", "#142c3c", "#183444", "#1c3c4a", "#204450", "#244c56"])
	_stars(50, 60.0)
	# aurora ribbons
	for rb in 2:
		var base := 14.0 + rb * 16.0
		for x in range(-8, W + 8, 3):
			var y := base + sin(x * 0.03 + t * 0.5 + rb * 2.0) * 8.0 + sin(x * 0.011 - t * 0.3) * 4.0
			var a := 0.5 + 0.5 * sin(x * 0.05 + t * 1.2 + rb)
			var c := Color(0.3, 1.0, 0.6) if rb == 0 else Color(0.5, 0.6, 1.0)
			draw_rect(Rect2(x, y, 3, 22), Color(c.r, c.g, c.b, 0.08 + a * 0.10))
			draw_rect(Rect2(x, y, 3, 2), Color(c.r, c.g, c.b, 0.2 + a * 0.2))
	for p in [[30, 52, 54, 96], [110, 40, 60, 96], [200, 48, 56, 96]]:
		_peak(p[0], p[1], p[2], p[3], Color("#2a3a50"), Color("#1e2c40"), Color("#c8d8e8"))
	for i in 22:
		var px := -6.0 + i * 12.5 + float((i * 7) % 5)
		_pine(px, 100.0, 12.0 + float((i * 5) % 7), Color("#122432"), Color("#a8c0d4"))
	draw_rect(Rect2(-8, 98, W + 16, 5), Color("#d8e4f0"))
	# the ice
	_floor([["#9cc0d8", 6], ["#90b6d2", 8], ["#84aacc", 10], ["#7aa0c6", 12], ["#7096be", 14], ["#668cb6", 30]])
	draw_rect(Rect2(-8, 103, W + 16, 1), Color("#e8f0f8"))
	for x in range(-8, W + 8, 3):
		var a := 0.5 + 0.5 * sin(x * 0.05 + t * 1.2)
		draw_rect(Rect2(x, 106.0 + sin(x * 0.03 + t * 0.5) * 3.0, 3, 10), Color(0.4, 1.0, 0.7, 0.05 + a * 0.06))
	for ck in [[Vector2(20, 130), Vector2(34, 126), Vector2(40, 134), Vector2(58, 131)], [Vector2(190, 114), Vector2(204, 120), Vector2(222, 116)],
			[Vector2(100, 160), Vector2(116, 156), Vector2(124, 164), Vector2(146, 160)], [Vector2(34, 126), Vector2(30, 118)]]:
		draw_polyline(PackedVector2Array(ck), Color(0.9, 0.97, 1.0, 0.6), 1.0)
	for i in 8:
		var sx := float((i * 67) % W)
		var sy := 110.0 + float((i * 29) % 56)
		draw_line(Vector2(sx, sy), Vector2(sx + 10, sy), Color(1, 1, 1, 0.25), 1.0)
	for dr in [[10.0, 166.0, 24.0], [244.0, 160.0, 22.0], [130.0, 106.0, 14.0]]:
		_ellipse(Vector2(dr[0], dr[1]), dr[2], 4.0, Color("#e8f0fa"))
	for i in 10:
		var tw := sin(t * 3.0 + i * 1.7)
		if tw > 0.7:
			var sx := float((i * 83) % W)
			var sy := 108.0 + float((i * 37) % 56)
			draw_rect(Rect2(sx - 1, sy, 3, 1), Color.WHITE)
			draw_rect(Rect2(sx, sy - 1, 1, 3), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.3, 0.45, 0.2))


# ---- bamboo grove: swaying stalks in layers, mist, a stone lantern

func _bg_bamboo() -> void:
	_sky(["#b0cca0", "#b6d0a6", "#bcd4ac", "#c2d8b2", "#c8dcb8", "#cee0be", "#d4e4c4", "#dae8ca"])
	for i in 18:
		_bamboo(float(i * 15 + (i * 7) % 6) - 4.0, 102.0, -8.0, 2.0, Color("#98b890"), i * 0.7)
	for i in 6:
		_ellipse(Vector2(fmod(i * 53.0 + t * 3.0, W + 60.0) - 30.0, 70.0 + (i % 3) * 8.0), 34.0, 5.0, Color(1, 1, 1, 0.15))
	for i in 12:
		_bamboo(float(i * 23 + (i * 11) % 9) - 6.0, 102.0, -8.0, 3.0, Color("#6aa060"), i * 1.3)
	_floor([["#8a9a5c", 6], ["#7e9054", 8], ["#74864c", 10], ["#6a7c46", 12], ["#607240", 14], ["#56683a", 30]])
	for i in 36:
		var lx := float((i * 53) % W)
		var ly := 106.0 + float((i * 31) % 58)
		draw_line(Vector2(lx, ly), Vector2(lx + 3, ly - 1), Color("#a8a060"), 1.0)
	# stone lantern
	var lx0 := 214.0
	draw_rect(Rect2(lx0 - 6, 98, 12, 4), Color("#8a8a84"))
	draw_rect(Rect2(lx0 - 2, 84, 4, 14), Color("#8a8a84"))
	draw_rect(Rect2(lx0 - 6, 80, 12, 4), Color("#9a9a94"))
	draw_rect(Rect2(lx0 - 5, 72, 10, 8), Color("#7a7a74"))
	var gl := 0.8 + sin(t * 9.0) * 0.1
	draw_rect(Rect2(lx0 - 3, 74, 6, 5), Color(1.0, 0.85, 0.5, gl))
	draw_circle(Vector2(lx0, 76), 10.0, Color(1, 0.85, 0.5, 0.12))
	_poly([Vector2(lx0 - 10, 72), Vector2(lx0, 64), Vector2(lx0 + 10, 72)], Color("#9a9a94"))
	# near stalks framing the scene
	for nb in [[6.0, 5.0], [20.0, 4.0], [240.0, 5.0], [252.0, 4.0]]:
		_bamboo(nb[0], 130.0, -8.0, nb[1], Color("#3e7a3a"), nb[0])
	_falling(10, [Color("#9ab060"), Color("#c8c070")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.3, 0.1, 0.15))


func _bamboo(x: float, base: float, top: float, w: float, col: Color, phase: float) -> void:
	var y := base
	var k := 0
	while y > top:
		var f := (base - y) / (base - top)
		var off := sin(t * 0.8 + phase) * f * f * 4.0
		draw_rect(Rect2(roundf(x + off), y - 2, w, 2), col)
		if k % 7 == 6:
			draw_rect(Rect2(roundf(x + off) - 1, y - 2, w + 2, 1), col.lightened(0.25))
			if k % 14 == 13:
				var d := 1.0 if (k / 14) % 2 == 0 else -1.0
				draw_line(Vector2(x + off + w * 0.5, y - 2), Vector2(x + off + w * 0.5 + d * 7, y + 1), col.darkened(0.1), 1.0)
				draw_line(Vector2(x + off + w * 0.5, y - 2), Vector2(x + off + w * 0.5 + d * 6, y - 4), col.darkened(0.1), 1.0)
		y -= 2.0
		k += 1


# ---- cherry blossom grove: pink trees, a shrine gate, drifting petals

func _bg_sakura() -> void:
	_sky(["#5a8ad0", "#6a96d6", "#7ca2da", "#90b0de", "#a6bee0", "#bccae0", "#d2d4e0", "#e6dce2"])
	_clouds(Color("#ffffff"), Color("#e0d8e8"))
	_peak(128.0, 30.0, 70.0, 96.0, Color("#8a9ac8"), Color("#7a88b8"), Color("#f4f6ff"))
	# distant gate
	var gx := 128.0
	draw_rect(Rect2(gx - 14, 74, 3, 26), Color("#c03028"))
	draw_rect(Rect2(gx + 11, 74, 3, 26), Color("#c03028"))
	draw_rect(Rect2(gx - 18, 72, 36, 3), Color("#2a1a1a"))
	draw_rect(Rect2(gx - 16, 75, 32, 2), Color("#c03028"))
	draw_rect(Rect2(gx - 14, 80, 28, 2), Color("#c03028"))
	var pinks := [Color("#f4b8cc"), Color("#f8cad8"), Color("#e89ab4"), Color("#fcdce6")]
	for tr in [[66.0, 100.0, 50.0], [190.0, 100.0, 54.0]]:
		_leafytree(tr[0], tr[1], tr[2], Color("#4a3030"), pinks)
	_floor([["#8ac070", 6], ["#80b668", 8], ["#76aa60", 10], ["#6c9e58", 12], ["#629250", 14], ["#588648", 30]])
	for i in 50:
		var px := float((i * 53) % W)
		var py := 104.0 + float((i * 31) % 62)
		draw_rect(Rect2(px, py, 2, 1), pinks[i % 4])
	for tr in [[8.0, 118.0, 96.0], [250.0, 120.0, 90.0]]:
		_leafytree(tr[0], tr[1], tr[2], Color("#3a2424"), pinks)
	_falling(28, pinks, 170.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.3, 0.3, 0.12))


# ---- autumn woods: red and gold trees, a split-rail fence, leaf litter

func _bg_autumn() -> void:
	_sky(["#5a84c8", "#6890cc", "#789cd0", "#8aa8d2", "#9eb2d0", "#b2bccc", "#c6c4c4", "#d8c8b8"])
	_clouds(Color("#fff4e8"), Color("#e0ccc0"))
	var far := [Color("#c87a40"), Color("#b05a30"), Color("#d8a048"), Color("#9a5a3a")]
	for i in 24:
		var x := -8.0 + i * 12.0
		draw_circle(Vector2(x, 80.0 + float((i * 3) % 5)), 10.0, far[i % 4].darkened(0.15))
	draw_rect(Rect2(-8, 82, W + 16, 20), Color("#8a5a38"))
	var warm := [Color("#e07030"), Color("#c84a28"), Color("#f0b040"), Color("#d89030"), Color("#a83a28")]
	for tr in [[60.0, 100.0, 50.0], [150.0, 100.0, 44.0], [206.0, 100.0, 52.0]]:
		_leafytree(tr[0], tr[1], tr[2], Color("#4a3020"), warm)
	# split-rail fence
	for x in range(-4, W + 8, 30):
		draw_rect(Rect2(x, 88, 3, 14), Color("#6a4a30"))
	draw_rect(Rect2(-8, 91, W + 16, 2), Color("#8a6440"))
	draw_rect(Rect2(-8, 97, W + 16, 2), Color("#8a6440"))
	_floor([["#b88a48", 6], ["#ac7e40", 8], ["#a0723a", 10], ["#946834", 12], ["#885e2e", 14], ["#7c5428", 30]])
	for i in 70:
		var lx := float((i * 53) % W)
		var ly := 102.0 + float((i * 31) % 64)
		draw_rect(Rect2(lx, ly, 2, 1), warm[i % warm.size()])
	for pk in [[34.0, 112.0], [222.0, 118.0]]:
		_ellipse(Vector2(pk[0], pk[1]), 5.0, 4.0, Color("#e07a20"))
		draw_line(Vector2(pk[0], pk[1] - 4), Vector2(pk[0], pk[1] + 4), Color("#b85a10"), 1.0)
		draw_rect(Rect2(pk[0], pk[1] - 6, 1, 2), Color("#4a6a2a"))
	for tr in [[4.0, 120.0, 92.0], [252.0, 122.0, 88.0]]:
		_leafytree(tr[0], tr[1], tr[2], Color("#3a2418"), warm)
	_falling(20, warm, 170.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.35, 0.2, 0.1, 0.15))


# ---- dungeon: barred cells, chains, torches, straw and puddles

func _bg_dungeon() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#36323e"))
	for row in 11:
		var yy := -2 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#221e2a"))
		for x in range(-8 + (row % 2) * 9, W + 8, 18):
			draw_rect(Rect2(x, yy, 1, 10), Color("#221e2a"))
			if (x + row * 7) % 5 == 0:
				draw_rect(Rect2(x + 2, yy + 1, 14, 1), Color("#423e4c"))
	for m in [[20, 60], [150, 40], [230, 74], [100, 86]]:
		draw_rect(Rect2(m[0], m[1], 6, 2), Color("#3a5a3a"))
		draw_rect(Rect2(m[0] + 1, m[1] + 2, 1, 4), Color("#3a5a3a"))
	# cells
	for cx in [40.0, 216.0]:
		draw_rect(Rect2(cx - 22, 40, 44, 62), Color("#4a4654"))
		draw_rect(Rect2(cx - 18, 44, 36, 58), Color("#0e0a12"))
		draw_circle(Vector2(cx, 44), 18.0, Color("#0e0a12"))
		for b in 8:
			var bx: float = cx - 16 + b * 4.6
			draw_rect(Rect2(bx, 30, 2, 72), Color("#5a5a66"))
			draw_rect(Rect2(bx, 30, 1, 72), Color("#8a8a96"))
		draw_rect(Rect2(cx - 18, 56, 36, 2), Color("#5a5a66"))
		draw_rect(Rect2(cx - 18, 26, 36, 4), Color("#36323e"))
		draw_arc(Vector2(cx, 44), 20.0, PI, TAU, 16, Color("#4a4654"), 4.0)
	# a skull in the left cell
	draw_rect(Rect2(36, 94, 7, 5), Color("#d8d0b8"))
	draw_rect(Rect2(37, 96, 2, 2), Color("#0e0a12"))
	draw_rect(Rect2(40, 96, 2, 2), Color("#0e0a12"))
	draw_rect(Rect2(44, 99, 8, 2), Color("#d8d0b8"))
	# shackles on the wall
	for cx in [110.0, 146.0]:
		var sw := sin(t * 1.2 + cx) * 1.5
		for k in 8:
			var py := 40.0 + k * 3.0
			draw_rect(Rect2(cx + sw * k / 8.0 - (1 if k % 2 == 0 else 0), py, 2 if k % 2 == 0 else 1, 3), Color("#6a6a74"))
		draw_arc(Vector2(cx + sw, 66), 3.0, 0.0, TAU, 8, Color("#7a7a84"), 1.0)
	_torch(84.0, 50.0)
	_torch(172.0, 50.0)
	_floor([["#4a4450", 6], ["#443e4a", 8], ["#3e3844", 10], ["#38323e", 12], ["#322c38", 14], ["#2c2632", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#221e2a"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 30.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#221e2a"), 1.0)
	for st in [[20.0, 110.0], [226.0, 114.0], [120.0, 164.0]]:
		for k in 8:
			draw_line(Vector2(st[0] + k * 2, st[1] + (k % 3)), Vector2(st[0] + k * 2 + 4, st[1] - 1 + (k % 2)), Color("#b8a050"), 1.0)
	_ellipse(Vector2(140, 124), 14.0, 3.0, Color("#1e1a26"))
	draw_rect(Rect2(136, 123, 6, 1), Color(1, 0.6, 0.3, 0.4 + sin(t * 20.0) * 0.1))
	# a rat scurrying along the wall
	var rx := fmod(t * 30.0, W + 80.0) - 40.0
	draw_rect(Rect2(rx, 100, 5, 2), Color("#5a5058"))
	draw_rect(Rect2(rx + 5, 99, 2, 2), Color("#5a5058"))
	draw_line(Vector2(rx, 101), Vector2(rx - 4, 100 + sin(t * 12.0)), Color("#7a6a70"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.15))


# ---- library: towering bookshelves, a rolling ladder, globe, dust in the light

func _bg_library() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3a2418"))
	var spines := [Color("#8a2a2a"), Color("#2a4a7a"), Color("#3a6a3a"), Color("#8a6a2a"), Color("#5a2a5a"), Color("#a87a4a"), Color("#2a5a5a"), Color("#6a3a2a")]
	var shelf_y := [4.0, 18.0, 32.0, 58.0, 72.0, 86.0]
	for r in shelf_y.size():
		var by: float = shelf_y[r] + 12.0
		var x := -8.0
		var k := r * 13
		while x < W + 8:
			if x > 108.0 and x < 148.0:
				x = 148.0
				continue
			var bw := 2 + (k * 7) % 3
			var bh := 8 + (k * 5) % 4
			var c: Color = spines[(k * 3) % spines.size()]
			draw_rect(Rect2(x, by - bh, bw, bh), c)
			draw_rect(Rect2(x, by - bh + 2, bw, 1), Color("#d8b060") if k % 4 == 0 else c.lightened(0.2))
			x += bw + (2 if (k * 11) % 9 == 0 else 0)
			k += 1
		draw_rect(Rect2(-8, by, W + 16, 2), Color("#6a4428"))
		draw_rect(Rect2(-8, by + 2, W + 16, 1), Color("#2a1a10"))
	# upper gallery railing
	draw_rect(Rect2(-8, 46, W + 16, 3), Color("#7a5030"))
	for x in range(-6, W + 8, 5):
		draw_rect(Rect2(x, 49, 1, 7), Color("#5a3a20"))
	draw_rect(Rect2(-8, 55, W + 16, 2), Color("#5a3a20"))
	# tall window between the shelves
	draw_rect(Rect2(110, 2, 36, 98), Color("#5a3a20"))
	draw_rect(Rect2(114, 10, 28, 86), Color("#1e2a50"))
	draw_circle(Vector2(128, 10), 14.0, Color("#1e2a50"))
	draw_circle(Vector2(134, 20), 5.0, Color("#e8e8d0"))
	draw_rect(Rect2(127, 0, 2, 96), Color("#5a3a20"))
	draw_rect(Rect2(114, 48, 28, 2), Color("#5a3a20"))
	_poly([Vector2(114, 60), Vector2(142, 60), Vector2(168, 150), Vector2(96, 150)], Color(0.7, 0.75, 1.0, 0.07))
	for i in 14:
		var mx := 110.0 + fmod(i * 17.0 + sin(t * 0.4 + i) * 6.0, 50.0) + i * 1.5
		var my := 60.0 + fmod(i * 23.0 + t * 3.0, 80.0)
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(1, 1, 0.9, 0.35))
	# rolling ladder
	draw_line(Vector2(56, 2), Vector2(70, 100), Color("#8a6040"), 2.0)
	draw_line(Vector2(66, 2), Vector2(80, 100), Color("#8a6040"), 2.0)
	for k in 12:
		var f := (k + 0.5) / 12.0
		draw_line(Vector2(56 + f * 14, 2 + f * 98), Vector2(66 + f * 14, 2 + f * 98), Color("#6a4428"), 1.0)
	_floor([["#7a5434", 6], ["#744e30", 8], ["#6e482c", 10], ["#684228", 12], ["#623c24", 14], ["#5c3620", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#4a2a18"))
	# globe and reading desk
	draw_rect(Rect2(26, 96, 8, 6), Color("#5a3a20"))
	draw_rect(Rect2(29, 88, 2, 8), Color("#5a3a20"))
	draw_circle(Vector2(30, 82), 7.0, Color("#3a6aa0"))
	var sp := fmod(t * 4.0, 14.0) - 7.0
	draw_rect(Rect2(30 + sp - 2, 78, 4, 5), Color("#5a9a4a"))
	draw_rect(Rect2(30 - sp * 0.6, 84, 3, 3), Color("#5a9a4a"))
	draw_arc(Vector2(30, 82), 8.0, -PI * 0.8, PI * 0.8, 12, Color("#c8a040"), 1.0)
	draw_rect(Rect2(196, 88, 30, 4), Color("#7a5030"))
	draw_rect(Rect2(198, 92, 3, 10), Color("#5a3a20"))
	draw_rect(Rect2(221, 92, 3, 10), Color("#5a3a20"))
	draw_rect(Rect2(202, 85, 10, 3), Color("#e8dcc0"))
	draw_rect(Rect2(206, 85, 1, 3), Color("#a89a80"))
	draw_rect(Rect2(218, 80, 2, 8), Color("#f0ead8"))
	draw_circle(Vector2(219, 78 - sin(t * 18.0) * 0.4), 1.5, Color("#ffd060"))
	draw_circle(Vector2(219, 80), 9.0, Color(1, 0.8, 0.4, 0.1))
	_poly([Vector2(70, 114), Vector2(186, 114), Vector2(206, 166), Vector2(50, 166)], Color("#2a4a3a"))
	_poly([Vector2(76, 118), Vector2(180, 118), Vector2(196, 162), Vector2(60, 162)], Color("#3a6a4a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.15))


# ---- tavern: the bar, bottles, barrels, a roaring hearth, lanterns

func _bg_tavern() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#6a4428"))
	for yy in range(-6, 100, 7):
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#4a2e18"))
	for x in [0.0, 96.0, 160.0, 256.0]:
		draw_rect(Rect2(x - 4, -8, 8, 112), Color("#4a2e18"))
		draw_rect(Rect2(x - 4, -8, 2, 112), Color("#7a5430"))
	draw_rect(Rect2(-8, 8, W + 16, 6), Color("#4a2e18"))
	# bottle shelves behind the bar
	var glass := [Color("#3a7a3a"), Color("#7a3a2a"), Color("#c8a040"), Color("#4a5a9a"), Color("#a8c8c0")]
	for sy in [40.0, 56.0]:
		draw_rect(Rect2(100, sy, 56, 2), Color("#3a2414"))
		for k in 9:
			var bx := 103.0 + k * 6.0
			var c: Color = glass[(k + int(sy)) % glass.size()]
			draw_rect(Rect2(bx, sy - 8, 4, 8), c)
			draw_rect(Rect2(bx + 1, sy - 11, 2, 3), c)
			draw_rect(Rect2(bx, sy - 7, 1, 5), Color(1, 1, 1, 0.3))
	# chalkboard
	draw_rect(Rect2(104, 16, 48, 14), Color("#5a3a20"))
	draw_rect(Rect2(106, 18, 44, 10), Color("#2a3a30"))
	_text(self, "ALE 2G", Vector2(116, 21), 1, Color("#e8e8d8"))
	# bar counter and stools
	draw_rect(Rect2(64, 74, 128, 28), Color("#5a3418"))
	draw_rect(Rect2(62, 72, 132, 4), Color("#8a5a30"))
	for x in range(68, 190, 16):
		draw_rect(Rect2(x, 80, 10, 18), Color("#4a2a14"))
	for mx in [84.0, 150.0]:
		draw_rect(Rect2(mx, 66, 5, 6), Color("#c8a060"))
		draw_rect(Rect2(mx, 65, 5, 2), Color("#f8f0e0"))
		draw_rect(Rect2(mx + 5, 67, 2, 3), Color("#c8a060"))
	for sx in [76.0, 112.0, 148.0, 184.0]:
		draw_rect(Rect2(sx - 5, 88, 10, 3), Color("#8a5a30"))
		draw_rect(Rect2(sx - 4, 91, 2, 11), Color("#5a3418"))
		draw_rect(Rect2(sx + 2, 91, 2, 11), Color("#5a3418"))
	# barrels stacked on the left
	for bb in [[18.0, 92.0], [40.0, 92.0], [29.0, 74.0]]:
		draw_circle(Vector2(bb[0], bb[1]), 10.0, Color("#8a5a30"))
		draw_arc(Vector2(bb[0], bb[1]), 10.0, 0.0, TAU, 16, Color("#3a3a40"), 1.0)
		draw_arc(Vector2(bb[0], bb[1]), 6.0, 0.0, TAU, 12, Color("#6a4224"), 1.0)
		draw_rect(Rect2(bb[0] - 1, bb[1] + 4, 2, 4), Color("#a8a8b0"))
	# hearth with a fire
	var hx := 222.0
	draw_rect(Rect2(hx - 22, 50, 44, 52), Color("#7a7070"))
	for k in 6:
		draw_rect(Rect2(hx - 22, 50 + k * 9, 44, 1), Color("#5a5050"))
	draw_rect(Rect2(hx - 24, 46, 48, 5), Color("#5a3418"))
	draw_rect(Rect2(hx - 14, 72, 28, 30), Color("#1a1010"))
	draw_circle(Vector2(hx, 72), 14.0, Color("#1a1010"))
	draw_circle(Vector2(hx, 92), 28.0 + sin(t * 13.0), Color(1, 0.55, 0.2, 0.10))
	for k in 6:
		var fh := 10.0 + sin(t * 14.0 + k * 1.9) * 4.0
		var fx2 := hx - 10 + k * 4.0
		_poly([Vector2(fx2 - 3, 100), Vector2(fx2 + sin(t * 9.0 + k) * 1.5, 100 - fh), Vector2(fx2 + 3, 100)], Color("#f06020"))
		_poly([Vector2(fx2 - 1.5, 100), Vector2(fx2, 100 - fh * 0.6), Vector2(fx2 + 1.5, 100)], Color("#ffd050"))
	draw_rect(Rect2(hx - 10, 99, 20, 3), Color("#4a2a14"))
	_lantern(48.0, 14.0, 10.0)
	_lantern(128.0, 14.0, 22.0)
	_floor([["#8a6038", 6], ["#825a34", 8], ["#7a5430", 10], ["#724e2c", 12], ["#6a4828", 14], ["#624224", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 18.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#4a2e18"), 1.0)
	for k in 5:
		draw_rect(Rect2(40 + k * 44, 112 + (k % 3) * 18, 4, 1), Color("#3a2010"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.15))


# ---- mine: timbered tunnel, rails, an ore cart, glinting veins

func _bg_mine() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3e3024"))
	for i in 30:
		var rx := float((i * 47) % (W + 20)) - 10.0
		var ry := float((i * 31) % 100)
		draw_circle(Vector2(rx, ry), 8.0 + float(i % 4) * 2.0, Color("#4a3a2c") if i % 2 == 0 else Color("#362a20"))
	# ore veins that glint
	for i in 16:
		var ox := float((i * 61) % W)
		var oy := 30.0 + float((i * 37) % 64)
		draw_rect(Rect2(ox, oy, 3, 2), Color("#c8a040") if i % 3 else Color("#60a0c0"))
		if sin(t * 2.5 + i * 1.9) > 0.85:
			draw_rect(Rect2(ox, oy - 1, 1, 4), Color.WHITE)
			draw_rect(Rect2(ox - 1, oy, 4, 1), Color.WHITE)
	# tunnel mouth into the dark
	draw_rect(Rect2(108, 52, 40, 50), Color("#0c0806"))
	draw_circle(Vector2(128, 52), 20.0, Color("#0c0806"))
	# timber frames
	for fx2 in [20.0, 128.0, 236.0]:
		var hw := 24.0 if fx2 == 128.0 else 14.0
		draw_rect(Rect2(fx2 - hw - 4, 24, 6, 78), Color("#7a5634"))
		draw_rect(Rect2(fx2 + hw - 2, 24, 6, 78), Color("#7a5634"))
		draw_rect(Rect2(fx2 - hw - 4, 24, 2, 78), Color("#9a7044"))
		draw_rect(Rect2(fx2 - hw - 8, 20, hw * 2 + 16, 6), Color("#8a6038"))
		draw_rect(Rect2(fx2 - hw - 8, 25, hw * 2 + 16, 1), Color("#4a3018"))
	_lantern(72.0, 26.0, 10.0)
	_lantern(184.0, 26.0, 10.0)
	_floor([["#5a4636", 6], ["#544030", 8], ["#4e3a2c", 10], ["#483428", 12], ["#422e24", 14], ["#3c2a20", 30]])
	# rails along the back of the floor, and a spur into the tunnel
	for x in range(-8, W + 8, 7):
		draw_rect(Rect2(x, 108, 4, 8), Color("#5a3e24"))
	draw_rect(Rect2(-8, 109, W + 16, 2), Color("#8a8a94"))
	draw_rect(Rect2(-8, 114, W + 16, 2), Color("#8a8a94"))
	draw_rect(Rect2(-8, 109, W + 16, 1), Color("#c0c0c8"))
	draw_line(Vector2(122, 102), Vector2(112, 109), Color("#8a8a94"), 1.0)
	draw_line(Vector2(134, 102), Vector2(144, 109), Color("#8a8a94"), 1.0)
	# ore cart
	var cx := 44.0
	_poly([Vector2(cx - 16, 92), Vector2(cx + 16, 92), Vector2(cx + 12, 106), Vector2(cx - 12, 106)], Color("#6a6a74"))
	draw_rect(Rect2(cx - 16, 92, 32, 2), Color("#9a9aa4"))
	for k in 5:
		draw_circle(Vector2(cx - 10 + k * 5, 91), 3.0, Color("#7a6a5a") if k % 2 else Color("#c8a040"))
	draw_circle(Vector2(cx - 8, 107), 3.0, Color("#2a2a30"))
	draw_circle(Vector2(cx + 8, 107), 3.0, Color("#2a2a30"))
	# pickaxe against the wall
	draw_line(Vector2(228, 102), Vector2(220, 82), Color("#8a6040"), 2.0)
	draw_line(Vector2(212, 84), Vector2(228, 80), Color("#9a9aa4"), 2.0)
	for p in [[30, 140], [200, 130], [120, 160], [80, 124], [180, 166]]:
		draw_rect(Rect2(p[0], p[1], 3, 2), Color("#6a5646"))
	for i in 10:
		var mx := float((i * 59) % W) + sin(t * 0.5 + i) * 6.0
		var my := 40.0 + fmod(i * 23.0 + t * 2.0, 80.0)
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(1, 0.9, 0.7, 0.25))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.05, 0.0, 0.2))


# ---- underwater: light shafts, kelp, coral, fish, rising bubbles

func _bg_underwater() -> void:
	_sky(["#2a8ac0", "#2680b8", "#2276ae", "#1e6ca4", "#1a629a", "#165890", "#124e86", "#0e467c"])
	for x in range(-8, W + 8, 4):
		draw_rect(Rect2(x, 1 + sin(x * 0.1 + t * 2.0) * 1.0, 4, 1), Color(0.8, 0.95, 1.0, 0.6))
	for i in 4:
		var lx := 20.0 + i * 64.0 + sin(t * 0.5 + i) * 6.0
		_poly([Vector2(lx, -8), Vector2(lx + 14, -8), Vector2(lx + 40, 140), Vector2(lx + 20, 140)], Color(0.8, 0.95, 1.0, 0.07))
	# distant rock and a sunken pillar
	_poly([Vector2(-8, 100), Vector2(-8, 70), Vector2(30, 62), Vector2(70, 76), Vector2(110, 82), Vector2(160, 72), Vector2(210, 58), Vector2(264, 70), Vector2(264, 100)], Color("#1a5070"))
	draw_rect(Rect2(180, 50, 12, 50), Color("#2a6080"))
	_poly([Vector2(180, 50), Vector2(184, 44), Vector2(188, 48), Vector2(192, 42), Vector2(192, 50)], Color("#2a6080"))
	# fish schools
	for sc in 2:
		var dir := 1.0 if sc == 0 else -1.0
		var sx := fmod(t * (14.0 + sc * 6.0) + sc * 120.0, W + 80.0) - 40.0
		if dir < 0.0:
			sx = W - sx
		for k in 6:
			var fx2 := sx + float(k % 3) * 9.0 * -dir
			var fy := 36.0 + sc * 26.0 + float(k / 3) * 6.0 + sin(t * 3.0 + k) * 1.5
			var c := Color("#f0a040") if sc == 0 else Color("#a0d0f0")
			_ellipse(Vector2(fx2, fy), 3.0, 1.5, c)
			_poly([Vector2(fx2 - dir * 3, fy), Vector2(fx2 - dir * 6, fy - 2), Vector2(fx2 - dir * 6, fy + 2)], c.darkened(0.2))
	_floor([["#d8c890", 6], ["#d0c088", 8], ["#c8b880", 10], ["#c0b078", 12], ["#b8a870", 14], ["#b0a068", 30]])
	# caustic shimmer on the sand
	for i in 16:
		var cx := float((i * 53) % W) + sin(t * 1.5 + i) * 4.0
		var cy := 106.0 + float((i * 31) % 58)
		draw_line(Vector2(cx, cy), Vector2(cx + 5, cy + sin(t * 2.0 + i)), Color(1, 1, 0.9, 0.35), 1.0)
	# coral and anemones along the back
	for cr in [[34.0, 104.0, Color("#e86a8a")], [96.0, 102.0, Color("#f0905a")], [164.0, 103.0, Color("#c070d0")], [228.0, 104.0, Color("#e86a8a")]]:
		var bx: float = cr[0]
		var by: float = cr[1]
		var cc: Color = cr[2]
		draw_line(Vector2(bx, by), Vector2(bx, by - 14), cc, 2.0)
		draw_line(Vector2(bx, by - 6), Vector2(bx - 6, by - 14), cc, 2.0)
		draw_line(Vector2(bx, by - 8), Vector2(bx + 5, by - 16), cc, 2.0)
		draw_line(Vector2(bx - 6, by - 14), Vector2(bx - 8, by - 18), cc, 1.0)
		_ellipse(Vector2(bx + 12, by - 2), 6.0, 4.0, cc.darkened(0.25))
		draw_arc(Vector2(bx + 12, by - 2), 3.0, PI, TAU, 8, cc.lightened(0.2), 1.0)
	# kelp swaying
	for i in 7:
		var kx := 8.0 + i * 40.0 + float((i * 13) % 11)
		var pts: Array = []
		for k in 12:
			var f := k / 11.0
			pts.append(Vector2(kx + sin(t * 1.2 + i + f * 3.0) * f * 6.0, 108.0 - f * (60.0 + float((i * 17) % 30))))
		draw_polyline(PackedVector2Array(pts), Color("#3a8a4a"), 2.0)
		for k in range(2, 12, 2):
			var q: Vector2 = pts[k]
			draw_rect(Rect2(q.x + (1 if k % 4 == 0 else -4), q.y, 3, 1), Color("#5aaa5a"))
	for sh in [[60.0, 140.0], [200.0, 158.0], [140.0, 118.0]]:
		draw_rect(Rect2(sh[0], sh[1], 3, 2), Color("#f4e8f0"))
	# bubbles
	for i in 14:
		var by := 170.0 - fmod(i * 37.0 + t * (16.0 + (i % 4) * 4.0), 175.0)
		var bx := float((i * 53) % W) + sin(t * 2.0 + i) * 3.0
		draw_arc(Vector2(bx, by), 1.0 + float(i % 3), 0.0, TAU, 8, Color(0.85, 0.95, 1.0, 0.7), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.2, 0.3, 0.15))


# ---- airship: a balloon overhead, propellers, flying above a sea of clouds

func _bg_airship() -> void:
	_sky(["#1a4ca8", "#2258b0", "#2c64b8", "#3870c0", "#467ec8", "#568cd0", "#689ad8", "#7ca8de"])
	# clouds racing past below and around
	for i in 22:
		var cx := fmod(i * 29.0 - t * (20.0 + (i % 3) * 8.0), W + 60.0)
		if cx < 0.0:
			cx += W + 60.0
		cx -= 30.0
		draw_circle(Vector2(cx, 74.0 + float((i * 7) % 14)), 9.0 + float(i % 3) * 3.0, Color("#f0f4fc") if i % 2 else Color("#dce6f4"))
	for i in 8:
		var wx := fmod(i * 53.0 - t * 140.0, W + 60.0)
		if wx < 0.0:
			wx += W + 60.0
		draw_line(Vector2(wx - 30, 30.0 + float((i * 17) % 50)), Vector2(wx - 14, 30.0 + float((i * 17) % 50)), Color(1, 1, 1, 0.4), 1.0)
	# the envelope
	_ellipse(Vector2(128, 2), 150.0, 34.0, Color("#b0905e"))
	_ellipse(Vector2(128, -1), 146.0, 30.0, Color("#d8bc8c"))
	_ellipse(Vector2(110, -6), 100.0, 16.0, Color("#e8d0a4"))
	for k in 9:
		var sx := 128.0 + (k - 4) * 30.0
		var pts: Array = []
		for j in 6:
			var f := j / 5.0
			pts.append(Vector2(128.0 + (sx - 128.0) * (0.6 + 0.4 * sin(f * PI * 0.5)), -10.0 + f * 42.0))
		draw_polyline(PackedVector2Array(pts), Color("#a8885a"), 1.0)
	draw_rect(Rect2(-8, 26, W + 16, 3), Color("#a83030"))
	draw_rect(Rect2(-8, 29, W + 16, 1), Color("#6a1e1e"))
	# ropes down to the rail
	for k in 7:
		var rx := 8.0 + k * 40.0
		draw_line(Vector2(128.0 + (rx - 128.0) * 0.85, 30), Vector2(rx, 84), Color("#6a5034"), 1.0)
	# propellers on outriggers
	for side in [-1.0, 1.0]:
		var px: float = 128.0 + side * 118.0
		draw_rect(Rect2(minf(px, 128.0 + side * 96.0), 58, 22, 3), Color("#6a6a74"))
		draw_circle(Vector2(px, 59), 3.0, Color("#c8a040"))
		var a: float = t * 30.0 * side
		var bl := absf(cos(a)) * 14.0
		draw_rect(Rect2(px - 1, 59 - bl, 2, bl * 2), Color(0.3, 0.25, 0.2, 0.8))
		draw_rect(Rect2(px - 1, 45, 2, 28), Color(0.8, 0.8, 0.8, 0.12))
	# brass rail and hull side
	draw_rect(Rect2(-8, 84, W + 16, 3), Color("#c8a040"))
	draw_rect(Rect2(-8, 84, W + 16, 1), Color("#f0d070"))
	for x in range(-4, W + 8, 10):
		draw_rect(Rect2(x, 87, 2, 12), Color("#a88830"))
	draw_rect(Rect2(-8, 96, W + 16, 6), Color("#5a4a3a"))
	for x in range(-4, W + 8, 8):
		draw_rect(Rect2(x, 98, 1, 1), Color("#c8a040"))
	# deck
	_floor([["#9a7a52", 6], ["#94744c", 8], ["#8c6e48", 10], ["#866842", 12], ["#7e623e", 14], ["#765a38", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 22.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.5, 102), Vector2(xb, 180), Color(0.3, 0.2, 0.1, 0.5), 1.0)
	# steam vent
	draw_rect(Rect2(226, 88, 6, 16), Color("#6a6a74"))
	draw_rect(Rect2(225, 86, 8, 3), Color("#c8a040"))
	for k in 4:
		var ph := fmod(t * 0.8 + k * 0.25, 1.0)
		draw_circle(Vector2(229 - ph * 24.0, 84 - ph * 18.0), 2.0 + ph * 4.0, Color(1, 1, 1, 0.5 * (1.0 - ph)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.2, 0.1, 0.15))


# ---- crystal cave: giant crystals, sparkles, a glowing reflective floor

func _bg_crystal() -> void:
	_sky(["#1a1036", "#1e1440", "#24184a", "#2a1c54", "#30205c", "#362464", "#3c286a", "#422c70"])
	var cols := [Color("#e070c0"), Color("#60d0f0"), Color("#9a70f0")]
	var pulse := 0.5 + 0.5 * sin(t * 1.5)
	# big background crystals
	for bc in [[24.0, 102.0, 12.0, 70.0, -6.0, 0], [70.0, 102.0, 8.0, 44.0, 4.0, 1], [128.0, 100.0, 14.0, 60.0, 0.0, 2],
			[186.0, 102.0, 9.0, 50.0, -4.0, 0], [236.0, 102.0, 13.0, 76.0, 6.0, 1]]:
		var x: float = bc[0]
		var b: float = bc[1]
		var w: float = bc[2]
		var h: float = bc[3]
		var ln: float = bc[4]
		var c: Color = cols[bc[5]]
		draw_circle(Vector2(x + ln * 0.5, b - h * 0.5), h * 0.6, Color(c.r, c.g, c.b, 0.06 + pulse * 0.04))
		_poly([Vector2(x - w, b), Vector2(x - w + ln, b - h * 0.8), Vector2(x + ln, b - h), Vector2(x + w + ln, b - h * 0.8), Vector2(x + w, b)], c.darkened(0.35))
		_poly([Vector2(x - w, b), Vector2(x - w + ln, b - h * 0.8), Vector2(x + ln, b - h), Vector2(x + ln * 0.5, b)], c.darkened(0.1))
		draw_line(Vector2(x - w * 0.5 + ln * 0.6, b - h * 0.75), Vector2(x - w * 0.5, b - 4), c.lightened(0.4), 1.0)
	# crystals hanging from the ceiling
	for i in 10:
		var x := float(i * 27 + (i * 7) % 11) - 4.0
		var ln := 10.0 + float((i * 13) % 18)
		var c: Color = cols[i % 3]
		_poly([Vector2(x - 4, -8), Vector2(x + 4, -8), Vector2(x + 3, ln - 4), Vector2(x, ln), Vector2(x - 3, ln - 4)], c.darkened(0.3))
		_poly([Vector2(x - 4, -8), Vector2(x, -8), Vector2(x, ln), Vector2(x - 3, ln - 4)], c.darkened(0.05))
	_floor([["#3a2a5a", 6], ["#362654", 8], ["#32224e", 10], ["#2e1e48", 12], ["#2a1a42", 14], ["#26163c", 30]])
	# reflections of the big crystals in the polished floor
	for bc in [[24.0, 0], [70.0, 1], [128.0, 2], [186.0, 0], [236.0, 1]]:
		var c: Color = cols[bc[1]]
		_poly([Vector2(bc[0] - 8, 102), Vector2(bc[0] + 8, 102), Vector2(bc[0] + 4, 124), Vector2(bc[0] - 4, 124)], Color(c.r, c.g, c.b, 0.12))
	for i in 7:
		var x := float((i * 41) % 230) + 12.0
		var b := 116.0 + float((i * 23) % 50)
		var c: Color = cols[i % 3]
		draw_circle(Vector2(x, b - 3), 7.0, Color(c.r, c.g, c.b, 0.12))
		_crystal(x - 3, b, 6.0, c)
		_crystal(x + 2, b, 9.0, c)
	# sparkles and rising motes
	for i in 16:
		var tw := sin(t * 3.0 + i * 1.7)
		if tw > 0.6:
			var sx := float((i * 83) % W)
			var sy := 10.0 + float((i * 37) % 90)
			var s := 1 if tw < 0.9 else 2
			draw_rect(Rect2(sx - s, sy, s * 2 + 1, 1), Color.WHITE)
			draw_rect(Rect2(sx, sy - s, 1, s * 2 + 1), Color.WHITE)
	for i in 14:
		var my := 170.0 - fmod(i * 37.0 + t * (8.0 + (i % 4) * 3.0), 170.0)
		var mx := float((i * 53) % W) + sin(t + i) * 4.0
		var c: Color = cols[i % 3]
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(c.r, c.g, c.b, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.4, 0.9, 0.12))


# ---- wheat field at golden hour: a windmill, swaying grain, hay bales

func _bg_wheat() -> void:
	_sky(["#4a6ab0", "#6a7ab4", "#8a88b0", "#b09aa8", "#d4ac98", "#e8b888", "#f2c47e", "#f6d08a"])
	draw_circle(Vector2(70, 80), 22.0, Color(1, 0.85, 0.5, 0.25))
	draw_circle(Vector2(70, 80), 14.0, Color("#fff0c0"))
	_clouds(Color("#fce0c0"), Color("#d8a898"))
	_poly([Vector2(-8, 100), Vector2(-8, 86), Vector2(60, 82), Vector2(130, 88), Vector2(200, 80), Vector2(264, 86), Vector2(264, 100)], Color("#8a8a5a"))
	# farmhouse and windmill on the horizon
	draw_rect(Rect2(150, 74, 18, 12), Color("#c87a5a"))
	_poly([Vector2(148, 75), Vector2(159, 66), Vector2(170, 75)], Color("#6a3a2a"))
	draw_rect(Rect2(156, 79, 4, 7), Color("#4a2a1a"))
	var mx := 200.0
	_poly([Vector2(mx - 7, 86), Vector2(mx - 4, 58), Vector2(mx + 4, 58), Vector2(mx + 7, 86)], Color("#e8dcc0"))
	_poly([Vector2(mx - 5, 59), Vector2(mx, 52), Vector2(mx + 5, 59)], Color("#8a4a30"))
	draw_rect(Rect2(mx - 2, 78, 4, 8), Color("#6a4a30"))
	var a0 := t * 1.2
	for k in 4:
		var a := a0 + k * PI * 0.5
		var tip := Vector2(mx, 60) + Vector2(cos(a), sin(a)) * 20.0
		draw_line(Vector2(mx, 60), tip, Color("#5a3e28"), 1.0)
		var side := Vector2(-sin(a), cos(a)) * 3.0
		_poly([Vector2(mx, 60).lerp(tip, 0.3), tip, tip + side, Vector2(mx, 60).lerp(tip, 0.3) + side], Color("#f0e8d4"))
	draw_circle(Vector2(mx, 60), 1.5, Color("#3a2a1a"))
	_floor([["#d8b050", 6], ["#d0a648", 8], ["#c89c42", 10], ["#c0923c", 12], ["#b88836", 14], ["#ae7e30", 30]])
	# rows of wheat in the back half, waving
	for row in 5:
		var ry := 102.0 + row * 7.0
		for i in 64:
			var x := float(i * 4 + (row % 2) * 2) - 6.0
			var sw := sin(t * 2.0 - x * 0.05 + row * 0.4) * (1.5 + row * 0.3)
			draw_line(Vector2(x, ry + 4), Vector2(x + sw, ry - 2), Color("#b8902e"), 1.0)
			draw_rect(Rect2(x + sw - 0.5, ry - 4, 2, 3), Color("#f0d070") if (i + row) % 3 else Color("#e0b850"))
	# trampled path where the fighters stand
	draw_rect(Rect2(-8, 138, W + 16, 18), Color("#c8a868"))
	draw_rect(Rect2(-8, 138, W + 16, 1), Color("#a8883e"))
	for i in 20:
		draw_line(Vector2(float((i * 53) % W), 142.0 + float((i * 7) % 12)), Vector2(float((i * 53) % W) + 4, 141.0 + float((i * 7) % 12)), Color("#d8bc80"), 1.0)
	# hay bales
	for hb in [[22.0, 128.0], [236.0, 130.0]]:
		_ellipse(Vector2(hb[0], hb[1]), 10.0, 7.0, Color("#d8b858"))
		draw_arc(Vector2(hb[0], hb[1]), 5.0, 0.0, TAU, 10, Color("#b89a3a"), 1.0)
		draw_arc(Vector2(hb[0], hb[1]), 2.0, 0.0, TAU, 8, Color("#b89a3a"), 1.0)
	# front wheat under the path
	for i in 66:
		var x := float(i * 4) - 6.0
		var sw := sin(t * 2.2 - x * 0.05) * 2.0
		draw_line(Vector2(x, 168), Vector2(x + sw, 158), Color("#a8802a"), 1.0)
		draw_rect(Rect2(x + sw - 1, 155, 2, 4), Color("#f0d070"))
	_gulls(Color("#3a2a3a"))


# ---- pyramids: great tombs in the dunes, an obelisk, a small oasis

func _bg_pyramid() -> void:
	_sky(["#3a7ac8", "#4a88cc", "#5c96d0", "#70a4d2", "#86b0d0", "#9cbcca", "#b4c6c0", "#cccab4"])
	draw_circle(Vector2(36, 24), 16.0, Color(1, 1, 0.85, 0.3))
	draw_circle(Vector2(36, 24), 10.0, Color("#fffbe8"))
	for py in [[200.0, 98.0, 40.0, 0.75], [92.0, 98.0, 52.0, 1.0], [150.0, 100.0, 24.0, 0.6]]:
		_pyramid(py[0], py[1], py[2], py[3])
	# obelisk
	draw_rect(Rect2(236, 54, 6, 46), Color("#d8bc88"))
	draw_rect(Rect2(240, 54, 2, 46), Color("#a8885a"))
	_poly([Vector2(236, 54), Vector2(239, 48), Vector2(242, 54)], Color("#e8c860"))
	for k in 4:
		draw_rect(Rect2(238, 60 + k * 9, 2, 2), Color("#8a6a40"))
	# oasis palms
	_ellipse(Vector2(24, 100), 18.0, 3.0, Color("#3a8ab0"))
	for pp in [[16.0, 98.0], [30.0, 99.0]]:
		draw_line(Vector2(pp[0], pp[1]), Vector2(pp[0] + 2, pp[1] - 20), Color("#7a5a38"), 2.0)
		for k in 5:
			var a := -PI + k * PI / 4.0
			draw_line(Vector2(pp[0] + 2, pp[1] - 20), Vector2(pp[0] + 2, pp[1] - 20) + Vector2(cos(a) * 9.0, sin(a) * 4.0 + 4.0), Color("#3a8a3e"), 2.0)
	_floor([["#e8c88a", 6], ["#e2c082", 8], ["#dab87a", 10], ["#d2ae72", 12], ["#caa46a", 14], ["#c09a62", 30]])
	# half-buried blocks and a column stump
	for bl in [[54.0, 118.0, 14.0, 6.0], [196.0, 126.0, 12.0, 8.0], [120.0, 106.0, 10.0, 4.0]]:
		draw_rect(Rect2(bl[0], bl[1], bl[2], bl[3]), Color("#cbb080"))
		draw_rect(Rect2(bl[0], bl[1], bl[2], 1), Color("#e8d4a8"))
		draw_rect(Rect2(bl[0] + bl[2] - 3, bl[1], 3, bl[3]), Color("#a88c5c"))
	for i in 26:
		var rx := float((i * 61) % W)
		var ry := 106.0 + float((i * 29) % 60)
		draw_line(Vector2(rx, ry), Vector2(rx + 6, ry - 1), Color("#b89458"), 1.0)
	# heat shimmer along the horizon
	for i in 10:
		var hx := fmod(i * 29.0 + t * 8.0, W + 16.0) - 8.0
		draw_line(Vector2(hx, 98 + sin(t * 4.0 + i) * 1.0), Vector2(hx + 10, 98 + sin(t * 4.0 + i + 1.0)), Color(1, 1, 1, 0.2), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.42, 0.22, 0.2))


func _pyramid(x: float, base: float, h: float, shade: float) -> void:
	var lit := Color("#e8c888").darkened(0.15 * (1.0 - shade))
	var dark := Color("#b08a58").darkened(0.15 * (1.0 - shade))
	_poly([Vector2(x - h * 1.3, base), Vector2(x, base - h), Vector2(x + h * 0.3, base)], lit)
	_poly([Vector2(x + h * 0.3, base), Vector2(x, base - h), Vector2(x + h * 1.1, base)], dark)
	for k in range(1, int(h / 4.0)):
		var y := base - k * 4.0
		var f := (base - y) / h
		draw_line(Vector2(x - h * 1.3 * (1.0 - f), y), Vector2(x + h * 0.3 * (1.0 - f), y), lit.darkened(0.12), 1.0)
		draw_line(Vector2(x + h * 0.3 * (1.0 - f), y), Vector2(x + h * 1.1 * (1.0 - f), y), dark.darkened(0.12), 1.0)
	_poly([Vector2(x - 3, base - h + 4), Vector2(x, base - h), Vector2(x + 2, base - h + 4)], Color("#f0d878"))


# ---- crossroads: two dirt roads meet, a signpost, a lone oak

func _bg_crossroads() -> void:
	_sky(["#3a64b0", "#4670b8", "#5480c2", "#648ecc", "#769ed4", "#8aaedc", "#a0bee4", "#b6cce8"])
	_clouds(Color("#f4f8ff"), Color("#c8d8f0"))
	_poly([Vector2(-8, 100), Vector2(-8, 84), Vector2(50, 76), Vector2(110, 86), Vector2(170, 78), Vector2(230, 86), Vector2(264, 80), Vector2(264, 100)], Color("#6a8ab0"))
	_poly([Vector2(-8, 104), Vector2(-8, 92), Vector2(60, 88), Vector2(130, 94), Vector2(200, 88), Vector2(264, 92), Vector2(264, 104)], Color("#4a8a4c"))
	_floor([["#6cb04a", 6], ["#62a845", 8], ["#589e40", 10], ["#4e923a", 12], ["#448634", 14], ["#3c7c2e", 30]])
	# road running away to the horizon, and the cross road the fighters stand on
	_poly([Vector2(124, 100), Vector2(132, 100), Vector2(176, 180), Vector2(80, 180)], Color("#b89a6a"))
	_poly([Vector2(127, 100), Vector2(129, 100), Vector2(136, 180), Vector2(120, 180)], Color("#a88a5a"))
	draw_rect(Rect2(-8, 138, W + 16, 18), Color("#b89a6a"))
	draw_rect(Rect2(-8, 138, W + 16, 1), Color("#8a7448"))
	draw_rect(Rect2(-8, 155, W + 16, 1), Color("#8a7448"))
	draw_rect(Rect2(-8, 146, W + 16, 2), Color("#a88a5a"))
	for i in 20:
		draw_rect(Rect2(float((i * 59) % W), 140.0 + float((i * 7) % 14), 2, 1), Color("#d8c094"))
	for i in 30:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 30)
		if absf(gx - 128.0) > 14.0 + (gy - 100.0) * 0.4:
			draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e6a26"), 1.0)
	# lone oak
	_leafytree(214.0, 104.0, 56.0, Color("#5a3e28"), [Color("#3e7a3a"), Color("#4a8a44"), Color("#2e6a30")])
	# signpost
	var sx := 44.0
	draw_rect(Rect2(sx - 1, 76, 3, 30), Color("#6a4a2c"))
	_poly([Vector2(sx + 2, 80), Vector2(sx + 22, 80), Vector2(sx + 26, 83), Vector2(sx + 22, 86), Vector2(sx + 2, 86)], Color("#a87a4a"))
	_poly([Vector2(sx - 1, 89), Vector2(sx - 21, 89), Vector2(sx - 25, 92), Vector2(sx - 21, 95), Vector2(sx - 1, 95)], Color("#9a6e40"))
	_poly([Vector2(sx + 2, 97), Vector2(sx + 18, 96), Vector2(sx + 21, 99), Vector2(sx + 18, 102), Vector2(sx + 2, 102)], Color("#a87a4a"))
	for k in 3:
		draw_rect(Rect2(sx + 6, 82 + k * 0, 12, 1), Color("#5a3a20"))
	draw_rect(Rect2(sx - 19, 91, 12, 1), Color("#5a3a20"))
	draw_rect(Rect2(sx + 5, 99, 10, 1), Color("#5a3a20"))
	# a wayside cairn and a broken cart wheel
	for k in 3:
		_ellipse(Vector2(90, 104 - k * 3), 6.0 - k * 1.5, 2.0, Color("#9a9a9a").darkened(k * 0.08))
	draw_arc(Vector2(234, 128), 6.0, 0.0, TAU * 0.8, 14, Color("#6a4a2c"), 2.0)
	draw_line(Vector2(228, 128), Vector2(240, 128), Color("#6a4a2c"), 1.0)
	draw_line(Vector2(234, 122), Vector2(234, 134), Color("#6a4a2c"), 1.0)
	# butterflies
	for i in 2:
		var bx := 60.0 + i * 120.0 + sin(t * 0.7 + i * 2.0) * 20.0
		var by := 112.0 + cos(t * 1.1 + i) * 8.0
		var wf := 2 if sin(t * 14.0 + i) > 0.0 else 1
		draw_rect(Rect2(bx - wf, by, wf, 2), Color("#f0e060"))
		draw_rect(Rect2(bx + 1, by, wf, 2), Color("#f0e060"))


# ---- western town: false-front saloon, bank and jail, a water tower, tumbleweed

func _bg_western() -> void:
	_sky(["#3a5aa0", "#5468a8", "#7276aa", "#9484a4", "#b8929a", "#d8a088", "#eab078", "#f2c07a"])
	_poly([Vector2(-8, 100), Vector2(-8, 66), Vector2(30, 66), Vector2(36, 76), Vector2(80, 76), Vector2(86, 62), Vector2(120, 62), Vector2(128, 80),
		Vector2(264, 80), Vector2(264, 100)], Color("#a8604a"))
	# buildings
	var bl := [[-8.0, 54.0, 46.0, "#a87a4a", "BANK"], [50.0, 64.0, 56.0, "#8a5a34", "SALOON"], [120.0, 40.0, 40.0, "#9a6a40", "GOODS"], [166.0, 46.0, 48.0, "#7a5a40", "JAIL"]]
	for b in bl:
		var x: float = b[0]
		var w: float = b[1]
		var h: float = b[2]
		var c := Color(b[3])
		var label: String = b[4]
		draw_rect(Rect2(x, 100 - h, w, h), c)
		for yy in range(int(100 - h) + 3, 100, 4):
			draw_rect(Rect2(x, yy, w, 1), c.darkened(0.15))
		draw_rect(Rect2(x, 100 - h, w, 2), c.lightened(0.2))
		draw_rect(Rect2(x + w * 0.5 - label.length() * 2 - 2, 100 - h + 5, label.length() * 4 + 3, 9), Color("#efe0c0"))
		_text(self, label, Vector2(x + w * 0.5 - label.length() * 2, 100 - h + 7), 1, Color("#4a2a1a"))
		# porch roof and posts
		draw_rect(Rect2(x - 2, 100 - h * 0.48, w + 4, 3), c.darkened(0.3))
		draw_rect(Rect2(x + 1, 100 - h * 0.48, 2, h * 0.48), c.darkened(0.35))
		draw_rect(Rect2(x + w - 3, 100 - h * 0.48, 2, h * 0.48), c.darkened(0.35))
		draw_rect(Rect2(x + 6, 100 - h + 18, 8, 8), Color("#2a2030"))
		draw_rect(Rect2(x + w - 14, 100 - h + 18, 8, 8), Color("#2a2030"))
		if label == "JAIL":
			for k in 3:
				draw_rect(Rect2(x + w - 13 + k * 3, 100 - h + 18, 1, 8), Color("#8a8a90"))
	# saloon swinging doors
	var sw := sin(t * 1.5) * 1.0
	draw_rect(Rect2(72, 80, 12, 12), Color("#1a1010"))
	draw_rect(Rect2(72 - sw, 82, 6, 7), Color("#c89a5a"))
	draw_rect(Rect2(78 + sw, 82, 6, 7), Color("#c89a5a"))
	# water tower
	var wx := 236.0
	for k in [-8.0, 8.0]:
		draw_line(Vector2(wx + k, 100), Vector2(wx + k * 0.7, 64), Color("#5a3e28"), 2.0)
	draw_line(Vector2(wx - 8, 96), Vector2(wx + 6, 74), Color("#5a3e28"), 1.0)
	draw_line(Vector2(wx + 8, 96), Vector2(wx - 6, 74), Color("#5a3e28"), 1.0)
	draw_rect(Rect2(wx - 12, 44, 24, 20), Color("#8a6038"))
	for k in 5:
		draw_rect(Rect2(wx - 12 + k * 5, 44, 1, 20), Color("#6a4628"))
	_poly([Vector2(wx - 14, 44), Vector2(wx, 34), Vector2(wx + 14, 44)], Color("#5a3e28"))
	_floor([["#d8aa72", 6], ["#d0a06a", 8], ["#c89662", 10], ["#c08c5a", 12], ["#b88252", 14], ["#ae784a", 30]])
	for i in 24:
		var rx := float((i * 61) % W)
		var ry := 106.0 + float((i * 29) % 60)
		draw_rect(Rect2(rx, ry, 3, 1), Color("#a87444"))
	# hitching post, barrel, cactus
	draw_rect(Rect2(110, 96, 2, 10), Color("#5a3e28"))
	draw_rect(Rect2(124, 96, 2, 10), Color("#5a3e28"))
	draw_rect(Rect2(108, 97, 20, 2), Color("#7a5434"))
	draw_rect(Rect2(152, 92, 9, 12), Color("#8a5a30"))
	draw_rect(Rect2(152, 95, 9, 1), Color("#3a3a40"))
	_cactus(218.0, 112.0)
	# tumbleweed bouncing down the street
	var tx := fmod(t * 34.0, W + 60.0) - 30.0
	var ty := 126.0 - absf(sin(t * 4.0)) * 8.0
	var rot := t * 6.0
	draw_arc(Vector2(tx, ty), 5.0, 0.0, TAU, 12, Color("#a8844a"), 1.0)
	for k in 3:
		var a := rot + k * PI / 3.0
		draw_line(Vector2(tx, ty) - Vector2(cos(a), sin(a)) * 5.0, Vector2(tx, ty) + Vector2(cos(a), sin(a)) * 5.0, Color("#8a6a3a"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.3, 0.15, 0.2))


# ---- the abyss: a ledge over the void, a swirling rift, floating rocks, eyes

func _bg_abyss() -> void:
	_sky(["#06040c", "#0a0614", "#0e081c", "#120a24", "#160c2c", "#1a0e34", "#1e103a", "#221240"])
	# swirling vortex
	var c := Vector2(128, 50)
	for k in 7:
		var r := 8.0 + k * 9.0
		var a0 := t * (0.6 - k * 0.06) + k
		draw_arc(c, r, a0, a0 + PI * 1.2, 24, Color(0.6, 0.2, 0.9, 0.35 - k * 0.04), 2.0)
		draw_arc(c, r + 3.0, a0 + PI, a0 + PI * 1.8, 16, Color(0.3, 0.8, 0.9, 0.2 - k * 0.02), 1.0)
	draw_circle(c, 6.0 + sin(t * 3.0), Color("#120420"))
	draw_circle(c, 3.0, Color(0.8, 0.5, 1.0, 0.6 + 0.3 * sin(t * 5.0)))
	# eyes opening in the dark
	for i in 5:
		var ph := fmod(t * 0.4 + i * 0.37, 1.0)
		if ph < 0.6:
			var ex := float((i * 67) % 230) + 12.0
			var ey := 18.0 + float((i * 29) % 60)
			var open := minf(1.0, minf(ph, 0.6 - ph) * 12.0)
			_ellipse(Vector2(ex, ey), 3.0, 1.5 * open + 0.1, Color("#d03050"))
			draw_rect(Rect2(ex, ey - open, 1, open * 2.0), Color("#200008"))
	# floating rocks
	for rk in [[30.0, 40.0, 10.0], [210.0, 28.0, 14.0], [70.0, 80.0, 7.0], [190.0, 74.0, 9.0], [240.0, 62.0, 6.0]]:
		var rx: float = rk[0]
		var ry: float = rk[1] + sin(t * 0.9 + rk[0]) * 3.0
		var rs: float = rk[2]
		_poly([Vector2(rx - rs, ry), Vector2(rx - rs * 0.6, ry - rs * 0.4), Vector2(rx + rs * 0.5, ry - rs * 0.5), Vector2(rx + rs, ry), Vector2(rx + rs * 0.2, ry + rs * 0.9)], Color("#2a2036"))
		_poly([Vector2(rx - rs, ry), Vector2(rx - rs * 0.6, ry - rs * 0.4), Vector2(rx + rs * 0.5, ry - rs * 0.5), Vector2(rx + rs, ry)], Color("#3e3050"))
		draw_line(Vector2(rx - rs * 0.3, ry + 1), Vector2(rx + rs * 0.2, ry + rs * 0.5), Color(0.7, 0.3, 1.0, 0.6), 1.0)
	# the ledge, edge crumbling into the void at the back
	_floor([["#2e2638", 6], ["#2a2234", 8], ["#261e30", 10], ["#221a2c", 12], ["#1e1628", 14], ["#1a1224", 30]])
	var pts: Array = [Vector2(-8, 106)]
	for x in range(-8, W + 16, 8):
		pts.append(Vector2(x, 100.0 + float((x * 7) % 5)))
	pts.append(Vector2(W + 8, 106))
	_poly(pts, Color("#3a3048"))
	var ga := 0.5 + 0.4 * sin(t * 2.0)
	for ck in [[Vector2(20, 120), Vector2(34, 116), Vector2(42, 124), Vector2(60, 120)], [Vector2(190, 112), Vector2(204, 118), Vector2(226, 114)],
			[Vector2(96, 160), Vector2(112, 156), Vector2(124, 164), Vector2(146, 158)]]:
		draw_polyline(PackedVector2Array(ck), Color(0.7, 0.3, 1.0, ga), 1.0)
	# dark motes drifting up
	for i in 20:
		var my := 180.0 - fmod(i * 37.0 + t * (10.0 + (i % 4) * 4.0), 190.0)
		var mx := float((i * 53) % W) + sin(t + i) * 5.0
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(0.7, 0.4, 1.0, 0.7) if i % 3 else Color(0.3, 0.9, 0.9, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.1, 0.6, 0.12))


# ---- old battlefield: overcast, tattered banners, weapons in the mud, crows

func _bg_battlefield() -> void:
	_sky(["#4a4a52", "#52525a", "#5a5a60", "#626266", "#6a6a6c", "#727070", "#7a7672", "#827c74"])
	for i in 5:
		var cx := fmod(i * 71.0 + t * (2.0 + i * 0.5), W + 80.0) - 40.0
		_ellipse(Vector2(cx, 16.0 + i * 9.0), 30.0, 6.0, Color(0.35, 0.35, 0.38, 0.6))
	_poly([Vector2(-8, 100), Vector2(-8, 82), Vector2(50, 76), Vector2(100, 84), Vector2(160, 74), Vector2(220, 84), Vector2(264, 78), Vector2(264, 100)], Color("#5a5a5a"))
	# a ruined siege tower and a burnt-out catapult on the hill
	_poly([Vector2(40, 88), Vector2(44, 52), Vector2(60, 52), Vector2(64, 88)], Color("#3a3230"))
	for k in 5:
		draw_line(Vector2(43, 56 + k * 7), Vector2(61, 60 + k * 7), Color("#2a2220"), 1.0)
	_poly([Vector2(44, 52), Vector2(50, 46), Vector2(54, 52)], Color("#3a3230"))
	draw_line(Vector2(176, 84), Vector2(200, 84), Color("#2e2624"), 3.0)
	draw_line(Vector2(186, 84), Vector2(196, 64), Color("#2e2624"), 2.0)
	draw_circle(Vector2(180, 86), 3.0, Color("#2e2624"))
	draw_circle(Vector2(196, 86), 3.0, Color("#2e2624"))
	# smoke from smoldering wreckage
	for k in 4:
		var ph := fmod(t * 0.3 + k * 0.25, 1.0)
		draw_circle(Vector2(194 + ph * 14.0, 80 - ph * 40.0), 3.0 + ph * 7.0, Color(0.25, 0.25, 0.27, 0.5 * (1.0 - ph)))
	_deadtree(122.0, 98.0, 44.0, Color("#2e2a2a"), 3.0)
	_floor([["#6a6450", 6], ["#625c48", 8], ["#5a5442", 10], ["#524c3c", 12], ["#4a4436", 14], ["#423c30", 30]])
	# mud craters
	for cr in [[60.0, 118.0, 14.0], [200.0, 128.0, 18.0], [130.0, 164.0, 20.0]]:
		_ellipse(Vector2(cr[0], cr[1]), cr[2], cr[2] * 0.25, Color("#3a3428"))
		_ellipse(Vector2(cr[0], cr[1] + 1), cr[2] * 0.7, cr[2] * 0.15, Color("#4a5056"))
	# tattered banners on leaning poles
	for bn in [[18.0, 104.0, -0.1, Color("#7a2a2a")], [92.0, 102.0, 0.15, Color("#2a3a6a")], [238.0, 106.0, -0.2, Color("#7a6a2a")]]:
		var bx: float = bn[0]
		var bb: float = bn[1]
		var lean: float = bn[2]
		var top := Vector2(bx + lean * 40.0, bb - 40.0)
		draw_line(Vector2(bx, bb), top, Color("#4a3a2a"), 1.0)
		var w1 := sin(t * 3.0 + bx) * 1.5
		_poly([top, top + Vector2(12, 1 + w1), top + Vector2(10, 6 + w1), top + Vector2(12, 10 + w1), top + Vector2(5, 9), top + Vector2(1, 12)], bn[3])
	# swords and spears stuck in the ground, a dropped shield and helm
	for wp in [[36.0, 124.0, 0.2], [70.0, 106.0, -0.3], [168.0, 110.0, 0.25], [214.0, 112.0, -0.15], [246.0, 140.0, 0.3], [10.0, 150.0, -0.2]]:
		var wx: float = wp[0]
		var wy: float = wp[1]
		var l: float = wp[2]
		draw_line(Vector2(wx, wy), Vector2(wx + l * 12.0, wy - 12.0), Color("#a8a8b0"), 1.0)
		draw_line(Vector2(wx + l * 9.0 - 3, wy - 9.0), Vector2(wx + l * 9.0 + 3, wy - 9.0), Color("#5a4a3a"), 1.0)
	_ellipse(Vector2(150, 126), 5.0, 3.0, Color("#6a4a3a"))
	draw_circle(Vector2(150, 126), 1.5, Color("#a8a8b0"))
	draw_rect(Rect2(102, 132, 6, 4), Color("#7a7a84"))
	draw_rect(Rect2(102, 135, 8, 1), Color("#5a5a64"))
	# crows circling and one perched
	for i in 3:
		var a := t * 0.6 + i * TAU / 3.0
		var p := Vector2(128 + cos(a) * 60.0, 34 + sin(a) * 10.0)
		var wf := 1.0 if sin(t * 8.0 + i) > 0.0 else -1.0
		draw_line(p + Vector2(-3, -wf), p, Color("#141214"), 1.0)
		draw_line(p, p + Vector2(3, -wf), Color("#141214"), 1.0)
	draw_rect(Rect2(36, 61, 3, 2), Color("#141214"))
	draw_rect(Rect2(38, 60, 1, 1), Color("#141214"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.15, 0.12, 0.1, 0.2))


# ---- castle ramparts: battlements, corner towers, the kingdom beyond

func _bg_ramparts() -> void:
	_sky(["#2e4a90", "#3e5a9a", "#5068a2", "#6a78a8", "#8a88a8", "#aa98a4", "#c8a8a0", "#deb8a0"])
	_clouds(Color("#f8e0d0"), Color("#b8a0b0"))
	# the kingdom below: hills, a river, a far town
	_poly([Vector2(-8, 90), Vector2(40, 76), Vector2(90, 82), Vector2(150, 72), Vector2(210, 80), Vector2(264, 74), Vector2(264, 90)], Color("#6a7aa0"))
	draw_rect(Rect2(-8, 84, W + 16, 10), Color("#5a7a5a"))
	draw_polyline(PackedVector2Array([Vector2(40, 94), Vector2(80, 88), Vector2(120, 90), Vector2(170, 86)]), Color("#a8c0e0"), 2.0)
	for k in 6:
		draw_rect(Rect2(186 + k * 5, 82 - (k % 3) * 2, 4, 4 + (k % 3) * 2), Color("#8a8aa0"))
	# corner towers
	for tx in [10.0, 246.0]:
		draw_rect(Rect2(tx - 16, 26, 32, 80), Color("#8a8494"))
		draw_rect(Rect2(tx - 16, 26, 6, 80), Color("#a09aaa"))
		draw_rect(Rect2(tx + 10, 26, 6, 80), Color("#6a6474"))
		for row in 8:
			draw_rect(Rect2(tx - 16, 30 + row * 10, 32, 1), Color("#6a6474"))
		_poly([Vector2(tx - 19, 27), Vector2(tx, 0), Vector2(tx + 19, 27)], Color("#3a4a7a"))
		_poly([Vector2(tx, 0), Vector2(tx + 19, 27), Vector2(tx + 6, 27)], Color("#2a3864"))
		draw_line(Vector2(tx, 0), Vector2(tx, -8), Color("#3a3a40"), 1.0)
		var w1 := sin(t * 5.0 + tx) * 1.0
		_poly([Vector2(tx + 1, -8), Vector2(tx + 10, -6 + w1), Vector2(tx + 1, -3)], Color("#c03030"))
		draw_rect(Rect2(tx - 3, 50, 6, 10), Color("#1a1620"))
		draw_circle(Vector2(tx, 50), 3.0, Color("#1a1620"))
	# battlements behind the walkway
	draw_rect(Rect2(26, 88, 204, 14), Color("#8a8494"))
	draw_rect(Rect2(26, 88, 204, 2), Color("#a8a2b2"))
	for x in range(28, 228, 16):
		draw_rect(Rect2(x, 76, 10, 12), Color("#8a8494"))
		draw_rect(Rect2(x, 76, 10, 2), Color("#a8a2b2"))
		draw_rect(Rect2(x + 8, 76, 2, 12), Color("#6a6474"))
	for row in 2:
		for x in range(26 + row * 6, 230, 12):
			draw_rect(Rect2(x, 92 + row * 5, 1, 5), Color("#6a6474"))
		draw_rect(Rect2(26, 96 + row * 5, 204, 1), Color("#6a6474"))
	# hanging banners
	for bx in [72.0, 184.0]:
		_poly([Vector2(bx - 6, 88), Vector2(bx + 6, 88), Vector2(bx + 6, 108), Vector2(bx, 104), Vector2(bx - 6, 108)], Color("#2a3a7a"))
		_poly([Vector2(bx, 92), Vector2(bx + 3, 96), Vector2(bx, 100), Vector2(bx - 3, 96)], Color("#e0b848"))
	# walkway
	_floor([["#9a94a2", 6], ["#948e9c", 8], ["#8c8694", 10], ["#86808e", 12], ["#7e7888", 14], ["#767080", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#5a5464"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 26.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#5a5464"), 1.0)
	# brazier and a stack of cannonballs
	var fl := sin(t * 20.0) * 0.6
	draw_circle(Vector2(128, 98), 16.0 + fl, Color(1, 0.6, 0.2, 0.12))
	draw_line(Vector2(122, 112), Vector2(126, 102), Color("#3a3a40"), 1.0)
	draw_line(Vector2(134, 112), Vector2(130, 102), Color("#3a3a40"), 1.0)
	_poly([Vector2(120, 98), Vector2(136, 98), Vector2(133, 104), Vector2(123, 104)], Color("#4a4a52"))
	for k in 4:
		var fh := 6.0 + sin(t * 14.0 + k * 2.0) * 2.0
		_poly([Vector2(121 + k * 4, 98), Vector2(123 + k * 4, 98 - fh), Vector2(125 + k * 4, 98)], Color("#f07020"))
	draw_rect(Rect2(124, 95, 8, 3), Color("#ffd050"))
	for cb in [[40.0, 112.0], [46.0, 112.0], [43.0, 108.0]]:
		draw_circle(Vector2(cb[0], cb[1]), 3.0, Color("#2e2e34"))
		draw_rect(Rect2(cb[0] - 1, cb[1] - 2, 1, 1), Color("#6a6a74"))
	_gulls(Color("#2a2a3a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.15, 0.25, 0.15))


# ---- pharaoh's tomb: painted walls, guardian statues, a gold sarcophagus, treasure

func _bg_tomb() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#b08a5a"))
	for row in 11:
		var yy := -2 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#8a6a40"))
		for x in range(-8 + (row % 2) * 12, W + 8, 24):
			draw_rect(Rect2(x, yy, 1, 10), Color("#8a6a40"))
	# painted friezes
	for fy in [14.0, 60.0]:
		draw_rect(Rect2(-8, fy, W + 16, 12), Color("#2a4a8a"))
		draw_rect(Rect2(-8, fy, W + 16, 2), Color("#d8a830"))
		draw_rect(Rect2(-8, fy + 10, W + 16, 2), Color("#d8a830"))
		for x in range(-4, W + 8, 14):
			var g := (int(x) / 14 + int(fy)) % 4
			var gc := Color("#e8d8a8")
			match g:
				0:
					_ellipse(Vector2(x + 4, fy + 6), 3.0, 1.5, gc)
					draw_rect(Rect2(x + 4, fy + 6, 1, 1), Color("#1a1a2a"))
				1:
					draw_rect(Rect2(x + 2, fy + 3, 2, 6), gc)
					draw_rect(Rect2(x + 4, fy + 3, 3, 2), gc)
				2:
					_poly([Vector2(x + 1, fy + 9), Vector2(x + 4, fy + 3), Vector2(x + 7, fy + 9)], Color("#c83a2a"))
				3:
					draw_arc(Vector2(x + 4, fy + 5), 2.0, 0.0, TAU, 8, gc, 1.0)
					draw_rect(Rect2(x + 4, fy + 7, 1, 3), gc)
	# guardian statues flanking the hall
	for sx in [26.0, 230.0]:
		draw_rect(Rect2(sx - 12, 88, 24, 14), Color("#9a7a4a"))
		draw_rect(Rect2(sx - 8, 50, 16, 38), Color("#c8a060"))
		draw_rect(Rect2(sx - 10, 70, 20, 4), Color("#c8a060"))
		draw_rect(Rect2(sx - 6, 34, 12, 16), Color("#c8a060"))
		_poly([Vector2(sx - 9, 36), Vector2(sx - 6, 34), Vector2(sx - 6, 50), Vector2(sx - 9, 54)], Color("#2a4a8a"))
		_poly([Vector2(sx + 9, 36), Vector2(sx + 6, 34), Vector2(sx + 6, 50), Vector2(sx + 9, 54)], Color("#2a4a8a"))
		draw_rect(Rect2(sx - 6, 32, 12, 3), Color("#d8a830"))
		draw_rect(Rect2(sx - 4, 40, 2, 1), Color("#1a1a2a"))
		draw_rect(Rect2(sx + 2, 40, 2, 1), Color("#1a1a2a"))
		draw_rect(Rect2(sx - 1, 48, 2, 4), Color("#3a2a1a"))
		draw_rect(Rect2(sx + 4, 50, 4, 38), Color("#a88048"))
	_torch(70.0, 44.0)
	_torch(186.0, 44.0)
	# dais and the golden sarcophagus
	draw_rect(Rect2(92, 94, 72, 8), Color("#9a7a4a"))
	draw_rect(Rect2(92, 94, 72, 1), Color("#c8a060"))
	_poly([Vector2(106, 94), Vector2(108, 80), Vector2(116, 74), Vector2(140, 74), Vector2(148, 80), Vector2(150, 94)], Color("#d8a830"))
	_poly([Vector2(140, 74), Vector2(148, 80), Vector2(150, 94), Vector2(142, 94)], Color("#a87a20"))
	draw_circle(Vector2(128, 79), 4.0, Color("#e8c060"))
	draw_rect(Rect2(122, 77, 12, 3), Color("#2a4a8a"))
	draw_rect(Rect2(126, 79, 1, 1), Color("#1a1a2a"))
	draw_rect(Rect2(129, 79, 1, 1), Color("#1a1a2a"))
	for k in 4:
		draw_rect(Rect2(114, 84 + k * 3, 28, 1), Color("#2a4a8a") if k % 2 == 0 else Color("#c83a2a"))
	_floor([["#c49c68", 6], ["#bc9462", 8], ["#b48c5c", 10], ["#ac8456", 12], ["#a47c50", 14], ["#9c744a", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#7a5a34"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 28.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#7a5a34"), 1.0)
	# treasure heaps and urns
	for tp in [[46.0, 108.0], [212.0, 110.0]]:
		_ellipse(Vector2(tp[0], tp[1]), 14.0, 5.0, Color("#c89a20"))
		_ellipse(Vector2(tp[0] - 2, tp[1] - 2), 9.0, 3.0, Color("#e8c040"))
		for k in 5:
			if sin(t * 3.0 + k * 1.7 + tp[0]) > 0.8:
				var gx: float = tp[0] - 10 + k * 5
				draw_rect(Rect2(gx, tp[1] - 4, 1, 3), Color.WHITE)
				draw_rect(Rect2(gx - 1, tp[1] - 3, 3, 1), Color.WHITE)
	for ux in [8.0, 248.0]:
		_ellipse(Vector2(ux, 112), 5.0, 7.0, Color("#a8603a"))
		draw_rect(Rect2(ux - 2, 103, 4, 3), Color("#a8603a"))
		draw_rect(Rect2(ux - 5, 111, 10, 1), Color("#2a4a8a"))
	# a shaft of light and drifting dust
	_poly([Vector2(116, -8), Vector2(140, -8), Vector2(160, 102), Vector2(96, 102)], Color(1, 0.95, 0.7, 0.07))
	for i in 12:
		var mx := 104.0 + fmod(i * 17.0 + sin(t * 0.4 + i) * 6.0, 48.0)
		var my := fmod(i * 23.0 + t * 3.0, 100.0)
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(1, 1, 0.85, 0.4))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.25, 0.1, 0.15))


# ---- pine forest: ranks of conifers, mountains, ferns, a fallen log

func _bg_pineforest() -> void:
	_sky(["#4a7ab8", "#5686be", "#6494c4", "#74a2ca", "#86aed0", "#98bad4", "#aac4d6", "#bcced8"])
	_clouds(Color("#ffffff"), Color("#cfe0f4"))
	for p in [[40, 36, 60, 96], [140, 28, 70, 96], [230, 40, 56, 96]]:
		_peak(p[0], p[1], p[2], p[3], Color("#7a8eb0"), Color("#6a7ca0"), Color("#eef4fc"))
	for i in 26:
		_pine(-6.0 + i * 10.5 + float((i * 7) % 4), 96.0, 18.0 + float((i * 5) % 6), Color("#4a7a6a"), Color("#5a8a7a"))
	for i in 20:
		_pine(-4.0 + i * 14.0 + float((i * 11) % 6), 103.0, 28.0 + float((i * 7) % 9), Color("#2e5a3e"), Color("#3e6e4c"))
	# mist between the ranks
	for i in 5:
		_ellipse(Vector2(fmod(i * 61.0 + t * 3.0, W + 80.0) - 40.0, 92.0 + (i % 2) * 6.0), 40.0, 4.0, Color(1, 1, 1, 0.14))
	_floor([["#6a6a3a", 6], ["#626236", 8], ["#5a5a32", 10], ["#52522e", 12], ["#4a4a2a", 14], ["#424226", 30]])
	for i in 50:
		var nx := float((i * 53) % W)
		var ny := 104.0 + float((i * 31) % 62)
		draw_rect(Rect2(nx, ny, 2, 1), Color("#8a6a3a") if i % 2 else Color("#3a4a2a"))
	# fallen log
	draw_rect(Rect2(170, 104, 46, 8), Color("#6a4a2c"))
	draw_rect(Rect2(170, 104, 46, 2), Color("#8a6440"))
	_ellipse(Vector2(216, 108), 3.0, 4.0, Color("#c8a070"))
	draw_arc(Vector2(216, 108), 1.5, 0.0, TAU, 6, Color("#8a6440"), 1.0)
	draw_rect(Rect2(184, 103, 6, 1), Color("#4a8a3a"))
	# ferns
	for fr in [[30.0, 112.0], [140.0, 106.0], [236.0, 160.0], [70.0, 164.0]]:
		for k in 5:
			var a := -PI * 0.85 + k * PI * 0.17
			var sw := sin(t * 1.3 + fr[0] + k) * 0.08
			var tip: Vector2 = Vector2(fr[0], fr[1]) + Vector2(cos(a + sw), sin(a + sw)) * 9.0
			for j in 9:
				var q := Vector2(fr[0], fr[1]).lerp(tip, j / 8.0)
				draw_rect(Rect2(roundf(q.x), roundf(q.y), 1, 1), Color("#4a8a3a"))
	for pc in [[100.0, 120.0], [190.0, 140.0], [20.0, 150.0]]:
		draw_rect(Rect2(pc[0], pc[1], 2, 3), Color("#7a5030"))
	# big pines framing the edges
	_pine(6.0, 132.0, 120.0, Color("#1e4630"), Color("#2e5a3e"))
	_pine(250.0, 136.0, 110.0, Color("#1e4630"), Color("#2e5a3e"))
	_gulls(Color("#2a2a3a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.25, 0.1, 0.15))


# ---- catacombs: skull niches, receding arches, candles, bones, cobwebs

func _bg_catacombs() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#4a463e"))
	# a receding corridor in the middle
	for k in 4:
		var hw := 30.0 - k * 7.0
		var top := 36.0 + k * 9.0
		var c := Color("#4a463e").darkened(0.2 + k * 0.18)
		draw_rect(Rect2(128 - hw, top, hw * 2, 102 - top), c)
		draw_circle(Vector2(128, top), hw, c)
	draw_rect(Rect2(124, 68, 8, 34), Color("#0e0c0a"))
	draw_circle(Vector2(128, 68), 4.0, Color("#0e0c0a"))
	# walls of niches stacked with skulls
	for side in [0, 1]:
		var x0 := -8.0 if side == 0 else 164.0
		for row in 5:
			for col in 5:
				var nx := x0 + col * 20.0
				var ny := 6.0 + row * 19.0
				draw_rect(Rect2(nx, ny, 16, 12), Color("#1e1c18"))
				draw_circle(Vector2(nx + 8, ny), 8.0, Color("#1e1c18"))
				for s in 2:
					var kx := nx + 3 + s * 6
					if (row + col + s) % 3 != 0:
						draw_rect(Rect2(kx, ny + 5, 5, 4), Color("#d8d0b8"))
						draw_rect(Rect2(kx + 1, ny + 9, 3, 2), Color("#c8c0a8"))
						draw_rect(Rect2(kx + 1, ny + 6, 1, 1), Color("#1e1c18"))
						draw_rect(Rect2(kx + 3, ny + 6, 1, 1), Color("#1e1c18"))
					else:
						draw_rect(Rect2(kx - 1, ny + 9, 7, 2), Color("#c8c0a8"))
	# candles in a few niches
	for cd in [[25.0, 63.0], [205.0, 44.0], [85.0, 25.0], [225.0, 82.0]]:
		var fl := sin(t * 20.0 + cd[0]) * 0.5
		draw_circle(Vector2(cd[0], cd[1] - 3), 8.0 + fl, Color(1, 0.75, 0.35, 0.12))
		draw_rect(Rect2(cd[0] - 1, cd[1], 2, 5), Color("#f0e8d0"))
		draw_circle(Vector2(cd[0], cd[1] - 2 - fl), 1.4, Color("#ffd060"))
	# cobwebs in the top corners
	for cw in [[-8.0, 1.0], [264.0, -1.0]]:
		for k in 4:
			draw_line(Vector2(cw[0], -8), Vector2(cw[0] + cw[1] * (30 - k * 8), -8 + k * 9 + 6), Color(0.85, 0.85, 0.85, 0.35), 1.0)
		for r in [10.0, 18.0, 26.0]:
			draw_arc(Vector2(cw[0], -8), r, (0.15 if cw[1] > 0 else PI * 0.5), (PI * 0.5 if cw[1] > 0 else PI - 0.15), 6, Color(0.85, 0.85, 0.85, 0.3), 1.0)
	_floor([["#5a564c", 6], ["#544f46", 8], ["#4e4940", 10], ["#48433a", 12], ["#423d34", 14], ["#3c372e", 30]])
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#2e2a24"))
	for bn in [[30.0, 114.0], [210.0, 120.0], [150.0, 162.0], [76.0, 108.0]]:
		draw_line(Vector2(bn[0], bn[1]), Vector2(bn[0] + 8, bn[1] - 2), Color("#d8d0b8"), 1.0)
		draw_rect(Rect2(bn[0] - 1, bn[1] - 1, 2, 2), Color("#d8d0b8"))
		draw_rect(Rect2(bn[0] + 7, bn[1] - 3, 2, 2), Color("#d8d0b8"))
	draw_rect(Rect2(226, 110, 5, 4), Color("#d8d0b8"))
	draw_rect(Rect2(227, 111, 1, 1), Color("#2e2a24"))
	draw_rect(Rect2(229, 111, 1, 1), Color("#2e2a24"))
	# a drifting chill
	for i in 5:
		_ellipse(Vector2(fmod(i * 57.0 + t * 4.0, W + 80.0) - 40.0, 106.0 + (i % 3) * 5.0), 30.0, 3.0, Color(0.7, 0.8, 0.7, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.15))


# ---- battlefield in full swing: clashing armies, arrow volleys, fire and smoke

func _bg_warzone() -> void:
	_sky(["#5a6a8a", "#68748e", "#787e90", "#888890", "#988e88", "#a8927e", "#b89676", "#c49a70"])
	# smoke columns
	for sc in [[40.0, 0.0], [150.0, 0.4], [226.0, 0.7]]:
		for k in 6:
			var ph := fmod(t * 0.25 + k / 6.0 + sc[1], 1.0)
			draw_circle(Vector2(sc[0] + ph * 20.0, 84 - ph * 80.0), 4.0 + ph * 12.0, Color(0.25, 0.22, 0.22, 0.45 * (1.0 - ph)))
	_poly([Vector2(-8, 96), Vector2(-8, 78), Vector2(60, 72), Vector2(120, 80), Vector2(190, 70), Vector2(264, 78), Vector2(264, 96)], Color("#6a6a6a"))
	_poly([Vector2(-8, 102), Vector2(-8, 86), Vector2(80, 82), Vector2(160, 88), Vector2(264, 84), Vector2(264, 102)], Color("#5a6a44"))
	# two armies clashing on the far field
	for i in 64:
		var side := 0 if i < 32 else 1
		var k := i % 32
		var ax := (4.0 + k * 3.8) if side == 0 else (130.0 + k * 3.8)
		var ay := 88.0 + float((k * 7) % 3) * 3.0
		var bob := roundf(sin(t * 6.0 + i * 1.3) * 1.0)
		var body := Color("#7a2a2a") if side == 0 else Color("#2a3a7a")
		draw_rect(Rect2(ax, ay + bob, 2, 3), body)
		draw_rect(Rect2(ax, ay - 1 + bob, 2, 1), Color("#d8b090"))
		if k % 3 == 0:
			draw_rect(Rect2(ax + (1 if side == 0 else 0), ay - 5 + bob, 1, 5), Color("#a8a8a8"))
	for k in 6:
		var dx := 116.0 + float(k * 4)
		var dy := 86.0 + float(k % 2) * 3.0 + roundf(sin(t * 10.0 + k) * 1.5)
		draw_rect(Rect2(dx, dy, 2, 2), Color("#e8d8b8") if k % 2 else Color("#c8b8a0"))
	for bn in [[30.0, Color("#c03030")], [90.0, Color("#c03030")], [170.0, Color("#3050c0")], [236.0, Color("#3050c0")]]:
		var bx: float = bn[0]
		draw_rect(Rect2(bx, 72, 1, 16), Color("#3a2a1a"))
		var w1 := roundf(sin(t * 5.0 + bx) * 1.0)
		_poly([Vector2(bx + 1, 72), Vector2(bx + 8, 73 + w1), Vector2(bx + 1, 77)], bn[1])
	# arrow volleys arcing over
	for i in 14:
		var ph := fmod(t * 0.5 + i * 0.071, 1.0)
		var dir := 1.0 if i % 2 == 0 else -1.0
		var sx := 20.0 if dir > 0 else 236.0
		var x := sx + dir * ph * 216.0 + float(i % 4) * 4.0 * dir
		var yy := 86.0 - sin(ph * PI) * 60.0 + float(i % 3) * 2.0
		var d := Vector2(dir * 216.0, -cos(ph * PI) * 60.0 * PI).normalized()
		var tip := Vector2(roundf(x), roundf(yy))
		draw_line(tip, (tip - d * 6.0).round(), Color("#2a2420"), 1.0)
	# a flaming boulder from a trebuchet
	var bp := fmod(t * 0.3, 1.0)
	var bxp := 10.0 + bp * 230.0
	var byp := 80.0 - sin(bp * PI) * 70.0
	draw_circle(Vector2(bxp, byp), 6.0, Color(1, 0.5, 0.1, 0.25))
	draw_circle(Vector2(bxp, byp), 3.0, Color("#4a3a30"))
	draw_circle(Vector2(bxp - 2, byp - 1), 1.5, Color("#ff9030"))
	_floor([["#6a7a44", 6], ["#62703e", 8], ["#5a6638", 10], ["#52603a", 12], ["#4a5634", 14], ["#424c2e", 30]])
	for i in 40:
		var mx := float((i * 53) % W)
		var my := 104.0 + float((i * 31) % 62)
		draw_rect(Rect2(mx, my, 3, 1), Color("#4a3a2a"))
	# fires burning nearby
	for f in [[24.0, 112.0], [230.0, 116.0], [130.0, 106.0]]:
		draw_circle(Vector2(f[0], f[1] - 4), 12.0 + sin(t * 13.0 + f[0]), Color(1, 0.5, 0.1, 0.12))
		for k in 4:
			var fh := 7.0 + sin(t * 14.0 + k * 1.9 + f[0]) * 3.0
			var fx2: float = f[0] - 6 + k * 4
			_poly([Vector2(fx2 - 2, f[1]), Vector2(fx2, f[1] - fh), Vector2(fx2 + 2, f[1])], Color("#f06020"))
			_poly([Vector2(fx2 - 1, f[1]), Vector2(fx2, f[1] - fh * 0.5), Vector2(fx2 + 1, f[1])], Color("#ffd050"))
		draw_rect(Rect2(f[0] - 7, f[1], 14, 2), Color("#3a2a1a"))
	# stray arrows in the ground
	for a in [[60.0, 130.0], [196.0, 124.0], [110.0, 160.0], [160.0, 150.0]]:
		draw_line(Vector2(a[0], a[1]), Vector2(a[0] + 3, a[1] - 7), Color("#5a4a3a"), 1.0)
		draw_rect(Rect2(a[0] + 2, a[1] - 8, 2, 2), Color("#e8e8e8"))
	# embers and dust
	for i in 16:
		var ey := 180.0 - fmod(i * 37.0 + t * (14.0 + (i % 4) * 5.0), 190.0)
		var ex := float((i * 53) % W) + sin(t * 2.0 + i) * 4.0
		draw_rect(Rect2(roundf(ex), roundf(ey), 1, 1), Color(1, 0.6, 0.2, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.25, 0.2, 0.1, 0.2))


# ---- bifrost: a rainbow bridge across the cosmos toward a golden hall

func _bg_bifrost() -> void:
	_sky(["#06061a", "#0a0a24", "#100e30", "#16123a", "#1c1644", "#221a4c", "#281e54", "#2e225a"])
	_stars(70, 96.0)
	# nebulae
	_ellipse(Vector2(60, 30), 50.0, 14.0, Color(0.6, 0.2, 0.7, 0.15))
	_ellipse(Vector2(200, 46), 60.0, 12.0, Color(0.2, 0.5, 0.8, 0.15))
	_ellipse(Vector2(120, 20), 30.0, 8.0, Color(0.9, 0.4, 0.6, 0.10))
	# a ringed world
	draw_circle(Vector2(40, 56), 12.0, Color("#6a8ac8"))
	draw_circle(Vector2(36, 52), 6.0, Color("#8aa8e0"))
	draw_arc(Vector2(40, 56), 18.0, -0.3, PI + 0.3, 20, Color(0.8, 0.8, 1.0, 0.6), 1.0)
	# the golden hall on its floating crag
	var hx := 196.0
	var hb := 70.0 + sin(t * 0.6) * 2.0
	draw_circle(Vector2(hx, hb - 12), 30.0, Color(1, 0.85, 0.4, 0.10))
	_poly([Vector2(hx - 24, hb), Vector2(hx + 24, hb), Vector2(hx + 10, hb + 14), Vector2(hx, hb + 22), Vector2(hx - 14, hb + 12)], Color("#3a3050"))
	draw_rect(Rect2(hx - 20, hb - 12, 40, 12), Color("#d8a830"))
	_poly([Vector2(hx - 24, hb - 12), Vector2(hx, hb - 28), Vector2(hx + 24, hb - 12)], Color("#f0c848"))
	for k in 5:
		draw_rect(Rect2(hx - 17 + k * 8, hb - 11, 2, 11), Color("#a87a20"))
	draw_rect(Rect2(hx - 2, hb - 36, 4, 10), Color("#f0c848"))
	_poly([Vector2(hx - 3, hb - 36), Vector2(hx, hb - 42), Vector2(hx + 3, hb - 36)], Color("#fff0a0"))
	# the bridge arcing off into the distance
	var rb := [Color("#e04040"), Color("#f09030"), Color("#f0e040"), Color("#50c050"), Color("#4080e0"), Color("#9050d0")]
	for k in 6:
		draw_arc(Vector2(150, 140), 70.0 - k * 2.0, PI * 1.12, PI * 1.62, 24, rb[k], 2.0)
	# bridge deck: rainbow lanes in perspective
	var lanes := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 180.0]
	for i in 6:
		var y0: float = lanes[i]
		var y1: float = lanes[i + 1]
		draw_rect(Rect2(-8, y0, W + 16, y1 - y0), rb[i])
		draw_rect(Rect2(-8, y0, W + 16, 1), Color(rb[i]).lightened(0.35))
	draw_rect(Rect2(-8, 100, W + 16, 180), Color(0.1, 0.1, 0.2, 0.25))
	# shimmer running along the lanes
	for i in 24:
		var lx := fmod(i * 37.0 + t * (40.0 + (i % 3) * 15.0), W + 40.0) - 20.0
		var ly: float = lanes[i % 6] + 2.0 + float(i % 2)
		draw_rect(Rect2(roundf(lx), ly, 8, 1), Color(1, 1, 1, 0.55))
	for i in 12:
		var tw := sin(t * 3.0 + i * 1.7)
		if tw > 0.6:
			var sx := float((i * 83) % W)
			var sy := 104.0 + float((i * 37) % 60)
			draw_rect(Rect2(sx - 1, sy, 3, 1), Color.WHITE)
			draw_rect(Rect2(sx, sy - 1, 1, 3), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 1, 1, 0.08))


# ---- valhalla: a vast mead hall, shield-lined walls, long tables, a fire pit

func _bg_valhalla() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#4a2e1a"))
	for x in range(-8, W + 8, 6):
		draw_rect(Rect2(x, 30, 1, 72), Color("#3a2212"))
	# roof of spears and beams
	_poly([Vector2(-8, -8), Vector2(264, -8), Vector2(264, 30), Vector2(-8, 30)], Color("#2e1c10"))
	for k in 12:
		var sx := -8.0 + k * 24.0
		draw_line(Vector2(sx, 28), Vector2(128 + (sx - 128) * 0.3, -8), Color("#5a3a20"), 2.0)
	for k in 30:
		var sx := float(k * 9) - 4.0
		draw_line(Vector2(sx, 6 + (k % 2) * 4), Vector2(sx + 6, 6 + (k % 2) * 4), Color("#8a8a90"), 1.0)
		_poly([Vector2(sx + 6, 5 + (k % 2) * 4), Vector2(sx + 9, 6 + (k % 2) * 4), Vector2(sx + 6, 7 + (k % 2) * 4)], Color("#c0c0c8"))
	draw_rect(Rect2(-8, 26, W + 16, 5), Color("#6a4428"))
	# carved pillars
	for px in [0.0, 84.0, 172.0, 256.0]:
		draw_rect(Rect2(px - 6, 26, 12, 76), Color("#6a4428"))
		draw_rect(Rect2(px - 6, 26, 3, 76), Color("#8a5e38"))
		for k in 5:
			draw_rect(Rect2(px - 4, 36 + k * 14, 8, 2), Color("#c8a040"))
	# shields along the walls
	var sc := [Color("#a82a2a"), Color("#2a4a8a"), Color("#c8a040"), Color("#2a6a3a"), Color("#e8e0d0")]
	for k in 12:
		var sx := 14.0 + k * 21.0
		if absf(sx - 84.0) < 9.0 or absf(sx - 172.0) < 9.0:
			continue
		draw_circle(Vector2(sx, 44), 8.0, sc[k % sc.size()])
		draw_arc(Vector2(sx, 44), 8.0, 0.0, TAU, 16, Color("#5a4a3a"), 1.0)
		draw_line(Vector2(sx - 7, 44), Vector2(sx + 7, 44), sc[(k + 2) % sc.size()], 1.0)
		draw_line(Vector2(sx, 37), Vector2(sx, 51), sc[(k + 2) % sc.size()], 1.0)
		draw_circle(Vector2(sx, 44), 2.0, Color("#a8a8b0"))
	# raven banners
	for bx in [42.0, 214.0]:
		_poly([Vector2(bx - 8, 58), Vector2(bx + 8, 58), Vector2(bx + 8, 84), Vector2(bx, 80), Vector2(bx - 8, 84)], Color("#8a2020"))
		_poly([Vector2(bx - 5, 70), Vector2(bx, 64), Vector2(bx + 5, 68), Vector2(bx + 2, 70), Vector2(bx + 5, 76), Vector2(bx, 72)], Color("#1a1a1a"))
	# long feasting tables with tankards and a roast
	for tb in [[22.0, 64.0], [168.0, 214.0]]:
		draw_rect(Rect2(tb[0], 88, tb[1] - tb[0] + 40, 4), Color("#8a5a30"))
		draw_rect(Rect2(tb[0] + 2, 92, 3, 10), Color("#5a3a1a"))
		draw_rect(Rect2(tb[1] + 34, 92, 3, 10), Color("#5a3a1a"))
		for k in 5:
			var mx: float = tb[0] + 4 + k * 9
			draw_rect(Rect2(mx, 83, 4, 5), Color("#a8a8b0"))
			draw_rect(Rect2(mx, 82, 4, 1), Color("#f8f0e0"))
	_ellipse(Vector2(56, 85), 6.0, 3.0, Color("#a8602a"))
	draw_rect(Rect2(60, 83, 4, 1), Color("#e8e0d0"))
	# central fire pit with a warm glow
	_floor([["#6a4a2c", 6], ["#644428", 8], ["#5e3e24", 10], ["#583820", 12], ["#52321c", 14], ["#4c2c18", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 20.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#3a2212"), 1.0)
	draw_circle(Vector2(128, 100), 40.0 + sin(t * 11.0) * 1.5, Color(1, 0.6, 0.2, 0.12))
	_ellipse(Vector2(128, 104), 22.0, 4.0, Color("#5a5050"))
	_ellipse(Vector2(128, 104), 18.0, 3.0, Color("#2a1a10"))
	for k in 7:
		var fh := 12.0 + sin(t * 13.0 + k * 1.9) * 5.0
		var fx2 := 112.0 + k * 5.3
		_poly([Vector2(fx2 - 3, 104), Vector2(fx2 + sin(t * 9.0 + k) * 1.5, 104 - fh), Vector2(fx2 + 3, 104)], Color("#f06020"))
		_poly([Vector2(fx2 - 1.5, 104), Vector2(fx2, 104 - fh * 0.55), Vector2(fx2 + 1.5, 104)], Color("#ffd050"))
	for i in 10:
		var ey := 104.0 - fmod(i * 13.0 + t * 20.0, 70.0)
		var ex := 120.0 + float((i * 7) % 16) + sin(t * 2.0 + i) * 3.0
		draw_rect(Rect2(roundf(ex), roundf(ey), 1, 1), Color(1, 0.7, 0.3, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.15, 0.05, 0.15))


# ---- dojo: shoji screens open onto a garden, tatami, a scroll, a weapon rack

func _bg_dojo() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#8a6a48"))
	# open screens in the middle, showing the garden
	draw_rect(Rect2(88, 18, 80, 82), Color("#9cc4e0"))
	_poly([Vector2(88, 70), Vector2(120, 60), Vector2(168, 66), Vector2(168, 100), Vector2(88, 100)], Color("#5a9a5a"))
	_leafytree(150.0, 86.0, 40.0, Color("#4a3020"), [Color("#d04a30"), Color("#e06a3a"), Color("#b83a28")])
	for k in 4:
		var bx := 96.0 + k * 6.0
		for j in 40:
			var by := 98.0 - j * 2.0
			var off := roundf(sin(t * 0.8 + k) * (j / 40.0) * (j / 40.0) * 2.0)
			draw_rect(Rect2(bx + off, by, 2, 2), Color("#4a8a4a") if j % 8 else Color("#6aaa5a"))
	_ellipse(Vector2(128, 96), 10.0, 2.0, Color("#6a8aaa"))
	# closed shoji panels either side
	for x0 in [-8.0, 168.0]:
		draw_rect(Rect2(x0, 18, 96, 82), Color("#f0e8d4"))
		for x in range(int(x0), int(x0) + 97, 12):
			draw_rect(Rect2(x, 18, 1, 82), Color("#6a4a2c"))
		for yy in range(18, 100, 10):
			draw_rect(Rect2(x0, yy, 96, 1), Color("#6a4a2c"))
		draw_rect(Rect2(x0 + 47, 18, 2, 82), Color("#5a3a20"))
	# beams and a hanging scroll
	draw_rect(Rect2(-8, 12, W + 16, 6), Color("#5a3a20"))
	draw_rect(Rect2(-8, 12, W + 16, 1), Color("#7a5434"))
	draw_rect(Rect2(-8, -8, W + 16, 20), Color("#6a4a2c"))
	for x in [0.0, 88.0, 168.0, 256.0]:
		draw_rect(Rect2(x - 4, 12, 8, 92), Color("#5a3a20"))
		draw_rect(Rect2(x - 4, 12, 2, 92), Color("#7a5434"))
	draw_rect(Rect2(40, 26, 16, 38), Color("#f4eedc"))
	draw_rect(Rect2(39, 24, 18, 3), Color("#3a2a1a"))
	draw_rect(Rect2(39, 63, 18, 3), Color("#3a2a1a"))
	draw_rect(Rect2(46, 30, 3, 10), Color("#1a1a1a"))
	draw_rect(Rect2(43, 33, 9, 2), Color("#1a1a1a"))
	draw_rect(Rect2(44, 44, 8, 2), Color("#1a1a1a"))
	draw_rect(Rect2(47, 46, 2, 10), Color("#1a1a1a"))
	draw_rect(Rect2(50, 54, 2, 2), Color("#c03030"))
	# weapon rack of wooden practice swords
	draw_rect(Rect2(196, 50, 40, 3), Color("#5a3a20"))
	draw_rect(Rect2(196, 70, 40, 3), Color("#5a3a20"))
	for k in 4:
		var wx := 200.0 + k * 10.0
		draw_rect(Rect2(wx, 40, 2, 40), Color("#c8a070"))
		draw_rect(Rect2(wx - 1, 66, 4, 1), Color("#3a2a1a"))
	# incense smoke
	draw_rect(Rect2(126, 96, 4, 4), Color("#4a3a2a"))
	for k in 18:
		var sy := 94.0 - k * 2.0
		var sx := roundf(128.0 + sin(t * 1.5 + k * 0.3) * (k * 0.25))
		draw_rect(Rect2(sx, sy, 1, 2), Color(0.9, 0.9, 0.9, 0.5 - k * 0.025))
	# tatami floor
	_floor([["#c8bc80", 6], ["#c2b67a", 8], ["#bcb074", 10], ["#b6aa6e", 12], ["#b0a468", 14], ["#aa9e62", 30]])
	var y := 100.0
	var r := 0
	for hv in [6, 8, 10, 12, 14, 30]:
		var h: int = hv
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#3a4a2a"))
		var s0 := 0.45 + 0.55 * (y - 100.0) / 80.0
		var s1 := 0.45 + 0.55 * (y + h - 100.0) / 80.0
		for i in range(-8, 9):
			var a := 128.0 + i * 40.0 + (20.0 if r % 2 else 0.0)
			draw_line(Vector2(128 + (a - 128) * s0, y), Vector2(128 + (a - 128) * s1, y + h), Color("#3a4a2a"), 1.0)
		for k in range(2, h, 2):
			draw_rect(Rect2(-8, y + k, W + 16, 1), Color(0, 0, 0, 0.04))
		y += h
		r += 1
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.25, 0.1, 0.12))


## A hanging rope/vine, drawn pixel by pixel so it sways without gaps.
func _vine(x: float, top: float, ln: int, col: Color, leaf: Color, phase: float) -> void:
	var sw := sin(t * 1.1 + phase) * 2.0
	for j in ln:
		var px := roundf(x + sw * float(j * j) / float(ln * ln))
		draw_rect(Rect2(px, top + j, 1, 1), col)
		if j % 5 == 4:
			draw_rect(Rect2(px + (1.0 if (j / 5) % 2 == 0 else -2.0), top + j, 2, 1), leaf)


# ---- jungle: giant trunks, lianas, big leaves, a waterfall, parrots

func _bg_jungle() -> void:
	_sky(["#5a9a8a", "#62a290", "#6aaa96", "#74b09c", "#7eb6a0", "#88baa4", "#92bea6", "#9cc2a8"])
	# distant canopy layers
	for i in 22:
		var x := -8.0 + i * 13.0
		draw_circle(Vector2(x, 60.0 + float((i * 5) % 8)), 14.0, Color("#4a8a6a"))
	draw_rect(Rect2(-8, 62, W + 16, 40), Color("#4a8a6a"))
	# waterfall down a cliff in the gap
	_poly([Vector2(150, 40), Vector2(196, 40), Vector2(200, 100), Vector2(146, 100)], Color("#5a7060"))
	draw_rect(Rect2(164, 40, 16, 60), Color("#a8d8f0"))
	for i in 10:
		var wy := 40.0 + fmod(i * 7.0 + t * 50.0, 60.0)
		draw_rect(Rect2(165 + (i % 4) * 4, roundf(wy), 1, 5), Color.WHITE)
	_ellipse(Vector2(172, 100), 16.0, 3.0, Color(1, 1, 1, 0.6))
	for i in 18:
		var x := -8.0 + i * 15.0
		draw_circle(Vector2(x, 84.0 + float((i * 7) % 6)), 12.0, Color("#2e6a44"))
		draw_circle(Vector2(x - 3, 80.0 + float((i * 7) % 6)), 6.0, Color("#3e7a50"))
	# giant trunks with buttress roots
	for tr in [[40.0, 14.0], [226.0, 16.0]]:
		var tx: float = tr[0]
		var tw: float = tr[1]
		draw_rect(Rect2(tx - tw * 0.5, -8, tw, 112), Color("#5a4a34"))
		draw_rect(Rect2(tx - tw * 0.5 + 2, -8, 3, 112), Color("#7a6648"))
		_poly([Vector2(tx - tw * 0.5 - 12, 104), Vector2(tx - tw * 0.5, 80), Vector2(tx - tw * 0.5, 104)], Color("#4a3c2a"))
		_poly([Vector2(tx + tw * 0.5 + 12, 104), Vector2(tx + tw * 0.5, 80), Vector2(tx + tw * 0.5, 104)], Color("#4a3c2a"))
		for k in 4:
			draw_rect(Rect2(tx - tw * 0.5, 10 + k * 22, tw, 2), Color("#3a7a3a"))
	_floor([["#4a7a34", 6], ["#447030", 8], ["#3e662c", 10], ["#385c28", 12], ["#325224", 14], ["#2c4820", 30]])
	# undergrowth: big leaves and flowers
	for i in 16:
		var lx := float((i * 37) % W)
		var ly := 104.0 + float((i * 13) % 10)
		var sw := roundf(sin(t * 1.2 + i) * 1.0)
		_poly([Vector2(lx, ly), Vector2(lx - 8 + sw, ly - 6), Vector2(lx - 2 + sw, ly - 10), Vector2(lx + 4 + sw, ly - 4)], Color("#3a8a3a") if i % 2 else Color("#2e7a34"))
	for fl in [[24.0, 106.0], [96.0, 108.0], [200.0, 104.0], [140.0, 112.0]]:
		draw_rect(Rect2(fl[0] - 2, fl[1] - 1, 5, 3), Color("#e03a5a"))
		draw_rect(Rect2(fl[0], fl[1], 1, 1), Color("#f0d040"))
	for i in 30:
		var gx := float((i * 53) % W)
		var gy := 116.0 + float((i * 37) % 50)
		draw_rect(Rect2(gx, gy, 1, 2), Color("#1e4a1a"))
		draw_rect(Rect2(gx + 2, gy, 1, 2), Color("#1e4a1a"))
	# canopy overhead and lianas
	for i in 24:
		var x := -10.0 + i * 12.0
		draw_circle(Vector2(x, float((i * 11) % 8)), 12.0, Color("#1e4a2a"))
		draw_circle(Vector2(x + 4, 4.0 + float((i * 7) % 6)), 7.0, Color("#2e6038"))
	for v in [[18.0, 40], [64.0, 54], [100.0, 30], [152.0, 46], [206.0, 36], [246.0, 60]]:
		_vine(v[0], 6.0, v[1], Color("#3a6a2a"), Color("#5aa04a"), v[0])
	# parrots flitting across
	for i in 2:
		var px := fmod(i * 140.0 + t * (26.0 + i * 8.0), W + 40.0) - 20.0
		var py := 30.0 + i * 18.0 + roundf(sin(t * 3.0 + i) * 3.0)
		var wf := 2.0 if sin(t * 12.0 + i) > 0.0 else -1.0
		var pc := Color("#e03030") if i == 0 else Color("#3080e0")
		draw_rect(Rect2(roundf(px), py, 5, 2), pc)
		draw_rect(Rect2(roundf(px) + 5, py, 2, 2), Color("#f0d040"))
		draw_rect(Rect2(roundf(px) + 1, py - wf, 3, 1), pc.darkened(0.2))
		draw_rect(Rect2(roundf(px) - 3, py + 1, 3, 1), pc)
	# fireflies of pollen in the green light
	for i in 10:
		var mx := float((i * 59) % W) + roundf(sin(t * 0.6 + i) * 6.0)
		var my := 60.0 + fmod(i * 23.0 + t * 2.0, 80.0)
		draw_rect(Rect2(mx, roundf(my), 1, 1), Color(1, 1, 0.7, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.2, 0.05, 0.2))


# ---- ice palace: crystal pillars, a snowflake window, icicle chandelier

func _bg_icepalace() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#a8cce8"))
	for row in 11:
		var yy := -2 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#88b0d4"))
		for x in range(-8 + (row % 2) * 14, W + 8, 28):
			draw_rect(Rect2(x, yy, 1, 10), Color("#88b0d4"))
			draw_rect(Rect2(x + 2, yy + 2, 6, 1), Color("#d4ecfc"))
	# snowflake rose window
	var c := Vector2(128, 36)
	draw_circle(c, 22.0, Color("#e8f6ff"))
	draw_circle(c, 20.0, Color("#6aa0d8"))
	draw_circle(c, 30.0 + sin(t * 1.5) * 2.0, Color(0.8, 0.95, 1.0, 0.12))
	for k in 6:
		var a := TAU * k / 6.0 + t * 0.1
		var d := Vector2(cos(a), sin(a))
		draw_line(c, c + d * 18.0, Color.WHITE, 2.0)
		var m := c + d * 11.0
		draw_line(m, m + d.rotated(0.7) * 5.0, Color.WHITE, 1.0)
		draw_line(m, m + d.rotated(-0.7) * 5.0, Color.WHITE, 1.0)
	draw_circle(c, 3.0, Color.WHITE)
	_poly([Vector2(110, 40), Vector2(146, 40), Vector2(176, 150), Vector2(80, 150)], Color(0.85, 0.95, 1.0, 0.08))
	# translucent ice pillars
	for px in [20.0, 76.0, 180.0, 236.0]:
		_poly([Vector2(px - 9, 104), Vector2(px - 7, 0), Vector2(px + 7, 0), Vector2(px + 9, 104)], Color(0.75, 0.9, 1.0, 0.75))
		_poly([Vector2(px - 7, 104), Vector2(px - 5, 0), Vector2(px - 2, 0), Vector2(px - 3, 104)], Color(1, 1, 1, 0.55))
		_poly([Vector2(px + 4, 104), Vector2(px + 5, 0), Vector2(px + 7, 0), Vector2(px + 9, 104)], Color(0.45, 0.65, 0.9, 0.5))
		_poly([Vector2(px - 12, 0), Vector2(px + 12, 0), Vector2(px + 8, 6), Vector2(px - 8, 6)], Color("#e8f6ff"))
		_poly([Vector2(px - 12, 104), Vector2(px + 12, 104), Vector2(px + 9, 96), Vector2(px - 9, 96)], Color("#d4ecfc"))
	# icicles along the top and the chandelier
	for i in 32:
		var ix := float(i * 8 + (i * 5) % 4) - 4.0
		var ln := 4.0 + float((i * 7) % 8)
		_poly([Vector2(ix - 2, -2), Vector2(ix + 2, -2), Vector2(ix, ln)], Color("#e8f6ff"))
	for ch in [48.0, 208.0]:
		var sw := roundf(sin(t * 1.0 + ch) * 1.0)
		draw_rect(Rect2(ch, -8, 1, 22), Color("#d4ecfc"))
		_ellipse(Vector2(ch + sw, 16), 12.0, 3.0, Color("#e8f6ff"))
		for k in 5:
			var kx: float = ch + sw - 10 + k * 5
			_poly([Vector2(kx - 1.5, 17), Vector2(kx + 1.5, 17), Vector2(kx, 25 + (k % 2) * 3)], Color("#c8e8ff"))
		draw_circle(Vector2(ch + sw, 18), 12.0, Color(0.7, 0.9, 1.0, 0.15 + 0.05 * sin(t * 2.0 + ch)))
	# polished ice floor with reflections
	_floor([["#c4e0f4", 6], ["#b8d8f0", 8], ["#acd0ec", 10], ["#a0c6e6", 12], ["#94bce0", 14], ["#88b2da", 30]])
	for px in [20.0, 76.0, 180.0, 236.0]:
		_poly([Vector2(px - 8, 104), Vector2(px + 8, 104), Vector2(px + 10, 134), Vector2(px - 10, 134)], Color(1, 1, 1, 0.15))
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#d8eefc"))
	for i in range(-10, 11):
		var xb := 128.0 + i * 30.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#d8eefc"), 1.0)
	_poly([Vector2(116, 104), Vector2(140, 104), Vector2(164, 180), Vector2(92, 180)], Color("#4a7ac0"))
	draw_line(Vector2(118, 104), Vector2(96, 180), Color("#e8f6ff"), 1.0)
	draw_line(Vector2(138, 104), Vector2(160, 180), Color("#e8f6ff"), 1.0)
	# drifting glitter
	for i in 26:
		var gy := fmod(i * 37.0 + t * (8.0 + (i % 4) * 3.0), 180.0)
		var gx := float((i * 61) % W) + roundf(sin(t + i) * 3.0)
		if sin(t * 4.0 + i * 2.1) > 0.0:
			draw_rect(Rect2(gx, roundf(gy), 1, 1), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.6, 0.85, 0.2))


# ---- haunted mansion: torn wallpaper, lightning, watching portraits, ghosts

func _bg_haunted() -> void:
	var bolt := fmod(t, 6.0)
	var lit := 1.0 if (bolt < 0.08 or (bolt > 0.16 and bolt < 0.22)) else 0.0
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3a2a40"))
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, -8, 1, 74), Color("#2e2034"))
		for yy in range(0, 66, 14):
			_poly([Vector2(x + 5, yy), Vector2(x + 7, yy + 3), Vector2(x + 5, yy + 6), Vector2(x + 3, yy + 3)], Color("#46344c"))
	# peeling wallpaper patches
	for pp in [[34.0, 20.0], [150.0, 46.0], [220.0, 14.0]]:
		_poly([Vector2(pp[0], pp[1]), Vector2(pp[0] + 12, pp[1] + 2), Vector2(pp[0] + 9, pp[1] + 14), Vector2(pp[0] + 2, pp[1] + 10)], Color("#5a4a44"))
	draw_rect(Rect2(-8, 66, W + 16, 36), Color("#3a281c"))
	draw_rect(Rect2(-8, 66, W + 16, 2), Color("#5a4030"))
	for x in range(-4, W + 8, 22):
		draw_rect(Rect2(x + 3, 72, 16, 24), Color("#2e2014"))
	# tall window with the storm outside
	var wx := 128.0
	draw_rect(Rect2(wx - 18, 8, 36, 56), Color("#2a1a20"))
	var sky := Color("#1a2238").lerp(Color("#d8e0ff"), lit)
	draw_rect(Rect2(wx - 15, 11, 30, 52), sky)
	if lit > 0.0:
		draw_polyline(PackedVector2Array([Vector2(wx + 4, 11), Vector2(wx - 2, 24), Vector2(wx + 3, 28), Vector2(wx - 4, 44)]), Color.WHITE, 1.0)
	_poly([Vector2(wx - 15, 63), Vector2(wx - 15, 40), Vector2(wx - 6, 50), Vector2(wx - 10, 63)], Color("#0e0a10"))
	draw_rect(Rect2(wx - 1, 11, 2, 52), Color("#2a1a20"))
	draw_rect(Rect2(wx - 15, 36, 30, 2), Color("#2a1a20"))
	_poly([Vector2(wx + 4, 13), Vector2(wx + 12, 20), Vector2(wx + 6, 22)], Color(0, 0, 0, 0.5))
	# torn curtains
	for side in [-1.0, 1.0]:
		var cx: float = wx + side * 20.0
		var sw := roundf(sin(t * 0.9 + side) * 1.0)
		_poly([Vector2(cx - 5, 6), Vector2(cx + 5, 6), Vector2(cx + 4 + sw, 50), Vector2(cx + 1 + sw, 44), Vector2(cx - 2 + sw, 56), Vector2(cx - 5 + sw, 48)], Color("#5a1a2a"))
	# portraits whose eyes follow the fighters
	for pr in [[44.0, 22.0], [212.0, 22.0]]:
		var px: float = pr[0]
		var py: float = pr[1]
		draw_rect(Rect2(px - 12, py - 2, 24, 30), Color("#8a6a2a"))
		draw_rect(Rect2(px - 10, py, 20, 26), Color("#1e1a1a"))
		draw_rect(Rect2(px - 7, py + 14, 14, 12), Color("#2a2030"))
		draw_circle(Vector2(px, py + 9), 5.0, Color("#a89880"))
		var look := roundf(sin(t * 0.7) * 1.0)
		draw_rect(Rect2(px - 3 + look, py + 8, 1, 1), Color("#e03030"))
		draw_rect(Rect2(px + 2 + look, py + 8, 1, 1), Color("#e03030"))
		draw_line(Vector2(px - 8, py + 2), Vector2(px - 2, py + 12), Color("#6a5a4a"), 1.0)
	# suit of armor in the corner
	draw_rect(Rect2(232, 56, 10, 30), Color("#7a7a84"))
	draw_circle(Vector2(237, 52), 5.0, Color("#8a8a94"))
	draw_rect(Rect2(234, 51, 6, 1), Color("#1a1a20"))
	draw_rect(Rect2(233, 86, 3, 16), Color("#6a6a74"))
	draw_rect(Rect2(238, 86, 3, 16), Color("#6a6a74"))
	draw_line(Vector2(246, 40), Vector2(246, 102), Color("#5a4a3a"), 1.0)
	_poly([Vector2(243, 40), Vector2(246, 34), Vector2(249, 40)], Color("#9a9aa4"))
	# swaying broken chandelier
	var sw2 := sin(t * 0.8) * 0.12
	var top := Vector2(70, -8)
	var hang := top + Vector2(sin(sw2), cos(sw2)) * 26.0
	draw_line(top, hang, Color("#3a3030"), 1.0)
	_ellipse(hang, 10.0, 2.0, Color("#6a5a3a"))
	for k in 3:
		var kx := hang.x - 7 + k * 7
		draw_rect(Rect2(roundf(kx), hang.y - 4, 1, 3), Color("#d8d0b8"))
		draw_circle(Vector2(roundf(kx) + 0.5, hang.y - 5), 1.3, Color("#70f0a0"))
	draw_circle(hang, 12.0, Color(0.4, 1.0, 0.6, 0.08))
	_floor([["#4a3628", 6], ["#443024", 8], ["#3e2a20", 10], ["#38241c", 12], ["#321e18", 14], ["#2c1a14", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 18.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#20140e"), 1.0)
	# a broken floorboard and dust
	_poly([Vector2(176, 116), Vector2(190, 116), Vector2(194, 126), Vector2(180, 126)], Color("#0e0806"))
	draw_line(Vector2(176, 116), Vector2(184, 112), Color("#5a4030"), 2.0)
	# ghosts drifting
	for i in 2:
		var gx := fmod(i * 130.0 + t * (8.0 + i * 3.0), W + 60.0) - 30.0
		var gy := 40.0 + i * 30.0 + sin(t * 1.4 + i) * 6.0
		var a := 0.25 + 0.15 * sin(t * 2.0 + i)
		var gc := Color(0.85, 0.95, 1.0, a)
		draw_circle(Vector2(gx, gy), 7.0, gc)
		draw_rect(Rect2(gx - 7, gy, 14, 8), gc)
		for k in 3:
			var wv := roundf(sin(t * 6.0 + k + i) * 1.0)
			_poly([Vector2(gx - 7 + k * 5, gy + 8), Vector2(gx - 2 + k * 5, gy + 8), Vector2(gx - 4.5 + k * 5 + wv, gy + 12)], gc)
		draw_rect(Rect2(gx - 3, gy - 2, 2, 2), Color(0.1, 0.1, 0.2, a * 2.0))
		draw_rect(Rect2(gx + 1, gy - 2, 2, 2), Color(0.1, 0.1, 0.2, a * 2.0))
	if lit > 0.0:
		draw_rect(Rect2(-8, -8, W + 16, 190), Color(0.8, 0.85, 1.0, 0.18))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.2))


# ---- train roof: fighting atop a speeding train, scenery rushing past

func _bg_traintop() -> void:
	_sky(["#3a6cb8", "#4678c0", "#5486c8", "#6494d0", "#76a2d8", "#8ab2de", "#a0c0e4", "#b6cee8"])
	for i in 4:
		var cx := fmod(i * 83.0 - t * 6.0, W + 80.0)
		if cx < 0.0:
			cx += W + 80.0
		cx -= 40.0
		for j in 3:
			draw_circle(Vector2(cx + j * 8.0, 18.0 + i * 12.0), 6.0 - absf(j - 1) * 1.5, Color("#f4f8ff"))
	# parallax: far mountains slow, hills faster, poles and trees fastest
	var o1 := fmod(t * 6.0, 64.0)
	draw_rect(Rect2(-8, 84, W + 16, 14), Color("#7a8cbc"))
	for k in 6:
		var mx := -o1 + k * 64.0
		var mh := 26.0 if k % 2 == 0 else 18.0
		_poly([Vector2(mx - 40, 96), Vector2(mx, 96 - mh - 10), Vector2(mx + 40, 96)], Color("#7a8cbc"))
		_poly([Vector2(mx, 96 - mh - 10), Vector2(mx + 40, 96), Vector2(mx + 8, 96)], Color("#6a7aac"))
	var o2 := fmod(t * 30.0, 80.0)
	for k in 6:
		draw_circle(Vector2(-o2 + k * 80.0 - 20.0, 104.0), 26.0, Color("#5a9a5a"))
	draw_rect(Rect2(-8, 100, W + 16, 40), Color("#5a9a5a"))
	# ground rushing by
	_floor([["#6aaa5a", 6], ["#62a054", 8], ["#5a964e", 10], ["#528c48", 12], ["#4a8242", 14], ["#42783c", 30]])
	var o3 := fmod(t * 160.0, 64.0)
	for k in 7:
		var gx := -o3 + k * 64.0 - 16.0
		draw_line(Vector2(gx, 118), Vector2(gx + 20, 118), Color("#7aba6a"), 1.0)
		draw_line(Vector2(gx + 30, 126), Vector2(gx + 54, 126), Color("#3a703a"), 1.0)
	var o4 := fmod(t * 260.0, 140.0)
	for k in 3:
		var px := -o4 + k * 140.0
		draw_rect(Rect2(px, 72, 3, 60), Color("#5a4028"))
		draw_rect(Rect2(px - 8, 76, 19, 2), Color("#5a4028"))
	draw_line(Vector2(-8, 78), Vector2(W + 8, 80), Color("#2a2a30"), 1.0)
	# smoke streaming back from the engine
	for k in 8:
		var ph := fmod(t * 1.2 + k / 8.0, 1.0)
		draw_circle(Vector2(W + 10 - ph * 300.0, 110 - ph * 50.0 - sin(ph * 6.0) * 4.0), 5.0 + ph * 12.0, Color(0.9, 0.9, 0.92, 0.55 * (1.0 - ph)))
	# speed lines
	for i in 8:
		var wx := fmod(i * 53.0 - t * 400.0, W + 60.0)
		if wx < 0.0:
			wx += W + 60.0
		draw_line(Vector2(wx - 30, 30.0 + float((i * 17) % 90)), Vector2(wx - 10, 30.0 + float((i * 17) % 90)), Color(1, 1, 1, 0.45), 1.0)
	# the car roof the fighters stand on, and the gap to the next car
	var bump := roundf(sin(t * 18.0) * 0.5)
	draw_rect(Rect2(-8, 146 + bump, 220, 6), Color("#5a2a2a"))
	_poly([Vector2(-8, 144 + bump), Vector2(208, 144 + bump), Vector2(212, 148 + bump), Vector2(-8, 148 + bump)], Color("#7a3a3a"))
	draw_rect(Rect2(-8, 152 + bump, 220, 16), Color("#8a3030"))
	for k in 6:
		draw_rect(Rect2(6 + k * 34, 155 + bump, 18, 8), Color("#f0d890"))
	draw_rect(Rect2(212, 150, 12, 3), Color("#2a2a30"))
	draw_rect(Rect2(224, 146 - bump, W, 6), Color("#5a2a2a"))
	_poly([Vector2(222, 144 - bump), Vector2(W + 8, 144 - bump), Vector2(W + 8, 148 - bump), Vector2(220, 148 - bump)], Color("#7a3a3a"))
	draw_rect(Rect2(224, 152 - bump, W, 16), Color("#8a3030"))
	# roof walkway and a hatch
	for x in range(-6, 206, 6):
		draw_rect(Rect2(x, 145 + bump, 4, 1), Color("#a87050"))
	draw_rect(Rect2(96, 141 + bump, 20, 4), Color("#4a2020"))
	draw_rect(Rect2(96, 141 + bump, 20, 1), Color("#8a4a4a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.1))


# ---- back alley at night: brick walls, fire escapes, neon, puddles, a cat

func _bg_alley() -> void:
	_sky(["#0a0a1c", "#0e0e24", "#12122c", "#161632", "#1a1a38", "#1e1e3e", "#222244", "#26264a"])
	_stars(16, 40.0)
	# the far street glowing at the end of the alley
	draw_rect(Rect2(96, 30, 64, 72), Color("#2a2440"))
	draw_rect(Rect2(102, 40, 10, 8), Color("#f0d070"))
	draw_rect(Rect2(124, 50, 8, 8), Color("#70d0f0"))
	draw_rect(Rect2(142, 38, 10, 8), Color("#f0d070"))
	draw_rect(Rect2(96, 86, 64, 16), Color("#4a3a5a"))
	draw_circle(Vector2(128, 94), 30.0, Color(1, 0.6, 0.8, 0.10))
	# walls converging, left and right
	for side in [0, 1]:
		var pts: Array
		if side == 0:
			pts = [Vector2(-8, -8), Vector2(96, 20), Vector2(96, 102), Vector2(-8, 104)]
		else:
			pts = [Vector2(264, -8), Vector2(160, 20), Vector2(160, 102), Vector2(264, 104)]
		_poly(pts, Color("#5a3030") if side == 0 else Color("#4a2a2a"))
		for k in 16:
			var f := k / 16.0
			var y0 := -8.0 + f * 112.0
			var x0 := -8.0 if side == 0 else 264.0
			var x1 := 96.0 if side == 0 else 160.0
			var y1 := 20.0 + f * 82.0
			draw_line(Vector2(x0, y0), Vector2(x1, y1), Color("#3a1e1e"), 1.0)
	# fire escape on the left wall
	for k in 3:
		var fy := 20.0 + k * 26.0
		draw_line(Vector2(4, fy + 2), Vector2(70, fy + 16), Color("#2a2a30"), 2.0)
		draw_line(Vector2(4, fy - 6), Vector2(70, fy + 8), Color("#2a2a30"), 1.0)
		for j in 6:
			var rx := 8.0 + j * 12.0
			draw_line(Vector2(rx, fy - 5 + j * 2.6), Vector2(rx, fy + 3 + j * 2.6), Color("#2a2a30"), 1.0)
	# windows, one lit, on the right
	for wn in [[200.0, 30.0, true], [230.0, 24.0, false], [196.0, 62.0, false], [228.0, 60.0, true]]:
		var c := Color("#f0c870") if wn[2] else Color("#1a1a28")
		_poly([Vector2(wn[0], wn[1]), Vector2(wn[0] + 14, wn[1] - 3), Vector2(wn[0] + 14, wn[1] + 13), Vector2(wn[0], wn[1] + 15)], c)
	# neon sign, flickering
	var on := sin(t * 23.0) > -0.85 and fmod(t, 4.0) > 0.15
	var nc := Color("#ff4aa0") if on else Color("#5a2040")
	draw_rect(Rect2(174, 32, 16, 40), Color("#1a1a24"))
	draw_rect(Rect2(174, 32, 16, 40), nc.darkened(0.4), false, 1.0)
	for k in 3:
		_text(self, "BAR"[k], Vector2(179, 35 + k * 12), 2, nc)
	if on:
		draw_circle(Vector2(182, 52), 24.0, Color(1, 0.3, 0.6, 0.12))
	# laundry line
	var pts2: Array = []
	for k in 9:
		pts2.append(Vector2(70 + k * 15.0, 16.0 + sin(PI * k / 8.0) * 8.0))
	draw_polyline(PackedVector2Array(pts2), Color("#6a6a6a"), 1.0)
	for k in [2, 4, 6]:
		var q: Vector2 = pts2[k]
		var sw := roundf(sin(t * 2.0 + k) * 1.0)
		draw_rect(Rect2(q.x - 4 + sw, q.y, 8, 9), [Color("#c8c8d8"), Color("#a84a4a"), Color("#4a6aa8")][k / 2 - 1])
	# street lamp
	draw_rect(Rect2(36, 50, 2, 54), Color("#2a2a30"))
	draw_rect(Rect2(36, 50, 10, 2), Color("#2a2a30"))
	draw_rect(Rect2(42, 52, 6, 3), Color("#ffe8a0"))
	_poly([Vector2(42, 55), Vector2(48, 55), Vector2(70, 150), Vector2(20, 150)], Color(1, 0.9, 0.6, 0.06))
	_floor([["#3a3640", 6], ["#36323c", 8], ["#322e38", 10], ["#2e2a34", 12], ["#2a2630", 14], ["#26222c", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 24.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#1e1a24"), 1.0)
	# puddles reflecting the neon
	for pd in [[150.0, 120.0, 18.0], [60.0, 160.0, 24.0]]:
		_ellipse(Vector2(pd[0], pd[1]), pd[2], 3.0, Color("#1a1a2a"))
		if on:
			draw_rect(Rect2(pd[0] - 4, pd[1] - 1, 8, 1), Color(1, 0.3, 0.6, 0.6))
		draw_rect(Rect2(pd[0] + 6, pd[1], 4, 1), Color(1, 0.9, 0.6, 0.4))
	# bins, crates and a cat
	for b in [[18.0, 100.0], [226.0, 104.0]]:
		draw_rect(Rect2(b[0] - 7, b[1] - 14, 14, 14), Color("#4a5a4a"))
		draw_rect(Rect2(b[0] - 8, b[1] - 16, 16, 3), Color("#5a6a5a"))
		for k in 3:
			draw_rect(Rect2(b[0] - 5 + k * 4, b[1] - 12, 1, 10), Color("#3a4a3a"))
	draw_rect(Rect2(194, 90, 14, 12), Color("#8a6a40"))
	draw_line(Vector2(194, 90), Vector2(208, 102), Color("#5a4428"), 1.0)
	var tail := roundf(sin(t * 2.5) * 1.5)
	draw_rect(Rect2(198, 84, 6, 6), Color("#1a1a1a"))
	draw_rect(Rect2(202, 81, 4, 4), Color("#1a1a1a"))
	draw_rect(Rect2(202, 80, 1, 1), Color("#1a1a1a"))
	draw_rect(Rect2(205, 80, 1, 1), Color("#1a1a1a"))
	draw_rect(Rect2(203, 82, 1, 1), Color("#e0e040"))
	draw_rect(Rect2(196 + tail, 81, 1, 4), Color("#1a1a1a"))
	# steam rising from a grate
	draw_rect(Rect2(120, 108, 16, 3), Color("#1a1a20"))
	for k in 4:
		var ph := fmod(t * 0.6 + k * 0.25, 1.0)
		draw_circle(Vector2(128 + sin(ph * 6.0 + k) * 3.0, 106 - ph * 30.0), 3.0 + ph * 5.0, Color(0.8, 0.8, 0.85, 0.3 * (1.0 - ph)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.2))


# ---- space station: a big viewport onto a planet, panels, consoles, blinking lights

func _bg_spacestation() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3a4250"))
	# viewport
	draw_rect(Rect2(40, 12, 176, 70), Color("#04040c"))
	for i in 40:
		var sx := fmod(i * 47.0 - t * (2.0 + (i % 3) * 2.0), 176.0)
		if sx < 0.0:
			sx += 176.0
		draw_rect(Rect2(40 + roundf(sx), 14.0 + float((i * 29) % 66), 1, 1), Color(1, 1, 1, 0.4 + (i % 3) * 0.25))
	draw_circle(Vector2(170, 96), 56.0, Color("#2a6ab8"))
	draw_circle(Vector2(162, 90), 50.0, Color("#3a80c8"))
	_ellipse(Vector2(150, 62), 22.0, 4.0, Color("#e8f0f8"))
	_ellipse(Vector2(182, 74), 18.0, 3.0, Color("#e8f0f8"))
	_ellipse(Vector2(140, 76), 14.0, 5.0, Color("#5a9a5a"))
	draw_arc(Vector2(170, 96), 57.0, PI, TAU, 40, Color(0.6, 0.85, 1.0, 0.6), 2.0)
	draw_circle(Vector2(76, 34), 6.0, Color("#b8b0a8"))
	draw_circle(Vector2(74, 33), 2.0, Color("#9a928a"))
	# frame struts over the glass
	draw_rect(Rect2(36, 8, 184, 4), Color("#6a7484"))
	draw_rect(Rect2(36, 82, 184, 6), Color("#6a7484"))
	draw_rect(Rect2(36, 8, 4, 80), Color("#6a7484"))
	draw_rect(Rect2(216, 8, 4, 80), Color("#6a7484"))
	draw_rect(Rect2(126, 12, 4, 70), Color("#5a6474"))
	draw_rect(Rect2(36, 8, 184, 1), Color("#8a94a4"))
	# side panels with lights
	for x0 in [-8.0, 222.0]:
		for k in 4:
			draw_rect(Rect2(x0 + 2, 6 + k * 24, 38, 20), Color("#4a5262"))
			draw_rect(Rect2(x0 + 2, 6 + k * 24, 38, 1), Color("#5a6474"))
			for j in 3:
				var on := sin(t * (2.0 + j) + k * 1.3 + x0) > 0.0
				var lc: Color = [Color("#40e060"), Color("#e04040"), Color("#40a0f0")][j]
				draw_rect(Rect2(x0 + 8 + j * 8, 12 + k * 24, 3, 2), lc if on else lc.darkened(0.7))
	# pipes
	draw_rect(Rect2(-8, 0, W + 16, 3), Color("#7a8494"))
	draw_rect(Rect2(-8, 92, W + 16, 3), Color("#7a8494"))
	draw_rect(Rect2(-8, 92, W + 16, 1), Color("#9aa4b4"))
	# consoles under the window
	for cx in [70.0, 186.0]:
		_poly([Vector2(cx - 20, 102), Vector2(cx - 16, 92), Vector2(cx + 16, 92), Vector2(cx + 20, 102)], Color("#5a6272"))
		draw_rect(Rect2(cx - 14, 94, 28, 4), Color("#102030"))
		for k in 6:
			var h := 1.0 + absf(sin(t * 3.0 + k + cx)) * 2.0
			draw_rect(Rect2(cx - 12 + k * 4, 98 - h, 2, h), Color("#40e0c0"))
	# grated floor
	_floor([["#5a6270", 6], ["#545c6a", 8], ["#4e5664", 10], ["#48505e", 12], ["#424a58", 14], ["#3c4452", 30]])
	for i in range(-12, 13):
		var xb := 128.0 + i * 20.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#2e3442"), 1.0)
	var y := 100.0
	for h in [6, 8, 10, 12, 14]:
		y += h
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#2e3442"))
	# guide lights running along the floor
	for k in 16:
		var on := int(t * 8.0) % 16 == k
		draw_rect(Rect2(k * 16 + 4, 104, 4, 1), Color("#60f0ff") if on else Color("#206070"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.6, 0.8, 0.08))


# ---- coral reef: sunlit shallows, coral heads, anemones, tropical fish, a turtle

func _bg_coralreef() -> void:
	_sky(["#4ad0e0", "#40c4da", "#38b8d4", "#30acce", "#28a0c8", "#2294c0", "#1c88b8", "#167cb0"])
	for x in range(-8, W + 8, 4):
		draw_rect(Rect2(x, roundf(2 + sin(x * 0.12 + t * 2.5) * 1.5), 4, 1), Color(1, 1, 1, 0.6))
	for i in 5:
		var lx := 10.0 + i * 54.0 + sin(t * 0.6 + i) * 5.0
		_poly([Vector2(lx, -8), Vector2(lx + 10, -8), Vector2(lx + 34, 150), Vector2(lx + 18, 150)], Color(1, 1, 0.9, 0.08))
	_poly([Vector2(-8, 100), Vector2(-8, 76), Vector2(40, 70), Vector2(90, 80), Vector2(150, 72), Vector2(210, 78), Vector2(264, 70), Vector2(264, 100)], Color("#2a8ab0"))
	# a sea turtle gliding by
	var tx := fmod(t * 9.0, W + 80.0) - 40.0
	var ty := 40.0 + roundf(sin(t * 0.8) * 3.0)
	_ellipse(Vector2(tx, ty), 9.0, 5.0, Color("#6a8a4a"))
	_ellipse(Vector2(tx, ty - 1), 6.0, 3.0, Color("#8aaa5a"))
	draw_circle(Vector2(tx + 10, ty), 2.5, Color("#9ab070"))
	var fl := roundf(sin(t * 3.0) * 2.0)
	_poly([Vector2(tx + 3, ty + 2), Vector2(tx + 8, ty + 6 + fl), Vector2(tx + 1, ty + 4)], Color("#9ab070"))
	_poly([Vector2(tx + 3, ty - 2), Vector2(tx + 8, ty - 6 - fl), Vector2(tx + 1, ty - 4)], Color("#9ab070"))
	_floor([["#f0e0b0", 6], ["#e8d8a6", 8], ["#e0d09c", 10], ["#d8c892", 12], ["#d0c088", 14], ["#c8b880", 30]])
	for i in 18:
		var cx := float((i * 53) % W) + roundf(sin(t * 1.5 + i) * 3.0)
		var cy := 106.0 + float((i * 31) % 58)
		draw_rect(Rect2(cx, cy, 6, 1), Color(1, 1, 1, 0.3))
	# coral heads along the back
	for cr in [[14.0, "brain"], [44.0, "stag"], [80.0, "fan"], [114.0, "brain"], [150.0, "stag"], [186.0, "fan"], [220.0, "brain"], [246.0, "stag"]]:
		var bx: float = cr[0]
		match cr[1]:
			"brain":
				_ellipse(Vector2(bx, 100), 12.0, 8.0, Color("#e8a060"))
				for k in 3:
					draw_arc(Vector2(bx, 102), 3.0 + k * 3.0, PI, TAU, 10, Color("#c87a40"), 1.0)
			"stag":
				var cc := Color("#e86aa0")
				for k in 5:
					var a := -PI * 0.85 + k * PI * 0.175
					draw_line(Vector2(bx, 104), Vector2(bx, 104) + Vector2(cos(a), sin(a)) * 14.0, cc, 2.0)
					draw_rect(Rect2(bx + cos(a) * 14.0 - 1, 104 + sin(a) * 14.0 - 1, 3, 3), Color("#f8a0c8"))
			"fan":
				var sw := roundf(sin(t * 1.2 + bx) * 1.0)
				_poly([Vector2(bx, 104), Vector2(bx - 12 + sw, 84), Vector2(bx + sw, 78), Vector2(bx + 12 + sw, 84)], Color("#a050d0"))
				for k in 5:
					draw_line(Vector2(bx, 104), Vector2(bx - 10 + k * 5 + sw, 82), Color("#c080f0"), 1.0)
	# anemones in front, tendrils swaying
	for an in [[30.0, 128.0, Color("#f06a40")], [226.0, 134.0, Color("#60e0a0")], [128.0, 110.0, Color("#f0d040")]]:
		var ax: float = an[0]
		var ay: float = an[1]
		_ellipse(Vector2(ax, ay), 5.0, 2.0, Color("#8a4a6a"))
		for k in 7:
			var base := Vector2(ax - 6 + k * 2, ay - 1)
			for j in 6:
				var off := roundf(sin(t * 2.0 + k + j * 0.4) * j * 0.4)
				draw_rect(Rect2(base.x + off, base.y - j, 1, 1), an[2])
	# a clownfish darting near the yellow anemone
	var fx2 := 128.0 + roundf(sin(t * 1.3) * 14.0)
	var fy := 100.0 + roundf(cos(t * 1.7) * 3.0)
	var fd := 1.0 if cos(t * 1.3) > 0.0 else -1.0
	_ellipse(Vector2(fx2, fy), 3.0, 2.0, Color("#f08020"))
	draw_rect(Rect2(fx2, fy - 2, 1, 4), Color.WHITE)
	_poly([Vector2(fx2 - fd * 3, fy), Vector2(fx2 - fd * 6, fy - 2), Vector2(fx2 - fd * 6, fy + 2)], Color("#f08020"))
	# schools of tropical fish
	var fcols := [Color("#f0e040"), Color("#40a0f0"), Color("#f06080")]
	for sc in 3:
		var dir := 1.0 if sc % 2 == 0 else -1.0
		var sx := fmod(t * (16.0 + sc * 5.0) + sc * 90.0, W + 60.0) - 30.0
		if dir < 0.0:
			sx = W - sx
		for k in 4:
			var px := sx - dir * float(k % 2) * 8.0 - dir * float(k / 2) * 4.0
			var py := 24.0 + sc * 22.0 + float(k / 2) * 5.0 + roundf(sin(t * 3.0 + k) * 1.0)
			var c: Color = fcols[sc]
			_ellipse(Vector2(px, py), 3.0, 1.5, c)
			_poly([Vector2(px - dir * 3, py), Vector2(px - dir * 5, py - 2), Vector2(px - dir * 5, py + 2)], c.darkened(0.2))
	# starfish, shells and bubbles
	var sf := Vector2(200, 160)
	for k in 5:
		var a := TAU * k / 5.0 - PI / 2.0
		draw_line(sf, sf + Vector2(cos(a), sin(a)) * 4.0, Color("#e84a40"), 2.0)
	draw_rect(Rect2(60, 156, 3, 2), Color("#f8e8f0"))
	draw_rect(Rect2(170, 118, 3, 2), Color("#f8e8f0"))
	for i in 10:
		var by := 170.0 - fmod(i * 37.0 + t * (18.0 + (i % 4) * 4.0), 175.0)
		var bx := float((i * 53) % W) + roundf(sin(t * 2.0 + i) * 2.0)
		draw_arc(Vector2(bx, by), 1.0 + float(i % 2), 0.0, TAU, 8, Color(1, 1, 1, 0.7), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.3, 0.4, 0.12))


## A toothed gear at c, radius r, turning to angle a.
func _gear(c: Vector2, r: float, teeth: int, a: float, col: Color) -> void:
	for k in teeth:
		var ang := a + TAU * k / teeth
		var d := Vector2(cos(ang), sin(ang))
		var n := Vector2(-d.y, d.x)
		var w := r * 0.18
		_poly([c + d * (r - 1) - n * w, c + d * (r + 4) - n * w * 0.7, c + d * (r + 4) + n * w * 0.7, c + d * (r - 1) + n * w], col)
	draw_circle(c, r, col)
	draw_circle(c, r * 0.72, col.darkened(0.25))
	for k in 4:
		var ang := a + TAU * k / 4.0
		draw_line(c, c + Vector2(cos(ang), sin(ang)) * r * 0.72, col, 3.0)
	draw_circle(c, r * 0.22, col.lightened(0.2))
	draw_circle(c, r * 0.08, Color("#2a1e14"))


# ---- clockwork tower: meshing gears, the back of a great clock face, a pendulum

func _bg_clocktower() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#3a2a20"))
	for x in range(-8, W + 8, 8):
		draw_rect(Rect2(x, -8, 1, 112), Color("#30221a"))
	# the clock face from behind, light coming through
	var c := Vector2(128, 40)
	draw_circle(c, 36.0, Color("#6a5030"))
	draw_circle(c, 33.0, Color("#e8dcb0"))
	draw_circle(c, 40.0, Color(1, 0.9, 0.6, 0.10))
	for k in 12:
		var a := TAU * k / 12.0
		var d := Vector2(cos(a), sin(a))
		draw_line(c + d * 27.0, c + d * 31.0, Color("#5a4028"), 2.0 if k % 3 == 0 else 1.0)
	var mn := -t * 0.6
	var hr := mn / 12.0
	draw_line(c, c + Vector2(sin(mn), -cos(mn)) * 26.0, Color("#2a1e14"), 2.0)
	draw_line(c, c + Vector2(sin(hr), -cos(hr)) * 16.0, Color("#2a1e14"), 3.0)
	draw_circle(c, 3.0, Color("#2a1e14"))
	# gear train
	_gear(Vector2(40, 30), 20.0, 12, t * 0.8, Color("#b08a3a"))
	_gear(Vector2(76, 58), 12.0, 8, -t * 0.8 * 20.0 / 12.0 + 0.2, Color("#8a8a90"))
	_gear(Vector2(210, 70), 22.0, 14, -t * 0.5, Color("#b08a3a"))
	_gear(Vector2(240, 30), 14.0, 9, t * 0.5 * 22.0 / 14.0, Color("#a87a4a"))
	_gear(Vector2(16, 84), 12.0, 8, -t * 1.3, Color("#8a8a90"))
	# beams, chains
	draw_rect(Rect2(-8, 92, W + 16, 10), Color("#5a3e28"))
	draw_rect(Rect2(-8, 92, W + 16, 2), Color("#7a5634"))
	draw_rect(Rect2(-8, -8, W + 16, 6), Color("#5a3e28"))
	for cx in [100.0, 158.0]:
		var off := fmod(t * 10.0 * (1.0 if cx < 128.0 else -1.0), 4.0)
		if off < 0.0:
			off += 4.0
		for k in 24:
			var cy := -4.0 + k * 4.0 + off
			if cy < 92.0:
				draw_rect(Rect2(cx - (1 if k % 2 == 0 else 0), cy, 2 if k % 2 == 0 else 1, 3), Color("#7a7a84"))
	# pendulum
	var sw := sin(t * PI * 0.8) * 0.35
	var piv := Vector2(128, 78)
	var bob := piv + Vector2(sin(sw), cos(sw)) * 60.0
	draw_line(piv, bob, Color("#b08a3a"), 2.0)
	draw_circle(bob, 8.0, Color("#c89a40"))
	draw_circle(bob + Vector2(-2, -2), 3.0, Color("#f0d070"))
	_floor([["#6a4a2c", 6], ["#644428", 8], ["#5e3e24", 10], ["#583820", 12], ["#52321c", 14], ["#4c2c18", 30]])
	for i in range(-10, 11):
		var xb := 128.0 + i * 20.0
		draw_line(Vector2(128.0 + (xb - 128.0) * 0.45, 100), Vector2(xb, 180), Color("#3a2414"), 1.0)
	# a big gear set into the floor at the back, turning
	_ellipse(Vector2(40, 110), 22.0, 5.0, Color("#2a1e14"))
	for k in 8:
		var a := t * 0.6 + TAU * k / 8.0
		draw_rect(Rect2(40 + cos(a) * 18.0 - 1, 110 + sin(a) * 4.0 - 1, 3, 2), Color("#b08a3a"))
	for i in 10:
		var mx := float((i * 59) % W) + roundf(sin(t * 0.5 + i) * 5.0)
		var my := 20.0 + fmod(i * 23.0 + t * 2.0, 80.0)
		draw_rect(Rect2(mx, roundf(my), 1, 1), Color(1, 0.9, 0.7, 0.3))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.15))


# ---- cathedral: gothic arches, stained glass, colored light, pews, candles

func _bg_cathedral() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#5a5468"))
	for row in 11:
		var yy := -2 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#4a4458"))
		for x in range(-8 + (row % 2) * 10, W + 8, 20):
			draw_rect(Rect2(x, yy, 1, 10), Color("#4a4458"))
	var glass := [Color("#d03838"), Color("#3858d0"), Color("#e0b830"), Color("#38a058"), Color("#9040c0")]
	# stained glass windows with pointed arches
	for wx in [36.0, 128.0, 220.0]:
		var big: bool = wx == 128.0
		var hw := 16.0 if big else 11.0
		var top := 14.0 if big else 24.0
		_poly([Vector2(wx - hw - 3, 88), Vector2(wx - hw - 3, top + hw), Vector2(wx, top - 6), Vector2(wx + hw + 3, top + hw), Vector2(wx + hw + 3, 88)], Color("#3a3448"))
		_poly([Vector2(wx - hw, 86), Vector2(wx - hw, top + hw), Vector2(wx, top - 2), Vector2(wx + hw, top + hw), Vector2(wx + hw, 86)], Color("#202040"))
		var rows := int((86.0 - top - hw) / 8.0)
		for r in rows:
			for cc in 3:
				var g: Color = glass[(r * 3 + cc + int(wx)) % glass.size()]
				var shine := 0.85 + 0.15 * sin(t * 1.5 + r + cc + wx)
				draw_rect(Rect2(wx - hw + 1 + cc * (hw * 2.0 / 3.0), top + hw + r * 8 + 1, hw * 2.0 / 3.0 - 1, 7), Color(g.r * shine, g.g * shine, g.b * shine))
		draw_circle(Vector2(wx, top + hw * 0.5), hw * 0.45, glass[2])
		draw_circle(Vector2(wx, top + hw * 0.5), hw * 0.2, glass[0])
		# colored light falling onto the floor
		for k in 3:
			var gc: Color = glass[(k + int(wx)) % glass.size()]
			var x0: float = wx - hw + k * (hw * 2.0 / 3.0)
			_poly([Vector2(x0, 86), Vector2(x0 + hw * 0.66, 86), Vector2(x0 + hw * 0.66 + 26, 168), Vector2(x0 + 26, 168)], Color(gc.r, gc.g, gc.b, 0.06))
	# columns with pointed arches between
	for px in [82.0, 174.0, -4.0, 260.0]:
		draw_rect(Rect2(px - 6, -8, 12, 112), Color("#6e6880"))
		draw_rect(Rect2(px - 4, -8, 2, 112), Color("#8a84a0"))
		draw_rect(Rect2(px + 3, -8, 3, 112), Color("#524c64"))
	for ax in [[-4.0, 82.0], [82.0, 174.0], [174.0, 260.0]]:
		var l: float = ax[0]
		var r: float = ax[1]
		draw_line(Vector2(l + 6, 12), Vector2((l + r) * 0.5, -6), Color("#6e6880"), 3.0)
		draw_line(Vector2(r - 6, 12), Vector2((l + r) * 0.5, -6), Color("#6e6880"), 3.0)
	# altar with candles at the back
	draw_rect(Rect2(108, 88, 40, 14), Color("#e8e0d0"))
	draw_rect(Rect2(108, 88, 40, 2), Color("#c8a040"))
	draw_rect(Rect2(124, 90, 8, 10), Color("#a82a2a"))
	draw_rect(Rect2(127, 76, 2, 12), Color("#c8a040"))
	draw_rect(Rect2(124, 79, 8, 2), Color("#c8a040"))
	for k in 6:
		var cx := 98.0 + k * 12.0
		if absf(cx - 128.0) < 8.0:
			continue
		var fl := sin(t * 20.0 + k * 1.7) * 0.5
		draw_rect(Rect2(cx, 82, 2, 6), Color("#f0ead8"))
		draw_circle(Vector2(cx + 1, 80 - fl), 1.4, Color("#ffd060"))
		draw_circle(Vector2(cx + 1, 81), 6.0, Color(1, 0.8, 0.4, 0.10))
	_floor([["#8a8296", 6], ["#847c90", 8], ["#7e768a", 10], ["#787084", 12], ["#726a7e", 14], ["#6c6478", 30]])
	var rowsy := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 180.0]
	for r in rowsy.size() - 1:
		var y0: float = rowsy[r]
		var y1: float = rowsy[r + 1]
		var s0 := 0.45 + 0.55 * (y0 - 100.0) / 80.0
		var s1 := 0.45 + 0.55 * (y1 - 100.0) / 80.0
		for i in range(-8, 8):
			if (i + r) % 2 == 0:
				var a := 128.0 + i * 24.0
				var b := a + 24.0
				_poly([Vector2(128 + (a - 128) * s0, y0), Vector2(128 + (b - 128) * s0, y0), Vector2(128 + (b - 128) * s1, y1), Vector2(128 + (a - 128) * s1, y1)], Color(0, 0, 0, 0.08))
	# pews on both sides of the aisle
	for side in [-1.0, 1.0]:
		for k in 3:
			var py := 104.0 + k * 9.0
			var x0: float = 128.0 + side * (22.0 + k * 3.0)
			var x1: float = 128.0 + side * (92.0 + k * 14.0)
			draw_rect(Rect2(minf(x0, x1), py - 6, absf(x1 - x0), 3), Color("#6a4428"))
			draw_rect(Rect2(minf(x0, x1), py - 3, absf(x1 - x0), 3), Color("#4a2e18"))
	_poly([Vector2(118, 100), Vector2(138, 100), Vector2(160, 180), Vector2(96, 180)], Color("#7a2030"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.15, 0.3, 0.1))


# ---- starry fountain: a moonlit plaza, a glowing fountain, shooting stars

func _bg_starfountain() -> void:
	_sky(["#0a0c2a", "#0e1234", "#14183e", "#1a1e48", "#202450", "#262a58", "#2c305e", "#323664"])
	# milky way band
	for i in 60:
		var f := float(i) / 60.0
		var mx := -8.0 + f * (W + 16)
		var my := 70.0 - f * 60.0 + sin(i * 1.7) * 6.0
		draw_circle(Vector2(mx, my), 6.0, Color(0.6, 0.6, 1.0, 0.04))
		draw_rect(Rect2(mx + float((i * 7) % 9) - 4, my + float((i * 5) % 7) - 3, 1, 1), Color(1, 1, 1, 0.7))
	_stars(70, 90.0)
	draw_circle(Vector2(40, 26), 18.0, Color(0.9, 0.95, 1.0, 0.1))
	draw_circle(Vector2(40, 26), 9.0, Color("#f4f4e8"))
	draw_circle(Vector2(44, 23), 8.0, Color("#0e1234"))
	# shooting stars
	for i in 2:
		var ph := fmod(t * 0.35 + i * 0.5, 1.0)
		if ph < 0.25:
			var p0 := Vector2(80.0 + i * 100.0, 10.0 + i * 12.0)
			var head := p0 + Vector2(1.0, 0.5) * ph * 240.0
			draw_line(head - Vector2(1.0, 0.5) * 16.0, head, Color(1, 1, 1, 0.5), 1.0)
			draw_rect(Rect2(roundf(head.x), roundf(head.y), 2, 1), Color.WHITE)
	# townhouse silhouettes around the plaza
	_poly([Vector2(-8, 100), Vector2(-8, 66), Vector2(20, 66), Vector2(30, 56), Vector2(40, 66), Vector2(70, 66), Vector2(70, 76), Vector2(186, 76),
		Vector2(186, 62), Vector2(210, 62), Vector2(220, 52), Vector2(230, 62), Vector2(264, 62), Vector2(264, 100)], Color("#14162e"))
	for wn in [[6.0, 72.0], [24.0, 80.0], [50.0, 72.0], [196.0, 70.0], [240.0, 74.0], [214.0, 82.0]]:
		draw_rect(Rect2(wn[0], wn[1], 4, 5), Color("#f0c870"))
	# hedges and lamp posts
	for x in range(-8, W + 8, 10):
		draw_circle(Vector2(x + 5, 96), 6.0, Color("#1e3a2e"))
	draw_rect(Rect2(-8, 96, W + 16, 6), Color("#1e3a2e"))
	for lx in [60.0, 196.0]:
		draw_rect(Rect2(lx - 1, 70, 2, 34), Color("#2a2a34"))
		draw_rect(Rect2(lx - 3, 64, 6, 6), Color("#ffe8a0"))
		_poly([Vector2(lx - 4, 64), Vector2(lx, 60), Vector2(lx + 4, 64)], Color("#2a2a34"))
		draw_circle(Vector2(lx, 67), 14.0, Color(1, 0.9, 0.6, 0.10))
	_floor([["#4a4a62", 6], ["#46465e", 8], ["#42425a", 10], ["#3e3e56", 12], ["#3a3a52", 14], ["#36364e", 30]])
	var y := 105.0
	var hgt := 3.0
	while y < 168.0:
		var cw := hgt * 2.0
		var x := -8.0 - fmod(y * 1.7, cw)
		while x < W + 8:
			draw_rect(Rect2(x + cw - 1, y, 1, hgt), Color(0, 0, 0, 0.25))
			x += cw
		draw_rect(Rect2(-8, y + hgt - 1, W + 16, 1), Color(0, 0, 0, 0.25))
		y += hgt
		hgt = minf(hgt + 0.7, 8.0)
	# the fountain
	_ellipse(Vector2(128, 104), 40.0, 8.0, Color("#8a8aa0"))
	_ellipse(Vector2(128, 103), 36.0, 6.0, Color("#2a4a8a"))
	_ellipse(Vector2(120, 102), 10.0, 1.5, Color(0.95, 0.95, 0.85, 0.5))
	for k in 6:
		var sx := 128.0 + fmod(k * 13.0 + t * 6.0, 60.0) - 30.0
		draw_rect(Rect2(roundf(sx), 103 + (k % 2), 4, 1), Color(0.6, 0.8, 1.0, 0.6))
	draw_rect(Rect2(124, 76, 8, 28), Color("#9a9ab0"))
	_ellipse(Vector2(128, 76), 14.0, 3.0, Color("#9a9ab0"))
	draw_rect(Rect2(126, 62, 4, 14), Color("#aaaac0"))
	_ellipse(Vector2(128, 62), 7.0, 2.0, Color("#aaaac0"))
	draw_circle(Vector2(128, 70), 30.0, Color(0.4, 0.6, 1.0, 0.10))
	for k in 12:
		var ph := fmod(t * 1.0 + k / 12.0, 1.0)
		var side := -1.0 if k % 2 == 0 else 1.0
		var top := 58.0 if k % 4 < 2 else 74.0
		var spread := 8.0 if top < 60.0 else 14.0
		var jx := 128.0 + side * ph * spread
		var jy := top - ph * 6.0 + ph * ph * (18.0 if top < 60.0 else 28.0)
		draw_rect(Rect2(roundf(jx), roundf(jy), 1, 2), Color(0.7, 0.85, 1.0, 0.9))
	for i in 6:
		if sin(t * 4.0 + i * 1.9) > 0.6:
			draw_rect(Rect2(110 + i * 7, 100 + (i % 2) * 3, 1, 1), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.1, 0.3, 0.2))


# ---- faerie glade: glowing mushrooms, a toadstool ring, fairies with trails

func _bg_faerie() -> void:
	_sky(["#1a1040", "#22144a", "#2c1a54", "#36205c", "#422864", "#4e306a", "#5a3870", "#664074"])
	_stars(30, 50.0)
	draw_circle(Vector2(200, 24), 22.0, Color(1, 0.95, 1.0, 0.1))
	draw_circle(Vector2(200, 24), 10.0, Color("#f8f0ff"))
	_poly([Vector2(186, 30), Vector2(214, 30), Vector2(170, 150), Vector2(120, 150)], Color(0.9, 0.85, 1.0, 0.05))
	# dark tree line with hanging glow-vines
	for i in 22:
		var x := -8.0 + i * 13.0
		draw_circle(Vector2(x, 72.0 + float((i * 5) % 8)), 14.0, Color("#1a2a3a"))
	draw_rect(Rect2(-8, 76, W + 16, 26), Color("#1a2a3a"))
	for v in [[12.0, 30], [60.0, 22], [110.0, 18], [168.0, 26], [236.0, 34]]:
		_vine(v[0], 62.0, v[1], Color("#3a6a6a"), Color("#80f0d0"), v[0])
	# giant glowing mushrooms
	for m in [[30.0, 102.0, 22.0, Color("#60c0f0")], [226.0, 102.0, 28.0, Color("#e070f0")], [180.0, 100.0, 14.0, Color("#60f0b0")]]:
		var mx: float = m[0]
		var mb: float = m[1]
		var mh: float = m[2]
		var mc: Color = m[3]
		var gl := 0.12 + 0.06 * sin(t * 1.5 + mx)
		draw_circle(Vector2(mx, mb - mh), mh * 0.9, Color(mc.r, mc.g, mc.b, gl))
		draw_rect(Rect2(mx - mh * 0.12, mb - mh, mh * 0.24, mh), Color("#d8d0e8"))
		_ellipse(Vector2(mx, mb - mh), mh * 0.6, mh * 0.3, mc)
		draw_rect(Rect2(mx - mh * 0.6, mb - mh, mh * 1.2, mh * 0.08 + 1), mc.darkened(0.3))
		for k in 4:
			draw_circle(Vector2(mx - mh * 0.35 + k * mh * 0.23, mb - mh - mh * 0.12 + (k % 2) * 2), 1.2, Color(1, 1, 1, 0.8))
	_floor([["#2a4a4a", 6], ["#284646", 8], ["#264242", 10], ["#243e3e", 12], ["#223a3a", 14], ["#203636", 30]])
	# a ring of little toadstools
	for k in 12:
		var a := TAU * k / 12.0
		var p := Vector2(128 + cos(a) * 50.0, 128 + sin(a) * 14.0)
		if absf(p.x - 80.0) < 10.0 or absf(p.x - 176.0) < 10.0:
			continue
		draw_rect(Rect2(p.x, p.y - 3, 1, 3), Color("#e8e0d0"))
		_ellipse(Vector2(p.x + 0.5, p.y - 4), 3.0, 1.5, Color("#e04050"))
		draw_rect(Rect2(p.x, p.y - 5, 1, 1), Color.WHITE)
	# glowing flowers
	for i in 18:
		var fx2 := float((i * 53) % W)
		var fy := 104.0 + float((i * 31) % 60)
		var pulse := 0.5 + 0.5 * sin(t * 2.0 + i)
		var fc: Color = [Color("#80f0ff"), Color("#ff90f0"), Color("#f0f080")][i % 3]
		draw_circle(Vector2(fx2, fy), 3.0, Color(fc.r, fc.g, fc.b, 0.15 * pulse))
		draw_rect(Rect2(fx2, fy, 1, 1), fc)
		draw_rect(Rect2(fx2, fy + 1, 1, 2), Color("#2a6a4a"))
	# fairies flitting about, leaving sparkle trails
	for i in 4:
		var fc: Color = [Color("#a0f0ff"), Color("#ffb0f0"), Color("#f8f8a0"), Color("#b0ffb0")][i]
		for tr in 6:
			var tt := t - tr * 0.08
			var p := Vector2(128 + sin(tt * (0.7 + i * 0.15) + i * 2.0) * (70.0 + i * 10.0), 70 + cos(tt * (1.1 + i * 0.2) + i) * 24.0 + i * 6.0)
			if tr == 0:
				draw_circle(p, 5.0, Color(fc.r, fc.g, fc.b, 0.2))
				var wf := 2.0 if sin(t * 30.0 + i) > 0.0 else 1.0
				draw_rect(Rect2(roundf(p.x) - wf, roundf(p.y) - 2, wf, 2), Color(1, 1, 1, 0.7))
				draw_rect(Rect2(roundf(p.x) + 1, roundf(p.y) - 2, wf, 2), Color(1, 1, 1, 0.7))
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 2), Color.WHITE)
			else:
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(fc.r, fc.g, fc.b, 0.8 - tr * 0.13))
	# drifting motes
	for i in 16:
		var my := 170.0 - fmod(i * 37.0 + t * (6.0 + (i % 4) * 2.0), 170.0)
		var mx := float((i * 53) % W) + roundf(sin(t + i) * 4.0)
		draw_rect(Rect2(mx, roundf(my), 1, 1), Color(0.8, 1.0, 0.9, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.8, 0.9, 0.08))


# ---- volcano fortress: an obsidian citadel on a lava-lit slope

func _bg_volcanofort() -> void:
	_sky(["#120406", "#1c0608", "#28090a", "#360d0c", "#46120e", "#581810", "#6c2012", "#822a14"])
	_clouds(Color("#3e2a2a"), Color("#241818"))
	# the volcano behind, with a smoking crater
	_poly([Vector2(120, 100), Vector2(194, 22), Vector2(218, 22), Vector2(296, 100)], Color("#2a1614"))
	_poly([Vector2(218, 22), Vector2(296, 100), Vector2(230, 100), Vector2(210, 22)], Color("#201010"))
	var pulse := 0.5 + 0.5 * sin(t * 2.2)
	draw_circle(Vector2(206, 22), 20.0, Color(1, 0.4, 0.1, 0.08 + pulse * 0.06))
	_ellipse(Vector2(206, 22), 12.0, 2.0, Color("#ff7020"))
	for i in 7:
		var ph := fmod(t * 0.25 + i / 7.0, 1.0)
		var sp := Vector2(206 + ph * 40.0 + sin(t + i) * 3.0, 20.0 - ph * 26.0)
		draw_circle(sp, 4.0 + ph * 8.0, Color(0.16, 0.12, 0.12, 0.55 * (1.0 - ph)))
	# a lava fall down the mountainside
	draw_rect(Rect2(232, 50, 4, 50), Color("#c83c10"))
	for i in 6:
		var ly := 50.0 + fmod(i * 9.0 + t * 30.0, 50.0)
		draw_rect(Rect2(233, roundf(ly), 2, 3), Color("#ffd050"))
	# the fortress: walls, spiked towers, glowing windows
	var stone := Color("#2a1e24")
	var edge := Color("#4e3036")
	draw_rect(Rect2(28, 54, 150, 46), stone)
	for x in range(28, 178, 8):
		draw_rect(Rect2(x, 50, 5, 4), stone)
	draw_rect(Rect2(28, 54, 150, 1), edge)
	for tw in [[36.0, 30.0, 16.0], [80.0, 16.0, 20.0], [126.0, 24.0, 18.0], [166.0, 36.0, 14.0]]:
		var tx: float = tw[0]
		var ttop: float = tw[1]
		var tw2: float = tw[2]
		draw_rect(Rect2(tx - tw2 * 0.5, ttop, tw2, 100 - ttop), stone)
		draw_rect(Rect2(tx - tw2 * 0.5, ttop, 1, 100 - ttop), edge)
		_poly([Vector2(tx - tw2 * 0.5 - 2, ttop), Vector2(tx, ttop - tw2 * 0.9), Vector2(tx + tw2 * 0.5 + 2, ttop)], Color("#120c10"))
		_poly([Vector2(tx - tw2 * 0.5 - 2, ttop), Vector2(tx - tw2 * 0.5 - 5, ttop - 6), Vector2(tx - tw2 * 0.5 + 2, ttop)], Color("#120c10"))
		_poly([Vector2(tx + tw2 * 0.5 - 2, ttop), Vector2(tx + tw2 * 0.5 + 5, ttop - 6), Vector2(tx + tw2 * 0.5 + 2, ttop)], Color("#120c10"))
		for k in 2:
			var wy := ttop + 8.0 + k * 14.0
			var fl := 0.7 + 0.3 * sin(t * 7.0 + tx + k * 2.0)
			draw_circle(Vector2(tx, wy + 3), 5.0, Color(1, 0.5, 0.1, 0.12 * fl))
			draw_rect(Rect2(tx - 1, wy, 3, 6), Color(1, 0.55 + 0.2 * fl, 0.15))
	for k in 6:
		draw_rect(Rect2(28, 94 - k * 3, 150, 3), Color(1, 0.3, 0.05, 0.05 + k * 0.0))
	# the great gate
	draw_rect(Rect2(94, 74, 20, 26), Color("#0c0608"))
	draw_circle(Vector2(104, 74), 10.0, Color("#0c0608"))
	for k in 4:
		draw_rect(Rect2(96 + k * 5, 66, 1, 34), Color("#4a3030"))
	draw_circle(Vector2(104, 92), 12.0, Color(1, 0.4, 0.1, 0.06 + pulse * 0.04))
	# banners hanging from the wall
	for bx in [56.0, 152.0]:
		var sw := roundf(sin(t * 2.0 + bx) * 1.0)
		draw_rect(Rect2(bx - 5, 58, 10, 1), Color("#3a2a20"))
		for k in 16:
			var ox := roundf(sin(t * 2.0 + bx + k * 0.25) * k * 0.08)
			draw_rect(Rect2(bx - 4 + ox, 59 + k, 8, 1), Color("#5a1018"))
		draw_rect(Rect2(bx - 1 + sw, 64, 2, 6), Color("#d08030"))
		draw_rect(Rect2(bx - 3 + sw, 66, 6, 2), Color("#d08030"))
	# lava pouring from spouts in the wall
	for sx in [44.0, 142.0]:
		draw_rect(Rect2(sx - 3, 64, 6, 3), Color("#3a2a28"))
		draw_rect(Rect2(sx - 2, 67, 4, 33), Color("#d84010"))
		draw_rect(Rect2(sx - 1, 67, 1, 33), Color("#ffa030"))
		for i in 4:
			var ly := 67.0 + fmod(i * 8.0 + t * 36.0, 33.0)
			draw_rect(Rect2(sx - 1, roundf(ly), 2, 3), Color("#ffe070"))
		draw_circle(Vector2(sx, 100), 6.0, Color(1, 0.5, 0.1, 0.2))
	# obsidian courtyard with lava in the seams
	_floor([["#2a1e22", 6], ["#261a1e", 8], ["#22181c", 10], ["#1e1418", 12], ["#1a1216", 14], ["#161014", 30]])
	var seam := Color(1, 0.35 + 0.1 * pulse, 0.08, 0.55 + 0.25 * pulse)
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in range(1, rows.size() - 1):
		var y: float = rows[r]
		draw_rect(Rect2(-8, y, W + 16, 1), seam)
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		var tw := 16.0 + r * 8.0
		var off := fmod(r * tw * 0.5, tw)
		var x := off - tw
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color(seam.r, seam.g, seam.b, seam.a * 0.7))
			x += tw
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#ff6020"))
	# braziers
	for bx in [14.0, 242.0]:
		draw_rect(Rect2(bx - 3, 112, 6, 30), Color("#2a2024"))
		draw_rect(Rect2(bx - 7, 108, 14, 4), Color("#3a2a2e"))
		var fl := sin(t * 21.0 + bx) * 0.8
		draw_circle(Vector2(bx, 102), 18.0 + fl, Color(1, 0.5, 0.1, 0.12))
		draw_circle(Vector2(bx, 103 - fl), 5.0 + fl * 0.5, Color("#e04010"))
		draw_circle(Vector2(bx, 104), 3.0, Color("#ffa030"))
		draw_circle(Vector2(bx, 105), 1.5, Color("#fff0a0"))
	# ash falling, embers rising
	for i in 20:
		var ay := fmod(i * 43.0 + t * (8.0 + (i % 3) * 3.0), 175.0)
		var ax := fmod(i * 61.0 + t * 5.0 + sin(t + i) * 6.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(ax), roundf(ay), 1, 1), Color(0.55, 0.5, 0.5, 0.7))
	for i in 16:
		var ey := 175.0 - fmod(i * 37.0 + t * (16.0 + (i % 4) * 5.0), 180.0)
		var ex := float((i * 53) % W) + roundf(sin(t * 2.0 + i) * 4.0)
		draw_rect(Rect2(ex, roundf(ey), 1, 1), Color(1, 0.6 + (i % 3) * 0.1, 0.2, 0.85))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.8, 0.3, 0.1, 0.10))


# ---- desert oasis: palms around a spring pool, a tent, a caravan on the dunes

func _bg_oasis() -> void:
	_sky(["#2c78c8", "#3884cc", "#4890d0", "#5c9cd4", "#74aad6", "#90b8d4", "#b0c8cc", "#d4d4bc"])
	draw_circle(Vector2(36, 30), 18.0, Color(1, 1, 0.85, 0.15))
	draw_circle(Vector2(36, 30), 10.0, Color("#fff8d8"))
	# rolling dunes, drawn as columns
	for x in range(-8, W + 8, 2):
		var fx := float(x)
		var h1 := 74.0 + sin(fx * 0.022 + 1.0) * 8.0 + sin(fx * 0.05) * 3.0
		draw_rect(Rect2(x, h1, 2, 100 - h1), Color("#d8a868"))
		var h2 := 86.0 + sin(fx * 0.03 + 3.0) * 6.0
		draw_rect(Rect2(x, h2, 2, 100 - h2), Color("#e4b878"))
		if sin(fx * 0.03 + 3.0 + 0.4) < sin(fx * 0.03 + 3.0):
			draw_rect(Rect2(x, h2, 2, 3), Color("#c89858"))
	# a camel caravan crossing the far dune
	for i in 3:
		var cx := fmod(t * 4.0 + i * 16.0, W + 60.0) - 30.0
		var cy := 74.0 + sin(cx * 0.022 + 1.0) * 8.0 + sin(cx * 0.05) * 3.0 - 1.0
		var cc := Color("#7a5a3a")
		var step := 1.0 if fmod(t * 3.0 + i, 2.0) > 1.0 else 0.0
		draw_rect(Rect2(roundf(cx) - 3, roundf(cy) - 5, 7, 3), cc)
		draw_rect(Rect2(roundf(cx) - 1, roundf(cy) - 7, 3, 2), cc)
		draw_rect(Rect2(roundf(cx) + 4, roundf(cy) - 8, 1, 4), cc)
		draw_rect(Rect2(roundf(cx) + 4, roundf(cy) - 9, 3, 2), cc)
		draw_rect(Rect2(roundf(cx) - 3 + step, roundf(cy) - 2, 1, 3), cc)
		draw_rect(Rect2(roundf(cx) + 2 - step, roundf(cy) - 2, 1, 3), cc)
	# heat shimmer above the sand
	for i in 6:
		var hx := fmod(i * 47.0 + t * 8.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(hx), 90 + (i % 3) * 3 + roundf(sin(t * 4.0 + i)), 14, 1), Color(1, 1, 0.95, 0.18))
	_floor([["#e8c088", 6], ["#e4bc84", 8], ["#e0b880", 10], ["#dcb47c", 12], ["#d8b078", 14], ["#d4ac74", 30]])
	# a striped tent
	_poly([Vector2(196, 106), Vector2(220, 80), Vector2(244, 106)], Color("#e8dcc0"))
	for k in 3:
		var sx := 204.0 + k * 8.0
		_poly([Vector2(sx, 106), Vector2(220, 80), Vector2(sx + 4, 106)], Color("#b04030"))
	_poly([Vector2(214, 106), Vector2(220, 92), Vector2(226, 106)], Color("#3a2418"))
	draw_line(Vector2(220, 80), Vector2(220, 74), Color("#5a4030"), 1.0)
	draw_rect(Rect2(221, 74, 5, 3), Color("#3060c0"))
	# the spring pool
	_ellipse(Vector2(124, 113), 60.0, 11.0, Color("#6a9a4a"))
	_ellipse(Vector2(124, 113), 55.0, 9.0, Color("#2a7ab0"))
	_ellipse(Vector2(124, 111), 50.0, 6.0, Color("#3a90c4"))
	_ellipse(Vector2(124, 110), 36.0, 3.0, Color("#5aa8d4"))
	for i in 12:
		var rx := 124.0 + float((i * 37) % 90) - 45.0
		var ry := 106.0 + float((i * 13) % 12)
		if sin(t * 3.0 + i * 1.7) > 0.4:
			draw_rect(Rect2(rx, ry, 2, 1), Color(1, 1, 1, 0.85))
	for k in 2:
		var rp := fmod(t * 0.6 + k * 0.5, 1.0)
		draw_arc(Vector2(150, 113), 3.0 + rp * 14.0, 0.0, TAU, 24, Color(1, 1, 1, 0.4 * (1.0 - rp)), 1.0)
	# palms leaning over the water
	_palm(56, 108, 1)
	_palm(186, 106, -1)
	# reeds at the water's edge
	for rx in [66.0, 70.0, 74.0, 168.0, 172.0, 176.0, 100.0, 146.0]:
		for k in 8:
			var ox := roundf(sin(t * 1.8 + rx) * k * 0.2)
			draw_rect(Rect2(rx + ox, 120 - k, 1, 1), Color("#4a7a2a") if k < 6 else Color("#7a5a2a"))
	# scattered grass tufts and pebbles on the sand
	for i in 14:
		var gx := float((i * 71) % W)
		var gy := 126.0 + float((i * 23) % 50)
		if i % 2 == 0:
			draw_rect(Rect2(gx, gy - 2, 1, 2), Color("#7a9a3a"))
			draw_rect(Rect2(gx + 2, gy - 3, 1, 3), Color("#7a9a3a"))
			draw_rect(Rect2(gx - 2, gy - 1, 1, 1), Color("#7a9a3a"))
		else:
			draw_rect(Rect2(gx, gy, 2, 1), Color("#b89060"))
	# a foreground palm framing the scene
	_palm(250, 136, -1)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.45, 0.25, 0.12))


# ---- sunken ship: a galleon wreck on the seabed, a spilled treasure chest

func _bg_sunkenship() -> void:
	_sky(["#1e5a86", "#1a5280", "#164a78", "#134270", "#103a66", "#0e335c", "#0c2c52", "#0a2648"])
	# light rays from the surface
	for i in 5:
		var rx := 20.0 + i * 54.0 + sin(t * 0.5 + i) * 6.0
		_poly([Vector2(rx, 0), Vector2(rx + 12, 0), Vector2(rx + 40, 110), Vector2(rx + 16, 110)], Color(0.7, 0.9, 1.0, 0.05))
	# a shark gliding by far off
	var shx := fmod(t * 10.0, W + 120.0) - 60.0
	var shy := 34.0 + sin(t * 0.4) * 4.0
	var shc := Color("#1a3a5a")
	_ellipse(Vector2(shx, shy), 16.0, 3.0, shc)
	_poly([Vector2(shx - 2, shy - 2), Vector2(shx + 3, shy - 8), Vector2(shx + 5, shy - 2)], shc)
	var tf := sin(t * 4.0) * 2.0
	_poly([Vector2(shx - 14, shy), Vector2(shx - 22, shy - 5 + tf), Vector2(shx - 21, shy + 4 + tf)], shc)
	# the wreck: a tilted hull
	var hull := Color("#3a2c24")
	_poly([Vector2(18, 56), Vector2(214, 70), Vector2(198, 102), Vector2(36, 102)], hull)
	_poly([Vector2(36, 86), Vector2(206, 86), Vector2(198, 102), Vector2(36, 102)], Color("#2a201c"))
	for k in range(1, 7):
		var f := k / 7.0
		var a := Vector2(18, 56).lerp(Vector2(36, 102), f)
		var b := Vector2(214, 70).lerp(Vector2(198, 102), f)
		draw_line(a, b, Color("#241a16"), 1.0)
	draw_line(Vector2(18, 56), Vector2(214, 70), Color("#5a4636"), 1.0)
	# a gaping hole in the hull
	_poly([Vector2(122, 76), Vector2(140, 78), Vector2(144, 90), Vector2(132, 96), Vector2(118, 90)], Color("#1a1210"))
	_poly([Vector2(126, 80), Vector2(138, 81), Vector2(140, 89), Vector2(130, 93), Vector2(122, 88)], Color("#0e0a0a"))
	for k in 5:
		var jx := 121.0 + k * 5.0
		var jy := 76.0 + k * 0.5
		_poly([Vector2(jx, jy), Vector2(jx + 4, jy), Vector2(jx + 2, jy + 3 + (k % 2) * 3)], hull)
	for k in 3:
		var jy := 84.0 + k * 4.0
		_poly([Vector2(144 - k, jy - 2), Vector2(144 - k, jy + 2), Vector2(138 - k, jy)], hull)
	# the stern castle
	_poly([Vector2(16, 34), Vector2(58, 40), Vector2(56, 60), Vector2(18, 57)], Color("#40322a"))
	draw_line(Vector2(16, 34), Vector2(58, 40), Color("#6a5240"), 1.0)
	# portholes with an eerie glow
	var gl := 0.5 + 0.5 * sin(t * 1.3)
	for k in 6:
		var p := Vector2(60, 66).lerp(Vector2(190, 76), k / 5.0)
		if k == 3:
			continue
		draw_circle(p, 5.0, Color(0.4, 1.0, 0.7, 0.06 * gl))
		draw_circle(p, 2.5, Color("#1a2a2a"))
		draw_circle(p, 1.5, Color(0.4, 0.9, 0.7, 0.4 + 0.4 * gl))
	for k in 2:
		draw_rect(Rect2(24 + k * 14, 44, 6, 6), Color(0.4, 0.9, 0.7, 0.25 + 0.3 * gl))
	# the broken mast and its tattered sail
	draw_line(Vector2(104, 66), Vector2(148, 10), Color("#4a3628"), 4.0)
	_poly([Vector2(146, 8), Vector2(152, 6), Vector2(150, 12)], Color("#4a3628"))
	draw_line(Vector2(108, 30), Vector2(160, 40), Color("#4a3628"), 2.0)
	var sw := sin(t * 0.9) * 4.0
	_poly([Vector2(112, 32), Vector2(156, 40), Vector2(150 + sw, 60), Vector2(132 + sw * 0.6, 56), Vector2(118 + sw, 64)], Color(0.75, 0.72, 0.6, 0.55))
	draw_line(Vector2(66, 60), Vector2(62, 44), Color("#4a3628"), 3.0)
	# rope hanging off the yard
	for k in 12:
		draw_rect(Rect2(160 + roundf(sin(t * 1.1 + k * 0.3) * k * 0.15), 40 + k * 2, 1, 2), Color("#8a7a5a"))
	# kelp swaying in the current
	for kx in [8.0, 30.0, 92.0, 214.0, 236.0, 250.0]:
		var kh := 24 + int(kx) % 20
		for k in kh:
			var ox := roundf(sin(t * 1.2 + kx + k * 0.2) * k * 0.12)
			draw_rect(Rect2(kx + ox, 104 - k * 2, 2, 2), Color("#2a6a3a") if k % 4 != 0 else Color("#3a8a4a"))
	# the seabed
	_floor([["#6a7a6a", 6], ["#748270", 8], ["#7c8a74", 10], ["#84907a", 12], ["#8a967e", 14], ["#909a82", 30]])
	# shimmering caustics
	for i in 18:
		var cx := float((i * 53) % W) + sin(t * 1.5 + i) * 6.0
		var cy := 104.0 + float((i * 29) % 70)
		var ca := 0.10 + 0.08 * sin(t * 2.5 + i * 1.3)
		_ellipse(Vector2(roundf(cx), cy), 6.0, 1.5, Color(0.8, 1.0, 0.95, ca))
	# rocks and an anchor
	for r in [[20.0, 120.0, 8.0], [236.0, 116.0, 10.0], [60.0, 170.0, 7.0], [200.0, 172.0, 9.0]]:
		var rx: float = r[0]
		var ry: float = r[1]
		var rr: float = r[2]
		_ellipse(Vector2(rx, ry), rr, rr * 0.5, Color("#4a5450"))
		_ellipse(Vector2(rx - 1, ry - 1), rr * 0.7, rr * 0.3, Color("#5e6a64"))
	draw_rect(Rect2(36, 118, 2, 14), Color("#3a4448"))
	draw_rect(Rect2(32, 118, 10, 2), Color("#3a4448"))
	draw_arc(Vector2(37, 128), 6.0, 0.2, PI - 0.2, 10, Color("#3a4448"), 2.0)
	draw_arc(Vector2(37, 115), 2.0, 0.0, TAU, 8, Color("#3a4448"), 1.0)
	# the treasure chest, spilling gold
	var cx0 := 128.0
	var cy0 := 116.0
	_ellipse(Vector2(cx0 + 4, cy0 + 2), 18.0, 3.0, Color("#d0a030"))
	draw_rect(Rect2(cx0 - 9, cy0 - 7, 18, 9), Color("#5a3a20"))
	draw_rect(Rect2(cx0 - 9, cy0 - 7, 18, 1), Color("#c09040"))
	draw_rect(Rect2(cx0 - 9, cy0 - 3, 18, 1), Color("#c09040"))
	draw_rect(Rect2(cx0 - 1, cy0 - 4, 2, 2), Color("#e0c060"))
	_poly([Vector2(cx0 - 9, cy0 - 7), Vector2(cx0 + 9, cy0 - 7), Vector2(cx0 + 11, cy0 - 14), Vector2(cx0 - 7, cy0 - 14)], Color("#4a3018"))
	draw_rect(Rect2(cx0 - 8, cy0 - 8, 16, 2), Color("#f0c040"))
	draw_circle(Vector2(cx0, cy0 - 6), 12.0, Color(1, 0.85, 0.3, 0.08 + 0.05 * sin(t * 2.0)))
	for i in 6:
		if sin(t * 3.0 + i * 2.1) > 0.6:
			var gx := cx0 - 8.0 + float((i * 7) % 24)
			var gy := cy0 - 8.0 + float((i * 5) % 10)
			draw_rect(Rect2(gx, gy, 1, 1), Color.WHITE)
			draw_rect(Rect2(gx - 1, gy, 3, 1), Color(1, 1, 1, 0.5))
	# small fish schools
	for s in 2:
		var fx0 := fmod(t * (12.0 + s * 6.0) + s * 140.0, W + 60.0) - 30.0
		if s == 1:
			fx0 = W - fx0
		var fy0 := 50.0 + s * 26.0 + sin(t * 0.8 + s) * 5.0
		var fcol: Color = [Color("#e0d070"), Color("#80c0e0")][s]
		for k in 6:
			var px := roundf(fx0 + float((k * 7) % 13) - 6.0)
			var py := roundf(fy0 + float((k * 5) % 9) - 4.0)
			draw_rect(Rect2(px, py, 3, 1), fcol)
			draw_rect(Rect2(px + (3 if s == 0 else -1), py, 1, 1), fcol.darkened(0.4))
	# bubbles
	for i in 14:
		var by := 175.0 - fmod(i * 29.0 + t * (14.0 + (i % 3) * 5.0), 180.0)
		var bx := float((i * 47) % W) + roundf(sin(t * 2.0 + i) * 2.0)
		if i < 4:
			bx = 130.0 + float(i * 4) + roundf(sin(t * 2.0 + i) * 2.0)
		draw_arc(Vector2(bx, roundf(by)), 1.5, 0.0, TAU, 8, Color(0.8, 0.95, 1.0, 0.6), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.4, 0.5, 0.12))


# ---- arena: a torch-lit night tournament ring, roaring crowd, sweeping spotlights

func _bg_arena() -> void:
	_sky(["#06081a", "#0a0c22", "#0e102a", "#121432", "#16183a", "#1a1c40", "#1e2046", "#22244c"])
	_stars(30, 24.0)
	# the stands: three tiers of crowd
	var tier := [Color("#2a2434"), Color("#322a3c"), Color("#3a3044")]
	var skins := [Color("#c89878"), Color("#9a6a4a"), Color("#e0b090"), Color("#7a4a30")]
	var shirts := [Color("#a03030"), Color("#3050a0"), Color("#c0a040"), Color("#408040"), Color("#804080"), Color("#c06030")]
	for row in 3:
		var ry := 32.0 + row * 20.0
		draw_rect(Rect2(-8, ry, W + 16, 20), tier[row])
		draw_rect(Rect2(-8, ry + 19, W + 16, 1), Color("#4a4058"))
		var lit := 0.45 + row * 0.15
		for i in 46:
			var cx := float(i * 6 + (row % 2) * 3) - 6.0
			var bob := 0.0
			if (i + row * 2) % 3 == 0:
				bob = roundf(absf(sin(t * 7.0 + i * 1.3)) * 2.0)
			var hy := ry + 6.0 - bob
			var sk: Color = skins[(i * 3 + row) % 4]
			var sh: Color = shirts[(i * 5 + row * 2) % 6]
			draw_rect(Rect2(cx - 2, hy + 3, 5, 8), sh.darkened(1.0 - lit))
			draw_rect(Rect2(cx - 1, hy, 3, 3), sk.darkened(1.0 - lit))
			if sin(t * 2.0 + i * 0.9 + row) > 0.75:
				draw_rect(Rect2(cx - 3, hy - 3, 1, 5), sk.darkened(1.0 - lit))
				draw_rect(Rect2(cx + 3, hy - 3, 1, 5), sk.darkened(1.0 - lit))
	# the ring wall and railing
	draw_rect(Rect2(-8, 92, W + 16, 10), Color("#4a3e3a"))
	draw_rect(Rect2(-8, 92, W + 16, 1), Color("#7a6a60"))
	for x in range(-8, W + 8, 12):
		draw_rect(Rect2(x, 93, 1, 9), Color("#3a302c"))
	# the gong at center on its frame
	draw_rect(Rect2(108, 46, 3, 50), Color("#5a3020"))
	draw_rect(Rect2(145, 46, 3, 50), Color("#5a3020"))
	draw_rect(Rect2(104, 44, 48, 4), Color("#7a4028"))
	draw_rect(Rect2(104, 44, 48, 1), Color("#a05a38"))
	var gsw := sin(t * 1.5) * 0.8
	draw_circle(Vector2(128 + gsw, 66), 15.0, Color("#8a6020"))
	draw_circle(Vector2(128 + gsw, 66), 13.0, Color("#c89838"))
	draw_circle(Vector2(128 + gsw, 66), 6.0, Color("#e0b850"))
	draw_circle(Vector2(125 + gsw, 62), 2.0, Color("#fff0a0"))
	draw_line(Vector2(120, 48), Vector2(124 + gsw, 52), Color("#3a2a20"), 1.0)
	draw_line(Vector2(136, 48), Vector2(132 + gsw, 52), Color("#3a2a20"), 1.0)
	# hanging banners
	for b in [[36.0, Color("#a02030"), Color("#e0b040")], [220.0, Color("#2040a0"), Color("#e0e0f0")]]:
		var bx: float = b[0]
		var bc: Color = b[1]
		var em: Color = b[2]
		draw_rect(Rect2(bx - 8, 22, 16, 2), Color("#6a5030"))
		for k in 30:
			var ox := roundf(sin(t * 1.6 + bx + k * 0.2) * k * 0.05)
			var wdt := 12 if k < 26 else 12 - (k - 25) * 2
			draw_rect(Rect2(bx - wdt * 0.5 + ox, 24 + k, wdt, 1), bc)
		var eo := roundf(sin(t * 1.6 + bx + 3.0) * 0.6)
		_poly([Vector2(bx + eo, 30), Vector2(bx + 4 + eo, 36), Vector2(bx + eo, 42), Vector2(bx - 4 + eo, 36)], em)
	# braziers on pillars
	for px in [8.0, 248.0]:
		draw_rect(Rect2(px - 5, 54, 10, 48), Color("#5a4e4a"))
		draw_rect(Rect2(px - 5, 54, 2, 48), Color("#6e625c"))
		draw_rect(Rect2(px - 8, 50, 16, 4), Color("#3a2a24"))
		var fl := sin(t * 21.0 + px) * 0.8
		draw_circle(Vector2(px, 44), 20.0 + fl, Color(1, 0.55, 0.2, 0.12))
		draw_circle(Vector2(px, 46 - fl), 6.0 + fl * 0.5, Color("#e05010"))
		draw_circle(Vector2(px, 47), 3.5, Color("#ffa030"))
		draw_circle(Vector2(px, 48), 1.8, Color("#fff0a0"))
	# the arena floor and its raised stone ring
	_floor([["#5a4a3a", 6], ["#56463a", 8], ["#524236", 10], ["#4e3e32", 12], ["#4a3a30", 14], ["#46362c", 30]])
	_ellipse(Vector2(128, 140), 128.0, 32.0, Color("#3a302c"))
	_ellipse(Vector2(128, 138), 124.0, 30.0, Color("#7a7068"))
	_ellipse(Vector2(128, 138), 118.0, 27.0, Color("#6a625a"))
	for k in 24:
		var a := TAU * k / 24.0
		draw_line(Vector2(128 + cos(a) * 118.0, 138 + sin(a) * 27.0), Vector2(128 + cos(a) * 124.0, 138 + sin(a) * 30.0), Color("#4a423c"), 1.0)
	# painted emblem circle with glowing runes
	var rg := 0.5 + 0.5 * sin(t * 2.0)
	for k in 48:
		var a := TAU * k / 48.0
		var p := Vector2(128 + cos(a) * 70.0, 138 + sin(a) * 15.0)
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 2, 1), Color("#a08060"))
	for k in 8:
		var a := TAU * k / 8.0 + t * 0.2
		var p := Vector2(128 + cos(a) * 100.0, 138 + sin(a) * 22.0)
		draw_rect(Rect2(roundf(p.x) - 1, roundf(p.y) - 1, 3, 3), Color(0.4, 0.7, 1.0, 0.25 + 0.5 * rg))
		draw_circle(p, 4.0, Color(0.4, 0.7, 1.0, 0.08 * rg))
	_poly([Vector2(128, 130), Vector2(140, 138), Vector2(128, 146), Vector2(116, 138)], Color("#8a3030"))
	_poly([Vector2(128, 133), Vector2(135, 138), Vector2(128, 143), Vector2(121, 138)], Color("#c0a050"))
	# sweeping spotlights
	for s in 2:
		var src := Vector2(-8.0 if s == 0 else W + 8.0, 20)
		var aim := 128.0 + sin(t * 0.7 + s * PI) * 70.0
		_poly([src, Vector2(aim - 22, 150), Vector2(aim + 22, 150)], Color(1, 0.95, 0.8, 0.07))
		_ellipse(Vector2(aim, 148), 24.0, 6.0, Color(1, 0.95, 0.8, 0.08))
	# confetti
	_falling(16, [Color("#f0d040"), Color("#e05050"), Color("#50a0f0"), Color("#f0f0f0")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.7, 0.4, 0.06))


# ---- haunted forest: twisted trees, watching eyes, will-o-wisps, creeping fog

func _bg_hauntedforest() -> void:
	_sky(["#080c14", "#0c1218", "#10161e", "#141c22", "#182026", "#1c262a", "#202c2e", "#243232"])
	_stars(16, 40.0)
	draw_circle(Vector2(176, 34), 22.0, Color(0.8, 1.0, 0.8, 0.07))
	draw_circle(Vector2(176, 34), 12.0, Color("#dce8c8"))
	draw_circle(Vector2(172, 31), 2.5, Color("#c0ccac"))
	# bats crossing the moon
	for i in 3:
		var bx := fmod(t * (16.0 + i * 5.0) + i * 90.0, W + 40.0) - 20.0
		var by := 22.0 + i * 9.0 + sin(t * 3.0 + i) * 4.0
		var wf := 2.0 if sin(t * 14.0 + i * 2.0) > 0.0 else -1.0
		draw_rect(Rect2(roundf(bx), roundf(by), 2, 2), Color("#06080a"))
		draw_line(Vector2(roundf(bx) - 4, roundf(by) - wf), Vector2(roundf(bx), roundf(by) + 1), Color("#06080a"), 1.0)
		draw_line(Vector2(roundf(bx) + 2, roundf(by) + 1), Vector2(roundf(bx) + 6, roundf(by) - wf), Color("#06080a"), 1.0)
	# far tree line in fog
	for i in 20:
		var x := -8.0 + i * 14.0
		var h := 30.0 + float((i * 17) % 20)
		_poly([Vector2(x - 6, 100), Vector2(x, 100 - h), Vector2(x + 6, 100)], Color("#1a2626"))
	draw_rect(Rect2(-8, 80, W + 16, 20), Color(0.5, 0.65, 0.6, 0.12))
	# glowing eyes blinking in the dark
	for i in 6:
		var ex := 20.0 + float((i * 47) % 216)
		var ey := 66.0 + float((i * 13) % 24)
		var open := fmod(t * 0.5 + i * 0.37, 3.0)
		if open > 0.6 and fmod(t * 2.0 + i, 4.0) > 0.15:
			var ec := Color("#e0f040") if i % 2 == 0 else Color("#f04040")
			draw_rect(Rect2(ex, ey, 2, 1), ec)
			draw_rect(Rect2(ex + 5, ey, 2, 1), ec)
	# twisted near trees
	_deadtree(22, 106, 90, Color("#0e1210"), 6.0)
	_deadtree(236, 108, 96, Color("#0e1210"), 7.0)
	_deadtree(128, 98, 60, Color("#141a18"), 4.0)
	# a gnarled face in the middle tree
	var fg := 0.4 + 0.4 * sin(t * 1.3)
	draw_rect(Rect2(124, 64, 3, 2), Color(0.8, 1.0, 0.5, fg))
	draw_rect(Rect2(130, 64, 3, 2), Color(0.8, 1.0, 0.5, fg))
	_ellipse(Vector2(128.5, 72), 3.0, 1.5 + fg, Color("#050605"))
	_floor([["#1e2a24", 6], ["#1c2822", 8], ["#1a2620", 10], ["#18241e", 12], ["#16221c", 14], ["#14201a", 30]])
	# roots, toadstools and a crooked signpost
	for r in [[10.0, 106.0, 1.0], [34.0, 106.0, -1.0], [226.0, 108.0, -1.0], [248.0, 108.0, 1.0]]:
		var rx: float = r[0]
		var ry: float = r[1]
		var rd: float = r[2]
		draw_line(Vector2(rx, ry - 2), Vector2(rx + rd * 14, ry + 6), Color("#0e1210"), 2.0)
	draw_rect(Rect2(198, 104, 2, 22), Color("#2a2018"))
	_poly([Vector2(186, 106), Vector2(206, 104), Vector2(208, 108), Vector2(188, 111)], Color("#3a2c20"))
	for m in [[60.0, 128.0], [64.0, 130.0], [190.0, 170.0], [214.0, 126.0], [104.0, 168.0]]:
		var mx: float = m[0]
		var my: float = m[1]
		draw_circle(Vector2(mx, my - 3), 3.0, Color(0.4, 0.9, 0.6, 0.12))
		draw_rect(Rect2(mx, my - 2, 1, 2), Color("#c0c8b0"))
		_ellipse(Vector2(mx + 0.5, my - 3), 2.5, 1.2, Color("#60d090"))
	# will-o-wisps
	for i in 4:
		var wp := Vector2(128 + sin(t * (0.4 + i * 0.13) + i * 1.7) * 110.0, 96 + sin(t * (0.9 + i * 0.2) + i) * 14.0 + i * 4.0)
		var wa := 0.6 + 0.4 * sin(t * 5.0 + i * 2.0)
		draw_circle(wp, 7.0, Color(0.5, 0.9, 1.0, 0.10 * wa))
		draw_circle(wp, 3.0, Color(0.6, 0.95, 1.0, 0.35 * wa))
		draw_rect(Rect2(roundf(wp.x), roundf(wp.y), 1, 1), Color(0.9, 1.0, 1.0, wa))
	# rolling ground fog
	for i in 10:
		var fx := fmod(i * 37.0 + t * (5.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		var fy := 112.0 + float((i * 19) % 60)
		_ellipse(Vector2(fx, fy), 34.0, 5.0, Color(0.6, 0.75, 0.7, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.8, 0.7, 0.06))


# ---- sky temple: a golden shrine on a marble terrace above a sea of clouds

func _bg_skytemple() -> void:
	_sky(["#3a5ab0", "#5068b8", "#6c78bc", "#8a88bc", "#b098b4", "#d4a8a8", "#ecbca0", "#f8d8a8"])
	draw_circle(Vector2(128, 70), 40.0, Color(1, 0.9, 0.6, 0.12))
	draw_circle(Vector2(128, 70), 20.0, Color(1, 0.95, 0.75, 0.2))
	# light rays
	for i in 7:
		var a := -PI * 0.5 + (i - 3) * 0.32 + sin(t * 0.3) * 0.04
		var d1 := Vector2(cos(a - 0.05), sin(a - 0.05)) * 140.0
		var d2 := Vector2(cos(a + 0.05), sin(a + 0.05)) * 140.0
		_poly([Vector2(128, 70), Vector2(128, 70) + d1, Vector2(128, 70) + d2], Color(1, 0.95, 0.8, 0.06))
	# a cloud sea far below, drifting
	for i in 16:
		var cx := fmod(i * 23.0 + t * (3.0 + (i % 3)), W + 40.0) - 20.0
		draw_circle(Vector2(cx, 92.0 + float((i * 7) % 6)), 12.0 + float(i % 4) * 2.0, Color("#fff0e0") if i % 2 == 0 else Color("#f0d8d0"))
	# the shrine: stair base, columns, golden roof and dome
	var marble := Color("#f0ece0")
	draw_rect(Rect2(64, 88, 128, 12), Color("#d8d0c0"))
	for k in 3:
		draw_rect(Rect2(70 + k * 6, 82 - k * 4, 116 - k * 12, 4), marble if k % 2 == 0 else Color("#e0dace"))
	for k in 6:
		var cx := 86.0 + k * 17.0
		draw_rect(Rect2(cx - 3, 44, 7, 30), marble)
		draw_rect(Rect2(cx + 2, 44, 2, 30), Color("#c8c0b0"))
		draw_rect(Rect2(cx - 4, 42, 9, 2), Color("#e8c060"))
		draw_rect(Rect2(cx - 4, 72, 9, 2), Color("#e8c060"))
	draw_rect(Rect2(88, 46, 80, 26), Color(1, 0.9, 0.6, 0.15))
	draw_rect(Rect2(76, 36, 104, 6), Color("#e8c060"))
	draw_rect(Rect2(76, 36, 104, 1), Color("#fff0a0"))
	_poly([Vector2(72, 36), Vector2(128, 22), Vector2(184, 36)], Color("#f0ece0"))
	_poly([Vector2(84, 34), Vector2(128, 26), Vector2(172, 34)], Color("#e8c060"))
	_ellipse(Vector2(128, 22), 12.0, 8.0, Color("#f0c850"))
	draw_rect(Rect2(116, 22, 24, 2), Color("#c89830"))
	draw_rect(Rect2(127, 6, 2, 10), Color("#f0c850"))
	draw_circle(Vector2(128, 6), 2.0, Color("#fff0a0"))
	# a sacred flame inside
	var fl := sin(t * 9.0) * 0.8
	draw_circle(Vector2(128, 64), 9.0 + fl, Color(0.6, 0.9, 1.0, 0.18))
	draw_circle(Vector2(128, 65 - fl), 3.5, Color("#a0e8ff"))
	draw_circle(Vector2(128, 66), 1.8, Color.WHITE)
	draw_rect(Rect2(124, 68, 8, 4), Color("#c89830"))
	# floating stones orbiting the shrine
	for i in 4:
		var a := t * 0.4 + i * TAU / 4.0
		var p := Vector2(128 + cos(a) * 100.0, 50 + sin(a) * 8.0 + sin(t * 1.5 + i) * 2.0)
		if sin(a) < 0.0 and absf(p.x - 128.0) < 60.0:
			continue
		_poly([p + Vector2(-6, 0), p + Vector2(6, 0), p + Vector2(2, 6), p + Vector2(-2, 6)], Color("#b0a898"))
		draw_rect(Rect2(p.x - 6, p.y - 2, 12, 2), Color("#e0d8c8"))
		draw_rect(Rect2(p.x - 1, p.y + 6, 2, 2), Color("#90c0e0"))
	# the terrace
	_floor([["#e8e0d0", 6], ["#e4dccc", 8], ["#e0d8c8", 10], ["#dcd4c4", 12], ["#d8d0c0", 14], ["#d4ccbc", 30]])
	for y in [108.0, 120.0, 136.0, 156.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#c8c0b0"))
	var gold := Color("#e0b850")
	draw_rect(Rect2(-8, 100, W + 16, 2), gold)
	_ellipse(Vector2(128, 140), 60.0, 12.0, gold)
	_ellipse(Vector2(128, 140), 57.0, 10.5, Color("#e0d8c8"))
	_poly([Vector2(128, 132), Vector2(136, 140), Vector2(128, 148), Vector2(120, 140)], gold)
	# terrace railing posts with lanterns of light
	for px in [8.0, 46.0, 210.0, 248.0]:
		draw_rect(Rect2(px - 2, 96, 5, 14), Color("#f4f0e4"))
		draw_rect(Rect2(px - 3, 94, 7, 2), gold)
		var g := 0.5 + 0.5 * sin(t * 2.0 + px)
		draw_circle(Vector2(px + 0.5, 90), 5.0, Color(1, 0.95, 0.7, 0.15 + 0.1 * g))
		draw_circle(Vector2(px + 0.5, 90), 2.0, Color("#fff8d0"))
	# doves and drifting feathers
	for i in 3:
		var bx := fmod(t * (14.0 + i * 4.0) + i * 80.0, W + 30.0) - 15.0
		var by := 30.0 + i * 12.0 + sin(t * 1.2 + i) * 3.0
		var wf := 2.0 if sin(t * 11.0 + i) > 0.0 else -1.0
		draw_rect(Rect2(roundf(bx), roundf(by), 3, 2), Color.WHITE)
		draw_line(Vector2(roundf(bx), roundf(by)), Vector2(roundf(bx) - 2, roundf(by) - wf), Color.WHITE, 1.0)
		draw_line(Vector2(roundf(bx) + 3, roundf(by)), Vector2(roundf(bx) + 5, roundf(by) - wf), Color.WHITE, 1.0)
	_falling(8, [Color(1, 1, 1, 0.8), Color(1, 0.95, 0.8, 0.8)], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.85, 0.5, 0.08))


# ---- glacier: towering blue ice cliffs, a crevasse, wind-blown snow

func _bg_glacier() -> void:
	_sky(["#5a8ad0", "#6694d4", "#74a0d8", "#84acdc", "#96b8e0", "#a8c4e4", "#bcd0e8", "#d0dcec"])
	_clouds(Color("#ffffff"), Color("#d8e4f0"))
	_peak(40, 34, 60, 100, Color("#7a8aa0"), Color("#5a6a80"), Color("#f4f8ff"))
	_peak(220, 28, 70, 100, Color("#7a8aa0"), Color("#5a6a80"), Color("#f4f8ff"))
	# the ice cliff: jagged seracs in layered blues
	var ice := [Color("#a8d8f0"), Color("#88c4e8"), Color("#6aacdc"), Color("#4e90c8")]
	for i in 26:
		var x := -8.0 + i * 10.4
		var top := 40.0 + float((i * 23) % 22)
		var c: Color = ice[(i * 3) % 4]
		_poly([Vector2(x, 100), Vector2(x + 1, top + 4), Vector2(x + 5, top), Vector2(x + 11, top + 6), Vector2(x + 11, 100)], c)
		draw_rect(Rect2(x + 4, top + 1, 2, 100 - top - 1), Color(1, 1, 1, 0.25))
		draw_rect(Rect2(x + 9, top + 6, 2, 100 - top - 6), c.darkened(0.2))
	# strata lines in the ice
	for k in 5:
		var y := 66.0 + k * 7.0
		for x in range(-8, W + 8, 4):
			draw_rect(Rect2(x, y + roundf(sin(x * 0.07 + k) * 1.5), 4, 1), Color(0.3, 0.5, 0.75, 0.35))
	# meltwater dripping, and ice calving off now and then
	for i in 5:
		var dx := 20.0 + i * 52.0
		var dy := 60.0 + fmod(t * 40.0 + i * 13.0, 40.0)
		draw_rect(Rect2(dx, roundf(dy), 1, 2), Color(0.85, 0.95, 1.0, 0.9))
	var cp := fmod(t, 6.0)
	if cp < 1.2:
		for k in 5:
			var cx := 160.0 + k * 3.0 + cp * (k - 2) * 4.0
			var cy := 50.0 + cp * cp * 30.0 + k * 2.0
			if cy < 100.0:
				draw_rect(Rect2(roundf(cx), roundf(cy), 3, 3), Color("#c8ecff"))
	# the snowfield with a deep crevasse across the back
	_floor([["#e8f0f8", 6], ["#e4eef8", 8], ["#e0ecf6", 10], ["#dce8f4", 12], ["#d8e4f2", 14], ["#d4e2f0", 30]])
	for x in range(-8, W + 8, 2):
		var cy := 104.0 + roundf(sin(x * 0.04) * 1.5)
		var ch := 4.0 + roundf(2.0 + sin(x * 0.09 + 1.0) * 2.0)
		draw_rect(Rect2(x, cy, 2, 1), Color("#6aa0d0"))
		draw_rect(Rect2(x, cy + 1, 2, ch), Color("#1a3a6a"))
		draw_rect(Rect2(x, cy + 1, 2, 1), Color("#2a5a90"))
		draw_rect(Rect2(x, cy + 1 + ch, 2, 1), Color("#ffffff"))
	# blue cracks and ice slabs on the snow
	for ck in [[Vector2(20, 130), Vector2(34, 126), Vector2(44, 132), Vector2(58, 129)],
			[Vector2(196, 166), Vector2(210, 162), Vector2(224, 168), Vector2(240, 164)],
			[Vector2(110, 120), Vector2(122, 124), Vector2(136, 121)]]:
		draw_polyline(PackedVector2Array(ck), Color("#7ab0dc"), 1.0)
	for s in [[30.0, 116.0], [228.0, 118.0], [128.0, 172.0]]:
		var sx: float = s[0]
		var sy: float = s[1]
		_poly([Vector2(sx - 10, sy), Vector2(sx - 6, sy - 8), Vector2(sx + 4, sy - 10), Vector2(sx + 10, sy)], Color("#a8d8f0"))
		_poly([Vector2(sx + 4, sy - 10), Vector2(sx + 10, sy), Vector2(sx + 2, sy)], Color("#78b8e0"))
		draw_rect(Rect2(sx - 5, sy - 7, 1, 5), Color(1, 1, 1, 0.7))
	# wind-blown snow streaks
	for i in 26:
		var wx := fmod(i * 53.0 + t * (60.0 + (i % 4) * 20.0), W + 40.0) - 20.0
		var wy := fmod(i * 29.0 + t * 6.0, 170.0)
		draw_rect(Rect2(roundf(wx), roundf(wy), 2 + i % 3, 1), Color(1, 1, 1, 0.75))
	# drifting snow along the ground
	for i in 8:
		var dx := fmod(i * 41.0 + t * 30.0, W + 60.0) - 30.0
		_ellipse(Vector2(dx, 112.0 + float((i * 17) % 60)), 18.0, 2.0, Color(1, 1, 1, 0.25))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.7, 0.9, 0.12))


# ---- market bazaar: striped stalls, spices, hanging lamps, a passing crowd

func _bg_bazaar() -> void:
	_sky(["#3a80c8", "#4a8ccc", "#5c98d0", "#70a4d4", "#84b0d6", "#98bcd8", "#acc8d8", "#c0d2d8"])
	# skyline: domes and a minaret
	var sand := Color("#d8b888")
	var sand2 := Color("#c4a070")
	draw_rect(Rect2(-8, 56, 70, 44), sand2)
	draw_rect(Rect2(150, 50, 120, 50), sand2)
	draw_rect(Rect2(62, 44, 88, 56), sand)
	_ellipse(Vector2(106, 44), 22.0, 18.0, Color("#3a8a8a"))
	draw_rect(Rect2(84, 44, 44, 2), sand)
	draw_rect(Rect2(105, 18, 2, 10), Color("#e0c060"))
	draw_circle(Vector2(106, 18), 2.0, Color("#e0c060"))
	draw_rect(Rect2(196, 10, 12, 40), sand)
	draw_rect(Rect2(194, 24, 16, 3), sand2)
	_ellipse(Vector2(202, 10), 7.0, 6.0, Color("#3a8a8a"))
	draw_rect(Rect2(201, 0, 2, 5), Color("#e0c060"))
	_ellipse(Vector2(30, 56), 14.0, 10.0, Color("#c89850"))
	for w in [[10.0, 66.0], [40.0, 70.0], [74.0, 60.0], [138.0, 60.0], [164.0, 64.0], [226.0, 62.0], [246.0, 70.0], [200.0, 32.0]]:
		var wx: float = w[0]
		var wy: float = w[1]
		draw_rect(Rect2(wx - 2, wy, 5, 8), Color("#3a2a20"))
		draw_circle(Vector2(wx + 0.5, wy), 2.5, Color("#3a2a20"))
	# bunting strung across the street
	for s in 2:
		var y0 := 30.0 + s * 10.0
		for k in 22:
			var x := -4.0 + k * 12.0
			var sag := sin(PI * float(k) / 21.0) * 10.0
			var fc: Color = [Color("#d04040"), Color("#f0c040"), Color("#40a0d0"), Color("#60b050")][(k + s) % 4]
			var fw := roundf(sin(t * 3.0 + k) * 1.0)
			_poly([Vector2(x, y0 + sag), Vector2(x + 6, y0 + sag), Vector2(x + 3 + fw, y0 + sag + 6)], fc)
	# market stalls along the back
	var awn := [[Color("#c03030"), Color("#f0e0c0")], [Color("#2a60a0"), Color("#f0e0c0")], [Color("#d09020"), Color("#7a3a20")], [Color("#30804a"), Color("#f0e0c0")]]
	for i in 4:
		var sx := 2.0 + i * 64.0
		var a: Array = awn[i]
		var c1: Color = a[0]
		var c2: Color = a[1]
		draw_rect(Rect2(sx + 2, 80, 2, 22), Color("#5a3a20"))
		draw_rect(Rect2(sx + 56, 80, 2, 22), Color("#5a3a20"))
		draw_rect(Rect2(sx, 90, 60, 12), Color("#6a4428"))
		draw_rect(Rect2(sx, 90, 60, 1), Color("#8a5a34"))
		for k in 6:
			_poly([Vector2(sx - 2 + k * 10.6, 70), Vector2(sx - 2 + (k + 1) * 10.6, 70), Vector2(sx + (k + 1) * 10.6 - 2, 80), Vector2(sx + k * 10.6 - 2, 80)], c1 if k % 2 == 0 else c2)
		for k in 6:
			var sc := c1 if k % 2 == 0 else c2
			var fl := roundf(sin(t * 2.5 + k + i) * 0.6)
			_poly([Vector2(sx - 2 + k * 10.6, 80), Vector2(sx - 2 + (k + 1) * 10.6, 80), Vector2(sx + 3 + k * 10.6, 84 + fl)], sc)
		# wares: spice mounds, pots, fruit
		match i:
			0:
				for k in 4:
					var sp: Color = [Color("#d04020"), Color("#e0a020"), Color("#8a5a2a"), Color("#c06030")][k]
					_poly([Vector2(sx + 6 + k * 13, 90), Vector2(sx + 11 + k * 13, 84), Vector2(sx + 16 + k * 13, 90)], sp)
			1:
				for k in 4:
					draw_circle(Vector2(sx + 12 + k * 12, 86), 4.0, Color("#b06030"))
					draw_rect(Rect2(sx + 10 + k * 12, 81, 4, 2), Color("#8a4820"))
					draw_rect(Rect2(sx + 9 + k * 12, 86, 6, 1), Color("#e0c080"))
			2:
				for k in 9:
					var fc: Color = [Color("#e04030"), Color("#f0a020"), Color("#a0c030")][k % 3]
					draw_circle(Vector2(sx + 8 + k * 5.5, 88 - (k % 2) * 2), 2.5, fc)
			3:
				for k in 3:
					draw_rect(Rect2(sx + 6 + k * 18, 74, 12, 16), [Color("#a02040"), Color("#2a4a90"), Color("#c08020")][k])
					for j in 3:
						draw_rect(Rect2(sx + 6 + k * 18, 77 + j * 4, 12, 1), Color("#f0d090"))
	# hanging brass lamps
	for lx in [64.0, 128.0, 192.0]:
		_lantern(lx, 46, 14 + int(lx) % 5)
	_floor([["#c8a878", 6], ["#c4a474", 8], ["#c0a070", 10], ["#bc9c6c", 12], ["#b89868", 14], ["#b49464", 30]])
	for i in 30:
		var px := float((i * 59) % W)
		var py := 106.0 + float((i * 37) % 70)
		draw_rect(Rect2(px, py, 6, 1), Color("#a88858"))
	# a rug laid out on the ground
	_poly([Vector2(100, 112), Vector2(156, 112), Vector2(162, 124), Vector2(94, 124)], Color("#8a2030"))
	_poly([Vector2(104, 114), Vector2(152, 114), Vector2(156, 122), Vector2(100, 122)], Color("#c0a050"))
	_poly([Vector2(108, 115), Vector2(148, 115), Vector2(151, 121), Vector2(105, 121)], Color("#2a3a7a"))
	_poly([Vector2(128, 116), Vector2(134, 118), Vector2(128, 120), Vector2(122, 118)], Color("#e0c060"))
	# shoppers strolling past behind the fight
	for i in 5:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var wx := fmod(t * (10.0 + i * 2.0) * dir + i * 60.0, W + 30.0)
		if wx < 0.0:
			wx += W + 30.0
		wx -= 15.0
		var wy := 104.0 + (i % 2) * 2.0
		var step := 1.0 if fmod(t * 4.0 + i, 2.0) > 1.0 else 0.0
		var robe: Color = [Color("#e0d8c0"), Color("#5a4a8a"), Color("#a04030"), Color("#3a6a5a"), Color("#d0a040")][i]
		draw_rect(Rect2(roundf(wx) - 2, wy - 12, 5, 10), robe)
		draw_rect(Rect2(roundf(wx) - 1, wy - 15, 3, 3), Color("#a87050"))
		draw_rect(Rect2(roundf(wx) - 2, wy - 16, 5, 2), robe.lightened(0.2))
		draw_rect(Rect2(roundf(wx) - 1 + step, wy - 2, 1, 2), Color("#3a2a20"))
		draw_rect(Rect2(roundf(wx) + 1 - step, wy - 2, 1, 2), Color("#3a2a20"))
	# baskets and jars up front
	for b in [[14.0, 140.0], [242.0, 144.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		_ellipse(Vector2(bx, by), 8.0, 6.0, Color("#a86a30"))
		_ellipse(Vector2(bx, by - 5), 7.0, 2.0, Color("#6a3a18"))
		draw_circle(Vector2(bx - 2, by - 6), 2.0, Color("#e04030"))
		draw_circle(Vector2(bx + 2, by - 6), 2.0, Color("#f0a020"))
	# drifting spice dust
	for i in 10:
		var dy := fmod(i * 31.0 + t * 4.0, 80.0) + 90.0
		var dx := fmod(i * 47.0 + t * 7.0, W)
		draw_rect(Rect2(roundf(dx), roundf(dy), 1, 1), Color(0.9, 0.6, 0.3, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.4, 0.2, 0.10))


# ---- shaolin temple: a mountain courtyard, pagoda, monks training, a great bell

func _bg_shaolin() -> void:
	_sky(["#7aa8d0", "#88b0d0", "#98b8d0", "#a8c0cc", "#b8c8c8", "#c8d0c4", "#d8d8c0", "#e4dcbc"])
	# misty mountains in layers
	_poly([Vector2(-8, 90), Vector2(20, 40), Vector2(50, 70), Vector2(80, 30), Vector2(120, 80), Vector2(-8, 90)], Color("#8aa0a8"))
	_poly([Vector2(140, 90), Vector2(190, 26), Vector2(230, 60), Vector2(264, 36), Vector2(264, 90)], Color("#8aa0a8"))
	_poly([Vector2(-8, 96), Vector2(40, 64), Vector2(100, 96)], Color("#6a8a88"))
	_poly([Vector2(160, 96), Vector2(220, 58), Vector2(264, 80), Vector2(264, 96)], Color("#6a8a88"))
	for i in 5:
		var mx := fmod(i * 61.0 + t * 3.0, W + 80.0) - 40.0
		_ellipse(Vector2(mx, 72.0 + i * 4.0), 40.0, 4.0, Color(1, 1, 1, 0.25))
	# the pagoda on its stone plinth
	draw_rect(Rect2(92, 88, 72, 12), Color("#9a907c"))
	draw_rect(Rect2(92, 88, 72, 2), Color("#c0b49c"))
	for k in 4:
		draw_rect(Rect2(118, 90 + k * 3, 20, 1), Color("#7a705e"))
	var wall := Color("#c84030")
	var roof := Color("#2a3a3a")
	for k in 4:
		var w := 56.0 - k * 10.0
		var y := 88.0 - k * 16.0
		draw_rect(Rect2(128 - w * 0.5 + 4, y - 10, w - 8, 10), wall)
		for j in int((w - 8) / 6.0):
			draw_rect(Rect2(128 - w * 0.5 + 6 + j * 6, y - 8, 3, 6), Color("#f0d080") if (j + k) % 2 == 0 else Color("#7a2018"))
		_poly([Vector2(128 - w * 0.5 - 6, y - 10), Vector2(128 + w * 0.5 + 6, y - 10), Vector2(128 + w * 0.5 - 2, y - 15), Vector2(128 - w * 0.5 + 2, y - 15)], roof)
		_poly([Vector2(128 - w * 0.5 - 6, y - 10), Vector2(128 - w * 0.5 - 9, y - 14), Vector2(128 - w * 0.5 - 2, y - 11)], roof)
		_poly([Vector2(128 + w * 0.5 + 6, y - 10), Vector2(128 + w * 0.5 + 9, y - 14), Vector2(128 + w * 0.5 + 2, y - 11)], roof)
		draw_rect(Rect2(128 - w * 0.5 - 6, y - 10, w + 12, 1), Color("#4a5a5a"))
	draw_rect(Rect2(127, 12, 2, 14), Color("#d0a040"))
	draw_circle(Vector2(128, 12), 2.0, Color("#e0b850"))
	# temple walls with a gate on each side
	for side in 2:
		var x0 := -8.0 if side == 0 else 176.0
		draw_rect(Rect2(x0, 76, 88, 24), Color("#d8ccb0"))
		draw_rect(Rect2(x0, 74, 88, 3), Color("#3a4a4a"))
		draw_rect(Rect2(x0, 77, 88, 1), Color("#a89878"))
	# the great bell in its frame
	draw_rect(Rect2(20, 46, 3, 54), Color("#6a2a1a"))
	draw_rect(Rect2(53, 46, 3, 54), Color("#6a2a1a"))
	_poly([Vector2(14, 46), Vector2(62, 46), Vector2(58, 40), Vector2(18, 40)], roof)
	var bs := sin(t * 1.2) * 0.6
	_poly([Vector2(32 + bs, 52), Vector2(44 + bs, 52), Vector2(48 + bs, 74), Vector2(28 + bs, 74)], Color("#5a7a5a"))
	_ellipse(Vector2(38 + bs, 52), 6.0, 3.0, Color("#5a7a5a"))
	draw_rect(Rect2(28 + bs, 66, 20, 2), Color("#7a9a7a"))
	draw_rect(Rect2(28 + bs, 72, 20, 2), Color("#3a5a3a"))
	draw_rect(Rect2(37, 46, 2, 4), Color("#3a2a20"))
	# monks training in the far courtyard, punching in time
	var beat := fmod(t * 2.0, 2.0) > 1.0
	for i in 5:
		var mx := 186.0 + i * 13.0
		var my := 100.0
		draw_rect(Rect2(mx - 2, my - 10, 5, 7), Color("#e08020"))
		draw_rect(Rect2(mx - 1, my - 13, 3, 3), Color("#d8a878"))
		draw_rect(Rect2(mx - 2, my - 3, 2, 3), Color("#6a4020"))
		draw_rect(Rect2(mx + 1, my - 3, 2, 3), Color("#6a4020"))
		if beat:
			draw_rect(Rect2(mx + 3, my - 9, 4, 1), Color("#d8a878"))
		else:
			draw_rect(Rect2(mx + 3, my - 8, 1, 3), Color("#d8a878"))
	# the stone courtyard
	_floor([["#b0a490", 6], ["#aca08c", 8], ["#a89c88", 10], ["#a49884", 12], ["#a09480", 14], ["#9c907c", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#8a7e6a"))
		var tw := 14.0 + r * 7.0
		var x := fmod(r * tw * 0.5, tw) - tw
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color("#8a7e6a"))
			x += tw
	# the incense burner with curling smoke
	draw_rect(Rect2(118, 114, 20, 8), Color("#5a4a30"))
	draw_rect(Rect2(116, 112, 24, 3), Color("#7a6a48"))
	draw_rect(Rect2(120, 122, 3, 3), Color("#5a4a30"))
	draw_rect(Rect2(133, 122, 3, 3), Color("#5a4a30"))
	for k in 3:
		draw_rect(Rect2(124 + k * 4, 106, 1, 6), Color("#a04020"))
		draw_rect(Rect2(124 + k * 4, 106, 1, 1), Color("#ff8040"))
	for i in 12:
		var ph := fmod(t * 0.3 + i / 12.0, 1.0)
		var sx := 128.0 + sin(ph * 9.0 + t) * (2.0 + ph * 6.0)
		draw_rect(Rect2(roundf(sx), roundf(104.0 - ph * 50.0), 2, 2), Color(0.95, 0.95, 0.95, 0.5 * (1.0 - ph)))
	# wooden training dummies
	for dx in [24.0, 232.0]:
		draw_rect(Rect2(dx - 3, 108, 6, 28), Color("#7a4a28"))
		draw_rect(Rect2(dx - 3, 108, 2, 28), Color("#9a6a3a"))
		draw_rect(Rect2(dx - 9, 116, 6, 2), Color("#6a3a1e"))
		draw_rect(Rect2(dx + 3, 116, 6, 2), Color("#6a3a1e"))
		draw_rect(Rect2(dx - 1, 124, 8, 2), Color("#6a3a1e"))
		draw_rect(Rect2(dx - 5, 136, 10, 2), Color("#5a3a20"))
	# drifting ginkgo leaves
	_falling(14, [Color("#f0c030"), Color("#e8a820"), Color("#f8d860")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.4, 0.3, 0.08))


# ---- succubus city: a neon cyberpunk metropolis in the underworld

func _bg_succubuscity() -> void:
	_sky(["#12040e", "#1a0614", "#24081c", "#300a24", "#3e0c2a", "#4e0e2e", "#621230", "#781a30"])
	# the cavern roof of the underworld, stalactites dripping from the dark
	for i in 22:
		var sx := -8.0 + i * 12.6
		var sl := 8.0 + float((i * 13) % 14)
		_poly([Vector2(sx, -2), Vector2(sx + 12, -2), Vector2(sx + 6, sl + 20)], Color("#0a0208"))
	# a black sun with a burning corona
	var cp := 0.5 + 0.5 * sin(t * 1.4)
	draw_circle(Vector2(196, 40), 24.0 + cp * 2.0, Color(1, 0.2, 0.4, 0.10))
	draw_circle(Vector2(196, 40), 15.0, Color("#ff3a6a"))
	draw_circle(Vector2(196, 40), 13.0, Color("#0c0208"))
	# far skyline: horned spires with flickering windows
	var far := Color("#2a0c26")
	for i in 18:
		var bx := -8.0 + i * 15.0
		var bh := 30.0 + float((i * 29) % 34)
		var bw := 10.0 + float((i * 7) % 6)
		draw_rect(Rect2(bx, 100 - bh, bw, bh), far)
		if i % 3 == 0:
			_poly([Vector2(bx, 100 - bh), Vector2(bx - 3, 100 - bh - 8), Vector2(bx + 3, 100 - bh)], far)
			_poly([Vector2(bx + bw, 100 - bh), Vector2(bx + bw + 3, 100 - bh - 8), Vector2(bx + bw - 3, 100 - bh)], far)
		elif i % 3 == 1:
			draw_rect(Rect2(bx + bw * 0.5, 100 - bh - 10, 1, 10), far)
			if fmod(t * 1.5 + i, 2.0) < 1.0:
				draw_rect(Rect2(bx + bw * 0.5, 100 - bh - 11, 1, 1), Color("#ff3060"))
		for k in 10:
			var wx := bx + 2.0 + float((k * 5) % int(bw - 3))
			var wy := 100.0 - bh + 4.0 + float((k * 11) % int(bh - 8))
			if sin(t * 0.7 + i * 3.1 + k * 1.7) > -0.3:
				draw_rect(Rect2(wx, wy, 1, 2), Color("#ff60c0") if (i + k) % 3 == 0 else (Color("#60f0ff") if (i + k) % 3 == 1 else Color("#ffb050")))
	# flying cars streaking between the towers
	for i in 4:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var cx := fmod(t * (50.0 + i * 15.0) + i * 77.0, W + 60.0) - 30.0
		if dir < 0.0:
			cx = W - cx
		var cy := 34.0 + i * 9.0
		var cc := Color("#ff40a0") if i % 2 == 0 else Color("#40e0ff")
		for k in 8:
			draw_rect(Rect2(roundf(cx - dir * (k * 3 + 4)), cy + 1, 3, 1), Color(cc.r, cc.g, cc.b, 0.6 - k * 0.07))
		draw_rect(Rect2(roundf(cx) - 3, cy, 7, 3), Color("#1a1020"))
		draw_rect(Rect2(roundf(cx) + (2 if dir > 0.0 else -3), cy + 1, 1, 1), Color("#fff0c0"))
	# giant hologram billboard: a winged, horned heart
	var hb := Vector2(64, 46)
	var hf := 0.75 + 0.25 * sin(t * 3.0)
	if fmod(t * 7.3, 9.0) < 0.3:
		hf = 0.3
	draw_rect(Rect2(hb.x - 26, hb.y - 18, 52, 38), Color(0.1, 0.02, 0.1, 0.8))
	draw_rect(Rect2(hb.x - 26, hb.y - 18, 52, 38), Color(1, 0.3, 0.7, 0.8 * hf), false, 1.0)
	var pink := Color(1.0, 0.35, 0.7, hf)
	draw_circle(hb + Vector2(-4, -2), 5.0, pink)
	draw_circle(hb + Vector2(4, -2), 5.0, pink)
	_poly([hb + Vector2(-9, 0), hb + Vector2(9, 0), hb + Vector2(0, 10)], pink)
	_poly([hb + Vector2(-6, -6), hb + Vector2(-10, -14), hb + Vector2(-3, -7)], Color(1, 0.2, 0.3, hf))
	_poly([hb + Vector2(6, -6), hb + Vector2(10, -14), hb + Vector2(3, -7)], Color(1, 0.2, 0.3, hf))
	var flap := roundf(sin(t * 4.0) * 2.0)
	for side in [-1.0, 1.0]:
		_poly([hb + Vector2(side * 9, -2), hb + Vector2(side * 22, -10 + flap), hb + Vector2(side * 20, 2), hb + Vector2(side * 16, -1), hb + Vector2(side * 13, 4)], Color(0.6, 0.15, 0.6, hf))
	# scanlines over the hologram
	for k in 19:
		draw_rect(Rect2(hb.x - 25, hb.y - 17 + k * 2, 50, 1), Color(0, 0, 0, 0.18))
	_text(self, "SIN", Vector2(hb.x - 6, hb.y + 12), 1, Color(0.5, 1.0, 1.0, hf))
	# near building fronts with neon tube outlines
	for b in [[-8.0, 58.0, 44.0, Color("#ff40a0")], [172.0, 50.0, 30.0, Color("#40e0ff")], [214.0, 62.0, 50.0, Color("#b060ff")]]:
		var bx: float = b[0]
		var by: float = b[1]
		var bw: float = b[2]
		var nc: Color = b[3]
		draw_rect(Rect2(bx, by, bw, 100 - by), Color("#180818"))
		var na := 0.8 + 0.2 * sin(t * 9.0 + bx)
		draw_rect(Rect2(bx + 1, by, bw - 2, 1), Color(nc.r, nc.g, nc.b, na))
		draw_rect(Rect2(bx + 1, by, 1, 100 - by), Color(nc.r, nc.g, nc.b, na * 0.7))
		for k in int((100 - by) / 10.0):
			for j in int(bw / 8.0):
				draw_rect(Rect2(bx + 4 + j * 8, by + 5 + k * 10, 4, 4), Color(0.9, 0.4, 0.6, 0.35) if (j + k + int(bx)) % 3 != 0 else Color(0.1, 0.05, 0.1))
	# vertical sign: HELL, its letters lighting one by one
	draw_rect(Rect2(178, 54, 12, 42), Color("#0c0410"))
	draw_rect(Rect2(178, 54, 12, 42), Color("#40e0ff"), false, 1.0)
	var lit := int(fmod(t * 2.0, 6.0))
	for k in 4:
		var lc := Color("#80f8ff") if k < lit else Color(0.2, 0.5, 0.6)
		_text(self, "HELL"[k], Vector2(182, 58 + k * 9), 1, lc)
	# bat-wing sign over the shop on the right
	var wg := Color("#ff60c0") if fmod(t, 3.0) > 0.12 else Color(0.4, 0.1, 0.3)
	draw_rect(Rect2(226, 74, 28, 10), Color("#0c0410"))
	_text(self, "BAR", Vector2(234, 77), 1, wg)
	_poly([Vector2(226, 78), Vector2(216, 72), Vector2(219, 80), Vector2(214, 82), Vector2(226, 82)], wg)
	_poly([Vector2(254, 78), Vector2(264, 72), Vector2(261, 80), Vector2(266, 82), Vector2(254, 82)], wg)
	# the wet street, glowing lava grates, neon reflections
	_floor([["#1c0c1c", 6], ["#1a0a1a", 8], ["#180918", 10], ["#160816", 12], ["#140714", 14], ["#120612", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#ff40a0"))
	draw_rect(Rect2(-8, 102, W + 16, 1), Color(1, 0.3, 0.6, 0.4))
	for r in [[64.0, Color(1, 0.35, 0.7)], [184.0, Color(0.3, 0.9, 1.0)], [240.0, Color(1, 0.4, 0.8)], [20.0, Color(1, 0.3, 0.6)]]:
		var rx: float = r[0]
		var rc: Color = r[1]
		for k in 12:
			var ry := 104.0 + k * 5.0
			var wob := roundf(sin(t * 3.0 + k * 0.9 + rx) * 2.0)
			draw_rect(Rect2(rx - 6 + wob, ry, 12 - k * 0.6, 1), Color(rc.r, rc.g, rc.b, 0.35 - k * 0.025))
	# neon lane markings
	for k in 8:
		var lx := fmod(k * 36.0 - t * 20.0, W + 36.0)
		if lx < -18.0:
			lx += W + 36.0
		draw_rect(Rect2(roundf(lx), 168, 18, 1), Color(0.3, 0.9, 1.0, 0.6))
	# lava grates and venting steam
	for g in [[40.0, 132.0], [216.0, 128.0], [128.0, 162.0]]:
		var gx: float = g[0]
		var gy: float = g[1]
		var gp := 0.6 + 0.4 * sin(t * 2.0 + gx)
		_ellipse(Vector2(gx, gy), 14.0, 3.0, Color(1, 0.3, 0.1, 0.15 * gp))
		draw_rect(Rect2(gx - 8, gy - 1, 16, 3), Color(1, 0.4, 0.1, 0.8 * gp))
		for k in 5:
			draw_rect(Rect2(gx - 7 + k * 3, gy - 1, 1, 3), Color("#1a0a10"))
		for i in 6:
			var ph := fmod(t * 0.5 + i / 6.0, 1.0)
			var sx := gx + sin(ph * 6.0 + i) * 4.0
			draw_circle(Vector2(sx, gy - 2 - ph * 30.0), 2.0 + ph * 4.0, Color(0.8, 0.6, 0.8, 0.15 * (1.0 - ph)))
	# imp drones zipping overhead
	for i in 2:
		var ip := Vector2(128 + sin(t * (0.6 + i * 0.3) + i * 2.0) * 90.0, 76 + cos(t * (0.9 + i * 0.4)) * 8.0)
		var wf := 1.0 if sin(t * 18.0 + i) > 0.0 else -1.0
		draw_rect(Rect2(roundf(ip.x) - 1, roundf(ip.y), 3, 3), Color("#c02040"))
		draw_rect(Rect2(roundf(ip.x) - 1, roundf(ip.y) - 1, 1, 1), Color("#c02040"))
		draw_rect(Rect2(roundf(ip.x) + 1, roundf(ip.y) - 1, 1, 1), Color("#c02040"))
		draw_line(Vector2(roundf(ip.x) - 1, roundf(ip.y) + 1), Vector2(roundf(ip.x) - 4, roundf(ip.y) - wf), Color("#601030"), 1.0)
		draw_line(Vector2(roundf(ip.x) + 2, roundf(ip.y) + 1), Vector2(roundf(ip.x) + 5, roundf(ip.y) - wf), Color("#601030"), 1.0)
		draw_rect(Rect2(roundf(ip.x), roundf(ip.y) + 1, 1, 1), Color("#ffff60"))
	# ember rain
	for i in 30:
		var ry := fmod(i * 37.0 + t * (70.0 + (i % 4) * 15.0), 180.0)
		var rx := fmod(i * 59.0 - ry * 0.25, W + 16.0) - 8.0
		if rx < -8.0:
			rx += W + 16.0
		draw_rect(Rect2(roundf(rx), roundf(ry), 1, 3), Color(1, 0.35 + (i % 3) * 0.12, 0.4, 0.55))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.3, 0.7, 0.08))


# ---- pirate cove: a hidden bay between sea cliffs, the ship at anchor, plunder ashore

func _bg_piratecove() -> void:
	_sky(["#2a2a5a", "#3a3266", "#523a6c", "#704470", "#924e6c", "#b45c64", "#d4705a", "#ec9258"])
	draw_circle(Vector2(128, 80), 30.0, Color(1, 0.7, 0.4, 0.15))
	draw_circle(Vector2(128, 80), 14.0, Color("#ffc070"))
	_ocean(78, sin(t * 0.8) * 0.5)
	# sun glitter on the water
	for i in 10:
		var gx := 128.0 + float((i * 17) % 40) - 20.0
		var gy := 82.0 + float((i * 5) % 16)
		if sin(t * 3.0 + i * 1.9) > 0.2:
			draw_rect(Rect2(gx, gy, 3, 1), Color(1, 0.85, 0.5, 0.9))
	# the pirate ship at anchor, rocking gently
	var rk := sin(t * 0.9) * 1.5
	var sx := 150.0
	var sy := 92.0 + rk * 0.5
	_poly([Vector2(sx - 30, sy - 8), Vector2(sx + 32, sy - 8 - rk), Vector2(sx + 24, sy + 2), Vector2(sx - 24, sy + 2)], Color("#3a2418"))
	draw_rect(Rect2(sx - 28, sy - 6, 56, 1), Color("#a07a40"))
	for k in 5:
		draw_rect(Rect2(sx - 18 + k * 9, sy - 4, 2, 2), Color("#1a0e08"))
	draw_rect(Rect2(sx - 30, sy - 16, 12, 8), Color("#3a2418"))
	for mx in [sx - 10.0, sx + 12.0]:
		draw_rect(Rect2(mx, sy - 52, 2, 44), Color("#2a1a10"))
		_poly([Vector2(mx - 12, sy - 46), Vector2(mx + 14, sy - 46), Vector2(mx + 16 + rk, sy - 20), Vector2(mx - 10 + rk, sy - 20)], Color("#1e1a1e"))
	# the jolly roger
	var fw := roundf(sin(t * 5.0) * 1.0)
	draw_rect(Rect2(sx + 13, sy - 60, 12, 7 + fw), Color("#101010"))
	draw_rect(Rect2(sx + 17, sy - 59, 4, 3), Color("#f0f0e0"))
	draw_rect(Rect2(sx + 18, sy - 58, 1, 1), Color("#101010"))
	draw_rect(Rect2(sx + 20, sy - 58, 1, 1), Color("#101010"))
	draw_rect(Rect2(sx + 15, sy - 55, 8, 1), Color("#f0f0e0"))
	# sea cliffs framing the cove, one with a rock arch
	var rock := Color("#4a3a44")
	var rock2 := Color("#3a2c36")
	_poly([Vector2(-8, 100), Vector2(-8, 14), Vector2(18, 20), Vector2(40, 44), Vector2(52, 76), Vector2(60, 100)], rock)
	_poly([Vector2(-8, 100), Vector2(-8, 14), Vector2(12, 24), Vector2(24, 60), Vector2(30, 100)], rock2)
	_poly([Vector2(200, 100), Vector2(206, 58), Vector2(226, 30), Vector2(264, 22), Vector2(264, 100)], rock)
	_poly([Vector2(194, 52), Vector2(206, 46), Vector2(206, 62), Vector2(196, 64)], rock)
	_poly([Vector2(176, 100), Vector2(180, 64), Vector2(196, 52), Vector2(196, 64), Vector2(188, 74), Vector2(186, 100)], rock)
	for k in 6:
		draw_rect(Rect2(4 + k * 6, 30 + k * 10, 8, 1), Color("#5a4a54"))
		draw_rect(Rect2(214 + k * 7, 34 + k * 9, 8, 1), Color("#5a4a54"))
	# palms clinging to the cliff top
	_palm(250, 50, -1)
	# surf breaking on the rocks
	for i in 6:
		var ph := fmod(t * 0.7 + i * 0.4, 1.0)
		var fx: float = [56.0, 60.0, 182.0, 188.0, 200.0, 206.0][i]
		draw_circle(Vector2(fx, 98 - ph * 6), 1.0 + ph * 3.0, Color(1, 1, 1, 0.7 * (1.0 - ph)))
	# the beach
	_floor([["#d8b47c", 6], ["#d4b078", 8], ["#d0ac74", 10], ["#cca870", 12], ["#c8a46c", 14], ["#c4a068", 30]])
	for k in 3:
		var wv := sin(t * 1.2 + k) * 2.0
		draw_rect(Rect2(-8, 100 + k * 2 + roundf(wv * 0.5), W + 16, 1), Color(1, 1, 1, 0.5 - k * 0.12))
	# a campfire with a roasting spit
	var fl := sin(t * 19.0) * 0.8
	draw_circle(Vector2(128, 116), 16.0 + fl, Color(1, 0.6, 0.2, 0.12))
	draw_rect(Rect2(120, 120, 16, 2), Color("#4a2e18"))
	draw_circle(Vector2(128, 117 - fl), 4.0 + fl * 0.5, Color("#f06020"))
	draw_circle(Vector2(128, 118), 2.0, Color("#ffd060"))
	draw_rect(Rect2(119, 108, 1, 12), Color("#5a3a20"))
	draw_rect(Rect2(137, 108, 1, 12), Color("#5a3a20"))
	draw_rect(Rect2(119, 108, 19, 1), Color("#5a3a20"))
	# plunder: an open chest, barrels, a rowboat
	draw_rect(Rect2(28, 122, 16, 9), Color("#5a3a20"))
	draw_rect(Rect2(28, 122, 16, 1), Color("#c09040"))
	_poly([Vector2(28, 122), Vector2(44, 122), Vector2(46, 116), Vector2(30, 116)], Color("#4a3018"))
	_ellipse(Vector2(36, 122), 7.0, 2.0, Color("#f0c040"))
	for i in 3:
		if sin(t * 3.0 + i * 2.0) > 0.5:
			draw_rect(Rect2(32 + i * 4, 121, 1, 1), Color.WHITE)
	for bx in [214.0, 226.0]:
		draw_rect(Rect2(bx - 5, 112, 10, 13), Color("#7a4a28"))
		draw_rect(Rect2(bx - 5, 114, 10, 1), Color("#3a2a20"))
		draw_rect(Rect2(bx - 5, 122, 10, 1), Color("#3a2a20"))
	_poly([Vector2(176, 106), Vector2(204, 106), Vector2(200, 112), Vector2(180, 112)], Color("#6a4428"))
	draw_rect(Rect2(178, 106, 24, 1), Color("#9a6a38"))
	# a crab scuttling along the sand
	var cx := 60.0 + sin(t * 0.6) * 40.0
	var leg := 1.0 if fmod(t * 8.0, 2.0) > 1.0 else 0.0
	draw_rect(Rect2(roundf(cx) - 2, 170, 5, 2), Color("#d04020"))
	draw_rect(Rect2(roundf(cx) - 3, 169 - leg, 1, 1), Color("#d04020"))
	draw_rect(Rect2(roundf(cx) + 3, 169 - leg, 1, 1), Color("#d04020"))
	draw_rect(Rect2(roundf(cx) - 3, 172, 1, 1), Color("#a03018"))
	draw_rect(Rect2(roundf(cx) + 3, 172, 1, 1), Color("#a03018"))
	_gulls(Color("#3a2a3a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.5, 0.3, 0.08))


# ---- mushroom forest: giant toadstools towering overhead, spores in the light

func _giantshroom(x: float, base: float, h: float, cap: float, col: Color, spots: bool) -> void:
	var sw := 2.0 + h * 0.06
	draw_rect(Rect2(x - sw, base - h, sw * 2.0, h), Color("#e8dcc0"))
	draw_rect(Rect2(x + sw * 0.3, base - h, sw * 0.7, h), Color("#c8b8a0"))
	draw_rect(Rect2(x - sw - 2, base - h * 0.6, sw * 2.0 + 4, 2), Color("#f0e8d8"))
	_ellipse(Vector2(x, base - h + 2), cap, cap * 0.18, Color("#b0a090"))
	_ellipse(Vector2(x, base - h), cap, cap * 0.45, col)
	draw_rect(Rect2(x - cap, base - h, cap * 2.0, cap * 0.08 + 1), col.darkened(0.25))
	_ellipse(Vector2(x - cap * 0.3, base - h - cap * 0.2), cap * 0.35, cap * 0.12, col.lightened(0.25))
	if spots:
		for k in 6:
			var px := x - cap * 0.7 + float((k * 37) % 14) / 14.0 * cap * 1.4
			var py := base - h - cap * 0.05 - float((k * 23) % 7) / 7.0 * cap * 0.3
			_ellipse(Vector2(px, py), cap * 0.09 + 1, cap * 0.05 + 1, Color("#f8f4e8"))


func _bg_mushroomforest() -> void:
	_sky(["#5a9a6a", "#68a470", "#78ae76", "#8ab87c", "#9cc282", "#b0cc8a", "#c4d692", "#d8e09a"])
	# hazy layers of distant stalks
	for i in 16:
		var x := -4.0 + i * 17.0
		draw_rect(Rect2(x, 40, 4, 60), Color(0.4, 0.55, 0.4, 0.5))
		_ellipse(Vector2(x + 2, 40 + float((i * 11) % 20)), 14.0, 5.0, Color(0.45, 0.6, 0.45, 0.6))
	# sunbeams slanting through the caps
	for i in 4:
		var bx := 30.0 + i * 60.0
		_poly([Vector2(bx, 0), Vector2(bx + 14, 0), Vector2(bx + 44, 140), Vector2(bx + 24, 140)], Color(1, 1, 0.8, 0.08 + 0.03 * sin(t + i)))
	_giantshroom(104, 100, 50, 26, Color("#c87a3a"), false)
	_giantshroom(168, 100, 40, 20, Color("#6a8ad0"), true)
	_floor([["#4a7a3a", 6], ["#46763a", 8], ["#427238", 10], ["#3e6e36", 12], ["#3a6a34", 14], ["#366632", 30]])
	# mossy leaf litter
	for i in 30:
		var gx := float((i * 59) % W)
		var gy := 104.0 + float((i * 31) % 72)
		draw_rect(Rect2(gx, gy, 3, 1), Color("#5a8a44") if i % 2 == 0 else Color("#7a6a3a"))
	# the great toadstools at the edges, caps arching overhead
	_giantshroom(12, 128, 86, 40, Color("#d03a30"), true)
	_giantshroom(244, 132, 80, 36, Color("#d8a040"), false)
	# little mushroom clusters
	for m in [[48.0, 118.0, Color("#d03a30")], [54.0, 120.0, Color("#e0c080")], [206.0, 116.0, Color("#a070d0")], [126.0, 170.0, Color("#d03a30")], [134.0, 172.0, Color("#e0c080")], [18.0, 166.0, Color("#a070d0")], [236.0, 170.0, Color("#d03a30")]]:
		var mx: float = m[0]
		var my: float = m[1]
		var mc: Color = m[2]
		draw_rect(Rect2(mx - 1, my - 4, 2, 4), Color("#f0e8d8"))
		_ellipse(Vector2(mx, my - 4), 4.0, 2.0, mc)
		draw_rect(Rect2(mx - 2, my - 5, 1, 1), Color("#f8f4e8"))
	# ferns swaying
	for fx in [36.0, 72.0, 190.0, 222.0]:
		for k in 5:
			var a := -PI * 0.5 + (k - 2) * 0.5 + sin(t * 1.3 + fx) * 0.08
			var tip := Vector2(fx, 114) + Vector2(cos(a), sin(a)) * 12.0
			for j in 6:
				var p := Vector2(fx, 114).lerp(tip, j / 6.0)
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 2, 1), Color("#3a8a3a"))
	# a snail on its slow way across
	var snx := fmod(t * 2.0, W + 20.0) - 10.0
	draw_rect(Rect2(roundf(snx) - 3, 176, 8, 2), Color("#b0a080"))
	draw_circle(Vector2(roundf(snx), 174), 3.0, Color("#a06030"))
	draw_circle(Vector2(roundf(snx), 174), 1.5, Color("#c08040"))
	draw_rect(Rect2(roundf(snx) + 4, 173, 1, 3), Color("#b0a080"))
	# floating spores drifting upward
	for i in 26:
		var sy := 170.0 - fmod(i * 31.0 + t * (5.0 + (i % 3) * 2.0), 170.0)
		var sx := float((i * 53) % W) + roundf(sin(t * 0.8 + i) * 5.0)
		var sc := Color(1, 1, 0.7, 0.7) if i % 2 == 0 else Color(0.8, 1, 0.8, 0.6)
		draw_rect(Rect2(sx, roundf(sy), 1, 1), sc)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.6, 0.3, 0.10))


# ---- desert canyon: red sandstone walls, a natural arch, vultures overhead

func _bg_canyon() -> void:
	_sky(["#3a7ad0", "#4a86d4", "#5c92d8", "#70a0da", "#86acdc", "#9cb8dc", "#b2c4da", "#c8ccd4"])
	_clouds(Color("#fff8f0"), Color("#e0d0c8"))
	# vultures circling
	for i in 2:
		var a := t * 0.4 + i * PI
		var vx := 128.0 + cos(a) * 50.0
		var vy := 30.0 + sin(a) * 8.0 + i * 6.0
		var wf := 1.0 if sin(t * 3.0 + i) > 0.0 else 0.0
		draw_line(Vector2(vx - 6, vy - 1 - wf), Vector2(vx, vy), Color("#2a1a1a"), 1.0)
		draw_line(Vector2(vx, vy), Vector2(vx + 6, vy - 1 - wf), Color("#2a1a1a"), 1.0)
		draw_rect(Rect2(roundf(vx) - 1, roundf(vy), 2, 1), Color("#2a1a1a"))
	# far mesas and a natural stone arch
	_poly([Vector2(70, 100), Vector2(80, 60), Vector2(176, 60), Vector2(186, 100)], Color("#c88a6a"))
	draw_rect(Rect2(80, 60, 96, 3), Color("#d89a78"))
	_poly([Vector2(106, 100), Vector2(110, 76), Vector2(116, 70), Vector2(140, 70), Vector2(146, 76), Vector2(150, 100)], Color("#9ab0d8"))
	for k in 3:
		draw_rect(Rect2(82 + k * 2, 70 + k * 10, 92 - k * 4, 1), Color("#b07a5a"))
	# layered canyon walls on both sides
	var bands := [Color("#b04a2a"), Color("#c45e36"), Color("#a8462a"), Color("#d4744a"), Color("#9a3e26"), Color("#c0603a")]
	for side in 2:
		for y in range(0, 100):
			var k := clampi(int((y - 4) / 16.0), 0, 5)
			var c: Color = bands[k]
			var fy := float(y)
			var lw := 58.0 + fy * 0.12 + sin(fy * 0.21 + side * 2.0) * 4.0 + sin(fy * 0.9 + side) * 1.5 + sin(k * 1.7) * 3.0
			if (y - 4) % 16 == 0:
				c = c.lightened(0.15)
			if side == 0:
				draw_rect(Rect2(-8, y, lw + 8, 1), c)
				draw_rect(Rect2(roundf(lw) - 3, y, 3, 1), c.darkened(0.3))
			else:
				var rx := roundf(W - lw)
				draw_rect(Rect2(rx, y, W + 8 - rx, 1), c.darkened(0.15))
				draw_rect(Rect2(rx, y, 2, 1), c.lightened(0.1))
	for k in 5:
		var cx := 10.0 + k * 12.0
		draw_rect(Rect2(cx, 20 + k * 13, 1, 10), Color(0.4, 0.15, 0.1, 0.5))
		draw_rect(Rect2(W - cx, 26 + k * 11, 1, 9), Color(0.4, 0.15, 0.1, 0.5))
	# a hoodoo spire on each side
	for hx in [74.0, 182.0]:
		draw_rect(Rect2(hx - 3, 72, 6, 28), Color("#b8603a"))
		_ellipse(Vector2(hx, 72), 6.0, 3.0, Color("#8a4628"))
	_floor([["#d0905c", 6], ["#cc8c58", 8], ["#c88854", 10], ["#c48450", 12], ["#c0804c", 14], ["#bc7c48", 30]])
	# a dry riverbed of cracked mud
	_poly([Vector2(90, 100), Vector2(166, 100), Vector2(200, 180), Vector2(56, 180)], Color("#b87a4a"))
	for ck in [[Vector2(100, 120), Vector2(112, 124), Vector2(120, 118)], [Vector2(130, 140), Vector2(144, 136), Vector2(152, 144)], [Vector2(90, 160), Vector2(104, 156), Vector2(116, 162)], [Vector2(140, 166), Vector2(160, 162)]]:
		draw_polyline(PackedVector2Array(ck), Color("#8a5430"), 1.0)
	# boulders and desert scrub
	for r in [[24.0, 118.0, 9.0], [234.0, 122.0, 11.0], [36.0, 170.0, 7.0], [214.0, 172.0, 8.0]]:
		var rx: float = r[0]
		var ry: float = r[1]
		var rr: float = r[2]
		_ellipse(Vector2(rx, ry), rr, rr * 0.6, Color("#9a4e2e"))
		_ellipse(Vector2(rx - 1, ry - 2), rr * 0.6, rr * 0.3, Color("#c06a40"))
	for i in 8:
		var bx := float((i * 67) % W)
		var by := 108.0 + float((i * 29) % 60)
		for k in 4:
			draw_rect(Rect2(bx + k - 2, by - (k % 2) * 2 - 1, 1, 2), Color("#7a7a3a"))
	_cactus(52, 112)
	# a tumbleweed bouncing through
	var tx := fmod(t * 40.0, W + 60.0) - 30.0
	var ty := 140.0 - absf(sin(t * 5.0)) * 8.0
	draw_arc(Vector2(tx, ty), 5.0, 0.0, TAU, 12, Color("#a08050"), 1.0)
	draw_arc(Vector2(tx, ty), 3.0, t * 6.0, t * 6.0 + 4.0, 8, Color("#8a6a40"), 1.0)
	draw_line(Vector2(tx - 4, ty), Vector2(tx + 4, ty), Color("#8a6a40"), 1.0)
	# blowing dust
	for i in 12:
		var dx := fmod(i * 47.0 + t * 30.0, W + 20.0) - 10.0
		var dy := 106.0 + float((i * 23) % 70)
		draw_rect(Rect2(roundf(dx), dy, 4, 1), Color(0.9, 0.7, 0.5, 0.35))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.3, 0.15, 0.10))


# ---- lighthouse: a stormy night on a sea cliff, the great lamp sweeping the waves

func _bg_lighthouse() -> void:
	var flash := fmod(t, 7.0)
	var lit := flash < 0.12 or (flash > 0.25 and flash < 0.32)
	_sky(["#0c1220", "#101828", "#141e30", "#182438", "#1c2a40", "#203048", "#243650", "#283c56"])
	if lit:
		draw_rect(Rect2(-8, -8, W + 16, 110), Color(0.8, 0.85, 1.0, 0.35))
		draw_polyline(PackedVector2Array([Vector2(60, 0), Vector2(54, 16), Vector2(64, 24), Vector2(56, 44), Vector2(62, 52)]), Color.WHITE, 1.0)
	# heavy storm clouds rolling
	for i in 8:
		var cx := fmod(i * 41.0 + t * (6.0 + (i % 3) * 2.0), W + 60.0) - 30.0
		_ellipse(Vector2(cx, 18.0 + (i % 3) * 8.0), 30.0, 9.0, Color("#1a2232") if i % 2 == 0 else Color("#242e40"))
	# the stormy sea, heaving
	var heave := sin(t * 1.2) * 2.0
	draw_rect(Rect2(-8, 74 + heave, W + 16, 30), Color("#14263a"))
	for i in 24:
		var row := i % 4
		var wx := fmod(i * 37.0 + t * (10.0 + row * 4.0), W + 30.0) - 15.0
		var wy := 76.0 + heave + row * 6.0 + sin(t * 2.0 + i) * 1.5
		_poly([Vector2(wx - 8, wy + 3), Vector2(wx, wy - 2), Vector2(wx + 8, wy + 3)], Color("#1e3650"))
		draw_rect(Rect2(roundf(wx) - 1, roundf(wy) - 1, 3, 1), Color(0.8, 0.9, 1.0, 0.6))
	# a lone ship tossing on the waves, guided by the light
	var shx := 40.0 + sin(t * 0.2) * 6.0
	var shy := 80.0 + heave + sin(t * 1.6) * 2.0
	_poly([Vector2(shx - 8, shy), Vector2(shx + 8, shy), Vector2(shx + 6, shy + 3), Vector2(shx - 6, shy + 3)], Color("#0a0e14"))
	draw_rect(Rect2(shx, shy - 10, 1, 10), Color("#0a0e14"))
	_poly([Vector2(shx + 1, shy - 9), Vector2(shx + 6, shy - 2), Vector2(shx + 1, shy - 2)], Color("#2a3040"))
	draw_rect(Rect2(shx - 3, shy - 1, 1, 1), Color("#ffd070"))
	# the rocky headland and the lighthouse
	_poly([Vector2(150, 104), Vector2(164, 82), Vector2(186, 74), Vector2(226, 72), Vector2(250, 80), Vector2(264, 90), Vector2(264, 104)], Color("#2a2a30"))
	var lx := 206.0
	_poly([Vector2(lx - 10, 76), Vector2(lx - 6, 38), Vector2(lx + 6, 38), Vector2(lx + 10, 76)], Color("#e8e4dc"))
	for k in 3:
		var y := 42.0 + k * 12.0
		var hw := 6.5 + k * 1.2
		_poly([Vector2(lx - hw, y), Vector2(lx + hw, y), Vector2(lx + hw + 1, y + 8), Vector2(lx - hw - 1, y + 8)], Color("#c03030"))
	draw_rect(Rect2(lx + 2, 40, 4, 36), Color(0, 0, 0, 0.18))
	draw_rect(Rect2(lx - 9, 36, 18, 2), Color("#2a2a2a"))
	draw_rect(Rect2(lx - 5, 27, 10, 9), Color("#ffe8a0"))
	draw_rect(Rect2(lx - 5, 27, 1, 9), Color("#2a2a2a"))
	draw_rect(Rect2(lx + 4, 27, 1, 9), Color("#2a2a2a"))
	_poly([Vector2(lx - 7, 27), Vector2(lx, 21), Vector2(lx + 7, 27)], Color("#2a2a2a"))
	draw_rect(Rect2(lx - 2, 62, 4, 6), Color("#ffd070"))
	# the sweeping beam
	var ang := t * 0.9
	var c := cos(ang)
	var reach := 260.0 * c
	var spread := 10.0 + absf(c) * 6.0
	var bc := Vector2(lx, 31)
	var ba := 0.10 + 0.12 * absf(c)
	_poly([bc, bc + Vector2(reach, -spread), bc + Vector2(reach, spread + 10)], Color(1, 0.95, 0.7, ba))
	draw_circle(bc, 10.0 + absf(sin(ang)) * 6.0, Color(1, 0.95, 0.7, 0.25 + 0.3 * absf(sin(ang))))
	# the clifftop where the fight happens
	_floor([["#3a4a3a", 6], ["#364636", 8], ["#324232", 10], ["#2e3e2e", 12], ["#2a3a2a", 14], ["#263626", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#4a5a48"))
	for i in 24:
		var gx := float((i * 53) % W)
		var gy := 104.0 + float((i * 29) % 70)
		var lean := roundf(sin(t * 3.0 + i) * 1.0) + 1.0
		draw_rect(Rect2(gx, gy, 1, 2), Color("#4a6a40"))
		draw_rect(Rect2(gx + lean, gy - 2, 1, 2), Color("#4a6a40"))
	for r in [[20.0, 122.0, 10.0], [236.0, 126.0, 12.0], [110.0, 172.0, 8.0]]:
		var rx: float = r[0]
		var ry: float = r[1]
		var rr: float = r[2]
		_ellipse(Vector2(rx, ry), rr, rr * 0.5, Color("#3a3a40"))
		_ellipse(Vector2(rx - 1, ry - 2), rr * 0.6, rr * 0.25, Color("#4e4e56"))
	# spray bursting up over the cliff edge
	var sp := fmod(t * 0.5, 1.0)
	for k in 8:
		var px := 30.0 + k * 26.0 + sin(k * 2.3) * 8.0
		var py := 102.0 - sp * 16.0 + sp * sp * 14.0 - float(k % 3) * 2.0
		draw_rect(Rect2(roundf(px), roundf(py), 2, 2), Color(0.85, 0.9, 1.0, 0.6 * (1.0 - sp)))
	# slanting rain
	for i in 40:
		var ry := fmod(i * 29.0 + t * 160.0, 185.0) - 5.0
		var rx := fmod(i * 47.0 - ry * 0.4 + t * 20.0, W + 20.0) - 10.0
		draw_line(Vector2(rx, ry), Vector2(rx - 2, ry + 5), Color(0.7, 0.8, 1.0, 0.45), 1.0)
	if lit:
		draw_rect(Rect2(-8, 100, W + 16, 80), Color(0.8, 0.85, 1.0, 0.12))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.7, 0.9, 0.06))


# ---- fairy kingdom: a pastel castle on the hill, a rainbow, a meadow of giant flowers

func _bg_fairykingdom() -> void:
	_sky(["#7ab0f0", "#86b8f0", "#94c0f0", "#a4c8f0", "#b4d0f0", "#c4d8f0", "#d4e0f0", "#e4e8f0"])
	# a rainbow arching over everything
	var rb := [Color("#f06060"), Color("#f0a050"), Color("#f0e060"), Color("#70d070"), Color("#60a0f0"), Color("#a070e0")]
	for k in 6:
		draw_arc(Vector2(128, 110), 120.0 - k * 3.0, PI, TAU, 64, Color(rb[k].r, rb[k].g, rb[k].b, 0.4), 3.0)
	_clouds(Color("#ffffff"), Color("#f0e0f0"))
	# rolling hills
	for x in range(-8, W + 8, 2):
		var fx := float(x)
		var h1 := 76.0 + sin(fx * 0.025 + 0.5) * 8.0
		draw_rect(Rect2(x, h1, 2, 100 - h1), Color("#90d080"))
		var h2 := 88.0 + sin(fx * 0.04 + 2.0) * 5.0
		draw_rect(Rect2(x, h2, 2, 100 - h2), Color("#78c070"))
	# the castle: pastel towers with cone roofs and flags
	var cw := Color("#f8eef8")
	var cs := Color("#e0d0e8")
	draw_rect(Rect2(98, 46, 60, 34), cw)
	for x in range(98, 158, 6):
		draw_rect(Rect2(x, 43, 3, 3), cw)
	for tw in [[100.0, 30.0, 10.0, Color("#f090c0")], [128.0, 18.0, 14.0, Color("#a090f0")], [156.0, 30.0, 10.0, Color("#80c0f0")], [86.0, 44.0, 8.0, Color("#f0b070")], [170.0, 44.0, 8.0, Color("#90e0b0")]]:
		var tx: float = tw[0]
		var top: float = tw[1]
		var hw: float = tw[2] * 0.5
		var rc: Color = tw[3]
		draw_rect(Rect2(tx - hw, top, hw * 2.0, 80 - top), cw)
		draw_rect(Rect2(tx + hw - 2, top, 2, 80 - top), cs)
		_poly([Vector2(tx - hw - 2, top), Vector2(tx, top - hw * 3.0), Vector2(tx + hw + 2, top)], rc)
		_poly([Vector2(tx, top - hw * 3.0), Vector2(tx + hw + 2, top), Vector2(tx + 1, top)], rc.darkened(0.15))
		var fy := top - hw * 3.0
		draw_rect(Rect2(tx, fy - 6, 1, 6), Color("#8a7a8a"))
		var fw := roundf(sin(t * 4.0 + tx) * 1.0)
		_poly([Vector2(tx + 1, fy - 6), Vector2(tx + 7, fy - 5 + fw), Vector2(tx + 1, fy - 3)], rc)
		draw_rect(Rect2(tx - 1, top + 6, 2, 4), Color("#ffe8a0"))
	draw_rect(Rect2(122, 62, 12, 18), Color("#c090d0"))
	draw_circle(Vector2(128, 62), 6.0, Color("#c090d0"))
	draw_rect(Rect2(127, 56, 2, 24), Color("#a070b0"))
	# a sparkling waterfall-moat glimmer at the castle foot
	for i in 8:
		if sin(t * 4.0 + i * 1.7) > 0.3:
			draw_rect(Rect2(100 + i * 7, 81, 1, 1), Color.WHITE)
	# the meadow
	_floor([["#88d078", 6], ["#80c870", 8], ["#78c06a", 10], ["#70b864", 12], ["#68b05e", 14], ["#60a858", 30]])
	# a winding path to the castle
	_poly([Vector2(122, 100), Vector2(134, 100), Vector2(170, 180), Vector2(86, 180)], Color("#e8d8b0"))
	for k in 8:
		var py := 104.0 + k * 10.0
		var pw := 6.0 + k * 5.0
		draw_rect(Rect2(128 - pw * 0.5 + float((k * 7) % 5), py, 3, 1), Color("#c8b890"))
	# giant flowers along the sides
	for f in [[20.0, 132.0, 40.0, Color("#f070a0")], [46.0, 118.0, 26.0, Color("#f0d050")], [216.0, 120.0, 28.0, Color("#a080f0")], [242.0, 136.0, 42.0, Color("#70c0f0")]]:
		var fx: float = f[0]
		var fb: float = f[1]
		var fh: float = f[2]
		var fc: Color = f[3]
		var sw := roundf(sin(t * 1.2 + fx) * 2.0)
		draw_rect(Rect2(fx, fb - fh, 2, fh), Color("#4a9a4a"))
		_ellipse(Vector2(fx + 5, fb - fh * 0.4), 5.0, 2.0, Color("#5aaa50"))
		var c := Vector2(fx + 1 + sw, fb - fh)
		var pr := fh * 0.22
		for k in 6:
			var a := TAU * k / 6.0 + t * 0.2
			draw_circle(c + Vector2(cos(a), sin(a) * 0.8) * pr, pr * 0.6, fc)
		draw_circle(c, pr * 0.5, Color("#ffe060"))
		draw_circle(c + Vector2(-1, -1), pr * 0.2, Color("#fff8c0"))
	# small flowers dotting the meadow
	for i in 26:
		var gx := float((i * 61) % W)
		var gy := 106.0 + float((i * 37) % 70)
		var fc: Color = [Color("#ffffff"), Color("#f8a0c0"), Color("#f8e070"), Color("#b0a0f8")][i % 4]
		draw_rect(Rect2(gx, gy, 2, 2), fc)
		draw_rect(Rect2(gx, gy + 2, 1, 2), Color("#4a9a4a"))
	# fairy folk flitting about, leaving glitter
	for i in 5:
		var fc: Color = [Color("#ffb0e0"), Color("#b0e0ff"), Color("#fff0a0"), Color("#c0ffc0"), Color("#e0c0ff")][i]
		for tr in 5:
			var tt := t - tr * 0.07
			var p := Vector2(128 + sin(tt * (0.5 + i * 0.12) + i * 1.3) * 110.0, 60 + cos(tt * (0.9 + i * 0.17) + i) * 30.0 + i * 5.0)
			if tr == 0:
				var wf := 2.0 if sin(t * 28.0 + i) > 0.0 else 1.0
				draw_rect(Rect2(roundf(p.x) - wf, roundf(p.y) - 2, wf, 2), Color(fc.r, fc.g, fc.b, 0.8))
				draw_rect(Rect2(roundf(p.x) + 1, roundf(p.y) - 2, wf, 2), Color(fc.r, fc.g, fc.b, 0.8))
				draw_rect(Rect2(roundf(p.x), roundf(p.y) - 1, 1, 3), Color.WHITE)
			else:
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(fc.r, fc.g, fc.b, 0.8 - tr * 0.15))
	# butterflies
	for i in 3:
		var bp := Vector2(fmod(t * 14.0 + i * 90.0, W + 20.0) - 10.0, 120.0 + i * 16.0 + sin(t * 2.0 + i) * 6.0)
		var wf := 2.0 if sin(t * 16.0 + i) > 0.0 else 1.0
		var bc: Color = [Color("#f0a030"), Color("#60a0f0"), Color("#f070b0")][i]
		draw_rect(Rect2(roundf(bp.x) - wf, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x) + 1, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x), roundf(bp.y) - 1, 1, 3), Color("#3a2a20"))
	# drifting bubbles
	for i in 8:
		var by := 170.0 - fmod(i * 41.0 + t * 8.0, 170.0)
		var bx := float((i * 71) % W) + sin(t + i) * 6.0
		draw_arc(Vector2(roundf(bx), roundf(by)), 2.5, 0.0, TAU, 10, Color(1, 0.9, 1.0, 0.6), 1.0)
		draw_rect(Rect2(roundf(bx) - 1, roundf(by) - 1, 1, 1), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.8, 0.9, 0.10))


# ---- ghost ship: the deck of a spectral galleon adrift in green fog

func _bg_ghostship() -> void:
	_sky(["#060c10", "#081216", "#0a161a", "#0c1a1e", "#0e2022", "#102426", "#12282a", "#142c2c"])
	_stars(20, 50.0)
	var gp := 0.5 + 0.5 * sin(t * 1.1)
	draw_circle(Vector2(56, 34), 22.0, Color(0.5, 1.0, 0.7, 0.08))
	draw_circle(Vector2(56, 34), 12.0, Color("#c0f0c8"))
	draw_circle(Vector2(52, 31), 2.5, Color("#a0d8a8"))
	var rk := sin(t * 0.7) * 2.0
	# dark sea beyond the rail
	draw_rect(Rect2(-8, 78 + rk, W + 16, 30), Color("#0a1a1c"))
	for i in 14:
		var wx := fmod(i * 41.0 + t * 8.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(wx), roundf(82 + rk + (i % 3) * 5), 4, 1), Color(0.4, 0.9, 0.7, 0.35))
	# masts with tattered, see-through sails
	for m in [[60.0, 14.0], [190.0, 22.0]]:
		var mx: float = m[0]
		var mt: float = m[1]
		draw_rect(Rect2(mx - 2, mt, 4, 100 - mt), Color("#2a2420"))
		draw_rect(Rect2(mx - 24, mt + 8, 48, 2), Color("#2a2420"))
		var sw := sin(t * 0.8 + mx) * 3.0
		_poly([Vector2(mx - 22, mt + 10), Vector2(mx + 22, mt + 10), Vector2(mx + 20 + sw, mt + 34), Vector2(mx + 6 + sw, mt + 30), Vector2(mx - 4 + sw, mt + 38), Vector2(mx - 20 + sw, mt + 32)], Color(0.6, 0.9, 0.8, 0.22))
		for k in 3:
			draw_rect(Rect2(mx - 14 + k * 12 + sw * 0.5, mt + 18 + k * 3, 3, 4), Color(0.02, 0.05, 0.06, 0.8))
		draw_line(Vector2(mx, mt), Vector2(mx - 40, 92), Color("#1e1a18"), 1.0)
		draw_line(Vector2(mx, mt), Vector2(mx + 40, 92), Color("#1e1a18"), 1.0)
	# the ship's rail
	var deck := Color("#2e2620")
	draw_rect(Rect2(-8, 88 + rk * 0.3, W + 16, 3), Color("#3a3028"))
	draw_rect(Rect2(-8, 98, W + 16, 3), Color("#3a3028"))
	for x in range(-6, W + 8, 10):
		draw_rect(Rect2(x, 90 + rk * 0.3, 2, 9), Color("#2a2018"))
	# a skeleton slumped on the rail
	draw_circle(Vector2(232, 84 + rk * 0.3), 3.0, Color("#d8d4c0"))
	draw_rect(Rect2(231, 83 + rk * 0.3, 1, 1), Color("#101010"))
	draw_rect(Rect2(233, 83 + rk * 0.3, 1, 1), Color("#101010"))
	for k in 3:
		draw_rect(Rect2(229, 88 + k * 2 + rk * 0.3, 6, 1), Color("#d8d4c0"))
	# the ghostly helmsman at the wheel
	var hb := sin(t * 1.5) * 2.0
	var hx := 128.0
	var ga := 0.35 + 0.15 * gp
	draw_circle(Vector2(hx, 74), 9.0, Color("#2a2018"))
	for k in 8:
		var a := TAU * k / 8.0 + t * 0.3
		draw_line(Vector2(hx, 74), Vector2(hx, 74) + Vector2(cos(a), sin(a)) * 11.0, Color("#3a3028"), 1.0)
	draw_rect(Rect2(hx - 1, 74, 2, 26), Color("#2a2018"))
	draw_circle(Vector2(hx, 58 + hb), 4.0, Color(0.6, 1.0, 0.8, ga))
	_poly([Vector2(hx - 6, 62 + hb), Vector2(hx + 6, 62 + hb), Vector2(hx + 8, 84 + hb), Vector2(hx, 80 + hb), Vector2(hx - 8, 84 + hb)], Color(0.6, 1.0, 0.8, ga * 0.8))
	_poly([Vector2(hx - 7, 54 + hb), Vector2(hx + 7, 54 + hb), Vector2(hx, 48 + hb)], Color(0.3, 0.6, 0.5, ga))
	draw_rect(Rect2(hx - 2, 57 + hb, 1, 1), Color(0.8, 1.0, 0.4))
	draw_rect(Rect2(hx + 1, 57 + hb, 1, 1), Color(0.8, 1.0, 0.4))
	# the deck
	_floor([["#342a22", 6], ["#30271f", 8], ["#2c241c", 10], ["#28211a", 12], ["#241e18", 14], ["#201b16", 30]])
	for k in 9:
		var y := 104.0 + k * 9.0
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#18140f"))
		var off := float((k * 23) % 30)
		for x in range(-8, W + 8, 30):
			draw_rect(Rect2(x + off, y - 8, 1, 8), Color("#18140f"))
	_poly([Vector2(150, 120), Vector2(168, 118), Vector2(172, 128), Vector2(152, 130)], Color("#0a0806"))
	# hanging green lanterns
	for lx in [24.0, 100.0, 158.0, 236.0]:
		var sw := sin(t * 0.7 + lx) * 2.0
		var p := Vector2(lx + sw, 70)
		draw_line(Vector2(lx, 60), p, Color("#2a2018"), 1.0)
		draw_circle(p + Vector2(0, 4), 10.0, Color(0.4, 1.0, 0.6, 0.10 + 0.05 * gp))
		draw_rect(Rect2(p.x - 2, p.y, 5, 7), Color(0.5, 1.0, 0.7, 0.8))
		draw_rect(Rect2(p.x - 2, p.y, 5, 1), Color("#1a1410"))
	# chains, a barrel and rope
	for k in 10:
		draw_rect(Rect2(14 + (k % 2), 110 + k * 3, 2, 2), Color("#5a5a5a"))
	draw_rect(Rect2(232, 112, 12, 16), Color("#4a3420"))
	draw_rect(Rect2(232, 115, 12, 1), Color("#1a1410"))
	draw_rect(Rect2(232, 124, 12, 1), Color("#1a1410"))
	# floating spirit orbs
	for i in 6:
		var p := Vector2(fmod(i * 47.0 + t * 6.0, W + 20.0) - 10.0, 60 + sin(t * 1.2 + i * 1.7) * 30.0 + i * 6.0)
		var a := 0.5 + 0.5 * sin(t * 3.0 + i)
		draw_circle(p, 4.0, Color(0.5, 1.0, 0.7, 0.10 * a))
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 2, 2), Color(0.7, 1.0, 0.8, 0.7 * a))
	# creeping fog
	for i in 10:
		var fx := fmod(i * 37.0 + t * (6.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 104.0 + float((i * 19) % 70)), 34.0, 4.0, Color(0.5, 0.9, 0.7, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.9, 0.6, 0.06))


# ---- volcano island: a smoking peak over a tropical lagoon, tiki torches on the sand

func _bg_volcanoisland() -> void:
	_sky(["#4a80c0", "#5888c4", "#6890c4", "#7a98c2", "#8ea0bc", "#a4a8b4", "#bab0aa", "#d0b8a0"])
	# the volcano rising from the sea
	_poly([Vector2(40, 84), Vector2(110, 26), Vector2(140, 26), Vector2(218, 84)], Color("#5a5048"))
	_poly([Vector2(140, 26), Vector2(218, 84), Vector2(150, 84), Vector2(128, 26)], Color("#4a4038"))
	_poly([Vector2(60, 84), Vector2(84, 60), Vector2(176, 60), Vector2(200, 84)], Color("#3a7a3a"))
	_poly([Vector2(84, 60), Vector2(96, 54), Vector2(156, 54), Vector2(176, 60)], Color("#4a8a40"))
	for k in 10:
		var tx := 74.0 + k * 12.0
		draw_circle(Vector2(tx, 62.0 + float((k * 7) % 6)), 5.0, Color("#2e6a30"))
	_ellipse(Vector2(125, 26), 15.0, 2.5, Color("#ff7020"))
	_ellipse(Vector2(125, 26), 9.0, 1.2, Color("#ffd040"))
	# smoke plume drifting off
	for i in 10:
		var ph := fmod(t * 0.15 + i / 10.0, 1.0)
		var sp := Vector2(125 + ph * 70.0 + sin(t * 0.5 + i) * 4.0, 24.0 - ph * 30.0)
		draw_circle(sp, 4.0 + ph * 12.0, Color(0.35, 0.32, 0.32, 0.6 * (1.0 - ph)))
	# a lava stream running down into the sea, hissing steam
	var lv := PackedVector2Array([Vector2(132, 28), Vector2(140, 40), Vector2(136, 50), Vector2(150, 66), Vector2(160, 84)])
	draw_polyline(lv, Color("#d84010"), 3.0)
	draw_polyline(lv, Color("#ffb030"), 1.0)
	for i in 6:
		var ph := fmod(t * 0.6 + i / 6.0, 1.0)
		draw_circle(Vector2(160 + sin(i * 2.0) * 4.0 + ph * 6.0, 84 - ph * 20.0), 2.0 + ph * 5.0, Color(1, 1, 1, 0.5 * (1.0 - ph)))
	# the lagoon
	_ocean(84, sin(t * 0.8) * 0.5)
	draw_rect(Rect2(-8, 96, W + 16, 4), Color("#4ac0c0"))
	for i in 10:
		var wx := fmod(i * 31.0 + t * 6.0, W + 10.0) - 5.0
		draw_rect(Rect2(roundf(wx), 97 + (i % 2) * 2, 4, 1), Color(1, 1, 1, 0.6))
	# the beach
	_floor([["#f0d8a0", 6], ["#ecd49c", 8], ["#e8d098", 10], ["#e4cc94", 12], ["#e0c890", 14], ["#dcc48c", 30]])
	for k in 3:
		var wv := roundf(sin(t * 1.1 + k) * 1.5)
		draw_rect(Rect2(-8, 100 + k * 2 + wv, W + 16, 1), Color(1, 1, 1, 0.55 - k * 0.15))
	# tiki torches and statue
	for tx in [40.0, 216.0]:
		draw_rect(Rect2(tx - 1, 104, 3, 26), Color("#7a5030"))
		draw_rect(Rect2(tx - 3, 104, 7, 4), Color("#5a3a20"))
		var fl := sin(t * 20.0 + tx) * 0.7
		draw_circle(Vector2(tx + 0.5, 100), 10.0 + fl, Color(1, 0.6, 0.2, 0.15))
		draw_circle(Vector2(tx + 0.5, 101 - fl), 3.0 + fl * 0.4, Color("#f06020"))
		draw_circle(Vector2(tx + 0.5, 102), 1.5, Color("#ffe080"))
	draw_rect(Rect2(14, 104, 14, 26), Color("#6a5a4a"))
	draw_rect(Rect2(14, 104, 14, 3), Color("#4a3a2a"))
	draw_rect(Rect2(16, 110, 4, 3), Color("#2a2018"))
	draw_rect(Rect2(22, 110, 4, 3), Color("#2a2018"))
	draw_rect(Rect2(17, 116, 8, 2), Color("#2a2018"))
	draw_rect(Rect2(19, 120, 4, 6), Color("#5a4a3a"))
	# palms
	_palm(4, 132, 1)
	_palm(246, 128, -1)
	# shells, a coconut and footprints in the sand
	for i in 10:
		var sx := float((i * 67) % W)
		var sy := 112.0 + float((i * 29) % 60)
		draw_rect(Rect2(sx, sy, 2, 1), Color("#f8e8e0") if i % 2 == 0 else Color("#e0a090"))
	draw_circle(Vector2(196, 126), 3.0, Color("#6a4a2a"))
	for k in 6:
		draw_rect(Rect2(100 + k * 9, 170 - (k % 2) * 3, 2, 1), Color("#c8b078"))
	# parrots flitting
	for i in 2:
		var bx := fmod(t * (22.0 + i * 8.0) + i * 120.0, W + 30.0) - 15.0
		var by := 44.0 + i * 14.0 + sin(t * 2.0 + i) * 4.0
		var wf := 2.0 if sin(t * 12.0 + i) > 0.0 else -1.0
		var pc := Color("#e03030") if i == 0 else Color("#30b050")
		draw_rect(Rect2(roundf(bx), roundf(by), 4, 2), pc)
		draw_rect(Rect2(roundf(bx) + 4, roundf(by), 1, 1), Color("#f0c030"))
		draw_line(Vector2(roundf(bx) + 1, roundf(by)), Vector2(roundf(bx) - 1, roundf(by) - wf), Color("#3060d0"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.6, 0.3, 0.08))


# ---- sky castle: a fortress on a floating rock, its bridge above the clouds

func _bg_skycastle() -> void:
	_sky(["#3a70d0", "#4a7cd4", "#5a88d8", "#6c96dc", "#80a4e0", "#94b2e4", "#a8c0e8", "#bcceec"])
	# cloud sea far below
	for i in 18:
		var cx := fmod(i * 19.0 + t * (4.0 + (i % 3) * 1.5), W + 40.0) - 20.0
		draw_circle(Vector2(cx, 96.0 + float((i * 5) % 6)), 10.0 + float(i % 3) * 3.0, Color("#ffffff") if i % 2 == 0 else Color("#e4ecf8"))
	# the floating rock, with waterfalls pouring off into the clouds
	var bob := roundf(sin(t * 0.6) * 1.5)
	_poly([Vector2(40, 66 + bob), Vector2(216, 66 + bob), Vector2(188, 84 + bob), Vector2(128, 100 + bob), Vector2(70, 84 + bob)], Color("#6a5a50"))
	_poly([Vector2(70, 84 + bob), Vector2(128, 100 + bob), Vector2(110, 88 + bob)], Color("#5a4a42"))
	draw_rect(Rect2(40, 64 + bob, 176, 3), Color("#5aa050"))
	for wx in [56.0, 196.0]:
		draw_rect(Rect2(wx, 68 + bob, 3, 30), Color(0.8, 0.9, 1.0, 0.7))
		for k in 4:
			var wy := 68.0 + bob + fmod(t * 30.0 + k * 8.0, 30.0)
			draw_rect(Rect2(wx, roundf(wy), 3, 2), Color.WHITE)
	# the castle
	var st := Color("#d8d4e0")
	var sh := Color("#b0aac0")
	var rf := Color("#3a5aa0")
	draw_rect(Rect2(70, 34 + bob, 116, 32), st)
	for x in range(70, 186, 6):
		draw_rect(Rect2(x, 31 + bob, 3, 3), st)
	for tw in [[66.0, 20.0, 12.0], [100.0, 12.0, 12.0], [128.0, 2.0, 16.0], [156.0, 12.0, 12.0], [190.0, 20.0, 12.0]]:
		var tx: float = tw[0]
		var top: float = tw[1] + bob + 18.0
		var hw: float = tw[2] * 0.5
		draw_rect(Rect2(tx - hw, top, hw * 2.0, 66 + bob - top), st)
		draw_rect(Rect2(tx + hw - 3, top, 3, 66 + bob - top), sh)
		_poly([Vector2(tx - hw - 2, top), Vector2(tx, top - hw * 2.4), Vector2(tx + hw + 2, top)], rf)
		draw_rect(Rect2(tx - 1, top + 5, 2, 4), Color("#ffe8a0"))
		var fy := top - hw * 2.4
		draw_rect(Rect2(tx, fy - 6, 1, 6), Color("#5a5a6a"))
		var fw := roundf(sin(t * 5.0 + tx) * 1.0)
		_poly([Vector2(tx + 1, fy - 6), Vector2(tx + 8, fy - 5 + fw), Vector2(tx + 1, fy - 3)], Color("#e04040"))
	draw_rect(Rect2(122, 50 + bob, 12, 16), Color("#3a3040"))
	draw_circle(Vector2(128, 50 + bob), 6.0, Color("#3a3040"))
	# banners streaming in the wind from the walls
	for bx in [84.0, 172.0]:
		for k in 14:
			var ox := roundf(sin(t * 3.0 + bx + k * 0.35) * k * 0.12)
			draw_rect(Rect2(bx - 3 + ox, 38 + bob + k, 6, 1), Color("#3a5aa0"))
		draw_rect(Rect2(bx - 1 + roundf(sin(t * 3.0 + bx + 1.7) * 0.6), 43 + bob, 2, 3), Color("#f0d050"))
	# the courtyard bridge the fighters stand on
	_floor([["#a8a4b4", 6], ["#a4a0b0", 8], ["#a09cac", 10], ["#9c98a8", 12], ["#9894a4", 14], ["#9490a0", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#7a768a"))
		var tw2 := 18.0 + r * 8.0
		var x := fmod(r * tw2 * 0.5, tw2) - tw2
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color("#7a768a"))
			x += tw2
	# balustrade along the back edge
	draw_rect(Rect2(-8, 96, W + 16, 2), Color("#c8c4d4"))
	for x in range(-6, W + 8, 8):
		draw_rect(Rect2(x, 98, 3, 6), Color("#bcb8c8"))
	draw_rect(Rect2(-8, 104, W + 16, 2), Color("#c8c4d4"))
	# wind streaks and birds
	for i in 10:
		var wx := fmod(i * 53.0 + t * 90.0, W + 40.0) - 20.0
		draw_rect(Rect2(roundf(wx), 20.0 + float((i * 31) % 150), 8, 1), Color(1, 1, 1, 0.35))
	_gulls(Color("#f8f8ff"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.7, 0.8, 1.0, 0.10))


# ---- circus: under the big top, a trapeze act swinging over the ring

func _bg_circus() -> void:
	# striped tent canvas
	for x in range(-8, W + 8, 16):
		draw_rect(Rect2(x, -8, 8, 108), Color("#c02a2a"))
		draw_rect(Rect2(x + 8, -8, 8, 108), Color("#f0e4d0"))
	# the canvas sloping down from the peak, shaded at the edges
	for k in 12:
		draw_rect(Rect2(-8 + k * 2, -8, 2, 108), Color(0, 0, 0, 0.3 - k * 0.025))
		draw_rect(Rect2(W + 6 - k * 2, -8, 2, 108), Color(0, 0, 0, 0.3 - k * 0.025))
	draw_rect(Rect2(-8, 20, W + 16, 3), Color("#e0b030"))
	# scalloped valance with gold trim
	for x in range(-8, W + 8, 12):
		draw_circle(Vector2(x + 6, 23), 6.0, Color("#2a50a0"))
		draw_circle(Vector2(x + 6, 23), 2.0, Color("#f0d050"))
	draw_rect(Rect2(-8, 17, W + 16, 6), Color("#2a50a0"))
	# center pole
	draw_rect(Rect2(126, 23, 4, 40), Color("#a08050"))
	# bunting
	for k in 22:
		var x := -4.0 + k * 12.0
		var sag := sin(PI * float(k) / 21.0) * 8.0
		var fc: Color = [Color("#f0d040"), Color("#40a0e0"), Color("#e04040"), Color("#50c060")][k % 4]
		_poly([Vector2(x, 28 + sag), Vector2(x + 6, 28 + sag), Vector2(x + 3, 33 + sag)], fc)
	# the trapeze act
	var ang := sin(t * 1.6) * 0.7
	var piv := Vector2(84, 24)
	var bar := piv + Vector2(sin(ang), cos(ang)) * 30.0
	draw_line(piv + Vector2(-4, 0), bar + Vector2(-4, 0), Color("#c0b090"), 1.0)
	draw_line(piv + Vector2(4, 0), bar + Vector2(4, 0), Color("#c0b090"), 1.0)
	draw_rect(Rect2(roundf(bar.x) - 5, roundf(bar.y), 10, 1), Color("#d0d0d0"))
	var body := bar + Vector2(sin(ang), cos(ang)) * 9.0
	draw_line(bar, body, Color("#e0a0c0"), 3.0)
	draw_circle(bar + Vector2(sin(ang), cos(ang)) * 3.0, 2.0, Color("#e0b090"))
	draw_line(body, body + Vector2(sin(ang * 1.5), cos(ang * 1.5)) * 6.0, Color("#e0a0c0"), 2.0)
	var ang2 := sin(t * 1.6 + PI) * 0.7
	var piv2 := Vector2(172, 24)
	var bar2 := piv2 + Vector2(sin(ang2), cos(ang2)) * 30.0
	draw_line(piv2 + Vector2(-4, 0), bar2 + Vector2(-4, 0), Color("#c0b090"), 1.0)
	draw_line(piv2 + Vector2(4, 0), bar2 + Vector2(4, 0), Color("#c0b090"), 1.0)
	draw_rect(Rect2(roundf(bar2.x) - 5, roundf(bar2.y), 10, 1), Color("#d0d0d0"))
	# safety net
	for x in range(40, 216, 4):
		draw_rect(Rect2(x, 64 + roundf(sin(x * 0.05) * 1.0), 1, 1), Color(1, 1, 1, 0.3))
	# the stands, with the crowd
	draw_rect(Rect2(-8, 66, W + 16, 34), Color("#3a2a30"))
	var skins := [Color("#e0b090"), Color("#b07850"), Color("#f0c8a0"), Color("#8a5a3a")]
	var shirts := [Color("#d04040"), Color("#4060c0"), Color("#e0c040"), Color("#40a050"), Color("#a050a0")]
	for row in 3:
		var ry := 70.0 + row * 10.0
		draw_rect(Rect2(-8, ry + 8, W + 16, 2), Color("#5a3a40"))
		for i in 44:
			var cx := float(i * 6 + (row % 2) * 3) - 6.0
			var bob := roundf(absf(sin(t * 5.0 + i * 1.7)) * 1.5) if (i + row) % 4 == 0 else 0.0
			draw_rect(Rect2(cx - 2, ry + 3 - bob, 5, 5), shirts[(i * 3 + row) % 5])
			draw_rect(Rect2(cx - 1, ry - bob, 3, 3), skins[(i + row * 2) % 4])
	# the sawdust floor and ring
	_floor([["#c8a068", 6], ["#c49c64", 8], ["#c09860", 10], ["#bc945c", 12], ["#b89058", 14], ["#b48c54", 30]])
	_ellipse(Vector2(128, 142), 126.0, 34.0, Color("#c02a2a"))
	_ellipse(Vector2(128, 140), 122.0, 31.0, Color("#f0e0b0"))
	_ellipse(Vector2(128, 140), 118.0, 29.0, Color("#d8b078"))
	for k in 20:
		var a := TAU * k / 20.0
		draw_rect(Rect2(roundf(128 + cos(a) * 124.0), roundf(141 + sin(a) * 32.5), 2, 2), Color("#f0d050"))
	# a striped pedestal and a big ball
	draw_rect(Rect2(118, 104, 20, 10), Color("#2a50a0"))
	for k in 3:
		draw_rect(Rect2(120 + k * 7, 104, 3, 10), Color("#f0d050"))
	_ellipse(Vector2(128, 104), 10.0, 2.5, Color("#e04040"))
	var bx := 40.0 + sin(t * 0.8) * 10.0
	draw_circle(Vector2(bx, 116), 7.0, Color("#3070d0"))
	draw_arc(Vector2(bx, 116), 7.0, t * 2.0, t * 2.0 + PI, 10, Color("#f0d050"), 3.0)
	draw_circle(Vector2(bx - 2, 113), 1.5, Color(1, 1, 1, 0.7))
	# spotlights roaming the ring
	for s in 2:
		var aim := Vector2(128 + sin(t * 0.9 + s * 2.5) * 80.0, 140 + cos(t * 0.7 + s) * 14.0)
		var src := Vector2(20.0 if s == 0 else 236.0, 24)
		_poly([src, aim + Vector2(-20, 0), aim + Vector2(20, 0)], Color(1, 1, 0.85, 0.06))
		_ellipse(aim, 22.0, 6.0, Color(1, 1, 0.85, 0.10))
	# popcorn and confetti
	_falling(18, [Color("#f0d040"), Color("#e04040"), Color("#40a0e0"), Color("#ffffff")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.8, 0.5, 0.06))


# ---- underworld wastes: a scorched plain of bones, flame geysers and wandering souls

func _bg_underworldwastes() -> void:
	_sky(["#0e0404", "#180606", "#220808", "#2e0a08", "#3c0e0a", "#4c120a", "#5e180c", "#72200e"])
	# a churning vortex in the sky
	for k in 5:
		var r := 30.0 - k * 5.0
		draw_arc(Vector2(170, 30), r, t * (0.4 + k * 0.15), t * (0.4 + k * 0.15) + 4.0, 24, Color(1, 0.3 + k * 0.08, 0.1, 0.15 + k * 0.05), 2.0)
	draw_circle(Vector2(170, 30), 4.0, Color("#ffb040"))
	# jagged black spires on the horizon
	for i in 14:
		var x := -8.0 + i * 20.0
		var h := 20.0 + float((i * 23) % 30)
		_poly([Vector2(x - 8, 100), Vector2(x + float((i * 7) % 6) - 3, 100 - h), Vector2(x + 8, 100)], Color("#1a0a0a"))
	# a distant river of fire
	draw_rect(Rect2(-8, 92, W + 16, 3), Color("#c03810"))
	for i in 12:
		var lx := fmod(i * 29.0 + t * 12.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(lx), 93, 4, 1), Color("#ffd050"))
	# a colossal ribcage half-buried in the ash
	var bone := Color("#c8b8a0")
	for k in 6:
		var rx := 40.0 + k * 12.0
		var rh := 44.0 - absf(k - 2.5) * 6.0
		draw_arc(Vector2(rx + 8, 100), rh * 0.5, PI, PI * 1.55, 10, bone, 3.0)
	draw_line(Vector2(36, 98), Vector2(118, 90), bone, 3.0)
	draw_circle(Vector2(124, 92), 8.0, bone)
	draw_rect(Rect2(120, 90, 3, 3), Color("#1a0a0a"))
	draw_rect(Rect2(126, 90, 3, 3), Color("#1a0a0a"))
	draw_rect(Rect2(118, 96, 14, 3), bone)
	# chained pillars burning with hellfire
	for px in [200.0, 232.0]:
		draw_rect(Rect2(px - 4, 60, 8, 40), Color("#2a1414"))
		draw_rect(Rect2(px - 6, 58, 12, 3), Color("#3a1c1c"))
		var fl := sin(t * 19.0 + px) * 0.8
		draw_circle(Vector2(px, 52), 14.0 + fl, Color(1, 0.4, 0.1, 0.12))
		draw_circle(Vector2(px, 54 - fl), 4.0 + fl * 0.5, Color("#e04010"))
		draw_circle(Vector2(px, 55), 2.0, Color("#ffb040"))
	for k in 16:
		var c := Vector2(200, 72).lerp(Vector2(232, 72), k / 15.0)
		c.y += sin(PI * k / 15.0) * 8.0
		draw_rect(Rect2(roundf(c.x), roundf(c.y), 2, 2), Color("#5a4a4a"))
	# the cracked, ash-covered plain
	_floor([["#2a1814", 6], ["#281612", 8], ["#261410", 10], ["#24120e", 12], ["#22100c", 14], ["#200e0a", 30]])
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	for ck in [[Vector2(-8, 120), Vector2(20, 124), Vector2(44, 118), Vector2(70, 126)],
			[Vector2(180, 116), Vector2(206, 122), Vector2(230, 116), Vector2(264, 124)],
			[Vector2(90, 168), Vector2(116, 162), Vector2(140, 170), Vector2(170, 164)],
			[Vector2(110, 110), Vector2(124, 114), Vector2(140, 108)]]:
		draw_polyline(PackedVector2Array(ck), Color(1, 0.4, 0.1, 0.4 + 0.4 * pulse), 1.0)
	# skulls and bones scattered
	for s in [[30.0, 140.0], [220.0, 146.0], [150.0, 120.0], [70.0, 174.0]]:
		var sx: float = s[0]
		var sy: float = s[1]
		draw_circle(Vector2(sx, sy), 3.0, bone)
		draw_rect(Rect2(sx - 2, sy - 1, 1, 1), Color("#1a0a0a"))
		draw_rect(Rect2(sx + 1, sy - 1, 1, 1), Color("#1a0a0a"))
		draw_rect(Rect2(sx - 2, sy + 2, 4, 1), bone)
		draw_line(Vector2(sx + 6, sy + 2), Vector2(sx + 14, sy), bone, 1.0)
	# flame geysers erupting in turn
	for g in 3:
		var gx: float = [20.0, 128.0, 240.0][g]
		var gy: float = [112.0, 108.0, 114.0][g]
		_ellipse(Vector2(gx, gy), 6.0, 1.5, Color("#ff6020"))
		var ph := fmod(t * 0.5 + g * 0.33, 1.0)
		if ph < 0.35:
			var hgt := sin(ph / 0.35 * PI) * 40.0
			for k in 10:
				var fy := gy - hgt * k / 10.0
				var w := 4.0 - k * 0.3 + sin(t * 30.0 + k) * 0.8
				var fc := Color("#ffe060").lerp(Color("#c02010"), float(k) / 10.0)
				draw_rect(Rect2(roundf(gx - w * 0.5), roundf(fy) - 4, roundi(maxf(1.0, w)), 4), fc)
			draw_circle(Vector2(gx, gy - hgt * 0.5), 14.0, Color(1, 0.5, 0.1, 0.12))
	# lost souls drifting upward
	for i in 6:
		var ph := fmod(t * 0.12 + i / 6.0, 1.0)
		var sx := float((i * 47) % W) + sin(t * 1.4 + i) * 6.0
		var sy := 170.0 - ph * 160.0
		var a := sin(ph * PI) * 0.4
		draw_circle(Vector2(sx, sy), 3.0, Color(0.7, 0.9, 1.0, a))
		_poly([Vector2(sx - 3, sy), Vector2(sx + 3, sy), Vector2(sx + sin(t * 4.0 + i) * 2.0, sy + 10)], Color(0.7, 0.9, 1.0, a * 0.7))
		draw_rect(Rect2(roundf(sx) - 2, roundf(sy) - 1, 1, 1), Color(0.1, 0.1, 0.2, a * 2.0))
		draw_rect(Rect2(roundf(sx) + 1, roundf(sy) - 1, 1, 1), Color(0.1, 0.1, 0.2, a * 2.0))
	# ash storm
	for i in 30:
		var ax := fmod(i * 53.0 + t * (40.0 + (i % 4) * 10.0), W + 20.0) - 10.0
		var ay := fmod(i * 31.0 + t * 8.0, 175.0)
		draw_rect(Rect2(roundf(ax), roundf(ay), 2, 1), Color(0.5, 0.4, 0.4, 0.6))
	for i in 12:
		var ey := 175.0 - fmod(i * 37.0 + t * (16.0 + (i % 3) * 6.0), 180.0)
		var ex := float((i * 61) % W) + roundf(sin(t * 2.0 + i) * 4.0)
		draw_rect(Rect2(ex, roundf(ey), 1, 1), Color(1, 0.6, 0.2, 0.85))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.8, 0.3, 0.1, 0.10))


# ---- haunted castle: a gothic keep on a crag, lightning, gargoyles, ghosts

func _bg_hauntedcastle() -> void:
	var flash := fmod(t, 6.0)
	var lit := flash < 0.1 or (flash > 0.2 and flash < 0.28)
	_sky(["#0a0818", "#100c22", "#16102c", "#1c1434", "#22183c", "#2a1c42", "#322048", "#3a244c"])
	_stars(20, 40.0)
	if lit:
		draw_rect(Rect2(-8, -8, W + 16, 110), Color(0.8, 0.75, 1.0, 0.3))
		draw_polyline(PackedVector2Array([Vector2(210, 0), Vector2(204, 14), Vector2(214, 22), Vector2(206, 40)]), Color.WHITE, 1.0)
	draw_circle(Vector2(36, 34), 14.0, Color(1, 0.95, 0.85, 0.12))
	draw_circle(Vector2(36, 34), 9.0, Color("#f0e8d0"))
	# storm clouds crossing the moon
	for i in 5:
		var cx := fmod(i * 61.0 + t * (5.0 + i), W + 60.0) - 30.0
		_ellipse(Vector2(cx, 30.0 + (i % 2) * 10.0), 26.0, 5.0, Color(0.15, 0.12, 0.22, 0.85))
	# the crag and the castle silhouette
	var dark := Color("#120e1a")
	_poly([Vector2(40, 100), Vector2(70, 70), Vector2(186, 70), Vector2(216, 100)], Color("#1a1422"))
	draw_rect(Rect2(76, 44, 104, 28), dark)
	for x in range(76, 180, 6):
		draw_rect(Rect2(x, 41, 3, 3), dark)
	for tw in [[80.0, 24.0, 12.0], [112.0, 14.0, 10.0], [128.0, 4.0, 14.0], [146.0, 16.0, 10.0], [176.0, 26.0, 12.0]]:
		var tx: float = tw[0]
		var top: float = tw[1] + 18.0
		var hw: float = tw[2] * 0.5
		draw_rect(Rect2(tx - hw, top, hw * 2.0, 72 - top), dark)
		_poly([Vector2(tx - hw - 1, top), Vector2(tx, top - hw * 3.2), Vector2(tx + hw + 1, top)], dark)
		var wa := 0.6 + 0.4 * sin(t * 3.0 + tx)
		if fmod(t * 0.4 + tx * 0.1, 3.0) > 0.5:
			draw_rect(Rect2(tx - 1, top + 6, 2, 4), Color(0.6, 1.0, 0.7, wa))
	for k in 6:
		var wx := 86.0 + k * 16.0
		var on := sin(t * 0.8 + k * 2.3) > -0.2
		draw_rect(Rect2(wx, 54, 3, 5), Color(1, 0.75, 0.3) if on else Color("#1e1828"))
	# ghosts drifting out of the windows
	for i in 3:
		var ph := fmod(t * 0.15 + i / 3.0, 1.0)
		var gx := 100.0 + i * 30.0 + sin(t * 1.3 + i) * 12.0 + (ph - 0.5) * 40.0
		var gy := 56.0 - ph * 40.0
		var ga := sin(ph * PI) * 0.6
		draw_circle(Vector2(gx, gy), 4.0, Color(0.85, 0.95, 1.0, ga))
		_poly([Vector2(gx - 4, gy), Vector2(gx + 4, gy), Vector2(gx + 3, gy + 8), Vector2(gx, gy + 6), Vector2(gx - 3, gy + 8)], Color(0.85, 0.95, 1.0, ga * 0.8))
		draw_rect(Rect2(roundf(gx) - 2, roundf(gy) - 1, 1, 2), Color(0.1, 0.1, 0.2, ga))
		draw_rect(Rect2(roundf(gx) + 1, roundf(gy) - 1, 1, 2), Color(0.1, 0.1, 0.2, ga))
	# bats
	for i in 4:
		var bx := fmod(t * (18.0 + i * 4.0) + i * 70.0, W + 40.0) - 20.0
		var by := 20.0 + i * 8.0 + sin(t * 3.0 + i) * 4.0
		var wf := 2.0 if sin(t * 14.0 + i * 2.0) > 0.0 else -1.0
		draw_rect(Rect2(roundf(bx), roundf(by), 2, 2), Color("#050408"))
		draw_line(Vector2(roundf(bx) - 4, roundf(by) - wf), Vector2(roundf(bx), roundf(by) + 1), Color("#050408"), 1.0)
		draw_line(Vector2(roundf(bx) + 2, roundf(by) + 1), Vector2(roundf(bx) + 6, roundf(by) - wf), Color("#050408"), 1.0)
	# the courtyard wall with an iron gate
	draw_rect(Rect2(-8, 80, W + 16, 20), Color("#2a2434"))
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, 77, 6, 3), Color("#2a2434"))
		draw_rect(Rect2(x, 86 + (x / 10 % 2) * 6, 10, 1), Color("#1e1a28"))
	draw_rect(Rect2(112, 80, 32, 20), Color("#0a0810"))
	for k in 7:
		draw_rect(Rect2(114 + k * 5, 78, 1, 22), Color("#4a4458"))
		_poly([Vector2(113 + k * 5, 78), Vector2(114.5 + k * 5, 75), Vector2(116 + k * 5, 78)], Color("#4a4458"))
	draw_rect(Rect2(112, 88, 32, 1), Color("#4a4458"))
	# gargoyles on pillars, eyes aglow
	for gx in [16.0, 240.0]:
		draw_rect(Rect2(gx - 6, 72, 12, 30), Color("#3a3446"))
		draw_rect(Rect2(gx - 8, 70, 16, 3), Color("#4a4458"))
		var dir := 1.0 if gx < 128.0 else -1.0
		_poly([Vector2(gx - 5, 70), Vector2(gx + 5, 70), Vector2(gx + 4, 60), Vector2(gx - 4, 60)], Color("#4a4458"))
		_poly([Vector2(gx - 3 * dir, 60), Vector2(gx + 7 * dir, 58), Vector2(gx + 5 * dir, 64)], Color("#4a4458"))
		_poly([Vector2(gx - 4, 62), Vector2(gx - 12 * dir, 52), Vector2(gx - 6 * dir, 64)], Color("#3a3446"))
		_poly([Vector2(gx - 2, 58), Vector2(gx - 1, 54), Vector2(gx, 58)], Color("#4a4458"))
		var ea := 0.6 + 0.4 * sin(t * 2.0 + gx)
		draw_rect(Rect2(gx + 3 * dir, 59, 1, 1), Color(1, 0.2, 0.2, ea))
	# cracked flagstones
	_floor([["#3a3444", 6], ["#363040", 8], ["#322c3c", 10], ["#2e2838", 12], ["#2a2434", 14], ["#262030", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#1e1a28"))
		var tw2 := 16.0 + r * 8.0
		var x := fmod(r * tw2 * 0.5, tw2) - tw2
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color("#1e1a28"))
			x += tw2
	for ck in [[Vector2(30, 120), Vector2(40, 126), Vector2(36, 134)], [Vector2(200, 140), Vector2(214, 146), Vector2(208, 156)]]:
		draw_polyline(PackedVector2Array(ck), Color("#141018"), 1.0)
	# dead vines creeping over the stones
	for v in [[4.0, 104.0], [248.0, 104.0]]:
		var vx: float = v[0]
		var vy: float = v[1]
		for k in 16:
			draw_rect(Rect2(vx + roundf(sin(k * 0.7) * 3.0), vy + k * 2, 1, 2), Color("#2a3a2a"))
	# candelabra by the gate
	for cx in [96.0, 160.0]:
		draw_rect(Rect2(cx, 104, 1, 14), Color("#6a5a3a"))
		draw_rect(Rect2(cx - 4, 104, 9, 1), Color("#6a5a3a"))
		for k in 3:
			var fx: float = cx - 4.0 + k * 4.0
			var fl := sin(t * 20.0 + fx) * 0.6
			draw_rect(Rect2(fx, 100, 1, 4), Color("#e8e0d0"))
			draw_circle(Vector2(fx + 0.5, 99 - fl), 1.5, Color("#ffb040"))
		draw_circle(Vector2(cx, 100), 10.0, Color(1, 0.7, 0.3, 0.08))
	# low mist
	for i in 8:
		var fx := fmod(i * 41.0 + t * (5.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 110.0 + float((i * 19) % 60)), 30.0, 4.0, Color(0.7, 0.7, 0.9, 0.08))
	if lit:
		draw_rect(Rect2(-8, 100, W + 16, 80), Color(0.8, 0.75, 1.0, 0.1))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.6, 0.9, 0.06))


# ---- snowy village: cottages with lit windows, chimney smoke, falling snow

func _cottage(x: float, w: float, h: float, wall: Color, i: int) -> void:
	var base := 100.0
	draw_rect(Rect2(x, base - h, w, h), wall)
	draw_rect(Rect2(x + w - 3, base - h, 3, h), wall.darkened(0.2))
	_poly([Vector2(x - 4, base - h), Vector2(x + w * 0.5, base - h - w * 0.45), Vector2(x + w + 4, base - h)], Color("#5a3a30"))
	_poly([Vector2(x - 4, base - h), Vector2(x + w * 0.5, base - h - w * 0.45), Vector2(x + w + 4, base - h), Vector2(x + w + 4, base - h + 2), Vector2(x - 4, base - h + 2)], Color("#f4f8ff"))
	_poly([Vector2(x + w * 0.5, base - h - w * 0.45), Vector2(x + w + 4, base - h), Vector2(x + w * 0.5 + 2, base - h)], Color("#d8e0f0"))
	var cxm := x + w * 0.75
	draw_rect(Rect2(cxm, base - h - w * 0.35, 4, w * 0.2), Color("#6a4a40"))
	draw_rect(Rect2(cxm - 1, base - h - w * 0.35, 6, 2), Color("#f4f8ff"))
	for k in 6:
		var ph := fmod(t * 0.3 + k / 6.0 + i * 0.13, 1.0)
		draw_circle(Vector2(cxm + 2 + ph * 10.0 + sin(t + k) * 2.0, base - h - w * 0.35 - 2 - ph * 24.0), 1.5 + ph * 3.0, Color(0.85, 0.85, 0.9, 0.5 * (1.0 - ph)))
	var fl := 0.85 + 0.15 * sin(t * 3.0 + i)
	draw_rect(Rect2(x + 3, base - h + 5, 5, 5), Color(1, 0.75 * fl, 0.35))
	draw_rect(Rect2(x + 5, base - h + 5, 1, 5), Color("#5a3a30"))
	draw_circle(Vector2(x + 5.5, base - h + 7.5), 7.0, Color(1, 0.7, 0.3, 0.08))
	draw_rect(Rect2(x + w * 0.5, base - 10, 5, 10), Color("#5a3424"))
	draw_rect(Rect2(x + w * 0.5 + 3, base - 6, 1, 1), Color("#e0c060"))


func _bg_snowvillage() -> void:
	_sky(["#1a2448", "#222c54", "#2c3460", "#383e6a", "#464874", "#56527c", "#685c82", "#7c6886"])
	_stars(30, 40.0)
	draw_circle(Vector2(220, 22), 8.0, Color("#f0f0e8"))
	# far snowy hills with pines
	for x in range(-8, W + 8, 2):
		var hy := 70.0 + sin(x * 0.03 + 1.0) * 6.0
		draw_rect(Rect2(x, hy, 2, 100 - hy), Color("#a8b4d0"))
	for i in 14:
		var px := float(i * 19 + (i % 3) * 4)
		_pine(px, 74.0 + sin(px * 0.03 + 1.0) * 6.0, 16.0, Color("#2a3a4a"), Color("#d8e0f0"))
	# the village street of cottages
	_cottage(-4, 30, 22, Color("#c8a080"), 0)
	_cottage(36, 26, 18, Color("#a8b0c0"), 1)
	_cottage(96, 34, 26, Color("#d8c0a0"), 2)
	_cottage(170, 28, 20, Color("#b89070"), 3)
	_cottage(214, 34, 24, Color("#c0a8b0"), 4)
	# a little chapel steeple
	draw_rect(Rect2(146, 46, 14, 54), Color("#d0c8c0"))
	_poly([Vector2(144, 46), Vector2(153, 26), Vector2(162, 46)], Color("#5a3a30"))
	_poly([Vector2(144, 46), Vector2(153, 26), Vector2(150, 46)], Color("#f4f8ff"))
	draw_rect(Rect2(152, 18, 2, 8), Color("#e0c060"))
	draw_rect(Rect2(150, 20, 6, 2), Color("#e0c060"))
	draw_rect(Rect2(150, 54, 6, 8), Color(1, 0.8, 0.4))
	draw_circle(Vector2(153, 54), 3.0, Color(1, 0.8, 0.4))
	# string lights across the street
	for k in 26:
		var x := -4.0 + k * 10.0
		var sag := sin(PI * float(k) / 25.0) * 8.0
		var on := sin(t * 3.0 + k * 1.1) > -0.5
		var lc: Color = [Color("#ff5050"), Color("#50ff70"), Color("#ffd050"), Color("#50a0ff")][k % 4]
		draw_rect(Rect2(x, 40 + sag, 1, 1), Color("#202020"))
		if on:
			draw_rect(Rect2(x, 41 + sag, 2, 2), lc)
	# the snowy square
	_floor([["#e8ecf8", 6], ["#e4e8f6", 8], ["#e0e6f4", 10], ["#dce2f2", 12], ["#d8def0", 14], ["#d4daee", 30]])
	for k in 14:
		draw_rect(Rect2(60 + k * 10 + (k % 2) * 2, 170 - k * 5, 2, 1), Color("#b8c0d8"))
	# lamp posts glowing
	for lx in [20.0, 236.0]:
		draw_rect(Rect2(lx, 102, 2, 28), Color("#2a2a34"))
		draw_rect(Rect2(lx - 2, 96, 6, 6), Color("#ffe090"))
		draw_rect(Rect2(lx - 3, 95, 8, 1), Color("#2a2a34"))
		draw_rect(Rect2(lx - 3, 94, 8, 1), Color("#f4f8ff"))
		draw_circle(Vector2(lx + 1, 99), 16.0, Color(1, 0.85, 0.5, 0.12))
		_ellipse(Vector2(lx + 1, 130), 16.0, 3.0, Color(1, 0.85, 0.5, 0.12))
	# a snowman with a scarf, and a sled
	draw_circle(Vector2(48, 128), 8.0, Color("#f8faff"))
	draw_circle(Vector2(48, 116), 6.0, Color("#f8faff"))
	draw_circle(Vector2(48, 107), 4.5, Color("#f8faff"))
	draw_rect(Rect2(46, 105, 1, 1), Color("#202020"))
	draw_rect(Rect2(49, 105, 1, 1), Color("#202020"))
	draw_rect(Rect2(48, 107, 4, 1), Color("#f08020"))
	draw_rect(Rect2(43, 110, 10, 2), Color("#d03030"))
	draw_rect(Rect2(51 + roundf(sin(t * 2.0)), 111, 2, 5), Color("#d03030"))
	draw_rect(Rect2(44, 101, 8, 2), Color("#202020"))
	draw_rect(Rect2(46, 97, 4, 4), Color("#202020"))
	draw_rect(Rect2(196, 128, 20, 2), Color("#8a4a2a"))
	draw_rect(Rect2(196, 131, 22, 1), Color("#6a6a70"))
	draw_rect(Rect2(217, 129, 1, 2), Color("#6a6a70"))
	# falling snow
	for i in 40:
		var sy := fmod(i * 29.0 + t * (12.0 + (i % 4) * 4.0), 180.0)
		var sx := fmod(i * 53.0 + sin(t * 1.2 + i) * 6.0, W + 8.0) - 4.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 1 + i % 2, 1 + i % 2), Color(1, 1, 1, 0.85))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.65, 0.9, 0.10))


# ---- swamp temple: a moss-choked stepped temple rising from black water

func _bg_swamptemple() -> void:
	_sky(["#1a2a1c", "#203222", "#263a28", "#2c422c", "#344a32", "#3c5236", "#445a3a", "#4e623e"])
	draw_circle(Vector2(128, 40), 36.0, Color(0.8, 1.0, 0.6, 0.06))
	# the stepped temple
	var stone := Color("#5a6a58")
	var moss := Color("#4a7a3a")
	for k in 5:
		var w := 140.0 - k * 24.0
		var y := 94.0 - k * 12.0
		draw_rect(Rect2(128 - w * 0.5, y - 12, w, 12), stone.darkened(k * 0.03))
		draw_rect(Rect2(128 - w * 0.5, y - 12, w, 2), moss)
		draw_rect(Rect2(128 + w * 0.5 - 4, y - 12, 4, 12), stone.darkened(0.25))
		for j in int(w / 12.0):
			draw_rect(Rect2(128 - w * 0.5 + j * 12, y - 10, 1, 10), stone.darkened(0.2))
	draw_rect(Rect2(116, 22, 24, 16), Color("#4a5a48"))
	_poly([Vector2(112, 22), Vector2(128, 12), Vector2(144, 22)], Color("#4a5a48"))
	draw_rect(Rect2(122, 28, 12, 10), Color("#0e140e"))
	# glowing glyphs on the stairs
	var gp := 0.5 + 0.5 * sin(t * 1.6)
	for k in 5:
		var y := 88.0 - k * 12.0
		draw_rect(Rect2(124, y, 8, 4), Color(0.3, 1.0, 0.6, 0.25 + 0.5 * gp * (1.0 if fmod(t * 1.5, 5.0) > k else 0.3)))
	draw_circle(Vector2(128, 33), 6.0, Color(0.3, 1.0, 0.6, 0.15 + 0.15 * gp))
	# serpent heads guarding the base
	for sx in [62.0, 194.0]:
		var dir := 1.0 if sx < 128.0 else -1.0
		draw_rect(Rect2(sx - 6, 78, 12, 18), stone.darkened(0.1))
		draw_rect(Rect2(sx - 7, 77, 14, 7), stone)
		_poly([Vector2(sx + 7 * dir, 77), Vector2(sx + 14 * dir, 82), Vector2(sx + 7 * dir, 84)], stone)
		draw_rect(Rect2(sx + 7 * dir - (0.0 if dir > 0.0 else 6.0), 83, 6, 1), Color("#0e140e"))
		draw_rect(Rect2(sx + dir * 3, 80, 2, 2), Color(0.3, 1.0, 0.6, 0.5 + 0.5 * gp))
	# cypress trees with hanging moss
	for tx in [10.0, 246.0]:
		_poly([Vector2(tx - 8, 104), Vector2(tx - 3, 30), Vector2(tx + 3, 30), Vector2(tx + 8, 104)], Color("#2a2a1e"))
		for k in 6:
			_ellipse(Vector2(tx + float((k * 13) % 24) - 12.0, 20.0 + k * 6.0), 14.0, 5.0, Color("#2a4a2a"))
		for k in 6:
			var mx: float = tx - 14.0 + k * 6.0
			var ln := 10 + (k * 7) % 14
			for j in ln:
				draw_rect(Rect2(mx + roundf(sin(t * 1.2 + k + j * 0.15) * j * 0.08), 30 + k * 2 + j, 1, 1), Color(0.55, 0.65, 0.45, 0.8))
	# black water with a stone causeway
	draw_rect(Rect2(-8, 94, W + 16, 86), Color("#1a2a22"))
	for i in 16:
		var wx := fmod(i * 37.0 + t * 3.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(wx), 98.0 + float((i * 23) % 80), 6, 1), Color(0.5, 0.7, 0.5, 0.25))
	_poly([Vector2(100, 96), Vector2(156, 96), Vector2(264, 140), Vector2(264, 170), Vector2(-8, 170), Vector2(-8, 140)], Color("#4a5444"))
	draw_rect(Rect2(-8, 168, W + 16, 12), Color("#1a2a22"))
	for k in 8:
		var y := 100.0 + k * 9.0
		var hw := 30.0 + (y - 96.0) * 2.0
		draw_rect(Rect2(128 - hw, y, hw * 2.0, 1), Color("#3a4234"))
	draw_rect(Rect2(-8, 168, W + 16, 2), Color("#3a4a3a"))
	for i in 10:
		var mx := float((i * 47) % W)
		var my := 104.0 + float((i * 31) % 60)
		if absf(mx - 128.0) < 20.0 + (my - 96.0) * 2.0:
			draw_rect(Rect2(mx, my, 4, 1), moss)
	# lily pads and a lurking croc
	for l in [[20.0, 110.0], [234.0, 112.0], [40.0, 176.0], [200.0, 176.0], [120.0, 175.0]]:
		var lx: float = l[0]
		var ly: float = l[1]
		_ellipse(Vector2(lx, ly), 5.0, 1.5, Color("#3a7a3a"))
		draw_rect(Rect2(lx, ly - 1, 2, 1), Color("#1a2a22"))
	var cx := 214.0 + sin(t * 0.3) * 10.0
	var blink := 0.0 if fmod(t, 4.0) < 0.15 else 1.0
	_ellipse(Vector2(cx, 120), 10.0, 1.5, Color("#2a3a22"))
	draw_rect(Rect2(cx - 7, 118, 3, 2), Color("#2a3a22"))
	draw_rect(Rect2(cx - 3, 118, 3, 2), Color("#2a3a22"))
	draw_rect(Rect2(cx - 6, 118, 1, blink), Color("#d0d040"))
	draw_rect(Rect2(cx - 2, 118, 1, blink), Color("#d0d040"))
	# fireflies and fog
	for i in 14:
		var p := Vector2(fmod(i * 37.0 + sin(t * 0.5 + i) * 20.0, W), 60.0 + float((i * 29) % 90) + sin(t * 0.8 + i) * 6.0)
		var a := maxf(0.0, sin(t * 2.0 + i * 1.7))
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(0.9, 1.0, 0.4, a))
		draw_circle(p, 3.0, Color(0.9, 1.0, 0.4, 0.1 * a))
	for i in 8:
		var fx := fmod(i * 41.0 + t * (4.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 96.0 + float((i * 19) % 70)), 34.0, 4.0, Color(0.7, 0.85, 0.7, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.7, 0.4, 0.06))


# ---- cliff overlook: a grassy clifftop above a vast valley at golden hour

func _bg_clifftop() -> void:
	_sky(["#4a78c0", "#5a84c4", "#6e90c6", "#86a0c4", "#a0b0c0", "#bcbcb8", "#d8c8a8", "#f0d498"])
	draw_circle(Vector2(196, 74), 24.0, Color(1, 0.9, 0.6, 0.18))
	draw_circle(Vector2(196, 74), 10.0, Color("#fff0c0"))
	_clouds(Color("#fff4e0"), Color("#e8d4c0"))
	# far mountain ranges in haze
	_poly([Vector2(-8, 80), Vector2(30, 56), Vector2(70, 70), Vector2(110, 48), Vector2(150, 66), Vector2(190, 52), Vector2(230, 64), Vector2(264, 54), Vector2(264, 80)], Color("#9aa4c0"))
	draw_rect(Rect2(-8, 80, W + 16, 20), Color("#9aa4c0"))
	# the valley floor: patchwork fields and a winding river
	draw_rect(Rect2(-8, 80, W + 16, 22), Color("#7a9a6a"))
	var fields := [Color("#8aaa6a"), Color("#c0b060"), Color("#6a8a5a"), Color("#a0b070"), Color("#b09a5a")]
	for i in 24:
		var fx := -8.0 + (i % 8) * 34.0 + (i / 8) * 9.0
		var fy := 82.0 + (i / 8) * 6.0
		draw_rect(Rect2(fx, fy, 30 - (i / 8) * 2, 5), fields[(i * 3) % 5])
	var riv := PackedVector2Array()
	for k in 14:
		riv.append(Vector2(-8 + k * 21.0, 84.0 + sin(k * 0.9) * 4.0 + k * 0.8))
	draw_polyline(riv, Color("#8ac0e0"), 2.0)
	for k in 4:
		var gx := fmod(t * 6.0 + k * 70.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(gx), 85.0 + sin(gx / 21.0 * 0.9) * 4.0 + gx / 21.0 * 0.8, 2, 1), Color(1, 1, 1, 0.8))
	# a tiny village and castle far below
	for k in 5:
		draw_rect(Rect2(150 + k * 5, 90 - (k % 2) * 2, 3, 3), Color("#e0d0c0"))
		draw_rect(Rect2(150 + k * 5, 89 - (k % 2) * 2, 3, 1), Color("#a04030"))
	draw_rect(Rect2(60, 84, 8, 6), Color("#c0c0c8"))
	draw_rect(Rect2(62, 80, 2, 4), Color("#c0c0c8"))
	# low clouds drifting through the valley
	for i in 5:
		var cx := fmod(i * 59.0 + t * 5.0, W + 60.0) - 30.0
		_ellipse(Vector2(cx, 94.0 + (i % 2) * 3.0), 22.0, 3.0, Color(1, 1, 1, 0.5))
	# an eagle soaring
	var ea := t * 0.35
	var ep := Vector2(100 + cos(ea) * 60.0, 50 + sin(ea) * 10.0)
	var wf := roundf(sin(t * 2.0))
	draw_line(ep + Vector2(-7, -1 - wf), ep, Color("#3a2a20"), 1.0)
	draw_line(ep, ep + Vector2(7, -1 - wf), Color("#3a2a20"), 1.0)
	draw_rect(Rect2(roundf(ep.x) - 1, roundf(ep.y), 3, 1), Color("#3a2a20"))
	draw_rect(Rect2(roundf(ep.x) + (2 if cos(ea + PI * 0.5) > 0.0 else -2), roundf(ep.y), 1, 1), Color("#f0f0f0"))
	# the clifftop: edge of rock, then grass
	_floor([["#6a9a44", 6], ["#669642", 8], ["#629240", 10], ["#5e8e3e", 12], ["#5a8a3c", 14], ["#56863a", 30]])
	for x in range(-8, W + 8, 2):
		var ey := 100.0 + roundf(sin(x * 0.11) * 1.5 + sin(x * 0.37) * 1.0)
		draw_rect(Rect2(x, ey - 1, 2, 2), Color("#7aa84e"))
	draw_rect(Rect2(-8, 99, W + 16, 1), Color("#8a7a68"))
	# a lone wind-bent tree with a swing
	var tb := Vector2(226, 128)
	_poly([Vector2(tb.x - 4, tb.y), Vector2(tb.x - 8, tb.y - 40), Vector2(tb.x - 4, tb.y - 40), Vector2(tb.x + 3, tb.y)], Color("#5a3a24"))
	draw_line(Vector2(tb.x - 6, tb.y - 36), Vector2(tb.x - 30, tb.y - 52), Color("#5a3a24"), 3.0)
	for k in 12:
		var a := float(k) * 2.4
		var c := Vector2(tb.x - 16 + cos(a) * 18.0, tb.y - 58 + sin(a) * 8.0)
		draw_circle(c + Vector2(roundf(sin(t * 1.5 + k) * 1.0), 0), 7.0, Color("#3a7a34") if k % 2 == 0 else Color("#4a8a3a"))
	var sw := sin(t * 1.4) * 0.25
	var sp := Vector2(tb.x - 24, tb.y - 48)
	var seat := sp + Vector2(sin(sw), cos(sw)) * 30.0
	draw_line(sp + Vector2(-3, 0), seat + Vector2(-3, 0), Color("#b0a080"), 1.0)
	draw_line(sp + Vector2(3, 0), seat + Vector2(3, 0), Color("#b0a080"), 1.0)
	draw_rect(Rect2(roundf(seat.x) - 4, roundf(seat.y), 9, 2), Color("#7a5a30"))
	# a stone bench, fence posts and wildflowers
	draw_rect(Rect2(20, 112, 22, 3), Color("#a8a098"))
	draw_rect(Rect2(22, 115, 3, 6), Color("#8a8278"))
	draw_rect(Rect2(37, 115, 3, 6), Color("#8a8278"))
	for k in 5:
		draw_rect(Rect2(-4 + k * 16, 102, 2, 8), Color("#7a5a3a"))
	draw_rect(Rect2(-6, 104, 70, 1), Color("#8a6a48"))
	for i in 24:
		var gx := float((i * 61) % W)
		var gy := 106.0 + float((i * 37) % 70)
		var lean := roundf(sin(t * 2.0 + gx * 0.05) * 1.0)
		var fc: Color = [Color("#f8f0f0"), Color("#f0d040"), Color("#d070d0"), Color("#60a0f0")][i % 4]
		draw_rect(Rect2(gx, gy, 1, 3), Color("#4a7a30"))
		draw_rect(Rect2(gx + lean, gy - 1, 2, 2), fc)
	# grass rippling in the wind
	for i in 20:
		var gx := fmod(i * 47.0 + t * 25.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(gx), 108.0 + float((i * 29) % 66), 6, 1), Color(0.75, 0.9, 0.5, 0.35))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.8, 0.5, 0.08))


# ---- crystal undercity: crystalline towers glowing in an underworld cavern

func _bg_crystalcity() -> void:
	_sky(["#06040e", "#0a0616", "#0e081e", "#120a26", "#160c2e", "#1a0e36", "#1e103c", "#221242"])
	# the cavern roof, with hanging crystals
	for i in 18:
		var sx := -8.0 + i * 15.5
		var sl := 10.0 + float((i * 17) % 16)
		_poly([Vector2(sx, -2), Vector2(sx + 14, -2), Vector2(sx + 7, sl + 18)], Color("#0a0814"))
		if i % 3 == 1:
			var cc := Color("#a060f0") if i % 2 == 0 else Color("#40d0f0")
			_poly([Vector2(sx + 5, 22), Vector2(sx + 9, 22), Vector2(sx + 7, 30)], cc)
	# a soul river glowing far below the city
	draw_rect(Rect2(-8, 94, W + 16, 6), Color("#1a2a5a"))
	for i in 12:
		var lx := fmod(i * 29.0 + t * 14.0, W + 16.0) - 8.0
		draw_rect(Rect2(roundf(lx), 95 + (i % 3) * 2, 4, 1), Color(0.5, 0.9, 1.0, 0.7))
	# the crystalline towers
	var pulse := 0.5 + 0.5 * sin(t * 1.5)
	var tws := [[24.0, 44.0, 10.0, Color("#7040c0")], [56.0, 22.0, 14.0, Color("#3080d0")], [92.0, 40.0, 9.0, Color("#9050e0")],
		[128.0, 8.0, 18.0, Color("#40b0e0")], [164.0, 36.0, 10.0, Color("#a050d0")], [198.0, 18.0, 14.0, Color("#3070c0")], [234.0, 42.0, 11.0, Color("#8040d0")]]
	for i in tws.size():
		var tw: Array = tws[i]
		var tx: float = tw[0]
		var top: float = tw[1] + 12.0
		var hw: float = tw[2] * 0.5
		var tc: Color = tw[3]
		draw_circle(Vector2(tx, top + 20), hw * 3.0, Color(tc.r, tc.g, tc.b, 0.10 + 0.05 * pulse))
		_poly([Vector2(tx - hw, 100), Vector2(tx - hw, top + hw * 2.0), Vector2(tx, top), Vector2(tx, 100)], tc)
		_poly([Vector2(tx, 100), Vector2(tx, top), Vector2(tx + hw, top + hw * 2.0), Vector2(tx + hw, 100)], tc.darkened(0.35))
		draw_rect(Rect2(tx - hw + 1, top + hw * 2.0, 1, 100 - top - hw * 2.0), Color(1, 1, 1, 0.35))
		# light pulsing up the spire
		var ly := 100.0 - fmod(t * 25.0 + i * 13.0, 100.0 - top)
		draw_rect(Rect2(tx - 1, roundf(ly), 2, 4), Color(1, 1, 1, 0.7))
		# side crystal shards
		_poly([Vector2(tx - hw, 80), Vector2(tx - hw - 6, 66), Vector2(tx - hw, 72)], tc.lightened(0.2))
		_poly([Vector2(tx + hw, 74), Vector2(tx + hw + 5, 62), Vector2(tx + hw, 68)], tc.darkened(0.2))
		for k in 3:
			if sin(t * 1.2 + i * 2.0 + k * 1.7) > -0.3:
				draw_rect(Rect2(tx - 2, top + 20 + k * 16, 1, 3), Color(1, 0.9, 1.0, 0.8))
	# bridges of light between the towers
	for b in [[56.0, 128.0, 50.0], [128.0, 198.0, 46.0], [24.0, 56.0, 70.0], [198.0, 234.0, 68.0]]:
		var x0: float = b[0]
		var x1: float = b[1]
		var by: float = b[2]
		for k in int((x1 - x0) / 2.0):
			var bx := x0 + k * 2.0
			var sag := sin(PI * (bx - x0) / (x1 - x0)) * 4.0
			draw_rect(Rect2(bx, by + sag, 2, 1), Color(0.6, 0.9, 1.0, 0.45 + 0.2 * sin(t * 4.0 - k * 0.4)))
	# floating shards orbiting
	for i in 6:
		var a := t * (0.3 + i * 0.05) + i * TAU / 6.0
		var p := Vector2(128 + cos(a) * (90.0 + i * 4.0), 50 + sin(a) * 10.0 + i * 4.0)
		var sc := Color("#c080ff") if i % 2 == 0 else Color("#60e0ff")
		_poly([p + Vector2(0, -4), p + Vector2(2, 0), p + Vector2(0, 4), p + Vector2(-2, 0)], sc)
	# polished obsidian plaza with crystal inlay and reflections
	_floor([["#1a1430", 6], ["#18122c", 8], ["#161028", 10], ["#140e24", 12], ["#120c20", 14], ["#100a1c", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#8060e0"))
	for i in tws.size():
		var tw: Array = tws[i]
		var tx: float = tw[0]
		var tc: Color = tw[3]
		for k in 8:
			var wob := roundf(sin(t * 2.0 + k + i) * 1.0)
			draw_rect(Rect2(tx - 3 + wob, 102 + k * 4, 6 - k * 0.5, 2), Color(tc.r, tc.g, tc.b, 0.3 - k * 0.035))
	for r in [[128.0, 138.0, 70.0, 14.0], [128.0, 138.0, 40.0, 8.0]]:
		var cx: float = r[0]
		var cy: float = r[1]
		var rx: float = r[2]
		var ry: float = r[3]
		for k in 40:
			var a := TAU * k / 40.0
			draw_rect(Rect2(roundf(cx + cos(a) * rx), roundf(cy + sin(a) * ry), 2, 1), Color(0.6, 0.4, 1.0, 0.35 + 0.3 * pulse))
	# crystal clusters at the plaza edges
	for c in [[10.0, 122.0, Color("#a060f0")], [18.0, 126.0, Color("#40d0f0")], [240.0, 124.0, Color("#40d0f0")], [248.0, 128.0, Color("#a060f0")], [6.0, 170.0, Color("#40d0f0")], [252.0, 172.0, Color("#a060f0")]]:
		var cx: float = c[0]
		var cb: float = c[1]
		var cc: Color = c[2]
		draw_circle(Vector2(cx, cb - 6), 8.0, Color(cc.r, cc.g, cc.b, 0.12))
		_crystal(cx, cb, 14.0, cc)
		_crystal(cx + 4, cb, 9.0, cc.lightened(0.2))
	# drifting soul motes
	for i in 16:
		var my := 175.0 - fmod(i * 37.0 + t * (6.0 + (i % 4) * 2.0), 175.0)
		var mx := float((i * 53) % W) + roundf(sin(t + i) * 4.0)
		draw_rect(Rect2(mx, roundf(my), 1, 1), Color(0.7, 0.8, 1.0, 0.7))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.4, 1.0, 0.08))


# ---- gnome town: mushroom houses with round doors, garden gnomes about their day

func _bg_gnometown() -> void:
	_sky(["#5aa0e0", "#68a8e2", "#78b2e4", "#88bce6", "#9ac6e8", "#acd0ea", "#bedaec", "#d0e4ee"])
	_clouds(Color("#ffffff"), Color("#dce8f4"))
	# rolling hills
	for x in range(-8, W + 8, 2):
		var hy := 74.0 + sin(x * 0.028 + 0.3) * 7.0
		draw_rect(Rect2(x, hy, 2, 100 - hy), Color("#88c868"))
	# a windmill turning on the hill
	var wm := Vector2(206, 50)
	_poly([Vector2(wm.x - 7, 76), Vector2(wm.x - 4, wm.y), Vector2(wm.x + 4, wm.y), Vector2(wm.x + 7, 76)], Color("#e8dcc0"))
	_poly([Vector2(wm.x - 6, wm.y), Vector2(wm.x, wm.y - 8), Vector2(wm.x + 6, wm.y)], Color("#c04030"))
	for k in 4:
		var a := t * 1.2 + k * PI * 0.5
		var tip := wm + Vector2(cos(a), sin(a)) * 18.0
		draw_line(wm, tip, Color("#6a4a30"), 1.0)
		var n := Vector2(-sin(a), cos(a)) * 3.0
		_poly([wm + (tip - wm) * 0.3, tip, tip + n, wm + (tip - wm) * 0.3 + n], Color("#f0ead8"))
	draw_circle(wm, 2.0, Color("#6a4a30"))
	# mushroom houses
	var houses := [[30.0, 100.0, 28.0, 26.0, Color("#d03a30")], [90.0, 98.0, 22.0, 20.0, Color("#e0a030")], [150.0, 100.0, 26.0, 28.0, Color("#6080d0")], [236.0, 102.0, 30.0, 24.0, Color("#d03a30")]]
	for hi in houses.size():
		var h: Array = houses[hi]
		var hx: float = h[0]
		var hb: float = h[1]
		var hw: float = h[2]
		var hh: float = h[3]
		var hc: Color = h[4]
		draw_rect(Rect2(hx - hw * 0.4, hb - hh, hw * 0.8, hh), Color("#f0e8d4"))
		draw_rect(Rect2(hx + hw * 0.25, hb - hh, hw * 0.15, hh), Color("#d8ccb4"))
		draw_rect(Rect2(hx - 3, hb - 10, 7, 10), Color("#7a4a28"))
		draw_circle(Vector2(hx + 0.5, hb - 10), 3.5, Color("#7a4a28"))
		draw_rect(Rect2(hx + 2, hb - 6, 1, 1), Color("#f0d050"))
		draw_circle(Vector2(hx - hw * 0.25, hb - hh * 0.6), 2.5, Color("#6a4a30"))
		draw_circle(Vector2(hx - hw * 0.25, hb - hh * 0.6), 1.8, Color(1, 0.85, 0.5))
		_ellipse(Vector2(hx, hb - hh), hw * 0.75, hw * 0.4, hc)
		draw_rect(Rect2(hx - hw * 0.75, hb - hh, hw * 1.5, 2), hc.darkened(0.25))
		for k in 5:
			var px := hx - hw * 0.5 + float((k * 37 + hi * 11) % 10) / 10.0 * hw
			var py := hb - hh - 2.0 - float((k * 23) % 5) / 5.0 * hw * 0.25
			_ellipse(Vector2(px, py), 2.0, 1.2, Color("#f8f4e8"))
		var cx := hx + hw * 0.35
		draw_rect(Rect2(cx, hb - hh - hw * 0.3 - 4, 3, 6), Color("#8a6a50"))
		for k in 4:
			var ph := fmod(t * 0.35 + k / 4.0 + hi * 0.2, 1.0)
			draw_circle(Vector2(cx + 1.5 + ph * 6.0, hb - hh - hw * 0.3 - 6 - ph * 16.0), 1.0 + ph * 2.5, Color(0.9, 0.9, 0.95, 0.5 * (1.0 - ph)))
	# picket fences
	for x in range(48, 74, 4):
		draw_rect(Rect2(x, 94, 2, 6), Color("#f8f8f0"))
		draw_rect(Rect2(x, 93, 1, 1), Color("#f8f8f0"))
	draw_rect(Rect2(48, 96, 26, 1), Color("#e0e0d8"))
	for x in range(176, 216, 4):
		draw_rect(Rect2(x, 94, 2, 6), Color("#f8f8f0"))
	draw_rect(Rect2(176, 96, 40, 1), Color("#e0e0d8"))
	# the green and its cobbled lane
	_floor([["#7ac060", 6], ["#74ba5c", 8], ["#6eb458", 10], ["#68ae54", 12], ["#62a850", 14], ["#5ca24c", 30]])
	_poly([Vector2(84, 100), Vector2(104, 100), Vector2(150, 180), Vector2(70, 180)], Color("#c8b898"))
	for k in 14:
		var y := 102.0 + k * 6.0
		var x0 := 84.0 - (y - 100.0) * 0.18
		var x1 := 104.0 + (y - 100.0) * 0.58
		var x := x0 + float(k % 2) * 3.0
		while x < x1 - 3.0:
			draw_rect(Rect2(roundf(x), y, 4, 1), Color("#a89878"))
			x += 7.0
	# toadstool lamps and giant flowers
	for lx in [60.0, 200.0]:
		draw_rect(Rect2(lx - 1, 104, 2, 14), Color("#f0e8d4"))
		_ellipse(Vector2(lx, 104), 6.0, 3.0, Color("#d03a30"))
		var g := 0.6 + 0.4 * sin(t * 2.0 + lx)
		draw_circle(Vector2(lx, 106), 8.0, Color(1, 0.9, 0.5, 0.12 * g))
		draw_rect(Rect2(lx - 2, 105, 4, 2), Color(1, 0.95, 0.6, g))
	for f in [[14.0, 130.0, Color("#f070a0")], [244.0, 134.0, Color("#f0d040")], [30.0, 170.0, Color("#a070f0")], [226.0, 172.0, Color("#70c0f0")]]:
		var fx: float = f[0]
		var fb: float = f[1]
		var fc: Color = f[2]
		var sw := roundf(sin(t * 1.3 + fx) * 1.0)
		draw_rect(Rect2(fx, fb - 18, 1, 18), Color("#3a8a3a"))
		for k in 5:
			var a := TAU * k / 5.0
			draw_circle(Vector2(fx + sw, fb - 18) + Vector2(cos(a), sin(a)) * 3.0, 2.5, fc)
		draw_circle(Vector2(fx + sw, fb - 18), 1.5, Color("#ffe060"))
	# gnomes going about their business
	for i in 4:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var gx := fmod(t * (6.0 + i * 1.5) * dir + i * 70.0, W + 20.0)
		if gx < 0.0:
			gx += W + 20.0
		gx -= 10.0
		var gy := 104.0 + i * 3.0
		var step := 1.0 if fmod(t * 4.0 + i, 2.0) > 1.0 else 0.0
		var hat: Color = [Color("#d03030"), Color("#3060c0"), Color("#d03030"), Color("#30a050")][i]
		var coat: Color = [Color("#3060c0"), Color("#d08030"), Color("#30a050"), Color("#a040a0")][i]
		var px := roundf(gx)
		draw_rect(Rect2(px - 2, gy - 6, 5, 4), coat)
		draw_rect(Rect2(px - 1, gy - 8, 3, 2), Color("#f0c0a0"))
		draw_rect(Rect2(px - 1, gy - 6, 3, 2), Color("#f8f8f8"))
		_poly([Vector2(px - 2, gy - 8), Vector2(px + 0.5 - dir, gy - 14), Vector2(px + 3, gy - 8)], hat)
		draw_rect(Rect2(px - 1 + step, gy - 2, 1, 2), Color("#5a3a20"))
		draw_rect(Rect2(px + 1 - step, gy - 2, 1, 2), Color("#5a3a20"))
	# butterflies and drifting dandelion seeds
	for i in 3:
		var bp := Vector2(fmod(t * 12.0 + i * 90.0, W + 20.0) - 10.0, 60.0 + i * 18.0 + sin(t * 2.0 + i) * 6.0)
		var wf := 2.0 if sin(t * 16.0 + i) > 0.0 else 1.0
		var bc: Color = [Color("#f0a030"), Color("#f8f8f8"), Color("#f070b0")][i]
		draw_rect(Rect2(roundf(bp.x) - wf, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x) + 1, roundf(bp.y) - 1, wf, 2), bc)
	for i in 10:
		var sy := fmod(i * 41.0 + t * 5.0, 175.0)
		var sx := fmod(i * 59.0 + t * 9.0 + sin(t + i) * 5.0, W + 10.0) - 5.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 1, 1), Color(1, 1, 1, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.8, 0.4, 0.08))


# ---- dragon's lair: a great red dragon asleep on its hoard in a vast cavern

func _bg_dragonlair() -> void:
	_sky(["#0c0604", "#140806", "#1c0c08", "#24100a", "#2c140c", "#34180e", "#3c1c10", "#442012"])
	# cavern walls and a glow of fire from below
	_poly([Vector2(-8, 100), Vector2(-8, -8), Vector2(40, -8), Vector2(30, 30), Vector2(20, 70), Vector2(30, 100)], Color("#1a0e0a"))
	_poly([Vector2(264, 100), Vector2(264, -8), Vector2(216, -8), Vector2(226, 36), Vector2(238, 70), Vector2(228, 100)], Color("#1a0e0a"))
	draw_circle(Vector2(128, 90), 80.0, Color(1, 0.6, 0.2, 0.06))
	# the hoard: a mountain of gold
	_poly([Vector2(20, 100), Vector2(70, 70), Vector2(128, 62), Vector2(190, 72), Vector2(240, 100)], Color("#b08020"))
	_poly([Vector2(50, 100), Vector2(90, 76), Vector2(128, 70), Vector2(170, 78), Vector2(210, 100)], Color("#d0a030"))
	for i in 40:
		var gx := 30.0 + float((i * 37) % 200)
		var gy := 76.0 + float((i * 13) % 24)
		draw_rect(Rect2(gx, gy, 2, 1), Color("#f0d060") if i % 3 != 0 else Color("#8a6018"))
	# the sleeping dragon, coiled and breathing
	var br := sin(t * 0.8)
	var red := Color("#8a2018")
	var red2 := Color("#6a1610")
	_ellipse(Vector2(140, 58 - br), 50.0, 14.0 + br, red)
	_ellipse(Vector2(140, 62 - br), 42.0, 8.0, red2)
	for k in 9:
		var sx := 100.0 + k * 10.0
		_poly([Vector2(sx - 3, 46 - br), Vector2(sx, 38 - br - (k % 2) * 2), Vector2(sx + 3, 46 - br)], Color("#c04020"))
	# folded wing
	var wt := Vector2(156, 22 - br * 1.5)
	var wpts := [Vector2(120, 50 - br), Vector2(134, 44 - br), Vector2(146, 46 - br), Vector2(160, 40 - br), Vector2(172, 42 - br), Vector2(186, 32 - br)]
	for k in wpts.size() - 1:
		var a: Vector2 = wpts[k]
		var b: Vector2 = wpts[k + 1]
		var mid := (a + b) * 0.5 + Vector2(0, -4)
		_poly([wt, a, mid], Color("#5a1410"))
		_poly([wt, mid, b], Color("#5a1410"))
		draw_line(wt, a, Color("#3a0c08"), 1.0)
	draw_line(wt, wpts[wpts.size() - 1], Color("#3a0c08"), 2.0)
	draw_line(Vector2(130, 46 - br), wt, Color("#3a0c08"), 2.0)
	_poly([wt + Vector2(-1, 0), wt + Vector2(3, -5), wt + Vector2(2, 1)], Color("#d8c8a0"))
	for k in 6:
		draw_line(Vector2(108 + k * 10, 64 - br), Vector2(112 + k * 10, 66 - br), Color("#c05030"), 1.0)
	# tail curling round the hoard
	var tail := PackedVector2Array([Vector2(186, 62), Vector2(210, 70), Vector2(222, 82), Vector2(206, 90), Vector2(186, 88)])
	draw_polyline(tail, red, 6.0)
	_poly([Vector2(186, 84), Vector2(176, 88), Vector2(186, 92)], Color("#c04020"))
	# neck and head resting on the gold
	draw_polyline(PackedVector2Array([Vector2(100, 58 - br), Vector2(82, 66), Vector2(70, 72)]), red, 8.0)
	_poly([Vector2(56, 70), Vector2(76, 64), Vector2(84, 72), Vector2(60, 78)], red)
	_poly([Vector2(46, 74), Vector2(58, 70), Vector2(60, 78), Vector2(48, 78)], red2)
	_poly([Vector2(74, 64), Vector2(86, 56), Vector2(80, 66)], Color("#d8c8a0"))
	_poly([Vector2(68, 66), Vector2(76, 58), Vector2(74, 67)], Color("#d8c8a0"))
	# the eye: closed most of the time, opening now and then
	var ey := fmod(t, 8.0)
	if ey > 5.0 and ey < 6.5:
		draw_rect(Rect2(66, 69, 4, 2), Color("#ffd040"))
		draw_rect(Rect2(67, 69, 1, 2), Color("#200808"))
		draw_circle(Vector2(68, 70), 6.0, Color(1, 0.8, 0.2, 0.15))
	else:
		draw_rect(Rect2(65, 70, 5, 1), Color("#3a0c08"))
	# smoke curling from the nostrils
	for i in 6:
		var ph := fmod(t * 0.3 + i / 6.0, 1.0)
		draw_circle(Vector2(46 - ph * 10.0 + sin(t + i) * 2.0, 74 - ph * 24.0), 1.5 + ph * 4.0, Color(0.4, 0.35, 0.35, 0.5 * (1.0 - ph)))
	# swords and a shield in the gold
	for sw in [[34.0, 92.0, -0.3], [214.0, 88.0, 0.4], [176.0, 76.0, 0.1]]:
		var sx: float = sw[0]
		var sy: float = sw[1]
		var a: float = sw[2]
		var d := Vector2(sin(a), -cos(a))
		draw_line(Vector2(sx, sy), Vector2(sx, sy) + d * 14.0, Color("#c0c8d0"), 2.0)
		draw_line(Vector2(sx, sy) + d * 10.0 + Vector2(-3, 0), Vector2(sx, sy) + d * 10.0 + Vector2(3, 0), Color("#8a6a30"), 1.0)
	draw_circle(Vector2(98, 84), 6.0, Color("#3a5aa0"))
	draw_circle(Vector2(98, 84), 2.0, Color("#e0c040"))
	# the rocky floor, strewn with coins and bones
	_floor([["#3a2a1e", 6], ["#36261c", 8], ["#32221a", 10], ["#2e1e18", 12], ["#2a1c16", 14], ["#261814", 30]])
	_poly([Vector2(30, 100), Vector2(226, 100), Vector2(196, 108), Vector2(60, 108)], Color("#b08020"))
	for i in 24:
		var cx := float((i * 53) % W)
		var cy := 106.0 + float((i * 29) % 70)
		draw_rect(Rect2(cx, cy, 2, 1), Color("#e0b030"))
	for b in [[24.0, 136.0], [230.0, 150.0], [120.0, 172.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		draw_line(Vector2(bx - 6, by), Vector2(bx + 6, by - 2), Color("#d8d0b8"), 2.0)
		draw_circle(Vector2(bx - 6, by), 1.5, Color("#d8d0b8"))
		draw_circle(Vector2(bx + 6, by - 2), 1.5, Color("#d8d0b8"))
	# gold glinting
	for i in 10:
		if sin(t * 3.0 + i * 2.3) > 0.7:
			var gx := 40.0 + float((i * 41) % 180)
			var gy := 76.0 + float((i * 7) % 28)
			draw_rect(Rect2(gx, gy, 1, 1), Color.WHITE)
			draw_rect(Rect2(gx - 1, gy, 3, 1), Color(1, 1, 1, 0.5))
			draw_rect(Rect2(gx, gy - 1, 1, 3), Color(1, 1, 1, 0.5))
	# braziers at the edges
	for bx in [12.0, 244.0]:
		draw_rect(Rect2(bx - 3, 110, 6, 22), Color("#2a2018"))
		draw_rect(Rect2(bx - 7, 106, 14, 4), Color("#4a3a2a"))
		var fl := sin(t * 21.0 + bx) * 0.8
		draw_circle(Vector2(bx, 100), 18.0 + fl, Color(1, 0.5, 0.1, 0.12))
		draw_circle(Vector2(bx, 102 - fl), 5.0 + fl * 0.5, Color("#e04010"))
		draw_circle(Vector2(bx, 103), 2.5, Color("#ffc040"))
	# embers
	for i in 12:
		var ey2 := 175.0 - fmod(i * 37.0 + t * (14.0 + (i % 3) * 5.0), 180.0)
		var ex := float((i * 53) % W) + roundf(sin(t * 2.0 + i) * 3.0)
		draw_rect(Rect2(ex, roundf(ey2), 1, 1), Color(1, 0.6, 0.2, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.6, 0.2, 0.06))


# ---- ancient library: a colossal stone archive of scrolls, a guardian statue

func _bg_ancientlibrary() -> void:
	_sky(["#0e0c10", "#141016", "#1a141c", "#201820", "#261c24", "#2c2028", "#32242c", "#382830"])
	var stone := Color("#5a4e44")
	var stone2 := Color("#4a3e36")
	# tall walls of scroll niches, receding upward into the dark
	for side in 2:
		var x0 := -8.0 if side == 0 else 168.0
		draw_rect(Rect2(x0, -8, 96, 108), stone2)
		for r in 8:
			for c in 6:
				var nx := x0 + 4.0 + c * 15.0
				var ny := 4.0 + r * 12.0
				draw_rect(Rect2(nx, ny, 12, 9), Color("#1e1814"))
				for k in 3:
					var sc: Color = [Color("#d8c8a0"), Color("#c8b088"), Color("#e0d4b4")][(r + c + k) % 3]
					draw_circle(Vector2(nx + 2.5 + k * 3.5, ny + 6.5), 1.6, sc)
					draw_rect(Rect2(nx + 2 + k * 3.5, ny + 6, 1, 1), Color("#8a7050"))
				draw_rect(Rect2(nx - 1, ny + 9, 14, 1), stone)
		draw_rect(Rect2(x0 + (90.0 if side == 0 else 0.0), -8, 6, 108), stone)
	# a high window throwing a shaft of light
	draw_rect(Rect2(112, 6, 32, 30), Color("#a8b8c8"))
	draw_circle(Vector2(128, 6), 16.0, Color("#a8b8c8"))
	draw_rect(Rect2(127, -8, 2, 44), stone)
	draw_rect(Rect2(112, 20, 32, 2), stone)
	_poly([Vector2(112, 36), Vector2(144, 36), Vector2(176, 150), Vector2(96, 150)], Color(1, 0.95, 0.8, 0.07))
	# the guardian statue: a robed scholar holding an open book
	var gs := Color("#8a7e70")
	var gsd := Color("#6a5e52")
	_poly([Vector2(112, 100), Vector2(116, 60), Vector2(140, 60), Vector2(144, 100)], gs)
	_poly([Vector2(128, 100), Vector2(128, 60), Vector2(140, 60), Vector2(144, 100)], gsd)
	_ellipse(Vector2(128, 54), 7.0, 8.0, gs)
	_poly([Vector2(120, 52), Vector2(128, 42), Vector2(136, 52)], gsd)
	draw_rect(Rect2(116, 70, 24, 3), gsd)
	_poly([Vector2(114, 66), Vector2(128, 70), Vector2(142, 66), Vector2(142, 74), Vector2(128, 76), Vector2(114, 74)], Color("#c8b890"))
	draw_rect(Rect2(127, 68, 2, 8), Color("#8a7050"))
	var gl := 0.5 + 0.5 * sin(t * 1.3)
	draw_circle(Vector2(128, 70), 12.0, Color(0.6, 0.8, 1.0, 0.08 + 0.08 * gl))
	draw_rect(Rect2(124, 52, 2, 1), Color(0.6, 0.8, 1.0, 0.5 + 0.5 * gl))
	draw_rect(Rect2(130, 52, 2, 1), Color(0.6, 0.8, 1.0, 0.5 + 0.5 * gl))
	draw_rect(Rect2(108, 92, 40, 8), stone)
	# ladders leaning on the shelves
	for lx in [60.0, 196.0]:
		draw_line(Vector2(lx, 100), Vector2(lx + 8, 20), Color("#6a4a2a"), 1.0)
		draw_line(Vector2(lx + 8, 100), Vector2(lx + 16, 20), Color("#6a4a2a"), 1.0)
		for k in 10:
			var f := k / 10.0
			draw_line(Vector2(lx + f * 8.0, 100 - f * 80.0), Vector2(lx + 8 + f * 8.0, 100 - f * 80.0), Color("#6a4a2a"), 1.0)
	# the mosaic floor
	_floor([["#5a4a3c", 6], ["#564638", 8], ["#524234", 10], ["#4e3e30", 12], ["#4a3a2c", 14], ["#463628", 30]])
	for k in 5:
		_ellipse(Vector2(128, 140), 100.0 - k * 18.0, 22.0 - k * 4.0, Color("#6a5440") if k % 2 == 0 else Color("#4a3a2c"))
	_poly([Vector2(128, 130), Vector2(140, 140), Vector2(128, 150), Vector2(116, 140)], Color("#a08848"))
	# reading desks with candles
	for dx in [28.0, 228.0]:
		draw_rect(Rect2(dx - 12, 116, 24, 3), Color("#6a4a2a"))
		draw_rect(Rect2(dx - 10, 119, 2, 12), Color("#5a3a20"))
		draw_rect(Rect2(dx + 8, 119, 2, 12), Color("#5a3a20"))
		_poly([Vector2(dx - 8, 116), Vector2(dx, 113), Vector2(dx + 8, 116)], Color("#e0d4b4"))
		draw_rect(Rect2(dx + 9, 110, 2, 6), Color("#f0e8d0"))
		var fl := sin(t * 18.0 + dx) * 0.5
		draw_circle(Vector2(dx + 10, 109 - fl), 1.5, Color("#ffb040"))
		draw_circle(Vector2(dx + 10, 110), 10.0, Color(1, 0.7, 0.3, 0.08))
	# floating books flapping through the air
	for i in 4:
		var p := Vector2(128 + sin(t * (0.3 + i * 0.1) + i * 1.6) * 100.0, 40 + i * 12.0 + sin(t * 1.4 + i) * 5.0)
		var flap := absf(sin(t * 5.0 + i)) * 3.0
		var bc: Color = [Color("#8a2a2a"), Color("#2a4a8a"), Color("#2a6a3a"), Color("#6a4a2a")][i]
		_poly([p, p + Vector2(-5, -flap), p + Vector2(-5, 2 - flap), p + Vector2(0, 2)], bc)
		_poly([p, p + Vector2(5, -flap), p + Vector2(5, 2 - flap), p + Vector2(0, 2)], bc.lightened(0.15))
		draw_rect(Rect2(roundf(p.x) - 4, roundf(p.y) - roundf(flap) + 1, 8, 1), Color("#e8dcc0"))
	# dust motes in the light
	for i in 20:
		var mx := 104.0 + float((i * 37) % 64) + sin(t * 0.4 + i) * 6.0 + (float((i * 23) % 100) / 100.0) * 30.0
		var my := 40.0 + fmod(i * 23.0 + t * 3.0, 110.0)
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(1, 0.95, 0.8, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.8, 0.5, 0.05))


# ---- night bazaar: paper lanterns, a lamp seller, smoke from the grills

func _bg_nightbazaar() -> void:
	_sky(["#0a0c24", "#10122c", "#161634", "#1c1a3c", "#241e44", "#2c224a", "#362650", "#422a54"])
	_stars(40, 50.0)
	draw_circle(Vector2(42, 24), 9.0, Color("#f8f0d0"))
	draw_circle(Vector2(46, 21), 8.0, Color("#10122c"))
	# silhouetted domes and a minaret
	var sil := Color("#1a1428")
	draw_rect(Rect2(-8, 60, 80, 40), sil)
	draw_rect(Rect2(160, 56, 110, 44), sil)
	draw_rect(Rect2(72, 52, 88, 48), sil)
	_ellipse(Vector2(116, 52), 22.0, 18.0, sil)
	draw_rect(Rect2(115, 26, 2, 10), sil)
	draw_rect(Rect2(200, 14, 12, 42), sil)
	_ellipse(Vector2(206, 14), 7.0, 6.0, sil)
	draw_rect(Rect2(198, 28, 16, 3), sil)
	for w in [[10.0, 70.0], [40.0, 74.0], [90.0, 64.0], [140.0, 66.0], [176.0, 66.0], [234.0, 66.0], [205.0, 36.0]]:
		var wx: float = w[0]
		var wy: float = w[1]
		draw_rect(Rect2(wx - 2, wy, 4, 6), Color(1, 0.75, 0.35, 0.8))
		draw_circle(Vector2(wx, wy), 2.0, Color(1, 0.75, 0.35, 0.8))
	# strings of paper lanterns
	for s in 2:
		var y0 := 30.0 + s * 12.0
		for k in 14:
			var x := 4.0 + k * 18.0 + s * 9.0
			var sag := sin(PI * float(k) / 13.0) * 10.0
			var sw := roundf(sin(t * 1.5 + k + s) * 1.0)
			var lc: Color = [Color("#ff5040"), Color("#ffb030"), Color("#ff70a0"), Color("#f0e060")][(k + s) % 4]
			draw_circle(Vector2(x + sw, y0 + sag + 3), 7.0, Color(lc.r, lc.g, lc.b, 0.12))
			_ellipse(Vector2(x + sw, y0 + sag + 3), 3.0, 3.5, lc)
			draw_rect(Rect2(x + sw - 1, y0 + sag - 1, 3, 1), Color("#2a1a10"))
	# the stalls
	var awn := [Color("#7a2040"), Color("#204a7a"), Color("#7a5a20"), Color("#2a6a4a")]
	for i in 4:
		var sx := 2.0 + i * 64.0
		var ac: Color = awn[i]
		draw_rect(Rect2(sx + 2, 78, 2, 24), Color("#3a2414"))
		draw_rect(Rect2(sx + 56, 78, 2, 24), Color("#3a2414"))
		draw_rect(Rect2(sx, 90, 60, 12), Color("#3a2414"))
		draw_rect(Rect2(sx + 2, 80, 56, 10), Color(1, 0.7, 0.3, 0.12))
		for k in 6:
			_poly([Vector2(sx - 2 + k * 10.6, 70), Vector2(sx - 2 + (k + 1) * 10.6, 70), Vector2(sx + (k + 1) * 10.6 - 2, 78), Vector2(sx + k * 10.6 - 2, 78)], ac if k % 2 == 0 else ac.darkened(0.4))
		match i:
			0:
				# the lamp seller
				for k in 6:
					var lx := sx + 8.0 + k * 9.0
					var sw := roundf(sin(t * 1.2 + k) * 1.0)
					draw_rect(Rect2(lx + sw, 78, 1, 4), Color("#2a1a10"))
					var lcol: Color = [Color("#ff6060"), Color("#60c0ff"), Color("#f0d040"), Color("#a070ff"), Color("#60e080"), Color("#ff9040")][k]
					draw_circle(Vector2(lx + sw, 85), 5.0, Color(lcol.r, lcol.g, lcol.b, 0.15))
					_ellipse(Vector2(lx + sw + 0.5, 85), 2.5, 3.0, lcol)
			1:
				# silks
				for k in 4:
					draw_rect(Rect2(sx + 8 + k * 12, 78, 8, 12), [Color("#c03060"), Color("#3060c0"), Color("#e0b030"), Color("#30a080")][k])
			2:
				# a grill with smoke
				draw_rect(Rect2(sx + 10, 86, 40, 4), Color("#2a2a2a"))
				for k in 8:
					draw_rect(Rect2(sx + 12 + k * 5, 86, 2, 2), Color(1, 0.4 + 0.2 * sin(t * 6.0 + k), 0.1))
				for k in 8:
					var ph := fmod(t * 0.4 + k / 8.0, 1.0)
					draw_circle(Vector2(sx + 16 + k * 4 + sin(t + k) * 3.0, 84 - ph * 40.0), 2.0 + ph * 5.0, Color(0.6, 0.6, 0.65, 0.3 * (1.0 - ph)))
			3:
				# glittering brassware
				for k in 5:
					draw_circle(Vector2(sx + 10 + k * 10, 87), 3.5, Color("#c09040"))
					if sin(t * 3.0 + k * 1.7) > 0.5:
						draw_rect(Rect2(sx + 9 + k * 10, 85, 1, 1), Color.WHITE)
	_floor([["#4a3a3a", 6], ["#463636", 8], ["#423234", 10], ["#3e2e30", 12], ["#3a2a2e", 14], ["#36262a", 30]])
	for i in 30:
		var px := float((i * 59) % W)
		var py := 106.0 + float((i * 37) % 70)
		draw_rect(Rect2(px, py, 6, 1), Color("#30222a"))
	# warm light pools on the ground
	for lx in [32.0, 96.0, 160.0, 224.0]:
		_ellipse(Vector2(lx, 106), 30.0, 5.0, Color(1, 0.7, 0.35, 0.12))
	# a rug and cushions, a hookah with smoke
	_poly([Vector2(100, 112), Vector2(156, 112), Vector2(162, 124), Vector2(94, 124)], Color("#6a1a2a"))
	_poly([Vector2(106, 114), Vector2(150, 114), Vector2(154, 122), Vector2(102, 122)], Color("#2a2a6a"))
	draw_rect(Rect2(126, 108, 4, 8), Color("#a08040"))
	_ellipse(Vector2(128, 116), 4.0, 2.5, Color("#40a0a0"))
	for k in 5:
		var ph := fmod(t * 0.3 + k / 5.0, 1.0)
		draw_circle(Vector2(128 + sin(ph * 6.0 + t) * 3.0, 106 - ph * 26.0), 1.0 + ph * 3.0, Color(0.8, 0.8, 0.9, 0.3 * (1.0 - ph)))
	# night-time shoppers in silhouette
	for i in 5:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var wx := fmod(t * (9.0 + i * 2.0) * dir + i * 60.0, W + 30.0)
		if wx < 0.0:
			wx += W + 30.0
		wx -= 15.0
		var wy := 104.0 + (i % 2) * 2.0
		var step := 1.0 if fmod(t * 4.0 + i, 2.0) > 1.0 else 0.0
		draw_rect(Rect2(roundf(wx) - 2, wy - 12, 5, 10), Color("#1a1420"))
		draw_rect(Rect2(roundf(wx) - 1, wy - 16, 3, 4), Color("#1a1420"))
		draw_rect(Rect2(roundf(wx) - 1 + step, wy - 2, 1, 2), Color("#1a1420"))
		draw_rect(Rect2(roundf(wx) + 1 - step, wy - 2, 1, 2), Color("#1a1420"))
	# a cat lounging on a crate
	draw_rect(Rect2(232, 124, 14, 10), Color("#6a4a2a"))
	draw_rect(Rect2(232, 127, 14, 1), Color("#4a3018"))
	_ellipse(Vector2(238, 122), 5.0, 2.0, Color("#2a2028"))
	draw_rect(Rect2(242, 119, 3, 3), Color("#2a2028"))
	draw_rect(Rect2(242, 118, 1, 1), Color("#2a2028"))
	draw_rect(Rect2(244, 118, 1, 1), Color("#2a2028"))
	var tl := roundf(sin(t * 1.5) * 2.0)
	draw_line(Vector2(233, 122), Vector2(229, 118 + tl), Color("#2a2028"), 1.0)
	if fmod(t, 5.0) > 0.2:
		draw_rect(Rect2(243, 120, 1, 1), Color("#e0f040"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.6, 0.3, 0.06))


# ---- sand pit: a sunken desert cavern, sand pouring through a hole in the roof

func _bg_sandpit() -> void:
	_sky(["#2a1a10", "#321e12", "#3a2414", "#422816", "#4a2e18", "#52321a", "#5a381c", "#623c1e"])
	# the opening above, daylight pouring in
	_ellipse(Vector2(150, -2), 34.0, 10.0, Color("#f0e0b0"))
	_poly([Vector2(118, 0), Vector2(182, 0), Vector2(220, 150), Vector2(90, 150)], Color(1, 0.9, 0.6, 0.10))
	_poly([Vector2(130, 0), Vector2(170, 0), Vector2(196, 150), Vector2(110, 150)], Color(1, 0.9, 0.6, 0.06))
	# sandstone walls with layers
	for side in 2:
		for y in range(0, 100):
			var fy := float(y)
			var lw := 50.0 + fy * 0.2 + sin(fy * 0.25 + side * 3.0) * 5.0 + sin(fy * 0.8) * 1.5
			var band := int(fy / 12.0) % 3
			var c: Color = [Color("#8a5a34"), Color("#9a6a3e"), Color("#7a4e2e")][band]
			if side == 0:
				draw_rect(Rect2(-8, y, lw + 8, 1), c)
				draw_rect(Rect2(roundf(lw) - 2, y, 2, 1), c.darkened(0.3))
			else:
				var rx := roundf(W - lw)
				draw_rect(Rect2(rx, y, W + 8 - rx, 1), c.darkened(0.15))
	# half-buried ancient columns and a carved face
	for cx in [70.0, 96.0, 200.0]:
		var top := 54.0 + float(int(cx) % 20)
		draw_rect(Rect2(cx - 5, top, 10, 100 - top), Color("#b08a5a"))
		draw_rect(Rect2(cx + 2, top, 3, 100 - top), Color("#8a6a40"))
		_poly([Vector2(cx - 5, top), Vector2(cx - 2, top - 4), Vector2(cx + 2, top - 1), Vector2(cx + 5, top - 3), Vector2(cx + 5, top)], Color("#b08a5a"))
	draw_rect(Rect2(14, 40, 22, 26), Color("#7a4e2e"))
	draw_rect(Rect2(18, 46, 5, 3), Color("#2a1a10"))
	draw_rect(Rect2(27, 46, 5, 3), Color("#2a1a10"))
	draw_rect(Rect2(23, 52, 4, 6), Color("#6a4226"))
	draw_rect(Rect2(19, 60, 12, 2), Color("#2a1a10"))
	# sand cascading down from the opening
	var fx0 := 150.0
	draw_rect(Rect2(fx0 - 4, 0, 8, 96), Color("#d8b070"))
	for k in 12:
		var sy := fmod(k * 8.0 + t * 60.0, 96.0)
		draw_rect(Rect2(fx0 - 3 + (k % 3) * 2, roundf(sy), 2, 4), Color("#f0d090"))
	for k in 10:
		var ph := fmod(t * 1.5 + k / 10.0, 1.0)
		var dx := (float((k * 7) % 11) - 5.0) * ph * 4.0
		draw_rect(Rect2(roundf(fx0 + dx), roundf(96 - sin(ph * PI) * 6.0), 1, 1), Color("#f0d090"))
	_ellipse(Vector2(fx0, 98), 18.0, 4.0, Color("#d8b070"))
	# the sand floor, sloping toward a swirling antlion pit
	_floor([["#c8a068", 6], ["#c49c64", 8], ["#c09860", 10], ["#bc945c", 12], ["#b89058", 14], ["#b48c54", 30]])
	_ellipse(Vector2(128, 120), 40.0, 8.0, Color("#a07a48"))
	_ellipse(Vector2(128, 120), 28.0, 5.5, Color("#8a6a3e"))
	_ellipse(Vector2(128, 120), 14.0, 2.8, Color("#6a4e2e"))
	_ellipse(Vector2(128, 120), 4.0, 1.0, Color("#2a1a10"))
	for k in 10:
		var a := t * 0.8 + k * TAU / 10.0
		var rr := 36.0 - fmod(t * 6.0 + k * 3.6, 34.0)
		draw_rect(Rect2(roundf(128 + cos(a) * rr), roundf(120 + sin(a) * rr * 0.2), 2, 1), Color("#d8b880"))
	if fmod(t, 5.0) < 0.6:
		var mj := sin(fmod(t, 5.0) / 0.6 * PI) * 4.0
		_poly([Vector2(124, 120), Vector2(122, 120 - mj), Vector2(126, 119)], Color("#3a2414"))
		_poly([Vector2(132, 120), Vector2(134, 120 - mj), Vector2(130, 119)], Color("#3a2414"))
	# ripples, bones and a skull in the sand
	for i in 16:
		var rx := float((i * 53) % W)
		var ry := 106.0 + float((i * 29) % 70)
		draw_rect(Rect2(rx, ry, 6, 1), Color("#a8844e"))
	draw_circle(Vector2(30, 150), 4.0, Color("#e0d4b8"))
	draw_rect(Rect2(28, 149, 1, 1), Color("#2a1a10"))
	draw_rect(Rect2(31, 149, 1, 1), Color("#2a1a10"))
	draw_line(Vector2(208, 140), Vector2(224, 136), Color("#e0d4b8"), 2.0)
	# scarabs scuttling
	for i in 3:
		var sx := fmod(t * (10.0 + i * 4.0) + i * 90.0, W + 20.0) - 10.0
		var sy := 130.0 + i * 16.0 + sin(t * 3.0 + i) * 2.0
		var leg := 1.0 if fmod(t * 10.0 + i, 2.0) > 1.0 else 0.0
		draw_rect(Rect2(roundf(sx) - 2, roundf(sy), 4, 3), Color("#1a3a4a"))
		draw_rect(Rect2(roundf(sx) - 1, roundf(sy), 1, 1), Color("#4a8aa0"))
		draw_rect(Rect2(roundf(sx) - 3, roundf(sy) + 1 + leg, 1, 1), Color("#1a2a30"))
		draw_rect(Rect2(roundf(sx) + 2, roundf(sy) + 2 - leg, 1, 1), Color("#1a2a30"))
	# dust hanging in the light
	for i in 18:
		var mx := 100.0 + float((i * 41) % 110) + sin(t * 0.5 + i) * 4.0
		var my := fmod(i * 23.0 + t * 4.0, 150.0)
		draw_rect(Rect2(roundf(mx), roundf(my), 1, 1), Color(1, 0.9, 0.6, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.7, 0.4, 0.08))


# ---- leviathan: inside the belly of the beast, ribs, a swallowed ship, acid pools

func _bg_leviathan() -> void:
	var beat := pow(maxf(0.0, sin(t * 2.2)), 6.0)
	_sky(["#2a0a10", "#320c14", "#3a0e18", "#42101a", "#4a121c", "#52141e", "#5a1620", "#621822"])
	# the far gullet with a glimpse of daylight
	_ellipse(Vector2(128, 54), 30.0 + beat * 2.0, 24.0 + beat * 2.0, Color("#1a0408"))
	_ellipse(Vector2(128, 54), 8.0, 5.0, Color(0.6, 0.8, 1.0, 0.35))
	# fleshy walls with veins
	for k in 6:
		var a := k / 6.0
		draw_arc(Vector2(128, 120), 150.0 - k * 18.0 + beat * 3.0, PI * 1.05, PI * 1.95, 32, Color(0.6 - a * 0.2, 0.15, 0.2, 0.6), 8.0)
	for v in [[Vector2(20, 20), Vector2(40, 40), Vector2(34, 70), Vector2(50, 96)], [Vector2(236, 16), Vector2(220, 44), Vector2(230, 72), Vector2(212, 96)], [Vector2(90, 10), Vector2(100, 30), Vector2(92, 50)]]:
		draw_polyline(PackedVector2Array(v), Color(0.5, 0.1, 0.3, 0.8 + beat * 0.2), 2.0)
	# great ribs arching overhead
	for k in 5:
		var rx := 20.0 + k * 54.0
		var top := 6.0 + absf(k - 2.0) * 6.0
		draw_arc(Vector2(rx, 100), 100.0 - top, PI * 1.3, PI * 1.7, 16, Color("#d8c8b0"), 5.0)
		draw_arc(Vector2(rx, 100), 100.0 - top, PI * 1.3, PI * 1.7, 16, Color("#a89880"), 1.0)
	# the swallowed ship, broken and tilted
	_poly([Vector2(160, 100), Vector2(176, 72), Vector2(232, 80), Vector2(226, 100)], Color("#4a3020"))
	for k in 4:
		draw_line(Vector2(164 + k * 2, 94 - k * 6), Vector2(228, 96 - k * 5), Color("#2a1a10"), 1.0)
	draw_line(Vector2(200, 78), Vector2(214, 30), Color("#3a2414"), 3.0)
	_poly([Vector2(204, 40), Vector2(226, 46), Vector2(218, 64), Vector2(206, 60)], Color(0.8, 0.75, 0.6, 0.6))
	# glowing bioluminescent spots that pulse with the heartbeat
	for i in 16:
		var sx := float((i * 53) % W)
		var sy := 10.0 + float((i * 37) % 80)
		var g := 0.4 + 0.6 * beat
		draw_circle(Vector2(sx, sy), 3.0, Color(0.4, 1.0, 0.8, 0.10 * g))
		draw_rect(Rect2(sx, sy, 1, 1), Color(0.6, 1.0, 0.9, 0.5 + 0.5 * g))
	# drips falling from above
	for i in 6:
		var dx := 30.0 + i * 40.0
		var dy := fmod(t * 50.0 + i * 31.0, 110.0)
		draw_rect(Rect2(dx, roundf(dy), 1, 3), Color(0.7, 0.9, 0.5, 0.7))
	# the floor of the belly: ridged and slick
	_floor([["#6a2030", 6], ["#661e2e", 8], ["#621c2c", 10], ["#5e1a2a", 12], ["#5a1828", 14], ["#561626", 30]])
	for k in 9:
		var y := 104.0 + k * 9.0
		for x in range(-8, W + 8, 4):
			draw_rect(Rect2(x, y + roundf(sin(x * 0.08 + k + t * 0.8) * 1.5), 4, 1), Color("#7a2a3a"))
	# a bubbling acid pool, barrels and bones swallowed whole
	_ellipse(Vector2(40, 120), 30.0, 6.0, Color("#4a8a2a"))
	_ellipse(Vector2(40, 119), 24.0, 4.0, Color("#7ac03a"))
	for i in 5:
		var ph := fmod(t * 0.8 + i / 5.0, 1.0)
		var bx := 24.0 + i * 8.0
		draw_arc(Vector2(bx, 119 - ph * 3.0), 1.0 + ph * 1.5, 0.0, TAU, 8, Color(0.8, 1.0, 0.5, 1.0 - ph), 1.0)
	for i in 4:
		var ph := fmod(t * 0.3 + i / 4.0, 1.0)
		draw_circle(Vector2(40 + sin(i * 2.0) * 10.0, 114 - ph * 30.0), 2.0 + ph * 4.0, Color(0.6, 0.9, 0.4, 0.15 * (1.0 - ph)))
	for b in [[214.0, 120.0], [226.0, 124.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		draw_rect(Rect2(bx - 5, by - 12, 10, 12), Color("#6a4428"))
		draw_rect(Rect2(bx - 5, by - 10, 10, 1), Color("#3a2414"))
		draw_rect(Rect2(bx - 5, by - 3, 10, 1), Color("#3a2414"))
	draw_line(Vector2(110, 170), Vector2(126, 166), Color("#d8c8b0"), 2.0)
	draw_circle(Vector2(108, 170), 1.5, Color("#d8c8b0"))
	draw_circle(Vector2(128, 166), 1.5, Color("#d8c8b0"))
	# the walls squeeze in on each heartbeat
	draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0.6, 0.05, 0.1, beat * 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.3, 0.4, 0.06))


# ---- tower of babel: a terrace high on the spiralling tower, above the clouds

func _bg_babel() -> void:
	_sky(["#3a5aa8", "#4a68b0", "#5c78b8", "#7088bc", "#8898bc", "#a2a8b8", "#bcb4b0", "#d4c0a8"])
	# clouds far below
	for i in 16:
		var cx := fmod(i * 23.0 + t * (3.0 + (i % 3)), W + 40.0) - 20.0
		draw_circle(Vector2(cx, 96.0 + float((i * 7) % 6)), 10.0 + float(i % 4) * 2.0, Color("#f8f0e8") if i % 2 == 0 else Color("#e8dcd4"))
	# the tower rising above: tiers narrowing into the sky, a ramp spiralling round
	var brick := Color("#c89a64")
	var brick2 := Color("#a87a4a")
	for k in 7:
		var w := 150.0 - k * 20.0
		var y := 96.0 - k * 14.0
		draw_rect(Rect2(128 - w * 0.5, y - 14, w, 14), brick.darkened(k * 0.02))
		draw_rect(Rect2(128 + w * 0.5 - 8, y - 14, 8, 14), brick2)
		for j in int(w / 8.0):
			if (j + k) % 2 == 0:
				draw_rect(Rect2(128 - w * 0.5 + j * 8 + 2, y - 10, 3, 6), Color("#3a2618"))
		# the ramp: a diagonal ledge across each tier, alternating
		var dir := 1.0 if k % 2 == 0 else -1.0
		var x0 := 128.0 - w * 0.5 * dir
		var x1 := 128.0 + w * 0.5 * dir
		draw_line(Vector2(x0, y - 1), Vector2(x1, y - 13), Color("#e0b880"), 2.0)
		# blue glazed band with a gold lion on the lower tiers
		if k < 3:
			draw_rect(Rect2(128 - w * 0.5, y - 14, w, 3), Color("#2a5aa8"))
			for j in int(w / 24.0):
				draw_rect(Rect2(128 - w * 0.5 + 6 + j * 24, y - 13, 6, 1), Color("#e0c050"))
	# unfinished top, with scaffolding and a crane
	draw_rect(Rect2(118, -8, 20, 6), brick)
	for k in 3:
		draw_rect(Rect2(114 + k * 12, -8, 1, 6), Color("#6a4a2a"))
	draw_line(Vector2(140, -6), Vector2(160, -8), Color("#6a4a2a"), 1.0)
	var cr := sin(t * 0.7) * 3.0
	draw_line(Vector2(160, -8), Vector2(160 + cr * 0.3, 10 + cr), Color("#8a7a5a"), 1.0)
	draw_rect(Rect2(158 + cr * 0.3, 10 + cr, 5, 3), Color("#a87a4a"))
	# workers trudging up the ramps
	for i in 5:
		var k := i + 1
		var w := 150.0 - k * 20.0
		var y := 96.0 - k * 14.0
		var dir := 1.0 if k % 2 == 0 else -1.0
		var f := fmod(t * 0.05 + i * 0.23, 1.0)
		var px := 128.0 - w * 0.5 * dir + f * w * dir
		var py := y - 1 - f * 12.0
		draw_rect(Rect2(roundf(px), roundf(py) - 3, 1, 3), Color("#4a3020"))
		draw_rect(Rect2(roundf(px) - 1, roundf(py) - 5, 3, 2), Color("#d8c8a0"))
	# birds circling the tower
	for i in 3:
		var a := t * (0.5 + i * 0.1) + i * 2.0
		var bp := Vector2(128 + cos(a) * (70.0 + i * 10.0), 40 + i * 12.0 + sin(a) * 6.0)
		var wf := 1.0 if sin(t * 10.0 + i) > 0.0 else -1.0
		draw_line(bp + Vector2(-3, -wf), bp, Color("#3a2a3a"), 1.0)
		draw_line(bp, bp + Vector2(3, -wf), Color("#3a2a3a"), 1.0)
	# the terrace the fight happens on
	_floor([["#d0a870", 6], ["#cca46c", 8], ["#c8a068", 10], ["#c49c64", 12], ["#c09860", 14], ["#bc945c", 30]])
	var rows := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#a8804e"))
		var tw2 := 12.0 + r * 6.0
		var x := fmod(r * tw2 * 0.5, tw2) - tw2
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color("#a8804e"))
			x += tw2
	# the parapet with blue-glazed tiles
	draw_rect(Rect2(-8, 98, W + 16, 4), Color("#2a5aa8"))
	for x in range(-8, W + 8, 12):
		draw_rect(Rect2(x + 4, 99, 4, 2), Color("#e0c050"))
	# piled bricks, baskets of mortar and a tablet in a babble of tongues
	for b in [[18.0, 120.0], [236.0, 124.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		for r in 3:
			for c in 3 - r:
				draw_rect(Rect2(bx - 8 + c * 6 + r * 3, by - r * 3, 5, 3), Color("#b07a4a"))
				draw_rect(Rect2(bx - 8 + c * 6 + r * 3, by - r * 3, 5, 1), Color("#d09a6a"))
	_ellipse(Vector2(50, 136), 6.0, 4.0, Color("#8a6a3a"))
	_ellipse(Vector2(50, 133), 5.0, 1.5, Color("#c8c0b0"))
	draw_rect(Rect2(196, 104, 14, 18), Color("#8a7a6a"))
	for k in 5:
		draw_rect(Rect2(198 + (k % 2) * 2, 106 + k * 3, 8 - (k % 3) * 2, 1), Color("#4a3a2a"))
	# wind and drifting dust
	for i in 10:
		var wx := fmod(i * 53.0 + t * 70.0, W + 40.0) - 20.0
		draw_rect(Rect2(roundf(wx), 30.0 + float((i * 31) % 140), 6, 1), Color(1, 1, 1, 0.3))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.9, 0.7, 0.4, 0.08))


# ---- elven city: white halls built among giant trees, bridges, golden light

func _bg_elvencity() -> void:
	_sky(["#5a88c8", "#6c94c8", "#829ec4", "#9aa8bc", "#b4b2b0", "#ccbaa0", "#e0c294", "#f0cc8c"])
	draw_circle(Vector2(128, 84), 40.0, Color(1, 0.85, 0.5, 0.15))
	# distant spires in haze
	for s in [[40.0, 40.0], [70.0, 52.0], [190.0, 46.0], [216.0, 56.0]]:
		var sx: float = s[0]
		var sy: float = s[1]
		draw_rect(Rect2(sx - 2, sy, 4, 100 - sy), Color(0.85, 0.85, 0.9, 0.5))
		_poly([Vector2(sx - 3, sy), Vector2(sx, sy - 14), Vector2(sx + 3, sy)], Color(0.85, 0.8, 0.7, 0.6))
	# a waterfall in the far valley
	draw_rect(Rect2(124, 50, 8, 50), Color(0.85, 0.92, 1.0, 0.6))
	for k in 5:
		draw_rect(Rect2(125 + (k % 3) * 2, roundf(50 + fmod(t * 30.0 + k * 10.0, 50.0)), 2, 3), Color.WHITE)
	_ellipse(Vector2(128, 100), 14.0, 3.0, Color(1, 1, 1, 0.5))
	# the giant trees, with halls built into their trunks
	for tr in [[24.0, 28.0], [232.0, 30.0]]:
		var tx: float = tr[0]
		var tw: float = tr[1]
		_poly([Vector2(tx - tw * 0.5 - 6, 104), Vector2(tx - tw * 0.4, 0), Vector2(tx + tw * 0.4, 0), Vector2(tx + tw * 0.5 + 6, 104)], Color("#6a5a48"))
		_poly([Vector2(tx + tw * 0.1, 104), Vector2(tx + tw * 0.1, 0), Vector2(tx + tw * 0.4, 0), Vector2(tx + tw * 0.5 + 6, 104)], Color("#5a4a3a"))
		for k in 3:
			var hy := 30.0 + k * 26.0
			draw_rect(Rect2(tx - 10, hy, 20, 14), Color("#f0ece0"))
			_poly([Vector2(tx - 12, hy), Vector2(tx, hy - 10), Vector2(tx + 12, hy)], Color("#d8b860"))
			draw_rect(Rect2(tx - 3, hy + 4, 6, 10), Color(1, 0.85, 0.5))
			draw_circle(Vector2(tx, hy + 4), 3.0, Color(1, 0.85, 0.5))
			draw_circle(Vector2(tx, hy + 8), 10.0, Color(1, 0.85, 0.5, 0.08))
		for k in 10:
			var lx := tx + float((k * 17) % 50) - 25.0
			draw_circle(Vector2(lx, -2 + float((k * 7) % 12)), 12.0, Color("#4a8a3a") if k % 2 == 0 else Color("#6aa040"))
	# a graceful arched bridge between the trees
	for x in range(38, 220, 2):
		var f := float(x - 38) / 182.0
		var by := 48.0 + sin(f * PI) * -10.0 + 10.0
		draw_rect(Rect2(x, by, 2, 3), Color("#f0ece0"))
		if x % 8 == 0:
			draw_rect(Rect2(x, by - 5, 1, 5), Color("#d8c8a0"))
	for x in range(38, 220, 2):
		var f := float(x - 38) / 182.0
		draw_rect(Rect2(x, 52.0 - sin(f * PI) * 10.0 + 1.0, 2, 1), Color("#d8c8a0"))
	# elves strolling over the bridge
	for i in 2:
		var f := fmod(t * 0.04 + i * 0.5, 1.0)
		var ex := 40.0 + f * 178.0
		var ey := 58.0 - sin(f * PI) * 10.0
		draw_rect(Rect2(roundf(ex) - 1, roundf(ey) - 8, 3, 7), Color("#3a7a5a") if i == 0 else Color("#e0e0f0"))
		draw_rect(Rect2(roundf(ex) - 1, roundf(ey) - 10, 3, 2), Color("#f0d8b8"))
		draw_rect(Rect2(roundf(ex) - 1, roundf(ey) - 11, 3, 1), Color("#e0c060"))
	# white stone terrace
	_floor([["#e8e0d0", 6], ["#e4dccc", 8], ["#e0d8c8", 10], ["#dcd4c4", 12], ["#d8d0c0", 14], ["#d4ccbc", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#c8a850"))
	# leaf-motif inlay
	for k in 9:
		var lx := 20.0 + k * 27.0
		_poly([Vector2(lx, 112), Vector2(lx + 4, 108), Vector2(lx + 8, 112), Vector2(lx + 4, 116)], Color("#b8c890"))
		draw_rect(Rect2(lx + 4, 109, 1, 6), Color("#8aa060"))
	_ellipse(Vector2(128, 140), 50.0, 10.0, Color("#c8a850"))
	_ellipse(Vector2(128, 140), 47.0, 8.5, Color("#e0d8c8"))
	for k in 8:
		var a := TAU * k / 8.0
		var p := Vector2(128 + cos(a) * 30.0, 140 + sin(a) * 6.0)
		_poly([p + Vector2(-3, 0), p + Vector2(0, -2), p + Vector2(3, 0), p + Vector2(0, 2)], Color("#8aa060"))
	# lanterns on slender posts
	for lx in [60.0, 196.0]:
		draw_rect(Rect2(lx, 98, 1, 22), Color("#c8a850"))
		draw_arc(Vector2(lx - 3, 98), 3.0, -PI * 0.5, 0.0, 6, Color("#c8a850"), 1.0)
		var g := 0.7 + 0.3 * sin(t * 2.0 + lx)
		draw_circle(Vector2(lx - 6, 100), 8.0, Color(0.7, 1.0, 0.8, 0.15 * g))
		draw_rect(Rect2(lx - 7, 98, 3, 4), Color(0.85, 1.0, 0.9, g))
	# banners flowing from the trees
	for bx in [42.0, 214.0]:
		for k in 22:
			var ox := roundf(sin(t * 1.6 + bx + k * 0.25) * k * 0.1)
			draw_rect(Rect2(bx - 2 + ox, 24 + k, 5, 1), Color("#3a7a5a"))
		draw_rect(Rect2(bx + roundf(sin(t * 1.6 + bx + 1.5) * 0.6), 30, 1, 4), Color("#f0d870"))
	# golden leaves drifting
	_falling(14, [Color("#f0c040"), Color("#e8a830"), Color("#c0d060")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.85, 0.5, 0.08))


# ---- frozen tundra: an endless white plain, a mammoth herd in the blizzard

func _bg_tundra() -> void:
	_sky(["#8a96a8", "#929eae", "#9aa6b4", "#a4aeba", "#aeb6c0", "#b8bec6", "#c2c6cc", "#ccd0d4"])
	draw_circle(Vector2(196, 40), 18.0, Color(1, 1, 1, 0.2))
	draw_circle(Vector2(196, 40), 9.0, Color(1, 1, 0.95, 0.7))
	# low snowy hills on the horizon
	for x in range(-8, W + 8, 2):
		var hy := 84.0 + sin(x * 0.02 + 2.0) * 4.0 + sin(x * 0.07) * 1.5
		draw_rect(Rect2(x, hy, 2, 100 - hy), Color("#d8dee8"))
	# a mammoth herd plodding across
	for i in 3:
		var mx := fmod(t * 2.0 + i * 24.0, W + 80.0) - 40.0
		var my := 88.0 + i * 1.0
		var mc := Color("#5a4a44")
		var step := roundf(sin(t * 2.0 + i) * 1.0)
		_ellipse(Vector2(mx, my - 6), 8.0 - i, 5.0 - i * 0.5, mc)
		draw_circle(Vector2(mx + 7 - i, my - 7), 3.5 - i * 0.3, mc)
		draw_rect(Rect2(mx + 9 - i, my - 6, 1, 6), mc)
		draw_arc(Vector2(mx + 9 - i, my - 3), 2.0, 0.0, PI * 0.8, 6, Color("#f0e8d8"), 1.0)
		draw_rect(Rect2(mx - 5 + step, my - 2, 2, 3), mc)
		draw_rect(Rect2(mx + 3 - step, my - 2, 2, 3), mc)
	# ice rock outcrop with a howling wolf
	_poly([Vector2(186, 100), Vector2(196, 78), Vector2(214, 72), Vector2(232, 82), Vector2(244, 100)], Color("#7a8494"))
	_poly([Vector2(196, 78), Vector2(214, 72), Vector2(220, 76), Vector2(200, 82)], Color("#f0f4fa"))
	var howl := fmod(t, 6.0) < 2.0
	var wc := Color("#3a3a44")
	_ellipse(Vector2(214, 68), 6.0, 2.5, wc)
	draw_rect(Rect2(209, 69, 1, 4), wc)
	draw_rect(Rect2(218, 69, 1, 4), wc)
	if howl:
		_poly([Vector2(218, 67), Vector2(222, 60), Vector2(224, 62), Vector2(220, 68)], wc)
	else:
		_poly([Vector2(218, 66), Vector2(225, 65), Vector2(224, 68), Vector2(219, 69)], wc)
	draw_line(Vector2(208, 68), Vector2(205, 70 + roundf(sin(t * 2.0))), wc, 1.0)
	# the snowfield
	_floor([["#e8eef6", 6], ["#e4eaf4", 8], ["#e0e8f2", 10], ["#dce4f0", 12], ["#d8e2ee", 14], ["#d4deec", 30]])
	# sastrugi: wind-carved ridges in the snow
	for i in 18:
		var sx := float((i * 61) % W)
		var sy := 106.0 + float((i * 31) % 70)
		draw_rect(Rect2(sx, sy, 10, 1), Color("#c4d0e0"))
		draw_rect(Rect2(sx + 2, sy - 1, 6, 1), Color("#ffffff"))
	# a mammoth skeleton half-buried
	var bone := Color("#e8e0d0")
	for k in 5:
		draw_arc(Vector2(40 + k * 6, 126), 8.0 - absf(k - 2.0) * 1.2, PI, TAU, 8, bone, 1.0)
	draw_circle(Vector2(70, 122), 5.0, bone)
	draw_rect(Rect2(68, 121, 2, 2), Color("#8a8a90"))
	draw_arc(Vector2(78, 126), 6.0, PI, PI * 1.9, 8, bone, 2.0)
	# frozen dead grass tufts and stones
	for i in 12:
		var gx := float((i * 71) % W)
		var gy := 110.0 + float((i * 23) % 64)
		var lean := roundf(sin(t * 3.0 + i) * 1.0) + 1.0
		draw_rect(Rect2(gx, gy - 2, 1, 2), Color("#a09070"))
		draw_rect(Rect2(gx + lean, gy - 4, 1, 2), Color("#a09070"))
		draw_rect(Rect2(gx + 2, gy - 2, 1, 2), Color("#a09070"))
	for r in [[226.0, 140.0], [16.0, 168.0], [176.0, 172.0]]:
		var rx: float = r[0]
		var ry: float = r[1]
		_ellipse(Vector2(rx, ry), 7.0, 3.0, Color("#7a8494"))
		_ellipse(Vector2(rx - 1, ry - 2), 5.0, 1.5, Color("#f0f4fa"))
	# blizzard: driving snow and drifting ground snow
	for i in 50:
		var wx := fmod(i * 53.0 + t * (90.0 + (i % 4) * 25.0), W + 40.0) - 20.0
		var wy := fmod(i * 29.0 + t * 14.0 + wx * 0.15, 180.0)
		draw_rect(Rect2(roundf(wx), roundf(wy), 2 + i % 2, 1), Color(1, 1, 1, 0.8))
	for i in 8:
		var dx := fmod(i * 41.0 + t * 40.0, W + 60.0) - 30.0
		_ellipse(Vector2(dx, 106.0 + float((i * 17) % 70)), 24.0, 2.0, Color(1, 1, 1, 0.3))
	draw_rect(Rect2(-8, -8, W + 16, 190), Color(0.9, 0.93, 1.0, 0.06 + 0.04 * sin(t * 0.7)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.7, 0.85, 0.10))


# ---- steam factory: pistons, gears, a conveyor of crates and hissing pipes

func _bg_steamfactory() -> void:
	_sky(["#1e1612", "#241a14", "#2a1e16", "#302218", "#36261a", "#3c2a1c", "#422e1e", "#483220"])
	# brick back wall
	for r in 16:
		var y := float(r * 6)
		var off := 6.0 if r % 2 == 0 else 0.0
		for x in range(-8, W + 8, 12):
			draw_rect(Rect2(x + off, y, 11, 5), Color("#5a3424") if (r + x / 12) % 3 != 0 else Color("#4e2c1e"))
	# tall arched windows letting in hazy light
	for wx in [60.0, 196.0]:
		draw_rect(Rect2(wx - 12, 22, 24, 40), Color("#8a8a70"))
		draw_circle(Vector2(wx, 22), 12.0, Color("#8a8a70"))
		draw_rect(Rect2(wx - 1, 10, 2, 52), Color("#2a2018"))
		draw_rect(Rect2(wx - 12, 40, 24, 2), Color("#2a2018"))
		_poly([Vector2(wx - 12, 62), Vector2(wx + 12, 62), Vector2(wx + 30, 150), Vector2(wx - 4, 150)], Color(1, 0.95, 0.7, 0.05))
	# big gears turning on the wall
	_gear(Vector2(128, 40), 18.0, 12, t * 0.6, Color("#a07a3a"))
	_gear(Vector2(156, 26), 10.0, 8, -t * 1.08 + 0.2, Color("#8a6a30"))
	_gear(Vector2(100, 22), 9.0, 8, -t * 1.2, Color("#b08a40"))
	# pipes along the wall with gauges
	var pipe := Color("#8a5a30")
	draw_rect(Rect2(-8, 70, W + 16, 5), pipe)
	draw_rect(Rect2(-8, 70, W + 16, 1), Color("#c08a50"))
	draw_rect(Rect2(20, 0, 5, 72), pipe)
	draw_rect(Rect2(232, 0, 5, 72), pipe)
	for x in range(0, W, 32):
		draw_rect(Rect2(x, 69, 3, 7), Color("#5a3a20"))
	for g in [[36.0, 60.0], [222.0, 58.0]]:
		var gx: float = g[0]
		var gy: float = g[1]
		draw_circle(Vector2(gx, gy), 6.0, Color("#c0a060"))
		draw_circle(Vector2(gx, gy), 5.0, Color("#f0e8d0"))
		var na := -PI * 0.75 + (0.5 + 0.5 * sin(t * 1.3 + gx)) * PI * 1.2
		draw_line(Vector2(gx, gy), Vector2(gx, gy) + Vector2(cos(na), sin(na)) * 4.0, Color("#c03020"), 1.0)
		draw_rect(Rect2(gx - 1, gy + 6, 2, 4), pipe)
	# steam bursting from valves
	for v in [[24.0, 70.0], [140.0, 70.0], [236.0, 70.0]]:
		var vx: float = v[0]
		var vy: float = v[1]
		draw_rect(Rect2(vx - 2, vy - 4, 4, 4), Color("#6a4a2a"))
		for k in 6:
			var ph := fmod(t * 0.9 + k / 6.0 + vx * 0.01, 1.0)
			draw_circle(Vector2(vx + sin(k * 1.3 + t) * 3.0 + ph * 6.0, vy - 6 - ph * 26.0), 2.0 + ph * 5.0, Color(0.9, 0.9, 0.9, 0.35 * (1.0 - ph)))
	# pistons pumping
	for i in 2:
		var px := 84.0 + i * 88.0
		var ph := sin(t * 3.0 + i * PI)
		draw_rect(Rect2(px - 6, 76, 12, 6), Color("#5a5a5a"))
		draw_rect(Rect2(px - 2, 82, 4, 6 + ph * 4.0), Color("#c0c0c0"))
		draw_rect(Rect2(px - 7, 88 + ph * 4.0, 14, 4), Color("#6a6a6a"))
		draw_rect(Rect2(px - 7, 88 + ph * 4.0, 14, 1), Color("#9a9a9a"))
	# the conveyor of crates
	draw_rect(Rect2(-8, 92, W + 16, 6), Color("#2a2a2a"))
	for k in 18:
		var rx := fmod(k * 16.0 + t * 20.0, W + 16.0) - 8.0
		draw_circle(Vector2(rx, 95), 2.0, Color("#6a6a6a"))
	for i in 4:
		var cx := fmod(i * 70.0 + t * 20.0, W + 40.0) - 20.0
		draw_rect(Rect2(roundf(cx) - 6, 84, 12, 8), Color("#9a6a3a"))
		draw_rect(Rect2(roundf(cx) - 6, 84, 12, 1), Color("#c08a50"))
		draw_line(Vector2(roundf(cx) - 6, 84), Vector2(roundf(cx) + 6, 92), Color("#6a4a2a"), 1.0)
	# a chain hoist moving across
	var hx := 128.0 + sin(t * 0.4) * 80.0
	draw_rect(Rect2(-8, 4, W + 16, 3), Color("#3a3a3a"))
	draw_rect(Rect2(hx - 4, 6, 8, 4), Color("#5a5a5a"))
	for k in 12:
		draw_rect(Rect2(hx - 1 + (k % 2), 10 + k * 3, 2, 2), Color("#7a7a7a"))
	draw_arc(Vector2(hx, 48), 3.0, 0.0, PI, 6, Color("#9a9a9a"), 2.0)
	# riveted iron floor
	_floor([["#4a4440", 6], ["#46403c", 8], ["#423c38", 10], ["#3e3834", 12], ["#3a3430", 14], ["#36302c", 30]])
	var rows := [100.0, 110.0, 124.0, 142.0, 164.0, 180.0]
	for r in rows.size() - 1:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#2a2420"))
		var tw := 24.0 + r * 10.0
		var x := -8.0
		while x < W + 8:
			draw_rect(Rect2(roundf(x), y0 + 1, 1, y1 - y0 - 1), Color("#2a2420"))
			draw_rect(Rect2(roundf(x) + 2, y0 + 2, 1, 1), Color("#7a706a"))
			draw_rect(Rect2(roundf(x) + tw - 3, y0 + 2, 1, 1), Color("#7a706a"))
			x += tw
	# a glowing furnace at the side, sparks flying
	draw_rect(Rect2(226, 104, 30, 30), Color("#3a2e28"))
	draw_rect(Rect2(232, 112, 18, 14), Color("#1a1210"))
	var fp := 0.7 + 0.3 * sin(t * 6.0)
	draw_rect(Rect2(234, 116, 14, 10), Color(1, 0.4 + 0.2 * fp, 0.1))
	draw_rect(Rect2(236, 120, 10, 6), Color(1, 0.8, 0.3))
	draw_circle(Vector2(241, 120), 22.0, Color(1, 0.5, 0.1, 0.10 * fp))
	for i in 8:
		var ph := fmod(t * 1.2 + i / 8.0, 1.0)
		var sx := 241.0 - ph * 30.0 * (0.5 + float(i % 3) * 0.3)
		var sy := 116.0 - sin(ph * PI) * 16.0 + ph * 10.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 1, 1), Color(1, 0.8, 0.3, 1.0 - ph))
	# oil cans and a coal pile
	draw_rect(Rect2(12, 116, 8, 12), Color("#6a2a20"))
	draw_rect(Rect2(14, 113, 2, 3), Color("#4a4a4a"))
	_ellipse(Vector2(206, 132), 12.0, 4.0, Color("#1a1818"))
	for k in 5:
		draw_rect(Rect2(198 + k * 4, 130 - (k % 2), 2, 1), Color("#4a4a4a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.6, 0.3, 0.05))


# ---- wizard tower: a round study with a telescope, cauldron and spinning orrery

func _bg_wizardtower() -> void:
	_sky(["#1a1430", "#1e1838", "#221c3e", "#262044", "#2a244a", "#2e2850", "#322c56", "#36305c"])
	# curved stone wall
	for r in 16:
		var y := float(r * 7)
		for c in 18:
			var x := -8.0 + c * 16.0 + (8.0 if r % 2 == 0 else 0.0)
			var curve := absf(x - 128.0) / 128.0
			draw_rect(Rect2(x, y, 15, 6), Color(0.28 - curve * 0.08, 0.24 - curve * 0.08, 0.36 - curve * 0.08))
	# a big round window onto the night sky, with a telescope
	var wc := Vector2(184, 44)
	draw_circle(wc, 28.0, Color("#4a3a5a"))
	draw_circle(wc, 25.0, Color("#0a0a24"))
	for i in 20:
		var a := float(i) * 2.39
		var rr := float((i * 37) % 22)
		var tw := 0.5 + 0.5 * sin(t * 2.0 + i)
		draw_rect(Rect2(roundf(wc.x + cos(a) * rr), roundf(wc.y + sin(a) * rr), 1, 1), Color(1, 1, 0.9, 0.4 + 0.6 * tw))
	draw_circle(wc + Vector2(10, -10), 5.0, Color("#f0e8c8"))
	draw_circle(wc + Vector2(12, -12), 4.0, Color("#0a0a24"))
	draw_rect(Rect2(wc.x - 25, wc.y - 1, 50, 2), Color("#4a3a5a"))
	draw_rect(Rect2(wc.x - 1, wc.y - 25, 2, 50), Color("#4a3a5a"))
	var ta := -0.6 + sin(t * 0.3) * 0.1
	var tb := Vector2(160, 84)
	draw_line(tb, tb + Vector2(cos(ta), sin(ta)) * 34.0, Color("#b08a40"), 4.0)
	draw_line(tb + Vector2(cos(ta), sin(ta)) * 30.0, tb + Vector2(cos(ta), sin(ta)) * 36.0, Color("#d0a850"), 6.0)
	draw_line(tb, tb + Vector2(-6, 16), Color("#5a3a20"), 1.0)
	draw_line(tb, tb + Vector2(6, 16), Color("#5a3a20"), 1.0)
	draw_line(tb, tb + Vector2(0, 16), Color("#5a3a20"), 1.0)
	# curved bookshelves
	for side in [[-8.0, 52.0], [228.0, 36.0]]:
		var sx: float = side[0]
		var sw: float = side[1]
		draw_rect(Rect2(sx, 14, sw, 86), Color("#4a2e1a"))
		for r in 5:
			var sy := 18.0 + r * 16.0
			draw_rect(Rect2(sx, sy + 12, sw, 2), Color("#6a4428"))
			var x := sx + 2.0
			var k := r * 5
			while x < sx + sw - 4:
				var bw := 3.0 + float(k % 3)
				var bh := 9.0 + float(k % 4)
				var bc: Color = [Color("#8a2a2a"), Color("#2a4a8a"), Color("#2a6a3a"), Color("#7a5a2a"), Color("#5a2a6a")][k % 5]
				draw_rect(Rect2(x, sy + 12 - bh, bw, bh), bc)
				x += bw + 1.0
				k += 1
	# potion shelf with glowing bottles
	draw_rect(Rect2(52, 30, 46, 2), Color("#6a4428"))
	for k in 6:
		var px := 56.0 + k * 7.0
		var pc: Color = [Color("#f04060"), Color("#40e0a0"), Color("#6080ff"), Color("#f0d040"), Color("#c060f0"), Color("#40d0f0")][k]
		var g := 0.6 + 0.4 * sin(t * 2.0 + k)
		draw_circle(Vector2(px, 26), 5.0, Color(pc.r, pc.g, pc.b, 0.12 * g))
		draw_rect(Rect2(px - 2, 23 + (k % 2), 4, 7 - (k % 2)), Color(pc.r, pc.g, pc.b, 0.85))
		draw_rect(Rect2(px - 1, 21 + (k % 2), 2, 2), Color("#c8b8a0"))
	# a star chart pinned to the wall
	draw_rect(Rect2(104, 14, 30, 22), Color("#d8c8a0"))
	for k in 6:
		draw_rect(Rect2(108 + (k * 7) % 22, 17 + (k * 5) % 16, 1, 1), Color("#2a2a6a"))
	draw_line(Vector2(108, 18), Vector2(122, 30), Color(0.2, 0.2, 0.5, 0.5), 1.0)
	draw_arc(Vector2(119, 25), 8.0, 0.0, TAU, 16, Color(0.2, 0.2, 0.5, 0.4), 1.0)
	# the orrery, planets wheeling
	var oc := Vector2(80, 70)
	draw_rect(Rect2(oc.x - 1, oc.y, 2, 30), Color("#b08a40"))
	draw_rect(Rect2(oc.x - 6, 98, 12, 2), Color("#8a6a30"))
	draw_circle(oc, 4.0, Color("#f0c040"))
	draw_circle(oc, 7.0, Color(1, 0.8, 0.3, 0.2))
	for k in 3:
		var r := 8.0 + k * 6.0
		var a := t * (1.2 - k * 0.3) + k * 2.0
		draw_arc(oc, r, 0.0, TAU, 20, Color(0.7, 0.55, 0.3, 0.4), 1.0)
		var pp := oc + Vector2(cos(a) * r, sin(a) * r * 0.4)
		draw_circle(pp, 2.0, [Color("#6090f0"), Color("#d06040"), Color("#a0d0a0")][k])
	# floor and glowing magic circle
	_floor([["#3a3448", 6], ["#363044", 8], ["#322c40", 10], ["#2e283c", 12], ["#2a2438", 14], ["#262034", 30]])
	for k in 9:
		draw_rect(Rect2(-8, 104 + k * 9, W + 16, 1), Color("#221c30"))
	var mg := 0.5 + 0.5 * sin(t * 1.8)
	var mcol := Color(0.6, 0.5, 1.0, 0.4 + 0.3 * mg)
	for k in 48:
		var a := TAU * k / 48.0
		draw_rect(Rect2(roundf(128 + cos(a) * 60.0), roundf(140 + sin(a) * 13.0), 1, 1), mcol)
	for k in 6:
		var a := TAU * k / 6.0 + t * 0.3
		var p := Vector2(128 + cos(a) * 52.0, 140 + sin(a) * 11.0)
		draw_rect(Rect2(roundf(p.x) - 1, roundf(p.y) - 1, 3, 3), Color(0.8, 0.7, 1.0, 0.5 + 0.5 * mg))
	for k in 5:
		var a1 := TAU * k / 5.0 - PI * 0.5
		var a2 := TAU * ((k + 2) % 5) / 5.0 - PI * 0.5
		draw_line(Vector2(128 + cos(a1) * 40.0, 140 + sin(a1) * 9.0), Vector2(128 + cos(a2) * 40.0, 140 + sin(a2) * 9.0), Color(0.6, 0.5, 1.0, 0.3 + 0.2 * mg), 1.0)
	# the bubbling cauldron
	var cc := Vector2(30, 122)
	draw_rect(Rect2(cc.x - 8, cc.y + 6, 2, 6), Color("#2a2a2a"))
	draw_rect(Rect2(cc.x + 6, cc.y + 6, 2, 6), Color("#2a2a2a"))
	_ellipse(cc, 11.0, 8.0, Color("#2a2a30"))
	_ellipse(cc + Vector2(0, -6), 9.0, 2.5, Color("#50e080"))
	var fl := sin(t * 19.0) * 0.6
	draw_circle(cc + Vector2(0, 12), 6.0 + fl, Color(1, 0.5, 0.1, 0.4))
	for i in 5:
		var ph := fmod(t * 0.9 + i / 5.0, 1.0)
		draw_arc(cc + Vector2(-6 + i * 3, -7 - ph * 2.0), 1.0 + ph, 0.0, TAU, 6, Color(0.6, 1.0, 0.7, 1.0 - ph), 1.0)
	for i in 5:
		var ph := fmod(t * 0.35 + i / 5.0, 1.0)
		draw_circle(cc + Vector2(sin(ph * 6.0 + i) * 4.0, -10 - ph * 34.0), 2.0 + ph * 4.0, Color(0.5, 0.9, 0.6, 0.25 * (1.0 - ph)))
	# crystal ball on a stand, an owl perched on the shelf
	draw_rect(Rect2(222, 118, 12, 3), Color("#8a6a30"))
	draw_rect(Rect2(226, 121, 4, 10), Color("#6a4a20"))
	draw_circle(Vector2(228, 112), 6.0, Color(0.6, 0.7, 1.0, 0.6))
	draw_circle(Vector2(228 + sin(t) * 2.0, 112 + cos(t * 1.3) * 2.0), 2.0, Color(0.9, 0.8, 1.0, 0.9))
	draw_circle(Vector2(226, 110), 1.0, Color.WHITE)
	var ow := Vector2(246, 84)
	_ellipse(ow + Vector2(0, 6), 5.0, 6.0, Color("#8a6a4a"))
	draw_circle(ow, 4.0, Color("#8a6a4a"))
	var blink := fmod(t, 4.0) < 0.15
	draw_rect(Rect2(ow.x - 3, ow.y - 1, 2, 2 if not blink else 1), Color("#f0d040"))
	draw_rect(Rect2(ow.x + 1, ow.y - 1, 2, 2 if not blink else 1), Color("#f0d040"))
	draw_rect(Rect2(ow.x, ow.y + 1, 1, 2), Color("#d0a040"))
	# floating candles
	for i in 6:
		var cx := 20.0 + i * 42.0
		var cy := 56.0 + sin(t * 1.2 + i * 1.3) * 3.0 + float((i * 7) % 12)
		draw_rect(Rect2(cx, roundf(cy), 2, 6), Color("#f0e8d0"))
		var f := sin(t * 18.0 + i) * 0.5
		draw_circle(Vector2(cx + 1, roundf(cy) - 1 - f), 1.5, Color("#ffc050"))
		draw_circle(Vector2(cx + 1, cy), 8.0, Color(1, 0.8, 0.4, 0.07))
	# drifting sparkles
	for i in 14:
		var sy := 170.0 - fmod(i * 31.0 + t * (8.0 + (i % 3) * 3.0), 170.0)
		var sx := float((i * 53) % W) + roundf(sin(t + i) * 4.0)
		if sin(t * 4.0 + i * 1.7) > 0.0:
			draw_rect(Rect2(sx, roundf(sy), 1, 1), Color(0.8, 0.7, 1.0, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.5, 1.0, 0.08))


# ---- haunted lighthouse: a derelict tower casting a ghostly green beam over the fog

func _bg_hauntedlighthouse() -> void:
	_sky(["#060a0e", "#081014", "#0a141a", "#0c1820", "#0e1c24", "#102028", "#12242c", "#142830"])
	_stars(24, 40.0)
	draw_circle(Vector2(60, 30), 18.0, Color(0.6, 1.0, 0.8, 0.06))
	draw_circle(Vector2(60, 30), 10.0, Color("#c8e0c8"))
	draw_circle(Vector2(63, 28), 9.0, Color("#0a141a"))
	# fog-bound sea with phantom ships
	draw_rect(Rect2(-8, 80, W + 16, 24), Color("#0e1c20"))
	for i in 12:
		var wx := fmod(i * 41.0 + t * 5.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(wx), 84 + (i % 3) * 5, 4, 1), Color(0.4, 0.8, 0.7, 0.3))
	for i in 2:
		var sx := fmod(t * (3.0 + i * 2.0) + i * 140.0, W + 60.0) - 30.0
		var sa := 0.25 + 0.15 * sin(t * 0.7 + i)
		var sc := Color(0.5, 0.9, 0.8, sa)
		_poly([Vector2(sx - 12, 86), Vector2(sx + 12, 86), Vector2(sx + 9, 90), Vector2(sx - 9, 90)], sc)
		draw_rect(Rect2(sx - 1, 66, 1, 20), sc)
		_poly([Vector2(sx, 68), Vector2(sx + 9, 74 + sin(t + i) * 1.5), Vector2(sx + 8, 82), Vector2(sx, 82)], sc)
		_poly([Vector2(sx - 1, 70), Vector2(sx - 8, 76), Vector2(sx - 7, 82), Vector2(sx - 1, 82)], sc)
	# the derelict lighthouse on its rock
	_poly([Vector2(150, 104), Vector2(160, 84), Vector2(190, 76), Vector2(224, 80), Vector2(240, 104)], Color("#1a2024"))
	var lx := 194.0
	_poly([Vector2(lx - 10, 80), Vector2(lx - 6, 34), Vector2(lx + 6, 34), Vector2(lx + 10, 80)], Color("#8a8a80"))
	for k in 3:
		var y := 40.0 + k * 14.0
		_poly([Vector2(lx - 6.5 - k, y), Vector2(lx + 6.5 + k, y), Vector2(lx + 7.5 + k, y + 6), Vector2(lx - 7.5 - k, y + 6)], Color("#4a2a2a"))
	draw_line(Vector2(lx - 3, 44), Vector2(lx + 2, 58), Color("#2a2a28"), 1.0)
	draw_line(Vector2(lx + 2, 58), Vector2(lx - 1, 70), Color("#2a2a28"), 1.0)
	draw_rect(Rect2(lx + 2, 36, 4, 44), Color(0, 0, 0, 0.25))
	draw_rect(Rect2(lx - 3, 66, 5, 14), Color("#1a1210"))
	draw_rect(Rect2(lx - 9, 32, 18, 2), Color("#2a2a2a"))
	draw_rect(Rect2(lx - 5, 23, 10, 9), Color(0.6, 1.0, 0.75, 0.8))
	draw_rect(Rect2(lx - 5, 23, 1, 9), Color("#2a2a2a"))
	draw_rect(Rect2(lx + 4, 23, 1, 9), Color("#2a2a2a"))
	_poly([Vector2(lx - 7, 23), Vector2(lx, 17), Vector2(lx + 7, 23)], Color("#2a2a2a"))
	# the ghostly keeper at the lamp
	var kp := 0.4 + 0.3 * sin(t * 1.7)
	draw_circle(Vector2(lx, 26), 2.0, Color(0.9, 1.0, 0.95, kp))
	draw_rect(Rect2(lx - 1, 28, 3, 4), Color(0.9, 1.0, 0.95, kp * 0.8))
	# the green beam sweeping
	var ang := t * 0.7
	var c := cos(ang)
	var bc := Vector2(lx, 27)
	_poly([bc, bc + Vector2(240.0 * c, -10), bc + Vector2(240.0 * c, 22)], Color(0.5, 1.0, 0.7, 0.08 + 0.10 * absf(c)))
	draw_circle(bc, 8.0 + absf(sin(ang)) * 6.0, Color(0.5, 1.0, 0.7, 0.2 + 0.25 * absf(sin(ang))))
	# the drowned sailors' graveyard on the clifftop
	_floor([["#26302a", 6], ["#242e28", 8], ["#222c26", 10], ["#202a24", 12], ["#1e2822", 14], ["#1c2620", 30]])
	for g in [[30.0, 112.0], [52.0, 110.0], [210.0, 114.0], [236.0, 112.0], [18.0, 150.0], [244.0, 156.0]]:
		var gx: float = g[0]
		var gy: float = g[1]
		draw_rect(Rect2(gx - 3, gy - 9, 7, 9), Color("#5a5e5a"))
		draw_circle(Vector2(gx + 0.5, gy - 9), 3.5, Color("#5a5e5a"))
		draw_rect(Rect2(gx - 1, gy - 8, 3, 1), Color("#3a3e3a"))
		draw_rect(Rect2(gx, gy - 10, 1, 5), Color("#3a3e3a"))
	# an anchor memorial and broken fence
	draw_rect(Rect2(126, 102, 2, 12), Color("#4a4e4e"))
	draw_rect(Rect2(122, 104, 10, 1), Color("#4a4e4e"))
	draw_arc(Vector2(127, 112), 4.0, 0.2, PI - 0.2, 8, Color("#4a4e4e"), 1.0)
	for k in 6:
		var fx := 70.0 + k * 9.0
		var tilt := float((k * 3) % 4) - 1.5
		draw_line(Vector2(fx, 108), Vector2(fx + tilt, 100), Color("#3a3028"), 1.0)
	draw_line(Vector2(70, 103), Vector2(92, 104), Color("#3a3028"), 1.0)
	# a gnarled dead tree with crows
	_deadtree(14, 110, 50, Color("#141a18"), 3.0)
	for i in 2:
		var cx := 4.0 + i * 18.0
		var cy := 72.0 + i * 6.0
		draw_rect(Rect2(cx, cy, 3, 2), Color("#050605"))
		draw_rect(Rect2(cx + 3, cy - 1, 1, 1), Color("#050605"))
	# wailing ghosts circling
	for i in 2:
		var a := t * 0.5 + i * PI
		var gp := Vector2(128 + cos(a) * 90.0, 120 + sin(a * 2.0) * 12.0)
		var ga := 0.3 + 0.2 * sin(t * 2.0 + i)
		draw_circle(gp, 3.5, Color(0.8, 1.0, 0.9, ga))
		_poly([gp + Vector2(-3.5, 0), gp + Vector2(3.5, 0), gp + Vector2(-cos(a) * 9.0, 8)], Color(0.8, 1.0, 0.9, ga * 0.7))
	# green fog rolling over the cliff
	for i in 10:
		var fx := fmod(i * 37.0 + t * (5.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 100.0 + float((i * 19) % 76)), 34.0, 4.5, Color(0.5, 0.9, 0.7, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.9, 0.6, 0.06))


# ---- sky pirate port: wooden piers jutting into the clouds, airships at berth

func _airship_small(c: Vector2, s: float, env: Color, flag: bool) -> void:
	_ellipse(c, 26.0 * s, 8.0 * s, env)
	_ellipse(c + Vector2(0, -2 * s), 22.0 * s, 4.0 * s, env.lightened(0.15))
	for k in 3:
		draw_rect(Rect2(c.x - 18 * s + k * 18 * s, c.y - 7 * s, 1, 14 * s), env.darkened(0.25))
	_poly([c + Vector2(24 * s, 0), c + Vector2(32 * s, -6 * s), c + Vector2(32 * s, 6 * s)], env.darkened(0.2))
	draw_line(c + Vector2(-12 * s, 7 * s), c + Vector2(-10 * s, 14 * s), Color("#4a3020"), 1.0)
	draw_line(c + Vector2(12 * s, 7 * s), c + Vector2(10 * s, 14 * s), Color("#4a3020"), 1.0)
	_poly([c + Vector2(-16 * s, 14 * s), c + Vector2(16 * s, 14 * s), c + Vector2(12 * s, 19 * s), c + Vector2(-12 * s, 19 * s)], Color("#6a4428"))
	var pr := t * 12.0
	draw_line(c + Vector2(-20 * s, 16 * s), c + Vector2(-20 * s, 16 * s) + Vector2(0, cos(pr) * 4.0 * s), Color("#c0c0c0"), 1.0)
	if flag:
		draw_rect(Rect2(c.x, c.y - 14 * s, 1, 6 * s), Color("#3a2a20"))
		var fw := roundf(sin(t * 5.0 + c.x) * 1.0)
		draw_rect(Rect2(c.x + 1, c.y - 14 * s, 6 * s, 4 * s + fw), Color("#101010"))
		draw_rect(Rect2(c.x + 2 * s + 1, c.y - 13 * s, 2, 2), Color("#f0f0e0"))


func _bg_skyport() -> void:
	_sky(["#2a3a7a", "#3e4686", "#5a528c", "#7a5c8a", "#9c6884", "#be7a7a", "#d89070", "#eaaa6c"])
	draw_circle(Vector2(40, 82), 22.0, Color(1, 0.75, 0.4, 0.2))
	draw_circle(Vector2(40, 82), 11.0, Color("#ffd890"))
	# cloud sea below
	for i in 16:
		var cx := fmod(i * 19.0 + t * (3.0 + (i % 3)), W + 40.0) - 20.0
		draw_circle(Vector2(cx, 96.0 + float((i * 5) % 6)), 10.0 + float(i % 3) * 3.0, Color("#f8d8c0") if i % 2 == 0 else Color("#e8c0b8"))
	# the port town clinging to a floating crag
	_poly([Vector2(150, 70), Vector2(264, 62), Vector2(264, 86), Vector2(230, 100), Vector2(186, 92)], Color("#4a3a3a"))
	for h in [[160.0, 54.0, 18.0, Color("#8a5a3a")], [180.0, 46.0, 16.0, Color("#6a4a5a")], [200.0, 40.0, 20.0, Color("#7a5a3a")], [224.0, 48.0, 14.0, Color("#5a4a6a")], [244.0, 36.0, 18.0, Color("#8a4a3a")]]:
		var hx: float = h[0]
		var hy: float = h[1]
		var hw: float = h[2]
		var hc: Color = h[3]
		draw_rect(Rect2(hx, hy, hw, 70 - hy), hc)
		_poly([Vector2(hx - 2, hy), Vector2(hx + hw * 0.5, hy - 8), Vector2(hx + hw + 2, hy)], Color("#3a2a2a"))
		var on := sin(t * 0.6 + hx) > -0.4
		draw_rect(Rect2(hx + 3, hy + 4, 3, 4), Color(1, 0.8, 0.4) if on else Color("#2a2020"))
		draw_rect(Rect2(hx + hw - 6, hy + 10, 3, 4), Color(1, 0.8, 0.4))
	# a crane swinging cargo
	draw_rect(Rect2(150, 30, 2, 40), Color("#5a3a20"))
	draw_line(Vector2(150, 30), Vector2(120, 34), Color("#5a3a20"), 2.0)
	var cs := sin(t * 0.9) * 3.0
	draw_line(Vector2(122, 34), Vector2(122 + cs, 54), Color("#a09070"), 1.0)
	draw_rect(Rect2(118 + cs, 54, 9, 7), Color("#8a6a3a"))
	draw_rect(Rect2(118 + cs, 57, 9, 1), Color("#5a3a20"))
	# airships: one berthed, one arriving
	_airship_small(Vector2(76, 40 + sin(t * 0.8) * 1.5), 1.0, Color("#a04030"), true)
	var ax := fmod(t * 6.0, W + 120.0) - 60.0
	_airship_small(Vector2(W - ax, 22 + sin(t * 0.6) * 2.0), 0.6, Color("#506090"), false)
	# piers reaching out over the clouds
	draw_rect(Rect2(40, 64, 70, 3), Color("#6a4a2a"))
	for k in 4:
		draw_rect(Rect2(46 + k * 18, 67, 2, 18), Color("#4a3018"))
	draw_line(Vector2(76, 58), Vector2(76, 64), Color("#4a3018"), 1.0)
	# the main dock: planks the fighters stand on
	_floor([["#8a6a44", 6], ["#866640", 8], ["#82623c", 10], ["#7e5e38", 12], ["#7a5a34", 14], ["#765630", 30]])
	for k in 9:
		draw_rect(Rect2(-8, 104 + k * 9, W + 16, 1), Color("#5a4026"))
		var off := float((k * 23) % 40)
		for x in range(-8, W + 8, 40):
			draw_rect(Rect2(x + off, 96 + k * 9, 1, 8), Color("#5a4026"))
	# railing posts with rope, and lanterns
	for x in range(-6, W + 8, 24):
		draw_rect(Rect2(x, 92, 3, 12), Color("#4a3018"))
		draw_rect(Rect2(x, 91, 3, 1), Color("#6a4a2a"))
	for k in 12:
		var x0 := -6.0 + k * 24.0
		for j in 12:
			var f := j / 12.0
			draw_rect(Rect2(x0 + 1 + f * 24.0, 94 + sin(f * PI) * 3.0, 2, 1), Color("#b09870"))
	for lx in [36.0, 156.0]:
		var g := 0.7 + 0.3 * sin(t * 6.0 + lx)
		draw_circle(Vector2(lx, 86), 10.0, Color(1, 0.7, 0.3, 0.12 * g))
		draw_rect(Rect2(lx - 2, 84, 4, 5), Color(1, 0.8, 0.4, g))
		draw_rect(Rect2(lx - 2, 83, 4, 1), Color("#2a1a10"))
	# cargo: crates, barrels and a cannon
	for c in [[20.0, 120.0], [30.0, 116.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		draw_rect(Rect2(cx - 6, cy - 10, 12, 10), Color("#9a6a3a"))
		draw_line(Vector2(cx - 6, cy - 10), Vector2(cx + 6, cy), Color("#6a4428"), 1.0)
	for b in [226.0, 238.0]:
		draw_rect(Rect2(b - 5, 112, 10, 12), Color("#6a4428"))
		draw_rect(Rect2(b - 5, 115, 10, 1), Color("#3a2414"))
		draw_rect(Rect2(b - 5, 121, 10, 1), Color("#3a2414"))
	draw_rect(Rect2(200, 120, 16, 5), Color("#2a2a2e"))
	draw_circle(Vector2(204, 126), 3.0, Color("#5a3a20"))
	draw_circle(Vector2(214, 126), 3.0, Color("#5a3a20"))
	# gulls and wind
	_gulls(Color("#f8f0f0"))
	for i in 8:
		var wx := fmod(i * 53.0 + t * 70.0, W + 40.0) - 20.0
		draw_rect(Rect2(roundf(wx), 20.0 + float((i * 31) % 140), 6, 1), Color(1, 1, 1, 0.3))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.7, 0.4, 0.08))


# ---- coral palace: an undersea royal court of coral spires and pearl domes

func _bg_coralpalace() -> void:
	_sky(["#1a6a9a", "#1a6496", "#185e90", "#16588a", "#145284", "#124c7e", "#104678", "#0e4072"])
	for i in 5:
		var rx := 20.0 + i * 54.0 + sin(t * 0.5 + i) * 6.0
		_poly([Vector2(rx, 0), Vector2(rx + 12, 0), Vector2(rx + 36, 110), Vector2(rx + 14, 110)], Color(0.7, 0.95, 1.0, 0.06))
	# the palace: coral spires and pearl domes
	var pink := Color("#f0a0b0")
	var pink2 := Color("#d07890")
	draw_rect(Rect2(70, 56, 116, 44), pink)
	draw_rect(Rect2(160, 56, 26, 44), pink2)
	for s in [[78.0, 30.0, 10.0], [100.0, 20.0, 10.0], [128.0, 6.0, 16.0], [156.0, 20.0, 10.0], [178.0, 30.0, 10.0]]:
		var sx: float = s[0]
		var sy: float = s[1] + 12.0
		var sw: float = s[2]
		draw_rect(Rect2(sx - sw * 0.5, sy, sw, 60 - sy), pink)
		draw_rect(Rect2(sx + sw * 0.5 - 3, sy, 3, 60 - sy), pink2)
		_ellipse(Vector2(sx, sy), sw * 0.6, sw * 0.6, Color("#f8f0f0"))
		_ellipse(Vector2(sx - 1, sy - 2), sw * 0.25, sw * 0.2, Color.WHITE)
		_poly([Vector2(sx - 1, sy - sw * 0.6), Vector2(sx, sy - sw * 0.6 - 6), Vector2(sx + 1, sy - sw * 0.6)], Color("#f0d070"))
		for k in 3:
			draw_circle(Vector2(sx + (k - 1) * 2.0, sy + 10 + k * 8), 1.0, pink2.darkened(0.2))
	# coral branches growing up the walls
	for bx in [72.0, 184.0]:
		for k in 5:
			var a := -PI * 0.5 + (k - 2) * 0.35
			var tip := Vector2(bx, 96) + Vector2(cos(a), sin(a)) * 20.0
			draw_line(Vector2(bx, 96), tip, Color("#f07060"), 2.0)
			draw_circle(tip, 1.5, Color("#ffa090"))
	# the great arched gate glowing within
	draw_rect(Rect2(116, 68, 24, 32), Color("#0e2a4a"))
	draw_circle(Vector2(128, 68), 12.0, Color("#0e2a4a"))
	var gg := 0.5 + 0.5 * sin(t * 1.4)
	draw_circle(Vector2(128, 80), 14.0, Color(0.6, 0.9, 1.0, 0.10 + 0.08 * gg))
	draw_circle(Vector2(128, 60), 4.0, Color(0.9, 0.95, 1.0, 0.7 + 0.3 * gg))
	for k in 4:
		var wx := 82.0 + k * 22.0 + (14.0 if k > 1 else 0.0)
		draw_rect(Rect2(wx, 70, 5, 8), Color(0.5, 0.9, 1.0, 0.5 + 0.3 * sin(t * 2.0 + k)))
		draw_circle(Vector2(wx + 2.5, 70), 2.5, Color(0.5, 0.9, 1.0, 0.5 + 0.3 * sin(t * 2.0 + k)))
	# mer-statues flanking the gate
	for mx in [36.0, 220.0]:
		var dir := 1.0 if mx < 128.0 else -1.0
		draw_rect(Rect2(mx - 8, 88, 16, 12), Color("#a0b0b8"))
		draw_rect(Rect2(mx - 3, 64, 6, 24), Color("#c0ccd0"))
		draw_circle(Vector2(mx, 60), 4.0, Color("#c0ccd0"))
		_poly([Vector2(mx - 3, 82), Vector2(mx + 3, 82), Vector2(mx + 8 * dir, 90)], Color("#a0b0b8"))
		draw_line(Vector2(mx + 3 * dir, 66), Vector2(mx + 10 * dir, 54), Color("#c0ccd0"), 2.0)
		draw_line(Vector2(mx + 10 * dir, 50), Vector2(mx + 10 * dir, 62), Color("#e0c060"), 1.0)
		for k in 3:
			draw_rect(Rect2(mx + 9 * dir + (k - 1) * 2, 49, 1, 3), Color("#e0c060"))
	# mother-of-pearl floor with a shell mosaic
	_floor([["#c8d8e0", 6], ["#c0d0dc", 8], ["#b8c8d6", 10], ["#b0c0d0", 12], ["#a8b8ca", 14], ["#a0b0c4", 30]])
	for k in 5:
		_ellipse(Vector2(128, 140), 100.0 - k * 18.0, 22.0 - k * 4.0, Color("#d8e4ec") if k % 2 == 0 else Color("#b0c8d8"))
	for k in 10:
		var a := TAU * k / 10.0
		var p := Vector2(128 + cos(a) * 72.0, 140 + sin(a) * 16.0)
		for j in 5:
			draw_line(p, p + Vector2((j - 2) * 2.0, -5), Color("#f0b0a0"), 1.0)
	# shimmering caustics on the floor
	for i in 14:
		var cx := float((i * 53) % W) + sin(t * 1.5 + i) * 6.0
		var cy := 104.0 + float((i * 29) % 70)
		_ellipse(Vector2(roundf(cx), cy), 6.0, 1.5, Color(1, 1, 1, 0.10 + 0.08 * sin(t * 2.5 + i * 1.3)))
	# giant clam with a glowing pearl, kelp, and sea anemones
	_ellipse(Vector2(228, 126), 12.0, 5.0, Color("#7a8aa0"))
	var open := 3.0 + sin(t * 0.8) * 2.0
	_poly([Vector2(216, 126), Vector2(240, 126), Vector2(236, 126 - open - 4), Vector2(220, 126 - open - 4)], Color("#9aaac0"))
	draw_circle(Vector2(228, 124), 3.0, Color("#f8f8ff"))
	draw_circle(Vector2(228, 124), 8.0, Color(0.9, 0.95, 1.0, 0.15))
	for kx in [8.0, 24.0, 248.0]:
		for k in 24:
			draw_rect(Rect2(kx + roundf(sin(t * 1.2 + kx + k * 0.2) * k * 0.12), 110 - k * 2, 2, 2), Color("#2a8a5a") if k % 4 != 0 else Color("#3aa06a"))
	# jellyfish drifting
	for i in 3:
		var jy := 70.0 - fmod(t * 4.0 + i * 30.0, 90.0) + 20.0
		var jx := 40.0 + i * 80.0 + sin(t * 0.7 + i) * 8.0
		var pulse := 1.0 + sin(t * 3.0 + i) * 0.2
		var jc := Color(1, 0.7, 0.9, 0.5)
		_ellipse(Vector2(jx, jy), 5.0 * pulse, 3.0, jc)
		for k in 4:
			for j in 5:
				draw_rect(Rect2(jx - 3 + k * 2 + roundf(sin(t * 3.0 + j * 0.6 + k) * 1.0), jy + 2 + j * 2, 1, 2), Color(1, 0.8, 0.95, 0.4))
	# fish and bubbles
	for s in 2:
		var fx0 := fmod(t * (14.0 + s * 6.0) + s * 140.0, W + 60.0) - 30.0
		if s == 1:
			fx0 = W - fx0
		var fy0 := 36.0 + s * 22.0
		for k in 5:
			draw_rect(Rect2(roundf(fx0 + float((k * 7) % 13) - 6.0), roundf(fy0 + float((k * 5) % 9) - 4.0), 3, 1), [Color("#f0c040"), Color("#60d0f0")][s])
	for i in 12:
		var by := 175.0 - fmod(i * 29.0 + t * (14.0 + (i % 3) * 5.0), 180.0)
		var bx := float((i * 47) % W) + roundf(sin(t * 2.0 + i) * 2.0)
		draw_arc(Vector2(bx, roundf(by)), 1.5, 0.0, TAU, 8, Color(0.85, 0.95, 1.0, 0.6), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.85, 1.0, 0.08))


# ---- rope bridge: swaying high over a misty mountain gorge at dawn

func _bg_ropebridge() -> void:
	_sky(["#5a6aa0", "#6a74a6", "#7e80aa", "#968cac", "#b098aa", "#c8a4a4", "#dcb09c", "#ecbc96"])
	draw_circle(Vector2(200, 70), 26.0, Color(1, 0.85, 0.6, 0.2))
	draw_circle(Vector2(200, 70), 12.0, Color("#fff0d0"))
	# layered misty peaks
	for layer in 3:
		var col: Color = [Color("#8a88a8"), Color("#6a6a8a"), Color("#4a4e6a")][layer]
		var base := 70.0 + layer * 10.0
		for x in range(-8, W + 8, 2):
			var fx := float(x)
			var h := base - absf(sin(fx * (0.02 + layer * 0.008) + layer * 1.7)) * (26.0 - layer * 4.0)
			draw_rect(Rect2(x, h, 2, 104 - h), col)
		draw_rect(Rect2(-8, base - 2, W + 16, 6), Color(1, 0.95, 0.9, 0.12))
	# a distant waterfall and cranes flying
	draw_rect(Rect2(64, 62, 3, 34), Color(0.9, 0.95, 1.0, 0.6))
	for i in 3:
		var cx := fmod(t * 8.0 + i * 12.0, W + 40.0) - 20.0
		var cy := 40.0 + i * 4.0 + sin(t + i) * 2.0
		var wf := 2.0 if sin(t * 4.0 + i) > 0.0 else -1.0
		draw_line(Vector2(cx - 5, cy - wf), Vector2(cx, cy), Color("#2a2a3a"), 1.0)
		draw_line(Vector2(cx, cy), Vector2(cx + 5, cy - wf), Color("#2a2a3a"), 1.0)
	# the gorge plunging below, filled with mist
	draw_rect(Rect2(-8, 100, W + 16, 80), Color("#3a3e5a"))
	for k in 6:
		draw_rect(Rect2(-8, 100 + k * 14, W + 16, 14), Color(0.85, 0.85, 0.95, 0.06 + k * 0.04))
	for i in 8:
		var mx := fmod(i * 41.0 + t * (6.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(mx, 120.0 + float((i * 13) % 50)), 40.0, 5.0, Color(1, 1, 1, 0.18))
	# cliffs on either side with pines
	_poly([Vector2(-8, 60), Vector2(14, 66), Vector2(22, 100), Vector2(18, 180), Vector2(-8, 180)], Color("#3a3438"))
	_poly([Vector2(264, 56), Vector2(242, 64), Vector2(234, 100), Vector2(240, 180), Vector2(264, 180)], Color("#3a3438"))
	_pine(4, 66, 22, Color("#1e3a2e"), Color("#3a5a4a"))
	_pine(252, 62, 26, Color("#1e3a2e"), Color("#3a5a4a"))
	# the bridge: hand ropes, sagging deck, prayer flags
	var sway := sin(t * 0.9) * 1.0
	var deck := 150.0
	for x in range(-8, W + 8, 1):
		var f := float(x + 8) / float(W + 16)
		var sag := sin(f * PI) * 2.0 + sway * sin(f * PI)
		draw_rect(Rect2(x, deck + sag, 1, 1), Color("#5a4026"))
		draw_rect(Rect2(x, deck - 26 + sag * 2.5, 1, 1), Color("#b09870"))
		draw_rect(Rect2(x, deck - 14 + sag * 2.0, 1, 1), Color("#a08860"))
	for x in range(-8, W + 8, 6):
		var f := float(x + 8) / float(W + 16)
		var sag := sin(f * PI) * 2.0 + sway * sin(f * PI)
		draw_rect(Rect2(x, deck + sag - 1, 5, 3), Color("#8a6a40") if (x / 6) % 3 != 0 else Color("#7a5a36"))
		draw_rect(Rect2(x, deck + sag - 1, 5, 1), Color("#a88050"))
		draw_line(Vector2(x + 2, deck + sag - 1), Vector2(x + 2, deck - 26 + sag * 2.5), Color(0.55, 0.45, 0.3, 0.6), 1.0)
	for k in 14:
		var x := 4.0 + k * 18.0
		var f := (x + 8.0) / float(W + 16)
		var y := deck - 26.0 + (sin(f * PI) * 2.0 + sway * sin(f * PI)) * 2.5
		var fc: Color = [Color("#e04040"), Color("#f0d040"), Color("#40a060"), Color("#4080d0"), Color("#f0f0f0")][k % 5]
		var fl := roundf(sin(t * 3.0 + k) * 1.0)
		draw_rect(Rect2(x, y + 1, 5, 5 + fl), fc)
	# anchor posts on the cliff edges
	for px in [14.0, 240.0]:
		draw_rect(Rect2(px - 2, deck - 30, 4, 34), Color("#4a3018"))
		draw_rect(Rect2(px - 3, deck - 31, 6, 2), Color("#6a4a2a"))
	# drifting petals on the wind
	_falling(10, [Color("#f8c0d0"), Color("#ffffff")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.85, 0.7, 0.06))


# ---- farm town: red barn and silo, crop rows, chickens, a scarecrow

func _bg_farmtown() -> void:
	_sky(["#4a90d8", "#58a0dc", "#68ace0", "#7ab6e2", "#8cc0e4", "#a0cae4", "#b4d4e4", "#c8dce2"])
	_clouds(Color("#ffffff"), Color("#dce8f0"))
	# rolling fields to the horizon, patchwork of crops
	for x in range(-8, W + 8, 2):
		var hy := 72.0 + sin(x * 0.025 + 1.0) * 5.0
		draw_rect(Rect2(x, hy, 2, 100 - hy), Color("#8ac060"))
	var crop := [Color("#d0b850"), Color("#6aa040"), Color("#a0c060"), Color("#c8a040")]
	for i in 8:
		var fx := -8.0 + i * 34.0
		draw_rect(Rect2(fx, 82 + (i % 2) * 2, 32, 8), crop[i % 4])
		for k in 4:
			draw_rect(Rect2(fx, 84 + (i % 2) * 2 + k * 2, 32, 1), crop[i % 4].darkened(0.12))
	# a windpump turning
	var wp := Vector2(36, 50)
	draw_line(Vector2(30, 82), wp, Color("#6a6a6a"), 1.0)
	draw_line(Vector2(42, 82), wp, Color("#6a6a6a"), 1.0)
	for k in 8:
		var a := t * 2.0 + k * TAU / 8.0
		draw_line(wp, wp + Vector2(cos(a), sin(a)) * 8.0, Color("#c0c0c0"), 1.0)
	draw_rect(Rect2(wp.x, wp.y - 1, 10, 2), Color("#8a8a8a"))
	# the red barn and silo
	draw_rect(Rect2(150, 54, 44, 32), Color("#b03028"))
	_poly([Vector2(146, 56), Vector2(156, 38), Vector2(188, 38), Vector2(198, 56)], Color("#5a3028"))
	draw_rect(Rect2(160, 66, 24, 20), Color("#7a1e18"))
	draw_line(Vector2(160, 66), Vector2(184, 86), Color("#f0e8e0"), 1.0)
	draw_line(Vector2(184, 66), Vector2(160, 86), Color("#f0e8e0"), 1.0)
	draw_rect(Rect2(160, 66, 24, 1), Color("#f0e8e0"))
	draw_rect(Rect2(168, 46, 8, 6), Color("#f0e8e0"))
	draw_rect(Rect2(170, 47, 4, 4), Color("#3a2a20"))
	draw_rect(Rect2(200, 40, 16, 46), Color("#c0c4c8"))
	_ellipse(Vector2(208, 40), 8.0, 6.0, Color("#909498"))
	for k in 6:
		draw_rect(Rect2(200, 46 + k * 7, 16, 1), Color("#a0a4a8"))
	# a weathervane rooster spinning
	var wv := sin(t * 0.5) * 4.0
	draw_rect(Rect2(172, 32, 1, 6), Color("#3a3a3a"))
	draw_rect(Rect2(170 + wv * 0.3, 30, 5, 2), Color("#3a3a3a"))
	# farmhouse with chimney smoke
	draw_rect(Rect2(90, 62, 36, 24), Color("#f0e0c0"))
	_poly([Vector2(86, 62), Vector2(108, 46), Vector2(130, 62)], Color("#6a4030"))
	draw_rect(Rect2(104, 72, 7, 14), Color("#6a4428"))
	draw_rect(Rect2(94, 68, 6, 6), Color("#80b0d0"))
	draw_rect(Rect2(116, 68, 6, 6), Color("#80b0d0"))
	draw_rect(Rect2(118, 48, 4, 10), Color("#8a5a4a"))
	for k in 5:
		var ph := fmod(t * 0.3 + k / 5.0, 1.0)
		draw_circle(Vector2(120 + ph * 8.0 + sin(t + k) * 2.0, 46 - ph * 20.0), 1.5 + ph * 3.0, Color(0.9, 0.9, 0.95, 0.5 * (1.0 - ph)))
	# fences
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, 90, 2, 10), Color("#8a6a44"))
	draw_rect(Rect2(-8, 93, W + 16, 1), Color("#a08050"))
	draw_rect(Rect2(-8, 97, W + 16, 1), Color("#a08050"))
	# the farmyard
	_floor([["#7ab050", 6], ["#74aa4c", 8], ["#6ea448", 10], ["#689e44", 12], ["#629840", 14], ["#5c923c", 30]])
	_poly([Vector2(110, 100), Vector2(146, 100), Vector2(190, 180), Vector2(66, 180)], Color("#a8865a"))
	for k in 8:
		var y := 106.0 + k * 9.0
		draw_rect(Rect2(128 - (y - 100.0) * 0.6 + float((k * 7) % 9), y, 4, 1), Color("#8a6a44"))
		draw_rect(Rect2(128 + (y - 100.0) * 0.3 - float((k * 5) % 7), y + 3, 3, 1), Color("#8a6a44"))
	# hay bales and a cart
	for h in [[22.0, 116.0], [34.0, 118.0], [28.0, 110.0]]:
		var hx: float = h[0]
		var hy: float = h[1]
		draw_rect(Rect2(hx - 6, hy - 6, 12, 7), Color("#e0c060"))
		draw_rect(Rect2(hx - 6, hy - 3, 12, 1), Color("#b09040"))
	draw_rect(Rect2(216, 110, 26, 8), Color("#8a5a30"))
	draw_circle(Vector2(222, 120), 4.0, Color("#5a3a20"))
	draw_circle(Vector2(236, 120), 4.0, Color("#5a3a20"))
	draw_circle(Vector2(222, 120), 1.0, Color("#a07a4a"))
	draw_circle(Vector2(236, 120), 1.0, Color("#a07a4a"))
	for k in 4:
		draw_circle(Vector2(220 + k * 6, 108), 3.0, Color("#f08030") if k % 2 == 0 else Color("#e0d050"))
	# the scarecrow
	draw_rect(Rect2(60, 100, 2, 24), Color("#6a4a2a"))
	draw_rect(Rect2(50, 106, 22, 2), Color("#6a4a2a"))
	draw_rect(Rect2(56, 106, 10, 9), Color("#4a6aa0"))
	draw_circle(Vector2(61, 102), 3.5, Color("#e0c080"))
	_poly([Vector2(55, 100), Vector2(61, 95), Vector2(67, 100)], Color("#8a6a3a"))
	var arm := roundf(sin(t * 2.0) * 1.0)
	draw_rect(Rect2(49, 108 + arm, 2, 3), Color("#e0c060"))
	draw_rect(Rect2(71, 108 - arm, 2, 3), Color("#e0c060"))
	# chickens pecking about
	for i in 4:
		var cx := 40.0 + i * 50.0 + sin(t * 0.5 + i * 2.0) * 14.0
		var cy := 140.0 + (i % 2) * 18.0
		var peck := 1.0 if fmod(t * 2.0 + i * 0.7, 2.0) < 0.3 else 0.0
		var dir := 1.0 if cos(t * 0.5 + i * 2.0) > 0.0 else -1.0
		draw_rect(Rect2(cx - 3, cy - 4, 6, 4), Color("#f8f4ec"))
		draw_rect(Rect2(cx + dir * 3 - (1.0 if dir < 0.0 else 0.0), cy - 6 + peck * 2, 2, 2), Color("#f8f4ec"))
		draw_rect(Rect2(cx + dir * 3 + (1.0 if dir > 0.0 else -1.0), cy - 7 + peck * 2, 1, 1), Color("#e03030"))
		draw_rect(Rect2(cx + dir * 5 - (1.0 if dir < 0.0 else 0.0), cy - 5 + peck * 2, 1, 1), Color("#f0a020"))
		draw_rect(Rect2(cx - dir * 4, cy - 5, 2, 2), Color("#e0dcd4"))
		draw_rect(Rect2(cx - 1, cy, 1, 2), Color("#f0a020"))
		draw_rect(Rect2(cx + 1, cy, 1, 2), Color("#f0a020"))
	# sunflowers along the fence
	for sx in [8.0, 248.0]:
		var sw := roundf(sin(t * 1.2 + sx) * 1.0)
		draw_rect(Rect2(sx, 108, 1, 22), Color("#4a8a30"))
		for k in 8:
			var a := TAU * k / 8.0
			draw_circle(Vector2(sx + sw, 108) + Vector2(cos(a), sin(a)) * 3.5, 1.8, Color("#f0c020"))
		draw_circle(Vector2(sx + sw, 108), 2.5, Color("#5a3a1a"))
	# butterflies
	for i in 2:
		var bp := Vector2(fmod(t * 12.0 + i * 120.0, W + 20.0) - 10.0, 120.0 + i * 20.0 + sin(t * 2.0 + i) * 6.0)
		var wf := 2.0 if sin(t * 16.0 + i) > 0.0 else 1.0
		draw_rect(Rect2(roundf(bp.x) - wf, roundf(bp.y) - 1, wf, 2), Color("#f8f8f8"))
		draw_rect(Rect2(roundf(bp.x) + 1, roundf(bp.y) - 1, wf, 2), Color("#f8f8f8"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.7, 0.3, 0.08))


# ---- taiga woods: dark spruce, white birch and golden larch, a moose in the mist

func _bg_taiga() -> void:
	_sky(["#3a4a68", "#465470", "#545e78", "#646a7e", "#767682", "#8a8484", "#9e9282", "#b0a080"])
	# far ridges of spruce
	for layer in 3:
		var col: Color = [Color("#4a5a60"), Color("#3a4a4c"), Color("#2a3a3a")][layer]
		for i in 26:
			var x := -8.0 + i * 11.0 + layer * 5.0
			var h := 18.0 + float((i * 13 + layer * 7) % 14) + layer * 4.0
			var base := 80.0 + layer * 8.0
			_poly([Vector2(x - 5, base), Vector2(x, base - h), Vector2(x + 5, base)], col)
		draw_rect(Rect2(-8, 80 + layer * 8, W + 16, 20), col)
		draw_rect(Rect2(-8, 76 + layer * 8, W + 16, 4), Color(0.8, 0.8, 0.85, 0.12))
	# a moose wandering through the mist
	var mx := fmod(t * 3.0, W + 60.0) - 30.0
	var mc := Color("#2a2018")
	var step := roundf(sin(t * 2.0) * 1.0)
	_ellipse(Vector2(mx, 90), 9.0, 4.5, mc)
	draw_rect(Rect2(mx + 6, 84, 3, 5), mc)
	draw_rect(Rect2(mx + 8, 83, 5, 3), mc)
	draw_rect(Rect2(mx + 5, 80, 6, 1), Color("#5a4a3a"))
	draw_rect(Rect2(mx + 5, 79, 1, 2), Color("#5a4a3a"))
	draw_rect(Rect2(mx + 10, 79, 1, 2), Color("#5a4a3a"))
	draw_rect(Rect2(mx - 6 + step, 93, 2, 6), mc)
	draw_rect(Rect2(mx + 4 - step, 93, 2, 6), mc)
	# near trees: spruce, birch and golden larch
	for tr in [[10.0, 0], [42.0, 1], [70.0, 2], [188.0, 2], [214.0, 1], [244.0, 0]]:
		var tx: float = tr[0]
		var kind: int = tr[1]
		match kind:
			0:
				draw_rect(Rect2(tx - 2, 60, 4, 50), Color("#3a2a20"))
				for j in 6:
					var w := 6.0 + j * 3.0
					var yb := 30.0 + j * 13.0
					_poly([Vector2(tx - w, yb + 10), Vector2(tx, yb - 4), Vector2(tx + w, yb + 10)], Color("#1a3428") if j % 2 == 0 else Color("#1e3a2c"))
			1:
				draw_rect(Rect2(tx - 2, 20, 4, 90), Color("#e8e4dc"))
				for j in 8:
					draw_rect(Rect2(tx - 2 + (j % 2) * 2, 26 + j * 10, 2, 1), Color("#2a2a2a"))
				for j in 6:
					var lx := tx + float((j * 11) % 20) - 10.0
					draw_circle(Vector2(lx + roundf(sin(t * 1.5 + j) * 1.0), 20.0 + float((j * 7) % 24)), 6.0, Color("#c8b040") if j % 2 == 0 else Color("#a8a040"))
			2:
				draw_rect(Rect2(tx - 1, 40, 3, 70), Color("#5a3a24"))
				for j in 6:
					var w := 4.0 + j * 2.5
					var yb := 36.0 + j * 11.0
					_poly([Vector2(tx - w, yb + 8), Vector2(tx, yb - 4), Vector2(tx + w, yb + 8)], Color("#e0a030") if j % 2 == 0 else Color("#d08a28"))
	# mossy forest floor with lichen and berries
	_floor([["#4a5a3a", 6], ["#465638", 8], ["#425236", 10], ["#3e4e34", 12], ["#3a4a32", 14], ["#364630", 30]])
	for i in 30:
		var gx := float((i * 59) % W)
		var gy := 104.0 + float((i * 31) % 72)
		draw_rect(Rect2(gx, gy, 3, 1), Color("#a0b088") if i % 3 == 0 else Color("#5a6a44"))
	for b in [[30.0, 126.0], [36.0, 128.0], [214.0, 130.0], [222.0, 128.0], [120.0, 172.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		_ellipse(Vector2(bx, by), 5.0, 3.0, Color("#2a5a30"))
		for k in 3:
			draw_rect(Rect2(bx - 2 + k * 2, by - 1 + (k % 2), 1, 1), Color("#e02030"))
	# a fallen log with mushrooms
	draw_rect(Rect2(96, 112, 40, 6), Color("#5a4030"))
	draw_circle(Vector2(96, 115), 3.0, Color("#8a6a4a"))
	draw_circle(Vector2(96, 115), 1.5, Color("#5a4030"))
	for k in 3:
		_ellipse(Vector2(104 + k * 10, 112), 2.5, 1.2, Color("#c08040"))
	# falling larch needles and drifting mist
	_falling(12, [Color("#e0a030"), Color("#c8b040")], 175.0)
	for i in 6:
		var fx := fmod(i * 47.0 + t * (4.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 96.0 + float((i * 19) % 70)), 36.0, 4.0, Color(0.85, 0.85, 0.9, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.6, 0.5, 0.06))


# ---------------------------------------------------------------- UI

func _draw_ui() -> void:
	var L := ui_layer
	# caption + key help
	L.draw_rect(Rect2(0, 0, W, 20), Color(0, 0, 0.1, 0.45))
	_text(L, caption, Vector2(4, 3), 1, Color(1, 0.95, 0.7))
	var st: String = "B:" + ("MIX " if _stage_mode() == "mix" else "") + STAGE_NAMES[stage]
	_text(L, st, Vector2(W - 3 - st.length() * 4, 3), 1, Color(0.75, 0.8, 0.95))
	_text(L, "1-9 SCENE 0 RAND E FOE:" + _enemy_mode().to_upper() + " P YOU:" + _player_mode().to_upper()
		+ " R REDO TAB SLOW" + (" ON" if slow else ""), Vector2(4, 12), 1, Color(0.75, 0.8, 0.95))
	# stat windows
	_window(L, enemy, Rect2(2, PANEL_Y + 2, 124, 52), Color("#702030"), Color("#e07070"))
	_window(L, player, Rect2(130, PANEL_Y + 2, 124, 52), Color("#203a78"), Color("#80a8f0"))
	if banner_t > 0.0 and fmod(banner_t, 0.25) > 0.06:
		var bw := banner.length() * 8 - 2
		_text(L, banner, Vector2(roundf((W - bw) * 0.5), 60), 2, Color(1, 0.9, 0.4), true)
	if fade > 0.0:
		L.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(0, 0, 0, fade))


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
	# DMG is what a plain hit does to the current foe, after their DEF
	var foe: Fighter = player if f == enemy else enemy
	_text(L, "HIT%3d DMG%3d CRT%3d" % [_hit_chance(f, foe), _hit_dmg(f, foe), f.crt], Vector2(x, y + 36), 1, Color(0.85, 0.9, 1.0))


# Skill list, right-aligned. Up to 3 skills go on the name row; the 4th and
# later go on the weapon row below. A top-row skill also moves down if the
# row would run into the name. Each label flashes while its skill procs.
const SKILLS_TOP_ROW := 3

func _draw_skills(L: CanvasItem, f: Fighter, r: Rect2, x: float, y: float) -> void:
	var keys: Array = f.skills.keys()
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
		if f.proc_t > 0.0 and f.proc_name == k:
			sc = SKILL_COLORS[k] if fmod(f.proc_t, 0.2) > 0.07 else Color.WHITE
		_text(L, label, Vector2(sx, y), 1, sc)
		sx -= 4


# 3x5 pixel font
const FONT := {
	"0": "111101101101111", "1": "010110010010111", "2": "111001111100111", "3": "111001111001111",
	"4": "101101111001001", "5": "111100111001111", "6": "111100111101111", "7": "111001001010010",
	"8": "111101111101111", "9": "111101111001111",
	"A": "010101111101101", "B": "110101110101110", "C": "011100100100011", "D": "110101101101110",
	"E": "111100110100111", "F": "111100110100100", "G": "011100101101011", "H": "101101111101101",
	"I": "111010010010111", "J": "001001001101010", "K": "101101110101101", "L": "100100100100111",
	"M": "101111111101101", "N": "110101101101101", "O": "010101101101010", "P": "110101110100100",
	"Q": "010101101110011", "R": "110101110101101", "S": "011100010001110", "T": "111010010010010",
	"U": "101101101101111", "V": "101101101101010", "W": "101101111111101", "X": "101101010101101",
	"Y": "101101010010010", "Z": "111001010100111",
	"-": "000000111000000", ":": "000010000010000", "/": "001001010100100", "!": "010010010000010",
	".": "000000000000010",
}


func _text(ci: CanvasItem, s: String, pos: Vector2, sc: int, col: Color, outline: bool = false) -> void:
	if outline:
		var oc := Color(0.05, 0.03, 0.1, col.a)
		for o in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)]:
			_text(ci, s, pos + o, sc, oc)
	var x := pos.x
	for ch in s:
		var g: String = FONT.get(ch, "")
		for i in g.length():
			if g[i] == "1":
				ci.draw_rect(Rect2(x + (i % 3) * sc, pos.y + int(i / 3.0) * sc, sc, sc), col)
		x += 4 * sc
