extends "res://scripts/battle/looks.gd"
## Battle backdrops: one _bg_* painter per stage, plus SKY and STAGE_NAMES.
## Other times of day and weathers for them live in looks.gd.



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
	"hauntedlighthouse": "HAUNTED LIGHTHOUSE", "skyport": "SKY PIRATE PORT", "coralpalace": "CORAL PALACE", "ropebridge": "ROPE BRIDGE", "farmtown": "FARM TOWN", "taiga": "TAIGA WOODS", "labyrinth": "MINOTAUR LABYRINTH", "icecave": "ICE CAVE", "burningtown": "BURNING TOWN", "sunkentemple": "SUNKEN TEMPLE", "tentaclepit": "TENTACLE PIT", "warroom": "WAR ROOM", "ghoulwastes": "GHOUL WASTES", "necropolis": "NECROPOLIS",
	"ninjavillage": "NINJA VILLAGE", "backrooms": "BACKROOMS", "stonebridge": "GREAT STONE BRIDGE", "stream": "STREAM", "northpole": "NORTH POLE WORKSHOP", "christmasplaza": "CHRISTMAS PLAZA", "candymountain": "CANDY MOUNTAIN",
	"cathedralsquare": "CATHEDRAL SQUARE", "ritualchamber": "RITUAL CHAMBER", "duelinghall": "DUELING HALL", "foggylake": "FOGGY LAKE", "savannah": "SAVANNAH",
	"islandturtle": "ISLAND TURTLE", "steppe": "STEPPE", "demoncastle": "DEMON LORD'S CASTLE", "bonfire": "BONFIRE",
	"canalcity": "CANAL CITY", "highlands": "HIGHLANDS", "underworldfreeze": "UNDERWORLD FREEZE", "cagematch": "CAGE MATCH", "festival": "FESTIVAL",
	"bullring": "BULLRING", "foxshrine": "FOX SHRINE PATH", "aztectemple": "TEMPLE SUMMIT", "alamut": "MOUNTAIN FORTRESS", "kraal": "KRAAL AT DUSK", "oniisland": "ONI ISLAND", "legioncamp": "LEGION CAMP", "mountainpass": "MOUNTAIN PASS",
	"marae": "VOLCANIC SHORE MARAE", "courtgarden": "COURT GARDEN", "ballroom": "EMBASSY BALLROOM", "prisonyard": "PRISON YARD", "nightclub": "NIGHTCLUB", "rooftops": "ROOFTOPS", "chapelyard": "CHAPEL YARD",
	"mamlukcitadel": "MAMLUK CITADEL", "forge": "BLACKSMITH'S FORGE", "manorkitchen": "MANOR KITCHEN", "tengupeak": "TENGU PEAK", "eldertree": "ELDER TREE HEART", "snowglobe": "SNOW GLOBE", "mirrorhall": "MIRROR HALL",
	"magitekfoundry": "MAGITEK FOUNDRY", "courthouse": "COURTHOUSE", "greatwall": "GREAT WALL", "treasurevault": "TREASURE VAULT", "caldera": "CALDERA", "cloudsea": "SEA OF CLOUDS", "searock": "SEA OUTCROPPING", "favela": "FAVELA",
	"toybox": "TOY BOX", "dungeonpunk": "DUNGEONPUNK CITY", "theater": "THEATER", "escher": "ESCHER HOUSE", "spiderparlor": "SPIDER PARLOR",
	"alchemylab": "ALCHEMIST LAB", "gorgongarden": "GORGON GARDEN", "prehistoric": "PREHISTORIC VALLEY", "angkor": "ANGKOR RUINS", "riceterraces": "RICE TERRACES", "giantchess": "GIANT CHESSBOARD", "museum": "MUSEUM AT NIGHT", "mix": "MIX"}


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
		"labyrinth": _bg_labyrinth()
		"icecave": _bg_icecave()
		"burningtown": _bg_burningtown()
		"sunkentemple": _bg_sunkentemple()
		"tentaclepit": _bg_tentaclepit()
		"warroom": _bg_warroom()
		"ghoulwastes": _bg_ghoulwastes()
		"necropolis": _bg_necropolis()
		"ninjavillage": _bg_ninjavillage()
		"backrooms": _bg_backrooms()
		"stonebridge": _bg_stonebridge()
		"stream": _bg_stream()
		"northpole": _bg_northpole()
		"christmasplaza": _bg_christmasplaza()
		"candymountain": _bg_candymountain()
		"cathedralsquare": _bg_cathedralsquare()
		"ritualchamber": _bg_ritualchamber()
		"duelinghall": _bg_duelinghall()
		"foggylake": _bg_foggylake()
		"savannah": _bg_savannah()
		"islandturtle": _bg_islandturtle()
		"steppe": _bg_steppe()
		"demoncastle": _bg_demoncastle()
		"bonfire": _bg_bonfire()
		"canalcity": _bg_canalcity()
		"highlands": _bg_highlands()
		"underworldfreeze": _bg_underworldfreeze()
		"cagematch": _bg_cagematch()
		"festival": _bg_festival()
		"bullring": _bg_bullring()
		"foxshrine": _bg_foxshrine()
		"aztectemple": _bg_aztectemple()
		"alamut": _bg_alamut()
		"kraal": _bg_kraal()
		"oniisland": _bg_oniisland()
		"legioncamp": _bg_legioncamp()
		"mountainpass": _bg_mountainpass()
		"marae": _bg_marae()
		"courtgarden": _bg_courtgarden()
		"ballroom": _bg_ballroom()
		"prisonyard": _bg_prisonyard()
		"nightclub": _bg_nightclub()
		"rooftops": _bg_rooftops()
		"chapelyard": _bg_chapelyard()
		"mamlukcitadel": _bg_mamlukcitadel()
		"forge": _bg_forge()
		"manorkitchen": _bg_manorkitchen()
		"tengupeak": _bg_tengupeak()
		"eldertree": _bg_eldertree()
		"snowglobe": _bg_snowglobe()
		"mirrorhall": _bg_mirrorhall()
		"magitekfoundry": _bg_magitekfoundry()
		"courthouse": _bg_courthouse()
		"greatwall": _bg_greatwall()
		"treasurevault": _bg_treasurevault()
		"caldera": _bg_caldera()
		"cloudsea": _bg_cloudsea()
		"searock": _bg_searock()
		"favela": _bg_favela()
		"toybox": _bg_toybox()
		"dungeonpunk": _bg_dungeonpunk()
		"theater": _bg_theater()
		"escher": _bg_escher()
		"spiderparlor": _bg_spiderparlor()
		"alchemylab": _bg_alchemylab()
		"gorgongarden": _bg_gorgongarden()
		"prehistoric": _bg_prehistoric()
		"angkor": _bg_angkor()
		"riceterraces": _bg_riceterraces()
		"giantchess": _bg_giantchess()
		"museum": _bg_museum()
		_: _bg_plains()
	if dim > 0.0:
		draw_rect(Rect2(-8, -8, W + 16, H + 16), _em(Color(DIM_COLOR, dim)))


## Horizontal bands from the top of the screen, a checker dither on each seam.
func _sky(cols: Array) -> void:
	if look != "day":
		_look_sky()
		return
	for i in cols.size():
		var y0 := -8.0 if i == 0 else i * 12.0
		var y1 := i * 12.0 + 12.0
		if i == cols.size() - 1:
			y1 = maxf(y1, 100.0)  # the last band reaches the ground
		draw_rect(Rect2(-8, y0, W + 16, y1 - y0), Color(cols[i]))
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
	if look == "rain":
		return  # _look_sky() has covered the sky already
	if look != "day":
		lit = _em(Color(LOOKS[look]["cloud"][0]))
		shade = _em(Color(LOOKS[look]["cloud"][1]))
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
		Vector2(140, 76), Vector2(180, 64), Vector2(220, 80), Vector2(264, 66), Vector2(264, 100)], _snowy(Color("#6a7fb8"), 0.35))
	_poly([Vector2(-8, 104), Vector2(-8, 90), Vector2(40, 84), Vector2(90, 92), Vector2(150, 82),
		Vector2(210, 90), Vector2(264, 86), Vector2(264, 104)], _snowy(Color("#3f7a4c"), 0.7))
	_floor(FIELD)
	_snowfield()
	for i in 34:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 37) % 58)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e6a26"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#2e6a26"), 1.0)
	_fireflies()
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.72, 0.7, 0.4, 0.35))


# ---- desert: hot sky, a white sun, mesas, rolling dunes, wind-blown sand

func _bg_desert() -> void:
	_sky(["#d8804e", "#e09058", "#e8a064", "#eeb072", "#f2c082", "#f4cc92", "#f6d8a2", "#f8e2b2"])
	if look == "day":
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
	if look == "night":
		# somebody's campfire, out among the dunes
		_ellipse(Vector2(128, 107), 22.0, 4.0, _em(Color(1, 0.55, 0.2, 0.12)))
		draw_line(Vector2(122, 107), Vector2(134, 105), Color("#5a3a20"), 2.0)
		draw_line(Vector2(122, 105), Vector2(134, 107), Color("#6a4628"), 2.0)
		_fire(128.0, 105.0, 10.0)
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
	_campfire(128.0, 108.0, 12.0)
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
		if look == "snow":
			_ellipse(Vector2(x - 1, y - 7), 7.0, 2.5, _em(Color("#e6edf8")))
	_floor([["#5e8e3c", 6], ["#568438", 8], ["#4e7a34", 10], ["#466e30", 12], ["#3e642a", 14], ["#365826", 30]])
	_snowfield()
	_campfire(138.0, 109.0, 12.0)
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
	for f in ([] if look == "snow" else [[60, 112], [196, 118], [16, 134], [244, 140], [100, 170]]):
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
	# swaying light shafts: sun by day, moon by night
	for i in (3 if _fair() or look == "night" else 0):
		var lx := 60.0 + i * 70.0 + sin(t * 0.6 + i * 2.0) * 4.0
		_poly([Vector2(lx, 10), Vector2(lx + 12, 10), Vector2(lx + 44, 150), Vector2(lx + 22, 150)], Color(1, 0.98, 0.7, 0.07) if _fair() else _em(Color(0.7, 0.8, 1.0, 0.05)))
	# falling leaves
	_fireflies()
	_night_eyes([Vector2(40, 93), Vector2(206, 95)])
	for i in (0 if look == "snow" else 10):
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
			if look != "rain" and sin(t * 9.0 + i * 1.7 + row * 2.3) > 0.6:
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
	if look == "night":
		for tx: float in [10.0, 65.0, 128.0, 193.0, 246.0]:
			_torch(tx, 72.0)
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#6a5440"))
	_floor([["#e4cc94", 6], ["#dcc48a", 8], ["#d4ba80", 10], ["#ccb076", 12], ["#c2a66c", 14], ["#b89c62", 30]])
	if look == "night":
		for tx: float in [10.0, 65.0, 128.0, 193.0, 246.0]:
			_light_pool(tx, 106.0, 26.0)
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
	if look == "night":
		# lanterns on every other post
		for px: float in [20.0, 112.0, 204.0]:
			_glow(Vector2(px, 122), 12.0)
			draw_rect(Rect2(px - 3, 117, 7, 8), Color("#2a2a30"))
			draw_rect(Rect2(px - 2, 118, 5, 6), _em(Color("#ffd880")))
			_light_pool(px, 147.0, 22.0)
	# birds over the canyon
	for i in (3 if _fair() else 0):
		var bx := fmod(i * 90.0 + t * (12.0 + i * 3.0), W + 40.0) - 20.0
		var by := 30.0 + i * 12.0 + sin(t * 1.5 + i) * 3.0
		var wf := 1.0 if sin(t * 10.0 + i * 2.0) > 0.0 else -1.0
		draw_line(Vector2(bx - 3, by - wf), Vector2(bx, by), Color("#303848"), 1.0)
		draw_line(Vector2(bx, by), Vector2(bx + 3, by - wf), Color("#303848"), 1.0)


# ---- swamp: murky water, dead trees with moss, fog, lily pads, fireflies

func _bg_swamp() -> void:
	_sky(["#44523e", "#4c5a46", "#54624c", "#5c6a52", "#647258", "#6c7a5e", "#748262", "#7c8a66"])
	if look == "day":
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
	_night_eyes([Vector2(66, 97), Vector2(194, 98)])
	for i in (0 if look == "rain" else 12):
		var on := sin(t * 3.0 + i * 1.9)
		if on > 0.2:
			var fx2 := float((i * 59) % W) + sin(t * 0.8 + i) * 8.0
			var fy := 70.0 + float((i * 29) % 80) + cos(t * 1.1 + i) * 5.0
			draw_circle(Vector2(fx2, fy), 2.5, _em(Color(0.8, 1.0, 0.4, 0.15 * on)))
			draw_rect(Rect2(roundf(fx2), roundf(fy), 1, 1), _em(Color(0.9, 1.0, 0.5, on)))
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
		for i in range(-13, 13):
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
	draw_circle(Vector2(128, 40), 3.0, Color("#e8e0c0") if _fair() else _em(Color("#ffe6a0")))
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
	_snowfield()
	if look == "night":
		# street lamps, each in its pool of light
		for lx: float in [72.0, 190.0]:
			_ellipse(Vector2(lx, 106), 26.0, 5.0, _em(Color(1, 0.72, 0.35, 0.13)))
			draw_rect(Rect2(lx - 1, 70, 2, 35), Color("#3a3a44"))
			draw_rect(Rect2(lx - 3, 103, 6, 3), Color("#3a3a44"))
			draw_circle(Vector2(lx, 66), 11.0, _em(Color(1, 0.75, 0.35, 0.14)))
			draw_rect(Rect2(lx - 3, 62, 6, 8), _em(Color("#ffd880")))
			draw_rect(Rect2(lx - 4, 60, 8, 2), Color("#3a3a44"))
	# barrels and crates by the doors
	for bx in [30.0, 230.0]:
		draw_rect(Rect2(bx - 5, 92, 10, 11), Color("#8a5a30"))
		draw_rect(Rect2(bx - 5, 94, 10, 1), Color("#4a4a50"))
		draw_rect(Rect2(bx - 5, 100, 10, 1), Color("#4a4a50"))
		draw_rect(Rect2(bx - 4, 92, 2, 11), Color("#a87444"))
		_ledge_snow(bx - 5, 92, 10)
	draw_rect(Rect2(140, 94, 10, 9), Color("#a07a48"))
	draw_line(Vector2(140, 94), Vector2(150, 103), Color("#6a4c2c"), 1.0)
	draw_line(Vector2(150, 94), Vector2(140, 103), Color("#6a4c2c"), 1.0)
	_ledge_snow(140, 94, 10)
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
		_window_pane(Rect2(wx, top + h * 0.16, 6, 7), win, i * 3 + k)
		draw_rect(Rect2(wx + 2.5, top + h * 0.16, 1, 7), beam)
	var dx := x + w * 0.5 - 4
	draw_rect(Rect2(dx - 1, 100 - 15, 10, 15), beam)
	draw_rect(Rect2(dx, 100 - 14, 8, 14), Color("#7a4a2a"))
	draw_rect(Rect2(dx + 6, 100 - 7, 1, 1), Color("#e0c060"))
	if i % 2 == 1:
		_window_pane(Rect2(x + 3, 100 - 12, 6, 6), win, i * 5 + 1)
		draw_rect(Rect2(x + 2, 100 - 6, 8, 2), Color("#6a8a3a"))
		draw_rect(Rect2(x + 3, 100 - 7, 1, 1), Color("#e05050"))
		draw_rect(Rect2(x + 6, 100 - 7, 1, 1), Color("#f0e060"))


# ---- beach: open sea, rolling surf, palms, shells, gulls

func _bg_beach() -> void:
	_sky(["#2e78d0", "#3a86d8", "#4892de", "#58a0e4", "#6aaee8", "#7ebcec", "#94caf0", "#aad6f2"])
	_clouds(Color("#ffffff"), Color("#cfe0f4"))
	if look == "day":
		draw_circle(Vector2(56, 26), 16.0, Color(1, 1, 0.85, 0.3))
		draw_circle(Vector2(56, 26), 11.0, Color("#fffbe0"))
	_ocean(68.0, 0.0)
	_light_path(69.0, 16)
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
	if look == "night":
		# a driftwood fire at the top of the beach
		_ellipse(Vector2(212, 112), 24.0, 4.0, _em(Color(1, 0.55, 0.2, 0.14)))
		draw_line(Vector2(205, 112), Vector2(219, 110), Color("#6a4a30"), 2.0)
		draw_line(Vector2(205, 110), Vector2(219, 112), Color("#7a583a"), 2.0)
		_fire(212.0, 110.0, 12.0)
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
	if not _fair():
		return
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
	_light_path(61.0 + bob, 10)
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
	if look == "night" or look == "fog":
		# lanterns slung from the yard, swinging with the roll
		_lantern(92.0, 40.0, 12.0)
		_lantern(164.0, 40.0, 12.0)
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
	draw_rect(Rect2(116, 66, 24, 36), _sky_hole(Color("#8ab0d8")))
	draw_circle(Vector2(128, 66), 12.0, _sky_hole(Color("#8ab0d8")))
	draw_rect(Rect2(116, 84, 24, 18), _snowy(Color("#6a9a5a")))
	draw_arc(Vector2(128, 66), 13.0, PI, TAU, 16, Color("#245a2c"), 2.0)
	# topiaries
	for tp in [[24.0, "cone"], [76.0, "ball"], [180.0, "ball"], [232.0, "cone"]]:
		var tx: float = tp[0]
		draw_rect(Rect2(tx - 7, 92, 14, 10), Color("#b07050"))
		draw_rect(Rect2(tx - 8, 90, 16, 3), Color("#c88a68"))
		_ledge_snow(tx - 8, 90, 16)
		if tp[1] == "cone":
			_poly([Vector2(tx - 10, 90), Vector2(tx, 50), Vector2(tx + 10, 90)], Color("#2a6030"))
			_poly([Vector2(tx - 10, 90), Vector2(tx, 50), Vector2(tx - 3, 90)], Color("#3a7a3e"))
			if look == "snow":
				_poly([Vector2(tx - 4, 66), Vector2(tx, 49), Vector2(tx + 4, 66), Vector2(tx, 62)], _em(Color("#eef3fb")))
		else:
			draw_rect(Rect2(tx - 1, 76, 2, 14), Color("#5a3e28"))
			draw_circle(Vector2(tx, 82), 7.0, Color("#2a6030"))
			draw_circle(Vector2(tx, 66), 10.0, Color("#2a6030"))
			draw_circle(Vector2(tx - 3, 63), 5.0, Color("#3a7a3e"))
			draw_circle(Vector2(tx - 2, 80), 3.0, Color("#3a7a3e"))
			if look == "snow":
				_ellipse(Vector2(tx, 58.5), 8.0, 3.0, _em(Color("#eef3fb")))
				_ellipse(Vector2(tx, 77), 5.5, 2.0, _em(Color("#eef3fb")))
	# lawn borders and gravel path
	_floor([["#5aa048", 6], ["#d8ccae", 8], ["#d2c6a6", 10], ["#ccbe9e", 12], ["#c4b694", 14], ["#5a9a44", 30]])
	draw_rect(Rect2(-8, 106, W + 16, 1), Color("#4a7a3a"))
	draw_rect(Rect2(-8, 150, W + 16, 1), Color("#b0a284"))
	draw_rect(Rect2(-8, 151, W + 16, 2), Color("#4a8a3a"))
	for i in 50:
		var gx := float((i * 53) % W)
		var gy := 108.0 + float((i * 31) % 42)
		draw_rect(Rect2(gx, gy, 1, 1), Color("#a89a7c") if i % 2 == 0 else Color("#eee4cc"))
	_snowfield()
	# flower beds along the back and front edges
	var fc := [Color("#e04858"), Color("#f0d040"), Color("#f0f0f0"), Color("#d060c0")]
	for i in (0 if look == "snow" else 40):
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
	if look == "night":
		# lamps either side of the fountain
		for lx: float in [100.0, 156.0]:
			_light_pool(lx, 108.0, 24.0)
			draw_rect(Rect2(lx - 1, 84, 2, 24), Color("#3a3a44"))
			_glow(Vector2(lx, 80), 11.0)
			draw_circle(Vector2(lx, 80), 3.5, _em(Color("#ffe0a0")))
	_fireflies(110.0)
	# butterflies
	for i in (3 if _fair() else 0):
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
	draw_circle(Vector2(x, y), 14.0 + fl, _em(Color(1, 0.6, 0.2, 0.12)))
	draw_rect(Rect2(x - 2, y + 4, 4, 6), Color("#3a2a20"))
	draw_rect(Rect2(x - 3, y + 3, 6, 2), Color("#6a5a50"))
	draw_circle(Vector2(x, y - fl * 0.5), 3.0 + fl * 0.5, _em(Color("#f08030")))
	draw_circle(Vector2(x, y + 1), 1.8, _em(Color("#ffe080")))


func _lantern(x: float, top: float, ln: float) -> void:
	var sw := sin(t * 1.3 + x) * 2.0
	var p := Vector2(x + sw, top + ln)
	draw_line(Vector2(x, top), p, Color("#3a2a20"), 1.0)
	var fl := sin(t * 19.0 + x) * 0.5
	draw_circle(p + Vector2(0, 5), 13.0 + fl, _em(Color(1, 0.75, 0.35, 0.10)))
	draw_rect(Rect2(p.x - 3, p.y, 6, 2), Color("#2a2a30"))
	draw_rect(Rect2(p.x - 3, p.y + 2, 6, 7), _em(Color("#ffd070")))
	draw_rect(Rect2(p.x - 3, p.y + 2, 1, 7), Color("#2a2a30"))
	draw_rect(Rect2(p.x + 2, p.y + 2, 1, 7), Color("#2a2a30"))
	draw_rect(Rect2(p.x - 3, p.y + 9, 6, 1), Color("#2a2a30"))


## A soft patch of lamplight lying on the ground.
func _light_pool(x: float, y: float, rx: float) -> void:
	_ellipse(Vector2(x, y), rx, rx * 0.18, _em(Color(1, 0.65, 0.3, 0.13)))


## A small fire on two crossed logs, lit only at night.
func _campfire(x: float, y: float, h: float) -> void:
	if look != "night":
		return
	_light_pool(x, y, h * 2.2)
	draw_line(Vector2(x - 6, y), Vector2(x + 6, y - 2), Color("#5a3a20"), 2.0)
	draw_line(Vector2(x - 6, y - 2), Vector2(x + 6, y), Color("#6a4628"), 2.0)
	_fire(x, y - 2, h)


## Pairs of eyes watching from the dark, blinking now and then. Night only.
func _night_eyes(at: Array) -> void:
	if look != "night":
		return
	for i in at.size():
		var p: Vector2 = at[i]
		if fmod(t + i * 1.7, 4.0 + i) < 0.18:
			continue
		for dx: float in [-2.0, 2.0]:
			draw_rect(Rect2(p.x + dx, p.y, 1, 1), _em(Color("#f4e45a")))
			draw_rect(Rect2(p.x + dx - 1, p.y - 1, 3, 3), _em(Color(0.95, 0.9, 0.3, 0.2)))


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
	if look == "night":
		# something still burns in the shrine
		_glow(Vector2(128, 41), 12.0)
		draw_rect(Rect2(125, 37, 6, 7), _em(Color("#ffc060").lerp(Color("#f09040"), 0.5 + 0.5 * sin(t * 7.0))))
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
	_fireflies()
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
			draw_circle(Vector2(cx + j * 8.0, 16.0 + i * 10.0), 6.0 - absf(j - 1) * 1.5, Color("#f4f8ff") if look == "day" else _em(Color(LOOKS[look]["cloud"][0])))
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
	draw_rect(Rect2(19, 92, 2, 6), _em(Color(0.5, 0.9, 1.0, 0.5 + gl * 0.5)))
	draw_circle(Vector2(20, 95), 6.0, _em(Color(0.5, 0.9, 1.0, 0.1 * gl)))
	# wind streaks
	for i in 6:
		var wx := fmod(i * 53.0 + t * 90.0, W + 60.0) - 30.0
		var wy := 20.0 + float((i * 29) % 70)
		draw_line(Vector2(wx, wy), Vector2(wx + 14, wy), Color(1, 1, 1, 0.35), 1.0)
	_fireflies(104.0)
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
	_snowfield()
	for i in (0 if look == "snow" else 36):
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
	draw_rect(Rect2(lx0 - 3, 74, 6, 5), _em(Color(1.0, 0.85, 0.5, gl)))
	if look != "snow":  # a halo against the sky would gather snow
		draw_circle(Vector2(lx0, 76), 10.0, _em(Color(1, 0.85, 0.5, 0.12)))
	if not _fair() and look != "snow":
		_glow(Vector2(lx0, 76), 18.0, 0.12)
	if look == "night":
		_light_pool(lx0, 103.0, 28.0)
	_poly([Vector2(lx0 - 10, 72), Vector2(lx0, 64), Vector2(lx0 + 10, 72)], _snowy(Color("#9a9a94"), 0.9))
	# near stalks framing the scene
	for nb in [[6.0, 5.0], [20.0, 4.0], [240.0, 5.0], [252.0, 4.0]]:
		_bamboo(nb[0], 130.0, -8.0, nb[1], Color("#3e7a3a"), nb[0])
	_fireflies()
	_falling(0 if look == "snow" else 10, [Color("#9ab060"), Color("#c8c070")], 175.0)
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
	_peak(128.0, 30.0, 74.0, 100.0, Color("#8a9ac8"), Color("#7a88b8"), Color("#f4f6ff"))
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
	if look == "night" or look == "dusk":
		# paper lanterns hung under the gate
		for lx: float in [121.0, 134.0]:
			draw_circle(Vector2(lx, 88), 8.0, _em(Color(1, 0.7, 0.35, 0.16)))
			draw_rect(Rect2(lx - 1, 82, 1, 3), Color("#2a1a1a"))
			draw_rect(Rect2(lx - 3, 85, 5, 6), _em(Color("#ffc878")))
			draw_rect(Rect2(lx - 3, 85, 5, 1), _em(Color("#c84030")))
			draw_rect(Rect2(lx - 3, 90, 5, 1), _em(Color("#c84030")))
	_floor([["#8ac070", 6], ["#80b668", 8], ["#76aa60", 10], ["#6c9e58", 12], ["#629250", 14], ["#588648", 30]])
	for i in 50:
		var px := floorf(fmod(i * 0.7549, 1.0) * W)
		var py := 104.0 + floorf(fmod(i * 0.5698, 1.0) * 62.0)
		draw_rect(Rect2(px, py, 2, 1), pinks[i % 4])
	if look == "night":
		# stone lanterns lighting the path
		for lx: float in [44.0, 212.0]:
			_ellipse(Vector2(lx, 112), 22.0, 4.0, _em(Color(1, 0.7, 0.35, 0.13)))
			draw_circle(Vector2(lx, 101), 11.0, _em(Color(1, 0.7, 0.35, 0.13)))
			draw_rect(Rect2(lx - 4, 109, 8, 3), Color("#8a8a90"))
			draw_rect(Rect2(lx - 1, 104, 3, 5), Color("#a0a0a6"))
			draw_rect(Rect2(lx - 3, 98, 7, 6), Color("#8a8a90"))
			draw_rect(Rect2(lx - 2, 99, 5, 4), _em(Color("#ffd080")))
			_poly([Vector2(lx - 7, 98), Vector2(lx, 93), Vector2(lx + 7, 98)], Color("#a0a0a6"))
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
		if look == "night":
			# carved, with a candle inside
			_glow(Vector2(pk[0], pk[1]), 13.0)
			var lit := _em(Color("#ffd050").lerp(Color("#ff9a30"), 0.5 + 0.5 * sin(t * 9.0 + pk[0])))
			draw_rect(Rect2(pk[0] - 3, pk[1] - 2, 2, 2), lit)
			draw_rect(Rect2(pk[0] + 1, pk[1] - 2, 2, 2), lit)
			draw_rect(Rect2(pk[0] - 3, pk[1] + 1, 6, 1), lit)
			draw_rect(Rect2(pk[0] - 2, pk[1] + 2, 1, 1), lit)
			draw_rect(Rect2(pk[0] + 1, pk[1] + 2, 1, 1), lit)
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
	if look == "night":
		# lamps slung under the envelope
		for lx: float in [48.0, 208.0]:
			_lantern(lx, 30.0, 14.0)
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
	if look == "day":
		draw_circle(Vector2(70, 80), 22.0, Color(1, 0.85, 0.5, 0.25))
		draw_circle(Vector2(70, 80), 14.0, Color("#fff0c0"))
	_clouds(Color("#fce0c0"), Color("#d8a898"))
	_poly([Vector2(-8, 100), Vector2(-8, 86), Vector2(60, 82), Vector2(130, 88), Vector2(200, 80), Vector2(264, 86), Vector2(264, 100)], Color("#8a8a5a"))
	# farmhouse and windmill on the horizon
	draw_rect(Rect2(150, 74, 18, 12), Color("#c87a5a"))
	_poly([Vector2(148, 75), Vector2(159, 66), Vector2(170, 75)], Color("#6a3a2a"))
	draw_rect(Rect2(156, 79, 4, 7), Color("#4a2a1a"))
	if not _fair():
		_window_pane(Rect2(151, 78, 3, 3), Color("#4a2a1a"), 1)
		_window_pane(Rect2(163, 78, 3, 3), Color("#4a2a1a"), 1)
	var mx := 200.0
	_poly([Vector2(mx - 7, 86), Vector2(mx - 4, 58), Vector2(mx + 4, 58), Vector2(mx + 7, 86)], Color("#e8dcc0"))
	_poly([Vector2(mx - 5, 59), Vector2(mx, 52), Vector2(mx + 5, 59)], Color("#8a4a30"))
	draw_rect(Rect2(mx - 2, 78, 4, 8), Color("#6a4a30"))
	if not _fair():
		_window_pane(Rect2(mx - 1, 68, 3, 4), Color("#6a4a30"), 1)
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
	_fireflies(96.0)
	_gulls(Color("#3a2a3a"))


# ---- pyramids: great tombs in the dunes, an obelisk, a small oasis

func _bg_pyramid() -> void:
	_sky(["#3a7ac8", "#4a88cc", "#5c96d0", "#70a4d2", "#86b0d0", "#9cbcca", "#b4c6c0", "#cccab4"])
	if look == "day":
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
	_campfire(162.0, 109.0, 11.0)
	# heat shimmer along the horizon
	for i in (10 if look == "day" else 0):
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
	_poly([Vector2(-8, 100), Vector2(-8, 84), Vector2(50, 76), Vector2(110, 86), Vector2(170, 78), Vector2(230, 86), Vector2(264, 80), Vector2(264, 100)], _snowy(Color("#6a8ab0"), 0.4))
	_poly([Vector2(-8, 104), Vector2(-8, 92), Vector2(60, 88), Vector2(130, 94), Vector2(200, 88), Vector2(264, 92), Vector2(264, 104)], _snowy(Color("#4a8a4c"), 0.7))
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
	_snowfield()
	# lone oak
	_leafytree(214.0, 104.0, 56.0, Color("#5a3e28"), [_snowy(Color("#3e7a3a"), 0.5), _snowy(Color("#4a8a44"), 0.85), _snowy(Color("#2e6a30"), 0.65)])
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
	_ledge_snow(sx + 2, 80, 20)
	_ledge_snow(sx - 21, 89, 20)
	_ledge_snow(sx + 2, 97, 16)
	if look == "night" or look == "fog":
		# a lantern left burning on the signpost
		_glow(Vector2(sx + 0.5, 72), 13.0)
		draw_rect(Rect2(sx - 2, 68, 5, 8), Color("#2a2a30"))
		draw_rect(Rect2(sx - 1, 69, 3, 6), _em(Color("#ffd880")))
		_light_pool(sx, 107.0, 26.0)
	_fireflies()
	# a wayside cairn and a broken cart wheel
	for k in 3:
		_ellipse(Vector2(90, 104 - k * 3), 6.0 - k * 1.5, 2.0, Color("#9a9a9a").darkened(k * 0.08))
	draw_arc(Vector2(234, 128), 6.0, 0.0, TAU * 0.8, 14, Color("#6a4a2c"), 2.0)
	draw_line(Vector2(228, 128), Vector2(240, 128), Color("#6a4a2c"), 1.0)
	draw_line(Vector2(234, 122), Vector2(234, 134), Color("#6a4a2c"), 1.0)
	# butterflies
	for i in (2 if _fair() else 0):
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
		_window_pane(Rect2(x + 6, 100 - h + 18, 8, 8), Color("#2a2030"), int(w))
		_window_pane(Rect2(x + w - 14, 100 - h + 18, 8, 8), Color("#2a2030"), int(w) + 1)
		if label == "JAIL":
			for k in 3:
				draw_rect(Rect2(x + w - 13 + k * 3, 100 - h + 18, 1, 8), Color("#8a8a90"))
	# saloon swinging doors
	var sw := sin(t * 1.5) * 1.0
	draw_rect(Rect2(72, 80, 12, 12), Color("#1a1010") if _fair() else _em(Color("#ffc868")))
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
	if look == "night":
		# light spilling from the saloon, lamps on the porches
		_light_pool(78.0, 104.0, 34.0)
		for lx: float in [20.0, 140.0, 190.0]:
			_lantern(lx, 78.0, 3.0)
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
	if look != "rain":
		draw_arc(Vector2(tx, ty), 5.0, 0.0, TAU, 12, Color("#a8844a"), 1.0)
	for k in (0 if look == "rain" else 3):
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
	for i in (5 if _fair() or look == "night" else 0):
		var cx := fmod(i * 71.0 + t * (2.0 + i * 0.5), W + 80.0) - 40.0
		_ellipse(Vector2(cx, 16.0 + i * 9.0), 30.0, 6.0, Color(0.35, 0.35, 0.38, 0.6))
	_poly([Vector2(-8, 100), Vector2(-8, 82), Vector2(50, 76), Vector2(100, 84), Vector2(160, 74), Vector2(220, 84), Vector2(264, 78), Vector2(264, 100)], _snowy(Color("#5a5a5a"), 0.65))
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
	for k in (0 if look == "snow" else 4):
		var ph := fmod(t * 0.3 + k * 0.25, 1.0)
		draw_circle(Vector2(194 + ph * 14.0, 80 - ph * 40.0), 3.0 + ph * 7.0, Color(0.25, 0.25, 0.27, 0.5 * (1.0 - ph)))
	_deadtree(122.0, 98.0, 44.0, Color("#2e2a2a"), 3.0)
	_floor([["#6a6450", 6], ["#625c48", 8], ["#5a5442", 10], ["#524c3c", 12], ["#4a4436", 14], ["#423c30", 30]])
	_snowfield()
	_campfire(148.0, 108.0, 11.0)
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
	for i in (3 if _fair() else 0):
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
	_poly([Vector2(-8, 90), Vector2(40, 76), Vector2(90, 82), Vector2(150, 72), Vector2(210, 80), Vector2(264, 74), Vector2(264, 90)], _snowy(Color("#6a7aa0"), 0.5))
	draw_rect(Rect2(-8, 84, W + 16, 10), _snowy(Color("#5a7a5a")))
	draw_polyline(PackedVector2Array([Vector2(40, 94), Vector2(80, 88), Vector2(120, 90), Vector2(170, 86)]), Color("#a8c0e0"), 2.0)
	for k in 6:
		draw_rect(Rect2(186 + k * 5, 82 - (k % 3) * 2, 4, 4 + (k % 3) * 2), Color("#8a8aa0"))
		if look == "night":
			draw_rect(Rect2(187 + k * 5, 83 - (k % 3) * 2, 1, 1), _em(Color("#ffd070")))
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
		draw_circle(Vector2(tx, 50), 3.0, Color("#1a1620"))
		_window_pane(Rect2(tx - 3, 50, 6, 10), Color("#1a1620"), 1)
	# battlements behind the walkway
	draw_rect(Rect2(26, 88, 204, 14), Color("#8a8494"))
	draw_rect(Rect2(26, 88, 204, 2), Color("#a8a2b2"))
	for x in range(28, 228, 16):
		draw_rect(Rect2(x, 76, 10, 12), Color("#8a8494"))
		draw_rect(Rect2(x, 76, 10, 2), Color("#a8a2b2"))
		_ledge_snow(x, 76, 10)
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
	_snowfield()
	if look == "night":
		_light_pool(128.0, 112.0, 40.0)
	# brazier and a stack of cannonballs
	var fl := sin(t * 20.0) * 0.6
	draw_circle(Vector2(128, 98), 16.0 + fl, _em(Color(1, 0.6, 0.2, 0.12)))
	draw_line(Vector2(122, 112), Vector2(126, 102), Color("#3a3a40"), 1.0)
	draw_line(Vector2(134, 112), Vector2(130, 102), Color("#3a3a40"), 1.0)
	_poly([Vector2(120, 98), Vector2(136, 98), Vector2(133, 104), Vector2(123, 104)], Color("#4a4a52"))
	for k in 4:
		var fh := 6.0 + sin(t * 14.0 + k * 2.0) * 2.0
		_poly([Vector2(121 + k * 4, 98), Vector2(123 + k * 4, 98 - fh), Vector2(125 + k * 4, 98)], _em(Color("#f07020")))
	draw_rect(Rect2(124, 95, 8, 3), _em(Color("#ffd050")))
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
		_pine(-6.0 + i * 10.5 + float((i * 7) % 4), 96.0, 18.0 + float((i * 5) % 6), Color("#4a7a6a"), _snowy(Color("#5a8a7a")))
	for i in 20:
		_pine(-4.0 + i * 14.0 + float((i * 11) % 6), 103.0, 28.0 + float((i * 7) % 9), Color("#2e5a3e"), _snowy(Color("#3e6e4c")))
	# mist between the ranks
	for i in 5:
		_ellipse(Vector2(fmod(i * 61.0 + t * 3.0, W + 80.0) - 40.0, 92.0 + (i % 2) * 6.0), 40.0, 4.0, Color(1, 1, 1, 0.14))
	_floor([["#6a6a3a", 6], ["#626236", 8], ["#5a5a32", 10], ["#52522e", 12], ["#4a4a2a", 14], ["#424226", 30]])
	for i in 50:
		var nx := floorf(fmod(i * 0.7549, 1.0) * W)
		var ny := 104.0 + floorf(fmod(i * 0.5698, 1.0) * 62.0)
		draw_rect(Rect2(nx, ny, 2, 1), Color("#8a6a3a") if i % 2 else Color("#3a4a2a"))
	_snowfield()
	# fallen log
	draw_rect(Rect2(170, 104, 46, 8), Color("#6a4a2c"))
	draw_rect(Rect2(170, 104, 46, 2), Color("#8a6440"))
	_ellipse(Vector2(216, 108), 3.0, 4.0, Color("#c8a070"))
	draw_arc(Vector2(216, 108), 1.5, 0.0, TAU, 6, Color("#8a6440"), 1.0)
	draw_rect(Rect2(184, 103, 6, 1), Color("#4a8a3a"))
	_ledge_snow(170, 104, 46)
	_campfire(104.0, 109.0, 13.0)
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
	_pine(6.0, 132.0, 120.0, Color("#1e4630"), _snowy(Color("#2e5a3e")))
	_pine(250.0, 136.0, 110.0, Color("#1e4630"), _snowy(Color("#2e5a3e")))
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
	for sc in ([] if look == "snow" else [[40.0, 0.0], [150.0, 0.4], [226.0, 0.7]]):
		for k in 6:
			var ph := fmod(t * 0.25 + k / 6.0 + sc[1], 1.0)
			draw_circle(Vector2(sc[0] + ph * 20.0, 84 - ph * 80.0), 4.0 + ph * 12.0, Color(0.25, 0.22, 0.22, 0.45 * (1.0 - ph)))
	_poly([Vector2(-8, 96), Vector2(-8, 78), Vector2(60, 72), Vector2(120, 80), Vector2(190, 70), Vector2(264, 78), Vector2(264, 96)], _snowy(Color("#6a6a6a"), 0.65))
	_poly([Vector2(-8, 102), Vector2(-8, 86), Vector2(80, 82), Vector2(160, 88), Vector2(264, 84), Vector2(264, 102)], _snowy(Color("#5a6a44"), 0.65))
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
		if look == "night":
			# fire arrows
			_glow(tip, 3.0, 0.22)
			draw_rect(Rect2(tip.x, tip.y, 2, 1), _em(Color("#ffb040")))
	# a flaming boulder from a trebuchet
	var bp := fmod(t * 0.3, 1.0)
	var bxp := 10.0 + bp * 230.0
	var byp := 80.0 - sin(bp * PI) * 70.0
	draw_circle(Vector2(bxp, byp), 6.0, _em(Color(1, 0.5, 0.1, 0.25)))
	draw_circle(Vector2(bxp, byp), 3.0, Color("#4a3a30"))
	draw_circle(Vector2(bxp - 2, byp - 1), 1.5, _em(Color("#ff9030")))
	_floor([["#6a7a44", 6], ["#62703e", 8], ["#5a6638", 10], ["#52603a", 12], ["#4a5634", 14], ["#424c2e", 30]])
	_snowfield()
	for i in (12 if look == "snow" else 40):
		var mx := floorf(fmod(i * 0.7549, 1.0) * W)
		var my := 104.0 + floorf(fmod(i * 0.5698, 1.0) * 62.0)
		draw_rect(Rect2(mx, my, 3, 1), Color("#4a3a2a"))
	# fires burning nearby
	for f in [[24.0, 112.0], [230.0, 116.0], [130.0, 106.0]]:
		if look == "night":
			_light_pool(f[0], f[1] + 2.0, 26.0)
		draw_circle(Vector2(f[0], f[1] - 4), 12.0 + sin(t * 13.0 + f[0]), _em(Color(1, 0.5, 0.1, 0.12)))
		for k in 4:
			var fh := 7.0 + sin(t * 14.0 + k * 1.9 + f[0]) * 3.0
			var fx2: float = f[0] - 6 + k * 4
			_poly([Vector2(fx2 - 2, f[1]), Vector2(fx2, f[1] - fh), Vector2(fx2 + 2, f[1])], _em(Color("#f06020")))
			_poly([Vector2(fx2 - 1, f[1]), Vector2(fx2, f[1] - fh * 0.5), Vector2(fx2 + 1, f[1])], _em(Color("#ffd050")))
		draw_rect(Rect2(f[0] - 7, f[1], 14, 2), Color("#3a2a1a"))
	# stray arrows in the ground
	for a in [[60.0, 130.0], [196.0, 124.0], [110.0, 160.0], [160.0, 150.0]]:
		draw_line(Vector2(a[0], a[1]), Vector2(a[0] + 3, a[1] - 7), Color("#5a4a3a"), 1.0)
		draw_rect(Rect2(a[0] + 2, a[1] - 8, 2, 2), Color("#e8e8e8"))
	# embers and dust
	for i in 16:
		var ey := 180.0 - fmod(i * 37.0 + t * (14.0 + (i % 4) * 5.0), 190.0)
		var ex := float((i * 53) % W) + sin(t * 2.0 + i) * 4.0
		draw_rect(Rect2(roundf(ex), roundf(ey), 1, 1), _em(Color(1, 0.6, 0.2, 0.8)))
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
	for i in (2 if _fair() else 0):
		var px := fmod(i * 140.0 + t * (26.0 + i * 8.0), W + 40.0) - 20.0
		var py := 30.0 + i * 18.0 + roundf(sin(t * 3.0 + i) * 3.0)
		var wf := 2.0 if sin(t * 12.0 + i) > 0.0 else -1.0
		var pc := Color("#e03030") if i == 0 else Color("#3080e0")
		draw_rect(Rect2(roundf(px), py, 5, 2), pc)
		draw_rect(Rect2(roundf(px) + 5, py, 2, 2), Color("#f0d040"))
		draw_rect(Rect2(roundf(px) + 1, py - wf, 3, 1), pc.darkened(0.2))
		draw_rect(Rect2(roundf(px) - 3, py + 1, 3, 1), pc)
	# fireflies of pollen in the green light
	_fireflies()
	_night_eyes([Vector2(112, 94), Vector2(204, 92), Vector2(66, 97)])
	for i in (10 if _fair() else 0):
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
	for i in (0 if look == "rain" else 4):
		var cx := fmod(i * 83.0 - t * 6.0, W + 80.0)
		if cx < 0.0:
			cx += W + 80.0
		cx -= 40.0
		for j in 3:
			draw_circle(Vector2(cx + j * 8.0, 18.0 + i * 12.0), 6.0 - absf(j - 1) * 1.5, Color("#f4f8ff") if look == "day" else _em(Color(LOOKS[look]["cloud"][0])))
	# parallax: far mountains slow, hills faster, poles and trees fastest
	var o1 := fmod(t * 6.0, 64.0)
	draw_rect(Rect2(-8, 84, W + 16, 16), Color("#7a8cbc"))
	for k in 6:
		var mx := -o1 + k * 64.0
		var mh := 26.0 if k % 2 == 0 else 18.0
		_poly([Vector2(mx - 40, 96), Vector2(mx, 96 - mh - 10), Vector2(mx + 40, 96)], Color("#7a8cbc"))
		_poly([Vector2(mx, 96 - mh - 10), Vector2(mx + 40, 96), Vector2(mx + 8, 96)], Color("#6a7aac"))
	var o2 := fmod(t * 30.0, 80.0)
	for k in 6:
		draw_circle(Vector2(-o2 + k * 80.0 - 20.0, 104.0), 26.0, Color("#5a9a5a") if look != "snow" else _em(Color("#cfdaec")))
	draw_rect(Rect2(-8, 100, W + 16, 40), Color("#5a9a5a"))
	# ground rushing by
	_floor([["#6aaa5a", 6], ["#62a054", 8], ["#5a964e", 10], ["#528c48", 12], ["#4a8242", 14], ["#42783c", 30]])
	_snowfield()
	var o3 := fmod(t * 160.0, 64.0)
	for k in 7:
		var gx := -o3 + k * 64.0 - 16.0
		draw_line(Vector2(gx, 118), Vector2(gx + 20, 118), _snowy(Color("#7aba6a"), 0.95), 1.0)
		draw_line(Vector2(gx + 30, 126), Vector2(gx + 54, 126), _snowy(Color("#3a703a"), 0.7), 1.0)
	var o4 := fmod(t * 260.0, 140.0)
	for k in 3:
		var px := -o4 + k * 140.0
		draw_rect(Rect2(px, 72, 3, 60), Color("#5a4028"))
		draw_rect(Rect2(px - 8, 76, 19, 2), Color("#5a4028"))
	draw_line(Vector2(-8, 78), Vector2(W + 8, 80), Color("#2a2a30"), 1.0)
	# smoke streaming back from the engine
	for k in 8:
		var ph := fmod(t * 1.2 + k / 8.0, 1.0)
		if look == "snow" and ph > 0.2:
			continue  # higher up it would gather snow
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
	_poly([Vector2(-8, 144 + bump), Vector2(208, 144 + bump), Vector2(212, 148 + bump), Vector2(-8, 148 + bump)], _snowy(Color("#7a3a3a"), 0.85))
	draw_rect(Rect2(-8, 152 + bump, 220, 16), Color("#8a3030"))
	for k in 6:
		draw_rect(Rect2(6 + k * 34, 155 + bump, 18, 8), Color("#f0d890") if _fair() else _em(Color("#ffd880")))
	draw_rect(Rect2(212, 150, 12, 3), Color("#2a2a30"))
	draw_rect(Rect2(224, 146 - bump, W, 6), Color("#5a2a2a"))
	_poly([Vector2(222, 144 - bump), Vector2(W + 8, 144 - bump), Vector2(W + 8, 148 - bump), Vector2(220, 148 - bump)], _snowy(Color("#7a3a3a"), 0.85))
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
	if look == "day":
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
	for i in (3 if _fair() else 0):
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
	for i in (6 if look == "day" else 0):
		var hx := fmod(i * 47.0 + t * 8.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(hx), 90 + (i % 3) * 3 + roundf(sin(t * 4.0 + i)), 14, 1), Color(1, 1, 0.95, 0.18))
	_floor([["#e8c088", 6], ["#e4bc84", 8], ["#e0b880", 10], ["#dcb47c", 12], ["#d8b078", 14], ["#d4ac74", 30]])
	# a striped tent
	_poly([Vector2(196, 106), Vector2(220, 80), Vector2(244, 106)], Color("#e8dcc0"))
	for k in 3:
		var sx := 204.0 + k * 8.0
		_poly([Vector2(sx, 106), Vector2(220, 80), Vector2(sx + 4, 106)], Color("#b04030"))
	_poly([Vector2(214, 106), Vector2(220, 92), Vector2(226, 106)], Color("#3a2418") if look == "day" else _em(Color("#f0a850")))
	if look != "day":
		_glow(Vector2(220, 101), 13.0)
	_campfire(204.0, 113.0, 11.0)
	draw_line(Vector2(220, 80), Vector2(220, 74), Color("#5a4030"), 1.0)
	draw_rect(Rect2(221, 74, 5, 3), Color("#3060c0"))
	# the spring pool
	_ellipse(Vector2(124, 113), 60.0, 11.0, Color("#6a9a4a"))
	_ellipse(Vector2(124, 113), 55.0, 9.0, Color("#2a7ab0"))
	_ellipse(Vector2(124, 111), 50.0, 6.0, Color("#3a90c4"))
	_ellipse(Vector2(124, 110), 36.0, 3.0, Color("#5aa8d4"))
	_light_path(105.0, 9)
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
	if look == "day":
		draw_circle(Vector2(128, 70), 40.0, Color(1, 0.9, 0.6, 0.12))
		draw_circle(Vector2(128, 70), 20.0, Color(1, 0.95, 0.75, 0.2))
	# light rays
	for i in (7 if look == "day" else 0):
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
	draw_rect(Rect2(88, 46, 80, 26), _em(Color(1, 0.9, 0.6, 0.15)))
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
	draw_circle(Vector2(128, 64), 9.0 + fl, _em(Color(0.6, 0.9, 1.0, 0.18)))
	draw_circle(Vector2(128, 65 - fl), 3.5, _em(Color("#a0e8ff")))
	draw_circle(Vector2(128, 66), 1.8, _em(Color.WHITE))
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
		if look == "night":
			_glow(Vector2(px + 0.5, 90), 12.0, 0.12)
			_light_pool(px, 111.0, 22.0)
		draw_circle(Vector2(px + 0.5, 90), 5.0, _em(Color(1, 0.95, 0.7, 0.15 + 0.1 * g)))
		draw_circle(Vector2(px + 0.5, 90), 2.0, _em(Color("#fff8d0")))
	# doves and drifting feathers
	for i in (3 if _fair() else 0):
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
		draw_circle(Vector2(wx + 0.5, wy), 2.5, Color("#3a2a20"))
		_window_pane(Rect2(wx - 2, wy, 5, 8), Color("#3a2a20"), int(wx))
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
	if look == "night":
		for lx: float in [64.0, 128.0, 192.0]:
			_light_pool(lx, 106.0, 30.0)
	# shoppers strolling past behind the fight
	for i in (2 if look == "rain" else 5):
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
	for i in (0 if look == "rain" else 10):
		var dy := fmod(i * 31.0 + t * 4.0, 80.0) + 90.0
		var dx := fmod(i * 47.0 + t * 7.0, W)
		draw_rect(Rect2(roundf(dx), roundf(dy), 1, 1), Color(0.9, 0.6, 0.3, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.4, 0.2, 0.10))


# ---- shaolin temple: a mountain courtyard, pagoda, monks training, a great bell

func _bg_shaolin() -> void:
	_sky(["#7aa8d0", "#88b0d0", "#98b8d0", "#a8c0cc", "#b8c8c8", "#c8d0c4", "#d8d8c0", "#e4dcbc"])
	# misty mountains in layers
	_poly([Vector2(-8, 90), Vector2(20, 40), Vector2(50, 70), Vector2(80, 30), Vector2(120, 80), Vector2(-8, 90)], _snowy(Color("#8aa0a8"), 0.5))
	_poly([Vector2(140, 90), Vector2(190, 26), Vector2(230, 60), Vector2(264, 36), Vector2(264, 90)], _snowy(Color("#8aa0a8"), 0.5))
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
			if (j + k) % 2 == 0 and look != "day":
				_window_pane(Rect2(128 - w * 0.5 + 6 + j * 6, y - 8, 3, 6), Color("#8a7048"), 1 if k % 2 == 0 else 0)
			else:
				draw_rect(Rect2(128 - w * 0.5 + 6 + j * 6, y - 8, 3, 6), Color("#f0d080") if (j + k) % 2 == 0 else Color("#7a2018"))
		_poly([Vector2(128 - w * 0.5 - 6, y - 10), Vector2(128 + w * 0.5 + 6, y - 10), Vector2(128 + w * 0.5 - 2, y - 15), Vector2(128 - w * 0.5 + 2, y - 15)], roof)
		_poly([Vector2(128 - w * 0.5 - 6, y - 10), Vector2(128 - w * 0.5 - 9, y - 14), Vector2(128 - w * 0.5 - 2, y - 11)], roof)
		_poly([Vector2(128 + w * 0.5 + 6, y - 10), Vector2(128 + w * 0.5 + 9, y - 14), Vector2(128 + w * 0.5 + 2, y - 11)], roof)
		draw_rect(Rect2(128 - w * 0.5 - 6, y - 10, w + 12, 1), Color("#4a5a5a"))
		_ledge_snow(128 - w * 0.5 + 2, y - 15, w - 4)
	draw_rect(Rect2(127, 12, 2, 14), Color("#d0a040"))
	draw_circle(Vector2(128, 12), 2.0, Color("#e0b850"))
	# temple walls with a gate on each side
	for side in 2:
		var x0 := -8.0 if side == 0 else 176.0
		draw_rect(Rect2(x0, 76, 88, 24), Color("#d8ccb0"))
		draw_rect(Rect2(x0, 74, 88, 3), Color("#3a4a4a"))
		draw_rect(Rect2(x0, 77, 88, 1), Color("#a89878"))
		_ledge_snow(x0, 74, 88)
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
	for i in (0 if look == "night" or look == "rain" else 5):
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
	_snowfield()
	if look == "night" or look == "dusk":
		# red lanterns along the walls
		for lx: float in [66.0, 84.0, 182.0, 212.0, 242.0]:
			_glow(Vector2(lx, 84), 8.0)
			draw_rect(Rect2(lx - 1, 78, 1, 3), Color("#3a2a20"))
			draw_rect(Rect2(lx - 3, 81, 6, 6), _em(Color("#f06038")))
			draw_rect(Rect2(lx - 2, 82, 4, 4), _em(Color("#ffb060")))
			_light_pool(lx, 104.0, 14.0)
	# the incense burner with curling smoke
	draw_rect(Rect2(118, 114, 20, 8), Color("#5a4a30"))
	draw_rect(Rect2(116, 112, 24, 3), Color("#7a6a48"))
	draw_rect(Rect2(120, 122, 3, 3), Color("#5a4a30"))
	draw_rect(Rect2(133, 122, 3, 3), Color("#5a4a30"))
	for k in 3:
		draw_rect(Rect2(124 + k * 4, 106, 1, 6), Color("#a04020"))
		draw_rect(Rect2(124 + k * 4, 106, 1, 1), _em(Color("#ff8040")))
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
	if look == "day":
		draw_circle(Vector2(128, 80), 30.0, Color(1, 0.7, 0.4, 0.15))
		draw_circle(Vector2(128, 80), 14.0, Color("#ffc070"))
	_ocean(78, sin(t * 0.8) * 0.5)
	# sun glitter on the water
	_light_path(81.0, 12)
	for i in (10 if look == "day" else 0):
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
		_window_pane(Rect2(sx - 18 + k * 9, sy - 4, 2, 2), Color("#1a0e08"), k)
	draw_rect(Rect2(sx - 30, sy - 16, 12, 8), Color("#3a2418"))
	if look != "day":
		_window_pane(Rect2(sx - 26, sy - 13, 4, 3), Color("#1a0e08"), 1)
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
	# a small palm clinging to the cliff edge, clear of the HUD
	draw_set_transform(Vector2(210, 57), 0.0, Vector2(0.45, 0.45))
	_palm(0, 0, -1)
	draw_set_transform(Vector2.ZERO)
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
	draw_circle(Vector2(128, 116), 16.0 + fl, _em(Color(1, 0.6, 0.2, 0.12)))
	if look == "night":
		_light_pool(128.0, 121.0, 46.0)
	draw_rect(Rect2(120, 120, 16, 2), Color("#4a2e18"))
	draw_circle(Vector2(128, 117 - fl), 4.0 + fl * 0.5, _em(Color("#f06020")))
	draw_circle(Vector2(128, 118), 2.0, _em(Color("#ffd060")))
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
	for i in (4 if _fair() else 0):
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
		if look == "night":
			# the little ones shine in the dark
			draw_circle(Vector2(mx, my - 4), 9.0, _em(Color(mc.lightened(0.3), 0.14)))
			_ellipse(Vector2(mx, my - 4), 4.0, 2.0, _em(mc.lightened(0.3)))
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
	_night_eyes([Vector2(62, 97), Vector2(200, 97)])
	for i in (0 if look == "rain" else 26):
		var sy := 170.0 - fmod(i * 31.0 + t * (5.0 + (i % 3) * 2.0), 170.0)
		var sx := float((i * 53) % W) + roundf(sin(t * 0.8 + i) * 5.0)
		var sc := Color(1, 1, 0.7, 0.7) if i % 2 == 0 else Color(0.8, 1, 0.8, 0.6)
		draw_rect(Rect2(sx, roundf(sy), 1, 1), sc if look != "night" else _em(sc))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.6, 0.3, 0.10))


# ---- desert canyon: red sandstone walls, a natural arch, vultures overhead

func _bg_canyon() -> void:
	_sky(["#3a7ad0", "#4a86d4", "#5c92d8", "#70a0da", "#86acdc", "#9cb8dc", "#b2c4da", "#c8ccd4"])
	_clouds(Color("#fff8f0"), Color("#e0d0c8"))
	# vultures circling
	for i in (2 if _fair() else 0):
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
	_poly([Vector2(106, 100), Vector2(110, 76), Vector2(116, 70), Vector2(140, 70), Vector2(146, 76), Vector2(150, 100)], _sky_hole(Color("#9ab0d8")))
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
	_campfire(160.0, 110.0, 12.0)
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
	for k in (6 if _fair() else 0):
		draw_arc(Vector2(128, 110), 120.0 - k * 3.0, PI, TAU, 64, Color(rb[k].r, rb[k].g, rb[k].b, 0.4), 3.0)
	_clouds(Color("#ffffff"), Color("#f0e0f0"))
	# rolling hills
	for x in range(-8, W + 8, 2):
		var fx := float(x)
		var h1 := 76.0 + sin(fx * 0.025 + 0.5) * 8.0
		draw_rect(Rect2(x, h1, 2, 100 - h1), _snowy(Color("#90d080")))
		var h2 := 88.0 + sin(fx * 0.04 + 2.0) * 5.0
		draw_rect(Rect2(x, h2, 2, 100 - h2), _snowy(Color("#78c070")))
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
		_window_pane(Rect2(tx - 1, top + 6, 2, 4), Color("#ffe8a0"), 1)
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
	_snowfield()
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
	for i in (0 if look == "snow" else 26):
		var gx := float((i * 61) % W)
		var gy := 106.0 + float((i * 37) % 70)
		var fc: Color = [Color("#ffffff"), Color("#f8a0c0"), Color("#f8e070"), Color("#b0a0f8")][i % 4]
		draw_rect(Rect2(gx, gy, 2, 2), fc)
		draw_rect(Rect2(gx, gy + 2, 1, 2), Color("#4a9a4a"))
	# fairy folk flitting about, leaving glitter
	for i in (5 if _fair() or look == "night" else 0):
		var fc: Color = [Color("#ffb0e0"), Color("#b0e0ff"), Color("#fff0a0"), Color("#c0ffc0"), Color("#e0c0ff")][i]
		for tr in 5:
			var tt := t - tr * 0.07
			var p := Vector2(128 + sin(tt * (0.5 + i * 0.12) + i * 1.3) * 110.0, 60 + cos(tt * (0.9 + i * 0.17) + i) * 30.0 + i * 5.0)
			if tr == 0:
				var wf := 2.0 if sin(t * 28.0 + i) > 0.0 else 1.0
				if look == "night":
					draw_circle(p, 5.0, _em(Color(fc, 0.16)))
				draw_rect(Rect2(roundf(p.x) - wf, roundf(p.y) - 2, wf, 2), _em(Color(fc.r, fc.g, fc.b, 0.8)))
				draw_rect(Rect2(roundf(p.x) + 1, roundf(p.y) - 2, wf, 2), _em(Color(fc.r, fc.g, fc.b, 0.8)))
				draw_rect(Rect2(roundf(p.x), roundf(p.y) - 1, 1, 3), Color.WHITE)
			else:
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), _em(Color(fc.r, fc.g, fc.b, 0.8 - tr * 0.15)))
	# butterflies
	_fireflies(104.0)
	for i in (3 if _fair() else 0):
		var bp := Vector2(fmod(t * 14.0 + i * 90.0, W + 20.0) - 10.0, 120.0 + i * 16.0 + sin(t * 2.0 + i) * 6.0)
		var wf := 2.0 if sin(t * 16.0 + i) > 0.0 else 1.0
		var bc: Color = [Color("#f0a030"), Color("#60a0f0"), Color("#f070b0")][i]
		draw_rect(Rect2(roundf(bp.x) - wf, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x) + 1, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x), roundf(bp.y) - 1, 1, 3), Color("#3a2a20"))
	# drifting bubbles
	for i in (8 if _fair() else 0):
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
	if look != "day":
		draw_circle(Vector2(125, 24), 26.0, _em(Color(1, 0.4, 0.1, 0.10)))
		draw_circle(Vector2(125, 24), 17.0, _em(Color(1, 0.45, 0.1, 0.14)))
	_ellipse(Vector2(125, 26), 15.0, 2.5, _em(Color("#ff7020")))
	_ellipse(Vector2(125, 26), 9.0, 1.2, _em(Color("#ffd040")))
	# smoke plume drifting off
	for i in 10:
		var ph := fmod(t * 0.15 + i / 10.0, 1.0)
		var sp := Vector2(125 + ph * 70.0 + sin(t * 0.5 + i) * 4.0, 24.0 - ph * 30.0)
		draw_circle(sp, 4.0 + ph * 12.0, Color(0.35, 0.32, 0.32, 0.6 * (1.0 - ph)))
	# a lava stream running down into the sea, hissing steam
	var lv := PackedVector2Array([Vector2(132, 28), Vector2(140, 40), Vector2(136, 50), Vector2(150, 66), Vector2(160, 84)])
	draw_polyline(lv, _em(Color("#d84010")), 3.0)
	draw_polyline(lv, _em(Color("#ffb030")), 1.0)
	for i in 6:
		var ph := fmod(t * 0.6 + i / 6.0, 1.0)
		draw_circle(Vector2(160 + sin(i * 2.0) * 4.0 + ph * 6.0, 84 - ph * 20.0), 2.0 + ph * 5.0, Color(1, 1, 1, 0.5 * (1.0 - ph)))
	# the lagoon
	_ocean(84, sin(t * 0.8) * 0.5)
	_light_path(86.0, 7)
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
		if look == "night":
			_light_pool(tx, 130.0, 28.0)
		draw_circle(Vector2(tx + 0.5, 100), 10.0 + fl, _em(Color(1, 0.6, 0.2, 0.15)))
		draw_circle(Vector2(tx + 0.5, 101 - fl), 3.0 + fl * 0.4, _em(Color("#f06020")))
		draw_circle(Vector2(tx + 0.5, 102), 1.5, _em(Color("#ffe080")))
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
	for i in (2 if _fair() else 0):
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
		_window_pane(Rect2(tx - 1, top + 5, 2, 4), Color("#ffe8a0"), 1)
		var fy := top - hw * 2.4
		draw_rect(Rect2(tx, fy - 6, 1, 6), Color("#5a5a6a"))
		var fw := roundf(sin(t * 5.0 + tx) * 1.0)
		_poly([Vector2(tx + 1, fy - 6), Vector2(tx + 8, fy - 5 + fw), Vector2(tx + 1, fy - 3)], Color("#e04040"))
	draw_rect(Rect2(122, 50 + bob, 12, 16), Color("#3a3040"))
	draw_circle(Vector2(128, 50 + bob), 6.0, Color("#3a3040"))
	if look == "night":
		# the gate stands open on torchlight
		_glow(Vector2(128, 58 + bob), 14.0, 0.14)
		draw_rect(Rect2(124, 51 + bob, 8, 15), _em(Color("#d88a3c")))
		draw_circle(Vector2(128, 51 + bob), 4.0, _em(Color("#d88a3c")))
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
	if look == "day":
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
		draw_rect(Rect2(124, y, 8, 4), _em(Color(0.3, 1.0, 0.6, 0.25 + 0.5 * gp * (1.0 if fmod(t * 1.5, 5.0) > k else 0.3))))
	draw_circle(Vector2(128, 33), 6.0, _em(Color(0.3, 1.0, 0.6, 0.15 + 0.15 * gp)))
	# serpent heads guarding the base
	for sx in [62.0, 194.0]:
		var dir := 1.0 if sx < 128.0 else -1.0
		draw_rect(Rect2(sx - 6, 78, 12, 18), stone.darkened(0.1))
		draw_rect(Rect2(sx - 7, 77, 14, 7), stone)
		_poly([Vector2(sx + 7 * dir, 77), Vector2(sx + 14 * dir, 82), Vector2(sx + 7 * dir, 84)], stone)
		draw_rect(Rect2(sx + 7 * dir - (0.0 if dir > 0.0 else 6.0), 83, 6, 1), Color("#0e140e"))
		draw_rect(Rect2(sx + dir * 3, 80, 2, 2), _em(Color(0.3, 1.0, 0.6, 0.5 + 0.5 * gp)))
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
	draw_rect(Rect2(cx - 6, 118, 1, blink), _em(Color("#d0d040")))
	draw_rect(Rect2(cx - 2, 118, 1, blink), _em(Color("#d0d040")))
	# fireflies and fog
	for i in (0 if look == "rain" else 14):
		var p := Vector2(fmod(i * 37.0 + sin(t * 0.5 + i) * 20.0, W), 60.0 + float((i * 29) % 90) + sin(t * 0.8 + i) * 6.0)
		var a := maxf(0.0, sin(t * 2.0 + i * 1.7))
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), _em(Color(0.9, 1.0, 0.4, a)))
		draw_circle(p, 3.0, _em(Color(0.9, 1.0, 0.4, 0.1 * a)))
	for i in 8:
		var fx := fmod(i * 41.0 + t * (4.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 96.0 + float((i * 19) % 70)), 34.0, 4.0, Color(0.7, 0.85, 0.7, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.7, 0.4, 0.06))


# ---- cliff overlook: a grassy clifftop above a vast valley at golden hour

func _bg_clifftop() -> void:
	_sky(["#4a78c0", "#5a84c4", "#6e90c6", "#86a0c4", "#a0b0c0", "#bcbcb8", "#d8c8a8", "#f0d498"])
	if look == "day":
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
	if look == "night":
		# the lights of the valley
		for i in 34:
			var vp := Vector2(150 + (i * 7) % 26, 88 + (i * 3) % 5) if i < 12 else Vector2(float((i * 59) % W), 83.0 + float((i * 5) % 13))
			draw_rect(Rect2(vp.x - 1, vp.y - 1, 3, 3), _em(Color(1, 0.7, 0.3, 0.14)))
			draw_rect(Rect2(vp.x, vp.y, 1, 1), _em(Color(1, 0.84, 0.5, 0.7 + 0.3 * sin(t * 2.0 + i))))
	# low clouds drifting through the valley
	for i in 5:
		var cx := fmod(i * 59.0 + t * 5.0, W + 60.0) - 30.0
		_ellipse(Vector2(cx, 94.0 + (i % 2) * 3.0), 22.0, 3.0, Color(1, 1, 1, 0.5))
	# an eagle soaring
	var ea := t * 0.35
	var ep := Vector2(100 + cos(ea) * 60.0, (50.0 if _fair() else -60.0) + sin(ea) * 10.0)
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
	if look == "night":
		# a lantern on the branch over the swing
		_lantern(tb.x - 10, 80.0, 8.0)
		_light_pool(tb.x - 12, 128.0, 30.0)
	_fireflies(104.0)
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
		draw_rect(Rect2(x, hy, 2, 100 - hy), _snowy(Color("#88c868")))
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
		if not _fair():
			_glow(Vector2(hx - hw * 0.25, hb - hh * 0.6), 7.0)
		draw_circle(Vector2(hx - hw * 0.25, hb - hh * 0.6), 1.8 if _fair() else 2.5, _em(Color(1, 0.85, 0.5)))
		if look == "night":
			# the door stands open on the firelight
			_glow(Vector2(hx + 0.5, hb - 6), 9.0, 0.12)
			draw_rect(Rect2(hx - 2, hb - 10, 5, 10), _em(Color("#f0a850")))
			draw_circle(Vector2(hx + 0.5, hb - 10), 2.5, _em(Color("#f0a850")))
		_ellipse(Vector2(hx, hb - hh), hw * 0.75, hw * 0.4, hc)
		draw_rect(Rect2(hx - hw * 0.75, hb - hh, hw * 1.5, 2), hc.darkened(0.25))
		if look == "snow":
			_ellipse(Vector2(hx, hb - hh - hw * 0.2), hw * 0.52, hw * 0.2, _em(Color("#eef3fb")))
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
	_snowfield()
	# toadstool lamps and giant flowers
	for lx in [60.0, 200.0]:
		draw_rect(Rect2(lx - 1, 104, 2, 14), Color("#f0e8d4"))
		_ellipse(Vector2(lx, 104), 6.0, 3.0, Color("#d03a30"))
		var g := 0.6 + 0.4 * sin(t * 2.0 + lx)
		draw_circle(Vector2(lx, 106), 8.0, _em(Color(1, 0.9, 0.5, 0.12 * g)))
		if look == "night":
			_glow(Vector2(lx, 106), 14.0, 0.12)
			_light_pool(lx, 119.0, 22.0)
		draw_rect(Rect2(lx - 2, 105, 4, 2), _em(Color(1, 0.95, 0.6, g)))
	for f in [[14.0, 130.0, Color("#f070a0")], [244.0, 134.0, Color("#f0d040")], [30.0, 170.0, Color("#a070f0")], [226.0, 172.0, Color("#70c0f0")]]:
		if look == "snow":
			break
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
	for i in (1 if look == "night" else 4):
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
	_fireflies(96.0)
	for i in (3 if _fair() else 0):
		var bp := Vector2(fmod(t * 12.0 + i * 90.0, W + 20.0) - 10.0, 60.0 + i * 18.0 + sin(t * 2.0 + i) * 6.0)
		var wf := 2.0 if sin(t * 16.0 + i) > 0.0 else 1.0
		var bc: Color = [Color("#f0a030"), Color("#f8f8f8"), Color("#f070b0")][i]
		draw_rect(Rect2(roundf(bp.x) - wf, roundf(bp.y) - 1, wf, 2), bc)
		draw_rect(Rect2(roundf(bp.x) + 1, roundf(bp.y) - 1, wf, 2), bc)
	for i in (10 if _fair() else 0):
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
				_window_pane(Rect2(128 - w * 0.5 + j * 8 + 2, y - 10, 3, 6), Color("#3a2618"), j * 3 + k)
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
	for i in (5 if _fair() else 0):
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
	for i in (3 if _fair() else 0):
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
	if look == "night":
		for tx: float in [40.0, 216.0]:
			_torch(tx, 88.0)
			_light_pool(tx, 106.0, 28.0)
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
	if look == "day":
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
			draw_rect(Rect2(tx - 3, hy + 4, 6, 10), _em(Color(1, 0.85, 0.5)))
			draw_circle(Vector2(tx, hy + 4), 3.0, _em(Color(1, 0.85, 0.5)))
			draw_circle(Vector2(tx, hy + 8), 10.0, _em(Color(1, 0.85, 0.5, 0.08)))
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
	for i in (2 if _fair() else 0):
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
		if look == "night":
			_ellipse(Vector2(lx - 4, 120), 24.0, 4.0, _em(Color(0.7, 1.0, 0.8, 0.12)))
			draw_circle(Vector2(lx - 6, 100), 14.0, _em(Color(0.7, 1.0, 0.8, 0.10)))
		draw_circle(Vector2(lx - 6, 100), 8.0, _em(Color(0.7, 1.0, 0.8, 0.15 * g)))
		draw_rect(Rect2(lx - 7, 98, 3, 4), _em(Color(0.85, 1.0, 0.9, g)))
	# banners flowing from the trees
	for bx in [42.0, 214.0]:
		for k in 22:
			var ox := roundf(sin(t * 1.6 + bx + k * 0.25) * k * 0.1)
			draw_rect(Rect2(bx - 2 + ox, 24 + k, 5, 1), Color("#3a7a5a"))
		draw_rect(Rect2(bx + roundf(sin(t * 1.6 + bx + 1.5) * 0.6), 30, 1, 4), Color("#f0d870"))
	_fireflies(60.0)
	# golden leaves drifting
	_falling(14, [Color("#f0c040"), Color("#e8a830"), Color("#c0d060")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.85, 0.5, 0.08))


# ---- frozen tundra: an endless white plain, a mammoth herd in the blizzard

func _bg_tundra() -> void:
	_sky(["#8a96a8", "#929eae", "#9aa6b4", "#a4aeba", "#aeb6c0", "#b8bec6", "#c2c6cc", "#ccd0d4"])
	if look == "day":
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
	if look == "day":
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
		draw_rect(Rect2(hx + 3, hy + 4, 3, 4), _em(Color(1, 0.8, 0.4)) if on else Color("#2a2020"))
		draw_rect(Rect2(hx + hw - 6, hy + 10, 3, 4), _em(Color(1, 0.8, 0.4)))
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
		if look == "night":
			_glow(Vector2(lx, 86), 16.0, 0.12)
			_light_pool(lx, 106.0, 28.0)
		draw_circle(Vector2(lx, 86), 10.0, _em(Color(1, 0.7, 0.3, 0.12 * g)))
		draw_rect(Rect2(lx - 2, 84, 4, 5), _em(Color(1, 0.8, 0.4, g)))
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
	if look == "day":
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
			if look == "snow" and layer > 0:
				draw_rect(Rect2(x, h, 2, 3), _em(Color("#e2eaf6")))
		draw_rect(Rect2(-8, base - 2, W + 16, 6), Color(1, 0.95, 0.9, 0.12))
	# a distant waterfall and cranes flying
	draw_rect(Rect2(64, 62, 3, 34), Color(0.9, 0.95, 1.0, 0.6))
	for i in (3 if _fair() else 0):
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
	if look == "snow":
		_poly([Vector2(-8, 59), Vector2(14, 65), Vector2(16, 71), Vector2(-8, 64)], _em(Color("#eef3fb")))
		_poly([Vector2(264, 55), Vector2(242, 63), Vector2(240, 69), Vector2(264, 60)], _em(Color("#eef3fb")))
	_pine(4, 66, 22, Color("#1e3a2e"), _snowy(Color("#3a5a4a")))
	_pine(252, 62, 26, Color("#1e3a2e"), _snowy(Color("#3a5a4a")))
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
		draw_rect(Rect2(x, deck + sag - 1, 5, 1), _snowy(Color("#a88050"), 0.95))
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
		if not _fair():
			# a lamp set on each post
			_glow(Vector2(px, deck - 35), 16.0, 0.12)
			_glow(Vector2(px, deck - 35), 8.0)
			draw_rect(Rect2(px - 2, deck - 38, 4, 7), _em(Color("#ffd070")))
			draw_rect(Rect2(px - 3, deck - 39, 6, 1), Color("#2a2a30"))
	# drifting petals on the wind
	_falling(10 if _fair() or look == "night" else 0, [Color("#f8c0d0"), Color("#ffffff")], 175.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(1, 0.85, 0.7, 0.06))


# ---- farm town: red barn and silo, crop rows, chickens, a scarecrow

func _bg_farmtown() -> void:
	_sky(["#4a90d8", "#58a0dc", "#68ace0", "#7ab6e2", "#8cc0e4", "#a0cae4", "#b4d4e4", "#c8dce2"])
	_clouds(Color("#ffffff"), Color("#dce8f0"))
	# rolling fields to the horizon, patchwork of crops
	for x in range(-8, W + 8, 2):
		var hy := 72.0 + sin(x * 0.025 + 1.0) * 5.0
		draw_rect(Rect2(x, hy, 2, 100 - hy), _snowy(Color("#8ac060")))
	var crop := [Color("#d0b850"), Color("#6aa040"), Color("#a0c060"), Color("#c8a040")]
	for i in 4:
		crop[i] = _snowy(crop[i], 0.6)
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
	_window_pane(Rect2(170, 47, 4, 4), Color("#3a2a20"), 3)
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
	_window_pane(Rect2(94, 68, 6, 6), Color("#80b0d0"), 0)
	_window_pane(Rect2(116, 68, 6, 6), Color("#80b0d0"), 1)
	draw_rect(Rect2(118, 48, 4, 10), Color("#8a5a4a"))
	for k in 5:
		var ph := fmod(t * 0.3 + k / 5.0, 1.0)
		draw_circle(Vector2(120 + ph * 8.0 + sin(t + k) * 2.0, 46 - ph * 20.0), 1.5 + ph * 3.0, Color(0.9, 0.9, 0.95, 0.5 * (1.0 - ph)))
	# fences
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, 90, 2, 10), Color("#8a6a44"))
	draw_rect(Rect2(-8, 93, W + 16, 1), Color("#a08050"))
	draw_rect(Rect2(-8, 97, W + 16, 1), Color("#a08050"))
	_ledge_snow(-8, 93, W + 16)
	# the farmyard
	_floor([["#7ab050", 6], ["#74aa4c", 8], ["#6ea448", 10], ["#689e44", 12], ["#629840", 14], ["#5c923c", 30]])
	_poly([Vector2(110, 100), Vector2(146, 100), Vector2(190, 180), Vector2(66, 180)], Color("#a8865a"))
	for k in 8:
		var y := 106.0 + k * 9.0
		draw_rect(Rect2(128 - (y - 100.0) * 0.6 + float((k * 7) % 9), y, 4, 1), Color("#8a6a44"))
		draw_rect(Rect2(128 + (y - 100.0) * 0.3 - float((k * 5) % 7), y + 3, 3, 1), Color("#8a6a44"))
	_snowfield()
	# hay bales and a cart
	for h in [[22.0, 116.0], [34.0, 118.0], [28.0, 110.0]]:
		var hx: float = h[0]
		var hy: float = h[1]
		draw_rect(Rect2(hx - 6, hy - 6, 12, 7), Color("#e0c060"))
		draw_rect(Rect2(hx - 6, hy - 3, 12, 1), Color("#b09040"))
		_ledge_snow(hx - 6, hy - 6, 12)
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
	# chickens pecking about (they roost at night and in the wet)
	for i in (4 if _fair() else 0):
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
	for sx in ([] if look == "snow" else [8.0, 248.0]):
		var sw := roundf(sin(t * 1.2 + sx) * 1.0)
		draw_rect(Rect2(sx, 108, 1, 22), Color("#4a8a30"))
		for k in 8:
			var a := TAU * k / 8.0
			draw_circle(Vector2(sx + sw, 108) + Vector2(cos(a), sin(a)) * 3.5, 1.8, Color("#f0c020"))
		draw_circle(Vector2(sx + sw, 108), 2.5, Color("#5a3a1a"))
	# butterflies
	for i in (2 if _fair() else 0):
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
					_poly([Vector2(tx - w, yb + 10), Vector2(tx, yb - 4), Vector2(tx + w, yb + 10)], _snowy(Color("#1a3428"), 0.75) if j % 2 == 0 else Color("#1e3a2c"))
			1:
				draw_rect(Rect2(tx - 2, 20, 4, 90), Color("#e8e4dc"))
				for j in 8:
					draw_rect(Rect2(tx - 2 + (j % 2) * 2, 26 + j * 10, 2, 1), Color("#2a2a2a"))
				for j in (0 if look == "snow" else 6):
					var lx := tx + float((j * 11) % 20) - 10.0
					draw_circle(Vector2(lx + roundf(sin(t * 1.5 + j) * 1.0), 20.0 + float((j * 7) % 24)), 6.0, Color("#c8b040") if j % 2 == 0 else Color("#a8a040"))
			2:
				draw_rect(Rect2(tx - 1, 40, 3, 70), Color("#5a3a24"))
				for j in 6:
					var w := 4.0 + j * 2.5
					var yb := 36.0 + j * 11.0
					_poly([Vector2(tx - w, yb + 8), Vector2(tx, yb - 4), Vector2(tx + w, yb + 8)], _snowy(Color("#e0a030"), 0.85) if j % 2 == 0 else Color("#d08a28"))
	# mossy forest floor with lichen and berries
	_floor([["#4a5a3a", 6], ["#465638", 8], ["#425236", 10], ["#3e4e34", 12], ["#3a4a32", 14], ["#364630", 30]])
	_snowfield()
	_night_eyes([Vector2(56, 97), Vector2(200, 96)])
	_campfire(152.0, 108.0, 12.0)
	for i in (0 if look == "snow" else 30):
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
	_ledge_snow(96, 112, 40)
	draw_circle(Vector2(96, 115), 3.0, Color("#8a6a4a"))
	draw_circle(Vector2(96, 115), 1.5, Color("#5a4030"))
	for k in 3:
		_ellipse(Vector2(104 + k * 10, 112), 2.5, 1.2, Color("#c08040"))
	# falling larch needles and drifting mist
	_falling(0 if look == "snow" else 12, [Color("#e0a030"), Color("#c8b040")], 175.0)
	for i in 6:
		var fx := fmod(i * 47.0 + t * (4.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 96.0 + float((i * 19) % 70)), 36.0, 4.0, Color(0.85, 0.85, 0.9, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.6, 0.5, 0.06))


# ---- minotaur labyrinth: torchlit maze walls, the beast prowling past the gaps

func _bg_labyrinth() -> void:
	_sky(["#0e0a0a", "#120e0c", "#16100e", "#1a1410", "#1e1612", "#221a14", "#261c16", "#2a2018"])
	# far maze walls peeking over the near one
	for i in 10:
		var x := -8.0 + i * 29.0
		var y := 20.0 + float((i * 5) % 7)
		draw_rect(Rect2(x, y, 20 + float((i * 7) % 10), 12), Color("#2e2620"))
		draw_rect(Rect2(x, y, 20 + float((i * 7) % 10), 1), Color("#3e342a"))
	# the corridor beyond the gaps, a far wall faintly lit
	draw_rect(Rect2(-8, 44, W + 16, 56), Color("#3a3028"))
	for row in 6:
		var y := 46.0 + row * 8.0
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#2a221c"))
		for x in range(-8 + (row % 2) * 7, W + 8, 14):
			draw_rect(Rect2(x, y, 1, 8), Color("#2a221c"))
	draw_rect(Rect2(-8, 92, W + 16, 8), Color("#2a2420"))
	# the minotaur pacing the far corridor, seen only through the gaps
	var mx := 128.0 + sin(t * 0.22) * 140.0
	var dir := 1.0 if cos(t * 0.22) > 0.0 else -1.0
	var mc := Color("#1a1210")
	var stp := roundf(sin(t * 3.0) * 2.0)
	draw_rect(Rect2(mx - 5 + stp, 82, 4, 11), mc)
	draw_rect(Rect2(mx + 1 - stp, 82, 4, 11), mc)
	_ellipse(Vector2(mx, 73), 9.0, 10.0, mc)
	draw_rect(Rect2(mx - 12, 67, 4, 12), mc)
	draw_rect(Rect2(mx + 8, 67, 4, 12), mc)
	var hx := mx + dir * 3.0
	draw_rect(Rect2(hx - 4, 57, 8, 8), mc)
	draw_rect(Rect2(hx + dir * 4.0 - 2.0, 61, 5, 4), mc)
	_poly([Vector2(hx - 4, 59), Vector2(hx - 2, 57), Vector2(hx - 9, 51)], Color("#d8ccb0"))
	_poly([Vector2(hx + 2, 57), Vector2(hx + 4, 59), Vector2(hx + 9, 51)], Color("#d8ccb0"))
	var glare := 0.6 + 0.4 * sin(t * 4.0)
	draw_rect(Rect2(hx - 2, 60, 1, 1), Color(1, 0.2, 0.1, glare))
	draw_rect(Rect2(hx + 1, 60, 1, 1), Color(1, 0.2, 0.1, glare))
	# its great double axe
	var ax := mx + dir * 10.0
	draw_rect(Rect2(ax, 54, 1, 26), Color("#4a3020"))
	_poly([Vector2(ax, 56), Vector2(ax - 6, 53), Vector2(ax - 6, 63), Vector2(ax, 60)], Color("#8a8a90"))
	_poly([Vector2(ax + 1, 56), Vector2(ax + 7, 53), Vector2(ax + 7, 63), Vector2(ax + 1, 60)], Color("#8a8a90"))
	# the near wall, cut by three gaps
	var wall := Color("#6a5a48")
	var joint := Color("#4a3e32")
	var gaps := [40.0, 128.0, 216.0]
	var segs := [[-8.0, 27.0], [53.0, 115.0], [141.0, 203.0], [229.0, 264.0]]
	draw_rect(Rect2(-8, 30, W + 16, 20), wall)
	for s in segs:
		var x0: float = s[0]
		var x1: float = s[1]
		draw_rect(Rect2(x0, 50, x1 - x0, 50), wall)
	for row in 9:
		var y := 31.0 + row * 8.0
		var off := 0.0 if row % 2 == 0 else 8.0
		if y + 7.0 < 50.0:
			draw_rect(Rect2(-8, y + 7, W + 16, 1), joint)
		else:
			for s in segs:
				var x0: float = s[0]
				var x1: float = s[1]
				draw_rect(Rect2(x0, y + 7, x1 - x0, 1), joint)
		for x in range(-8, W + 8, 16):
			var jx := float(x) + off
			var inside := false
			if y + 7.0 > 50.0:
				for gi in 3:
					var g: float = gaps[gi]
					if absf(jx - g) < 14.0:
						inside = true
			if not inside:
				draw_rect(Rect2(jx, y, 1, 7), joint)
	draw_rect(Rect2(-8, 28, W + 16, 3), Color("#8a7a62"))
	for gi in 3:
		var g: float = gaps[gi]
		draw_rect(Rect2(g - 16, 45, 32, 5), Color("#7a6a54"))
		draw_rect(Rect2(g - 3, 42, 6, 8), Color("#8a7a62"))
		draw_rect(Rect2(g - 13, 50, 3, 50), Color(0, 0, 0, 0.35))
		draw_rect(Rect2(g + 10, 50, 3, 50), Color(1, 0.7, 0.4, 0.08))
	# double-axe carvings and torches on the wall
	for lx in [84.0, 172.0]:
		draw_rect(Rect2(lx, 32, 1, 15), joint)
		_poly([Vector2(lx, 34), Vector2(lx - 6, 31), Vector2(lx - 6, 41), Vector2(lx, 38)], Color("#56483a"))
		_poly([Vector2(lx + 1, 34), Vector2(lx + 7, 31), Vector2(lx + 7, 41), Vector2(lx + 1, 38)], Color("#56483a"))
		_torch(lx, 62)
	# cobwebs in the gap corners
	for gi in 3:
		var g: float = gaps[gi]
		draw_line(Vector2(g - 10, 50), Vector2(g - 4, 56), Color(0.8, 0.8, 0.8, 0.3), 1.0)
		draw_line(Vector2(g - 10, 54), Vector2(g - 6, 50), Color(0.8, 0.8, 0.8, 0.3), 1.0)
	# worn flagstones
	_floor([["#4a3e32", 6], ["#463a2e", 8], ["#42362c", 10], ["#3e3228", 12], ["#3a2e26", 14], ["#362a22", 30]])
	var fy := 100.0
	for k in 6:
		var hgt := 6.0 + k * 3.0
		draw_rect(Rect2(-8, fy + hgt - 1, W + 16, 1), Color("#2a2018"))
		var sp := 20.0 + k * 6.0
		var x := -8.0 + (k % 2) * sp * 0.5
		while x < W + 8:
			draw_rect(Rect2(x, fy, 1, hgt), Color("#2a2018"))
			x += sp
		fy += hgt
	# a red thread unspooling out of the maze
	for x in range(40, W + 8):
		var f := float(x - 40) / float(W - 32)
		var y := 100.0 + f * 70.0 + sin(f * 9.0) * 6.0 * f
		draw_rect(Rect2(x, roundf(y), 1, 1), Color("#c02828"))
	# bones of those who never found the way out
	for b in [[24.0, 166.0], [228.0, 124.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		draw_circle(Vector2(bx, by), 3.5, Color("#d8d0bc"))
		draw_rect(Rect2(bx - 2, by + 2, 4, 2), Color("#d8d0bc"))
		draw_rect(Rect2(bx - 2, by - 1, 1, 1), Color("#2a2018"))
		draw_rect(Rect2(bx + 1, by - 1, 1, 1), Color("#2a2018"))
		draw_rect(Rect2(bx + 6, by + 2, 9, 2), Color("#c8c0aa"))
		draw_circle(Vector2(bx + 6, by + 3), 1.5, Color("#c8c0aa"))
		draw_circle(Vector2(bx + 15, by + 3), 1.5, Color("#c8c0aa"))
	# dust drifting in the torchlight
	for i in 12:
		var dx := 84.0 + (88.0 if i % 2 == 0 else 0.0) + sin(t * 0.7 + i) * 14.0
		var dy := 90.0 - fmod(t * 4.0 + i * 9.0, 50.0)
		draw_rect(Rect2(roundf(dx), roundf(dy), 1, 1), Color(1, 0.8, 0.5, 0.4))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.12, 0.06, 0.2))


# ---- ice cave: icicles, a frozen mammoth in the wall, a frozen waterfall

func _bg_icecave() -> void:
	_sky(["#0a1a2e", "#0e2236", "#122a40", "#16324a", "#1a3a54", "#1e425e", "#224a68", "#265272"])
	# faceted back wall of blue ice
	for i in 18:
		var x := -8.0 + i * 16.0
		var top := 26.0 + float((i * 17) % 18)
		draw_rect(Rect2(x, top, 16, 100 - top), Color("#3a7ab0") if i % 2 == 0 else Color("#346ea2"))
		draw_rect(Rect2(x + 3, top + 4, 2, 92 - top), Color(0.8, 0.95, 1.0, 0.12))
		draw_rect(Rect2(x + 12, top + 2, 1, 96 - top), Color(0.1, 0.2, 0.4, 0.3))
	# a mammoth frozen deep in the ice
	var mc := Color(0.05, 0.12, 0.25, 0.55)
	_ellipse(Vector2(60, 72), 16.0, 11.0, mc)
	draw_circle(Vector2(76, 66), 7.0, mc)
	draw_rect(Rect2(80, 68, 3, 14), mc)
	draw_rect(Rect2(78, 80, 3, 2), mc)
	for lx in [48.0, 56.0, 64.0, 70.0]:
		draw_rect(Rect2(lx, 78, 4, 12), mc)
	draw_arc(Vector2(84, 70), 6.0, 0.0, PI * 0.8, 8, Color(0.9, 0.95, 1.0, 0.5), 1.0)
	draw_rect(Rect2(40, 56, 50, 36), Color(0.6, 0.85, 1.0, 0.12))
	for k in 4:
		draw_line(Vector2(42 + k * 12, 92), Vector2(54 + k * 12, 56), Color(1, 1, 1, 0.12), 1.0)
	# a frozen waterfall pouring from a crack
	for k in 7:
		var wx := 198.0 + k * 4.0
		draw_rect(Rect2(wx, 24 + (k % 3) * 2, 4, 76 - (k % 3) * 2), Color("#b8e4f4") if k % 2 == 0 else Color("#9ad4ec"))
	for k in 3:
		var sy := fmod(t * 20.0 + k * 26.0, 76.0) + 24.0
		draw_rect(Rect2(200 + k * 8, sy, 2, 6), Color(1, 1, 1, 0.7))
	_ellipse(Vector2(212, 100), 20.0, 5.0, Color("#c8ecf8"))
	# a shaft of daylight through a hole in the roof
	_poly([Vector2(140, -8), Vector2(164, -8), Vector2(190, 104), Vector2(118, 104)], Color(0.8, 0.95, 1.0, 0.10))
	# the dark rock roof with icicles
	draw_rect(Rect2(-8, -8, W + 16, 32), Color("#0e1a28"))
	draw_rect(Rect2(142, -8, 20, 32), Color("#4a6a88"))
	for i in 25:
		var ix := float(i * 11) + float((i * 5) % 4)
		var ln := 8.0 + float((i * 7) % 14)
		_poly([Vector2(ix - 2, 23), Vector2(ix + 3, 23), Vector2(ix, 23 + ln)], Color("#a8d8f0"))
		draw_rect(Rect2(ix - 1, 24, 1, ln * 0.5), Color(1, 1, 1, 0.6))
		if i % 4 == 1:
			var dy := 23.0 + ln + fmod(t * 50.0 + i * 13.0, 130.0)
			if dy < 150.0:
				draw_rect(Rect2(ix, roundf(dy), 1, 2), Color(0.85, 0.95, 1.0, 0.8))
	# ice pillars where icicle met icy mound
	for px in [18.0, 238.0]:
		_poly([Vector2(px - 7, 20), Vector2(px + 7, 20), Vector2(px + 4, 62), Vector2(px - 4, 62)], Color("#7ab8e0"))
		_poly([Vector2(px - 4, 62), Vector2(px + 4, 62), Vector2(px + 9, 106), Vector2(px - 9, 106)], Color("#7ab8e0"))
		draw_rect(Rect2(px - 2, 22, 2, 84), Color(1, 1, 1, 0.3))
		draw_rect(Rect2(px + 3, 30, 1, 70), Color(0.2, 0.4, 0.6, 0.4))
	# glassy floor with reflections and snow patches
	_floor([["#a8d4ec", 6], ["#9ccce8", 8], ["#90c4e2", 10], ["#84bad8", 12], ["#78b0d0", 14], ["#6ca6c8", 30]])
	for k in 5:
		draw_rect(Rect2(140 + k * 8, 100, 3, 80), Color(1, 1, 1, 0.08))
	for x in range(198, 226, 4):
		draw_rect(Rect2(x, 104, 4, 20), Color(0.8, 0.95, 1.0, 0.12))
	for s in [[30.0, 140.0, 16.0], [226.0, 160.0, 20.0], [120.0, 172.0, 24.0], [60.0, 110.0, 10.0]]:
		var sx: float = s[0]
		var sy: float = s[1]
		var sr: float = s[2]
		_ellipse(Vector2(sx, sy), sr, 3.0, Color("#eef8fc"))
	for i in 16:
		var cx := float((i * 61) % W)
		var cy := 106.0 + float((i * 29) % 66)
		draw_rect(Rect2(cx, cy, 5, 1), Color(1, 1, 1, 0.3))
	_crystal(44.0, 108.0, 12.0, Color("#a0e8ff"))
	_crystal(50.0, 108.0, 8.0, Color("#a0e8ff"))
	_crystal(206.0, 112.0, 14.0, Color("#a0e8ff"))
	# glints twinkling in the ice
	for i in 20:
		var gx := float((i * 83) % W)
		var gy := 26.0 + float((i * 47) % 150)
		var tw := sin(t * 3.0 + i * 1.7)
		if tw > 0.7:
			draw_rect(Rect2(gx, gy, 1, 1), Color.WHITE)
			draw_rect(Rect2(gx - 1, gy, 3, 1), Color(1, 1, 1, 0.4))
			draw_rect(Rect2(gx, gy - 1, 1, 3), Color(1, 1, 1, 0.4))
	# breath of cold mist
	for i in 5:
		var fx := fmod(i * 53.0 + t * 5.0, W + 80.0) - 40.0
		_ellipse(Vector2(fx, 100.0 + float((i * 23) % 60)), 34.0, 4.0, Color(0.9, 0.97, 1.0, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.5, 0.7, 0.15))


# ---- burning town: timber houses ablaze, smoke and embers, a cobbled square

func _fire(x: float, base: float, h: float) -> void:
	draw_circle(Vector2(x, base - h * 0.4), h * 0.9, _em(Color(1, 0.5, 0.1, 0.10)))
	var cols := [Color("#b01c0c"), Color("#e04818"), Color("#f07820"), Color("#f8a830"), Color("#ffe070")]
	for k in 5:
		var fl := sin(t * (9.0 + k * 2.3) + x * 0.7 + k) * 0.5 + 0.5
		var w := h * (0.42 - k * 0.07)
		var hh := h * (0.65 + fl * 0.35) * (1.0 - k * 0.14)
		var ox := sin(t * 6.0 + k + x) * 1.2
		var c: Color = _em(cols[k])
		_poly([Vector2(x + ox - w, base), Vector2(x + ox + sin(t * 5.0 + k) * 2.0, base - hh), Vector2(x + ox + w, base)], c)
		if k == 0:
			var f2 := sin(t * 11.0 + x) * 0.5 + 0.5
			_poly([Vector2(x - w * 1.2, base), Vector2(x - w * 0.8, base - h * (0.4 + f2 * 0.3)), Vector2(x - w * 0.2, base)], c)
			_poly([Vector2(x + w * 0.2, base), Vector2(x + w * 0.8, base - h * (0.5 - f2 * 0.2)), Vector2(x + w * 1.2, base)], c)


func _bg_burningtown() -> void:
	_sky(["#1a0a0a", "#2a0e0a", "#3a140c", "#4e1a0e", "#622210", "#782c12", "#8e3614", "#a44216"])
	# smoke columns rolling up and leaning in the wind
	for i in 14:
		var src: float = [30.0, 128.0, 220.0][i % 3]
		var ph := fmod(t * 0.12 + i / 14.0, 1.0)
		var sx := src + ph * 60.0 + sin(t * 0.8 + i) * 4.0
		var sy := 60.0 - ph * 90.0
		draw_circle(Vector2(sx, sy), 6.0 + ph * 16.0, Color(0.12, 0.08, 0.08, 0.45 * (1.0 - ph * 0.6)))
	# far rooftops, a steeple ablaze
	for i in 12:
		var x := -8.0 + i * 23.0
		var h := 14.0 + float((i * 11) % 14)
		draw_rect(Rect2(x, 86 - h, 22, h + 14), Color("#24100c"))
		_poly([Vector2(x - 1, 86 - h), Vector2(x + 11, 76 - h), Vector2(x + 23, 86 - h)], Color("#24100c"))
		if i % 3 == 1:
			draw_rect(Rect2(x + 8, 90 - h, 4, 4), Color("#f09030"))
	draw_rect(Rect2(122, 34, 12, 60), Color("#1e0c0a"))
	_poly([Vector2(120, 34), Vector2(128, 14), Vector2(136, 34)], Color("#1e0c0a"))
	_fire(128.0, 36.0, 16.0)
	# timber-framed houses burning
	for hs in [[6.0, 46.0, 52.0], [196.0, 54.0, 48.0]]:
		var x0: float = hs[0]
		var w: float = hs[1]
		var top: float = hs[2]
		draw_rect(Rect2(x0, top, w, 100 - top), Color("#7a5a40"))
		for k in 4:
			draw_rect(Rect2(x0 + k * (w - 3) / 3.0, top, 3, 100 - top), Color("#2a1810"))
		draw_rect(Rect2(x0, top + 16, w, 3), Color("#2a1810"))
		draw_line(Vector2(x0 + 2, top + 16), Vector2(x0 + w / 3.0, top), Color("#2a1810"), 2.0)
		_poly([Vector2(x0 - 4, top), Vector2(x0 + w * 0.5, top - 20), Vector2(x0 + w + 4, top)], Color("#3a1e14"))
		for k in 2:
			var wx := x0 + 8.0 + k * (w - 22.0)
			var fl := 0.7 + 0.3 * sin(t * 13.0 + wx)
			draw_rect(Rect2(wx, top + 24, 8, 9), Color(1, 0.6 * fl, 0.15, 1))
			draw_rect(Rect2(wx + 3, top + 24, 1, 9), Color("#2a1810"))
		draw_rect(Rect2(x0 + w * 0.5 - 4, 86, 9, 14), Color("#2a1810"))
		_fire(x0 + w * 0.35, top - 6.0, 22.0)
		_fire(x0 + w * 0.7, top - 2.0, 16.0)
	# the house in the middle has fallen in: bare rafters over a blaze
	draw_rect(Rect2(98, 62, 60, 38), Color("#5a4030"))
	for k in 5:
		draw_rect(Rect2(98 + k * 14, 62, 3, 38), Color("#2a1810"))
	draw_line(Vector2(96, 62), Vector2(128, 42), Color("#2a1810"), 3.0)
	draw_line(Vector2(128, 42), Vector2(144, 54), Color("#2a1810"), 3.0)
	draw_line(Vector2(110, 62), Vector2(150, 50), Color("#2a1810"), 2.0)
	_fire(114.0, 66.0, 26.0)
	_fire(140.0, 64.0, 30.0)
	_fire(128.0, 98.0, 14.0)
	# the cobbled square, lit orange
	_floor([["#5a3a2a", 6], ["#543628", 8], ["#4e3226", 10], ["#482e24", 12], ["#422a22", 14], ["#3c2620", 30]])
	for i in 60:
		var cx := float((i * 37) % (W + 8)) - 4.0
		var cy := 102.0 + float((i * 23) % 74)
		draw_rect(Rect2(cx, cy, 4, 2), Color("#6a4632") if i % 2 == 0 else Color("#38221a"))
	# the town well in the middle
	draw_rect(Rect2(118, 102, 20, 10), Color("#6a6a6a"))
	draw_rect(Rect2(118, 102, 20, 2), Color("#8a8a8a"))
	draw_rect(Rect2(120, 88, 2, 14), Color("#3a2418"))
	draw_rect(Rect2(134, 88, 2, 14), Color("#3a2418"))
	_poly([Vector2(116, 90), Vector2(128, 82), Vector2(140, 90)], Color("#4a2a1a"))
	# a burning beam and an overturned cart
	draw_line(Vector2(18, 132), Vector2(52, 124), Color("#2a1810"), 4.0)
	_fire(36.0, 128.0, 12.0)
	draw_rect(Rect2(214, 112, 28, 10), Color("#6a4428"))
	draw_circle(Vector2(220, 112), 5.0, Color("#3a2418"))
	draw_circle(Vector2(220, 112), 1.5, Color("#8a6a4a"))
	draw_circle(Vector2(240, 124), 3.0, Color("#3a2418"))
	_fire(228.0, 112.0, 10.0)
	# rising embers and falling ash
	for i in 30:
		var ey := 170.0 - fmod(t * (20.0 + (i % 5) * 6.0) + i * 23.0, 180.0)
		var ex := fmod(i * 47.0 + t * 8.0 + sin(t * 2.0 + i) * 8.0, W + 16.0) - 8.0
		var a := 0.5 + 0.5 * sin(t * 9.0 + i)
		draw_rect(Rect2(roundf(ex), roundf(ey), 1, 1), Color(1, 0.6 + a * 0.3, 0.2, 0.5 + a * 0.5))
	_falling(10, [Color("#4a4440"), Color("#7a7068")], 175.0)
	var glow := 0.06 + 0.02 * sin(t * 7.0)
	draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(1, 0.4, 0.1, glow))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.08, 0.04, 0.3))


# ---- sunken temple: a drowned step pyramid, a toppled stone head, an eel

func _bg_sunkentemple() -> void:
	_sky(["#062a2e", "#08323a", "#0a3a42", "#0c424a", "#0e4a52", "#10525a", "#125a60", "#146266"])
	# light rays from the surface far above
	for i in 5:
		var rx := 20.0 + i * 52.0 + sin(t * 0.4 + i) * 10.0
		_poly([Vector2(rx, -8), Vector2(rx + 12, -8), Vector2(rx - 16, 104), Vector2(rx - 34, 104)], Color(0.7, 1.0, 0.9, 0.05))
	# the step pyramid, overgrown
	var stone := Color("#3a5a52")
	for k in 5:
		var w := 168.0 - k * 30.0
		var y := 88.0 - k * 12.0
		draw_rect(Rect2(128 - w * 0.5, y, w, 12), stone.darkened(k * 0.04))
		draw_rect(Rect2(128 - w * 0.5, y, w, 1), Color("#5a7a70"))
		for x in range(int(128 - w * 0.5) + 6, int(128 + w * 0.5), 12):
			draw_rect(Rect2(x, y + 1, 1, 11), Color("#2a4440"))
		for j in 3:
			var sx := 128.0 - w * 0.5 + float((j * 37 + k * 13) % int(w))
			draw_rect(Rect2(sx, y + 1, 6, 3), Color("#3a7a4a"))
	# the central stair
	draw_rect(Rect2(120, 40, 16, 60), Color("#4a6a60"))
	for y in range(40, 100, 3):
		draw_rect(Rect2(120, y, 16, 1), Color("#2e4a44"))
	# the shrine on top with a glowing door
	draw_rect(Rect2(112, 24, 32, 18), Color("#34544c"))
	_poly([Vector2(108, 25), Vector2(128, 16), Vector2(148, 25)], Color("#2e4a44"))
	var pulse := 0.5 + 0.5 * sin(t * 1.5)
	draw_circle(Vector2(128, 34), 14.0, Color(0.3, 1.0, 0.9, 0.08 + pulse * 0.06))
	draw_rect(Rect2(123, 28, 10, 14), Color(0.4, 1.0, 0.9, 0.6 + pulse * 0.3))
	# glowing glyphs on the tiers
	for i in 8:
		var gx: float = [70.0, 90.0, 160.0, 180.0, 100.0, 152.0, 82.0, 172.0][i]
		var gy: float = [92.0, 92.0, 92.0, 92.0, 70.0, 70.0, 80.0, 80.0][i]
		var a := 0.3 + 0.7 * maxf(0.0, sin(t * 1.2 + i * 0.8))
		draw_rect(Rect2(gx, gy, 3, 1), Color(0.4, 1.0, 0.9, a))
		draw_rect(Rect2(gx + 1, gy - 2, 1, 5), Color(0.4, 1.0, 0.9, a))
	# a mossy column, broken, with an eel weaving out of it
	draw_rect(Rect2(16, 48, 14, 56), Color("#4a6a5a"))
	draw_rect(Rect2(18, 48, 2, 56), Color("#6a8a78"))
	draw_rect(Rect2(26, 48, 4, 56), Color("#2e4a40"))
	_poly([Vector2(16, 48), Vector2(20, 42), Vector2(24, 46), Vector2(30, 40), Vector2(30, 48)], Color("#4a6a5a"))
	draw_rect(Rect2(13, 98, 20, 6), Color("#3e5e50"))
	var ein := 0.5 + 0.5 * sin(t * 0.5)
	var head := Vector2(30, 60)
	for k in 14:
		var f := float(k) / 14.0
		var ex := 30.0 + f * 40.0 * ein + sin(t * 3.0 - k * 0.6) * 3.0
		var ey := 60.0 + sin(t * 2.0 - k * 0.5) * 4.0 + f * 6.0
		if ex > 30.0:
			draw_circle(Vector2(ex, ey), 1.8 + f * 0.8, Color("#5a6a2a") if k % 3 != 0 else Color("#6a7a3a"))
			head = Vector2(ex, ey)
	if head.x > 34.0:
		draw_rect(Rect2(roundf(head.x), roundf(head.y) - 1, 1, 1), Color("#f0e040"))
	# a toppled stone head lying on its side
	_ellipse(Vector2(222, 92), 22.0, 13.0, Color("#4a645a"))
	_ellipse(Vector2(222, 92), 18.0, 10.0, Color("#56706a"))
	draw_rect(Rect2(212, 84, 8, 2), Color("#24383a"))
	draw_rect(Rect2(226, 84, 8, 2), Color("#24383a"))
	draw_rect(Rect2(221, 87, 3, 7), Color("#3a5450"))
	draw_rect(Rect2(214, 98, 16, 2), Color("#24383a"))
	for k in 4:
		draw_rect(Rect2(204 + k * 10, 80 + (k % 2) * 2, 3, 6 + k), Color("#3a7a4a"))
	# sand floor with sunken paving
	_floor([["#8a9a7a", 6], ["#829272", 8], ["#7a8a6c", 10], ["#728266", 12], ["#6a7a60", 14], ["#62725a", 30]])
	for k in 6:
		var y := 104.0 + k * 12.0
		draw_rect(Rect2(60 - k * 6, y, 136 + k * 12, 1), Color("#5a6a52"))
	for k in 7:
		var x := 60.0 + k * 22.0
		draw_line(Vector2(x, 104), Vector2(x + (x - 128.0) * 0.6, 176), Color("#5a6a52"), 1.0)
	# caustic light dancing on the sand
	for i in 16:
		var cx := float((i * 53) % W) + sin(t * 1.3 + i) * 4.0
		var cy := 106.0 + float((i * 31) % 64)
		draw_rect(Rect2(roundf(cx), roundf(cy), 6, 1), Color(0.8, 1.0, 0.9, 0.15 + 0.1 * sin(t * 2.0 + i)))
	# kelp swaying
	for kx in [6.0, 46.0, 190.0, 250.0]:
		for j in 16:
			var sw := roundf(sin(t * 1.4 + kx + j * 0.3) * float(j) * 0.3)
			draw_rect(Rect2(kx + sw, 120 - j * 4, 2, 4), Color("#2a6a3a") if j % 2 == 0 else Color("#3a7a40"))
	# a school of fish and rising bubbles
	for i in 7:
		var fx := fmod(t * 14.0 + i * 9.0, W + 60.0) - 30.0
		var fy := 50.0 + sin(t + i * 0.9) * 3.0 + float((i * 5) % 12)
		draw_rect(Rect2(roundf(fx), roundf(fy), 4, 2), Color("#c0d8c0"))
		draw_rect(Rect2(roundf(fx) - 2, roundf(fy), 2, 2), Color("#8ab0a0"))
	for i in 10:
		var by := 170.0 - fmod(t * 18.0 + i * 31.0, 170.0)
		var bx := float((i * 71) % W) + sin(t * 2.0 + i) * 2.0
		draw_arc(Vector2(bx, by), 1.5, 0.0, TAU, 8, Color(0.8, 1.0, 1.0, 0.5), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.25, 0.2, 0.2))


# ---- tentacle pit: an abyssal maw ringed by rock, writhing tentacles

func _tentacle(x: float, base: float, h: float, r: float, ph: float, col: Color) -> void:
	var n := int(h / 2.0)
	var pts: Array = []
	for k in n:
		var f := float(k) / float(n)
		var px := x + sin(t * 1.3 + ph + f * 4.0) * f * h * 0.3
		pts.append(Vector3(px, base - f * h, r * (1.0 - f * 0.85)))
	for p in pts:
		var v: Vector3 = p
		draw_circle(Vector2(v.x, v.y), v.z + 1.0, col.darkened(0.5))
	for p in pts:
		var v: Vector3 = p
		draw_circle(Vector2(v.x, v.y), v.z, col)
	for k in range(2, n, 4):
		var v: Vector3 = pts[k]
		draw_circle(Vector2(v.x + v.z * 0.5, v.y), maxf(1.0, v.z * 0.35), Color("#e0b0d0"))


func _bg_tentaclepit() -> void:
	_sky(["#0e0612", "#140818", "#1a0a1e", "#200c24", "#260e2a", "#2c1030", "#321236", "#38143c"])
	# cavern walls
	for i in 20:
		var rx := -8.0 + i * 14.0
		var top := 20.0 + float((i * 23) % 40)
		draw_rect(Rect2(rx, top, 14, 100 - top), Color("#1e1424") if i % 2 == 0 else Color("#22162a"))
		draw_rect(Rect2(rx, top, 14, 2), Color("#2e2036"))
	# eyes opening and closing in the dark
	for i in 7:
		var ex := 14.0 + float((i * 67) % 228)
		var ey := 30.0 + float((i * 29) % 44)
		var open := sin(t * 0.7 + i * 2.1)
		if open > 0.2:
			var hgt := 1.0 if open < 0.5 else 2.0
			draw_rect(Rect2(ex, ey, 2, hgt), Color("#f0e040"))
			draw_rect(Rect2(ex + 5, ey, 2, hgt), Color("#f0e040"))
	# slime dripping from the roof
	for i in 8:
		var dx := 10.0 + i * 32.0 + float((i * 7) % 11)
		var ln := 6.0 + float((i * 13) % 12)
		draw_rect(Rect2(dx, 20, 2, ln), Color("#6aa040"))
		var dy := 20.0 + ln + fmod(t * 30.0 + i * 19.0, 90.0)
		draw_rect(Rect2(dx, roundf(dy), 2, 2), Color("#8ac050"))
	# the pit: a glowing maw
	_ellipse(Vector2(128, 98), 110.0, 16.0, Color("#3a5a2a"))
	_ellipse(Vector2(128, 98), 104.0, 13.0, Color("#0a0410"))
	var pulse := 0.5 + 0.5 * sin(t * 1.1)
	_ellipse(Vector2(128, 100), 70.0, 6.0, Color(0.5, 1.0, 0.3, 0.08 + pulse * 0.08))
	# tentacles rising out of it
	_tentacle(40.0, 104.0, 56.0, 6.0, 0.0, Color("#6a2a6a"))
	_tentacle(92.0, 104.0, 74.0, 7.0, 1.7, Color("#7a3070"))
	_tentacle(132.0, 104.0, 84.0, 8.0, 3.1, Color("#6a2a6a"))
	_tentacle(172.0, 104.0, 68.0, 7.0, 4.4, Color("#7a3070"))
	_tentacle(222.0, 104.0, 52.0, 6.0, 5.5, Color("#6a2a6a"))
	# the rock lip of the pit
	for x in range(-8, W + 8, 4):
		draw_rect(Rect2(x, 100 + float((x * 7) % 3), 4, 6), Color("#2e2432"))
	# the slimy ledge
	_floor([["#3a2e3a", 6], ["#362a36", 8], ["#322632", 10], ["#2e222e", 12], ["#2a1e2a", 14], ["#261a26", 30]])
	# cracks glowing green
	for c in [[30.0, 130.0], [150.0, 160.0], [210.0, 140.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		var g := Color(0.5, 1.0, 0.3, 0.4 + pulse * 0.4)
		draw_line(Vector2(cx, cy), Vector2(cx + 8, cy + 3), g, 1.0)
		draw_line(Vector2(cx + 8, cy + 3), Vector2(cx + 14, cy + 1), g, 1.0)
		draw_line(Vector2(cx + 8, cy + 3), Vector2(cx + 10, cy + 8), g, 1.0)
	# bubbling slime pools
	for p in [[60.0, 170.0], [200.0, 118.0]]:
		var px: float = p[0]
		var py: float = p[1]
		_ellipse(Vector2(px, py), 14.0, 3.0, Color("#4a8a30"))
		_ellipse(Vector2(px, py), 10.0, 2.0, Color("#6aaa40"))
		var bph := fmod(t * 0.8 + px, 1.0)
		draw_arc(Vector2(px - 4 + px * 0.01, py - 1), 1.0 + bph * 2.0, PI, TAU, 8, Color(0.6, 1.0, 0.4, 1.0 - bph), 1.0)
	# bones and a broken sword
	draw_circle(Vector2(236, 166), 3.5, Color("#c8c0b0"))
	draw_rect(Rect2(234, 165, 1, 1), Color("#1a1020"))
	draw_rect(Rect2(237, 165, 1, 1), Color("#1a1020"))
	draw_line(Vector2(14, 150), Vector2(28, 146), Color("#9a9aa0"), 2.0)
	draw_rect(Rect2(10, 149, 4, 3), Color("#5a3a20"))
	# small tentacles bursting from cracks in the ledge
	_tentacle(4.0, 182.0, 40.0, 5.0, 2.2, Color("#7a3070"))
	_tentacle(252.0, 182.0, 46.0, 5.0, 0.9, Color("#6a2a6a"))
	# spores rising from the depths
	for i in 14:
		var sy := 100.0 - fmod(t * (6.0 + i % 4) + i * 13.0, 90.0)
		var sx := 40.0 + float((i * 41) % 176) + sin(t + i) * 4.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 1, 1), Color(0.6, 1.0, 0.4, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.5, 0.2, 0.08))


# ---- war room: a wall map, banners, a strategy table, the army camped outside

func _bg_warroom() -> void:
	_sky(["#2a2026", "#2e2428", "#32262a", "#36282c", "#3a2c2e", "#3e2e30", "#423032", "#463434"])
	# stone back wall
	var wall := Color("#4a3a32")
	draw_rect(Rect2(-8, 20, W + 16, 80), wall)
	for row in 10:
		var y := 20.0 + row * 8.0
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#3a2c26"))
		for x in range(-8 + (row % 2) * 9, W + 8, 18):
			draw_rect(Rect2(x, y, 1, 8), Color("#3a2c26"))
	# arched windows onto the night camp
	for wx in [30.0, 226.0]:
		draw_rect(Rect2(wx - 14, 34, 28, 50), Color("#6a5a4a"))
		draw_circle(Vector2(wx, 34), 14.0, Color("#6a5a4a"))
		draw_rect(Rect2(wx - 11, 34, 22, 48), Color("#141a34"))
		draw_circle(Vector2(wx, 34), 11.0, Color("#141a34"))
		for k in 6:
			draw_rect(Rect2(wx - 9 + float((k * 7) % 18), 26 + float((k * 11) % 20), 1, 1), Color(1, 1, 0.9, 0.7))
		draw_rect(Rect2(wx - 11, 66, 22, 16), Color("#0e1222"))
		for k in 3:
			var tx: float = wx - 8.0 + k * 7.0
			_poly([Vector2(tx - 3, 70), Vector2(tx, 65), Vector2(tx + 3, 70)], Color("#3a3428"))
			var fl := 0.6 + 0.4 * sin(t * 11.0 + tx)
			draw_rect(Rect2(tx + 1, 74 + (k % 2) * 3, 1, 1), Color(1, 0.6 * fl + 0.2, 0.2, 1))
		draw_rect(Rect2(wx - 1, 22, 2, 60), Color("#3a2c26"))
		draw_rect(Rect2(wx - 11, 50, 22, 2), Color("#3a2c26"))
		draw_rect(Rect2(wx - 15, 82, 30, 4), Color("#7a6a58"))
	# the great wall map of the realm
	draw_rect(Rect2(84, 30, 88, 48), Color("#5a3a20"))
	draw_rect(Rect2(87, 33, 82, 42), Color("#d8c090"))
	_ellipse(Vector2(110, 52), 16.0, 12.0, Color("#a8b070"))
	_ellipse(Vector2(146, 48), 18.0, 10.0, Color("#a8b070"))
	_ellipse(Vector2(140, 64), 10.0, 6.0, Color("#a8b070"))
	draw_line(Vector2(100, 46), Vector2(118, 58), Color("#6a90b0"), 1.0)
	draw_line(Vector2(150, 42), Vector2(136, 54), Color("#6a90b0"), 1.0)
	for m in [[106.0, 50.0], [140.0, 46.0], [150.0, 52.0], [138.0, 64.0]]:
		var mx: float = m[0]
		var my: float = m[1]
		_poly([Vector2(mx - 2, my), Vector2(mx, my - 3), Vector2(mx + 2, my)], Color("#5a4a3a"))
	var ap := fmod(t * 0.3, 1.0)
	draw_line(Vector2(104, 60), Vector2(104 + ap * 30.0, 60 - ap * 10.0), Color("#c02020"), 2.0)
	draw_line(Vector2(160, 66), Vector2(160 - ap * 18.0, 66 - ap * 12.0), Color("#2040a0"), 2.0)
	draw_circle(Vector2(128, 50), 2.0, Color("#c02020"))
	# banners either side of the map
	for b in [[70.0, "#a02020"], [186.0, "#2040a0"]]:
		var bx: float = b[0]
		var bs: String = b[1]
		var bc := Color(bs)
		var sw := roundf(sin(t * 0.8 + bx) * 0.6)
		draw_rect(Rect2(bx - 8, 24, 16, 2), Color("#8a7040"))
		draw_rect(Rect2(bx - 6 + sw, 26, 12, 46), bc)
		_poly([Vector2(bx - 6 + sw, 72), Vector2(bx + sw, 72), Vector2(bx - 6 + sw, 78)], bc)
		_poly([Vector2(bx + sw, 72), Vector2(bx + 6 + sw, 72), Vector2(bx + 6 + sw, 78)], bc)
		draw_circle(Vector2(bx + sw, 44), 4.0, Color("#e0c040"))
		draw_rect(Rect2(bx - 1 + sw, 40, 2, 8), bc)
	# the chandelier
	draw_rect(Rect2(127, 20, 2, 4), Color("#3a3030"))
	draw_rect(Rect2(116, 24, 24, 2), Color("#5a4a3a"))
	for k in 4:
		var cx := 118.0 + k * 6.0
		var fl := sin(t * 17.0 + k) * 0.5
		draw_circle(Vector2(cx, 21), 5.0, Color(1, 0.8, 0.4, 0.10))
		draw_rect(Rect2(cx, 21, 1, 3), Color("#f0e8d0"))
		draw_rect(Rect2(cx, 19 + fl, 1, 2), Color("#ffc040"))
	_torch(54.0, 52.0)
	_torch(202.0, 52.0)
	# a weapon rack and an armour stand
	draw_rect(Rect2(4, 60, 20, 2), Color("#5a3a20"))
	draw_rect(Rect2(4, 92, 20, 2), Color("#5a3a20"))
	for k in 3:
		var sx := 7.0 + k * 6.0
		draw_rect(Rect2(sx, 46, 1, 54), Color("#7a5a3a"))
		_poly([Vector2(sx - 2, 47), Vector2(sx + 0.5, 40), Vector2(sx + 3, 47)], Color("#b0b0b8"))
	draw_rect(Rect2(250, 60, 1, 40), Color("#5a3a20"))
	draw_rect(Rect2(244, 64, 13, 16), Color("#8a8a94"))
	draw_rect(Rect2(244, 64, 13, 2), Color("#a8a8b0"))
	draw_rect(Rect2(246, 54, 9, 9), Color("#8a8a94"))
	draw_rect(Rect2(247, 58, 7, 1), Color("#1a1a20"))
	_ellipse(Vector2(240, 82), 6.0, 8.0, Color("#6a2020"))
	draw_rect(Rect2(239, 76, 2, 12), Color("#d0b040"))
	# plank floor and a red runner
	_floor([["#5a3c26", 6], ["#563a24", 8], ["#523622", 10], ["#4c3220", 12], ["#462e1e", 14], ["#402a1c", 30]])
	for k in 9:
		var x := 128.0 + (k - 4) * 34.0
		draw_line(Vector2(128 + (x - 128.0) * 0.7, 100), Vector2(128 + (x - 128.0) * 1.6, 180), Color("#3a2618"), 1.0)
	_poly([Vector2(108, 100), Vector2(148, 100), Vector2(176, 180), Vector2(80, 180)], Color("#7a1e1e"))
	_poly([Vector2(111, 100), Vector2(113, 100), Vector2(87, 180), Vector2(84, 180)], Color("#c0a040"))
	_poly([Vector2(143, 100), Vector2(145, 100), Vector2(172, 180), Vector2(169, 180)], Color("#c0a040"))
	# the strategy table with figurines being moved
	draw_rect(Rect2(100, 104, 3, 12), Color("#3a2414"))
	draw_rect(Rect2(153, 104, 3, 12), Color("#3a2414"))
	_poly([Vector2(98, 96), Vector2(158, 96), Vector2(162, 104), Vector2(94, 104)], Color("#6a4428"))
	_poly([Vector2(104, 97), Vector2(152, 97), Vector2(155, 102), Vector2(101, 102)], Color("#c8b080"))
	draw_rect(Rect2(94, 104, 68, 2), Color("#4a2e18"))
	for k in 5:
		var fx := 108.0 + k * 9.0
		draw_rect(Rect2(fx, 96 + (k % 2), 2, 3), Color("#c02020") if k < 3 else Color("#2040a0"))
	var slide := roundf(sin(t * 0.6) * 4.0)
	draw_rect(Rect2(130 + slide, 97, 2, 3), Color("#c02020"))
	draw_rect(Rect2(150, 92, 1, 5), Color("#f0e8d0"))
	draw_rect(Rect2(150, 90 + sin(t * 15.0) * 0.5, 1, 2), Color("#ffc040"))
	draw_circle(Vector2(150, 91), 5.0, Color(1, 0.8, 0.4, 0.10))
	draw_line(Vector2(118, 99), Vector2(120, 92), Color("#b0b0b8"), 1.0)
	draw_rect(Rect2(119, 91, 3, 1), Color("#8a6a30"))
	# dust motes in the candlelight
	for i in 8:
		var dx := 110.0 + sin(t * 0.5 + i * 1.3) * 30.0
		var dy := 40.0 + fmod(t * 3.0 + i * 11.0, 60.0)
		draw_rect(Rect2(roundf(dx), roundf(dy), 1, 1), Color(1, 0.9, 0.6, 0.3))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.2))


# ---- ghoul wastes: endless night over white sand, quartz trees, masked ghouls

func _quartztree(x: float, base: float, h: float) -> void:
	var c := Color("#e8f0f0")
	var s := Color("#a8c0c8")
	_poly([Vector2(x - 2, base), Vector2(x - 1, base - h), Vector2(x + 1, base - h), Vector2(x + 2, base)], c)
	draw_rect(Rect2(x + 1, base - h, 1, h), s)
	for j in 4:
		var by := base - h * (0.4 + j * 0.15)
		var dir := 1.0 if j % 2 == 0 else -1.0
		var tip := Vector2(x + dir * h * (0.35 - j * 0.05), by - h * 0.2)
		draw_line(Vector2(x, by), tip, c, 2.0 if j < 2 else 1.0)
		draw_line(tip, tip + Vector2(dir * 2.0, -h * 0.12), c, 1.0)
		draw_line(tip, tip + Vector2(-dir * 3.0, -h * 0.08), s, 1.0)


func _bg_ghoulwastes() -> void:
	_sky(["#04040a", "#06060e", "#080812", "#0a0a16", "#0c0c1a", "#0e0e1e", "#101022", "#121226"])
	_stars(24, 80.0)
	# a pale crescent moon that never sets
	draw_circle(Vector2(200, 42), 24.0, Color(0.9, 0.9, 1.0, 0.06))
	draw_circle(Vector2(200, 42), 14.0, Color("#f0f0e8"))
	draw_circle(Vector2(206, 38), 13.0, Color("#0a0a16"))
	# a rift tearing open in the sky, eyes in the dark
	var open := clampf(sin(t * 0.4) * 1.4, 0.0, 1.0)
	if open > 0.0:
		for y in range(26, 62):
			var f := float(y - 26) / 36.0
			var w := open * (sin(f * PI) * 7.0 + float((y * 7) % 3))
			var sk := sin(f * 5.0) * 3.0
			draw_rect(Rect2(roundf(64 - w + sk) - 1, y, roundf(w * 2.0) + 2, 1), Color("#3a1a4a"))
			draw_rect(Rect2(roundf(64 - w + sk), y, roundf(w * 2.0), 1), Color("#000000"))
		if open > 0.7:
			draw_rect(Rect2(61, 42, 2, 1), Color("#f04040"))
			draw_rect(Rect2(66, 42, 2, 1), Color("#f04040"))
	# a ruined white citadel on the horizon
	var cit := Color("#5a5a68")
	draw_rect(Rect2(140, 72, 90, 18), cit)
	for tw in [[146.0, 50.0, 8.0], [170.0, 40.0, 10.0], [196.0, 56.0, 8.0], [218.0, 46.0, 7.0]]:
		var tx: float = tw[0]
		var ty: float = tw[1]
		var tw_: float = tw[2]
		draw_rect(Rect2(tx, ty, tw_, 90 - ty), cit)
		_poly([Vector2(tx, ty), Vector2(tx + tw_ * 0.3, ty - 6), Vector2(tx + tw_ * 0.6, ty - 2), Vector2(tx + tw_, ty)], cit)
	draw_rect(Rect2(140, 72, 90, 1), Color("#7a7a88"))
	# white dunes
	for layer in 2:
		var pts: Array = [Vector2(-8, 106)]
		var base := 88.0 + layer * 7.0
		for x in range(-8, W + 16, 8):
			pts.append(Vector2(x, base + sin(x * 0.03 + layer * 2.0) * 4.0 + sin(x * 0.08 + layer) * 1.5))
		pts.append(Vector2(W + 8, 106))
		_poly(pts, Color("#b8b8c4") if layer == 0 else Color("#cacad4"))
	# a colossal ribcage and skull half-swallowed by sand
	for k in 6:
		var rx := 84.0 + k * 9.0
		var rr := 16.0 - absf(k - 2.5) * 2.5
		draw_arc(Vector2(rx, 98), rr, PI, TAU, 12, Color("#e0e0d8"), 2.0)
	draw_rect(Rect2(76, 97, 58, 2), Color("#d0d0c8"))
	_ellipse(Vector2(150, 92), 10.0, 8.0, Color("#e8e8e0"))
	draw_rect(Rect2(144, 90, 4, 4), Color("#141418"))
	draw_rect(Rect2(152, 90, 4, 4), Color("#141418"))
	draw_rect(Rect2(143, 97, 14, 3), Color("#e8e8e0"))
	for k in 4:
		draw_rect(Rect2(144 + k * 3, 98, 1, 2), Color("#8a8a90"))
	# masked ghouls prowling the dunes
	for i in 3:
		var gx := fmod(t * (4.0 + i * 1.5) + i * 97.0, W + 60.0) - 30.0
		var gy := 96.0 + i * 2.0
		var stp := roundf(sin(t * 3.0 + i) * 1.0)
		var sc := 1.0 + i * 0.25
		_ellipse(Vector2(gx, gy - 5 * sc), 6.0 * sc, 3.5 * sc, Color("#08080c"))
		draw_rect(Rect2(gx - 5 * sc + stp, gy - 3 * sc, 2, 3 * sc), Color("#08080c"))
		draw_rect(Rect2(gx + 3 * sc - stp, gy - 3 * sc, 2, 3 * sc), Color("#08080c"))
		draw_rect(Rect2(gx + 4 * sc, gy - 9 * sc, 5 * sc, 4 * sc), Color("#f0f0e8"))
		draw_rect(Rect2(gx + 5 * sc, gy - 8 * sc, 1, 1), Color("#d02020"))
		draw_rect(Rect2(gx + 7 * sc, gy - 8 * sc, 1, 1), Color("#d02020"))
		draw_rect(Rect2(gx + 5 * sc, gy - 6 * sc, 3 * sc, 1), Color("#3a3a40"))
	# quartz trees
	_quartztree(120.0, 90.0, 12.0)
	_quartztree(24.0, 106.0, 42.0)
	_quartztree(238.0, 104.0, 34.0)
	# the white sand floor
	_floor([["#d8d8e0", 6], ["#d2d2dc", 8], ["#cbcbd6", 10], ["#c4c4d0", 12], ["#bcbcca", 14], ["#b4b4c4", 30]])
	for i in 26:
		var rx := float((i * 61) % W)
		var ry := 106.0 + float((i * 29) % 64)
		draw_line(Vector2(rx, ry), Vector2(rx + 4, ry - 1), Color("#a4a4b8"), 1.0)
		draw_line(Vector2(rx + 4, ry - 1), Vector2(rx + 8, ry), Color("#a4a4b8"), 1.0)
	for b in [[40.0, 160.0], [200.0, 170.0], [140.0, 120.0]]:
		var bx: float = b[0]
		var by: float = b[1]
		draw_rect(Rect2(bx, by, 7, 2), Color("#f0f0e8"))
		draw_circle(Vector2(bx, by + 1), 1.5, Color("#f0f0e8"))
		draw_circle(Vector2(bx + 7, by + 1), 1.5, Color("#f0f0e8"))
	# pale sand blown on the wind
	for i in 14:
		var sx := fmod(i * 47.0 + t * (40.0 + i * 5.0), W + 40.0) - 20.0
		var sy := 92.0 + float((i * 23) % 80) + sin(t * 2.0 + i) * 2.0
		draw_line(Vector2(sx, sy), Vector2(sx + 6, sy), Color(1, 1, 1, 0.35), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.3, 0.45, 0.12))


# ---- necropolis: a ruined city overrun by the dead, a green beacon on the tallest tower

func _bg_necropolis() -> void:
	_sky(["#0e1a12", "#142216", "#1a2a1a", "#22341e", "#2c3e22", "#384a26", "#46562a", "#566230"])
	# a swirling green vortex over the city
	for k in 10:
		var a := t * 0.6 + k * TAU / 10.0
		var rr := 18.0 + (k % 3) * 8.0
		draw_circle(Vector2(128, 30) + Vector2(cos(a) * rr, sin(a) * rr * 0.3), 7.0, Color(0.3, 0.9, 0.4, 0.10))
	# far skyline, jagged and broken
	for i in 16:
		var x := -8.0 + i * 17.0
		var top := 44.0 + float((i * 19) % 26)
		draw_rect(Rect2(x, top, 15, 100 - top), Color("#1a2420"))
		_poly([Vector2(x, top), Vector2(x + 5, top - 4 - float(i % 3) * 2.0), Vector2(x + 9, top)], Color("#1a2420"))
	# a toppled radio mast
	for k in 10:
		var f := float(k) / 10.0
		var p := Vector2(20, 72).lerp(Vector2(62, 52), f)
		var q := Vector2(20, 76).lerp(Vector2(62, 55), f)
		draw_line(p, q + Vector2(4, 0), Color("#3a3a30"), 1.0)
	draw_line(Vector2(20, 72), Vector2(62, 52), Color("#3a3a30"), 1.0)
	draw_line(Vector2(20, 76), Vector2(62, 55), Color("#3a3a30"), 1.0)
	# mid towers with dead and flickering windows
	var bl := [[4.0, 46.0, 30.0], [42.0, 34.0, 26.0], [176.0, 40.0, 28.0], [214.0, 52.0, 34.0]]
	for i in bl.size():
		var b: Array = bl[i]
		var bx: float = b[0]
		var top: float = b[1]
		var bw: float = b[2]
		draw_rect(Rect2(bx, top, bw, 100 - top), Color("#2a3230"))
		draw_rect(Rect2(bx + bw - 3, top, 3, 100 - top), Color("#1e2624"))
		_poly([Vector2(bx, top), Vector2(bx + bw * 0.4, top - 8), Vector2(bx + bw * 0.6, top + 2), Vector2(bx + bw, top - 3), Vector2(bx + bw, top + 4), Vector2(bx, top + 4)], Color("#2a3230"))
		for wy in range(int(top) + 6, 96, 7):
			for wx in range(int(bx) + 3, int(bx + bw) - 4, 6):
				var h := (wx * 7 + wy * 13 + i) % 11
				var c := Color("#141a18")
				if h == 0:
					c = Color(0.5, 1.0, 0.5, 0.5 + 0.5 * sin(t * 9.0 + wx))
				elif h == 1:
					c = Color("#8a8a5a")
				draw_rect(Rect2(wx, wy, 3, 4), c)
		draw_line(Vector2(bx + 2, top + 12), Vector2(bx + bw * 0.5, top + 20), Color("#4a4a40"), 1.0)
	# the tallest tower, crowned by a necromantic beacon
	draw_rect(Rect2(112, 30, 32, 70), Color("#2e3634"))
	draw_rect(Rect2(140, 30, 4, 70), Color("#20282a"))
	for wy in range(36, 96, 8):
		for wx in range(115, 138, 7):
			draw_rect(Rect2(wx, wy, 4, 5), Color("#141a18") if (wx + wy) % 3 != 0 else Color("#3a6a40"))
	_poly([Vector2(112, 30), Vector2(120, 24), Vector2(128, 28), Vector2(136, 21), Vector2(144, 30)], Color("#2e3634"))
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	_poly([Vector2(124, 24), Vector2(132, 24), Vector2(130, -8), Vector2(126, -8)], Color(0.4, 1.0, 0.5, 0.25 + pulse * 0.2))
	draw_circle(Vector2(128, 24), 8.0 + pulse * 2.0, Color(0.4, 1.0, 0.5, 0.25))
	draw_circle(Vector2(128, 24), 3.0, Color("#c0ffc8"))
	# crows circling the beacon
	for i in 4:
		var a := t * 0.8 + i * TAU / 4.0
		var cp := Vector2(128 + cos(a) * 44.0, 44.0 + sin(a) * 10.0)
		var wf := 2.0 if sin(t * 8.0 + i) > 0.0 else -1.0
		draw_line(cp + Vector2(-3, -wf), cp, Color("#0a0a0a"), 1.0)
		draw_line(cp, cp + Vector2(3, -wf), Color("#0a0a0a"), 1.0)
	# the dead shambling through the streets beyond
	for i in 6:
		var zx := fmod(i * 47.0 + t * (2.0 + (i % 3)) * (1.0 if i % 2 == 0 else -1.0), W + 20.0)
		if zx < 0.0:
			zx += W + 20.0
		zx -= 10.0
		var zy := 98.0 + float(i % 2) * 2.0
		var sway := roundf(sin(t * 2.0 + i) * 1.0)
		var zd := 1.0 if i % 2 == 0 else -1.0
		var zc := Color("#2a3a2a")
		draw_rect(Rect2(zx - 1 + sway, zy - 9, 3, 6), zc)
		draw_circle(Vector2(zx + 0.5 + sway, zy - 11), 1.5, zc)
		draw_rect(Rect2(zx - 1, zy - 3, 1, 3), zc)
		draw_rect(Rect2(zx + 1, zy - 3, 1, 3), zc)
		draw_rect(Rect2(zx + sway + (2.0 if zd > 0.0 else -4.0), zy - 8, 4, 1), zc)
		draw_rect(Rect2(zx + 0.5 + sway + zd, zy - 12, 1, 1), Color("#80ff80"))
	# a cracked street with lane markings
	_floor([["#3a3e3a", 6], ["#363a36", 8], ["#323632", 10], ["#2e322e", 12], ["#2a2e2a", 14], ["#262a26", 30]])
	for k in 5:
		var y := 104.0 + k * 15.0
		var w := 6.0 + k * 3.0
		draw_rect(Rect2(126 - w * 0.5 + k, y, w, 2), Color("#a09040"))
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#4a4e48"))
	for c in [[40.0, 120.0], [180.0, 150.0], [96.0, 168.0], [220.0, 112.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		draw_line(Vector2(cx, cy), Vector2(cx + 9, cy + 2), Color("#161816"), 1.0)
		draw_line(Vector2(cx + 9, cy + 2), Vector2(cx + 14, cy - 1), Color("#161816"), 1.0)
		draw_line(Vector2(cx + 9, cy + 2), Vector2(cx + 11, cy + 7), Color("#161816"), 1.0)
		draw_rect(Rect2(cx + 4, cy - 2, 1, 2), Color("#4a6a30"))
		draw_rect(Rect2(cx + 6, cy - 3, 1, 3), Color("#5a7a38"))
	# a rusted car left in the road
	draw_rect(Rect2(10, 112, 38, 10), Color("#6a3a24"))
	_poly([Vector2(18, 112), Vector2(22, 104), Vector2(38, 104), Vector2(42, 112)], Color("#5a3220"))
	draw_rect(Rect2(24, 106, 6, 5), Color("#1a2220"))
	draw_rect(Rect2(32, 106, 6, 5), Color("#1a2220"))
	draw_circle(Vector2(18, 122), 4.0, Color("#141414"))
	draw_circle(Vector2(40, 122), 4.0, Color("#141414"))
	draw_rect(Rect2(14, 114, 6, 2), Color("#8a5a3a"))
	# a traffic light dangling, still blinking
	draw_rect(Rect2(246, 40, 3, 84), Color("#3a3e3a"))
	draw_rect(Rect2(226, 40, 22, 2), Color("#3a3e3a"))
	var dang := roundf(sin(t * 1.1) * 1.0)
	draw_rect(Rect2(229 + dang, 42, 1, 6), Color("#2a2a2a"))
	draw_rect(Rect2(226 + dang, 48, 7, 14), Color("#1a1c1a"))
	var blink := fmod(t, 1.2) < 0.6
	draw_rect(Rect2(228 + dang, 50, 3, 3), Color("#f03020") if blink else Color("#401010"))
	draw_rect(Rect2(228 + dang, 54, 3, 3), Color("#402a10"))
	draw_rect(Rect2(228 + dang, 58, 3, 3), Color("#103010"))
	# a concrete barricade with a skull on it
	draw_rect(Rect2(196, 126, 30, 10), Color("#7a7a72"))
	draw_rect(Rect2(196, 126, 30, 2), Color("#9a9a90"))
	for k in 3:
		draw_rect(Rect2(198 + k * 10, 130, 6, 2), Color("#c0a030") if k % 2 == 0 else Color("#2a2a2a"))
	draw_circle(Vector2(212, 123), 3.0, Color("#d8d0bc"))
	draw_rect(Rect2(210, 122, 1, 1), Color("#1a1a1a"))
	draw_rect(Rect2(213, 122, 1, 1), Color("#1a1a1a"))
	# creeping green fog
	for i in 7:
		var fx := fmod(i * 43.0 + t * (5.0 + (i % 3) * 2.0), W + 80.0) - 40.0
		_ellipse(Vector2(fx, 98.0 + float((i * 21) % 70)), 38.0, 5.0, Color(0.4, 0.9, 0.5, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.4, 0.2, 0.1))


# ---- ninja village: a hidden valley at dusk, stilt houses, a watchtower, leaping shadows

func _ninjahouse(x: float, base: float, w: float, h: float, i: int) -> void:
	for sx in [x + 2.0, x + w * 0.5 - 1.0, x + w - 4.0]:
		draw_rect(Rect2(sx, base - 6, 2, 6), Color("#2a1c18"))
	var top := base - 6.0 - h
	draw_rect(Rect2(x, top, w, h), Color("#7a5a40"))
	draw_rect(Rect2(x + w - 3, top, 3, h), Color("#5a4030"))
	draw_rect(Rect2(x - 2, base - 7, w + 4, 2), Color("#4a3020"))
	# a glowing paper window
	var fl := 0.85 + 0.15 * sin(t * 2.5 + i * 1.7)
	var ww := roundf(w * 0.45)
	var wx := roundf(x + (w - ww) * 0.5)
	draw_circle(Vector2(wx + ww * 0.5, top + h * 0.5), w * 0.5, Color(1, 0.7, 0.35, 0.07))
	draw_rect(Rect2(wx, top + 3, ww, h - 6), Color(1.0, 0.82 * fl, 0.52 * fl))
	draw_rect(Rect2(wx + roundf(ww * 0.5), top + 3, 1, h - 6), Color("#5a4030"))
	draw_rect(Rect2(wx, top + 3 + roundf((h - 6) * 0.5), ww, 1), Color("#5a4030"))
	# a flared, upswept roof
	_poly([Vector2(x - 7, top - 1), Vector2(x - 3, top - 3), Vector2(x + 3, top - 9), Vector2(x + w - 3, top - 9),
		Vector2(x + w + 3, top - 3), Vector2(x + w + 7, top - 1), Vector2(x + w, top + 1), Vector2(x, top + 1)], Color("#3a3448"))
	draw_line(Vector2(x + 3, top - 9), Vector2(x + w - 3, top - 9), Color("#6a6080"), 1.0)
	draw_line(Vector2(x - 3, top - 3), Vector2(x + w + 3, top - 3), Color("#2a2434"), 1.0)


func _bg_ninjavillage() -> void:
	_sky(["#262250", "#342a5a", "#483264", "#603a6a", "#7a446c", "#96506a", "#b26266", "#cc7a62"])
	_stars(16, 30.0)
	draw_circle(Vector2(58, 30), 17.0, Color(1, 0.9, 0.7, 0.14))
	draw_circle(Vector2(58, 30), 11.0, Color("#fbe8c4"))
	draw_circle(Vector2(54, 27), 2.0, Color("#e8d0a8"))
	draw_circle(Vector2(61, 34), 3.0, Color("#e8d0a8"))
	# sheer cliffs ring the hidden valley
	for x in range(-8, W + 8, 2):
		var fx := float(x)
		var h := 40.0 + absf(sin(fx * 0.022 + 0.5)) * 24.0 + sin(fx * 0.13) * 3.0
		draw_rect(Rect2(x, h, 2, 100 - h), Color("#3a3052"))
		draw_rect(Rect2(x, h, 2, 2), Color("#54466a"))
	# a carved stone face watching over the village
	_poly([Vector2(138, 90), Vector2(144, 40), Vector2(182, 40), Vector2(188, 90)], Color("#3a3052"))
	draw_rect(Rect2(144, 40, 38, 2), Color("#54466a"))
	_poly([Vector2(150, 44), Vector2(176, 44), Vector2(180, 70), Vector2(146, 70)], Color("#4a3e62"))
	draw_rect(Rect2(154, 52, 6, 2), Color("#2a2240"))
	draw_rect(Rect2(166, 52, 6, 2), Color("#2a2240"))
	draw_rect(Rect2(162, 55, 2, 6), Color("#3a3052"))
	draw_rect(Rect2(156, 63, 14, 1), Color("#2a2240"))
	# a waterfall spilling off the far cliff
	draw_rect(Rect2(212, 50, 7, 44), Color("#8aa6d8"))
	for i in 7:
		var wy := 50.0 + fmod(i * 7.0 + t * 36.0, 44.0)
		draw_rect(Rect2(213 + (i % 3) * 2, roundf(wy), 1, 4), Color("#e8f0ff"))
	for i in 4:
		draw_circle(Vector2(211 + i * 3, 94 + sin(t * 6.0 + i) * 1.0), 4.0, Color(1, 1, 1, 0.25))
	# the dark treeline at the cliff's foot
	for i in 26:
		var tx := -8.0 + i * 11.0
		draw_circle(Vector2(tx, 88.0 + float((i * 7) % 5)), 8.0 + float((i * 3) % 3), Color("#22283a"))
	draw_rect(Rect2(-8, 90, W + 16, 10), Color("#22283a"))
	# the watchtower
	for lx in [96.0, 118.0]:
		draw_rect(Rect2(lx, 46, 2, 54), Color("#2a1c18"))
	for k in 4:
		var y := 56.0 + k * 11.0
		draw_line(Vector2(97, y), Vector2(119, y + 9), Color("#3a2a20"), 1.0)
		draw_line(Vector2(119, y), Vector2(97, y + 9), Color("#3a2a20"), 1.0)
	draw_rect(Rect2(92, 44, 32, 3), Color("#4a3020"))
	draw_rect(Rect2(94, 36, 28, 8), Color("#7a5a40"))
	draw_rect(Rect2(100, 38, 16, 4), Color(1, 0.8, 0.45, 0.9))
	_poly([Vector2(88, 37), Vector2(98, 28), Vector2(118, 28), Vector2(128, 37), Vector2(122, 36), Vector2(94, 36)], Color("#3a3448"))
	draw_rect(Rect2(107, 22, 1, 6), Color("#2a1c18"))
	var fw := roundf(sin(t * 4.0) * 1.0)
	_poly([Vector2(108, 22), Vector2(116, 24 + fw), Vector2(108, 26)], Color("#c03030"))
	# the stilt houses
	_ninjahouse(-2, 100, 30, 18, 0)
	_ninjahouse(38, 100, 24, 14, 1)
	_ninjahouse(144, 100, 28, 16, 2)
	_ninjahouse(222, 100, 34, 20, 3)
	# a line of lanterns strung between the rooftops
	for line in [[Vector2(62, 76), Vector2(96, 60)], [Vector2(120, 60), Vector2(144, 74)]]:
		var a: Vector2 = line[0]
		var b: Vector2 = line[1]
		for k in 9:
			var f := float(k) / 8.0
			var p := a.lerp(b, f) + Vector2(0, sin(f * PI) * 5.0)
			draw_rect(Rect2(p.x, p.y, 1, 1), Color("#1a1418"))
			if k % 3 == 1:
				_lantern(p.x, p.y, 2.0)
	# shadows leaping from roof to roof
	var hops := [[Vector2(12, 67), Vector2(50, 71)], [Vector2(238, 65), Vector2(158, 69)], [Vector2(52, 71), Vector2(106, 29)]]
	for i in hops.size():
		var cyc := fmod(t * 0.3 + i * 0.37, 1.0)
		if cyc > 0.5:
			continue
		var f := cyc / 0.5
		var a: Vector2 = hops[i][0]
		var b: Vector2 = hops[i][1]
		var p := a.lerp(b, f) - Vector2(0, sin(f * PI) * 20.0)
		var dir := signf(b.x - a.x)
		var nc := Color("#120e18")
		draw_rect(Rect2(roundf(p.x) - 1, roundf(p.y) - 5, 3, 5), nc)
		draw_circle(Vector2(p.x + 0.5, p.y - 7), 1.6, nc)
		draw_line(p, p + Vector2(-dir * 3, 2), nc, 1.0)
		draw_line(p + Vector2(1, 0), p + Vector2(dir * 2, 3), nc, 1.0)
		draw_line(p + Vector2(0, -4), p + Vector2(dir * 3, -6), nc, 1.0)
		draw_line(p + Vector2(0, -7), p + Vector2(-dir * 5, -6 + sin(t * 24.0 + i) * 1.0), Color("#d03030"), 1.0)
	# the packed-earth training yard
	_floor([["#7a5e48", 6], ["#745844", 8], ["#6c5240", 10], ["#644a3a", 12], ["#5c4436", 14], ["#543e32", 30]])
	for i in 24:
		var dx := float((i * 59) % W)
		var dy := 106.0 + float((i * 31) % 58)
		draw_rect(Rect2(dx, dy, 3, 1), Color("#4a3628"))
	# training posts and a straw target bristling with stars
	for p in [[10.0, 0], [22.0, 1]]:
		var px: float = p[0]
		var tall := 22.0 + float(p[1]) * 6.0
		draw_rect(Rect2(px, 130 - tall, 5, tall), Color("#8a6a48"))
		draw_rect(Rect2(px + 3, 130 - tall, 2, tall), Color("#6a4e34"))
		draw_rect(Rect2(px - 1, 116 - tall * 0.3, 7, 3), Color("#c8b080"))
	draw_rect(Rect2(238, 110, 2, 22), Color("#5a4030"))
	draw_circle(Vector2(239, 108), 8.0, Color("#d8c080"))
	draw_circle(Vector2(239, 108), 5.0, Color("#c03030"))
	draw_circle(Vector2(239, 108), 2.0, Color("#f0e8d0"))
	for s in [Vector2(236, 104), Vector2(243, 110), Vector2(240, 107)]:
		draw_line(s + Vector2(-1, -1), s + Vector2(1, 1), Color("#a0a8b8"), 1.0)
		draw_line(s + Vector2(1, -1), s + Vector2(-1, 1), Color("#a0a8b8"), 1.0)
	_falling(12, [Color("#c05a3a"), Color("#e0a050"), Color("#f0c0d0")], 170.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.25, 0.2, 0.15))


# ---- backrooms: endless yellow halls, buzzing fluorescents, damp carpet

func _bg_backrooms() -> void:
	var paper := Color("#cbbb6a")
	# a drop ceiling of stained tiles, rows narrowing toward the far wall
	draw_rect(Rect2(-8, -8, W + 16, 42), Color("#d6cc96"))
	var rows := [[-8.0, 14.0], [6.0, 11.0], [17.0, 9.0], [26.0, 8.0]]
	for r in rows.size():
		var ry: float = rows[r][0]
		var rh: float = rows[r][1]
		draw_rect(Rect2(-8, ry + rh - 1, W + 16, 1), Color("#a89c66"))
		var tw := 40.0 - r * 6.0
		for k in int((W + 16) / tw) + 1:
			var tx := -8.0 + k * tw + (r % 2) * tw * 0.5
			draw_rect(Rect2(tx, ry, 1, rh), Color("#a89c66"))
			if (k * 5 + r * 3) % 7 == 0:
				_ellipse(Vector2(tx + tw * 0.4, ry + rh * 0.5), tw * 0.2, rh * 0.25, Color(0.55, 0.45, 0.2, 0.25))
	# fluorescent panels; one of them is dying
	var dying := sin(t * 31.0) + sin(t * 7.3) > 1.2 or fmod(t, 5.0) < 0.25
	var lights := [[18.0, -2.0, 34.0, 8.0], [110.0, -2.0, 36.0, 8.0], [204.0, -2.0, 34.0, 8.0], [62.0, 18.0, 22.0, 6.0], [168.0, 18.0, 22.0, 6.0], [118.0, 27.0, 18.0, 5.0]]
	for i in lights.size():
		var l: Array = lights[i]
		var off: bool = i == 4 and dying
		draw_rect(Rect2(l[0] - 1, l[1] - 1, l[2] + 2, l[3] + 2), Color("#9a9070"))
		draw_rect(Rect2(l[0], l[1], l[2], l[3]), Color("#8a8468") if off else Color("#fbfbe8"))
		if not off:
			draw_rect(Rect2(l[0], l[1] + l[3] * 0.5, l[2], 1), Color("#e8ecd0"))
	draw_rect(Rect2(-8, 33, W + 16, 2), Color("#8a7c48"))
	# the wallpaper: faded stripes and a little repeating mark
	draw_rect(Rect2(-8, 35, W + 16, 65), paper)
	for x in range(-8, W + 8, 6):
		draw_rect(Rect2(x, 35, 1, 65), Color("#bcac5c"))
		for y in range(40, 96, 10):
			draw_rect(Rect2(x + 3, y + ((x / 6) % 2) * 5, 1, 2), Color("#b4a456"))
	# open doorways, one leading down a long hall
	for d in [[22.0, 28.0], [196.0, 26.0]]:
		var dx: float = d[0]
		var dw: float = d[1]
		draw_rect(Rect2(dx, 44, dw, 56), Color("#a89a50"))
		draw_rect(Rect2(dx + 4, 50, dw - 8, 50), Color("#8c7e3c"))
		draw_rect(Rect2(dx + 4, 50, dw - 8, 3), Color("#f0f0d8"))
		draw_rect(Rect2(dx - 2, 42, dw + 4, 2), Color("#9a8a48"))
	var hall := [[96.0, 42.0, 64.0, 58.0], [104.0, 50.0, 48.0, 50.0], [111.0, 57.0, 34.0, 43.0], [117.0, 63.0, 22.0, 37.0], [122.0, 68.0, 12.0, 32.0]]
	for k in hall.size():
		var h: Array = hall[k]
		var shade := 1.0 - k * 0.14
		draw_rect(Rect2(h[0], h[1], h[2], h[3]), Color(0.8 * shade, 0.73 * shade, 0.4 * shade))
		draw_rect(Rect2(h[0] + h[2] * 0.3, h[1] + 1, h[2] * 0.4, 1), Color(1, 1, 0.88, 0.9 * shade))
		draw_rect(Rect2(h[0], h[1] + h[3] - 2, h[2], 2), Color(0.5 * shade, 0.42 * shade, 0.2 * shade))
	draw_rect(Rect2(125, 70, 6, 30), Color("#6a5e2a"))
	# something stands at the end of the hall, now and then
	var seen := fmod(t, 13.0)
	if seen > 9.0 and seen < 11.0:
		var a := minf(seen - 9.0, 11.0 - seen) * 2.0
		var ec := Color(0.06, 0.05, 0.02, minf(a, 1.0) * 0.85)
		draw_rect(Rect2(127, 78, 2, 18), ec)
		draw_circle(Vector2(128, 76), 1.5, ec)
		draw_line(Vector2(127, 80), Vector2(125, 92), ec, 1.0)
		draw_line(Vector2(129, 80), Vector2(131, 92), ec, 1.0)
	# baseboard
	draw_rect(Rect2(-8, 97, W + 16, 3), Color("#8c7a3c"))
	# the moist mustard carpet
	_floor([["#a8944c", 6], ["#a28e48", 8], ["#9c8844", 10], ["#968240", 12], ["#907c3c", 14], ["#8a7638", 30]])
	for i in 60:
		var cx := float((i * 37) % W)
		var cy := 101.0 + float((i * 23) % 66)
		draw_rect(Rect2(cx, cy, 1, 1), Color("#7c6a30") if i % 2 == 0 else Color("#b4a058"))
	for s in [[40.0, 140.0, 18.0], [200.0, 116.0, 14.0], [150.0, 160.0, 22.0], [90.0, 108.0, 10.0]]:
		_ellipse(Vector2(s[0], s[1]), s[2], s[2] * 0.2, Color(0.35, 0.28, 0.1, 0.25))
	# pools of cold light on the carpet
	for lx in [35.0, 128.0, 221.0]:
		_ellipse(Vector2(lx, 112), 26.0, 5.0, Color(1, 1, 0.9, 0.08))
	# the whole room dips when the light stutters
	if dying:
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(0.1, 0.08, 0.0, 0.12))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.33, 0.1, 0.12))


# ---- great stone bridge: a vast causeway high over a river valley, guarded by giants

func _bg_stonebridge() -> void:
	_sky(["#3c6cb8", "#4878c0", "#5686c8", "#6694d0", "#78a4d8", "#8cb2de", "#a2c2e4", "#b8d2ea"])
	_clouds(Color("#f6f9ff"), Color("#c8d6ee"))
	# distant blue ranges
	_poly([Vector2(-8, 72), Vector2(24, 50), Vector2(58, 64), Vector2(96, 44), Vector2(140, 62), Vector2(184, 46),
		Vector2(226, 60), Vector2(264, 50), Vector2(264, 80), Vector2(-8, 80)], _snowy(Color("#8aa0cc"), 0.5))
	_poly([Vector2(-8, 78), Vector2(40, 66), Vector2(86, 74), Vector2(150, 64), Vector2(206, 72), Vector2(264, 66), Vector2(264, 84), Vector2(-8, 84)], _snowy(Color("#7890b8"), 0.6))
	# the valley floor far below, a river winding through it
	draw_rect(Rect2(-8, 80, W + 16, 20), _snowy(Color("#6a9468")))
	draw_rect(Rect2(-8, 80, W + 16, 2), Color(0.85, 0.9, 1.0, 0.35))
	var rp: Array = []
	var rq: Array = []
	for k in 17:
		var x := -8.0 + k * 17.0
		var y := 82.0 + float(k) * 1.0 + sin(k * 0.9) * 2.5
		rp.append(Vector2(x, y))
		rq.push_front(Vector2(x, y + 2.0 + k * 0.18))
	_poly(rp + rq, Color("#90b8e0"))
	for i in 6:
		var k := fmod(i * 2.7 + t * 1.2, 16.0)
		var x := -8.0 + k * 17.0
		draw_rect(Rect2(roundf(x), roundf(83.0 + k + sin(k * 0.9) * 2.5), 2, 1), Color("#f0f8ff"))
	# a far aqueduct marching across the valley
	draw_rect(Rect2(150, 74, 114, 3), Color("#9a9a9c"))
	for k in 8:
		var ax := 152.0 + k * 14.0
		draw_rect(Rect2(ax, 77, 3, 9), Color("#9a9a9c"))
		draw_arc(Vector2(ax + 8.5, 79), 5.5, PI, TAU, 8, Color("#9a9a9c"), 1.0)
	# the guardian statues on their plinths at each end
	for side: float in [-1.0, 1.0]:
		var sx := 128.0 + side * 108.0
		draw_rect(Rect2(sx - 12, 74, 24, 30), Color("#8a8680"))
		draw_rect(Rect2(sx - 14, 72, 28, 3), Color("#a8a49c"))
		draw_rect(Rect2(sx - 14, 101, 28, 3), Color("#6a6660"))
		draw_rect(Rect2(sx + side * 9.0 - 1.0, 74, 3, 30), Color("#6e6a64"))
		var st := Color("#9c988e")
		var sd := Color("#7a766e")
		# legs, robed body, shield and a great spear
		draw_rect(Rect2(sx - 6, 56, 5, 16), sd)
		draw_rect(Rect2(sx + 1, 56, 5, 16), st)
		_poly([Vector2(sx - 9, 60), Vector2(sx - 7, 32), Vector2(sx + 7, 32), Vector2(sx + 9, 60)], st)
		_poly([Vector2(sx + side * 1.0, 32), Vector2(sx + side * 7.0, 32), Vector2(sx + side * 9.0, 60), Vector2(sx + side * 3.0, 60)], sd)
		draw_circle(Vector2(sx, 26), 5.0, st)
		_poly([Vector2(sx - 6, 25), Vector2(sx, 16), Vector2(sx + 6, 25)], sd)
		draw_rect(Rect2(sx - 3, 26, 6, 1), Color("#5a5650"))
		var spx := sx - side * 11.0
		draw_rect(Rect2(spx, 8, 2, 64), sd)
		_poly([Vector2(spx - 2, 9), Vector2(spx + 1, 0), Vector2(spx + 4, 9)], st)
		draw_rect(Rect2(sx - side * 10.0 - 1.0, 34, 4, 3), st)
		_ellipse(Vector2(sx + side * 8.0, 44), 5.0, 9.0, sd)
		_ellipse(Vector2(sx + side * 8.0, 44), 3.0, 6.0, st)
		# moss and lichen creeping up
		for m in 5:
			draw_rect(Rect2(sx - 11 + m * 5, 100 - (m * 7) % 9, 3, 2), Color("#5a7a48"))
	# the parapet: a capped rail on stout balusters, posts carrying banners
	draw_rect(Rect2(32, 86, 192, 3), Color("#bab4a6"))
	draw_rect(Rect2(32, 89, 192, 1), Color("#8a8478"))
	_ledge_snow(32, 86, 192)
	for x in range(34, 220, 7):
		_poly([Vector2(x, 90), Vector2(x + 4, 90), Vector2(x + 3, 93), Vector2(x + 4, 97), Vector2(x, 97), Vector2(x + 1, 93)], Color("#aaa498"))
		draw_rect(Rect2(x + 3, 90, 1, 7), Color("#8a8478"))
	draw_rect(Rect2(32, 97, 192, 4), Color("#9a9488"))
	for px in [56.0, 128.0, 200.0]:
		draw_rect(Rect2(px - 4, 82, 8, 19), Color("#b0aa9c"))
		draw_rect(Rect2(px - 5, 80, 10, 3), Color("#c6c0b2"))
		draw_rect(Rect2(px + 2, 82, 2, 19), Color("#8e887c"))
		draw_rect(Rect2(px, 46, 1, 34), Color("#4a3a2a"))
		var bc: Color = Color("#a02828") if px != 128.0 else Color("#2848a0")
		for k in 8:
			var wv := sin(t * 3.0 - k * 0.6) * (k * 0.35)
			draw_rect(Rect2(px + 1, 48 + k * 2 + wv * 0.2, 10 - k, 2), bc)
			draw_rect(Rect2(px + 1, 48 + k * 2 + wv * 0.2, 10 - k, 1), bc.lightened(0.15))
		_ledge_snow(px - 5, 80, 10)
		if look == "night":
			# a lantern hung on each post
			_ellipse(Vector2(px, 106), 24.0, 4.0, _em(Color(1, 0.7, 0.35, 0.13)))
			draw_circle(Vector2(px, 89), 10.0, _em(Color(1, 0.72, 0.35, 0.16)))
			draw_rect(Rect2(px - 3, 85, 6, 8), Color("#2a2a30"))
			draw_rect(Rect2(px - 2, 86, 4, 6), _em(Color("#ffd880")))
	# the deck: worn flagstones in staggered courses
	_floor([["#b4ae9e", 6], ["#aca696", 8], ["#a49e8e", 10], ["#9c9686", 12], ["#948e7e", 14], ["#8c8676", 30]])
	var yy := 101.0
	var course := [5.0, 7.0, 9.0, 11.0, 13.0, 16.0, 20.0]
	for r in course.size():
		var ch: float = course[r]
		draw_rect(Rect2(-8, yy + ch - 1, W + 16, 1), Color("#7a7464"))
		var sw := 14.0 + r * 4.0
		for k in int((W + 16) / sw) + 2:
			var jx := -8.0 + k * sw + (r % 2) * sw * 0.5
			draw_rect(Rect2(jx, yy, 1, ch - 1), Color("#7e7868"))
			if (k * 7 + r * 5) % 9 == 0:
				draw_rect(Rect2(jx + 3, yy + 2, 3, 1), Color("#c4beae"))
		yy += ch
	_snowfield(104.0)
	# great eagles riding the updraft
	for i in (2 if _fair() else 0):
		var a := t * 0.4 + i * PI
		var ep := Vector2(128 + cos(a) * 70.0, 30 + sin(a) * 8.0 + i * 6.0)
		var wf := 2.0 if sin(t * 3.0 + i) > 0.6 else 0.0
		draw_line(ep + Vector2(-5, -1 - wf), ep, Color("#3a3028"), 1.0)
		draw_line(ep, ep + Vector2(5, -1 - wf), Color("#3a3028"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.38, 0.3, 0.15))


# ---- stream: a bright woodland brook, stepping stones, a little cascade

func _bg_stream() -> void:
	_sky(["#7cb4d8", "#88bcdc", "#94c4e0", "#a0cce2", "#acd2e2", "#b6d8e0", "#c0dcdc", "#c8e0d6"])
	_clouds(Color("#ffffff"), Color("#d4e4f0"))
	# the far wood, two layers deep
	for i in 26:
		var x := -8.0 + i * 11.0
		draw_circle(Vector2(x, 66.0 + float((i * 5) % 6)), 10.0 + float((i * 3) % 4), Color("#78a07a"))
	draw_rect(Rect2(-8, 70, W + 16, 30), Color("#78a07a"))
	for i in 18:
		var x := -4.0 + i * 15.0
		draw_circle(Vector2(x, 80.0 + float((i * 7) % 6)), 10.0, Color("#4e8250"))
	draw_rect(Rect2(-8, 84, W + 16, 16), Color("#4e8250"))
	_leafytree(16, 102, 70, Color("#5a4030"), [Color("#3e7a3a"), Color("#4a8a42"), Color("#58984a")])
	_leafytree(242, 102, 76, Color("#5a4030"), [Color("#3e7a3a"), Color("#4a8a42"), Color("#58984a")])
	# sunbeams slanting through the canopy
	for k in (4 if look == "day" else 0):
		var bx := 50.0 + k * 46.0
		var a := 0.05 + 0.03 * sin(t * 0.8 + k)
		_poly([Vector2(bx, -8), Vector2(bx + 12, -8), Vector2(bx + 44, 120), Vector2(bx + 26, 120)], Color(1, 1, 0.8, a))
	# grassy ground both sides of the brook
	_floor([["#6aae4e", 6], ["#62a648", 8], ["#5a9c42", 10], ["#52923c", 12], ["#4a8836", 14], ["#427e30", 30]])
	# the brook: wavy banks, a cascade feeding it from the left
	var top: Array = []
	var bot: Array = []
	for x in range(-8, W + 16, 8):
		top.append(Vector2(x, 103.0 + sin(x * 0.05) * 2.0))
		bot.push_front(Vector2(x, 124.0 + sin(x * 0.04 + 1.3) * 3.0))
	_poly(top + bot, Color("#4a88b0"))
	var mid: Array = []
	for x in range(-8, W + 16, 8):
		mid.append(Vector2(x, 108.0 + sin(x * 0.05) * 2.0))
	for x in range(W + 8, -16, -8):
		mid.append(Vector2(x, 118.0 + sin(x * 0.04 + 1.3) * 2.0))
	_poly(mid, Color("#5a9cc0"))
	for i in 22:
		var rx := fmod(i * 37.0 + t * (14.0 + (i % 3) * 4.0), W + 20.0) - 10.0
		var ry := 106.0 + float((i * 13) % 16)
		draw_rect(Rect2(roundf(rx), ry, 3 + i % 3, 1), Color("#cfe8f6"))
	# muddy lips and pebbles along both banks
	for x in range(-8, W + 8, 4):
		draw_rect(Rect2(x, 102 + sin(x * 0.05) * 2.0, 4, 1), Color("#6a5a3a"))
		draw_rect(Rect2(x, 124 + sin(x * 0.04 + 1.3) * 3.0, 4, 2), Color("#8a7a5a"))
	for i in 20:
		var px := float((i * 47) % W)
		var py := 127.0 + float((i * 11) % 5) + sin(px * 0.04 + 1.3) * 3.0
		_ellipse(Vector2(px, py), 2.0, 1.0, Color("#a8a090") if i % 2 == 0 else Color("#8a8478"))
	# the little cascade tumbling over rocks
	_poly([Vector2(40, 78), Vector2(60, 76), Vector2(64, 104), Vector2(36, 104)], Color("#6a6a68"))
	draw_rect(Rect2(46, 76, 8, 28), Color("#7ab4dc"))
	for i in 6:
		var wy := 76.0 + fmod(i * 5.0 + t * 30.0, 28.0)
		draw_rect(Rect2(47 + (i % 3) * 2, roundf(wy), 1, 3), Color("#f0f8ff"))
	for i in 4:
		draw_circle(Vector2(46 + i * 3, 104 + sin(t * 7.0 + i)), 3.0, Color(1, 1, 1, 0.45))
	# stepping stones across the water
	for s in [[96.0, 112.0], [118.0, 116.0], [142.0, 111.0], [166.0, 117.0]]:
		_ellipse(Vector2(s[0], s[1] + 1.0), 7.0, 3.0, Color("#3a6a8a"))
		_ellipse(Vector2(s[0], s[1]), 6.0, 2.5, Color("#9a968a"))
		_ellipse(Vector2(s[0] - 1.0, s[1] - 1.0), 3.0, 1.0, Color("#b8b4a8"))
		draw_rect(Rect2(s[0] - 7.0 + fmod(t * 6.0, 3.0), s[1] + 2.0, 2, 1), Color("#d8ecf8"))
	# reeds and cattails on the far bank
	for i in 9:
		var rx := 74.0 + i * 20.0 + float((i * 7) % 6)
		var sway := sin(t * 1.5 + i) * 1.0
		draw_line(Vector2(rx, 104), Vector2(rx + sway, 90), Color("#4a7a30"), 1.0)
		draw_line(Vector2(rx + 2, 104), Vector2(rx + 3 + sway, 94), Color("#5a8a38"), 1.0)
		if i % 2 == 0:
			draw_rect(Rect2(rx + sway - 1, 88, 2, 4), Color("#6a4028"))
	# a leaf riding the current, and a fish leaping now and then
	var lx := fmod(t * 16.0, W + 30.0) - 15.0
	draw_rect(Rect2(roundf(lx), 114 + roundf(sin(t * 2.0)), 3, 2), Color("#d89030"))
	var jump := fmod(t, 6.0)
	if jump < 0.8:
		var f := jump / 0.8
		var fp := Vector2(184 + f * 16.0, 116 - sin(f * PI) * 12.0)
		_ellipse(fp, 3.0, 1.5, Color("#c0c8d0"))
		draw_rect(Rect2(fp.x - 4, fp.y - 1, 1, 2), Color("#a0a8b0"))
	elif jump < 1.3:
		var r := (jump - 0.8) * 16.0
		draw_arc(Vector2(200, 116), r, 0, TAU, 12, Color(1, 1, 1, 0.5 - (jump - 0.8)), 1.0)
	# grass tufts and flowers on the near bank
	for i in 26:
		var gx := float((i * 53) % W)
		var gy := 132.0 + float((i * 37) % 34)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#2e6a26"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#2e6a26"), 1.0)
		if i % 5 == 0:
			draw_rect(Rect2(gx + 4, gy - 2, 2, 2), Color("#f0e060") if i % 2 == 0 else Color("#f0f0f8"))
	_light_path(106.0, 9)
	_fireflies(84.0)
	# dragonflies darting over the water
	for i in (2 if _fair() else 0):
		var dp := Vector2(80 + i * 90 + sin(t * 1.3 + i * 2.0) * 30.0, 98 + sin(t * 2.1 + i) * 6.0)
		draw_rect(Rect2(dp.x - 3, dp.y, 6, 1), Color("#3070c0"))
		var wf := 1.0 if sin(t * 40.0 + i) > 0.0 else 0.0
		draw_rect(Rect2(dp.x - 1, dp.y - 1 - wf, 3, 1), Color(0.85, 0.95, 1.0, 0.7))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.4, 0.15, 0.15))


# ---- north pole workshop: toys on the line, a roaring hearth, the aurora outside

func _bg_northpole() -> void:
	# warm plank walls
	draw_rect(Rect2(-8, -8, W + 16, 108), Color("#8a4c2c"))
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, -8, 1, 108), Color("#6a3820"))
		draw_rect(Rect2(x + 1, -8, 1, 108), Color("#9a5a36"))
		for y in [(x * 7) % 40 + 20, (x * 13) % 40 + 60]:
			draw_rect(Rect2(x + 4, y, 2, 1), Color("#6a3820"))
	# roof beams hung with garland and bows
	draw_rect(Rect2(-8, -8, W + 16, 14), Color("#4a2a18"))
	draw_rect(Rect2(-8, 5, W + 16, 2), Color("#3a2010"))
	for k in 16:
		var gx := -8.0 + k * 17.0
		for j in 9:
			var f := float(j) / 8.0
			draw_circle(Vector2(gx + f * 17.0, 8.0 + sin(f * PI) * 6.0), 2.5, Color("#2a6a34") if j % 2 == 0 else Color("#1e5a2a"))
		draw_rect(Rect2(gx - 2, 6, 4, 4), Color("#d02828"))
		draw_rect(Rect2(gx - 1, 10, 1, 4), Color("#b02020"))
		draw_rect(Rect2(gx + 1, 10, 1, 4), Color("#b02020"))
		var bulb: Color = [Color("#ffd050"), Color("#ff5050"), Color("#50a0ff"), Color("#60e070")][k % 4]
		if sin(t * 2.5 + k * 1.3) > -0.3:
			draw_rect(Rect2(gx + 8, 15, 2, 2), bulb)
	# a big round window: night, the aurora, falling snow
	var wc := Vector2(64, 46)
	draw_circle(wc, 22.0, Color("#3a2010"))
	draw_circle(wc, 19.0, Color("#0e1838"))
	for x in range(-18, 19, 2):
		for band in 2:
			var ay := -6.0 + band * 7.0 + sin(x * 0.12 + t * 1.2 + band) * 4.0
			var p := wc + Vector2(x, ay)
			if p.distance_to(wc) < 18.0:
				draw_rect(Rect2(p.x, p.y, 2, 5), Color(0.3, 1.0, 0.6, 0.35) if band == 0 else Color(0.6, 0.4, 1.0, 0.3))
	_poly([wc + Vector2(-18, 12), wc + Vector2(-6, 8), wc + Vector2(8, 11), wc + Vector2(18, 7), wc + Vector2(14, 13), wc + Vector2(0, 18), wc + Vector2(-12, 14)], Color("#d8e4f4"))
	for i in 14:
		var sp := wc + Vector2(fmod(i * 23.0 + sin(t + i) * 3.0, 34.0) - 17.0, fmod(i * 17.0 + t * 10.0, 36.0) - 18.0)
		if sp.distance_to(wc) < 18.0:
			draw_rect(Rect2(roundf(sp.x), roundf(sp.y), 1, 1), Color.WHITE)
	draw_arc(wc, 19.5, 0, TAU, 24, Color("#6a3a1c"), 3.0)
	draw_rect(Rect2(wc.x - 1, wc.y - 19, 2, 38), Color("#6a3a1c"))
	draw_rect(Rect2(wc.x - 19, wc.y - 1, 38, 2), Color("#6a3a1c"))
	draw_rect(Rect2(wc.x - 22, wc.y + 20, 44, 3), Color("#f4f8ff"))
	# toy shelves on the left
	for sy in [34.0, 58.0, 82.0]:
		draw_rect(Rect2(-8, sy, 34, 3), Color("#5a3018"))
	draw_rect(Rect2(0, 26, 6, 8), Color("#d03030"))
	draw_rect(Rect2(7, 28, 6, 6), Color("#3070d0"))
	draw_rect(Rect2(14, 30, 4, 4), Color("#f0c030"))
	draw_circle(Vector2(5, 52), 5.0, Color("#a06a3a"))
	draw_circle(Vector2(5, 45), 3.5, Color("#a06a3a"))
	draw_circle(Vector2(2, 42), 1.5, Color("#a06a3a"))
	draw_circle(Vector2(8, 42), 1.5, Color("#a06a3a"))
	draw_rect(Rect2(4, 45, 1, 1), Color("#1a1010"))
	draw_circle(Vector2(18, 53), 4.0, Color("#30a050"))
	draw_rect(Rect2(14, 52, 8, 1), Color("#f0f0f0"))
	for k in 3:
		draw_rect(Rect2(2 + k * 6, 72, 3, 10), Color("#2050b0"))
		draw_rect(Rect2(2 + k * 6, 68, 3, 4), Color("#d03030"))
		draw_rect(Rect2(2 + k * 6, 72, 3, 1), Color("#f0d040"))
	# the hearth on the right, stockings on the mantel
	draw_rect(Rect2(192, 50, 60, 50), Color("#8a8078"))
	for r in 8:
		for c in 6:
			draw_rect(Rect2(192 + c * 10 + (r % 2) * 5, 50 + r * 6, 1, 6), Color("#6a625a"))
		draw_rect(Rect2(192, 50 + r * 6, 60, 1), Color("#6a625a"))
	draw_rect(Rect2(204, 68, 36, 32), Color("#1a0c08"))
	_poly([Vector2(204, 68), Vector2(222, 62), Vector2(240, 68)], Color("#1a0c08"))
	draw_rect(Rect2(208, 94, 28, 3), Color("#4a2a18"))
	_fire(216, 96, 18)
	_fire(228, 96, 14)
	draw_rect(Rect2(188, 46, 68, 5), Color("#5a3018"))
	draw_rect(Rect2(188, 46, 68, 1), Color("#7a4a28"))
	for k in 4:
		var sx := 196.0 + k * 15.0
		var sw := roundf(sin(t * 1.4 + k) * 0.6)
		var sc: Color = Color("#c02828") if k % 2 == 0 else Color("#2a8a3a")
		draw_rect(Rect2(sx + sw, 51, 6, 3), Color("#f4f4f4"))
		draw_rect(Rect2(sx + sw, 54, 5, 9), sc)
		draw_rect(Rect2(sx + sw, 61, 9, 4), sc)
	# elves at the line, hammering away
	for e in [[118.0, 0.0], [160.0, 1.7]]:
		var ex: float = e[0]
		var hit := sin(t * 7.0 + e[1])
		draw_rect(Rect2(ex - 3, 70, 7, 12), Color("#2a8a3a"))
		draw_rect(Rect2(ex - 3, 78, 7, 1), Color("#1a1a1a"))
		draw_circle(Vector2(ex + 0.5, 66), 3.5, Color("#f0c8a0"))
		draw_rect(Rect2(ex - 5, 65, 2, 2), Color("#f0c8a0"))
		draw_rect(Rect2(ex + 4, 65, 2, 2), Color("#f0c8a0"))
		_poly([Vector2(ex - 3.5, 64), Vector2(ex + 4.5, 64), Vector2(ex + 9, 58)], Color("#c02828"))
		draw_circle(Vector2(ex + 9, 58), 1.5, Color("#f4f4f4"))
		draw_rect(Rect2(ex - 1, 66, 1, 1), Color("#1a1010"))
		draw_rect(Rect2(ex + 2, 66, 1, 1), Color("#1a1010"))
		var hy := 72.0 - maxf(hit, 0.0) * 6.0
		draw_line(Vector2(ex + 4, 73), Vector2(ex + 8, hy + 6), Color("#2a8a3a"), 2.0)
		draw_line(Vector2(ex + 8, hy + 6), Vector2(ex + 8, hy), Color("#6a4020"), 1.0)
		draw_rect(Rect2(ex + 6, hy - 1, 5, 2), Color("#8a8a90"))
	# the conveyor of presents
	draw_rect(Rect2(90, 84, 98, 8), Color("#3a3a40"))
	draw_rect(Rect2(90, 84, 98, 1), Color("#6a6a70"))
	for k in 9:
		var rx := 92.0 + fmod(k * 11.0 + t * 12.0, 96.0)
		draw_rect(Rect2(roundf(rx), 86, 1, 5), Color("#2a2a30"))
	for lx in [94.0, 182.0]:
		draw_rect(Rect2(lx, 92, 3, 8), Color("#4a4a50"))
	for k in 5:
		var px := 90.0 + fmod(k * 21.0 + t * 12.0, 98.0)
		if px > 180.0:
			continue
		var pc: Color = [Color("#d03030"), Color("#3070d0"), Color("#30a050"), Color("#e0b030"), Color("#a050c0")][k]
		var ph := 6.0 + float(k % 3) * 2.0
		draw_rect(Rect2(roundf(px), 84 - ph, 8, ph), pc)
		draw_rect(Rect2(roundf(px) + 3, 84 - ph, 2, ph), Color("#f4f0e0"))
		draw_rect(Rect2(roundf(px) + 2, 82 - ph, 2, 2), Color("#f4f0e0"))
		draw_rect(Rect2(roundf(px) + 5, 82 - ph, 2, 2), Color("#f4f0e0"))
	# plank floor with a red rug
	_floor([["#a86a3a", 6], ["#a06436", 8], ["#985e32", 10], ["#90582e", 12], ["#88522a", 14], ["#804c26", 30]])
	var yy := 100.0
	for r in 6:
		var ph: float = [6.0, 8.0, 10.0, 12.0, 14.0, 30.0][r]
		draw_rect(Rect2(-8, yy + ph - 1, W + 16, 1), Color("#6a3c1e"))
		for k in 8:
			draw_rect(Rect2(-8 + k * 40 + (r % 2) * 20 + r * 7, yy, 1, ph - 1), Color("#6a3c1e"))
		yy += ph
	_ellipse(Vector2(128, 140), 90.0, 14.0, Color("#8a1c1c"))
	_ellipse(Vector2(128, 140), 84.0, 12.0, Color("#b02424"))
	_ellipse(Vector2(128, 140), 70.0, 9.0, Color("#a01e1e"))
	# presents piled at the edges
	for p in [[0.0, 118.0, 14.0, 12.0, "#30a050"], [12.0, 122.0, 10.0, 8.0, "#d03030"], [236.0, 116.0, 16.0, 14.0, "#3070d0"], [228.0, 124.0, 10.0, 8.0, "#e0b030"]]:
		var bx: float = p[0]
		var by: float = p[1]
		var bw: float = p[2]
		var bh: float = p[3]
		draw_rect(Rect2(bx, by, bw, bh), Color(p[4]))
		draw_rect(Rect2(bx + bw * 0.5 - 1, by, 2, bh), Color("#f4f0e0"))
		draw_rect(Rect2(bx, by + bh * 0.5 - 1, bw, 2), Color("#f4f0e0"))
		draw_rect(Rect2(bx + bw * 0.5 - 3, by - 2, 2, 2), Color("#f4f0e0"))
		draw_rect(Rect2(bx + bw * 0.5 + 1, by - 2, 2, 2), Color("#f4f0e0"))
	# the hearth's glow across the room
	draw_circle(Vector2(222, 90), 50.0, Color(1, 0.6, 0.2, 0.06))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.2, 0.1, 0.15))


# ---- christmas plaza: a town square at night around a towering, twinkling tree

func _bg_christmasplaza() -> void:
	_sky(["#0c1430", "#121a3a", "#182044", "#1e284e", "#263058", "#2e3862", "#38406a", "#424872"])
	_stars(24, 34.0)
	# tall townhouses with stepped gables, snow on every ledge
	var fronts := [[-8.0, 30.0, 40.0, "#7a3a34"], [22.0, 26.0, 50.0, "#4a5a7a"], [48.0, 22.0, 36.0, "#8a6a44"],
		[184.0, 24.0, 38.0, "#5a6a4a"], [208.0, 28.0, 52.0, "#7a4a5a"], [236.0, 28.0, 42.0, "#4a4a6a"]]
	for i in fronts.size():
		var f: Array = fronts[i]
		var fx: float = f[0]
		var fw: float = f[1]
		var top: float = 100.0 - f[2]
		var wall := Color(f[3])
		draw_rect(Rect2(fx, top, fw, 100 - top), wall)
		draw_rect(Rect2(fx + fw - 2, top, 2, 100 - top), wall.darkened(0.25))
		for s in 3:
			var sw := fw - s * fw * 0.3
			var sx := fx + (fw - sw) * 0.5
			draw_rect(Rect2(sx, top - 4 - s * 4, sw, 4), wall)
			draw_rect(Rect2(sx - 1, top - 5 - s * 4, sw + 2, 2), Color("#eef2fc"))
		for wy in range(int(top) + 4, 88, 10):
			for wx in range(int(fx) + 4, int(fx + fw) - 5, 8):
				var lit := (wx * 3 + wy * 7 + i) % 5 != 0
				draw_rect(Rect2(wx, wy, 4, 6), Color("#ffd890") if lit else Color("#1a1c2c"))
				draw_rect(Rect2(wx - 1, wy + 6, 6, 1), Color("#eef2fc"))
		# a door with a wreath
		var dx := fx + fw * 0.5 - 3.0
		draw_rect(Rect2(dx, 89, 6, 11), wall.darkened(0.5))
		draw_arc(Vector2(dx + 3, 92), 2.5, 0, TAU, 10, Color("#2a7a3a"), 1.5)
		draw_rect(Rect2(dx + 2, 94, 2, 1), Color("#d02828"))
	# market stalls with striped awnings
	for st in [[72.0, 0], [158.0, 1]]:
		var sx: float = st[0]
		draw_rect(Rect2(sx, 84, 26, 16), Color("#6a4a2a"))
		draw_rect(Rect2(sx + 2, 86, 22, 8), Color(1, 0.8, 0.45, 0.9))
		for k in 3:
			draw_circle(Vector2(sx + 6 + k * 7, 90), 2.0, [Color("#c03030"), Color("#e0b040"), Color("#40a050")][(k + int(st[1])) % 3])
		draw_rect(Rect2(sx, 94, 26, 2), Color("#5a3a1a"))
		for k in 7:
			_poly([Vector2(sx - 3 + k * 4.6, 76), Vector2(sx + 1.6 + k * 4.6, 76), Vector2(sx + 1.6 + k * 4.6, 84), Vector2(sx - 0.7 + k * 4.6, 86), Vector2(sx - 3 + k * 4.6, 84)], Color("#d02828") if k % 2 == 0 else Color("#f4f0e8"))
		draw_rect(Rect2(sx - 3, 75, 33, 2), Color("#eef2fc"))
	# the great tree
	var tx := 128.0
	var tiers := [[100.0, 34.0], [82.0, 27.0], [64.0, 21.0], [48.0, 15.0], [34.0, 10.0]]
	draw_rect(Rect2(tx - 3, 92, 6, 8), Color("#4a2a18"))
	for k in tiers.size():
		var by: float = tiers[k][0] - 4.0
		var hw: float = tiers[k][1]
		_poly([Vector2(tx - hw, by), Vector2(tx, by - 26), Vector2(tx + hw, by)], Color("#1e5a30"))
		_poly([Vector2(tx, by - 26), Vector2(tx + hw, by), Vector2(tx + hw * 0.3, by)], Color("#164826"))
		draw_line(Vector2(tx - hw, by), Vector2(tx + hw, by), Color("#eef2fc"), 1.0)
	# a gold garland spiralling down
	for k in 60:
		var f := float(k) / 59.0
		var y := 16.0 + f * 78.0
		var hw := 4.0 + f * 28.0
		var x := tx + sin(f * 14.0) * hw * 0.8
		if cos(f * 14.0) > -0.2:
			draw_rect(Rect2(roundf(x), roundf(y), 1, 1), Color("#f0d060"))
	# twinkling lights
	for k in 34:
		var f := float((k * 37) % 100) / 100.0
		var y := 18.0 + f * 74.0
		var hw := 3.0 + f * 27.0
		var x := tx + (float((k * 53) % 100) / 50.0 - 1.0) * hw
		var on := sin(t * (2.0 + (k % 4) * 0.7) + k * 1.9) > -0.2
		var lc: Color = [Color("#ff4040"), Color("#40a0ff"), Color("#ffe050"), Color("#ff80d0"), Color("#60f080")][k % 5]
		if on:
			draw_rect(Rect2(roundf(x), roundf(y), 2, 2), lc)
			draw_circle(Vector2(x + 1, y + 1), 3.0, Color(lc.r, lc.g, lc.b, 0.18))
	# the star on top
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	draw_circle(Vector2(tx, 8), 9.0 + pulse * 3.0, Color(1, 0.9, 0.4, 0.18))
	var star: Array = []
	for k in 10:
		var a := -PI * 0.5 + k * PI / 5.0 + sin(t * 0.7) * 0.15
		var r := 6.0 if k % 2 == 0 else 2.6
		star.append(Vector2(tx, 8) + Vector2(cos(a), sin(a)) * r)
	_poly(star, Color("#ffe070"))
	draw_circle(Vector2(tx, 8), 1.5, Color("#fffbe0"))
	# string lights from the star out to the rooftops
	for side in [-1.0, 1.0]:
		for line in 2:
			var end := Vector2(tx + side * (120.0 - line * 40.0), 48.0 + line * 12.0)
			for k in 14:
				var f := float(k + 1) / 15.0
				var p := Vector2(tx, 12).lerp(end, f) + Vector2(0, sin(f * PI) * 6.0)
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color("#2a2a30"))
				if sin(t * 3.0 + k + line * 2.0) > -0.4:
					draw_rect(Rect2(roundf(p.x), roundf(p.y) + 1, 1, 2), [Color("#ffe060"), Color("#ff6060"), Color("#80c0ff")][(k + line) % 3])
	# presents beneath the boughs
	for p in [[106.0, 6.0, "#c02828"], [114.0, 8.0, "#2860c0"], [136.0, 7.0, "#e0b030"], [144.0, 5.0, "#a040c0"]]:
		var px: float = p[0]
		var ph: float = p[1]
		draw_rect(Rect2(px, 100 - ph, 7, ph), Color(p[2]))
		draw_rect(Rect2(px + 3, 100 - ph, 1, ph), Color("#f4f0e0"))
	# snowy cobbles
	_floor([["#dfe4f2", 6], ["#d8dded", 8], ["#d0d6e8", 10], ["#c8cee2", 12], ["#c0c6dc", 14], ["#b8bed6", 30]])
	var yy := 100.0
	for r in 6:
		var ch: float = [6.0, 8.0, 10.0, 12.0, 14.0, 30.0][r]
		var cw := 10.0 + r * 4.0
		for k in int((W + 16) / cw) + 2:
			var cx := -8.0 + k * cw + (r % 2) * cw * 0.5
			if (k * 5 + r * 3) % 4 != 0:
				draw_rect(Rect2(cx + 2, yy + 2, cw - 4, minf(ch - 4, 10.0)), Color("#a8aec8"))
				draw_rect(Rect2(cx + 2, yy + 2, cw - 4, 1), Color("#eef2fc"))
		yy += ch
	_ellipse(Vector2(128, 104), 60.0, 6.0, Color(1, 0.85, 0.5, 0.12))
	# lamp posts at the corners
	for lx in [14.0, 240.0]:
		draw_rect(Rect2(lx, 100, 2, 34), Color("#1a1c24"))
		draw_rect(Rect2(lx - 2, 94, 6, 6), Color("#ffe090"))
		draw_rect(Rect2(lx - 3, 93, 8, 1), Color("#1a1c24"))
		draw_rect(Rect2(lx - 3, 92, 8, 1), Color("#f4f8ff"))
		draw_circle(Vector2(lx + 1, 97), 16.0, Color(1, 0.85, 0.5, 0.12))
		draw_arc(Vector2(lx + 1, 108), 3.0, 0, TAU, 10, Color("#2a7a3a"), 1.5)
		draw_rect(Rect2(lx, 110, 2, 2), Color("#d02828"))
	# falling snow
	for i in 44:
		var sy := fmod(i * 29.0 + t * (10.0 + (i % 4) * 4.0), 180.0)
		var sx := fmod(i * 53.0 + sin(t * 1.2 + i) * 6.0, W + 8.0) - 4.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 1 + i % 2, 1 + i % 2), Color(1, 1, 1, 0.85))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.65, 0.9, 0.12))


# ---- candy mountain: a frosted, candy-striped peak, lollipop trees, a chocolate river

func _lollipop(x: float, base: float, h: float, r: float, a: Color, b: Color, spin: float) -> void:
	draw_rect(Rect2(x - 1, base - h, 2, h), Color("#f8f4ec"))
	var c := Vector2(x, base - h - r + 1.0)
	draw_circle(c, r, a)
	for k in 3:
		var a0 := spin + k * TAU / 3.0
		var pts: Array = []
		for j in 10:
			var f := float(j) / 9.0
			pts.append(c + Vector2(cos(a0 + f * 3.0), sin(a0 + f * 3.0)) * (r * f))
		draw_polyline(PackedVector2Array(pts), b, 2.0)
	draw_arc(c, r, 0, TAU, 16, a.darkened(0.2), 1.0)


func _bg_candymountain() -> void:
	_sky(["#f4a0c8", "#f4acd0", "#f6b8d4", "#f6c4d8", "#f8d0da", "#f8dad8", "#fae2d4", "#fae8ce"])
	# cotton-candy clouds
	for i in 4:
		var cx := fmod(i * 77.0 + t * (3.0 + i), W + 80.0) - 40.0
		var cy := 14.0 + (i % 2) * 14.0
		var cc: Color = Color("#fbe8f4") if i % 2 == 0 else Color("#d8ecfa")
		for j in 4:
			draw_circle(Vector2(cx + j * 7.0, cy - (2.0 if j % 3 != 0 else 0.0)), 6.0, cc.darkened(0.06))
			draw_circle(Vector2(cx + j * 7.0, cy - 2.0 - (2.0 if j % 3 != 0 else 0.0)), 5.0, cc)
	# a faint rainbow behind the peak
	for k in (5 if _fair() else 0):
		var rc: Color = [Color("#ff8aa0"), Color("#ffc080"), Color("#fff090"), Color("#a0f0b0"), Color("#a0c8ff")][k]
		draw_arc(Vector2(128, 104), 96.0 - k * 3.0, PI, TAU, 40, Color(rc.r, rc.g, rc.b, 0.45), 3.0)
	# gumdrop hills
	for g in [[28.0, 30.0, "#7ad0a0"], [228.0, 34.0, "#b48ae0"], [66.0, 18.0, "#f6d060"], [196.0, 20.0, "#f08080"]]:
		var gx: float = g[0]
		var gr: float = g[1]
		var gc := Color(g[2])
		var pts: Array = []
		for k in 17:
			var a := PI + k * PI / 16.0
			pts.append(Vector2(gx + cos(a) * gr, 100.0 + sin(a) * gr * 0.9))
		_poly(pts, gc)
		_ellipse(Vector2(gx - gr * 0.35, 100.0 - gr * 0.6), gr * 0.2, gr * 0.1, gc.lightened(0.35))
		for k in 8:
			var sx := gx - gr * 0.7 + float((k * 13) % int(gr * 1.4))
			var sy := 100.0 - float((k * 7) % int(gr * 0.6)) - 3.0
			draw_rect(Rect2(sx, sy, 1, 1), Color(1, 1, 1, 0.8))
	# the mountain: layered candy stripes, a dripping frosting cap
	var peak := Vector2(128, 16)
	var bands := [Color("#f46aa0"), Color("#fdf4f6"), Color("#7ad8c8"), Color("#fdf4f6"), Color("#f8b0d0"), Color("#c08ae0")]
	for x in range(40, 218, 2):
		var fx := float(x)
		var top := peak.y + absf(fx - peak.x) * 0.95 + sin(fx * 0.3) * 0.8
		if top >= 100.0:
			continue
		var y := top
		while y < 100.0:
			var idx := int((y + fx * 0.25 + 400.0) / 7.0)
			var nxt := (float(idx + 1) * 7.0) - fx * 0.25 - 400.0
			var y2 := minf(nxt, 100.0)
			var col: Color = bands[idx % bands.size()]
			if fx > peak.x:
				col = col.darkened(0.12)
			draw_rect(Rect2(x, y, 2, y2 - y), col)
			y = y2
	var cap: Array = [peak + Vector2(0, -1)]
	for k in 13:
		var f := float(k) / 12.0
		var x := lerpf(peak.x + 26.0, peak.x - 26.0, f)
		var drip := 4.0 + (6.0 if k % 3 == 1 else 0.0) + sin(t * 0.8 + k) * 0.8
		cap.append(Vector2(x, peak.y + 25.0 + drip))
	_poly(cap, Color("#fffaf6"))
	draw_circle(Vector2(128, 15), 4.0, Color("#e02840"))
	draw_rect(Rect2(128, 8, 1, 4), Color("#4a7a30"))
	# a chocolate river curling past the foot of the mountain
	draw_rect(Rect2(-8, 98, W + 16, 10), Color("#6a3a20"))
	draw_rect(Rect2(-8, 98, W + 16, 1), Color("#8a5430"))
	for i in 16:
		var rx := fmod(i * 23.0 + t * (10.0 + (i % 3) * 3.0), W + 20.0) - 10.0
		draw_rect(Rect2(roundf(rx), 100 + (i % 4) * 2, 4, 1), Color("#9a6038"))
	# strawberry-frosting ground scattered with sprinkles
	_floor([["#f6b4c8", 8], ["#f2aac0", 8], ["#eea0b8", 10], ["#e896b0", 12], ["#e28ca8", 14], ["#dc82a0", 30]])
	draw_rect(Rect2(-8, 106, W + 16, 2), Color("#fbd4e0"))
	_snowfield(108.0)
	var sprinkle := [Color("#ffffff"), Color("#f0d040"), Color("#50b0f0"), Color("#60d080"), Color("#a060e0"), Color("#ff6060")]
	for i in 70:
		var sx := float((i * 47) % W)
		var sy := 110.0 + float((i * 29) % 60)
		if i % 2 == 0:
			draw_rect(Rect2(sx, sy, 2, 1), sprinkle[i % sprinkle.size()])
		else:
			draw_rect(Rect2(sx, sy, 1, 2), sprinkle[i % sprinkle.size()])
	# lollipop trees and candy canes along the bank
	_lollipop(12, 112, 22, 9.0, Color("#ff7aa8"), Color("#fff4f8"), t * 0.6)
	_lollipop(36, 106, 16, 6.0, Color("#80d8ff"), Color("#fff4f8"), -t * 0.8)
	_lollipop(244, 114, 24, 10.0, Color("#ffd060"), Color("#ff7a7a"), -t * 0.5)
	_lollipop(218, 106, 14, 6.0, Color("#a8e880"), Color("#fff4f8"), t * 0.9)
	for c in [[60.0, 104.0], [196.0, 104.0], [26.0, 140.0], [232.0, 142.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		for k in 7:
			draw_rect(Rect2(cx, cy - k * 2, 3, 2), Color("#e02840") if k % 2 == 0 else Color("#fff8f8"))
		draw_arc(Vector2(cx + 4, cy - 14), 3.5, PI, TAU, 8, Color("#fff8f8"), 2.0)
		draw_rect(Rect2(cx + 6, cy - 14, 2, 3), Color("#e02840"))
	# wrapped sweets bobbing through the air, and glints of sugar
	for i in 5:
		var wp := Vector2(fmod(i * 53.0 + t * (5.0 + i), W + 20.0) - 10.0, 40.0 + i * 9.0 + sin(t * 2.0 + i) * 4.0)
		var wc: Color = [Color("#ff6090"), Color("#60c0ff"), Color("#ffd040"), Color("#80e090"), Color("#c080ff")][i]
		if look == "night":
			# the sweets glow like paper lanterns
			draw_circle(wp, 9.0, _em(Color(wc, 0.12)))
			wc = _em(wc)
		_ellipse(wp, 3.0, 2.0, wc)
		_poly([wp + Vector2(-3, 0), wp + Vector2(-6, -2), wp + Vector2(-6, 2)], wc.lightened(0.3) if look != "night" else wc)
		_poly([wp + Vector2(3, 0), wp + Vector2(6, -2), wp + Vector2(6, 2)], wc.lightened(0.3) if look != "night" else wc)
	for i in 10:
		var tw := sin(t * 3.0 + i * 1.7)
		if tw > 0.6:
			var gp := Vector2(float((i * 61) % W), 20.0 + float((i * 37) % 80))
			draw_rect(Rect2(gp.x - 1, gp.y, 3, 1), _em(Color(1, 1, 1, tw)))
			draw_rect(Rect2(gp.x, gp.y - 1, 1, 3), _em(Color(1, 1, 1, tw)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.7, 0.3, 0.5, 0.12))


# ---- cathedral square: the great west front, twin spires, a rose window, pigeons

func _pointed(x: float, base: float, hw: float, top: float, col: Color) -> void:
	_poly([Vector2(x - hw, base), Vector2(x - hw, top + hw), Vector2(x - hw * 0.6, top + hw * 0.35), Vector2(x, top),
		Vector2(x + hw * 0.6, top + hw * 0.35), Vector2(x + hw, top + hw), Vector2(x + hw, base)], col)


func _bg_cathedralsquare() -> void:
	_sky(["#5a6a8a", "#687692", "#78849a", "#8a92a2", "#9c9ea8", "#b0aaac", "#c4b6aa", "#d6c2a8"])
	_clouds(Color("#e0dcd8"), Color("#a8a8b4"))
	var stone := Color("#a49a8a")
	var shade := Color("#847a6c")
	var dark := Color("#5a5248")
	# town roofs crowding either side
	for i in 6:
		var rx := -8.0 + i * 13.0 if i < 3 else 186.0 + (i - 3) * 26.0
		var rh := 76.0 - float((i * 11) % 14)
		draw_rect(Rect2(rx, rh, 26, 100 - rh), Color("#8a7a6a"))
		_poly([Vector2(rx - 2, rh), Vector2(rx + 13, rh - 10), Vector2(rx + 28, rh)], Color("#7a4a3a"))
		_window_pane(Rect2(rx + 8, rh + 6, 4, 5), Color("#4a4048"), i)
		if not _fair():
			_window_pane(Rect2(rx + 16, rh + 6, 4, 5), Color("#4a4048"), i + 3)
	# flying buttresses
	for side: float in [-1.0, 1.0]:
		var bx := 128.0 + side * 84.0
		draw_rect(Rect2(bx - 4, 44, 8, 56), shade)
		_poly([Vector2(bx - 4, 44), Vector2(bx, 30), Vector2(bx + 4, 44)], shade)
		draw_line(Vector2(bx, 52), Vector2(128.0 + side * 64.0, 40), shade, 3.0)
	# the twin towers and their spires
	for side: float in [-1.0, 1.0]:
		var tx := 128.0 + side * 46.0
		draw_rect(Rect2(tx - 18, 22, 36, 78), stone)
		draw_rect(Rect2(tx + side * 14.0 - 2.0, 22, 4, 78), shade)
		for k in 4:
			draw_rect(Rect2(tx - 18 + k * 12, 18, 6, 4), stone)
		_poly([Vector2(tx - 14, 18), Vector2(tx, -8), Vector2(tx + 14, 18)], shade)
		_poly([Vector2(tx - 14, 18), Vector2(tx, -8), Vector2(tx - 3, 18)], stone)
		for k in 3:
			draw_rect(Rect2(tx - 15 + k * 14, 10 - k % 2 * 4, 2, 8), stone)
		# belfry openings, the bell swinging inside one
		_pointed(tx - 7, 46, 4, 30, dark)
		_pointed(tx + 7, 46, 4, 30, dark)
		var sw := sin(t * 2.2 + side) * 2.0
		_poly([Vector2(tx - 7 + sw - 3, 42), Vector2(tx - 7 + sw - 1.5, 36), Vector2(tx - 7 + sw + 1.5, 36), Vector2(tx - 7 + sw + 3, 42)], Color("#b08a3a"))
		_pointed(tx, 86, 5, 60, dark)
		draw_rect(Rect2(tx - 18, 50, 36, 2), shade)
		# a gargoyle jutting from the corner
		var gx := tx + side * 18.0
		_poly([Vector2(gx, 52), Vector2(gx + side * 8.0, 54), Vector2(gx + side * 10.0, 57), Vector2(gx, 58)], dark)
		draw_rect(Rect2(gx + side * 7.0, 54, 1, 1), Color("#d0a040"))
	# the central gable and the rose window
	draw_rect(Rect2(110, 36, 36, 64), stone)
	_poly([Vector2(108, 38), Vector2(128, 14), Vector2(148, 38)], stone)
	_poly([Vector2(128, 14), Vector2(148, 38), Vector2(130, 38)], shade)
	draw_rect(Rect2(127, 6, 2, 9), dark)
	draw_rect(Rect2(124, 9, 8, 2), dark)
	var rc := Vector2(128, 48)
	if look == "night":
		_glow(rc, 24.0, 0.10)
		_glow(rc, 18.0, 0.12)
	draw_circle(rc, 13.0, dark)
	var glass := [Color("#c83838"), Color("#3858c8"), Color("#e0b830"), Color("#38a058"), Color("#9040c0")]
	for k in 12:
		var a := k * TAU / 12.0 + t * 0.05
		var g: Color = glass[k % glass.size()]
		var shine := 0.8 + 0.2 * sin(t * 1.5 + k)
		draw_circle(rc + Vector2(cos(a), sin(a)) * 8.0, 3.2, _em(Color(g.r * shine, g.g * shine, g.b * shine)))
		draw_line(rc, rc + Vector2(cos(a), sin(a)) * 12.0, dark, 1.0)
	draw_circle(rc, 4.0, _em(glass[2]))
	draw_circle(rc, 1.5, dark)
	draw_arc(rc, 13.0, 0, TAU, 24, shade, 2.0)
	# a row of saints in their niches
	for k in 5:
		var nx := 112.0 + k * 8.0
		_pointed(nx, 74, 3, 64, dark)
		draw_rect(Rect2(nx - 1, 67, 2, 7), stone)
		draw_circle(Vector2(nx, 66), 1.2, stone)
	# three portals; the great door stands open on candlelight
	for p in [[100.0, 7.0, 80.0], [128.0, 11.0, 72.0], [156.0, 7.0, 80.0]]:
		var px: float = p[0]
		var hw: float = p[1]
		var top: float = p[2]
		_pointed(px, 100, hw + 3, top - 3, shade)
		_pointed(px, 100, hw, top, Color("#4a2a1a") if px != 128.0 else Color("#2a1a12"))
		if px == 128.0:
			var fl := 0.8 + 0.2 * sin(t * 6.0)
			if not _fair():
				_pointed(px, 100, hw - 2, top + 4, _em(Color("#8a5020")))
			draw_circle(Vector2(128, 92), 8.0, _em(Color(1, 0.75, 0.35, 0.25 * fl)))
			for k in 3:
				draw_rect(Rect2(122 + k * 5, 90, 1, 4), Color("#f0e8d0") if _fair() else _em(Color("#f0e8d0")))
				draw_rect(Rect2(122 + k * 5, 88 + roundf(sin(t * 14.0 + k)), 1, 2), _em(Color("#ffd060")))
		else:
			draw_rect(Rect2(px, top + 4, 1, 100 - top - 4), Color("#2a1a10"))
			draw_rect(Rect2(px - hw + 2, 90, hw * 2 - 4, 1), Color("#6a5a3a"))
	# the square: cobbles fanning out from the doors
	_floor([["#a8a090", 6], ["#a29a8a", 8], ["#9a9282", 10], ["#948c7c", 12], ["#8e8676", 14], ["#888070", 30]])
	for k in 9:
		var a := lerpf(0.15, PI - 0.15, float(k) / 8.0)
		draw_line(Vector2(128, 100), Vector2(128, 100) + Vector2(cos(a), sin(a) * 0.5) * 160.0, Color("#807868"), 1.0)
	for r in 4:
		draw_arc(Vector2(128, 100), 30.0 + r * 34.0, 0, PI, 24, Color("#807868"), 1.0)
	draw_rect(Rect2(-8, 100, W + 16, 3), Color("#bab0a0"))
	# broad steps before the doors
	for k in 3:
		draw_rect(Rect2(76 - k * 8, 100 + k * 3, 104 + k * 16, 3), Color("#c4baaa") if k % 2 == 0 else Color("#aea494"))
		draw_rect(Rect2(76 - k * 8, 102 + k * 3, 104 + k * 16, 1), Color("#7a7262"))
	_snowfield(109.0)
	for k in 3:
		_ledge_snow(76 - k * 8, 100 + k * 3, 104 + k * 16)
	if look == "night":
		# lamps at the foot of the steps
		_light_pool(128.0, 112.0, 46.0)
		for lx: float in [44.0, 212.0]:
			_light_pool(lx, 111.0, 26.0)
			draw_rect(Rect2(lx - 1, 76, 2, 34), Color("#2e2e36"))
			_glow(Vector2(lx, 72), 12.0)
			draw_rect(Rect2(lx - 3, 68, 6, 8), _em(Color("#ffd880")))
			draw_rect(Rect2(lx - 4, 66, 8, 2), Color("#2e2e36"))
	# pigeons pecking on the stones, a flock wheeling overhead
	for i in (5 if _fair() else 0):
		var px := 20.0 + i * 52.0 + sin(t * 0.3 + i) * 6.0
		var py := 112.0 + float((i * 13) % 50)
		var peck := 1.0 if sin(t * 5.0 + i * 2.0) > 0.5 else 0.0
		_ellipse(Vector2(px, py), 3.0, 2.0, Color("#7a7a88"))
		draw_circle(Vector2(px + 3, py - 2 + peck * 2.0), 1.3, Color("#5a5a6a"))
		draw_rect(Rect2(px + 3, py - 1 + peck * 2.0, 1, 1), Color("#6a8a7a"))
		draw_rect(Rect2(px - 1, py + 2, 1, 1), Color("#c06050"))
	for i in (6 if _fair() else 0):
		var a := t * 0.7 + i * 0.25
		var fp := Vector2(128 + cos(a) * 60.0, 30 + sin(a * 2.0) * 8.0 + i * 2.0)
		var wf := 1.0 if sin(t * 12.0 + i) > 0.0 else -1.0
		draw_line(fp + Vector2(-2, -wf), fp, Color("#3a3a48"), 1.0)
		draw_line(fp, fp + Vector2(2, -wf), Color("#3a3a48"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.28, 0.25, 0.12))


# ---- ritual chamber: a summoning circle ablaze in a crypt, hooded figures chanting

func _bg_ritualchamber() -> void:
	var pulse := 0.5 + 0.5 * sin(t * 1.6)
	# rough-hewn walls
	draw_rect(Rect2(-8, -8, W + 16, 108), Color("#241e28"))
	for row in 11:
		var yy := -4 + row * 10
		draw_rect(Rect2(-8, yy, W + 16, 1), Color("#18141c"))
		for x in range(-8 + (row % 2) * 9, W + 8, 18):
			draw_rect(Rect2(x, yy, 1, 10), Color("#18141c"))
			if (x + row * 7) % 5 == 0:
				draw_rect(Rect2(x + 3, yy + 3, 6, 1), Color("#302834"))
	# a great sigil carved into the back wall, glowing with the rite
	var sc := Vector2(128, 40)
	var glow := Color(0.75, 0.2, 1.0, 0.25 + pulse * 0.35)
	draw_circle(sc, 34.0, Color(0.6, 0.1, 0.9, 0.06 + pulse * 0.05))
	draw_arc(sc, 26.0, 0, TAU, 32, glow, 1.0)
	draw_arc(sc, 22.0, 0, TAU, 32, glow, 1.0)
	for k in 7:
		var a0 := -PI * 0.5 + k * TAU / 7.0
		var a1 := -PI * 0.5 + (k + 3) * TAU / 7.0
		draw_line(sc + Vector2(cos(a0), sin(a0)) * 22.0, sc + Vector2(cos(a1), sin(a1)) * 22.0, glow, 1.0)
		var rp := sc + Vector2(cos(a0 + 0.45), sin(a0 + 0.45)) * 24.0
		draw_rect(Rect2(roundf(rp.x) - 1, roundf(rp.y) - 1, 2, 2), glow)
	draw_circle(sc, 4.0, Color(1, 0.6, 1.0, 0.3 + pulse * 0.4))
	# pillars with hanging chains
	for px in [20.0, 236.0, 72.0, 184.0]:
		var near: bool = px < 30.0 or px > 220.0
		var pw := 16.0 if near else 10.0
		draw_rect(Rect2(px - pw * 0.5, -8, pw, 108), Color("#3a3240") if near else Color("#2e2834"))
		draw_rect(Rect2(px - pw * 0.5, -8, 2, 108), Color("#4a4250"))
		draw_rect(Rect2(px + pw * 0.5 - 3, -8, 3, 108), Color("#1e1a22"))
		if near:
			for k in 6:
				var cy := 10.0 + k * 4.0
				var cw := sin(t * 0.8 + px) * k * 0.4
				draw_rect(Rect2(px + 8 + cw, cy, 2, 3), Color("#5a5260"))
			draw_rect(Rect2(px + 7 + sin(t * 0.8 + px) * 2.4, 34, 4, 4), Color("#5a5260"))
	# cultists in a row at the back, swaying as they chant
	for i in 5:
		var cx := 84.0 + i * 22.0
		if i == 2:
			continue
		var sw := roundf(sin(t * 1.6 + i * 0.9) * 1.0)
		var robe := Color("#3a1420") if i % 2 == 0 else Color("#2a1030")
		_poly([Vector2(cx - 7, 98), Vector2(cx - 4 + sw, 78), Vector2(cx + 4 + sw, 78), Vector2(cx + 7, 98)], robe)
		_poly([Vector2(cx - 5 + sw, 80), Vector2(cx + sw, 68), Vector2(cx + 5 + sw, 80)], robe)
		draw_circle(Vector2(cx + sw, 76), 3.0, Color("#0a0608"))
		draw_rect(Rect2(cx - 1 + sw, 75, 1, 1), Color(1, 0.3, 0.9, 0.6 + pulse * 0.4))
		draw_rect(Rect2(cx + 1 + sw, 75, 1, 1), Color(1, 0.3, 0.9, 0.6 + pulse * 0.4))
		var arm := 84.0 - pulse * 6.0
		draw_line(Vector2(cx - 4 + sw, 84), Vector2(cx - 8 + sw, arm), robe.lightened(0.1), 2.0)
		draw_line(Vector2(cx + 4 + sw, 84), Vector2(cx + 8 + sw, arm), robe.lightened(0.1), 2.0)
	# the altar, an open tome floating over it
	draw_rect(Rect2(114, 84, 28, 16), Color("#4a4252"))
	draw_rect(Rect2(112, 82, 32, 3), Color("#5a5262"))
	draw_rect(Rect2(118, 88, 20, 1), Color(0.8, 0.2, 0.2, 0.6))
	var bob := sin(t * 1.4) * 2.0
	draw_circle(Vector2(128, 72 + bob), 9.0, Color(0.8, 0.3, 1.0, 0.15 + pulse * 0.1))
	_poly([Vector2(119, 72 + bob), Vector2(128, 74 + bob), Vector2(128, 78 + bob), Vector2(119, 76 + bob)], Color("#e8dcc0"))
	_poly([Vector2(128, 74 + bob), Vector2(137, 72 + bob), Vector2(137, 76 + bob), Vector2(128, 78 + bob)], Color("#d8ccb0"))
	draw_rect(Rect2(121, 74 + bob, 5, 1), Color("#7a2a3a"))
	draw_rect(Rect2(130, 74 + bob, 5, 1), Color("#7a2a3a"))
	# braziers of witch-fire
	for bx in [44.0, 212.0]:
		draw_rect(Rect2(bx - 1, 84, 3, 16), Color("#3a3238"))
		_poly([Vector2(bx - 7, 80), Vector2(bx + 8, 80), Vector2(bx + 5, 86), Vector2(bx - 4, 86)], Color("#4a4048"))
		for k in 4:
			var fl := sin(t * (8.0 + k * 2.3) + bx + k) * 0.5 + 0.5
			var w := 6.0 - k * 1.3
			var fcol: Color = [Color("#5a1890"), Color("#8a30d0"), Color("#c070ff"), Color("#f0d0ff")][k]
			_poly([Vector2(bx + 0.5 - w, 80), Vector2(bx + 0.5 + sin(t * 5.0 + k + bx) * 2.0, 80 - (8.0 + fl * 6.0) * (1.0 - k * 0.18)), Vector2(bx + 0.5 + w, 80)], fcol)
		draw_circle(Vector2(bx, 72), 18.0, Color(0.6, 0.2, 1.0, 0.08))
	# the flagstone floor
	_floor([["#2e2834", 6], ["#2c2632", 8], ["#2a2430", 10], ["#28222e", 12], ["#26202c", 14], ["#241e2a", 30]])
	var yy := 100.0
	for r in 6:
		var ch: float = [6.0, 8.0, 10.0, 12.0, 14.0, 30.0][r]
		draw_rect(Rect2(-8, yy + ch - 1, W + 16, 1), Color("#1a161e"))
		var cw := 16.0 + r * 6.0
		for k in int((W + 16) / cw) + 2:
			draw_rect(Rect2(-8 + k * cw + (r % 2) * cw * 0.5, yy, 1, ch - 1), Color("#1a161e"))
		yy += ch
	# the summoning circle, its runes wheeling around the fighters
	var fc := Vector2(128, 138)
	var ring := Color(0.85, 0.3, 1.0, 0.45 + pulse * 0.35)
	_ellipse(fc, 104.0, 22.0, Color(0.6, 0.1, 0.9, 0.08 + pulse * 0.06))
	for rr in [100.0, 92.0, 62.0]:
		var pts: Array = []
		for k in 49:
			var a := k * TAU / 48.0
			pts.append(fc + Vector2(cos(a) * rr, sin(a) * rr * 0.21))
		draw_polyline(PackedVector2Array(pts), ring, 1.0)
	for k in 5:
		var a0 := -PI * 0.5 + k * TAU / 5.0 + t * 0.15
		var a1 := -PI * 0.5 + (k + 2) * TAU / 5.0 + t * 0.15
		draw_line(fc + Vector2(cos(a0) * 92.0, sin(a0) * 19.3), fc + Vector2(cos(a1) * 92.0, sin(a1) * 19.3), Color(ring.r, ring.g, ring.b, ring.a * 0.6), 1.0)
	for k in 18:
		var a := k * TAU / 18.0 - t * 0.3
		var rp := fc + Vector2(cos(a) * 96.0, sin(a) * 20.2)
		var g := k % 3
		draw_rect(Rect2(roundf(rp.x) - 1, roundf(rp.y) - 1, 3 if g == 0 else 1, 1 if g == 0 else 3), Color("#f0c0ff"))
	# candles ringing the circle
	for k in 8:
		var a := k * TAU / 8.0 + PI / 8.0
		var cp := fc + Vector2(cos(a) * 108.0, sin(a) * 26.0)
		var fl := sin(t * 18.0 + k * 1.3) * 0.5
		draw_rect(Rect2(cp.x - 1, cp.y - 5, 2, 5), Color("#d8ccb8"))
		draw_circle(Vector2(cp.x, cp.y - 7 - fl), 1.3, Color("#ffd070"))
		draw_circle(Vector2(cp.x, cp.y - 6), 6.0, Color(1, 0.7, 0.3, 0.08))
	# motes rising from the circle
	for i in 16:
		var ry := fmod(i * 23.0 + t * (8.0 + (i % 4) * 3.0), 70.0)
		var rx := fc.x + cos(i * 2.4) * (40.0 + (i % 5) * 12.0) + sin(t + i) * 3.0
		draw_rect(Rect2(roundf(rx), roundf(fc.y - ry), 1, 1), Color(0.9, 0.6, 1.0, 1.0 - ry / 70.0))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.2, 0.7, 0.08))


# ---- dueling hall: a panelled fencing salle, crossed blades, a swaying chandelier

func _bg_duelinghall() -> void:
	# cream plaster above dark wainscot
	draw_rect(Rect2(-8, -8, W + 16, 108), Color("#d8ccb0"))
	draw_rect(Rect2(-8, -8, W + 16, 10), Color("#5a3a24"))
	draw_rect(Rect2(-8, 2, W + 16, 2), Color("#c0a050"))
	# tall windows, afternoon light pouring across the floor
	for wx in [30.0, 226.0]:
		draw_rect(Rect2(wx - 13, 12, 26, 60), Color("#6a4a2e"))
		_poly([Vector2(wx - 13, 14), Vector2(wx, 4), Vector2(wx + 13, 14)], Color("#6a4a2e"))
		draw_rect(Rect2(wx - 11, 14, 22, 56), Color("#b8d4e8"))
		_poly([Vector2(wx - 11, 15), Vector2(wx, 7), Vector2(wx + 11, 15)], Color("#c8e0f0"))
		draw_rect(Rect2(wx - 1, 8, 2, 62), Color("#6a4a2e"))
		for k in 4:
			draw_rect(Rect2(wx - 11, 26 + k * 12, 22, 1), Color("#6a4a2e"))
		draw_rect(Rect2(wx - 15, 70, 30, 3), Color("#7a5a3a"))
		var dir := 1.0 if wx < 128.0 else -1.0
		_poly([Vector2(wx - 11, 70), Vector2(wx + 11, 70), Vector2(wx + 11 + dir * 50.0, 160), Vector2(wx - 11 + dir * 50.0, 160)], Color(1, 0.95, 0.75, 0.07))
	# the wainscot panels
	draw_rect(Rect2(-8, 74, W + 16, 26), Color("#5a3a24"))
	draw_rect(Rect2(-8, 74, W + 16, 2), Color("#7a5434"))
	for k in 12:
		var px := -6.0 + k * 23.0
		draw_rect(Rect2(px, 79, 18, 17), Color("#4a2e1c"))
		draw_rect(Rect2(px + 1, 80, 16, 1), Color("#6a4a30"))
	# the house crest flanked by crossed rapiers
	var cx := 128.0
	_poly([Vector2(cx - 12, 22), Vector2(cx + 12, 22), Vector2(cx + 12, 38), Vector2(cx, 50), Vector2(cx - 12, 38)], Color("#7a1c24"))
	draw_rect(Rect2(cx - 12, 22, 24, 2), Color("#c0a050"))
	draw_rect(Rect2(cx - 1, 26, 2, 18), Color("#c0a050"))
	draw_rect(Rect2(cx - 7, 32, 14, 2), Color("#c0a050"))
	for side: float in [-1.0, 1.0]:
		var hilt := Vector2(cx + side * 30.0, 58)
		var tip := Vector2(cx - side * 22.0, 14)
		draw_line(hilt, tip, Color("#d0d4dc"), 1.0)
		draw_arc(hilt + (tip - hilt).normalized() * 5.0, 3.0, 0, TAU, 8, Color("#c0a050"), 1.0)
		draw_line(hilt, hilt - (tip - hilt).normalized() * 5.0, Color("#3a2418"), 2.0)
	# portraits of past champions
	for p in [[68.0, "#3a4a6a"], [188.0, "#4a3a2a"]]:
		var px: float = p[0]
		draw_rect(Rect2(px - 11, 20, 22, 30), Color("#c0a050"))
		draw_rect(Rect2(px - 9, 22, 18, 26), Color(p[1]))
		draw_circle(Vector2(px, 31), 4.0, Color("#d8b090"))
		draw_rect(Rect2(px - 5, 36, 10, 12), Color("#1e1a20"))
		draw_rect(Rect2(px - 1, 36, 2, 4), Color("#f0ece0"))
	# sabres and foils racked by the walls
	for rx: float in [6.0, 240.0]:
		draw_rect(Rect2(rx - 6, 84, 16, 2), Color("#3a2418"))
		draw_rect(Rect2(rx - 6, 96, 16, 2), Color("#3a2418"))
		for k in 4:
			var sx := rx - 4 + k * 4
			draw_line(Vector2(sx, 98), Vector2(sx, 62), Color("#c8ccd4"), 1.0)
			draw_rect(Rect2(sx - 1, 92, 3, 1), Color("#c0a050"))
	# the chandelier, swinging gently
	var sway := sin(t * 0.9) * 0.08
	var anchor := Vector2(128, 4)
	var hub := anchor + Vector2(sin(sway), cos(sway)) * 52.0
	draw_line(anchor, hub, Color("#4a3a20"), 1.0)
	draw_circle(hub, 14.0, Color(1, 0.85, 0.5, 0.08))
	_ellipse(hub, 14.0, 3.0, Color("#b08a30"))
	_ellipse(hub + Vector2(0, -1), 12.0, 2.0, Color("#d0aa40"))
	draw_rect(Rect2(hub.x - 1, hub.y, 2, 5), Color("#b08a30"))
	for k in 5:
		var cxk := hub.x - 12.0 + k * 6.0
		var fl := sin(t * 17.0 + k * 1.9) * 0.5
		draw_rect(Rect2(cxk, hub.y - 6, 1, 4), Color("#f4ecd8"))
		draw_circle(Vector2(cxk + 0.5, hub.y - 8 - fl), 1.2, Color("#ffd060"))
	# polished parquet with the dueling strip down its length
	_floor([["#a06a3a", 6], ["#9a6436", 8], ["#925e32", 10], ["#8a582e", 12], ["#82522a", 14], ["#7a4c26", 30]])
	var yy := 100.0
	for r in 6:
		var ch: float = [6.0, 8.0, 10.0, 12.0, 14.0, 30.0][r]
		var cw := 10.0 + r * 3.0
		for k in int((W + 16) / cw) + 2:
			var px := -8.0 + k * cw
			var lean := 1.0 if (k + r) % 2 == 0 else -1.0
			draw_line(Vector2(px, yy), Vector2(px + lean * ch * 0.5, yy + ch - 1), Color("#6a4020"), 1.0)
		draw_rect(Rect2(-8, yy + ch - 1, W + 16, 1), Color("#6a4020"))
		yy += ch
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#c08850"))
	draw_rect(Rect2(-8, 130, W + 16, 26), Color(0.95, 0.9, 0.8, 0.14))
	draw_rect(Rect2(-8, 130, W + 16, 1), Color("#ece4d4"))
	draw_rect(Rect2(-8, 155, W + 16, 1), Color("#ece4d4"))
	for lx in [128.0, 96.0, 160.0, 48.0, 208.0]:
		draw_rect(Rect2(lx, 130, 1, 26), Color("#ece4d4") if lx == 128.0 else Color(0.93, 0.89, 0.83, 0.6))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.25, 0.1, 0.1))


# ---- foggy lake: grey dawn over still water, a lone pier, a heron, rolling mist

func _bg_foggylake() -> void:
	_sky(["#8a9498", "#949ea0", "#9ea6a8", "#a8aeae", "#b0b6b4", "#b8bcb8", "#c0c2bc", "#c6c6c0"])
	if look == "day":
		draw_circle(Vector2(176, 40), 18.0, Color(1, 1, 0.95, 0.12))
		draw_circle(Vector2(176, 40), 10.0, Color(1, 0.98, 0.92, 0.5))
	# far shore pines fading into the fog
	for layer in 2:
		var col: Color = [Color("#8c9694"), Color("#6c7876")][layer]
		for i in 30:
			var px := -8.0 + i * 9.0 + layer * 4.0 + float((i * 7) % 4)
			var h := 18.0 + float((i * 13 + layer * 5) % 12) + layer * 4.0
			var base := 70.0 + layer * 4.0
			_poly([Vector2(px - 4, base), Vector2(px, base - h), Vector2(px + 4, base)], col)
		draw_rect(Rect2(-8, 70 + layer * 4, W + 16, 3), col)
		draw_rect(Rect2(-8, 56 + layer * 8, W + 16, 10), Color(0.8, 0.82, 0.8, 0.35))
	# still water with soft reflections
	draw_rect(Rect2(-8, 77, W + 16, 23), Color("#8a9898"))
	for i in 30:
		var px := -8.0 + i * 9.0 + 4.0 + float((i * 7) % 4)
		var h := 10.0 + float((i * 13 + 5) % 8)
		_poly([Vector2(px - 3, 78), Vector2(px, 78 + h), Vector2(px + 3, 78)], Color(0.42, 0.48, 0.47, 0.35))
	if look == "day":
		_ellipse(Vector2(176, 88), 8.0, 2.0, Color(1, 1, 0.95, 0.25))
	_light_path(79.0, 12)
	for i in 14:
		var rx := fmod(i * 41.0 + t * 3.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(rx), 80 + (i * 7) % 18, 6 + i % 3 * 2, 1), Color(0.85, 0.9, 0.9, 0.4))
	# a rowboat drifting, nobody aboard
	var bx := 70.0 + sin(t * 0.15) * 20.0
	var by := 86.0 + sin(t * 1.2) * 0.5
	_poly([Vector2(bx - 10, by - 3), Vector2(bx + 10, by - 3), Vector2(bx + 7, by + 1), Vector2(bx - 7, by + 1)], Color("#4a3a2e"))
	draw_rect(Rect2(bx - 10, by - 3, 20, 1), Color("#6a5240"))
	draw_line(Vector2(bx - 2, by - 3), Vector2(bx + 8, by + 3), Color("#5a4636"), 1.0)
	_poly([Vector2(bx - 10, by + 2), Vector2(bx + 10, by + 2), Vector2(bx + 7, by + 4), Vector2(bx - 7, by + 4)], Color(0.3, 0.25, 0.2, 0.3))
	# the pier running out into the water, a lantern at its end
	draw_rect(Rect2(186, 90, 70, 4), Color("#5a4a3a"))
	draw_rect(Rect2(186, 90, 70, 1), Color("#7a6650"))
	_ledge_snow(186, 90, 70)
	for k in 6:
		draw_rect(Rect2(188 + k * 12, 94, 2, 8), Color("#3a2e24"))
		draw_rect(Rect2(188 + k * 12, 102, 2, 4), Color(0.25, 0.2, 0.16, 0.3))
	draw_rect(Rect2(188, 76, 2, 14), Color("#3a2e24"))
	var fl := 0.85 + 0.15 * sin(t * 4.0)
	draw_circle(Vector2(189, 74), 9.0, _em(Color(1, 0.8, 0.45, 0.12 * fl)))
	if look == "night":
		_glow(Vector2(189, 74), 17.0, 0.12)
	draw_rect(Rect2(186, 70, 6, 6), _em(Color(1, 0.82 * fl, 0.5 * fl)))
	draw_rect(Rect2(185, 69, 8, 1), Color("#2a2420"))
	_ellipse(Vector2(189, 96), 3.0, 1.0, _em(Color(1, 0.8, 0.45, 0.35)))
	# a heron standing in the shallows, stabbing now and then
	var hx := 36.0
	var hy := 96.0
	var stab := fmod(t, 7.0)
	var dip := 6.0 if stab > 6.2 and stab < 6.6 else 0.0
	draw_line(Vector2(hx, hy), Vector2(hx, hy - 9), Color("#3a3a40"), 1.0)
	draw_line(Vector2(hx + 2, hy), Vector2(hx + 1, hy - 9), Color("#3a3a40"), 1.0)
	_ellipse(Vector2(hx + 1, hy - 12), 5.0, 3.0, Color("#7a8290"))
	draw_line(Vector2(hx + 4, hy - 13), Vector2(hx + 6, hy - 20 + dip), Color("#7a8290"), 2.0)
	draw_circle(Vector2(hx + 7, hy - 21 + dip), 1.5, Color("#d8dce0"))
	draw_line(Vector2(hx + 8, hy - 21 + dip), Vector2(hx + 12, hy - 20 + dip), Color("#c0a040"), 1.0)
	draw_rect(Rect2(hx + 6, hy - 22 + dip, 2, 1), Color("#2a2a30"))
	_ellipse(Vector2(hx + 1, hy + 1), 4.0, 1.0, Color(0.3, 0.33, 0.35, 0.3))
	# a muddy, reedy shore
	_floor([["#6a7262", 6], ["#646c5c", 8], ["#5e6656", 10], ["#586050", 12], ["#525a4a", 14], ["#4c5444", 30]])
	_snowfield()
	for x in range(-8, W + 8, 3):
		draw_rect(Rect2(x, 100 + sin(x * 0.2) * 1.0, 3, 2), Color("#4a4a3a"))
	for i in 16:
		var rx := float((i * 61) % W)
		var ry := 104.0 + float((i * 17) % 10)
		var sw := sin(t * 0.9 + i) * 1.0
		for k in 3:
			draw_line(Vector2(rx + k * 2, ry), Vector2(rx + k * 2 + sw + (k - 1), ry - 8 - k * 2), Color("#7a7a5a"), 1.0)
	for i in 14:
		var gx := float((i * 53) % W)
		var gy := 118.0 + float((i * 37) % 48)
		_ellipse(Vector2(gx, gy), 5.0, 1.0, Color(0.4, 0.48, 0.5, 0.3))
	# fog banks rolling across everything
	for i in 10:
		var fx := fmod(i * 47.0 + t * (4.0 + (i % 3) * 2.0), W + 120.0) - 60.0
		var fy := 70.0 + float((i * 23) % 90)
		_ellipse(Vector2(fx, fy), 56.0, 7.0, Color(0.88, 0.9, 0.88, 0.16))
	if look != "snow":  # the snow caps look for the clean sky colours
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(0.85, 0.87, 0.85, 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.33, 0.3, 0.1))


# ---- savannah: golden hour, a huge low sun, acacias, giraffes and a herd on the move

func _acacia(x: float, base: float, h: float, col: Color) -> void:
	draw_line(Vector2(x, base), Vector2(x - 1, base - h * 0.6), col, 2.0)
	draw_line(Vector2(x - 1, base - h * 0.55), Vector2(x - h * 0.3, base - h * 0.85), col, 1.0)
	draw_line(Vector2(x - 1, base - h * 0.55), Vector2(x + h * 0.35, base - h * 0.9), col, 1.0)
	_ellipse(Vector2(x, base - h * 0.92), h * 0.62, h * 0.1, col)
	_ellipse(Vector2(x + h * 0.1, base - h), h * 0.4, h * 0.08, col)


func _giraffe(x: float, base: float, dir: float, ph: float, col: Color) -> void:
	for k in 4:
		var lx := x + (k - 1.5) * 2.5 * dir
		var step := sin(ph + k * PI * 0.5) * 1.5
		draw_line(Vector2(lx, base - 8), Vector2(lx + step, base), col, 1.0)
	_ellipse(Vector2(x, base - 9), 6.0, 2.5, col)
	var nod := sin(ph * 0.5) * 1.0
	draw_line(Vector2(x + dir * 4.0, base - 10), Vector2(x + dir * 8.0, base - 22 + nod), col, 2.0)
	draw_line(Vector2(x + dir * 8.0, base - 22 + nod), Vector2(x + dir * 11.0, base - 21 + nod), col, 2.0)
	draw_rect(Rect2(x + dir * 8.0, base - 25 + nod, 1, 2), col)
	draw_line(Vector2(x - dir * 6.0, base - 9), Vector2(x - dir * 7.0, base - 5), col, 1.0)


func _bg_savannah() -> void:
	_sky(["#5a4a8a", "#7a5288", "#9e5a80", "#c26a6c", "#de8058", "#ec9a4c", "#f4b44a", "#f8cc5a"])
	# the great low sun
	if look == "day":
		draw_circle(Vector2(150, 80), 38.0, Color(1, 0.8, 0.4, 0.15))
		draw_circle(Vector2(150, 80), 28.0, Color("#ffd878"))
		draw_circle(Vector2(150, 80), 26.0, Color("#ffe8a0"))
		for k in 3:
			draw_rect(Rect2(110, 62 + k * 7, 80, 1), Color(0.95, 0.55, 0.35, 0.35))
	# low streaks of cloud
	for i in (0 if look == "rain" else 4):
		var cx := fmod(i * 71.0 + t * 2.0, W + 80.0) - 40.0
		_ellipse(Vector2(cx, 20.0 + i * 9.0), 26.0, 2.0, Color(0.6, 0.35, 0.45, 0.5))
	# a flat ridge and a rocky outcrop
	_poly([Vector2(-8, 88), Vector2(40, 84), Vector2(90, 86), Vector2(150, 82), Vector2(210, 85), Vector2(264, 83), Vector2(264, 100), Vector2(-8, 100)], Color("#8a5a48"))
	_poly([Vector2(196, 86), Vector2(202, 72), Vector2(214, 66), Vector2(228, 68), Vector2(240, 78), Vector2(246, 86)], Color("#6a4038"))
	_poly([Vector2(214, 66), Vector2(228, 68), Vector2(240, 78), Vector2(230, 76)], Color("#8a5848"))
	# acacias in silhouette
	_acacia(30, 92, 34, Color("#3a2028"))
	_acacia(104, 88, 20, Color("#5a3438"))
	_acacia(232, 96, 40, Color("#3a2028"))
	# giraffes ambling across the horizon
	for i in 2:
		var gx := fmod(t * 3.0 + i * 24.0, W + 60.0) - 30.0
		_giraffe(gx, 92.0 + i, 1.0, t * 3.0 + i, Color("#3a2028"))
	# a herd of antelope trotting the other way
	for i in 7:
		var ax := W + 20.0 - fmod(t * 9.0 + i * 11.0 + (i % 2) * 4.0, W + 140.0)
		var ay := 96.0 + float(i % 3)
		var bob := absf(sin(t * 9.0 + i)) * 1.0
		var ac := Color("#4a2a2c")
		_ellipse(Vector2(ax, ay - 4 - bob), 3.5, 1.5, ac)
		draw_line(Vector2(ax - 3, ay - 5 - bob), Vector2(ax - 5, ay - 8 - bob), ac, 1.0)
		draw_rect(Rect2(ax - 6, ay - 11 - bob, 1, 3), ac)
		var st := sin(t * 18.0 + i) * 1.2
		draw_line(Vector2(ax - 2, ay - 3 - bob), Vector2(ax - 2 + st, ay), ac, 1.0)
		draw_line(Vector2(ax + 2, ay - 3 - bob), Vector2(ax + 2 - st, ay), ac, 1.0)
	# birds flocking home
	for i in (7 if _fair() else 0):
		var bx := fmod(i * 13.0 + t * 10.0, W + 60.0) - 30.0
		var by := 34.0 + absf(i - 3) * 3.0 + sin(t + i) * 1.5
		var wf := 1.0 if sin(t * 9.0 + i) > 0.0 else -1.0
		draw_line(Vector2(bx - 2, by - wf), Vector2(bx, by), Color("#3a2030"), 1.0)
		draw_line(Vector2(bx, by), Vector2(bx + 2, by - wf), Color("#3a2030"), 1.0)
	# long golden grass
	_floor([["#c8984a", 6], ["#c08e44", 8], ["#b6843e", 10], ["#ac7a38", 12], ["#a27034", 14], ["#986630", 30]])
	for x in range(-8, W + 8, 2):
		var h := 3.0 + float((x * 7) % 4)
		var sw := sin(t * 1.6 + x * 0.08) * 1.0
		draw_line(Vector2(x, 102), Vector2(x + sw, 102 - h), Color("#d8a856"), 1.0)
	for i in 40:
		var gx := float((i * 47) % W)
		var gy := 108.0 + float((i * 29) % 56)
		var sw := sin(t * 1.6 + gx * 0.08) * 1.5
		var gc := Color("#e0b862") if i % 3 == 0 else Color("#8a5a2a")
		draw_line(Vector2(gx, gy), Vector2(gx - 2 + sw, gy - 6), gc, 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2 + sw, gy - 5), gc, 1.0)
	# heat shimmer and drifting seed fluff
	_night_eyes([Vector2(58, 100), Vector2(128, 99), Vector2(206, 101)])
	for i in (8 if look == "day" else 0):
		var sx := fmod(i * 37.0 + t * 7.0, W + 20.0) - 10.0
		var sy := 96.0 + sin(t * 2.0 + i) * 2.0 + (i % 3) * 3.0
		draw_rect(Rect2(roundf(sx), roundf(sy), 5, 1), Color(1, 0.9, 0.7, 0.18))
	_falling(8 if look == "day" else 0, [Color(1, 0.95, 0.8, 0.8)], 170.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.3, 0.1, 0.12))


# ---- island turtle: a grassy isle riding the back of a vast sea turtle

func _bg_islandturtle() -> void:
	_sky(["#3a7ac8", "#4a86cc", "#5a92d0", "#6c9ed4", "#80acd8", "#94badc", "#a8c8e0", "#bcd4e2"])
	_clouds(Color("#ffffff"), Color("#cfdcec"))
	_gulls(Color("#3a4250"))
	# open sea streaming past as the turtle swims
	draw_rect(Rect2(-8, 66, W + 16, 40), Color("#2a6aa8"))
	draw_rect(Rect2(-8, 66, W + 16, 2), Color("#6aa8d8"))
	for i in 28:
		var wx := fmod(i * 37.0 - t * (10.0 + (i % 3) * 5.0), W + 30.0)
		if wx < 0.0:
			wx += W + 30.0
		wx -= 15.0
		var wy := 70.0 + float((i * 11) % 30)
		draw_rect(Rect2(roundf(wx), wy, 4 + (wy - 70.0) * 0.2, 1), Color("#8ac0e8"))
	_light_path(69.0, 14)
	# a far island sliding slowly by
	var fx := fmod(220.0 - t * 2.0, W + 80.0)
	if fx < -40.0:
		fx += W + 80.0
	_ellipse(Vector2(fx, 67), 22.0, 4.0, Color("#5a8a6a"))
	draw_line(Vector2(fx + 4, 64), Vector2(fx + 6, 56), Color("#4a3a2a"), 1.0)
	_ellipse(Vector2(fx + 6, 56), 5.0, 2.0, Color("#3a7a4a"))
	# the turtle's head breaking the surface, ahead and to the left
	var nod := sin(t * 0.8) * 2.0
	var hc := Vector2(26, 74 + nod)
	_poly([Vector2(-8, 100), Vector2(-8, 86), Vector2(12, 80 + nod), Vector2(30, 90), Vector2(34, 100)], Color("#5a7a4a"))
	_ellipse(hc, 16.0, 10.0, Color("#6a8a52"))
	_ellipse(hc + Vector2(2, 3), 13.0, 5.0, Color("#a8b07a"))
	for k in 5:
		draw_rect(Rect2(hc.x - 10 + k * 5, hc.y - 6 + (k % 2) * 2, 3, 2), Color("#4a6a3a"))
	var blink := fmod(t, 5.0) < 0.15
	draw_circle(hc + Vector2(9, -3), 2.5, Color("#1a1a10"))
	if not blink:
		draw_rect(Rect2(hc.x + 9, hc.y - 4, 1, 1), Color("#ffffff"))
	else:
		draw_rect(Rect2(hc.x + 7, hc.y - 3, 5, 1), Color("#4a6a3a"))
	draw_line(hc + Vector2(13, 3), hc + Vector2(16, 2), Color("#2a3a20"), 1.0)
	for k in 3:
		_ellipse(Vector2(10 + k * 12, 86 + nod * 0.3), 7.0, 1.5, Color(1, 1, 1, 0.5))
	# a great flipper stroking at the right
	var stroke := sin(t * 1.1)
	var fb := Vector2(236, 92)
	var tip := fb + Vector2(26, -6 + stroke * 12.0)
	_poly([fb + Vector2(-6, -4), tip, fb + Vector2(4, 6)], Color("#5a7a4a"))
	_poly([fb + Vector2(-2, 0), tip, fb + Vector2(4, 6)], Color("#4a6a3a"))
	if stroke > 0.7:
		for k in 4:
			draw_circle(tip + Vector2(-k * 4, 4 + k), 2.0, Color(1, 1, 1, 0.6))
	# the rim of the shell beneath the island, plates and barnacles
	_ellipse(Vector2(128, 104), 150.0, 14.0, Color("#4a5a30"))
	for k in 11:
		var px := -16.0 + k * 28.0
		_poly([Vector2(px, 98), Vector2(px + 14, 96), Vector2(px + 26, 99), Vector2(px + 22, 108), Vector2(px + 4, 108)], Color("#6a7a3a") if k % 2 == 0 else Color("#5e6e34"))
		draw_circle(Vector2(px + 10, 104), 1.5, Color("#d8d0b8"))
	# the island top: sand rim, then grass
	_floor([["#e0cc8a", 4], ["#7ab04e", 8], ["#70a648", 10], ["#669c42", 12], ["#5c923c", 14], ["#528836", 32]])
	for x in range(-8, W + 8, 6):
		draw_rect(Rect2(x, 104, 4, 1), Color("#c8b070"))
	for i in 30:
		var gx := float((i * 53) % W)
		var gy := 110.0 + float((i * 37) % 54)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#3e7a2e"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#3e7a2e"), 1.0)
	# palms and a tiny hut on the shell's back
	_palm(52, 106, -0.5)
	_palm(206, 106, 0.6)
	draw_rect(Rect2(168, 92, 16, 12), Color("#a88050"))
	_poly([Vector2(164, 93), Vector2(176, 84), Vector2(188, 93)], Color("#c8a860"))
	_window_pane(Rect2(174, 97, 4, 7), Color("#5a3a20"), 1)
	_campfire(134.0, 111.0, 11.0)
	_fireflies(104.0)
	# flowers and a few shells strewn about
	for i in 10:
		var fx2 := float((i * 71) % W)
		var fy := 116.0 + float((i * 29) % 46)
		draw_rect(Rect2(fx2, fy, 2, 2), [Color("#f06080"), Color("#f0e060"), Color("#ffffff")][i % 3])
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.45, 0.2, 0.12))


# ---- steppe: endless grass under a huge sky, gers, a galloping herd, a cairn

func _bg_steppe() -> void:
	_sky(["#2c64b4", "#3a70bc", "#4a7ec4", "#5c8ecc", "#70a0d4", "#86b0da", "#9cc0e0", "#b2cee4"])
	_clouds(Color("#ffffff"), Color("#c8d6ec"))
	# far snowy range and long rolling hills
	for p in [[40, 48, 40, 84], [110, 40, 52, 84], [190, 50, 44, 84], [250, 44, 40, 84]]:
		_peak(p[0], p[1], p[2], p[3], Color("#8aa0c8"), Color("#7a90b8"), Color("#eef2fa"))
	for layer in 2:
		var col: Color = [Color("#8aa868"), Color("#78985a")][layer]
		col = _snowy(col)
		for x in range(-8, W + 8, 2):
			var h := 80.0 + layer * 6.0 + sin(x * (0.018 + layer * 0.01) + layer * 2.0) * 4.0
			draw_rect(Rect2(x, h, 2, 100 - h), col)
	# a camp of gers, smoke curling from their crowns
	for g in [[150.0, 92.0, 12.0], [176.0, 90.0, 10.0], [196.0, 93.0, 8.0]]:
		var gx: float = g[0]
		var gy: float = g[1]
		var gw: float = g[2]
		draw_rect(Rect2(gx - gw, gy - gw * 0.6, gw * 2.0, gw * 0.6), Color("#f0ece0"))
		_poly([Vector2(gx - gw - 1, gy - gw * 0.6), Vector2(gx, gy - gw * 1.1), Vector2(gx + gw + 1, gy - gw * 0.6)], Color("#e0dacc"))
		draw_rect(Rect2(gx - gw, gy - gw * 0.4, gw * 2.0, 1), Color("#c04040"))
		draw_rect(Rect2(gx - 2, gy - 5, 4, 5), Color("#d06030"))
		if look == "night":
			_glow(Vector2(gx, gy - 4), gw)
			draw_rect(Rect2(gx - 1, gy - 4, 2, 4), _em(Color("#ffc868")))
		if look == "snow":
			_poly([Vector2(gx - gw, gy - gw * 0.65), Vector2(gx, gy - gw * 1.15), Vector2(gx + gw, gy - gw * 0.65)], _em(Color("#f2f6fd")))
		for k in 5:
			var ph := fmod(t * 0.25 + k / 5.0 + gx * 0.01, 1.0)
			draw_circle(Vector2(gx + ph * 10.0 + sin(t + k) * 1.5, gy - gw * 1.1 - ph * 20.0), 1.0 + ph * 2.5, Color(0.9, 0.9, 0.9, 0.5 * (1.0 - ph)))
	# a herd of horses galloping across the plain
	for i in (0 if look == "night" else 6):
		var hx := fmod(t * 22.0 + i * 17.0 + (i % 2) * 6.0, W + 120.0) - 60.0
		var hy := 97.0 + float(i % 3)
		var gal := sin(t * 16.0 + i)
		var hc: Color = [Color("#5a3a24"), Color("#2a2020"), Color("#8a6a4a"), Color("#e0d8c8")][i % 4]
		_ellipse(Vector2(hx, hy - 5 - absf(gal) * 0.8), 4.0, 2.0, hc)
		draw_line(Vector2(hx + 3, hy - 6), Vector2(hx + 6, hy - 9 - gal * 0.5), hc, 2.0)
		draw_rect(Rect2(hx + 6, hy - 10 - gal * 0.5, 2, 1), hc)
		draw_line(Vector2(hx - 4, hy - 6), Vector2(hx - 7, hy - 5 + gal), hc, 1.0)
		draw_line(Vector2(hx - 2, hy - 4), Vector2(hx - 4 - gal * 2.0, hy), hc, 1.0)
		draw_line(Vector2(hx + 2, hy - 4), Vector2(hx + 4 + gal * 2.0, hy), hc, 1.0)
	# a stone cairn hung with blue scarves on the near rise
	var cx := 44.0
	for k in 5:
		_ellipse(Vector2(cx, 98 - k * 4), 12.0 - k * 2.0, 3.0, Color("#8a8478") if k % 2 == 0 else Color("#a09a8c"))
	draw_rect(Rect2(cx, 62, 1, 20), Color("#5a4030"))
	for k in 6:
		var a := -0.9 + k * 0.36
		var end := Vector2(cx, 64) + Vector2(sin(a) * 20.0, 22.0)
		draw_line(Vector2(cx, 64), end, Color(0.85, 0.85, 0.8, 0.6), 1.0)
		var flap := sin(t * 5.0 + k) * 1.5
		draw_rect(Rect2(lerpf(cx, end.x, 0.6) + flap, lerpf(64.0, end.y, 0.6), 2, 3), Color("#3a80d0") if k % 2 == 0 else Color("#f0f0f0"))
	# a golden eagle wheeling high
	var ea := t * 0.35
	var ep := Vector2(100 + cos(ea) * 50.0, (30.0 if _fair() else -60.0) + sin(ea) * 10.0)
	draw_line(ep + Vector2(-7, -1), ep, Color("#3a2a20"), 1.0)
	draw_line(ep, ep + Vector2(7, -1), Color("#3a2a20"), 1.0)
	draw_line(ep + Vector2(-7, -1), ep + Vector2(-9, 0), Color("#3a2a20"), 1.0)
	draw_line(ep + Vector2(7, -1), ep + Vector2(9, 0), Color("#3a2a20"), 1.0)
	# wind running through the long grass
	_floor([["#9ab460", 6], ["#92ac58", 8], ["#88a250", 10], ["#7e9848", 12], ["#748e40", 14], ["#6a8438", 30]])
	_snowfield()
	_campfire(100.0, 108.0, 12.0)
	for k in 5:
		var wx := fmod(t * 40.0 + k * 70.0, W + 120.0) - 60.0
		_ellipse(Vector2(wx, 110.0 + k * 13.0), 34.0, 3.0, Color(1, 1, 0.85, 0.12))
	for i in 46:
		var gx := float((i * 47) % W)
		var gy := 104.0 + float((i * 29) % 62)
		var gust := sin(t * 2.4 - gx * 0.04) * 2.0
		draw_line(Vector2(gx, gy), Vector2(gx + 2 + gust, gy - 5), Color("#5a7430"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 3 + gust, gy - 4), Color("#b4c870"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.35, 0.4, 0.2, 0.12))


# ---- demon lord's castle: a horned skull gate under a blood eclipse

func _bg_demoncastle() -> void:
	_sky(["#0a0410", "#14061a", "#200822", "#300a28", "#420c2a", "#561028", "#6a1622", "#7c1e1c"])
	_stars(16, 30.0)
	# the blood eclipse
	var pulse := 0.5 + 0.5 * sin(t * 1.3)
	draw_circle(Vector2(128, 22), 26.0 + pulse * 2.0, Color(1, 0.15, 0.1, 0.12))
	draw_circle(Vector2(128, 22), 17.0, Color("#e02818"))
	draw_circle(Vector2(128, 22), 15.0, Color("#0a0408"))
	# far spires, sharp as blades, windows burning
	for i in 9:
		var sx := 4.0 + i * 31.0
		if absf(sx - 128.0) < 30.0:
			continue
		var top := 18.0 + float((i * 17) % 22)
		draw_rect(Rect2(sx - 5, top + 10, 10, 90 - top), Color("#1a0c18"))
		_poly([Vector2(sx - 7, top + 10), Vector2(sx, top - 10), Vector2(sx + 7, top + 10)], Color("#1a0c18"))
		for k in 3:
			_poly([Vector2(sx + 5, top + 16 + k * 14), Vector2(sx + 10, top + 12 + k * 14), Vector2(sx + 5, top + 20 + k * 14)], Color("#1a0c18"))
		for wy in range(int(top) + 16, 90, 12):
			draw_rect(Rect2(sx - 1, wy, 2, 4), Color(1, 0.3, 0.1, 0.6 + 0.4 * sin(t * 3.0 + wy + i)))
	# curtain walls with jagged merlons and imp sentries
	draw_rect(Rect2(-8, 66, W + 16, 34), Color("#241420"))
	for x in range(-8, W + 8, 10):
		_poly([Vector2(x, 66), Vector2(x + 4, 58), Vector2(x + 8, 66)], Color("#241420"))
	for row in 3:
		draw_rect(Rect2(-8, 74 + row * 9, W + 16, 1), Color("#180c16"))
	for i in 3:
		var ix: float = [30.0, 200.0, 236.0][i]
		var hop := absf(sin(t * 2.0 + i * 1.7)) * 2.0
		draw_rect(Rect2(ix - 2, 58 - hop, 4, 6), Color("#3a1418"))
		_poly([Vector2(ix - 2, 58 - hop), Vector2(ix - 4, 54 - hop), Vector2(ix - 1, 57 - hop)], Color("#3a1418"))
		_poly([Vector2(ix + 2, 58 - hop), Vector2(ix + 4, 54 - hop), Vector2(ix + 1, 57 - hop)], Color("#3a1418"))
		var wf := 2.0 if sin(t * 10.0 + i) > 0.0 else 0.0
		_poly([Vector2(ix - 2, 60 - hop), Vector2(ix - 8, 56 - hop - wf), Vector2(ix - 6, 62 - hop)], Color("#2a0e14"))
		_poly([Vector2(ix + 2, 60 - hop), Vector2(ix + 8, 56 - hop - wf), Vector2(ix + 6, 62 - hop)], Color("#2a0e14"))
		draw_rect(Rect2(ix - 1, 59 - hop, 1, 1), Color("#ffd040"))
		draw_rect(Rect2(ix + 1, 59 - hop, 1, 1), Color("#ffd040"))
	# the gate: a colossal horned skull, its maw the doorway
	var bone := Color("#4a3a3a")
	var bdark := Color("#2e2224")
	_poly([Vector2(84, 100), Vector2(82, 60), Vector2(92, 40), Vector2(128, 30), Vector2(164, 40), Vector2(174, 60), Vector2(172, 100)], bone)
	_poly([Vector2(128, 30), Vector2(164, 40), Vector2(174, 60), Vector2(172, 100), Vector2(150, 100), Vector2(156, 60)], bdark)
	for side: float in [-1.0, 1.0]:
		var hb := Vector2(128.0 + side * 34.0, 42)
		_poly([hb, hb + Vector2(side * 14.0, -10), hb + Vector2(side * 22.0, -30), hb + Vector2(side * 16.0, -36), hb + Vector2(side * 14.0, -20), hb + Vector2(side * 2.0, -8)], Color("#3a2a2c"))
		var eye := Vector2(128.0 + side * 16.0, 54)
		_poly([eye + Vector2(-9, -4), eye + Vector2(9, -5), eye + Vector2(7, 5), eye + Vector2(-7, 6)], Color("#0a0406"))
		draw_circle(eye, 3.0 + pulse, Color(1, 0.2, 0.05, 0.5 + pulse * 0.4))
		draw_circle(eye, 1.5, Color("#ffd060"))
	_poly([Vector2(124, 62), Vector2(128, 70), Vector2(132, 62)], Color("#0a0406"))
	_poly([Vector2(104, 100), Vector2(104, 80), Vector2(116, 72), Vector2(140, 72), Vector2(152, 80), Vector2(152, 100)], Color("#120608"))
	draw_circle(Vector2(128, 92), 22.0, Color(1, 0.25, 0.05, 0.12 + pulse * 0.08))
	for k in 6:
		var fx := 106.0 + k * 8.0
		_poly([Vector2(fx, 72 + absf(k - 2.5) * 2.0), Vector2(fx + 3, 82), Vector2(fx + 6, 72 + absf(k - 2.5) * 2.0)], Color("#d8ccb8"))
	var gate := 84.0 + roundf(sin(t * 0.5) * 1.0)
	for k in 6:
		draw_rect(Rect2(108 + k * 8, gate, 2, 100 - gate), Color("#2a2028"))
	# black-flame pillars flanking the approach
	for px in [62.0, 194.0]:
		draw_rect(Rect2(px - 5, 78, 10, 22), Color("#2a1a22"))
		draw_rect(Rect2(px - 7, 76, 14, 3), Color("#3a2a30"))
		for k in 4:
			var fl := sin(t * (8.0 + k * 2.1) + px + k) * 0.5 + 0.5
			var w := 6.0 - k * 1.3
			var fcol: Color = [Color("#200814"), Color("#5a0a20"), Color("#c01830"), Color("#ff8060")][k]
			_poly([Vector2(px - w, 76), Vector2(px + sin(t * 5.0 + k + px) * 2.0, 76 - (12.0 + fl * 8.0) * (1.0 - k * 0.2)), Vector2(px + w, 76)], fcol)
		draw_circle(Vector2(px, 70), 16.0, Color(1, 0.1, 0.1, 0.08))
	# banners of the demon lord
	for bx in [36.0, 220.0]:
		draw_rect(Rect2(bx - 1, 64, 1, 4), Color("#1a0a10"))
		for k in 12:
			var wv := sin(t * 2.0 - k * 0.5) * k * 0.15
			draw_rect(Rect2(bx - 6 + wv, 66 + k * 2, 12, 2), Color("#6a0a14"))
		draw_circle(Vector2(bx, 76), 3.0, Color("#d0a030"))
		draw_circle(Vector2(bx, 76), 1.5, Color("#6a0a14"))
		_poly([Vector2(bx - 6, 90), Vector2(bx, 94), Vector2(bx + 6, 90)], Color("#6a0a14"))
	# the courtyard of black stone, cracks glowing with hellfire
	_floor([["#2a1a22", 6], ["#261820", 8], ["#22161e", 10], ["#1e141c", 12], ["#1a121a", 14], ["#161018", 30]])
	var yy := 100.0
	for r in 6:
		var ch: float = [6.0, 8.0, 10.0, 12.0, 14.0, 30.0][r]
		draw_rect(Rect2(-8, yy + ch - 1, W + 16, 1), Color("#0e080c"))
		var cw := 18.0 + r * 6.0
		for k in int((W + 16) / cw) + 2:
			draw_rect(Rect2(-8 + k * cw + (r % 2) * cw * 0.5, yy, 1, ch - 1), Color("#0e080c"))
		yy += ch
	var glow := Color(1, 0.25, 0.05, 0.4 + pulse * 0.4)
	for c in [[30.0, 116.0], [120.0, 160.0], [200.0, 130.0], [80.0, 140.0], [236.0, 164.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		draw_line(Vector2(cx, cy), Vector2(cx + 10, cy + 3), glow, 1.0)
		draw_line(Vector2(cx + 10, cy + 3), Vector2(cx + 18, cy - 1), glow, 1.0)
		draw_line(Vector2(cx + 10, cy + 3), Vector2(cx + 13, cy + 9), glow, 1.0)
	_ellipse(Vector2(128, 104), 40.0, 4.0, Color(1, 0.2, 0.05, 0.1))
	# bats spilling from the towers, embers drifting up
	for i in 8:
		var a := t * (0.6 + (i % 3) * 0.15) + i * 0.8
		var bp := Vector2(128 + cos(a) * (60.0 + i * 6.0), 36 + sin(a * 1.6) * 14.0)
		var wf := 2.0 if sin(t * 14.0 + i) > 0.0 else -1.0
		draw_line(bp + Vector2(-3, -wf), bp, Color("#060206"), 1.0)
		draw_line(bp, bp + Vector2(3, -wf), Color("#060206"), 1.0)
	for i in 14:
		var ey := fmod(i * 31.0 + t * (10.0 + (i % 3) * 4.0), 170.0)
		var ex := fmod(i * 59.0 + sin(t + i) * 6.0, W + 8.0) - 4.0
		draw_rect(Rect2(roundf(ex), 170.0 - ey, 1, 1), Color(1, 0.5, 0.2, 1.0 - ey / 170.0))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.5, 0.1, 0.1, 0.1))


# ---- bonfire: a night clearing round a roaring fire, tents, sparks, fireflies

func _bg_bonfire() -> void:
	_sky(["#06081a", "#0a0e22", "#0e122a", "#121834", "#181c3a", "#1e2240", "#242644", "#2a2a46"])
	_stars(50, 60.0)
	draw_circle(Vector2(46, 24), 7.0, Color("#f0ecd8"))
	draw_circle(Vector2(49, 22), 6.0, Color("#0a0e22"))
	var fl := 0.5 + 0.5 * sin(t * 9.0) * sin(t * 5.3)
	var fc := Vector2(128, 104)
	# the dark treeline, its nearer trunks lit by the fire
	for i in 22:
		var px := -6.0 + i * 12.5 + float((i * 7) % 5)
		_pine(px, 90.0, 30.0 + float((i * 5) % 12), Color("#0c1418"), Color("#10181c"))
	draw_rect(Rect2(-8, 88, W + 16, 12), Color("#0c1418"))
	for x in [70.0, 96.0, 160.0, 188.0]:
		var near := 1.0 - absf(x - 128.0) / 80.0
		draw_rect(Rect2(x - 2, 56, 4, 44), Color(0.25 + near * 0.25 * fl, 0.14 + near * 0.08 * fl, 0.08, 1.0))
	# tents pitched at the edge of the light
	for tn in [[34.0, 22.0, "#8a5a2a"], [214.0, 26.0, "#3a6a5a"]]:
		var tx: float = tn[0]
		var tw: float = tn[1]
		var tc := Color(tn[2])
		_poly([Vector2(tx - tw, 100), Vector2(tx, 100 - tw * 0.95), Vector2(tx + tw, 100)], tc.darkened(0.3))
		_poly([Vector2(tx, 100 - tw * 0.95), Vector2(tx + (tw if tx < 128.0 else -tw), 100), Vector2(tx, 100)], tc)
		_poly([Vector2(tx - 4, 100), Vector2(tx, 100 - tw * 0.5), Vector2(tx + 4, 100)], Color("#0a0806"))
		draw_line(Vector2(tx, 100 - tw * 0.95), Vector2(tx, 100 - tw * 0.95 - 4), Color("#5a4030"), 1.0)
	# the clearing floor, warm near the fire
	_floor([["#2a2418", 6], ["#28221a", 8], ["#26201a", 10], ["#241e18", 12], ["#221c16", 14], ["#201a14", 30]])
	_ellipse(Vector2(128, 120), 130.0, 30.0, Color(1, 0.55, 0.2, 0.06 + fl * 0.03))
	_ellipse(Vector2(128, 110), 80.0, 14.0, Color(1, 0.55, 0.2, 0.08 + fl * 0.04))
	for i in 26:
		var gx := float((i * 53) % W)
		var gy := 108.0 + float((i * 37) % 56)
		draw_line(Vector2(gx, gy), Vector2(gx - 1, gy - 2), Color("#3a3420"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2, gy - 2), Color("#3a3420"), 1.0)
	# log benches and a pot on a tripod
	for lg in [[60.0, 108.0], [196.0, 108.0]]:
		var lx: float = lg[0]
		var ly: float = lg[1]
		draw_rect(Rect2(lx - 16, ly - 4, 32, 5), Color("#5a3a22"))
		draw_rect(Rect2(lx - 16, ly - 4, 32, 1), Color("#8a5a32"))
		_ellipse(Vector2(lx - 16, ly - 1.5), 2.0, 2.5, Color("#a07a50"))
		_ellipse(Vector2(lx + 16, ly - 1.5), 2.0, 2.5, Color("#a07a50"))
	# the ring of stones and the fire itself
	draw_line(fc + Vector2(-18, 0), fc + Vector2(-8, -30), Color("#3a2a1a"), 1.0)
	draw_line(fc + Vector2(18, 0), fc + Vector2(8, -30), Color("#3a2a1a"), 1.0)
	draw_circle(fc, 50.0 + fl * 4.0, Color(1, 0.55, 0.2, 0.06))
	for k in 6:
		var lx := fc.x - 12.0 + k * 5.0
		draw_line(Vector2(lx, fc.y), Vector2(fc.x + (lx - fc.x) * 0.3, fc.y - 10), Color("#3a2414"), 2.0)
	_fire(fc.x - 4, fc.y, 26.0)
	_fire(fc.x + 5, fc.y, 22.0)
	_fire(fc.x, fc.y, 30.0)
	for k in 10:
		var a := PI + k * PI / 9.0
		var sp := fc + Vector2(cos(a) * 18.0, 1.0 - sin(a) * 3.0 + 1.0)
		_ellipse(sp, 3.0, 2.0, Color("#5a5450"))
		_ellipse(sp + Vector2(-0.5, -0.5), 2.0, 1.0, Color(0.6 + fl * 0.2, 0.5, 0.42))
	for k in 5:
		var sp := fc + Vector2(-14.0 + k * 7.0, 4.0)
		_ellipse(sp, 3.5, 2.0, Color("#4a4440"))
	# sparks spiralling up into the night
	for i in 24:
		var life := fmod(i * 0.137 + t * (0.35 + (i % 4) * 0.06), 1.0)
		var sx := fc.x + sin(life * 9.0 + i) * (4.0 + life * 16.0)
		var sy := fc.y - 20.0 - life * 90.0
		var sc := Color(1, 0.8 - life * 0.5, 0.3 - life * 0.3, 1.0 - life)
		draw_rect(Rect2(roundf(sx), roundf(sy), 1, 1 + int(life < 0.3)), sc)
	# fireflies at the edge of the woods
	for i in 10:
		var bp := Vector2(fmod(i * 37.0 + sin(t * 0.7 + i) * 14.0, W), 80.0 + sin(t * 0.9 + i * 1.7) * 10.0 + (i % 3) * 8.0)
		var on := sin(t * 2.0 + i * 2.3)
		if on > 0.0:
			draw_rect(Rect2(roundf(bp.x), roundf(bp.y), 1, 1), Color(0.9, 1.0, 0.5, on))
			draw_circle(bp, 3.0, Color(0.8, 1.0, 0.4, on * 0.15))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.6, 0.3, 0.1, 0.1))


# ---- canal city: pastel palazzi over a green canal, gondolas, an arched bridge

func _palazzo(x: float, w: float, top: float, wall: Color, i: int) -> void:
	draw_rect(Rect2(x, top, w, 86 - top), wall)
	draw_rect(Rect2(x + w - 2, top, 2, 86 - top), wall.darkened(0.2))
	draw_rect(Rect2(x - 1, top - 2, w + 2, 2), Color("#e8e0d0"))
	draw_rect(Rect2(x - 1, top - 4, w + 2, 2), Color("#a85a3a"))
	for wy in range(int(top) + 5, 78, 12):
		for wx in range(int(x) + 3, int(x + w) - 5, 7):
			draw_circle(Vector2(wx + 2, wy + 2), 2.0, Color("#2a2a34"))
			_window_pane(Rect2(wx, wy + 2, 4, 6), Color("#2a2a34"), wx + wy * 5 + i)
			draw_rect(Rect2(wx - 1, wy + 8, 6, 1), Color("#e8e0d0"))
			if (wx + wy + i) % 4 == 0:
				draw_rect(Rect2(wx, wy + 5, 4, 3), Color("#c84060"))
	if i % 2 == 0:
		draw_rect(Rect2(x + 2, top + 16, w - 4, 1), Color("#e8e0d0"))
		for k in int((w - 4) / 3.0):
			draw_rect(Rect2(x + 2 + k * 3, top + 17, 1, 3), Color("#e8e0d0"))
	draw_rect(Rect2(x, 80, w, 6), wall.darkened(0.35))
	draw_rect(Rect2(x, 83, w, 3), Color("#4a5a3a"))


func _bg_canalcity() -> void:
	_sky(["#6a9ad0", "#78a4d4", "#88aed8", "#9ab8da", "#acc2da", "#bec8d6", "#d0cccc", "#e0d0c0"])
	_clouds(Color("#fff8f0"), Color("#d8d0d8"))
	# a bell tower and a domed church far off
	draw_rect(Rect2(184, 8, 14, 60), Color("#c87a5a"))
	draw_rect(Rect2(184, 8, 14, 1), Color("#e8e0d0"))
	draw_rect(Rect2(186, 14, 10, 8), Color("#3a3038"))
	draw_rect(Rect2(190, 14, 2, 8), Color("#c87a5a"))
	_poly([Vector2(183, 8), Vector2(191, -6), Vector2(199, 8)], Color("#6a8a6a"))
	_ellipse(Vector2(60, 46), 18.0, 14.0, Color("#9ab0b0"))
	draw_rect(Rect2(42, 46, 36, 20), Color("#e0d4c0"))
	draw_rect(Rect2(59, 28, 2, 6), Color("#c0a040"))
	# the palazzi lining the far bank
	var walls := [Color("#e0a080"), Color("#e8c890"), Color("#d08070"), Color("#e8d8b8"), Color("#c89078"), Color("#f0b8a0"), Color("#d8b070")]
	var xs := [[-8.0, 30.0, 40.0], [22.0, 30.0, 30.0], [52.0, 34.0, 44.0], [86.0, 26.0, 36.0], [146.0, 36.0, 32.0], [182.0, 30.0, 46.0], [212.0, 52.0, 36.0]]
	for i in xs.size():
		_palazzo(xs[i][0], xs[i][1], xs[i][2], walls[i], i)
	# striped mooring poles
	for px in [16.0, 70.0, 166.0, 230.0]:
		for k in 6:
			draw_rect(Rect2(px, 72 + k * 3, 2, 3), Color("#2a4aa0") if k % 2 == 0 else Color("#f4f0e8"))
		draw_rect(Rect2(px - 1, 70, 4, 2), Color("#c0a040"))
	# the canal
	draw_rect(Rect2(-8, 86, W + 16, 14), Color("#3a7a6a"))
	for k in 6:
		draw_rect(Rect2(xs[k + 1][0] + 4, 87 + k % 2, xs[k + 1][1] - 8, 3), Color(0.9, 0.7, 0.5, 0.18))
	if look == "night" or look == "dusk":
		# lit windows trembling on the canal
		for k in 22:
			var lx := float((k * 47) % W)
			if lx < 104.0 or lx > 152.0:
				for j in 5:
					draw_rect(Rect2(roundf(lx + sin(t * 2.0 + j * 1.3 + k)), 87 + j * 2, 3, 1), _em(Color(1.0, 0.76, 0.38, 0.5 - j * 0.07)))
	for i in 20:
		var rx := fmod(i * 31.0 + t * (6.0 + (i % 3) * 2.0), W + 20.0) - 10.0
		draw_rect(Rect2(roundf(rx), 88 + (i * 7) % 11, 4, 1), Color("#8ac0a8"))
	# a stone bridge arching over the water
	_poly([Vector2(104, 86), Vector2(110, 74), Vector2(128, 68), Vector2(146, 74), Vector2(152, 86), Vector2(144, 86), Vector2(140, 80), Vector2(128, 76), Vector2(116, 80), Vector2(112, 86)], Color("#e0d8c8"))
	_poly([Vector2(112, 86), Vector2(116, 80), Vector2(128, 76), Vector2(140, 80), Vector2(144, 86)], Color("#2a4a40"))
	for k in 7:
		draw_rect(Rect2(110 + k * 6, 70 - absf(k - 3) * 1.5, 1, 4), Color("#c8c0b0"))
	draw_line(Vector2(108, 72), Vector2(128, 66), Color("#c8c0b0"), 1.0)
	draw_line(Vector2(128, 66), Vector2(148, 72), Color("#c8c0b0"), 1.0)
	if look == "snow":
		for k in 10:
			_ledge_snow(108 + k * 4, 72 - minf(k, 9 - k) * 1.4, 4)
	# a gondola gliding along, its gondolier poling
	var gx := fmod(t * 9.0, W + 80.0) - 40.0
	var gy := 94.0 + sin(t * 1.5) * 0.5
	_poly([Vector2(gx - 16, gy - 4), Vector2(gx - 12, gy), Vector2(gx + 12, gy), Vector2(gx + 18, gy - 8), Vector2(gx + 17, gy - 8), Vector2(gx + 11, gy - 2), Vector2(gx - 12, gy - 2)], Color("#141418"))
	draw_rect(Rect2(gx + 16, gy - 9, 2, 3), Color("#c0c0c8"))
	if not _fair():
		draw_circle(Vector2(gx + 17, gy - 11), 5.0, _em(Color(1, 0.75, 0.35, 0.18)))
		draw_rect(Rect2(gx + 16, gy - 12, 2, 3), _em(Color("#ffd880")))
	draw_rect(Rect2(gx - 4, gy - 6, 8, 4), Color("#6a1a2a"))
	var pole := sin(t * 1.8) * 3.0
	draw_rect(Rect2(gx - 11, gy - 13, 3, 9), Color("#f4f0e8"))
	draw_rect(Rect2(gx - 11, gy - 12, 3, 1), Color("#2a2a8a"))
	draw_rect(Rect2(gx - 11, gy - 10, 3, 1), Color("#2a2a8a"))
	draw_circle(Vector2(gx - 9.5, gy - 15), 1.6, Color("#e0b090"))
	draw_rect(Rect2(gx - 12, gy - 17, 5, 1), Color("#e8d070"))
	draw_line(Vector2(gx - 8, gy - 11), Vector2(gx - 14 + pole, gy + 4), Color("#6a4a2a"), 1.0)
	_ellipse(Vector2(gx, gy + 2), 18.0, 1.0, Color(0, 0, 0, 0.2))
	# the quay where the fight happens, with its edge stones
	_floor([["#d0c4ac", 6], ["#c8bca4", 8], ["#c0b49c", 10], ["#b8ac94", 12], ["#b0a48c", 14], ["#a89c84", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 3), Color("#e8e0d0"))
	draw_rect(Rect2(-8, 103, W + 16, 1), Color("#8a7e68"))
	var yy := 104.0
	for r in 5:
		var ch: float = [6.0, 9.0, 12.0, 15.0, 30.0][r]
		var cw := 14.0 + r * 6.0
		for k in int((W + 16) / cw) + 2:
			var cx := -8.0 + k * cw + (r % 2) * cw * 0.5
			if (k + r) % 2 == 0:
				draw_rect(Rect2(cx, yy, cw, ch), Color(1, 1, 1, 0.05))
			draw_rect(Rect2(cx, yy, 1, ch), Color("#a09480"))
		draw_rect(Rect2(-8, yy + ch - 1, W + 16, 1), Color("#a09480"))
		yy += ch
	_snowfield()
	# flower boxes and a café table at the edges
	for side: float in [-1.0, 1.0]:
		var tx := 128.0 + side * 112.0
		draw_rect(Rect2(tx - 1, 116, 2, 12), Color("#2a2a30"))
		_ellipse(Vector2(tx, 116), 7.0, 2.0, Color("#f4f0e8"))
		_poly([Vector2(tx - 12, 100), Vector2(tx, 92), Vector2(tx + 12, 100)], Color("#c03030"))
		_poly([Vector2(tx - 4, 100), Vector2(tx, 92), Vector2(tx + 4, 100)], Color("#f4f0e8"))
		draw_rect(Rect2(tx, 100, 1, 16), Color("#4a4a50"))
		if look == "snow":
			_poly([Vector2(tx - 10, 98), Vector2(tx, 91), Vector2(tx + 10, 98), Vector2(tx, 94)], _em(Color("#f2f6fd")))
			_ledge_snow(tx - 6, 115, 12)
		if look == "night" or look == "dusk":
			draw_circle(Vector2(tx, 112), 9.0, _em(Color(1, 0.75, 0.35, 0.16)))
			draw_rect(Rect2(tx - 1, 111, 3, 4), _em(Color("#ffd880")))
	# pigeons on the quay
	for i in (3 if _fair() else 0):
		var px := 70.0 + i * 50.0 + sin(t * 0.4 + i) * 6.0
		var py := 160.0 - i * 4.0
		var peck := 1.0 if sin(t * 5.0 + i * 2.0) > 0.5 else 0.0
		_ellipse(Vector2(px, py), 3.0, 2.0, Color("#7a7a88"))
		draw_circle(Vector2(px + 3, py - 2 + peck * 2.0), 1.3, Color("#5a5a6a"))
	_gulls(Color("#4a4a5a"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.35, 0.25, 0.1))


# ---- highlands: misty green glens, purple heather, a ruined keep, a loch, shaggy cattle

func _bg_highlands() -> void:
	_sky(["#5a6a80", "#66788c", "#748698", "#8494a2", "#94a2ac", "#a4b0b6", "#b4bcbe", "#c2c8c6"])
	_clouds(Color("#e8ecf0"), Color("#a8b0bc"))
	# layered hills, softened by mist
	for layer in 3:
		var col: Color = [Color("#7a8a8a"), Color("#5e7a64"), Color("#4a6a48")][layer]
		col = _snowy(col, 0.65)
		for x in range(-8, W + 8, 2):
			var fx := float(x)
			var h := 54.0 + layer * 11.0 - absf(sin(fx * (0.012 + layer * 0.006) + layer * 2.1)) * (20.0 - layer * 3.0)
			draw_rect(Rect2(x, h, 2, 100 - h), col)
		draw_rect(Rect2(-8, 62 + layer * 10, W + 16, 6), Color(0.85, 0.88, 0.9, 0.2))
	# a loch in the glen
	_ellipse(Vector2(80, 86), 70.0, 6.0, Color("#6a8498"))
	_ellipse(Vector2(80, 85), 64.0, 4.0, Color("#8aa0b0"))
	for i in 8:
		var rx := 30.0 + fmod(i * 17.0 + t * 4.0, 100.0)
		draw_rect(Rect2(roundf(rx), 84 + (i % 3) * 2, 4, 1), Color("#b8c8d4"))
	# the ruined keep on its crag
	_poly([Vector2(176, 82), Vector2(186, 60), Vector2(222, 56), Vector2(236, 82)], _snowy(Color("#4a5a46"), 0.6))
	var keep := Color("#7a7670")
	draw_rect(Rect2(192, 26, 22, 36), keep)
	draw_rect(Rect2(210, 26, 4, 36), Color("#5a5650"))
	for k in 4:
		draw_rect(Rect2(192 + k * 6, 22, 4, 4), keep)
	_poly([Vector2(214, 26), Vector2(222, 34), Vector2(220, 46), Vector2(214, 44)], keep)
	draw_rect(Rect2(197, 34, 3, 6), Color("#2a2a2c"))
	_window_pane(Rect2(205, 44, 3, 6), Color("#2a2a2c"), 1 if look == "night" else 2)
	_window_pane(Rect2(199, 54, 6, 8), Color("#2a2a2c"), 4 if look == "night" else 2)
	draw_rect(Rect2(214, 50, 16, 12), keep.darkened(0.1))
	for k in 3:
		draw_rect(Rect2(214 + k * 6, 47 - k % 2 * 2, 3, 3), keep.darkened(0.1))
	for k in 4:
		draw_rect(Rect2(193 + k * 5, 30 + (k * 7) % 20, 3, 1), Color("#5a7a4a"))
	# a dry-stone wall winding down the slope
	var wall: Array = []
	for k in 16:
		wall.append(Vector2(-8 + k * 18.0, 92.0 + sin(k * 0.8) * 3.0))
	for k in wall.size() - 1:
		var a: Vector2 = wall[k]
		var b: Vector2 = wall[k + 1]
		for j in 6:
			var p := a.lerp(b, j / 6.0)
			_ellipse(p, 2.5, 2.0, Color("#8a8a84") if (k + j) % 2 == 0 else Color("#6e6e6a"))
			_ledge_snow(roundf(p.x) - 2, roundf(p.y) - 2, 4)
	# the near hillside of grass and heather
	_floor([["#5a7a44", 6], ["#56743e", 8], ["#506e3a", 10], ["#4a6836", 12], ["#446232", 14], ["#3e5c2e", 30]])
	for i in 34:
		var hx := float((i * 53) % W)
		var hy := 104.0 + float((i * 31) % 60)
		var big := i % 3 == 0
		for k in (4 if big else 2):
			draw_rect(Rect2(hx + k * 2 - 2, hy - (k % 2) * 2, 2, 2), Color("#8a4a8a") if k % 2 == 0 else Color("#a86aa8"))
		draw_rect(Rect2(hx - 2, hy + 2, 6 if big else 3, 1), Color("#3a5228"))
	_snowfield()
	# shaggy cattle grazing
	for c in [[30.0, 104.0, 1.0, 0.0], [232.0, 108.0, -1.0, 1.7]]:
		var cx: float = c[0]
		var cy: float = c[1]
		var dir: float = c[2]
		var graze := (2.0 if sin(t * 0.6 + c[3]) > 0.0 else 0.0)
		var hair := Color("#b0602e")
		draw_rect(Rect2(cx - 8, cy - 8, 16, 7), hair)
		for k in 8:
			draw_rect(Rect2(cx - 8 + k * 2, cy - 1, 1, 2), hair.darkened(0.15))
		for lx in [-6.0, -3.0, 3.0, 6.0]:
			draw_rect(Rect2(cx + lx, cy - 1, 2, 5), Color("#7a3a1c"))
		var hd := Vector2(cx + dir * 10.0, cy - 6 + graze)
		draw_rect(Rect2(hd.x - 3, hd.y - 2, 6, 5), hair)
		draw_rect(Rect2(hd.x - 3, hd.y - 3, 6, 2), Color("#d08048"))
		draw_line(hd + Vector2(-3, -2), hd + Vector2(-7, -5), Color("#e8dcc0"), 1.0)
		draw_line(hd + Vector2(3, -2), hd + Vector2(7, -5), Color("#e8dcc0"), 1.0)
		draw_line(Vector2(cx - dir * 8.0, cy - 7), Vector2(cx - dir * 10.0, cy - 2 + sin(t * 2.0 + cx) * 1.0), hair, 1.0)
	# mist rolling through the glen
	for i in 7:
		var mx := fmod(i * 53.0 + t * (3.0 + (i % 3)), W + 100.0) - 50.0
		_ellipse(Vector2(mx, 70.0 + float((i * 17) % 40)), 46.0, 5.0, Color(0.9, 0.92, 0.94, 0.18))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.3, 0.15, 0.12))


# ---- underworld freeze: the frozen lowest pit, souls locked in ice, a titan's wings

func _bg_underworldfreeze() -> void:
	_sky(["#04060e", "#060a16", "#0a101e", "#0e1626", "#121c30", "#18243a", "#1e2c44", "#26344e"])
	var pulse := 0.5 + 0.5 * sin(t * 0.9)
	# a vast frozen titan rising from the ice, wings spread, eyes faintly lit
	var wc := Color("#2c3a56")
	for side: float in [-1.0, 1.0]:
		var sh := Vector2(128.0 + side * 18.0, 40)
		_poly([sh, sh + Vector2(side * 30.0, -32), sh + Vector2(side * 70.0, -30), sh + Vector2(side * 108.0, -8),
			sh + Vector2(side * 96.0, 6), sh + Vector2(side * 84.0, 0), sh + Vector2(side * 74.0, 20), sh + Vector2(side * 60.0, 10),
			sh + Vector2(side * 46.0, 30), sh + Vector2(side * 34.0, 18), sh + Vector2(side * 12.0, 40)], wc)
		for k in 4:
			draw_line(sh + Vector2(side * 30.0, -32), sh + Vector2(side * (46.0 + k * 16.0), 26.0 - k * 8.0), Color("#4a5c7c"), 1.0)
		draw_line(sh, sh + Vector2(side * 30.0, -32), Color("#7a9cc4"), 1.0)
		draw_line(sh + Vector2(side * 30.0, -32), sh + Vector2(side * 70.0, -30), Color("#7a9cc4"), 1.0)
		_poly([Vector2(128 + side * 6.0, 12), Vector2(128 + side * 14.0, 0), Vector2(128 + side * 12.0, 14)], Color("#34445e"))
	_poly([Vector2(110, 80), Vector2(112, 40), Vector2(120, 22), Vector2(136, 22), Vector2(144, 40), Vector2(146, 80)], Color("#30405c"))
	draw_circle(Vector2(128, 22), 9.0, Color("#30405c"))
	draw_arc(Vector2(128, 22), 9.0, PI * 1.1, PI * 1.9, 8, Color("#7a9cc4"), 1.0)
	for side: float in [-1.0, 1.0]:
		draw_rect(Rect2(128 + side * 4.0 - 1.0, 21, 3, 2), Color(0.5, 0.9, 1.0, 0.6 + pulse * 0.4))
		draw_circle(Vector2(128 + side * 4.0, 22), 4.0, Color(0.5, 0.9, 1.0, 0.12 + pulse * 0.1))
	# breath of frost from the titan, drifting down
	for i in 10:
		var ph := fmod(t * 0.12 + i / 10.0, 1.0)
		draw_circle(Vector2(128 + sin(i * 2.1) * ph * 40.0, 28 + ph * 60.0), 3.0 + ph * 8.0, Color(0.75, 0.9, 1.0, 0.12 * (1.0 - ph)))
	# jagged walls of blue ice
	for x in range(-8, W + 8, 2):
		var fx := float(x)
		var h := 66.0 + absf(sin(fx * 0.05)) * 10.0 + sin(fx * 0.31) * 3.0
		if absf(fx - 128.0) < 24.0:
			h = 80.0
		draw_rect(Rect2(x, h, 2, 100 - h), Color("#3a5a7a"))
		draw_rect(Rect2(x, h, 2, 1), Color("#8ac0e0"))
	for i in 9:
		var sx := -2.0 + i * 31.0
		if absf(sx - 128.0) < 24.0:
			continue
		var sh := 18.0 + float((i * 7) % 12)
		_poly([Vector2(sx - 6, 100), Vector2(sx, 100 - sh - 50), Vector2(sx + 6, 100)], Color("#4a7aa0"))
		_poly([Vector2(sx, 100 - sh - 50), Vector2(sx + 6, 100), Vector2(sx + 2, 100)], Color("#6a9ac0"))
	# chains frozen mid-swing, hanging from the dark
	for cx in [40.0, 214.0]:
		for k in 12:
			draw_rect(Rect2(cx + (k % 2), k * 5, 2 if k % 2 == 0 else 1, 4), Color("#6a7a8a"))
		draw_rect(Rect2(cx - 2, 60, 6, 3), Color("#8aa8c0"))
	# the frozen lake floor, souls trapped beneath
	_floor([["#9ac4e0", 6], ["#8ebad8", 8], ["#82b0d0", 10], ["#76a6c8", 12], ["#6a9cc0", 14], ["#5e92b8", 30]])
	for s in [[30.0, 118.0, 0.0], [96.0, 150.0, 1.0], [184.0, 124.0, 2.0], [230.0, 156.0, 3.0], [150.0, 108.0, 4.0]]:
		var sx: float = s[0]
		var sy: float = s[1]
		var drift := sin(t * 0.4 + s[2]) * 1.0
		var sc := Color(0.2, 0.3, 0.45, 0.35)
		draw_circle(Vector2(sx + drift, sy - 6), 2.5, sc)
		draw_rect(Rect2(sx - 2 + drift, sy - 4, 5, 6), sc)
		draw_line(Vector2(sx - 2 + drift, sy - 3), Vector2(sx - 5 + drift, sy - 8), sc, 1.0)
		draw_line(Vector2(sx + 2 + drift, sy - 3), Vector2(sx + 5 + drift, sy - 8), sc, 1.0)
		draw_rect(Rect2(sx - 1 + drift, sy - 7, 1, 1), Color(0.6, 0.9, 1.0, 0.3 + pulse * 0.4))
	for c in [[20.0, 110.0], [120.0, 128.0], [200.0, 112.0], [70.0, 160.0], [236.0, 140.0]]:
		var cx: float = c[0]
		var cy: float = c[1]
		draw_line(Vector2(cx, cy), Vector2(cx + 14, cy + 2), Color("#dcf0ff"), 1.0)
		draw_line(Vector2(cx + 14, cy + 2), Vector2(cx + 20, cy - 2), Color("#dcf0ff"), 1.0)
		draw_line(Vector2(cx + 8, cy + 1), Vector2(cx + 10, cy + 7), Color("#dcf0ff"), 1.0)
	for i in 14:
		var gx := float((i * 61) % W)
		var gy := 104.0 + float((i * 23) % 60)
		draw_rect(Rect2(gx, gy, 6, 1), Color(1, 1, 1, 0.35))
	# icy wind and drifting snow
	for i in 40:
		var big := i % 5 == 0
		var sx := fmod(i * 53.0 + t * (30.0 + (i % 4) * 8.0), W + 16.0) - 8.0
		var sy := fmod(i * 29.0 + t * (6.0 + (i % 3) * 2.0), 178.0)
		draw_rect(Rect2(roundf(sx), roundf(sy), 2 if big else 1, 1), Color(0.85, 0.95, 1.0, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.5, 0.7, 0.12))


# ---- cage match: a steel octagon under hard spotlights, the crowd in the dark

func _bg_cagematch() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#0a0a10"))
	var pulse := 0.5 + 0.5 * sin(t * 2.0)
	# the lighting rig and a big screen
	draw_rect(Rect2(-8, 4, W + 16, 3), Color("#2a2a30"))
	for k in 6:
		var lx := 12.0 + k * 46.0
		draw_rect(Rect2(lx - 4, 7, 8, 5), Color("#3a3a40"))
		draw_circle(Vector2(lx, 12), 2.5, Color("#fffbe8"))
		_poly([Vector2(lx - 2, 12), Vector2(lx + 2, 12), Vector2(128 + (lx - 128) * 0.4 + 14, 104), Vector2(128 + (lx - 128) * 0.4 - 14, 104)], Color(1, 1, 0.9, 0.04))
	draw_rect(Rect2(104, 14, 48, 22), Color("#1a1a20"))
	draw_rect(Rect2(106, 16, 44, 18), Color(0.12, 0.08, 0.2))
	for k in 2:
		var col: Color = Color("#e04040") if k == 0 else Color("#4080e0")
		draw_rect(Rect2(110 + k * 22, 20, 14, 10), col.darkened(0.3 + pulse * 0.2))
		draw_circle(Vector2(117 + k * 22, 24), 3.0, col.lightened(0.2))
	draw_rect(Rect2(126, 23, 4, 2), Color("#f0f0f0"))
	# tiered crowd, faces in the dark, phones and camera flashes
	for row in 5:
		var ry := 44.0 + row * 9.0
		for i in 34:
			var px := -6.0 + i * 8.0 + (row % 2) * 4.0
			var cheer := maxf(sin(t * 4.0 + i * 0.8 + row), 0.0) * 2.0
			var tone := 0.08 + row * 0.025
			draw_circle(Vector2(px, ry - cheer), 2.5, Color(tone + 0.05, tone + 0.03, tone + 0.02))
			draw_rect(Rect2(px - 3, ry + 2 - cheer, 6, 6), Color(tone, tone, tone + 0.03))
			if (i * 7 + row * 3) % 11 == 0 and cheer > 1.5:
				draw_line(Vector2(px + 2, ry + 1 - cheer), Vector2(px + 4, ry - 5 - cheer), Color(tone, tone, tone + 0.03), 1.0)
			var fl := fmod(t * 1.3 + i * 0.37 + row * 0.71, 4.0)
			if fl < 0.08:
				draw_circle(Vector2(px, ry), 2.0, Color(1, 1, 1, 0.9))
				draw_circle(Vector2(px, ry), 5.0, Color(1, 1, 1, 0.15))
	# the apron of the octagon and its padded posts
	draw_rect(Rect2(-8, 94, W + 16, 6), Color("#1a1a22"))
	draw_rect(Rect2(-8, 94, W + 16, 1), Color("#4a4a58"))
	# chain-link fence along the back
	for x in range(-8, W + 8, 4):
		draw_line(Vector2(x, 60), Vector2(x + 4, 64), Color(0.6, 0.62, 0.68, 0.35), 1.0)
		draw_line(Vector2(x + 4, 60), Vector2(x, 64), Color(0.6, 0.62, 0.68, 0.35), 1.0)
	for y in range(64, 96, 4):
		for x in range(-8, W + 8, 4):
			draw_line(Vector2(x, y), Vector2(x + 4, y + 4), Color(0.6, 0.62, 0.68, 0.3), 1.0)
			draw_line(Vector2(x + 4, y), Vector2(x, y + 4), Color(0.6, 0.62, 0.68, 0.3), 1.0)
	draw_rect(Rect2(-8, 58, W + 16, 3), Color("#2a2a34"))
	draw_rect(Rect2(-8, 58, W + 16, 1), Color("#6a6a78"))
	for px in [-2.0, 84.0, 172.0, 258.0]:
		draw_rect(Rect2(px - 3, 56, 6, 44), Color("#1a1a22"))
		draw_rect(Rect2(px - 3, 70, 6, 18), Color("#a01c24"))
		draw_rect(Rect2(px - 3, 70, 2, 18), Color("#c83038"))
	# the canvas: logo in the middle, scuffs, a spotlight pool
	_floor([["#d8d4cc", 6], ["#d2cec6", 8], ["#ccc8c0", 10], ["#c6c2ba", 12], ["#c0bcb4", 14], ["#bab6ae", 30]])
	_ellipse(Vector2(128, 136), 60.0, 14.0, Color("#a01c24"))
	_ellipse(Vector2(128, 136), 54.0, 12.0, Color("#c8c4bc"))
	_poly([Vector2(108, 136), Vector2(128, 128), Vector2(148, 136), Vector2(128, 144)], Color("#a01c24"))
	_poly([Vector2(116, 136), Vector2(128, 131), Vector2(140, 136), Vector2(128, 141)], Color("#1a1a22"))
	for s in [[50.0, 120.0], [200.0, 150.0], [90.0, 160.0], [170.0, 112.0]]:
		_ellipse(Vector2(s[0], s[1]), 6.0, 1.5, Color(0.4, 0.38, 0.35, 0.2))
	_ellipse(Vector2(128, 140), 110.0, 24.0, Color(1, 1, 0.92, 0.1))
	# the front of the cage, up close and out of focus at the sides
	for side: float in [-1.0, 1.0]:
		var ex := 128.0 + side * 124.0
		for y in range(20, 170, 6):
			draw_line(Vector2(ex - 6, y), Vector2(ex + 6, y + 6), Color(0.55, 0.57, 0.62, 0.45), 1.0)
			draw_line(Vector2(ex + 6, y), Vector2(ex - 6, y + 6), Color(0.55, 0.57, 0.62, 0.45), 1.0)
		draw_rect(Rect2(ex - 2 * side - 2, 14, 4, 160), Color("#141418"))
	# haze drifting through the lights
	for i in 5:
		var hx := fmod(i * 61.0 + t * 3.0, W + 80.0) - 40.0
		_ellipse(Vector2(hx, 30.0 + i * 12.0), 40.0, 6.0, Color(0.8, 0.8, 0.9, 0.05))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.2, 0.25, 0.1))


# ---- festival: a night arena strung with lanterns, a roaring crowd, fireworks overhead

func _firework(c: Vector2, life: float, col: Color, n: int) -> void:
	if life < 0.25:
		var p := c + Vector2(0, (0.25 - life) * 4.0 * 70.0)
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 3), Color(1, 0.9, 0.6))
		return
	var f := (life - 0.25) / 0.75
	var r := 4.0 + f * 26.0
	for k in n:
		var a := k * TAU / n
		var p := c + Vector2(cos(a), sin(a)) * r + Vector2(0, f * f * 10.0)
		var q := c + Vector2(cos(a), sin(a)) * r * 0.75 + Vector2(0, f * f * 10.0)
		draw_line(q, p, Color(col.r, col.g, col.b, 1.0 - f), 1.0)
		if f < 0.6 or k % 2 == 0:
			draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(1, 1, 1, 1.0 - f))
	draw_circle(c, 20.0 * (1.0 - f), Color(col.r, col.g, col.b, 0.08 * (1.0 - f)))


func _bg_festival() -> void:
	_sky(["#080418", "#0c0620", "#120a2a", "#180e34", "#20123c", "#2a1844", "#341e4a", "#40244e"])
	_stars(30, 40.0)
	# fireworks bursting in turn
	var cols := [Color("#ff5050"), Color("#50d0ff"), Color("#ffd040"), Color("#b060ff"), Color("#60ff90")]
	for i in 5:
		var cyc := fmod(t * 0.45 + i * 0.29, 1.0)
		var n := int(floor(t * 0.45 + i * 0.29))
		var c := Vector2(30.0 + float((i * 47 + n * 61) % 196), 30.0 + float((i * 13 + n * 7) % 14))
		_firework(c, cyc, cols[(i + n) % cols.size()], 14 if i % 2 == 0 else 10)
	# the arena bowl, its stands packed
	_poly([Vector2(-8, 58), Vector2(40, 54), Vector2(216, 54), Vector2(264, 58), Vector2(264, 100), Vector2(-8, 100)], Color("#2a1a30"))
	draw_line(Vector2(-8, 58), Vector2(40, 54), Color("#6a4a5a"), 1.0)
	draw_line(Vector2(40, 54), Vector2(216, 54), Color("#6a4a5a"), 1.0)
	draw_line(Vector2(216, 54), Vector2(264, 58), Color("#6a4a5a"), 1.0)
	var shirts := [Color("#a03040"), Color("#305090"), Color("#c09030"), Color("#308050"), Color("#8040a0"), Color("#d0d0d0")]
	for row in 4:
		var ry := 61.0 + row * 7.0
		for i in 36:
			var px := -6.0 + i * 7.5 + (row % 2) * 3.5
			var jump := maxf(sin(t * 5.0 + i * 0.6 + row * 1.3), 0.0) * 2.0
			var sc: Color = shirts[(i * 5 + row * 3) % shirts.size()]
			var lit := 0.6 + row * 0.09
			draw_circle(Vector2(px, ry - jump), 2.0, Color("#d8a880").darkened(1.0 - lit))
			draw_rect(Rect2(px - 2.5, ry + 1 - jump, 5, 5), sc.darkened(1.0 - lit))
			if (i + row) % 5 == 0 and jump > 1.0:
				draw_line(Vector2(px - 2, ry + 1 - jump), Vector2(px - 4, ry - 4 - jump), sc.darkened(1.0 - lit), 1.0)
				draw_line(Vector2(px + 2, ry + 1 - jump), Vector2(px + 4, ry - 4 - jump), sc.darkened(1.0 - lit), 1.0)
			if (i * 3 + row * 7) % 13 == 0:
				var wv := sin(t * 6.0 + i) * 2.0
				draw_line(Vector2(px + 2, ry - jump), Vector2(px + 3 + wv, ry - 8 - jump), Color("#8a7a6a"), 1.0)
				draw_rect(Rect2(px + 3 + wv, ry - 10 - jump, 5, 3), cols[(i + row) % cols.size()])
	# tall flag masts and lantern strings over the field
	for mx in [6.0, 128.0, 250.0]:
		draw_rect(Rect2(mx - 1, 22, 2, 78), Color("#4a3a3a"))
		for k in 8:
			var wv := sin(t * 3.0 - k * 0.6) * k * 0.3
			draw_rect(Rect2(mx + 1, 22 + k * 1.5 + wv * 0.2, 12 - k, 2), cols[int(mx) % cols.size()])
	for span in [[6.0, 128.0], [128.0, 250.0]]:
		var a := Vector2(span[0], 26)
		var b := Vector2(span[1], 26)
		for k in 13:
			var f := float(k) / 12.0
			var p := a.lerp(b, f) + Vector2(0, sin(f * PI) * 16.0)
			draw_rect(Rect2(p.x, p.y, 1, 1), Color("#1a1018"))
			if k % 2 == 1:
				var lc: Color = [Color("#ff6040"), Color("#ffd050"), Color("#ff80c0")][k % 3]
				var gl := 0.8 + 0.2 * sin(t * 3.0 + k + span[0])
				draw_circle(p + Vector2(0, 4), 7.0, Color(lc.r, lc.g, lc.b, 0.12))
				_ellipse(p + Vector2(0, 4), 2.5, 3.0, lc * gl)
				draw_rect(Rect2(p.x - 1, p.y + 1, 3, 1), Color("#2a1a18"))
	# the barrier wall with sponsor banners and glowing torches
	draw_rect(Rect2(-8, 90, W + 16, 10), Color("#5a2a30"))
	draw_rect(Rect2(-8, 90, W + 16, 1), Color("#d0a040"))
	for k in 8:
		draw_rect(Rect2(-4 + k * 34, 92, 26, 6), cols[k % cols.size()].darkened(0.4))
		draw_rect(Rect2(0 + k * 34, 94, 18, 1), Color(1, 1, 1, 0.5))
	for tx in [40.0, 216.0]:
		_torch(tx, 80.0)
	# the sandy arena floor
	_floor([["#c8a070", 6], ["#c09868", 8], ["#b89060", 10], ["#b08858", 12], ["#a88050", 14], ["#a07848", 30]])
	for i in 28:
		var gx := float((i * 59) % W)
		var gy := 104.0 + float((i * 31) % 60)
		draw_rect(Rect2(gx, gy, 3, 1), Color("#987040"))
	# confetti and the lights of the bursts washing the field
	_falling(26, [Color("#ff5050"), Color("#50d0ff"), Color("#ffd040"), Color("#b060ff"), Color("#60ff90")], 178.0)
	var burst := 0.0
	for i in 5:
		var cyc := fmod(t * 0.45 + i * 0.29, 1.0)
		if cyc > 0.25 and cyc < 0.4:
			burst = maxf(burst, 1.0 - (cyc - 0.25) / 0.15)
	draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.9, 0.8, burst * 0.06))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.25, 0.1, 0.12))


# ---- bullring: a whitewashed plaza de toros under a hard sun, handkerchiefs waving

func _bg_bullring() -> void:
	_sky(["#4a8ad0", "#5a96d6", "#6aa2dc", "#7caee0", "#8ebae4", "#a2c6e6", "#b6d2e6", "#cadce4"])
	# the hard sun and its glare
	if look == "day":
		draw_circle(Vector2(214, 18), 32.0, Color(1, 0.95, 0.7, 0.10))
		draw_circle(Vector2(214, 18), 18.0, Color(1, 0.95, 0.7, 0.18))
		draw_circle(Vector2(214, 18), 9.0, Color("#fff8d8"))
	# flags along the top of the outer wall
	for k in 6:
		var fx := 12.0 + k * 46.0
		draw_rect(Rect2(fx, 16, 1, 16), Color("#5a4a3a"))
		for j in 8:
			var wv := sin(t * 4.0 - j * 0.7 + k) * j * 0.25
			draw_rect(Rect2(fx + 1 + j, 16 + wv, 1, 2), Color("#c02020"))
			draw_rect(Rect2(fx + 1 + j, 18 + wv, 1, 2), Color("#e8c030"))
			draw_rect(Rect2(fx + 1 + j, 20 + wv, 1, 2), Color("#c02020"))
	# the whitewashed outer wall, red tile trim and a row of arches
	draw_rect(Rect2(-8, 30, W + 16, 2), Color("#8a3020"))
	draw_rect(Rect2(-8, 32, W + 16, 2), Color("#b04030"))
	draw_rect(Rect2(-8, 34, W + 16, 22), Color("#ece4d0"))
	for k in 18:
		var ax := -4.0 + k * 15.0
		draw_rect(Rect2(ax, 41, 8, 11), Color("#7a5a44"))
		draw_circle(Vector2(ax + 4, 41), 4.0, Color("#7a5a44"))
		draw_rect(Rect2(ax, 41, 2, 11), Color("#5a3e30"))
	draw_rect(Rect2(-8, 54, W + 16, 2), Color("#c8b898"))
	# the stands, packed
	draw_rect(Rect2(-8, 56, W + 16, 32), Color("#b8946a"))
	var shirts := [Color("#e8e8e0"), Color("#3a3a48"), Color("#a83030"), Color("#d0a040"), Color("#405a90"), Color("#6a4a3a")]
	for row in 4:
		var ry := 59.0 + row * 7.0
		draw_rect(Rect2(-8, ry + 5, W + 16, 1), Color("#9a7a56"))
		for i in 36:
			var px := -6.0 + i * 7.5 + (row % 2) * 3.5
			var bob := maxf(sin(t * 3.0 + i * 0.9 + row), 0.0)
			var sc: Color = shirts[(i * 5 + row * 2) % shirts.size()]
			draw_circle(Vector2(px, ry - bob), 2.0, Color("#c8946a"))
			draw_rect(Rect2(px - 2.5, ry + 1 - bob, 5, 4), sc)
			if look == "rain" and (i * 5 + row * 7) % 3 == 0:
				# up go the umbrellas
				_dome(Vector2(px, ry - 2 - bob), 5.0, 4.0, [Color("#2a2a34"), Color("#8a2a2a"), Color("#2a4a6a")][(i + row) % 3])
			elif (i * 7 + row * 3) % 5 == 0:
				var wv := sin(t * 9.0 + i * 1.7 + row) * 2.0
				draw_line(Vector2(px + 2, ry - bob), Vector2(px + 3 + wv * 0.5, ry - 6 - bob), Color("#c8946a"), 1.0)
				draw_rect(Rect2(px + 2 + wv, ry - 9 - bob, 3, 3), Color("#ffffff"))
	# sombra on the left, sol on the right
	if _fair():
		draw_rect(Rect2(-8, 30, 104, 58), Color(0.12, 0.08, 0.25, 0.28))
		_poly([Vector2(96, 30), Vector2(104, 30), Vector2(96, 88)], Color(0.12, 0.08, 0.25, 0.28))
	# the red barrera, its gate and the burladeros
	draw_rect(Rect2(-8, 86, W + 16, 14), Color("#a82a20"))
	draw_rect(Rect2(-8, 86, W + 16, 2), Color("#e0b040"))
	for x in range(-8, W + 8, 9):
		draw_rect(Rect2(x, 88, 1, 12), Color("#801c16"))
	draw_rect(Rect2(116, 87, 24, 13), Color("#7a1c14"))
	draw_rect(Rect2(127, 87, 1, 13), Color("#5a120c"))
	draw_rect(Rect2(116, 93, 24, 1), Color("#5a120c"))
	for bx in [36.0, 204.0]:
		draw_rect(Rect2(bx, 89, 16, 12), Color("#b8342a"))
		draw_rect(Rect2(bx, 89, 16, 1), Color("#e0b040"))
		draw_rect(Rect2(bx + 15, 89, 1, 12), Color("#801c16"))
	# a muleta draped over the barrier
	var sw := sin(t * 1.6) * 1.0
	_poly([Vector2(72, 85), Vector2(90, 85), Vector2(91 + sw, 97), Vector2(84 + sw, 99), Vector2(76 + sw, 98), Vector2(71 + sw, 95)], Color("#d01830"))
	draw_line(Vector2(76, 86), Vector2(77 + sw, 97), Color("#a01020"), 1.0)
	draw_rect(Rect2(70, 84, 22, 1), Color("#6a4a2a"))
	if look == "night":
		# torches along the barrier
		for tx: float in [18.0, 64.0, 106.0, 150.0, 192.0, 238.0]:
			_torch(tx, 82.0)
	# golden sand with the painted rings
	_floor([["#e2bc74", 6], ["#dab46c", 8], ["#d2ac64", 10], ["#caa45c", 12], ["#c29c54", 14], ["#ba944c", 30]])
	for ring in [[150.0, 34.0], [210.0, 58.0]]:
		var prev := Vector2.ZERO
		for k in 65:
			var a := TAU * k / 64.0
			var p := Vector2(128.0 + cos(a) * ring[0], 136.0 + sin(a) * ring[1])
			if k > 0 and p.y > 102 and prev.y > 102:
				draw_line(prev, p, Color(1, 1, 0.95, 0.55), 1.0)
			prev = p
	if look == "night":
		for tx: float in [18.0, 64.0, 106.0, 150.0, 192.0, 238.0]:
			_ellipse(Vector2(tx, 105), 24.0, 4.0, _em(Color(1, 0.6, 0.25, 0.12)))
	for i in 30:
		draw_rect(Rect2(float((i * 59) % W), 104.0 + float((i * 37) % 70), 2, 1), Color("#b08a48"))
	# dust hanging in the heat
	for i in (0 if look == "rain" else 10):
		var dx := fmod(i * 53.0 + t * (5.0 + i % 3), W + 20.0) - 10.0
		var dy := 96.0 + float((i * 23) % 60) + sin(t + i) * 3.0
		draw_rect(Rect2(dx, dy, 1, 1), Color(1, 0.95, 0.8, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.4, 0.25, 0.1, 0.14))


# ---- fox shrine path: red torii gates climbing a dusky hill, stone foxes, foxfire

func _torii(cx: float, b: float, s: float, red: Color, dark: Color) -> void:
	var hw := 100.0 * s
	var pw := maxf(6.0 * s, 1.0)
	var top := b - 74.0 * s
	for side in [-1.0, 1.0]:
		var px: float = cx + side * hw
		draw_rect(Rect2(px - pw * 0.5, top, pw, b - top), red)
		draw_rect(Rect2(px + pw * 0.15, top, pw * 0.35, b - top), red.darkened(0.25))
		draw_rect(Rect2(px - pw * 0.6, b - 5.0 * s, pw * 1.2, 5.0 * s), dark)
	# nuki, the lower beam
	var ny := b - 58.0 * s
	draw_rect(Rect2(cx - hw - 10.0 * s, ny, (hw + 10.0 * s) * 2.0, maxf(4.0 * s, 1.0)), red)
	# gakuzuka, the centre strut
	draw_rect(Rect2(cx - 4.0 * s, top + 4.0 * s, 8.0 * s, ny - top - 4.0 * s), red.darkened(0.1))
	# kasagi, the upswept top beam with its black cap
	var ext := hw + 18.0 * s
	_poly([Vector2(cx - ext, top - 3.0 * s), Vector2(cx, top + 1.0 * s), Vector2(cx + ext, top - 3.0 * s),
		Vector2(cx + ext - 2.0 * s, top + 4.0 * s), Vector2(cx, top + 6.0 * s), Vector2(cx - ext + 2.0 * s, top + 4.0 * s)], red)
	_poly([Vector2(cx - ext - 2.0 * s, top - 6.0 * s), Vector2(cx, top - 2.0 * s), Vector2(cx + ext + 2.0 * s, top - 6.0 * s),
		Vector2(cx + ext, top - 2.0 * s), Vector2(cx, top + 1.0 * s), Vector2(cx - ext, top - 2.0 * s)], dark)


func _stonefox(x: float, base: float, dir: float) -> void:
	var st := Color("#a8a49c")
	var sh := Color("#7a766e")
	draw_rect(Rect2(x - 9, base - 6, 18, 6), Color("#6a6660"))
	draw_rect(Rect2(x - 10, base - 7, 20, 2), Color("#8a8680"))
	# body, and the tail curling up behind
	_poly([Vector2(x - 6 * dir, base - 7), Vector2(x + 6 * dir, base - 7), Vector2(x + 4 * dir, base - 20), Vector2(x - 2 * dir, base - 22)], st)
	_poly([Vector2(x - 6 * dir, base - 9), Vector2(x - 12 * dir, base - 16), Vector2(x - 11 * dir, base - 26), Vector2(x - 7 * dir, base - 20)], sh)
	# head with tall ears and a pointed snout
	draw_circle(Vector2(x + 2 * dir, base - 24), 4.0, st)
	_poly([Vector2(x + 4 * dir, base - 25), Vector2(x + 10 * dir, base - 23), Vector2(x + 4 * dir, base - 21)], st)
	_poly([Vector2(x - 1 * dir, base - 26), Vector2(x, base - 33), Vector2(x + 2 * dir, base - 27)], st)
	_poly([Vector2(x + 3 * dir, base - 27), Vector2(x + 5 * dir, base - 33), Vector2(x + 6 * dir, base - 26)], sh)
	draw_rect(Rect2(x + 3 * dir - 0.5, base - 25, 1, 1), Color("#2a2420"))
	# the red bib
	_poly([Vector2(x - 2 * dir, base - 20), Vector2(x + 5 * dir, base - 20), Vector2(x + 2 * dir, base - 15)], Color("#c8281c"))


func _bg_foxshrine() -> void:
	_sky(["#1a1838", "#26204a", "#382a5a", "#523466", "#703e68", "#904a62", "#b0605a", "#c87a56"])
	_stars(24, 36.0)
	draw_circle(Vector2(196, 22), 7.0, Color("#f4ecd0"))
	draw_circle(Vector2(199, 20), 6.0, Color("#26204a"))
	# the wooded hill and the cedars crowding the path
	_poly([Vector2(-8, 100), Vector2(-8, 62), Vector2(60, 50), Vector2(128, 44), Vector2(196, 50), Vector2(264, 60), Vector2(264, 100)], Color("#2a2240"))
	for i in 12:
		var cx := -6.0 + i * 11.0 if i < 6 else 158.0 + (i - 6) * 19.0
		var h := 40.0 + float((i * 17) % 22)
		_pine(cx, 100.0, h, Color("#1c1830"), Color("#2a2442"))
	# the shrine hall at the top of the steps
	draw_circle(Vector2(128, 62), 18.0, Color(1, 0.7, 0.4, 0.08))
	draw_rect(Rect2(116, 62, 24, 10), Color("#7a2a1c"))
	draw_rect(Rect2(124, 64, 8, 8), Color("#f0c070"))
	_poly([Vector2(110, 63), Vector2(128, 54), Vector2(146, 63), Vector2(143, 60), Vector2(128, 52), Vector2(113, 60)], Color("#2a1e24"))
	_poly([Vector2(113, 60), Vector2(128, 52), Vector2(143, 60)], Color("#3a2a30"))
	# the stone steps climbing to it
	_poly([Vector2(120, 72), Vector2(136, 72), Vector2(250, 100), Vector2(6, 100)], Color("#6a6070"))
	for k in 9:
		var f := float(k) / 8.0
		var y := 72.0 + f * f * 28.0
		var hw := 8.0 + f * f * 114.0
		draw_rect(Rect2(128 - hw, y, hw * 2.0, 1), Color("#4a4258"))
	# the corridor of torii, far to near
	for k in 7:
		var s := 0.18 * pow(1.35, k)
		var b := 100.0 - 26.0 * (1.09 - s) / 0.91
		var fog := (6.0 - k) / 6.0
		var red := Color("#e0401c").lerp(Color("#6a3048"), fog * 0.7)
		var dark := Color("#1e1418").lerp(Color("#3a2a40"), fog * 0.5)
		_torii(128.0, b, s, red, dark)
	# the paving at the foot of the steps
	_floor([["#7a7078", 6], ["#726870", 8], ["#6a6068", 10], ["#625860", 12], ["#5a5058", 14], ["#524850", 30]])
	var seams := [6.0, 14.0, 24.0, 36.0, 50.0]
	var rows := [6.0, 8.0, 10.0, 12.0, 14.0]
	for r in 5:
		var ry: float = 100.0 + seams[r]
		var rh: float = rows[r]
		draw_rect(Rect2(-8, ry, W + 16, 1), Color("#4a4048"))
		for x in range(-8 + (r % 2) * 14, W + 8, 28):
			draw_rect(Rect2(x, ry - rh + 1, 1, rh - 1), Color("#4a4048"))
	for i in 14:
		draw_rect(Rect2(float((i * 61) % W), 103.0 + float((i * 29) % 70), 2, 1), Color("#4a6a3a"))
	# stone lanterns and the guardian foxes
	for lx in [60.0, 196.0]:
		draw_rect(Rect2(lx - 2, 92, 4, 12), Color("#7a7670"))
		draw_rect(Rect2(lx - 5, 104, 10, 2), Color("#6a6660"))
		draw_rect(Rect2(lx - 4, 86, 8, 6), Color("#8a8680"))
		draw_rect(Rect2(lx - 2, 87, 4, 4), Color("#ffc060"))
		_poly([Vector2(lx - 7, 86), Vector2(lx, 81), Vector2(lx + 7, 86)], Color("#8a8680"))
		draw_circle(Vector2(lx, 89), 9.0 + sin(t * 17.0 + lx) * 0.5, Color(1, 0.75, 0.35, 0.12))
	_stonefox(28.0, 110.0, 1.0)
	_stonefox(228.0, 110.0, -1.0)
	# foxfire drifting through the gates
	for i in 7:
		var fx := 20.0 + fmod(i * 37.0 + t * (4.0 + i % 3), 216.0)
		var fy := 60.0 + float((i * 19) % 50) + sin(t * 1.4 + i * 2.0) * 6.0
		var pulse := 0.6 + 0.4 * sin(t * 3.0 + i)
		draw_circle(Vector2(fx, fy), 9.0, Color(0.4, 0.7, 1.0, 0.10 * pulse))
		draw_circle(Vector2(fx, fy), 3.0, Color(0.55, 0.85, 1.0, 0.7 * pulse))
		_poly([Vector2(fx - 3, fy), Vector2(fx + sin(t * 6.0 + i) * 1.5, fy - 8), Vector2(fx + 3, fy)], Color(0.55, 0.85, 1.0, 0.7 * pulse))
		draw_circle(Vector2(fx, fy), 1.4, Color(0.9, 0.97, 1.0, pulse))
	_falling(10, [Color("#d04020"), Color("#e87030"), Color("#b02818")], 178.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.05, 0.15, 0.15))


# ---- temple summit: atop a stepped pyramid, twin shrines, the sun stone, jungle haze below

func _bg_aztectemple() -> void:
	_sky(["#3a6aa0", "#4a7aa8", "#5e8aae", "#7a9ab0", "#98a8a8", "#b6b49c", "#d0bc8c", "#e0c080"])
	_clouds(Color("#f8ecd8"), Color("#d8c0a8"))
	# a far volcano breathing smoke
	_poly([Vector2(-8, 88), Vector2(20, 60), Vector2(34, 60), Vector2(70, 88)], Color("#7a8494"))
	for i in 6:
		var f := fmod(t * 0.08 + i / 6.0, 1.0)
		draw_circle(Vector2(27 + f * 30.0, 58 - f * 40.0), 3.0 + f * 9.0, Color(0.85, 0.82, 0.8, 0.35 * (1.0 - f)))
	# other pyramids rising out of the jungle far below
	for p in [[88.0, 64.0, 22.0], [214.0, 70.0, 16.0]]:
		var px: float = p[0]
		var ptop: float = p[1]
		var phw: float = p[2]
		var sh := (92.0 - ptop) / 5.0
		for k in 5:
			var hw := phw * (1.0 - k * 0.17)
			draw_rect(Rect2(px - hw, 92.0 - (k + 1) * sh, hw * 2.0, sh + 0.5), Color("#8a8a84").lerp(Color("#a8a49a"), k * 0.15))
		draw_rect(Rect2(px - 4, ptop - 6, 8, 6), Color("#7a6a64"))
	for i in 30:
		var cx := -8.0 + i * 9.0
		var cy := 90.0 + float((i * 7) % 5)
		draw_circle(Vector2(cx, cy), 7.0 + float((i * 3) % 3), Color("#4a6a4a") if i % 2 == 0 else Color("#3e5e42"))
	draw_rect(Rect2(-8, 94, W + 16, 6), Color("#3a5a3e"))
	for i in 4:
		var hx := fmod(i * 77.0 + t * 2.5, W + 80.0) - 40.0
		_ellipse(Vector2(hx, 88.0 + i * 3.0), 50.0, 4.0, Color(0.95, 0.9, 0.8, 0.12))
	# twin shrines on the summit: blue for rain, red for war
	for shrine in [[30.0, Color("#3a6ab0")], [226.0, Color("#b03a2a")]]:
		var x: float = shrine[0]
		var c: Color = shrine[1]
		draw_rect(Rect2(x - 24, 62, 48, 38), Color("#cabca0"))
		draw_rect(Rect2(x - 24, 62, 48, 2), Color("#e2d6bc"))
		draw_rect(Rect2(x + 18, 64, 6, 36), Color("#a89a80"))
		draw_rect(Rect2(x - 7, 78, 14, 22), Color("#2a1e1a"))
		if look == "night":
			# a fire inside each shrine
			_glow(Vector2(x, 92), 17.0)
			draw_rect(Rect2(x - 6, 80, 12, 20), _em(Color("#b04a20")))
			draw_rect(Rect2(x - 4, 86, 8, 14), _em(Color("#f09040").lerp(Color("#ffc060"), 0.5 + 0.5 * sin(t * 8.0 + x))))
		draw_rect(Rect2(x - 20, 30, 40, 32), c)
		for k in 4:
			draw_rect(Rect2(x - 20, 34 + k * 7, 40, 2), c.darkened(0.3))
			for j in 5:
				draw_rect(Rect2(x - 18 + j * 8, 36 + k * 7, 3, 3), Color("#e8dcc0") if (j + k) % 2 == 0 else c.lightened(0.3))
		for j in 7:
			draw_rect(Rect2(x - 20 + j * 6, 26, 4, 4), Color("#e8dcc0"))
	# the great sun stone
	var sc := Vector2(128, 56)
	draw_rect(Rect2(118, 84, 20, 16), Color("#9a8c74"))
	draw_rect(Rect2(114, 84, 28, 3), Color("#b0a288"))
	for k in 16:
		var a := TAU * k / 16.0 + PI / 16.0
		_poly([sc + Vector2(cos(a - 0.12), sin(a - 0.12)) * 26.0, sc + Vector2(cos(a), sin(a)) * 32.0, sc + Vector2(cos(a + 0.12), sin(a + 0.12)) * 26.0], Color("#a8987a"))
	draw_circle(sc, 27.0, Color("#b8a888"))
	draw_circle(sc, 25.0, Color("#a89878"))
	draw_circle(sc, 21.0, Color("#c0b090"))
	for k in 20:
		var a := TAU * k / 20.0
		draw_rect(Rect2(sc.x + cos(a) * 23.0 - 1, sc.y + sin(a) * 23.0 - 1, 2, 2), Color("#8a7a5e"))
	draw_circle(sc, 16.0, Color("#a89878"))
	for k in 4:
		var a := TAU * k / 4.0 + PI / 4.0
		_poly([sc + Vector2(cos(a - 0.3), sin(a - 0.3)) * 8.0, sc + Vector2(cos(a), sin(a)) * 15.0, sc + Vector2(cos(a + 0.3), sin(a + 0.3)) * 8.0], Color("#c8b898"))
	draw_circle(sc, 8.0, Color("#c8b898"))
	draw_rect(Rect2(sc.x - 4, sc.y - 2, 2, 2), Color("#5a4a3a"))
	draw_rect(Rect2(sc.x + 2, sc.y - 2, 2, 2), Color("#5a4a3a"))
	draw_rect(Rect2(sc.x - 1, sc.y + 3, 2, 3), Color("#b03a2a"))
	# feather banners on tall poles
	var feathers := [Color("#2a9a6a"), Color("#e0b030"), Color("#c03028")]
	for bx in [76.0, 180.0]:
		draw_rect(Rect2(bx, 34, 2, 66), Color("#5a3a24"))
		for k in 6:
			var wv := sin(t * 3.0 - k * 0.8 + bx) * (1.0 + k * 0.5)
			var fc: Color = feathers[k % 3]
			_poly([Vector2(bx + 2, 36 + k * 4), Vector2(bx + 12 + wv, 37 + k * 4 + wv * 0.3), Vector2(bx + 2, 40 + k * 4)], fc)
		_ellipse(Vector2(bx + 1, 33), 3.0, 2.0, Color("#2a9a6a"))
	# the plaster summit floor with its step-fret border
	_floor([["#c8b48c", 6], ["#c0ac84", 8], ["#b8a47c", 10], ["#b09c74", 12], ["#a8946c", 14], ["#a08c64", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 5), Color("#9a3a2a"))
	for x in range(-8, W + 8, 8):
		draw_rect(Rect2(x, 101, 4, 1), Color("#e8d8b0"))
		draw_rect(Rect2(x + 3, 101, 1, 3), Color("#e8d8b0"))
		draw_rect(Rect2(x + 3, 103, 4, 1), Color("#e8d8b0"))
	for i in 20:
		draw_rect(Rect2(float((i * 67) % W), 110.0 + float((i * 31) % 64), 3, 1), Color("#988460"))
	if look == "night":
		_light_pool(24.0, 116.0, 40.0)
		_light_pool(232.0, 116.0, 40.0)
	# smoking braziers at the platform corners
	for fx in [16.0, 240.0]:
		_poly([Vector2(fx - 9, 112), Vector2(fx + 9, 112), Vector2(fx + 5, 124), Vector2(fx - 5, 124)], Color("#8a4a2a"))
		draw_rect(Rect2(fx - 10, 111, 20, 2), Color("#a85a32"))
		draw_rect(Rect2(fx - 4, 124, 8, 6), Color("#6a3a22"))
		_fire(fx, 111.0, 12.0)
		for i in 6:
			var f := fmod(t * 0.35 + i / 6.0, 1.0)
			draw_circle(Vector2(fx + sin(f * 6.0 + fx) * 4.0 + f * 8.0, 100.0 - f * 70.0), 2.0 + f * 6.0, Color(0.3, 0.28, 0.26, 0.35 * (1.0 - f)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.2, 0.1, 0.13))


# ---- mountain fortress: a citadel on a crag above a sea of clouds, a falcon circling

func _bg_alamut() -> void:
	_sky(["#2a2050", "#3a2a5e", "#56346a", "#7a4270", "#a05470", "#c06a68", "#d88a66", "#e8a870"])
	if look == "day":
		_stars(16, 30.0)
	# the low sun behind the far peaks
	if look == "day":
		draw_circle(Vector2(70, 74), 30.0, Color(1, 0.75, 0.45, 0.12))
		draw_circle(Vector2(70, 74), 12.0, Color("#ffd890"))
	_peak(30.0, 46.0, 40.0, 86.0, Color("#6a4a6a"), Color("#4a3454"), Color("#e8c0b8"))
	_peak(100.0, 52.0, 34.0, 86.0, Color("#704e6c"), Color("#4e3858"), Color("#f0c8b8"))
	_peak(150.0, 40.0, 44.0, 86.0, Color("#5e4262"), Color("#42304e"), Color("#e0b8b4"))
	# the sea of clouds below
	for row in 3:
		var ry := 78.0 + row * 6.0
		var lit := Color("#f0b8a0").lerp(Color("#a07090"), row * 0.3)
		for i in 12:
			var cx := fmod(i * 26.0 + t * (1.5 + row) + row * 13.0, W + 52.0) - 26.0
			_ellipse(Vector2(cx, ry + 1), 18.0, 5.0, lit.darkened(0.2))
			_ellipse(Vector2(cx, ry), 16.0, 4.0, lit)
	# the crag and the citadel on top
	_poly([Vector2(140, 100), Vector2(160, 70), Vector2(172, 58), Vector2(196, 50), Vector2(230, 52), Vector2(252, 64), Vector2(264, 72), Vector2(264, 100)], Color("#3e2c40"))
	for k in 5:
		draw_line(Vector2(162 + k * 18, 70 - k * 2), Vector2(170 + k * 18, 96), Color("#30223a"), 1.0)
	var wall := Color("#8a6a68")
	var wsh := Color("#6a4e54")
	draw_rect(Rect2(172, 40, 80, 14), wall)
	for x in range(172, 252, 6):
		draw_rect(Rect2(x, 37, 4, 3), wall)
	for tw in [[176.0, 24.0, 10.0], [214.0, 14.0, 14.0], [246.0, 28.0, 10.0]]:
		var tx: float = tw[0]
		var ty: float = tw[1]
		var ww: float = tw[2]
		draw_rect(Rect2(tx - ww * 0.5, ty, ww, 54 - ty), wall)
		draw_rect(Rect2(tx + ww * 0.2, ty, ww * 0.3, 54 - ty), wsh)
		for j in 3:
			draw_rect(Rect2(tx - ww * 0.5 + j * ww * 0.4, ty - 3, ww * 0.25, 3), wall)
		_window_pane(Rect2(tx - 1, ty + 6, 2, 3), Color("#ffc870"), 1)
	draw_circle(Vector2(196, 40), 7.0, Color("#9a7a70"))
	draw_rect(Rect2(189, 40, 14, 6), wall)
	draw_rect(Rect2(195, 30, 1, 4), Color("#d0b070"))
	for k in 5:
		_window_pane(Rect2(178 + k * 14, 46, 2, 3), Color("#ffc870"), 1)
	for fl in [[214.0, 14.0], [246.0, 28.0]]:
		var bx: float = fl[0]
		var by: float = fl[1]
		draw_rect(Rect2(bx, by - 15, 1, 12), Color("#2a1e24"))
		for j in 7:
			draw_rect(Rect2(bx + 1 + j, by - 15 + sin(t * 4.0 - j * 0.7 + bx) * j * 0.3, 1, 4), Color("#a02030"))
	# the falcon wheeling overhead
	var fa := t * 0.7
	var fp := Vector2(118 + cos(fa) * 60.0, 30 + sin(fa) * 12.0)
	var flap := sin(t * 8.0) * 2.5
	var fd := -1.0 if sin(fa) > 0.0 else 1.0
	draw_line(fp, fp + Vector2(-6, -flap), Color("#1e1418"), 1.0)
	draw_line(fp, fp + Vector2(6, -flap), Color("#1e1418"), 1.0)
	draw_rect(Rect2(fp.x - 1, fp.y - 1, 3, 2), Color("#1e1418"))
	draw_rect(Rect2(fp.x - 1 - fd * 2.0, fp.y, 2, 1), Color("#1e1418"))
	# the terrace parapet
	draw_rect(Rect2(-8, 90, W + 16, 10), Color("#7a5e60"))
	draw_rect(Rect2(-8, 90, W + 16, 1), Color("#a08078"))
	for x in range(-8, W + 8, 14):
		draw_rect(Rect2(x, 84, 8, 6), Color("#7a5e60"))
		draw_rect(Rect2(x, 84, 8, 1), Color("#a08078"))
		draw_rect(Rect2(x + 6, 85, 2, 5), Color("#5e4648"))
	for x in range(-8, W + 8, 14):
		_ledge_snow(x, 84, 8)
		_ledge_snow(x + 8, 90, 6)
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, 95, 1, 5), Color("#5e4648"))
	draw_rect(Rect2(-8, 95, W + 16, 1), Color("#5e4648"))
	# stone flags of the terrace
	_floor([["#8a7068", 6], ["#826860", 8], ["#7a6058", 10], ["#725850", 12], ["#6a5048", 14], ["#624840", 30]])
	for sy in [106.0, 114.0, 124.0, 136.0, 150.0]:
		draw_rect(Rect2(-8, sy, W + 16, 1), Color("#584038"))
	for i in 18:
		draw_rect(Rect2(float((i * 71) % W), 103.0 + float((i * 23) % 70), 2, 1), Color("#5a4238"))
	_snowfield()
	if look == "night":
		_light_pool(20.0, 104.0, 30.0)
		_light_pool(236.0, 104.0, 30.0)
	_torch(20.0, 76.0)
	_torch(236.0, 76.0)
	if look == "day":
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.6, 0.4, 0.04))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.15, 0.14))


# ---- kraal at dusk: beehive huts and a cattle ring under a huge orange sun

func _dome(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var pts: Array = []
	for i in 13:
		var a := PI + PI * i / 12.0
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	_poly(pts, col)


func _hut(x: float, base: float, r: float, smoke: bool) -> void:
	_dome(Vector2(x, base), r, r * 0.95, Color("#3a2216"))
	# rings of thatch
	for k in 3:
		var rr := r * (0.85 - k * 0.25)
		var prev := Vector2.ZERO
		for j in 9:
			var a := PI + PI * j / 8.0
			var p := Vector2(x + cos(a) * rr, base - r * 0.95 * (1.0 - rr / r) + sin(a) * rr * 0.95)
			if j > 0:
				draw_line(prev, p, Color("#2a1810"), 1.0)
			prev = p
	# rim light along the sunward side
	for j in 6:
		var a := PI * 1.5 + PI * 0.5 * j / 6.0
		draw_rect(Rect2(x + cos(a) * r - 1, base + sin(a) * r * 0.95, 2, 1), Color("#e8903a"))
	_dome(Vector2(x - r * 0.25, base), r * 0.22, r * 0.36, Color("#120a08") if look != "night" else _em(Color("#e88a38")))
	if smoke:
		for i in 6:
			var f := fmod(t * 0.25 + i / 6.0, 1.0)
			draw_circle(Vector2(x + sin(f * 5.0 + x) * 3.0 + f * 10.0, base - r - f * 50.0), 1.5 + f * 5.0, Color(0.5, 0.35, 0.3, 0.3 * (1.0 - f)))


func _cow(x: float, base: float, dir: float, ph: float) -> void:
	var c := Color("#1e120c")
	_ellipse(Vector2(x, base - 6), 7.0, 3.5, c)
	for lx in [-5.0, -3.0, 3.0, 5.0]:
		draw_rect(Rect2(x + lx, base - 4, 1, 4), c)
	var graze := maxf(sin(t * 0.7 + ph), 0.0) * 4.0
	var hx := x + dir * 8.0
	var hy := base - 8.0 + graze
	draw_line(Vector2(x + dir * 5.0, base - 7), Vector2(hx, hy), c, 2.0)
	_ellipse(Vector2(hx + dir * 1.0, hy + 1), 2.0, 1.5, c)
	draw_line(Vector2(hx - 1, hy - 1), Vector2(hx - 3 * dir, hy - 4), c, 1.0)
	draw_line(Vector2(hx + 1, hy - 1), Vector2(hx + 3 * dir, hy - 4), c, 1.0)
	draw_line(Vector2(x - dir * 7.0, base - 7), Vector2(x - dir * 8.0, base - 2 + sin(t * 2.0 + ph)), c, 1.0)


func _bg_kraal() -> void:
	_sky(["#3a1838", "#5a2040", "#7e2a40", "#a03a3a", "#c04e30", "#d8662a", "#e8822a", "#f0a038"])
	# the huge setting sun
	if look == "day":
		draw_circle(Vector2(140, 84), 54.0, Color(1, 0.7, 0.3, 0.10))
		draw_circle(Vector2(140, 84), 38.0, Color(1, 0.75, 0.35, 0.14))
		draw_circle(Vector2(140, 84), 28.0, Color("#ffc050"))
		draw_circle(Vector2(140, 84), 24.0, Color("#ffd870"))
		for k in 3:
			draw_rect(Rect2(110, 72 + k * 6, 60, 1), Color(0.9, 0.4, 0.2, 0.35))
	# low hills and the flat plain
	_poly([Vector2(-8, 100), Vector2(-8, 86), Vector2(50, 80), Vector2(100, 88), Vector2(170, 86), Vector2(220, 78), Vector2(264, 84), Vector2(264, 100)], Color("#5a2a2e"))
	draw_rect(Rect2(-8, 94, W + 16, 6), Color("#4a2224"))
	# birds crossing the sunset
	for i in (5 if _fair() else 0):
		var bx := fmod(i * 23.0 + t * 9.0, W + 120.0) - 60.0
		var by := 40.0 + i * 4.0 + (i % 2) * 6.0 + sin(t * 1.2 + i) * 2.0
		var wf := 1.0 if sin(t * 9.0 + i * 1.7) > 0.0 else -1.0
		draw_line(Vector2(bx - 3, by - wf), Vector2(bx, by), Color("#2a1018"), 1.0)
		draw_line(Vector2(bx, by), Vector2(bx + 3, by - wf), Color("#2a1018"), 1.0)
	_acacia(20.0, 96.0, 42.0, Color("#24100e"))
	_acacia(236.0, 96.0, 34.0, Color("#24100e"))
	# the cattle ring: back stakes, cattle, front stakes
	var ring := Vector2(140, 96)
	for k in 40:
		var a := TAU * k / 40.0
		var p := ring + Vector2(cos(a) * 58.0, sin(a) * 5.0)
		if sin(a) < 0.0:
			draw_rect(Rect2(p.x, p.y - 9, 1, 9), Color("#2a1410"))
	draw_line(ring + Vector2(-58, -6), ring + Vector2(58, -6), Color("#2a1410"), 1.0)
	_cow(110.0, 98.0, 1.0, 0.0)
	_cow(142.0, 97.0, -1.0, 1.7)
	_cow(170.0, 99.0, 1.0, 3.1)
	for k in 40:
		var a := TAU * k / 40.0
		var p := ring + Vector2(cos(a) * 58.0, sin(a) * 5.0)
		if sin(a) >= 0.0:
			draw_rect(Rect2(p.x, p.y - 10, 1, 10), Color("#1e0e0a"))
	draw_line(ring + Vector2(-58, -2), ring + Vector2(58, -2), Color("#1e0e0a"), 1.0)
	# beehive huts around it
	_hut(56.0, 100.0, 18.0, true)
	_hut(22.0, 100.0, 12.0, false)
	_hut(222.0, 100.0, 16.0, false)
	_hut(250.0, 100.0, 11.0, true)
	# dry grass in the last light
	_floor([["#7a4428", 6], ["#703e26", 8], ["#663824", 10], ["#5c3222", 12], ["#522c20", 14], ["#48261e", 30]])
	_campfire(128.0, 110.0, 13.0)
	_night_eyes([Vector2(37, 97), Vector2(204, 98)])
	for i in 40:
		var gx := float((i * 53) % W)
		var gy := 103.0 + float((i * 29) % 72)
		var sw := sin(t * 1.8 + i) * 1.0
		draw_line(Vector2(gx, gy), Vector2(gx - 1 + sw, gy - 4), Color("#a86a38"), 1.0)
		draw_line(Vector2(gx + 1, gy), Vector2(gx + 2 + sw, gy - 3), Color("#8a5430"), 1.0)
	if look == "day":
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.5, 0.2, 0.05))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.05, 0.05, 0.16))


# ---- oni island: a jagged black isle under a red sky, a giant spiked iron gate

func _bg_oniisland() -> void:
	_sky(["#1a0608", "#2a0a0c", "#3e0e10", "#561410", "#701c12", "#8a2814", "#a43818", "#b84a1c"])
	# the blood moon
	draw_circle(Vector2(54, 30), 30.0, Color(1, 0.3, 0.2, 0.10))
	draw_circle(Vector2(54, 30), 16.0, Color("#e85a3a"))
	draw_circle(Vector2(49, 26), 4.0, Color("#c84a2e"))
	draw_circle(Vector2(60, 35), 3.0, Color("#c84a2e"))
	# red lightning now and then
	var strike := fmod(t, 5.3) < 0.14
	if strike:
		var lx := 200.0
		var ly := -8.0
		var bolt := int(t / 5.3)
		for k in 7:
			var nx := lx + float(((k * 37 + bolt * 13) % 17) - 8)
			var ny := ly + 11.0
			draw_line(Vector2(lx, ly), Vector2(nx, ny), Color("#ffb0a0"), 1.0)
			lx = nx
			ly = ny
	# the dark sea and its red-lit swell
	draw_rect(Rect2(-8, 80, W + 16, 20), Color("#1a0808"))
	for i in 18:
		var wx := fmod(i * 17.0 + t * 6.0, W + 20.0) - 10.0
		var wy := 82.0 + float((i * 7) % 16)
		draw_rect(Rect2(wx, wy, 4 + i % 3, 1), Color(0.8, 0.2, 0.1, 0.5))
	# jagged black spires
	var blk := Color("#0e0608")
	_poly([Vector2(-8, 100), Vector2(-8, 30), Vector2(6, 46), Vector2(14, 18), Vector2(26, 50), Vector2(36, 40), Vector2(48, 70), Vector2(62, 100)], blk)
	_poly([Vector2(196, 100), Vector2(208, 64), Vector2(218, 70), Vector2(232, 24), Vector2(242, 44), Vector2(250, 12), Vector2(264, 40), Vector2(264, 100)], blk)
	draw_line(Vector2(14, 18), Vector2(20, 40), Color("#5a1810"), 1.0)
	draw_line(Vector2(250, 12), Vector2(246, 40), Color("#5a1810"), 1.0)
	# rock walls flanking the gate
	_poly([Vector2(52, 100), Vector2(60, 56), Vector2(80, 50), Vector2(80, 100)], Color("#1a0c0e"))
	_poly([Vector2(176, 100), Vector2(176, 50), Vector2(196, 56), Vector2(204, 100)], Color("#1a0c0e"))
	# the great gate: iron doors, studded and spiked
	var iron := Color("#2a2226")
	draw_rect(Rect2(78, 22, 100, 78), Color("#1a1418"))
	draw_rect(Rect2(82, 30, 46, 70), iron)
	draw_rect(Rect2(128, 30, 46, 70), iron)
	draw_rect(Rect2(127, 30, 2, 70), Color("#0a0608"))
	for r in 6:
		for c in 6:
			var sx := 86.0 + c * 14.0 + (6.0 if c >= 3 else 0.0)
			draw_rect(Rect2(sx, 56 + r * 7, 2, 2), Color("#6a5a5e"))
	draw_rect(Rect2(82, 52, 92, 3), Color("#3a3036"))
	draw_rect(Rect2(82, 82, 92, 3), Color("#3a3036"))
	for x in range(76, 182, 7):
		var tip := 10.0 + float(x % 3) * 2.0
		_poly([Vector2(x, 22), Vector2(x + 3, tip), Vector2(x + 6, 22)], Color("#3a3036"))
		draw_line(Vector2(x + 3, tip), Vector2(x + 3, 16), Color("#6a5a5e"), 1.0)
	# the oni mask over the doors
	var mc := Vector2(128, 40)
	_poly([mc + Vector2(-10, -6), mc + Vector2(-16, -20), mc + Vector2(-6, -9)], Color("#d8c8a0"))
	_poly([mc + Vector2(10, -6), mc + Vector2(16, -20), mc + Vector2(6, -9)], Color("#d8c8a0"))
	draw_circle(mc, 11.0, Color("#a8201a"))
	_poly([mc + Vector2(-9, -3), mc + Vector2(-2, -1), mc + Vector2(-9, 1)], Color("#5a0e0a"))
	_poly([mc + Vector2(9, -3), mc + Vector2(2, -1), mc + Vector2(9, 1)], Color("#5a0e0a"))
	var glow := 0.6 + 0.4 * sin(t * 2.5)
	draw_circle(mc + Vector2(-5, -1), 5.0, Color(1, 0.8, 0.2, 0.15 * glow))
	draw_circle(mc + Vector2(5, -1), 5.0, Color(1, 0.8, 0.2, 0.15 * glow))
	draw_rect(Rect2(mc.x - 6, mc.y - 2, 2, 2), Color(1, 0.85, 0.3, glow))
	draw_rect(Rect2(mc.x + 4, mc.y - 2, 2, 2), Color(1, 0.85, 0.3, glow))
	draw_rect(Rect2(mc.x - 6, mc.y + 4, 12, 3), Color("#2a0606"))
	_poly([mc + Vector2(-5, 4), mc + Vector2(-4, 9), mc + Vector2(-3, 4)], Color("#f0e8d0"))
	_poly([mc + Vector2(3, 4), mc + Vector2(4, 9), mc + Vector2(5, 4)], Color("#f0e8d0"))
	# braziers at the gate
	for fx in [70.0, 186.0]:
		draw_rect(Rect2(fx - 5, 92, 10, 8), Color("#2a1e20"))
		draw_rect(Rect2(fx - 7, 90, 14, 2), Color("#3a3036"))
		_fire(fx, 90.0, 14.0)
	# black volcanic ground, cracks glowing
	_floor([["#2a1416", 6], ["#261214", 8], ["#221012", 10], ["#1e0e10", 12], ["#1a0c0e", 14], ["#160a0c", 30]])
	var cg := 0.5 + 0.5 * sin(t * 1.5)
	var crack := Color(1, 0.35, 0.1, 0.4 + cg * 0.4)
	for cr in [[20.0, 120.0, 60.0, 128.0, 82.0, 140.0], [150.0, 160.0, 186.0, 150.0, 230.0, 166.0], [100.0, 108.0, 126.0, 114.0, 140.0, 110.0]]:
		draw_line(Vector2(cr[0], cr[1]), Vector2(cr[2], cr[3]), crack, 1.0)
		draw_line(Vector2(cr[2], cr[3]), Vector2(cr[4], cr[5]), crack, 1.0)
	# a kanabo planted in the ground
	_poly([Vector2(228, 132), Vector2(234, 132), Vector2(236, 96), Vector2(226, 96)], Color("#2a2226"))
	for k in 5:
		draw_rect(Rect2(225 + (k % 2) * 8, 100 + k * 6, 3, 2), Color("#6a5a5e"))
	# embers rising
	for i in 18:
		var ey := 178.0 - fmod(i * 37.0 + t * (14.0 + (i % 4) * 3.0), 186.0)
		var ex := fmod(i * 59.0 + sin(t * 2.0 + i) * 6.0 + 10.0, float(W))
		draw_rect(Rect2(ex, ey, 1, 1), Color(1, 0.5 + (i % 3) * 0.15, 0.2, 0.8))
	if strike:
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.3, 0.2, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.05, 0.02, 0.18))


# ---- legion camp: rows of leather tents, eagle standards, campfires, an aqueduct far off

func _tent(x: float, base: float, w: float, h: float, col: Color) -> void:
	_poly([Vector2(x, base), Vector2(x + h * 0.6, base - h), Vector2(x + h * 0.6 + w, base - h), Vector2(x + w, base)], col)
	_poly([Vector2(x - h * 0.1, base), Vector2(x + h * 0.6, base - h), Vector2(x + h * 1.2, base)], col.darkened(0.2))
	draw_line(Vector2(x + h * 0.6, base - h), Vector2(x + h * 0.6 + w, base - h), col.lightened(0.25), 1.0)
	for k in 3:
		var sx := x + h * 0.6 + w * (k + 1) / 4.0
		draw_line(Vector2(sx, base - h), Vector2(sx - h * 0.6, base), col.darkened(0.1), 1.0)
	_poly([Vector2(x + h * 0.45, base), Vector2(x + h * 0.6, base - h * 0.6), Vector2(x + h * 0.75, base)], Color("#2a1e14"))


func _bg_legioncamp() -> void:
	_sky(["#3a5a9a", "#5070a6", "#6a86b0", "#8a9cb4", "#aab0b0", "#c8bca0", "#dcc08c", "#e8c47c"])
	_clouds(Color("#f4e4cc"), Color("#cdb8a8"))
	# far hills and the aqueduct striding across them
	var hill := _snowy(Color("#7a8a78"), 0.6)
	_poly([Vector2(-8, 100), Vector2(-8, 74), Vector2(40, 66), Vector2(110, 70), Vector2(170, 62), Vector2(230, 68), Vector2(264, 64), Vector2(264, 100)], hill)
	draw_rect(Rect2(-8, 62, W + 16, 4), Color("#b8a888"))
	draw_rect(Rect2(-8, 66, W + 16, 22), Color("#a89878"))
	for k in 19:
		var ax := -8.0 + k * 15.0
		draw_circle(Vector2(ax + 9, 73), 6.0, hill)
		draw_rect(Rect2(ax + 3, 73, 12, 15), hill)
	draw_rect(Rect2(-8, 66, W + 16, 1), Color("#948468"))
	_ledge_snow(-8, 62, W + 16)
	_poly([Vector2(-8, 100), Vector2(-8, 86), Vector2(60, 82), Vector2(140, 86), Vector2(210, 80), Vector2(264, 84), Vector2(264, 100)], _snowy(Color("#6a7a5e")))
	# the palisade
	for x in range(-8, W + 8, 4):
		var h := 10.0 + float((x * 7) % 3)
		draw_rect(Rect2(x, 96 - h, 3, h), Color("#6a5034"))
		_poly([Vector2(x, 96 - h), Vector2(x + 1.5, 93 - h), Vector2(x + 3, 96 - h)], Color("#6a5034"))
	draw_rect(Rect2(-8, 89, W + 16, 1), Color("#4a3824"))
	# rows of tents
	for i in 9:
		_tent(-6.0 + i * 30.0, 97.0, 14.0, 9.0, _snowy(Color("#a88a5e"), 0.6))
	for i in 6:
		if i == 2 or i == 3:
			continue
		_tent(-2.0 + i * 46.0, 101.0, 22.0, 14.0, _snowy(Color("#b89868"), 0.55))
	# the eagle standards
	for ex in [92.0, 164.0]:
		draw_rect(Rect2(ex, 34, 2, 66), Color("#5a3a24"))
		_poly([Vector2(ex - 6, 32), Vector2(ex + 1, 26), Vector2(ex + 8, 32), Vector2(ex + 1, 30)], Color("#e0b040"))
		draw_circle(Vector2(ex + 1, 26), 2.0, Color("#e0b040"))
		draw_rect(Rect2(ex - 1, 34, 4, 1), Color("#c09030"))
		draw_circle(Vector2(ex + 1, 40), 3.0, Color("#c09030"))
		draw_circle(Vector2(ex + 1, 40), 2.0, Color("#4a6a3a"))
		for k in 3:
			draw_circle(Vector2(ex + 1, 48 + k * 6), 2.0, Color("#d8b050"))
	# the vexillum between them
	draw_rect(Rect2(127, 28, 2, 72), Color("#5a3a24"))
	draw_rect(Rect2(117, 30, 22, 1), Color("#5a3a24"))
	for j in 20:
		var wv := sin(t * 2.5 - j * 0.3) * float(j) * 0.08
		draw_rect(Rect2(118 + j, 31 + wv, 1, 16), Color("#a82020"))
		if j % 3 == 0:
			draw_rect(Rect2(118 + j, 47 + wv, 1, 2), Color("#e0b040"))
	draw_rect(Rect2(122, 36, 12, 1), Color("#e0b040"))
	draw_rect(Rect2(124, 40, 8, 4), Color("#e0b040"))
	draw_rect(Rect2(125, 41, 6, 2), Color("#a82020"))
	# campfires with smoke curling up
	for fx in [66.0, 190.0]:
		for k in 3:
			draw_line(Vector2(fx - 6 + k * 4, 104), Vector2(fx - 2 + k * 2, 100), Color("#4a3020"), 2.0)
		_fire(fx, 103.0, 9.0)
		for i in (0 if look == "snow" else 6):
			var f := fmod(t * 0.3 + i / 6.0, 1.0)
			draw_circle(Vector2(fx + sin(f * 5.0 + fx) * 3.0 + f * 12.0, 96.0 - f * 60.0), 1.5 + f * 6.0, Color(0.55, 0.5, 0.48, 0.3 * (1.0 - f)))
	# the packed earth of the via principalis
	_floor([["#a8906a", 6], ["#a08864", 8], ["#98805e", 10], ["#907858", 12], ["#887052", 14], ["#80684c", 30]])
	for i in 26:
		draw_rect(Rect2(float((i * 59) % W), 104.0 + float((i * 41) % 70), 3, 1), Color("#786040"))
	for i in 12:
		var gx := float((i * 83) % W)
		draw_line(Vector2(gx, 104.0 + (i % 4) * 2.0), Vector2(gx - 1, 101.0 + (i % 4) * 2.0), Color("#6a7a4a"), 1.0)
	_snowfield()
	if not _fair():
		_light_pool(66.0, 105.0, 24.0)
		_light_pool(190.0, 105.0, 24.0)
	if look == "night":
		_torch(112.0, 92.0)
		_torch(146.0, 92.0)
	# shields stacked and pila leaning by the tents
	for k in 3:
		draw_rect(Rect2(20 + k * 3, 98 + k, 10, 16), Color("#902020").darkened(k * 0.1))
		draw_rect(Rect2(24 + k * 3, 98 + k, 2, 16), Color("#d0a040"))
	for k in 3:
		draw_line(Vector2(232 + k * 3, 116), Vector2(238 + k * 2, 88), Color("#6a4a2a"), 1.0)
		draw_line(Vector2(238 + k * 2, 88), Vector2(239 + k * 2, 82), Color("#b0b0b0"), 1.0)
	if look == "day":
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.8, 0.5, 0.04))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.2, 0.1, 0.14))


# ---- narrow mountain pass: a rocky defile, a bronze shield wall, arrow volleys overhead

func _bg_mountainpass() -> void:
	_sky(["#4a7ab8", "#5a86be", "#6c94c4", "#80a2c8", "#94b0ca", "#a8bcc8", "#bcc6c4", "#ccccbc"])
	# far mountains seen through the gap
	_peak(128.0, 40.0, 50.0, 84.0, Color("#8a8aa0"), Color("#6a6a84"), Color("#e8e8f0"))
	_peak(90.0, 54.0, 30.0, 84.0, Color("#7c7c94"), Color("#5e5e78"), Color("#dcdce8"))
	_peak(170.0, 52.0, 32.0, 84.0, Color("#7c7c94"), Color("#5e5e78"), Color("#dcdce8"))
	_poly([Vector2(60, 100), Vector2(60, 80), Vector2(128, 76), Vector2(196, 80), Vector2(196, 100)], Color("#8a7a68"))
	# the shield wall at the far end of the pass: spears, helmets, then shields
	var bob := sin(t * 1.2) * 0.5
	for i in 16:
		var sx := 66.0 + i * 8.5
		var lean := float((i * 5) % 7) - 3.0
		draw_line(Vector2(sx + 1, 86), Vector2(sx + 1 + lean, 48), Color("#5a4028"), 1.0)
		draw_line(Vector2(sx + 1 + lean, 48), Vector2(sx + 1 + lean * 1.1, 44), Color("#c0b8a8"), 1.0)
	for i in 16:
		var sx := 66.0 + i * 8.5
		var hb := bob if i % 2 == 0 else -bob
		draw_rect(Rect2(sx - 2, 76 + hb, 6, 6), Color("#8a6a3a"))
		draw_rect(Rect2(sx - 3, 73 + hb, 8, 2), Color("#a02020"))
		draw_rect(Rect2(sx - 1, 79 + hb, 4, 1), Color("#2a1e14"))
	for i in 16:
		var sx := 70.0 + i * 8.5
		draw_circle(Vector2(sx, 90), 6.0, Color("#8a6428"))
		draw_circle(Vector2(sx, 90), 5.0, Color("#c8963a"))
		draw_circle(Vector2(sx - 1, 89), 2.0, Color("#e8c060"))
		if i % 3 == 1:
			_poly([Vector2(sx - 2, 93), Vector2(sx, 87), Vector2(sx + 2, 93)], Color("#7a2018"))
	draw_rect(Rect2(60, 95, 136, 5), Color("#7a6a58"))
	if look == "night":
		# torches held up along the shield wall
		for i in 4:
			var tx := 79.0 + i * 33.0
			draw_rect(Rect2(tx, 66, 1, 18), Color("#5a4028"))
			_glow(Vector2(tx, 63), 13.0)
			_fire(tx, 67.0, 8.0)
	# the cliffs closing in on both sides
	var cl := Color("#6a5848")
	var cs := Color("#4e4036")
	_poly([Vector2(-8, -8), Vector2(54, -8), Vector2(48, 20), Vector2(62, 44), Vector2(54, 66), Vector2(70, 100), Vector2(-8, 100)], cl)
	_poly([Vector2(54, -8), Vector2(48, 20), Vector2(62, 44), Vector2(54, 66), Vector2(70, 100), Vector2(56, 100), Vector2(42, 64), Vector2(50, 42), Vector2(38, 18), Vector2(42, -8)], cs)
	_poly([Vector2(264, -8), Vector2(204, -8), Vector2(212, 24), Vector2(198, 48), Vector2(206, 70), Vector2(188, 100), Vector2(264, 100)], cl)
	_poly([Vector2(204, -8), Vector2(212, 24), Vector2(198, 48), Vector2(206, 70), Vector2(188, 100), Vector2(200, 100), Vector2(216, 70), Vector2(210, 48), Vector2(222, 24), Vector2(216, -8)], Color("#7e6a58"))
	for k in 6:
		draw_line(Vector2(-8, 12 + k * 15), Vector2(36 + (k % 2) * 6, 8 + k * 15), cs, 1.0)
		draw_line(Vector2(226 - (k % 2) * 6, 10 + k * 15), Vector2(264, 14 + k * 15), cs, 1.0)
	if look == "snow":
		# patches of snow caught on the ledges
		for k in 6:
			var lx := float((k * 17) % 27)
			_ellipse(Vector2(lx, 11.0 + k * 15 - (lx + 8.0) * 0.09), 5.0 + k % 3 * 2.0, 1.2, _em(Color("#dfe7f4")))
			var qx := 232.0 + float((k * 11) % 24)
			_ellipse(Vector2(qx, 9.0 + k * 15 + (qx - 226.0) * 0.1), 4.0 + (k + 1) % 3 * 2.0, 1.2, _em(Color("#dfe7f4")))
	for shrub in [[20.0, 30.0], [236.0, 44.0]]:
		var bx: float = shrub[0]
		var by: float = shrub[1]
		_poly([Vector2(bx - 6, by), Vector2(bx, by - 8), Vector2(bx + 6, by)], _snowy(Color("#4a6a3a"), 0.6))
		draw_rect(Rect2(bx - 1, by, 2, 3), Color("#3a2a20"))
	# arrow volleys arcing over, one from each side in turn
	for v in 2:
		var cyc := fmod(t * 0.35 + v * 0.5, 1.0)
		if cyc >= 0.45:
			continue
		var f := cyc / 0.45
		var dir := 1.0 if v == 0 else -1.0
		var x0 := -20.0 if v == 0 else float(W) + 20.0
		for k in 6:
			var g := f - float(k) * 0.035
			if g <= 0.0 or g >= 1.0:
				continue
			var p := Vector2(x0 + dir * g * (W + 40.0), 34.0 + k * 3.0 - sin(g * PI) * 26.0)
			var vel := Vector2(dir * (W + 40.0), -cos(g * PI) * 26.0 * PI).normalized()
			var tail := p - vel * 7.0
			var nrm := Vector2(-vel.y, vel.x) * 2.0
			draw_line(tail, p, Color("#3a2a1a"), 1.0)
			draw_rect(Rect2(p.x, p.y, 1, 1), Color("#d0d0d0"))
			if look == "night":
				# fire arrows
				_glow(p, 4.0, 0.25)
				draw_rect(Rect2(p.x - 1, p.y - 1, 2, 2), _em(Color("#ffb040")))
			draw_line(tail, tail - vel * 2.0 + nrm, Color("#e8e0d0"), 1.0)
			draw_line(tail, tail - vel * 2.0 - nrm, Color("#e8e0d0"), 1.0)
	# the stony floor of the pass
	_floor([["#9a8670", 6], ["#927e68", 8], ["#8a7660", 10], ["#826e58", 12], ["#7a6650", 14], ["#725e48", 30]])
	_snowfield()
	for i in 16:
		var rx := float((i * 67) % W)
		var ry := 104.0 + float((i * 37) % 70)
		var rs := 2.0 + float(i % 3)
		_ellipse(Vector2(rx, ry), rs + 1.0, rs * 0.6, Color("#6a5a48"))
		_ellipse(Vector2(rx - 0.5, ry - 0.5), rs, rs * 0.5, _snowy(Color("#a8947c")))
	_poly([Vector2(-8, 100), Vector2(30, 100), Vector2(14, 120), Vector2(-8, 150)], Color("#5e4e3e"))
	_poly([Vector2(264, 100), Vector2(226, 100), Vector2(244, 124), Vector2(264, 140)], Color("#5e4e3e"))
	# a broken spear in the dust
	draw_line(Vector2(36, 140), Vector2(62, 132), Color("#5a4028"), 1.0)
	draw_line(Vector2(62, 132), Vector2(66, 131), Color("#c0b8a8"), 1.0)
	# dust blowing through
	for i in (10 if _fair() else 0):
		var dx := fmod(i * 47.0 + t * (10.0 + (i % 4) * 3.0), W + 20.0) - 10.0
		var dy := 100.0 + float((i * 29) % 70) + sin(t * 2.0 + i) * 2.0
		draw_rect(Rect2(dx, dy, 2, 1), Color(0.9, 0.85, 0.75, 0.4))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.25, 0.18, 0.1, 0.14))


# ---- marae: a carved meeting house on a black-sand shore, a volcano steaming over the bay

func _bg_marae() -> void:
	_sky(["#3c7cae", "#4c8ab8", "#5e98c0", "#72a6c8", "#88b4ce", "#a0c2d2", "#bad0d2", "#d4dccc"])
	_clouds(Color("#f6f8f4"), Color("#c4d4da"))
	# the snow-capped volcano across the bay, breathing steam
	_peak(186.0, 34.0, 74.0, 84.0, Color("#5c7488"), Color("#485e74"), Color("#eef4f6"))
	for i in 7:
		var f := fmod(t * 0.07 + i / 7.0, 1.0)
		draw_circle(Vector2(186 + f * 34.0 + sin(f * 7.0) * 2.0, 34 - f * 26.0), 2.5 + f * 8.0, Color(0.95, 0.95, 0.95, 0.5 * (1.0 - f)))
	_ocean(80.0, sin(t * 0.9) * 0.7)
	_light_path(82.0, 7)
	# a green headland and steam vents along its foot
	_poly([Vector2(264, 94), Vector2(264, 66), Vector2(246, 70), Vector2(228, 82), Vector2(210, 94)], Color("#3e6a4a"))
	_poly([Vector2(264, 94), Vector2(264, 76), Vector2(250, 78), Vector2(232, 94)], Color("#2e5440"))
	for i in 5:
		var f := fmod(t * 0.3 + i * 0.2, 1.0)
		draw_circle(Vector2(222 + (i % 2) * 18 + f * 5.0, 92 - f * 24.0), 1.5 + f * 4.0, Color(1, 1, 1, 0.4 * (1.0 - f)))
	# the grassed marae in front of the house
	_poly([Vector2(-8, 100), Vector2(-8, 90), Vector2(120, 92), Vector2(150, 100)], Color("#5a8a46"))
	# the meeting house: back wall, porch, carved bargeboards
	var ochre := Color("#8e2a1e")
	var deep := Color("#5c1812")
	var bone := Color("#ece0c4")
	_poly([Vector2(24, 96), Vector2(24, 66), Vector2(68, 38), Vector2(112, 66), Vector2(112, 96)], deep)
	for k in 9:
		# painted rafters on the porch ceiling and woven panels on the wall
		draw_rect(Rect2(30 + k * 9, 70, 4, 26), Color("#c8a468") if k % 2 == 0 else ochre)
		if k % 2 == 0:
			for j in 4:
				draw_rect(Rect2(30 + k * 9 + (j % 2) * 2, 73 + j * 6, 2, 2), Color("#2a1410"))
	draw_rect(Rect2(60, 74, 14, 22), bone)
	draw_rect(Rect2(62, 76, 10, 20), Color("#1e0e0a"))
	if not _fair():
		_window_pane(Rect2(62, 76, 10, 20), Color("#1e0e0a"), 1)
	draw_rect(Rect2(82, 74, 16, 12), bone)
	_window_pane(Rect2(84, 76, 12, 8), Color("#1e0e0a"), 1)
	_poly([Vector2(14, 70), Vector2(68, 32), Vector2(68, 40), Vector2(18, 75)], ochre)
	_poly([Vector2(122, 70), Vector2(68, 32), Vector2(68, 40), Vector2(118, 75)], ochre)
	for k in 8:
		# curling spirals down each bargeboard
		var f := (k + 0.7) / 8.5
		for side in [-1.0, 1.0]:
			var p := Vector2(68.0 + side * f * 51.0, 36.5 + f * 35.0)
			draw_arc(p, 2.0, 0.0, 4.6, 8, bone, 1.0)
	for px in [22.0, 108.0]:
		draw_rect(Rect2(px, 68, 7, 28), ochre)
		draw_rect(Rect2(px, 68, 1, 28), Color("#b84a34"))
		for j in 3:
			draw_arc(Vector2(px + 3.5, 73 + j * 8), 2.0, 0.0, 4.6, 8, bone, 1.0)
	# the carved face at the gable, with shell eyes
	_poly([Vector2(62, 36), Vector2(64, 27), Vector2(68, 23), Vector2(72, 27), Vector2(74, 36), Vector2(68, 42)], ochre)
	draw_rect(Rect2(64, 30, 3, 2), _em(Color("#a8f0dc")))
	draw_rect(Rect2(69, 30, 3, 2), _em(Color("#a8f0dc")))
	draw_rect(Rect2(65, 35, 6, 2), bone)
	# a pohutukawa in red bloom leaning over the beach
	_leafytree(236.0, 101.0, 58.0, Color("#4a3a30"), [Color("#2e5a3a"), Color("#3a6a42"), Color("#346040")])
	for i in 34:
		var ba := i * 2.4
		var br := sqrt(i / 34.0)
		draw_rect(Rect2(roundf(236 + cos(ba) * br * 21.0), roundf(59 + sin(ba) * br * 15.0), 2 + i % 2, 2), Color("#d83a30") if i % 3 else Color("#f06050"))
	# a carved canoe drawn up on the sand
	_poly([Vector2(204, 99), Vector2(206, 82), Vector2(210, 84), Vector2(209, 97)], deep)
	_poly([Vector2(146, 100), Vector2(138, 92), Vector2(141, 91), Vector2(150, 99)], deep)
	# black volcanic sand, the surf sliding up it and back
	_floor([["#4a4a50", 6], ["#424248", 8], ["#3a3a42", 10], ["#34343a", 12], ["#2e2e34", 14], ["#28282e", 30]])
	_poly([Vector2(142, 98), Vector2(146, 104), Vector2(202, 104), Vector2(208, 96), Vector2(198, 99), Vector2(152, 99)], ochre)
	draw_rect(Rect2(150, 100, 48, 1), bone)
	var surge := 0.5 + 0.5 * sin(t * 0.9)
	for x in range(-8, W + 8, 4):
		var sy := 108.0 + surge * 6.0 + sin(x * 0.07 + t * 0.5) * 2.0
		draw_rect(Rect2(x, sy, 4, 1), Color(0.95, 0.98, 1.0, 0.75))
		draw_rect(Rect2(x, 108, 4, maxf(sy - 108.0, 0.0)), Color(0.5, 0.7, 0.8, 0.22))
	for i in 34:
		draw_rect(Rect2(float((i * 59) % W), 118.0 + float((i * 31) % 58), 1 + i % 2, 1), Color("#6a6a74") if i % 3 == 0 else Color("#1e1e24"))
	_falling(6, [Color("#d83a34"), Color("#b82828")], 178.0)
	_campfire(128.0, 106.0, 12.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0.05, 0.16))


# ---- court garden: a Heian palace hall, a vermilion bridge over the pond, paper talismans

func _talisman(p: Vector2, sw: float, a: float) -> void:
	_poly([p, p + Vector2(5, 0), p + Vector2(5 + sw, 11), p + Vector2(sw, 11)], Color(0.97, 0.94, 0.84, a))
	draw_line(p + Vector2(2.5, 2), p + Vector2(2.5 + sw * 0.8, 9), Color(0.75, 0.12, 0.1, a), 1.0)
	draw_line(p + Vector2(1 + sw * 0.3, 4), p + Vector2(4 + sw * 0.3, 4), Color(0.75, 0.12, 0.1, a), 1.0)
	draw_line(p + Vector2(1 + sw * 0.6, 7), p + Vector2(4 + sw * 0.6, 7), Color(0.75, 0.12, 0.1, a), 1.0)


func _bg_courtgarden() -> void:
	_sky(["#7aa8b8", "#8ab4be", "#9cc0c4", "#aeccc8", "#c0d6cc", "#d2decc", "#e2e4cc", "#f0e8cc"])
	# misty hills behind the palace
	_poly([Vector2(-8, 90), Vector2(-8, 58), Vector2(40, 44), Vector2(90, 56), Vector2(140, 42), Vector2(200, 54), Vector2(264, 40), Vector2(264, 90)], Color("#a0bcb0"))
	_poly([Vector2(-8, 90), Vector2(-8, 70), Vector2(60, 62), Vector2(130, 70), Vector2(210, 60), Vector2(264, 66), Vector2(264, 90)], Color("#7ca08a"))
	# the palace: a long hall and its side pavilion under cypress-bark roofs
	for hall in [[84.0, 58.0, 48.0], [204.0, 66.0, 28.0]]:
		var hx: float = hall[0]
		var hy: float = hall[1]
		var hw: float = hall[2]
		draw_rect(Rect2(hx - hw, hy, hw * 2.0, 86 - hy), Color("#f0e8d4"))
		draw_rect(Rect2(hx - hw, hy, hw * 2.0, 3), Color("#6a4030"))
		var n := int(hw / 6.0)
		for k in n + 1:
			var cx := hx - hw + k * (hw * 2.0 - 2.0) / n
			if k < n and k % 2 == 1:
				# rolled bamboo blinds between the posts
				draw_rect(Rect2(cx + 2, hy + 3, hw * 2.0 / n - 2, 11), Color("#b8b068"))
				draw_rect(Rect2(cx + 2, hy + 13, hw * 2.0 / n - 2, 1), Color("#8a3a5a"))
			elif k < n and look != "day":
				# lamplight through the paper screens
				_window_pane(Rect2(cx + 3, hy + 6, hw * 2.0 / n - 4, 13), Color("#d8d0bc"), k)
			draw_rect(Rect2(cx, hy, 2, 86 - hy), Color("#b83a24"))
		draw_rect(Rect2(hx - hw - 4, 82, hw * 2.0 + 8, 2), Color("#8a5a3a"))
		draw_rect(Rect2(hx - hw - 4, 80, hw * 2.0 + 8, 1), Color("#c84a2c"))
		_poly([Vector2(hx - hw - 12, hy + 1), Vector2(hx - hw, hy - 7), Vector2(hx - hw * 0.6, hy - 18), Vector2(hx + hw * 0.6, hy - 18), Vector2(hx + hw, hy - 7), Vector2(hx + hw + 12, hy + 1)], Color("#5a4a42"))
		_poly([Vector2(hx - hw - 12, hy + 1), Vector2(hx - hw, hy - 3), Vector2(hx + hw, hy - 3), Vector2(hx + hw + 12, hy + 1)], Color("#453832"))
		draw_rect(Rect2(hx - hw * 0.6 - 2, hy - 20, hw * 1.2 + 4, 3), Color("#3a302c"))
	# the pond with the sky in it, lilies and a koi
	draw_rect(Rect2(-8, 84, W + 16, 26), Color("#6a9aa0"))
	draw_rect(Rect2(-8, 84, W + 16, 2), Color("#547c74"))
	for i in 16:
		var gx := fmod(i * 37.0 + t * 3.0, W + 24.0) - 12.0
		draw_rect(Rect2(roundf(gx), 88 + (i * 5) % 18, 6 + i % 4, 1), Color(0.9, 0.97, 0.92, 0.4))
	_light_path(87.0, 10)
	for i in 7:
		var lx := 12.0 + float((i * 67) % 232)
		var ly := 90.0 + float((i * 5) % 12)
		_ellipse(Vector2(lx, ly), 5.0, 1.5, Color("#4a8a50"))
		if i % 2 == 0:
			draw_circle(Vector2(lx + 1, ly - 2), 1.5, Color("#f4b8cc"))
	var kx := 60.0 + sin(t * 0.4) * 40.0
	_ellipse(Vector2(kx, 96), 5.0, 1.5, Color("#f06a30"))
	draw_rect(Rect2(kx - 1, 95, 3, 1), Color("#fff0e0"))
	# the vermilion bridge arching across
	var red := Color("#d8401f")
	var prev := Vector2.ZERO
	for k in 17:
		var f := k / 16.0
		var p := Vector2(108.0 + f * 112.0, 99.0 - sin(f * PI) * 15.0)
		if k > 0:
			_poly([prev, p, p + Vector2(0, 4), prev + Vector2(0, 4)], Color("#8a2414"))
			draw_line(prev + Vector2(0, -9), p + Vector2(0, -9), red, 2.0)
			draw_line(prev + Vector2(0, -5), p + Vector2(0, -5), red, 1.0)
		if k % 2 == 0:
			draw_rect(Rect2(p.x - 1, p.y - 11, 2, 12), red)
			if k % 4 == 0:
				draw_rect(Rect2(p.x - 1, p.y - 13, 2, 2), Color("#e8c050"))
		if k == 5 or k == 11:
			draw_rect(Rect2(p.x - 1, p.y + 4, 3, 108 - p.y - 4), Color("#a83018"))
		prev = p
	# wisteria trailing from a trellis on the left
	draw_rect(Rect2(6, 44, 2, 66), Color("#5a4234"))
	draw_rect(Rect2(40, 44, 2, 62), Color("#5a4234"))
	draw_rect(Rect2(-8, 43, 56, 2), Color("#6a5040"))
	for i in 14:
		var vx := -6.0 + i * 4.0
		var ln := 12 + (i * 7) % 14
		for j in range(0, ln, 2):
			var vs := sin(t * 1.3 + i * 0.6) * j * 0.08
			var r := 2.5 * (1.0 - float(j) / ln) + 0.5
			draw_circle(Vector2(vx + vs, 46 + j), r, Color("#a07ad0") if (i + j / 2) % 2 == 0 else Color("#c4a4e8"))
	for i in 10:
		draw_circle(Vector2(-6 + i * 6, 43), 3.0, Color("#5a8a4a"))
	# a straw rope hung with talismans, and loose ones riding the wind
	for k in 24:
		var f := k / 23.0
		draw_rect(Rect2(42.0 + f * 206.0, 30.0 + sin(f * PI) * 10.0, 9, 1), Color("#c8b070"))
	draw_rect(Rect2(250, 26, 3, 84), Color("#5a4234"))
	for k in 6:
		var f := (k + 0.7) / 6.5
		_talisman(Vector2(40.0 + f * 206.0, 31.0 + sin(f * PI) * 10.0), sin(t * 2.6 + k * 0.9) * 2.5, 1.0)
	# raked white gravel, a mossy bank at the water's edge
	_floor([["#6a8a50", 6], ["#d8d2c0", 8], ["#d0cab8", 10], ["#c8c2b0", 12], ["#c0baa8", 14], ["#b8b2a0", 30]])
	for r in 9:
		var y := 112.0 + r * 8.0
		for x in range(-8, W + 8, 4):
			draw_rect(Rect2(x, y + roundf(sin(x * 0.06) * 1.5), 4, 1), Color("#aaa492"))
	for st in [[26.0, 118.0, 10.0], [232.0, 122.0, 12.0]]:
		_ellipse(Vector2(st[0], st[1]), st[2] + 4.0, 4.0, Color("#6a8a50"))
		_dome(Vector2(st[0], st[1]), st[2], st[2] * 0.8, Color("#7a7c78"))
		_dome(Vector2(st[0] - 2, st[1]), st[2] * 0.6, st[2] * 0.6, Color("#90928c"))
	for i in 5:
		var tx := fmod(i * 59.0 + t * 15.0, W + 40.0) - 20.0
		var ty := 52.0 + i * 21.0 + sin(t * 1.5 + i * 2.0) * 7.0
		_talisman(Vector2(tx, ty), sin(t * 4.0 + i) * 3.0, 0.9)
	if look == "night":
		# stone lanterns at the water's edge
		for lx: float in [62.0, 206.0]:
			_light_pool(lx, 114.0, 24.0)
			_glow(Vector2(lx, 103), 12.0)
			draw_rect(Rect2(lx - 4, 111, 9, 3), Color("#8a8a90"))
			draw_rect(Rect2(lx - 1, 106, 3, 5), Color("#a0a0a6"))
			draw_rect(Rect2(lx - 3, 100, 7, 6), Color("#8a8a90"))
			draw_rect(Rect2(lx - 2, 101, 5, 4), _em(Color("#ffd080")))
			_poly([Vector2(lx - 7, 100), Vector2(lx + 0.5, 95), Vector2(lx + 8, 100)], Color("#a0a0a6"))
	_fireflies(88.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.2, 0.15, 0.13))


# ---- embassy ballroom: chandeliers, tall night windows, couples waltzing in silhouette

func _waltzers(x: float, base: float, turn: float, gown: Color) -> void:
	# seen turning: the pair swaps sides as they spin, the gown flaring out
	var s := cos(turn)
	var off := s * 3.5
	var dark := Color("#1e1826")
	var flare := 6.0 + absf(sin(turn)) * 2.0
	draw_rect(Rect2(x - off - 2, base - 20, 4, 11), dark)
	draw_rect(Rect2(x - off - 2, base - 10, 1.5, 10), dark)
	draw_rect(Rect2(x - off + 0.5, base - 10, 1.5, 10), dark)
	draw_circle(Vector2(x - off, base - 23), 2.2, Color("#3a2a30"))
	_poly([Vector2(x + off - 1.5, base - 13), Vector2(x + off + 1.5, base - 13), Vector2(x + off + flare - s * 1.5, base), Vector2(x + off - flare - s * 1.5, base)], gown)
	draw_rect(Rect2(x + off - 1.5, base - 18, 3, 6), gown)
	draw_circle(Vector2(x + off, base - 20.5), 2.0, Color("#4a3038"))
	# joined hands held out to the side
	var hand := Vector2(x + (7.0 if s > 0.0 else -7.0), base - 18)
	draw_line(Vector2(x - off, base - 17), hand, dark, 1.0)
	draw_line(Vector2(x + off, base - 17), hand, gown, 1.0)


func _bg_ballroom() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#e0d2b4"))
	draw_rect(Rect2(-8, 18, W + 16, 3), Color("#c09848"))
	for x in range(-8, W + 8, 6):
		draw_rect(Rect2(x, 22, 3, 2), Color("#c8b68e"))
	# tall windows onto the night city, velvet drapes
	for k in 5:
		var wx := 14.0 + k * 50.0
		draw_rect(Rect2(wx - 2, 38, 32, 54), Color("#b89040"))
		draw_circle(Vector2(wx + 14, 40), 16.0, Color("#b89040"))
		draw_circle(Vector2(wx + 14, 40), 14.0, Color("#1c2444"))
		draw_rect(Rect2(wx, 40, 28, 50), Color("#1c2444"))
		for b in 5:
			var bh := 10.0 + float((b * 7 + k * 5) % 14)
			draw_rect(Rect2(wx + b * 5.6, 90 - bh, 5, bh), Color("#121830"))
			if sin(t * 0.4 + b * 2.0 + k) > -0.4:
				draw_rect(Rect2(wx + b * 5.6 + 2, 90 - bh + 3, 1, 2), Color("#ffd880"))
		draw_rect(Rect2(wx + 13, 26, 2, 64), Color("#d8c08a"))
		draw_rect(Rect2(wx, 56, 28, 1), Color("#d8c08a"))
		_poly([Vector2(wx - 2, 32), Vector2(wx + 9, 32), Vector2(wx + 3, 66), Vector2(wx + 4, 92), Vector2(wx - 2, 92)], Color("#8a1c34"))
		_poly([Vector2(wx + 30, 32), Vector2(wx + 19, 32), Vector2(wx + 25, 66), Vector2(wx + 24, 92), Vector2(wx + 30, 92)], Color("#701428"))
		draw_rect(Rect2(wx - 2, 65, 6, 2), Color("#e0b850"))
		draw_rect(Rect2(wx + 24, 65, 6, 2), Color("#e0b850"))
	# marble pilasters with gilt capitals, a wall lamp on each
	for k in 6:
		var px := -2.0 + k * 50.0
		draw_rect(Rect2(px - 5, 26, 12, 74), Color("#f0e8d8"))
		draw_rect(Rect2(px + 4, 26, 3, 74), Color("#ccc0a8"))
		draw_rect(Rect2(px - 7, 24, 16, 4), Color("#d0a848"))
		draw_rect(Rect2(px - 7, 94, 16, 6), Color("#d8ccb4"))
		draw_circle(Vector2(px + 1, 54), 9.0 + sin(t * 13.0 + k) * 0.4, Color(1, 0.8, 0.4, 0.16))
		draw_rect(Rect2(px, 56, 2, 5), Color("#b08830"))
		draw_circle(Vector2(px + 1, 54), 2.0, Color("#fff0b8"))
	# the delegations' flags, invented ones, crossed by the windows
	var flags := [[Color("#2a5a9a"), Color("#f0ece0")], [Color("#2a7a4a"), Color("#e8c040")], [Color("#a02a3a"), Color("#f0ece0")], [Color("#5a3a8a"), Color("#e8c040")]]
	for k in 4:
		var fx := 48.0 + k * 50.0
		var fa: Color = flags[k][0]
		var fb: Color = flags[k][1]
		draw_line(Vector2(fx + 1, 70), Vector2(fx + 1, 99), Color("#8a6a30"), 1.0)
		draw_circle(Vector2(fx + 1, 69), 1.5, Color("#f0c850"))
		for j in 8:
			var hang := 16.0 - j * 0.8 + sin(t * 1.2 + j * 0.5 + k) * 0.6
			draw_rect(Rect2(fx + 2 + j, 71 + j * 0.8, 1, hang), fb if j == 3 or j == 4 else fa)
	# the polished parquet, the windows' gold shivering in it
	_floor([["#a8743e", 6], ["#a06c38", 8], ["#986432", 10], ["#905c2e", 12], ["#88562a", 14], ["#804e26", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#d8b060"))
	for k in 14:
		# boards fanning out from the vanishing point
		var bx := -200.0 + k * 50.0
		draw_line(Vector2(128 + (bx - 128) * 0.45, 101), Vector2(bx, 180), Color(0.3, 0.15, 0.05, 0.3), 1.0)
	for y in [106.0, 114.0, 124.0, 136.0, 150.0, 166.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color(0.3, 0.15, 0.05, 0.25))
	# the dancers drift along the room, each pair mirrored in the polish
	var gowns := [Color("#7a2a4a"), Color("#2a4a7a"), Color("#3a6a5a"), Color("#8a6a2a"), Color("#5a3a7a")]
	for i in 5:
		var dx := fmod(i * 58.0 + t * 7.0, W + 50.0) - 25.0
		var dy := 103.0 + (i % 2) * 4.0 + sin(t * 2.1 + i) * 0.8
		var gc: Color = gowns[i]
		_poly([Vector2(dx - 8, dy), Vector2(dx + 8, dy), Vector2(dx + 3, dy + 12), Vector2(dx - 3, dy + 12)], Color(gc.r, gc.g, gc.b, 0.22))
		_waltzers(dx, dy, t * 2.1 + i * 1.3, gc)
	# crystal chandeliers, swaying a little, light pooled beneath
	for k in 3:
		var sway := sin(t * 0.9 + k * 1.4) * 1.5
		var c := Vector2(43 + k * 85 + sway, 34)
		draw_line(Vector2(43 + k * 85, -8), c + Vector2(0, -6), Color("#a88838"), 1.0)
		draw_circle(c, 26.0, Color(1, 0.88, 0.55, 0.10))
		draw_circle(c, 15.0, Color(1, 0.9, 0.6, 0.12))
		_ellipse(c + Vector2(0, -5), 5.0, 1.5, Color("#d8b048"))
		_ellipse(c, 14.0, 2.0, Color("#d8b048"))
		for j in 7:
			var jx := c.x - 13.0 + j * 4.33
			draw_rect(Rect2(jx - 0.5, c.y - 4, 1, 4), Color("#fff8e8"))
			draw_circle(Vector2(jx, c.y - 5 + sin(t * 15.0 + j + k) * 0.3), 1.2, Color("#ffe890"))
			var dl := 3.0 + (3 - absi(j - 3)) * 1.6
			draw_line(Vector2(jx, c.y + 2), Vector2(jx, c.y + 2 + dl), Color(0.85, 0.95, 1.0, 0.7), 1.0)
			if sin(t * 3.0 + j * 2.3 + k) > 0.8:
				draw_rect(Rect2(jx - 1, c.y + 1 + dl, 2, 2), Color.WHITE)
		_ellipse(Vector2(43 + k * 85, 160), 34.0, 7.0, Color(1, 0.88, 0.55, 0.10))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.08, 0.02, 0.15))


# ---- prison yard: a cell block at night, chain-link and razor wire, searchlights sweeping

func _bg_prisonyard() -> void:
	_sky(["#0a0e1a", "#0e1422", "#141a2a", "#1a2232", "#202a3a", "#283242", "#303a4a", "#384252"])
	_stars(18, 40.0)
	# the cell block: barred windows, a few still lit
	draw_rect(Rect2(44, 34, 168, 66), Color("#3a3e48"))
	draw_rect(Rect2(40, 31, 176, 4), Color("#4c525e"))
	draw_rect(Rect2(44, 35, 168, 1), Color("#23262e"))
	for r in 3:
		for c in 11:
			var wx := 50.0 + c * 14.5
			var wy := 41.0 + r * 15.0
			if r == 2 and (c == 5 or c == 4 or c == 6):
				continue
			var lit := (c * 5 + r * 3) % 7 == 0
			draw_rect(Rect2(wx - 1, wy - 1, 10, 9), Color("#2a2e36"))
			draw_rect(Rect2(wx, wy, 8, 7), Color("#e0b860") if lit else Color("#10131a"))
			if (c * 5 + r * 3) % 14 == 0:
				# somebody at the window
				var sx := wx + 3.0 + sin(t * 0.5 + c) * 1.5
				draw_circle(Vector2(sx, wy + 3), 1.5, Color("#2a1e18"))
				draw_rect(Rect2(sx - 2, wy + 5, 4, 2), Color("#2a1e18"))
			for b in 3:
				draw_rect(Rect2(wx + 1 + b * 2.5, wy, 1, 7), Color("#565c68"))
	# the steel door and its caged lamp
	draw_rect(Rect2(114, 68, 28, 32), Color("#24272e"))
	draw_rect(Rect2(117, 71, 22, 29), Color("#4a5260"))
	draw_rect(Rect2(127, 71, 2, 29), Color("#2c313a"))
	for side in [119.0, 131.0]:
		draw_rect(Rect2(side, 76, 6, 4), Color("#151820"))
	var buzz := 0.4 if fmod(t * 1.7, 4.0) < 0.12 else 1.0
	draw_circle(Vector2(128, 65), 10.0, Color(1, 0.3, 0.2, 0.16 * buzz))
	draw_rect(Rect2(126, 63, 4, 4), Color(1, 0.35, 0.25, buzz))
	# guard towers, their lamps swinging over the yard
	for i in 2:
		var gx := 20.0 + i * 216.0
		draw_line(Vector2(gx - 8, 100), Vector2(gx - 5, 48), Color("#1c2028"), 2.0)
		draw_line(Vector2(gx + 8, 100), Vector2(gx + 5, 48), Color("#1c2028"), 2.0)
		for k in 3:
			draw_line(Vector2(gx - 8 + k, 96 - k * 16), Vector2(gx + 6 - k, 82 - k * 16), Color("#1c2028"), 1.0)
			draw_line(Vector2(gx + 8 - k, 96 - k * 16), Vector2(gx - 6 + k, 82 - k * 16), Color("#1c2028"), 1.0)
		draw_rect(Rect2(gx - 12, 42, 24, 7), Color("#2c313c"))
		draw_rect(Rect2(gx - 10, 31, 20, 11), Color("#c8b070"))
		draw_rect(Rect2(gx - 1, 31, 2, 11), Color("#2c313c"))
		_poly([Vector2(gx - 14, 31), Vector2(gx - 8, 24), Vector2(gx + 8, 24), Vector2(gx + 14, 31)], Color("#22262f"))
		# the guard, pacing behind the glass
		var pace := sin(t * 0.6 + i * 2.0) * 5.0
		draw_circle(Vector2(gx + pace, 35), 1.8, Color("#14161c"))
		draw_rect(Rect2(gx + pace - 2, 36, 4, 6), Color("#14161c"))
	_floor([["#5a5c5e", 6], ["#545658", 8], ["#4e5052", 10], ["#484a4c", 12], ["#424446", 14], ["#3c3e40", 30]])
	# yard markings: an old ball court worn into the asphalt
	for k in 33:
		var a0 := PI * k / 32.0
		var a1 := PI * (k + 1) / 32.0
		if k % 5 != 4:
			draw_line(Vector2(128 + cos(a0) * 70.0, 101 + sin(a0) * 34.0), Vector2(128 + cos(a1) * 70.0, 101 + sin(a1) * 34.0), Color(0.85, 0.8, 0.6, 0.35), 1.0)
	for cr in [[30.0, 118.0, 44.0, 126.0, 40.0, 138.0], [200.0, 170.0, 214.0, 158.0, 236.0, 160.0]]:
		draw_line(Vector2(cr[0], cr[1]), Vector2(cr[2], cr[3]), Color("#2c2e30"), 1.0)
		draw_line(Vector2(cr[2], cr[3]), Vector2(cr[4], cr[5]), Color("#2c2e30"), 1.0)
	# the chain-link fence with its coil of razor wire
	var link := Color(0.7, 0.75, 0.82, 0.35)
	# half-pixel offset: 45 degree lines on whole coordinates miss every pixel centre
	for x in range(-40, W + 8, 8):
		draw_line(Vector2(x + 0.5, 102), Vector2(x + 32.5, 70), link, 1.0)
		draw_line(Vector2(x + 32.5, 102), Vector2(x + 0.5, 70), link, 1.0)
	draw_rect(Rect2(-8, 69, W + 16, 1), Color("#9098a4"))
	for x in range(-4, W + 8, 44):
		draw_rect(Rect2(x, 66, 2, 37), Color("#7c8490"))
	for i in 34:
		draw_arc(Vector2(-6 + i * 8, 65), 4.0, 0.0, TAU, 10, Color("#aab2be"), 1.0)
		if sin(t * 2.0 + i * 1.9) > 0.92:
			draw_rect(Rect2(-6 + i * 8, 61, 1, 1), Color.WHITE)
	# a weight bench by the fence
	draw_rect(Rect2(176, 108, 22, 3), Color("#7a2a2a"))
	draw_rect(Rect2(178, 111, 2, 5), Color("#22252a"))
	draw_rect(Rect2(194, 111, 2, 5), Color("#22252a"))
	draw_rect(Rect2(180, 98, 1, 10), Color("#22252a"))
	draw_rect(Rect2(170, 98, 24, 1), Color("#b0b6c0"))
	draw_rect(Rect2(170, 94, 3, 9), Color("#16181c"))
	draw_rect(Rect2(191, 94, 3, 9), Color("#16181c"))
	# the beams, crossing and pooling on the ground
	for i in 2:
		var from := Vector2(20.0 + i * 216.0, 46.0)
		var to := Vector2(128.0 + sin(t * 0.55 + i * 2.4) * 92.0, 138.0 + cos(t * 0.4 + i) * 14.0)
		_poly([from + Vector2(-1, 0), from + Vector2(1, 0), to + Vector2(24, 0), to + Vector2(-24, 0)], Color(1, 0.97, 0.8, 0.10))
		_ellipse(to, 26.0, 8.0, Color(1, 0.97, 0.8, 0.16))
		_ellipse(to, 18.0, 5.5, Color(1, 0.97, 0.8, 0.14))
		draw_circle(from, 6.0, Color(1, 0.97, 0.8, 0.25))
		draw_circle(from, 2.5, Color("#fffce8"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.15))


# ---- nightclub: a succubus club, neon and velvet, a mirror ball over the stage

func _clubber(x: float, base: float, beat: float, i: int) -> void:
	var c := Color("#10040e")
	var by := base - beat * 3.0
	draw_circle(Vector2(x, by - 13), 3.0, c)
	draw_rect(Rect2(x - 4, by - 10, 8, base - by + 12), c)
	if i % 2 == 0:
		# horns on half the crowd
		draw_line(Vector2(x - 2, by - 15), Vector2(x - 4, by - 19), c, 1.0)
		draw_line(Vector2(x + 2, by - 15), Vector2(x + 4, by - 19), c, 1.0)
	if i % 3 != 1:
		var up := beat * 4.0
		draw_line(Vector2(x - 4, by - 9), Vector2(x - 7, by - 15 - up), c, 2.0)
		draw_line(Vector2(x + 4, by - 9), Vector2(x + 7, by - 15 - up), c, 2.0)


func _bg_nightclub() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#1a0618"))
	# quilted velvet walls
	for x in range(-20, W + 30, 14):
		draw_line(Vector2(x + 0.5, 18), Vector2(x + 41.5, 100), Color("#35103a"), 1.0)
		draw_line(Vector2(x + 41.5, 18), Vector2(x + 0.5, 100), Color("#35103a"), 1.0)
	var beat := absf(sin(t * 4.2))
	var pink := Color("#ff40a0")
	var cyan := Color("#40e0ff")
	var violet := Color("#b060ff")
	# the bar on the left: lit shelves of bottles
	draw_rect(Rect2(-8, 40, 60, 44), Color("#0e0410"))
	var bottles := [Color("#ff6080"), Color("#60f0c0"), Color("#ffc050"), Color("#a070ff"), Color("#60c0ff")]
	for r in 3:
		var sy := 53.0 + r * 12.0
		draw_rect(Rect2(-8, sy, 58, 1), cyan)
		draw_rect(Rect2(-8, sy - 9, 58, 9), Color(0.25, 0.85, 1.0, 0.08))
		for k in 10:
			var bc: Color = bottles[(k * 3 + r) % 5]
			var bh := 5.0 + float((k * 5 + r) % 3)
			draw_rect(Rect2(-5 + k * 5.5, sy - bh, 3, bh), bc.darkened(0.2))
			draw_rect(Rect2(-4 + k * 5.5, sy - bh - 2, 1, 2), bc)
	draw_rect(Rect2(-8, 84, 64, 16), Color("#3a0e2c"))
	draw_rect(Rect2(-8, 83, 66, 2), Color("#e0608c"))
	# a booth on the right under a winged-heart sign
	draw_rect(Rect2(206, 76, 58, 24), Color("#6a1238"))
	for k in 5:
		draw_rect(Rect2(206 + k * 12, 74, 11, 14), Color("#8a1a48"))
		draw_rect(Rect2(211 + k * 12, 80, 1, 1), Color("#ffb0c8"))
	var ha := 0.35 if fmod(t * 2.3, 7.0) < 0.2 else 0.8 + beat * 0.2
	var hc := Color(1.0, 0.3, 0.6, ha)
	var h := Vector2(232, 48)
	draw_circle(h, 22.0, Color(1, 0.3, 0.6, 0.10 * ha))
	draw_polyline(PackedVector2Array([h + Vector2(0, 10), h + Vector2(-9, 0), h + Vector2(-8, -6), h + Vector2(-4, -7), h + Vector2(0, -3), h + Vector2(4, -7), h + Vector2(8, -6), h + Vector2(9, 0), h + Vector2(0, 10)]), hc, 1.0)
	for side in [-1.0, 1.0]:
		draw_polyline(PackedVector2Array([h + Vector2(side * 9, -2), h + Vector2(side * 20, -11), h + Vector2(side * 18, 0), h + Vector2(side * 14, -2), h + Vector2(side * 9, 3)]), Color(0.7, 0.4, 1.0, ha), 1.0)
		draw_line(h + Vector2(side * 5, -8), h + Vector2(side * 8, -14), hc, 1.0)
	# the stage: curtain, arch of chasing bulbs, pole
	draw_rect(Rect2(72, 34, 112, 58), Color("#4a0c2c"))
	for k in 14:
		var cw := sin(t * 0.8 + k) * 0.6
		draw_rect(Rect2(72 + k * 8 + cw, 34, 4, 58), Color("#681440"))
	for k in 29:
		var a := PI + PI * k / 28.0
		var p := Vector2(128 + cos(a) * 60.0, 60 + sin(a) * 34.0)
		var on := (k + int(t * 6.0)) % 3 == 0
		draw_circle(p, 1.5, Color("#fff0b0") if on else Color("#8a4a50"))
	for k in 5:
		for px in [68.0, 188.0]:
			var on := (k + int(t * 6.0)) % 3 == 0
			draw_circle(Vector2(px, 66 + k * 6), 1.5, Color("#fff0b0") if on else Color("#8a4a50"))
	draw_rect(Rect2(127, 28, 2, 60), Color("#d8dcec"))
	draw_rect(Rect2(127, 28, 1, 60), Color.WHITE)
	# the dancer in silhouette, circling the pole on spread wings
	var da := t * 1.6
	var dp := Vector2(128 + cos(da) * 9.0, 72)
	var dc := Color("#1a0414")
	draw_circle(Vector2(128, 70), 26.0, Color(1, 0.45, 0.7, 0.16 + beat * 0.06))
	draw_circle(Vector2(128, 70), 18.0, Color(1, 0.6, 0.75, 0.30 + beat * 0.08))
	var wb := sin(t * 3.0) * 3.0
	for side in [-1.0, 1.0]:
		_poly([dp + Vector2(side * 1, -6), dp + Vector2(side * 14, -15 + wb), dp + Vector2(side * 12, -5 + wb * 0.5), dp + Vector2(side * 7, -4)], Color("#3a0a34"))
		draw_line(dp + Vector2(side * 1, -14), dp + Vector2(side * 4, -18), dc, 1.0)
		draw_line(dp + Vector2(side * 1, 3), dp + Vector2(side * 3 + cos(da) * 2.0, 16), dc, 2.0)
	draw_circle(dp + Vector2(0, -12), 3.0, dc)
	_poly([dp + Vector2(-3, -9), dp + Vector2(3, -9), dp + Vector2(1.5, -3), dp + Vector2(3, 4), dp + Vector2(-3, 4), dp + Vector2(-1.5, -3)], dc)
	draw_line(dp + Vector2(0, -8), Vector2(128, 54), dc, 1.0)
	var tail := dp + Vector2(-cos(da) * 10.0, 4 + sin(t * 4.0) * 2.0)
	draw_line(dp + Vector2(0, 3), tail, dc, 1.0)
	draw_rect(Rect2(tail.x - 1, tail.y - 1, 3, 2), dc)
	# the stage lip, pulsing on the beat
	draw_rect(Rect2(64, 88, 128, 12), Color("#22081e"))
	draw_rect(Rect2(64, 88, 128, 2), pink.lerp(Color.WHITE, beat * 0.5))
	draw_rect(Rect2(64, 97, 128, 1), Color(0.25, 0.88, 1.0, 0.4 + beat * 0.6))
	# light cones from the rig
	draw_rect(Rect2(-8, 20, W + 16, 3), Color("#0a020a"))
	var cones := [pink, cyan, violet, pink]
	for i in 4:
		var lx := 34.0 + i * 62.0
		var ex := lx + sin(t * 1.3 + i * 1.7) * 50.0
		var cc: Color = cones[i]
		_poly([Vector2(lx - 1, 25), Vector2(lx + 1, 25), Vector2(ex + 18, 150), Vector2(ex - 18, 150)], Color(cc.r, cc.g, cc.b, 0.08))
		draw_rect(Rect2(lx - 3, 22, 6, 4), Color("#2a2030"))
		draw_rect(Rect2(lx - 1, 25, 3, 2), cc)
	# the crowd in front of the stage
	for i in 15:
		var cx := 62.0 + i * 9.6
		_clubber(cx, 102.0 + (i % 2) * 2.0, absf(sin(t * 4.2 + (i % 4) * 0.5)), i)
	# the dance floor: glass tiles lighting in turn
	_floor([["#1c0a20", 6], ["#1a081e", 8], ["#18081c", 10], ["#16061a", 12], ["#140618", 14], ["#120616", 30]])
	var rows := [104.0, 112.0, 122.0, 135.0, 151.0, 170.0, 180.0]
	var step := int(t * 2.1)
	var tiles := [pink, violet, cyan]
	for r in 6:
		var y0: float = rows[r]
		var y1: float = rows[r + 1]
		var s0 := 0.5 + (y0 - 100.0) / 110.0
		var s1 := 0.5 + (y1 - 100.0) / 110.0
		for c in range(-7, 7):
			var tc: Color = tiles[posmod(c * 2 + r + step, 3)]
			var on := posmod(c * 5 + r * 3 + step * 7, 4) == 0
			_poly([Vector2(128 + c * 38 * s0 + 1, y0), Vector2(128 + (c + 1) * 38 * s0 - 1, y0), Vector2(128 + (c + 1) * 38 * s1 - 1, y1 - 1), Vector2(128 + c * 38 * s1 + 1, y1 - 1)],
				Color(tc.r, tc.g, tc.b, 0.30 if on else 0.08))
	# the mirror ball and the flecks it throws round the room
	var m := Vector2(128, 32)
	draw_line(Vector2(128, -8), m, Color("#6a6a7a"), 1.0)
	draw_circle(m, 14.0, Color(1, 1, 1, 0.07))
	draw_circle(m, 8.0, Color("#8088a0"))
	for r in 5:
		var ty := -6.0 + r * 3.0
		var half := sqrt(maxf(60.0 - ty * ty, 0.0))
		for k in 6:
			var f := fmod(k / 6.0 + t * 0.12 + r * 0.08, 1.0)
			var g := 0.5 + 0.5 * sin(k * 2.1 + r * 1.7 + t * 5.0)
			draw_rect(Rect2(m.x - cos(f * PI) * half - 1, m.y + ty - 1, 2, 2), Color(0.6 + g * 0.4, 0.65 + g * 0.35, 0.8 + g * 0.2))
	for i in 34:
		var fx := fmod(i * 47.0 + t * 16.0, W + 16.0) - 8.0
		var fy := 26.0 + float((i * 37) % 150)
		var fc: Color = tiles[i % 3]
		var tw := 0.35 + 0.35 * sin(t * 3.0 + i)
		_ellipse(Vector2(fx, fy), 2.5, 1.5, Color(fc.r, fc.g, fc.b, tw).lightened(0.4))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0, 0.18))


# ---- rooftops at night: chimneys, laundry lines and a full moon over a sleeping city

func _chimney(x: float, base: float, w: float, h: float, smoke: bool) -> void:
	draw_rect(Rect2(x, base - h, w, h), Color("#5a3438"))
	draw_rect(Rect2(x + w * 0.65, base - h, w * 0.35, h), Color("#40242c"))
	for r in int(h / 4.0):
		draw_rect(Rect2(x, base - h + r * 4, w, 1), Color("#46292f"))
		draw_rect(Rect2(x + 2 + (r % 2) * 4, base - h + r * 4, 1, 4), Color("#46292f"))
	draw_rect(Rect2(x - 2, base - h - 3, w + 4, 3), Color("#6c4448"))
	draw_rect(Rect2(x + w * 0.5 - 2, base - h - 8, 4, 5), Color("#8a5040"))
	if smoke:
		for i in 7:
			var f := fmod(t * 0.2 + i / 7.0, 1.0)
			draw_circle(Vector2(x + w * 0.5 + f * 20.0 + sin(f * 6.0 + x) * 3.0, base - h - 9 - f * 36.0), 2.0 + f * 6.0, Color(0.55, 0.58, 0.72, 0.35 * (1.0 - f)))


func _bg_rooftops() -> void:
	_sky(["#0a1030", "#0e163a", "#141e46", "#1a2652", "#22305e", "#2c3c6a", "#384876", "#445482"])
	_stars(44, 62.0)
	# the full moon, huge over the roofs
	var moon := Vector2(166, 46)
	draw_circle(moon, 40.0, Color(0.85, 0.9, 1.0, 0.06))
	draw_circle(moon, 31.0, Color(0.85, 0.9, 1.0, 0.09))
	draw_circle(moon, 23.0, Color("#f2eed8"))
	for cr in [[-8.0, -6.0, 5.0], [7.0, 4.0, 4.0], [-4.0, 10.0, 3.0], [10.0, -9.0, 2.5]]:
		draw_circle(moon + Vector2(cr[0], cr[1]), cr[2], Color("#d8d4c0"))
	for i in 3:
		var cx := fmod(i * 110.0 + t * 3.0, W + 100.0) - 50.0
		_ellipse(Vector2(cx, 32 + i * 13), 34.0, 2.5, Color(0.5, 0.55, 0.75, 0.35))
	# the far city: gables, a domed tower, lit garrets
	var far := Color("#1c2448")
	draw_rect(Rect2(-8, 84, W + 16, 16), far)
	for i in 15:
		var rx := -10.0 + i * 19.0
		var rh := 14.0 + float((i * 11) % 13)
		draw_rect(Rect2(rx, 100 - rh, 18, rh), far)
		_poly([Vector2(rx - 1, 100 - rh), Vector2(rx + 9, 100 - rh - 9), Vector2(rx + 19, 100 - rh)], far)
		if i % 2 == 0 and sin(t * 0.3 + i) > -0.6:
			draw_rect(Rect2(rx + 8, 100 - rh - 2, 2, 3), Color("#f0c060"))
	draw_rect(Rect2(236, 46, 12, 40), far)
	_dome(Vector2(242, 46), 8.0, 9.0, far)
	draw_rect(Rect2(241.5, 30, 1, 8), far)
	draw_circle(Vector2(242, 53), 3.5, Color("#f0dca0"))
	draw_line(Vector2(242, 53), Vector2(242, 50.5), far, 1.0)
	draw_line(Vector2(242, 53), Vector2(244, 53), far, 1.0)
	# the houses across the gap, slate roofs edged in moonlight
	for b in [[-8.0, 60.0, 70.0], [196.0, 260.0, 64.0], [64.0, 128.0, 88.0], [130.0, 194.0, 69.0]]:
		var x0: float = b[0]
		var x1: float = b[1]
		var top: float = b[2]
		_poly([Vector2(x0 - 4, 102), Vector2(x0 + 8, top), Vector2(x1 - 8, top), Vector2(x1 + 4, 102)], Color("#2c3258"))
		for k in int((100.0 - top) / 4.0):
			draw_rect(Rect2(x0 + 6 - k * 1.2, top + 4 + k * 4, x1 - x0 - 12 + k * 2.4, 1), Color("#232848"))
		draw_rect(Rect2(x0 + 7, top - 1, x1 - x0 - 14, 2), Color("#8a94c0"))
	# dormers with someone still up
	for dx in [22.0, 222.0]:
		draw_rect(Rect2(dx, 78, 14, 14), Color("#3a3e64"))
		draw_rect(Rect2(dx + 3, 81, 8, 9), Color("#ffd070"))
		draw_rect(Rect2(dx + 6.5, 81, 1, 9), Color("#3a3e64"))
		_poly([Vector2(dx - 3, 79), Vector2(dx + 7, 70), Vector2(dx + 17, 79)], Color("#20264a"))
		draw_circle(Vector2(dx + 7, 85), 12.0, Color(1, 0.8, 0.4, 0.08))
	_chimney(44.0, 74.0, 10.0, 22.0, true)
	_chimney(204.0, 68.0, 11.0, 20.0, true)
	_chimney(120.0, 94.0, 10.0, 42.0, false)
	# a cat on the ridge, black against the moon
	var cat := Color("#0a0c1c")
	_ellipse(Vector2(164, 64), 4.0, 4.5, cat)
	draw_circle(Vector2(167, 58), 2.8, cat)
	_poly([Vector2(164.5, 57), Vector2(165, 53), Vector2(167, 56)], cat)
	_poly([Vector2(167, 56), Vector2(169, 53), Vector2(169.5, 57)], cat)
	# the tail: a solid curve of snapped 2px blocks, kept inside the moon's disc so
	# it never thins out or sinks into the dark sky; the sway grows toward the tip
	var flick := sin(t * 1.8)
	var tb := Vector2(162, 66)
	var tc1 := Vector2(153, 67)
	var tc2 := Vector2(155 + flick * 1.5, 58)
	var tip := Vector2(157 + flick * 3.5, 52 + absf(flick))
	for k in 25:
		var q := tb.bezier_interpolate(tc1, tc2, tip, k / 24.0)
		draw_rect(Rect2(roundf(q.x) - 1, roundf(q.y) - 1, 2, 2), cat)
	if fmod(t, 4.0) > 0.15:
		draw_rect(Rect2(166, 58, 1, 1), Color("#d0f060"))
		draw_rect(Rect2(168, 58, 1, 1), Color("#d0f060"))
	# laundry strung between two chimneys
	var wash := [Color("#c8d0e8"), Color("#8a5a78"), Color("#aab4d4")]
	var la := Vector2(54, 56)
	var lb := Vector2(120, 53)
	var pv := la
	for k in range(1, 25):
		var f := k / 24.0
		var p := la.lerp(lb, f) + Vector2(0, sin(f * PI) * 5.0)
		draw_line(pv, p, Color("#8890b0"), 1.0)
		pv = p
	for k in 3:
		var f := (k + 0.7) / 3.4
		var p := la.lerp(lb, f) + Vector2(0, sin(f * PI) * 5.0)
		var sw := sin(t * 1.7 + k * 0.8) * 2.5
		var wc: Color = wash[k]
		if k % 3 == 1:
			# a shirt, pegged by the hem
			_poly([p + Vector2(-5, 0), p + Vector2(5, 0), p + Vector2(5 + sw, 10), p + Vector2(-5 + sw, 10)], wc)
			_poly([p + Vector2(-5 + sw * 0.7, 7), p + Vector2(-5 + sw, 10), p + Vector2(-9 + sw * 1.4, 15), p + Vector2(-10 + sw * 1.3, 12)], wc.darkened(0.15))
			_poly([p + Vector2(5 + sw * 0.7, 7), p + Vector2(5 + sw, 10), p + Vector2(9 + sw * 1.4, 15), p + Vector2(10 + sw * 1.3, 12)], wc.darkened(0.15))
		else:
			_poly([p + Vector2(-7, 0), p + Vector2(7, 0), p + Vector2(7 + sw, 14), p + Vector2(-7 + sw, 14)], wc)
			draw_line(p + Vector2(2, 1), p + Vector2(2 + sw, 13), wc.darkened(0.15), 1.0)
	# the flat roof underfoot: a brick parapet, then moonlit slate tiles
	draw_rect(Rect2(-8, 94, W + 16, 8), Color("#4a3440"))
	draw_rect(Rect2(-8, 93, W + 16, 2), Color("#8c88a4"))
	for x in range(-8, W + 8, 10):
		draw_rect(Rect2(x, 95, 1, 4), Color("#382630"))
		draw_rect(Rect2(x + 5, 99, 1, 3), Color("#382630"))
	_floor([["#3e4468", 6], ["#3a4062", 8], ["#363c5c", 10], ["#323856", 12], ["#2e3450", 14], ["#2a304a", 30]])
	var edges := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0]
	for r in 6:
		var y: float = edges[r]
		var rh: float = edges[r + 1] - y
		var tw := 10.0 + r * 3.0
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#565e88"))
		for k in int((W + 16) / tw) + 2:
			draw_rect(Rect2(-8 + k * tw - (r % 2) * tw * 0.5, y + 1, 1, rh - 1), Color("#262b44"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0.08, 0.18))


# ---- chapel yard: dawn fog over a half-dug grave, a lantern on the shovel, the bell tolling

func _bg_chapelyard() -> void:
	_sky(["#4a5670", "#5c647a", "#727284", "#8a808c", "#a48e90", "#bc9e92", "#d2b096", "#e4c4a0"])
	# the sun just coming up through the murk
	if look == "day":
		draw_circle(Vector2(208, 78), 34.0, Color(1, 0.85, 0.6, 0.12))
		draw_circle(Vector2(208, 78), 20.0, Color(1, 0.88, 0.65, 0.18))
		draw_circle(Vector2(208, 78), 10.0, Color("#fbe6bc"))
	_poly([Vector2(-8, 100), Vector2(-8, 82), Vector2(50, 76), Vector2(120, 82), Vector2(190, 78), Vector2(264, 84), Vector2(264, 100)], _snowy(Color("#8a8886"), 0.6))
	for i in 9:
		_pine(130.0 + i * 16.0, 92.0, 16.0 + float((i * 7) % 9), Color("#7a7c80"), _snowy(Color("#7a7c80")))
	# the chapel: nave, steep roof, bell tower
	var stone := Color("#6a6668")
	var shade := Color("#524e54")
	draw_rect(Rect2(52, 62, 58, 40), stone)
	_poly([Vector2(46, 64), Vector2(56, 42), Vector2(108, 42), Vector2(116, 64)], _snowy(Color("#3e3a46"), 0.85))
	for k in 5:
		draw_line(Vector2(55 - k * 1.8, 46 + k * 4), Vector2(109 + k * 1.4, 46 + k * 4), _snowy(Color("#34303c"), 0.7), 1.0)
	for k in 3:
		var wx := 62.0 + k * 16.0
		if not _fair():
			_glow(Vector2(wx + 3.5, 80), 15.0, 0.12)
		draw_rect(Rect2(wx - 1, 74, 9, 16), shade)
		draw_circle(Vector2(wx + 3.5, 74), 4.5, shade)
		var gl := 0.85 + 0.15 * sin(t * 7.0 + k)
		draw_circle(Vector2(wx + 3.5, 74), 3.5, _em(Color("#e8a848") * gl))
		draw_rect(Rect2(wx, 74, 7, 6), _em(Color("#c8584a") * gl))
		draw_rect(Rect2(wx, 80, 7, 9), _em(Color("#e8b858") * gl))
		draw_rect(Rect2(wx + 3, 71, 1, 18), shade)
	draw_rect(Rect2(24, 40, 28, 62), stone)
	draw_rect(Rect2(44, 40, 8, 62), shade)
	for i in 12:
		draw_rect(Rect2(26 + (i * 7) % 20, 62 + (i * 11) % 36, 4, 1), shade)
	draw_rect(Rect2(21, 38, 34, 3), Color("#7c787a"))
	_poly([Vector2(21, 38), Vector2(38, 19), Vector2(55, 38)], _snowy(Color("#3e3a46"), 0.85))
	draw_rect(Rect2(31, 44, 14, 14), Color("#26222c"))
	draw_circle(Vector2(38, 45), 7.0, Color("#26222c"))
	var toll := sin(t * 1.9) * 0.5
	var pivot := Vector2(38, 42)
	var bell := Transform2D(toll, pivot)
	_poly([bell * Vector2(-2, 1), bell * Vector2(2, 1), bell * Vector2(3, 8), bell * Vector2(5, 11), bell * Vector2(-5, 11), bell * Vector2(-3, 8)], Color("#c89a40"))
	draw_circle(bell * Vector2(-sin(t * 1.9 - 0.6) * 2.0, 12), 1.3, Color("#8a6424"))
	draw_rect(Rect2(31, 82, 14, 20), Color("#3a2a24"))
	draw_circle(Vector2(38, 82), 7.0, Color("#3a2a24"))
	draw_rect(Rect2(38, 76, 1, 26), Color("#241a18"))
	# a bare yew with a crow on it, a low stone wall
	_deadtree(236.0, 102.0, 58.0, Color("#3a3438"), 4.0)
	var hop := 1.0 if fmod(t, 3.2) < 0.2 else 0.0
	_ellipse(Vector2(219, 61 - hop), 3.5, 2.0, Color("#16141a"))
	draw_circle(Vector2(216, 59 - hop), 1.6, Color("#16141a"))
	draw_rect(Rect2(213, 59 - hop, 2, 1), Color("#8a7a50"))
	draw_rect(Rect2(116, 92, 148, 9), Color("#6e6a6a"))
	draw_rect(Rect2(116, 91, 148, 2), Color("#8c8884"))
	_ledge_snow(116.0, 91.0, 148.0)
	for x in range(118, W + 8, 11):
		draw_rect(Rect2(x, 93, 1, 4), Color("#54505a"))
		draw_rect(Rect2(x + 5, 97, 1, 4), Color("#54505a"))
	# wet grass
	_floor([["#6a7458", 6], ["#626c52", 8], ["#5a644c", 10], ["#525c46", 12], ["#4a5440", 14], ["#424c3a", 30]])
	_snowfield()
	if look == "night":
		for k in 3:
			_light_pool(65.5 + k * 16.0, 104.0, 16.0)
		_light_pool(210.0, 116.0, 34.0)
	for i in 34:
		var gx := float((i * 53) % W)
		var gy := 106.0 + float((i * 29) % 70)
		draw_line(Vector2(gx, gy), Vector2(gx + sin(t * 1.3 + i), gy - 3), Color("#7c8866"), 1.0)
	# old headstones, one waiting blank for its name
	for g in [[14.0, 112.0, 0], [88.0, 110.0, 1], [112.0, 113.0, 0], [226.0, 114.0, 1]]:
		var gx: float = g[0]
		var gy: float = g[1]
		draw_rect(Rect2(gx - 5, gy - 12, 10, 12), Color("#7e7c80"))
		if g[2] == 0:
			draw_circle(Vector2(gx, gy - 12), 5.0, Color("#7e7c80"))
		else:
			draw_rect(Rect2(gx - 1, gy - 20, 3, 9), Color("#7e7c80"))
			draw_rect(Rect2(gx - 4, gy - 17, 9, 3), Color("#7e7c80"))
		draw_rect(Rect2(gx + 3, gy - 12, 2, 12), Color("#605e66"))
		draw_rect(Rect2(gx - 3, gy - 9, 5, 1), Color("#605e66"))
		draw_rect(Rect2(gx - 3, gy - 6, 4, 1), Color("#605e66"))
		if g[2] == 0:
			_ledge_snow(gx - 3, gy - 16, 6)
		else:
			_ledge_snow(gx - 1, gy - 20, 3)
	draw_rect(Rect2(156, 98, 14, 13), Color("#a4a2a2"))
	draw_circle(Vector2(163, 98), 7.0, Color("#a4a2a2"))
	draw_rect(Rect2(168, 98, 2, 13), Color("#84828a"))
	_ledge_snow(159.0, 92.0, 8.0)
	# the open grave and its heap of earth
	_poly([Vector2(146, 112), Vector2(180, 112), Vector2(186, 127), Vector2(140, 127)], Color("#5a4030"))
	_poly([Vector2(148, 113), Vector2(178, 113), Vector2(183, 126), Vector2(143, 126)], Color("#140e0e"))
	_poly([Vector2(148, 113), Vector2(178, 113), Vector2(179, 117), Vector2(147, 117)], Color("#3e2a20"))
	_poly([Vector2(186, 124), Vector2(192, 114), Vector2(200, 109), Vector2(208, 113), Vector2(216, 124)], Color("#5a4030"))
	_poly([Vector2(190, 120), Vector2(194, 114), Vector2(200, 109), Vector2(203, 112), Vector2(198, 119)], _snowy(Color("#70523c")))
	for i in 8:
		draw_rect(Rect2(184 + (i * 11) % 34, 121 + (i * 3) % 5, 2, 1), Color("#3e2a20"))
	# the shovel stuck in the heap, a lantern swinging from its grip
	draw_line(Vector2(201, 113), Vector2(206, 84), Color("#8a6440"), 2.0)
	draw_line(Vector2(202, 83), Vector2(210, 85), Color("#8a6440"), 2.0)
	_lantern(210.0, 85.0, 4.0)
	# a wheelbarrow left by the wall
	_poly([Vector2(42, 106), Vector2(66, 106), Vector2(61, 115), Vector2(48, 115)], Color("#5a5048"))
	_poly([Vector2(46, 106), Vector2(54, 101), Vector2(62, 106)], Color("#5a4030"))
	draw_line(Vector2(62, 112), Vector2(76, 107), Color("#6a4a30"), 1.0)
	draw_line(Vector2(59, 115), Vector2(61, 120), Color("#6a4a30"), 1.0)
	draw_circle(Vector2(47, 117), 3.5, Color("#2a2426"))
	draw_circle(Vector2(47, 117), 1.5, Color("#6a6058"))
	# banks of fog sliding through
	for i in (0 if look == "snow" else 9):
		var fx := fmod(i * 43.0 + t * (3.0 + (i % 3) * 1.5), W + 140.0) - 70.0
		_ellipse(Vector2(fx, 84.0 + float((i * 17) % 48)), 52.0 + (i % 3) * 8.0, 5.0 + i % 3, Color(0.93, 0.88, 0.84, 0.13))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.12, 0.1, 0.14))


# ---- mamluk citadel: striped stone, tiered minarets and carved domes over a parade ground

## A 1px line plotted pixel by pixel: draw_line at width 1 can slip between the
## pixel centres and drop out in places.
func _pxline(a: Vector2, b: Vector2, col: Color) -> void:
	var n := maxi(int(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
	for k in n + 1:
		var p := a.lerp(b, float(k) / n).round()
		draw_rect(Rect2(p.x, p.y, 1, 1), col)


## A Cairene minaret: square base, octagon, round top, a balcony at each step.
func _minaret(x: float, base: float, h: float, lit: Color, shade: Color) -> void:
	var y := base
	for tier in [[0.42, 6.0], [0.30, 4.5], [0.16, 3.0]]:
		var th: float = h * tier[0]
		var hw: float = tier[1]
		draw_rect(Rect2(x - hw, y - th, hw * 2.0, th), lit)
		draw_rect(Rect2(x + hw * 0.3, y - th, hw * 0.7, th), shade)
		draw_rect(Rect2(x - 1, y - th * 0.7, 2, th * 0.35), shade.darkened(0.45))
		y -= th
		draw_rect(Rect2(x - hw - 2, y - 2, hw * 2.0 + 4, 2), lit.lightened(0.2))
		draw_rect(Rect2(x - hw - 1, y, hw * 2.0 + 2, 1), shade.darkened(0.2))
		y -= 2.0
	_ellipse(Vector2(x, y - 3), 2.8, 4.0, lit)
	draw_rect(Rect2(x - 0.5, y - 11, 1, 5), Color("#d8a840"))
	draw_rect(Rect2(x - 1.5, y - 11, 1, 2), Color("#d8a840"))
	draw_rect(Rect2(x + 0.5, y - 11, 1, 2), Color("#d8a840"))


func _bg_mamlukcitadel() -> void:
	_sky(["#4a86b4", "#5e94ba", "#74a2be", "#8eb0be", "#a8bcb8", "#c4c6ac", "#dccca0", "#ecd49a"])
	# kites wheeling high over the city
	for i in (4 if _fair() else 0):
		var a := t * (0.35 + i * 0.07) + i * 1.9
		var k := Vector2(70 + i * 38 + cos(a) * 22.0, 30 + i * 3 + sin(a) * 6.0)
		var wf := roundf(sin(t * 2.0 + i * 2.0))
		draw_line(k + Vector2(-4, -1 - wf), k, Color("#4a4038"), 1.0)
		draw_line(k, k + Vector2(4, -1 - wf), Color("#4a4038"), 1.0)
	# the hazy city below the walls
	var haze := Color("#c0ab88")
	for i in 20:
		var bh := 12.0 + float((i * 17) % 14)
		draw_rect(Rect2(-8 + i * 14, 92 - bh, 13, bh), haze.darkened(float(i % 3) * 0.04))
		if look != "day":
			_window_pane(Rect2(-4 + i * 14, 95 - bh, 2, 2), haze, i)
	for x in [56.0, 152.0, 200.0]:
		_minaret(x, 84.0, 30.0, Color("#c8b492"), Color("#b4a080"))
	# the mosque: a great ribbed dome on its drum between two minarets
	var lit := Color("#dcc08c")
	var shade := Color("#b08e60")
	_minaret(84.0, 92.0, 66.0, lit, shade)
	_minaret(172.0, 92.0, 66.0, lit, shade)
	draw_rect(Rect2(104, 56, 48, 36), lit)
	draw_rect(Rect2(140, 56, 12, 36), shade)
	draw_rect(Rect2(102, 55, 52, 2), lit.lightened(0.2))
	for k in 7:
		_window_pane(Rect2(107 + k * 6, 59, 2, 5), Color("#5a4630"), k)
	_poly([Vector2(106, 55), Vector2(105, 47), Vector2(109, 38), Vector2(117, 31), Vector2(128, 25), Vector2(139, 31), Vector2(147, 38), Vector2(151, 47), Vector2(150, 55)], Color("#d0b078"))
	_poly([Vector2(134, 28), Vector2(139, 31), Vector2(147, 38), Vector2(151, 47), Vector2(150, 55), Vector2(140, 55), Vector2(140, 42)], Color("#a88858"))
	for r in 3:
		# chevrons carved round the dome
		for k in 7:
			var cx := 128.0 + (k - 3) * (6.0 - r * 1.1)
			var cy := 50.0 - r * 7.0
			draw_rect(Rect2(cx - 2, cy + 1, 2, 1), Color("#8e7044"))
			draw_rect(Rect2(cx, cy, 2, 1), Color("#8e7044"))
	draw_rect(Rect2(127.5, 18, 1, 8), Color("#d8a840"))
	# the curtain wall, banded red and cream, with round towers
	for r in 6:
		draw_rect(Rect2(-8, 70 + r * 5, W + 16, 5), Color("#d8bc8c") if r % 2 == 0 else Color("#b06a4a"))
	for x in range(-8, W + 8, 8):
		draw_rect(Rect2(x, 65, 5, 5), Color("#d8bc8c"))
		draw_rect(Rect2(x + 1, 63, 3, 2), Color("#d8bc8c"))
	for tx in [26.0, 230.0]:
		for r in 10:
			draw_rect(Rect2(tx - 16, 50 + r * 5, 32, 5), Color("#e2c898") if r % 2 == 0 else Color("#ba7450"))
		draw_rect(Rect2(tx + 7, 50, 9, 50), Color(0.3, 0.15, 0.1, 0.25))
		draw_rect(Rect2(tx - 18, 47, 36, 3), Color("#ecd8ac"))
		for k in 5:
			draw_rect(Rect2(tx - 18 + k * 8, 42, 5, 5), Color("#e2c898"))
		for k in 2:
			_window_pane(Rect2(tx - 8 + k * 13, 62, 2, 8), Color("#3a2a20"), 1)
	# the gate: a tall recess, its honeycomb vault and bronze doors
	draw_rect(Rect2(106, 60, 44, 40), Color("#ecd8ac"))
	draw_rect(Rect2(110, 64, 36, 36), Color("#7a5238"))
	for r in 4:
		for k in 7 - r:
			_ellipse(Vector2(113 + r * 2.5 + k * 5, 66 + r * 3), 2.2, 2.2, Color("#d8bc8c").darkened(r * 0.12))
	draw_rect(Rect2(117, 79, 22, 21), Color("#6a5a30"))
	draw_rect(Rect2(127.5, 79, 1, 21), Color("#33281a"))
	for k in 2:
		draw_circle(Vector2(122.5 + k * 11, 89), 3.5, Color("#a88c44"))
		draw_circle(Vector2(122.5 + k * 11, 89), 1.8, Color("#6a5a30"))
	if look == "night":
		# lamps hung round the minaret balconies for the night prayer
		for mx: float in [84.0, 172.0]:
			for k in 3:
				_glow(Vector2(mx - 5 + k * 5, 60), 3.0, 0.25)
				draw_rect(Rect2(mx - 5 + k * 5, 60, 1, 1), _em(Color("#ffe090")))
	if look != "day":
		_torch(101.0, 80.0)
		_torch(155.0, 80.0)
	# the sultan's banners, a cup blazoned on each
	for k in 4:
		var bx: float = [50.0, 92.0, 162.0, 204.0][k]
		var bc: Color = [Color("#d8a428"), Color("#b02a24"), Color("#b02a24"), Color("#d8a428")][k]
		draw_rect(Rect2(bx, 48, 1, 52), Color("#5a3e28"))
		_poly([Vector2(bx - 1, 48), Vector2(bx + 0.5, 43), Vector2(bx + 2, 48)], Color("#e8e0c8"))
		for j in 13:
			var wv := sin(t * 3.2 - j * 0.5 + k) * j * 0.14
			draw_rect(Rect2(bx + 1 + j, 50 + wv, 1, 14.0 - absf(j - 6) * 0.2), bc)
			if j >= 4 and j <= 8:
				draw_rect(Rect2(bx + 1 + j, 54 + wv, 1, 3 if j == 4 or j == 8 else 4), Color("#fff0d0"))
			if j == 6:
				draw_rect(Rect2(bx + 1 + j, 58 + wv, 1, 2), Color("#fff0d0"))
	# the dusty parade ground
	_floor([["#dcc090", 6], ["#d4b686", 8], ["#ccac7c", 10], ["#c4a272", 12], ["#bc9868", 14], ["#b48e5e", 30]])
	if look == "night":
		_light_pool(101.0, 104.0, 26.0)
		_light_pool(155.0, 104.0, 26.0)
	draw_rect(Rect2(-8, 100, W + 16, 2), Color(0.3, 0.15, 0.1, 0.25))
	for i in 16:
		# hoofprints in pairs
		var hx := float((i * 71) % W)
		var hy := 108.0 + float((i * 43) % 64)
		draw_rect(Rect2(hx, hy, 2, 1), Color("#a08054"))
		draw_rect(Rect2(hx + 4, hy + 2, 2, 1), Color("#a08054"))
	# the cavalry's archery mark: a gilt gourd on a tall mast
	draw_rect(Rect2(246, 24, 2, 92), Color("#6a4a2e"))
	_ellipse(Vector2(247, 24), 4.0, 5.0, Color("#e8b838"))
	draw_rect(Rect2(245, 20, 1, 4), Color("#fff0b0"))
	draw_line(Vector2(250, 26), Vector2(257, 22), Color("#4a3020"), 1.0)
	# a rack of lances with round shields leaning on it
	for k in 6:
		_pxline(Vector2(8 + k * 5, 113), Vector2(11 + k * 5, 72), Color("#5e3c24"))
		draw_rect(Rect2(11 + k * 5, 67, 1, 5), Color("#f4f8fc"))
	draw_rect(Rect2(4, 96, 36, 2), Color("#5a3c26"))
	draw_rect(Rect2(5, 96, 2, 18), Color("#5a3c26"))
	draw_rect(Rect2(37, 96, 2, 18), Color("#5a3c26"))
	for k in 2:
		var s := Vector2(15 + k * 15, 109)
		draw_circle(s, 6.0, Color("#7a2a22") if k == 0 else Color("#2a5a6a"))
		draw_circle(s, 4.0, Color("#d8a840"))
		draw_circle(s, 3.0, Color("#7a2a22") if k == 0 else Color("#2a5a6a"))
		draw_circle(s, 1.0, Color("#f4dc90"))
	# dust blowing low over the ground
	for i in (7 if _fair() else 0):
		var dx := fmod(i * 59.0 + t * (12.0 + i % 3 * 5.0), W + 100.0) - 50.0
		_ellipse(Vector2(dx, 106.0 + float((i * 23) % 62)), 30.0, 3.0, Color(0.95, 0.85, 0.65, 0.13))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.35, 0.2, 0.08, 0.14))


# ---- blacksmith's forge: a roaring hearth, pumping bellows, a trip hammer beating iron

func _bg_forge() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#2e2428"))
	# sooty stone walls, lit warm near the hearth
	for r in 9:
		for k in 15:
			var sx := -14.0 + k * 19.0 + (r % 2) * 9.0
			var near := clampf(1.0 - absf(sx + 9.0 - 74.0) / 110.0, 0.0, 1.0)
			draw_rect(Rect2(sx, 19 + r * 9, 18, 8), Color("#3a2e32").lerp(Color("#7a4430"), near * 0.6 + float((k * 7 + r * 5) % 5) * 0.025))
	for bx in [-4.0, 122.0, 246.0]:
		draw_rect(Rect2(bx, 18, 10, 82), Color("#33221a"))
		draw_rect(Rect2(bx, 18, 2, 82), Color("#4e3424"))
	draw_rect(Rect2(-8, 18, W + 16, 6), Color("#3c281c"))
	draw_rect(Rect2(-8, 23, W + 16, 1), Color("#20140e"))
	# the hearth: hood, chimney breast, a bed of white-hot coals
	var puff := 0.5 + 0.5 * sin(t * 2.4)
	_poly([Vector2(42, 56), Vector2(56, 24), Vector2(92, 24), Vector2(106, 56)], Color("#4a3c3e"))
	_poly([Vector2(84, 24), Vector2(92, 24), Vector2(106, 56), Vector2(94, 56)], Color("#382c30"))
	draw_rect(Rect2(38, 55, 72, 4), Color("#6a5654"))
	draw_rect(Rect2(40, 59, 68, 41), Color("#54444a"))
	draw_rect(Rect2(47, 59, 54, 26), Color("#1a0c0a"))
	draw_circle(Vector2(74, 76), 40.0, Color(1, 0.45, 0.12, 0.08 + puff * 0.05))
	for k in 4:
		_fire(54.0 + k * 13.0, 84.0, 13.0 + puff * 7.0 - absf(k - 1.5) * 2.0)
	for k in 18:
		var g := 0.5 + 0.5 * sin(t * 4.0 + k * 1.7)
		draw_rect(Rect2(48 + k * 2.9, 82 + (k * 5) % 3, 3, 3), Color("#e8481c").lerp(Color("#ffe890"), g * (0.4 + puff * 0.5)))
	draw_rect(Rect2(42, 86, 64, 3), Color("#7a6460"))
	# a blade heating in the coals
	draw_line(Vector2(84, 83.5), Vector2(101, 80.5), Color("#ffd878"), 2.0)
	draw_line(Vector2(101, 80.5), Vector2(114, 78.5), Color("#5a5460"), 2.0)
	# bellows, breathing with the fire
	var sq := puff * 6.0
	_poly([Vector2(8, 70 + sq), Vector2(32, 78), Vector2(32, 82), Vector2(8, 92)], Color("#6a3c24"))
	draw_line(Vector2(6, 70 + sq), Vector2(33, 78), Color("#a06a3c"), 2.0)
	draw_line(Vector2(6, 92), Vector2(33, 82), Color("#a06a3c"), 2.0)
	for k in 3:
		draw_line(Vector2(12 + k * 6, 72 + k * 2 + sq * (1.0 - k * 0.3)), Vector2(12 + k * 6, 90 - k * 3), Color("#42241a"), 1.0)
	draw_rect(Rect2(32, 79, 9, 2), Color("#8a8088"))
	draw_line(Vector2(7, 70 + sq), Vector2(2, 58 + sq), Color("#7a5434"), 2.0)
	# tools and finished work along the wall
	draw_rect(Rect2(136, 38, 104, 2), Color("#5a3a26"))
	for k in 9:
		var tx := 141.0 + k * 11.5
		match k % 5:
			0:
				_pxline(Vector2(tx - 1, 40), Vector2(tx - 3, 56), Color("#8c8894"))
				_pxline(Vector2(tx + 1, 40), Vector2(tx + 3, 56), Color("#8c8894"))
				draw_rect(Rect2(tx - 1.5, 46, 3, 2), Color("#a09ca8"))
			1:
				draw_rect(Rect2(tx - 1, 40, 2, 15), Color("#8a6038"))
				draw_rect(Rect2(tx - 4, 52, 8, 5), Color("#8c8894"))
			2:
				draw_rect(Rect2(tx - 1, 46, 2, 19), Color("#c0c4d0"))
				draw_rect(Rect2(tx - 4, 45, 8, 1), Color("#d0a040"))
				draw_rect(Rect2(tx - 1, 40, 2, 5), Color("#6a3a28"))
			3:
				draw_arc(Vector2(tx, 46), 4.0, PI * 1.15, PI * 2.85, 10, Color("#9a96a2"), 2.0)
			4:
				draw_circle(Vector2(tx, 49), 6.0, Color("#7c7884"))
				draw_circle(Vector2(tx, 49), 4.0, Color("#94404a"))
				draw_circle(Vector2(tx, 49), 1.5, Color("#d8d8e0"))
	# the floor: packed earth and cinders, firelight spilling over it
	_floor([["#5a4238", 6], ["#523c34", 8], ["#4a3630", 10], ["#42302c", 12], ["#3a2a28", 14], ["#322424", 30]])
	_ellipse(Vector2(74, 112), 70.0, 12.0, Color(1, 0.5, 0.15, 0.10 + puff * 0.05))
	_ellipse(Vector2(74, 108), 44.0, 7.0, Color(1, 0.6, 0.2, 0.12 + puff * 0.06))
	for i in 36:
		draw_rect(Rect2(float((i * 59) % W), 103.0 + float((i * 37) % 72), 1 + i % 3, 1), Color("#241818") if i % 4 else Color("#8a5a3a"))
	# the trip hammer: raised by its cam, then let fall on the anvil
	var beat := fmod(t * 0.75, 1.0)
	var lift := smoothstep(0.1, 0.8, beat) if beat < 0.86 else maxf(0.0, 1.0 - (beat - 0.86) / 0.06)
	var pv := Vector2(226, 82)
	var dirn := Vector2(-1, 0).rotated(lift * 0.42 - 0.06)
	draw_rect(Rect2(221, 62, 4, 44), Color("#4a3022"))
	draw_rect(Rect2(229, 62, 4, 44), Color("#5e3e2a"))
	draw_rect(Rect2(218, 60, 18, 4), Color("#6a4830"))
	draw_set_transform(Vector2(248, 88), beat * TAU, Vector2.ONE)
	draw_circle(Vector2.ZERO, 9.0, Color("#54381f"))
	draw_circle(Vector2.ZERO, 6.0, Color("#6e4a2c"))
	draw_rect(Rect2(-12, -2, 24, 4), Color("#54381f"))
	draw_circle(Vector2.ZERO, 2.0, Color("#8c8894"))
	draw_set_transform(Vector2.ZERO)
	draw_line(pv - dirn * 14.0, pv + dirn * 52.0, Color("#7a5434"), 3.0)
	var head := pv + dirn * 50.0
	draw_rect(Rect2(roundf(head.x) - 5, roundf(head.y) - 5, 10, 13), Color("#6c6874"))
	draw_rect(Rect2(roundf(head.x) - 5, roundf(head.y) - 5, 2, 13), Color("#94909c"))
	draw_circle(pv, 2.5, Color("#a09ca8"))
	# the anvil on its stump, a glowing billet across it
	draw_rect(Rect2(167, 104, 20, 10), Color("#5a3c28"))
	draw_rect(Rect2(167, 104, 20, 2), Color("#7a5638"))
	_poly([Vector2(170, 104), Vector2(184, 104), Vector2(181, 99), Vector2(188, 93), Vector2(157, 93), Vector2(164, 97), Vector2(173, 99)], Color("#5a5662"))
	draw_rect(Rect2(160, 93, 28, 1), Color("#a8a4b0"))
	var hot := 1.0 if beat > 0.9 else 0.6 - beat * 0.2
	draw_circle(Vector2(177, 92), 8.0, Color(1, 0.6, 0.2, 0.22 * hot))
	draw_rect(Rect2(168, 91, 18, 2), Color("#f07828").lerp(Color("#fff4c0"), hot * 0.7))
	# sparks thrown by each blow
	var since := fmod(beat - 0.91 + 1.0, 1.0) / 0.75
	if since < 0.55:
		for k in 16:
			var a := -PI * (0.06 + 0.88 * k / 15.0)
			var sp := 46.0 + float((k * 29) % 34)
			var p := Vector2(177, 91) + Vector2(cos(a), sin(a)) * sp * since + Vector2(0, 150.0 * since * since)
			if p.y < 116.0:
				draw_rect(Rect2(roundf(p.x), roundf(p.y), 2 if since < 0.15 else 1, 1), Color(1, 0.95 - since * 0.9, 0.6 - since, 1.0 - since * 1.5))
	# the quenching barrel, steaming
	draw_rect(Rect2(116, 93, 18, 19), Color("#5e4028"))
	draw_rect(Rect2(128, 93, 6, 19), Color("#462e1e"))
	draw_rect(Rect2(115, 97, 20, 2), Color("#8c8894"))
	draw_rect(Rect2(115, 107, 20, 2), Color("#8c8894"))
	_ellipse(Vector2(125, 93), 9.0, 2.5, Color("#2c4450"))
	for i in 5:
		var f := fmod(t * 0.35 + i * 0.2, 1.0)
		draw_circle(Vector2(125 + sin(f * 6.0 + i) * 3.0, 91 - f * 30.0), 2.0 + f * 5.0, Color(0.85, 0.85, 0.9, 0.22 * (1.0 - f)))
	# embers drifting up from the coals
	for i in 14:
		var f := fmod(t * (0.22 + i % 3 * 0.05) + i * 0.137, 1.0)
		draw_rect(Rect2(roundf(50 + (i * 17) % 50 + sin(t * 2.0 + i) * 5.0), roundf(82 - f * 62.0), 1, 1), Color(1, 0.6, 0.2, 1.0 - f))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.08, 0.02, 0.02, 0.2))


# ---- manor kitchen: copper pans, a cauldron on the boil, a black and white tiled floor

func _bg_manorkitchen() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#d8c8a4"))
	draw_rect(Rect2(-8, 72, W + 16, 28), Color("#7c9a8e"))
	for x in range(-8, W + 8, 14):
		draw_rect(Rect2(x, 74, 1, 26), Color("#64847a"))
	draw_rect(Rect2(-8, 71, W + 16, 2), Color("#eee2c4"))
	for x in range(6, W, 48):
		draw_rect(Rect2(x, 18, 7, 8), Color("#5a3e2a"))
	draw_rect(Rect2(-8, 18, W + 16, 4), Color("#6a4a32"))
	# the great fireplace and its cauldron
	draw_rect(Rect2(82, 36, 92, 64), Color("#a89684"))
	for r in 7:
		for k in 8:
			draw_rect(Rect2(82 + k * 12 - (r % 2) * 5 if k > 0 else 82, 37 + r * 9, 11, 8), Color("#b8a692") if (r * 3 + k * 5) % 4 else Color("#9c8a78"))
	draw_rect(Rect2(174, 36, 8, 64), Color("#d8c8a4"))
	draw_rect(Rect2(174, 72, 8, 28), Color("#7c9a8e"))
	draw_rect(Rect2(77, 34, 102, 5), Color("#6a4630"))
	draw_rect(Rect2(77, 34, 102, 1), Color("#946a48"))
	draw_rect(Rect2(96, 56, 64, 44), Color("#20130f"))
	_dome(Vector2(128, 57), 32.0, 12.0, Color("#20130f"))
	draw_circle(Vector2(128, 86), 34.0, Color(1, 0.5, 0.15, 0.12 + sin(t * 11.0) * 0.015))
	for k in 5:
		_fire(108.0 + k * 10.0, 99.0, 12.0 - absf(k - 2) * 1.5)
	for k in 3:
		draw_rect(Rect2(102 + k * 16, 96, 20, 3), Color("#4a2c1c"))
	draw_line(Vector2(128, 50), Vector2(128, 64), Color("#5a5458"), 1.0)
	draw_arc(Vector2(128, 74), 12.0, PI, TAU, 12, Color("#5a5458"), 1.0)
	_ellipse(Vector2(128, 80), 15.0, 11.0, Color("#2e2c34"))
	_ellipse(Vector2(123, 80), 4.0, 6.0, Color("#4a4650"))
	draw_rect(Rect2(111, 72, 34, 3), Color("#46424c"))
	_ellipse(Vector2(128, 72), 15.0, 2.5, Color("#b86a2c"))
	for i in 6:
		# the stew bubbling over the rim
		var f := fmod(t * 1.6 + i * 0.37, 1.0)
		draw_circle(Vector2(117 + (i * 13) % 23, 71.5 - f * 2.0), 0.8 + f * 1.8, Color(0.95, 0.65, 0.3, 1.0 - f * 0.7))
	for i in 7:
		var f := fmod(t * 0.32 + i / 7.0, 1.0)
		draw_circle(Vector2(128 + sin(f * 7.0 + i) * 6.0, 69 - f * 44.0), 2.5 + f * 7.0, Color(1, 1, 1, 0.26 * (1.0 - f)))
	# crockery along the mantel
	for k in 5:
		var mx := 88.0 + k * 20.0
		draw_rect(Rect2(mx - 3, 28, 6, 6), Color("#f0ece0"))
		draw_rect(Rect2(mx - 3, 30, 6, 1), Color("#4a6aa0"))
		draw_rect(Rect2(mx - 2, 26, 4, 2), Color("#d8d0c0"))
	# copper pans swinging gently on their rail
	for side in [[4.0, 72.0], [186.0, 252.0]]:
		draw_rect(Rect2(side[0], 30, side[1] - side[0], 2), Color("#3e3a40"))
		for k in 5:
			var px: float = side[0] + 6.0 + k * 13.5
			var r := 6.0 - float(k % 3)
			var sw := sin(t * 1.1 + px) * 0.07
			draw_set_transform(Vector2(px, 32), sw, Vector2.ONE)
			draw_rect(Rect2(-1, -1, 2, 13), Color("#4a3a34"))
			draw_circle(Vector2(0, 11 + r), r, Color("#a85428"))
			draw_circle(Vector2(0, 11 + r), r - 1.5, Color("#d87c40"))
			draw_rect(Rect2(-r * 0.5, 10 + r * 0.6, 2, 2), Color("#ffd0a0"))
			draw_set_transform(Vector2.ZERO)
	# a dresser of blue plates on the left
	draw_rect(Rect2(4, 60, 66, 40), Color("#7a5236"))
	for r in 2:
		draw_rect(Rect2(6, 62 + r * 12, 62, 11), Color("#54361f"))
		for k in 6:
			var c := Vector2(12 + k * 10, 68 + r * 12)
			draw_circle(c, 4.5, Color("#f4f0e8"))
			draw_circle(c, 3.0, Color("#5a7cb4"))
			draw_circle(c, 2.0, Color("#f4f0e8"))
	draw_rect(Rect2(1, 85, 72, 3), Color("#9a6c48"))
	for k in 3:
		draw_rect(Rect2(7 + k * 21, 90, 19, 8), Color("#8c6040"))
		draw_rect(Rect2(15 + k * 21, 93, 3, 1), Color("#e0b850"))
	# a window over the sink, garden beyond
	draw_rect(Rect2(194, 54, 48, 28), Color("#f0e6cc"))
	draw_rect(Rect2(197, 57, 42, 22), Color("#a8d4e8"))
	_ellipse(Vector2(208, 79), 12.0, 7.0, Color("#6aa05a"))
	_ellipse(Vector2(229, 80), 13.0, 9.0, Color("#588c4c"))
	draw_rect(Rect2(197, 79, 42, 9), Color("#7c9a8e"))
	draw_rect(Rect2(217, 57, 2, 22), Color("#f0e6cc"))
	draw_rect(Rect2(194, 79, 48, 3), Color("#f0e6cc"))
	draw_rect(Rect2(186, 86, 66, 14), Color("#c8c4bc"))
	draw_rect(Rect2(184, 85, 70, 3), Color("#e8e4dc"))
	draw_rect(Rect2(206, 76, 2, 9), Color("#b08c40"))
	draw_rect(Rect2(206, 76, 8, 2), Color("#b08c40"))
	var drop := fmod(t * 0.8, 1.0)
	draw_rect(Rect2(212, 78 + drop * drop * 8.0, 1, 2), Color("#c8ecff"))
	# the servants' bells: every so often one is rung from upstairs
	draw_rect(Rect2(184, 21, 66, 3), Color("#5a3e2a"))
	for k in 5:
		var ring := fmod(t, 9.0) < 1.4 and int(t / 9.0) % 5 == k
		var jig := roundf(sin(t * 38.0) * 1.5) if ring else 0.0
		_poly([Vector2(190 + k * 13 + jig, 24), Vector2(193 + k * 13 + jig, 24), Vector2(195 + k * 13 + jig, 28), Vector2(188 + k * 13 + jig, 28)], Color("#e8c050"))
	# the checkered floor, squares widening toward the viewer
	_floor([["#e4dcc8", 6], ["#e0d8c4", 8], ["#dcd4c0", 10], ["#d8d0bc", 12], ["#d4ccb8", 14], ["#d0c8b4", 30]])
	var ys := [100.0, 105.0, 112.0, 121.0, 133.0, 148.0, 167.0, 180.0]
	for r in 7:
		var y0: float = ys[r]
		var y1: float = ys[r + 1]
		var w0 := 12.0 + (y0 - 100.0) * 0.22
		var w1 := 12.0 + (y1 - 100.0) * 0.22
		for c in range(-12, 12):
			if posmod(c + r, 2) == 0:
				_poly([Vector2(128 + c * w0, y0), Vector2(128 + (c + 1) * w0, y0), Vector2(128 + (c + 1) * w1, y1), Vector2(128 + c * w1, y1)], Color("#4a4a52"))
	_ellipse(Vector2(128, 106), 52.0, 6.0, Color(1, 0.6, 0.2, 0.14))
	# sacks and a basket of vegetables by the dresser
	_ellipse(Vector2(12, 106), 10.0, 9.0, Color("#c8b084"))
	draw_rect(Rect2(8, 95, 8, 3), Color("#a88c60"))
	_poly([Vector2(26, 104), Vector2(52, 104), Vector2(48, 113), Vector2(30, 113)], Color("#a87840"))
	for k in 5:
		draw_circle(Vector2(29 + k * 5, 103), 3.0, [Color("#d04a30"), Color("#6aa04a"), Color("#e08a30")][k % 3])
	# a mouse making a dash for it along the skirting
	var run := fmod(t, 7.0)
	if run < 2.4:
		var mx := 268.0 - run * 118.0
		_ellipse(Vector2(mx, 101), 3.0, 1.8, Color("#6a625e"))
		draw_rect(Rect2(mx - 3, 99, 1, 1), Color("#d89a94"))
		draw_line(Vector2(mx + 3, 101), Vector2(mx + 7, 100 + sin(t * 20.0)), Color("#d89a94"), 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.15, 0.1, 0.05, 0.14))


# ---- tengu peak: twisted pines on a crag above the clouds, leaves torn loose by the gusts

## Wind strength 0..1: long lulls, then a gust. The leaves' travel is its
## running total, so they speed up and slow down without ever jumping back.
func _gust() -> float:
	return pow(0.5 + 0.5 * sin(t * 0.8), 3.0)


func _gust_run() -> float:
	# the integral of 0.15 + _gust(): x = 0.8t, ((1 + sin x) / 2)^3 integrated
	var x := t * 0.8
	var c := cos(x)
	return t * 0.15 + (x * 2.5 - 3.0 * c - 0.75 * sin(2.0 * x) - (c - c * c * c / 3.0)) / 8.0 / 0.8


func _twistedpine(x: float, base: float, h: float, dir: float, wind: float) -> void:
	var bark := Color("#3c2c30")
	var pts := [Vector2(0, 0), Vector2(-0.10, 0.2), Vector2(0.10, 0.42), Vector2(0.02, 0.62), Vector2(0.28, 0.82), Vector2(0.44, 0.96)]
	for i in 5:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var wa := 5.0 - i * 0.8
		var sa := wind * i * 0.5
		var pa := Vector2(x + a.x * h * dir + sa, base - a.y * h)
		var pb := Vector2(x + b.x * h * dir + sa + wind * 0.5, base - b.y * h)
		_poly([pa + Vector2(-wa, 0), pa + Vector2(wa, 0), pb + Vector2(wa - 0.8, 0), pb + Vector2(-wa + 0.8, 0)], bark)
		draw_line(pa + Vector2(-wa * 0.4, 0), pb + Vector2(-wa * 0.4, 0), Color("#5c4644"), 1.0)
	for pad in [[-0.30, 0.50, 0.26], [0.42, 0.58, 0.24], [-0.16, 0.76, 0.28], [0.62, 0.86, 0.30], [0.28, 1.02, 0.34]]:
		var c := Vector2(x + pad[0] * h * dir + wind * 3.0, base - pad[1] * h + sin(t * 3.0 + pad[0] * 9.0) * wind)
		var r: float = pad[2] * h
		draw_line(Vector2(x + 0.06 * h * dir, base - pad[1] * h * 0.94), c, bark, 2.0)
		_ellipse(c + Vector2(0, 2), r, r * 0.30, Color("#1e3c3a"))
		_ellipse(c, r * 0.92, r * 0.28, Color("#2c5648"))
		_ellipse(c + Vector2(-r * 0.2, -r * 0.1), r * 0.55, r * 0.14, _snowy(Color("#47785a"), 0.9))


func _bg_tengupeak() -> void:
	_sky(["#2c3a5c", "#384868", "#485874", "#5c6a80", "#76808c", "#989a96", "#bcb49c", "#dccaa0"])
	var g := _gust()
	var go := _gust_run()
	# torn cloud racing past, lit along its lower edge
	for i in (7 if _fair() or look == "night" else 0):
		var cx := fmod(i * 53.0 + go * (30.0 + i * 5.0), W + 140.0) - 70.0
		var cy := 24.0 + float((i * 11) % 34)
		_ellipse(Vector2(cx, cy + 1.5), 36.0, 3.0, Color(0.95, 0.85, 0.65, 0.22))
		_ellipse(Vector2(cx, cy), 38.0, 3.5, Color(0.30, 0.36, 0.48, 0.55))
	# needle peaks standing out of the cloud sea
	for p in [[40.0, 52.0, 18.0], [92.0, 40.0, 22.0], [150.0, 58.0, 16.0], [186.0, 46.0, 20.0]]:
		var px: float = p[0]
		var py: float = p[1]
		var pw: float = p[2]
		_poly([Vector2(px - pw, 100), Vector2(px - pw * 0.45, py + 14), Vector2(px - pw * 0.2, py + 2), Vector2(px, py), Vector2(px + pw * 0.3, py + 8), Vector2(px + pw * 0.5, py + 26), Vector2(px + pw, 100)], Color("#6c7a88"))
		_poly([Vector2(px, py), Vector2(px + pw * 0.3, py + 8), Vector2(px + pw * 0.5, py + 26), Vector2(px + pw, 100), Vector2(px + pw * 0.2, 100)], Color("#566476"))
		draw_rect(Rect2(px - pw * 0.2, py, pw * 0.4, 2), Color("#54705e"))
	# a thread of waterfall off the tallest
	draw_rect(Rect2(86, 60, 2, 34), Color("#c8d8e0"))
	draw_rect(Rect2(86, 60 + fmod(t * 30.0, 30.0), 2, 4), Color.WHITE)
	for r in 3:
		for i in 10:
			var cx := fmod(i * 31.0 + t * (2.0 + r * 2.0) + r * 15.0, W + 60.0) - 30.0
			_ellipse(Vector2(cx, 84 + r * 7), 22.0, 6.0, Color("#b8bcc0").lerp(Color("#e4dcc8"), r * 0.4))
	# now and then a tengu crosses the sky, robes and wings spread
	var fly := fmod(t, 13.0)
	if fly < 5.0:
		var q := Vector2(-30 + fly * 64.0, 54 - sin(fly / 5.0 * PI) * 14.0)
		var wb := sin(t * 5.0) * 5.0
		var ink := Color("#1c1a28")
		for side in [-1.0, 1.0]:
			_poly([q + Vector2(side, -2), q + Vector2(side * 9, -7 - wb), q + Vector2(side * 18, -3 - wb * 1.4), q + Vector2(side * 13, 1 - wb * 0.6), q + Vector2(side * 7, 2)], ink)
		_poly([q + Vector2(5, -2), q + Vector2(3, 3), q + Vector2(-9, 5), q + Vector2(-13, 1), q + Vector2(-3, -3)], ink)
		draw_circle(q + Vector2(7, -2), 2.5, Color("#b02c24"))
		draw_line(q + Vector2(9, -2), q + Vector2(14, -3), Color("#b02c24"), 1.0)
		draw_rect(Rect2(q.x + 5, q.y - 6, 3, 2), ink)
	# the summit crag with its sacred rock, bound in straw rope
	_poly([Vector2(-8, 104), Vector2(-8, 84), Vector2(14, 80), Vector2(34, 86), Vector2(62, 92), Vector2(100, 97), Vector2(160, 97), Vector2(196, 91), Vector2(222, 84), Vector2(264, 78), Vector2(264, 104)], _snowy(Color("#4e4a4c"), 0.7))
	_poly([Vector2(96, 100), Vector2(100, 76), Vector2(110, 62), Vector2(126, 57), Vector2(143, 64), Vector2(153, 80), Vector2(156, 100)], Color("#6a6668"))
	_poly([Vector2(126, 57), Vector2(143, 64), Vector2(153, 80), Vector2(156, 100), Vector2(138, 100), Vector2(134, 74)], Color("#504c54"))
	for k in 4:
		draw_rect(Rect2(106 + k * 9, 64 + (k * 13) % 10, 7, 2), Color("#62785a"))
	if look == "snow":
		_poly([Vector2(109, 64), Vector2(112, 60), Vector2(126, 55), Vector2(144, 63), Vector2(147, 69), Vector2(136, 64), Vector2(126, 61), Vector2(116, 66)], _em(Color("#eef3fb")))
	for k in 27:
		var f := k / 26.0
		var y := 79.0 + sin(f * PI) * 4.0
		draw_rect(Rect2(99 + f * 54.0, y, 3, 3), Color("#d8c48c") if k % 2 else Color("#b09a60"))
	for k in 4:
		var zx := 108.0 + k * 11.0
		var zs := g * 5.0 + sin(t * 4.0 + k) * (0.6 + g)
		_poly([Vector2(zx, 85), Vector2(zx + 3, 85), Vector2(zx + 3 + zs * 0.5, 89), Vector2(zx + zs * 0.5, 89)], Color("#f8f4e8"))
		_poly([Vector2(zx + 2 + zs * 0.5, 89), Vector2(zx + 5 + zs * 0.5, 89), Vector2(zx + 5 + zs, 94), Vector2(zx + 2 + zs, 94)], Color("#e4e0d4"))
	_twistedpine(34.0, 102.0, 62.0, 1.0, g)
	_twistedpine(226.0, 98.0, 66.0, -1.0, g)
	# a tengu mask hung on the trunk of the pine
	var m := Vector2(35, 81)
	_ellipse(m, 5.0, 6.0, Color("#c03024"))
	draw_rect(Rect2(m.x - 4, m.y - 3, 3, 1), Color("#f0e8d0"))
	draw_rect(Rect2(m.x + 1, m.y - 3, 3, 1), Color("#f0e8d0"))
	_poly([m + Vector2(-1, -1), m + Vector2(1, 2), m + Vector2(11, -2)], Color("#e04a34"))
	draw_rect(Rect2(m.x - 2, m.y + 4, 4, 1), Color("#f0e8d0"))
	draw_rect(Rect2(m.x - 1.5, m.y - 9, 3, 3), Color("#1c1a28"))
	# bare rock underfoot, moss in the cracks
	_floor([["#6a6462", 6], ["#625c5c", 8], ["#5a5456", 10], ["#524c50", 12], ["#4a444a", 14], ["#423c44", 30]])
	_snowfield()
	for i in 13:
		var rx := float((i * 79) % W)
		var ry := 106.0 + float((i * 41) % 66)
		draw_line(Vector2(rx, ry), Vector2(rx + 12, ry + 3), Color("#383440"), 1.0)
		draw_line(Vector2(rx + 12, ry + 3), Vector2(rx + 17, ry + 1), Color("#383440"), 1.0)
		if i % 2 == 0:
			_ellipse(Vector2(rx + 6, ry + 1), 5.0, 1.2, Color("#5c7450"))
	# the leaves: idling in the lulls, streaming sideways when it blows
	var lc := [Color("#d85a2c"), Color("#e89a38"), Color("#b83a28"), Color("#5c8a54")]
	for i in (0 if look == "snow" else 44):
		var lx := fmod(i * 47.0 + go * (110.0 + (i % 5) * 26.0), W + 30.0) - 15.0
		var ly := fmod(i * 31.0 + t * (7.0 + i % 4 * 2.0), 170.0) + sin(t * 2.4 + i * 1.3) * (4.0 + g * 5.0)
		draw_rect(Rect2(roundf(lx), roundf(ly), 3 if g > 0.4 or sin(t * 5.0 + i) > 0.0 else 1, 1 if g > 0.4 or sin(t * 5.0 + i) > 0.0 else 2), lc[i % 4])
	# the gust itself, long pale strokes ending in a curl
	if g > 0.3:
		for i in 6:
			var sx := fmod(i * 71.0 + go * 260.0, W + 160.0) - 110.0
			var sy := 34.0 + i * 23.0
			var wc := Color(1, 1, 1, (g - 0.3) * 0.45)
			draw_rect(Rect2(sx, sy, 44, 1), wc)
			draw_arc(Vector2(sx + 44, sy - 3.5), 4.0, -PI * 0.9, PI * 0.5, 9, wc, 1.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.05, 0.05, 0.1, 0.16))


# ---- elder tree heart: inside a hollow trunk, sap glowing in the grain, spores adrift

func _bg_eldertree() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#2a1a12"))
	var pulse := 0.5 + 0.5 * sin(t * 1.5)
	# light falling from the broken crown, far up the trunk
	_poly([Vector2(98, 18), Vector2(158, 18), Vector2(190, 100), Vector2(66, 100)], Color(0.75, 0.95, 0.55, 0.06))
	# the walls: ribs of living wood, closer and darker toward the edges
	for i in 15:
		var f := (i - 7) / 7.0
		var x := 128.0 + signf(f) * pow(absf(f), 0.8) * 134.0
		var w := 15.0 + absf(f) * 8.0
		var wood := Color("#7a5230").lerp(Color("#39241a"), pow(absf(f), 0.7))
		var lean := f * -10.0
		_poly([Vector2(x - w * 0.5 + lean, 18), Vector2(x + w * 0.5 + lean, 18), Vector2(x + w * 0.62, 102), Vector2(x - w * 0.62, 102)], wood)
		for k in 8:
			# grain, wandering down each rib
			var gy := 18.0 + k * 10.5
			var gx := x + lean * (1.0 - k / 8.0) + sin(k * 1.4 + i * 2.0) * w * 0.22
			draw_rect(Rect2(gx, gy, 1, 10), wood.darkened(0.28))
			draw_rect(Rect2(gx - w * 0.3, gy + 3, 1, 7), wood.lightened(0.10))
	# the heart: a knot of rings with the sap burning at its centre
	var h := Vector2(128, 56)
	draw_circle(h, 46.0 + pulse * 4.0, Color(1, 0.75, 0.2, 0.06))
	draw_circle(h, 34.0 + pulse * 3.0, Color(1, 0.75, 0.2, 0.09))
	for r in 6:
		var rr := 25.0 - r * 3.8
		_ellipse(h + Vector2(sin(r * 2.0), cos(r * 1.7)), rr, rr * 1.12, Color("#54341e") if r % 2 == 0 else Color("#8c6036"))
	_ellipse(h, 7.5, 9.5, Color("#f0a028"))
	_ellipse(h, 5.0 + pulse, 6.5 + pulse, Color("#ffd860"))
	_ellipse(h, 2.5 + pulse, 3.5 + pulse, Color("#fffce0"))
	# veins of sap leaving the heart, beads of light travelling along them
	var veins := [
		[Vector2(112, 48), Vector2(92, 52), Vector2(74, 38), Vector2(48, 42), Vector2(26, 24)],
		[Vector2(112, 64), Vector2(94, 74), Vector2(70, 72), Vector2(44, 88), Vector2(10, 92)],
		[Vector2(144, 48), Vector2(166, 50), Vector2(184, 34), Vector2(210, 40), Vector2(236, 22)],
		[Vector2(144, 64), Vector2(160, 76), Vector2(188, 70), Vector2(214, 86), Vector2(250, 88)],
		[Vector2(122, 78), Vector2(118, 88), Vector2(104, 102)],
		[Vector2(134, 78), Vector2(140, 90), Vector2(152, 102)]]
	for v in veins.size():
		var pts: Array = veins[v]
		var line := PackedVector2Array(pts)
		draw_polyline(line, Color(1, 0.65, 0.15, 0.16 + pulse * 0.08), 5.0)
		draw_polyline(line, Color("#f0a030"), 2.0)
		draw_polyline(line, Color("#ffe080"), 1.0)
		for b in 3:
			var f := fmod(t * 0.22 + b / 3.0 + v * 0.17, 1.0) * (pts.size() - 1)
			var s := mini(int(f), pts.size() - 2)
			var q: Vector2 = (pts[s] as Vector2).lerp(pts[s + 1], f - s)
			draw_circle(q, 4.0, Color(1, 0.85, 0.4, 0.22))
			draw_circle(q, 1.8, Color("#fffbd8"))
	# sap dripping from the knot
	for i in 3:
		var f := fmod(t * 0.3 + i * 0.37, 1.0)
		draw_rect(Rect2(121 + i * 6, 70 + f * f * 32.0, 2, 3), Color(1, 0.8, 0.3, 1.0 - f * 0.4))
	# roots hanging from above, and bracket fungus up the walls
	for i in 13:
		var rx := 4.0 + i * 20.5
		var ln := 12.0 + float((i * 19) % 22) * (0.5 + absf(rx - 128.0) / 160.0)
		var sw := sin(t * 0.8 + i) * 2.0
		draw_line(Vector2(rx, 17), Vector2(rx + 2, 17 + ln * 0.5), Color("#4a3020"), 2.0)
		draw_line(Vector2(rx + 2, 17 + ln * 0.5), Vector2(rx + sw, 17 + ln), Color("#5e4028"), 1.0)
	for fg in [[18.0, 56.0, 10.0], [30.0, 66.0, 8.0], [236.0, 54.0, 10.0], [222.0, 64.0, 8.0], [242.0, 70.0, 7.0]]:
		var fp := Vector2(fg[0], fg[1])
		var fr: float = fg[2]
		draw_circle(fp, fr + 4.0, Color(0.4, 1.0, 0.8, 0.06 + 0.04 * sin(t * 2.0 + fp.x)))
		_dome(fp, fr, fr * 0.5, Color("#58b09c"))
		_ellipse(fp, fr, 1.5, Color("#b0f4dc"))
	# the floor: heartwood rings worn smooth, roots and moss round the edge
	_floor([["#5e4028", 6], ["#583c26", 8], ["#523824", 10], ["#4c3422", 12], ["#463020", 14], ["#402c1e", 30]])
	for r in 6:
		var prev := Vector2.ZERO
		for k in 41:
			var a := TAU * k / 40.0
			var rr := 24.0 + r * 25.0 + sin(a * 3.0 + r) * 2.0
			var p := Vector2(128 + cos(a) * rr, 138 + sin(a) * rr * 0.27)
			if k > 0 and p.y > 101.0 and prev.y > 101.0 and p.y < 180.0:
				draw_line(prev, p, Color("#6e4c30") if r % 2 == 0 else Color("#38251a"), 1.0)
			prev = p
	for i in 24:
		var mx := -6.0 + i * 11.5
		_ellipse(Vector2(mx, 101 + (i * 3) % 4), 9.0, 2.5, Color("#4c6a34") if i % 2 else Color("#5e7e3e"))
	for s in [[22.0, 108.0, 14.0, 7.0], [38.0, 111.0, 9.0, 5.0], [230.0, 108.0, 16.0, 8.0], [214.0, 112.0, 8.0, 4.0]]:
		draw_circle(Vector2(s[0], s[1] - s[2]), s[3] * 1.7, Color(0.4, 0.9, 1.0, 0.08 + pulse * 0.04))
		_giantshroom(s[0], s[1], s[2], s[3], Color("#4a9ab8"), true)
	_ellipse(Vector2(128, 112), 56.0, 9.0, Color(1, 0.75, 0.25, 0.08 + pulse * 0.05))
	# spores rising on the warm air
	for i in 38:
		var f := fmod(i * 0.618 + t * (0.035 + i % 4 * 0.012), 1.0)
		var p := Vector2(float((i * 67) % W) + sin(t * 0.7 + i) * 9.0, 176.0 - f * 160.0)
		var a := sin(f * PI) * (0.6 + 0.4 * sin(t * 3.0 + i * 2.0))
		var c := Color(1, 0.9, 0.45) if i % 3 else Color(0.55, 1, 0.8)
		draw_circle(p, 3.0, Color(c.r, c.g, c.b, a * 0.14))
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1 + i % 2, 1 + i % 2), Color(c.r, c.g, c.b, a))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.05, 0.02, 0, 0.18))


# ---- inside a snow globe: a toy village under glass, a giant room beyond, snow that flies on a crit

const FLAKES := 280
var _flake_p := PackedVector2Array()
var _flake_v := PackedVector2Array()
var _flake_rest := PackedFloat32Array()  # the height each flake settles at
var _flake_wait := PackedFloat32Array()  # seconds left lying there (0 = in the air)
var _flake_kick := -100.0                # the crit that last shook the globe


## The globe's snow drifts down and settles, and a critical hit (crit_at) shakes
## the lot back into the air. Uses the global random calls, not the battle's rng.
func _update_flakes(delta: float) -> void:
	if _flake_p.is_empty():
		for i in FLAKES:
			var rest := randf_range(101.0, 178.0)
			var down := i % 2 == 0
			_flake_p.append(Vector2(randf_range(2, W - 2), rest if down else randf_range(16.0, rest)))
			_flake_v.append(Vector2.ZERO)
			_flake_rest.append(rest)
			_flake_wait.append(randf_range(1.0, 9.0) if down else 0.0)
	var kicked := crit_at > _flake_kick
	_flake_kick = maxf(_flake_kick, crit_at)
	var e := exp(-(t - crit_at) * 0.5)
	for i in FLAKES:
		var p := _flake_p[i]
		var v := _flake_v[i]
		if kicked:
			_flake_wait[i] = 0.0
			v = Vector2(randf_range(-150, 150), randf_range(-420, -120))
		elif _flake_wait[i] > 0.0:
			_flake_wait[i] -= delta
			if _flake_wait[i] <= 0.0:
				# melts into the drift; a fresh flake starts at the top
				p = Vector2(randf_range(2, W - 2), 14.0)
				v = Vector2.ZERO
				_flake_wait[i] = 0.0
			_flake_p[i] = p
			_flake_v[i] = v
			continue
		# the fall, plus a whirl round the middle of the globe while it is shaken
		var d := p - Vector2(128, 92)
		var want := Vector2(sin(t * 1.3 + i) * 7.0, 9.0 + (i % 4) * 4.0)
		# each flake circles at its own pace, some backward, so they spread, not clump
		var pace := (0.3 + fmod(i * 0.618, 1.0) * 1.3) * (-1.0 if i % 3 == 0 else 1.0)
		want += (Vector2(-d.y * 2.6, d.x * 1.2) * pace - d * 0.15 + Vector2(sin(t * 5.0 + i * 1.7), cos(t * 4.0 + i * 2.3)) * 40.0) * e
		v = v.lerp(want, 1.0 - exp(-delta * 2.6))
		p += v * delta
		if p.x < 1.0 or p.x > W - 1.0:
			p.x = clampf(p.x, 1.0, W - 1.0)
			v.x = -v.x * 0.4
		if p.y < 12.0:
			p.y = 12.0
			v.y = absf(v.y) * 0.3
		if p.y >= _flake_rest[i]:
			p.y = _flake_rest[i]
			if e < 0.25:
				_flake_wait[i] = randf_range(2.0, 8.0)
			v.y = -absf(v.y) * 0.4
		_flake_p[i] = p
		_flake_v[i] = v


func _bg_snowglobe() -> void:
	# the giant's living room, huge and soft beyond the glass
	draw_rect(Rect2(-8, -8, W + 16, 112), Color("#4a2c34"))
	for k in 9:
		draw_rect(Rect2(-8 + k * 32, -8, 15, 112), Color("#54333a"))
	draw_rect(Rect2(148, 8, 76, 84), Color("#7a5240"))
	draw_rect(Rect2(154, 14, 64, 72), Color("#1e2a50"))
	draw_circle(Vector2(202, 32), 8.0, Color("#e8e4d0"))
	draw_rect(Rect2(183, 14, 5, 72), Color("#7a5240"))
	draw_rect(Rect2(154, 48, 64, 5), Color("#7a5240"))
	_poly([Vector2(138, 4), Vector2(168, 4), Vector2(152, 60), Vector2(146, 100), Vector2(138, 100)], Color("#8a3a3c"))
	_poly([Vector2(236, 4), Vector2(206, 4), Vector2(222, 60), Vector2(228, 100), Vector2(236, 100)], Color("#7a3036"))
	# a Christmas tree as tall as a mountain, its lights out of focus
	for k in 4:
		_poly([Vector2(52 - 24 - k * 11, 44 + k * 20), Vector2(52, 4 + k * 17), Vector2(52 + 24 + k * 11, 44 + k * 20)], Color("#264a3a").lightened(k * 0.02))
	var bulbs := [Color("#ff6a50"), Color("#ffd060"), Color("#70c0ff"), Color("#80e080")]
	for k in 20:
		var by := 26.0 + float((k * 17) % 66)
		var bx := 52.0 + sin(k * 2.7) * (by - 14.0) * 0.55
		var bc: Color = bulbs[k % 4]
		var on := 0.35 + 0.65 * maxf(sin(t * 1.6 + k * 1.3), 0.0)
		draw_circle(Vector2(bx, by), 5.0, Color(bc.r, bc.g, bc.b, 0.12 * on))
		draw_circle(Vector2(bx, by), 2.5, Color(bc.r, bc.g, bc.b, 0.55 * on))
	# the household cat, rising to stare in, eyes following the fight
	var up := smoothstep(0.0, 0.5, sin(t * 0.28))
	if up > 0.0:
		var c := Vector2(128, 136 - up * 76.0)
		var fur := Color("#2c242c")
		_poly([c + Vector2(-38, -10), c + Vector2(-36, -42), c + Vector2(-12, -26)], fur)
		_poly([c + Vector2(38, -10), c + Vector2(36, -42), c + Vector2(12, -26)], fur)
		_poly([c + Vector2(-33, -18), c + Vector2(-32, -34), c + Vector2(-18, -25)], Color("#7a4a54"))
		_poly([c + Vector2(33, -18), c + Vector2(32, -34), c + Vector2(18, -25)], Color("#7a4a54"))
		_ellipse(c, 42.0, 31.0, fur)
		var look := 0.0
		if player != null and enemy != null:
			look = clampf(((player.position.x + enemy.position.x) * 0.5 - 128.0) / 60.0, -1.0, 1.0)
		var blink := 0.1 if fmod(t, 3.7) < 0.14 else 1.0
		for side in [-1.0, 1.0]:
			var eye := c + Vector2(side * 18, -6)
			_ellipse(eye, 10.0, 8.5 * blink, Color("#c8e050"))
			_ellipse(eye + Vector2(look * 5.0, 0), 2.6, 7.5 * blink, Color("#14100c"))
			draw_rect(Rect2(eye.x + look * 5.0 - 3, eye.y - 4, 2, 2 * blink), Color.WHITE)
			for k in 3:
				draw_line(c + Vector2(side * 12, 9 + k * 2), c + Vector2(side * 48, 5 + k * 6), Color(0.9, 0.85, 0.85, 0.4), 1.0)
		_poly([c + Vector2(-4, 5), c + Vector2(4, 5), c + Vector2(0, 9)], Color("#d88a90"))
	# the glass between: a cold tint, the bright curve of the dome, window glare
	draw_rect(Rect2(-8, -8, W + 16, 112), Color(0.55, 0.75, 0.95, 0.20))
	for r in 3:
		var prev := Vector2.ZERO
		for k in 33:
			var a := PI + PI * k / 32.0
			var p := Vector2(128 + cos(a) * (136.0 - r * 3), 104 + sin(a) * (90.0 - r * 3))
			if k > 0:
				draw_line(prev, p, Color(0.85, 0.95, 1.0, [0.5, 0.25, 0.12][r]), 2.0)
			prev = p
	_poly([Vector2(28, 62), Vector2(38, 44), Vector2(54, 32), Vector2(60, 36), Vector2(46, 48), Vector2(37, 66)], Color(1, 1, 1, 0.18))
	_poly([Vector2(26, 70), Vector2(34, 70), Vector2(33, 78), Vector2(26, 78)], Color(1, 1, 1, 0.14))
	# the toy village
	_poly([Vector2(-8, 102), Vector2(-8, 92), Vector2(40, 86), Vector2(96, 93), Vector2(150, 87), Vector2(210, 92), Vector2(264, 86), Vector2(264, 102)], Color("#c4d6ec"))
	for p in [[10.0, 24.0], [26.0, 18.0], [86.0, 22.0], [150.0, 20.0], [164.0, 26.0], [246.0, 24.0]]:
		_pine(p[0], 98.0, p[1], Color("#2e6250"), Color("#eef6ff"))
	# the church with its lit steeple
	draw_rect(Rect2(116, 78, 22, 22), Color("#d8c8b0"))
	_poly([Vector2(113, 79), Vector2(127, 68), Vector2(141, 79)], Color("#f4f8ff"))
	draw_rect(Rect2(122, 58, 10, 20), Color("#e4d6c0"))
	_poly([Vector2(120, 59), Vector2(127, 42), Vector2(134, 59)], Color("#f4f8ff"))
	draw_rect(Rect2(126.5, 37, 1, 6), Color("#e0b850"))
	draw_rect(Rect2(125.5, 39, 3, 1), Color("#e0b850"))
	draw_rect(Rect2(125, 62, 4, 6), Color("#ffd070"))
	draw_rect(Rect2(124, 89, 6, 11), Color("#6a3c2c"))
	_cottage(42.0, 24.0, 14.0, Color("#c87858"), 0)
	_cottage(184.0, 26.0, 15.0, Color("#8ca0c0"), 1)
	_cottage(216.0, 20.0, 12.0, Color("#d0a868"), 2)
	# deep snow
	_floor([["#eef4fc", 6], ["#e6eef8", 8], ["#dee8f4", 10], ["#d6e0f0", 12], ["#ced8ec", 14], ["#c6d2e8", 30]])
	for i in 9:
		_ellipse(Vector2(float((i * 61) % W), 106.0 + float((i * 29) % 66)), 22.0, 2.0, Color(0.7, 0.8, 0.94, 0.35))
	# a snowman, and a lamp post to see him by
	draw_circle(Vector2(96, 103), 6.0, Color("#b8c8e0"))
	draw_circle(Vector2(95, 102), 6.0, Color("#f8fbff"))
	draw_circle(Vector2(95, 93), 4.5, Color("#f8fbff"))
	draw_rect(Rect2(91, 97, 9, 2), Color("#d04038"))
	draw_rect(Rect2(99, 97, 2, 6), Color("#d04038"))
	draw_rect(Rect2(90, 88, 11, 1), Color("#2a2630"))
	draw_rect(Rect2(92, 83, 7, 5), Color("#2a2630"))
	draw_rect(Rect2(93, 92, 1, 1), Color("#2a2630"))
	draw_rect(Rect2(96, 92, 1, 1), Color("#2a2630"))
	draw_rect(Rect2(95, 94, 4, 1), Color("#f08030"))
	draw_rect(Rect2(163, 74, 2, 32), Color("#2a3440"))
	draw_rect(Rect2(160, 66, 8, 8), Color("#ffe090"))
	draw_rect(Rect2(159, 64, 10, 2), Color("#f4f8ff"))
	draw_circle(Vector2(164, 70), 15.0, Color(1, 0.85, 0.5, 0.14))
	_ellipse(Vector2(164, 107), 22.0, 4.0, Color(1, 0.88, 0.6, 0.30))
	# the snow, at rest and in the air
	for i in _flake_p.size():
		var p := _flake_p[i].round()
		var big := 2 if i % 3 == 0 else 1
		if _flake_wait[i] <= 0.0:
			if p.y > 92.0:
				# a blue edge, or white flakes vanish against the white ground
				draw_rect(Rect2(p.x, p.y + 1, big + 1, big), Color(0.50, 0.63, 0.85, 0.7))
			draw_rect(Rect2(p.x, p.y, big, big), Color(1, 1, 1, 0.95))
		else:
			draw_rect(Rect2(p.x, p.y, big + 1, 1), Color(1, 1, 1, 0.8))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.4, 0.6, 0.14))


# ---- mirror hall: gilt mirrors by candlelight, the fighters reflected on and on into the glass

## Each mirror: centre x, half width, top, bottom, arch height.
const MIRRORS := [[128.0, 72.0, 36.0, 97.0, 13.0], [27.0, 19.0, 44.0, 97.0, 9.0], [229.0, 19.0, 44.0, 97.0, 9.0]]
const MIRROR_VP := Vector2(128, 60)  # where the endless corridor in the big mirror vanishes
## The reflections, far to near: mirror index, scale, flip, the battle x that
## lands on the mirror x beside it, the line their feet stand on, brightness.
const REFLECTIONS := [[0, 0.22, 1.0, 128.0, 128.0, 72.0, 0.40], [0, 0.32, -1.0, 128.0, 128.0, 77.0, 0.54],
	[0, 0.45, 1.0, 128.0, 128.0, 84.0, 0.70], [0, 0.64, -1.0, 128.0, 128.0, 94.0, 0.88],
	[1, 0.64, -1.0, 80.0, 27.0, 95.0, 0.74], [2, 0.64, -1.0, 176.0, 229.0, 95.0, 0.74]]
const MIRROR_SCALE := 0.64  # the nearest reflections, shown pixel for pixel
const MIRROR_AREA := Rect2(-32, -60, 320, 250)  # the part of the battle they can show
var _mirror_root: Node2D = null
var _mirror_view: SubViewport = null
var _mirror_twins: Array = []  # [twin, "player" or "enemy"]
var _mirror_props: Array[StringName] = []


func _mirror_shape(m: Array, grow: float = 0.0) -> PackedVector2Array:
	var pts := PackedVector2Array([Vector2(m[0] - m[1] - grow, m[3] + grow)])
	for k in 13:
		var a := PI + PI * k / 12.0
		pts.append(Vector2(m[0] + cos(a) * (m[1] + grow), m[2] + sin(a) * (m[4] + grow)))
	pts.append(Vector2(m[0] + m[1] + grow, m[3] + grow))
	return pts


## The reflections are real: a stand-in for each fighter copies every variable of
## the original each frame, so it strikes the same poses. Drawing a figure is slow,
## so the pair is drawn once, into a small offscreen view, and every mirror shows
## that picture, clipped to its glass. It all sits above the backdrop and behind
## the fighters.
func _build_mirrors() -> void:
	_mirror_root = Node2D.new()
	add_child(_mirror_root)
	move_child(_mirror_root, 0)
	for p in player.get_property_list():
		if p["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_mirror_props.append(StringName(p["name"]))
	_mirror_view = SubViewport.new()
	_mirror_view.transparent_bg = true
	_mirror_view.size = Vector2i((MIRROR_AREA.size * MIRROR_SCALE).ceil())
	_mirror_root.add_child(_mirror_view)
	_mirror_view.canvas_transform = Transform2D(0.0, Vector2.ONE * MIRROR_SCALE, 0.0, -MIRROR_AREA.position * MIRROR_SCALE)
	for who in ["enemy", "player"]:
		var twin := Fighter.new()
		_mirror_view.add_child(twin)
		twin.set_process(false)
		_mirror_twins.append([twin, who])
	var panes: Array = []
	for m in MIRRORS:
		var pane := Node2D.new()
		pane.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
		pane.draw.connect(func() -> void: pane.draw_colored_polygon(_mirror_shape(m), Color.WHITE))
		_mirror_root.add_child(pane)
		panes.append(pane)
	for r in REFLECTIONS:
		var s: float = r[1]
		var flip: float = r[2]
		var pic := Sprite2D.new()
		pic.texture = _mirror_view.get_texture()
		pic.centered = false
		pic.scale = Vector2(s * flip, s) / MIRROR_SCALE
		pic.position = Vector2(r[4] + (MIRROR_AREA.position.x - r[3]) * s * flip, r[5] + (MIRROR_AREA.position.y - GROUND) * s).round()
		if s < MIRROR_SCALE:
			pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var lit: float = r[6]
		pic.modulate = Color(0.80 * lit, 0.92 * lit, lit)
		(panes[r[0]] as Node2D).add_child(pic)


func _update_mirrors() -> void:
	if stage != "mirrorhall":
		if _mirror_root != null and _mirror_root.visible:
			_mirror_root.visible = false
			_mirror_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return
	if _mirror_root == null:
		_build_mirrors()
	_mirror_root.visible = true
	_mirror_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	# the backdrop's dimming (drawn by _draw) has to reach the reflections too
	_mirror_root.modulate = Color(1.0 - dim, 1.0 - dim, 1.0 - dim * 0.9)
	for i in _mirror_twins.size():
		var pair: Array = _mirror_twins[i]
		var twin: Fighter = pair[0]
		var src: Fighter = player if pair[1] == "player" else enemy
		for k in _mirror_props:
			twin.set(k, src.get(k))
		twin.position = src.position
		twin.scale = src.scale
		twin.rotation = src.rotation
		twin.visible = src.visible
		twin.modulate = src.modulate
		twin.material = src.material
		# the costly part, so the two take turns: each pose is redrawn every other frame
		if (Engine.get_process_frames() + i) % 2 == 0:
			twin.queue_redraw()


func _candelabra(x: float, base: float, h: float) -> void:
	var gilt := Color("#b8923c")
	draw_rect(Rect2(x - 1, base - h, 2, h), gilt)
	_ellipse(Vector2(x, base), 6.0, 2.0, gilt.darkened(0.2))
	draw_arc(Vector2(x, base - h + 1), 7.0, 0.0, PI, 10, gilt, 1.0)
	for k in 3:
		var cx := x - 7.0 + k * 7.0
		var cy := base - h - (4.0 if k == 1 else 0.0)
		draw_rect(Rect2(cx - 1, cy - 5, 2, 6), Color("#f0ead8"))
		var fl := sin(t * 14.0 + cx) * 0.5
		draw_circle(Vector2(cx, cy - 7), 9.0 + fl, Color(0.75, 0.85, 1.0, 0.08))
		_ellipse(Vector2(cx, cy - 7 - fl * 0.5), 1.2, 2.2 + fl * 0.5, Color("#cfe4ff"))


func _bg_mirrorhall() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#1e1a34"))
	for x in range(-8, W + 8, 12):
		# a faded damask
		draw_rect(Rect2(x, 18, 5, 82), Color("#25203e"))
		for k in 6:
			draw_rect(Rect2(x + 8, 24 + k * 14 + (x / 12 % 2) * 7, 2, 3), Color("#342c54"))
	draw_rect(Rect2(-8, 18, W + 16, 3), Color("#6a5630"))
	var glass := Color("#54708c")
	for i in 3:
		var m: Array = MIRRORS[i]
		draw_colored_polygon(_mirror_shape(m, 5.0), Color("#5c4420"))
		draw_colored_polygon(_mirror_shape(m, 4.0), Color("#d0a848"))
		draw_colored_polygon(_mirror_shape(m, 1.5), Color("#8a6a2c"))
		draw_colored_polygon(_mirror_shape(m), glass.darkened(0.25) if i == 0 else Color("#3e5470"))
		for k in 9:
			# studs of gilding round the arch
			var a := PI + PI * k / 8.0
			draw_circle(Vector2(m[0] + cos(a) * (m[1] + 3.0), m[2] + sin(a) * (m[4] + 3.0)), 1.5, Color("#f4d880"))
		_poly([Vector2(m[0] - 6, m[2] - m[4] - 3), Vector2(m[0], m[2] - m[4] - 8), Vector2(m[0] + 6, m[2] - m[4] - 3)], Color("#e8c460"))
	# inside the big glass: the hall again, and again, dwindling to nothing
	var big: Array = MIRRORS[0]
	for k in 6:
		var s0 := pow(0.70, k)
		var s1 := pow(0.70, k + 1)
		var yb0 := MIRROR_VP.y + (97.0 - MIRROR_VP.y) * s0
		var yb1 := MIRROR_VP.y + (97.0 - MIRROR_VP.y) * s1
		var fade_k := 1.0 - k * 0.13
		# the reflected floor, a chequer narrowing with the corridor
		for c in 8:
			var f0 := (c - 4) / 4.0
			var f1 := (c - 3) / 4.0
			var tile := Color("#8c9cb4") if (c + k) % 2 == 0 else Color("#2c3850")
			_poly([Vector2(128 + f0 * 72.0 * s0, yb0), Vector2(128 + f1 * 72.0 * s0, yb0), Vector2(128 + f1 * 72.0 * s1, yb1), Vector2(128 + f0 * 72.0 * s1, yb1)], tile * fade_k)
		var inner := PackedVector2Array()
		for p in _mirror_shape(big, 0.0):
			inner.append(MIRROR_VP + (p - MIRROR_VP) * s1)
		draw_colored_polygon(inner, glass.darkened(0.25 + k * 0.11))
		inner.append(inner[0])
		draw_polyline(inner, Color("#d0a848").darkened(0.15 + k * 0.12), 2.0 if k < 2 else 1.0)
		for side in [-1.0, 1.0]:
			# candles in the glass, smaller each time
			var cp := MIRROR_VP + Vector2(side * 62.0, -6) * (s0 + s1) * 0.5
			draw_circle(cp, 5.0 * s0, Color(0.8, 0.9, 1.0, 0.12))
			draw_rect(Rect2(cp.x - 0.5, cp.y, 1, maxf(5.0 * s0, 1.0)), Color("#d8dcec") * fade_k)
			draw_rect(Rect2(cp.x - 0.5, cp.y - 2.0 * s0, 1, maxf(2.0 * s0, 1.0)), Color("#ffffff"))
	for i in [1, 2]:
		var m: Array = MIRRORS[i]
		for r in 2:
			for c in 4:
				var cw: float = m[1] * 0.5
				draw_rect(Rect2(m[0] - m[1] + c * cw, 87 + r * 5, cw, 5), Color("#6c7c94") if (c + r) % 2 == 0 else Color("#2a3650"))
	# glints sliding over the side mirrors' glass
	for i in [1, 2]:
		var m: Array = MIRRORS[i]
		var gx: float = m[0] - m[1] + fmod(t * 9.0 + i * 40.0, 110.0)
		if gx < m[0] + m[1] - 9.0:
			_poly([Vector2(gx, 86), Vector2(gx + 3, 86), Vector2(gx + 9, 46), Vector2(gx + 6, 46)], Color(1, 1, 1, 0.14))
	# the polished chequer floor
	_floor([["#b4bccc", 6], ["#acb4c6", 8], ["#a4acc0", 10], ["#9ca4ba", 12], ["#949cb4", 14], ["#8c94ae", 30]])
	var ys := [100.0, 104.0, 110.0, 118.0, 129.0, 143.0, 161.0, 180.0]
	for r in 7:
		var y0: float = ys[r]
		var y1: float = ys[r + 1]
		var w0 := 18.0 * (y0 - 60.0) / 40.0
		var w1 := 18.0 * (y1 - 60.0) / 40.0
		for c in range(-9, 9):
			if posmod(c + r, 2) == 0:
				_poly([Vector2(128 + c * w0, y0), Vector2(128 + (c + 1) * w0, y0), Vector2(128 + (c + 1) * w1, y1), Vector2(128 + c * w1, y1)], Color("#2a2a44"))
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#14122a"))
	# the mirrors' cold light lying on the floor
	for m in MIRRORS:
		_poly([Vector2(m[0] - m[1] * 0.9, 102), Vector2(m[0] + m[1] * 0.9, 102), Vector2(m[0] + (m[0] - 128.0) * 0.2 + m[1] * 1.1, 134), Vector2(m[0] + (m[0] - 128.0) * 0.2 - m[1] * 1.1, 134)], Color(0.7, 0.85, 1.0, 0.10))
	_candelabra(52.0, 106.0, 34.0)
	_candelabra(204.0, 106.0, 34.0)
	# motes of dust turning over in the light
	for i in 16:
		var p := Vector2(fmod(i * 53.0 + t * 2.5, float(W)), 30.0 + float((i * 37) % 130) + sin(t * 0.6 + i) * 5.0)
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(0.85, 0.93, 1.0, 0.25 + 0.25 * sin(t * 1.4 + i * 2.0)))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0.08, 0.18))


## Per-frame work for the stages that react to the battle (from _process).
func _update_stage(delta: float) -> void:
	if stage == "snowglobe":
		_update_flakes(delta)
	_update_mirrors()


# ---- magitek foundry: war armour on a conveyor, weld arcs, a reactor that surges on a crit

## An empty suit of war armour hanging by its shoulders, swaying about the hook.
func _wararmor(x: float, top: float, stage_done: int, sway: float, power: float) -> void:
	var hull := Color("#5a6880")
	var lit := Color("#8494ac")
	var dark := Color("#353e52")
	for side in [-1.0, 1.0]:
		_pxline(Vector2(x + side * 4, top), Vector2(x + side * 8 + sway * 0.6, top + 12), Color("#2a2e3a"))
	var c := Vector2(x + sway, top + 12)
	# legs, arms and head arrive as the suit moves down the line
	if stage_done >= 1:
		for side in [-1.0, 1.0]:
			var lx: float = c.x + side * 4.5 - 2.5 + sway * 0.4
			draw_rect(Rect2(lx, c.y + 16, 5, 9), dark)
			draw_rect(Rect2(lx - 1, c.y + 23, 7, 9), hull)
			draw_rect(Rect2(lx - 1, c.y + 23, 2, 9), lit)
			draw_rect(Rect2(lx - 2, c.y + 31, 9, 3), dark)
	_poly([c + Vector2(-9, 1), c + Vector2(9, 1), c + Vector2(7, 12), c + Vector2(4, 18), c + Vector2(-4, 18), c + Vector2(-7, 12)], hull)
	_poly([c + Vector2(-9, 1), c + Vector2(-3, 1), c + Vector2(-4, 16), c + Vector2(-7, 12)], lit)
	draw_circle(c + Vector2(0, 8), 3.5, dark)
	draw_circle(c + Vector2(0, 8), 2.5, Color("#28a0a8").lerp(Color("#c8fff4"), power))
	if stage_done >= 2:
		for side in [-1.0, 1.0]:
			draw_circle(c + Vector2(side * 11, 4), 5.0, hull)
			draw_circle(c + Vector2(side * 11 - 1, 3), 3.0, lit)
			draw_rect(Rect2(c.x + side * 12 - 2, c.y + 8, 4, 7), dark)
			draw_rect(Rect2(c.x + side * 12 - 3, c.y + 14, 6, 8), hull)
	if stage_done >= 3:
		_dome(c + Vector2(0, 2), 5.0, 7.0, lit)
		draw_rect(Rect2(c.x - 3, c.y - 2, 6, 1), Color("#60f0e0").lerp(Color.WHITE, power))


func _bg_magitekfoundry() -> void:
	var surge := exp(-(t - crit_at) * 1.4) if t >= crit_at else 0.0
	var hum := 0.5 + 0.5 * sin(t * 3.4)
	var power := clampf(hum * 0.45 + surge, 0.0, 1.0)
	var glow := Color("#38d8d0")
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#141c2a"))
	# riveted wall plates between ribs of steel
	for k in 9:
		var px := -8.0 + k * 31.0
		draw_rect(Rect2(px, 18, 29, 82), Color("#1d2738") if k % 2 == 0 else Color("#212c3e"))
		draw_rect(Rect2(px, 52, 29, 1), Color("#141c2a"))
		for r in 4:
			draw_rect(Rect2(px + 2, 24 + r * 22, 1, 1), Color("#4a5a74"))
			draw_rect(Rect2(px + 26, 24 + r * 22, 1, 1), Color("#4a5a74"))
	# the smelter at the far left, metal running from its crucible
	var tip := smoothstep(0.35, 0.5, fmod(t * 0.14, 1.0)) * (1.0 - smoothstep(0.85, 0.95, fmod(t * 0.14, 1.0)))
	draw_circle(Vector2(20, 60), 34.0, Color(1, 0.5, 0.15, 0.06 + tip * 0.08))
	draw_rect(Rect2(18, 18, 3, 24), Color("#39435a"))
	draw_set_transform(Vector2(19, 46), tip * 0.95, Vector2.ONE)
	_poly([Vector2(-11, -7), Vector2(11, -7), Vector2(8, 9), Vector2(-8, 9)], Color("#4a3c40"))
	draw_rect(Rect2(-12, -8, 24, 3), Color("#6c5a58"))
	draw_rect(Rect2(-9, -8, 18, 1), Color("#ffc860"))
	draw_set_transform(Vector2.ZERO)
	if tip > 0.7:
		draw_rect(Rect2(31, 51, 3, 40), Color("#ff9a30"))
		draw_rect(Rect2(32, 51, 1, 40), Color("#fff0a0"))
		for k in 7:
			var f := fmod(t * 2.4 + k * 0.31, 1.0)
			draw_rect(Rect2(roundf(32 + (k - 3) * 5.0 * f), roundf(90 - sin(f * PI) * 11.0), 1, 1), Color(1, 0.85, 0.4, 1.0 - f))
	draw_rect(Rect2(16, 89, 36, 9), Color("#39333c"))
	draw_rect(Rect2(19, 90, 30, 3), Color("#f07020").lerp(Color("#ffd870"), tip))
	# conduits, pulses of power racing from the reactor to the line
	for r in 2:
		var cy := 60.0 + r * 20.0
		for seg in [[62.0, 106.0, 1.0], [150.0, 264.0, -1.0]]:
			draw_rect(Rect2(seg[0], cy, seg[1] - seg[0], 5), Color("#39465e"))
			draw_rect(Rect2(seg[0], cy + 2, seg[1] - seg[0], 1), Color("#1c6a74"))
			for k in 4:
				var span: float = seg[1] - seg[0]
				var f := fmod(t * 0.7 + k * 0.25 + r * 0.12, 1.0)
				var qx: float = seg[1] - f * span if seg[2] > 0.0 else seg[0] + f * span
				draw_rect(Rect2(roundf(qx), cy + 1, 5, 3), glow.lightened(0.3 + surge * 0.5))
	# the reactor: a glass column of light, rings riding up and down it
	draw_circle(Vector2(128, 58), 44.0 + surge * 22.0, Color(0.2, 0.9, 0.85, 0.07 + power * 0.07))
	draw_rect(Rect2(106, 18, 44, 10), Color("#46536c"))
	draw_rect(Rect2(110, 28, 36, 4), Color("#303a4e"))
	draw_rect(Rect2(102, 88, 52, 12), Color("#46536c"))
	draw_rect(Rect2(102, 88, 52, 2), Color("#7486a2"))
	draw_rect(Rect2(110, 84, 36, 4), Color("#303a4e"))
	draw_rect(Rect2(113, 32, 30, 52), Color("#0f4a54"))
	draw_rect(Rect2(117, 32, 22, 52), Color("#1c8a90").lerp(Color("#7cf4e4"), power))
	for y in range(32, 84, 2):
		var wob := sin(y * 0.33 + t * 7.0) * (3.0 + surge * 4.0)
		draw_rect(Rect2(125 + wob, y, 6, 2), Color("#b8fff0").lerp(Color.WHITE, power))
		draw_rect(Rect2(126 - wob, y, 3, 2), Color("#e8fffa"))
	for k in 3:
		var ry := 57.0 + sin(t * (1.3 + surge) + k * 2.1) * 22.0
		draw_rect(Rect2(110, ry, 36, 4), Color("#5c6c88"))
		draw_rect(Rect2(110, ry, 36, 1), Color("#a8bcd8"))
		draw_rect(Rect2(126, ry + 1, 4, 2), Color("#ffb040"))
	draw_rect(Rect2(115, 32, 2, 52), Color(1, 1, 1, 0.25))
	if surge > 0.15:
		# arcs leap off the column when a critical lands
		for k in 5:
			var a := Vector2(113 if k % 2 == 0 else 143, 38 + k * 9)
			var dirx := -1.0 if k % 2 == 0 else 1.0
			for j in 5:
				var b := a + Vector2(dirx * 7, float((int(t * 24.0) * 7 + j * 11 + k * 5) % 13) - 6.0)
				_pxline(a, b, Color(0.75, 1, 0.97, surge))
				a = b
	# the assembly line: suits riding their rail, more complete the further they go
	draw_rect(Rect2(150, 25, 114, 4), Color("#4a566e"))
	draw_rect(Rect2(150, 25, 114, 1), Color("#8090ac"))
	var adv := t * 0.09
	var move := floorf(adv) + smoothstep(0.55, 1.0, fmod(adv, 1.0))  # halt, then roll on
	var rolling := fmod(adv, 1.0) > 0.55
	for k in 4:
		var slot := fmod(k + move, 4.0)
		var ax := 140.0 + slot * 36.0
		if ax < 154.0 or ax > 262.0:
			continue
		draw_rect(Rect2(ax - 6, 27, 12, 4), Color("#2c3446"))
		_wararmor(ax, 30.0, int(slot + 0.02), sin(t * 2.2 + k) * (1.6 if rolling else 0.5), power)
	# welding arms, striking while the line stands still
	for k in 2:
		var wx := 194.0 + k * 36.0
		var elbow := Vector2(wx + 2, 72 + sin(t * 1.7 + k) * 3.0)
		var hand := Vector2(wx - 9, 58 + sin(t * 2.6 + k * 2.0) * 5.0)
		if rolling:
			hand = Vector2(wx - 4, 82)
		draw_line(Vector2(wx + 4, 96), elbow, Color("#c88a28"), 4.0)
		draw_line(elbow, hand, Color("#e0a838"), 3.0)
		draw_circle(elbow, 3.0, Color("#39435a"))
		if not rolling and sin(t * 31.0 + k * 9.0) > -0.3:
			draw_circle(hand, 8.0, Color(0.6, 0.85, 1.0, 0.25))
			draw_circle(hand, 2.0, Color.WHITE)
			for j in 5:
				var f := fmod(t * 3.1 + j * 0.23, 1.0)
				draw_rect(Rect2(roundf(hand.x + (j - 2) * 6.0 * f), roundf(hand.y + f * f * 24.0), 1, 1), Color(1, 0.9, 0.5, 1.0 - f))
		draw_rect(Rect2(wx - 3, 94, 14, 6), Color("#2c3446"))
	# steel plate floor, a hazard stripe, the reactor's light on it
	_floor([["#39435a", 6], ["#353f55", 8], ["#313a4f", 10], ["#2d3549", 12], ["#293043", 14], ["#252b3d", 30]])
	for x in range(-8, W + 8, 12):
		_poly([Vector2(x, 106), Vector2(x + 6, 106), Vector2(x + 10, 101), Vector2(x + 4, 101)], Color("#d8a428"))
	for y in [106.0, 120.0, 140.0, 166.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#1e2534"))
	for k in 9:
		draw_line(Vector2(128 + (k - 4) * 30.0, 106), Vector2(128 + (k - 4) * 54.0, 180), Color("#1e2534"), 1.0)
	for i in 30:
		draw_rect(Rect2(float((i * 67) % W), 110.0 + float((i * 41) % 66), 2, 1), Color("#4a566e"))
	_ellipse(Vector2(128, 122), 48.0, 13.0, Color(0.25, 0.95, 0.9, 0.06 + power * 0.08))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0, 0.05, 0.18))


# ---- courthouse: a packed courtroom that follows the fight, and a judge who gavels every crit

func _bg_courthouse() -> void:
	var since := t - crit_at
	var uproar := clampf(1.0 - since / 2.2, 0.0, 1.0) if since >= 0.0 else 0.0
	var look := 0.0
	if player != null and enemy != null:
		look = clampf(((player.position.x + enemy.position.x) * 0.5 - 128.0) / 60.0, -1.0, 1.0)
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#e4dcc8"))
	draw_rect(Rect2(-8, 18, W + 16, 4), Color("#c8bca0"))
	# tall windows, columns, and the light slanting in
	for wx in [52.0, 204.0]:
		draw_rect(Rect2(wx - 12, 34, 24, 34), Color("#f8f4e8"))
		draw_circle(Vector2(wx, 35), 12.0, Color("#f8f4e8"))
		draw_rect(Rect2(wx - 10, 35, 20, 31), Color("#a8d0e8"))
		draw_circle(Vector2(wx, 36), 10.0, Color("#a8d0e8"))
		draw_rect(Rect2(wx - 1, 25, 2, 41), Color("#f8f4e8"))
		draw_rect(Rect2(wx - 10, 46, 20, 1), Color("#f8f4e8"))
	for cx in [26.0, 78.0, 178.0, 230.0]:
		draw_rect(Rect2(cx - 6, 24, 12, 48), Color("#f4eee0"))
		for k in 3:
			draw_rect(Rect2(cx - 4 + k * 4, 28, 1, 42), Color("#ccc2ac"))
		draw_rect(Rect2(cx - 8, 22, 16, 4), Color("#d8ccb0"))
	# oak panelling
	draw_rect(Rect2(-8, 68, W + 16, 34), Color("#6a3f26"))
	draw_rect(Rect2(-8, 67, W + 16, 2), Color("#9a6840"))
	for x in range(-8, W + 8, 16):
		draw_rect(Rect2(x + 2, 72, 12, 26), Color("#7c4c2e"))
		draw_rect(Rect2(x + 2, 72, 12, 1), Color("#4e2c1a"))
	# the back panel behind the bench, the scales of justice upon it
	draw_rect(Rect2(96, 20, 64, 64), Color("#74452a"))
	draw_rect(Rect2(93, 20, 4, 64), Color("#8e5c38"))
	draw_rect(Rect2(159, 20, 4, 64), Color("#8e5c38"))
	var tilt := sin(t * 0.9) * 1.5 + sin(t * 16.0) * 3.0 * uproar
	var gold := Color("#e4b844")
	draw_rect(Rect2(127, 25, 2, 19), gold)
	draw_circle(Vector2(128, 24), 2.0, gold)
	draw_line(Vector2(112, 28 + tilt), Vector2(144, 28 - tilt), gold, 2.0)
	for side in [-1.0, 1.0]:
		var pan := Vector2(128 + side * 15, 37 - side * tilt)
		_pxline(Vector2(pan.x, pan.y - 9), pan + Vector2(-5, 0), Color("#b88c30"))
		_pxline(Vector2(pan.x, pan.y - 9), pan + Vector2(5, 0), Color("#b88c30"))
		_poly([pan + Vector2(-6, 0), pan + Vector2(6, 0), pan + Vector2(3, 3), pan + Vector2(-3, 3)], gold)
	# the judge in robe and wig, gavel in hand
	var bang := absf(sin(since * 11.0)) if since >= 0.0 and since < 1.15 else 0.0
	var jy := 62.0 - uproar * 2.0
	_poly([Vector2(114, 80), Vector2(117, jy + 4), Vector2(139, jy + 4), Vector2(142, 80)], Color("#241c28"))
	draw_rect(Rect2(125, jy + 4, 6, 7), Color("#f4f0e8"))
	draw_circle(Vector2(128, jy - 2), 6.5, Color("#ece8e0"))
	for side in [-1.0, 1.0]:
		for k in 3:
			draw_circle(Vector2(128 + side * 6, jy + k * 3), 2.2, Color("#ece8e0") if k % 2 == 0 else Color("#d0cac0"))
	_ellipse(Vector2(128 + look, jy), 4.2, 5.0, Color("#d8a484"))
	draw_rect(Rect2(125 + look * 2.0, jy - 1, 2, 1), Color("#2a1c18"))
	draw_rect(Rect2(129 + look * 2.0, jy - 1, 2, 1), Color("#2a1c18"))
	draw_rect(Rect2(126 + look, jy + 2, 4, 2 if uproar > 0.3 else 1), Color("#7a3a30"))
	# the bench
	draw_rect(Rect2(98, 74, 60, 27), Color("#82502e"))
	draw_rect(Rect2(95, 72, 66, 4), Color("#b07a48"))
	for k in 3:
		draw_rect(Rect2(102 + k * 18, 80, 16, 16), Color("#6a3f26"))
		draw_rect(Rect2(104 + k * 18, 82, 12, 12), Color("#925c38"))
	draw_rect(Rect2(146, 70, 8, 2), Color("#4e2c1a"))
	draw_line(Vector2(139, jy + 8), Vector2(143, 66 - bang * 9.0), Color("#241c28"), 4.0)
	draw_line(Vector2(143, 66 - bang * 9.0), Vector2(151, 67 - bang * 13.0), Color("#a8703c"), 2.0)
	draw_rect(Rect2(148, 64 - bang * 13.0, 5, 6), Color("#7a4826"))
	if since >= 0.0 and since < 1.5:
		_text(self, "ORDER!", Vector2(165, roundf(50 - minf(since * 16.0, 5.0))), 2, Color("#fff4d0"), true)
	# jury on the left, public on the right, every head turned to the fight
	var skins := [Color("#e0ac88"), Color("#a8724e"), Color("#f0c8a4"), Color("#74482e"), Color("#c89068")]
	var hairs := [Color("#3a2418"), Color("#8a5a2c"), Color("#1c181c"), Color("#b8b0a8"), Color("#a84828")]
	var coats := [Color("#34506e"), Color("#7a3440"), Color("#4c6a4a"), Color("#6a5a80"), Color("#8a7444"), Color("#404450")]
	for side in 2:
		var bx := -4.0 if side == 0 else 180.0
		for row in 2:
			var ry := 76.0 + row * 12.0
			for k in 6:
				var i := k + row * 6 + side * 12
				var hop := maxf(sin(t * 13.0 + i * 2.1), 0.0) * 4.0 * uproar
				var hx := bx + 8.0 + k * 13.0 + (row % 2) * 4.0
				var hy := ry - hop
				var turn := clampf(look + (0.6 if side == 0 else -0.6), -1.0, 1.0) * 1.6
				draw_rect(Rect2(hx - 5, hy + 3, 10, 9), coats[(i * 5) % 6])
				draw_circle(Vector2(hx, hy - 0.5), 4.0, hairs[(i * 3) % 5])
				_ellipse(Vector2(hx + turn * 0.7, hy + 0.8), 3.0, 3.2, skins[(i * 7) % 5])
				draw_rect(Rect2(roundf(hx + turn) - 1, hy, 1, 1), Color("#201418"))
				draw_rect(Rect2(roundf(hx + turn) + 1, hy, 1, 1), Color("#201418"))
				if uproar > 0.2 and i % 3 == 0:
					draw_line(Vector2(hx + 4, hy + 4), Vector2(hx + 7, hy - 5), coats[(i * 5) % 6], 2.0)
			draw_rect(Rect2(bx, ry + 8, 82, 6), Color("#8a5632") if row == 0 else Color("#754626"))
			draw_rect(Rect2(bx, ry + 8, 82, 1), Color("#b88250"))
	# polished boards and the crimson carpet up to the bench
	_floor([["#9c6a42", 6], ["#94633d", 8], ["#8c5c38", 10], ["#845533", 12], ["#7c4e2e", 14], ["#744729", 30]])
	for y in [106.0, 113.0, 122.0, 133.0, 147.0, 164.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#64391f"))
	_poly([Vector2(102, 100), Vector2(154, 100), Vector2(196, 180), Vector2(60, 180)], Color("#8c2230"))
	for side in [-1.0, 1.0]:
		_poly([Vector2(128 + side * 22, 100), Vector2(128 + side * 24, 100), Vector2(128 + side * 63, 180), Vector2(128 + side * 59, 180)], Color("#d8a840"))
	# light from the windows, dust turning in it
	for wx in [52.0, 204.0]:
		_poly([Vector2(wx - 10, 30), Vector2(wx + 10, 30), Vector2(wx + 40, 160), Vector2(wx + 2, 160)], Color(1, 0.96, 0.8, 0.09))
	for i in 14:
		var p := Vector2(44.0 + float((i * 59) % 190), 40.0 + fmod(i * 23.0 + t * 3.0, 110.0))
		draw_rect(Rect2(roundf(p.x + sin(t + i) * 3.0), roundf(p.y), 1, 1), Color(1, 0.98, 0.85, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.06, 0.02, 0.15))


# ---- great wall: the rampart winding over misty ridges, its beacons taking light one by one

## A run of wall along a ridge: pts are its crest, h its height, step its crenel spacing.
func _wallrun(pts: Array, h: float, step: int, face: Color, top: Color) -> void:
	if look == "snow":
		top = _em(Color("#eaf0fa"))
	for k in pts.size() - 1:
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		_poly([a, b, b + Vector2(0, h), a + Vector2(0, h)], face)
		_poly([a, b, b + Vector2(0, maxf(h * 0.22, 1.0)), a + Vector2(0, maxf(h * 0.22, 1.0))], top)
		for x in range(int(a.x), int(b.x), step):
			var y := lerpf(a.y, b.y, (x - a.x) / (b.x - a.x))
			draw_rect(Rect2(x, roundf(y - h * 0.22), maxf(step * 0.5, 1.0), maxf(h * 0.25, 1.0)), top)


## A watchtower with a beacon on its roof; lit runs 0 (cold) to 1 (blazing).
func _watchtower(x: float, base: float, s: float, lit: float) -> void:
	var face := Color("#a08c72")
	draw_rect(Rect2(x - 6 * s, base - 15 * s, 12 * s, 15 * s), face)
	draw_rect(Rect2(x + 2 * s, base - 15 * s, 4 * s, 15 * s), face.darkened(0.2))
	draw_rect(Rect2(x - 7 * s, base - 17 * s, 14 * s, 2.5 * s), Color("#bca88a"))
	for k in 4:
		draw_rect(Rect2(x - 7 * s + k * 4 * s, base - 19.5 * s, 2 * s, 2.5 * s), Color("#bca88a"))
	_ledge_snow(x - 7 * s, base - 17 * s, 14 * s)
	for k in 2:
		var slit := Rect2(x - 3.5 * s + k * 5 * s, base - 11 * s, 2 * s, 3.5 * s)
		if look == "night":
			draw_rect(slit.grow(1.0), _em(Color(1, 0.7, 0.3, 0.2)))
			draw_rect(slit, _em(Color("#ffc860")))
		else:
			draw_rect(slit, Color("#3c2e28"))
	if lit > 0.0:
		if look != "snow":  # (snow would settle on the glow and the smoke)
			draw_circle(Vector2(x, base - 22 * s), 12.0 * s * lit, _em(Color(1, 0.6, 0.2, 0.16)))
		if lit > 0.25:
			# (a smaller flame collapses to nothing and cannot be drawn)
			_fire(x, base - 18 * s, 10.0 * s * lit)
		for i in (0 if look == "snow" else 5):
			var f := fmod(t * 0.2 + i * 0.2, 1.0)
			draw_circle(Vector2(x + f * 16.0 * s + sin(f * 5.0) * 2.0, base - 24 * s - f * 26.0 * s), (1.5 + f * 5.0) * s, Color(0.32, 0.29, 0.32, 0.45 * (1.0 - f) * lit))


func _bg_greatwall() -> void:
	_sky(["#6a94a8", "#7ca2ae", "#90b0b2", "#a6bcb2", "#bec8b0", "#d4d2b0", "#e6d8b0", "#f2deb4"])
	if look == "day":
		draw_circle(Vector2(58, 40), 26.0, Color(1, 0.95, 0.75, 0.20))
		draw_circle(Vector2(58, 40), 11.0, Color("#fff4d0"))
	# ranks of blue mountains fading into the morning
	_poly([Vector2(-8, 90), Vector2(-8, 56), Vector2(24, 44), Vector2(48, 56), Vector2(84, 36), Vector2(120, 54), Vector2(158, 34), Vector2(196, 52), Vector2(232, 38), Vector2(264, 50), Vector2(264, 90)], _snowy(Color("#a8bab0"), 0.5))
	# an alarm passing down the wall: each beacon catches from the one before
	var alarm := fmod(t, 16.0)
	var out := 1.0 - smoothstep(13.5, 15.5, alarm)
	var far := [Vector2(20, 60), Vector2(52, 50), Vector2(86, 58), Vector2(124, 47), Vector2(164, 55), Vector2(204, 46), Vector2(238, 58)]
	_poly([Vector2(-8, 96), Vector2(-8, 66), Vector2(20, 60), Vector2(52, 50), Vector2(86, 58), Vector2(124, 47), Vector2(164, 55), Vector2(204, 46), Vector2(238, 58), Vector2(264, 66), Vector2(264, 96)], _snowy(Color("#7e9c84"), 0.65))
	_wallrun(far, 4.0, 3, Color("#b4a88e"), Color("#d4c8aa"))
	for k in 3:
		var tp: Vector2 = far[[1, 3, 5][k]]
		_watchtower(tp.x, tp.y + 3.0, 0.55, smoothstep(0.0, 0.8, alarm - 1.0 - k * 1.6) * out)
	for i in 5:
		var mx := fmod(i * 67.0 + t * 2.0, W + 120.0) - 60.0
		_ellipse(Vector2(mx, 72 + (i % 2) * 4), 46.0, 4.0, Color(0.97, 0.95, 0.86, 0.35))
	# the nearer ridge, the wall doubling back along it toward us
	_poly([Vector2(-8, 102), Vector2(-8, 84), Vector2(30, 80), Vector2(70, 72), Vector2(112, 78), Vector2(152, 66), Vector2(194, 72), Vector2(238, 58), Vector2(264, 62), Vector2(264, 102)], _snowy(Color("#5c8060"), 0.7))
	for i in 46:
		var x := -6.0 + i * 6.0
		var y := 88.0 + float((i * 13) % 12)
		draw_circle(Vector2(x, y), 4.0 + i % 3, [Color("#4c7050"), Color("#587c54"), Color("#c08a44"), Color("#50744e"), Color("#b0603a")][i % 5])
		if look == "snow":
			draw_circle(Vector2(x, y - 1.5), 3.0 + i % 3, _em(Color("#e2e9f4") if i % 2 == 0 else Color("#d3ddec")))
	var near := [Vector2(-8, 82), Vector2(30, 78), Vector2(70, 70), Vector2(112, 76), Vector2(152, 64), Vector2(194, 70), Vector2(238, 56)]
	_wallrun(near, 8.0, 5, Color("#a08c72"), Color("#c8b594"))
	_watchtower(238.0, 63.0, 0.95, smoothstep(0.0, 0.8, alarm - 5.8) * out)
	_watchtower(152.0, 70.0, 1.05, smoothstep(0.0, 0.8, alarm - 7.4) * out)
	_watchtower(70.0, 77.0, 1.2, smoothstep(0.0, 0.8, alarm - 9.0) * out)
	for i in 4:
		var mx := fmod(i * 83.0 + t * 3.5 + 30.0, W + 120.0) - 60.0
		_ellipse(Vector2(mx, 92), 50.0, 3.5, Color(0.97, 0.95, 0.86, 0.28))
	# a skein of geese heading south
	var gx := fmod(t * 8.0, W + 160.0) - 60.0
	for k in (7 if _fair() else 0):
		var g := Vector2(gx - absf(k - 3) * 7.0, 30.0 + (k - 3) * 2.5)
		var wf := 1.0 if sin(t * 7.0 + k) > 0.0 else -1.0
		draw_rect(Rect2(roundf(g.x) - 2, roundf(g.y - wf), 2, 1), Color("#44505a"))
		draw_rect(Rect2(roundf(g.x), roundf(g.y), 1, 1), Color("#44505a"))
		draw_rect(Rect2(roundf(g.x) + 1, roundf(g.y - wf), 2, 1), Color("#44505a"))
	# the battlement of the stretch we stand on
	for x in range(-8, W + 8, 22):
		draw_rect(Rect2(x, 82, 14, 12), Color("#a8967c"))
		draw_rect(Rect2(x, 82, 14, 2), Color("#ccbc9c"))
		draw_rect(Rect2(x + 11, 84, 3, 10), Color("#8a7862"))
		draw_rect(Rect2(x + 5, 87, 3, 4), Color("#4a3e36"))
		draw_rect(Rect2(x, 90, 5, 1), Color("#8a7862"))
		_ledge_snow(x, 82, 14)
	draw_rect(Rect2(-8, 93, W + 16, 8), Color("#a08e74"))
	for x in range(-8, W + 8, 11):
		draw_rect(Rect2(x, 93, 1, 4), Color("#84725c"))
		draw_rect(Rect2(x + 5, 97, 1, 4), Color("#84725c"))
	draw_rect(Rect2(-8, 97, W + 16, 1), Color("#84725c"))
	if look == "night":
		for tx: float in [43.0, 109.0, 175.0, 241.0]:
			_ellipse(Vector2(tx, 104), 22.0, 4.0, _em(Color(1, 0.6, 0.25, 0.12)))
			_torch(tx, 84.0)
	# garrison pennants, swallow-tailed
	for k in 3:
		var bx := 14.0 + k * 110.0
		draw_rect(Rect2(bx, 40, 2, 54), Color("#5c3a26"))
		draw_circle(Vector2(bx + 1, 39), 2.0, Color("#e0b040"))
		for j in 18:
			var wv := sin(t * 3.6 - j * 0.45 + k) * j * 0.16
			var cut := maxf(j - 11, 0.0)
			var fc := Color("#b8281f") if j > 1 else Color("#e0b040")
			draw_rect(Rect2(bx + 2 + j, 42 + wv, 1, 7 - cut * 0.7), fc)
			draw_rect(Rect2(bx + 2 + j, 49 + wv + cut * 0.7, 1, 7 - cut * 0.7), fc)
			if j >= 5 and j <= 9:
				draw_rect(Rect2(bx + 2 + j, 46 + wv, 1, 6), Color("#e8c050"))
	# the paved walkway
	_floor([["#b8a88e", 6], ["#b0a086", 8], ["#a8987e", 10], ["#a09076", 12], ["#98886e", 14], ["#908066", 30]])
	var edges := [100.0, 106.0, 114.0, 124.0, 136.0, 150.0, 166.0, 180.0]
	for r in 7:
		var y0: float = edges[r]
		var rh: float = edges[r + 1] - y0
		var bw := 14.0 + r * 4.0
		draw_rect(Rect2(-8, y0, W + 16, 1), Color("#84745c"))
		for k in int((W + 16) / bw) + 2:
			draw_rect(Rect2(-8 + k * bw - (r % 2) * bw * 0.5, y0, 1, rh), Color("#84745c"))
	_snowfield()
	for i in 12:
		draw_rect(Rect2(float((i * 73) % W), 105.0 + float((i * 47) % 70), 3, 1), Color("#7c8a58"))
	_falling(7, [Color("#d08838"), Color("#b85a30")], 178.0)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.15, 0.08, 0.14))


# ---- treasure vault: hills of gold, and chests that peek when they think nobody is looking

## A heap of coins: a smooth mound, speckled, with glints that come and go.
func _goldheap(x: float, base: float, rx: float, ry: float, seed_i: int) -> void:
	_dome(Vector2(x, base), rx, ry, Color("#b87c1c"))
	_dome(Vector2(x - rx * 0.06, base), rx * 0.9, ry * 0.9, Color("#dca42c"))
	for i in int(rx * 1.6):
		var a := fmod((i + seed_i) * 0.7549, 1.0) * 2.0 - 1.0
		var up := fmod((i + seed_i) * 0.5698, 1.0)
		var p := Vector2(x + a * rx * 0.92, base - up * ry * 0.92 * sqrt(maxf(1.0 - a * a, 0.0)))
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 2, 1), Color("#f8d860") if i % 3 else Color("#8e5a14"))
		if sin(t * 2.2 + i * 2.7 + seed_i) > 0.965:
			draw_rect(Rect2(roundf(p.x) - 1, roundf(p.y), 3, 1), Color("#fffbe0"))
			draw_rect(Rect2(roundf(p.x), roundf(p.y) - 1, 1, 3), Color("#fffbe0"))


## A treasure chest. open runs 0..1; a mimic has eyes and teeth under the lid.
func _chest(x: float, base: float, w: float, open: float, mimic: bool, look: float) -> void:
	var h := w * 0.42
	var lift := roundf(open * w * 0.36)
	var wood := Color("#7a4524")
	var iron := Color("#d0a040") if not mimic else Color("#a88a50")
	if lift > 0.0:
		draw_rect(Rect2(x - w * 0.5 + 1, base - h - lift, w - 2, lift + 2), Color("#1c0a10"))
		if mimic:
			if lift >= 3.0:
				for side in [-1.0, 1.0]:
					draw_rect(Rect2(roundf(x + side * w * 0.2) - 1 + roundf(look), base - h - lift + 1, 3, 2), Color("#ffe050"))
					draw_rect(Rect2(roundf(x + side * w * 0.2) + roundf(look * 2.0), base - h - lift + 1, 1, 2), Color("#8a1010"))
			for k in int(w / 4.0):
				var tx := x - w * 0.5 + 2.0 + k * 4.0
				_poly([Vector2(tx, base - h + 1), Vector2(tx + 3, base - h + 1), Vector2(tx + 1.5, base - h - minf(lift * 0.5, 3.0))], Color("#f4ecd8"))
		else:
			_ellipse(Vector2(x, base - h), w * 0.42, minf(lift, 4.0), Color("#f0c040"))
	draw_rect(Rect2(x - w * 0.5, base - h, w, h), wood)
	draw_rect(Rect2(x - w * 0.5, base - h, w, 1), iron)
	draw_rect(Rect2(x - w * 0.5, base - 1, w, 1), wood.darkened(0.4))
	_dome(Vector2(x, base - h - lift), w * 0.5, w * 0.30, wood.lightened(0.08))
	draw_rect(Rect2(x - w * 0.5, base - h - lift - 1, w, 2), iron)
	for side in [-1.0, 1.0]:
		draw_rect(Rect2(x + side * w * 0.34 - 1, base - h, 2, h), iron)
		draw_rect(Rect2(x + side * w * 0.34 - 1, base - h - lift - w * 0.2, 2, w * 0.2), iron)
	if not mimic or open < 0.1:
		draw_rect(Rect2(x - 1.5, base - h, 3, 4), Color("#f4d070"))


func _bg_treasurevault() -> void:
	var look := 0.0
	if player != null and enemy != null:
		look = clampf(((player.position.x + enemy.position.x) * 0.5 - 128.0) / 60.0, -1.0, 1.0)
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#2c2838"))
	for r in 7:
		for k in 11:
			draw_rect(Rect2(-18 + k * 26 + (r % 2) * 13, 19 + r * 12, 25, 11), Color("#3a3548") if (r * 3 + k * 5) % 4 else Color("#423c50"))
	# the vault door, standing ajar on its hinge: bolts, spokes and a slow wheel
	draw_circle(Vector2(128, 56), 37.0, Color("#1c1826"))
	draw_circle(Vector2(128, 56), 34.0, Color("#6c7084"))
	draw_circle(Vector2(128, 56), 31.0, Color("#8c92a6"))
	draw_circle(Vector2(128, 56), 24.0, Color("#6c7084"))
	draw_circle(Vector2(128, 56), 22.0, Color("#a0a6ba"))
	for k in 12:
		var a := TAU * k / 12.0
		draw_circle(Vector2(128, 56) + Vector2(cos(a), sin(a)) * 27.5, 2.0, Color("#50546a"))
	var wh := sin(t * 0.35) * 2.2
	for k in 3:
		var d := Vector2.from_angle(wh + k * PI / 3.0) * 15.0
		draw_line(Vector2(128, 56) - d, Vector2(128, 56) + d, Color("#c09a3c"), 3.0)
		draw_circle(Vector2(128, 56) - d, 2.5, Color("#e8c864"))
		draw_circle(Vector2(128, 56) + d, 2.5, Color("#e8c864"))
	draw_circle(Vector2(128, 56), 5.0, Color("#e8c864"))
	draw_circle(Vector2(128, 56), 2.5, Color("#8a6a24"))
	for y in [38.0, 68.0]:
		draw_rect(Rect2(162, y, 14, 7), Color("#50546a"))
		draw_rect(Rect2(162, y, 14, 2), Color("#8c92a6"))
	# pillars and their lamps
	for x in [42.0, 214.0]:
		draw_rect(Rect2(x - 8, 18, 16, 82), Color("#585268"))
		draw_rect(Rect2(x - 8, 18, 4, 82), Color("#746c84"))
		draw_rect(Rect2(x - 11, 18, 22, 6), Color("#746c84"))
		_torch(x, 42.0)
	# a suit of gilt armour keeping watch, and a crown on its cushion
	draw_rect(Rect2(8, 62, 14, 4), Color("#5c2038"))
	draw_rect(Rect2(10, 66, 10, 34), Color("#746c84"))
	_poly([Vector2(9, 61), Vector2(8, 53), Vector2(12, 57), Vector2(15, 51), Vector2(18, 57), Vector2(22, 53), Vector2(21, 61)], Color("#f4cc4c"))
	draw_rect(Rect2(14, 58, 2, 2), Color("#e03048"))
	# the gold: hills of it, a trickle always sliding somewhere
	_goldheap(88.0, 102.0, 40.0, 20.0, 3)
	_goldheap(172.0, 102.0, 44.0, 24.0, 11)
	_goldheap(6.0, 104.0, 38.0, 26.0, 7)
	_goldheap(250.0, 104.0, 42.0, 34.0, 19)
	for i in 9:
		var f := fmod(t * 0.5 + i * 0.29, 1.0)
		var side := 1.0 if i % 2 == 0 else -1.0
		var sx := 172.0 + side * (4.0 + f * 38.0)
		draw_rect(Rect2(roundf(sx), roundf(101 - 23.0 * sqrt(maxf(1.0 - pow((sx - 172.0) / 44.0, 2.0), 0.0))) - absf(sin(f * 22.0)) * 1.5, 2, 2), Color("#ffec90"))
	# plunder half buried: a goblet, a sword, strings of pearls, gems
	draw_line(Vector2(190, 92), Vector2(202, 62), Color("#d8dce8"), 2.0)
	draw_line(Vector2(195, 68), Vector2(206, 72), Color("#c8983a"), 2.0)
	_poly([Vector2(76, 78), Vector2(88, 78), Vector2(85, 86), Vector2(79, 86)], Color("#e8ecf4"))
	draw_rect(Rect2(81, 86, 2, 5), Color("#c0c6d4"))
	for k in 9:
		draw_circle(Vector2(96 + k * 2.4, 89 + sin(k * 0.55) * 4.0), 1.2, Color("#fdf6ee"))
	for g in [[104.0, 97.0, 0], [66.0, 96.0, 1], [152.0, 90.0, 2], [236.0, 80.0, 0], [20.0, 88.0, 2], [182.0, 98.0, 1], [246.0, 92.0, 3]]:
		var gc: Color = [Color("#e83050"), Color("#30c878"), Color("#4088f0"), Color("#b050e0")][g[2]]
		var gp := Vector2(g[0], g[1])
		_poly([gp + Vector2(-3, -1), gp + Vector2(-1, -3), gp + Vector2(2, -3), gp + Vector2(4, -1), gp + Vector2(0.5, 4)], gc)
		draw_rect(Rect2(gp.x - 1, gp.y - 2, 2, 1), gc.lightened(0.6))
	# the floor, loose coin strewn across the flags
	_floor([["#5a5266", 6], ["#544c60", 8], ["#4e465a", 10], ["#484054", 12], ["#423a4e", 14], ["#3c3448", 30]])
	for y in [106.0, 114.0, 124.0, 136.0, 150.0, 166.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#342e40"))
	for i in 44:
		var cx := roundf(fmod(i * 0.7549, 1.0) * W)
		var cy := 103.0 + pow(fmod(i * 0.5698, 1.0), 1.6) * 74.0
		draw_rect(Rect2(cx, roundf(cy), 3, 1), Color("#dca42c") if i % 3 else Color("#f8d860"))
		draw_rect(Rect2(cx, roundf(cy) + 1, 3, 1), Color("#7a5214"))
	# the chests. Two are honest. The others open a crack in turn, and snap shut
	_chest(64.0, 108.0, 24.0, 0.7, false, 0.0)
	_chest(228.0, 112.0, 26.0, 0.0, false, 0.0)
	var mims := [[112.0, 106.0, 22.0], [154.0, 109.0, 26.0], [26.0, 114.0, 28.0]]
	for k in 3:
		var ph := fmod(t + k * 3.1, 8.0 + k)
		var open := smoothstep(0.0, 0.5, ph) * (1.0 - smoothstep(2.3, 2.4, ph))
		_chest(mims[k][0], mims[k][1], mims[k][2], open, true, look)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.05, 0.02, 0.1, 0.17))


# ---- caldera: inside the ring of an old volcano, a turquoise acid lake, a young cone spitting

func _bg_caldera() -> void:
	_sky(["#5c86a0", "#6e94a6", "#84a4ac", "#9cb4ae", "#b4c2ac", "#ccceac", "#e0d8b0", "#ece0b8"])
	_clouds(Color("#f0ece0"), Color("#c8c8c0"))
	# the far crater wall, banded with old eruptions, closing right round us
	_poly([Vector2(-8, 90), Vector2(-8, 30), Vector2(16, 34), Vector2(40, 44), Vector2(72, 49), Vector2(104, 46), Vector2(140, 50), Vector2(178, 45), Vector2(212, 48), Vector2(238, 36), Vector2(264, 28), Vector2(264, 90)], Color("#a87c62"))
	for r in 5:
		var bc: Color = [Color("#8c5c4c"), Color("#c09a74"), Color("#94685a"), Color("#b4886a"), Color("#7c5248")][r]
		for x in range(-8, W + 8, 4):
			var u := absf(x - 128.0) / 128.0
			var y := 54.0 + r * 6.0 - u * u * (14.0 - r * 2.0) + sin(x * 0.09 + r) * 1.5
			draw_rect(Rect2(x, roundf(y), 4, 3), bc)
	for k in 20:
		# gullies worn down the cliff
		var gx := -2.0 + k * 13.5
		var u := absf(gx - 128.0) / 128.0
		_pxline(Vector2(gx, 52 - u * u * 12.0), Vector2(gx + (128 - gx) * 0.06, 82), Color("#7c5248"))
	# scree skirting the lake
	_poly([Vector2(-8, 92), Vector2(-8, 70), Vector2(30, 78), Vector2(70, 83), Vector2(186, 83), Vector2(228, 77), Vector2(264, 68), Vector2(264, 92)], Color("#8e7464"))
	# the acid lake
	draw_rect(Rect2(-8, 83, W + 16, 20), Color("#48c0b4"))
	draw_rect(Rect2(-8, 83, W + 16, 2), Color("#d8e0a0"))
	draw_rect(Rect2(-8, 85, W + 16, 2), Color("#7cdcc4"))
	for i in 24:
		var wx := fmod(i * 43.0 + t * 2.5 * (1.0 if i % 2 == 0 else -1.0) + 600.0, W + 20.0) - 10.0
		draw_rect(Rect2(roundf(wx), 87 + (i * 5) % 13, 5 + i % 5, 1), Color("#a4f0dc") if i % 3 else Color("#2ea098"))
	_light_path(86.0, 7)
	# the young cone out in the water, throwing a burst of cinders every few seconds
	var cyc := fmod(t, 4.2)
	var blow := exp(-cyc * 1.6)
	var ember := 0.5 + 0.5 * sin(t * 3.0)
	draw_circle(Vector2(150, 52), 20.0 + blow * 12.0, _em(Color(1, 0.5, 0.15, 0.10 + blow * 0.16)))
	for i in 9:
		var f := fmod(t * 0.13 + i / 9.0, 1.0)
		draw_circle(Vector2(150 + sin(f * 6.0 + i) * 3.0 + f * 26.0, 52 - f * 40.0), 3.0 + f * 9.0, Color(0.36, 0.31, 0.32, 0.5 * (1.0 - f)))
	_poly([Vector2(108, 92), Vector2(142, 54), Vector2(158, 54), Vector2(194, 92)], Color("#46353a"))
	_poly([Vector2(158, 54), Vector2(194, 92), Vector2(160, 92), Vector2(152, 54)], Color("#34262e"))
	_ellipse(Vector2(150, 54), 8.0, 1.8, _em(Color("#ff8a30")))
	_ellipse(Vector2(150, 54), 5.0, 1.0, _em(Color("#ffe070")))
	for i in 26:
		var v := Vector2(float((i * 37) % 29 - 14) * 2.6, -52.0 - float((i * 23) % 30))
		var p := Vector2(150, 53) + v * cyc + Vector2(0, 46.0 * cyc * cyc)
		if cyc < 2.4 and p.y < 92.0:
			draw_rect(Rect2(roundf(p.x), roundf(p.y), 2 if i % 3 == 0 else 1, 2 if i % 3 == 0 else 1), _em(Color("#fff0a0").lerp(Color("#b02810"), clampf(cyc / 1.8, 0.0, 1.0))))
	if look == "night":
		# the lake gives the glow back
		_ellipse(Vector2(146, 95), 34.0, 3.0, _em(Color(1, 0.45, 0.15, 0.22)))
		_ellipse(Vector2(140, 95), 16.0, 2.0, _em(Color(1, 0.55, 0.2, 0.28)))
	# a tongue of lava into the lake, and the steam where it lands
	var lava := PackedVector2Array([Vector2(146, 55), Vector2(141, 65), Vector2(144, 74), Vector2(134, 84), Vector2(130, 92)])
	draw_polyline(lava, _em(Color("#d03c14")), 4.0)
	draw_polyline(lava, _em(Color("#ff9a34").lerp(Color("#ffe880"), ember)), 2.0)
	for i in 8:
		var f := fmod(t * 0.35 + i / 8.0, 1.0)
		draw_circle(Vector2(128 - f * 12.0 + sin(i * 2.0 + f * 4.0) * 4.0, 91 - f * 26.0), 2.0 + f * 6.0, Color(1, 1, 1, 0.45 * (1.0 - f)))
	# the shore: ash and sulphur crust, fumaroles hissing
	_floor([["#b4a488", 6], ["#a89a80", 8], ["#9c8e78", 10], ["#908270", 12], ["#847668", 14], ["#786a60", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#ece09c"))
	for s in [[30.0, 110.0, 20.0], [206.0, 108.0, 24.0], [104.0, 168.0, 26.0], [236.0, 140.0, 16.0], [8.0, 146.0, 18.0]]:
		_ellipse(Vector2(s[0], s[1]), s[2], s[2] * 0.2, Color("#d8c040"))
		_ellipse(Vector2(s[0], s[1]), s[2] * 0.65, s[2] * 0.12, Color("#f4e468"))
	for i in 22:
		draw_rect(Rect2(float((i * 71) % W), 106.0 + float((i * 43) % 70), 2 + i % 3, 1), Color("#5e5250"))
	for k in 2:
		var fp := Vector2(30.0 + k * 176.0, 110.0 - k * 2.0)
		_ellipse(fp, 5.0, 1.5, Color("#4a3c30"))
		var gust := 0.6 + 0.4 * sin(t * 1.1 + k * 2.0)
		for i in 9:
			var f := fmod(t * 0.7 + i / 9.0, 1.0)
			draw_circle(fp + Vector2(sin(f * 8.0 + i + k) * 2.0 + f * 8.0, -f * 46.0 * gust), 1.5 + f * 6.0, Color(1, 1, 0.94, 0.42 * (1.0 - f)))
	# a mud pot, bubbles swelling and bursting
	_ellipse(Vector2(150, 110), 18.0, 4.0, Color("#6c5c58"))
	_ellipse(Vector2(150, 110), 15.0, 3.0, Color("#8e7e78"))
	for i in 4:
		var f := fmod(t * 0.8 + i * 0.27, 1.0)
		var bp := Vector2(141 + (i * 7) % 19, 110 + (i % 2))
		if f < 0.85:
			_dome(bp, 1.0 + f * 2.6, 1.0 + f * 2.2, Color("#a89890"))
		else:
			_ellipse(bp, 4.0, 1.0, Color("#b8a8a0"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.1, 0.05, 0.15))


# ---- sea of clouds: standing on the cloud tops at dawn while sky whales breach

## A heaped thunderhead, lit from the left.
func _cumulus(x: float, base: float, s: float, lit: Color, shade: Color) -> void:
	var lumps := [[-22.0, -6.0, 11.0], [20.0, -6.0, 12.0], [-12.0, -18.0, 13.0], [12.0, -20.0, 13.0], [0.0, -32.0, 13.0], [-5.0, -44.0, 9.0], [6.0, -42.0, 8.0], [0.0, -10.0, 16.0]]
	for l in lumps:
		draw_circle(Vector2(x + (l[0] + 2.5) * s, base + (l[1] + 2.0) * s), l[2] * s, shade)
	for l in lumps:
		draw_circle(Vector2(x + (l[0] - 1.0) * s, base + (l[1] - 1.0) * s), l[2] * s * 0.86, lit)


## The whale along its leap: p is its middle, a its heading, s its size.
func _skywhale(p: Vector2, a: float, s: float) -> void:
	draw_set_transform(p, a, Vector2(s, s))
	var flex := sin(t * 2.6) * 2.5
	_poly([Vector2(-26, -1), Vector2(-40, -7 + flex), Vector2(-44, -5 + flex), Vector2(-37, 1 + flex * 0.6), Vector2(-43, 7 + flex), Vector2(-39, 8 + flex), Vector2(-26, 4)], Color("#54628e"))
	_poly([Vector2(26, 0), Vector2(22, -7), Vector2(10, -11), Vector2(-6, -10), Vector2(-28, -2), Vector2(-28, 4), Vector2(-8, 9), Vector2(12, 10), Vector2(24, 6)], Color("#6676a4"))
	_poly([Vector2(26, 2), Vector2(24, 6), Vector2(12, 10), Vector2(-8, 9), Vector2(-16, 6), Vector2(4, 4)], Color("#f0e4e0"))
	for k in 4:
		draw_line(Vector2(21 - k, 4 + k * 1.4), Vector2(0 - k * 3, 5 + k * 1.2), Color("#b8b0c4"), 1.0)
	_poly([Vector2(8, 6), Vector2(-2, 18 + flex), Vector2(-7, 18 + flex), Vector2(-2, 6)], Color("#54628e"))
	draw_circle(Vector2(16, 0), 1.2, Color("#1c2038"))
	for k in 5:
		draw_rect(Rect2(-14 + k * 6, -7 - k % 2, 2, 1), Color("#a8b8e0"))
	draw_set_transform(Vector2.ZERO)


func _bg_cloudsea() -> void:
	_sky(["#3c5494", "#5a68a4", "#8080b0", "#a898b4", "#d0b0b0", "#ecc4a4", "#f8d8a0", "#fce8b0"])
	if look == "day":
		_stars(10, 24.0)
	# the sun just clear of the cloud horizon, its rays turning
	for k in (12 if look == "day" else 0):
		var a := TAU * k / 12.0 + t * 0.03
		_poly([Vector2(64, 74), Vector2(64, 74) + Vector2.from_angle(a) * 190.0, Vector2(64, 74) + Vector2.from_angle(a + 0.16) * 190.0], Color(1, 0.95, 0.7, 0.07))
	if look == "day":
		draw_circle(Vector2(64, 74), 34.0, Color(1, 0.9, 0.6, 0.20))
		draw_circle(Vector2(64, 74), 22.0, Color(1, 0.94, 0.7, 0.35))
		draw_circle(Vector2(64, 74), 14.0, Color("#fffbe4"))
	# towers of cumulus far off
	_cumulus(214.0, 84.0, 0.95, Color("#fce4cc"), Color("#c8a0b0"))
	_cumulus(160.0, 84.0, 0.5, Color("#f8dcc8"), Color("#cca8b4"))
	_cumulus(112.0, 84.0, 0.36, Color("#f8e0c4"), Color("#d0b0b4"))
	_cumulus(14.0, 84.0, 0.62, Color("#f8dcc0"), Color("#c8a0ac"))
	# the far swell
	for i in 14:
		var cx := fmod(i * 23.0 + t * 1.5, W + 46.0) - 23.0
		_ellipse(Vector2(cx, 84 + sin(t * 0.7 + i) * 1.0), 17.0, 5.0, Color("#eec8bc"))
	draw_rect(Rect2(-8, 85, W + 16, 16), Color("#eec8bc"))
	# a whale leaps through in a slow arc; the calf follows, smaller, a beat behind
	for w in 2:
		var ph := fmod(t - w * 1.1, 11.0)
		if ph < 0.0 or ph > 4.6:
			continue
		var f := ph / 4.6
		var s := 0.95 if w == 0 else 0.5
		var rise := 58.0 if w == 0 else 34.0
		var x0 := 70.0 - w * 22.0
		var p := Vector2(x0 + f * 124.0, 106.0 - sin(f * PI) * rise)
		var head := Vector2(124.0, -cos(f * PI) * PI * rise).angle()
		_skywhale(p, head, s)
		for side in [0.0, 1.0]:
			# cloud thrown up where it breaks out, and where it goes back under
			var since: float = ph - side * 3.8
			if since > 0.0 and since < 1.6:
				for k in 10:
					var q := Vector2(x0 + 12.0 + side * 102.0 + (k - 4.5) * 5.0 * (0.5 + since), 92.0 - since * (34.0 - absf(k - 4.5) * 4.0) * s + since * since * 24.0)
					draw_circle(q, (4.0 - since * 1.6) * s + 1.0, Color(1, 0.94, 0.88, 1.0 - since / 1.6))
	# nearer rollers, heaving
	for r in 2:
		var ry := 93.0 + r * 8.0
		var lit := Color("#f8dccc") if r == 0 else Color("#fcece0")
		var shade := Color("#dcb0b4") if r == 0 else Color("#e4c0c0")
		for i in 13:
			var cx := fmod(i * 25.0 + r * 11.0 + t * (3.0 + r * 2.5), W + 50.0) - 25.0
			var cy := ry + sin(t * 0.9 + i * 1.1 + r) * 2.0
			_ellipse(Vector2(cx, cy + 2), 18.0, 7.0, shade)
			_ellipse(Vector2(cx - 1, cy), 17.0, 6.0, lit)
	# the cloud deck under our feet: soft, pillowed, gold on its crests
	draw_rect(Rect2(-8, 106, W + 16, 74), Color("#f4dcd8"))
	for r in 6:
		var y := 110.0 + r * 13.0
		var tone := Color("#fff4ea").lerp(Color("#d8bcd0"), r / 7.0)
		for i in 10:
			var cx := fmod(i * 32.0 + r * 15.0 + t * (1.2 + r * 0.5), W + 64.0) - 32.0
			_ellipse(Vector2(cx, y + 3 + sin(t * 0.6 + i + r) * 0.8), 23.0, 7.5, tone.darkened(0.08))
			_ellipse(Vector2(cx - 1, y + sin(t * 0.6 + i + r) * 0.8), 22.0, 6.5, tone)
	draw_rect(Rect2(-8, 178, W + 16, 10), Color("#d8bcd0"))
	# wisps torn off by the wind
	for i in 8:
		var wx := fmod(i * 41.0 + t * (14.0 + i % 3 * 5.0), W + 60.0) - 30.0
		_ellipse(Vector2(wx, 108.0 + float((i * 19) % 62)), 14.0, 1.5, Color(1, 1, 1, 0.5))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.45, 0.25, 0.4, 0.12))


# ---- sea outcropping: black rocks in a gale, breakers bursting against them

func _seastack(x: float, base: float, w: float, h: float) -> void:
	_poly([Vector2(x - w, base), Vector2(x - w * 0.72, base - h * 0.55), Vector2(x - w * 0.5, base - h * 0.94), Vector2(x + w * 0.1, base - h), Vector2(x + w * 0.6, base - h * 0.86), Vector2(x + w * 0.74, base - h * 0.4), Vector2(x + w, base)], Color("#3c4450"))
	_poly([Vector2(x - w * 0.72, base - h * 0.55), Vector2(x - w * 0.5, base - h * 0.94), Vector2(x + w * 0.1, base - h), Vector2(x - w * 0.2, base - h * 0.5), Vector2(x - w * 0.3, base), Vector2(x - w, base)], Color("#566070"))
	for k in 3:
		draw_rect(Rect2(x - w * 0.4, base - h * (0.3 + k * 0.2), w * 0.8, 1), Color("#2c323e"))
	_ellipse(Vector2(x, base - h * 0.97), w * 0.5, 2.0, Color("#6c7c54"))


## A breaker bursting on rock: f 0..1 is how far through its burst it is.
func _spray(x: float, base: float, size: float, f: float) -> void:
	if f <= 0.0 or f >= 1.0:
		return
	for k in 46:
		var a := (fmod(k * 0.7549, 1.0) - 0.5) * 1.9
		var sp := size * (0.30 + fmod(k * 0.5698, 1.0) * 0.90)
		var p := Vector2(x + sin(a) * sp * 1.1 * f * 1.6, base - cos(a) * sp * (f * 3.1 - f * f * 3.1))
		var r := (4.5 - f * 3.5) * (0.5 + fmod(k * 0.271, 1.0)) * size / 46.0
		if p.y <= base:
			draw_circle(p, maxf(r, 0.6), Color(0.93, 0.97, 1.0, 0.9 * (1.0 - f * 0.8)))


func _bg_searock() -> void:
	_sky(["#39424e", "#444e5a", "#505c66", "#5e6a72", "#6e7a7e", "#808c8a", "#98a096", "#b4b4a0"])
	# low racing cloud, with one torn gap letting the sun through
	if look == "day":
		_poly([Vector2(176, 20), Vector2(192, 20), Vector2(226, 78), Vector2(170, 78)], Color(1, 0.95, 0.72, 0.16))
		_poly([Vector2(184, 20), Vector2(190, 20), Vector2(206, 78), Vector2(186, 78)], Color(1, 0.95, 0.72, 0.16))
	# (the other looks come after the storm has blown over)
	for i in (11 if look == "day" else 0):
		var cx := fmod(i * 37.0 + t * (9.0 + i % 3 * 3.0), W + 120.0) - 60.0
		_ellipse(Vector2(cx, 19 + (i * 7) % 18), 36.0, 6.0, Color("#39424e") if i % 2 else Color("#4c5662"))
	# the open sea, rank on rank of whitecaps
	for r in 6:
		var y := 74.0 + r * 5.0
		var sea := Color("#4c6c74").lerp(Color("#234450"), r / 5.0)
		draw_rect(Rect2(-8, y, W + 16, 106 - y), sea)
		for x in range(-8, W + 8, 4):
			var sw := sin(x * (0.10 - r * 0.009) + t * (1.1 + r * 0.16) + r * 1.9)
			draw_rect(Rect2(x, roundf(y - sw * (0.8 + r * 0.4)), 4, 3), sea)
			if sw > 0.78:
				draw_rect(Rect2(x, roundf(y - sw * (0.8 + r * 0.4)), 4, 1), Color("#d8e8e8"))
	if look == "day":
		_ellipse(Vector2(198, 80), 30.0, 2.0, Color(1, 0.96, 0.76, 0.35))
	_light_path(76.0, 16)
	# sea stacks, one worn through into an arch
	_seastack(30.0, 92.0, 17.0, 50.0)
	_seastack(60.0, 94.0, 9.0, 24.0)
	_seastack(236.0, 94.0, 13.0, 40.0)
	_poly([Vector2(146, 90), Vector2(149, 62), Vector2(158, 50), Vector2(180, 47), Vector2(197, 53), Vector2(206, 72), Vector2(209, 90), Vector2(192, 90), Vector2(189, 74), Vector2(182, 65), Vector2(172, 64), Vector2(165, 72), Vector2(163, 90)], Color("#454e5a"))
	_poly([Vector2(146, 90), Vector2(149, 62), Vector2(158, 50), Vector2(180, 47), Vector2(172, 56), Vector2(160, 62), Vector2(155, 90)], Color("#5e6878"))
	_ellipse(Vector2(178, 49), 14.0, 2.0, Color("#6c7c54"))
	for fx in [[30.0, 92.0, 19.0], [60.0, 94.0, 11.0], [154.0, 90.0, 11.0], [200.0, 90.0, 11.0], [236.0, 94.0, 15.0]]:
		_ellipse(Vector2(fx[0], fx[1]), fx[2] + sin(t * 1.6 + fx[0]) * 2.0, 2.0, Color("#e4f0f0"))
	# gulls hanging in the wind
	for i in (0 if look == "night" else 4):
		var g := Vector2(80 + i * 26 + sin(t * 0.7 + i * 1.6) * 14.0, 40 + (i * 11) % 18 + cos(t * 1.1 + i) * 4.0).round()
		var wf := roundf(sin(t * 2.4 + i * 2.0) * 1.4)
		for side in [-1.0, 1.0]:
			_pxline(g, g + Vector2(side * 3, -1 - wf), Color("#f0f4f4"))
			_pxline(g + Vector2(side * 3, -1 - wf), g + Vector2(side * 6, 0), Color("#b4c0c4"))
	# breakers bursting on the seaward edge of our rock, turn and turn about
	_spray(60.0, 104.0, 34.0, fmod(t, 3.7) / 1.5)
	_spray(206.0, 104.0, 38.0, fmod(t + 1.9, 4.3) / 1.6)
	var big := fmod(t + 0.8, 7.9) / 2.2
	_spray(128.0, 106.0, 60.0, big)
	# the rock itself, wet and black, its edge broken
	_floor([["#4a505a", 6], ["#444a54", 8], ["#3e444e", 10], ["#383e48", 12], ["#323842", 14], ["#2c323c", 30]])
	for i in 18:
		var ex := -10.0 + i * 16.0
		var eh := 3.0 + float((i * 7) % 6)
		_poly([Vector2(ex, 102), Vector2(ex + 3, 102 - eh), Vector2(ex + 11, 101 - eh * 0.8), Vector2(ex + 17, 102)], Color("#4a505a"))
		draw_rect(Rect2(ex + 3, 102 - eh, 8, 1), Color("#8a96a4"))
	for i in 16:
		var rx := float((i * 83) % W)
		var ry := 108.0 + float((i * 37) % 66)
		_poly([Vector2(rx, ry), Vector2(rx + 5, ry - 2), Vector2(rx + 16, ry - 1), Vector2(rx + 20, ry + 2)], Color("#545c68"))
		draw_rect(Rect2(rx + 5, ry - 2, 8, 1), Color("#7c8896"))
	# white water sheeting back off the rock after the big ones
	var wash := clampf(big, 0.0, 1.0) * (1.0 - smoothstep(1.2, 2.6, big))
	for i in 5:
		var fp := Vector2(70.0 + i * 30.0, 105.0 + (i % 2) * 4.0 + wash * 5.0)
		_ellipse(fp, 24.0, 3.5, Color(0.88, 0.95, 0.98, 0.35 * wash))
		for k in 9:
			draw_rect(Rect2(roundf(fp.x - 20.0 + k * 5.0), roundf(fp.y + sin(k * 1.9 + i) * 2.5), 3, 1), Color(1, 1, 1, 0.8 * wash))
	# tide pools: sky in them, a starfish, anemones, rings from the spray
	for tp in [[44.0, 124.0, 20.0], [212.0, 118.0, 24.0], [140.0, 170.0, 26.0]]:
		var c := Vector2(tp[0], tp[1])
		var r: float = tp[2]
		_ellipse(c, r + 2.0, r * 0.24 + 1.5, Color("#262c36"))
		_ellipse(c, r, r * 0.24, Color("#5c8488"))
		_ellipse(c + Vector2(-r * 0.2, -1), r * 0.5, r * 0.08, Color("#a4c0bc"))
		var f := fmod(t * 0.7 + c.x * 0.1, 1.0)
		draw_arc(c + Vector2(r * 0.3, 1), 1.0 + f * 5.0, 0.0, TAU, 10, Color(0.9, 1, 1, 0.5 * (1.0 - f)), 1.0)
	for k in 5:
		var a := TAU * k / 5.0 - PI * 0.5
		draw_line(Vector2(70, 121), Vector2(70 + cos(a) * 5.0, 121 + sin(a) * 2.8), Color("#e07848"), 2.0)
	for k in 3:
		_ellipse(Vector2(184 + k * 5, 121 + k % 2), 2.2, 1.5, Color("#c84a6c"))
	# rain driven flat by the gale
	for i in (34 if look == "day" else 0):
		var rx := fmod(i * 53.0 + t * 210.0, W + 40.0) - 20.0
		var ry := fmod(i * 37.0 + t * 260.0, 190.0)
		_pxline(Vector2(rx, ry), Vector2(rx + 4, ry + 5), Color(0.85, 0.92, 0.96, 0.28))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0, 0.02, 0.05, 0.18))


# ---- favela: painted houses stacked up the hillside at golden hour, kites over the rooftops

## One house of bare brick or bright render, seen from across the valley.
func _shack(x: float, base: float, w: float, h: float, i: int) -> void:
	var paints := [Color("#e8734a"), Color("#4aa8b8"), Color("#f0c048"), Color("#b4583c"), Color("#78b86a"), Color("#d8688c"), Color("#b4583c"), Color("#5c80c4"), Color("#ece0c8")]
	var c: Color = paints[(i * 5 + int(x)) % paints.size()]
	draw_rect(Rect2(x, base - h, w, h), c)
	draw_rect(Rect2(x + w - 3, base - h, 3, h), c.darkened(0.22))
	if c == paints[3]:
		for r in int(h / 3.0):
			draw_rect(Rect2(x, base - h + r * 3, w, 1), Color("#8e4430"))
	draw_rect(Rect2(x - 1, base - h - 1, w + 2, 2), Color("#a89888"))
	var lit := sin(i * 7.3) > 0.1
	var wc := Color("#ffe08a") if lit and look == "day" else Color("#40485c")
	_window_pane(Rect2(x + 3, base - h + 4, 4, 4), wc, i * 3 + 1)
	if w > 15.0:
		_window_pane(Rect2(x + 10, base - h + 4, 4, 4), wc if i % 2 == 0 else Color("#40485c"), i * 7 + 2)
	draw_rect(Rect2(x + w * 0.5 - 1, base - 6, 4, 6), Color("#5a3a30"))
	match i % 5:
		0:
			# the blue water tank on the slab
			draw_rect(Rect2(x + 3, base - h - 6, 8, 5), Color("#3a7ad0"))
			draw_rect(Rect2(x + 2, base - h - 7, 10, 2), Color("#5c9ae8"))
		2:
			draw_circle(Vector2(x + w - 5, base - h - 4), 2.5, Color("#d8d8dc"))
			draw_rect(Rect2(x + w - 5, base - h - 2, 1, 2), Color("#70747c"))
		3:
			draw_rect(Rect2(x + 4, base - h - 7, 1, 6), Color("#70747c"))
			draw_rect(Rect2(x + 2, base - h - 7, 5, 1), Color("#70747c"))
		4:
			for k in 3:
				draw_rect(Rect2(x + 2 + k * 4, base - h - 5 + roundf(sin(t * 2.0 + i + k) * 0.6), 3, 4), [Color("#f4f4f0"), Color("#e84858"), Color("#58a8e0")][k])
			draw_rect(Rect2(x + 1, base - h - 6, 13, 1), Color("#70747c"))


## A diamond kite on its string, tail streaming.
func _kite(x: float, y: float, hand: Vector2, a: Color, b: Color, ph: float) -> void:
	var k := Vector2(x + sin(t * 0.9 + ph) * 12.0, y + sin(t * 1.7 + ph * 2.0) * 5.0)
	var tilt := sin(t * 0.9 + ph + 0.8) * 0.35
	var prev := hand
	for j in range(1, 13):
		var f := j / 12.0
		var p := hand.lerp(k, f) + Vector2(0, sin(f * PI) * 9.0)
		_pxline(prev, p, Color(1, 1, 1, 0.45))
		prev = p
	var pts: Array = []
	for d in [Vector2(0, -6), Vector2(5, 0), Vector2(0, 6), Vector2(-5, 0)]:
		pts.append(k + (d as Vector2).rotated(tilt))
	_poly([pts[0], pts[1], pts[2], pts[3]], a)
	_poly([pts[0], pts[1], k], b)
	_poly([pts[2], pts[3], k], b)
	for j in 7:
		var q := k + Vector2(sin(t * 4.0 - j * 0.7 + ph) * (1.0 + j * 0.5) - tilt * 8.0, 7 + j * 2.5)
		draw_rect(Rect2(roundf(q.x), roundf(q.y), 2, 2), a if j % 2 == 0 else b)


func _bg_favela() -> void:
	_sky(["#4470b4", "#6a88bc", "#94a0bc", "#bcb0b0", "#dcbc9c", "#f0c488", "#f8cc7c", "#fcd884"])
	if look == "day":
		draw_circle(Vector2(150, 64), 28.0, Color(1, 0.9, 0.55, 0.22))
		draw_circle(Vector2(150, 64), 11.0, Color("#fff4c4"))
	# the bay and its humped granite hills
	draw_rect(Rect2(60, 76, 130, 26), Color("#e0b88c") if _fair() else Color("#7c94b4"))
	for i in 9:
		draw_rect(Rect2(126 + (i * 13) % 46, 78 + i * 2, 8 + i % 4 * 3, 1), Color("#fff0c0"))
	_poly([Vector2(82, 78), Vector2(90, 70), Vector2(95, 56), Vector2(101, 48), Vector2(108, 47), Vector2(114, 53), Vector2(118, 66), Vector2(126, 78)], Color("#8c84a0"))
	_poly([Vector2(108, 47), Vector2(114, 53), Vector2(118, 66), Vector2(126, 78), Vector2(108, 78)], Color("#a4949c"))
	_poly([Vector2(118, 78), Vector2(130, 70), Vector2(142, 73), Vector2(160, 78)], Color("#988ca0"))
	# the two hillsides, green at the crown
	_poly([Vector2(-8, 102), Vector2(-8, 26), Vector2(14, 24), Vector2(40, 34), Vector2(66, 54), Vector2(88, 80), Vector2(100, 102)], Color("#4c7c4c"))
	_poly([Vector2(264, 102), Vector2(264, 24), Vector2(236, 28), Vector2(210, 44), Vector2(186, 66), Vector2(170, 84), Vector2(158, 102)], Color("#447248"))
	for i in 12:
		draw_circle(Vector2(-4 + i * 5, 27 + absf(i - 3) * 2.2), 5.0, Color("#5c9054") if i % 2 == 0 else Color("#3e6c44"))
		draw_circle(Vector2(260 - i * 5, 29 + absf(i - 3) * 2.4), 5.0, Color("#548a50") if i % 2 == 0 else Color("#3a6640"))
	# houses on houses, each row standing on the last
	var n := 0
	for r in 5:
		var base := 48.0 + r * 13.0
		var reach := 30.0 + r * 16.0
		var x := -10.0 + (r % 2) * 5.0
		while x < reach:
			var w := 14.0 + float((n * 7) % 6)
			_shack(x, base + float((n * 3) % 4), w, 13.0 + float((n * 5) % 5), n)
			x += w + 1.0
			n += 1
		x = 266.0 - (r % 2) * 6.0
		while x > 254.0 - reach + 14.0:
			var w := 14.0 + float((n * 11) % 6)
			x -= w + 1.0
			_shack(x, base + float((n * 3) % 4), w, 13.0 + float((n * 7) % 5), n)
			n += 1
	# the long stair climbing between them
	for k in 13:
		draw_rect(Rect2(50 - k * 2.2 + (k / 4 % 2) * 4, 99 - k * 4, 9, 3), Color("#d0c4b0"))
		draw_rect(Rect2(50 - k * 2.2 + (k / 4 % 2) * 4, 101 - k * 4, 9, 1), Color("#8e8274"))
	# street poles, and the tangle of wires between
	for px in [74.0, 188.0]:
		draw_rect(Rect2(px, 46, 2, 56), Color("#6c6058"))
		draw_rect(Rect2(px - 5, 49, 12, 2), Color("#6c6058"))
		draw_rect(Rect2(px + 3, 52, 4, 6), Color("#8c8884"))
	for k in 3:
		var prev := Vector2(74, 49 + k)
		for j in range(1, 17):
			var f := j / 16.0
			var p := Vector2(74 + f * 114.0, 49 + k + sin(f * PI) * (5.0 + k * 4.0))
			_pxline(prev, p, Color(0.30, 0.26, 0.30, 1.0 - k * 0.28))
			prev = p
	# birds sat along the top wire
	for k in (4 if _fair() else 0):
		var f := 0.28 + k * 0.09
		var bp := Vector2(74 + f * 114.0, 47 + sin(f * PI) * 5.0).round()
		draw_rect(Rect2(bp.x, bp.y - 1, 3, 3), Color("#3a343c"))
		draw_rect(Rect2(bp.x + (3 if sin(t * 0.8 + k * 2.0) > 0.0 else -1), bp.y - 1, 1, 1), Color("#3a343c"))
	# kites duelling over the roofs
	if _fair():
		_kite(104.0, 32.0, Vector2(30, 60), Color("#e83a48"), Color("#fff0e0"), 0.0)
		_kite(158.0, 36.0, Vector2(226, 62), Color("#28a060"), Color("#f8d838"), 2.2)
		_kite(200.0, 28.0, Vector2(250, 48), Color("#4070e0"), Color("#f8f8f0"), 4.1)
	# the back wall of our rooftop, a mural painted along it
	draw_rect(Rect2(-8, 88, W + 16, 13), Color("#e8dcc4"))
	draw_rect(Rect2(-8, 86, W + 16, 2), Color("#b4a894"))
	for k in 17:
		# a rolling wave pattern, with suns riding over it
		var mx := -8.0 + k * 16.0
		_dome(Vector2(mx + 8, 101), 8.0, 7.0, Color("#2c90a8") if k % 2 == 0 else Color("#28a878"))
		_dome(Vector2(mx + 8, 101), 4.5, 4.0, Color("#e8dcc4"))
		if k % 4 == 1:
			draw_circle(Vector2(mx + 8, 92), 2.5, Color("#f0a830"))
	for k in 5:
		# bare rebar, waiting for the next floor
		for j in 2:
			draw_rect(Rect2(2 + k * 62 + j * 3, 78 - j, 1, 9), Color("#9a5a40"))
	# strings of paper flags over the terrace
	var flags := [Color("#28a060"), Color("#f8d838"), Color("#4070e0"), Color("#f4f4f0"), Color("#e83a48")]
	for s in 2:
		for k in 25:
			var f := k / 24.0
			var p := Vector2(-6 + f * 268.0, 64 + s * 8 + sin(f * PI * 2.0 - PI * 0.5 + s) * 4.0 + 4.0)
			draw_rect(Rect2(p.x, p.y, 11, 1), Color("#e8e0d0"))
			var sw := sin(t * 3.0 + k * 0.8 + s) * 1.0
			var fc: Color = flags[(k + s * 2) % 5]
			_poly([p + Vector2(2, 1), p + Vector2(8, 1), p + Vector2(8 + sw, 8), p + Vector2(5 + sw, 6), p + Vector2(2 + sw, 8)], fc)
	if look == "night":
		# bulbs strung along the flag lines
		for k in 21:
			var f := k / 20.0
			var p := Vector2(-6 + f * 268.0, 72 + sin(f * PI * 2.0 - PI * 0.5 + 1.0) * 4.0 + 5.0).round()
			var bulb: Color = [Color("#ffd870"), Color("#ff8a70"), Color("#8ad8ff")][k % 3]
			draw_circle(p, 5.0, _em(Color(bulb, 0.14)))
			draw_rect(Rect2(p.x - 1, p.y - 1, 2, 2), _em(bulb))
	# the concrete slab, a football pitch chalked on it
	_floor([["#c4b4a0", 6], ["#bcac98", 8], ["#b4a490", 10], ["#ac9c88", 12], ["#a49480", 14], ["#9c8c78", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#8c7c6c"))
	var chalk := Color(1, 1, 0.95, 0.55)
	draw_rect(Rect2(-8, 112, W + 16, 1), chalk)
	draw_rect(Rect2(-8, 172, W + 16, 2), chalk)
	draw_line(Vector2(128, 112), Vector2(128, 172), chalk, 2.0)
	for k in 32:
		var a := TAU * k / 32.0
		var b := TAU * (k + 1) / 32.0
		draw_line(Vector2(128 + cos(a) * 40.0, 141 + sin(a) * 15.0), Vector2(128 + cos(b) * 40.0, 141 + sin(b) * 15.0), chalk, 1.0)
	for i in 14:
		draw_rect(Rect2(float((i * 73) % W), 104.0 + float((i * 41) % 70), 3, 1), Color("#8c7c6c"))
	# a plastic chair, a ball, and the caramel-coloured dog who lives here
	draw_rect(Rect2(214, 94, 10, 9), Color("#f4f4f0"))
	for k in 3:
		draw_rect(Rect2(216 + k * 3, 95, 1, 6), Color("#c8c8c8"))
	draw_rect(Rect2(213, 103, 13, 2), Color("#f4f4f0"))
	draw_rect(Rect2(213, 105, 2, 7), Color("#d8d8d4"))
	draw_rect(Rect2(224, 105, 2, 7), Color("#d8d8d4"))
	draw_circle(Vector2(196, 110), 3.5, Color("#f8f8f4"))
	draw_rect(Rect2(195, 109, 2, 2), Color("#2a2a30"))
	draw_rect(Rect2(198, 111, 1, 1), Color("#2a2a30"))
	draw_rect(Rect2(193, 107, 1, 1), Color("#2a2a30"))
	var dog := Color("#c88442")
	var wag := roundf(sin(t * 11.0) * 2.0)
	draw_line(Vector2(31, 109), Vector2(25 + wag, 102), dog, 2.0)
	_poly([Vector2(29, 112), Vector2(30, 105), Vector2(36, 98), Vector2(41, 99), Vector2(42, 112)], dog)
	draw_rect(Rect2(39, 103, 3, 9), dog.lightened(0.15))
	_ellipse(Vector2(41, 95), 4.5, 4.0, dog)
	draw_rect(Rect2(43, 95, 5, 3), dog.lightened(0.2))
	draw_rect(Rect2(47, 95, 1, 1), Color("#2a1c18"))
	draw_rect(Rect2(42, 94, 1, 1), Color("#2a1c18"))
	_poly([Vector2(36, 93), Vector2(39, 91), Vector2(38, 98)], dog.darkened(0.25))
	if sin(t * 0.9) > 0.0:
		draw_rect(Rect2(45, 98, 2, 2), Color("#e87080"))
	if look == "day":
		draw_rect(Rect2(-8, -8, W + 16, 188), Color(1, 0.7, 0.3, 0.05))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.3, 0.15, 0.08, 0.14))


# ---- toy box: at the bottom of the chest, among the blocks, with a jack-in-the-box and a train

const BLOCK_LETTERS := {"A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
	"C": ["011", "100", "100", "100", "011"], "K": ["101", "110", "100", "110", "101"],
	"O": ["111", "101", "101", "101", "111"], "X": ["101", "101", "010", "101", "101"],
	"Z": ["111", "001", "010", "100", "111"]}


func _toyblock(x: float, base: float, s: float, ch: String, col: Color) -> void:
	_poly([Vector2(x, base - s), Vector2(x + 4, base - s - 4), Vector2(x + s + 4, base - s - 4), Vector2(x + s, base - s)], col.lightened(0.35))
	_poly([Vector2(x + s, base - s), Vector2(x + s + 4, base - s - 4), Vector2(x + s + 4, base - 4), Vector2(x + s, base)], col.darkened(0.35))
	draw_rect(Rect2(x, base - s, s, s), col)
	draw_rect(Rect2(x + 2, base - s + 2, s - 4, s - 4), Color("#f4e4c0"))
	var rows: Array = BLOCK_LETTERS[ch]
	var o := Vector2(x + s * 0.5 - 3, base - s * 0.5 - 5)
	for r in 5:
		for c in 3:
			if rows[r][c] == "1":
				draw_rect(Rect2(o.x + c * 2, o.y + r * 2, 2, 2), col.darkened(0.15))


func _toystar(c: Vector2, r: float, col: Color) -> void:
	var pts: Array = []
	for k in 10:
		pts.append(c + Vector2.from_angle(-PI * 0.5 + TAU * k / 10.0) * (r if k % 2 == 0 else r * 0.45))
	_poly(pts, col)


func _toycar(x: float, base: float, col: Color, engine: bool) -> void:
	if engine:
		draw_rect(Rect2(x, base - 9, 15, 6), col)
		draw_rect(Rect2(x, base - 14, 6, 11), col.darkened(0.15))
		draw_rect(Rect2(x - 1, base - 15, 8, 2), Color("#f0c840"))
		draw_rect(Rect2(x + 1, base - 12, 4, 3), Color("#bfe4f4"))
		draw_rect(Rect2(x + 11, base - 13, 3, 4), Color("#f0c840"))
		draw_rect(Rect2(x + 15, base - 6, 2, 3), Color("#f0c840"))
	else:
		draw_rect(Rect2(x, base - 8, 13, 5), col)
		draw_rect(Rect2(x, base - 8, 13, 1), col.lightened(0.35))
		draw_rect(Rect2(x + 13, base - 5, 3, 1), Color("#3a3040"))
	for k in 2:
		var wc := Vector2(x + 3 + k * 8, base - 2)
		draw_circle(wc, 2.5, Color("#3a3040"))
		draw_rect(Rect2(wc.x - 0.5 + cos(t * 8.0), wc.y - 0.5 + sin(t * 8.0), 1, 1), Color("#f4e4c0"))


func _bg_toybox() -> void:
	# the nursery, far above the open lid: papered wall, a window full of evening
	draw_rect(Rect2(-8, -8, W + 16, 60), Color("#7c90c4"))
	for i in 26:
		var sp := Vector2(float((i * 47) % (W + 8)), 4.0 + float((i * 17) % 38))
		draw_rect(Rect2(sp.x - 1, sp.y, 3, 1), Color("#a4b4dc"))
		draw_rect(Rect2(sp.x, sp.y - 1, 1, 3), Color("#a4b4dc"))
	draw_rect(Rect2(174, -8, 50, 48), Color("#e8dcc8"))
	draw_rect(Rect2(178, -8, 42, 44), Color("#f4b878"))
	draw_rect(Rect2(178, -8, 42, 26), Color("#e89880"))
	draw_rect(Rect2(198, -8, 2, 44), Color("#e8dcc8"))
	draw_rect(Rect2(178, 22, 42, 2), Color("#e8dcc8"))
	# a mobile turning overhead
	var ma := t * 0.5
	draw_line(Vector2(104, -8), Vector2(104, 22), Color("#f4ecdc"), 1.0)
	for k in 4:
		var mx := 104.0 + cos(ma + k * PI * 0.5) * 34.0
		_pxline(Vector2(104, 22), Vector2(mx, 24), Color("#f4ecdc"))
		var my := 31.0 + sin(t * 1.3 + k * 2.0) * 1.5
		draw_line(Vector2(mx, 24), Vector2(mx, my), Color("#f4ecdc"), 1.0)
		if k % 2 == 0:
			_toystar(Vector2(mx, my + 4), 5.0, Color("#f8d850"))
		else:
			draw_circle(Vector2(mx, my + 4), 4.5, Color("#f8ecb0"))
			draw_circle(Vector2(mx + 2.5, my + 3), 3.8, Color("#7c90c4"))
	# the inside of the box, painted long ago and scuffed since
	draw_rect(Rect2(-8, 44, W + 16, 58), Color("#b8604c"))
	for x in range(-8, W + 8, 32):
		draw_rect(Rect2(x, 50, 1, 50), Color("#8c4038"))
		draw_rect(Rect2(x + 1, 50, 1, 50), Color("#cc7860"))
	for k in 7:
		_toystar(Vector2(8 + k * 40, 70 + (k % 2) * 12), 7.0, Color("#dca058") if k % 2 else Color("#d88868"))
	draw_rect(Rect2(-8, 42, W + 16, 8), Color("#e0ac6c"))
	draw_rect(Rect2(-8, 42, W + 16, 2), Color("#f4cc90"))
	draw_rect(Rect2(-8, 50, W + 16, 3), Color(0.25, 0.08, 0.1, 0.35))
	# slanting light from the room
	_poly([Vector2(150, 50), Vector2(206, 50), Vector2(150, 180), Vector2(60, 180)], Color(1, 0.88, 0.6, 0.10))
	# the bear, slumped in his corner
	var nod := sin(t * 0.7) * 1.0
	var fur := Color("#b07840")
	for side in [-1.0, 1.0]:
		_ellipse(Vector2(30 + side * 15, 78), 5.0, 11.0, fur.darkened(0.15))
		draw_circle(Vector2(30 + side * 11, 46 + nod), 5.5, fur)
		draw_circle(Vector2(30 + side * 11, 46 + nod), 3.0, Color("#e0b078"))
	_ellipse(Vector2(30, 84), 17.0, 17.0, fur)
	_ellipse(Vector2(30, 86), 10.0, 11.0, Color("#d09c60"))
	draw_circle(Vector2(30, 57 + nod), 14.0, fur)
	_ellipse(Vector2(30, 62 + nod), 6.5, 5.0, Color("#e0b078"))
	_ellipse(Vector2(30, 59 + nod), 2.5, 1.8, Color("#3a2420"))
	draw_rect(Rect2(29.5, 60 + nod, 1, 4), Color("#3a2420"))
	draw_circle(Vector2(25, 54 + nod), 1.8, Color("#2a1a1c"))
	draw_rect(Rect2(25, 53 + nod, 1, 1), Color.WHITE)
	# the other eye went missing; somebody sewed on a button
	draw_circle(Vector2(35, 54 + nod), 2.6, Color("#4070b8"))
	draw_rect(Rect2(34, 53 + nod, 1, 1), Color("#d8e8f8"))
	draw_rect(Rect2(36, 54 + nod, 1, 1), Color("#d8e8f8"))
	for side in [-1.0, 1.0]:
		_poly([Vector2(30, 71), Vector2(30 + side * 8, 67), Vector2(30 + side * 8, 75)], Color("#d03c48"))
	draw_circle(Vector2(30, 71), 2.0, Color("#f06870"))
	for side in [-1.0, 1.0]:
		draw_circle(Vector2(30 + side * 12, 97), 7.0, fur.lightened(0.08))
		draw_circle(Vector2(30 + side * 12, 97), 4.0, Color("#e0b078"))
	# alphabet blocks, stacked by someone small
	_toyblock(58.0, 100.0, 19.0, "A", Color("#3c84c8"))
	_toyblock(79.0, 100.0, 19.0, "B", Color("#48a860"))
	_toyblock(68.0, 81.0, 18.0, "C", Color("#e0a030"))
	_toyblock(232.0, 100.0, 22.0, "O", Color("#9858b8"))
	_toyblock(236.0, 78.0, 18.0, "X", Color("#d84850"))
	# tin soldiers on parade, dipping their muskets in turn
	for k in 4:
		var sx := 162.0 + k * 10.0
		var dip := maxf(sin(t * 2.0 - k * 0.7), 0.0) * 2.0
		draw_rect(Rect2(sx - 3, 98, 7, 2), Color("#3c7c48"))
		draw_rect(Rect2(sx - 2, 90, 2, 8), Color("#28305c"))
		draw_rect(Rect2(sx + 1, 90, 2, 8), Color("#28305c"))
		draw_rect(Rect2(sx - 2, 82, 5, 8), Color("#d03c40"))
		draw_rect(Rect2(sx - 2, 85, 5, 1), Color("#f4ecdc"))
		draw_rect(Rect2(sx - 1, 78, 3, 4), Color("#f0c8a0"))
		draw_rect(Rect2(sx - 2, 73, 5, 5), Color("#20202c"))
		draw_rect(Rect2(sx, 72, 1, 2), Color("#f0c840"))
		draw_rect(Rect2(sx + 4, 76 + dip, 1, 14), Color("#8a6038"))
		draw_rect(Rect2(sx + 4, 73 + dip, 1, 3), Color("#d8dce8"))
	# the clockwork robot, marching on the spot until its spring runs down
	var wind := fmod(t, 12.0)
	var pace := clampf(1.0 - wind / 10.0, 0.0, 1.0)
	var sway := sin(wind * 9.0 - wind * wind * 0.4) * 1.6 * ceilf(pace)
	var rx := 130.0 + sway * 0.5
	draw_rect(Rect2(rx - 6, 92 - maxf(sway, 0.0), 5, 8), Color("#68788c"))
	draw_rect(Rect2(rx + 2, 92 + minf(sway, 0.0), 5, 8), Color("#68788c"))
	var key := absf(cos(wind * 4.0 * pace)) * 5.0 + 1.0
	draw_rect(Rect2(rx + 9, 81, 4, 2), Color("#c89a3c"))
	draw_rect(Rect2(rx + 12, 82 - key, 2, key * 2.0), Color("#f0c840"))
	draw_rect(Rect2(rx - 9, 73, 19, 19), Color("#8ca0b4"))
	draw_rect(Rect2(rx - 9, 73, 19, 2), Color("#c4d4e0"))
	draw_rect(Rect2(rx - 5, 78, 11, 8), Color("#40506a"))
	for k in 3:
		draw_rect(Rect2(rx - 3 + k * 3, 80 + k % 2 * 2, 2, 2), [Color("#f05048"), Color("#f8d850"), Color("#58d878")][int(fmod(t * 3.0 + k, 3.0))])
	draw_rect(Rect2(rx - 12, 76 + sway, 3, 12), Color("#68788c"))
	draw_rect(Rect2(rx + 10, 76 - sway, 3, 12), Color("#68788c"))
	draw_rect(Rect2(rx - 6, 61, 13, 11), Color("#a4b8c8"))
	draw_rect(Rect2(rx - 6, 61, 13, 1), Color("#dce8f0"))
	draw_rect(Rect2(rx - 4, 64, 3, 3), Color("#f8d850") if pace > 0.0 else Color("#6c6040"))
	draw_rect(Rect2(rx + 2, 64, 3, 3), Color("#f8d850") if pace > 0.0 else Color("#6c6040"))
	draw_rect(Rect2(rx - 3, 69, 7, 1), Color("#40506a"))
	draw_rect(Rect2(rx, 56, 1, 5), Color("#68788c"))
	draw_circle(Vector2(rx + 0.5, 55), 2.0, Color("#f05048"))
	# jack: the crank turns, the lid quivers, and then
	var jc := fmod(t + 3.0, 9.0)
	var up := 0.0
	if jc > 5.0:
		up = (1.0 - exp(-(jc - 5.0) * 7.0) * cos((jc - 5.0) * 15.0)) * (1.0 - smoothstep(8.0, 8.8, jc))
	var jx := 215.0
	if up > 0.02:
		var lean := sin(t * 5.0) * 4.0 * up
		var hy := 76.0 - up * 24.0
		for k in 9:
			var f := k / 8.0
			_ellipse(Vector2(jx + lean * f, lerpf(80.0, hy + 8.0, f)), 5.0, 1.6, Color("#f4ecdc") if k % 2 else Color("#4888d0"))
		var jh := Vector2(jx + lean, hy)
		for side in [-1.0, 1.0]:
			_poly([jh + Vector2(side * 2, -5), jh + Vector2(side * 14, -11 + sin(t * 9.0) * 2.0), jh + Vector2(side * 7, 1)], Color("#d84850") if side < 0.0 else Color("#48a860"))
			draw_circle(jh + Vector2(side * 14, -10 + sin(t * 9.0) * 2.0), 2.0, Color("#f8d850"))
		draw_circle(jh, 7.5, Color("#fdeee0"))
		draw_rect(Rect2(jh.x - 4, jh.y - 3, 2, 3), Color("#2a1a2c"))
		draw_rect(Rect2(jh.x + 3, jh.y - 3, 2, 3), Color("#2a1a2c"))
		draw_circle(jh + Vector2(0.5, 0.5), 2.0, Color("#e83c48"))
		draw_arc(jh + Vector2(0.5, 1), 4.5, 0.3, PI - 0.3, 8, Color("#e83c48"), 1.0)
	var rattle := sin(t * 40.0) * 0.8 if jc > 4.0 and jc < 5.0 else 0.0
	draw_rect(Rect2(jx - 13, 80, 26, 20), Color("#e0a030"))
	_poly([Vector2(jx, 81), Vector2(jx + 12, 90), Vector2(jx, 99), Vector2(jx - 12, 90)], Color("#d84850"))
	_toystar(Vector2(jx, 90), 5.0, Color("#f8ecb0"))
	draw_rect(Rect2(jx - 13, 80, 26, 2), Color("#f8d070"))
	if up > 0.02:
		draw_line(Vector2(jx - 13, 80), Vector2(jx - 24, 72), Color("#b87820"), 3.0)
	else:
		draw_rect(Rect2(jx - 14, 77 + rattle, 28, 3), Color("#b87820"))
	var ca := minf(jc, 5.0) * 4.0
	var cp := Vector2(jx + 15, 90) + Vector2.from_angle(ca) * 4.0
	draw_line(Vector2(jx + 13, 90), Vector2(jx + 15, 90), Color("#d8dce8"), 2.0)
	draw_line(Vector2(jx + 15, 90), cp, Color("#d8dce8"), 1.0)
	draw_circle(cp, 1.5, Color("#d84850"))
	# the bottom of the box: bare boards
	_floor([["#d8a064", 6], ["#d09a5e", 8], ["#c89258", 10], ["#be8a52", 12], ["#b4804a", 14], ["#aa7644", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#8c5030"))
	for k in range(-7, 8):
		_pxline(Vector2(128 + k * 22, 102), Vector2(128 + k * 44, 180), Color("#9c683c"))
	# the train, round and round
	draw_rect(Rect2(-8, 110, W + 16, 1), Color("#8890a0"))
	for x in range(-8, W + 8, 7):
		draw_rect(Rect2(x, 111, 3, 2), Color("#7c5030"))
	var tx := fmod(t * 30.0, W + 190.0) - 30.0
	_toycar(tx, 111.0, Color("#d03c40"), true)
	for k in 3:
		_toycar(tx - 17.0 - k * 16.0, 111.0, [Color("#3c84c8"), Color("#48a860"), Color("#e0a030")][k], false)
		# each wagon with its load
		var wx := tx - 11.0 - k * 16.0
		if k == 0:
			draw_circle(Vector2(wx, 101), 3.0, Color("#f06870"))
		elif k == 1:
			_toystar(Vector2(wx, 100), 4.0, Color("#f8d850"))
		else:
			draw_rect(Rect2(wx - 4, 100, 3, 3), Color("#9858b8"))
			draw_rect(Rect2(wx, 99, 4, 4), Color("#40b0b0"))
	for k in 4:
		var pf := fmod(t * 1.1 + k * 0.25, 1.0)
		draw_circle(Vector2(tx + 12 - pf * 24.0, 96 - pf * 16.0), 1.5 + pf * 3.0, Color(1, 1, 1, 0.65 * (1.0 - pf)))
	# a humming top wandering over the boards
	var tp := Vector2(128 + sin(t * 0.5) * 14.0, 127 + cos(t * 0.8) * 3.0)
	var tilt := sin(t * 6.0) * 1.5
	_ellipse(tp + Vector2(0, 1), 6.0, 1.5, Color(0.2, 0.1, 0.05, 0.3))
	_poly([tp, tp + Vector2(-7 + tilt, -8), tp + Vector2(7 + tilt, -8)], Color("#3c84c8"))
	_ellipse(tp + Vector2(tilt, -8), 7.5, 2.5, Color("#f8d850"))
	for k in 3:
		draw_rect(Rect2(tp.x + tilt + sin(t * 11.0 + k * 2.1) * 6.0, tp.y - 9, 2, 2), Color("#d84850"))
	draw_rect(Rect2(tp.x + tilt * 1.5, tp.y - 14, 1, 5), Color("#d84850"))
	# what always ends up at the bottom: marbles, a crayon, dominoes, a jack
	for m in [[14.0, 130.0, "#48b8d8"], [23.0, 134.0, "#d84850"], [204.0, 163.0, "#48a860"], [238.0, 128.0, "#e0a030"]]:
		var mp := Vector2(m[0] + sin(t * 0.8 + m[1]) * 2.0, m[1])
		_ellipse(mp + Vector2(1, 3), 4.0, 1.0, Color(0.2, 0.1, 0.05, 0.3))
		draw_circle(mp, 3.5, Color(m[2]))
		draw_rect(Rect2(mp.x - 2, mp.y - 2, 2, 1), Color.WHITE)
	draw_line(Vector2(36, 164), Vector2(58, 159), Color("#9858b8"), 4.0)
	draw_line(Vector2(42, 162.5), Vector2(52, 160.5), Color("#f4ecdc"), 4.0)
	draw_line(Vector2(58, 159), Vector2(62, 158), Color("#9858b8"), 2.0)
	for k in 3:
		var d := Vector2(222 + k * 9, 142 + k * 4)
		draw_rect(Rect2(d.x, d.y, 8, 4), Color("#28242c"))
		draw_rect(Rect2(d.x + 4, d.y, 1, 4), Color("#f4ecdc"))
		draw_rect(Rect2(d.x + 1, d.y + 1, 1, 1), Color("#f4ecdc"))
		draw_rect(Rect2(d.x + 6, d.y + 2, 1, 1), Color("#f4ecdc"))
	for a in [0.4, 1.45, 2.5]:
		var jv := Vector2.from_angle(a) * 4.5
		_pxline(Vector2(122, 163) - jv, Vector2(122, 163) + jv, Color("#8890a0"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.35, 0.15, 0.08, 0.14))


# ---- dungeonpunk city: wizard-built towers, a lightning rail, rune signs over a wet street

## One letter of no alphabet you know, 5px wide and 7 high.
func _rune(p: Vector2, i: int, col: Color) -> void:
	draw_rect(Rect2(p.x + (i % 3) * 2, p.y, 1, 7), col)
	match i % 5:
		0:
			_pxline(p, p + Vector2(4, 4), col)
			draw_rect(Rect2(p.x, p.y + 6, 5, 1), col)
		1:
			_pxline(p + Vector2(0, 3), p + Vector2(4, 0), col)
			_pxline(p + Vector2(0, 3), p + Vector2(4, 6), col)
		2:
			draw_rect(Rect2(p.x, p.y + 1, 5, 1), col)
			draw_rect(Rect2(p.x, p.y + 4, 3, 1), col)
		3:
			_pxline(p + Vector2(0, 6), p + Vector2(4, 2), col)
			draw_rect(Rect2(p.x + 4, p.y, 1, 3), col)
		4:
			draw_rect(Rect2(p.x, p.y, 5, 1), col)
			_pxline(p + Vector2(0, 4), p + Vector2(2, 6), col)


func _punktower(x: float, w: float, top: float, col: Color, i: int) -> void:
	draw_rect(Rect2(x, top, w, 100 - top), col)
	draw_rect(Rect2(x + w - 4, top, 4, 100 - top), col.darkened(0.3))
	draw_rect(Rect2(x, top, 1, 100 - top), col.lightened(0.18))
	# setbacks, buttress fins and a spire, gothic all the way up
	draw_rect(Rect2(x - 2, top + 14, w + 4, 2), col.lightened(0.12))
	draw_rect(Rect2(x - 2, top + 36, w + 4, 2), col.lightened(0.12))
	for s in 2:
		var fx := x + s * (w - 4)
		_poly([Vector2(fx, top), Vector2(fx + 2, top - 8), Vector2(fx + 4, top)], col.darkened(0.15))
	_poly([Vector2(x + 4, top), Vector2(x + w * 0.5, top - w * 0.9), Vector2(x + w - 4, top)], col.darkened(0.2))
	for r in 7:
		for c in int((w - 6) / 5.0):
			var seed_k := i * 31 + r * 7 + c * 13
			if seed_k % 3 == 0:
				continue
			var on := sin(t * 0.25 + seed_k) > -0.5
			var wc := Color("#ffc860") if seed_k % 5 else Color("#58e8e0")
			draw_rect(Rect2(x + 4 + c * 5, top + 5 + r * 8, 2, 4), wc if on else col.darkened(0.4))


func _bg_dungeonpunk() -> void:
	_sky(["#140e2c", "#1e1440", "#2c1a52", "#402060", "#5a2a6a", "#78386c", "#984a68", "#b86460"])
	# clouds with something bottled up in them
	var flash := maxf(sin(t * 0.9) * sin(t * 2.3) * 2.0 - 1.1, 0.0)
	for i in 8:
		var cx := fmod(i * 41.0 + t * 3.0, W + 100.0) - 50.0
		_ellipse(Vector2(cx, 20 + (i * 7) % 20), 34.0, 5.0, Color(0.30 + flash * 0.4, 0.18 + flash * 0.5, 0.42 + flash * 0.5, 0.55))
	# far towers, floor on floor into the haze
	for i in 17:
		var fx := -10.0 + i * 16.5
		var ft := 46.0 + float((i * 19) % 26)
		draw_rect(Rect2(fx, ft, 13, 100 - ft), Color("#4a2c5c"))
		_poly([Vector2(fx + 2, ft), Vector2(fx + 6.5, ft - 11), Vector2(fx + 11, ft)], Color("#4a2c5c"))
		for k in 6:
			if (i + k * 3) % 4 != 0:
				draw_rect(Rect2(fx + 3 + (k % 2) * 5, ft + 4 + k * 6, 1, 2), Color("#e0a070"))
	# the arcanum: a crystal held in the air between two claws of stone
	var surge := exp(-(t - crit_at) * 1.4) if t >= crit_at else 0.0
	var cy := 42.0 + sin(t * 1.1) * 1.5
	_poly([Vector2(114, 100), Vector2(118, 62), Vector2(138, 62), Vector2(142, 100)], Color("#5c4880"))
	draw_rect(Rect2(134, 63, 4, 37), Color("#443464"))
	_poly([Vector2(118, 62), Vector2(112, 48), Vector2(114, 32), Vector2(117, 48), Vector2(123, 62)], Color("#8068a8"))
	_poly([Vector2(138, 62), Vector2(144, 48), Vector2(142, 32), Vector2(139, 48), Vector2(133, 62)], Color("#5c4880"))
	draw_rect(Rect2(127, -8, 2, cy), Color(0.4, 1, 0.95, 0.25 + surge * 0.6))
	draw_circle(Vector2(128, cy), 20.0 + surge * 14.0, Color(0.3, 0.95, 0.95, 0.10 + surge * 0.2))
	draw_circle(Vector2(128, cy), 12.0, Color(0.4, 1.0, 0.95, 0.16))
	_poly([Vector2(128, cy - 11), Vector2(133, cy - 1), Vector2(128, cy + 11), Vector2(123, cy - 1)], Color("#58e8e0"))
	_poly([Vector2(128, cy - 11), Vector2(128, cy + 11), Vector2(123, cy - 1)], Color("#c8fff8"))
	for r in 2:
		# rings of script turning about it, the near half in front
		var prev := Vector2.ZERO
		for k in 25:
			var a := TAU * k / 24.0
			var q := Vector2(128 + cos(a) * (19.0 + r * 5.0), cy + sin(a) * (4.0 + r * 1.5) + cos(a) * (3.0 if r == 0 else -4.0))
			if k > 0:
				_pxline(prev, q, Color("#e0b048"))
			prev = q
		for k in 6:
			var a := TAU * k / 6.0 + t * (0.8 if r == 0 else -0.6)
			var q := Vector2(128 + cos(a) * (19.0 + r * 5.0), cy + sin(a) * (4.0 + r * 1.5) + cos(a) * (3.0 if r == 0 else -4.0))
			draw_rect(Rect2(q.x - 1, q.y - 1, 2, 2), Color("#fff0b0"))
	for k in 5:
		draw_rect(Rect2(121 + (k % 3) * 6, 68 + k * 6, 2, 3), Color("#58e8e0") if sin(t * 2.0 + k) > 0.0 else Color("#2a6878"))
	# nearer towers
	_punktower(-4.0, 34.0, 36.0, Color("#3a2850"), 1)
	_punktower(34.0, 26.0, 52.0, Color("#443058"), 2)
	_punktower(72.0, 24.0, 60.0, Color("#352648"), 3)
	_punktower(160.0, 24.0, 56.0, Color("#443058"), 4)
	_punktower(190.0, 28.0, 46.0, Color("#352648"), 5)
	_punktower(226.0, 36.0, 34.0, Color("#3a2850"), 6)
	# sky-coaches threading between them, and an airship ringed with bound fire
	for i in 7:
		var dir := 1.0 if i % 2 == 0 else -1.0
		var sx := fmod(i * 61.0 + t * (16.0 + i * 3.0), W + 40.0) - 20.0
		if dir < 0.0:
			sx = W - sx
		var sy := 34.0 + i * 5.0 + sin(t + i) * 1.5
		draw_rect(Rect2(roundf(sx), roundf(sy), 5, 2), Color("#1c1430"))
		draw_rect(Rect2(roundf(sx) + (5 if dir > 0.0 else -1), roundf(sy), 1, 1), Color("#fff0b0"))
		draw_rect(Rect2(roundf(sx) + (-2 if dir > 0.0 else 5), roundf(sy) + 1, 2, 1), Color("#f05890"))
	var ax := W + 50.0 - fmod(t * 7.0, W + 100.0)
	var ac := Vector2(ax, 31 + sin(t * 0.7) * 1.5)
	_ellipse(ac, 20.0, 4.5, Color("#6c4030"))
	_ellipse(ac + Vector2(0, -1.5), 17.0, 2.0, Color("#a06840"))
	draw_rect(Rect2(ac.x - 6, ac.y + 4, 12, 3), Color("#3c2430"))
	for k in 12:
		var a := TAU * k / 12.0 + t * 4.0
		draw_rect(Rect2(ac.x + 4 + cos(a) * 3.0, ac.y + sin(a) * 10.0 - 1, 2, 2), Color("#ff9040") if k % 2 else Color("#ffe080"))
	# the lightning rail on its arches, a train of bolts every few seconds
	for x in range(-8, W + 8, 32):
		draw_rect(Rect2(x, 74, 5, 26), Color("#241a38"))
		draw_arc(Vector2(x + 18.5, 82), 13.0, PI, TAU, 10, Color("#241a38"), 3.0)
	draw_rect(Rect2(-8, 70, W + 16, 4), Color("#30244a"))
	draw_rect(Rect2(-8, 70, W + 16, 1), Color("#6a5488"))
	for x in range(-4, W + 8, 16):
		draw_rect(Rect2(x, 68, 2, 2), Color("#58e8e0") if fmod(t * 6.0 - x * 0.06, 4.0) < 1.0 else Color("#2a6878"))
	var lr := fmod(t, 8.0) * 110.0 - 130.0
	if lr < W + 140.0:
		for k in 4:
			var cxr := lr - k * 31.0
			draw_rect(Rect2(cxr, 58, 29, 9), Color("#5c3848") if k else Color("#744050"))
			draw_rect(Rect2(cxr, 58, 29, 1), Color("#e0b048"))
			for w in 5:
				draw_rect(Rect2(cxr + 3 + w * 5, 61, 3, 3), Color("#ffe8a0"))
			if k == 0:
				_poly([Vector2(cxr + 29, 58), Vector2(cxr + 38, 67), Vector2(cxr + 29, 67)], Color("#744050"))
				draw_circle(Vector2(cxr + 35, 64), 5.0, Color(0.6, 1, 1, 0.3))
			# it rides on the arcs, not on wheels
			for z in 2:
				var zx := cxr + 4 + z * 14
				var jag := sin(t * 60.0 + k * 3.0 + z) * 2.0
				_pxline(Vector2(zx, 67), Vector2(zx + 3 + jag, 69), Color("#e8ffff"))
				_pxline(Vector2(zx + 3 + jag, 69), Vector2(zx + 8, 67), Color("#58e8e0"))
	# shopfronts along the street, every one selling something you should not touch
	var signs := [Color("#f05890"), Color("#58e8e0"), Color("#f8c048"), Color("#90f060"), Color("#c070f8")]
	for i in 5:
		var sx := -8.0 + i * 55.0
		draw_rect(Rect2(sx, 78, 52, 22), Color("#2a1c34") if i % 2 == 0 else Color("#34203a"))
		draw_rect(Rect2(sx, 78, 52, 2), Color("#54406a"))
		var glow: Color = signs[i]
		draw_rect(Rect2(sx + 5, 88, 22, 12), Color(glow.r, glow.g, glow.b, 0.35))
		draw_rect(Rect2(sx + 5, 88, 22, 1), glow.darkened(0.3))
		# the stock in the window: flasks, a skull, an orb, wands, a familiar
		match i:
			0:
				for k in 4:
					draw_circle(Vector2(sx + 8 + k * 5, 97), 2.0, signs[k + 1])
					draw_rect(Rect2(sx + 7.5 + k * 5, 93, 1, 3), Color("#d8e0f0"))
			1:
				for k in 5:
					_pxline(Vector2(sx + 8 + k * 4, 99), Vector2(sx + 10 + k * 4, 91), Color("#c89858"))
					draw_rect(Rect2(sx + 9.5 + k * 4, 90, 1, 1), Color.WHITE)
			2:
				draw_circle(Vector2(sx + 16, 94), 3.5, Color("#f0e8d0"))
				draw_rect(Rect2(sx + 14, 93, 1, 2), Color("#2a1c34"))
				draw_rect(Rect2(sx + 17, 93, 1, 2), Color("#2a1c34"))
				draw_rect(Rect2(sx + 14, 97, 5, 2), Color("#f0e8d0"))
			3:
				draw_circle(Vector2(sx + 16, 95), 4.0, Color("#f8c8ff"))
				draw_circle(Vector2(sx + 16 + sin(t) * 1.5, 95), 1.5, Color("#803890"))
			4:
				draw_rect(Rect2(sx + 11, 94, 8, 5), Color("#14101c"))
				_poly([Vector2(sx + 11, 95), Vector2(sx + 11, 90), Vector2(sx + 14, 94)], Color("#14101c"))
				_poly([Vector2(sx + 19, 95), Vector2(sx + 19, 90), Vector2(sx + 16, 94)], Color("#14101c"))
				draw_rect(Rect2(sx + 13, 95, 1, 1), Color("#f8f048"))
				draw_rect(Rect2(sx + 16, 95, 1, 1), Color("#f8f048"))
		draw_rect(Rect2(sx + 33, 85, 11, 15), Color("#18101e"))
		draw_rect(Rect2(sx + 42, 92, 1, 1), Color("#e0b048"))
		# the sign, burning steadily except the one that never has
		var lit := i != 1 or fmod(t * 7.0, 5.0) > 0.8
		for k in 4:
			_rune(Vector2(sx + 7 + k * 8, 79), i * 3 + k * 2, glow if lit else glow.darkened(0.7))
		if lit:
			draw_rect(Rect2(sx + 4, 77, 36, 11), Color(glow.r, glow.g, glow.b, 0.13))
	# wet cobbles, with the shop lights lying in them
	_floor([["#3a3048", 6], ["#362c44", 8], ["#322840", 10], ["#2e243c", 12], ["#2a2038", 14], ["#261c34", 30]])
	draw_rect(Rect2(-8, 100, W + 16, 3), Color("#544866"))
	for r in 7:
		var y := 106.0 + r * r * 1.1 + r * 3.0
		for k in 22:
			draw_rect(Rect2(-12 + k * 13 + (r % 2) * 6, y, 9, 1), Color("#463a56"))
	for i in 5:
		var g2: Color = signs[i]
		for k in 9:
			var rw := 20.0 - k * 1.4
			draw_rect(Rect2(roundf(8 + i * 55 - rw * 0.5 + sin(t * 2.0 + k * 1.3 + i) * 2.0), 105 + k * 5, rw, 1), Color(g2.r, g2.g, g2.b, 0.30 - k * 0.028))
	# the ley main under the street, showing through its grating
	var lp := 0.6 + 0.4 * sin(t * 2.4) + surge * 0.5
	draw_rect(Rect2(-8, 156, W + 16, 7), Color("#18101e"))
	draw_rect(Rect2(-8, 158, W + 16, 3), Color(0.25, 0.85, 0.85, 0.35 + lp * 0.25))
	for k in 5:
		draw_rect(Rect2(fmod(k * 60.0 + t * 80.0, W + 30.0) - 24.0, 159, 20, 1), Color("#d8fff8"))
	for x in range(-8, W + 8, 8):
		draw_rect(Rect2(x, 156, 2, 7), Color("#544866"))
	# everbright lamps, and a steam pipe that has had enough
	for lx in [50.0, 206.0]:
		draw_rect(Rect2(lx - 1, 82, 2, 32), Color("#18101e"))
		draw_rect(Rect2(lx - 3, 112, 6, 2), Color("#18101e"))
		draw_circle(Vector2(lx, 78), 13.0, Color(1, 0.8, 0.4, 0.10))
		draw_circle(Vector2(lx, 78), 7.0, Color(1, 0.8, 0.4, 0.18))
		_poly([Vector2(lx - 3, 82), Vector2(lx - 4, 75), Vector2(lx + 4, 75), Vector2(lx + 3, 82)], Color("#ffe8a0"))
		draw_rect(Rect2(lx - 5, 74, 10, 1), Color("#e0b048"))
		_ellipse(Vector2(lx, 115), 24.0, 3.5, Color(1, 0.8, 0.4, 0.10))
	for k in 8:
		var f := fmod(t * 0.8 + k / 8.0, 1.0)
		draw_circle(Vector2(236 + sin(f * 5.0 + k) * 3.0 - f * 10.0, 118 - f * 38.0), 2.0 + f * 7.0, Color(0.8, 0.75, 0.9, 0.28 * (1.0 - f)))
	_ellipse(Vector2(236, 119), 9.0, 2.5, Color("#18101e"))
	for k in 4:
		draw_rect(Rect2(230 + k * 4, 118, 1, 3), Color("#544866"))
	# the watch: a construct at its post, eyes following the trouble
	var gx := 22.0
	var mid := 0.0
	if player != null and enemy != null:
		mid = clampf(((player.position.x + enemy.position.x) * 0.5 - 128.0) / 60.0, -1.0, 1.0)
	draw_rect(Rect2(gx - 6, 101, 5, 15), Color("#5c5468"))
	draw_rect(Rect2(gx + 2, 101, 5, 15), Color("#4c4458"))
	_poly([Vector2(gx - 10, 82), Vector2(gx + 11, 82), Vector2(gx + 7, 102), Vector2(gx - 6, 102)], Color("#7c7488"))
	draw_rect(Rect2(gx - 10, 82, 21, 2), Color("#a8a0b4"))
	draw_circle(Vector2(gx + 0.5, 91), 3.0, Color("#58e8e0"))
	draw_rect(Rect2(gx - 14, 84, 5, 17), Color("#5c5468"))
	draw_rect(Rect2(gx + 10, 84, 5, 17), Color("#4c4458"))
	draw_rect(Rect2(gx - 4, 72, 10, 9), Color("#8c8498"))
	draw_rect(Rect2(gx - 5, 71, 12, 2), Color("#e0b048"))
	draw_rect(Rect2(gx - 2 + roundf(mid), 75, 2, 2), Color("#a0fff8"))
	draw_rect(Rect2(gx + 3 + roundf(mid), 75, 2, 2), Color("#a0fff8"))
	draw_rect(Rect2(gx + 14, 70, 1, 46), Color("#c89858"))
	_poly([Vector2(gx + 12, 70), Vector2(gx + 14.5, 62), Vector2(gx + 17, 70)], Color("#d8dce8"))
	# drizzle, catching the light
	for i in 30:
		var f := fmod(i * 0.7549 + t * 1.7, 1.0)
		var dp := Vector2(float((i * 61) % (W + 30)) - f * 20.0, f * 190.0 - 10.0).round()
		draw_rect(Rect2(dp.x, dp.y, 1, 4), Color(0.7, 0.75, 1.0, 0.22))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.05, 0, 0.1, 0.16))


# ---- theater: the fight as a play, with painted sets that fly in and out and a follow spot each

func _setdressing(act: int, off: float) -> void:
	draw_set_transform(Vector2(0, off))
	match act:
		0:
			# act one: a wood near Athens, in plywood
			draw_rect(Rect2(10, 10, 236, 92), Color("#38587c"))
			draw_rect(Rect2(10, 60, 236, 42), Color("#486c88"))
			draw_line(Vector2(186, 0), Vector2(186, 36), Color("#c8b890"), 1.0)
			draw_circle(Vector2(186, 47), 10.0, Color("#f4ecc8"))
			draw_circle(Vector2(190, 44), 8.0, Color("#38587c"))
			for i in 5:
				var tx := 44.0 + i * 42.0
				var h := 44.0 + float((i * 17) % 16)
				draw_rect(Rect2(tx - 4, 100 - h, 8, h), Color("#6c4a30"))
				draw_rect(Rect2(tx + 2, 100 - h, 2, h), Color("#4c3220"))
				for j in 3:
					_ellipse(Vector2(tx, 98 - h + j * 9), 13.0 + j * 4.0, 8.0, Color("#2c6040") if j % 2 else Color("#3c7850"))
				draw_rect(Rect2(tx - 12, 98, 24, 3), Color("#a88050"))
			_poly([Vector2(30, 101), Vector2(44, 92), Vector2(66, 95), Vector2(90, 89), Vector2(120, 96), Vector2(150, 90), Vector2(190, 96), Vector2(226, 91), Vector2(226, 101)], Color("#4c8c50"))
		1:
			# act two: the tempest, worked by two stagehands and a crank
			draw_rect(Rect2(10, 10, 236, 92), Color("#506880"))
			for i in 5:
				_ellipse(Vector2(40 + i * 46, 34 + (i % 2) * 8), 26.0, 6.0, Color("#384c64"))
			if fmod(t, 4.0) < 0.5:
				draw_polyline(PackedVector2Array([Vector2(196, 24), Vector2(188, 44), Vector2(198, 46), Vector2(186, 70)]), Color("#f8e870"), 3.0)
			for r in 3:
				if r == 1:
					# the ship, on a stick
					var rock := sin(t * 1.6) * 0.14
					var c := Transform2D(rock, Vector2(120 + sin(t * 0.5) * 18.0, 82 + sin(t * 1.6 + 1.0) * 3.0))
					_poly([c * Vector2(-22, -8), c * Vector2(24, -8), c * Vector2(16, 4), c * Vector2(-15, 4)], Color("#8c5430"))
					draw_line(c * Vector2(0, -8), c * Vector2(0, -38), Color("#5c3820"), 2.0)
					_poly([c * Vector2(1, -36), c * Vector2(18, -14), c * Vector2(1, -12)], Color("#f4ecdc"))
					_poly([c * Vector2(-1, -32), c * Vector2(-13, -14), c * Vector2(-1, -12)], Color("#dcd0b8"))
					draw_line(c * Vector2(0, 4), c * Vector2(0, 30), Color("#c8b890"), 1.0)
				var wy := 78.0 + r * 8.0
				var slide := sin(t * 1.1 + r * 1.9) * 12.0
				var wc: Color = [Color("#2c5c88"), Color("#3874a0"), Color("#4c90b8")][r]
				for x in 17:
					draw_circle(Vector2(-6 + x * 18 + slide, wy + 4), 9.0, wc)
					draw_arc(Vector2(-6 + x * 18 + slide, wy + 4), 8.0, PI * 1.1, PI * 1.9, 7, Color("#d8ecf4"), 1.0)
				draw_rect(Rect2(-8, wy + 5, W + 16, 100 - wy), wc)
		2:
			# act three: fair Verona, a balcony, stars on threads
			draw_rect(Rect2(10, 10, 236, 92), Color("#241c48"))
			for i in 12:
				var sp := Vector2(34 + i * 17, 26 + (i * 23) % 34)
				draw_line(Vector2(sp.x, 0), sp, Color(0.8, 0.8, 1.0, 0.12), 1.0)
				_toystar(sp, 3.0, Color("#f8e8a0") if sin(t * 2.0 + i) > -0.6 else Color("#a89868"))
			draw_rect(Rect2(142, 34, 84, 68), Color("#b88c70"))
			draw_rect(Rect2(142, 34, 5, 68), Color("#d8ac88"))
			for x in range(142, 226, 12):
				draw_rect(Rect2(x, 29, 7, 6), Color("#b88c70"))
			for i in 14:
				draw_rect(Rect2(150 + (i * 29) % 70, 40 + (i * 13) % 56, 7, 3), Color("#a07860"))
			_pointed(182.0, 70.0, 9.0, 42.0, Color("#fcd880"))
			# the lady, or the prop of her
			var lean := roundf(sin(t * 0.8) * 1.5)
			draw_rect(Rect2(179 + lean, 58, 7, 10), Color("#d84868"))
			draw_circle(Vector2(182.5 + lean, 54), 3.5, Color("#f0c8a0"))
			draw_rect(Rect2(179 + lean, 50, 7, 3), Color("#6c3c20"))
			draw_rect(Rect2(166, 66, 34, 3), Color("#f0e0c8"))
			for k in 8:
				draw_rect(Rect2(167 + k * 4, 69, 2, 7), Color("#e0ccb0"))
			draw_rect(Rect2(164, 76, 38, 3), Color("#f0e0c8"))
			for k in 22:
				var iv := Vector2(206 + sin(k * 1.3) * 5.0, 100 - k * 3)
				draw_rect(Rect2(iv.x, iv.y, 3, 2), Color("#3c8048") if k % 2 else Color("#58a050"))
			for i in 3:
				_ellipse(Vector2(48 + i * 30, 94), 17.0, 12.0, Color("#205038") if i % 2 else Color("#2c6444"))
	draw_set_transform(Vector2.ZERO)


# which painted set hangs on the Theater stage, and the one it replaced
var set_turn := -1
var set_now := randi() % 3
var set_last := 0


func _bg_theater() -> void:
	# the back wall of the stage house, ropes and all
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#1c1418"))
	for x in range(-4, W + 8, 14):
		draw_rect(Rect2(x, -8, 1, 108), Color("#2c2024"))
	# three sets in no fixed order, never the same one twice running: one flies
	# up out of sight as the next comes down
	var turn := int(t / 14.0)
	if turn != set_turn:
		set_turn = turn
		set_last = set_now
		set_now = (set_now + 1 + randi() % 2) % 3
	var into := fmod(t, 14.0)
	if into < 1.6:
		var f := into / 1.6
		_setdressing(set_last, -112.0 * smoothstep(0.0, 0.55, f))
		_setdressing(set_now, -112.0 * (1.0 - smoothstep(0.4, 1.0, f)))
	else:
		_setdressing(set_now, 0.0)
	# the stage: boards running down to the footlights
	_floor([["#a87448", 6], ["#a06c42", 8], ["#98663e", 10], ["#906038", 12], ["#885a34", 14], ["#80542e", 30]])
	for k in range(-9, 10):
		_pxline(Vector2(128 + k * 15, 101), Vector2(128 + k * 29, 180), Color("#70462a"))
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#5c3820"))
	for k in 7:
		# marks of tape for the cast, which nobody is hitting
		var tm := Vector2(44 + k * 29, 118 + (k * 13) % 44)
		_pxline(tm, tm + Vector2(4, 4), Color("#e8d8a0"))
		_pxline(tm + Vector2(4, 0), tm + Vector2(0, 4), Color("#e8d8a0"))
	# the wings: velvet in deep folds, breathing a little
	for side in 2:
		for k in 5:
			var cx := 11.0 + k * 7.5
			var sw := sin(t * 0.7 + k * 0.8) * 1.0
			var cc: Color = [Color("#8c1c2c"), Color("#b02c3c"), Color("#741424"), Color("#a82838"), Color("#64101c")][k]
			var bot := 120.0 - k * 3.0
			var x0 := cx
			var x1 := cx + 8.0
			if side == 1:
				x0 = W - x1
				x1 = x0 + 8.0
			_poly([Vector2(x0, 20), Vector2(x1, 20), Vector2(x1 + sw, bot), Vector2(x0 + sw, bot)], cc)
			draw_rect(Rect2(x0 + sw, bot - 3, 8, 3), Color("#e0b048"))
		var tx := 48.0 if side == 0 else 208.0
		_ellipse(Vector2(tx - (14 if side == 0 else -14), 78), 17.0, 2.5, Color("#e0b048"))
		draw_rect(Rect2(tx - (30 if side == 0 else -28), 79, 2, 11), Color("#f4d078"))
	# the valance, swagged and fringed
	draw_rect(Rect2(-8, -8, W + 16, 34), Color("#8c1c2c"))
	for k in 7:
		var vx := 20.0 + k * 36.0
		_ellipse(Vector2(vx, 25), 19.0, 10.0, Color("#e0b048"))
		_ellipse(Vector2(vx, 23), 19.0, 10.0, Color("#b02c3c") if k % 2 else Color("#a02434"))
		_ellipse(Vector2(vx, 20), 14.0, 8.0, Color("#c43c4c"))
		draw_circle(Vector2(vx + 18, 27), 2.5, Color("#f4d078"))
		draw_rect(Rect2(vx + 17, 28, 2, 6), Color("#e0b048"))
	# the masks, hung where everyone can see which sort of evening it is
	var gasp := exp(-(t - crit_at) * 0.9) if t >= crit_at else 0.0
	for k in 2:
		var mc := Vector2(118 + k * 22, 32 + sin(t * 1.2 + k * PI) * 1.0)
		_ellipse(mc, 9.0, 10.0, Color("#b08428"))
		_ellipse(mc + Vector2(0, -0.5), 8.0, 9.0, Color("#fcecb0") if k == 0 else Color("#e4e8f4"))
		for e in [-3.5, 2.5]:
			if k == 0:
				draw_arc(mc + Vector2(e + 0.5, -1), 2.0, PI, TAU, 6, Color("#2c1c20"), 1.0)
			else:
				draw_rect(Rect2(mc.x + e - 0.5, mc.y - 3, 2, 3), Color("#2c1c20"))
		if gasp > 0.3:
			_ellipse(mc + Vector2(0, 4), 2.5, 3.5, Color("#2c1c20"))
		elif k == 0:
			_poly([mc + Vector2(-5, 2), mc + Vector2(5, 2), mc + Vector2(3, 6), mc + Vector2(-3, 6)], Color("#2c1c20"))
		else:
			draw_arc(mc + Vector2(0, 7), 4.0, PI * 1.1, PI * 1.9, 7, Color("#2c1c20"), 2.0)
	# gilt columns and the boxes, with a patron or two leaning out
	for side in 2:
		var px := -8.0 if side == 0 else 242.0
		draw_rect(Rect2(px, 18, 22, 162), Color("#b08428"))
		draw_rect(Rect2(px + 3, 18, 3, 162), Color("#e0b850"))
		draw_rect(Rect2(px + 10, 18, 2, 162), Color("#e0b850"))
		draw_rect(Rect2(px + 17, 18, 3, 162), Color("#7c5818"))
		for k in 2:
			var by := 58.0 + k * 44.0
			var bx := 2.0 if side == 0 else 254.0
			draw_circle(Vector2(bx, by - 10), 10.0, Color("#2c1018"))
			draw_rect(Rect2(bx - 10, by - 10, 20, 10), Color("#2c1018"))
			var hx := bx + (3.0 if side == 0 else -4.0) + sin(t * 0.6 + k * 2.0 + side) * 1.0
			draw_rect(Rect2(hx - 3, by - 7, 7, 7), [Color("#304878"), Color("#78305c"), Color("#385c40"), Color("#503878")][side * 2 + k])
			draw_circle(Vector2(hx, by - 10), 3.0, Color("#f0c8a0"))
			draw_rect(Rect2(hx - 3, by - 14, 6, 2), Color("#3c2418"))
			_ellipse(Vector2(bx, by + 3), 14.0, 5.0, Color("#e0b850"))
			_ellipse(Vector2(bx, by + 2), 12.0, 3.0, Color("#b02c3c"))
	# a follow spot on each player, swung from the gods
	var i_s := 0
	for f in [player, enemy]:
		var fx: float = f.position.x if f != null else (80.0 if i_s == 0 else 176.0)
		var from := Vector2(190 if i_s == 0 else 66, 18)
		_poly([from + Vector2(-2, 0), from + Vector2(2, 0), Vector2(fx + 25, 151), Vector2(fx - 25, 151)], Color(1, 0.95, 0.75, 0.11))
		_ellipse(Vector2(fx, 151), 27.0, 6.5, Color(1, 0.95, 0.75, 0.24))
		i_s += 1
	# motes turning in the beams
	for i in 14:
		var p := Vector2(60 + fmod(i * 41.0 + t * 3.0, 140.0), 40.0 + float((i * 29) % 100) + sin(t * 0.7 + i) * 4.0)
		draw_rect(Rect2(roundf(p.x), roundf(p.y), 1, 1), Color(1, 0.95, 0.8, 0.35 + 0.25 * sin(t * 1.5 + i)))
	# a fine blow, and the house throws flowers
	var since := t - crit_at
	if since >= 0.0 and since < 6.0:
		for i in 12:
			var f := clampf(since * 1.1 - i * 0.06, 0.0, 1.0)
			if f <= 0.0:
				continue
			var land := Vector2(46 + (i * 59) % 166, 132 + (i * 17) % 28)
			var p := Vector2(128 + (i - 6) * 26.0, 186).lerp(land, f) - Vector2(0, sin(f * PI) * 44.0)
			var fade := 1.0 - smoothstep(4.5, 6.0, since)
			draw_line(p, p + Vector2(4, 3), Color(0.25, 0.5, 0.25, fade), 1.0)
			draw_circle(p, 2.0, Color(0.9, 0.15, 0.25, fade))
			draw_rect(Rect2(p.x - 1, p.y - 1, 1, 1), Color(1, 0.6, 0.65, fade))
	# footlights in their tin shells
	for k in 9:
		var fx := 24.0 + k * 26.0
		var fl := 0.9 + 0.1 * sin(t * 13.0 + k * 2.0)
		draw_circle(Vector2(fx, 165), 13.0, Color(1, 0.85, 0.5, 0.10 * fl))
		draw_circle(Vector2(fx, 164), 2.5, Color("#fff4c8"))
		_dome(Vector2(fx, 169), 7.0, 5.0, Color("#b08428"))
		draw_rect(Rect2(fx - 7, 168, 14, 1), Color("#f4d078"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.2, 0.08, 0.05, 0.13))


# ---- escher house: stairs that only climb, a gravity for every wall, ink on paper

## A walker in a hood, feet at p, with `rot` for which way is down.
func _escherman(p: Vector2, rot: float, dir: float, ph: float, dark: bool) -> void:
	var m := Transform2D(rot, p)
	var ink := Color("#2c2a30") if dark else Color("#f4efe2")
	var rim := Color("#f4efe2") if dark else Color("#4a464c")
	var st := sin(ph) * 2.0
	draw_line(m * Vector2(0, -5), m * Vector2(st, 0), rim, 1.0)
	draw_line(m * Vector2(0, -5), m * Vector2(-st, 0), rim, 1.0)
	_poly([m * Vector2(-3, -3), m * Vector2(-2, -10), m * Vector2(2, -10), m * Vector2(3, -3)], ink)
	draw_line(m * Vector2(1.5 * dir, -9), m * Vector2(3 * dir, -5), rim, 1.0)
	draw_circle(m * Vector2(0, -12), 2.4, ink)
	draw_circle(m * Vector2(0.8 * dir, -12), 1.1, rim)


## A straight flight of `n` steps, drawn upright and turned by m.
func _escherflight(m: Transform2D, n: int, run: float, rise: float) -> void:
	for k in n:
		var x := k * run
		var y := -k * rise
		_poly([m * Vector2(x, y + 11), m * Vector2(x, y - rise), m * Vector2(x + run, y - rise), m * Vector2(x + run, y + 11 - rise)], Color("#8a857e"))
		_poly([m * Vector2(x, y - rise), m * Vector2(x + 5, y - rise - 5), m * Vector2(x + run + 5, y - rise - 5), m * Vector2(x + run, y - rise)], Color("#ece6d6"))
		_poly([m * Vector2(x, y), m * Vector2(x, y - rise), m * Vector2(x + 5, y - rise - 5), m * Vector2(x + 5, y - 5)], Color("#5c5852"))


func _bg_escher() -> void:
	# the floor: cubes, or the corners of rooms; it turns over now and then while you look
	draw_rect(Rect2(-8, 100, W + 16, 82), Color("#8f897e"))
	var flip := smoothstep(-0.25, 0.25, sin(t * 0.35))
	var lt := Color("#b4ad9e")
	var md := Color("#989185")
	var dk := Color("#7a746a")
	var top := lt.lerp(dk, flip)
	var lf := md
	var rt := dk.lerp(lt, flip)
	for r in 8:
		for c in 12:
			var p := Vector2(-8 + c * 24 + (r % 2) * 12, 100 + r * 12)
			_poly([p + Vector2(0, -8), p + Vector2(12, -4), p, p + Vector2(-12, -4)], top)
			_poly([p + Vector2(-12, -4), p, p + Vector2(0, 8), p + Vector2(-12, 4)], lf)
			_poly([p + Vector2(12, -4), p, p + Vector2(0, 8), p + Vector2(12, 4)], rt)
	# the wall is paper, hatched on the slant
	draw_rect(Rect2(-8, -8, W + 16, 108), Color("#bcb5a6"))
	for i in 17:
		var hx := -60.0 + i * 22.0
		_pxline(Vector2(hx, 99), Vector2(hx + 60, 16), Color("#b0a99a"))
	# day into night along the top: white birds flying one way, the gaps between them the other
	for i in 14:
		var bx := fmod(i * 22.0 + t * 5.0, 308.0) - 26.0
		var f := clampf(bx / W, 0.0, 1.0)
		var wb := sin(t * 3.0 + i) * 2.0
		draw_rect(Rect2(bx - 11, 18, 22, 17), Color("#e4ddcc").lerp(Color("#3a363c"), smoothstep(0.25, 0.75, f)))
		for row in 2:
			var c := Vector2(bx + row * 11 - 5, 23 + row * 8)
			var d := 1.0 if row == 0 else -1.0
			var bc := Color("#f8f3e6") if row == 0 else Color("#2c2a30")
			_poly([c + Vector2(8 * d, 0), c + Vector2(1 * d, -2), c + Vector2(-9 * d, -1), c + Vector2(-5 * d, 1), c + Vector2(1 * d, 2)], bc)
			_poly([c + Vector2(2 * d, 0), c + Vector2(-4 * d, -5 - wb), c + Vector2(-3 * d, 0)], bc)
			draw_rect(Rect2(c.x + 5 * d, c.y - 1, 1, 1), Color("#2c2a30") if row == 0 else Color("#f8f3e6"))
	draw_rect(Rect2(-8, 35, W + 16, 2), Color("#4a464c"))
	draw_rect(Rect2(-8, 37, W + 16, 1), Color("#ece6d6"))
	# arches giving on places that cannot all be next door
	for a in 2:
		var ax := 78.0 if a == 0 else 178.0
		draw_rect(Rect2(ax - 14, 54, 28, 46), Color("#5c5852"))
		_pointed(ax, 100.0, 13.0, 50.0, Color("#5c5852"))
		_pointed(ax, 100.0, 10.0, 54.0, Color("#e4ddcc") if a == 0 else Color("#2c2a30"))
		if a == 0:
			# hills seen from above
			for k in 5:
				draw_rect(Rect2(ax - 9, 72 + k * 6, 18, 3), Color("#a39c8e") if k % 2 else Color("#c8c0b0"))
			draw_circle(Vector2(ax + 3, 64), 3.0, Color("#8a857e"))
		else:
			# or the stars, from below
			for k in 9:
				draw_rect(Rect2(ax - 8 + (k * 7) % 16, 64 + (k * 11) % 32, 1, 1), Color("#f8f3e6") if sin(t * 2.0 + k) > -0.5 else Color("#8a857e"))
			draw_circle(Vector2(ax, 72), 3.5, Color("#ece6d6"))
			draw_circle(Vector2(ax + 1.5, 71), 3.0, Color("#2c2a30"))
	# left: a flight whose floor is the wall
	draw_rect(Rect2(-8, 38, 16, 62), Color("#8a857e"))
	draw_rect(Rect2(8, 38, 2, 62), Color("#ece6d6"))
	var ml := Transform2D(PI * 0.5, Vector2(10, 40))
	_escherflight(ml, 6, 9.0, 5.0)
	var lw := fmod(t * 0.35, 6.0)
	_escherman(ml * Vector2(lw * 9.0 + 4.0, -floorf(lw) * 5.0 - 7.0), PI * 0.5, 1.0, t * 7.0, true)
	# right: the same flight, seen by someone standing on the ceiling
	var mr := Transform2D(PI, Vector2(250, 40))
	_escherflight(mr, 6, 9.0, 6.0)
	var rw := fmod(t * 0.4 + 2.0, 6.0)
	_escherman(mr * Vector2(rw * 9.0 + 4.0, -floorf(rw) * 6.0 - 8.0), PI, 1.0, t * 7.0, false)
	_escherman(Vector2(244 + sin(t * 0.4) * 4.0, 100), 0.0, cos(t * 0.4), t * 5.0, true)
	# the middle: a square stair, every turn of it uphill, and back where it began
	var pos: Array = []
	var steps := [[6, Vector2(8.5, 4.25)], [2, Vector2(8.5, -4.25)], [3, Vector2(-8.5, -4.25)], [5, Vector2(-8.5, 4.25)]]
	var q := Vector2(96, 65)
	for s in steps:
		for k in s[0]:
			pos.append(q)
			q += s[1] + Vector2(0, -6 * 4.25 / 16.0)
	draw_rect(Rect2(104, 78, 48, 22), Color("#8a857e"))
	draw_rect(Rect2(140, 78, 12, 22), Color("#5c5852"))
	for k in 5:
		draw_rect(Rect2(109 + k * 8, 84, 3, 9), Color("#4a464c"))
	var order := range(16)
	order.sort_custom(func(a: int, b: int) -> bool: return pos[a].y < pos[b].y)
	var walk := fmod(t * 0.9, 1.0)
	var beat := int(t * 0.9)
	for k in order:
		var c: Vector2 = pos[k]
		_poly([c + Vector2(-8.5, 0), c + Vector2(0, 4.25), c + Vector2(0, 20), c + Vector2(-8.5, 15.75)], Color("#a39c8e"))
		_poly([c + Vector2(8.5, 0), c + Vector2(0, 4.25), c + Vector2(0, 20), c + Vector2(8.5, 15.75)], Color("#5c5852"))
		_poly([c + Vector2(-8.5, 0), c + Vector2(0, -4.25), c + Vector2(8.5, 0), c + Vector2(0, 4.25)], Color("#f4efe2") if k % 2 else Color("#d4ccba"))
		# the lip of the step
		_pxline(c + Vector2(-8, 0), c + Vector2(0, 4), Color("#4a464c"))
		_pxline(c + Vector2(0, 4), c + Vector2(8, 0), Color("#4a464c"))
		# monks on it, some always climbing, some always going down
		for w in 5:
			var up := w % 2 == 0
			var at := posmod((beat if up else -beat) + w * 3, 16)
			if at != k:
				continue
			var nx: Vector2 = pos[posmod(at + (1 if up else -1), 16)]
			var mp := c.lerp(nx, walk)
			_escherman(mp + Vector2(0, 1), 0.0, 1.0 if nx.x > c.x else -1.0, t * 8.0 + w, up)
	draw_rect(Rect2(-8, 99, W + 16, 2), Color("#4a464c"))
	# a lizard that has climbed out of the pattern, going round to climb back in
	var la := t * 0.35
	var lp := Vector2(128 + cos(la) * 100.0, 135 + sin(la) * 26.0)
	var ld := Vector2(-sin(la) * 100.0, cos(la) * 26.0).normalized()
	var ln := Vector2(-ld.y, ld.x)
	var wig := sin(t * 8.0)
	var liz := Color("#4a464c")
	draw_polyline(PackedVector2Array([lp - ld * 4, lp - ld * 9 + ln * wig * 1.5, lp - ld * 14 - ln * wig * 2.0]), liz, 2.0)
	_poly([lp + ld * 5, lp + ln * 2.5, lp - ld * 5, lp - ln * 2.5], liz)
	_poly([lp + ld * 10, lp + ld * 6 + ln * 2.0, lp + ld * 4, lp + ld * 6 - ln * 2.0], liz)
	for s in [-1.0, 1.0]:
		draw_line(lp + ld * 3, lp + ld * (5 + wig * s) + ln * s * 5.0, liz, 1.0)
		draw_line(lp - ld * 3, lp - ld * (5 + wig * s) + ln * s * 5.0, liz, 1.0)
	# one steel sphere, holding the whole room in it
	var sc := Vector2(30, 160)
	_ellipse(sc + Vector2(3, 8), 11.0, 2.5, Color(0.1, 0.1, 0.1, 0.3))
	draw_circle(sc, 10.0, Color("#4a464c"))
	draw_circle(sc, 9.0, Color("#bcb5a6"))
	_dome(sc + Vector2(0, 1), 9.0, -8.0, Color("#7a746a"))
	draw_arc(sc, 5.5, PI * 1.1, PI * 1.9, 8, Color("#f8f3e6"), 1.0)
	draw_rect(Rect2(sc.x - 2, sc.y - 2, 2, 4), Color("#2c2a30"))
	draw_rect(Rect2(sc.x + 2, sc.y - 2, 2, 4), Color("#2c2a30"))
	draw_rect(Rect2(sc.x - 5, sc.y - 6, 2, 2), Color.WHITE)
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.1, 0.1, 0.1, 0.13))


# ---- spider parlor: the hostess will see you now

## A web of `n` spokes about c, its threads sagging inward between them.
func _web(c: Vector2, r: float, n: int, a0: float, a1: float, rings: int, col: Color) -> void:
	for k in n + 1:
		var a := lerpf(a0, a1, float(k) / n)
		_pxline(c, c + Vector2.from_angle(a) * r, col)
	for j in rings:
		var rr := r * (j + 1.0) / (rings + 0.6)
		for k in n:
			var p := c + Vector2.from_angle(lerpf(a0, a1, float(k) / n)) * rr
			var q := c + Vector2.from_angle(lerpf(a0, a1, (k + 1.0) / n)) * rr
			var m := (p + q) * 0.5 + (c - (p + q) * 0.5) * 0.14
			_pxline(p, m, col)
			_pxline(m, q, col)


func _spiderling(p: Vector2, s: float, col: Color) -> void:
	for side in [-1.0, 1.0]:
		for k in 3:
			var kn := sin(t * 7.0 + k * 2.0 + side) * 0.6
			draw_line(p, p + Vector2(side * (2.5 + k * 0.5), -1.5 + k * 1.5 + kn) * s, col, 1.0)
	draw_circle(p, 1.6 * s, col)
	draw_circle(p + Vector2(0, 2) * s, 1.0 * s, col.lightened(0.2))


## A guest who accepted the invitation.
func _cocoon(x: float, top: float, y: float, s: float, ph: float) -> void:
	var kick := sin(t * 13.0) * 2.0 if fmod(t + ph, 7.0) < 0.7 else 0.0
	var sw := sin(t * 0.8 + ph) * 2.0 + kick
	var c := Vector2(x + sw, y)
	draw_line(Vector2(x, top), c + Vector2(0, -12 * s), Color("#d8d4e0"), 1.0)
	_ellipse(c + Vector2(1, 0), 7.0 * s, 14.0 * s, Color("#8c88a0"))
	_ellipse(c, 6.0 * s, 13.0 * s, Color("#d0ccdc"))
	for k in 5:
		var y0 := (-8.0 + k * 4.5) * s
		draw_line(c + Vector2(-5 * s, y0), c + Vector2(5 * s, y0 + 3 * s), Color("#a8a4b8"), 1.0)


func _bg_spiderparlor() -> void:
	# plum damask paper, peeling, over dark panelling
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#3c2444"))
	for x in range(-8, W + 8, 16):
		draw_rect(Rect2(x, 16, 7, 62), Color("#442a4e"))
		for k in 5:
			var dy := 22.0 + k * 13.0 + (x / 16 % 2) * 6.0
			_poly([Vector2(x + 11, dy - 4), Vector2(x + 14, dy), Vector2(x + 11, dy + 4), Vector2(x + 8, dy)], Color("#56345e"))
	draw_rect(Rect2(-8, 78, W + 16, 22), Color("#2c1a24"))
	draw_rect(Rect2(-8, 76, W + 16, 3), Color("#6c4438"))
	for x in range(-8, W + 8, 22):
		draw_rect(Rect2(x + 2, 82, 18, 15), Color("#3c2430"))
		draw_rect(Rect2(x + 2, 82, 18, 1), Color("#54343c"))
	# the tall window: moonlight, and the best web in the house
	draw_rect(Rect2(90, 22, 76, 60), Color("#6c4438"))
	_dome(Vector2(128, 36), 38.0, 22.0, Color("#6c4438"))
	draw_rect(Rect2(94, 34, 68, 46), Color("#405890"))
	_dome(Vector2(128, 36), 34.0, 19.0, Color("#405890"))
	draw_circle(Vector2(146, 40), 12.0, Color(0.85, 0.9, 1.0, 0.16))
	draw_circle(Vector2(146, 40), 7.5, Color("#e8ecf8"))
	for k in 5:
		_poly([Vector2(92 + k * 16, 80), Vector2(98 + k * 16, 62 + (k * 7) % 9), Vector2(106 + k * 16, 80)], Color("#283860"))
	for wx in [110.0, 144.0]:
		draw_rect(Rect2(wx, 18, 2, 62), Color("#6c4438"))
	draw_rect(Rect2(94, 56, 68, 2), Color("#6c4438"))
	draw_rect(Rect2(88, 80, 80, 3), Color("#8c5c48"))
	_web(Vector2(126, 51), 38.0, 12, 0.0, TAU, 7, Color(0.86, 0.9, 1.0, 0.60))
	# drapes in tatters, tied back with silk
	for side in [-1.0, 1.0]:
		for k in 4:
			var dx: float = 128.0 + side * (42.0 + k * 5.0)
			var end: float = 92.0 - k * 4.0 + float((k * 5) % 7)
			_poly([Vector2(dx - 3, 18), Vector2(dx + 3, 18), Vector2(dx + 3 + side * 3 + sin(t + k) * 0.8, end), Vector2(dx - 1 + side * 3, end - 6)], Color("#6c1c3c") if k % 2 else Color("#541430"))
		draw_line(Vector2(128 + side * 38, 62), Vector2(128 + side * 62, 58), Color("#d8d4e0"), 2.0)
	draw_rect(Rect2(66, 16, 124, 4), Color("#8c5c48"))
	# family portraits. The resemblance is strong
	for i in 4:
		var fp: Vector2 = [Vector2(26, 46), Vector2(56, 58), Vector2(202, 58), Vector2(232, 46)][i]
		var big := 10.0 if i % 3 == 0 else 7.5
		_ellipse(fp, big + 3.0, big * 1.25 + 3.0, Color("#a87c38"))
		_ellipse(fp, big, big * 1.25, Color("#241828"))
		for s in [-1.0, 1.0]:
			for k in 3:
				draw_line(fp, fp + Vector2(s * (big * 0.7), -4 + k * 4), Color("#6c5870"), 1.0)
		draw_circle(fp + Vector2(0, 1), big * 0.42, Color("#6c5870"))
		for k in 2:
			draw_rect(Rect2(fp.x - 2 + k * 3, fp.y, 1, 1), Color("#f05048"))
		if i == 0:
			draw_rect(Rect2(fp.x - 3, fp.y - 8, 6, 4), Color("#14101c"))
			draw_rect(Rect2(fp.x - 5, fp.y - 4, 10, 1), Color("#14101c"))
		elif i == 3:
			_ellipse(fp + Vector2(0, -5), 5.0, 2.0, Color("#b0688c"))
	# webs in the corners of the ceiling
	_web(Vector2(-8, 18), 58.0, 5, 0.0, PI * 0.5, 6, Color(0.85, 0.83, 0.92, 0.45))
	_web(Vector2(264, 18), 58.0, 5, PI * 0.5, PI, 6, Color(0.85, 0.83, 0.92, 0.45))
	# guests, hung up like coats
	_cocoon(33.0, 18.0, 80.0, 0.9, 0.0)
	_cocoon(222.0, 18.0, 80.0, 1.0, 3.0)
	_cocoon(249.0, 18.0, 70.0, 0.75, 5.0)
	# the hostess, in the middle of her web with her tea
	var mid := 0.0
	if player != null and enemy != null:
		mid = clampf(((player.position.x + enemy.position.x) * 0.5 - 128.0) / 50.0, -1.0, 1.0)
	var start := exp(-(t - crit_at) * 2.0) if t >= crit_at else 0.0
	var h := Vector2(127 + mid * 2.0, 60 + sin(t * 0.9) * 2.0 - start * 4.0)
	var chit := Color("#1c1420")
	var sheen := Color("#4c3458")
	for side in [-1.0, 1.0]:
		for k in 4:
			var reach := 27.0 - absf(k - 1.5) * 3.0
			var tap := maxf(sin(t * 3.0 + k * 1.4 + side), 0.0) * 2.5 if k == 3 else 0.0
			var knee := h + Vector2(side * reach * 0.62, -17.0 + k * 7.0 - start * 5.0)
			var foot := h + Vector2(side * reach, -10.0 + k * 13.0 - tap)
			draw_line(h + Vector2(side * 4, -2 + k * 2), knee, chit, 3.0)
			draw_line(h + Vector2(side * 4, -3 + k * 2), knee + Vector2(0, -1), sheen, 1.0)
			draw_line(knee, foot, chit, 2.0)
			draw_circle(knee, 2.0, Color("#b03048"))
	_ellipse(h + Vector2(0, -9), 13.0, 12.0, chit)
	_ellipse(h + Vector2(-3, -13), 6.0, 4.0, sheen)
	_poly([h + Vector2(-4, -15), h + Vector2(4, -15), h + Vector2(0, -9)], Color("#d03c50"))
	_poly([h + Vector2(-4, -3), h + Vector2(4, -3), h + Vector2(0, -9)], Color("#d03c50"))
	draw_circle(h + Vector2(0, 5), 7.5, Color("#2c2030"))
	# lace at the collar, a cameo, a very small hat
	for k in 7:
		draw_circle(h + Vector2(-6 + k * 2, 11), 1.6, Color("#e8e4f0"))
	_ellipse(h + Vector2(0, 13), 2.0, 2.5, Color("#58c0b0"))
	draw_rect(Rect2(h.x - 6, h.y - 2, 12, 1), Color("#8c2c54"))
	draw_rect(Rect2(h.x - 4, h.y - 7, 8, 5), Color("#8c2c54"))
	draw_line(h + Vector2(3, -6), h + Vector2(8, -12 + sin(t * 2.0)), Color("#e0b0c8"), 1.0)
	# eight eyes, and they do not blink together
	for k in 8:
		var e := h + Vector2(-5.5 + (k % 4) * 3.0 + (k / 4) * 0.6, 3.0 + (k / 4) * 3.5)
		if fmod(t * 0.7 + k * 0.37, 3.0) > 0.12:
			var es := 2.0 if k == 1 or k == 2 else 1.0
			draw_rect(Rect2(e.x, e.y, es, es), Color("#ff5848"))
			if es > 1.0:
				draw_rect(Rect2(e.x + (1.0 if mid > 0.0 else 0.0), e.y, 1, 1), Color("#ffe0a0"))
	draw_line(h + Vector2(-2, 10), h + Vector2(-1, 12), Color("#e8e4f0"), 1.0)
	draw_line(h + Vector2(2, 10), h + Vector2(1, 12), Color("#e8e4f0"), 1.0)
	var cup := h + Vector2(17, 9 + sin(t * 0.9) * 1.0)
	_poly([cup + Vector2(-4, -2), cup + Vector2(4, -2), cup + Vector2(2, 3), cup + Vector2(-2, 3)], Color("#f4f0f8"))
	draw_rect(Rect2(cup.x - 4, cup.y - 2, 8, 1), Color("#d8a848"))
	draw_rect(Rect2(cup.x - 5, cup.y + 3, 10, 1), Color("#f4f0f8"))
	for k in 3:
		var f := fmod(t * 0.7 + k / 3.0, 1.0)
		draw_rect(Rect2(cup.x + sin(f * 6.0 + k) * 1.5, cup.y - 4 - f * 9.0, 1, 2), Color(1, 1, 1, 0.4 * (1.0 - f)))
	# wing chairs drawn up and waiting
	for side in [-1.0, 1.0]:
		var cx: float = 128.0 + side * 74.0
		_dome(Vector2(cx, 78), 14.0, 15.0, Color("#4c5c30"))
		draw_rect(Rect2(cx - 14, 77, 28, 24), Color("#4c5c30"))
		draw_rect(Rect2(cx - 10, 76, 20, 18), Color("#647840"))
		for k in 5:
			draw_rect(Rect2(cx - 7 + (k % 3) * 6, 78 + (k % 2) * 6, 1, 1), Color("#34401c"))
		draw_rect(Rect2(cx - 11, 93, 22, 5), Color("#7c9050"))
		for s in [-1.0, 1.0]:
			draw_rect(Rect2(cx + s * 14 - 3, 86, 6, 16), Color("#566834"))
			draw_rect(Rect2(cx + s * 14 - 3, 86, 6, 2), Color("#7c9050"))
		_web(Vector2(cx + side * 14, 70), 20.0, 4, PI * 0.5 if side > 0.0 else 0.0, PI if side > 0.0 else PI * 0.5, 3, Color(0.85, 0.83, 0.92, 0.4))
	# floorboards under a rug she wove herself
	_floor([["#4c3030", 6], ["#482c2e", 8], ["#44282c", 10], ["#40262a", 12], ["#3c2228", 14], ["#382026", 30]])
	for y in [106.0, 114.0, 124.0, 136.0, 150.0, 166.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#341c22"))
	_ellipse(Vector2(128, 140), 118.0, 30.0, Color("#541430"))
	_ellipse(Vector2(128, 140), 114.0, 28.5, Color("#6c2040"))
	var rug := Color("#93486a")
	for j in 5:
		var prev := Vector2.ZERO
		for k in 13:
			var a := TAU * k / 12.0
			var rr := 20.0 + j * 22.0
			var q := Vector2(128 + cos(a) * rr, 140 + sin(a) * rr * 0.25)
			if k > 0:
				var m := (prev + q) * 0.5
				m += (Vector2(128, 140) - m) * 0.12
				_pxline(prev, m, rug)
				_pxline(m, q, rug)
			prev = q
	for k in 12:
		var a := TAU * k / 12.0
		_pxline(Vector2(128, 140), Vector2(128 + cos(a) * 112.0, 140 + sin(a) * 28.0), rug)
	# the tea table, laid for two more
	_ellipse(Vector2(128, 121), 15.0, 2.5, Color(0.1, 0, 0.05, 0.35))
	draw_rect(Rect2(126, 108, 4, 13), Color("#3c2018"))
	_ellipse(Vector2(128, 107), 20.0, 4.0, Color("#d8d4e0"))
	for k in 9:
		draw_line(Vector2(110 + k * 4.5, 108 + sin(k * PI / 8.0) * 2.5), Vector2(110 + k * 4.5, 112 + (k % 2) * 3 + sin(k * PI / 8.0) * 2.0), Color("#b8b4c8"), 2.0)
	_ellipse(Vector2(127, 101), 5.5, 4.5, Color("#58788c"))
	draw_rect(Rect2(125, 95, 4, 2), Color("#78a0b0"))
	draw_line(Vector2(132, 102), Vector2(137, 98), Color("#58788c"), 2.0)
	draw_arc(Vector2(121, 101), 3.0, PI * 0.5, PI * 1.5, 6, Color("#58788c"), 1.0)
	for x in [114.0, 141.0]:
		draw_rect(Rect2(x - 2, 103, 5, 3), Color("#f4f0f8"))
	# candles in a bracket either side, burning low and a little green
	for x in [10.0, 246.0]:
		draw_rect(Rect2(x - 1, 84, 2, 34), Color("#a87c38"))
		_ellipse(Vector2(x, 119), 8.0, 2.0, Color("#7c5828"))
		for k in 3:
			var kx: float = x - 7 + k * 7
			var ky := 78.0 if k == 1 else 82.0
			draw_line(Vector2(x, 88), Vector2(kx, ky + 5), Color("#a87c38"), 1.0)
			draw_rect(Rect2(kx - 1, ky, 3, 5), Color("#e8e0c8"))
			var fl := sin(t * 15.0 + x + k * 2.0) * 0.6
			draw_circle(Vector2(kx + 0.5, ky - 2), 6.0, Color(0.7, 1.0, 0.5, 0.10))
			draw_rect(Rect2(kx, ky - 4 - fl, 1, 4 + fl), Color("#d0f890"))
	# children, let down on threads to see the company
	for i in 5:
		var x: float = [70.0, 96.0, 160.0, 186.0, 24.0][i]
		var y := 46.0 + sin(t * (0.5 + i * 0.07) + i * 2.1) * 24.0
		draw_line(Vector2(x, 18), Vector2(x, y), Color(0.85, 0.83, 0.92, 0.5), 1.0)
		_spiderling(Vector2(x, y), 1.3, Color("#14101c"))
	for i in 4:
		# and some on foot
		var dir := 1.0 if i % 2 else -1.0
		var x := fmod(i * 73.0 + t * (9.0 + i * 2.0), W + 20.0) - 10.0
		_spiderling(Vector2(x if dir > 0.0 else W - x, 112 + i * 17), 1.0, Color("#14101c"))
	draw_rect(Rect2(-8, GROUND - 3, W + 16, 7), Color(0.08, 0, 0.06, 0.16))


# ---- alchemist's lab: furnace, still, a thing in a tank, a circle on the floor

## Seconds since the last critical, or a big number if there was none.
func _since_crit() -> float:
	var s := t - crit_at
	return s if s >= 0.0 else 999.0


## A flat ring on the floor, dotted in so that it never breaks up.
func _ring(c: Vector2, rx: float, ry: float, col: Color) -> void:
	var n := int(rx * 3.2)
	for i in n:
		var a := TAU * i / n
		draw_rect(Rect2(roundf(c.x + cos(a) * rx), roundf(c.y + sin(a) * ry), 2, 1), col)


## A round-bellied flask with something bubbling in it.
func _flask(x: float, base: float, r: float, col: Color, ph: float) -> void:
	var c := Vector2(x, base - r)
	draw_rect(Rect2(x - 1.5, base - r * 2.0 - 5, 3, 6), Color(0.75, 0.85, 0.9, 0.55))
	draw_rect(Rect2(x - 2.5, base - r * 2.0 - 6, 5, 1), Color("#d8e4ec"))
	draw_circle(c, r, Color(0.75, 0.85, 0.9, 0.45))
	_ellipse(c + Vector2(0, r * 0.25), r * 0.85, r * 0.65, col)
	draw_rect(Rect2(x - r * 0.75, c.y - 1, r * 1.5, 1), col.lightened(0.4))
	for k in 2:
		var f := fmod(t * 1.1 + ph + k * 0.5, 1.0)
		draw_rect(Rect2(x - 1 + k * 2, base - 2 - f * r, 1, 1), col.lightened(0.6))
	draw_rect(Rect2(x - r * 0.5, c.y - r * 0.55, 1, 2), Color(1, 1, 1, 0.8))
	# the fumes
	for k in 3:
		var f2 := fmod(t * 0.35 + ph + k / 3.0, 1.0)
		draw_circle(Vector2(x + sin(f2 * 5.0 + ph) * 2.5, base - r * 2.0 - 7 - f2 * 13.0), 1.0 + f2 * 2.0, Color(col.r, col.g, col.b, 0.35 * (1.0 - f2)))


func _bg_alchemylab() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#4a4250"))
	for r in 11:
		for k in 10:
			if (r * 7 + k * 5) % 3 == 0:
				draw_rect(Rect2(-8 + k * 28 + (r % 2) * 14, r * 10 - 8, 27, 9), Color("#524a58") if (r + k) % 2 else Color("#443c4a"))
		draw_rect(Rect2(-8, r * 10 + 1, W + 16, 1), Color("#383040"))
	# three vaulted bays
	for cx in [42.0, 128.0, 214.0]:
		_ellipse(Vector2(cx, 42), 38.0, 34.0, Color("#6a6070"))
		draw_rect(Rect2(cx - 38, 42, 76, 60), Color("#6a6070"))
		_ellipse(Vector2(cx, 43), 34.0, 30.0, Color("#241e2c"))
		draw_rect(Rect2(cx - 34, 43, 68, 58), Color("#241e2c"))
		draw_rect(Rect2(cx - 3, 7, 6, 8), Color("#807486"))
	var fl := 0.5 + 0.3 * sin(t * 7.0) + 0.2 * sin(t * 11.3)
	draw_circle(Vector2(128, 84), 40.0 + fl * 3.0, Color(1, 0.5, 0.15, 0.10))
	# left bay: shelves of jars
	for row in 2:
		var sy := 46.0 + row * 19.0
		for k in 8:
			var jx := 13.0 + k * 7.6
			var jh := 6.0 + float((k * 5 + row * 3) % 5)
			var jc := Color.from_hsv(fmod(k * 0.37 + row * 0.21, 1.0), 0.5, 0.65)
			draw_rect(Rect2(jx, sy - jh, 6, jh), jc.darkened(0.25))
			draw_rect(Rect2(jx, sy - jh, 2, jh), jc)
			draw_rect(Rect2(jx + 1, sy - jh - 2, 4, 2), Color("#a88a60"))
			if (k + row * 3) % 5 == 2:
				# this one is looking back
				var bl := 1.0 if fmod(t + k * 1.7, 4.0) < 0.15 else 2.0
				draw_rect(Rect2(jx + 2, sy - 5, 3, bl), Color("#f4f0d8"))
				draw_rect(Rect2(jx + 3 + roundf(sin(t * 0.6 + k)), sy - 5, 1, bl), Color("#20141c"))
		draw_rect(Rect2(9, sy, 66, 2), Color("#7a5434"))
		draw_rect(Rect2(9, sy + 2, 66, 1), Color("#4a3020"))
	# the bench beneath them
	draw_rect(Rect2(4, 86, 76, 3), Color("#946840"))
	draw_rect(Rect2(4, 89, 76, 2), Color("#5c3c26"))
	for lx in [8.0, 72.0]:
		draw_rect(Rect2(lx, 91, 4, 11), Color("#5c3c26"))
	_flask(16.0, 86.0, 5.0, Color("#c850b0"), 0.0)
	_flask(64.0, 86.0, 5.5, Color("#4890e0"), 0.7)
	# a skull, a candle and a book for company
	draw_circle(Vector2(52, 81), 3.2, Color("#e0d8c0"))
	draw_rect(Rect2(50, 83, 4, 3), Color("#e0d8c0"))
	draw_rect(Rect2(50, 81, 1, 1), Color("#281c20"))
	draw_rect(Rect2(53, 81, 1, 1), Color("#281c20"))
	draw_rect(Rect2(24, 84, 9, 2), Color("#8c3038"))
	draw_rect(Rect2(25, 82, 8, 2), Color("#3c6858"))
	# the middle flask: a critical is more than it can stand
	var sc := _since_crit()
	if sc > 4.0:
		_flask(41.0, 86.0, 6.0, Color("#60d060"), 0.3)
	else:
		draw_rect(Rect2(36, 85, 11, 1), Color("#60d060"))
		if sc < 0.2:
			draw_circle(Vector2(41, 78), 14.0 * (1.0 - sc * 2.0), Color(0.85, 1.0, 0.7, 0.9))
		for k in 10:
			var a := k * 0.66 + 3.2
			var g := Vector2(41, 78) + Vector2(cos(a) * 34.0 * sc, sin(a) * 30.0 * sc + 70.0 * sc * sc)
			if g.y < 104.0:
				draw_rect(Rect2(g.round(), Vector2(2, 1 + k % 2)), Color("#d8f0e8") if k % 2 else Color("#80e870"))
		for k in 6:
			var f := sc / 4.0
			draw_circle(Vector2(41 + sin(k * 2.1 + sc) * (5.0 + sc * 6.0), 78 - sc * (8.0 + k * 3.0)), 4.0 + sc * 3.0, Color(0.4, 0.8, 0.4, 0.4 * (1.0 - f)))
	# centre: the furnace, with the great copper still sitting on it
	draw_rect(Rect2(102, 64, 52, 37), Color("#8c4c3c"))
	for r in 7:
		draw_rect(Rect2(102, 68 + r * 5, 52, 1), Color("#643028"))
		for k in 5:
			draw_rect(Rect2(106 + k * 11 + (r % 2) * 5, 64 + r * 5, 1, 4), Color("#643028"))
	draw_rect(Rect2(99, 61, 58, 4), Color("#a8604a"))
	_ellipse(Vector2(128, 86), 13.0, 12.0, Color("#3a2024"))
	draw_rect(Rect2(115, 86, 26, 14), Color("#3a2024"))
	draw_rect(Rect2(117, 86, 22, 13), Color("#c84820"))
	_ellipse(Vector2(128, 86), 11.0, 10.0, Color("#c84820"))
	for k in 6:
		var fh := 8.0 + sin(t * 9.0 + k * 1.9) * 3.0 + (3 - absf(k - 2.5)) * 2.0
		_poly([Vector2(117 + k * 3.6, 99), Vector2(119 + k * 3.6, 99 - fh), Vector2(121.4 + k * 3.6, 99)], Color("#f8b040") if k % 2 else Color("#ffe080"))
	for k in 4:
		draw_rect(Rect2(119 + k * 6, 78, 1, 21), Color("#30181c"))
	_ellipse(Vector2(124, 50), 16.0, 12.0, Color("#b46a38"))
	_ellipse(Vector2(121, 47), 10.0, 7.0, Color("#d89050"))
	draw_rect(Rect2(116, 43, 3, 4), Color("#f8d0a0"))
	_poly([Vector2(116, 40), Vector2(132, 40), Vector2(128, 26), Vector2(120, 26)], Color("#b46a38"))
	draw_circle(Vector2(124, 26), 6.0, Color("#d89050"))
	draw_line(Vector2(126, 24), Vector2(150, 34), Color("#b46a38"), 4.0)
	draw_line(Vector2(150, 34), Vector2(162, 46), Color("#b46a38"), 2.0)
	draw_rect(Rect2(111, 50, 26, 1), Color("#8a4a28"))
	# the worm: drops run down the coil into the receiver
	for k in 5:
		draw_line(Vector2(158, 47 + k * 6), Vector2(167, 49 + k * 6), Color("#a8d0d8"), 2.0)
		draw_line(Vector2(167, 49 + k * 6), Vector2(158, 53 + k * 6), Color("#5c8894"), 2.0)
	var dr := fmod(t * 0.5, 1.0)
	draw_rect(Rect2(158 + absf(fmod(dr * 10.0, 2.0) - 1.0) * 8.0, 47 + dr * 30.0, 2, 2), Color("#ffe060"))
	draw_rect(Rect2(156, 92, 14, 2), Color("#946840"))
	draw_rect(Rect2(158, 94, 2, 8), Color("#5c3c26"))
	draw_rect(Rect2(166, 94, 2, 8), Color("#5c3c26"))
	_flask(163.0, 92.0, 4.5, Color("#f0c040"), 0.5)
	# right bay: the tank, and what is growing in it
	draw_circle(Vector2(214, 66), 32.0, Color(0.3, 0.9, 0.6, 0.07))
	draw_rect(Rect2(194, 34, 40, 5), Color("#a07840"))
	draw_rect(Rect2(194, 34, 40, 1), Color("#d8b068"))
	draw_rect(Rect2(192, 93, 44, 8), Color("#805c34"))
	draw_rect(Rect2(192, 93, 44, 1), Color("#d8b068"))
	draw_rect(Rect2(197, 39, 34, 54), Color("#2c7860"))
	draw_rect(Rect2(200, 41, 28, 50), Color("#38947080"))
	draw_rect(Rect2(197, 41, 34, 1), Color("#90e8c0"))
	var bob := sin(t * 0.9) * 2.0
	var hc := Vector2(214, 57 + bob)
	var start := maxf(0.0, 1.0 - sc) * 2.0
	draw_line(hc + Vector2(0, 14), Vector2(214, 93), Color("#7c9c80"), 1.0)
	_ellipse(hc + Vector2(0, 14), 5.0, 8.0, Color("#a8c8a0"))
	for s in [-1.0, 1.0]:
		var kick := sin(t * 1.4 + s) * 1.5
		draw_line(hc + Vector2(s * 3, 11), hc + Vector2(s * (8 + start * 2.0), 14 + kick - start * 3.0), Color("#a8c8a0"), 2.0)
		draw_line(hc + Vector2(s * 2, 20), hc + Vector2(s * 5, 26 - kick), Color("#90b490"), 2.0)
	_ellipse(hc, 9.0, 8.5, Color("#b4d4a8"))
	_ellipse(hc + Vector2(2, 2), 6.0, 5.5, Color("#cce4bc"))
	# gills and a frill: whatever he was trying to make, it was not this
	for s in [-1.0, 1.0]:
		for k in 3:
			var fa := sin(t * 2.0 + k + s) * 1.0
			draw_line(hc + Vector2(s * 8, -4 + k * 3), hc + Vector2(s * 13, -8 + k * 4 + fa), Color("#e08898"), 1.5)
	var gaze := clampf(((player.position.x + enemy.position.x) * 0.5 - 214.0) / 60.0 + sin(t * 0.8) * 0.8, -1.0, 1.0)
	var shut := fmod(t, 5.0) < 0.15
	for s in [-1.0, 1.0]:
		if shut:
			draw_rect(Rect2(hc.x + s * 4 - 2, hc.y + 1, 4, 1), Color("#688c68"))
		else:
			draw_circle(hc + Vector2(s * 4, 1), 2.4 + start * 0.4, Color("#1c1820"))
			draw_rect(Rect2((hc + Vector2(s * 4 - 0.5 + gaze, 0)).round(), Vector2(1, 1)), Color("#b0ffd8"))
	draw_rect(Rect2(hc.x - 1, hc.y + 5, 2 + start * 0.5, 1 + start), Color("#4c6850"))
	for k in 7:
		var f3 := fmod(t * 0.3 + k * 0.37, 1.0)
		draw_rect(Rect2(200 + (k * 11) % 28 + roundf(sin(t * 3.0 + k)), 91 - f3 * 49.0, 1 + k % 2, 1 + k % 2), Color("#a8f8d8"))
	draw_rect(Rect2(199, 43, 2, 44), Color(1, 1, 1, 0.25))
	draw_rect(Rect2(203, 43, 1, 30), Color(1, 1, 1, 0.15))
	# a stuffed crocodile on chains, without which no laboratory is complete
	var sw := sin(t * 0.8) * 1.5
	for kx in [66.0, 92.0]:
		draw_rect(Rect2(kx + sw * 0.5, -8, 1, 32), Color("#988c80"))
	var cr := Color("#5c8048")
	_poly([Vector2(40 + sw, 25), Vector2(62 + sw, 22), Vector2(62 + sw, 30)], cr.darkened(0.1))
	_ellipse(Vector2(76 + sw, 26), 18.0, 5.0, cr)
	_ellipse(Vector2(76 + sw, 28), 15.0, 3.0, Color("#b8b478"))
	_poly([Vector2(90 + sw, 22), Vector2(114 + sw, 25), Vector2(114 + sw, 27), Vector2(91 + sw, 28)], cr)
	_poly([Vector2(91 + sw, 28), Vector2(111 + sw, 30), Vector2(91 + sw, 31)], cr.darkened(0.2))
	for k in 7:
		draw_rect(Rect2(94 + k * 3 + sw, 28, 1, 1), Color("#f0ecd8"))
		draw_rect(Rect2(56 + k * 5 + sw, 20 + absf(k - 3) * 0.5, 2, 2), cr.darkened(0.25))
	draw_circle(Vector2(93 + sw, 22), 2.0, cr.lightened(0.15))
	draw_rect(Rect2(93 + sw, 21, 1, 1), Color("#f8d040"))
	for kx in [68.0, 84.0]:
		draw_rect(Rect2(kx + sw, 30, 3, 4), cr.darkened(0.2))
	# worn flags, and the circle chalked on them
	_floor([["#4c4450", 8], ["#564c58", 12], ["#5e545e", 16], ["#665a64", 18], ["#6c606a", 30]])
	for y in [108.0, 120.0, 136.0, 154.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#3c3442"))
	for k in range(-7, 8):
		_pxline(Vector2(128 + k * 19, 101), Vector2(128 + k * 34, 178), Color("#443a48"))
	draw_rect(Rect2(-8, 100, W + 16, 2), Color("#2c2430"))
	_ellipse(Vector2(128, 108), 34.0, 6.0, Color(1, 0.55, 0.2, 0.14 + fl * 0.05))
	_ellipse(Vector2(214, 108), 26.0, 5.0, Color(0.3, 1.0, 0.7, 0.12))
	var pw := clampf(0.45 + sin(t * 1.3) * 0.15 + maxf(0.0, 1.5 - sc) * 0.5, 0.0, 1.0)
	var chalk := Color(0.6, 0.95, 0.9, pw)
	var cc := Vector2(128, 142)
	_ellipse(cc, 70.0, 23.0, Color(0.3, 0.8, 0.9, pw * 0.14))
	_ring(cc, 72.0, 24.0, chalk)
	_ring(cc, 62.0, 20.0, chalk)
	for k in 3:
		for tri in 2:
			var a1 := TAU * k / 3.0 + tri * PI + t * 0.08
			var a2 := a1 + TAU / 3.0
			_pxline(cc + Vector2(cos(a1) * 62, sin(a1) * 20), cc + Vector2(cos(a2) * 62, sin(a2) * 20), chalk)
	for k in 12:
		var a3 := TAU * k / 12.0 - t * 0.15
		draw_rect(Rect2((cc + Vector2(cos(a3) * 67 - 1, sin(a3) * 22 - 1)).round(), Vector2(3, 2)), Color(1, 0.9, 0.5, pw))


# ---- gorgon's garden: olive trees, a fallen shrine, and the people who came before

func _olive(x: float, base: float, h: float, sway: float) -> void:
	var tr := Color("#6c6050")
	_poly([Vector2(x - 5, base), Vector2(x - 2, base - h * 0.3), Vector2(x - 5, base - h * 0.6), Vector2(x - 1, base - h * 0.62), Vector2(x + 3, base - h * 0.3), Vector2(x + 6, base)], tr)
	_poly([Vector2(x, base - h * 0.3), Vector2(x + 3, base - h * 0.34), Vector2(x + 9, base - h * 0.62), Vector2(x + 6, base - h * 0.64)], tr.darkened(0.15))
	draw_rect(Rect2(x - 1, base - h * 0.28, 1, h * 0.2), tr.darkened(0.35))
	for k in 11:
		var a := k * 2.4
		var p := Vector2(x + 1 + cos(a) * h * 0.34 + sway, base - h * 0.78 + sin(a) * h * 0.17)
		draw_circle(p + Vector2(1, 2), h * 0.13, Color("#50684c"))
		draw_circle(p, h * 0.12, Color("#7c9470") if k % 2 else Color("#688060"))
	for k in 10:
		var q := Vector2(x + cos(k * 1.9) * h * 0.4 + sway, base - h * 0.8 + sin(k * 2.7) * h * 0.2)
		draw_rect(Rect2(q.round(), Vector2(2, 1)), Color("#b0c098"))


## Somebody who looked. pose 0 holds a spear, 1 shields their eyes, 2 runs,
## 3 reaches out. face is -1, 0 (toward us) or 1.
func _petrified(x: float, base: float, s: float, pose: int, face: float) -> void:
	var st := Color("#b8bab0")
	var dk := Color("#8c9088")
	var b := base - 3.0
	draw_rect(Rect2(x - 8 * s, b, 16 * s, 4), dk.darkened(0.1))
	draw_rect(Rect2(x - 8 * s, b, 16 * s, 1), st)
	var stride := 5.0 if pose == 2 else 3.0
	draw_line(Vector2(x - 1, b - 12 * s), Vector2(x - stride * s, b), dk, 3.0)
	draw_line(Vector2(x + 1, b - 12 * s), Vector2(x + stride * s, b), st, 3.0)
	# tunic and cuirass
	_poly([Vector2(x - 4 * s, b - 22 * s), Vector2(x + 4 * s, b - 22 * s), Vector2(x + 5 * s, b - 9 * s), Vector2(x - 5 * s, b - 9 * s)], st)
	draw_rect(Rect2(x + 1 * s, b - 22 * s, 3 * s, 13 * s), dk)
	for k in 3:
		draw_rect(Rect2(x - 4 * s + k * 3 * s, b - 12 * s, 1, 3 * s), dk.darkened(0.2))
	if pose == 0:
		draw_rect(Rect2(x + 8 * s, b - 36 * s, 1.5, 36 * s), dk)
		_poly([Vector2(x + 6.5 * s, b - 35 * s), Vector2(x + 8.5 * s, b - 41 * s), Vector2(x + 10.5 * s, b - 35 * s)], st)
		draw_line(Vector2(x + 3 * s, b - 20 * s), Vector2(x + 8 * s, b - 17 * s), st, 2.0)
		draw_circle(Vector2(x - 6 * s, b - 15 * s), 5.5 * s, dk)
		draw_circle(Vector2(x - 6 * s, b - 15 * s), 4.0 * s, st)
		draw_circle(Vector2(x - 6 * s, b - 15 * s), 1.5 * s, dk)
	elif pose == 1:
		for sd in [-1.0, 1.0]:
			draw_line(Vector2(x + sd * 4 * s, b - 20 * s), Vector2(x + sd * 8 * s, b - 24 * s), dk, 2.0)
			draw_line(Vector2(x + sd * 8 * s, b - 24 * s), Vector2(x + sd * 3 * s, b - 29 * s), dk, 2.0)
	elif pose == 2:
		draw_line(Vector2(x - 4 * s, b - 20 * s), Vector2(x - 10 * s, b - 16 * s), dk, 2.0)
		draw_line(Vector2(x + 4 * s, b - 20 * s), Vector2(x + 10 * s, b - 24 * s), st, 2.0)
	else:
		draw_line(Vector2(x - 3 * s, b - 20 * s), Vector2(x - 11 * s, b - 25 * s), st, 2.0)
		draw_line(Vector2(x + 4 * s, b - 20 * s), Vector2(x + 6 * s, b - 11 * s), dk, 2.0)
	# the head, which is never quite where you left it
	var h := Vector2(x + face * s, b - 26 * s)
	draw_circle(h, 3.6 * s, st)
	if pose != 1:
		draw_rect(Rect2(h.x - 4 * s, h.y - 4 * s, 8 * s, 3 * s), dk)
		_poly([h + Vector2(-5 * s, -3 * s), h + Vector2(-3 * s, -8 * s), h + Vector2(3 * s, -8 * s), h + Vector2(5 * s, -3 * s)], dk.lightened(0.1))
	if face == 0.0:
		draw_rect(Rect2(h.x - 2 * s, h.y, 1, 1), Color("#3c4440"))
		draw_rect(Rect2(h.x + 1 * s, h.y, 1, 1), Color("#3c4440"))
		draw_rect(Rect2(h.x - 1, h.y + 2 * s, 2, 1), Color("#5c645c"))
	else:
		draw_rect(Rect2(h.x + face * 3.5 * s - 0.5, h.y, 1.5, 2), st)
		draw_rect(Rect2(h.x + face * 1.5 * s, h.y, 1, 1), Color("#3c4440"))
	# ivy has begun on them
	for k in 5:
		draw_rect(Rect2(roundf(x - 4 * s + (k * 3) % 7), roundf(b - 2 - k * 3 * s), 2, 2), Color("#5c8850"))


func _gardensnake(x: float, y: float, dir: float, ph: float, col: Color) -> void:
	for k in 9:
		draw_rect(Rect2(roundf(x - dir * k * 2.0), roundf(y + sin(t * 5.0 + ph - k * 0.8) * 1.5), 2, 2), col if k % 3 else col.darkened(0.25))
	if fmod(t + ph, 1.4) < 0.3:
		draw_rect(Rect2(roundf(x + dir * 3), roundf(y + sin(t * 5.0 + ph) * 1.5), 2, 1), Color("#e84050"))


func _bg_gorgongarden() -> void:
	_sky(["#5c8c9c", "#6c9ca4", "#80acac", "#98bcb0", "#b0c8b0", "#c8d4b0", "#dcdcb4", "#e8e0bc"])
	_clouds(Color("#f4f0dc"), Color("#c8d0c0"))
	# dry hills and a strip of sea
	draw_rect(Rect2(-8, 88, W + 16, 14), Color("#e8e0bc"))
	draw_rect(Rect2(-8, 78, W + 16, 10), Color("#5c98a4"))
	_light_path(79.0, 6)
	for k in 12:
		draw_rect(Rect2(fmod(k * 37.0 + t * 2.0, W + 10.0) - 5, 80 + k % 4 * 2, 7, 1), Color("#a0c8c4"))
	_poly([Vector2(-8, 60), Vector2(26, 52), Vector2(62, 70), Vector2(96, 88), Vector2(-8, 90)], Color("#98a888"))
	_poly([Vector2(264, 56), Vector2(226, 50), Vector2(190, 68), Vector2(160, 88), Vector2(264, 90)], Color("#a4b090"))
	# the shrine nobody tends
	draw_rect(Rect2(88, 84, 80, 5), Color("#d0c8b0"))
	draw_rect(Rect2(84, 89, 88, 5), Color("#bcb49c"))
	draw_rect(Rect2(80, 94, 96, 8), Color("#a8a08c"))
	draw_rect(Rect2(96, 50, 64, 34), Color("#4c5450"))
	# she is at home: a shape between the columns that moves when you do
	var sc := _since_crit()
	var wrath := clampf(2.2 - sc, 0.0, 1.0)
	var mid := (player.position.x + enemy.position.x) * 0.5
	var gx := 128.0 + sin(t * 0.35) * 14.0 + (mid - 128.0) * 0.1
	gx = lerpf(gx, 119.0 if gx < 128.0 else 137.0, wrath)  # clear of the columns
	if wrath > 0.0:
		draw_rect(Rect2(96, 50, 64, 34), _em(Color(0.4, 0.9, 0.3, wrath * 0.35)))
	var gcol := Color("#283430")
	_poly([Vector2(gx - 8, 84), Vector2(gx - 4, 70), Vector2(gx + 4, 70), Vector2(gx + 8, 84)], gcol)
	draw_circle(Vector2(gx, 65), 4.5, gcol)
	for k in 8:
		var a := PI + PI * k / 7.0
		var pv := Vector2(gx + cos(a) * 3.0, 64 + sin(a) * 3.0)
		for j in 4:
			var np := pv + Vector2(cos(a + sin(t * 2.5 + k * 1.3 - j) * 0.9), sin(a + sin(t * 2.5 + k * 1.3 - j) * 0.9)) * 2.2
			draw_line(pv, np, gcol.lightened(0.08), 1.5)
			pv = np
		draw_rect(Rect2(pv.round(), Vector2(1, 1)), Color("#a0c060"))
	if fmod(t, 4.3) > 0.15 or wrath > 0.0:
		for sd in [-2.0, 2.0]:
			if wrath > 0.0:
				draw_circle(Vector2(gx + sd, 65), 3.0 + wrath * 2.0, _em(Color(0.7, 1.0, 0.3, 0.35)))
			draw_rect(Rect2(roundf(gx + sd) - 0.5, 64, 2, 1 + roundf(wrath)), _em(Color("#d8ff70")))
	# columns in front of her, one of them down
	for k in 5:
		var px := 92.0 + k * 18.0
		var top := 50.0 if k != 4 else 70.0
		draw_rect(Rect2(px - 3, top, 7, 84 - top), Color("#e0d8c0"))
		draw_rect(Rect2(px + 1, top, 1, 84 - top), Color("#c0b8a0"))
		draw_rect(Rect2(px + 3, top, 1, 84 - top), Color("#a8a08c"))
		if k != 4:
			draw_rect(Rect2(px - 5, 47, 11, 3), Color("#e8e0c8"))
	_poly([Vector2(86, 47), Vector2(154, 47), Vector2(148, 42), Vector2(150, 38), Vector2(122, 30), Vector2(86, 43)], Color("#d8d0b8"))
	_poly([Vector2(98, 43), Vector2(142, 43), Vector2(122, 35)], Color("#a8a490"))
	draw_circle(Vector2(121, 40), 2.5, Color("#d8d0b8"))
	for k in 9:
		draw_rect(Rect2(88 + k * 7, 47 + (k * 5) % 4, 3, 3 + (k * 3) % 6), Color("#68905c"))
	# cypresses and olives
	for c in [[66.0, 46.0], [184.0, 42.0]]:
		var cx: float = c[0]
		var ch: float = c[1]
		_ellipse(Vector2(cx, 98 - ch * 0.5), 6.0, ch * 0.55, Color("#3c5c48"))
		_ellipse(Vector2(cx - 1.5, 98 - ch * 0.5), 3.0, ch * 0.48, Color("#4c7054"))
	var wind := sin(t * 0.9) * 1.2
	_olive(16.0, 104.0, 62.0, wind)
	_olive(238.0, 104.0, 66.0, -wind)
	# scrub along the foot of the wall
	for i in 30:
		var bx := -8.0 + i * 9.2
		if bx < 78.0 or bx > 178.0:
			draw_circle(Vector2(bx, 100), 4.0 + i % 3, Color("#587850") if i % 2 else Color("#4c6c48"))
	_floor([["#90a068", 6], ["#9ca870", 8], ["#a8b078", 12], ["#b0b480", 16], ["#b8b888", 14], ["#b0ac80", 24]])
	for i in 46:
		var gp := Vector2(float((i * 61) % (W + 13)) - 6.0, 103.0 + float((i * 29) % 70))
		draw_rect(Rect2(gp.x, gp.y, 1, 3), Color("#78905c"))
		draw_rect(Rect2(gp.x + 2, gp.y + 1, 1, 2), Color("#c8c890"))
	# the path, and a hand that came off somebody
	for i in 12:
		_ellipse(Vector2(128 + sin(i * 2.0) * (6.0 + i), 104 + i * 6.2), 6.0 + i * 0.9, 1.6 + i * 0.14, Color("#d0c8ac"))
	draw_rect(Rect2(112, 163, 7, 3), Color("#b8bab0"))
	for k in 4:
		draw_rect(Rect2(119, 161 + k * 1.5, 3, 1), Color("#b8bab0"))
	# The guests. A cloud crosses the sun every nine seconds, and when it has
	# gone they are not all looking where they were.
	var beat := int(t / 9.0)
	var into := fmod(t, 9.0)
	var spots := [[40.0, 108.0, 0.95, 0], [66.0, 104.0, 0.75, 2], [196.0, 105.0, 0.8, 1], [222.0, 112.0, 1.0, 3], [14.0, 136.0, 1.25, 1], [243.0, 142.0, 1.3, 0]]
	for i in spots.size():
		var g: Array = spots[i]
		var f := float((beat * 7 + i * 5 + (beat * i) % 4) % 3) - 1.0
		if sc < 5.0:
			f = signf(mid - float(g[0]))  # nobody can resist a critical
		_ellipse(Vector2(g[0], g[1]), 11.0 * float(g[2]), 2.5, Color(0.2, 0.25, 0.15, 0.3))
		_petrified(g[0], g[1], g[2], g[3], f)
	var shadow := clampf(1.0 - absf(into - 0.2) / 1.4, 0.0, 1.0) + clampf(1.0 - absf(into - 9.2) / 1.4, 0.0, 1.0)
	if look == "rain":
		# in a storm it is the lightning that covers them
		if into < 0.5 and fmod(into, 0.2) < 0.12:
			draw_rect(Rect2(-8, -8, W + 16, 240), _em(Color(0.85, 0.92, 1.0, 0.5 - into * 0.8)))
	elif shadow > 0.0:
		draw_rect(Rect2(-8, -8, W + 16, 240), Color(0.08, 0.14, 0.2, minf(shadow, 1.0) * 0.45))
	# a dove flies over, catches her eye, and is a garden ornament
	var bf := fmod(t, 17.0)
	if bf < 8.0 and _fair():
		var bp := Vector2(-10 + bf * 40.0, 34.0 + sin(bf * 2.0) * 3.0)
		var bc := Color("#f8f8f0")
		var flap := sin(t * 14.0) * 5.0
		if bf > 3.2:
			var fall := bf - 3.2
			bp = Vector2(118 + minf(fall, 0.9) * 22.0, minf(34.0 + fall * fall * 90.0, 103.0))
			bc = Color("#9ca098")
			flap = -4.0
			if fall > 0.85 and fall < 1.3:
				for k in 5:
					draw_circle(Vector2(bp.x - 8 + k * 4, 104 - (fall - 0.85) * 8.0), 2.0, Color(0.85, 0.82, 0.68, 0.6))
		draw_rect(Rect2(bp.x - 3, bp.y, 7, 2), bc)
		draw_rect(Rect2(bp.x + 4, bp.y - 1, 2, 2), bc)
		_poly([bp + Vector2(-2, 0), bp + Vector2(2, 0), bp + Vector2(-1, flap - 1.0)], bc.darkened(0.1))
	# and her pets
	_fireflies()
	if look == "rain":
		return  # they keep out of the wet
	_gardensnake(60 + sin(t * 0.21) * 40.0, 160.0, signf(cos(t * 0.21)), 0.0, Color("#486c3c"))
	_gardensnake(190 + sin(t * 0.17 + 2.0) * 36.0, 121.0, signf(cos(t * 0.17 + 2.0)), 2.0, Color("#8c6c3c"))


# ---- prehistoric valley: long necks at the lake, a tar pit, an egg about to hatch

## up runs from 0 (browsing low) to 1 (head high, staring).
func _longneck(x: float, base: float, s: float, dir: float, up: float, ph: float, col: Color) -> void:
	var dk := col.darkened(0.18)
	var lt := col.lightened(0.14)
	for k in 4:
		var lx: float = x + dir * [-13.0, -8.0, 9.0, 14.0][k] * s
		draw_rect(Rect2(lx - 2.5 * s, base - 17 * s, 5 * s, 17 * s), dk if k % 2 == 0 else col)
		draw_rect(Rect2(lx - 3 * s, base - 2 * s, 6 * s, 2 * s), dk)
	# tail
	for k in 12:
		var f := k / 11.0
		draw_circle(Vector2(x - dir * (15 + f * 34) * s, base - (22 - f * 12 - sin(t * 0.9 + ph + f * 3.0) * 4.0 * f) * s), (6.0 - f * 5.2) * s, col)
	_ellipse(Vector2(x, base - 24 * s), 21.0 * s, 12.0 * s, col)
	_ellipse(Vector2(x - dir * 2 * s, base - 29 * s), 16.0 * s, 6.0 * s, lt)
	_ellipse(Vector2(x, base - 17 * s), 16.0 * s, 4.0 * s, dk)
	# neck, as a curve bent by how alarmed they are
	var a := Vector2(x + dir * 15 * s, base - 27 * s)
	var c := a + Vector2(dir * lerpf(22.0, 10.0, up), lerpf(-8.0, -24.0, up)) * s
	var e := a + Vector2(dir * (lerpf(36.0, 16.0, up) + sin(t * 0.5 + ph) * 3.0), lerpf(2.0, -50.0, up) + sin(t * 0.7 + ph) * 3.0) * s
	for k in 14:
		var f2 := k / 13.0
		var p := a.lerp(c, f2).lerp(c.lerp(e, f2), f2)
		draw_circle(p, (7.5 - f2 * 4.6) * s, col)
		if k % 2 == 0:
			draw_rect(Rect2((p + Vector2(-dir * 2 * s, -3 * s)).round(), Vector2(2, 1)), lt)
	_ellipse(e + Vector2(dir * 3 * s, 0), 6.0 * s, 3.4 * s, col)
	_ellipse(e + Vector2(dir * 6 * s, 1.0 * s), 3.5 * s, 2.4 * s, lt)
	var chew := maxf(sin(t * 4.0 + ph), 0.0) * (1.0 - up)
	draw_rect(Rect2(e.x + dir * 6 * s - 2 * s, e.y + 2 * s + chew, 4 * s, 1), dk)
	draw_rect(Rect2((e + Vector2(dir * 3 * s, -2 * s)).round(), Vector2(2, 2) if up > 0.5 else Vector2(2, 1)), Color("#1c2018"))


func _fern(x: float, base: float, h: float, n: int, col: Color, ph: float) -> void:
	for k in n:
		var a := PI * (0.12 + 0.76 * k / maxf(n - 1, 1)) + sin(t * 0.9 + ph + k) * 0.04
		var dirv := Vector2(-cos(a), -sin(a))
		var pv := Vector2(x, base)
		var segs := 5 if h > 20.0 else 2
		for j in segs:
			var f := float(j + 1) / segs
			var np := Vector2(x, base) + dirv * h * f + Vector2(0, f * f * h * 0.42)
			if h <= 20.0:
				# the small ones are a stroke or two, no leaves
				draw_line(pv, np, col if j else col.darkened(0.15), 2.0 - j * 0.5)
				pv = np
				continue
			draw_line(pv, np, col.darkened(0.2), 1.5)
			var w := (1.0 - f) * h * 0.16 + 1.5
			if absf((np - pv + Vector2(0, 1)).cross(Vector2(0.4, -1))) > 0.2:  # not edge-on
				_poly([pv + Vector2(0, -1), np + Vector2(-w * 0.4, w), np + Vector2(w * 0.4, -w)], col if j % 2 else col.lightened(0.12))
			pv = np


func _bg_prehistoric() -> void:
	_sky(["#d88860", "#e09868", "#e8a874", "#f0b884", "#f4c898", "#f4d4ac", "#f0dcbc", "#ece0c8"])
	# a swollen sun, and the mountain that will have the last word
	if look == "day":
		draw_circle(Vector2(52, 40), 17.0, Color(1, 0.95, 0.8, 0.35))
		draw_circle(Vector2(52, 40), 13.0, Color("#fff0c8"))
	elif look == "night":
		# a new star, brighter every night
		for k in 16:
			draw_circle(Vector2(48 + k * 2.6, 38 - k * 1.5), 2.4 - k * 0.12, _em(Color(1.0, 0.8 - k * 0.02, 0.5, 0.5 - k * 0.03)))
		draw_circle(Vector2(48, 38), 6.0 + sin(t * 3.0) * 0.6, _em(Color(1, 0.85, 0.5, 0.18)))
		draw_circle(Vector2(48, 38), 2.5, _em(Color("#fff4d0")))
	for i in 8:
		var f := fmod(t * 0.05 + i / 8.0, 1.0)
		draw_circle(Vector2(184 + f * 46.0, 30 - f * 34.0 + sin(i * 2.0) * 2.0), 5.0 + f * 12.0, Color(0.45, 0.34, 0.36, 0.5 * (1.0 - f)))
	_poly([Vector2(120, 88), Vector2(172, 32), Vector2(196, 32), Vector2(254, 88)], Color("#9c7474"))
	_poly([Vector2(184, 34), Vector2(196, 32), Vector2(254, 88), Vector2(196, 88)], Color("#84606c"))
	if look != "day":
		_glow(Vector2(184, 31), 24.0, 0.14)
		_glow(Vector2(184, 31), 14.0, 0.2)
	draw_rect(Rect2(174, 31, 21, 3), _em(Color("#f88040")))
	var lv := 0.5 + 0.5 * sin(t * 2.0)
	for k in 5:
		draw_rect(Rect2(181 + sin(k * 1.4) * 4.0, 33 + k * 7, 3, 8), _em(Color("#f06030").lerp(Color("#ffb050"), lv * (1.0 - k * 0.2))))
	for k in 4:
		var ef := fmod(t * 0.7 + k * 0.25, 1.0)
		draw_rect(Rect2(184 + (k - 1.5) * 18.0 * ef, 31 - sin(ef * PI) * 14.0, 2, 2), _em(Color("#ffc060")))
	# pterosaurs riding the heat
	for k in (3 if _fair() else 0):
		var fx0 := fmod(t * (11.0 + k * 3.0) + k * 110.0, W + 60.0) - 30.0
		var fy := 34.0 + k * 10.0 + sin(t * 0.7 + k) * 4.0
		var wg := sin(t * 2.2 + k * 2.0) * 4.0
		var pc := Color("#6c4850")
		_poly([Vector2(fx0 + 3, fy), Vector2(fx0 - 4, fy + 1), Vector2(fx0 - 13, fy - wg)], pc)
		_poly([Vector2(fx0 + 4, fy), Vector2(fx0 - 2, fy + 1), Vector2(fx0 + 9, fy - wg - 3)], pc.lightened(0.1))
		_poly([Vector2(fx0 + 2, fy - 1), Vector2(fx0 + 13, fy + 1), Vector2(fx0 + 2, fy + 2)], pc)
		_poly([Vector2(fx0 + 4, fy - 1), Vector2(fx0 - 3, fy - 4), Vector2(fx0 + 6, fy)], Color("#b86850"))
	# far forest and the lake
	for i in 34:
		var tx := -8.0 + i * 8.2
		draw_circle(Vector2(tx, 82 - float((i * 13) % 6)), 5.0 + i % 3, Color("#8c9c74") if i % 2 else Color("#7c9070"))
	draw_rect(Rect2(-8, 84, W + 16, 17), Color("#88b4a8"))
	draw_rect(Rect2(-8, 84, W + 16, 2), Color("#c8dcc4"))
	_light_path(87.0, 8)
	for k in 18:
		draw_rect(Rect2(fmod(k * 41.0 + t * 3.0, W + 20.0) - 10, 87 + (k * 5) % 12, 9, 1), Color("#c4dccc"))
	# the herd: browsing, until something hits hard
	var sc := _since_crit()
	var up := smoothstep(0.1, 0.6, sc) * (1.0 - smoothstep(3.0, 5.0, sc))
	var idle := 0.5 + 0.5 * sin(t * 0.25)
	_longneck(196.0, 92.0, 0.55, -1.0, maxf(up, 0.25 + 0.3 * idle), 3.0, Color("#8c9480"))
	for k in 5:
		draw_rect(Rect2(182 + k * 6, 92 + k % 2, 5, 1), Color("#d8e8d8"))
	_longneck(84.0, 102.0, 1.0, 1.0, maxf(up, 0.45 * idle), 0.0, Color("#748c6c"))
	draw_circle(Vector2(150, 96), 4.0, Color("#60804c"))
	# tree ferns and cycads
	for p in [[22.0, 46.0], [224.0, 50.0], [250.0, 36.0]]:
		var px: float = p[0]
		var ph: float = p[1]
		for k in int(ph / 4.0):
			draw_rect(Rect2(px - 2.5 + sin(k * 0.3) * 1.5, 104 - (k + 1) * 4, 5, 4), Color("#6c5040") if k % 2 else Color("#80604c"))
		for k in 9:
			var a := PI * k / 8.0 + sin(t * 0.8 + k) * 0.05
			var top := Vector2(px + 1, 104 - ph)
			var m := top + Vector2(cos(a) * 14.0, -sin(a) * 9.0 - 2.0)
			var e := top + Vector2(cos(a) * 25.0, -sin(a) * 8.0 + 9.0)
			_poly([top, m + Vector2(0, -2), e, m + Vector2(0, 2)], Color("#4c7c48") if k % 2 else Color("#5c9050"))
	for i in 16:
		var ux := -6.0 + i * 17.5
		_fern(ux, 104.0, 10.0 + float((i * 7) % 5), 3, Color("#507c44") if i % 2 else Color("#447040"), i)
	_floor([["#7c8850", 6], ["#8c9058", 8], ["#9c9860", 12], ["#a89c68", 16], ["#b0a070", 16], ["#a89468", 24]])
	for i in 36:
		var gp := Vector2(float((i * 59) % (W + 12)) - 6.0, 104.0 + float((i * 37) % 70))
		draw_rect(Rect2(gp, Vector2(3 + i % 3, 1)), Color("#887c50") if i % 2 else Color("#c4b484"))
	# three-toed prints, each the size of a shield
	for k in 4:
		var pp := Vector2(100 + k * 19, 164 - k * 17 + (k % 2) * 5)
		var ps := 1.0 - k * 0.15
		_ellipse(pp, 5.0 * ps, 2.4 * ps, Color("#7c6c48"))
		for j in 3:
			draw_line(pp, pp + Vector2((j - 1) * 5.0, -5.0) * ps, Color("#7c6c48"), 2.0)
	# the tar pit
	_ellipse(Vector2(222, 124), 37.0, 9.0, Color("#6c5c40"))
	_ellipse(Vector2(222, 125), 34.0, 7.5, Color("#201c24"))
	_ellipse(Vector2(216, 123), 20.0, 2.5, Color("#403a4c"))
	for k in 4:
		var bf := fmod(t * 0.45 + k * 0.27, 1.0)
		var bp := Vector2(200 + k * 14, 124 + (k % 2) * 3)
		if bf < 0.8:
			_ellipse(bp, 0.5 + bf * 4.0, 0.5 + bf * 3.0, Color("#383244"))
			draw_rect(Rect2(bp.x - 1, bp.y - bf * 2.5, 2, 1), Color("#8880a0"))
		else:
			_ring(bp, 5.0 + (bf - 0.8) * 16.0, 1.5 + (bf - 0.8) * 4.0, Color("#4c465c"))
	# something with horns did not get out
	draw_circle(Vector2(234, 117), 6.0, Color("#e8dcc0"))
	draw_rect(Rect2(225, 117, 8, 5), Color("#e8dcc0"))
	draw_rect(Rect2(231, 115, 3, 3), Color("#40342c"))
	_poly([Vector2(232, 112), Vector2(222, 104), Vector2(236, 111)], Color("#f4ecd4"))
	for k in 4:
		draw_line(Vector2(243 + k * 5, 121), Vector2(246 + k * 5, 112 + k), Color("#d8ccb0"), 1.5)
	# a nest by the ferns: the middle egg has had enough of waiting
	_ellipse(Vector2(24, 127), 20.0, 6.0, Color("#6c5434"))
	_ellipse(Vector2(24, 125), 16.0, 4.0, Color("#4c3c28"))
	var hatch := fmod(t, 16.0)
	for k in 3:
		var ex := 15.0 + k * 9.0
		var wob := sin(t * 22.0) * 1.0 if k == 1 and hatch > 5.0 and hatch < 7.0 else 0.0
		if k == 1 and hatch >= 7.0 and hatch < 15.0:
			var pop := clampf((hatch - 7.0) * 4.0, 0.0, 1.0) * clampf((15.0 - hatch) * 2.0, 0.0, 1.0)
			var hy := 119.0 - pop * 8.0
			var ld := 1.0 if sin(t * 1.3) > 0.0 else -1.0
			draw_rect(Rect2(ex - 1.5, hy, 3, 10), Color("#90b860"))
			_ellipse(Vector2(ex + ld, hy), 4.0, 3.0, Color("#a4cc70"))
			draw_rect(Rect2(ex + ld * 2 - 1, hy - 2, 2, 2), Color("#202818"))
			if sin(t * 6.0) > 0.4:
				draw_rect(Rect2(ex + ld * 4 - 1, hy + 1, 3, 2), Color("#d05050"))
			draw_rect(Rect2(ex - 5, hy - 5, 7, 2), Color("#ece4c8"))
			_poly([Vector2(ex - 5, 119), Vector2(ex - 2, 121), Vector2(ex, 118), Vector2(ex + 2, 121), Vector2(ex + 5, 119), Vector2(ex + 4, 127), Vector2(ex - 4, 127)], Color("#ece4c8"))
		else:
			_ellipse(Vector2(ex + wob, 121), 4.6, 6.2, Color("#ece4c8"))
			draw_rect(Rect2(ex + wob - 2, 118, 2, 2), Color("#b8a070"))
			draw_rect(Rect2(ex + wob + 1, 122, 2, 2), Color("#b8a070"))
	for k in 7:
		draw_line(Vector2(6 + k * 6, 128), Vector2(11 + k * 5, 125 + k % 3), Color("#8c7048"), 1.5)
	# every so often a much larger head looks in from the right
	var vis := fmod(t, 19.0)
	var inn := smoothstep(11.0, 12.5, vis) * (1.0 - smoothstep(16.5, 18.0, vis))
	if inn > 0.0:
		var rp := Vector2(290 - inn * 46.0, 64 + sin(t * 1.4) * 1.5)
		var rc := Color("#845444")
		var jaw := maxf(sin((vis - 13.0) * 2.0), 0.0) * 6.0 if vis > 13.0 and vis < 14.6 else 0.5
		_ellipse(rp + Vector2(20, 12), 17.0, 22.0, rc.darkened(0.1))
		_poly([rp + Vector2(10, 4), rp + Vector2(-17, 7 + jaw), rp + Vector2(-14, 11 + jaw), rp + Vector2(12, 14)], rc.darkened(0.2))
		_poly([rp + Vector2(12, -12), rp + Vector2(-2, -12), rp + Vector2(-8, -7), rp + Vector2(-20, -3), rp + Vector2(-20, 4), rp + Vector2(12, 7)], rc)
		_poly([rp + Vector2(12, -12), rp + Vector2(-2, -12), rp + Vector2(-8, -7), rp + Vector2(12, -8)], rc.lightened(0.15))
		for k in 8:
			_poly([rp + Vector2(-19 + k * 3, 4), rp + Vector2(-17 + k * 3, 4), rp + Vector2(-18 + k * 3, 8)], Color("#f8f0d8"))
		draw_rect(Rect2(rp.x - 1, rp.y - 9, 4, 3), _em(Color("#f8d040")))
		draw_rect(Rect2(rp.x, rp.y - 9, 1, 3), Color("#201410"))
		draw_rect(Rect2(rp.x - 18, rp.y - 2, 2, 1), Color("#40241c"))
	_fern(258.0, 112.0, 34.0, 6, Color("#3c6c3c"), 4.0)
	_fern(-2.0, 176.0, 34.0, 7, Color("#3c6c3c"), 1.0)
	_fern(260.0, 178.0, 36.0, 7, Color("#447444"), 2.0)
	_fireflies()
	# dragonflies, at the size they used to be
	for k in (2 if _fair() else 0):
		var dp := Vector2(150 + sin(t * 0.8 + k * 3.0) * 50.0, 112 + k * 8 + sin(t * 2.1 + k) * 7.0).round()
		draw_rect(Rect2(dp, Vector2(8, 1)), Color("#3090a8"))
		draw_rect(Rect2(dp.x + 6, dp.y - 1, 2, 2), Color("#40b8c8"))
		var wu := -1.0 if fmod(t * 20.0, 2.0) < 1.0 else 1.0
		for j in 2:
			_pxline(dp + Vector2(5 - j * 2, 0), dp + Vector2(3 - j * 3, wu * 4.0), Color(0.9, 1.0, 1.0, 0.8))


# ---- angkor: stone faces in the roots of a strangler fig

## A tower with a face on it. lid 0 is asleep, 1 is wide awake.
func _facetower(x: float, base: float, s: float, lid: float, lit: Color) -> void:
	var sh := lit.darkened(0.22)
	var dk := lit.darkened(0.45)
	var y := base - 62.0 * s
	# the lotus crown, course by course
	for k in 5:
		var hw := (21.0 - k * 4.0) * s
		var cy := y - k * 6.0 * s
		draw_rect(Rect2(x - hw, cy - 6 * s, hw * 2, 6 * s + 0.5), lit if k % 2 else lit.darkened(0.08))
		draw_rect(Rect2(x + hw * 0.4, cy - 6 * s, hw * 0.6, 6 * s + 0.5), sh)
		draw_rect(Rect2(x - hw - 1, cy - 6 * s, hw * 2 + 2, 1), lit.lightened(0.15))
		for j in 5:
			draw_rect(Rect2(x - hw + (j + 0.5) * hw * 0.4 - 1, cy - 4 * s, 2 * s, 3 * s), dk)
	# the head
	draw_rect(Rect2(x - 25 * s, y, 50 * s, 62 * s), sh)
	_poly([Vector2(x - 20 * s, y), Vector2(x + 20 * s, y), Vector2(x + 22 * s, y + 28 * s), Vector2(x + 15 * s, y + 50 * s), Vector2(x + 7 * s, y + 57 * s), Vector2(x - 7 * s, y + 57 * s), Vector2(x - 15 * s, y + 50 * s), Vector2(x - 22 * s, y + 28 * s)], lit)
	# diadem
	draw_rect(Rect2(x - 21 * s, y + 3 * s, 42 * s, 5 * s), sh)
	for j in 9:
		draw_rect(Rect2(x - 19.5 * s + j * 4.5 * s, y + 4 * s, 2.5 * s, 3 * s), lit.lightened(0.15))
	# ears, long with old earrings
	for sd in [-1.0, 1.0]:
		draw_rect(Rect2(x + sd * 23 * s - 2 * s, y + 18 * s, 4 * s, 26 * s), lit.darkened(0.1))
		draw_rect(Rect2(x + sd * 23 * s - 1 * s, y + 34 * s, 2 * s, 7 * s), dk)
		# brow, and the eye beneath it
		_poly([Vector2(x + sd * 3 * s, y + 17 * s), Vector2(x + sd * 10 * s, y + 13 * s), Vector2(x + sd * 18 * s, y + 17 * s), Vector2(x + sd * 10 * s, y + 15.5 * s)], dk)
		_ellipse(Vector2(x + sd * 10 * s, y + 22 * s), 7.0 * s, 3.6 * s, lit.lightened(0.12))
		if lid > 0.1:
			_ellipse(Vector2(x + sd * 10 * s, y + 23 * s), 6.0 * s, 3.0 * s * lid, Color("#2c2c24"))
			if not _fair():
				_glow(Vector2(x + sd * 10 * s, y + 23 * s), 9.0 * s * lid, 0.25)
			draw_circle(Vector2(x + sd * 10 * s, y + 23 * s), 2.2 * s * lid, _em(Color("#ffd870")))
		else:
			for j in 7:
				draw_rect(Rect2(roundf(x + sd * 10 * s + (j - 3) * 2 * s), roundf(y + 24 * s + (1.0 - absf(j - 3) / 3.0) * 1.6 * s), 2 * s, 1), dk)
	# a broad nose and that smile
	_poly([Vector2(x - 2 * s, y + 18 * s), Vector2(x + 2 * s, y + 18 * s), Vector2(x + 6 * s, y + 34 * s), Vector2(x - 6 * s, y + 34 * s)], lit.lightened(0.1))
	_poly([Vector2(x + 2 * s, y + 18 * s), Vector2(x + 6 * s, y + 34 * s), Vector2(x + 2 * s, y + 34 * s)], sh)
	draw_rect(Rect2(x - 5 * s, y + 34 * s, 10 * s, 1.5), dk)
	_poly([Vector2(x - 14 * s, y + 39 * s), Vector2(x - 4 * s, y + 39.5 * s), Vector2(x, y + 40.5 * s), Vector2(x + 4 * s, y + 39.5 * s), Vector2(x + 14 * s, y + 39 * s), Vector2(x + 8 * s, y + 47 * s), Vector2(x - 8 * s, y + 47 * s)], lit.lightened(0.14))
	for j in 13:
		var jf := absf(j - 6) / 6.0
		draw_rect(Rect2(roundf(x + (j - 6) * 2.2 * s), roundf(y + (43.0 - jf * jf * 4.0) * s), 2.2 * s + 0.5, 1), dk)
	# the joints between the blocks it was built of, and the damp
	for k in 5:
		draw_rect(Rect2(x - 25 * s, y + (11 + k * 11) * s, 50 * s, 1), Color(0.1, 0.12, 0.08, 0.25))
		draw_rect(Rect2(x - 18 * s + float((k * 17) % 36) * s, y + k * 11 * s, 1, 11 * s), Color(0.1, 0.12, 0.08, 0.25))
		draw_rect(Rect2(x - 24 * s + float((k * 23) % 44) * s, y + (4 + k * 10) * s, 4 * s, 3 * s), Color(0.42, 0.56, 0.34, 0.55))


## A root poured down over stone from a to b, w thick at the top.
func _root(a: Vector2, b: Vector2, w: float, ph: float) -> void:
	var pv := a
	for k in 8:
		var f := (k + 1) / 8.0
		var np := a.lerp(b, f) + Vector2(sin(f * 7.0 + ph) * 3.0 * sin(f * PI), 0)
		var ww := maxf(w * (1.0 - f * 0.55), 1.5)
		draw_line(pv, np + Vector2(0, 1), Color("#8c8068"), ww)
		draw_line(pv + Vector2(-ww * 0.25, 0), np + Vector2(-ww * 0.25, 1), Color("#c0b494"), maxf(ww * 0.35, 1.0))
		pv = np


func _monkey(x: float, base: float, dir: float, ph: float, alarm: bool) -> void:
	var mc := Color("#8c6c4c")
	var h := -2.0 if alarm else 0.0
	draw_line(Vector2(x - dir * 3, base - 1), Vector2(x - dir * 7, base + 5 + sin(t * 1.5 + ph) * 1.5), mc.darkened(0.15), 1.5)
	_ellipse(Vector2(x, base - 4), 3.2, 4.0, mc)
	draw_rect(Rect2(x - 3, base - 1, 6, 1), mc.darkened(0.25))
	draw_circle(Vector2(x + dir, base - 9 + h), 2.8, mc)
	draw_rect(Rect2(x + dir * 2 - 1, base - 10 + h, 3, 3), Color("#e4bc98"))
	draw_rect(Rect2(x + dir * 2, base - 9 + h, 1, 1), Color("#20140c"))
	if alarm:
		draw_line(Vector2(x - 2, base - 6), Vector2(x - 5, base - 12), mc, 1.5)
		draw_line(Vector2(x + 2, base - 6), Vector2(x + 5, base - 12), mc, 1.5)
	elif sin(t * 0.6 + ph) > 0.0:
		draw_line(Vector2(x + dir * 2, base - 5), Vector2(x + dir * 4, base - 8 + sin(t * 10.0) * 1.0), mc, 1.5)


func _bg_angkor() -> void:
	_sky(["#78a894", "#88b49c", "#98c0a4", "#a8c8a8", "#b8d0ac", "#c8d8b4", "#d4dcb8", "#dce0bc"])
	# jungle behind jungle
	for i in 30:
		draw_circle(Vector2(-8 + i * 9.4, 52 + float((i * 17) % 16)), 10.0, Color("#84a884"))
	for i in 30:
		draw_circle(Vector2(-4 + i * 9.4, 68 + float((i * 11) % 12)), 10.0, Color("#648c68"))
	draw_rect(Rect2(-8, 63, W + 16, 39), Color("#648c68"))
	var sc := _since_crit()
	var wake := smoothstep(0.1, 0.5, sc) * (1.0 - smoothstep(2.6, 3.6, sc))
	# the far towers, then the near one
	_facetower(48.0, 96.0, 0.6, wake, Color("#a0aa94"))
	_facetower(204.0, 96.0, 0.62, wake, Color("#a0aa94"))
	for i in 5:
		var hx := fmod(i * 71.0 + t * 3.0, W + 100.0) - 50.0
		_ellipse(Vector2(hx, 84.0 + (i % 3) * 4.0), 46.0, 5.0, Color(0.9, 0.95, 0.85, 0.20))
	# the gallery wall with its dancers
	var wl := Color("#948e78")
	draw_rect(Rect2(-8, 78, 100, 24), wl)
	draw_rect(Rect2(164, 78, 100, 24), wl)
	for x0 in [-8.0, 164.0]:
		draw_rect(Rect2(x0, 75, 100, 4), Color("#b4ac90"))
		draw_rect(Rect2(x0, 79, 100, 1), Color("#645e50"))
		for k in 5:
			var ax: float = x0 + 12.0 + k * 19.0
			draw_rect(Rect2(ax - 6, 82, 12, 18), Color("#746e5e"))
			if look == "night":
				# somebody still keeps the lamps
				_glow(Vector2(ax, 94), 11.0)
				draw_rect(Rect2(ax - 6, 82, 12, 18), _em(Color(0.9, 0.5, 0.2, 0.35)))
			# an apsara in each niche
			draw_rect(Rect2(ax - 1, 83, 3, 3), Color("#b4ac90"))
			_poly([Vector2(ax - 1, 86), Vector2(ax + 2, 86), Vector2(ax + 3, 98), Vector2(ax - 3, 98)], Color("#b4ac90"))
			var sd := 1.0 if k % 2 else -1.0
			draw_line(Vector2(ax, 88), Vector2(ax + 4 * sd, 85), Color("#b4ac90"), 1.5)
			draw_line(Vector2(ax, 88), Vector2(ax - 4 * sd, 91), Color("#b4ac90"), 1.5)
			if look == "night":
				draw_rect(Rect2(ax - 5, 97, 3, 3), Color("#c87848"))
				draw_rect(Rect2(ax - 4, 95 - roundf(maxf(sin(t * 9.0 + ax), 0.0)), 1, 3), _em(Color("#ffe08c")))
	_facetower(128.0, 102.0, 1.12, wake, Color("#b8b498"))
	# the fig that is eating the right-hand gallery
	_poly([Vector2(212, -8), Vector2(240, -8), Vector2(236, 40), Vector2(244, 72), Vector2(206, 74), Vector2(214, 40)], Color("#a09478"))
	_poly([Vector2(216, -8), Vector2(224, -8), Vector2(221, 40), Vector2(218, 72), Vector2(211, 72), Vector2(218, 40)], Color("#c8bc9c"))
	for k in 4:
		draw_rect(Rect2(230 + k * 2, 4 + k * 13, 2, 14), Color("#807458"))
	for r in [[212.0, 178.0, 7.0], [216.0, 194.0, 6.0], [224.0, 212.0, 8.0], [230.0, 228.0, 6.0], [238.0, 244.0, 7.0], [242.0, 260.0, 6.0]]:
		_root(Vector2(r[0], 68), Vector2(r[1], 106), r[2], r[0])
	# and one thin root feeling its way across the great face
	_root(Vector2(143, 12), Vector2(153, 102), 4.0, 1.0)
	_root(Vector2(151, 44), Vector2(142, 74), 2.5, 2.4)
	for i in 14:
		var lp := Vector2(188 + (i * 19) % 78, -4 + float((i * 7) % 13))
		draw_circle(lp + Vector2(sin(t * 0.8 + i) * 1.0, 0), 8.0, Color("#3c6c40") if i % 2 else Color("#4c8048"))
	for k in 6:
		_vine([6.0, 20.0, 84.0, 176.0, 190.0, 252.0][k], -8.0, [34, 22, 18, 30, 20, 40][k], Color("#4c7444"), Color("#6c9c58"), k * 1.3)
	# shafts of sun
	for k in (3 if _fair() else 0):
		var sx := 20.0 + k * 44.0
		_poly([Vector2(sx, -8), Vector2(sx + 14, -8), Vector2(sx + 66, 170), Vector2(sx + 28, 170)], Color(1, 0.96, 0.7, 0.07 + 0.03 * sin(t * 0.5 + k * 2.0)))
	# monkeys on the ledge
	var al := sc < 2.5
	_monkey(18.0, 75.0, 1.0, 0.0, al)
	_monkey(28.0, 75.0, -1.0, 1.0, al)
	_monkey(72.0, 75.0 - absf(sin(t * 5.0)) * (4.0 if al else 0.0), 1.0, 2.5, al)
	_monkey(186.0, 75.0, -1.0, 4.0, al)
	# paving, lifted by roots, with a lily pool along the back
	_floor([["#808468", 6], ["#8c8c70", 8], ["#989678", 12], ["#a09c80", 16], ["#a8a286", 16], ["#a09a7c", 24]])
	for y in [106.0, 114.0, 126.0, 142.0, 160.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#68685a"))
	for r in 5:
		for k in 9:
			var bx := -8.0 + k * (24.0 + r * 5.0) + (r % 2) * 12.0
			draw_rect(Rect2(bx, [100.0, 107.0, 115.0, 127.0, 143.0][r], 1, [6.0, 7.0, 11.0, 15.0, 17.0][r]), Color("#68685a"))
	for i in 32:
		var mp := Vector2(float((i * 73) % (W + 10)) - 5.0, 103.0 + float((i * 31) % 72))
		draw_rect(Rect2(mp, Vector2(4 + i % 5, 2)), Color("#7c9858") if i % 2 else Color("#6c8850"))
	_root(Vector2(250, 104), Vector2(204, 168), 7.0, 0.4)
	_root(Vector2(262, 112), Vector2(236, 176), 8.0, 2.0)
	for p in [[20.0, 118.0, 26.0], [34.0, 164.0, 30.0]]:
		var pc := Vector2(p[0], p[1])
		_ellipse(pc, p[2], float(p[2]) * 0.22, Color("#6c9c94"))
		_ellipse(pc + Vector2(-3, -1), float(p[2]) * 0.7, float(p[2]) * 0.1, Color("#a4ccb8"))
		for k in 4:
			var lq := pc + Vector2(-15 + k * 10, sin(k * 2.3) * 3.0)
			_ellipse(lq, 4.0, 1.5, Color("#4c8850"))
			if k % 2 == 0:
				draw_circle(lq + Vector2(0, -2), 2.0, Color("#f090b0"))
				draw_rect(Rect2(lq.x - 0.5, lq.y - 3, 1, 1), Color("#fff0a0"))
	# a monk crossing the causeway with an umbrella against the leaves
	var mx := fmod(t * 7.0, W + 120.0) - 30.0
	if mx < W + 12.0:
		var my := 107.0 - absf(sin(t * 4.0)) * 0.8
		draw_rect(Rect2(mx - 3, my - 14, 6, 13), Color("#f08828"))
		draw_rect(Rect2(mx - 3, my - 14, 2, 13), Color("#f8a848"))
		draw_circle(Vector2(mx, my - 17), 2.6, Color("#c89068"))
		if look == "night":
			# a lantern in place of the umbrella's shade
			_glow(Vector2(mx + 6, my - 8), 13.0)
			draw_rect(Rect2(mx + 5, my - 10, 3, 4), _em(Color("#ffd070")))
		draw_rect(Rect2(mx + 3, my - 26, 1, 16), Color("#604830"))
		_poly([Vector2(mx - 7, my - 22), Vector2(mx + 3, my - 28), Vector2(mx + 13, my - 22)], Color("#d8503c"))
	_fireflies()
	for i in 7:
		var lf := fmod(t * 0.09 + i * 0.143, 1.0)
		draw_rect(Rect2(fmod(i * 47.0 + sin(t + i) * 10.0 + lf * 30.0, W), lf * 170.0, 2, 1), Color("#b0b850"))


# ---- rice terraces: steps of sky down a mountainside

func _ricefarmer(x: float, base: float, s: float, stoop: float, shirt: Color) -> void:
	var hip := Vector2(x, base - 7 * s)
	var hd := hip + Vector2(lerpf(1.0, 7.0, stoop), lerpf(-9.0, -3.0, stoop)) * s
	draw_line(hip + Vector2(-1, 0) * s, Vector2(x - 2 * s, base), Color("#3c4458"), maxf(2.0 * s, 1.5))
	draw_line(hip + Vector2(1, 0) * s, Vector2(x + 2 * s, base), Color("#3c4458"), maxf(2.0 * s, 1.5))
	draw_line(hip, hd, shirt, maxf(4.0 * s, 2.0))
	draw_line(hd.lerp(hip, 0.3), Vector2(hd.x + 2 * s, lerpf(hip.y, base - 1, stoop)), Color("#d8a078"), maxf(1.5 * s, 1.0))
	_poly([hd + Vector2(-5, 0) * s, hd + Vector2(0, -5) * s, hd + Vector2(5, 0) * s], Color("#ecd8a0"))
	draw_rect(Rect2(hd.x - 5 * s, hd.y, 10 * s, 1), Color("#b89860"))


func _buffalo(x: float, base: float, dir: float, startle: float) -> void:
	var bc := Color("#545060")
	var stp := sin(t * 2.4) * 2.0
	for k in 4:
		draw_rect(Rect2(x + [-9.0, -5.0, 5.0, 9.0][k] - 1.5 + (stp if k % 2 else -stp) * 0.6, base - 8, 3, 8), bc.darkened(0.2))
	_ellipse(Vector2(x, base - 12), 13.0, 7.0, bc)
	_ellipse(Vector2(x - dir, base - 15), 10.0, 3.5, bc.lightened(0.12))
	draw_line(Vector2(x - dir * 12, base - 14), Vector2(x - dir * (15 + sin(t * 3.0) * 2.0), base - 5), bc.darkened(0.2), 1.5)
	var hy := base - 13 - startle * 6.0 + sin(t * 1.1) * 1.0
	var hx := x + dir * 15
	_ellipse(Vector2(hx, hy), 5.0, 4.0, bc)
	_ellipse(Vector2(hx + dir * 4, hy + 2), 3.0, 2.5, bc.lightened(0.25))
	draw_rect(Rect2(hx + dir - 0.5, hy - 2, 1, 1), Color("#f8f0d0"))
	draw_line(Vector2(hx - dir, hy - 3), Vector2(hx - dir * 6, hy - 6), Color("#d0c8b8"), 2.0)
	draw_line(Vector2(hx - dir * 6, hy - 6), Vector2(hx - dir * 9, hy - 5), Color("#f0e8d8"), 1.5)


func _egret(p: Vector2, fly: float, ph: float) -> void:
	var wc := Color("#fcfcf8")
	if fly > 0.0:
		var fp := sin(t * 9.0 + ph) * 5.0
		draw_rect(Rect2(p.x - 4, p.y, 9, 2), wc)
		draw_rect(Rect2(p.x - 9, p.y + 1, 5, 1), Color("#404048"))
		draw_rect(Rect2(p.x + 5, p.y, 2, 1), Color("#e8a830"))
		_poly([p + Vector2(-2, 0), p + Vector2(3, 0), p + Vector2(-2, -fp - 1.0)], wc)
		_poly([p + Vector2(-1, 1), p + Vector2(4, 1), p + Vector2(1, -fp * 0.7 - 2.0)], Color("#d8e0e8"))
	else:
		var peck := 3.0 if fmod(t + ph, 3.0) < 0.3 else 0.0
		draw_rect(Rect2(p.x, p.y - 5, 1, 5), Color("#404048"))
		_ellipse(p + Vector2(0, -7), 3.5, 2.2, wc)
		draw_rect(Rect2(p.x + 3, p.y - 12 + peck, 1, 5), wc)
		draw_rect(Rect2(p.x + 3, p.y - 13 + peck, 2, 2), wc)
		draw_rect(Rect2(p.x + 5, p.y - 12 + peck, 2, 1), Color("#e8a830"))


func _bg_riceterraces() -> void:
	_sky(["#6c9cd0", "#80acd8", "#98bce0", "#b4cce4", "#d0d8e0", "#ecdcd0", "#f8dcb8", "#fce0b0"])
	if look == "day":
		draw_circle(Vector2(172, 32), 18.0, Color(1, 0.95, 0.75, 0.25))
		draw_circle(Vector2(172, 32), 8.0, Color("#fff8dc"))
	_clouds(Color("#fcf8f0"), Color("#dcd8e0"))
	# mountains, each paler than the last
	var far := Color("#98b0c4")
	for m in 3:
		var pts: Array = []
		for k in 14:
			var mx := -10.0 + k * 21.5
			pts.append(Vector2(mx, 48.0 + m * 9.0 - absf(sin(k * 1.3 + m * 2.1)) * 20.0 + float((k * 7) % 5)))
		pts.append(Vector2(270, 104))
		pts.append(Vector2(-10, 104))
		_poly(pts, far.lerp(Color("#5c8c6c"), m * 0.42))
		for k in 4:
			var fx0 := fmod(k * 83.0 + m * 40.0 + t * (1.5 + m), W + 120.0) - 60.0
			_ellipse(Vector2(fx0, 58.0 + m * 9.0), 44.0, 4.0, Color(1, 0.98, 0.94, 0.28))
	# the terraces, top to bottom: water, then the wall that holds it up
	var sc := _since_crit()
	var sky := [Color("#b4cce4"), Color("#c8d4e4"), Color("#dcd8dc"), Color("#f0dccc"), Color("#f4dcbc"), Color("#d0dce4"), Color("#b8d0e8")]
	var gleam := _em(Color("#fffcec"))
	if look != "day":
		# every step holds a piece of whatever sky there is
		for k in 7:
			sky[k] = _em(Color(LOOKS[look]["sky"][7 - int(k * 0.7)]).lightened(0.10))
		gleam = _em(Color("#ffe0a0") if look == "dusk" else Color("#c4d0ee"))
	var shiny := look == "day" or look == "dusk" or look == "night"
	for k in 7:
		var y0 := 58.0 + k * 6.2 + k * k * 0.12
		var wall := 2.4 + k * 0.35
		var top: Array = []
		var lip: Array = []
		for j in 19:
			var x := -10.0 + j * 15.4
			var side := (x - 128.0) / 128.0
			var y := y0 - side * side * (15.0 - k * 2.2) + sin(x * 0.045 + k * 1.9) * (3.6 - k * 0.25) + sin(x * 0.11 + k) * 0.9
			y = minf(y, 101.0)
			lip.append(Vector2(x, y))
			top.append(Vector2(x, y + wall))
		var a: Array = lip.duplicate()
		a.append(Vector2(268, 104))
		a.append(Vector2(-10, 104))
		_poly(a, Color("#4c8048") if k % 2 else Color("#588c4c"))
		for j in 18:
			draw_line(lip[j], lip[j + 1], Color("#a0c468"), 1.5)
		var b: Array = top.duplicate()
		b.append(Vector2(268, 106))
		b.append(Vector2(-10, 106))
		_poly(b, sky[k])
		# a glitter path under the sun, and green rows coming up
		for j in (5 if shiny else 0):
			var gx := 172.0 + sin(t * 1.5 + j * 2.6 + k) * (5.0 + k * 1.5)
			var gi := clampi(int((gx + 10.0) / 15.4), 0, 18)
			draw_rect(Rect2(gx, top[gi].y + 1.0 + fmod(j, 3), 3 + j % 3, 1), gleam)
		for j in 30:
			if (j * 5 + k * 3) % 4 == 0:
				continue
			var rx := -6.0 + j * 9.0 + float((k * 5) % 8)
			var ri := clampf((rx + 10.0) / 15.4, 0.0, 17.99)
			var ry := lerpf(top[int(ri)].y, top[int(ri) + 1].y, ri - int(ri)) + 2.0
			if ry < 100.0:
				draw_rect(Rect2(roundf(rx + sin(t * 1.6 + rx * 0.05) * 0.6), roundf(ry), 1, 2), Color("#68a44c"))
		if look == "night" and k % 2 == 1:
			# somebody going home along the dike with a lantern
			var wx := 128.0 + sin(t * 0.12 + k * 1.7) * 105.0
			var wi := clampi(int((wx + 10.0) / 15.4), 0, 17)
			var wy: float = lerpf(lip[wi].y, lip[wi + 1].y, (wx + 10.0) / 15.4 - wi)
			_glow(Vector2(wx + 3, wy - 4), 7.0 + k, 0.14)
			draw_rect(Rect2(wx - 1, wy - 7, 2, 7), Color("#202838"))
			draw_rect(Rect2(wx - 3, wy - 8, 6, 1), Color("#b89860"))
			draw_rect(Rect2(wx + 2, wy - 5, 2, 2), _em(Color("#ffe08c")))
			draw_rect(Rect2(wx + 1, wy + 3, 3, 1), _em(Color(1, 0.8, 0.4, 0.5)))
	# a village on the shoulder of the hill
	for h in [[18.0, 58.0, 1.0], [36.0, 63.0, 0.85], [232.0, 60.0, 0.95]]:
		var hx: float = h[0]
		var hy: float = h[1]
		var hs: float = h[2]
		for sd in [-6.0, 5.0]:
			draw_rect(Rect2(hx + sd * hs, hy - 5 * hs, 2 * hs, 6 * hs), Color("#5c4430"))
		draw_rect(Rect2(hx - 8 * hs, hy - 12 * hs, 16 * hs, 8 * hs), Color("#946c48"))
		_window_pane(Rect2(hx - 2 * hs, hy - 10 * hs, 4 * hs, 6 * hs), Color("#402c20"), 1 if hs > 0.9 else 2)
		_poly([Vector2(hx - 12 * hs, hy - 10 * hs), Vector2(hx - 4 * hs, hy - 20 * hs), Vector2(hx + 4 * hs, hy - 20 * hs), Vector2(hx + 12 * hs, hy - 10 * hs)], Color("#c0a068"))
		draw_rect(Rect2(hx - 12 * hs, hy - 11 * hs, 24 * hs, 1), Color("#8c7040"))
		for k in 3:
			var sf := fmod(t * 0.2 + k / 3.0 + hx, 1.0)
			draw_circle(Vector2(hx + 3 + sf * 8.0, hy - 21 * hs - sf * 14.0), 1.5 + sf * 2.5, Color(0.95, 0.95, 0.97, 0.45 * (1.0 - sf)))
	# people at work
	var look_up := 1.0 - smoothstep(0.1, 0.4, sc) * (1.0 - smoothstep(2.5, 3.5, sc))
	for f in [[60.0, 80.0, 0.6, 0.0], [72.0, 81.0, 0.6, 1.1], [204.0, 80.0, 0.6, 2.2], [112.0, 90.0, 0.75, 0.6]]:
		if look == "night":
			break
		var fw: float = f[3]
		_ricefarmer(f[0], f[1], f[2], (0.55 + 0.45 * sin(t * 1.6 + fw)) * look_up, Color("#b04848") if fw > 0.8 else Color("#4868a0"))
	# the nearest paddy, with its sky in it
	draw_rect(Rect2(-8, 100, W + 16, 26), Color("#a8c8e0"))
	for y in 26:
		if y % 5 == 0:
			var wc := Color("#b8d0e4").lerp(Color("#94bcdc"), y / 25.0)
			if look != "day":
				wc = _em(Color(LOOKS[look]["sky"][4 - int(y / 8.0)]).lightened(0.08))
			draw_rect(Rect2(-8, 100 + y, W + 16, 5), wc)
	draw_rect(Rect2(-8, 100, W + 16, 1), Color("#88ac60"))
	for k in (4 if _fair() else 0):
		var rcx := fmod(k * 83.0 + t * (4.0 + k * 1.5), W + 80.0) - 40.0
		_ellipse(Vector2(rcx, 106 + k * 4), 16.0, 2.0, Color(1, 1, 1, 0.35))
	for j in (9 if shiny else 0):
		draw_rect(Rect2(168 + sin(t * 1.3 + j * 1.7) * (4.0 + j), 101 + j * 2.6, 6 + j % 4, 1), Color("#fffbe4") if look == "day" else gleam)
	for r in 3:
		for j in 24:
			var sx := -6.0 + j * 11.6 + r * 4.0
			if sx > 200.0 and r < 2:
				continue
			var bend := sin(t * 1.6 + sx * 0.05) * 1.5
			var sy := 109.0 + r * 7.0
			draw_rect(Rect2(sx, sy - 3, 1, 4), Color("#5c9844"))
			draw_rect(Rect2(roundf(sx - 1 + bend * 0.5), sy - 5 - r * 0.5, 1, 3), Color("#78b450"))
			draw_rect(Rect2(roundf(sx + 1 + bend), sy - 5, 1, 3), Color("#8cc45c"))
			draw_rect(Rect2(sx, sy + 1, 1, 2), Color("#7ca4a0"))
	# the buffalo, resting between furrows
	var st := clampf(1.5 - sc, 0.0, 1.0)
	_ellipse(Vector2(232, 119), 17.0, 2.5, Color(0.25, 0.35, 0.45, 0.4))
	_buffalo(232.0 + sin(t * 0.15) * 4.0, 119.0, -1.0, st)
	# the dike they are fighting on
	draw_rect(Rect2(-8, 125, W + 16, 46), Color("#987850"))
	draw_rect(Rect2(-8, 125, W + 16, 5), Color("#88a850"))
	draw_rect(Rect2(-8, 130, W + 16, 2), Color("#7c9048"))
	draw_rect(Rect2(-8, 146, W + 16, 12), Color("#a4845c"))
	draw_rect(Rect2(-8, 164, W + 16, 5), Color("#7c9c48"))
	for i in 40:
		var gx2 := float((i * 53) % (W + 14)) - 7.0
		var gy := 124.0 if i % 2 else 165.0
		draw_rect(Rect2(gx2, gy - 2 - i % 3, 1, 5), Color("#a4c860") if i % 3 else Color("#6c9040"))
		draw_rect(Rect2(float((i * 71) % (W + 14)) - 7.0, 134 + (i * 13) % 29, 2 + i % 3, 1), Color("#806440") if i % 2 else Color("#bc9c70"))
	draw_rect(Rect2(-8, 169, W + 16, 14), Color("#9cc0dc") if look == "day" else _em(Color(LOOKS[look]["sky"][1]).lightened(0.08)))
	# a yoke and two baskets of seedlings, set down in a hurry
	for bx in [14.0, 38.0]:
		_poly([Vector2(bx - 7, 136), Vector2(bx + 7, 136), Vector2(bx + 5, 145), Vector2(bx - 5, 145)], Color("#b08848"))
		draw_rect(Rect2(bx - 7, 136, 14, 2), Color("#d4b070"))
		for k in 6:
			draw_rect(Rect2(bx - 5 + k * 2, 131 - k % 2, 1, 5), Color("#7cc04c"))
	draw_line(Vector2(6, 148), Vector2(48, 146), Color("#74542c"), 2.0)
	# egrets: fishing, until a critical sends them up
	_fireflies()
	for k in (0 if look == "night" else 4):
		var home := Vector2([88.0, 106.0, 152.0, 196.0][k], [112.0, 118.0, 110.0, 120.0][k])
		if sc < 6.0:
			var f2 := maxf(sc - k * 0.08, 0.0)
			if f2 < 3.2:
				_egret(home + Vector2(f2 * (34.0 + k * 8.0), -7.0 - f2 * (34.0 - k * 3.0)), 1.0, k * 1.7)
			else:
				# and back again from the other side
				var bk := clampf((f2 - 3.2) / 2.6, 0.0, 1.0)
				_egret(Vector2(lerpf(-20.0 - k * 12.0, home.x, bk), lerpf(30.0, home.y - 7.0, bk * bk)), 1.0 if bk < 1.0 else 0.0, k * 1.7)
		else:
			_egret(home, 0.0, k * 1.7)


# ---- giant chessboard: Morphy's Opera Game, Paris 1858, replayed move by move

const CHESS_GAME := "e2e4 e7e5 g1f3 d7d6 d2d4 c8g4 d4e5 g4f3 d1f3 d6e5 f1c4 g8f6 f3b3 d8e7 b1c3 c7c6 c1g5 b7b5 c3b5 c6b5 c4b5 b8d7 e1c1 a8d8 d1d7 d8d7 h1d1 e7e6 b5d7 f6d7 b3b8 d7b8 d1d8"
const CHESS_PACE := 2.2
var _chess_moves: PackedStringArray = CHESS_GAME.split(" ")


func _chess_sq(s: String, i: int) -> Vector2i:
	return Vector2i(s.unicode_at(i) - 97, s.unicode_at(i + 1) - 49)


## Where a square's centre falls on screen: (x, y, scale). Files run 0-7 left
## to right, ranks 0-7 from our side to the far one.
func _chess_at(file: float, rank: float) -> Vector3:
	var s := 1.0 / (1.0 + rank * 0.09)
	return Vector3(128.0 + (file - 4.0) * 28.5 * s, 105.0 - (1.0 - s) * 112.0, s)


func _chessman(p: Vector2, kind: String, s: float, white: bool, tip: float = 0.0) -> void:
	var c := Color("#f0e4c8") if white else Color("#4c3c54")
	var d := Color("#b8a488") if white else Color("#2c2234")
	var l := Color("#fffcf0") if white else Color("#88749c")
	draw_set_transform(p, tip, Vector2(s, s))
	_ellipse(Vector2(0, 0), 7.0, 2.4, d)
	_ellipse(Vector2(0, -2), 6.2, 2.2, c)
	var h: float = {"P": 12.0, "R": 15.0, "N": 13.0, "B": 19.0, "Q": 23.0, "K": 25.0}[kind]
	var w := 2.6 if kind == "P" else 3.2
	if kind != "N":
		_poly([Vector2(-5, -3), Vector2(-w, -h * 0.5), Vector2(-w, -h + 4), Vector2(w, -h + 4), Vector2(w, -h * 0.5), Vector2(5, -3)], c)
		_poly([Vector2(1, -3), Vector2(1, -h + 4), Vector2(w, -h + 4), Vector2(w, -h * 0.5), Vector2(5, -3)], d)
		draw_rect(Rect2(-w + 0.5, -h + 5, 1, h - 9), l)
		draw_rect(Rect2(-w - 1.5, -h + 3, w * 2 + 3, 2), c)
	match kind:
		"P":
			draw_circle(Vector2(0, -h), 3.8, c)
			draw_circle(Vector2(1.5, -h + 0.8), 2.2, d)
			draw_rect(Rect2(-2, -h - 2, 2, 1), l)
		"R":
			draw_rect(Rect2(-5, -h - 2, 10, 5), c)
			draw_rect(Rect2(2, -h - 2, 3, 5), d)
			for k in 3:
				draw_rect(Rect2(-5 + k * 3.8, -h - 4, 2.4, 2.5), c if k < 2 else d)
		"B":
			_ellipse(Vector2(0, -h), 3.8, 5.2, c)
			_ellipse(Vector2(1.4, -h + 1), 2.2, 3.8, d)
			draw_line(Vector2(-1, -h - 3), Vector2(2, -h), l if not white else Color("#806c58"), 1.2)
			draw_circle(Vector2(0, -h - 6), 1.4, c)
		"N":
			_poly([Vector2(-5, -3), Vector2(-3, -10), Vector2(-7, -9), Vector2(-8, -12), Vector2(-2, -18), Vector2(-1, -21), Vector2(2, -18), Vector2(5, -13), Vector2(5, -3)], c)
			_poly([Vector2(2, -18), Vector2(5, -13), Vector2(5, -3), Vector2(2, -3), Vector2(3, -11)], d)
			draw_rect(Rect2(-3, -15, 1.5, 1.5), Color("#201820") if white else Color("#e0b0f0"))
			draw_rect(Rect2(-7, -11, 2, 1), d)
		"Q":
			_poly([Vector2(-4, -h + 3), Vector2(-6, -h - 4), Vector2(-3, -h - 1), Vector2(-1.5, -h - 6), Vector2(0, -h - 1), Vector2(1.5, -h - 6), Vector2(3, -h - 1), Vector2(6, -h - 4), Vector2(4, -h + 3)], c)
			draw_rect(Rect2(-4, -h + 1, 8, 2), Color("#e8b840"))
		"K":
			_poly([Vector2(-4, -h + 3), Vector2(-5, -h - 3), Vector2(5, -h - 3), Vector2(4, -h + 3)], c)
			draw_rect(Rect2(-4, -h + 1, 8, 2), Color("#e8b840"))
			draw_rect(Rect2(-1, -h - 10, 2, 8), l)
			draw_rect(Rect2(-3, -h - 8, 6, 2), l)
	draw_set_transform(Vector2.ZERO)


func _bg_giantchess() -> void:
	# a study at midnight, somewhere far above
	draw_rect(Rect2(-8, -8, W + 16, 120), Color("#241a28"))
	for side in 2:
		var bx := -8.0 if side == 0 else 186.0
		for r in 4:
			var sy := 18.0 + r * 20.0
			for k in 13:
				var bh := 12.0 + float((k * 7 + r * 5 + side) % 5)
				draw_rect(Rect2(bx + k * 6, sy - bh, 5, bh), Color.from_hsv(fmod(k * 0.29 + r * 0.17, 1.0), 0.4, 0.30))
				draw_rect(Rect2(bx + k * 6 + 1, sy - bh + 3, 3, 1), Color("#8c6c40"))
			draw_rect(Rect2(bx, sy, 78, 2), Color("#54382c"))
	var gl := 0.5 + 0.5 * sin(t * 3.1) * sin(t * 1.7)
	for k in 3:
		draw_circle(Vector2(38, 30), 44.0 - k * 12.0 + gl * 2.0, Color(1, 0.7, 0.3, 0.07))
	draw_rect(Rect2(36, 36, 4, 24), Color("#b08840"))
	_poly([Vector2(24, 36), Vector2(30, 18), Vector2(46, 18), Vector2(52, 36)], Color("#f0b858"))
	_poly([Vector2(32, 36), Vector2(34, 18), Vector2(42, 18), Vector2(44, 36)], Color("#ffe09c"))
	# which move are we on
	var n := _chess_moves.size()
	var clock := fmod(t, n * CHESS_PACE + 9.0)
	var ply := mini(int(clock / CHESS_PACE), n)
	var into := clock - ply * CHESS_PACE
	var board := {}
	for f in 8:
		board[Vector2i(f, 0)] = "RNBQKBNR"[f] + "w"
		board[Vector2i(f, 1)] = "Pw"
		board[Vector2i(f, 6)] = "Pb"
		board[Vector2i(f, 7)] = "RNBQKBNR"[f] + "b"
	var taken := []
	var last_to := Vector2i(-1, -1)
	for k in ply:
		var a := _chess_sq(_chess_moves[k], 0)
		var b := _chess_sq(_chess_moves[k], 2)
		if board.has(b):
			taken.append(board[b])
		board[b] = board[a]
		board.erase(a)
		last_to = b
		if _chess_moves[k] == "e1c1":
			board[Vector2i(3, 0)] = board[Vector2i(0, 0)]
			board.erase(Vector2i(0, 0))
	var from := Vector2i(-1, -1)
	var to := Vector2i(-1, -1)
	var mover := ""
	var glide := 0.0
	if ply < n:
		from = _chess_sq(_chess_moves[ply], 0)
		to = _chess_sq(_chess_moves[ply], 2)
		mover = board[from]
		board.erase(from)
		glide = smoothstep(0.5, 1.4, into)
	var at := Vector2(from).lerp(Vector2(to), glide) if ply < n else Vector2(4, 7)
	# the other player, all shadow and cufflinks, following every move
	var sc := _since_crit()
	var shock := clampf(1.6 - sc, 0.0, 1.0)
	var sh := Color("#3c2c40")
	var br := sin(t * 0.9) * 0.8
	_poly([Vector2(58, 66), Vector2(70, 46 + br), Vector2(104, 36 + br), Vector2(152, 36 + br), Vector2(186, 46 + br), Vector2(198, 66)], sh)
	_poly([Vector2(112, 37 + br), Vector2(144, 37 + br), Vector2(128, 60)], Color("#c8bcb0"))
	_poly([Vector2(128, 42 + br), Vector2(121, 38 + br), Vector2(121, 46 + br)], Color("#a03040"))
	_poly([Vector2(128, 42 + br), Vector2(135, 38 + br), Vector2(135, 46 + br)], Color("#a03040"))
	var hy := 22.0 + br - shock * 2.0
	_ellipse(Vector2(128, hy + 2), 13.0, 15.0, Color("#54404c"))
	_ellipse(Vector2(124, hy + 3), 8.0, 12.0, Color("#644c54"))
	draw_rect(Rect2(108, hy - 10 - shock * 3.0, 40, 3), Color("#1c141e"))
	draw_rect(Rect2(115, hy - 34 - shock * 3.0, 26, 25), Color("#1c141e"))
	draw_rect(Rect2(115, hy - 14 - shock * 3.0, 26, 3), Color("#803040"))
	var ex := clampf((at.x - 3.5) * 0.5, -2.0, 2.0)
	for sd in [-5.0, 5.0]:
		if fmod(t, 3.7) > 0.12:
			_ellipse(Vector2(128 + sd, hy), 3.0, 2.0 + shock, Color("#f8ecc8"))
			draw_rect(Rect2(roundf(127.5 + sd + ex), hy - 0.5, 2, 2), Color("#281820"))
		draw_rect(Rect2(124.5 + sd, hy - 5 - shock * 2.0, 7, 1.5), Color("#281a24"))
	_poly([Vector2(128, hy + 8), Vector2(117, hy + 5), Vector2(121, hy + 10)], Color("#281a24"))
	_poly([Vector2(128, hy + 8), Vector2(139, hy + 5), Vector2(135, hy + 10)], Color("#281a24"))
	# he has seen how this one ends
	if ply == n and into > 2.0:
		draw_rect(Rect2(137, hy - 1, 1, 3 + fmod(t * 4.0, 6.0)), Color("#90d0f0"))
	# the board
	var c0 := _chess_at(0.0, -0.35)
	var c1 := _chess_at(0.0, 8.0)
	_poly([Vector2(c0.x - 5, c0.y + 1), Vector2(256 - c0.x + 5, c0.y + 1), Vector2(256 - c1.x + 4, c1.y - 2), Vector2(c1.x - 4, c1.y - 2)], Color("#8c5434"))
	for r in range(7, -1, -1):
		var lo := _chess_at(0.0, r)
		var hi := _chess_at(0.0, r + 1)
		for f in 8:
			var col := Color("#dcc098") if (f + r) % 2 else Color("#784c48")
			var sq := Vector2i(f, r)
			if sq == last_to or sq == from:
				col = col.lerp(Color("#f0d040"), 0.35)
			elif sq == to:
				col = col.lerp(Color("#f0d040"), 0.2 + 0.15 * sin(t * 8.0))
			_poly([Vector2(128 + (f - 4) * 28.5 * lo.z, lo.y), Vector2(128 + (f - 3) * 28.5 * lo.z, lo.y), Vector2(128 + (f - 3) * 28.5 * hi.z, hi.y), Vector2(128 + (f - 4) * 28.5 * hi.z, hi.y)], col)
	# the pieces, far ranks first; a critical makes the whole set jump
	for r in range(7, -1, -1):
		for f in 8:
			var sq2 := Vector2i(f, r)
			if not board.has(sq2):
				continue
			var pc: String = board[sq2]
			var pa := _chess_at(f + 0.5, r + 0.45)
			var hop := maxf(sin(clampf((sc - f * 0.03) * 7.0, 0.0, PI)), 0.0) * 6.0 * pa.z
			var tip := 0.0
			if sq2 == to:
				# about to be taken, and then it is
				tip = smoothstep(0.75, 1.0, glide) * 1.5
			if ply == n and pc == "Kb":
				tip = smoothstep(1.2, 2.0, into) * 1.5
			if into < 1.5 or sq2 != to:
				_chessman(Vector2(pa.x, pa.y - hop), pc[0], pa.z, pc[1] == "w", tip)
		if mover != "" and roundi(at.y) == r:
			var ma := _chess_at(at.x + 0.5, at.y + 0.45)
			var lift := sin(glide * PI) * (14.0 if mover[0] == "N" else 5.0)
			_ellipse(Vector2(ma.x, ma.y), 6.0 * ma.z, 2.0 * ma.z, Color(0, 0, 0, 0.35))
			_chessman(Vector2(ma.x, ma.y - lift), mover[0], ma.z, mover[1] == "w")
	# the edge of the board is the fighters' floor
	draw_rect(Rect2(-8, 108, W + 16, 4), Color("#a8683c"))
	draw_rect(Rect2(-8, 108, W + 16, 1), Color("#d49858"))
	draw_rect(Rect2(-8, 112, W + 16, 12), Color("#8c5030"))
	draw_rect(Rect2(-8, 124, W + 16, 20), Color("#985a36"))
	draw_rect(Rect2(-8, 144, W + 16, 40), Color("#a4643c"))
	for k in 18:
		var gy := 115.0 + float((k * 13) % 60)
		draw_rect(Rect2(float((k * 59) % 250) - 8, gy, 26 + (k * 7) % 30, 1), Color("#7c4428") if k % 2 else Color("#b87848"))
	draw_rect(Rect2(-8, 119, W + 16, 1), Color("#e0b458"))
	for f in 8:
		_text(self, "ABCDEFGH"[f], Vector2(128 + (f - 3.5) * 28.0 - 2, 111), 1, Color("#f0cc7c"))
	draw_rect(Rect2(-8, 168, W + 16, 1), Color("#e0b458"))
	# the fallen, set down at either end
	var wi := 0
	var bi := 0
	for tk in taken:
		var mine: bool = tk[1] == "w"
		var q := wi if mine else bi
		var cxs := 10.0 + (q % 2) * 19.0
		var cp := Vector2(cxs if mine else 256.0 - cxs, 128.0 + (q / 2) * 17.0 + (q % 2) * 3.0)
		_ellipse(cp + Vector2(1, 1), 7.0, 2.0, Color(0.2, 0.08, 0.06, 0.35))
		_chessman(cp, tk[0], 0.72, mine)
		if mine:
			wi += 1
		else:
			bi += 1


# ---- museum at night: the watchman's round, and what happens behind his back

func _frame(x: float, y: float, w: float, h: float) -> void:
	draw_rect(Rect2(x - 3, y - 3, w + 6, h + 6), Color("#8c6c38"))
	draw_rect(Rect2(x - 3, y - 3, w + 6, 1), Color("#d0a858"))
	draw_rect(Rect2(x - 1, y - 1, w + 2, h + 2), Color("#54401c"))


## The tyrannosaur. alive runs 0 (bolted to its stand) to 1 (stretching).
func _rexbones(x: float, base: float, alive: float, jaw: float, turn: float) -> void:
	var b := Color("#e4dcc4")
	var d := Color("#a09c98")
	var br := sin(t * 1.8) * 1.5 * alive
	var hip := Vector2(x - 8, base - 40 + br * 0.5)
	var sho := Vector2(x + 18, base - 46 + br)
	# far leg and arm
	for seg in [[hip, Vector2(x - 13, base - 24)], [Vector2(x - 13, base - 24), Vector2(x - 21, base - 12)], [Vector2(x - 21, base - 12), Vector2(x - 17, base - 1)], [Vector2(x - 17, base - 1), Vector2(x - 9, base - 1)]]:
		draw_line(seg[0], seg[1], d, 2.5)
	# tail
	var pv := hip
	for k in 13:
		var f := (k + 1) / 13.0
		var np := hip + Vector2(-f * 56.0, -6.0 * sin(f * PI) + f * 4.0 + sin(t * 2.4 - f * 4.0) * 9.0 * f * alive)
		draw_line(pv, np, b, 3.0 - f * 2.0)
		draw_rect(Rect2(roundf(np.x), roundf(np.y - 4 + f * 3.0), 1, 8 - f * 6.0), d)
		pv = np
	# spine and ribs
	draw_line(hip, sho, b, 3.0)
	for k in 8:
		var p := hip.lerp(sho, 0.15 + k / 8.5)
		draw_rect(Rect2(roundf(p.x), roundf(p.y - 4), 1, 4), b)
		var rl := 13.0 + sin(k * 0.45) * 6.0
		_pxline(p, p + Vector2(3, rl * 0.6), b)
		_pxline(p + Vector2(3, rl * 0.6), p + Vector2(-1, rl), b)
	_ellipse(hip + Vector2(0, 3), 7.0, 4.5, b)
	_ellipse(hip + Vector2(0, 3), 2.5, 2.0, Color("#202438"))
	# near leg
	var kn := Vector2(x + 2, base - 24 + br * 0.3)
	draw_line(hip + Vector2(1, 4), kn, b, 4.0)
	draw_line(kn, Vector2(x - 8, base - 12), b, 3.0)
	draw_line(Vector2(x - 8, base - 12), Vector2(x - 3, base - 1), b, 3.0)
	draw_line(Vector2(x - 4, base - 1), Vector2(x + 7, base - 1), b, 2.0)
	draw_circle(kn, 2.5, b)
	# those arms
	var wv := sin(t * 5.0) * 3.0 * alive
	draw_line(sho + Vector2(-2, 10), sho + Vector2(5, 14), b, 2.0)
	draw_line(sho + Vector2(5, 14), sho + Vector2(8, 11 + wv), b, 1.5)
	# neck and skull
	var sk := sho + Vector2(14.0 + turn * 3.0, -13.0 - turn * 5.0 + br)
	for k in 5:
		var np2 := sho.lerp(sk, (k + 1) / 5.0) + Vector2(0, sin((k + 1) / 5.0 * PI) * 3.0)
		draw_circle(np2, 2.4, b)
		draw_rect(Rect2(roundf(np2.x), roundf(np2.y - 5), 1, 4), d)
	_poly([sk + Vector2(2, 3), sk + Vector2(24, 7 + jaw), sk + Vector2(24, 10 + jaw), sk + Vector2(3, 8 + jaw * 0.3)], d.lightened(0.15))
	_poly([sk + Vector2(-4, -8), sk + Vector2(8, -9), sk + Vector2(16, -5), sk + Vector2(26, -3), sk + Vector2(27, 4), sk + Vector2(0, 5)], b)
	for k in 8:
		draw_rect(Rect2(sk.x + 5 + k * 2.7, sk.y + 4, 1, 3), Color("#fffcec"))
		draw_rect(Rect2(sk.x + 7 + k * 2.2, sk.y + 5 + jaw * (0.4 + k * 0.08), 1, 2), Color("#fffcec"))
	_ellipse(sk + Vector2(5, -3), 2.8, 2.8, Color("#181c30"))
	_ellipse(sk + Vector2(14, -1), 3.0, 1.8, Color("#181c30"))
	draw_rect(Rect2(sk.x + 23, sk.y - 1, 2, 1), Color("#181c30"))
	if alive > 0.3:
		draw_rect(Rect2(roundf(sk.x + 5), roundf(sk.y - 4), 2, 2), Color(0.5, 0.9, 1.0, alive))


func _bg_museum() -> void:
	draw_rect(Rect2(-8, -8, W + 16, 110), Color("#2c3454"))
	draw_rect(Rect2(-8, 72, W + 16, 30), Color("#242a46"))
	draw_rect(Rect2(-8, 71, W + 16, 2), Color("#48527c"))
	# skylight, moon and the light it lets fall
	draw_rect(Rect2(88, -8, 80, 24), Color("#4c5c94"))
	draw_circle(Vector2(146, 6), 7.0, Color("#f4f0dc"))
	draw_circle(Vector2(143, 5), 6.0, Color("#4c5c94"))
	for k in 5:
		draw_rect(Rect2(88 + k * 20, -8, 1, 24), Color("#1c2238"))
	draw_rect(Rect2(86, 15, 84, 3), Color("#48527c"))
	_poly([Vector2(90, 18), Vector2(166, 18), Vector2(196, 170), Vector2(50, 170)], Color(0.6, 0.75, 1.0, 0.07))
	# the watchman: across and back, twenty-four seconds a round
	var rd := fmod(t, 24.0)
	var gdir := 1.0 if rd < 12.0 else -1.0
	var gx := -30.0 + (rd if rd < 12.0 else 24.0 - rd) * 26.0
	# paintings. 0: a lady whose eyes wander; 1: a ship at sea, really at sea;
	# 2: a nobleman who is sometimes out
	draw_set_transform(Vector2(0, -9))
	_frame(8.0, 34.0, 24.0, 30.0)
	draw_rect(Rect2(8, 34, 24, 30), Color("#4c5c48"))
	draw_rect(Rect2(8, 50, 24, 14), Color("#3c4834"))
	_ellipse(Vector2(20, 64), 11.0, 8.0, Color("#3c2c34"))
	_ellipse(Vector2(20, 47), 7.0, 9.0, Color("#2c1c20"))
	_ellipse(Vector2(20, 47), 4.5, 6.0, Color("#d8b088"))
	draw_rect(Rect2(18, 52, 4, 6), Color("#d8b088"))
	_ellipse(Vector2(20, 58), 5.0, 2.5, Color("#d8b088"))
	var eye := clampf((gx - 20.0) / 60.0, -1.0, 1.0)
	for sd in [-2.0, 2.0]:
		draw_rect(Rect2(19 + sd, 46, 2, 1), Color("#f8f0e0"))
		draw_rect(Rect2(19.5 + sd + roundf(eye * 0.6), 46, 1, 1), Color("#20140c"))
	draw_rect(Rect2(18, 50, 4, 1), Color("#a04840"))
	draw_set_transform(Vector2.ZERO)
	_frame(42.0, 40.0, 32.0, 20.0)
	draw_rect(Rect2(42, 40, 32, 20), Color("#b09478"))
	draw_rect(Rect2(42, 50, 32, 10), Color("#305c74"))
	var sb := sin(t * 1.5) * 1.5
	_poly([Vector2(51, 50 + sb), Vector2(66, 50 + sb), Vector2(63, 54 + sb), Vector2(54, 54 + sb)], Color("#583824"))
	draw_rect(Rect2(58, 42 + sb, 1, 8), Color("#583824"))
	_poly([Vector2(59, 42 + sb), Vector2(65, 46 + sb), Vector2(59, 49 + sb)], Color("#f0e4cc"))
	for k in 6:
		draw_rect(Rect2(42 + fmod(k * 6.0 + t * 3.0, 28.0), 53 + k % 3 * 2, 4, 1), Color("#90c0c8"))
	draw_set_transform(Vector2(0, -9))
	_frame(196.0, 34.0, 22.0, 30.0)
	draw_rect(Rect2(196, 34, 22, 30), Color("#543038"))
	if fmod(t, 24.0) > 4.0 and fmod(t, 24.0) < 20.0:
		_ellipse(Vector2(207, 64), 10.0, 9.0, Color("#283458"))
		draw_circle(Vector2(207, 47), 5.0, Color("#d8a888"))
		draw_rect(Rect2(200, 40, 14, 3), Color("#1c1820"))
		_poly([Vector2(212, 41), Vector2(218, 35), Vector2(214, 43)], Color("#e8e4dc"))
		draw_rect(Rect2(205, 47, 1, 1), Color("#20140c"))
		draw_rect(Rect2(209, 47, 1, 1), Color("#20140c"))
		draw_rect(Rect2(204, 50, 6, 1), Color("#40241c"))
		_ellipse(Vector2(207, 54), 5.0, 2.0, Color("#f0ece4"))
	draw_set_transform(Vector2.ZERO)
	# marble pillars
	for px in [84.0, 182.0]:
		draw_rect(Rect2(px - 6, 14, 12, 88), Color("#68749c"))
		draw_rect(Rect2(px - 6, 14, 3, 88), Color("#8c98bc"))
		draw_rect(Rect2(px + 3, 14, 3, 88), Color("#48527c"))
		draw_rect(Rect2(px - 9, 10, 18, 5), Color("#7c88b0"))
		draw_rect(Rect2(px - 9, 97, 18, 5), Color("#7c88b0"))
	# an urn on a pedestal, the armour, and a coffin not quite shut
	draw_rect(Rect2(50, 82, 16, 20), Color("#5c6890"))
	draw_rect(Rect2(48, 80, 20, 3), Color("#8490b8"))
	var sc := _since_crit()
	var rat := sin(t * 40.0) * maxf(0.0, 1.0 - sc) * 1.5
	_ellipse(Vector2(58 + rat, 73), 6.0, 7.0, Color("#b46840"))
	draw_rect(Rect2(55 + rat, 64, 6, 4), Color("#b46840"))
	draw_rect(Rect2(54 + rat, 63, 8, 1), Color("#2c1c24"))
	draw_rect(Rect2(52 + rat, 71, 12, 1), Color("#2c1c24"))
	for k in 4:
		draw_rect(Rect2(53 + k * 3 + rat, 73 + k % 2, 2, 2), Color("#2c1c24"))
	var ar := Color("#8c98b4")
	draw_rect(Rect2(10, 96, 22, 6), Color("#5c6890"))
	draw_rect(Rect2(16, 85, 4, 11), ar.darkened(0.15))
	draw_rect(Rect2(22, 85, 4, 11), ar.darkened(0.15))
	_poly([Vector2(13, 70), Vector2(29, 70), Vector2(26, 86), Vector2(16, 86)], ar)
	draw_rect(Rect2(18, 71, 2, 13), ar.lightened(0.3))
	draw_circle(Vector2(13, 72), 3.0, ar.lightened(0.1))
	draw_circle(Vector2(29, 72), 3.0, ar.darkened(0.1))
	draw_circle(Vector2(21, 65), 4.5, ar)
	draw_rect(Rect2(18, 64, 7, 1), Color("#14182c"))
	draw_rect(Rect2(20, 58, 2, 3), Color("#b04048"))
	draw_rect(Rect2(32, 58, 1, 40), Color("#6c5440"))
	_poly([Vector2(30, 66), Vector2(32.5, 54), Vector2(35, 66)], ar.lightened(0.2))
	draw_rect(Rect2(29, 73, 4, 3), ar)
	var away := clampf((absf(gx - 226.0) - 50.0) / 30.0, 0.0, 1.0)
	var lid := 2.0 + away * 5.0
	draw_rect(Rect2(212, 60, 30, 42), Color("#14101c"))
	if away > 0.6 and fmod(t, 5.0) > 0.2:
		draw_rect(Rect2(215, 72, 2, 1), Color("#f0e060"))
		draw_rect(Rect2(219, 72, 1, 1), Color("#f0e060"))
	var gd := Color("#b48c40")
	_poly([Vector2(216 + lid, 60), Vector2(240 + lid, 60), Vector2(243 + lid, 74), Vector2(239 + lid, 102), Vector2(217 + lid, 102), Vector2(213 + lid, 74)], gd)
	_ellipse(Vector2(228 + lid, 67), 7.0, 7.0, Color("#3858a0"))
	_ellipse(Vector2(228 + lid, 68), 4.0, 5.0, Color("#e0bc70"))
	draw_rect(Rect2(225.5 + lid, 67, 2, 1), Color("#1c1420"))
	draw_rect(Rect2(229 + lid, 67, 2, 1), Color("#1c1420"))
	for k in 5:
		draw_rect(Rect2(217 + lid, 78 + k * 5, 22, 2), Color("#3858a0") if k % 2 else Color("#a04838"))
	# the star exhibit: perfectly still whenever the torch is near
	var seen := 1.0 - clampf((absf(gx - 128.0) - 62.0) / 24.0, 0.0, 1.0)
	var alive := 1.0 - seen
	var roar := smoothstep(0.0, 0.2, sc) * (1.0 - smoothstep(0.9, 1.4, sc))
	var yawn := maxf(sin(t * 0.9), 0.0) * 4.0 * alive
	draw_rect(Rect2(76, 91, 106, 11), Color("#4c5680"))
	draw_rect(Rect2(74, 89, 110, 3), Color("#8490b8"))
	draw_rect(Rect2(118, 94, 22, 5), Color("#c8a850"))
	for k in 3:
		draw_rect(Rect2(121, 95 + k * 1.5, 16 - k * 4, 0.8), Color("#54401c"))
	draw_rect(Rect2(120, 50, 1, 40), Color("#14182c"))
	_rexbones(122.0, 90.0, maxf(alive, roar), maxf(yawn, roar * 9.0), maxf(alive * (0.5 + 0.5 * sin(t * 0.6)), roar))
	# the round itself
	if gx > -24.0 and gx < W + 24.0:
		var gy := 103.0 - absf(sin(t * 5.0)) * 0.8
		var sway := sin(t * 1.3) * 6.0
		var hand := Vector2(gx + gdir * 6, gy - 13)
		for w in 2:
			var sp := 20.0 - w * 8.0
			_poly([hand, hand + Vector2(gdir * 88, -14 - sp + sway), hand + Vector2(gdir * 94, -4 + sway), hand + Vector2(gdir * 88, sp * 0.6 + sway)], Color(1, 0.95, 0.65, 0.16))
		_ellipse(Vector2(gx + gdir * 70, 108), 30.0, 4.0, Color(1, 0.95, 0.65, 0.16))
		var st := sin(t * 5.0) * 3.0
		draw_line(Vector2(gx, gy - 9), Vector2(gx - st, gy), Color("#182040"), 3.0)
		draw_line(Vector2(gx, gy - 9), Vector2(gx + st, gy), Color("#202a50"), 3.0)
		draw_rect(Rect2(gx - 4, gy - 20, 8, 12), Color("#2c3c70"))
		draw_rect(Rect2(gx - 4, gy - 11, 8, 1), Color("#14182c"))
		draw_rect(Rect2(gx + gdir * 2 - 1, gy - 18, 2, 2), Color("#f0d060"))
		draw_circle(Vector2(gx, gy - 23), 3.4, Color("#d8a480"))
		draw_rect(Rect2(gx - 4, gy - 28, 8, 3), Color("#182040"))
		draw_rect(Rect2(gx - 1 + gdir * 3, gy - 26, 4, 1), Color("#0c1024"))
		draw_line(Vector2(gx, gy - 17), hand, Color("#2c3c70"), 2.0)
		draw_rect(Rect2(hand.x - 2, hand.y - 1, 4, 2), Color("#fff4c0"))
	# polished floor, with the hall upside down in it
	_floor([["#343c60", 8], ["#3c4468", 12], ["#444c72", 16], ["#4c547c", 18], ["#545c84", 30]])
	for k in range(-7, 8):
		_pxline(Vector2(128 + k * 20, 101), Vector2(128 + k * 36, 178), Color("#2c3454"))
	for y in [108.0, 120.0, 136.0, 154.0]:
		draw_rect(Rect2(-8, y, W + 16, 1), Color("#2c3454"))
	for px in [84.0, 182.0]:
		draw_rect(Rect2(px - 6, 102, 12, 26), Color(0.6, 0.68, 0.9, 0.16))
	draw_rect(Rect2(76, 102, 106, 8), Color(0.6, 0.68, 0.9, 0.12))
	_ellipse(Vector2(128, 140), 66.0, 18.0, Color(0.7, 0.8, 1.0, 0.09))
	# velvet ropes round the star exhibit
	for k in 4:
		var rx := 77.0 + k * 34.0
		if k < 3:
			for j in 12:
				var rf := j / 12.0
				draw_rect(Rect2(rx + rf * 34.0, 97.0 + sin(rf * PI) * 6.0, 3, 2), Color("#a83048"))
		draw_rect(Rect2(rx - 1, 95, 3, 14), Color("#c8a850"))
		draw_circle(Vector2(rx + 0.5, 94), 2.0, Color("#f0d890"))
		draw_rect(Rect2(rx - 3, 108, 7, 2), Color("#907030"))
	# a critical trips the alarm
	var ala := clampf((4.0 - sc) * 2.0, 0.0, 1.0)
	for lx in [40.0, 216.0]:
		draw_rect(Rect2(lx - 3, 22, 6, 3), Color("#48527c"))
		var on := ala > 0.0 and fmod(sc, 0.6) < 0.3
		draw_circle(Vector2(lx, 27), 3.0, Color("#ff5048") if on else Color("#702830"))
		if on:
			draw_circle(Vector2(lx, 27), 20.0, Color(1, 0.2, 0.15, 0.22 * ala))
	if ala > 0.0 and fmod(sc, 0.6) < 0.3:
		draw_rect(Rect2(-8, -8, W + 16, 240), Color(1, 0.1, 0.1, 0.10 * ala))
