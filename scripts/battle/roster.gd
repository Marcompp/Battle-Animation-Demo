extends "res://scripts/battle/ui.gd"
## The cast: stats, palettes and gear for every fighter (_roster / _make).


## Build one of every fighter at x, facing fc. Corin is "hero".
func _roster(x: float, fc: int) -> Dictionary:
	var vorn := _make("VORN", "IRON BLADE", 30, 14, 72, 6, x, fc, Color(1.0, 0.6, 0.7), {
		"hair": Color("#20202a"), "skin": Color("#d9a878"), "tunic": Color("#6a2e6e"),
		"tunic2": Color("#4a1e4e"), "coat": Color("#4f6b2e"), "pants": Color("#3a3a30"),
		"boots": Color("#2e2a22"), "belt": Color("#a07030"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#f0f0f0"), "gold": Color("#a08040"), "grip": Color("#3a2a1a"),
		"band": Color("#b03030"), "eye": Color("#100808")})
	vorn.skills = {"wrath": 0, "again": 20, "luna": 30, "lock-in": 0}
	vorn.def = 4
	vorn.eva = 6
	var brakk := _make("BRAKK", "STEEL AXE", 38, 18, 64, 8, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#3a2414"), "skin": Color("#c88a5a"), "arm": Color("#c88a5a"),
		"arm2": Color("#a06c44"), "tunic": Color("#6a4a2a"), "tunic2": Color("#4a321c"),
		"coat": Color("#6a2e6e"), "pants": Color("#3a4a5a"), "boots": Color("#3a2a1a"),
		"belt": Color("#c0a040"), "blade": Color("#b8c0c8"), "blade_hi": Color("#f4f4f4"),
		"gold": Color("#a08040"), "grip": Color("#7a4a22"), "band": Color("#c03020"),
		"eye": Color("#100808")})
	brakk.weapon_type = "axe"
	brakk.long_hair = false
	brakk.cape = false
	brakk.bulk = 1.2
	brakk.skills = {"again": 15, "grudge": 20, "wrath": 0}
	brakk.def = 6
	brakk.eva = -7
	var rodoy := _make("RODOY", "IRON AXE", 35, 15, 70, 11, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#3193ae"), "skin": Color("#ae774d"), "arm": Color("#ae774d"),
		"arm2": Color("#92603b"), "tunic": Color("#4f6b2e"), "tunic2": Color("#445f25"),
		"coat": Color("#475db6"), "pants": Color("#3a4a5a"), "boots": Color("#3a2a1a"),
		"belt": Color("#c0a040"), "blade": Color("#b8c0c8"), "blade_hi": Color("#f4f4f4"),
		"gold": Color("#a08040"), "grip": Color("#7a4a22"), "band": Color("#f9f1f0"),
		"eye": Color("#1d8437")})
	rodoy.weapon_type = "axe"
	rodoy.long_hair = false
	rodoy.cape = false
	rodoy.bulk = 1.1
	rodoy.skills = {"all-out": 0, "eclipse": 15, "focus":30, "luck": 6}
	rodoy.def = 5
	rodoy.eva = 2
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
	halde.skills = {"aegis": 12, "luna": 15}
	halde.def = 7
	halde.eva = -3
	var hroar := _make("HROAR", "BRONZE SPEAR", 36, 15, 81, 13, x, fc, Color(0.95, 0.72, 0.45), {
		"hair": Color("#4a2e16"), "skin": Color("#dfa97e"), "arm": Color("#9c6234"),
		"arm2": Color("#734522"), "tunic": Color("#b87a46"), "tunic2": Color("#875329"),
		"coat": Color("#385648"), "pants": Color("#3b332e"), "boots": Color("#28201b"),
		"belt": Color("#c89d54"), "blade": Color("#d49a62"), "blade_hi": Color("#f8dcb8"),
		"gold": Color("#e0b868"), "grip": Color("#6e4726"), "band": Color("#c44536"),
		"helm": Color("#b4723c"), "eye": Color("#100808")})
	hroar.weapon_type = "spear"
	hroar.reach = 46.0
	hroar.helmet = true
	hroar.long_hair = false
	hroar.cape = false
	hroar.bulk = 0.5
	hroar.skills = {"aegis": 12, "terra": 10, "zen": 0}
	hroar.def = 6
	hroar.eva = -2
	var wynn := _make("WYNN", "LONGBOW", 28, 15, 90, 12, x, fc, Color(0.75, 1.0, 0.6), {
		"hair": Color("#a0482a"), "skin": Color("#f0c49c"), "tunic": Color("#3d6a34"),
		"tunic2": Color("#2a4c24"), "coat": Color("#7a5a34"), "pants": Color("#4a3a2a"),
		"boots": Color("#3a2a1a"), "belt": Color("#c09040"), "blade": Color("#d8dde4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c0a040"), "grip": Color("#8a5a2a"),
		"band": Color("#e0d070"), "eye": Color("#102010")})
	wynn.weapon_type = "bow"
	wynn.skills = {"again": 15, "astra": 10, "resolve": 0}
	wynn.def = 3
	wynn.eva = 7
	var quinn := _make("QUINN", "LONGBOW", 31, 15, 82, 9, x, fc, Color(0.55, 0.82, 1.0), {
		"hair": Color("#2a3242"), "skin": Color("#e8be9e"), "tunic": Color("#2e4a6e"),
		"tunic2": Color("#1d314a"), "coat": Color("#4a423a"), "pants": Color("#2e3038"),
		"boots": Color("#1e1a18"), "belt": Color("#b89a5a"), "blade": Color("#dce4ec"),
		"blade_hi": Color("#ffffff"), "gold": Color("#d0b468"), "grip": Color("#5c4430"),
		"band": Color("#88b8d8"), "eye": Color("#142230")})
	quinn.weapon_type = "bow"
	quinn.skills = {"deadeye": 35, "meteor": 15, "vantage": 0, "rattle": 0}
	quinn.long_hair = false
	quinn.def = 3
	quinn.eva = 4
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
	pell.skills = {"again": 25, "sol": 10, "triforce": 12, "zen": 0}
	pell.def = 5
	pell.eva = 1
	var yra := _make("YRA", "BO STAFF", 30, 15, 87, 11, x, fc, Color(0.62, 0.9, 0.85), {
		"hair": Color("#4a2820"), "skin": Color("#e8b896"), "arm": Color("#e8b896"),
		"arm2": Color("#c49270"), "tunic": Color("#2e6f6e"), "tunic2": Color("#1d4f4e"),
		"coat": Color("#e2d4be"), "pants": Color("#38343e"), "boots": Color("#423026"),
		"belt": Color("#b89048"), "blade": Color("#d8cbb8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d8c088"), "grip": Color("#7c5634"), "band": Color("#c85a6a"),
		"eye": Color("#1c2a2a")})
	yra.weapon_type = "staff"
	yra.reach = 38.0
	yra.long_hair = true
	yra.cape = false
	yra.bulk = 0.6
	yra.skills = {"again": 25, "riposte": 15, "finisher": 0}
	yra.def = 4
	yra.eva = 8
	var serin := _make("SERIN", "FIRE TOME", 26, 19, 80, 8, x, fc, Color(0.8, 0.6, 1.0), {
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
	serin.skills = {"meteor": 20, "sol": 20, "nox": 20, "surge": 30, "triforce": 20}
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
	brenn.skills = {"again": 10, "sol": 10, "vantage": 0}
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
	kael.skills = {"again": 15, "parry": 15}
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
	rusk.skills = {"grudge": 20, "luna": 14, "impact": 0}
	rusk.def = 6
	rusk.eva = -7
	var nessa := _make("NESSA", "SHORTBOW", 30, 15, 85, 10, x, fc, Color(0.8, 1.0, 0.6), {
		"hair": Color("#1a1a22"), "skin": Color("#e0b088"), "tunic": Color("#8a3a5a"),
		"tunic2": Color("#6a2a44"), "coat": Color("#c8a060"), "pants": Color("#4a3a2a"),
		"boots": Color("#3a2a1a"), "belt": Color("#e0c060"), "blade": Color("#d8dde4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0c060"), "grip": Color("#8a5a2a"),
		"band": Color("#e0d070"), "eye": Color("#102010"),
		"horse": Color("#c89a5a"), "horse2": Color("#a07840"), "mane": Color("#f0e0c0")})
	nessa.weapon_type = "bow"
	nessa.mounted = true
	nessa.front_pad = 12.0
	nessa.skills = {"again": 20, "astra": 10, "pursuit": 0, "shock": 0}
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
	tamsin.skills = {"again": 25, "aegis": 10, "rattle": 0}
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
	adeya.skills = {"sol": 15, "again": 15, "grit": 0}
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
	torvik.skills = {"grudge": 15, "luna": 15}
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
	galen.skills = {"again": 15, "triforce": 15}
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
	skye.skills = {"again": 20, "astra": 12, "all-out": 0}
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
	thorne.skills = {"aegis": 25, "sol": 12}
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
	vex.skills = {"wrath": 0, "again": 25, "luna": 15, "sidestep": 15}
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
	luce.skills = {"astra": 15, "again": 15, "parry": 20}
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
	kaito.skills = {"parry": 15, "luna": 18, "sever": 25}
	kaito.def = 4
	kaito.eva = 8
	var corin := _make("CORIN", "STEEL BLADE", 32, 16, 88, 18, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#6b3e26"), "skin": Color("#f2c79a"), "tunic": Color("#2b4c9a"),
		"tunic2": Color("#1d3370"), "coat": Color("#c43c3c"), "pants": Color("#3a3048"),
		"boots": Color("#5a3a22"), "belt": Color("#e0b040"), "blade": Color("#dfe8f0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#6a3a20"),
		"band": Color("#e8e8e8"), "eye": Color("#1a1020")})
	corin.skills = {"again": 30, "astra": 12, "sol": 15}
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
	hesper.skills = {"hex": 15, "cancel": 15, "leech": 0, "nox": 10, "grudge": 30}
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
	amara.skills = {"again": 30, "astra": 10, "miracle": 25, "grace": 0}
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
	osric.skills = {"sol": 20, "aegis": 10, "miracle": 30, "favor": 0}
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
	gorm.skills = {"aegis": 15, "grudge": 15}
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
	bastia.skills = {"aegis": 15, "luna": 20, "deadeye": 15}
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
	odran.skills = {"aegis": 15, "parry": 20}
	odran.def = 8
	odran.eva = -9
	var marek := _make("MAREK", "WARDEN STAFF", 37, 17, 76, 8, x, fc, Color(1.0, 0.85, 0.5), {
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
	marek.skills = {"aegis": 15, "again": 20}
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
	isolde.skills = {"aegis": 12, "ignis": 12}
	isolde.def = 7
	isolde.eva = -6
	var ursok := _make("URSOK", "FANGS", 48, 19, 65, 8, x, fc, Color(1.0, 0.7, 0.45), {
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
	ursok.skills = {"wrath": 0, "grudge": 20, "leech": 0}
	ursok.def = 4
	ursok.eva = -9
	var nanuk := _make("NANUK", "FANGS", 45, 19, 63, 9, x, fc, Color(0.85, 0.94, 1.0), {
		"hair": Color("#eef4f8"), "skin": Color("#d4e0e8"), "tunic": Color("#d4e0e8"),
		"tunic2": Color("#b4c6d4"), "coat": Color("#d4e0e8"), "pants": Color("#b4c6d4"),
		"boots": Color("#2a343d"), "belt": Color("#8fa3b3"), "blade": Color("#f4f8fb"),
		"blade_hi": Color("#ffffff"), "gold": Color("#dce8f0"), "grip": Color("#8fa3b3"),
		"band": Color("#d4e0e8"), "eye": Color("#14181c"),
		"horse": Color("#eef4f8"), "horse2": Color("#c8d8e4"), "belly": Color("#f7fafc"),
		"mane": Color("#a8bcc8")})
	nanuk.weapon_type = "fang"
	nanuk.bear = true
	nanuk.reach = 54.0  # the head reaches well past the body
	nanuk.front_pad = 18.0
	nanuk.skills = {"freeze": 8, "crush":0, "spite": 15, "leech": 0}
	nanuk.def = 4
	nanuk.eva = -9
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
	shae.skills = {"silencer": 15, "again": 20, "bloodthirst": 0}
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
	roux.skills = {"again": 25, "astra": 12, "sidestep":15, "bane": 11, "abscond": 12}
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
	kesh.skills = {"grudge": 15, "aegis": 12}
	kesh.def = 5
	kesh.eva = -14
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
	ashfang.skills = {"again": 25, "triforce": 10, "leech": 0}
	ashfang.def = 3
	ashfang.eva = 6
	var ulfr := _make("ULFR", "FANGS", 38, 19, 70, 13, x, fc, Color(0.68, 0.76, 0.92), {
		"hair": Color("#323640"), "skin": Color("#4d525e"), "tunic": Color("#4d525e"),
		"tunic2": Color("#323640"), "coat": Color("#4d525e"), "pants": Color("#323640"),
		"boots": Color("#181a1f"), "belt": Color("#323640"), "blade": Color("#f4eee2"),
		"blade_hi": Color("#ffffff"), "gold": Color("#dce4f0"), "grip": Color("#323640"),
		"band": Color("#4d525e"), "eye": Color("#ff9838"),
		"horse": Color("#4d525e"), "horse2": Color("#2d313a"), "belly": Color("#9aa2b0"),
		"mane": Color("#121317")})
	ulfr.weapon_type = "fang"
	ulfr.wolf = true
	ulfr.size = 1.3
	ulfr.bulk = 1.2
	ulfr.reach = 52.0
	ulfr.front_pad = 18.0
	ulfr.skills = {"freeze": 10, "pursuit":0, "leech": 0}
	ulfr.def = 4
	ulfr.eva = 4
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
	sigrun.skills = {"aegis": 18, "grudge": 15}
	sigrun.def = 6
	sigrun.eva = -2
	var hakon := _make("HAKON", "BEARDED AXE", 40, 19, 62, 12, x, fc, Color(1.0, 0.6, 0.35), {
		"hair": Color("#5a2a14"), "skin": Color("#c88a5a"), "arm": Color("#c88a5a"),
		"arm2": Color("#a06c44"), "tunic": Color("#4a3a2a"), "tunic2": Color("#32261a"),
		"coat": Color("#5a4a34"), "pants": Color("#4a3a30"), "boots": Color("#2a2018"),
		"belt": Color("#6a4a2a"), "blade": Color("#a8b0b8"), "blade_hi": Color("#e8e8e8"),
		"gold": Color("#7a6a50"), "grip": Color("#5a3a1a"), "band": Color("#a83020"),
		"eye": Color("#100808"), "fur": Color("#5a4636")})
	hakon.weapon_type = "axe"
	hakon.brigand = true
	hakon.long_hair = false
	hakon.cape = false
	hakon.bulk = 1.6
	hakon.skills = {"wrath": 0, "grudge": 20}
	hakon.def = 4
	hakon.eva = -4
	var sable := _make("SABLE", "CUTLASS", 32, 17, 84, 14, x, fc, Color(0.5, 0.9, 1.0), {
		"hair": Color("#2a1a1a"), "skin": Color("#d8a07a"), "tunic": Color("#e8e0d0"),
		"tunic2": Color("#c0b8a8"), "coat": Color("#2a3a6a"), "pants": Color("#3a3028"),
		"boots": Color("#1e1a16"), "belt": Color("#2a1e14"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#4a2a18"),
		"band": Color("#b02028"), "helm": Color("#1a1a20"), "eye": Color("#100808"),
		"arm": Color("#2a3a6a"), "arm2": Color("#1e2a50"), "sash": Color("#b02028"),
		"gun": Color("#5a5e66")})
	sable.corsair = true
	sable.long_hair = false
	sable.cape = false
	sable.skills = {"again": 20, "triforce": 15}
	sable.def = 3
	sable.eva = 4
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
	fenrik.skills = {"triforce": 12, "leech": 0, "bloodthirst":0}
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
	morvain.skills = {"silencer": 6, "leech": 0, "sever": 15}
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
	nyssa.skills = {"sidestep": 20, "again": 15, "cancel": 15, "bravado": 0}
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
	cassian.skills = {"again": 20, "aegis": 12, "hype": 15}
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
	tuva.skills = {"again": 18, "aegis": 10, "miracle":15}
	tuva.def = 6
	tuva.eva = -3
	var baldric := _make("BALDRIC", "MORNINGSTAR", 39, 18, 68, 8, x, fc, Color(1.0, 0.9, 0.6), {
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
	baldric.skills = {"aegis": 15, "pendulum": 0}
	baldric.def = 8
	baldric.eva = -10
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
	marel.skills = {"triforce": 20, "again": 15, "cancel": 12, "finisher": 0}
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
	hayate.skills = {"again": 25, "astra": 10, "resolve": 0, "alert": 0}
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
	astera.skills = {"desperado": 0, "momentum":0}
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
	jinx.skills = {"astra": 15, "luna": 14, "resolve": 0, "luck": 6}
	jinx.def = 3
	jinx.eva = 12
	var colombina := _make("COLOMBINA", "JUGGLING KNIVES", 25, 14, 82, 15, x, fc, Color(0.88, 0.35, 0.92), {
		"hair": Color("#1d1b26"), "skin": Color("#f5eee8"), "tunic": Color("#1f2438"),
		"tunic2": Color("#e63973"), "coat": Color("#1f2438"), "pants": Color("#e63973"),
		"pants2": Color("#1f2438"), "boots": Color("#161420"), "belt": Color("#161420"),
		"blade": Color("#e2e6f0"), "blade_hi": Color("#ffffff"), "gold": Color("#f4d35a"),
		"grip": Color("#7b2cbf"), "band": Color("#e63973"), "eye": Color("#2a1638"),
		"ruff": Color("#f7f4fa")})
	colombina.weapon_type = "dagger"
	colombina.jester = true
	colombina.reach = 24.0
	colombina.long_hair = false
	colombina.cape = false
	colombina.skills = {"bravado": 0, "sidestep": 15, "hype": 30, "luck": 14}
	colombina.def = 3
	colombina.eva = 14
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
	brannock.skills = {"triforce": 20, "grudge": 15, "bravado": 0}
	brannock.def = 5
	brannock.eva = 1
	var liora := _make("LIORA", "THUNDER TOME", 31, 17, 82, 10, x, fc, Color(0.85, 0.75, 1.0), {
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
	liora.skills = {"sol": 12, "eclipse": 10, "surge": 35}
	liora.def = 4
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
	draven.skills = {"again": 15, "luna": 13}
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
	hilde.skills = {"miracle":15, "astra": 10, "sol": 15, "favor": 0}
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
	tariq.skills = {"aegis": 12, "again": 15}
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
	kasim.skills = {"again": 15, "veteran": 0, "poise": 0}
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
	gaspard.skills = {"parry": 15, "riposte": 10, "again": 15, "veteran": 0, "perfection": 0}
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
	selene.skills = {"astra": 12, "eclipse": 12, "cancel": 15, "leech": 0, "grace": 0}
	selene.def = 3
	selene.eva = 7
	var sserra := _make("SSERRA", "FANGS", 33, 17, 80, 14, x, fc, Color(0.6, 1.0, 0.6), {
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
	sserra.skills = {"sol": 15, "again": 12, "meteor": 10, "sap": 35}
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
	snik.skills = {"again": 20, "wrath": 0, "bane": 10, "nox": 10, "endure": 0}
	snik.def = 3
	snik.eva = 20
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
	bjorn.skills = {"terra": 10, "luna": 12, "bloodthirst": 0}
	bjorn.def = 7
	bjorn.eva = -5
	var ulric := _make("ULRIC", "ARBALEST", 30, 18, 84, 12, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#6a4a2a"), "skin": Color("#e8c0a0"), "tunic": Color("#8a3a2a"),
		"tunic2": Color("#6a2a1e"), "coat": Color("#5a5a3a"), "pants": Color("#4a4030"),
		"boots": Color("#3a2a1a"), "belt": Color("#6a4a2a"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#b89040"), "grip": Color("#7a5230"),
		"band": Color("#8a3a2a"), "helm": Color("#8a929e"), "eye": Color("#100808"),
		"barrel": Color("#5a606a"), "aegis": Color("#2a4a8a"), "aegis2": Color("#e8d060")})
	ulric.weapon_type = "bow"
	ulric.crossbow = true
	ulric.long_hair = false
	ulric.cape = false
	ulric.skills = {"cancel": 12, "perfection": 0, "impact": 0}
	ulric.def = 5
	ulric.eva = 2
	var holt := _make("HOLT", "BAYONET", 34, 16, 82, 12, x, fc, Color(1.0, 0.6, 0.55), {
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
	holt.skills = {"again": 15, "terra": 10, "grudge": 12, "focus": 40}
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
	lin.skills = {"astra": 15, "again": 15, "counter": 12}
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
	della.skills = {"again": 25, "astra": 15, "deadeye": 20}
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
	wren.skills = {"again": 20, "parry": 12, "rattle": 0}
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
	mira.skills = {"miracle": 25, "favor": 0, "meteor": 20, "sol": 12, "astra": 10}
	mira.def = 2
	mira.eva = 8
	var rin := _make("RIN", "DARK WAND", 27, 15, 80, 11, x, fc, Color(0.68, 0.35, 0.95), {
		"hair": Color("#2a1a3d"), "skin": Color("#f0dce4"), "tunic": Color("#1b1626"),
		"tunic2": Color("#3b2152"), "coat": Color("#4a1c54"), "pants": Color("#161120"),
		"boots": Color("#120d1a"), "belt": Color("#8b2a58"), "blade": Color("#d8c8f0"),
		"blade_hi": Color("#f4ecff"), "gold": Color("#b89cd8"), "grip": Color("#241930"),
		"band": Color("#c82a6a"), "eye": Color("#ff4a8a"), "frill": Color("#2c1e3a"),
		"bow": Color("#a01e4a"), "gem": Color("#ff2a70")})
	rin.weapon_type = "tome"
	rin.wand = true
	rin.magigirl = true
	rin.dmagigirl = true
	rin.long_hair = false
	rin.cape = false
	rin.bulk = 0.8
	rin.spells = ["starlight"]
	rin.skills = {"spite": 35, "wrath": 0, "veteran": 0, "meteor": 20, "nox": 14}
	rin.def = 2
	rin.eva = 9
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
	talla.skills = {"again": 15, "all-out": 0, "echo": 0}
	talla.def = 4
	talla.eva = 6
	var orla := _make("ORLA", "LUTE", 27, 14, 88, 12, x, fc, Color(0.9, 0.75, 1.0), {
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
	orla.skills = {"echo": 0, "sol": 12, "cancel": 12, "bravado": 0}
	orla.def = 3
	orla.eva = 10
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
	brixa.skills = {"again": 15, "meteor": 20, "cancel":15, "lock-in": 0}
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
	gilbert.skills = {"again": 12, "triforce": 12, "roulette": 20}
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
	sayo.skills = {"ward": 0, "miracle": 25, "seal": 30, "grace": 0}
	sayo.def = 3
	sayo.eva = 8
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
	tobias.skills = {"astra": 12, "miracle": 15, "veteran": 0}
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
	pip.skills = {"miracle": 20, "topple": 10, "aegis": 15, "luck": 5, "endure": 0}
	pip.def = 4
	pip.eva = 18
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
	iona.skills = {"again": 15, "meteor": 25, "astra": 15}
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
	themba.skills = {"aegis": 15, "sol": 12}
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
	cordelia.skills = {"grace": 0, "luna": 12, "cancel": 15, "perfection": 0}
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
	ayame.skills = {"grace": 0, "again": 20, "bane": 11, "pendulum": 0}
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
	nhala.skills = {"bane": 15, "leech": 0, "awe": 0}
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
	corvus.skills = {"sol": 15, "bane": 11, "sap": 70}
	corvus.def = 4
	corvus.eva = 4
	var mathilde := _make("MATHILDE", "SILVER ARBALEST", 30, 17, 86, 14, x, fc, Color(0.8, 0.9, 1.0), {
		"hair": Color("#c0bcb4"), "skin": Color("#e8c8a8"), "tunic": Color("#4a3626"),
		"tunic2": Color("#3a2a1e"), "coat": Color("#2e2420"), "pants": Color("#2a2420"),
		"boots": Color("#1a1410"), "belt": Color("#2a1e16"), "blade": Color("#e0e6ee"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8ccd4"), "grip": Color("#5a3a22"),
		"band": Color("#c8ccd4"), "helm": Color("#2a2220"), "eye": Color("#3a5a8a"),
		"barrel": Color("#5a606a"), "scarf": Color("#8a1e1e"), "vial": Color("#8ad0ff"),
		"aegis": Color("#2a4a8a"), "aegis2": Color("#e8d060")})
	mathilde.weapon_type = "bow"
	mathilde.crossbow = true
	mathilde.witchhunter = true
	mathilde.long_hair = true
	mathilde.cape = false
	mathilde.skills = {"ward": 0, "luna": 15, "meteor": 25, "assay": 0}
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
	augustus.skills = {"cancel": 15, "again": 15, "hype": 15, "counter": 15, "grudge": 12}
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
	kangri.skills = {"counter": 12, "grudge": 15}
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
	malachai.skills = {"eclipse": 12, "counter": 20, "leech": 0, "grudge": 12}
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
	anselm.skills = {"miracle": 20, "triforce": 12, "favor": 0}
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
	vorloth.skills = {"eclipse": 15, "cancel": 10, "focus": 20, "petrify": 3}
	vorloth.def = 3
	vorloth.eva = 6
	var jorg := _make("JORG", "ZWEIHANDER", 38, 19, 70, 12, x, fc, Color(1.0, 0.5, 0.35), {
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
	jorg.skills = {"veteran": 0, "desperado": 0}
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
	dusty.skills = {"deadeye": 15, "again": 15, "vantage": 0}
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
	vera.skills = {"again": 15, "resolve": 20, "endure": 0}
	vera.def = 3
	vera.eva = 10
	var rik := _make("RIK", "SHIV", 22, 12, 86, 22, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#a8401e"), "skin": Color("#c8582a"), "arm": Color("#c8582a"), "arm2": Color("#9a4020"),
		"tunic": Color("#c8582a"), "tunic2": Color("#9a4020"), "coat": Color("#6a4a2a"), "pants": Color("#b44c24"),
		"boots": Color("#7a3418"), "belt": Color("#5a3a1e"), "blade": Color("#b8b0a0"), "blade_hi": Color("#e8e4d8"),
		"gold": Color("#b88a3a"), "grip": Color("#4a2e1a"), "band": Color("#6a4a2a"), "eye": Color("#f0d040"),
		"crest": Color("#6a2410"), "belly": Color("#e8a86a"), "horn": Color("#e8dcc0"), "wax": Color("#f4ecd0")})
	rik.weapon_type = "dagger"
	rik.kobold = true
	rik.size = 0.72
	rik.long_hair = false
	rik.cape = false
	rik.bulk = 0.4
	rik.reach = 24.0
	rik.skills = {"again": 20, "echo": 0, "astra":12, "awe":0, "endure": 0}
	rik.def = 2
	rik.eva = 20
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
	alaric.skills = {"sol": 15, "luna": 13}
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
	sethepra.skills = {"miracle": 15, "sol": 15, "reflect":11, "bane": 11, "favor": 0}
	sethepra.def = 4
	sethepra.eva = 6
	var ambrose := _make("AMBROSE", "RITUALE", 30, 16, 86, 10, x, fc, Color(1.0, 0.92, 0.6), {
		"hair": Color("#8a8a92"), "skin": Color("#f0c8a0"), "tunic": Color("#1c1c24"), "tunic2": Color("#2a2a34"),
		"coat": Color("#1c1c24"), "pants": Color("#1c1c24"), "boots": Color("#101014"), "belt": Color("#2a2a34"),
		"blade": Color("#f4ecd0"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#2a1418"),
		"band": Color("#1c1c24"), "eye": Color("#100808"), "helm": Color("#141418"), "stole": Color("#7a2a9a"),
		"collar": Color("#f4f4f0"), "silver": Color("#d8dce4"), "arm": Color("#1c1c24"), "arm2": Color("#14141a")})
	ambrose.weapon_type = "tome"
	ambrose.exorcist = true
	ambrose.robe = true
	ambrose.long_hair = false
	ambrose.cape = false
	ambrose.spells = ["purge", "thunder"]
	ambrose.skills = {"ward": 0, "miracle": 25}
	ambrose.def = 3
	ambrose.eva = 5
	var munetaka := _make("MUNETAKA", "TACHI", 34, 18, 84, 18, x, fc, Color(1.0, 0.55, 0.5), {
		"hair": Color("#1a1418"), "skin": Color("#eec8a0"), "tunic": Color("#22202a"), "tunic2": Color("#16141c"),
		"coat": Color("#8a1c1c"), "pants": Color("#3a2c3a"), "boots": Color("#22202a"), "belt": Color("#c8a040"),
		"blade": Color("#e4e8f0"), "blade_hi": Color("#ffffff"), "gold": Color("#d8b040"), "grip": Color("#2a2028"),
		"band": Color("#f0f0f0"), "eye": Color("#201010"), "saya": Color("#22202a"), "helm": Color("#1e1c24"),
		"lace": Color("#c82828"), "menpo": Color("#6a1a1a"), "flag": Color("#f0ece0"), "mon": Color("#1e1c24"),
		"arm": Color("#22202a"), "arm2": Color("#16141c"),
		"horse": Color("#3a2a24"), "horse2": Color("#281c18"), "mane": Color("#100c0c"), "saddle": Color("#c8a040"),
		"tassel": Color("#d02828")})
	munetaka.weapon_type = "katana"
	munetaka.mounted = true
	munetaka.kiba = true
	munetaka.long_hair = false
	munetaka.cape = false
	munetaka.bulk = 0.9
	munetaka.reach = 46.0
	munetaka.front_pad = 12.0
	munetaka.skills = {"sever": 25, "parry": 10}
	munetaka.def = 7
	munetaka.eva = 2
	var caerwyn := _make("CAERWYN", "OAKEN STAFF", 35, 15, 84, 12, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#e8e6e0"), "beard": Color("#f0eee8"), "skin": Color("#e8b890"), "tunic": Color("#3a6a32"),
		"tunic2": Color("#4e7a3a"), "coat": Color("#3a6a32"), "pants": Color("#2e5228"), "boots": Color("#4a3420"),
		"belt": Color("#8a6a40"), "blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c050"),
		"grip": Color("#6a4a2a"), "band": Color("#3a6a32"), "eye": Color("#100808"), "leaf": Color("#5aa040"),
		"acorn": Color("#a07030"), "orb": Color("#90ff70"), "arm": Color("#3a6a32"), "arm2": Color("#2e5228"),
		"horse": Color("#6a4a2e"), "horse2": Color("#4e341e"), "belly": Color("#a88a62"), "mane": Color("#1a1410")})
	caerwyn.weapon_type = "staff"
	caerwyn.druid = true
	caerwyn.robe = true
	caerwyn.long_hair = true
	caerwyn.cape = false
	caerwyn.skills = {"sol": 15, "terra": 15, "veteran": 0, "thorn": 0, "regen": 5}
	caerwyn.def = 4
	caerwyn.eva = 6
	var kaveh := _make("KAVEH", "IMMORTAL SPEAR", 35, 16, 88, 12, x, fc, Color(1.0, 0.85, 0.45), {
		"hair": Color("#16100e"), "skin": Color("#c8946a"), "tunic": Color("#c88a2a"), "tunic2": Color("#a06a1e"),
		"coat": Color("#c88a2a"), "pants": Color("#7a2a4a"), "boots": Color("#c8a050"), "belt": Color("#5a3a1e"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "gold": Color("#e8c040"), "grip": Color("#8a6a42"),
		"band": Color("#7a2a4a"), "eye": Color("#100808"), "trim": Color("#2a4a8a"), "scale": Color("#b88a40"),
		"wicker": Color("#a8864a"), "wicker2": Color("#6a4a22"), "silver": Color("#e0e4ec"), "plume": Color("#e8e0c8"),
		"arm": Color("#c88a2a"), "arm2": Color("#a06a1e")})
	kaveh.weapon_type = "spear"
	kaveh.immortal = true
	kaveh.robe = true
	kaveh.long_hair = false
	kaveh.cape = false
	kaveh.reach = 44.0
	kaveh.skills = {"endure": 0, "aegis": 15}
	kaveh.def = 8
	kaveh.eva = 4
	var valdrak := _make("VALDRAK", "SOUL SCYTHE", 36, 18, 78, 12, x, fc, Color(0.55, 1.0, 0.95), {
		"hair": Color("#1a1620"), "skin": Color("#d8d0c8"), "tunic": Color("#24222c"), "tunic2": Color("#18161e"),
		"coat": Color("#2a1830"), "pants": Color("#24222c"), "boots": Color("#121016"), "belt": Color("#3a3444"),
		"blade": Color("#b8c4cc"), "blade_hi": Color("#e8ffff"), "gold": Color("#6a6478"), "grip": Color("#2a2026"),
		"band": Color("#2a1830"), "eye": Color("#80fff0"), "helm": Color("#1e1c24"), "horn": Color("#b8b0a0"),
		"mask": Color("#c8c4b8"), "plate": Color("#34323e"), "glow": Color("#70fff0"), "arm": Color("#2c2a34"),
		"arm2": Color("#1e1c24")})
	valdrak.weapon_type = "scythe"
	valdrak.deathknight = true
	valdrak.long_hair = false
	valdrak.cape = false
	valdrak.bulk = 0.9
	valdrak.reach = 44.0
	valdrak.skills = {"silencer": 6, "luna": 12, "bloodthirst": 0}
	valdrak.def = 7
	valdrak.eva = 0
	var brom := _make("BROM", "FORGE HAMMER", 40, 19, 74, 8, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#1a1210"), "beard": Color("#1a1210"), "skin": Color("#d89a70"), "arm": Color("#d89a70"),
		"arm2": Color("#b87c56"), "tunic": Color("#8a8478"), "tunic2": Color("#6a6458"), "coat": Color("#4a3a2a"),
		"pants": Color("#3a3028"), "boots": Color("#2a2018"), "belt": Color("#4a3220"), "apron": Color("#7a4a2a"),
		"blade": Color("#8a8e96"), "blade_hi": Color("#ffffff"), "iron": Color("#5a5e66"), "grip": Color("#6a4a2a"),
		"gold": Color("#c8a050"), "band": Color("#4a3220"), "eye": Color("#100808")})
	brom.weapon_type = "axe"
	brom.blacksmith = true
	brom.long_hair = false
	brom.cape = false
	brom.bulk = 1.1
	brom.reach = 34.0
	brom.skills = {"counter": 15, "sol": 10, "ignis": 20}
	brom.def = 6
	brom.eva = -2
	var hobb := _make("HOBB", "PITCHFORK", 34, 14, 82, 8, x, fc, Color(1.0, 0.9, 0.5), {
		"hair": Color("#8a5a2a"), "skin": Color("#f0c098"), "tunic": Color("#c83a2a"), "tunic2": Color("#8a2418"),
		"coat": Color("#3a5a8a"), "pants": Color("#3a5a8a"), "overall": Color("#3a5a8a"), "boots": Color("#4a3220"),
		"belt": Color("#3a5a8a"), "straw": Color("#e8c860"), "band": Color("#c83a2a"), "grip": Color("#9a7448"),
		"iron": Color("#8a8e96"), "blade": Color("#8a8e96"), "blade_hi": Color("#e0e4ec"), "gold": Color("#d8c070"),
		"eye": Color("#100808"), "arm": Color("#c83a2a"), "arm2": Color("#8a2418")})
	hobb.weapon_type = "spear"
	hobb.farmer = true
	hobb.long_hair = false
	hobb.cape = false
	hobb.reach = 44.0
	hobb.skills = {"endure": 0, "sol": 30, "grit": 0, "karma": 10}
	hobb.def = 4
	hobb.eva = 6
	var sunstripe := _make("SUNSTRIPE", "FANGS", 35, 19, 85, 18, x, fc, Color(1.0, 0.7, 0.3), {
		"hair": Color("#b85a14"), "skin": Color("#e07a20"), "tunic": Color("#e07a20"), "tunic2": Color("#b85a14"),
		"coat": Color("#e07a20"), "pants": Color("#b85a14"), "boots": Color("#1a120e"), "belt": Color("#b85a14"),
		"blade": Color("#f4ecdc"), "blade_hi": Color("#ffffff"), "gold": Color("#f4ecdc"), "grip": Color("#b85a14"),
		"band": Color("#e07a20"), "eye": Color("#e8c040"),
		"horse": Color("#e07a20"), "horse2": Color("#b85a14"), "belly": Color("#f4ecdc"), "mane": Color("#1a120e")})
	sunstripe.weapon_type = "fang"
	sunstripe.wolf = true
	sunstripe.tiger = true
	sunstripe.size = 1.1
	sunstripe.reach = 48.0
	sunstripe.front_pad = 16.0
	sunstripe.skills = {"sol": 17, "finisher": 0, "leech": 0}
	sunstripe.def = 3
	sunstripe.eva = 9
	var byakko := _make("BYAKKO", "FANGS", 36, 19, 82, 16, x, fc, Color(0.88, 0.95, 1.0), {
		"hair": Color("#e6eef4"), "skin": Color("#f4f8fb"), "tunic": Color("#f4f8fb"), "tunic2": Color("#cbd6e0"),
		"coat": Color("#f4f8fb"), "pants": Color("#cbd6e0"), "boots": Color("#1d242b"), "belt": Color("#cbd6e0"),
		"blade": Color("#f4f8fb"), "blade_hi": Color("#ffffff"), "gold": Color("#dce8f0"), "grip": Color("#cbd6e0"),
		"band": Color("#f4f8fb"), "eye": Color("#5ad2f4"),
		"horse": Color("#f4f8fb"), "horse2": Color("#cbd6e0"), "belly": Color("#e0e3fb"), "mane": Color("#1d242b")})
	byakko.weapon_type = "fang"
	byakko.wolf = true
	byakko.tiger = true
	byakko.size = 1.1
	byakko.reach = 48.0
	byakko.front_pad = 16.0
	byakko.skills = {"luna": 12, "again": 15, "leech": 0}
	byakko.def = 3
	byakko.eva = 8
	var aldous := _make("ALDOUS", "GREAT GAVEL", 36, 17, 80, 8, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#f0ece4"), "skin": Color("#f0c8a0"), "tunic": Color("#1c1a20"), "tunic2": Color("#121116"),
		"coat": Color("#1c1a20"), "coat2": Color("#9a1c28"), "pants": Color("#1c1a20"), "boots": Color("#100e10"),
		"belt": Color("#1c1a20"), "band": Color("#ffffff"), "blade": Color("#7a4a24"), "blade_hi": Color("#c08a50"),
		"wood": Color("#7a4a24"), "grip": Color("#5a3418"), "gold": Color("#d8b050"), "eye": Color("#100808"),
		"arm": Color("#1c1a20"), "arm2": Color("#121116")})
	aldous.weapon_type = "axe"
	aldous.judge = true
	aldous.robe = true
	aldous.long_hair = false
	aldous.cape = false
	aldous.reach = 34.0
	aldous.skills = {"sol": 12, "cancel": 10, "equality": 10, "karma": 8, "favor": 0}
	aldous.def = 6
	aldous.eva = 1
	var gloop := _make("GLOOP", "ACID BODY", 40, 14, 78, 6, x, fc, Color(0.5, 1.0, 0.55), {
		"hair": Color("#2e9a48"), "skin": Color("#5ad06a"), "tunic": Color("#5ad06a"), "tunic2": Color("#2e9a48"),
		"coat": Color("#5ad06a"), "pants": Color("#2e9a48"), "boots": Color("#2e9a48"), "belt": Color("#2e9a48"),
		"blade": Color("#9af0a0"), "blade_hi": Color("#ffffff"), "gold": Color("#9af0a0"), "grip": Color("#2e9a48"),
		"band": Color("#5ad06a"), "eye": Color("#0c1a10"), "goo": Color("#5ad06a"), "goo2": Color("#2e9a48"),
		"bone": Color("#e8e0c8"), "mouth": Color("#123a1e"),
		"horse": Color("#5ad06a"), "horse2": Color("#2e9a48"), "belly": Color("#9af0a0"), "mane": Color("#2e9a48")})
	gloop.weapon_type = "fang"
	gloop.wolf = true
	gloop.slime = true
	gloop.size = 1.1
	gloop.reach = 44.0
	gloop.front_pad = 10.0
	gloop.skills = {"rally": 0, "absorb": 10, "counter": 20, "regen": 5}
	gloop.def = 2
	gloop.eva = 4
	var azrath := _make("AZRATH", "HELLBRAND", 34, 18, 84, 14, x, fc, Color(1.0, 0.35, 0.2), {
		"hair": Color("#e8e4f0"), "skin": Color("#8a7a9a"), "tunic": Color("#2a1a24"), "tunic2": Color("#1a1018"),
		"coat": Color("#8a1820"), "pants": Color("#1e161e"), "boots": Color("#141014"), "belt": Color("#5a1018"),
		"blade": Color("#3a2a34"), "blade_hi": Color("#ff5a3a"), "gold": Color("#c03028"), "grip": Color("#2a1a1a"),
		"band": Color("#5a1018"), "eye": Color("#ff4030"), "horn": Color("#5a5060"), "plate": Color("#2a2430"),
		"glow": Color("#ff4a2a"), "wing": Color("#7a1c28"), "wing2": Color("#56121c"), "bone": Color("#2a0c12"),
		"tail": Color("#8a7a9a"), "arm": Color("#2a2430"), "arm2": Color("#1e1a22")})
	azrath.weapon_type = "sword"
	azrath.demon = true
	azrath.long_hair = false
	azrath.cape = false
	azrath.skills = {"grudge": 15, "luna": 20, "bloodthirst": 0}
	azrath.def = 5
	azrath.eva = 6
	var fitch := _make("FITCH", "BARBED SPEAR", 24, 12, 82, 14, x, fc, Color(1.0, 0.55, 0.3), {
		"hair": Color("#2a1010"), "skin": Color("#c8483a"), "arm": Color("#c8483a"), "arm2": Color("#9a3228"),
		"tunic": Color("#3a2a2a"), "tunic2": Color("#2a1e1e"), "coat": Color("#3a2a2a"), "pants": Color("#2a1e1e"),
		"boots": Color("#9a3228"), "belt": Color("#3a2a2a"), "blade": Color("#6a6a70"), "blade_hi": Color("#c8c8d0"),
		"gold": Color("#8a6a3a"), "grip": Color("#3a2414"), "band": Color("#3a2a2a"), "eye": Color("#f0e040"),
		"ear": Color("#e08070"), "rope": Color("#8a6a4a"), "horn": Color("#e8dcc0"), "wing": Color("#3e2036"),
		"wing2": Color("#2a1426"), "bone": Color("#160a12"), "tail": Color("#c8483a")})
	fitch.weapon_type = "spear"
	fitch.goblin = true
	fitch.imp = true
	fitch.size = 0.75
	fitch.hover = 5.0
	fitch.long_hair = false
	fitch.cape = false
	fitch.bulk = 0.8
	fitch.reach = 40.0
	fitch.skills = {"echo": 0, "grudge": 40, "endure": 0, "reversal": 10,  "again": 22}
	fitch.def = 2
	fitch.eva = 25
	var velvette := _make("VELVETTE", "BARBED LASH", 30, 16, 86, 14, x, fc, Color(1.0, 0.4, 0.75), {
		"hair": Color("#7a2a8a"), "skin": Color("#f2ccd6"), "arm": Color("#f2ccd6"), "arm2": Color("#d8aab8"),
		"tunic": Color("#9a1a5a"), "tunic2": Color("#6a1040"), "coat": Color("#1a1018"), "pants": Color("#1a1018"),
		"boots": Color("#100810"), "belt": Color("#1a1018"), "blade": Color("#e0e0e8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e04a9a"), "grip": Color("#2a1418"), "band": Color("#e04a9a"), "eye": Color("#a0104a"),
		"horn": Color("#e2ccd4"), "plate": Color("#1a1018"), "lace": Color("#ff5aa8"), "lips": Color("#b0103e"),
		"wing": Color("#5a1440"), "wing2": Color("#3e0c2c"), "bone": Color("#24081a"), "tail": Color("#3e0c2c"),
		"whip": Color("#2a1418")})
	velvette.weapon_type = "whip"
	velvette.succubus = true
	velvette.long_hair = true
	velvette.cape = false
	velvette.bulk = 0.75
	velvette.reach = 50.0
	velvette.skills = {"cancel": 12, "endure": 0, "dominate": 0}
	velvette.def = 4
	velvette.eva = 12
	var moira := _make("MOIRA", "LAMENT", 22, 15, 85, 10, x, fc, Color(0.6, 1.0, 0.9), {
		"hair": Color("#eef4f2"), "skin": Color("#c4d6d6"), "arm": Color("#c4d6d6"), "arm2": Color("#a2b6b8"),
		"tunic": Color("#8ea4a6"), "tunic2": Color("#6e8486"), "coat": Color("#8ea4a6"), "pants": Color("#8ea4a6"),
		"boots": Color("#8ea4a6"), "belt": Color("#5e7476"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c8dcd8"), "grip": Color("#5e7476"), "band": Color("#5e7476"), "eye": Color("#0a1418"),
		"shawl": Color("#5a6e70"), "glow": Color("#a0f4e0")})
	moira.weapon_type = "tome"
	moira.banshee = true
	moira.robe = true
	moira.hover = 7.0
	moira.long_hair = false
	moira.cape = false
	moira.bulk = 0.7
	moira.spells = ["song"]
	moira.skills = {"phase": 0, "echo": 0, "bane": 11, "nox": 12}
	moira.def = 0
	moira.eva = 14
	var anya := _make("ANYA", "BALANCE POLE", 28, 14, 88, 12, x, fc, Color(1.0, 0.6, 0.8), {
		"hair": Color("#9a3a1a"), "skin": Color("#f0c8a0"), "arm": Color("#f0c8a0"), "arm2": Color("#d4a880"),
		"tunic": Color("#1a7a8a"), "tunic2": Color("#f0c040"), "coat": Color("#1a7a8a"), "pants": Color("#f4eef4"),
		"boots": Color("#e05080"), "belt": Color("#e05080"), "blade": Color("#f0f0f0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d02838"), "grip": Color("#f2ece4"), "band": Color("#e05080"), "eye": Color("#102030")})
	anya.weapon_type = "staff"
	anya.acrobat = true
	anya.long_hair = false
	anya.cape = false
	anya.bulk = 0.65
	anya.skills = {"sidestep": 15, "again": 15, "bravado": 0}
	anya.def = 3
	anya.eva = 20
	var boffo := _make("BOFFO", "BLUNDERBUSS", 32, 15, 78, 15, x, fc, Color(1.0, 0.85, 0.3), {
		"hair": Color("#ff7a1a"), "skin": Color("#f8f4f0"), "paint": Color("#fbf8f6"), "arm": Color("#7a3ab0"),
		"arm2": Color("#5a2a8a"), "tunic": Color("#7a3ab0"), "tunic2": Color("#5a2a8a"), "coat": Color("#7a3ab0"),
		"pants": Color("#7a3ab0"), "boots": Color("#e01818"), "belt": Color("#f0d020"), "blade": Color("#e0e0e8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#f0d020"), "grip": Color("#6a4a2a"), "band": Color("#f0d020"),
		"eye": Color("#102040"), "nose": Color("#e01818"), "lips": Color("#d01020"), "diamond": Color("#2a6ad0"),
		"dot": Color("#f0d020"), "pom": Color("#f8f4f0"), "tie": Color("#1aa0e0"), "hat": Color("#1a1a22"),
		"shoe": Color("#e01818"), "wood": Color("#f0d020"), "gun": Color("#e02828")})
	boffo.weapon_type = "bow"
	boffo.clown = true
	boffo.long_hair = false
	boffo.cape = false
	boffo.bulk = 1.2
	boffo.skills = {"bravado": 0, "headshot": 10, "luck": 4, "chaos": 14, "reversal": 10}
	boffo.def = 3
	boffo.eva = 10
	var gella := _make("GELLA", "OOZE", 30, 14, 84, 8, x, fc, Color(0.45, 0.95, 1.0), {
		"hair": Color("#2ab4cc"), "skin": Color("#8ae4ee"), "arm": Color("#8ae4ee"), "arm2": Color("#62c2d2"),
		"tunic": Color("#3ac8dc"), "tunic2": Color("#1a98b0"), "coat": Color("#3ac8dc"), "pants": Color("#3ac8dc"),
		"boots": Color("#3ac8dc"), "belt": Color("#1a98b0"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"gold": Color("#9af0f8"), "grip": Color("#1a98b0"), "band": Color("#1a98b0"), "eye": Color("#0a2a40"),
		"goo": Color("#4cd2e4"), "core": Color("#ff5aa0")})
	gella.weapon_type = "tome"
	gella.slimegirl = true
	gella.robe = true
	gella.long_hair = false
	gella.cape = false
	gella.bulk = 0.8
	gella.spells = ["ooze"]
	gella.skills = {"regen": 10, "absorb": 10, "rally": 0}
	gella.def = 2
	gella.eva = 8
	var kestra := _make("KESTRA", "TALON BOW", 26, 15, 88, 14, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#5a3a22"), "skin": Color("#e8c49a"), "arm": Color("#e8c49a"), "arm2": Color("#c8a27a"),
		"tunic": Color("#6a4a2a"), "tunic2": Color("#4a321c"), "coat": Color("#7a5634"), "pants": Color("#8a6440"),
		"boots": Color("#e0b030"), "belt": Color("#3a2614"), "blade": Color("#c8ccd4"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c09040"), "grip": Color("#5a3a20"), "band": Color("#3a2614"), "eye": Color("#c08a10"),
		"wing": Color("#9a6a3a"), "wing2": Color("#6a4424"), "scale": Color("#e0b030"), "string": Color("#f0e8d8"),
		"wood": Color("#7a5230")})
	kestra.weapon_type = "bow"
	kestra.harpy = true
	kestra.hover = 6.0
	kestra.long_hair = false
	kestra.cape = false
	kestra.bulk = 0.7
	kestra.skills = {"predator": 0, "meteor": 10, "deadeye": 20, "spite": 30}
	kestra.def = 2
	kestra.eva = 18
	var auriel := _make("AURIEL", "SERAPH BLADE", 32, 16, 90, 10, x, fc, Color(1.0, 0.95, 0.7), {
		"hair": Color("#f0d070"), "skin": Color("#f4d6bc"), "arm": Color("#f8f6f0"), "arm2": Color("#dedad0"),
		"tunic": Color("#f8f6f0"), "tunic2": Color("#dedad0"), "coat": Color("#f8f6f0"), "pants": Color("#f8f6f0"),
		"boots": Color("#e8c040"), "belt": Color("#e8c040"), "blade": Color("#eef2f8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c040"), "grip": Color("#e8c040"), "band": Color("#e8c040"), "eye": Color("#3060a0"),
		"wing": Color("#fbfaf6"), "wing2": Color("#d8d6d0"), "scale": Color("#e8c040"), "halo": Color("#ffe880")})
	auriel.weapon_type = "sword"
	auriel.harpy = true
	auriel.angel = true
	auriel.robe = true
	auriel.hover = 6.0
	auriel.long_hair = true
	auriel.cape = false
	auriel.bulk = 0.75
	auriel.skills = {"miracle": 25, "awe": 0, "favor": 0,}
	auriel.def = 5
	auriel.eva = 12
	var nemessa := _make("NEMESSA", "SCOURGE", 30, 17, 84, 14, x, fc, Color(1.0, 0.3, 0.25), {
		"hair": Color("#141016"), "skin": Color("#d8b8b0"), "arm": Color("#d8b8b0"), "arm2": Color("#b89890"),
		"tunic": Color("#5a1418"), "tunic2": Color("#3a0c10"), "coat": Color("#3a0c10"), "pants": Color("#9a1c20"),
		"boots": Color("#c8a040"), "belt": Color("#141016"), "blade": Color("#e0e0e8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#8a8a90"), "grip": Color("#2a1410"), "band": Color("#141016"), "eye": Color("#ff3020"),
		"wing": Color("#b01c20"), "wing2": Color("#7a1016"), "scale": Color("#c8a040"), "snake": Color("#4a9a3a"),
		"glow": Color("#ff4020"), "whip": Color("#1a0c0c")})
	nemessa.weapon_type = "whip"
	nemessa.harpy = true
	nemessa.fury = true
	nemessa.hover = 6.0
	nemessa.long_hair = false
	nemessa.cape = false
	nemessa.bulk = 0.7
	nemessa.reach = 50.0
	nemessa.skills = {"wrath": 0, "grudge": 15, "favor": 0}
	nemessa.def = 3
	nemessa.eva = 14
	var brynja := _make("BRYNJA", "VALHALLA AXE", 36, 18, 65, 10, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#f0d890"), "skin": Color("#f0c8a8"), "arm": Color("#f0c8a8"), "arm2": Color("#d4a888"),
		"tunic": Color("#3a5a9a"), "tunic2": Color("#2a4274"), "coat": Color("#3a5a9a"), "pants": Color("#d8a838"),
		"boots": Color("#e0b838"), "belt": Color("#e0c060"), "blade": Color("#dce2ec"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c050"), "grip": Color("#5a3a20"), "band": Color("#e0c060"), "helm": Color("#e0c060"),
		"eye": Color("#103050"), "plate": Color("#e8c860"), "wing": Color("#f4d060"), "wing2": Color("#c8a030"),
		"scale": Color("#e0b838")})
	brynja.weapon_type = "axe"
	brynja.harpy = true
	brynja.valkyrie = true
	brynja.hover = 6.0
	brynja.long_hair = false
	brynja.cape = false
	brynja.bulk = 0.8
	brynja.skills = {"parry": 15, "triforce": 10, "favor": 0}
	brynja.def = 7
	brynja.eva = 8
	var mordecai := _make("MORDECAI", "BONE STAFF", 27, 16, 79, 8, x, fc, Color(0.5, 1.0, 0.55), {
		"hair": Color("#141418"), "skin": Color("#a8aca0"), "arm": Color("#1e1e24"), "arm2": Color("#141418"),
		"tunic": Color("#1e1e24"), "tunic2": Color("#141418"), "coat": Color("#1e1e24"), "pants": Color("#141418"),
		"boots": Color("#0e0e10"), "belt": Color("#3a4a30"), "blade": Color("#e0e0e8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#6a7a50"), "grip": Color("#2a2420"), "band": Color("#3a4a30"), "eye": Color("#60ff80"),
		"hood": Color("#121216"), "bone": Color("#e4dcc4"), "glow": Color("#60ff80")})
	mordecai.weapon_type = "tome"
	mordecai.necromancer = true
	mordecai.robe = true
	mordecai.long_hair = false
	mordecai.cape = true
	mordecai.bulk = 0.8
	mordecai.spells = ["soul"]
	mordecai.skills = {"silencer": 8, "leech": 0, "nox": 10, "revive": 0}
	mordecai.def = 2
	mordecai.eva = 5
	var nerios := _make("NERIOS", "TRIDENT", 36, 17, 82, 10, x, fc, Color(0.4, 0.85, 1.0), {
		"hair": Color("#2a8a78"), "skin": Color("#8ac4c0"), "arm": Color("#8ac4c0"), "arm2": Color("#6aa4a0"),
		"tunic": Color("#8ac4c0"), "tunic2": Color("#6aa4a0"), "coat": Color("#2a6a8a"), "pants": Color("#2a6a8a"),
		"boots": Color("#2a6a8a"), "belt": Color("#3a7a3a"), "blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b850"), "grip": Color("#6a5a44"), "band": Color("#e0b850"), "eye": Color("#0a2030"),
		"tail": Color("#2a7a9a"), "belly": Color("#a8e0d8"), "fin": Color("#60d8c8"), "shell": Color("#f0d0b8")})
	nerios.weapon_type = "spear"
	nerios.merman = true
	nerios.long_hair = false
	nerios.cape = false
	nerios.bulk = 1.0
	nerios.reach = 40.0
	nerios.skills = {"sol": 10, "aegis": 12, "pursuit": 0}
	nerios.def = 5
	nerios.eva = 6
	var zahira := _make("ZAHIRA", "SHAMSHIR", 32, 17, 86, 14, x, fc, Color(0.55, 1.0, 0.45), {
		"hair": Color("#141016"), "skin": Color("#d8a878"), "arm": Color("#d8a878"), "arm2": Color("#b88a5c"),
		"tunic": Color("#e0b040"), "tunic2": Color("#d8a878"), "coat": Color("#3a8a4a"), "pants": Color("#3a8a4a"),
		"boots": Color("#3a8a4a"), "belt": Color("#e0b040"), "blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c050"), "grip": Color("#3a2414"), "band": Color("#e0b040"), "eye": Color("#e8c020"),
		"tail": Color("#3a8a4a"), "belly": Color("#e0d090")})
	zahira.weapon_type = "sword"
	zahira.lamia = true
	zahira.long_hair = false
	zahira.cape = false
	zahira.bulk = 0.7
	zahira.skills = {"terra": 12, "grudge": 10, "sap":50}
	zahira.def = 4
	zahira.eva = 12
	var skorgath := _make("SKORGATH", "FLAME LASH", 42, 16, 76, 10, x, fc, Color(1.0, 0.45, 0.15), {
		"hair": Color("#ff6a1a"), "skin": Color("#2e2220"), "arm": Color("#2e2220"), "arm2": Color("#201816"),
		"tunic": Color("#2a1e1c"), "tunic2": Color("#1c1412"), "coat": Color("#3a2418"), "pants": Color("#2a1e1c"),
		"boots": Color("#120c0a"), "belt": Color("#1c1412"), "blade": Color("#ffb040"), "blade_hi": Color("#fff0a0"),
		"gold": Color("#c04a14"), "grip": Color("#1a1010"), "band": Color("#3a2418"), "eye": Color("#ffd060"),
		"horn": Color("#3c3434"), "glow": Color("#ff6a1a"), "wing": Color("#3a1814"), "wing2": Color("#26100c"),
		"bone": Color("#120806"), "tail": Color("#2e2220"), "whip": Color("#a8380e")})
	skorgath.weapon_type = "whip"
	skorgath.balrog = true
	skorgath.size = 1.3
	skorgath.long_hair = false
	skorgath.cape = false
	skorgath.bulk = 1.4
	skorgath.reach = 54.0
	skorgath.front_pad = 4.0
	skorgath.skills = {"wrath": 0, "echo": 0}
	skorgath.def = 4
	skorgath.eva = -6
	var thessor := _make("THESSOR", "LABRYS", 38, 19, 74, 10, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#2a1a10"), "skin": Color("#e8b088"), "arm": Color("#e8b088"), "arm2": Color("#c8906a"),
		"tunic": Color("#e8b088"), "tunic2": Color("#c8906a"), "coat": Color("#6a4424"), "pants": Color("#6a4424"),
		"boots": Color("#2a1a10"), "belt": Color("#5a3a20"), "blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c89a40"), "grip": Color("#7a5a34"), "band": Color("#a03020"), "eye": Color("#100808"),
		"horse": Color("#7a3e1e"), "horse2": Color("#5a2c14"), "mane": Color("#2a1a10")})
	thessor.weapon_type = "axe"
	thessor.mounted = true
	thessor.centaur = true
	thessor.long_hair = true
	thessor.cape = false
	thessor.bulk = 1.0
	thessor.reach = 46.0
	thessor.front_pad = 12.0
	thessor.skills = {"grudge": 15, "counter": 10}
	thessor.def = 5
	thessor.eva = 2
	var stanislaw := _make("STANISLAW", "KOPIA LANCE", 34, 17, 84, 12, x, fc, Color(1.0, 0.4, 0.4), {
		"hair": Color("#4a3020"), "skin": Color("#e8c09a"), "arm": Color("#a01c24"), "arm2": Color("#7a141a"),
		"tunic": Color("#a01c24"), "tunic2": Color("#7a141a"), "coat": Color("#2a3a8a"), "pants": Color("#a01c24"),
		"boots": Color("#d8a830"), "belt": Color("#d8a830"), "blade": Color("#d8dde4"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b850"), "grip": Color("#e8e0d0"), "band": Color("#d02030"), "band2": Color("#f4f0ea"),
		"helm": Color("#b8c0cc"), "plume": Color("#f4f0ea"), "plate": Color("#c8d0dc"), "pelt": Color("#d8a040"),
		"spot": Color("#3a2414"), "wood": Color("#7a4a22"), "feather": Color("#f4f0e6"), "feather2": Color("#cfc6b4"),
		"horse": Color("#3a2a24"), "horse2": Color("#2a1c18"), "mane": Color("#141010"), "eye": Color("#102030")})
	stanislaw.weapon_type = "spear"
	stanislaw.mounted = true
	stanislaw.hussar = true
	stanislaw.long_hair = false
	stanislaw.cape = false
	stanislaw.bulk = 0.8
	stanislaw.reach = 52.0
	stanislaw.front_pad = 12.0
	stanislaw.skills = {"impact": 0, "vantage": 0}
	stanislaw.def = 6
	stanislaw.eva = 2
	var adamon := _make("ADAMON", "DORY", 36, 15, 82, 8, x, fc, Color(1.0, 0.75, 0.35), {
		"hair": Color("#2a1a10"), "skin": Color("#ecc4a0"), "arm": Color("#ecc4a0"), "arm2": Color("#c89a78"),
		"tunic": Color("#a82820"), "tunic2": Color("#7a1c16"), "coat": Color("#a82820"), "pants": Color("#ecc4a0"),
		"boots": Color("#6a4424"), "belt": Color("#6a4424"), "blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b850"), "grip": Color("#8a6038"), "band": Color("#a82820"), "eye": Color("#100808"),
		"plate": Color("#a86a22"), "crest": Color("#c82018"), "rim": Color("#8a5418"), "shield": Color("#ece0c4"),
		"device": Color("#1a1210"), "linen": Color("#ece4d0"), "linen2": Color("#d4cab0")})
	adamon.weapon_type = "spear"
	adamon.hoplite = true
	adamon.long_hair = false
	adamon.cape = true
	adamon.bulk = 0.8
	adamon.reach = 46.0
	adamon.skills = {"aegis": 14, "terra": 20}
	adamon.def = 8
	adamon.eva = -2
	var voss := _make("VOSS", "HEADSMAN'S AXE", 40, 18, 72, 10, x, fc, Color(0.85, 0.2, 0.25), {
		"hair": Color("#1a1618"), "skin": Color("#d8a888"), "arm": Color("#d8a888"), "arm2": Color("#b8886a"),
		"tunic": Color("#d8a888"), "tunic2": Color("#b8886a"), "coat": Color("#5a3a24"), "pants": Color("#2a2426"),
		"boots": Color("#1a1414"), "belt": Color("#3a2618"), "blade": Color("#b8bcc0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#8a8a90"), "grip": Color("#5a4028"), "hood": Color("#1a1618"), "eye": Color("#100808")})
	voss.weapon_type = "axe"
	voss.executioner = true
	voss.long_hair = false
	voss.cape = false
	voss.bulk = 1.3
	voss.skills = {"bloodthirst": 0, "pursuit": 0, "sever": 20}
	voss.def = 5
	voss.eva = -6
	var isko := _make("ISKO", "BALEARIC SLING", 26, 15, 88, 12, x, fc, Color(0.7, 0.85, 0.5), {
		"hair": Color("#2a1a10"), "skin": Color("#d8a070"), "arm": Color("#d8a070"), "arm2": Color("#b8805a"),
		"tunic": Color("#9a4a2a"), "tunic2": Color("#7a3820"), "coat": Color("#8a4024"), "pants": Color("#d8a070"),
		"boots": Color("#7a5a3a"), "belt": Color("#7a5030"), "blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c89a40"), "grip": Color("#5a3a20"), "fleece": Color("#ece4d4"), "cord": Color("#a08860"),
		"stone": Color("#9a948a"), "eye": Color("#100808")})
	isko.weapon_type = "bow"
	isko.slinger = true
	isko.long_hair = false
	isko.cape = false
	isko.bulk = 0.7
	isko.skills = {"topple": 32, "headshot": 10, "favor": 0}
	isko.def = 3
	isko.eva = 24
	var kalliste := _make("KALLISTE", "XYSTON", 34, 16, 82, 12, x, fc, Color(0.95, 0.55, 0.4), {
		"hair": Color("#1a1210"), "skin": Color("#c88a5e"), "arm": Color("#c88a5e"), "arm2": Color("#a86e48"),
		"tunic": Color("#8a6a3a"), "tunic2": Color("#6a5028"), "coat": Color("#6a4424"), "pants": Color("#6a4424"),
		"boots": Color("#2a1a10"), "belt": Color("#5a3a20"), "blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d0a040"), "grip": Color("#8a6038"), "band": Color("#a02828"), "feather": Color("#f0ece0"),
		"paint": Color("#c03020"), "eye": Color("#100808"),
		"horse": Color("#d8d0c4"), "horse2": Color("#aaa296"), "mane": Color("#3a2a20")})
	kalliste.weapon_type = "spear"
	kalliste.mounted = true
	kalliste.centaur = true
	kalliste.centauress = true
	kalliste.amazon = true
	kalliste.long_hair = false
	kalliste.cape = false
	kalliste.bulk = 0.7
	kalliste.reach = 50.0
	kalliste.front_pad = 12.0
	kalliste.skills = {"astra": 12, "sidestep": 10}
	kalliste.def = 5
	kalliste.eva = 6
	var ilyra := _make("ILYRA", "KOPIS", 36, 16, 80, 8, x, fc, Color(0.6, 0.75, 1.0), {
		"hair": Color("#d8d8e0"), "skin": Color("#f0c8a8"), "arm": Color("#f0c8a8"), "arm2": Color("#d0a888"),
		"tunic": Color("#2a4a8a"), "tunic2": Color("#1c3466"), "coat": Color("#1c3466"), "pants": Color("#1c3466"),
		"boots": Color("#1a1414"), "belt": Color("#3a2a20"), "blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d8b040"), "grip": Color("#5a3a20"), "band": Color("#d8b040"), "gem": Color("#40a0e0"),
		"rim": Color("#8a909a"), "shield": Color("#c8ccd4"), "eye": Color("#102040"),
		"horse": Color("#2e2a2c"), "horse2": Color("#1e1a1c"), "mane": Color("#d8d8e0")})
	ilyra.weapon_type = "sword"
	ilyra.mounted = true
	ilyra.centaur = true
	ilyra.centauress = true
	ilyra.long_hair = false
	ilyra.cape = false
	ilyra.bulk = 0.7
	ilyra.reach = 44.0
	ilyra.front_pad = 12.0
	ilyra.skills = {"parry": 20, "aether": 12}
	ilyra.def = 6
	ilyra.eva = 4
	var thag := _make("THAG", "KNOBBLED CLUB", 40, 17, 70, 8, x, fc, Color(0.9, 0.7, 0.4), {
		"hair": Color("#2a1c12"), "skin": Color("#c8946a"), "arm": Color("#c8946a"), "arm2": Color("#a8764e"),
		"tunic": Color("#c8946a"), "tunic2": Color("#a8764e"), "coat": Color("#8a6038"), "pants": Color("#c8946a"),
		"boots": Color("#a8764e"), "belt": Color("#4a3018"), "blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c89a40"), "grip": Color("#7a5030"), "fur": Color("#9a6a3a"), "spot": Color("#5a3a1c"),
		"stone": Color("#8a847a"), "eye": Color("#100808")})
	thag.weapon_type = "axe"
	thag.caveman = true
	thag.long_hair = false
	thag.cape = false
	thag.bulk = 1.3
	thag.skills = {"wrath": 0, "grit": 0}
	thag.def = 3
	thag.eva = -2
	var akagane := _make("AKAGANE", "KANABO", 44, 18, 70, 8, x, fc, Color(1.0, 0.4, 0.3), {
		"hair": Color("#1a1418"), "skin": Color("#c8382c"), "arm": Color("#c8382c"), "arm2": Color("#a02a20"),
		"tunic": Color("#c8382c"), "tunic2": Color("#a02a20"), "coat": Color("#e0a030"), "pants": Color("#c8382c"),
		"boots": Color("#a02a20"), "belt": Color("#d8c890"), "blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b840"), "grip": Color("#2a1a10"), "iron": Color("#3a3a44"), "horn": Color("#ece0b0"),
		"tiger": Color("#e0a030"), "stone": Color("#8a847a"), "eye": Color("#ffe040")})
	akagane.weapon_type = "axe"
	akagane.oni = true
	akagane.size = 1.2
	akagane.long_hair = false
	akagane.cape = false
	akagane.bulk = 1.5
	akagane.skills = {"desperado": 0, "meteor": 15}
	akagane.def = 5
	akagane.eva = -8
	var averil := _make("SIR AVERIL", "GRAVE BLADE", 36, 15, 76, 8, x, fc, Color(0.45, 1.0, 0.8), {
		"hair": Color("#1a1c20"), "skin": Color("#5a6070"), "tunic": Color("#4a4e5a"), "tunic2": Color("#30343e"),
		"coat": Color("#1e2a28"), "pants": Color("#3e424e"), "boots": Color("#22242a"), "belt": Color("#7aa890"),
		"blade": Color("#c8d4dc"), "blade_hi": Color("#e8fff8"), "gold": Color("#7aa890"), "grip": Color("#1a1c20"),
		"band": Color("#2a5a4a"), "helm": Color("#3a3e4a"), "eye": Color("#70ffd0"), "arm": Color("#4a4e5a"),
		"arm2": Color("#30343e"), "shield": Color("#1e3a34"), "horn": Color("#c8c0a8"), "wisp": Color("#70ffd0")})
	averil.armored = true
	averil.headless = true
	averil.bulk = 1.5
	averil.reach = 36.0
	averil.front_pad = 3.0
	averil.long_hair = false
	averil.cape = false
	averil.skills = {"aegis": 14, "eclipse": 10}
	averil.def = 9
	averil.eva = -6
	var absalom := _make("ABSALOM", "HARVEST SCYTHE", 34, 16, 80, 10, x, fc, Color(1.0, 0.6, 0.25), {
		"hair": Color("#141018"), "skin": Color("#3a3640"), "arm": Color("#1e1a22"), "arm2": Color("#141018"),
		"tunic": Color("#1e1a22"), "tunic2": Color("#141018"), "coat": Color("#2a0e10"), "pants": Color("#1e1a22"),
		"boots": Color("#0e0c10"), "belt": Color("#3a3036"), "blade": Color("#b8c0c8"), "blade_hi": Color("#fff4e0"),
		"gold": Color("#8a7a50"), "grip": Color("#2a2026"), "band": Color("#2a0e10"), "helm": Color("#3a3640"),
		"plate": Color("#3a3640"), "wisp": Color("#ff9a30"), "pumpkin": Color("#e07820"), "eye": Color("#ff9a30"),
		"horse": Color("#1c181c"), "horse2": Color("#100e12"), "mane": Color("#2c262c")})
	absalom.weapon_type = "scythe"
	absalom.mounted = true
	absalom.headless = true
	absalom.long_hair = false
	absalom.cape = true
	absalom.bulk = 0.9
	absalom.reach = 48.0
	absalom.front_pad = 12.0
	absalom.skills = {"eclipse": 10, "pursuit": 0, "again": 12}
	absalom.def = 6
	absalom.eva = 2
	var kohaku := _make("KOHAKU", "FOXFIRE FANGS", 30, 17, 88, 14, x, fc, Color(0.55, 0.8, 1.0), {
		"hair": Color("#d87a28"), "skin": Color("#e8902e"), "tunic": Color("#e8902e"), "tunic2": Color("#b8661c"),
		"coat": Color("#e8902e"), "pants": Color("#b8661c"), "boots": Color("#2a1810"), "belt": Color("#b8661c"),
		"blade": Color("#f6f0e6"), "blade_hi": Color("#ffffff"), "gold": Color("#f6f0e6"), "grip": Color("#b8661c"),
		"band": Color("#e8902e"), "eye": Color("#e8c040"),
		"horse": Color("#e8902e"), "horse2": Color("#b8661c"), "belly": Color("#f6f0e6"), "mane": Color("#2a1810"),
		"fire": Color("#6ab8ff")})
	kohaku.weapon_type = "fang"
	kohaku.wolf = true
	kohaku.kitsune = true
	kohaku.size = 0.95
	kohaku.reach = 44.0
	kohaku.front_pad = 13.0
	kohaku.skills = {"sidestep": 20, "cancel": 15}
	kohaku.def = 2
	kohaku.eva = 14
	var euryale := _make("EURYALE", "STONE GAZE", 32, 15, 84, 8, x, fc, Color(0.6, 1.0, 0.4), {
		"hair": Color("#1e2a1a"), "skin": Color("#a8c098"), "arm": Color("#a8c098"), "arm2": Color("#88a078"),
		"tunic": Color("#b08a3a"), "tunic2": Color("#8a6a2a"), "coat": Color("#2a6a5a"), "pants": Color("#2a6a5a"),
		"boots": Color("#2a6a5a"), "belt": Color("#b08a3a"), "blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b040"), "grip": Color("#3a2a1a"), "band": Color("#e0b040"), "eye": Color("#a0ff60"),
		"tail": Color("#2a6a5a"), "belly": Color("#d8d0a0"), "snake": Color("#9ad848"), "glow": Color("#b0ff50")})
	euryale.weapon_type = "tome"
	euryale.gorgon = true
	euryale.long_hair = false
	euryale.cape = false
	euryale.bulk = 0.75
	euryale.spells = ["stonegaze", "venom"]
	euryale.skills = {"petrify": 7, "leech": 0, "deadeye":20 }
	euryale.def = 3
	euryale.eva = 8
	var ligeia := _make("LIGEIA", "SIREN SONG", 28, 15, 86, 10, x, fc, Color(0.55, 0.85, 1.0), {
		"hair": Color("#4a2a78"), "skin": Color("#ecd2c4"), "arm": Color("#ecd2c4"), "arm2": Color("#ccb0a2"),
		"tunic": Color("#ecd2c4"), "tunic2": Color("#ccb0a2"), "coat": Color("#3a8ab0"), "pants": Color("#3a8ab0"),
		"boots": Color("#3a8ab0"), "belt": Color("#3a7a6a"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8d0a0"), "grip": Color("#5a6a7a"), "band": Color("#e8d0a0"), "eye": Color("#10283a"),
		"tail": Color("#3a8ab0"), "belly": Color("#c8eef0"), "fin": Color("#8ad8f0"), "shell": Color("#e888b0"),
		"wing": Color(0.62, 0.86, 1.0, 0.88), "wing2": Color(0.42, 0.64, 0.86, 0.88), "glow": Color("#a0e8ff"), "lips": Color("#c04a6a")})
	ligeia.weapon_type = "tome"
	ligeia.merman = true
	ligeia.siren = true
	ligeia.hover = 8.0
	ligeia.long_hair = false
	ligeia.cape = false
	ligeia.bulk = 0.7
	ligeia.spells = ["song"]
	ligeia.skills = {"echo": 0, "cancel": 15}
	ligeia.def = 2
	ligeia.eva = 12
	var coralie := _make("CORALIE", "CORAL CUTLASS", 34, 16, 84, 10, x, fc, Color(1.0, 0.55, 0.5), {
		"hair": Color("#d0402e"), "skin": Color("#f0c8a8"), "arm": Color("#f0c8a8"), "arm2": Color("#d4a888"),
		"tunic": Color("#f0c8a8"), "tunic2": Color("#d4a888"), "coat": Color("#2a9a8a"), "pants": Color("#2a9a8a"),
		"boots": Color("#2a9a8a"), "belt": Color("#3a7a3a"), "blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c050"), "grip": Color("#6a3a2a"), "band": Color("#e8c050"), "eye": Color("#0a2030"),
		"tail": Color("#2a9a8a"), "belly": Color("#b8f0d8"), "fin": Color("#f08a70"), "shell": Color("#f0a890"),
		"shield": Color("#e2d8f4"), "lips": Color("#c04040")})
	coralie.weapon_type = "sword"
	coralie.merman = true
	coralie.mermaid = true
	coralie.long_hair = false
	coralie.cape = false
	coralie.bulk = 0.8
	coralie.skills = {"aegis": 12, "counter": 15}
	coralie.def = 5
	coralie.eva = 6
	var ophirax := _make("OPHIRAX", "VENOM FANGS", 38, 17, 80, 10, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#7a5530"), "skin": Color("#7a5530"), "tunic": Color("#7a5530"), "tunic2": Color("#4a3218"),
		"coat": Color("#7a5530"), "pants": Color("#4a3218"), "boots": Color("#2a1c10"), "belt": Color("#4a3218"),
		"blade": Color("#f4ecdc"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#4a3218"),
		"band": Color("#7a5530"), "eye": Color("#ffe040"),
		"horse": Color("#7a5530"), "horse2": Color("#3e2814"), "belly": Color("#e0c870"), "mane": Color("#c8302c")})
	ophirax.weapon_type = "fang"
	ophirax.wolf = true
	ophirax.basilisk = true
	ophirax.size = 1.25
	ophirax.reach = 44.0
	ophirax.front_pad = 12.0
	ophirax.skills = {"petrify": 6, "leech": 0, "pursuit": 0, "sap":35}
	ophirax.def = 4
	ophirax.eva = 0
	var gallix := _make("GALLIX", "STONE BEAK", 32, 16, 88, 12, x, fc, Color(1.0, 0.6, 0.4), {
		"hair": Color("#b84a20"), "skin": Color("#b84a20"), "tunic": Color("#b84a20"), "tunic2": Color("#7a2a14"),
		"coat": Color("#b84a20"), "pants": Color("#7a2a14"), "boots": Color("#e0a020"), "belt": Color("#7a2a14"),
		"blade": Color("#f0c030"), "blade_hi": Color("#ffffff"), "gold": Color("#f0c030"), "grip": Color("#7a2a14"),
		"band": Color("#b84a20"), "eye": Color("#ffe040"),
		"horse": Color("#b84a20"), "horse2": Color("#7a2a14"), "belly": Color("#e8b040"), "mane": Color("#e02828"),
		"beak": Color("#f0c030"), "talon": Color("#e0a020"), "tail": Color("#3a7a3a"),
		"wing": Color("#4a8a40"), "wing2": Color("#2e5e2a"), "bone": Color("#1e3a18")})
	gallix.weapon_type = "fang"
	gallix.wolf = true
	gallix.cockatrice = true
	gallix.size = 0.9
	gallix.reach = 40.0
	gallix.front_pad = 10.0
	gallix.skills = {"petrify": 7, "again": 15, "topple": 10}
	gallix.def = 3
	gallix.eva = 16
	var tarobo := _make("TAROBO", "TENGU KATANA", 30, 16, 86, 10, x, fc, Color(0.85, 0.9, 1.0), {
		"hair": Color("#ecebe4"), "skin": Color("#c8362c"), "arm": Color("#5a6078"), "arm2": Color("#444a60"),
		"tunic": Color("#6a7088"), "tunic2": Color("#4a5068"), "coat": Color("#3a3a48"), "pants": Color("#3a3a48"),
		"boots": Color("#5a3a20"), "belt": Color("#2a2a34"), "blade": Color("#e4e8f0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c8a050"), "grip": Color("#202028"), "band": Color("#2a2a34"), "eye": Color("#ffd040"),
		"saya": Color("#1a1a22"), "collar": Color("#ece6d8"), "wing": Color("#24242e"), "wing2": Color("#14141a"),
		"sash": Color("#ece6d8"), "pom": Color("#e85a8a"), "cap": Color("#141418"), "cord": Color("#141418")})
	tarobo.weapon_type = "katana"
	tarobo.tengu = true
	tarobo.robe = true
	tarobo.reach = 36.0
	tarobo.long_hair = false
	tarobo.cape = false
	tarobo.bulk = 0.75
	tarobo.skills = {"astra": 12, "sidestep": 18, "parry": 15}
	tarobo.def = 3
	tarobo.eva = 8
	var thaddeus := _make("THADDEUS", "BREWER'S AXE", 38, 17, 82, 10, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#d8682c"), "skin": Color("#eec4a0"), "arm": Color("#e8e2d4"), "arm2": Color("#c8c0b0"),
		"tunic": Color("#e8e2d4"), "tunic2": Color("#c8c0b0"), "coat": Color("#5a3a6a"), "pants": Color("#3a3040"),
		"boots": Color("#3a2618"), "belt": Color("#5a3a20"), "apron": Color("#8a5a32"), "blade": Color("#9aa0a8"),
		"blade_hi": Color("#ffffff"), "grip": Color("#6a4a2a"), "gold": Color("#d8a840"), "band": Color("#5a3a20"),
		"eye": Color("#100808"), "glass": Color("#c8e8e0"), "lens": Color("#60d0a0")})
	thaddeus.weapon_type = "axe"
	thaddeus.alchemist = true
	thaddeus.long_hair = false
	thaddeus.cape = false
	thaddeus.bulk = 0.85
	thaddeus.reach = 34.0
	thaddeus.skills = {"regen": 5, "ignis": 20, "perfection": 0}
	thaddeus.def = 4
	thaddeus.eva = 6
	var ebenezer := _make("EBENEZER", "GRAVE SPADE", 36, 16, 78, 8, x, fc, Color(0.75, 0.85, 0.6), {
		"hair": Color("#4a4038"), "skin": Color("#d8b898"), "arm": Color("#d8d0c0"), "arm2": Color("#b0a898"),
		"tunic": Color("#d8d0c0"), "tunic2": Color("#b0a898"), "coat": Color("#3a3830"), "pants": Color("#4a4438"),
		"boots": Color("#2a2018"), "belt": Color("#8a7a50"), "vest": Color("#4a5038"), "rope": Color("#a89060"),
		"iron": Color("#3a3a3e"), "hat": Color("#2e2a26"), "blade": Color("#8a8e96"), "blade_hi": Color("#d8dce4"),
		"grip": Color("#8a6a40"), "gold": Color("#a89060"), "band": Color("#1a1814"), "eye": Color("#100808")})
	ebenezer.weapon_type = "axe"
	ebenezer.gravedigger = true
	ebenezer.long_hair = false
	ebenezer.cape = false
	ebenezer.bulk = 0.95
	ebenezer.reach = 36.0
	ebenezer.skills = {"grit": 0, "grudge": 20}
	ebenezer.def = 5
	ebenezer.eva = 2
	var durgan := _make("DURGAN", "PICKAXE", 34, 17, 77, 10, x, fc, Color(1.0, 0.8, 0.4), {
		"hair": Color("#3a2a1e"), "skin": Color("#e0b090"), "arm": Color("#b8ac90"), "arm2": Color("#988c72"),
		"tunic": Color("#b8ac90"), "tunic2": Color("#988c72"), "coat": Color("#4a4a52"), "pants": Color("#4a4a52"),
		"boots": Color("#2a2018"), "belt": Color("#5a3a20"), "braces": Color("#7a2a20"), "sack": Color("#9a8458"),
		"hat": Color("#6a4a2a"), "gold": Color("#c8a040"), "blade": Color("#7a7e86"), "blade_hi": Color("#d8dce4"),
		"grip": Color("#9a7448"), "band": Color("#5a3a20"), "eye": Color("#100808")})
	durgan.weapon_type = "axe"
	durgan.miner = true
	durgan.long_hair = false
	durgan.cape = false
	durgan.bulk = 1.0
	durgan.reach = 34.0
	durgan.skills = {"luna": 15, "grit": 0, "terra": 20}
	durgan.def = 5
	durgan.eva = 2
	var noctiel := _make("NOCTIEL", "BLACK FLAME", 30, 15, 86, 10, x, fc, Color(0.75, 0.4, 0.9), {
		"hair": Color("#14101c"), "skin": Color("#e8d4d0"), "arm": Color("#2a2234"), "arm2": Color("#1c1626"),
		"tunic": Color("#2a2234"), "tunic2": Color("#1c1626"), "coat": Color("#2a2234"), "pants": Color("#2a2234"),
		"boots": Color("#6a6070"), "belt": Color("#6a6070"), "blade": Color("#eef2f8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#8a8090"), "grip": Color("#6a6070"), "band": Color("#6a6070"), "eye": Color("#ff3040"),
		"wing": Color("#24202c"), "wing2": Color("#141018"), "scale": Color("#6a6070"), "halo": Color("#a0303a"),
		"chain": Color("#8a8090"), "gem": Color("#d02030"), "glow": Color("#b060ff")})
	noctiel.weapon_type = "tome"
	noctiel.harpy = true
	noctiel.fallen = true
	noctiel.robe = true
	noctiel.hover = 6.0
	noctiel.long_hair = false
	noctiel.cape = false
	noctiel.bulk = 0.75
	noctiel.spells = ["blackflame", "fallenstar"]
	noctiel.skills = {"bravado": 0, "eclipse": 8, "again": 15, "spite": 25}
	noctiel.def = 2
	noctiel.eva = 12
	var cuauhtli := _make("CUAUHTLI", "MACUAHUITL", 33, 16, 86, 12, x, fc, Color(1.0, 0.8, 0.4), {
		"hair": Color("#1a1210"), "skin": Color("#b87a50"), "arm": Color("#b87a50"), "arm2": Color("#9a6040"),
		"tunic": Color("#ece4d0"), "tunic2": Color("#ccc2a8"), "coat": Color("#ece4d0"), "pants": Color("#ece4d0"),
		"boots": Color("#8a5a30"), "belt": Color("#c83a2a"), "helm": Color("#6a4424"), "beak": Color("#e8b030"),
		"feather": Color("#7a4e28"), "feather2": Color("#d8b070"), "shield": Color("#2a8a7a"), "rim": Color("#e8c040"),
		"blade": Color("#3a3050"), "blade_hi": Color("#c0b0e0"), "grip": Color("#a87040"), "gold": Color("#e8c040"),
		"band": Color("#c83a2a"), "eye": Color("#100808")})
	cuauhtli.weapon_type = "sword"
	cuauhtli.eaglewarrior = true
	cuauhtli.long_hair = false
	cuauhtli.cape = false
	cuauhtli.bulk = 0.85
	cuauhtli.reach = 36.0
	cuauhtli.skills = {"again": 15, "sol": 15, "pursuit": 0}
	cuauhtli.def = 4
	cuauhtli.eva = 10
	var lucien := _make("LUCIEN", "BLOOD RAPIER", 30, 15, 84, 10, x, fc, Color(1.0, 0.3, 0.35), {
		"hair": Color("#100c10"), "skin": Color("#e4e0e8"), "arm": Color("#1a1620"), "arm2": Color("#120e16"),
		"tunic": Color("#7a1424"), "tunic2": Color("#5a0e1a"), "coat": Color("#141018"), "pants": Color("#1a1620"),
		"boots": Color("#0e0a0e"), "belt": Color("#3a2a30"), "lining": Color("#b01830"), "cravat": Color("#f0ece8"),
		"gem": Color("#e01830"), "blade": Color("#e0e6ee"), "blade_hi": Color("#ffffff"), "gold": Color("#c8a050"),
		"grip": Color("#2a2026"), "band": Color("#7a1424"), "eye": Color("#ff2030")})
	lucien.weapon_type = "rapier"
	lucien.vampire = true
	lucien.long_hair = false
	lucien.cape = true
	lucien.bulk = 0.75
	lucien.skills = {"leech": 0, "sol": 15, "bloodthirst": 0}
	lucien.def = 7
	lucien.eva = 8
	var damarion := _make("DAMARION", "WARHAMMER", 40, 17, 70, 8, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#2a1a12"), "skin": Color("#6a4028"), "muzzle": Color("#c8a080"), "horn": Color("#ece0c4"),
		"tunic": Color("#8a929e"), "tunic2": Color("#5a626e"), "coat": Color("#6a727e"), "pants": Color("#6a727e"),
		"boots": Color("#3a3e46"), "belt": Color("#8a5a30"), "blade": Color("#a8b0bc"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d0a040"), "grip": Color("#5a3a20"), "band": Color("#a02020"), "helm": Color("#b4bcc8"),
		"eye": Color("#101018"), "arm": Color("#8a929e"), "arm2": Color("#5a626e"), "shield": Color("#6a1a1a")})
	damarion.weapon_type = "axe"
	damarion.armored = true
	damarion.minotaur = true
	damarion.minoknight = true
	damarion.bulk = 1.6
	damarion.reach = 36.0
	damarion.front_pad = 3.0
	damarion.long_hair = false
	damarion.cape = false
	damarion.skills = {"meteor": 8, "desperado": 0, "aegis": 10}
	damarion.def = 6
	damarion.eva = -4
	var bayard := _make("BAYARD", "IRON FLAIL", 38, 16, 74, 8, x, fc, Color(0.9, 0.9, 1.0), {
		"hair": Color("#1a1210"), "skin": Color("#5a3a24"), "tunic": Color("#8a929e"), "tunic2": Color("#5a626e"),
		"coat": Color("#6a727e"), "pants": Color("#6a727e"), "boots": Color("#3a3e46"), "belt": Color("#8a5a30"),
		"blade": Color("#a8b0bc"), "blade_hi": Color("#ffffff"), "gold": Color("#d0a040"), "grip": Color("#5a3a20"),
		"band": Color("#c02828"), "helm": Color("#b4bcc8"), "eye": Color("#101018"), "arm": Color("#8a929e"),
		"arm2": Color("#5a626e"), "shield": Color("#20406a"), "iron": Color("#3a3c46")})
	bayard.weapon_type = "flail"
	bayard.armored = true
	bayard.horseknight = true
	bayard.bulk = 1.5
	bayard.reach = 40.0
	bayard.front_pad = 3.0
	bayard.long_hair = false
	bayard.cape = false
	bayard.skills = {"grit": 0, "aegis": 10}
	bayard.def = 6
	bayard.eva = -3
	var zorgrath := _make("ZORGRATH", "DOOM BLADE", 37, 19, 65, 10, x, fc, Color(1.0, 0.3, 0.2), {
		"hair": Color("#e8e4e0"), "skin": Color("#a04838"), "arm": Color("#2a2228"), "arm2": Color("#1a1418"),
		"tunic": Color("#2a2228"), "tunic2": Color("#1a1418"), "coat": Color("#8a1420"), "pants": Color("#2a2228"),
		"boots": Color("#141014"), "belt": Color("#3a2a2a"), "plate": Color("#26222a"), "horn": Color("#2a2420"),
		"iron": Color("#4a4650"), "glow": Color("#ff4a20"), "bone": Color("#e8e0cc"), "blade": Color("#1e1a22"),
		"blade_hi": Color("#ff6040"), "gold": Color("#c8a050"), "grip": Color("#3a2a2a"), "band": Color("#8a1420"),
		"eye": Color("#ff4a20")})
	zorgrath.weapon_type = "sword"
	zorgrath.demonlord = true
	zorgrath.size = 1.15
	zorgrath.bulk = 1.1
	zorgrath.reach = 40.0
	zorgrath.long_hair = false
	zorgrath.cape = true
	zorgrath.skills = {"bane": 11, "wrath": 0, "leech": 0, "dread": 0}
	zorgrath.def = 5
	zorgrath.eva = -10
	var vesk := _make("VESK", "HATCHET", 30, 15, 86, 14, x, fc, Color(1.0, 0.75, 0.35), {
		"hair": Color("#3a2a1e"), "skin": Color("#e0b898"), "arm": Color("#3a3a40"), "arm2": Color("#2a2a30"),
		"tunic": Color("#3a3a40"), "tunic2": Color("#2a2a30"), "coat": Color("#2e3028"), "pants": Color("#2e3028"),
		"boots": Color("#1e1a16"), "belt": Color("#5a3a20"), "helm": Color("#26282a"), "mask": Color("#6a2a24"),
		"bomb": Color("#1a1a1e"), "rope": Color("#c8a060"), "satchel": Color("#6a5034"), "blade": Color("#9aa0a8"),
		"blade_hi": Color("#ffffff"), "grip": Color("#6a4a2a"), "gold": Color("#a08050"), "band": Color("#5a3a20"),
		"eye": Color("#100808")})
	vesk.weapon_type = "axe"
	vesk.saboteur = true
	vesk.hood = true
	vesk.mask = true
	vesk.long_hair = false
	vesk.cape = false
	vesk.bulk = 0.7
	vesk.reach = 30.0
	vesk.skills = {"cancel": 15, "sidestep": 15, "again": 12}
	vesk.def = 3
	vesk.eva = 18
	var tamati := _make("TAMATI", "TAIAHA", 34, 15, 80, 12, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#14100e"), "skin": Color("#a86a44"), "arm": Color("#a86a44"), "arm2": Color("#8a5434"),
		"tunic": Color("#a86a44"), "tunic2": Color("#8a5434"), "coat": Color("#a86a44"), "pants": Color("#a86a44"),
		"boots": Color("#8a5434"), "belt": Color("#3a2418"), "cord": Color("#3a2418"), "jade": Color("#3aa070"),
		"flax": Color("#d8b860"), "flax2": Color("#1a1410"), "plume": Color("#c02820"), "blade": Color("#7a4a28"),
		"blade_hi": Color("#c08858"), "grip": Color("#6a3a1e"), "gold": Color("#d8b860"), "band": Color("#3a2418"),
		"eye": Color("#100808")})
	tamati.weapon_type = "spear"
	tamati.maori = true
	tamati.long_hair = false
	tamati.cape = false
	tamati.bulk = 1.0
	tamati.reach = 46.0
	tamati.skills = {"counter": 15, "sol": 12, "resolve": 0}
	tamati.def = 4
	tamati.eva = 7
	var maisie := _make("MAISIE", "SILVER KNIVES", 26, 14, 90, 18, x, fc, Color(0.85, 0.85, 1.0), {
		"hair": Color("#2a1e1a"), "skin": Color("#f0c8a8"), "tunic": Color("#1e1c24"), "tunic2": Color("#141218"),
		"coat": Color("#1e1c24"), "pants": Color("#1e1c24"), "boots": Color("#141218"), "belt": Color("#141218"),
		"apron": Color("#f4f2f0"), "blade": Color("#dce2ea"), "blade_hi": Color("#ffffff"), "grip": Color("#2a2a30"),
		"gold": Color("#c8b070"), "band": Color("#f4f2f0"), "eye": Color("#3a2030"), "arm": Color("#1e1c24"),
		"arm2": Color("#141218")})
	maisie.weapon_type = "dagger"
	maisie.maid = true
	maisie.robe = true
	maisie.long_hair = false
	maisie.cape = false
	maisie.bulk = 0.6
	maisie.reach = 26.0
	maisie.skills = {"grace": 0, "again": 20, "topple": 12, "perfection": 0}
	maisie.def = 3
	maisie.eva = 10
	var meridius := _make("MERIDIUS", "ARCANE STAFF", 30, 17, 87, 8, x, fc, Color(0.6, 0.8, 1.0), {
		"hair": Color("#f0f0f4"), "skin": Color("#e8c0a0"), "tunic": Color("#2a3a8a"), "tunic2": Color("#1e2a66"),
		"coat": Color("#2a3a8a"), "pants": Color("#1e2a66"), "boots": Color("#2a2030"), "belt": Color("#c8a050"),
		"trim": Color("#e0c060"), "hat": Color("#2a3a8a"), "star": Color("#f4d860"), "gem": Color("#9ae0ff"),
		"grip": Color("#6a4a2a"), "blade": Color("#f0ead0"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c060"),
		"band": Color("#e0c060"), "eye": Color("#203050"), "arm": Color("#2a3a8a"), "arm2": Color("#1e2a66")})
	meridius.weapon_type = "tome"
	meridius.archmage = true
	meridius.robe = true
	meridius.long_hair = false
	meridius.cape = false
	meridius.bulk = 0.8
	meridius.spells = ["thunder", "fire", "wind"]
	meridius.skills = {"veteran": 0, "lock-in": 0, "aether": 10}
	meridius.def = 2
	meridius.eva = 3
	var silas := _make("SILAS", "FLINTLOCK", 32, 18, 82, 14, x, fc, Color(1.0, 0.85, 0.55), {
		"hair": Color("#141010"), "skin": Color("#d8a07a"), "tunic": Color("#ece6d6"), "tunic2": Color("#d0c8b4"),
		"coat": Color("#5a1e1e"), "pants": Color("#3a3028"), "boots": Color("#1a1612"), "belt": Color("#2a1e14"),
		"sash": Color("#b02828"), "hat": Color("#16141a"), "band": Color("#c02a2a"), "gold": Color("#d8a838"),
		"barrel": Color("#5a5e66"), "stock": Color("#6a4224"), "grip": Color("#6a4224"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "eye": Color("#100808"), "arm": Color("#5a1e1e"), "arm2": Color("#401414")})
	silas.weapon_type = "bow"
	silas.buccaneer = true
	silas.long_hair = false
	silas.cape = false
	silas.bulk = 0.8
	silas.skills = {"bravado": 0, "headshot": 10, "pursuit": 0}
	silas.def = 4
	silas.eva = 6
	var einar := _make("EINAR", "LYRE", 28, 13, 80, 10, x, fc, Color(0.75, 0.9, 1.0), {
		"hair": Color("#e0c070"), "skin": Color("#f0c8a8"), "tunic": Color("#3a6a4a"), "tunic2": Color("#2a4a36"),
		"coat": Color("#3a6a4a"), "pants": Color("#5a4a3a"), "boots": Color("#3a2a1e"), "belt": Color("#5a3a22"),
		"fur": Color("#8a7a68"), "lyre": Color("#7a4a26"), "gold": Color("#c89040"), "band": Color("#a03030"),
		"grip": Color("#5a3a22"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "eye": Color("#203050"),
		"arm": Color("#3a6a4a"), "arm2": Color("#2a4a36")})
	einar.weapon_type = "tome"
	einar.skald = true
	einar.long_hair = false
	einar.cape = false
	einar.bulk = 1.0
	einar.spells = ["song"]
	einar.skills = {"echo": 0, "resolve": 0}
	einar.def = 4
	einar.eva = 6
	var scylla := _make("SCYLLA", "PEARL OF THE DEEP", 31, 17, 85, 10, x, fc, Color(0.4, 1.0, 0.85), {
		"hair": Color("#14303a"), "skin": Color("#b8c8d8"), "arm": Color("#b8c8d8"), "arm2": Color("#9aaabb"),
		"tunic": Color("#2a3a5a"), "tunic2": Color("#1e2a44"), "coat": Color("#2a3a5a"), "pants": Color("#2a3a5a"),
		"boots": Color("#1e2a44"), "belt": Color("#c8b070"), "tail": Color("#7a2a5a"), "belly": Color("#e8c8d8"),
		"coral": Color("#e04a3a"), "pearl": Color("#f0eef4"), "glow": Color("#7affe0"), "blade": Color("#c8d8c0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8b070"), "grip": Color("#2a3a5a"), "band": Color("#e04a3a"),
		"eye": Color("#7affe0")})
	scylla.weapon_type = "tome"
	scylla.abyssal = true
	scylla.long_hair = false
	scylla.cape = false
	scylla.bulk = 0.8
	scylla.spells = ["abyss"]
	scylla.skills = {"eclipse": 10, "leech": 0}
	scylla.def = 3
	scylla.eva = 4
	var krakaur := _make("KRAKAUR", "TENTACLES", 61, 18, 78, 6, x, fc, Color(1.0, 0.45, 0.4), {
		"skin": Color("#a83a4a"), "skin2": Color("#6a1e30"), "belly": Color("#f0c8c0"), "eye": Color("#f0d040"),
		"mouth": Color("#2a1a14"), "hair": Color("#6a1e30"), "tunic": Color("#a83a4a"), "tunic2": Color("#6a1e30"),
		"coat": Color("#a83a4a"), "pants": Color("#6a1e30"), "boots": Color("#6a1e30"), "belt": Color("#6a1e30"),
		"blade": Color("#f0c8c0"), "blade_hi": Color("#ffffff"), "gold": Color("#f0c8c0"), "grip": Color("#6a1e30"),
		"band": Color("#a83a4a"), "arm": Color("#a83a4a"), "arm2": Color("#6a1e30"),
		"horse": Color("#a83a4a"), "horse2": Color("#6a1e30"), "mane": Color("#6a1e30")})
	krakaur.weapon_type = "fang"
	krakaur.wolf = true
	krakaur.kraken = true
	krakaur.size = 1.25
	krakaur.reach = 50.0
	krakaur.front_pad = 16.0
	krakaur.long_hair = false
	krakaur.cape = false
	krakaur.skills = {"grudge": 15, "crush": 0}
	krakaur.def = 1
	krakaur.eva = -6
	var limax := _make("SIR LIMAX", "LANCE", 40, 14, 63, 5, x, fc, Color(0.75, 0.9, 0.6), {
		"hair": Color("#5a4a2a"), "skin": Color("#e0b090"), "tunic": Color("#8a96a0"), "tunic2": Color("#5e6a74"),
		"coat": Color("#3a6a3a"), "pants": Color("#6a747e"), "boots": Color("#3a404a"), "belt": Color("#6a4a2a"),
		"blade": Color("#dce2ea"), "blade_hi": Color("#ffffff"), "gold": Color("#d0b050"), "grip": Color("#5a3a20"),
		"band": Color("#e0d070"), "helm": Color("#a4b0b8"), "eye": Color("#100808"), "arm": Color("#8a96a0"),
		"arm2": Color("#5e6a74"), "shield": Color("#3a6a3a"), "horn": Color("#e8dcc0"),
		"horse": Color("#a8b07a"), "horse2": Color("#6e7650"), "shell": Color("#b06a3a"), "shell2": Color("#6a3a1e"),
		"caparison": Color("#3a6a3a"), "mane": Color("#6e7650"), "belly": Color("#c8d0a0")})
	limax.weapon_type = "spear"
	limax.mounted = true
	limax.snailknight = true
	limax.armored = true
	limax.long_hair = false
	limax.cape = false
	limax.bulk = 1.3
	limax.reach = 50.0
	limax.front_pad = 14.0
	limax.skills = {"aegis": 12, "grit": 0}
	limax.def = 10
	limax.eva = -15
	var kooka := _make("KOOKA", "FETISH STAFF", 28, 16, 85, 8, x, fc, Color(0.55, 1.0, 0.4), {
		"hair": Color("#2a4a1e"), "skin": Color("#5e8a3a"), "arm": Color("#5e8a3a"), "arm2": Color("#4a6e2c"),
		"tunic": Color("#4a3a5a"), "tunic2": Color("#352a44"), "coat": Color("#4a3a5a"), "pants": Color("#4a3a5a"),
		"boots": Color("#2a2030"), "belt": Color("#6a4a2a"), "blade": Color("#c8d8c0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#c8a050"), "grip": Color("#5a3e22"), "band": Color("#8a2a3a"), "helm": Color("#2a2434"),
		"eye": Color("#f0c020"), "crest": Color("#a83a2a"), "belly": Color("#d8d090"), "bone": Color("#ece4cc"),
		"horn": Color("#d8c8a0"), "feather": Color("#3aa0a0"), "rope": Color("#8a6a40"), "pouch": Color("#7a5a34"),
		"herb": Color("#6ac040"), "glow": Color("#8aff5a")})
	kooka.weapon_type = "tome"
	kooka.lizfolk = true
	kooka.kooka = true
	kooka.robe = true
	kooka.long_hair = false
	kooka.cape = false
	kooka.bulk = 0.9
	kooka.spells = ["hex", "venom"]
	kooka.skills = {"hex": 10, "leech": 0, "cancel": 15, "grudge": 15}
	kooka.def = 3
	kooka.eva = 6
	var skarz := _make("SKARZ", "TWIN AXES", 32, 17, 78, 12, x, fc, Color(1.0, 0.6, 0.4), {
		"hair": Color("#3a2a1a"), "skin": Color("#8a7a3a"), "arm": Color("#8a7a3a"), "arm2": Color("#6a5c2a"),
		"tunic": Color("#8a7a3a"), "tunic2": Color("#6a5c2a"), "coat": Color("#5a3a22"), "pants": Color("#7a6a30"),
		"boots": Color("#4a3a1e"), "belt": Color("#4a2e18"), "blade": Color("#c0c4c8"), "blade_hi": Color("#f0f0f0"),
		"gold": Color("#c8a050"), "grip": Color("#5a3a20"), "band": Color("#a02a20"), "eye": Color("#f0c020"),
		"crest": Color("#3a5a2a"), "belly": Color("#d8c890"), "rope": Color("#8a6a40"), "scarf": Color("#b02a22"),
		"sash": Color("#b02a22")})
	skarz.weapon_type = "axe"
	skarz.lizfolk = true
	skarz.lizbandit = true
	skarz.long_hair = false
	skarz.cape = false
	skarz.bulk = 1.0
	skarz.skills = {"again": 12, "wrath": 0}
	skarz.def = 4
	skarz.eva = 8
	var korrum := _make("KORRUM", "STONE FISTS", 44, 16, 67, 4, x, fc, Color(0.6, 0.9, 1.0), {
		"hair": Color("#5a8a3a"), "skin": Color("#8a8478"), "arm": Color("#8a8478"), "arm2": Color("#6a655c"),
		"tunic": Color("#8a8478"), "tunic2": Color("#6a655c"), "coat": Color("#6a655c"), "pants": Color("#7a756a"),
		"boots": Color("#5a564e"), "belt": Color("#5a564e"), "wrap": Color("#8a8478"), "stone2": Color("#4e4a44"),
		"glow": Color("#6ad8ff"), "moss": Color("#5a8a3a"), "blade": Color("#8a8478"), "blade_hi": Color("#c8c4b8"),
		"gold": Color("#6ad8ff"), "grip": Color("#5a564e"), "band": Color("#5a564e"), "eye": Color("#6ad8ff")})
	korrum.weapon_type = "fist"
	korrum.golem = true
	korrum.long_hair = false
	korrum.cape = false
	korrum.size = 1.3
	korrum.bulk = 1.7
	korrum.reach = 28.0
	korrum.front_pad = 4.0
	korrum.skills = {"lock-in": 0}
	korrum.def = 9
	korrum.eva = -10
	var calaver := _make("CALAVER", "GRAVE SCIMITAR", 32, 17, 86, 10, x, fc, Color(0.55, 1.0, 0.75), {
		"hair": Color("#e6dcc0"), "skin": Color("#e6dcc0"), "bone2": Color("#b4a888"), "arm": Color("#e6dcc0"), "arm2": Color("#b4a888"),
		"tunic": Color("#e6dcc0"), "tunic2": Color("#b4a888"), "coat": Color("#5a4a3a"), "pants": Color("#e6dcc0"),
		"boots": Color("#d4c8aa"), "belt": Color("#4a3a2a"), "blade": Color("#a8a49a"), "blade_hi": Color("#e0dcd0"),
		"rust": Color("#8a4a24"), "gold": Color("#7a6a40"), "grip": Color("#3a2a1e"), "band": Color("#5a4a3a"),
		"eye": Color("#70ffb0")})
	calaver.skeleton = true
	calaver.long_hair = false
	calaver.cape = false
	calaver.bulk = 0.0
	calaver.skills = {"leech": 0, "luna": 18, "again": 15}
	calaver.def = 1
	calaver.eva = 12
	var ossia := _make("OSSIA", "BONE BOW", 32, 19, 89, 12, x, fc, Color(0.55, 0.85, 1.0), {
		"hair": Color("#e2dac4"), "skin": Color("#e2dac4"), "bone2": Color("#aea490"), "arm": Color("#e2dac4"), "arm2": Color("#aea490"),
		"tunic": Color("#e2dac4"), "tunic2": Color("#aea490"), "coat": Color("#3a4248"), "pants": Color("#e2dac4"),
		"boots": Color("#d0c6ae"), "belt": Color("#5a3e28"), "helm": Color("#3a4248"), "blade": Color("#ece4cc"),
		"blade_hi": Color("#ffffff"), "rust": Color("#8a4a24"), "gold": Color("#7a6a40"), "grip": Color("#8a7a5e"),
		"band": Color("#3a4248"), "fletch": Color("#9a9a9a"), "eye": Color("#70d8ff")})
	ossia.weapon_type = "bow"
	ossia.skeleton = true
	ossia.skelarcher = true
	ossia.long_hair = false
	ossia.cape = false
	ossia.skills = {"leech": 0, "deadeye": 25}
	ossia.def = 1
	ossia.eva = 12
	var mortis := _make("MORTIS", "PALE SCYTHE", 37, 18, 86, 10, x, fc, Color(0.55, 1.0, 0.6), {
		"hair": Color("#ddd2b6"), "skin": Color("#ddd2b6"), "bone2": Color("#a89c80"), "arm": Color("#ddd2b6"), "arm2": Color("#a89c80"),
		"tunic": Color("#ddd2b6"), "tunic2": Color("#a89c80"), "coat": Color("#2a3a2a"), "pants": Color("#ddd2b6"),
		"boots": Color("#ccc0a4"), "belt": Color("#4a3a2a"), "helm": Color("#4a4440"), "blade": Color("#b0b4a8"),
		"blade_hi": Color("#e8f0e0"), "rust": Color("#8a4a24"), "gold": Color("#6a6a50"), "grip": Color("#3a2e22"),
		"band": Color("#2a3a2a"), "eye": Color("#80ff70"), "glow": Color("#80ff70"),
		"horse": Color("#d8ccae"), "horse2": Color("#a0947a"), "mane": Color("#4a5a48")})
	mortis.weapon_type = "scythe"
	mortis.mounted = true
	mortis.skelhorse = true
	mortis.skeleton = true
	mortis.long_hair = false
	mortis.cape = false
	mortis.bulk = 0.0
	mortis.reach = 48.0
	mortis.front_pad = 12.0
	mortis.skills = {"leech": 0, "sever": 15}
	var esteban := _make("ESTEBAN", "ESTOQUE", 31, 16, 88, 14, x, fc, Color(1.0, 0.45, 0.45), {
		"hair": Color("#14100e"), "skin": Color("#d8a47a"), "arm": Color("#1e6a64"), "arm2": Color("#16504c"),
		"tunic": Color("#1e6a64"), "tunic2": Color("#16504c"), "coat": Color("#1e6a64"), "pants": Color("#1e6a64"),
		"boots": Color("#141014"), "belt": Color("#c8202a"), "shirt": Color("#f4f0e8"), "sash": Color("#c8202a"),
		"stocking": Color("#f0a0b4"), "cape": Color("#d01828"), "helm": Color("#16121a"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e8c04a"), "grip": Color("#5a3a22"), "band": Color("#c8202a"),
		"eye": Color("#100808")})
	esteban.weapon_type = "rapier"
	esteban.matador = true
	esteban.reach = 36.0
	esteban.long_hair = false
	esteban.cape = false
	esteban.bulk = 0.5
	esteban.skills = {"bravado": 0, "sidestep": 20}
	esteban.def = 3
	esteban.eva = 10
	var roxy := _make("ROXY", "CHROME POLE", 27, 15, 86, 12, x, fc, Color(1.0, 0.55, 0.95), {
		"hair": Color("#e05aa8"), "skin": Color("#f0c0a0"), "arm": Color("#f0c0a0"), "arm2": Color("#d8a684"),
		"tunic": Color("#f0c0a0"), "tunic2": Color("#d8a684"), "coat": Color("#2a1430"), "pants": Color("#f0c0a0"),
		"boots": Color("#c01880"), "belt": Color("#2a1430"), "top": Color("#7a28c8"), "shorts": Color("#2a1430"),
		"lips": Color("#e0306a"), "blade": Color("#c8d0dc"), "blade_hi": Color("#ffffff"), "gold": Color("#8a94a4"),
		"grip": Color("#c8d0dc"), "band": Color("#7a28c8"), "eye": Color("#200820")})
	roxy.weapon_type = "staff"
	roxy.poledancer = true
	roxy.reach = 38.0
	roxy.long_hair = false
	roxy.cape = false
	roxy.bulk = 0.4
	roxy.skills = {"grace": 0, "all-out": 0}
	roxy.def = 2
	roxy.eva = 14
	var dutch := _make("DUTCH", "BALL AND CHAIN", 40, 18, 80, 8, x, fc, Color(1.0, 0.8, 0.4), {
		"hair": Color("#3a3028"), "skin": Color("#d4a07a"), "arm": Color("#e8e4d6"), "arm2": Color("#c8c4b6"),
		"tunic": Color("#e8e4d6"), "tunic2": Color("#c8c4b6"), "coat": Color("#e8e4d6"), "pants": Color("#e8e4d6"),
		"boots": Color("#2a2420"), "belt": Color("#3a3028"), "stripe": Color("#26262c"), "patch": Color("#f8f8f0"),
		"iron": Color("#4a4c54"), "blade": Color("#4a4c54"), "blade_hi": Color("#a8acb4"), "gold": Color("#4a4c54"),
		"grip": Color("#4a4c54"), "band": Color("#26262c"), "eye": Color("#100808")})
	dutch.weapon_type = "flail"
	dutch.prisoner = true
	dutch.reach = 40.0
	dutch.long_hair = false
	dutch.cape = false
	dutch.bulk = 1.1
	dutch.skills = {"grudge": 20, "pendulum": 0}
	dutch.def = 4
	dutch.eva = 0
	var raoni := _make("RAONI", "BLOWGUN", 31, 16, 92, 16, x, fc, Color(0.5, 1.0, 0.5), {
		"hair": Color("#120e0c"), "skin": Color("#a8683e"), "arm": Color("#a8683e"), "arm2": Color("#8a542e"),
		"tunic": Color("#a8683e"), "tunic2": Color("#8a542e"), "coat": Color("#7a4a26"), "pants": Color("#a8683e"),
		"boots": Color("#8a542e"), "belt": Color("#5a3a1a"), "paint": Color("#f0ece0"), "paint2": Color("#d02a1e"),
		"bone": Color("#f0e8d0"), "bamboo": Color("#b8a85a"), "fluff": Color("#f4f0e6"), "feather": Color("#2ab0a0"),
		"blade": Color("#8acc40"), "blade_hi": Color("#d0ff90"), "gold": Color("#d0a040"), "grip": Color("#b8a85a"),
		"band": Color("#d02a1e"), "eye": Color("#100808")})
	raoni.weapon_type = "bow"
	raoni.blowdart = true
	raoni.long_hair = false
	raoni.cape = false
	raoni.bulk = 0.4
	raoni.skills = {"headshot": 14, "vantage": 0, "sap": 60}
	raoni.def = 1
	raoni.eva = 14
	var baybars := _make("BAYBARS", "KILIJ", 34, 16, 84, 10, x, fc, Color(1.0, 0.85, 0.45), {
		"hair": Color("#1a1410"), "skin": Color("#c89068"), "arm": Color("#8a929a"), "arm2": Color("#6a727a"),
		"tunic": Color("#8a929a"), "tunic2": Color("#5a626a"), "coat": Color("#b0282a"), "pants": Color("#3a5a8a"),
		"boots": Color("#5a3a22"), "belt": Color("#c8a040"), "helm": Color("#b8c0c8"), "turban": Color("#f2eee4"),
		"mail": Color("#7a8088"), "sash": Color("#b0282a"), "shield": Color("#b0282a"), "shield2": Color("#2a7a5a"),
		"blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#3a2414"),
		"band": Color("#b0282a"), "eye": Color("#100808"), "drape": Color("#2a7a5a"), "drape2": Color("#e0b040"),
		"horse": Color("#c8c0b4"), "horse2": Color("#a09888"), "mane": Color("#4a4440")})
	baybars.weapon_type = "sword"
	baybars.mounted = true
	baybars.mamluk = true
	baybars.caparison = true
	baybars.reach = 47.0
	baybars.front_pad = 12.0
	baybars.long_hair = false
	baybars.cape = false
	baybars.bulk = 0.8
	baybars.skills = {"again": 15, "pursuit": 0}
	baybars.def = 6
	baybars.eva = 2
	var sombat := _make("SOMBAT", "EIGHT LIMBS", 32, 16, 88, 10, x, fc, Color(0.5, 0.75, 1.0), {
		"hair": Color("#120e0c"), "skin": Color("#c08a5c"), "arm": Color("#c08a5c"), "arm2": Color("#a07048"),
		"tunic": Color("#c08a5c"), "tunic2": Color("#a07048"), "coat": Color("#1e48b0"), "pants": Color("#c08a5c"),
		"boots": Color("#c08a5c"), "belt": Color("#1e48b0"), "shorts": Color("#1e48b0"), "trim": Color("#f4f0e8"),
		"mongkhon": Color("#f0e8d4"), "wrap": Color("#c81e28"), "blade": Color("#c81e28"), "blade_hi": Color("#ff8080"),
		"gold": Color("#e0b040"), "grip": Color("#c81e28"), "band": Color("#c81e28"), "eye": Color("#100808")})
	sombat.weapon_type = "fist"
	sombat.muaythai = true
	sombat.reach = 24.0
	sombat.long_hair = false
	sombat.cape = false
	sombat.bulk = 0.8
	sombat.skills = {"momentum": 0, "wrath": 0}
	sombat.def = 3
	sombat.eva = 10
	var vikram := _make("VIKRAM", "KHANDA", 32, 16, 80, 10, x, fc, Color(1.0, 0.65, 0.3), {
		"hair": Color("#14100e"), "skin": Color("#b8805a"), "arm": Color("#efe4cc"), "arm2": Color("#d4c8ae"),
		"tunic": Color("#efe4cc"), "tunic2": Color("#c8b890"), "coat": Color("#efe4cc"), "pants": Color("#f6f2ea"),
		"boots": Color("#8a2a1a"), "belt": Color("#e08a20"), "sash": Color("#e08a20"), "turban": Color("#e0601e"),
		"plume": Color("#f8f4ec"), "pearl": Color("#f4f0e6"), "rim": Color("#c8a040"), "shield": Color("#3a2a20"),
		"blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"), "gold": Color("#e8c04a"), "grip": Color("#5a2a1a"),
		"band": Color("#e0601e"), "eye": Color("#100808")})
	vikram.weapon_type = "sword"
	vikram.rajput = true
	vikram.long_hair = false
	vikram.cape = false
	vikram.bulk = 0.7
	vikram.skills = {"wrath": 0, "parry": 12}
	vikram.def = 6
	vikram.eva = 2
	var hassan := _make("HASSAN", "JAMBIYA", 27, 15, 92, 20, x, fc, Color(0.95, 0.4, 0.4), {
		"hair": Color("#120e0c"), "skin": Color("#b8845c"), "arm": Color("#efeae0"), "arm2": Color("#d2ccbe"),
		"tunic": Color("#efeae0"), "tunic2": Color("#d2ccbe"), "coat": Color("#e6e0d2"), "pants": Color("#d8d2c4"),
		"boots": Color("#6a4a2a"), "belt": Color("#6a4a2a"), "sash": Color("#b0202a"), "helm": Color("#f4f0e8"),
		"veil": Color("#1a1618"), "blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "gold": Color("#c8a040"),
		"grip": Color("#3a2416"), "band": Color("#b0202a"), "eye": Color("#100808")})
	hassan.weapon_type = "dagger"
	hassan.hashashin = true
	hassan.long_hair = false
	hassan.cape = false
	hassan.reach = 24.0
	hassan.bulk = 0.6
	hassan.skills = {"silencer": 10, "sidestep": 15, "pursuit": 0}
	hassan.def = 3
	hassan.eva = 12
	var gideon := _make("GIDEON", "SILVER WHIP", 31, 15, 88, 12, x, fc, Color(0.85, 0.9, 1.0), {
		"hair": Color("#3a2a1e"), "skin": Color("#e0b894"), "arm": Color("#2a2a32"), "arm2": Color("#1e1e26"),
		"tunic": Color("#3a2a2a"), "tunic2": Color("#2a1e1e"), "coat": Color("#2a2a32"), "pants": Color("#3a3438"),
		"boots": Color("#1a1414"), "belt": Color("#5a3a20"), "shirt": Color("#f0ece4"), "helm": Color("#1c1a1e"),
		"silver": Color("#d8dce8"), "stake": Color("#a8804a"), "blade": Color("#d8dce8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d8dce8"), "grip": Color("#3a2416"), "band": Color("#7a1a1a"), "whip": Color("#4a2e1c"),
		"eye": Color("#20303a")})
	gideon.weapon_type = "whip"
	gideon.vamphunter = true
	gideon.long_hair = false
	gideon.cape = false
	gideon.reach = 50.0
	gideon.bulk = 0.7
	gideon.skills = {"ward": 0, "sol": 12, "resolve": 20}
	gideon.def = 4
	gideon.eva = 6
	var khamar := _make("KHAMAR", "FANGS", 34, 17, 82, 12, x, fc, Color(1.0, 0.8, 0.35), {
		"hair": Color("#8a4a1a"), "skin": Color("#d8a050"), "arm": Color("#d8a050"), "arm2": Color("#b88238"),
		"tunic": Color("#d8a050"), "tunic2": Color("#b88238"), "coat": Color("#6a3e1e"), "pants": Color("#d8a050"),
		"boots": Color("#b88238"), "belt": Color("#4a2a16"), "belly": Color("#f0dcb0"), "nose": Color("#3a2018"),
		"claw": Color("#f4ecd8"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "gold": Color("#d8b040"),
		"grip": Color("#4a2a16"), "band": Color("#8a4a1a"), "eye": Color("#e8b030")})
	khamar.weapon_type = "fang"
	khamar.lionman = true
	khamar.long_hair = false
	khamar.cape = false
	khamar.reach = 28.0
	khamar.front_pad = 2.0
	khamar.bulk = 1.0
	khamar.skills = {"wrath": 0, "bloodthirst": 0}
	khamar.def = 4
	khamar.eva = 4
	var oakheart := _make("OAKHEART", "GNARLED FISTS", 48, 17, 74, 4, x, fc, Color(0.7, 1.0, 0.45), {
		"hair": Color("#4a8a3a"), "skin": Color("#6e4e30"), "arm": Color("#6e4e30"), "arm2": Color("#563c24"),
		"tunic": Color("#6e4e30"), "tunic2": Color("#563c24"), "coat": Color("#563c24"), "pants": Color("#6e4e30"),
		"boots": Color("#4a3420"), "belt": Color("#4a3420"), "wrap": Color("#6e4e30"), "stone2": Color("#3a2716"),
		"leaf": Color("#4a9a3a"), "moss": Color("#7ab048"), "glow": Color("#d8ff70"), "blade": Color("#6e4e30"),
		"blade_hi": Color("#a8845a"), "gold": Color("#d8ff70"), "grip": Color("#4a3420"), "band": Color("#4a3420"),
		"eye": Color("#d8ff70")})
	oakheart.weapon_type = "fist"
	oakheart.golem = true
	oakheart.treant = true
	oakheart.long_hair = false
	oakheart.cape = false
	oakheart.size = 1.35
	oakheart.bulk = 1.6
	oakheart.reach = 28.0
	oakheart.front_pad = 4.0
	oakheart.skills = {"sol": 15, "regen": 5}
	oakheart.def = 7
	oakheart.eva = -8
	var hyrrax := _make("HYRRAX", "THREE HEADS", 36, 15, 84, 8, x, fc, Color(0.5, 1.0, 0.7), {
		"hair": Color("#2e6a52"), "skin": Color("#2e6a52"), "tunic": Color("#2e6a52"), "tunic2": Color("#1a4232"),
		"coat": Color("#2e6a52"), "pants": Color("#1a4232"), "boots": Color("#10281e"), "belt": Color("#1a4232"),
		"blade": Color("#f4ecdc"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#1a4232"),
		"band": Color("#2e6a52"), "eye": Color("#ff7030"),
		"horse": Color("#2e6a52"), "horse2": Color("#163a2a"), "belly": Color("#c8d890"), "mane": Color("#d8c890")})
	hyrrax.weapon_type = "fang"
	hyrrax.wolf = true
	hyrrax.hydra = true
	hyrrax.size = 1.25
	hyrrax.reach = 44.0
	hyrrax.front_pad = 12.0
	hyrrax.skills = {"leech": 0, "rally": 0, "regen": 5, "sap": 35, "echo": 0}
	hyrrax.def = 4
	hyrrax.eva = 0
	var barnaby := _make("BARNABY", "BARE HANDS", 62, 17, 84, 5, x, fc, Color(0.65, 0.9, 0.5), {
		"hair": Color("#3a3a2e"), "skin": Color("#8aa086"), "arm": Color("#8aa086"), "arm2": Color("#6e8468"),
		"tunic": Color("#8a806a"), "tunic2": Color("#6a624e"), "coat": Color("#6a624e"), "pants": Color("#4a4a58"),
		"boots": Color("#3a3028"), "belt": Color("#3a3028"), "wrap": Color("#8aa086"), "blade": Color("#8aa086"),
		"blade_hi": Color("#c8d0c0"), "gold": Color("#8a806a"), "grip": Color("#3a3028"), "band": Color("#6a624e"),
		"eye": Color("#eeeed8")})
	barnaby.weapon_type = "fist"
	barnaby.zombie = true
	barnaby.long_hair = false
	barnaby.cape = false
	barnaby.reach = 24.0
	barnaby.bulk = 0.9
	barnaby.skills = {"leech": 0}
	barnaby.def = 0
	barnaby.eva = -5
	var vespix := _make("VESPIX", "FANGS", 42, 18, 80, 12, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#1e3a24"), "skin": Color("#4a7a3a"), "tunic": Color("#4a7a3a"), "tunic2": Color("#2e5228"),
		"coat": Color("#4a7a3a"), "pants": Color("#2e5228"), "boots": Color("#1e3a24"), "belt": Color("#2e5228"),
		"blade": Color("#f0e8d8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c050"), "grip": Color("#2e5228"),
		"band": Color("#4a7a3a"), "eye": Color("#ffd040"),
		"horse": Color("#4e8040"), "horse2": Color("#2e5228"), "belly": Color("#d8d890"),
		"mane": Color("#1e3018"), "wing": Color("#8aa848"), "horn": Color("#e8dcc0")})
	vespix.weapon_type = "fang"
	vespix.dragon = true
	vespix.wyvern = true
	vespix.size = 0.9
	vespix.reach = 52.0
	vespix.front_pad = 18.0
	vespix.skills = {"luna": 15, "pursuit": 0}
	vespix.def = 3
	vespix.eva = 4
	var gribgrot := _make("GRIB'N GROT", "POKEY STICK", 32, 14, 84, 14, x, fc, Color(0.75, 1.0, 0.4), {
		"hair": Color("#2a2a1a"), "skin": Color("#7aa040"), "arm": Color("#7aa040"), "arm2": Color("#5a7a2e"),
		"tunic": Color("#6a5236"), "tunic2": Color("#4a3a26"), "coat": Color("#5a4630"), "pants": Color("#4a3e2e"),
		"boots": Color("#5a7a2e"), "belt": Color("#5a4630"), "blade": Color("#9a8676"), "blade_hi": Color("#c8b8a4"),
		"gold": Color("#8a6a3a"), "grip": Color("#5a3a1e"), "band": Color("#6a5236"), "eye": Color("#f0e040"),
		"ear": Color("#c07060"), "rope": Color("#b09a6a"), "helm": Color("#7a6a50"),
		"horse": Color("#7aa040"), "horse2": Color("#5a7a2e"), "mane": Color("#2a2a1a")})
	gribgrot.weapon_type = "spear"
	gribgrot.goblin = true
	gribgrot.mounted = true
	gribgrot.gobtower = true
	gribgrot.size = 0.85
	gribgrot.long_hair = false
	gribgrot.cape = false
	gribgrot.bulk = 0.8
	gribgrot.reach = 40.0
	gribgrot.front_pad = 6.0
	gribgrot.skills = {"echo": 0, "sidestep": 10, "again": 15, "pursuit": 0}
	gribgrot.def = 3
	gribgrot.eva = 10
	var nila := _make("NILA", "URUMI", 31, 17, 90, 16, x, fc, Color(1.0, 0.55, 0.4), {
		"hair": Color("#120e0c"), "skin": Color("#a06a44"), "arm": Color("#a06a44"), "arm2": Color("#86563a"),
		"tunic": Color("#a06a44"), "tunic2": Color("#86563a"), "coat": Color("#a06a44"), "pants": Color("#a06a44"),
		"boots": Color("#86563a"), "belt": Color("#c8a040"), "kacha": Color("#b0202a"), "thread": Color("#f4f0e6"),
		"shield": Color("#6a3a1e"), "whip": Color("#c8ccd8"), "blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e0b040"), "grip": Color("#4a2a16"), "band": Color("#b0202a"), "eye": Color("#100808")})
	nila.weapon_type = "whip"
	nila.urumi = true
	nila.long_hair = false
	nila.cape = false
	nila.bulk = 0.5
	nila.reach = 54.0
	nila.skills = {"astra": 10, "sidestep": 15}
	nila.def = 2
	nila.eva = 12
	var amenkhet := _make("AMENKHET", "LINEN HANDS", 56, 16, 80, 5, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#d8ccaa"), "skin": Color("#d8ccaa"), "arm": Color("#d8ccaa"), "arm2": Color("#b8ac8a"),
		"tunic": Color("#d8ccaa"), "tunic2": Color("#a89a74"), "coat": Color("#c8bc98"), "pants": Color("#d8ccaa"),
		"boots": Color("#b8ac8a"), "belt": Color("#6a4a24"), "wrap": Color("#d8ccaa"), "scarab": Color("#2a7aa0"),
		"blade": Color("#d8ccaa"), "blade_hi": Color("#f0e8d0"), "gold": Color("#e0b040"), "grip": Color("#6a4a24"),
		"band": Color("#a89a74"), "eye": Color("#60f0ff")})
	amenkhet.weapon_type = "fist"
	amenkhet.mummy = true
	amenkhet.long_hair = false
	amenkhet.cape = false
	amenkhet.reach = 24.0
	amenkhet.bulk = 0.8
	amenkhet.skills = {"reflect": 12}
	amenkhet.def = 1
	amenkhet.eva = 0
	var haruaki := _make("HARUAKI", "OFUDA", 30, 16, 80, 8, x, fc, Color(0.7, 0.85, 1.0), {
		"hair": Color("#1a1a22"), "skin": Color("#f0d0b0"), "arm": Color("#eeeae0"), "arm2": Color("#c8c4ba"),
		"tunic": Color("#eeeae0"), "tunic2": Color("#c8c4ba"), "coat": Color("#5a3a7a"), "pants": Color("#5a3a7a"),
		"boots": Color("#2a2030"), "belt": Color("#2a2030"), "blade": Color("#f4f0e0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d8b050"), "grip": Color("#3a2a1a"), "band": Color("#7a2a3a"), "helm": Color("#141418"),
		"eye": Color("#2a1a10"), "paper": Color("#f6f0d8"), "ink": Color("#c8202a"), "glow": Color("#a0d8ff")})
	haruaki.weapon_type = "tome"
	haruaki.onmyoji = true
	haruaki.robe = true
	haruaki.long_hair = false
	haruaki.cape = false
	haruaki.bulk = 0.8
	haruaki.spells = ["wind", "starlight"]
	haruaki.skills = {"ward": 0, "terra": 12, "cancel":14, "seal": 25}
	haruaki.def = 3
	haruaki.eva = 8
	var yipzik := _make("YIPZIK", "CRYSTAL STAFF", 28, 16, 90, 10, x, fc, Color(1.0, 0.7, 0.3), {
		"hair": Color("#5a7a2a"), "skin": Color("#6e8c34"), "arm": Color("#6e8c34"), "arm2": Color("#566e28"),
		"tunic": Color("#6e8c34"), "tunic2": Color("#566e28"), "coat": Color("#7a5a3a"), "pants": Color("#6e8c34"),
		"boots": Color("#3a2a1a"), "belt": Color("#4a3220"), "blade": Color("#b8b0a0"), "blade_hi": Color("#e8e4d8"),
		"gold": Color("#b88a3a"), "grip": Color("#5a3e22"), "band": Color("#a02a2a"), "eye": Color("#f0a020"),
		"crest": Color("#2e4a18"), "belly": Color("#d8d08a"), "horn": Color("#e8dcc0"), "wax": Color("#f4ecd0"),
		"hide": Color("#8a6a48"), "bone": Color("#ece4cc"), "pouch": Color("#6a4a2a"), "rope": Color("#8a6a40"),
		"feather": Color("#3a8ad0"), "feather2": Color("#e0c040"), "paint": Color("#f4f0e0"), "crystal": Color("#ff8a3a"),
		"glow": Color("#ffb050")})
	yipzik.weapon_type = "tome"
	yipzik.kobold = true
	yipzik.koboldshaman = true
	yipzik.robe = true
	yipzik.size = 0.75
	yipzik.long_hair = false
	yipzik.cape = false
	yipzik.bulk = 0.4
	yipzik.spells = ["fire", "thunder"]
	yipzik.skills = {"grudge": 12, "sidestep": 12}
	yipzik.def = 2
	yipzik.eva = 16
	var nobody := _make("NOBODY", "CLAWS", 36, 17, 86, 12, x, fc, Color(0.75, 0.75, 0.85), {
		"hair": Color("#1a1a20"), "skin": Color("#c8c8cc"), "arm": Color("#22222a"), "arm2": Color("#18181e"),
		"tunic": Color("#26262e"), "tunic2": Color("#1a1a20"), "coat": Color("#121216"), "pants": Color("#2e2e3a"),
		"boots": Color("#1c1c24"), "belt": Color("#0c0c10"), "blade": Color("#d8d8e0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#6a6a74"), "grip": Color("#16161c"), "band": Color("#121216"), "eye": Color("#c8c8cc"),
		"wrap": Color("#c8c8cc"), "claw": Color("#e8e4dc")})
	nobody.weapon_type = "fist"
	nobody.faceless = true
	nobody.size = 1.15
	nobody.long_hair = false
	nobody.cape = false
	nobody.reach = 30.0
	nobody.bulk = -0.4
	nobody.skills = {"luna": 15, "sidestep": 12}
	nobody.def = 3
	nobody.eva = 10
	var gunderic := _make("GUNDERIC", "PLUNDER SLING", 30, 17, 86, 10, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#e8c878"), "skin": Color("#e4b48c"), "arm": Color("#e4b48c"), "arm2": Color("#c8966e"),
		"tunic": Color("#3a5a7a"), "tunic2": Color("#2a4058"), "coat": Color("#3a5a7a"), "pants": Color("#8a3a2a"),
		"boots": Color("#5a3e26"), "belt": Color("#4a2e1a"), "fur": Color("#8a8a86"), "sack": Color("#9e7a4c"),
		"blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"), "gold": Color("#e8b840"), "grip": Color("#5a3a20"),
		"band": Color("#8a3a2a"), "cord": Color("#a08860"), "stone": Color("#9a948a"), "fleece": Color("#8a8a86"),
		"eye": Color("#2a4a8a")})
	gunderic.weapon_type = "bow"
	gunderic.slinger = true
	gunderic.vandal = true
	gunderic.long_hair = false
	gunderic.cape = false
	gunderic.bulk = 0.9
	gunderic.skills = {"disarm": 15, "pursuit": 0, "terra": 15}
	gunderic.def = 3
	gunderic.eva = 12
	var ezra := _make("EZRA", "TELEKINESIS", 26, 13, 84, 20, x, fc, Color(0.45, 0.9, 1.0), {
		"hair": Color("#2a2a30"), "skin": Color("#e0b898"), "arm": Color("#2a3040"), "arm2": Color("#1e2430"),
		"tunic": Color("#2a3040"), "tunic2": Color("#1e2430"), "coat": Color("#2a3040"), "pants": Color("#1e2430"),
		"boots": Color("#14161c"), "belt": Color("#14161c"), "trim": Color("#70e0ff"), "sash": Color("#6a2a8a"),
		"glow": Color("#70e8ff"), "stone": Color("#8a8478"), "blade": Color("#70e8ff"), "blade_hi": Color("#ffffff"),
		"gold": Color("#70e0ff"), "grip": Color("#2a3040"), "band": Color("#6a2a8a"), "eye": Color("#a8f4ff")})
	ezra.weapon_type = "tome"
	ezra.telekinetic = true
	ezra.hover = 5.0
	ezra.robe = true
	ezra.long_hair = false
	ezra.cape = false
	ezra.bulk = 0.3
	ezra.spells = ["fling"]
	ezra.skills = {"cancel": 15, "topple": 25, "sidestep": 15, "assay": 0}
	ezra.def = 3
	ezra.eva = 8
	var lockjaw := _make("LOCKJAW", "FANGS", 26, 16, 80, 10, x, fc, Color(1.0, 0.8, 0.35), {
		"hair": Color("#4e2e16"), "skin": Color("#7a4a26"), "tunic": Color("#7a4a26"), "tunic2": Color("#4e2e16"),
		"coat": Color("#7a4a26"), "pants": Color("#4e2e16"), "boots": Color("#3a2418"), "belt": Color("#3a3a44"),
		"blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#4e2e16"),
		"band": Color("#3a3a44"), "eye": Color("#ffd040"), "wood": Color("#7a4a26"), "wood2": Color("#4e2e16"),
		"iron": Color("#3a3a44"), "mouth": Color("#3a0812"), "tongue": Color("#c83a6a"), "fang": Color("#f4ecd8"),
		"leg": Color("#3a2418"), "horse": Color("#7a4a26"), "horse2": Color("#4e2e16"), "belly": Color("#c83a6a"),
		"mane": Color("#3a3a44")})
	lockjaw.weapon_type = "fang"
	lockjaw.wolf = true
	lockjaw.mimic = true
	lockjaw.reach = 40.0
	lockjaw.front_pad = 10.0
	lockjaw.skills = {"reflect": 10, "vantage": 0}
	lockjaw.def = 9
	lockjaw.eva = -4
	var pudlet := _make("PUDLET", "TINY BODY", 10, 11, 82, 10, x, fc, Color(0.5, 0.8, 1.0), {
		"hair": Color("#2a78c8"), "skin": Color("#5ab4f0"), "tunic": Color("#5ab4f0"), "tunic2": Color("#2a78c8"),
		"coat": Color("#5ab4f0"), "pants": Color("#2a78c8"), "boots": Color("#2a78c8"), "belt": Color("#2a78c8"),
		"blade": Color("#a8dcff"), "blade_hi": Color("#ffffff"), "gold": Color("#a8dcff"), "grip": Color("#2a78c8"),
		"band": Color("#5ab4f0"), "eye": Color("#0c1a2a"), "goo": Color("#5ab4f0"), "goo2": Color("#2a78c8"),
		"bone": Color("#e8e0c8"), "mouth": Color("#123a5e"), "blush": Color("#ff8ab0"),
		"horse": Color("#5ab4f0"), "horse2": Color("#2a78c8"), "belly": Color("#a8dcff"), "mane": Color("#2a78c8")})
	pudlet.weapon_type = "fang"
	pudlet.wolf = true
	pudlet.slime = true
	pudlet.slimey = true
	pudlet.size = 0.6
	pudlet.reach = 28.0
	pudlet.front_pad = 4.0
	pudlet.skills = {"endure": 0, "absorb": 25, "rally": 0, "leech": 0, "regen": 15}
	pudlet.def = 0
	pudlet.eva = 35
	var rennick := _make("RENNICK", "YEW LONGBOW", 29, 15, 90, 12, x, fc, Color(0.55, 1.0, 0.5), {
		"hair": Color("#5a3a1e"), "skin": Color("#e0b08a"), "arm": Color("#3e5a2a"), "arm2": Color("#2e4420"),
		"tunic": Color("#3e5a2a"), "tunic2": Color("#2e4420"), "coat": Color("#4a6a30"), "pants": Color("#5a4a34"),
		"boots": Color("#4a3220"), "belt": Color("#6a4a2a"), "hood": Color("#2e5a26"), "mask": Color("#2a2620"),
		"feather": Color("#d0302a"), "quiver": Color("#7a5230"), "fletch": Color("#f0ece0"), "blade": Color("#c8ccd0"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8a040"), "grip": Color("#8a5a2e"), "band": Color("#2e5a26"),
		"eye": Color("#1a2a10")})
	rennick.weapon_type = "bow"
	rennick.outlaw = true
	rennick.long_hair = false
	rennick.cape = false
	rennick.bulk = 0.5
	rennick.skills = {"deadeye": 20, "vantage": 0, "terra": 10, "headshot": 10}
	rennick.def = 3
	rennick.eva = 14
	var nashwick := _make("NASHWICK", "STILETTO", 26, 14, 90, 18, x, fc, Color(0.7, 0.7, 0.9), {
		"hair": Color("#1a1618"), "skin": Color("#dcb494"), "arm": Color("#2a2a34"), "arm2": Color("#1e1e26"),
		"tunic": Color("#2a2a34"), "tunic2": Color("#1e1e26"), "coat": Color("#2a2a34"), "pants": Color("#24242c"),
		"boots": Color("#121216"), "belt": Color("#121216"), "cloak": Color("#3a3446"), "hat": Color("#1c1a22"),
		"sash": Color("#6a1a2a"), "paper": Color("#ece4cc"), "wax": Color("#c01a20"), "blade": Color("#d8dce4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#a89a70"), "grip": Color("#1c1a22"), "band": Color("#6a1a2a"),
		"eye": Color("#e0e8ff")})
	nashwick.weapon_type = "dagger"
	nashwick.spy = true
	nashwick.long_hair = false
	nashwick.cape = false
	nashwick.reach = 24.0
	nashwick.bulk = 0.4
	nashwick.skills = {"sidestep": 15, "assay":0, "hex": 15, "vantage": 0, "equality": 40}
	nashwick.def = 2
	nashwick.eva = 16
	var skab := _make("SKAB", "GOBBO SLING", 22, 12, 84, 14, x, fc, Color(0.75, 1.0, 0.4), {
		"hair": Color("#2a2a1a"), "skin": Color("#7aa040"), "arm": Color("#7aa040"), "arm2": Color("#5a7a2e"),
		"tunic": Color("#6a5236"), "tunic2": Color("#4a3a26"), "coat": Color("#5a4630"), "pants": Color("#4a3e2e"),
		"boots": Color("#5a7a2e"), "belt": Color("#5a4630"), "blade": Color("#9a8676"), "blade_hi": Color("#c8b8a4"),
		"gold": Color("#8a6a3a"), "grip": Color("#5a3a1e"), "band": Color("#6a5236"), "eye": Color("#f0e040"),
		"ear": Color("#c07060"), "rope": Color("#b09a6a"), "fleece": Color("#c8c0a8"), "cord": Color("#a08860"),
		"stone": Color("#9a948a")})
	skab.weapon_type = "bow"
	skab.goblin = true
	skab.slinger = true
	skab.gobslinger = true
	skab.size = 0.78
	skab.long_hair = false
	skab.cape = false
	skab.bulk = 0.8
	skab.skills = {"topple": 30, "sidestep": 15, "endure": 0, "headshot": 13}
	skab.def = 3
	skab.eva = 20
	var duncan := _make("DUNCAN", "CLAYMORE", 36, 18, 80, 10, x, fc, Color(0.5, 0.7, 1.0), {
		"hair": Color("#c0501e"), "skin": Color("#ecc0a0"), "arm": Color("#efe8d8"), "arm2": Color("#d4ccba"),
		"tunic": Color("#efe8d8"), "tunic2": Color("#d4ccba"), "coat": Color("#efe8d8"), "pants": Color("#ecc0a0"),
		"boots": Color("#4a3220"), "belt": Color("#3a2a1a"), "tartan": Color("#2a5a3a"), "tartan2": Color("#a82a2a"),
		"bonnet": Color("#2a3a7a"), "feather": Color("#2a2a2a"), "fur": Color("#e8e0d0"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#a8acb4"), "grip": Color("#4a2e1a"), "band": Color("#2a3a7a"),
		"eye": Color("#1a3a6a")})
	duncan.weapon_type = "sword"
	duncan.highlander = true
	duncan.long_hair = false
	duncan.cape = false
	duncan.reach = 40.0
	duncan.bulk = 0.9
	duncan.skills = {"wrath": 0, "sever": 10, "luck": 5}
	duncan.def = 4
	duncan.eva = 4
	var grimkel := _make("GRIMKEL", "TWIN AXES", 38, 17, 78, 8, x, fc, Color(1.0, 0.4, 0.35), {
		"hair": Color("#a86a2a"), "skin": Color("#e0ac84"), "arm": Color("#e0ac84"), "arm2": Color("#c0906a"),
		"tunic": Color("#e0ac84"), "tunic2": Color("#c0906a"), "coat": Color("#6a4a2e"), "pants": Color("#4a3a2e"),
		"boots": Color("#3a2a1e"), "belt": Color("#3a2a1e"), "pelt": Color("#6a4a2e"), "paint": Color("#2a5ab0"),
		"blade": Color("#b8bcc4"), "blade_hi": Color("#ffffff"), "gold": Color("#b08a40"), "grip": Color("#5a3a20"),
		"band": Color("#6a4a2e"), "eye": Color("#1a2a4a")})
	grimkel.weapon_type = "axe"
	grimkel.berserker = true
	grimkel.long_hair = false
	grimkel.cape = false
	grimkel.bulk = 1.3
	grimkel.skills = {"desperado": 0, "wrath": 0}
	grimkel.def = 2
	grimkel.eva = 2
	var zelka := _make("ZELKA", "AETHER CANNON", 30, 16, 84, 8, x, fc, Color(0.5, 1.0, 0.85), {
		"hair": Color("#b0582a"), "skin": Color("#e8bc98"), "arm": Color("#3a4658"), "arm2": Color("#2c3646"),
		"tunic": Color("#3a4658"), "tunic2": Color("#2c3646"), "coat": Color("#3a4658"), "pants": Color("#4a3e34"),
		"boots": Color("#2e241c"), "belt": Color("#5a3a22"), "apron": Color("#7a5232"), "cap": Color("#3a2a1e"),
		"brass": Color("#c8962e"), "iron": Color("#4a4e56"), "crystal": Color("#7af0d0"), "glow": Color("#80ffd8"),
		"lens": Color("#6ad0e0"), "hose": Color("#2a2a2e"), "glove": Color("#6a4a30"), "blade": Color("#80ffd8"),
		"blade_hi": Color("#ffffff"), "gold": Color("#c8962e"), "grip": Color("#3a2a1e"), "band": Color("#c8962e"),
		"eye": Color("#2a4a5a")})
	zelka.weapon_type = "tome"
	zelka.magitek = true
	zelka.long_hair = false
	zelka.cape = false
	zelka.bulk = 0.6
	zelka.spells = ["arcbolt"]
	zelka.skills = {"ignis": 15, "cancel": 12, "surge": 30}
	zelka.def = 4
	zelka.eva = 4
	var mk9 := _make("MK-IX", "PISTON FISTS", 42, 17, 70, 4, x, fc, Color(0.5, 1.0, 0.85), {
		"hair": Color("#3a3e46"), "skin": Color("#6a7078"), "arm": Color("#6a7078"), "arm2": Color("#50565e"),
		"tunic": Color("#6a7078"), "tunic2": Color("#50565e"), "coat": Color("#50565e"), "pants": Color("#5a6068"),
		"boots": Color("#3a3e46"), "belt": Color("#3a3e46"), "wrap": Color("#6a7078"), "stone2": Color("#3a3e46"),
		"glow": Color("#80ffd8"), "crystal": Color("#7af0d0"), "moss": Color("#c8962e"), "brass": Color("#c8962e"),
		"blade": Color("#6a7078"), "blade_hi": Color("#c8ccd4"), "gold": Color("#c8962e"), "grip": Color("#3a3e46"),
		"band": Color("#c8962e"), "eye": Color("#80ffd8")})
	mk9.weapon_type = "fist"
	mk9.golem = true
	mk9.mgolem = true
	mk9.long_hair = false
	mk9.cape = false
	mk9.size = 1.3
	mk9.bulk = 1.7
	mk9.reach = 28.0
	mk9.front_pad = 4.0
	mk9.skills = {"lock-in": 0, "cancel": 15, "detonate": 10}
	mk9.def = 8
	mk9.eva = -8
	var ulagai := _make("ULAGAI", "RECURVE BOW", 32, 16, 84, 12, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#1a1410"), "skin": Color("#d0a070"), "tunic": Color("#2a4a8a"), "tunic2": Color("#1e3668"),
		"coat": Color("#2a4a8a"), "pants": Color("#3a2a1e"), "boots": Color("#4a2a18"), "belt": Color("#c8a040"),
		"sash": Color("#c86a20"), "trim": Color("#e0b840"), "hat": Color("#9a2228"), "tassel": Color("#e04030"),
		"fur": Color("#6a4a2e"), "quiver": Color("#7a4a26"), "fletch": Color("#f0ece0"), "blade": Color("#d8dde4"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b840"), "grip": Color("#6a3a1e"), "band": Color("#c8a040"),
		"eye": Color("#100808"), "horse": Color("#a07a4a"), "horse2": Color("#7a5a34"), "mane": Color("#2a1e14"),
		"saddle": Color("#7a2a20")})
	ulagai.weapon_type = "bow"
	ulagai.mounted = true
	ulagai.khan = true
	ulagai.long_hair = false
	ulagai.cape = false
	ulagai.bulk = 0.8
	ulagai.front_pad = 12.0
	ulagai.skills = {"pursuit": 0, "shock": 0}
	ulagai.def = 4
	ulagai.eva = 6
	var varro := _make("VARRO", "GLADIUS", 34, 16, 86, 10, x, fc, Color(1.0, 0.45, 0.4), {
		"hair": Color("#2a1e16"), "skin": Color("#d8a880"), "arm": Color("#a8201e"), "arm2": Color("#801818"),
		"tunic": Color("#a8201e"), "tunic2": Color("#801818"), "coat": Color("#9a1a1a"), "pants": Color("#d8a880"),
		"boots": Color("#6a4428"), "belt": Color("#5a3a22"), "mail": Color("#8a9098"), "helm": Color("#c0c4cc"),
		"crest": Color("#c82820"), "shield": Color("#a82020"), "boss": Color("#c8a050"), "blade": Color("#d0d6de"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#5a3a22"), "band": Color("#c82820"),
		"eye": Color("#100808")})
	varro.weapon_type = "sword"
	varro.centurion = true
	varro.long_hair = false
	varro.reach = 30.0
	varro.bulk = 0.9
	varro.skills = {"aegis": 12, "veteran": 0, "poise": 0}
	varro.def = 6
	varro.eva = 4
	var heisuke := _make("HEISUKE", "JITTE", 28, 13, 92, 10, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#1a1418"), "skin": Color("#e8c098"), "arm": Color("#5a6a7a"), "arm2": Color("#44525e"),
		"tunic": Color("#5a6a7a"), "tunic2": Color("#44525e"), "coat": Color("#1c1c24"), "pants": Color("#3a3a48"),
		"boots": Color("#d8d0c0"), "belt": Color("#3a2a5a"), "haori": Color("#1c1c24"), "tasuki": Color("#f0ece4"),
		"rope": Color("#c8b080"), "tassel": Color("#8a2a8a"), "blade": Color("#8a9098"), "blade_hi": Color("#d0d4d8"),
		"gold": Color("#8a9098"), "grip": Color("#3a2a5a"), "band": Color("#f0ece4"), "eye": Color("#100808")})
	heisuke.weapon_type = "sword"
	heisuke.jitte = true
	heisuke.long_hair = false
	heisuke.cape = false
	heisuke.reach = 28.0
	heisuke.bulk = 0.4
	heisuke.skills = {"disarm": 20, "parry": 35, "grit": 0}
	heisuke.def = 2
	heisuke.eva = 14
	var saelir := _make("SAELIR", "ENERGY BLADE", 31, 14, 90, 14, x, fc, Color(0.45, 0.85, 1.0), {
		"hair": Color("#ece6d0"), "skin": Color("#f0d4bc"), "arm": Color("#e8ecf0"), "arm2": Color("#c4ccd6"),
		"tunic": Color("#2a3a5a"), "tunic2": Color("#1e2a44"), "coat": Color("#e8ecf0"), "pants": Color("#2a3a5a"),
		"boots": Color("#e8ecf0"), "belt": Color("#1e2a44"), "trim": Color("#4ab8f0"), "glow": Color("#70d8ff"),
		"blade": Color("#70d8ff"), "blade_hi": Color("#ffffff"), "gold": Color("#d8b050"), "grip": Color("#e8ecf0"),
		"band": Color("#4ab8f0"), "eye": Color("#2a6a9a")})
	saelir.weapon_type = "magic"
	saelir.elfmage = true
	saelir.long_hair = false
	saelir.cape = false
	saelir.bulk = 0.4
	saelir.skills = {"ignis": 15, "bravado": 0, "disarm": 15}
	saelir.def = 4
	saelir.eva = 12
	var jogen := _make("JOGEN", "SHAKUJO", 34, 15, 86, 10, x, fc, Color(1.0, 0.95, 0.7), {
		"hair": Color("#3a3430"), "skin": Color("#d8a880"), "tunic": Color("#d8d0b8"), "tunic2": Color("#b8ae94"),
		"coat": Color("#d8d0b8"), "pants": Color("#d8d0b8"), "boots": Color("#8a7050"), "belt": Color("#6a3a8a"),
		"stole": Color("#6a3a8a"), "pom": Color("#f0ece4"), "tokin": Color("#1a1a1e"), "cord": Color("#e8e0d0"),
		"shell": Color("#ece0c8"), "shell2": Color("#e8a070"), "rope": Color("#c8302a"), "blade": Color("#7a7a80"),
		"blade_hi": Color("#c8c8cc"), "gold": Color("#c8a050"), "grip": Color("#6a4a2a"), "band": Color("#6a3a8a"),
		"eye": Color("#100808")})
	jogen.weapon_type = "staff"
	jogen.yamabushi = true
	jogen.long_hair = false
	jogen.cape = false
	jogen.bulk = 0.7
	jogen.skills = {"miracle": 20, "regen": 8, "favor": 0, "karma": 8}
	jogen.def = 5
	jogen.eva = 8
	var yaotl := _make("YAOTL", "TEPOZTOPILLI", 33, 16, 84, 14, x, fc, Color(1.0, 0.8, 0.3), {
		"hair": Color("#1a1210"), "skin": Color("#b87a50"), "arm": Color("#d8a840"), "arm2": Color("#b88a30"),
		"tunic": Color("#d8a840"), "tunic2": Color("#b88a30"), "coat": Color("#d8a840"), "pants": Color("#d8a840"),
		"boots": Color("#8a5a30"), "belt": Color("#c83a2a"), "pelt": Color("#d8a840"), "spot": Color("#3a2414"),
		"feather": Color("#2a8a5a"), "feather2": Color("#e8c040"), "shield": Color("#c83a2a"), "rim": Color("#e8c040"),
		"blade": Color("#1e1a26"), "blade_hi": Color("#9a8ab8"), "grip": Color("#8a5a30"), "gold": Color("#e8c040"),
		"band": Color("#c83a2a"), "eye": Color("#100808")})
	yaotl.weapon_type = "spear"
	yaotl.jaguar = true
	yaotl.long_hair = false
	yaotl.cape = false
	yaotl.bulk = 0.8
	yaotl.skills = {"vantage": 0, "sever": 10, "sol": 10}
	yaotl.def = 4
	yaotl.eva = 12
	var ironhawk := _make("IRON HAWK", "WAR CLUB", 34, 16, 82, 10, x, fc, Color(1.0, 0.5, 0.35), {
		"hair": Color("#14100e"), "skin": Color("#b8805a"), "arm": Color("#b8805a"), "arm2": Color("#9a6644"),
		"tunic": Color("#b8805a"), "tunic2": Color("#9a6644"), "coat": Color("#b8805a"), "pants": Color("#a8845a"),
		"boots": Color("#8a6a44"), "belt": Color("#5a3a22"), "rope": Color("#b0282a"), "feather": Color("#f2ece0"),
		"bone": Color("#efe8d8"), "cloth": Color("#2a4a8a"), "fur": Color("#6a4a2e"), "paint": Color("#c02a22"),
		"roach": Color("#c8302a"), "blade": Color("#c8ccd4"), "blade_hi": Color("#ffffff"), "gold": Color("#d0a040"),
		"grip": Color("#6a4224"), "band": Color("#b0282a"), "eye": Color("#100808")})
	ironhawk.weapon_type = "axe"
	ironhawk.dogsoldier = true
	ironhawk.long_hair = false
	ironhawk.cape = false
	ironhawk.bulk = 0.8
	ironhawk.skills = {"resolve": 0, "endure": 0, "karma": 15}
	ironhawk.def = 3
	ironhawk.eva = 8
	var xyris := _make("XYRIS", "THORN WHIP", 29, 14, 88, 12, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#2c5e26"), "skin": Color("#e2d4a4"), "arm": Color("#e2d4a4"), "arm2": Color("#c4b484"),
		"tunic": Color("#84bc52"), "tunic2": Color("#66a03e"), "coat": Color("#84bc52"), "pants": Color("#84bc52"),
		"boots": Color("#c4b484"), "belt": Color("#6a4a2a"), "bark": Color("#7a5430"), "leaf": Color("#3e8a2e"),
		"leaf2": Color("#a8d870"), "flower": Color("#f07898"), "flower2": Color("#ffd0dc"), "whip": Color("#3a6a26"),
		"thorn": Color("#e8dcb0"), "blade": Color("#3a6a26"), "blade_hi": Color("#88cc5a"), "gold": Color("#f07898"),
		"grip": Color("#6a4a2a"), "band": Color("#f07898"), "eye": Color("#2a6a1a")})
	xyris.weapon_type = "whip"
	xyris.dryad = true
	xyris.robe = true
	xyris.long_hair = false
	xyris.cape = false
	xyris.bulk = 0.6
	xyris.reach = 50.0
	xyris.skills = {"regen": 5, "leech": 12, "terra":20, "echo": 0, "thorn": 0}
	xyris.def = 4
	xyris.eva = 10
	var bohdan := _make("BOHDAN", "SHASHKA", 33, 16, 86, 12, x, fc, Color(1.0, 0.55, 0.45), {
		"hair": Color("#3a2618"), "skin": Color("#e0b08a"), "arm": Color("#2c3448"), "arm2": Color("#202638"),
		"tunic": Color("#2c3448"), "tunic2": Color("#202638"), "coat": Color("#2c3448"), "pants": Color("#1c1c24"),
		"beshmet": Color("#b02828"),
		"boots": Color("#141012"), "belt": Color("#3a2a1e"), "hat": Color("#1c1618"), "hat2": Color("#3a3034"),
		"top": Color("#b02828"), "silver": Color("#d8dce4"), "blade": Color("#d4d8e0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d8dce4"), "grip": Color("#3a2416"), "band": Color("#b02828"), "eye": Color("#100808")})
	bohdan.weapon_type = "sword"
	bohdan.cossack = true
	bohdan.long_hair = false
	bohdan.cape = false
	bohdan.bulk = 0.8
	bohdan.reach = 30.0
	bohdan.skills = {"astra": 10, "pursuit": 0}
	bohdan.def = 4
	bohdan.eva = 9
	var isariel := _make("ISARIEL", "STAR GRIMOIRE", 28, 17, 88, 8, x, fc, Color(1.0, 0.9, 0.5), {
		"hair": Color("#ecd27a"), "skin": Color("#f2d8c0"), "arm": Color("#f0ece0"), "arm2": Color("#d0cabc"),
		"tunic": Color("#1e5a48"), "tunic2": Color("#164436"), "coat": Color("#f0ece0"), "pants": Color("#1e5a48"),
		"boots": Color("#d0cabc"), "belt": Color("#e0b850"), "trim": Color("#e0b850"), "glow": Color("#ffe48a"),
		"gem": Color("#7ae0b0"), "cover": Color("#1e5a48"), "page": Color("#f6f0dc"), "blade": Color("#f6f0dc"),
		"blade_hi": Color("#ffffff"), "gold": Color("#e0b850"), "grip": Color("#1e5a48"), "band": Color("#e0b850"),
		"eye": Color("#2a7a5a")})
	isariel.weapon_type = "tome"
	isariel.magister = true
	isariel.robe = true
	isariel.long_hair = false
	isariel.cape = false
	isariel.bulk = 0.5
	isariel.spells = ["starmote"]
	isariel.skills = {"eclipse": 12, "meteor": 12, "astra": 12, "perfection": 0}
	isariel.def = 3
	isariel.eva = 6
	var silkmaw := _make("SILKMAW", "VENOM FANGS", 33, 16, 84, 14, x, fc, Color(1.0, 0.5, 0.35), {
		"hair": Color("#2c2430"), "skin": Color("#3a3040"), "tunic": Color("#3a3040"), "tunic2": Color("#221c28"),
		"coat": Color("#3a3040"), "pants": Color("#221c28"), "boots": Color("#221c28"), "belt": Color("#221c28"),
		"body": Color("#44384c"), "body2": Color("#2a2230"), "leg": Color("#50424e"), "leg2": Color("#30272f"),
		"mark": Color("#e8782a"), "fang": Color("#f0e6cc"), "blade": Color("#f0e6cc"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8782a"), "grip": Color("#221c28"), "band": Color("#e8782a"), "eye": Color("#ff3a2a")})
	silkmaw.weapon_type = "fang"
	silkmaw.wolf = true
	silkmaw.spider = true
	silkmaw.size = 1.1
	silkmaw.reach = 45.0
	silkmaw.front_pad = 14.0
	silkmaw.skills = {"cancel": 15, "sap": 65, "leech": 0}
	silkmaw.def = 3
	silkmaw.eva = 8
	var hornsby := _make("HORNSBY", "HORNS", 42, 16, 76, 8, x, fc, Color(1.0, 0.8, 0.55), {
		"hair": Color("#3a2416"), "skin": Color("#a0683a"), "tunic": Color("#a0683a"), "tunic2": Color("#74482a"),
		"coat": Color("#a0683a"), "pants": Color("#74482a"), "boots": Color("#2a1e18"), "belt": Color("#74482a"),
		"horse": Color("#a0683a"), "horse2": Color("#74482a"), "belly": Color("#d0a878"), "mane": Color("#3a2416"),
		"muzzle": Color("#e0c4a0"), "horn": Color("#efe4c8"), "hoof": Color("#2a1e18"), "wood": Color("#7a5a34"),
		"iron": Color("#4a4e56"), "blade": Color("#efe4c8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"),
		"grip": Color("#7a5a34"), "band": Color("#a0683a"), "eye": Color("#100808")})
	hornsby.weapon_type = "horn"
	hornsby.wolf = true
	hornsby.ox = true
	hornsby.size = 1.1
	hornsby.reach = 50.0
	hornsby.front_pad = 18.0
	hornsby.skills = {"momentum": 0, "grit": 0}
	hornsby.def = 5
	hornsby.eva = -8
	var fizzwick := _make("FIZZWICK", "POP CANNON", 28, 15, 84, 10, x, fc, Color(0.5, 1.0, 0.85), {
		"hair": Color("#d07028"), "skin": Color("#f0c0a0"), "arm": Color("#d8ccb0"), "arm2": Color("#b4a88c"),
		"tunic": Color("#d8ccb0"), "tunic2": Color("#b4a88c"), "coat": Color("#6a4428"), "pants": Color("#6a4428"),
		"boots": Color("#2e241c"), "belt": Color("#3e2a1c"), "apron": Color("#6a4428"), "hat": Color("#5a3a8a"),
		"beard": Color("#d8742c"), "nose": Color("#e8806a"), "brass": Color("#d0a038"), "iron": Color("#5e6470"),
		"glow": Color("#80ffd8"), "lens": Color("#9af0e0"), "crystal": Color("#7af0d0"), "hose": Color("#2a2a2e"), "glove": Color("#5e6470"), "blade": Color("#80ffd8"), "blade_hi": Color("#ffffff"),
		"gold": Color("#d0a038"), "grip": Color("#3a2a1e"), "band": Color("#d0a038"), "eye": Color("#1a3a3a")})
	fizzwick.weapon_type = "tome"
	fizzwick.spells = ["popshot"]
	fizzwick.gnomeng = true
	fizzwick.size = 0.66
	fizzwick.long_hair = false
	fizzwick.cape = false
	fizzwick.bulk = 0.9
	fizzwick.reach = 28.0
	fizzwick.skills = {"ignis": 15, "topple": 12, "aegis": 12}
	fizzwick.def = 5
	fizzwick.eva = 10
	var mossback := _make("MOSSBACK", "TREE CLUB", 40, 17, 76, 12, x, fc, Color(0.8, 1.0, 0.6), {
		"hair": Color("#6a4426"), "skin": Color("#6a4426"), "arm": Color("#6a4426"), "arm2": Color("#4c3019"),
		"tunic": Color("#6a4426"), "tunic2": Color("#4c3019"), "coat": Color("#5c3a20"), "pants": Color("#5c3a20"),
		"boots": Color("#3a2a22"), "belt": Color("#573720"), "muzzle": Color("#5a463a"), "wrap": Color("#5c3a20"),
		"moss": Color("#6a8a3a"), "leaf": Color("#8ab84a"), "dirt": Color("#3a2818"), "stone": Color("#8a847a"),
		"blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"), "gold": Color("#c89a40"), "grip": Color("#8a6a48"),
		"band": Color("#4c3019"), "eye": Color("#f0d890")})
	mossback.weapon_type = "axe"
	mossback.sasquatch = true
	mossback.size = 1.25
	mossback.long_hair = false
	mossback.cape = false
	mossback.bulk = 1.6
	mossback.reach = 40.0
	mossback.skills = {"sidestep": 12, "vantage": 0, "abscond": 12}
	mossback.def = 4
	mossback.eva = 2
	var weilong := _make("WEI LONG", "BO STAFF", 32, 15, 88, 14, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#1a1410"), "skin": Color("#e8b88a"), "arm": Color("#e8b88a"), "arm2": Color("#f0b030"),
		"tunic": Color("#f0b030"), "tunic2": Color("#c08420"), "coat": Color("#f0b030"), "pants": Color("#c08420"),
		"boots": Color("#4a3a30"), "belt": Color("#a03420"), "sash": Color("#a03420"), "bead": Color("#5a3018"),
		"wrap": Color("#f0ebdc"), "dot": Color("#8a4a30"), "blade": Color("#c8a060"), "blade_hi": Color("#ffffff"),
		"gold": Color("#a03420"), "grip": Color("#b08048"), "band": Color("#a03420"), "eye": Color("#100808")})
	weilong.weapon_type = "staff"
	weilong.xiaolin = true
	weilong.long_hair = false
	weilong.cape = false
	weilong.bulk = 0.6
	weilong.skills = {"parry": 18, "again": 15, "terra": 20, "poise": 0, "zen": 0}
	weilong.def = 3
	weilong.eva = 10
	var xylith := _make("XYLITH", "SILK WHIP", 31, 17, 86, 14, x, fc, Color(0.85, 0.55, 1.0), {
		"hair": Color("#ece6f4"), "skin": Color("#b8a2c8"), "arm": Color("#b8a2c8"), "arm2": Color("#9480a6"),
		"tunic": Color("#3a2848"), "tunic2": Color("#58406c"), "coat": Color("#3a2848"), "pants": Color("#3a2848"),
		"boots": Color("#2a1c34"), "belt": Color("#c8b0e0"), "body": Color("#46325a"), "body2": Color("#2c1e3a"),
		"leg": Color("#54406a"), "leg2": Color("#34263f"), "mark": Color("#e03a6a"), "whip": Color("#f0ecf8"),
		"blade": Color("#f0ecf8"), "blade_hi": Color("#ffffff"), "gold": Color("#c8b0e0"), "grip": Color("#2c1e3a"),
		"band": Color("#c8b0e0"), "eye": Color("#e0204a")})
	xylith.weapon_type = "whip"
	xylith.drider = true
	xylith.long_hair = true
	xylith.cape = false
	xylith.bulk = 0.4
	xylith.reach = 52.0
	xylith.front_pad = 14.0
	xylith.skills = {"disarm": 15, "luna": 15, "cancel": 15, "sap": 52}
	xylith.def = 4
	xylith.eva = 5
	var shenyue := _make("SHEN YUE", "METEOR HAMMER", 30, 18, 82, 14, x, fc, Color(1.0, 0.55, 0.3), {
		"hair": Color("#1c1418"), "skin": Color("#ecc09a"), "arm": Color("#ecc09a"), "arm2": Color("#c89a78"),
		"tunic": Color("#b02a30"), "tunic2": Color("#7c1a24"), "coat": Color("#b02a30"), "pants": Color("#2c2a38"),
		"boots": Color("#1c1a22"), "belt": Color("#2c2a38"), "wrap": Color("#2c2a38"), "rope": Color("#c8a060"),
		"tassel": Color("#e8402c"), "iron": Color("#5c6070"), "blade": Color("#8a90a0"), "blade_hi": Color("#e8ecf4"),
		"gold": Color("#e0b040"), "grip": Color("#d8b878"), "band": Color("#e8402c"), "eye": Color("#140c08")})
	shenyue.weapon_type = "flail"
	shenyue.meteorhammer = true
	shenyue.long_hair = false
	shenyue.cape = false
	shenyue.bulk = 0.6
	shenyue.reach = 46.0
	shenyue.skills = {"momentum": 0, "pendulum": 0, "again": 15, "meteor": 20}
	shenyue.def = 3
	shenyue.eva = 9
	var agnes := _make("AGNES", "MISERICORDES", 27, 14, 90, 16, x, fc, Color(1.0, 0.95, 0.65), {
		"hair": Color("#f4f0e8"), "skin": Color("#f2cdb0"), "arm": Color("#34344a"), "arm2": Color("#242436"),
		"tunic": Color("#34344a"), "tunic2": Color("#242436"), "coat": Color("#34344a"), "pants": Color("#242436"),
		"boots": Color("#1a1a24"), "belt": Color("#6a4a30"), "veil": Color("#2c2c42"), "linen": Color("#f4f0e8"),
		"bead": Color("#7a4a2c"), "blade": Color("#ccd6e4"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c060"),
		"grip": Color("#5a3a26"), "band": Color("#f4f0e8"), "eye": Color("#2a4a7a")})
	agnes.weapon_type = "dagger"
	agnes.nun = true
	agnes.robe = true
	agnes.long_hair = false
	agnes.cape = false
	agnes.bulk = 0.5
	agnes.reach = 24.0
	agnes.skills = {"miracle": 25, "again": 15, "ward": 0, "grace": 0}
	agnes.def = 3
	agnes.eva = 9
	var swiftelk := _make("SWIFT ELK", "FEATHER LANCE", 33, 17, 82, 12, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#1c1614"), "skin": Color("#b07a50"), "arm": Color("#d0a468"), "arm2": Color("#a88048"),
		"tunic": Color("#d0a468"), "tunic2": Color("#a88048"), "coat": Color("#b83a2a"), "pants": Color("#b89058"),
		"boots": Color("#8a6238"), "belt": Color("#5a3a24"), "horse": Color("#b87440"), "horse2": Color("#8a5430"),
		"mane": Color("#2a1c18"), "patch": Color("#f0e8d8"), "paint": Color("#c8302a"), "paint2": Color("#3a7ab8"),
		"hide": Color("#e8d8b4"), "bead": Color("#3a9ab8"), "bone": Color("#f0e8d0"), "feather": Color("#f4f0e6"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0a840"), "grip": Color("#7a5230"),
		"band": Color("#c8302a"), "eye": Color("#100808")})
	swiftelk.weapon_type = "spear"
	swiftelk.plainsrider = true
	swiftelk.mounted = true
	swiftelk.long_hair = true
	swiftelk.cape = false
	swiftelk.bulk = 0.7
	swiftelk.reach = 48.0
	swiftelk.front_pad = 12.0
	swiftelk.skills = {"vantage": 0, "pursuit": 0, "deadeye": 15}
	swiftelk.def = 4
	swiftelk.eva = 4
	var nibgrub := _make("NIBGRUB", "FANG SPEAR", 31, 14, 84, 14, x, fc, Color(0.75, 1.0, 0.4), {
		"hair": Color("#2a2a1a"), "skin": Color("#6f9a44"), "arm": Color("#6f9a44"), "arm2": Color("#52742f"), "tunic": Color("#7a4a30"),
		"tunic2": Color("#56331f"), "coat": Color("#56331f"), "pants": Color("#4a3e2e"), "boots": Color("#52742f"), "belt": Color("#3a2a1c"),
		"ear": Color("#c07060"), "rope": Color("#c8b078"), "eye": Color("#f0e040"), "body": Color("#7a5636"), "body2": Color("#4a3220"),
		"leg": Color("#8a6440"), "leg2": Color("#563c26"), "mark": Color("#f2b430"), "fang": Color("#f4ead0"), "eyes": Color("#ff4a30"),
		"blanket": Color("#8a2a34"), "silk": Color("#eef0f8"), "grip": Color("#5a3a1e"), "blade": Color("#f4ead0"), "blade_hi": Color("#ffffff"),
		"gold": Color("#f2b430"), "band": Color("#7a4a30")})
	nibgrub.weapon_type = "spear"
	nibgrub.goblin = true
	nibgrub.mounted = true
	nibgrub.spiderrider = true
	nibgrub.size = 0.85
	nibgrub.long_hair = false
	nibgrub.cape = false
	nibgrub.bulk = 0.8
	nibgrub.reach = 44.0
	nibgrub.front_pad = 14.0
	nibgrub.skills = {"sidestep": 12, "pursuit": 0, "cancel": 15, "sap": 60}
	nibgrub.def = 3
	nibgrub.eva = 8
	var saltbones := _make("SALTBONES", "RUSTY FLINTLOCK", 32, 17, 84, 12, x, fc, Color(0.45, 1.0, 0.7), {
		"hair": Color("#dcd6bc"), "skin": Color("#dcd6bc"), "bone2": Color("#a8a48c"), "arm": Color("#dcd6bc"), "arm2": Color("#a8a48c"),
		"tunic": Color("#dcd6bc"), "tunic2": Color("#a8a48c"), "coat": Color("#2c4250"), "pants": Color("#dcd6bc"), "boots": Color("#33281f"),
		"belt": Color("#4a3422"), "sash": Color("#8e2a34"), "hat": Color("#1c1a22"), "plume": Color("#b8323c"), "weed": Color("#4a8a52"),
		"gold": Color("#c8a040"), "barrel": Color("#6e6a66"), "stock": Color("#5e4028"), "grip": Color("#5e4028"), "rust": Color("#8a4a24"),
		"blade": Color("#b4b8bc"), "blade_hi": Color("#e8ecec"), "band": Color("#8e2a34"), "eye": Color("#60ffa8")})
	saltbones.weapon_type = "bow"
	saltbones.skeleton = true
	saltbones.skelpirate = true
	saltbones.long_hair = false
	saltbones.cape = false
	saltbones.skills = {"leech": 0, "deadeye": 15, "desperado": 0}
	saltbones.def = 1
	saltbones.eva = 10
	var theodoric := _make("THEODORIC", "BONE SAW", 34, 17, 84, 12, x, fc, Color(0.8, 1.0, 0.95), {
		"hair": Color("#b8b4b0"), "skin": Color("#e8c0a0"), "arm": Color("#ece8de"), "arm2": Color("#c8c4ba"), "linen": Color("#f4f2ea"),
		"tunic": Color("#2e3440"), "tunic2": Color("#20242e"), "coat": Color("#2e3440"), "pants": Color("#3a3430"), "boots": Color("#1e1a18"),
		"belt": Color("#6a4426"), "apron": Color("#e8e2d0"), "stain": Color("#b04a44"), "cap": Color("#1c1c26"), "lens": Color("#a8f0f0"),
		"gold": Color("#d0a040"), "wood": Color("#9a6a3c"), "grip": Color("#6a4426"), "blade": Color("#c4ccd4"), "blade_hi": Color("#ffffff"),
		"band": Color("#1c1c26"), "eye": Color("#101820")})
	theodoric.weapon_type = "dagger"
	theodoric.chirurgion = true
	theodoric.long_hair = false
	theodoric.cape = false
	theodoric.bulk = 0.5
	theodoric.reach = 30.0
	theodoric.skills = {"disarm": 15, "sever": 20, "hex": 10, "regen": 5}
	theodoric.def = 4
	theodoric.eva = 2
	var yunfeng := _make("YUN FENG", "JIAN", 30, 15, 90, 14, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#16141c"), "skin": Color("#f2d2b4"), "arm": Color("#f4f6fa"), "arm2": Color("#c8d2e0"), "tunic": Color("#f4f6fa"),
		"tunic2": Color("#d4deec"), "coat": Color("#e8eef6"), "pants": Color("#c0ccdc"), "boots": Color("#2c3448"), "belt": Color("#3a78b8"),
		"sash": Color("#3a78b8"), "jade": Color("#58c890"), "tassel": Color("#d83040"), "saya": Color("#24304a"), "gold": Color("#c8d0dc"),
		"grip": Color("#24304a"), "blade": Color("#e4ecf4"), "blade_hi": Color("#ffffff"), "band": Color("#3a78b8"), "eye": Color("#100c14")})
	yunfeng.weapon_type = "sword"
	yunfeng.wuxia = true
	yunfeng.long_hair = true
	yunfeng.cape = false
	yunfeng.bulk = 0.3
	yunfeng.reach = 36.0
	yunfeng.skills = {"astra": 10, "sidestep": 12, "vantage": 0, "focus": 20}
	yunfeng.def = 2
	yunfeng.eva = 12
	var neferis := _make("NEFERIS", "LION CLAWS", 34, 17, 84, 14, x, fc, Color(1.0, 0.85, 0.45), {
		"hair": Color("#1c1628"), "skin": Color("#b87848"), "tunic": Color("#d8a860"), "tunic2": Color("#a87838"),
		"coat": Color("#d8a860"), "pants": Color("#a87838"), "boots": Color("#a87838"), "belt": Color("#f0c040"),
		"horse": Color("#d8a860"), "horse2": Color("#a87838"), "belly": Color("#f4dca8"), "mane": Color("#4a2c18"),
		"wing": Color("#2848a0"), "wing2": Color("#28a8a0"), "wing3": Color("#f0d080"), "helm": Color("#2848a0"),
		"lips": Color("#a02838"), "gold": Color("#f0c040"), "grip": Color("#a87838"), "blade": Color("#fff4d8"),
		"blade_hi": Color("#ffffff"), "band": Color("#2848a0"), "eye": Color("#60ffe0")})
	neferis.weapon_type = "fang"
	neferis.wolf = true
	neferis.sphinx = true
	neferis.long_hair = false
	neferis.cape = false
	neferis.size = 1.05
	neferis.reach = 46.0
	neferis.front_pad = 16.0
	neferis.skills = {"triforce": 12, "hex": 15, "reflect":8}
	neferis.def = 4
	neferis.eva = 6
	var chompsky := _make("CHOMPSKY", "HUGE JAWS", 46, 20, 70, 8, x, fc, Color(1.0, 0.6, 0.35), {
		"hair": Color("#2c4630"), "skin": Color("#64904a"), "tunic": Color("#64904a"), "tunic2": Color("#446836"),
		"coat": Color("#64904a"), "pants": Color("#446836"), "boots": Color("#446836"), "belt": Color("#446836"),
		"horse": Color("#64904a"), "horse2": Color("#446836"), "belly": Color("#e2d29a"), "mane": Color("#2c4630"),
		"blade": Color("#fff6de"), "blade_hi": Color("#ffffff"), "gold": Color("#e2d29a"), "grip": Color("#446836"),
		"band": Color("#c8482c"), "eye": Color("#ffd030")})
	chompsky.weapon_type = "fang"
	chompsky.wolf = true
	chompsky.trex = true
	chompsky.long_hair = false
	chompsky.cape = false
	chompsky.size = 1.1
	chompsky.reach = 52.0
	chompsky.front_pad = 20.0
	chompsky.skills = {"luna": 15, "bloodthirst": 0}
	chompsky.def = 5
	chompsky.eva = -10
	var fathom := _make("FATHOM", "WHALE HARPOON", 38, 16, 78, 8, x, fc, Color(0.45, 0.85, 1.0), {
		"hair": Color("#8a6a2c"), "skin": Color("#6a4428"), "arm": Color("#c8b088"), "arm2": Color("#9c8660"), "tunic": Color("#c8b088"),
		"tunic2": Color("#94805a"), "coat": Color("#c8b088"), "pants": Color("#b8a078"), "boots": Color("#4a3626"), "belt": Color("#3c2c22"),
		"gold": Color("#d89a44"), "brass2": Color("#8a5a26"), "glass": Color("#1c3c50"), "lead": Color("#6c7480"), "tank": Color("#5a7c84"),
		"hose": Color("#33343c"), "rope": Color("#e0d0a8"), "grip": Color("#7a5432"), "blade": Color("#b8c0c8"), "blade_hi": Color("#ffffff"),
		"band": Color("#d89a44"), "eye": Color("#081018")})
	fathom.weapon_type = "spear"
	fathom.diver = true
	fathom.long_hair = false
	fathom.cape = false
	fathom.bulk = 1.3
	fathom.reach = 46.0
	fathom.skills = {"ignis": 15, "lock-in": 0}
	fathom.def = 8
	fathom.eva = -8
	var ishani := _make("ISHANI", "TWIN KATARS", 29, 15, 90, 18, x, fc, Color(1.0, 0.7, 0.25), {
		"hair": Color("#17121c"), "skin": Color("#b07a50"), "arm": Color("#b07a50"), "arm2": Color("#8e6040"), "tunic": Color("#16807c"),
		"tunic2": Color("#0f5c5c"), "coat": Color("#16807c"), "pants": Color("#efe6d2"), "pants2": Color("#c6bba2"), "boots": Color("#b07a50"),
		"belt": Color("#a82450"), "sash": Color("#a82450"), "pelt": Color("#ec8a2a"), "stripe": Color("#2a1810"), "gold": Color("#f0c048"),
		"grip": Color("#5a2a1a"), "blade": Color("#ccd6e0"), "blade_hi": Color("#ffffff"), "band": Color("#d82838"), "eye": Color("#100808")})
	ishani.weapon_type = "katar"
	ishani.katar = true
	ishani.long_hair = false
	ishani.cape = false
	ishani.bulk = 0.2
	ishani.reach = 30.0
	ishani.skills = {"luna": 18, "again": 25, "triforce": 20}
	ishani.def = 2
	ishani.eva = 14
	var glamr := _make("GLAMR", "BARROW SWORD", 40, 17, 70, 8, x, fc, Color(0.45, 0.8, 1.0), {
		"hair": Color("#8fa4b4"), "beard": Color("#d4e4ec"), "skin": Color("#5a86ac"), "skin2": Color("#3c5f86"), "arm": Color("#5a86ac"),
		"arm2": Color("#3c5f86"), "tunic": Color("#6a5a52"), "tunic2": Color("#463a38"), "coat": Color("#463a38"), "pants": Color("#4a4438"),
		"boots": Color("#33291f"), "belt": Color("#2c211a"), "wrap": Color("#8d8468"), "fur": Color("#4c4650"), "fur2": Color("#35303a"),
		"bone": Color("#d8d2b8"), "helm": Color("#7a6450"), "rust": Color("#a4552c"), "shield": Color("#6e3038"), "wood": Color("#6a5238"),
		"iron": Color("#5c6068"), "gold": Color("#e0b040"), "grip": Color("#3a2a20"), "blade": Color("#93a3ac"), "blade_hi": Color("#d4f4ff"),
		"rune": Color("#6fe4ff"), "band": Color("#6e3038"), "eye": Color("#c4fbff")})
	glamr.weapon_type = "sword"
	glamr.draugr = true
	glamr.long_hair = false
	glamr.cape = false
	glamr.bulk = 1.2
	glamr.size = 1.08
	glamr.reach = 36.0
	glamr.skills = {"leech": 0, "hex": 15, "dread": 0, "freeze": 5}
	glamr.def = 6
	glamr.eva = -6
	var gudrun := _make("GUDRUN", "SOARING ARIA", 35, 14, 82, 10, x, fc, Color(1.0, 0.88, 0.5), {
		"hair": Color("#f0c850"), "hair2": Color("#c08a28"), "skin": Color("#f4ccb0"), "arm": Color("#f4ccb0"), "arm2": Color("#d8a88c"),
		"blush": Color("#ee8c84"), "tunic": Color("#f2ecdc"), "tunic2": Color("#c4b69c"), "coat": Color("#b02a3a"), "pants": Color("#f2ecdc"),
		"boots": Color("#8a6038"), "belt": Color("#e0b040"), "plate": Color("#aab4c4"), "plate2": Color("#707c90"), "horn": Color("#f0e4c4"),
		"shield": Color("#b02a3a"), "shield2": Color("#f0e4c4"), "gold": Color("#e8b83c"), "grip": Color("#8a6038"), "blade": Color("#aab4c4"),
		"blade_hi": Color("#ffffff"), "band": Color("#c8283c"), "eye": Color("#2a4a8a")})
	gudrun.weapon_type = "tome"
	gudrun.opera = true
	gudrun.long_hair = false
	gudrun.cape = true
	gudrun.bulk = 1.5
	gudrun.size = 1.05
	gudrun.spells = ["aria", "hymn"]
	gudrun.skills = {"rattle": 0, "echo": 0}
	gudrun.def = 4
	gudrun.eva = -4
	var venus := _make("VENUS", "THORNED MAW", 34, 15, 74, 10, x, fc, Color(1.0, 0.55, 0.8), {
		"hair": Color("#3c8a34"), "skin": Color("#58b048"), "tunic": Color("#58b048"), "tunic2": Color("#347a34"), "coat": Color("#58b048"),
		"pants": Color("#347a34"), "boots": Color("#347a34"), "belt": Color("#347a34"), "stem": Color("#58b048"), "stem2": Color("#33743a"),
		"leaf": Color("#3c9a3c"), "leaf2": Color("#8ad860"), "petal": Color("#f04a90"), "petal2": Color("#c42a78"), "face": Color("#ffc23c"),
		"spot": Color("#e0762a"), "lip": Color("#a82858"), "tongue": Color("#f07a98"), "thorn": Color("#f0e4b8"), "blade": Color("#fffaea"),
		"blade_hi": Color("#ffffff"), "gold": Color("#ffc23c"), "grip": Color("#33743a"), "band": Color("#f04a90"), "eye": Color("#f4ffd0")})
	venus.weapon_type = "fang"
	venus.wolf = true
	venus.flower = true
	venus.long_hair = false
	venus.cape = false
	venus.reach = 44.0
	venus.front_pad = 12.0
	venus.skills = {"sol": 16, "absorb": 10, "counter": 20, "echo": 0, "thorn": 0}
	venus.def = 3
	venus.eva = -5
	var rollo := _make("ROLLO", "DAWNBRINGER", 36, 17, 80, 8, x, fc, Color(1.0, 0.9, 0.55), {
		"hair": Color("#b0582a"), "skin": Color("#ecc09a"), "arm": Color("#ccd4e0"), "arm2": Color("#929cb0"), "tunic": Color("#f6f2e6"),
		"tunic2": Color("#929cb0"), "coat": Color("#2c54a8"), "pants": Color("#929cb0"), "boots": Color("#929cb0"), "belt": Color("#6a4428"),
		"plate": Color("#ccd4e0"), "plate2": Color("#929cb0"), "shield": Color("#2c54a8"), "gold": Color("#f0bc3c"), "grip": Color("#5a3420"),
		"blade": Color("#dce6f0"), "blade_hi": Color("#ffffff"), "band": Color("#d83040"), "eye": Color("#203868")})
	rollo.weapon_type = "sword"
	rollo.paladin = true
	rollo.long_hair = false
	rollo.cape = true
	rollo.bulk = 1.0
	rollo.size = 1.04
	rollo.skills = {"aegis": 15, "miracle": 25}
	rollo.def = 7
	rollo.eva = -5
	var keppler := _make("KEPPLER", "MAGITEK GUN", 34, 13, 78, 10, x, fc, Color(1.0, 0.55, 0.4), {
		"hair": Color("#2c3038"), "skin": Color("#3a3e48"), "arm": Color("#3a3e48"), "arm2": Color("#2a2e36"), "tunic": Color("#78845a"),
		"tunic2": Color("#545e40"), "coat": Color("#545e40"), "pants": Color("#2c3038"), "boots": Color("#2c3038"), "belt": Color("#2c3038"),
		"iron": Color("#4c525e"), "brass": Color("#d0983c"), "glow": Color("#ff6a48"), "visor": Color("#14121a"), "gold": Color("#d0983c"),
		"grip": Color("#2c3038"), "blade": Color("#ff6a48"), "blade_hi": Color("#fff4e0"), "band": Color("#ff6a48"), "eye": Color("#ff6a48")})
	keppler.weapon_type = "tome"
	keppler.trooper = true
	keppler.long_hair = false
	keppler.cape = false
	keppler.bulk = 0.9
	keppler.size = 1.04
	keppler.skills = {"lock-in": 0, "aegis": 15}
	keppler.def = 6
	keppler.eva = -4
	mortis.def = 2
	mortis.eva = 6
	wren.eva = 2
	var adono := _make("ADONO", "MACHETE", 34, 17, 84, 14, x, fc, Color(0.55, 0.75, 1.0), {
		"hair": Color("#140e0c"), "skin": Color("#6a4028"), "arm": Color("#6a4028"), "arm2": Color("#54301e"), "tunic": Color("#2c50a0"), "tunic2": Color("#1f3a78"),
		"coat": Color("#2c50a0"), "pants": Color("#b8863c"), "pants2": Color("#8e6428"), "boots": Color("#5c3622"), "belt": Color("#4a2c1a"), "pouch": Color("#8a5a30"),
		"stripe": Color("#f0e8d4"), "cap": Color("#f6f2e6"), "shell": Color("#f4ecd8"), "stock": Color("#7a4a28"), "barrel": Color("#8a94a4"), "grip": Color("#3a241a"),
		"gold": Color("#e0b040"), "blade": Color("#ccd4de"), "blade_hi": Color("#ffffff"), "band": Color("#d83c30"), "eye": Color("#f4ece0")})
	adono.weapon_type = "sword"
	adono.agojie = true
	adono.long_hair = false
	adono.cape = false
	adono.bulk = 0.4
	adono.reach = 34.0
	adono.skills = {"bloodthirst": 0, "sever": 20, "finisher": 0}
	adono.def = 4
	adono.eva = 6
	var tekle := _make("TEKLE", "SHOTEL", 33, 16, 86, 13, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#17100e"), "skin": Color("#7a4c30"), "arm": Color("#7a4c30"), "arm2": Color("#603a24"), "tunic": Color("#f4eee0"), "tunic2": Color("#cfc4ae"),
		"coat": Color("#f4eee0"), "pants": Color("#ece4d2"), "pants2": Color("#c8bda6"), "boots": Color("#7a4c30"), "belt": Color("#4c2a1c"), "sash": Color("#c0302c"),
		"mane": Color("#c8802c"), "mane2": Color("#8e5220"), "shield": Color("#2c2026"), "shield2": Color("#6a5460"), "grip": Color("#3c2418"), "gold": Color("#e8bc48"),
		"blade": Color("#d4dce6"), "blade_hi": Color("#ffffff"), "band": Color("#c0302c"), "eye": Color("#f4ece0")})
	tekle.weapon_type = "sword"
	tekle.shotelai = true
	tekle.long_hair = false
	tekle.cape = false
	tekle.bulk = 0.5
	tekle.reach = 35.0
	tekle.front_pad = 4.0
	tekle.skills = {"parry": 15, "luna": 18, "disarm": 15}
	tekle.def = 5
	tekle.eva = 6
	var kusi := _make("KUSI", "STAR MACE", 31, 16, 86, 12, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#17121a"), "skin": Color("#b06c40"), "arm": Color("#b06c40"), "arm2": Color("#8a5230"), "tunic": Color("#f2ecdc"), "tunic2": Color("#cfc6b0"),
		"check": Color("#241c28"), "coat": Color("#f2ecdc"), "pants": Color("#b06c40"), "boots": Color("#8a5230"), "belt": Color("#c8302c"), "cloth": Color("#2f7f8c"),
		"cloth2": Color("#f0b038"), "feather": Color("#fbf8f0"), "shell": Color("#f6e6cc"), "shell2": Color("#b08a6c"), "grip": Color("#7a5030"), "gold": Color("#f0c040"),
		"blade": Color("#d89040"), "blade_hi": Color("#ffe6a8"), "band": Color("#c8302c"), "eye": Color("#140c0c")})
	kusi.weapon_type = "axe"
	kusi.chasqui = true
	kusi.long_hair = false
	kusi.cape = false
	kusi.bulk = 0.2
	kusi.reach = 33.0
	kusi.skills = {"momentum": 0, "sidestep": 15}
	kusi.def = 3
	kusi.eva = 12
	var lemayian := _make("LEMAYIAN", "LION SPEAR", 36, 17, 84, 13, x, fc, Color(1.0, 0.5, 0.4), {
		"hair": Color("#8e3420"), "hair2": Color("#c05a34"), "skin": Color("#5c3624"), "arm": Color("#5c3624"), "arm2": Color("#482818"), "tunic": Color("#d0282c"),
		"tunic2": Color("#5c1420"), "coat": Color("#d0282c"), "pants": Color("#5c3624"), "boots": Color("#482818"), "belt": Color("#7a4c2c"), "bead": Color("#f8f4ea"),
		"bead2": Color("#2c6cd0"), "bead3": Color("#f08c28"), "hide": Color("#f2eadc"), "hide2": Color("#2a1c1c"), "iron": Color("#7c8490"), "grip": Color("#6a3e22"),
		"gold": Color("#e0b040"), "blade": Color("#ccd4de"), "blade_hi": Color("#ffffff"), "band": Color("#d0282c"), "eye": Color("#f4ece0")})
	lemayian.weapon_type = "spear"
	lemayian.maasai = true
	lemayian.long_hair = false
	lemayian.cape = false
	lemayian.bulk = 0.1
	lemayian.size = 1.07
	lemayian.reach = 42.0
	lemayian.front_pad = 4.0
	lemayian.skills = {"topple": 20, "pursuit": 0}
	lemayian.def = 4
	lemayian.eva = 6
	var amani := _make("AMANI", "LONGBOW", 32, 17, 88, 14, x, fc, Color(1.0, 0.82, 0.45), {
		"hair": Color("#120c0e"), "skin": Color("#553020"), "arm": Color("#553020"), "arm2": Color("#432416"), "tunic": Color("#553020"), "tunic2": Color("#432416"),
		"coat": Color("#f2ecdc"), "pants": Color("#553020"), "boots": Color("#432416"), "belt": Color("#e8b840"), "linen": Color("#f6f0e2"), "linen2": Color("#c8bca0"),
		"sash": Color("#c4342c"), "blue": Color("#2c88b8"), "feather": Color("#fbf6ea"), "fletch": Color("#f4ecdc"), "bow": Color("#8a4a24"), "grip": Color("#b08450"),
		"gold": Color("#f0c040"), "blade": Color("#d8e0ea"), "blade_hi": Color("#ffffff"), "band": Color("#c4342c"), "eye": Color("#f8f0e0")})
	amani.weapon_type = "bow"
	amani.taseti = true
	amani.long_hair = false
	amani.cape = false
	amani.bulk = 0.2
	amani.skills = {"hex": 15, "deadeye": 20}
	amani.def = 4
	amani.eva = 8
	var cometa := _make("EL COMETA", "LUCHA LIBRE", 38, 17, 84, 12, x, fc, Color(1.0, 0.75, 0.35), {
		"hair": Color("#2048b8"), "skin": Color("#c88a5c"), "skin2": Color("#9c6440"), "arm": Color("#c88a5c"), "arm2": Color("#a46c46"), "tunic": Color("#c88a5c"), "tunic2": Color("#a46c46"),
		"coat": Color("#2048b8"), "pants": Color("#2048b8"), "boots": Color("#f0f0f4"), "belt": Color("#181828"), "cloak": Color("#2c5cd8"), "mask": Color("#2450c8"),
		"flame": Color("#f07828"), "trim": Color("#ffffff"), "wrap": Color("#f0f0f4"), "grip": Color("#2048b8"), "gold": Color("#ffc840"), "blade": Color("#ffd860"),
		"blade_hi": Color("#ffffff"), "band": Color("#f07828"), "eye": Color("#181020")})
	cometa.weapon_type = "fist"
	cometa.luchador = true
	cometa.long_hair = false
	cometa.cape = false
	cometa.bulk = 1.0
	cometa.reach = 25.0
	cometa.skills = {"topple": 15, "meteor": 12, "bravado": 0, "hype": 10}
	cometa.def = 4
	cometa.eva = 8
	var manu := _make("MANU", "TOOTH SWORD", 34, 16, 82, 12, x, fc, Color(0.5, 0.9, 0.9), {
		"hair": Color("#18100e"), "skin": Color("#96603c"), "arm": Color("#b08a58"), "arm2": Color("#8c6a40"), "tunic": Color("#c09a64"), "tunic2": Color("#94703f"),
		"coat": Color("#c09a64"), "pants": Color("#a07c4c"), "boots": Color("#96603c"), "belt": Color("#3c4450"), "fibre": Color("#c8a26a"), "fibre2": Color("#a07c4c"),
		"weave": Color("#3a2418"), "ray": Color("#46505e"), "tooth": Color("#fbf8ee"), "wood": Color("#6a3c22"), "wood2": Color("#94603a"), "fish": Color("#dcc48c"),
		"fish2": Color("#f4ead0"), "spine": Color("#f2e6c4"), "eye2": Color("#141018"), "grip": Color("#4a2a1a"), "gold": Color("#d8b060"), "blade": Color("#e8e4d8"),
		"blade_hi": Color("#ffffff"), "band": Color("#3a2418"), "eye": Color("#f8f0e0")})
	manu.weapon_type = "sword"
	manu.sharktooth = true
	manu.long_hair = false
	manu.cape = false
	manu.bulk = 0.8
	manu.reach = 36.0
	manu.skills = {"counter": 15, "echo": 0}
	manu.def = 4
	manu.eva = 3
	var diegis := _make("DIEGIS", "FALX", 36, 19, 82, 12, x, fc, Color(1.0, 0.65, 0.45), {
		"hair": Color("#6a4426"), "hair2": Color("#95683e"), "skin": Color("#dca888"), "arm": Color("#dca888"), "arm2": Color("#bc8a6c"), "tunic": Color("#e8dcc0"), "tunic2": Color("#bcae8e"),
		"coat": Color("#e8dcc0"), "pants": Color("#8a5c3c"), "pants2": Color("#6c462c"), "boots": Color("#4c3020"), "belt": Color("#54301c"), "cloak": Color("#3c7448"),
		"cloak2": Color("#285234"), "cap": Color("#a8442c"), "grip": Color("#7c5030"), "gold": Color("#e0b040"), "blade": Color("#c8d0dc"), "blade_hi": Color("#ffffff"),
		"band": Color("#c43c2c"), "eye": Color("#140c0c")})
	diegis.weapon_type = "sword"
	diegis.falxman = true
	diegis.long_hair = false
	diegis.cape = false
	diegis.bulk = 0.7
	diegis.reach = 39.0
	diegis.skills = {"sever": 15, "luna": 15, "spite": 30}
	diegis.def = 4
	diegis.eva = 4
	var haerang := _make("HAERANG", "RING SWORD", 30, 16, 86, 12, x, fc, Color(1.0, 0.7, 0.85), {
		"hair": Color("#1c1420"), "skin": Color("#f6dcc4"), "arm": Color("#f4eef4"), "arm2": Color("#cfc4d6"), "tunic": Color("#f4eef4"), "tunic2": Color("#c8b8d0"),
		"coat": Color("#f4eef4"), "pants": Color("#d8cce0"), "boots": Color("#2a2030"), "belt": Color("#3a2030"), "vest": Color("#8c3c88"), "sash": Color("#f090b0"),
		"sash2": Color("#40a8a0"), "saya": Color("#5c2438"), "cap": Color("#241a2c"), "plume": Color("#d89850"), "plume2": Color("#5a3420"), "jade": Color("#58d0a0"),
		"lip": Color("#d83c50"), "blush": Color("#f4b0a8"), "feather": Color("#fbf8f0"), "grip": Color("#4a2434"), "gold": Color("#f0c850"), "blade": Color("#d4dce8"),
		"blade_hi": Color("#ffffff"), "band": Color("#f090b0"), "eye": Color("#18101c")})
	haerang.weapon_type = "sword"
	haerang.hwarang = true
	haerang.long_hair = true
	haerang.cape = false
	haerang.bulk = 0.1
	haerang.reach = 35.0
	haerang.skills = {"grace": 0, "again": 15}
	haerang.def = 3
	haerang.eva = 8
	var fateh := _make("FATEH", "TULWAR", 30, 16, 84, 12, x, fc, Color(0.55, 0.72, 1.0), {
		"hair": Color("#17120f"), "skin": Color("#b07c54"), "arm": Color("#b07c54"), "arm2": Color("#8e6242"), "tunic": Color("#2c50b4"), "tunic2": Color("#1c3680"),
		"coat": Color("#2c50b4"), "pants": Color("#b07c54"), "boots": Color("#7a4a2a"), "belt": Color("#5a341e"), "sash": Color("#f0a030"), "turban": Color("#243f94"),
		"turban2": Color("#4468c8"), "steel": Color("#c4ceda"), "shield": Color("#241c20"), "shield2": Color("#6a5c64"), "saya": Color("#6c1f28"), "grip": Color("#3a241a"),
		"gold": Color("#e8bc48"), "blade": Color("#d0d8e4"), "blade_hi": Color("#ffffff"), "band": Color("#f0a030"), "eye": Color("#140c0c")})
	fateh.weapon_type = "sword"
	fateh.nihang = true
	fateh.long_hair = false
	fateh.cape = false
	fateh.bulk = 0.5
	fateh.reach = 35.0
	fateh.front_pad = 4.0
	fateh.skills = {"vantage": 0, "resolve": 0}
	fateh.def = 5
	fateh.eva = 6
	var janaina := _make("JANAINA", "CAPOEIRA", 31, 16, 88, 12, x, fc, Color(0.75, 1.0, 0.5), {
		"hair": Color("#2a1812"), "skin": Color("#9a5e38"), "arm": Color("#9a5e38"), "arm2": Color("#7a4828"), "tunic": Color("#f6f4ee"), "tunic2": Color("#cfcabc"), "coat": Color("#f6f4ee"), "pants": Color("#f6f4ee"),
		"pants2": Color("#ccc8c0"), "boots": Color("#9a5e38"), "belt": Color("#f0c828"), "cord": Color("#f4cc2c"), "cord2": Color("#2c9c48"), "wrap": Color("#9a5e38"), "tooth": Color("#ffffff"), "grip": Color("#7a4828"),
		"gold": Color("#f0c040"), "blade": Color("#f4cc2c"), "blade_hi": Color("#ffffff"), "band": Color("#f4cc2c"), "eye": Color("#140a08")})
	janaina.weapon_type = "fist"
	janaina.capoeirista = true
	janaina.long_hair = false
	janaina.cape = false
	janaina.bulk = 0.0
	janaina.reach = 26.0
	janaina.skills = {"grace": 0, "counter": 12, "topple": 15}
	janaina.def = 3
	janaina.eva = 10
	var ninsun := _make("NINSUN", "CLAY TABLET", 30, 16, 84, 10, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#15101a"), "skin": Color("#c08a5c"), "arm": Color("#c08a5c"), "arm2": Color("#9c6c46"), "tunic": Color("#f2e8d0"), "tunic2": Color("#d4c29c"), "coat": Color("#d4c29c"), "pants": Color("#b8a480"),
		"boots": Color("#9c6c46"), "belt": Color("#2c54b0"), "sash": Color("#2c54b0"), "trim": Color("#b83c30"), "lapis": Color("#2c5cc8"), "bead": Color("#c8442c"), "reed": Color("#c8b060"), "bag": Color("#7c4c2c"),
		"clay": Color("#c8875a"), "clay2": Color("#a0623c"), "mark": Color("#6c3a22"), "glow": Color("#fff0a0"), "grip": Color("#a0623c"), "gold": Color("#f0c040"), "blade": Color("#c8875a"), "blade_hi": Color("#fff0c0"),
		"band": Color("#f0c040"), "eye": Color("#140c10")})
	ninsun.weapon_type = "tome"
	ninsun.scribe = true
	ninsun.long_hair = false
	ninsun.cape = false
	ninsun.bulk = 0.2
	ninsun.spells = ["wedges", "tablet"]
	ninsun.skills = {"reversal": 15, "hex": 15, "focus": 60}
	ninsun.def = 3
	ninsun.eva = 6
	var eyvind := _make("EYVIND", "DANE AXE", 37, 18, 78, 9, x, fc, Color(1.0, 0.6, 0.4), {
		"hair": Color("#d0642c"), "skin": Color("#eabc98"), "arm": Color("#b02c2c"), "arm2": Color("#7c1e22"), "tunic": Color("#b02c2c"), "tunic2": Color("#7c1e22"), "coat": Color("#b02c2c"), "pants": Color("#34508c"),
		"pants2": Color("#263c6c"), "boots": Color("#5a3a24"), "belt": Color("#4a2c1c"), "lamel": Color("#c89c48"), "lamel2": Color("#7c5828"), "cloak": Color("#8c1c34"), "mail": Color("#8c96a4"), "iron": Color("#6c7684"),
		"iron2": Color("#565e6c"), "helm": Color("#a8b2c0"), "shield": Color("#e8dcc0"), "shield2": Color("#b02c2c"), "grip": Color("#7c5230"), "gold": Color("#f0c048"), "blade": Color("#ccd6e2"), "blade_hi": Color("#ffffff"),
		"band": Color("#b02c2c"), "eye": Color("#101020")})
	eyvind.weapon_type = "axe"
	eyvind.varangian = true
	eyvind.long_hair = false
	eyvind.cape = false
	eyvind.bulk = 1.0
	eyvind.size = 1.05
	eyvind.reach = 38.0
	eyvind.skills = {"sever": 15, "parry": 25}
	eyvind.def = 6
	eyvind.eva = -1
	var keet := _make("KEET", "TWIN DAGGER", 33, 16, 84, 12, x, fc, Color(0.55, 0.9, 0.9), {
		"hair": Color("#17131a"), "skin": Color("#b87c54"), "arm": Color("#c8a070"), "arm2": Color("#9c7848"), "tunic": Color("#c8a070"), "tunic2": Color("#9c7848"), "coat": Color("#c8a070"), "pants": Color("#b48c5c"),
		"pants2": Color("#8c6a42"), "boots": Color("#6c4a30"), "belt": Color("#5c3c28"), "hide": Color("#d0a878"), "hide2": Color("#a07c50"), "slat": Color("#a86c40"), "slat2": Color("#6c4024"), "sinew": Color("#ecdcb4"),
		"black": Color("#242030"), "red": Color("#c8382c"), "copper": Color("#3cb0a0"), "tooth": Color("#f8f4e8"), "grip": Color("#5c3c28"), "gold": Color("#d88c48"), "blade": Color("#d0d8e2"), "blade_hi": Color("#ffffff"),
		"band": Color("#c8382c"), "eye": Color("#100c10")})
	keet.weapon_type = "dagger"
	keet.tlingit = true
	keet.long_hair = false
	keet.cape = false
	keet.bulk = 0.6
	keet.reach = 28.0
	keet.skills = {"aegis": 12, "vantage": 0}
	keet.def = 5
	keet.eva = 3
	var quintus := _make("QUINTUS", "LANCEA", 34, 16, 84, 10, x, fc, Color(0.85, 0.6, 1.0), {
		"hair": Color("#3c281c"), "skin": Color("#d8a47c"), "arm": Color("#d8a47c"), "arm2": Color("#b4825e"), "tunic": Color("#f0eae0"), "tunic2": Color("#c4bcae"), "coat": Color("#f0eae0"), "pants": Color("#d8a47c"),
		"boots": Color("#6c4028"), "belt": Color("#6c4028"), "strap": Color("#6c4028"), "strip": Color("#f4eee4"), "plate": Color("#d09a48"), "plate2": Color("#8c5c2a"), "sash": Color("#8030a0"), "cloak": Color("#6c2890"),
		"cloak2": Color("#4c1a68"), "crest": Color("#9038b0"), "crest2": Color("#d080e8"), "shield": Color("#64207c"), "grip": Color("#7c5030"), "gold": Color("#f8d060"), "blade": Color("#d0d8e4"), "blade_hi": Color("#fff4d0"),
		"band": Color("#8030a0"), "eye": Color("#140c0c")})
	quintus.weapon_type = "spear"
	quintus.praetorian = true
	quintus.long_hair = false
	quintus.cape = false
	quintus.bulk = 0.7
	quintus.reach = 42.0
	quintus.front_pad = 4.0
	quintus.skills = {"disarm": 20, "all-out": 0, "silencer": 3}
	quintus.def = 5
	quintus.eva = 3
	var lothril := _make("LOTHRIL", "THORNWOOD BOW", 28, 15, 90, 18, x, fc, Color(0.75, 1.0, 0.45), {
		"hair": Color("#e8a83c"), "hair2": Color("#ffd878"), "skin": Color("#f4d0a8"), "arm": Color("#3c8040"), "arm2": Color("#2c6234"), "tunic": Color("#4c9a48"), "tunic2": Color("#357436"), "coat": Color("#4c9a48"), "pants": Color("#8a6a42"),
		"boots": Color("#6a4428"), "cuff": Color("#a87848"), "belt": Color("#6a4428"), "cloak": Color("#2c6a3c"), "leaf": Color("#7cc84c"), "leaf2": Color("#2f7438"), "bow": Color("#8a5c30"), "fletch": Color("#f4f0d8"), "grip": Color("#a87c48"),
		"gold": Color("#f0d060"), "blade": Color("#dce4ec"), "blade_hi": Color("#ffffff"), "band": Color("#7cc84c"), "eye": Color("#1c5a2c")})
	lothril.weapon_type = "bow"
	lothril.woodelf = true
	lothril.long_hair = false
	lothril.cape = false
	lothril.bulk = 0.0
	lothril.size = 0.91
	lothril.skills = {"deadeye": 20, "sidestep": 15, "vantage": 0, "shock": 0}
	lothril.def = 2
	lothril.eva = 12
	var merilen := _make("MERILEN", "TIDE SABER", 31, 16, 86, 13, x, fc, Color(0.45, 0.95, 0.95), {
		"hair": Color("#3cd0b8"), "hair2": Color("#a4f8e4"), "skin": Color("#d4e8f8"), "arm": Color("#28487c"), "arm2": Color("#1c3460"), "tunic": Color("#28487c"), "tunic2": Color("#1c3460"), "coat": Color("#28487c"), "coat2": Color("#e8705c"),
		"pants": Color("#e8e4dc"), "boots": Color("#3a2c3c"), "cuff": Color("#d8b050"), "belt": Color("#3a2c3c"), "sash": Color("#f06a58"), "sash2": Color("#b8443c"), "shirt": Color("#fbfaf4"), "fin": Color("#58d8d0"), "glow": Color("#58e4f0"),
		"grip": Color("#4a3040"), "gold": Color("#f0c850"), "blade": Color("#d4e4f0"), "blade_hi": Color("#ffffff"), "band": Color("#f06a58"), "eye": Color("#14487c")})
	merilen.weapon_type = "sword"
	merilen.seaelf = true
	merilen.long_hair = false
	merilen.cape = false
	merilen.bulk = 0.3
	merilen.reach = 35.0
	merilen.skills = {"parry": 15, "riposte": 15, "momentum": 0}
	merilen.def = 3
	merilen.eva = 9
	var nix := _make("NIX", "MAGITEK GUN", 29, 14, 82, 12, x, fc, Color(0.75, 1.0, 0.35), {
		"hair": Color("#ece8d4"), "hair2": Color("#ffffff"), "skin": Color("#3450a0"), "arm": Color("#3450a0"), "arm2": Color("#263c7c"), "tunic": Color("#7c5c44"), "tunic2": Color("#5c4232"), "coat": Color("#7c5c44"), "pants": Color("#4c4850"),
		"boots": Color("#3c302c"), "belt": Color("#3c302c"), "strap": Color("#c08850"), "iron": Color("#5c6470"), "brass": Color("#dca040"), "glow": Color("#b4ff48"), "grip": Color("#3c302c"), "gold": Color("#f0c850"), "blade": Color("#b4ff48"),
		"blade_hi": Color("#fcffe8"), "band": Color("#dca040"), "eye": Color("#f4ffb0")})
	nix.weapon_type = "tome"
	nix.lowelf = true
	nix.long_hair = false
	nix.cape = false
	nix.bulk = 0.1
	nix.size = 0.92
	nix.skills = {"desperado": 0, "cancel": 15}
	nix.def = 3
	nix.eva = 7
	var malveth := _make("MALVETH", "MOON GLAIVE", 32, 17, 84, 12, x, fc, Color(0.75, 0.45, 1.0), {
		"hair": Color("#f4f0fc"), "hair2": Color("#c0b4dc"), "skin": Color("#9678ac"), "arm": Color("#3c3054"), "arm2": Color("#2c2240"), "tunic": Color("#3c3054"), "tunic2": Color("#2c2240"), "coat": Color("#3c3054"), "pants": Color("#2c2438"),
		"boots": Color("#241c30"), "belt": Color("#241c30"), "plate": Color("#5c4a80"), "cloak": Color("#30204c"), "cloak2": Color("#a82c50"), "glow": Color("#c478ff"), "grip": Color("#4a3a58"), "gold": Color("#ccd0e0"), "blade": Color("#5a4684"),
		"blade_hi": Color("#ecd8ff"), "band": Color("#a82c50"), "eye": Color("#ff5068")})
	malveth.weapon_type = "spear"
	malveth.darkelf = true
	malveth.long_hair = false
	malveth.cape = false
	malveth.bulk = 0.3
	malveth.reach = 42.0
	malveth.skills = {"eclipse": 12, "hex": 15, "nox": 15}
	malveth.def = 4
	malveth.eva = 6
	var lumi := _make("LUMI", "DANDELION WAND", 22, 14, 86, 12, x, fc, Color(0.6, 1.0, 0.9), {
		"hair": Color("#58c458"), "skin": Color("#fcdcc0"), "skin2": Color("#e0b898"), "arm": Color("#e0b898"), "arm2": Color("#e0b898"), "tunic": Color("#3c9448"), "tunic2": Color("#2c7038"), "coat": Color("#9a5ce0"), "petal": Color("#d0a4ff"),
		"pants": Color("#3c9448"), "boots": Color("#2c7038"), "belt": Color("#f0d060"), "leaf": Color("#3c9448"), "leaf2": Color("#8cdc68"), "glow": Color("#70f4e0"), "wing": Color("#e4fff4"), "bloom": Color("#ffffff"), "blush": Color("#ff9c90"),
		"gold": Color("#ffd84c"), "grip": Color("#3c9448"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#9a5ce0"), "eye": Color("#3c1c6c")})
	lumi.weapon_type = "tome"
	lumi.fairy = true
	lumi.spells = ["faelight", "briar"]
	lumi.long_hair = false
	lumi.cape = false
	lumi.bulk = -0.5
	lumi.size = 0.7
	lumi.hover = 9.0
	lumi.skills = {"hex": 15, "sidestep": 15, "bravado": 0}
	lumi.def = 1
	lumi.eva = 20
	var brontes := _make("BRONTES", "FORGE HAMMER", 42, 19, 70, 9, x, fc, Color(1.0, 0.7, 0.35), {
		"hair": Color("#b4562c"), "skin": Color("#7c94bc"), "skin2": Color("#5c7098"), "arm": Color("#7c94bc"), "arm2": Color("#5c7098"), "tunic": Color("#7c94bc"), "tunic2": Color("#5c7098"), "coat": Color("#b84830"), "apron": Color("#74482c"),
		"pants": Color("#5c7098"), "boots": Color("#54361f"), "belt": Color("#3c2818"), "bone": Color("#f0e4c4"), "sclera": Color("#fff8e4"), "iron": Color("#4c5060"), "grip": Color("#7c5430"), "gold": Color("#c88838"), "blade": Color("#8c94a4"),
		"blade_hi": Color("#f0f4fc"), "band": Color("#b84830"), "eye": Color("#f09020")})
	brontes.weapon_type = "axe"
	brontes.cyclops = true
	brontes.long_hair = false
	brontes.cape = false
	brontes.bulk = 1.5
	brontes.size = 1.2
	brontes.reach = 44.0
	brontes.skills = {"ignis": 18, "terra": 12}
	brontes.def = 6
	brontes.eva = -8
	var grumgut := _make("GRUMGUT", "TREE AXE", 56, 19, 68, 8, x, fc, Color(0.95, 0.9, 0.5), {
		"hair": Color("#2c2018"), "skin": Color("#a89c60"), "skin2": Color("#8c8050"), "arm": Color("#a89c60"), "arm2": Color("#8c8050"), "tunic": Color("#a89c60"), "tunic2": Color("#8c8050"), "belly": Color("#ccc088"), "coat": Color("#845030"),
		"hide": Color("#543824"), "pants": Color("#8c8050"), "boots": Color("#54402c"), "belt": Color("#54402c"), "rope": Color("#d4b478"), "bone": Color("#f4ecd0"), "rust": Color("#a45c34"), "grip": Color("#6c4828"), "gold": Color("#d4b478"),
		"blade": Color("#7c8490"), "blade_hi": Color("#dce4ec"), "band": Color("#845030"), "eye": Color("#ffe050")})
	grumgut.weapon_type = "axe"
	grumgut.ogre = true
	grumgut.long_hair = false
	grumgut.cape = false
	grumgut.bulk = 2.1
	grumgut.size = 1.2
	grumgut.reach = 44.0
	grumgut.front_pad = 3.0
	grumgut.skills = {"sol": 15, "crush": 0}
	grumgut.def = 4
	grumgut.eva = -11
	var varg := _make("VARG", "FALCHION", 33, 16, 84, 12, x, fc, Color(1.0, 0.65, 0.45), {
		"hair": Color("#1c1818"), "skin": Color("#dc9c70"), "skin2": Color("#b07450"), "ear": Color("#b85c4c"), "arm": Color("#5c3430"), "arm2": Color("#44262a"), "tunic": Color("#5c3430"), "tunic2": Color("#44262a"), "coat": Color("#b02c2c"),
		"cloak": Color("#6c2028"), "hide": Color("#8c6c4c"), "pants": Color("#4c4038"), "boots": Color("#382820"), "belt": Color("#382820"), "iron": Color("#707884"), "bone": Color("#f8f0d8"), "grip": Color("#382820"), "gold": Color("#d09c40"),
		"blade": Color("#b4bcc8"), "blade_hi": Color("#ffffff"), "band": Color("#b02c2c"), "eye": Color("#ffdc3c")})
	varg.weapon_type = "sword"
	varg.hobgoblin = true
	varg.long_hair = false
	varg.cape = false
	varg.bulk = 0.6
	varg.reach = 35.0
	varg.skills = {"parry": 15, "pursuit": 0, "equality": 10}
	varg.def = 5
	varg.eva = 4
	var mariposa := _make("MARIPOSA", "MOONWINGS", 27, 14, 79, 11, x, fc, Color(0.6, 0.75, 1.0), {
		"hair": Color("#ffc870"), "hair2": Color("#fff0b8"), "skin": Color("#fce0d0"), "skin2": Color("#e4bcb4"), "arm": Color("#fce0d0"), "arm2": Color("#e4bcb4"), "tunic": Color("#b888e0"), "tunic2": Color("#9468c0"), "coat": Color("#b888e0"),
		"gown": Color("#fbf0ff"), "gown2": Color("#d4b8ec"), "pants": Color("#fbf0ff"), "boots": Color("#d4b8ec"), "belt": Color("#f0c850"), "wing": Color("#4c9cf4"), "wing2": Color("#6c74ec"), "wingrim": Color("#241c5c"), "wingpip": Color("#f4fbff"),
		"glow": Color("#a4e8ff"), "blush": Color("#e0607c"), "gold": Color("#f8cc50"), "grip": Color("#b888e0"), "blade": Color("#a4e8ff"), "blade_hi": Color("#ffffff"), "band": Color("#f8cc50"), "eye": Color("#2c2c8c")})
	mariposa.weapon_type = "tome"
	mariposa.fairylady = true
	mariposa.spells = ["moonwing", "petalgale"]
	mariposa.long_hair = false
	mariposa.cape = false
	mariposa.bulk = -0.2
	mariposa.hover = 3.0
	mariposa.skills = {"reflect": 10, "poise": 0, "hex": 10, "dread": 0, "nox": 15}
	mariposa.def = 2
	mariposa.eva = 10
	var urgash := _make("URGASH", "BLACK IRON AXE", 38, 20, 61, 12, x, fc, Color(1.0, 0.6, 0.45), {
		"hair": Color("#1c181c"), "skin": Color("#6c9c4c"), "skin2": Color("#4c7438"), "arm": Color("#6c9c4c"), "arm2": Color("#4c7438"), "tunic": Color("#6c9c4c"), "tunic2": Color("#4c7438"), "coat": Color("#7c4c34"), "fur": Color("#8c8480"),
		"pants": Color("#4c4038"), "boots": Color("#3c2c24"), "belt": Color("#3c2820"), "iron": Color("#585c68"), "bone": Color("#f4ecd0"), "paint": Color("#d83c30"), "grip": Color("#6c4830"), "gold": Color("#d8a040"), "blade": Color("#4c505c"),
		"blade_hi": Color("#e4ecf4"), "band": Color("#d83c30"), "eye": Color("#ffd040")})
	urgash.weapon_type = "axe"
	urgash.orc = true
	urgash.long_hair = false
	urgash.cape = false
	urgash.bulk = 1.2
	urgash.size = 1.14
	urgash.reach = 38.0
	urgash.skills = {"terra": 15, "wrath": 0}
	urgash.def = 5
	urgash.eva = -2
	var bai := _make("LORD BAI", "GRAVE NAILS", 36, 16, 80, 10, x, fc, Color(0.55, 1.0, 0.85), {
		"hair": Color("#1c1c28"), "skin": Color("#a4c8bc"), "skin2": Color("#7098a0"), "arm": Color("#283c78"), "arm2": Color("#1c2c5c"), "tunic": Color("#283c78"), "tunic2": Color("#1c2c5c"), "coat": Color("#283c78"), "robe2": Color("#3c5ca4"),
		"wave": Color("#8cd0e8"), "cuff": Color("#d8e4f0"), "shirt": Color("#f4f4f4"), "badge": Color("#b02c34"), "pants": Color("#1c2c5c"), "boots": Color("#20202c"), "belt": Color("#1c2c5c"), "tassel": Color("#d83434"), "plume": Color("#4ca484"),
		"hatbrim": Color("#24202c"), "finial": Color("#e84848"), "paper": Color("#ffe05c"), "ink": Color("#c42020"), "nail": Color("#e8e4b8"), "bone": Color("#fcfcf0"), "gold": Color("#e8b840"), "grip": Color("#1c2c5c"), "blade": Color("#d8e4f0"),
		"blade_hi": Color("#ffffff"), "band": Color("#d83434"), "eye": Color("#f4f4d0")})
	bai.weapon_type = "fist"
	bai.jiangshi = true
	bai.long_hair = false
	bai.cape = false
	bai.bulk = 0.2
	bai.reach = 30.0
	bai.skills = {"absorb": 12, "leech": 0}
	bai.def = 6
	bai.eva = -3
	var toggle := _make("TOGGLE", "DRILL ARM", 36, 17, 78, 9, x, fc, Color(1.0, 0.55, 0.85), {
		"hair": Color("#f078a8"), "skin": Color("#fcd0b0"), "nose": Color("#f09480"), "arm": Color("#4c8c5c"), "arm2": Color("#3c6c4c"), "tunic": Color("#4c8c5c"), "tunic2": Color("#3c6c4c"), "coat": Color("#4c8c5c"), "pants": Color("#4c4c5c"),
		"boots": Color("#3c3038"), "belt": Color("#6c4430"), "hat": Color("#e0a430"), "lens": Color("#a4f0ff"), "tassel": Color("#e04848"), "hull": Color("#3c74c4"), "hull2": Color("#2c4c90"), "stripe": Color("#f8cc3c"), "brass": Color("#d89c40"),
		"iron": Color("#707888"), "glow": Color("#ff70cc"), "glass": Color("#c8f0ff"), "gold": Color("#d89c40"), "grip": Color("#5c6478"), "blade": Color("#c4ccd8"), "blade_hi": Color("#ffffff"), "band": Color("#e04848"), "eye": Color("#201828")})
	toggle.weapon_type = "fist"
	toggle.gnomemech = true
	toggle.armored = true
	toggle.long_hair = false
	toggle.cape = false
	toggle.reach = 44.0
	toggle.front_pad = 8.0
	toggle.skills = {"meteor": 12, "impact": 0, "lock-in": 0}
	toggle.def = 7
	toggle.eva = -7
	var shenlong := _make("SHENLONG", "FANGS", 48, 18, 78, 12, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#d8342c"), "skin": Color("#f0b430"), "tunic": Color("#f0b430"), "tunic2": Color("#b87818"), "coat": Color("#f0b430"), "pants": Color("#b87818"), "boots": Color("#b87818"), "belt": Color("#b87818"), "blade": Color("#fff8e4"), "blade_hi": Color("#ffffff"), "gold": Color("#ffe070"), "grip": Color("#b87818"), "band": Color("#d8342c"), "eye": Color("#1c1010"), "horse": Color("#f0b430"), "horse2": Color("#b06c18"), "belly": Color("#fff0c0"), "mane": Color("#d8342c"), "horn": Color("#f4e8cc"), "claw": Color("#fff8e4"), "whisker": Color("#fff4c8"), "pearl": Color("#dcf0ff"), "glow": Color("#ff9c50")})
	shenlong.weapon_type = "fang"
	shenlong.dragon = true
	shenlong.wyrm = true
	shenlong.reach = 50.0
	shenlong.front_pad = 16.0
	shenlong.skills = {"aether": 12, "favor": 0}
	shenlong.def = 4
	shenlong.eva = 2
	var dovre := _make("DOVRE", "TUSKS", 58, 17, 70, 7, x, fc, Color(0.7, 0.95, 0.6), {
		"hair": Color("#88a838"), "skin": Color("#8c9c98"), "skin2": Color("#647470"), "arm": Color("#8c9c98"), "arm2": Color("#647470"), "tunic": Color("#8c9c98"), "tunic2": Color("#647470"), "gut": Color("#b4c0b0"), "nose": Color("#b48c80"), "coat": Color("#70482c"), "pants": Color("#647470"), "boots": Color("#647470"), "belt": Color("#483428"), "fir": Color("#2c6c44"), "cap": Color("#d0442c"), "bone": Color("#f0e8cc"), "tusk": Color("#fff4d4"), "gold": Color("#d8a848"), "grip": Color("#483428"), "blade": Color("#fff4d4"), "blade_hi": Color("#ffffff"), "band": Color("#70482c"), "eye": Color("#ffdc40")})
	dovre.weapon_type = "horn"
	dovre.troll = true
	dovre.long_hair = false
	dovre.cape = false
	dovre.bulk = 2.2
	dovre.size = 1.24
	dovre.reach = 40.0
	dovre.front_pad = 5.0
	dovre.skills = {"rally": 0, "topple": 12}
	dovre.def = 3
	dovre.eva = -12
	var shale := _make("SHALE", "CRYSTAL KATARS", 28, 15, 89, 17, x, fc, Color(0.45, 1.0, 0.9), {
		"hair": Color("#2c2024"), "hair2": Color("#5c4440"), "skin": Color("#cc9460"), "arm": Color("#cc9460"), "arm2": Color("#a87448"), "tunic": Color("#74503c"), "tunic2": Color("#583a2c"), "coat": Color("#74503c"), "mantle": Color("#4c3848"), "rib": Color("#846478"), "wrap": Color("#dcc8a0"), "ochre": Color("#dc5428"), "pants": Color("#cc9460"), "boots": Color("#583a2c"), "belt": Color("#3c2820"), "bone": Color("#f4ecd4"), "gold": Color("#dc9c40"), "grip": Color("#f4ecd4"), "blade": Color("#60e4d4"), "blade2": Color("#2ca8b0"), "blade_hi": Color("#f0fffc"), "glow": Color("#70fff0"), "band": Color("#dc5428"), "eye": Color("#083c40")})
	shale.weapon_type = "katar"
	shale.katar = true
	shale.caveelf = true
	shale.long_hair = false
	shale.cape = false
	shale.bulk = 0.0
	shale.size = 0.91
	shale.reach = 29.0
	shale.skills = {"again": 22, "sidestep": 15, "lock-in": 0, "riposte": 10}
	shale.def = 3
	shale.eva = 13
	var holly := _make("HOLLY", "CANDY SLING", 27, 15, 88, 13, x, fc, Color(1.0, 0.45, 0.4), {
		"hair": Color("#e8702c"), "skin": Color("#fce8dc"), "arm": Color("#2c9c48"), "arm2": Color("#207838"), "tunic": Color("#2c9c48"), "tunic2": Color("#207838"), "coat": Color("#2c9c48"), "pants": Color("#f4f4f4"), "boots": Color("#1c5c30"), "belt": Color("#2c2028"), "fur": Color("#fbfbff"), "red": Color("#e03038"), "sack": Color("#a4703c"), "blush": Color("#ff9c90"), "cord": Color("#fbfbff"), "stone": Color("#e03038"), "fleece": Color("#fbfbff"), "gold": Color("#ffd04c"), "grip": Color("#2c2028"), "blade": Color("#f4f4ff"), "blade_hi": Color("#ffffff"), "band": Color("#e03038"), "eye": Color("#1c6c3c")})
	holly.weapon_type = "bow"
	holly.slinger = true
	holly.holidayelf = true
	holly.long_hair = false
	holly.cape = false
	holly.bulk = 0.1
	holly.size = 0.91
	holly.skills = {"cancel": 15, "miracle": 15, "bravado": 0, "freeze": 12}
	holly.def = 2
	holly.eva = 14
	var zola := _make("ZOLA", "KPINGA", 33, 17, 82, 12, x, fc, Color(1.0, 0.95, 0.85), {
		"hair": Color("#18141c"), "skin": Color("#7c4a30"), "arm": Color("#7c4a30"), "arm2": Color("#5e3624"), "tunic": Color("#e0482c"), "tunic2": Color("#a82c28"), "coat": Color("#e89c2c"), "cloak": Color("#d83428"), "pants": Color("#7c4a30"), "boots": Color("#5a3420"), "belt": Color("#5a3420"), "bead": Color("#2cb8b4"), "bone": Color("#f8f4ec"), "gold": Color("#f4c840"), "grip": Color("#6c4428"), "blade": Color("#c0c8d4"), "blade_hi": Color("#ffffff"), "band": Color("#2cb8b4"), "eye": Color("#100808"), "horse": Color("#f8f6f2"), "horse2": Color("#c4c0c8"), "mane": Color("#201c28")})
	zola.weapon_type = "axe"
	zola.zebrarider = true
	zola.mounted = true
	zola.long_hair = false
	zola.cape = false
	zola.bulk = 0.1
	zola.reach = 47.0
	zola.front_pad = 12.0
	zola.skills = {"sidestep": 15, "again": 15}
	zola.def = 4
	zola.eva = 5
	var rowan := _make("SIR ROWAN", "HORNET STING", 29, 15, 88, 14, x, fc, Color(0.55, 1.0, 0.75), {
		"hair": Color("#f0dca0"), "skin": Color("#fce0c8"), "arm": Color("#1c7c5c"), "arm2": Color("#145848"), "tunic": Color("#1c7c5c"), "tunic2": Color("#145848"), "coat": Color("#1c7c5c"), "shell": Color("#24a070"), "shell2": Color("#166050"), "shell_hi": Color("#b0ffb8"), "leaf": Color("#6c3c94"), "horn": Color("#54282c"), "horn_hi": Color("#b46c50"), "wing": Color("#dcfff4"), "glow": Color("#fff4a0"), "pants": Color("#145848"), "boots": Color("#54282c"), "belt": Color("#e8c048"), "gold": Color("#f0c850"), "grip": Color("#54282c"), "blade": Color("#f8c848"), "blade_hi": Color("#fffce8"), "band": Color("#6c3c94"), "eye": Color("#2c1858")})
	rowan.weapon_type = "rapier"
	rowan.fairyknight = true
	rowan.long_hair = false
	rowan.cape = false
	rowan.bulk = 0.2
	rowan.size = 0.94
	rowan.reach = 36.0
	rowan.skills = {"parry": 20, "grace": 0}
	rowan.def = 5
	rowan.eva = 9
	var motley := _make("MOTLEY", "SPARE HANDS", 70, 16, 72, 6, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#2c2430"), "skin": Color("#8cac74"), "skin2": Color("#9c7498"), "skin3": Color("#dcc8a0"), "skin4": Color("#88604c"), "arm": Color("#9c7498"), "arm2": Color("#88604c"), "tunic": Color("#8cac74"), "tunic2": Color("#6c8858"), "coat": Color("#8cac74"), "pants": Color("#6c5044"), "pants2": Color("#4c5470"), "boots": Color("#3c302c"), "belt": Color("#3c302c"), "wrap": Color("#8cac74"), "rope": Color("#d0b078"), "stitch": Color("#2c1824"), "meat": Color("#b03c48"), "bone": Color("#f4ecd4"), "glow": Color("#a0ff60"), "gold": Color("#d0b078"), "grip": Color("#88604c"), "blade": Color("#f4ecd4"), "blade_hi": Color("#ffffff"), "band": Color("#6c5044"), "eye": Color("#c8ff50")})
	motley.weapon_type = "fist"
	motley.abomination = true
	motley.long_hair = false
	motley.cape = false
	motley.bulk = 1.8
	motley.size = 1.22
	motley.reach = 32.0
	motley.front_pad = 4.0
	motley.skills = {"again": 12, "spite": 20, "grudge": 10}
	motley.def = 1
	motley.eva = -13
	var skarga := _make("SKARGA", "TUSK BOW", 33, 20, 76, 12, x, fc, Color(0.75, 1.0, 0.55), {
		"hair": Color("#b8382c"), "skin": Color("#98ac54"), "skin2": Color("#6c8040"), "arm": Color("#98ac54"), "arm2": Color("#6c8040"), "tunic": Color("#98ac54"), "tunic2": Color("#6c8040"), "coat": Color("#6c4430"), "cloth": Color("#2c6c7c"), "fur": Color("#d4c4a4"), "quiver": Color("#543424"), "fletch": Color("#28242c"), "pants": Color("#98ac54"), "boots": Color("#4c3428"), "belt": Color("#3c2820"), "iron": Color("#687080"), "bone": Color("#f4ecd4"), "tusk": Color("#f8f0d4"), "rust": Color("#b05834"), "paint": Color("#f8f4ec"), "grip": Color("#74482c"), "gold": Color("#d8a040"), "blade": Color("#a8b0bc"), "blade_hi": Color("#ffffff"), "band": Color("#b8382c"), "eye": Color("#e08c18")})
	skarga.weapon_type = "bow"
	skarga.orcarcher = true
	skarga.long_hair = false
	skarga.cape = false
	skarga.bulk = 0.6
	skarga.size = 1.1
	skarga.skills = {"luna": 18, "headshot": 8}
	skarga.def = 4
	skarga.eva = 1
	var amos := _make("AMOS", "COACH GUN", 34, 17, 80, 12, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#b8b4ac"), "skin": Color("#d89c74"), "tunic": Color("#e4ded0"), "tunic2": Color("#bcb4a4"),
		"coat": Color("#2c2a30"), "pants": Color("#57504a"), "boots": Color("#42281a"), "belt": Color("#6a4224"),
		"blade": Color("#d0d6de"), "blade_hi": Color("#ffffff"), "gold": Color("#f0c440"), "grip": Color("#8a5428"),
		"band": Color("#8a2a22"), "helm": Color("#26232a"), "vest": Color("#6a4a30"), "barrel": Color("#69727e"),
		"eye": Color("#100808"), "arm": Color("#2c2a30"), "arm2": Color("#1e1c22")})
	amos.weapon_type = "bow"
	amos.sheriff = true
	amos.long_hair = false
	amos.cape = false
	amos.bulk = 1.1
	amos.skills = {"vantage": 0, "resolve": 0, "cancel": 15}
	amos.def = 5
	amos.eva = 1
	var jacques := _make("JACQUES", "FELLING AXE", 39, 18, 76, 10, x, fc, Color(1.0, 0.6, 0.4), {
		"hair": Color("#a8521f"), "hair2": Color("#7c3814"), "skin": Color("#e8b08a"), "tunic": Color("#cc2f2a"), "tunic2": Color("#8f1f20"),
		"coat": Color("#cc2f2a"), "check": Color("#2a1618"), "pants": Color("#3f5c8c"), "boots": Color("#a06a34"), "belt": Color("#4a2f1c"),
		"brace": Color("#e0c48a"), "cap": Color("#1f6f5c"), "cap2": Color("#2f947a"), "gold": Color("#e0b850"),
		"grip": Color("#d8a860"), "blade": Color("#c4ced8"), "blade_hi": Color("#ffffff"), "poll": Color("#b02c28"),
		"band": Color("#2f947a"), "eye": Color("#100808")})
	jacques.weapon_type = "axe"
	jacques.lumberjack = true
	jacques.long_hair = false
	jacques.cape = false
	jacques.bulk = 1.3
	jacques.size = 1.05
	jacques.reach = 40.0
	jacques.skills = {"topple": 20, "momentum": 0}
	jacques.def = 4
	jacques.eva = -2
	var alfie := _make("ALFIE", "BRASS KNUCKLES", 35, 16, 84, 14, x, fc, Color(1.0, 0.8, 0.35), {
		"hair": Color("#4a2c1c"), "skin": Color("#e6b08c"), "stubble": Color("#b98a72"), "tunic": Color("#ece4d4"), "tunic2": Color("#bfb5a2"),
		"coat": Color("#4f5a3c"), "vest": Color("#4f5a3c"), "pants": Color("#564a44"), "boots": Color("#2e1e18"), "belt": Color("#2a1c16"),
		"cap": Color("#7c6a52"), "cap2": Color("#544636"), "brass": Color("#f0b830"), "brass_hi": Color("#fff6c0"), "wrap": Color("#f0b830"),
		"gold": Color("#f0c850"), "grip": Color("#8a5a30"), "blade": Color("#f0b830"), "blade_hi": Color("#fff6c0"),
		"band": Color("#c8302c"), "eye": Color("#100808")})
	alfie.weapon_type = "fist"
	alfie.knuckleduster = true
	alfie.long_hair = false
	alfie.cape = false
	alfie.bulk = 1.0
	alfie.reach = 28.0
	alfie.skills = {"grit": 0, "disarm": 15}
	alfie.def = 3
	alfie.eva = 5
	var prokop := _make("PROKOP", "WAR FLAIL", 35, 17, 80, 10, x, fc, Color(1.0, 0.45, 0.4), {
		"hair": Color("#8a5a2c"), "skin": Color("#dca482"), "tunic": Color("#cdb98c"), "tunic2": Color("#97835a"),
		"coat": Color("#2c2832"), "pants": Color("#6a5a48"), "boots": Color("#4a3020"), "wrap": Color("#a89a7c"), "belt": Color("#6e4526"),
		"helm": Color("#a4b0bc"), "mail": Color("#727c88"), "iron": Color("#59626e"), "blade": Color("#c8d0da"), "blade_hi": Color("#ffffff"),
		"gold": Color("#e8c050"), "grip": Color("#b8854a"), "grip2": Color("#8a5c30"), "band": Color("#e23a30"), "eye": Color("#100808")})
	prokop.weapon_type = "flail"
	prokop.hussite = true
	prokop.long_hair = false
	prokop.cape = false
	prokop.bulk = 0.9
	prokop.reach = 38.0
	prokop.skills = {"topple": 20, "dread": 0, "pendulum": 0}
	prokop.def = 6
	prokop.eva = 0
	var niketas := _make("NIKETAS", "KONTOS", 36, 17, 77, 8, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#2a1c14"), "skin": Color("#d8a27c"), "tunic": Color("#b8a272"), "tunic2": Color("#6f6248"), "arm": Color("#6f6248"), "arm2": Color("#57503e"),
		"coat": Color("#8e1f3a"), "cloak": Color("#b02440"), "scale": Color("#c4ab74"), "scale2": Color("#77684c"), "plate": Color("#c2c8d0"),
		"pants": Color("#77684c"), "boots": Color("#5a3a22"), "belt": Color("#7a4a22"), "band": Color("#b02440"), "gold": Color("#f4cc58"),
		"grip": Color("#7a4c28"), "blade": Color("#dde3ea"), "blade_hi": Color("#fffbe8"), "horse": Color("#3c2a22"), "horse2": Color("#281b17"),
		"mane": Color("#18100e"), "eye": Color("#100808")})
	niketas.weapon_type = "spear"
	niketas.mounted = true
	niketas.cataphract = true
	niketas.long_hair = false
	niketas.cape = false
	niketas.bulk = 0.8
	niketas.reach = 54.0
	niketas.front_pad = 12.0
	niketas.skills = {"poise": 0, "momentum": 0}
	niketas.def = 8
	niketas.eva = -6
	var siku := _make("SIKU", "TOGGLE HARPOON", 31, 16, 87, 14, x, fc, Color(0.7, 0.92, 1.0), {
		"hair": Color("#1c1418"), "skin": Color("#cc9068"), "tunic": Color("#92623c"), "tunic2": Color("#6c4529"), "trim": Color("#efe4cc"),
		"coat": Color("#92623c"), "pants": Color("#4e453f"), "boots": Color("#8a93a0"), "belt": Color("#4a3020"), "ruff": Color("#b5a795"),
		"bone": Color("#fff6dc"), "rope": Color("#d8c8a0"), "gold": Color("#e0c070"), "grip": Color("#a87848"), "blade": Color("#cfdde8"),
		"blade_hi": Color("#ffffff"), "band": Color("#c8403a"), "eye": Color("#4a1c18")})
	siku.weapon_type = "spear"
	siku.inuit = true
	siku.long_hair = false
	siku.cape = false
	siku.bulk = 0.6
	siku.reach = 42.0
	siku.skills = {"deadeye": 15, "cancel": 12, "freeze":16}
	siku.def = 3
	siku.eva = 8
	var ryusei := _make("RYUSEI", "HENSHIN GLOVES", 34, 14, 86, 14, x, fc, Color(0.55, 1.0, 0.6), {
		"hair": Color("#1a1a22"), "skin": Color("#e0b088"), "tunic": Color("#23243a"), "tunic2": Color("#17182a"), "coat": Color("#23243a"),
		"arm": Color("#23243a"), "arm2": Color("#17182a"), "pants": Color("#23243a"), "boots": Color("#e8ecf2"), "belt": Color("#c8d0dc"),
		"plate": Color("#d8283a"), "helm": Color("#d8283a"), "visor": Color("#40e070"), "glove": Color("#dfe6ee"), "glow": Color("#70ffd0"),
		"gem": Color("#ff5040"), "scarf": Color("#e8303c"), "gold": Color("#f4c440"), "grip": Color("#17182a"), "blade": Color("#dfe6ee"),
		"blade_hi": Color("#ffffff"), "band": Color("#e8303c"), "wrap": Color("#dfe6ee"), "eye": Color("#100808")})
	ryusei.weapon_type = "fist"
	ryusei.henshin = true
	ryusei.long_hair = false
	ryusei.cape = false
	ryusei.bulk = 0.8
	ryusei.reach = 28.0
	ryusei.skills = {"momentum": 0, "resolve": 0}
	ryusei.def = 5
	ryusei.eva = 8
	var momoko := _make("MOMOKO", "HENSHIN GLOVES", 34, 13, 90, 18, x, fc, Color(1.0, 0.55, 0.8), {
		"hair": Color("#241828"), "skin": Color("#f2dcd4"), "tunic": Color("#38203a"), "tunic2": Color("#261528"), "coat": Color("#38203a"),
		"arm": Color("#38203a"), "arm2": Color("#261528"), "pants": Color("#38203a"), "boots": Color("#f4eef4"), "belt": Color("#f0d8e8"),
		"plate": Color("#ec4899"), "helm": Color("#ec4899"), "visor": Color("#67e8f9"), "glove": Color("#f7eef4"), "glow": Color("#fbcfe8"),
		"gem": Color("#ff85c0"), "scarf": Color("#f472b6"), "gold": Color("#f8d568"), "grip": Color("#261528"), "blade": Color("#f4eef4"),
		"blade_hi": Color("#ffffff"), "band": Color("#f472b6"), "wrap": Color("#f7eef4"), "eye": Color("#1a1020")})
	momoko.weapon_type = "fist"
	momoko.henshin = true
	momoko.long_hair = false
	momoko.cape = false
	momoko.bulk = 0.7
	momoko.reach = 28.0
	momoko.def = 5
	momoko.eva = 12
	momoko.skills = {"again": 25, "sol": 15, "miracle": 20, "hype": 20}
	var pierrot := _make("PIERROT", "THIN AIR", 30, 11, 86, 12, x, fc, Color(1.0, 1.0, 1.0), {
		"hair": Color("#1a1418"), "skin": Color("#f4f0ea"), "face": Color("#f6f4f0"), "tunic": Color("#f0ece4"), "tunic2": Color("#22202a"),
		"coat": Color("#22202a"), "arm": Color("#f0ece4"), "arm2": Color("#d8d2c8"), "pants": Color("#22202a"), "boots": Color("#141218"),
		"belt": Color("#22202a"), "brace": Color("#141218"), "cap": Color("#18161c"), "band": Color("#d82838"), "glove": Color("#ffffff"),
		"lip": Color("#d82838"), "gold": Color("#e0c050"), "grip": Color("#22202a"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"wrap": Color("#ffffff"), "eye": Color("#100808")})
	pierrot.weapon_type = "magic"
	pierrot.mime = true
	pierrot.long_hair = false
	pierrot.cape = false
	pierrot.bulk = 0.4
	pierrot.reach = 28.0
	pierrot.skills = {"reflect": 12, "aegis": 12, "bravado": 0}
	pierrot.def = 3
	pierrot.eva = 10
	var frank := _make("FRANK", "BARE HANDS", 66, 18, 80, 6, x, fc, Color(0.6, 1.0, 0.6), {
		"hair": Color("#14161a"), "skin": Color("#8cae7a"), "arm": Color("#2a2a32"), "arm2": Color("#1e1e26"), "tunic": Color("#e8e6dc"),
		"tunic2": Color("#c8c6bc"), "coat": Color("#2a2a32"), "suit": Color("#2a2a32"), "suit2": Color("#141418"), "pants": Color("#2a2a32"),
		"boots": Color("#121214"), "belt": Color("#141418"), "band": Color("#6a1a24"), "bolt": Color("#8a929c"), "scar": Color("#2a3426"),
		"gold": Color("#8a929c"), "grip": Color("#141418"), "blade": Color("#8cae7a"), "blade_hi": Color("#c8dcbc"), "wrap": Color("#8cae7a"),
		"eye": Color("#e8e070")})
	frank.weapon_type = "fist"
	frank.frankenstein = true
	frank.long_hair = false
	frank.cape = false
	frank.size = 1.18
	frank.bulk = 1.5
	frank.reach = 30.0
	frank.front_pad = 2.0
	frank.skills = {"endure": 0, "rally": 0}
	frank.def = 0
	frank.eva = -8
	var scuttle := _make("SCUTTLE", "GREAT CLAW", 45, 16, 69, 10, x, fc, Color(1.0, 0.5, 0.35), {
		"hair": Color("#4a1410"), "skin": Color("#c8442c"), "tunic": Color("#c8442c"), "tunic2": Color("#8c2a20"), "coat": Color("#c8442c"), "pants": Color("#8c2a20"), "boots": Color("#8c2a20"), "belt": Color("#8c2a20"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#8c2a20"), "band": Color("#c8442c"), "eye": Color("#181010"), "horse": Color("#c8442c"), "horse2": Color("#8c2a20"), "belly": Color("#f0d0a0"), "mane": Color("#4a1410"), "shell": Color("#d8502c"), "shell2": Color("#98301c"), "claw": Color("#e8643c")})
	scuttle.weapon_type = "claw"
	scuttle.wolf = true
	scuttle.crab = true
	scuttle.long_hair = false
	scuttle.cape = false
	scuttle.size = 1.1
	scuttle.reach = 70.0
	scuttle.front_pad = 24.0
	scuttle.skills = {"aegis": 15, "counter": 12}
	scuttle.def = 8
	scuttle.eva = -10
	var trigg := _make("TRIGG", "THREE HORNS", 44, 18, 76, 9, x, fc, Color(0.85, 0.95, 0.55), {
		"hair": Color("#343820"), "skin": Color("#7c8450"), "tunic": Color("#7c8450"), "tunic2": Color("#586038"), "coat": Color("#7c8450"), "pants": Color("#586038"), "boots": Color("#586038"), "belt": Color("#586038"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#586038"), "band": Color("#7c8450"), "eye": Color("#f0b830"), "horse": Color("#7c8450"), "horse2": Color("#586038"), "belly": Color("#d8cc98"), "mane": Color("#343820"), "horn": Color("#f4e8c8"), "frill": Color("#a09050"), "flush": Color("#d8301c")})
	trigg.weapon_type = "horn"
	trigg.wolf = true
	trigg.triceratops = true
	trigg.long_hair = false
	trigg.cape = false
	trigg.size = 1.15
	trigg.reach = 56.0
	trigg.front_pad = 26.0
	trigg.skills = {"momentum": 0, "aegis": 10}
	trigg.def = 6
	trigg.eva = -10
	var brimstone := _make("BRIMSTONE", "THREE MAWS", 36, 17, 84, 12, x, fc, Color(1.0, 0.4, 0.25), {
		"hair": Color("#100a10"), "skin": Color("#3a3038"), "tunic": Color("#3a3038"), "tunic2": Color("#221a22"), "coat": Color("#3a3038"), "pants": Color("#221a22"), "boots": Color("#221a22"), "belt": Color("#221a22"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "gold": Color("#e0b040"), "grip": Color("#221a22"), "band": Color("#3a3038"), "eye": Color("#ff5020"), "horse": Color("#3a3038"), "horse2": Color("#221a22"), "belly": Color("#6a4a48"), "mane": Color("#100a10"), "collar": Color("#9a2c28"), "fire": Color("#ff8c28")})
	brimstone.weapon_type = "fang"
	brimstone.wolf = true
	brimstone.cerberus = true
	brimstone.long_hair = false
	brimstone.cape = false
	brimstone.size = 1.2
	brimstone.reach = 50.0
	brimstone.front_pad = 20.0
	brimstone.skills = {"echo": 0, "triforce": 12, "leech": 0}
	brimstone.def = 4
	brimstone.eva = 4
	var hrimm := _make("HRIMM", "ICE CLUB", 54, 18, 69, 8, x, fc, Color(0.6, 0.9, 1.0), {
		"hair": Color("#c4e0f8"), "skin": Color("#5c8cc0"), "skin2": Color("#3c6090"), "arm": Color("#5c8cc0"), "arm2": Color("#466c98"), "tunic": Color("#6c9cc8"), "tunic2": Color("#466c98"), "gut": Color("#a8d0e8"), "nose": Color("#5478b0"), "coat": Color("#b8c0d0"), "pants": Color("#466c98"), "boots": Color("#466c98"), "belt": Color("#3c3448"), "bone": Color("#f0f0e8"), "tusk": Color("#f4f8ff"), "gold": Color("#a8c0d8"), "grip": Color("#4c3828"), "wood": Color("#6c5038"), "ice": Color("#a8e4fc"), "ice2": Color("#d8f6ff"), "blade": Color("#d8f6ff"), "blade_hi": Color("#ffffff"), "band": Color("#8894a8"), "eye": Color("#f8fcff")})
	hrimm.weapon_type = "axe"
	hrimm.troll = true
	hrimm.frosttroll = true
	hrimm.long_hair = false
	hrimm.cape = false
	hrimm.bulk = 2.2
	hrimm.size = 1.24
	hrimm.reach = 40.0
	hrimm.front_pad = 5.0
	hrimm.skills = {"rally": 0, "freeze": 12}
	hrimm.def = 4
	hrimm.eva = -10
	var raizan := _make("RAIZAN", "OPEN PALMS", 46, 16, 76, 8, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#1a1620"), "skin": Color("#e8b48c"), "tunic": Color("#e8b48c"), "tunic2": Color("#c08a64"), "belt": Color("#5a2f8a"), "gold": Color("#e8c860"),
		"band": Color("#5a2f8a"), "pants": Color("#e8b48c"), "boots": Color("#e8b48c"), "grip": Color("#5a2f8a"), "blade": Color("#d0d8e0"), "wrap": Color("#e8b48c"),
		"blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#e8b48c")})
	raizan.weapon_type = "fist"
	raizan.long_hair = false
	raizan.cape = false
	raizan.bulk = 2.8
	raizan.size = 1.12
	raizan.reach = 32.0
	raizan.front_pad = 4.0
	raizan.skills = {"impact": 0, "grit": 0, "poise": 0}
	raizan.def = 5
	raizan.eva = -8
	var platokles := _make("PLATOKLES", "PANKRATION", 36, 18, 82, 10, x, fc, Color(1.0, 0.95, 0.7), {
		"hair": Color("#eeeae2"), "hair2": Color("#c2bcb4"), "skin": Color("#d09a70"), "tunic": Color("#f2ede0"), "tunic2": Color("#c4bca8"), "belt": Color("#d0a840"),
		"gold": Color("#d8b048"), "band": Color("#3a68b8"), "leaf": Color("#5a9a3c"), "pants": Color("#f2ede0"), "boots": Color("#7a4a28"), "grip": Color("#d0a840"),
		"blade": Color("#d0d8e0"), "wrap": Color("#d09a70"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#f2ede0")})
	platokles.weapon_type = "fist"
	platokles.long_hair = false
	platokles.cape = false
	platokles.bulk = 1.0
	platokles.size = 1.06
	platokles.reach = 28.0
	platokles.skills = {"veteran": 0, "topple": 15, "terra": 12, "crush": 0}
	platokles.def = 3
	platokles.eva = 2
	var jintao := _make("JIN TAO", "BARE HANDS", 29, 15, 92, 16, x, fc, Color(1.0, 0.9, 0.35), {
		"hair": Color("#a04a2a"), "hair2": Color("#5a2618"), "skin": Color("#e4b48c"), "tunic": Color("#f4c822"), "tunic2": Color("#c49414"), "stripe": Color("#1c1a20"),
		"belt": Color("#1c1a20"), "gold": Color("#f4c822"), "band": Color("#1c1a20"), "pants": Color("#f4c822"), "boots": Color("#f0ece0"), "grip": Color("#1c1a20"),
		"blade": Color("#d0d8e0"), "wrap": Color("#e4b48c"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#f4c822")})
	jintao.weapon_type = "fist"
	jintao.long_hair = false
	jintao.cape = false
	jintao.bulk = 0.3
	jintao.reach = 28.0
	jintao.skills = {"vantage": 0, "riposte": 15, "cancel": 12}
	jintao.def = 2
	jintao.eva = 14
	var tsai := _make("OLD TSAI", "WINE GOURD", 30, 16, 80, 12, x, fc, Color(1.0, 0.75, 0.45), {
		"hair": Color("#e6e2dc"), "skin": Color("#dca47c"), "nose": Color("#e0503c"), "tunic": Color("#4a6a9a"), "tunic2": Color("#34507a"), "patch": Color("#8a7a52"),
		"belt": Color("#b08a4a"), "gourd": Color("#c8802e"), "gold": Color("#c8a050"), "band": Color("#c83428"), "pants": Color("#6a5a4a"), "boots": Color("#2e2428"),
		"grip": Color("#b08a4a"), "blade": Color("#d0d8e0"), "wrap": Color("#dca47c"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#4a6a9a")})
	tsai.weapon_type = "fist"
	tsai.long_hair = false
	tsai.cape = false
	tsai.bulk = 0.2
	tsai.size = 0.98
	tsai.reach = 28.0
	tsai.skills = {"sidestep": 15, "reversal": 15, "resolve": 0}
	tsai.def = 3
	tsai.eva = 8
	var xiaolan := _make("XIAO LAN", "IRON PALMS", 30, 15, 92, 14, x, fc, Color(0.5, 1.0, 0.75), {
		"hair": Color("#221a26"), "hair2": Color("#4a3a54"), "skin": Color("#f0c8a4"), "tunic": Color("#1f9a78"), "tunic2": Color("#16705a"), "cuff": Color("#f4f2ea"),
		"belt": Color("#c83040"), "gold": Color("#f0cc58"), "band": Color("#d8303c"), "pants": Color("#26222e"), "boots": Color("#18161c"), "grip": Color("#c83040"),
		"blade": Color("#d0d8e0"), "wrap": Color("#f0c8a4"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#1f9a78")})
	xiaolan.weapon_type = "fist"
	xiaolan.long_hair = false
	xiaolan.cape = false
	xiaolan.bulk = 0.0
	xiaolan.size = 0.98
	xiaolan.reach = 28.0
	xiaolan.skills = {"parry": 15, "astra": 12, "perfection": 0}
	xiaolan.def = 3
	xiaolan.eva = 12
	var kenta := _make("KENTA", "NUNCHAKU", 28, 16, 86, 16, x, fc, Color(0.85, 0.6, 1.0), {
		"hair": Color("#f2d868"), "skin": Color("#d89a6c"), "tunic": Color("#6a3a9a"), "tunic2": Color("#4c2874"), "wrap": Color("#ece6da"), "belt": Color("#1e1a24"),
		"gold": Color("#e0b848"), "band": Color("#d82c34"), "pants": Color("#6a3a9a"), "boots": Color("#2a2230"), "grip": Color("#8a4a22"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#6a3a9a")})
	kenta.weapon_type = "fist"
	kenta.long_hair = false
	kenta.cape = false
	kenta.bulk = 0.4
	kenta.reach = 30.0
	kenta.skills = {"again": 20, "pendulum": 0, "disarm": 10}
	kenta.def = 3
	kenta.eva = 12
	var sunhou := _make("SUN HOU", "WISHING STAFF", 34, 16, 86, 12, x, fc, Color(1.0, 0.8, 0.3), {
		"hair": Color("#d8902c"), "fur": Color("#dc9630"), "skin": Color("#f2cfa0"), "face": Color("#e0644a"), "tunic": Color("#e8b838"), "tunic2": Color("#a87420"),
		"pelt": Color("#f0a040"), "belt": Color("#c82c30"), "gold": Color("#ffe070"), "band": Color("#d42a34"), "plume": Color("#e84848"), "glow": Color("#fff2a0"),
		"staff": Color("#b02430"), "pants": Color("#b83038"), "boots": Color("#2a2028"), "grip": Color("#b02430"), "blade": Color("#d0d8e0"), "wrap": Color("#f2cfa0"),
		"blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#e8b838")})
	sunhou.weapon_type = "staff"
	sunhou.long_hair = false
	sunhou.cape = false
	sunhou.bulk = 0.3
	sunhou.size = 0.98
	sunhou.reach = 38.0
	sunhou.skills = {"miracle": 15, "topple": 15, "grit": 0, "sidestep": 12}
	sunhou.def = 4
	sunhou.eva = 10
	var sonny := _make("SONNY", "BOXING GLOVES", 34, 15, 86, 14, x, fc, Color(1.0, 0.5, 0.45), {
		"hair": Color("#17131a"), "skin": Color("#8a5636"), "tunic": Color("#8a5636"), "tunic2": Color("#6a3e26"), "glove": Color("#d8242c"), "glove_hi": Color("#ff8a80"),
		"belt": Color("#d8242c"), "gold": Color("#e8c050"), "band": Color("#d8242c"), "pants": Color("#f2f0ec"), "boots": Color("#f0ece4"), "grip": Color("#d8242c"),
		"blade": Color("#d0d8e0"), "wrap": Color("#8a5636"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#8a5636")})
	sonny.weapon_type = "fist"
	sonny.long_hair = false
	sonny.cape = false
	sonny.bulk = 0.6
	sonny.size = 1.04
	sonny.reach = 27.0
	sonny.skills = {"again": 15, "counter": 15, "endure": 0, "sidestep": 15}
	sonny.def = 3
	sonny.eva = 8
	var mrstone := _make("MR. STONE", "BARE HANDS", 36, 17, 82, 10, x, fc, Color(0.7, 0.8, 1.0), {
		"hair": Color("#3a2a22"), "skin": Color("#c89470"), "tunic": Color("#24242e"), "tunic2": Color("#4a4a5c"), "shirt": Color("#f2f2f4"), "tie": Color("#8a1c2a"),
		"glass": Color("#0c0c12"), "belt": Color("#14141a"), "gold": Color("#c8ccd4"), "band": Color("#8a1c2a"), "pants": Color("#24242e"), "boots": Color("#101014"),
		"grip": Color("#14141a"), "blade": Color("#d0d8e0"), "wrap": Color("#c89470"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#24242e")})
	mrstone.weapon_type = "fist"
	mrstone.long_hair = false
	mrstone.cape = false
	mrstone.bulk = 1.2
	mrstone.size = 1.15
	mrstone.reach = 30.0
	mrstone.skills = {"aegis": 15, "veteran": 0, "disarm": 12}
	mrstone.def = 5
	mrstone.eva = 0
	var valor := _make("VALOR", "MIGHTY FISTS", 36, 17, 84, 10, x, fc, Color(0.5, 0.75, 1.0), {
		"hair": Color("#4a2a1a"), "hair2": Color("#7a4a2c"), "skin": Color("#ecbc94"), "tunic": Color("#2a4cc0"), "tunic2": Color("#1c3488"), "cape": Color("#f0b428"),
		"cape2": Color("#b87c14"), "belt": Color("#f4c430"), "gold": Color("#f8cc3c"), "band": Color("#d42c38"), "pants": Color("#2a4cc0"), "boots": Color("#f0b428"),
		"grip": Color("#f4c430"), "blade": Color("#d0d8e0"), "wrap": Color("#ecbc94"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#2a4cc0")})
	valor.weapon_type = "fist"
	valor.long_hair = false
	valor.cape = false
	valor.bulk = 0.9
	valor.size = 1.08
	valor.reach = 29.0
	valor.skills = {"awe": 0, "aegis": 12, "meteor":15, "rally": 0}
	valor.def = 5
	valor.eva = 4
	var tomoe := _make("TOMOE", "NAMELESS BLADE", 30, 16, 90, 16, x, fc, Color(0.85, 0.75, 1.0), {
		"hair": Color("#d8d8e6"), "hair2": Color("#8a88a0"), "skin": Color("#f0ccac"), "tunic": Color("#f2ecdc"), "tunic2": Color("#cfc4ae"), "band": Color("#c02a40"), "belt": Color("#c02a40"), "pants": Color("#5a2f62"),
		"boots": Color("#e8e0d0"), "saya": Color("#2a1c28"), "grip": Color("#3a3050"), "gold": Color("#e0b850"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#f2ecdc"),
		"wrap": Color("#f0ccac")})
	tomoe.weapon_type = "katana"
	tomoe.long_hair = false
	tomoe.cape = false
	tomoe.bulk = 0.0
	tomoe.reach = 36.0
	tomoe.skills = {"astra": 15, "again": 12, "veteran": 0, "poise": 0}
	tomoe.def = 3
	tomoe.eva = 17
	var hujin := _make("HU JIN", "TIGER HOOKS", 33, 15, 86, 12, x, fc, Color(1.0, 0.7, 0.35), {
		"hair": Color("#1c161c"), "skin": Color("#d49a6a"), "tunic": Color("#d8742a"), "tunic2": Color("#a04f18"), "band": Color("#c8283a"), "belt": Color("#c8283a"), "pants": Color("#2c3a5a"), "boots": Color("#20202a"),
		"wrap": Color("#ece4d4"), "grip": Color("#8a2a2a"), "gold": Color("#f0c860"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#d8742a")})
	hujin.long_hair = false
	hujin.cape = false
	hujin.bulk = 0.8
	hujin.reach = 36.0
	hujin.skills = {"again": 20, "parry": 20, "disarm": 16}
	hujin.def = 4
	hujin.eva = 6
	var lianyu := _make("LIAN YU", "JADE JIAN", 27, 15, 92, 14, x, fc, Color(1.0, 0.75, 0.8), {
		"hair": Color("#1e1822"), "skin": Color("#f4d0b0"), "tunic": Color("#f6f2ee"), "tunic2": Color("#c4d4e4"), "band": Color("#d02c40"), "belt": Color("#d02c40"), "pants": Color("#dfe4ee"), "boots": Color("#f0ece4"),
		"straw": Color("#d8b468"), "straw2": Color("#9a7434"), "grip": Color("#3a8a6a"), "gold": Color("#e8c458"), "blade": Color("#d4ece4"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#f6f2ee"),
		"wrap": Color("#f4d0b0")})
	lianyu.weapon_type = "rapier"
	lianyu.long_hair = false
	lianyu.cape = false
	lianyu.bulk = 0.0
	lianyu.size = 0.98
	lianyu.reach = 37.0
	lianyu.skills = {"grace": 0, "sidestep": 15, "luna": 15}
	lianyu.def = 2
	lianyu.eva = 14
	var dariush := _make("DARIUSH", "SCIMITAR", 30, 16, 86, 14, x, fc, Color(0.75, 0.55, 1.0), {
		"hair": Color("#1e1618"), "skin": Color("#c48a5c"), "tunic": Color("#7a35a0"), "tunic2": Color("#58227a"), "band": Color("#d83440"), "belt": Color("#1fa39a"), "pants": Color("#f0ead8"), "boots": Color("#c8742a"),
		"cloth": Color("#f6f0e2"), "grip": Color("#6a3a1c"), "gold": Color("#f0c448"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#7a35a0"), "wrap": Color("#c48a5c")})
	dariush.long_hair = false
	dariush.cape = false
	dariush.bulk = 0.2
	dariush.reach = 36.0
	dariush.skills = {"vantage": 0, "sidestep": 15, "luck": 6}
	dariush.def = 2
	dariush.eva = 14
	var nakht := _make("NAKHT", "KHOPESH", 35, 16, 84, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#17141c"), "hair2": Color("#38344a"), "skin": Color("#a4683c"), "tunic": Color("#f4efe0"), "tunic2": Color("#d2c8ae"), "band": Color("#2a62b8"), "lapis": Color("#2458b0"), "belt": Color("#e4b440"),
		"pants": Color("#a4683c"), "boots": Color("#8a5a2c"), "hide": Color("#e8dcc4"), "hide2": Color("#7a4424"), "grip": Color("#4a2c1a"), "gold": Color("#ecbc3c"), "blade": Color("#d08c3c"), "blade_hi": Color("#ffe2a0"),
		"eye": Color("#140c10"), "coat": Color("#f4efe0"), "wrap": Color("#a4683c")})
	nakht.long_hair = false
	nakht.cape = false
	nakht.bulk = 0.7
	nakht.size = 1.04
	nakht.reach = 37.0
	nakht.skills = {"reflect": 12, "sol": 15, "disarm": 10}
	nakht.def = 5
	nakht.eva = 2
	var archibald := _make("ARCHIBALD", "SWORD CANE", 32, 15, 90, 12, x, fc, Color(0.7, 0.9, 0.8), {
		"hair": Color("#8a5a34"), "skin": Color("#ecc0a0"), "tunic": Color("#24483c"), "tunic2": Color("#16302a"), "vest": Color("#8a2436"), "shirt": Color("#f4f2ec"), "tie": Color("#1c1a22"), "hat": Color("#6a6e78"),
		"belt": Color("#1c1a22"), "band": Color("#8a2436"), "pants": Color("#54565e"), "boots": Color("#18161a"), "grip": Color("#4a2a1c"), "gold": Color("#d8dce4"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"),
		"eye": Color("#140c10"), "coat": Color("#24483c"), "wrap": Color("#ecc0a0")})
	archibald.weapon_type = "rapier"
	archibald.long_hair = false
	archibald.cape = false
	archibald.bulk = 0.3
	archibald.size = 1.04
	archibald.reach = 38.0
	archibald.skills = {"poise": 0, "riposte": 22, "veteran": 0}
	archibald.def = 4
	archibald.eva = 8
	var elio := _make("ELIO", "DAWN KEY", 30, 15, 86, 14, x, fc, Color(0.6, 0.95, 1.0), {
		"hair": Color("#1fa8a4"), "hair2": Color("#8af0e4"), "skin": Color("#f0c49c"), "tunic": Color("#f2f2f6"), "tunic2": Color("#c0c4d4"), "under": Color("#24222c"), "band": Color("#e04848"), "belt": Color("#8a4a24"),
		"pants": Color("#3458b8"), "boots": Color("#f4c42c"), "grip": Color("#24222c"), "gold": Color("#f4c838"), "blade": Color("#d8e2ee"), "dark": Color("#4a4668"), "darkgold": Color("#a878e0"), "blade_hi": Color("#ffffff"),
		"eye": Color("#140c10"), "coat": Color("#f2f2f6"), "wrap": Color("#f0c49c")})
	elio.long_hair = false
	elio.cape = false
	elio.bulk = 0.0
	elio.size = 0.96
	elio.reach = 37.0
	elio.skills = {"miracle": 18, "sol": 15, "karma": 12, "seal": 25, "favor": 0}
	elio.def = 3
	elio.eva = 10
	var mizuki := _make("MIZUKI", "IRON FANS", 30, 14, 90, 12, x, fc, Color(0.55, 1.0, 0.65), {
		"hair": Color("#7a3820"), "skin": Color("#eac09c"), "paint": Color("#fbf6f2"), "tunic": Color("#2c7a48"), "tunic2": Color("#1c5230"), "coat": Color("#23302c"), "band": Color("#d02c38"), "belt": Color("#d8a838"),
		"pants": Color("#2c7a48"), "boots": Color("#1c1c20"), "leaf": Color("#3a9a5a"), "grip": Color("#8a6420"), "gold": Color("#ecc048"), "blade": Color("#e8dcae"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"),
		"wrap": Color("#eac09c")})
	mizuki.long_hair = false
	mizuki.cape = false
	mizuki.bulk = 0.1
	mizuki.reach = 31.0
	mizuki.skills = {"parry": 30, "again": 15, "counter": 15, "reversal": 10}
	mizuki.def = 5
	mizuki.eva = 8
	var tesh := _make("TESH", "STOLEN KNIVES", 18, 13, 89, 14, x, fc, Color(0.7, 1.0, 0.45), {
		"hair": Color("#2a2830"), "hood": Color("#35313e"), "skin": Color("#74a83c"), "tunic": Color("#5a4a3a"), "tunic2": Color("#3e3228"), "belt": Color("#8a5a2c"), "purse": Color("#a8763a"), "band": Color("#35313e"),
		"pants": Color("#3e3a34"), "boots": Color("#74a83c"), "glow": Color("#ffe04a"), "grip": Color("#6a3a1c"), "gold": Color("#e4b83c"), "blade": Color("#b4bcc0"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"),
		"coat": Color("#5a4a3a"), "wrap": Color("#74a83c")})
	tesh.weapon_type = "dagger"
	tesh.long_hair = false
	tesh.cape = false
	tesh.bulk = 0.2
	tesh.size = 0.78
	tesh.reach = 26.0
	tesh.skills = {"endure": 0, "bane": 10, "hype": 40, "nox": 20}
	tesh.def = 1
	tesh.eva = 28
	var grizzo := _make("DON GRIZZO", "BENT RAPIER", 22, 12, 86, 14, x, fc, Color(1.0, 0.6, 0.5), {
		"hair": Color("#1c1418"), "skin": Color("#86b444"), "tunic": Color("#c42c34"), "tunic2": Color("#8a1a24"), "cape": Color("#35245a"), "lace": Color("#fbf6ec"), "lace2": Color("#cfc6b8"), "plume": Color("#f8f0e0"),
		"hat": Color("#35245a"), "belt": Color("#5a3018"), "band": Color("#c42c34"), "pants": Color("#35245a"), "boots": Color("#5a3018"), "glow": Color("#ffe04a"), "grip": Color("#3a2018"), "gold": Color("#f0c444"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "eye": Color("#140c10"), "coat": Color("#c42c34"), "wrap": Color("#86b444")})
	grizzo.weapon_type = "rapier"
	grizzo.long_hair = false
	grizzo.cape = false
	grizzo.bulk = 0.2
	grizzo.size = 0.8
	grizzo.reach = 35.0
	grizzo.skills = {"riposte": 50, "bravado": 0, "endure": 0}
	grizzo.def = 2
	grizzo.eva = 18
	var kurobo := _make("KUROBO", "NAGINATA", 37, 17, 78, 10, x, fc, Color(1.0, 0.5, 0.35), {
		"red": Color("#a8242a"), "red2": Color("#6c141c"), "tunic": Color("#a8242a"), "tunic2": Color("#6c141c"), "coat": Color("#a8242a"), "hair": Color("#1a1216"), "skin": Color("#f0dcc8"), "paint": Color("#d02430"),
		"hat": Color("#d0a458"), "hat2": Color("#8e6630"), "wrap": Color("#ece4d4"), "bead": Color("#7a4a24"), "pants": Color("#34304a"), "boots": Color("#d8c8a0"), "belt": Color("#ece4d4"), "grip": Color("#2a1a16"), "wood": Color("#a06a34"),
		"iron": Color("#5a6070"), "gold": Color("#e8b84c"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#d02430"), "eye": Color("#140c10")})
	kurobo.weapon_type = "spear"
	kurobo.long_hair = false
	kurobo.cape = false
	kurobo.bulk = 1.4
	kurobo.size = 1.08
	kurobo.reach = 50.0
	kurobo.front_pad = 3.0
	kurobo.skills = {"disarm": 18, "grit": 0}
	kurobo.def = 5
	kurobo.eva = -4
	var werner := _make("WERNER", "HALBERD", 34, 17, 82, 10, x, fc, Color(0.7, 1.0, 0.7), {
		"hair": Color("#6a4424"), "skin": Color("#e4b48c"), "tunic": Color("#2f7a48"), "tunic2": Color("#1f5230"), "white": Color("#ece8dc"), "coat": Color("#2f7a48"), "pants": Color("#2f7a48"), "steel": Color("#b4bccc"),
		"steel2": Color("#747e92"), "mail": Color("#8a92a2"), "boots": Color("#4a3020"), "belt": Color("#5a3820"), "grip": Color("#7a5030"), "gold": Color("#d8b048"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"),
		"band": Color("#2f7a48"), "eye": Color("#140c10")})
	werner.weapon_type = "spear"
	werner.long_hair = false
	werner.cape = false
	werner.bulk = 0.8
	werner.reach = 48.0
	werner.skills = {"sever": 15, "cancel": 12, "pursuit": 0}
	werner.def = 6
	werner.eva = -2
	var reto := _make("RETO", "PARTISAN", 32, 15, 88, 10, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#8a5a2c"), "skin": Color("#eec0a0"), "blue": Color("#2c48a8"), "yellow": Color("#f4bc2c"), "red": Color("#d0302c"), "tunic": Color("#2c48a8"), "tunic2": Color("#1c3078"), "white": Color("#f8f4ec"),
		"white2": Color("#c8c4c0"), "coat": Color("#2c48a8"), "pants": Color("#2c48a8"), "steel": Color("#b8c0d0"), "steel2": Color("#7c869a"), "boots": Color("#1c1a20"), "belt": Color("#e8e0d0"), "grip": Color("#6a4024"),
		"gold": Color("#ecbc3c"), "blade": Color("#d8dee8"), "blade_hi": Color("#ffffff"), "band": Color("#d0302c"), "eye": Color("#140c10")})
	reto.weapon_type = "spear"
	reto.long_hair = false
	reto.cape = false
	reto.bulk = 0.4
	reto.reach = 48.0
	reto.skills = {"favor": 0, "miracle": 15, "counter": 12, "aegis": 12}
	reto.def = 4
	reto.eva = 5
	var gerard := _make("GERARD", "ARMING SWORD", 35, 16, 82, 8, x, fc, Color(1.0, 0.75, 0.75), {
		"hair": Color("#4a3020"), "skin": Color("#e4b48c"), "white": Color("#f4f0e6"), "white2": Color("#c0bcb4"), "cross": Color("#c8202c"), "tunic": Color("#f4f0e6"), "tunic2": Color("#c0bcb4"), "coat": Color("#f4f0e6"),
		"mail": Color("#8c94a4"), "mail2": Color("#5c6474"), "steel": Color("#b8c0ce"), "steel2": Color("#7a8496"), "pants": Color("#8c94a4"), "boots": Color("#4a4e5a"), "belt": Color("#6a3c20"), "grip": Color("#5a3018"),
		"gold": Color("#d8b048"), "blade": Color("#d4dce4"), "blade_hi": Color("#ffffff"), "band": Color("#c8202c"), "eye": Color("#100c14")})
	gerard.long_hair = false
	gerard.cape = false
	gerard.bulk = 1.0
	gerard.reach = 38.0
	gerard.front_pad = 2.0
	gerard.skills = {"favor": 0, "sol": 15, "aegis": 15}
	gerard.def = 7
	gerard.eva = -4
	var astyanax := _make("ASTYANAX", "GLADIUS", 36, 16, 82, 10, x, fc, Color(1.0, 0.65, 0.5), {
		"hair": Color("#2a1a14"), "skin": Color("#c88c60"), "helm": Color("#b8925a"), "helm2": Color("#80602f"), "cloth": Color("#a82430"), "shield": Color("#b82c2c"), "wrap": Color("#d8cab0"), "tunic": Color("#c88c60"),
		"tunic2": Color("#a06c48"), "coat": Color("#a82430"), "pants": Color("#c88c60"), "boots": Color("#6a4024"), "belt": Color("#6a4024"), "grip": Color("#5a3018"), "gold": Color("#e4b44c"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "band": Color("#a82430"), "eye": Color("#100a0c")})
	astyanax.long_hair = false
	astyanax.cape = false
	astyanax.bulk = 1.0
	astyanax.size = 1.03
	astyanax.reach = 32.0
	astyanax.front_pad = 3.0
	astyanax.skills = {"aegis": 18, "pursuit": 0}
	astyanax.def = 6
	astyanax.eva = 0
	var kalendio := _make("KALENDIO", "TRIDENT", 29, 15, 88, 14, x, fc, Color(0.5, 0.9, 1.0), {
		"hair": Color("#3a2418"), "skin": Color("#d89c6c"), "cloth": Color("#2484a8"), "net": Color("#c8b888"), "net2": Color("#7a6a48"), "lead": Color("#5c6474"), "wrap": Color("#e0d4bc"), "tunic": Color("#d89c6c"),
		"tunic2": Color("#b07c54"), "coat": Color("#2484a8"), "pants": Color("#d89c6c"), "boots": Color("#7a4a28"), "belt": Color("#6a4024"), "grip": Color("#8a6038"), "gold": Color("#d89c40"), "blade": Color("#d0d8e0"),
		"blade_hi": Color("#ffffff"), "band": Color("#2484a8"), "eye": Color("#140c10")})
	kalendio.weapon_type = "spear"
	kalendio.long_hair = false
	kalendio.cape = false
	kalendio.bulk = 0.4
	kalendio.reach = 48.0
	kalendio.skills = {"disarm": 20, "cancel": 20, "sidestep": 15}
	kalendio.def = 2
	kalendio.eva = 14
	var hapuseneb := _make("HAPUSENEB", "WAS SPEAR", 34, 15, 84, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#1a1820"), "fur": Color("#24222e"), "glow": Color("#7af0ff"), "skin": Color("#8a5834"), "scale": Color("#9a6c24"), "linen": Color("#f4efe0"), "lapis": Color("#2454b0"), "shield": Color("#23305c"),
		"tunic": Color("#9a6c24"), "tunic2": Color("#6c4a18"), "coat": Color("#f4efe0"), "pants": Color("#8a5834"), "boots": Color("#7a4a24"), "belt": Color("#e4b440"), "grip": Color("#3a2418"), "gold": Color("#ecbc3c"),
		"blade": Color("#e8c878"), "blade_hi": Color("#fff4c8"), "band": Color("#2454b0"), "eye": Color("#140c10")})
	hapuseneb.weapon_type = "spear"
	hapuseneb.long_hair = false
	hapuseneb.cape = false
	hapuseneb.bulk = 0.6
	hapuseneb.size = 1.04
	hapuseneb.reach = 48.0
	hapuseneb.front_pad = 2.0
	hapuseneb.skills = {"reflect": 15, "hex": 15}
	hapuseneb.def = 5
	hapuseneb.eva = 2
	var alkeides := _make("ALKEIDES", "OLIVE CLUB", 40, 18, 80, 10, x, fc, Color(1.0, 0.95, 0.5), {
		"hair": Color("#6a3c1c"), "skin": Color("#dc9c68"), "pelt": Color("#e0a848"), "mane": Color("#8a4c20"), "fang": Color("#fbf6ec"), "club": Color("#8a5a30"), "club2": Color("#b88450"), "tunic": Color("#f4f0e4"),
		"tunic2": Color("#c8c0ac"), "coat": Color("#f4f0e4"), "pants": Color("#f4f0e4"), "boots": Color("#7a4a28"), "belt": Color("#e0b040"), "grip": Color("#6a4024"), "gold": Color("#ecbc3c"), "blade": Color("#8a5a30"),
		"blade_hi": Color("#ffffff"), "band": Color("#ecbc3c"), "eye": Color("#140c10")})
	alkeides.long_hair = false
	alkeides.cape = false
	alkeides.bulk = 1.4
	alkeides.size = 1.1
	alkeides.reach = 37.0
	alkeides.front_pad = 2.0
	alkeides.skills = {"bravado": 0, "favor": 0, "aether": 12, "topple": 12}
	alkeides.def = 3
	alkeides.eva = 0
	var penthea := _make("PENTHEA", "LABRYS", 31, 16, 84, 14, x, fc, Color(1.0, 0.7, 0.45), {
		"hair": Color("#8a3c1c"), "skin": Color("#d8a070"), "tunic": Color("#f4eee0"), "tunic2": Color("#c8bca4"), "leather": Color("#7a3c24"), "leather2": Color("#4c2416"), "shield": Color("#a83028"), "lips": Color("#b84038"),
		"coat": Color("#f4eee0"), "pants": Color("#d8a070"), "boots": Color("#6a3820"), "belt": Color("#e0b040"), "grip": Color("#6a4024"), "gold": Color("#ecbc3c"), "blade": Color("#d4dce4"), "blade_hi": Color("#ffffff"),
		"band": Color("#ecbc3c"), "eye": Color("#140c10")})
	penthea.weapon_type = "axe"
	penthea.long_hair = false
	penthea.cape = false
	penthea.bulk = 0.2
	penthea.reach = 36.0
	penthea.skills = {"vantage": 0, "again": 15, "rally": 0}
	penthea.def = 3
	penthea.eva = 10
	var tobin := _make("TOBIN", "POP GUN", 28, 15, 86, 10, x, fc, Color(1.0, 0.6, 0.6), {
		"hair": Color("#1c1418"), "skin": Color("#f4cca4"), "cheek": Color("#f07868"), "red": Color("#d42c34"), "red2": Color("#981c28"), "white": Color("#f8f4ec"), "hat": Color("#1e1c28"), "pants": Color("#2c4490"),
		"boots": Color("#1a1820"), "wood": Color("#9a6030"), "iron": Color("#6c7484"), "tunic": Color("#d42c34"), "tunic2": Color("#981c28"), "coat": Color("#d42c34"), "belt": Color("#f8f4ec"), "grip": Color("#9a6030"),
		"gold": Color("#f0c040"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#d42c34"), "eye": Color("#140c10")})
	tobin.weapon_type = "spear"
	tobin.long_hair = false
	tobin.cape = false
	tobin.bulk = 0.4
	tobin.size = 0.96
	tobin.reach = 43.0
	tobin.skills = {"lock-in": 0, "pendulum": 0, "crush": 0, "endure": 0, "detonate": 15}
	tobin.def = 6
	tobin.eva = 4
	var wugga := _make("WUGGA", "TOO BIG AXE", 20, 13, 78, 10, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#f0681c"), "skin": Color("#5f9c3c"), "paint": Color("#d02c28"), "fur": Color("#7a5434"), "bone": Color("#f4ecd4"), "wrap": Color("#a88a60"), "rust": Color("#9a5a38"), "earth": Color("#75502e"),
		"earth2": Color("#543820"), "grass": Color("#5cae3c"), "stone": Color("#a8a49c"), "tunic": Color("#5f9c3c"), "tunic2": Color("#45742c"), "coat": Color("#7a5434"), "pants": Color("#5f9c3c"), "boots": Color("#5f9c3c"),
		"belt": Color("#4a2e1c"), "glow": Color("#ffe85a"), "grip": Color("#7a4c28"), "gold": Color("#e4b83c"), "blade": Color("#a8adb8"), "blade_hi": Color("#ffffff"), "band": Color("#d02c28"), "eye": Color("#1a0c10")})
	wugga.weapon_type = "axe"
	wugga.long_hair = false
	wugga.cape = false
	wugga.bulk = 0.4
	wugga.size = 0.8
	wugga.reach = 31.0
	wugga.skills = {"hurrah": 0, "wrath": 0, "desperado": 0}
	wugga.def = 1
	wugga.eva = 18
	var faro := _make("FARO", "RAZOR DECK", 29, 15, 80, 10, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#1c1622"), "skin": Color("#ecc09a"), "tunic": Color("#6a3a9a"), "tunic2": Color("#46246c"), "coat": Color("#6a3a9a"), "vest": Color("#c8963a"), "shirt": Color("#fbf6ec"), "visor": Color("#34b060"),
		"pants": Color("#2c2838"), "boots": Color("#17131e"), "belt": Color("#17131e"), "grip": Color("#201828"), "gold": Color("#f4cc4c"), "blade": Color("#fbf8ee"), "blade_hi": Color("#ffffff"), "band": Color("#d42840"),
		"eye": Color("#140c10")})
	faro.weapon_type = "dagger"
	faro.long_hair = false
	faro.cape = false
	faro.bulk = 0.2
	faro.reach = 27.0
	faro.skills = {"roulette": 50, "hype": 15, "bravado": 0, "luck": 7}
	faro.def = 3
	faro.eva = 8
	var slate := _make("SLATE", "CRYSTAL SPEAR", 34, 16, 82, 8, x, fc, Color(0.55, 1.0, 0.9), {
		"hair": Color("#4a2a66"), "skin": Color("#cc9460"), "plate": Color("#7e8894"), "plate2": Color("#565e6c"), "plate_hi": Color("#b8c2cc"), "stone": Color("#8c8078"), "gem": Color("#58f0d8"), "gem2": Color("#1e6e78"), "gem3": Color("#28b4b4"),
		"tunic": Color("#565e6c"), "tunic2": Color("#3e4450"), "coat": Color("#7e8894"), "pants": Color("#565e6c"), "boots": Color("#464c58"), "belt": Color("#3c2820"), "grip": Color("#6a5444"), "gold": Color("#d8b050"), "blade": Color("#8cf4e4"),
		"blade_hi": Color("#ffffff"), "band": Color("#4a2a66"), "eye": Color("#24140c")})
	slate.weapon_type = "spear"
	slate.long_hair = false
	slate.cape = false
	slate.bulk = 0.8
	slate.size = 0.92
	slate.reach = 43.0
	slate.front_pad = 2.0
	slate.skills = {"aegis": 15, "alert": 0}
	slate.def = 7
	slate.eva = -2
	var rhix := _make("RHIX", "WIRE KNIVES", 27, 14, 90, 16, x, fc, Color(1.0, 0.7, 0.85), {
		"hair": Color("#f4b8d0"), "hair_hi": Color("#ffe4ee"), "skin": Color("#6a4690"), "tunic": Color("#7a5a3c"), "tunic2": Color("#342c44"), "coat": Color("#7a5a3c"), "scarf": Color("#2cb4a4"), "purse": Color("#b07c40"), "lens": Color("#7cf0ff"),
		"pants": Color("#342c44"), "boots": Color("#2a2028"), "belt": Color("#4a3222"), "grip": Color("#2a2028"), "gold": Color("#e0b048"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2cb4a4"), "eye": Color("#ffe070")})
	rhix.weapon_type = "dagger"
	rhix.long_hair = false
	rhix.cape = false
	rhix.bulk = 0.0
	rhix.size = 0.91
	rhix.reach = 27.0
	rhix.skills = {"again": 15, "sidestep": 15, "disarm": 12, "reversal": 10}
	rhix.def = 2
	rhix.eva = 16
	var ilzaree := _make("ILZAREE", "SPIDER FANGS", 29, 16, 88, 16, x, fc, Color(0.75, 0.45, 1.0), {
		"hair": Color("#f4f0fc"), "hair2": Color("#c0b4dc"), "skin": Color("#9678ac"), "tunic": Color("#322846"), "tunic2": Color("#4c3c68"), "coat": Color("#322846"), "cloak": Color("#241a36"), "web": Color("#8a78b0"), "pants": Color("#3a3050"),
		"boots": Color("#1e1828"), "belt": Color("#1e1828"), "band": Color("#b02c50"), "glow": Color("#b4ff58"), "grip": Color("#4a3a58"), "gold": Color("#ccd0e0"), "blade": Color("#8468c0"), "blade_hi": Color("#f0e4ff"), "eye": Color("#ff5068")})
	ilzaree.weapon_type = "dagger"
	ilzaree.long_hair = false
	ilzaree.cape = false
	ilzaree.bulk = 0.1
	ilzaree.reach = 28.0
	ilzaree.skills = {"sap": 15, "nox": 15, "vantage": 0}
	ilzaree.def = 3
	ilzaree.eva = 12
	var nerissa := _make("NERISSA", "CORAL STAFF", 27, 15, 86, 10, x, fc, Color(0.45, 0.95, 0.95), {
		"hair": Color("#3cd0b8"), "hair2": Color("#a4f8e4"), "skin": Color("#d4e8f8"), "tunic": Color("#34427e"), "tunic2": Color("#243060"), "coat": Color("#34427e"), "sash": Color("#f06a58"), "fin": Color("#58d8d0"), "shell": Color("#ecd8c0"),
		"shell2": Color("#c08c74"), "coral": Color("#e85a50"), "pearl": Color("#fff4ec"), "pants": Color("#34427e"), "boots": Color("#243060"), "belt": Color("#f06a58"), "grip": Color("#e85a50"), "gold": Color("#f0c850"), "glow": Color("#58e4f0"),
		"blade": Color("#fff4ec"), "blade_hi": Color("#ffffff"), "band": Color("#f06a58"), "eye": Color("#14487c")})
	nerissa.weapon_type = "tome"
	nerissa.long_hair = false
	nerissa.cape = false
	nerissa.bulk = 0.1
	nerissa.spells = ["riptide"]
	nerissa.skills = {"hex": 15, "absorb": 12, "grudge": 15, "surge": 30}
	nerissa.def = 2
	nerissa.eva = 8
	var eirlys := _make("EIRLYS", "SNOWFLAKE WAND", 26, 15, 88, 10, x, fc, Color(0.75, 0.92, 1.0), {
		"hair": Color("#a8d4f4"), "hair2": Color("#e0f4ff"), "skin": Color("#fcf0ee"), "tunic": Color("#eef4fc"), "tunic2": Color("#b4cce8"), "coat": Color("#eef4fc"), "fur": Color("#ffffff"), "fur2": Color("#d4e0f0"), "ice": Color("#7cccf4"),
		"iris": Color("#d8ccf8"), "lash": Color("#6a6890"), "lip": Color("#d890a8"), "pants": Color("#eef4fc"), "boots": Color("#8cb0d8"), "belt": Color("#7cccf4"), "grip": Color("#a0b0c8"), "gold": Color("#c4d0e4"), "blade": Color("#c4ecff"),
		"blade_hi": Color("#ffffff"), "band": Color("#7cccf4"), "eye": Color("#6a6890")})
	eirlys.weapon_type = "tome"
	eirlys.long_hair = false
	eirlys.cape = false
	eirlys.bulk = 0.0
	eirlys.size = 0.95
	eirlys.spells = ["iceshards"]
	eirlys.skills = {"freeze": 15, "reflect": 11, "grace": 0}
	eirlys.def = 2
	eirlys.eva = 2
	var halvard := _make("HALVARD", "RIME BLADE", 35, 17, 80, 8, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#a8d4f4"), "skin": Color("#fcf0ee"), "plate": Color("#c4d2e4"), "plate2": Color("#8498b8"), "tunic": Color("#2e6cb4"), "tunic2": Color("#1e4c88"), "coat": Color("#c4d2e4"), "cloak": Color("#f4f8fc"), "cloak2": Color("#c0d0e0"),
		"pants": Color("#8498b8"), "boots": Color("#6c80a0"), "belt": Color("#4a5a7c"), "grip": Color("#34466c"), "gold": Color("#e0c474"), "glow": Color("#b8f0ff"), "blade": Color("#8cd8f8"), "blade2": Color("#d0f4ff"), "blade_hi": Color("#ffffff"),
		"band": Color("#2e6cb4"), "eye": Color("#182440")})
	halvard.weapon_type = "sword"
	halvard.long_hair = false
	halvard.cape = false
	halvard.bulk = 1.0
	halvard.size = 1.02
	halvard.reach = 40.0
	halvard.front_pad = 2.0
	halvard.skills = {"freeze": 15, "mirror": 0}
	halvard.def = 7
	halvard.eva = -4
	var safira := _make("SAFIRA", "EMBER BLADE", 30, 16, 88, 13, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#ec2c1c"), "hair2": Color("#ff7a3c"), "skin": Color("#f0ccac"), "tunic": Color("#b81c34"), "tunic2": Color("#841428"), "coat": Color("#b81c34"), "sheer": Color("#ec8c5c"), "mark": Color("#d02818"), "glow": Color("#ffd850"),
		"brass": Color("#c08a34"), "pants": Color("#ec8c5c"), "boots": Color("#b81c34"), "belt": Color("#f0c048"), "grip": Color("#5a2a1c"), "gold": Color("#f4c84c"), "blade": Color("#e8dcd0"), "blade_hi": Color("#ffffff"), "band": Color("#b81c34"),
		"eye": Color("#7a2c0c")})
	safira.weapon_type = "sword"
	safira.long_hair = false
	safira.cape = false
	safira.bulk = 0.1
	safira.reach = 36.0
	safira.skills = {"ignis": 15, "parry": 25, "poise": 0}
	safira.def = 6
	safira.eva = 8
	var suula := _make("SUULA", "STAR STAFF", 29, 16, 86, 10, x, fc, Color(0.8, 0.8, 1.0), {
		"hair": Color("#221c48"), "skin": Color("#7260c8"), "mark": Color("#8ce0ff"), "tunic": Color("#ecdcb8"), "tunic2": Color("#c4a87c"), "coat": Color("#ecdcb8"), "fur": Color("#fcf8ec"), "pants": Color("#7260c8"), "boots": Color("#a47c50"),
		"belt": Color("#8a5434"), "grip": Color("#8a6848"), "gold": Color("#f4cc4c"), "glow": Color("#ffec5c"), "blade": Color("#e4e8f4"), "blade_hi": Color("#ffffff"), "band": Color("#8ce0ff"), "eye": Color("#ffec5c")})
	suula.weapon_type = "tome"
	suula.long_hair = false
	suula.cape = false
	suula.bulk = 0.0
	suula.size = 0.92
	suula.spells = ["skylight"]
	suula.skills = {"astra": 15, "miracle": 15, "regen": 12}
	suula.def = 2
	suula.eva = 8
	var jaci := _make("JACI", "VINE BOW", 27, 15, 90, 15, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#2c4c86"), "hair2": Color("#5884c4"), "skin": Color("#78b450"), "tunic": Color("#78b450"), "tunic2": Color("#4c8438"), "coat": Color("#d8a040"), "pelt": Color("#e0a444"), "spot": Color("#4a2a18"), "leaf": Color("#3c9444"),
		"leaf2": Color("#286c34"), "vine": Color("#c08a48"), "petal": Color("#f05c8c"), "bone": Color("#f4ecd4"), "pants": Color("#78b450"), "boots": Color("#78b450"), "belt": Color("#6a4428"), "grip": Color("#5a7c2c"), "gold": Color("#f8d44c"),
		"blade": Color("#d4dce0"), "blade_hi": Color("#ffffff"), "band": Color("#f05c8c"), "eye": Color("#7c28c0")})
	jaci.weapon_type = "bow"
	jaci.long_hair = false
	jaci.cape = false
	jaci.bulk = 0.0
	jaci.size = 0.91
	jaci.skills = {"vantage": 0, "sap": 15, "predator": 0, "bloodthirst": 0}
	jaci.def = 2
	jaci.eva = 14
	var fubuki := _make("FUBUKI", "COLD BREATH", 23, 15, 88, 10, x, fc, Color(0.8, 0.92, 1.0), {
		"hair": Color("#1a1a2a"), "hair2": Color("#4a5474"), "skin": Color("#dce8fa"), "tunic": Color("#f8fafe"), "tunic2": Color("#a8c8ec"), "coat": Color("#f8fafe"), "sash": Color("#6c94d0"), "ice": Color("#b4e4ff"), "lip": Color("#4878c8"),
		"pants": Color("#f8fafe"), "boots": Color("#f8fafe"), "belt": Color("#6c94d0"), "grip": Color("#b4e4ff"), "gold": Color("#dce8f8"), "blade": Color("#d4f0ff"), "blade_hi": Color("#ffffff"), "band": Color("#6c94d0"), "eye": Color("#3454a0")})
	fubuki.weapon_type = "tome"
	fubuki.long_hair = false
	fubuki.cape = false
	fubuki.bulk = 0.0
	fubuki.spells = ["coldbreath"]
	fubuki.skills = {"phase": 0, "freeze": 15, "grace": 0}
	fubuki.def = 0
	fubuki.eva = 9
	# batch 5: horse bodies
	var zhanhu := _make("ZHAN HU", "SKY HALBERD", 36, 19, 80, 14, x, fc, Color(1.0, 0.55, 0.4), {
		"hair": Color("#1a1210"), "skin": Color("#e0a878"), "tunic": Color("#a82820"), "tunic2": Color("#7a1c18"), "coat": Color("#a82820"),
		"pants": Color("#5a1c18"), "boots": Color("#2a1a14"), "belt": Color("#3a2418"), "gold": Color("#e8c050"), "grip": Color("#8a2a20"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "band": Color("#e8c050"), "eye": Color("#100808"), "cape": Color("#c03024"),
		"plume": Color("#d8a048"), "plume2": Color("#3a2414"), "armor": Color("#c89838"), "armor2": Color("#7a5a1c"), "gem": Color("#d03030"),
		"tassel": Color("#e03028"), "horse": Color("#9a3a1c"), "horse2": Color("#702812"), "mane": Color("#2a1410")})
	zhanhu.weapon_type = "spear"
	zhanhu.mounted = true
	zhanhu.long_hair = false
	zhanhu.cape = false
	zhanhu.reach = 50.0
	zhanhu.front_pad = 12.0
	zhanhu.skills = {"astra": 12, "bravado": 0}
	zhanhu.def = 6
	zhanhu.eva = -3
	var dolgon := _make("DOLGON", "IRON MACE", 34, 18, 70, 6, x, fc, Color(0.75, 0.7, 0.8), {
		"hair": Color("#1a1414"), "skin": Color("#d8a478"), "tunic": Color("#3a3a44"), "tunic2": Color("#2a2a32"), "coat": Color("#3a3a44"),
		"pants": Color("#2a2a32"), "boots": Color("#1e1e24"), "belt": Color("#6a2a1c"), "gold": Color("#b89040"), "grip": Color("#4a3424"),
		"blade": Color("#9aa0ac"), "blade_hi": Color("#e8ecf4"), "band": Color("#c02820"), "eye": Color("#060406"), "plate": Color("#4c4e5a"),
		"plate2": Color("#2e3038"), "rivet": Color("#8a8e9c"), "mask": Color("#5e606c"), "tassel": Color("#c42420"), "barding": Color("#3e404c"),
		"horse": Color("#3a2c24"), "horse2": Color("#281e18"), "mane": Color("#141010")})
	dolgon.mounted = true
	dolgon.helmet = true
	dolgon.long_hair = false
	dolgon.cape = false
	dolgon.bulk = 1.2
	dolgon.reach = 46.0
	dolgon.front_pad = 12.0
	dolgon.skills = {"aegis": 15, "momentum": 0}
	dolgon.def = 9
	dolgon.eva = -9
	var tamir := _make("TAMIR", "HORSE SLING", 32, 16, 86, 11, x, fc, Color(0.85, 0.95, 0.6), {
		"hair": Color("#2a1a12"), "skin": Color("#c89062"), "tunic": Color("#4a6a8a"), "tunic2": Color("#344e68"), "coat": Color("#b04a2a"),
		"pants": Color("#6a5238"), "boots": Color("#4a3424"), "belt": Color("#7a4a28"), "gold": Color("#c8a048"), "grip": Color("#7a4a28"),
		"blade": Color("#d0d4d8"), "blade_hi": Color("#ffffff"), "band": Color("#d8b860"), "eye": Color("#100808"), "wrap": Color("#e0d0a8"),
		"wrap2": Color("#b04a2a"), "fleece": Color("#ece2c8"), "bag": Color("#8a5a32"), "cord": Color("#c8a878"), "stone": Color("#9a948a"),
		"horse": Color("#b8b4ac"), "horse2": Color("#8c8880"), "mane": Color("#4a4440")})
	tamir.weapon_type = "bow"
	tamir.slinger = true
	tamir.mounted = true
	tamir.long_hair = false
	tamir.cape = false
	tamir.front_pad = 12.0
	tamir.skills = {"topple": 15, "pursuit": 0, "vantage": 0}
	tamir.def = 4
	tamir.eva = 8
	var oswin := _make("OSWIN", "MORNING STAR", 36, 18, 77, 10, x, fc, Color(1.0, 0.85, 0.35), {
		"hair": Color("#4a3020"), "skin": Color("#e8b890"), "tunic": Color("#1e1c22"), "tunic2": Color("#141216"), "coat": Color("#1e1c22"),
		"pants": Color("#5a5c66"), "boots": Color("#2a2a30"), "belt": Color("#5a3a20"), "gold": Color("#e8c040"), "grip": Color("#5a3a20"),
		"blade": Color("#a8aeb8"), "blade_hi": Color("#ffffff"), "band": Color("#e8c040"), "eye": Color("#060608"), "mail": Color("#7a7e88"),
		"helm": Color("#c4cad4"), "plume": Color("#1e1c22"), "iron": Color("#5a5e68"), "drape": Color("#1e1c22"), "drape2": Color("#e8c040"),
		"horse": Color("#5a4232"), "horse2": Color("#3e2e22"), "mane": Color("#1a1410")})
	oswin.weapon_type = "flail"
	oswin.mounted = true
	oswin.caparison = true
	oswin.helmet = true
	oswin.long_hair = false
	oswin.cape = false
	oswin.reach = 47.0
	oswin.front_pad = 12.0
	oswin.skills = {"meteor": 15, "pendulum": 0}
	oswin.def = 6
	oswin.eva = -4
	var arkas := _make("ARKAS", "BRONZE SPEAR", 38, 17, 82, 8, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#1a1210"), "skin": Color("#c8925e"), "tunic": Color("#ece4d0"), "tunic2": Color("#c4b898"), "coat": Color("#2a6a8a"),
		"pants": Color("#ece4d0"), "boots": Color("#6a4424"), "belt": Color("#6a4424"), "gold": Color("#d8a840"), "grip": Color("#7a5a34"),
		"blade": Color("#d8a858"), "blade_hi": Color("#fff0c0"), "band": Color("#c03024"), "eye": Color("#100808"), "helm": Color("#c8963c"),
		"crest": Color("#c42c22"), "scale": Color("#b88a3c"), "wood": Color("#b88a50"), "wood2": Color("#6a4424"),
		"horse": Color("#7a4a26"), "horse2": Color("#58341a"), "mane": Color("#1a1210")})
	arkas.weapon_type = "spear"
	arkas.mounted = true
	arkas.long_hair = false
	arkas.cape = false
	arkas.reach = 58.0
	arkas.front_pad = 22.0
	arkas.skills = {"impact": 0, "momentum": 0, "rattle": 0}
	arkas.def = 5
	arkas.eva = -12
	var kaelan := _make("KAELAN", "WAR HAMMER", 38, 18, 69, 6, x, fc, Color(0.7, 0.8, 1.0), {
		"hair": Color("#3a2a1a"), "skin": Color("#e0b088"), "tunic": Color("#b8c0cc"), "tunic2": Color("#8a929e"), "coat": Color("#2a4a8a"),
		"pants": Color("#8a929e"), "boots": Color("#2a2a30"), "belt": Color("#5a3a20"), "gold": Color("#e0c050"), "grip": Color("#5a3a22"),
		"blade": Color("#b0b8c4"), "blade_hi": Color("#ffffff"), "band": Color("#f4f4f8"), "eye": Color("#060608"), "plate": Color("#bcc4d0"),
		"plate2": Color("#808896"), "crest": Color("#2a4a9a"), "drape": Color("#2a4a8a"), "shield": Color("#e0c050"),
		"horse": Color("#c8c4bc"), "horse2": Color("#9a968e"), "mane": Color("#4a4640")})
	kaelan.weapon_type = "axe"
	kaelan.mounted = true
	kaelan.centaur = true
	kaelan.helmet = true
	kaelan.long_hair = false
	kaelan.cape = false
	kaelan.bulk = 1.1
	kaelan.reach = 47.0
	kaelan.front_pad = 12.0
	kaelan.skills = {"aegis": 12, "impact": 0, "veteran": 0}
	kaelan.def = 8
	kaelan.eva = -13
	var elowen := _make("ELOWEN", "MOONLIGHT", 28, 16, 82, 8, x, fc, Color(1.0, 0.95, 0.8), {
		"hair": Color("#ecd898"), "skin": Color("#f4d0b4"), "tunic": Color("#f4f2fa"), "tunic2": Color("#c8c4dc"), "coat": Color("#c8c4dc"),
		"pants": Color("#f4f2fa"), "boots": Color("#c8c4dc"), "belt": Color("#d8c070"), "gold": Color("#e0c868"), "grip": Color("#c0c8d8"),
		"blade": Color("#f0f0ff"), "blade_hi": Color("#ffffff"), "band": Color("#d8c070"), "eye": Color("#304070"), "gown": Color("#f6f4fc"),
		"gown2": Color("#d4d0e8"), "silver": Color("#c8d0e0"), "gem": Color("#a8d8ff"), "lip": Color("#d07080"), "horn": Color("#f0dc90"),
		"horn2": Color("#b89848"), "horse": Color("#f8f8fc"), "horse2": Color("#cccad8"), "mane": Color("#d8dcf0")})
	elowen.weapon_type = "tome"
	elowen.mounted = true
	elowen.long_hair = false
	elowen.cape = false
	elowen.reach = 47.0
	elowen.front_pad = 12.0
	elowen.spells = ["starlight", "purge"]
	elowen.skills = {"grace": 0, "poise": 0, "miracle": 15}
	elowen.def = 2
	elowen.eva = 8
	var celeste := _make("CELESTE", "STORM STAFF", 27, 16, 84, 10, x, fc, Color(0.65, 0.85, 1.0), {
		"hair": Color("#b85a2a"), "skin": Color("#f0c8a4"), "tunic": Color("#4a86c8"), "tunic2": Color("#346094"), "coat": Color("#f0f0f8"),
		"pants": Color("#346094"), "boots": Color("#6a4a34"), "belt": Color("#c8d0dc"), "gold": Color("#e0c060"), "grip": Color("#8a6a48"),
		"blade": Color("#e8f0ff"), "blade_hi": Color("#ffffff"), "band": Color("#c8d0dc"), "eye": Color("#203050"), "mantle": Color("#f0f0f8"),
		"silver": Color("#d0d8e8"), "orb": Color("#5ab0ff"), "lip": Color("#c86070"),
		"horse": Color("#f4f4fa"), "horse2": Color("#c4c8dc"), "mane": Color("#d8e4f4"), "wing": Color("#eef2fc"), "wing2": Color("#b4c0dc")})
	celeste.weapon_type = "tome"
	celeste.mounted = true
	celeste.winged = true
	celeste.long_hair = false
	celeste.cape = false
	celeste.reach = 46.0
	celeste.front_pad = 12.0
	celeste.spells = ["wind", "thunder"]
	celeste.skills = {"aether": 10, "vantage": 0}
	celeste.def = 2
	celeste.eva = 10
	var falka := _make("FALKA", "SKY BOW", 29, 15, 88, 12, x, fc, Color(0.85, 1.0, 0.7), {
		"hair": Color("#2a1e18"), "skin": Color("#d8a880"), "tunic": Color("#6a7a5a"), "tunic2": Color("#4e5c42"), "coat": Color("#8a3a2a"),
		"pants": Color("#4e5c42"), "boots": Color("#4a3424"), "belt": Color("#5a3e26"), "gold": Color("#c8a048"), "grip": Color("#3a2a1e"),
		"blade": Color("#d0d6dc"), "blade_hi": Color("#ffffff"), "band": Color("#8a3a2a"), "eye": Color("#18100c"), "scarf": Color("#c43a2a"),
		"quiver": Color("#7a5434"), "fletch": Color("#e8dcc4"), "bow": Color("#6a4224"), "horn": Color("#ece0c4"), "string": Color("#e8e4d8"),
		"glove": Color("#7a5434"), "horse": Color("#c8a874"), "horse2": Color("#9c8054"), "mane": Color("#3a2a1c"),
		"wing": Color("#d8c4a0"), "wing2": Color("#8a6c48")})
	falka.weapon_type = "bow"
	falka.mounted = true
	falka.winged = true
	falka.long_hair = false
	falka.cape = false
	falka.front_pad = 12.0
	falka.skills = {"deadeye": 15, "vantage": 0, "nox": 15}
	falka.def = 3
	falka.eva = 14
	var haeyeon := _make("HAEYEON", "WOLDO", 33, 16, 82, 12, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#14101a"), "skin": Color("#f0caa4"), "tunic": Color("#2a3a6a"), "tunic2": Color("#1e2a50"), "coat": Color("#2a3a6a"),
		"pants": Color("#3a2a3a"), "boots": Color("#2a1e1a"), "belt": Color("#8a2a2a"), "gold": Color("#d8b050"), "grip": Color("#6a3a22"),
		"blade": Color("#d4dae2"), "blade_hi": Color("#ffffff"), "band": Color("#d42a2a"), "eye": Color("#100808"), "skirt": Color("#b82838"),
		"cuff": Color("#e8e0cc"), "horse": Color("#e08a2a"), "horse2": Color("#b86a1c"), "belly": Color("#f4ead8"), "mane": Color("#1a1210")})
	haeyeon.weapon_type = "spear"
	haeyeon.mounted = true
	haeyeon.long_hair = false
	haeyeon.cape = false
	haeyeon.reach = 46.0
	haeyeon.front_pad = 12.0
	haeyeon.skills = {"vantage": 0, "astra": 12, "pursuit": 0}
	haeyeon.def = 4
	haeyeon.eva = 6
	var aislinn := _make("AISLINN", "ANTLERS", 34, 16, 80, 10, x, fc, Color(0.6, 0.95, 0.7), {
		"hair": Color("#a8481e"), "skin": Color("#f0d0b0"), "tunic": Color("#4a6a32"), "tunic2": Color("#344e24"), "coat": Color("#6a4a2a"),
		"pants": Color("#5a4a32"), "boots": Color("#4a3422"), "belt": Color("#8a6a3a"), "gold": Color("#c8a048"), "grip": Color("#6a4a2a"),
		"blade": Color("#d8c8a8"), "blade_hi": Color("#ffffff"), "band": Color("#4a6a32"), "eye": Color("#142a14"), "tattoo": Color("#3a6ad0"),
		"cape": Color("#3a5228"), "rein": Color("#4a3020"), "horse": Color("#6a4a30"), "horse2": Color("#4e3622"), "belly": Color("#c8a878"),
		"mane": Color("#3a2618"), "antler": Color("#e0d2b0")})
	aislinn.weapon_type = "antler"
	aislinn.mounted = true
	aislinn.reindeer = true
	aislinn.long_hair = false
	aislinn.cape = false
	aislinn.reach = 52.0
	aislinn.front_pad = 16.0
	aislinn.skills = {"vantage": 0, "regen": 15, "again": 12}
	aislinn.def = 5
	aislinn.eva = 2
	var tinsel := _make("TINSEL", "ANTLERS", 34, 15, 82, 12, x, fc, Color(1.0, 0.85, 0.85), {
		"hair": Color("#1e4a2a"), "skin": Color("#f8e0d0"), "tunic": Color("#c82828"), "tunic2": Color("#9a1e1e"), "coat": Color("#c82828"),
		"pants": Color("#9a1e1e"), "boots": Color("#1a1414"), "belt": Color("#1a1414"), "gold": Color("#f0c840"), "grip": Color("#5a3a1a"),
		"blade": Color("#d8c8a8"), "blade_hi": Color("#ffffff"), "band": Color("#c82828"), "eye": Color("#102010"), "fur": Color("#f8f6f0"),
		"glove": Color("#2a6a32"), "rein": Color("#6a3a1e"), "sack": Color("#8a6a42"), "gift": Color("#3a8a4a"), "gift2": Color("#3a6ad0"),
		"sled": Color("#b81e2a"), "runner": Color("#d8b050"), "horse": Color("#8a7258"), "horse2": Color("#6a5642"), "belly": Color("#ece6d8"),
		"mane": Color("#e8e0d0"), "antler": Color("#dccaa6")})
	tinsel.weapon_type = "antler"
	tinsel.mounted = true
	tinsel.reindeer = true
	tinsel.long_hair = false
	tinsel.cape = false
	tinsel.reach = 52.0
	tinsel.front_pad = 16.0
	tinsel.skills = {"miracle": 12, "favor": 0, "again": 15, "roulette": 20, "freeze": 5}
	tinsel.def = 4
	tinsel.eva = 0
	var szaak := _make("SZAAK", "OBSIDIAN SPEAR", 36, 18, 80, 10, x, fc, Color(0.7, 1.0, 0.5), {
		"hair": Color("#2a3a1a"), "skin": Color("#4a8a4a"), "tunic": Color("#4a8a4a"), "tunic2": Color("#346a34"), "coat": Color("#6a3a22"),
		"pants": Color("#6a4a2a"), "boots": Color("#3a2a1a"), "belt": Color("#6a3a22"), "gold": Color("#c09040"), "grip": Color("#7a5a32"),
		"blade": Color("#2a2434"), "blade_hi": Color("#8a80a8"), "band": Color("#c03a2a"), "eye": Color("#100808"), "scale": Color("#d8d090"),
		"claw": Color("#ece4c8"), "crest": Color("#c83a2a"), "iris": Color("#f0c020"), "horse": Color("#3a6a7a"), "horse2": Color("#2a4e5a"),
		"mane": Color("#e8dcb0"), "belly": Color("#b0c890")})
	szaak.weapon_type = "spear"
	szaak.mounted = true
	szaak.long_hair = false
	szaak.cape = false
	szaak.bulk = 1.1
	szaak.reach = 46.0
	szaak.front_pad = 12.0
	szaak.skills = {"regen": 12, "luna": 15}
	szaak.def = 6
	szaak.eva = -2
	var malgrath := _make("MALGRATH", "HELL AXE", 35, 18, 80, 15, x, fc, Color(1.0, 0.45, 0.3), {
		"hair": Color("#140e12"), "skin": Color("#d0402e"), "tunic": Color("#2a1e22"), "tunic2": Color("#1a1216"), "coat": Color("#2a1e22"),
		"pants": Color("#241a1e"), "boots": Color("#120c0e"), "belt": Color("#3a3036"), "gold": Color("#8a7060"), "grip": Color("#3a2620"),
		"blade": Color("#5a5664"), "blade_hi": Color("#ff8a3a"), "band": Color("#a82a2a"), "eye": Color("#ffd040"), "horn": Color("#e4d8bc"),
		"fang": Color("#f4ece0"), "iron": Color("#4a4452"), "chain": Color("#7a7484"), "glow": Color("#ff7a20"),
		"horse": Color("#22222a"), "horse2": Color("#141418"), "mane": Color("#3a3a46"), "wing": Color("#2c2a34"), "wing2": Color("#1a1920"),
		"rib": Color("#55535f"), "bone": Color("#6e6c7a")})
	malgrath.weapon_type = "axe"
	malgrath.mounted = true
	malgrath.winged = true
	malgrath.thestral = true
	malgrath.long_hair = false
	malgrath.cape = false
	malgrath.bulk = 1.1
	malgrath.reach = 46.0
	malgrath.front_pad = 12.0
	malgrath.skills = {"leech": 0, "luna": 15}
	malgrath.def = 5
	malgrath.eva = 2
	var glubb := _make("GLUBB", "PIRANHA", 32, 16, 84, 12, x, fc, Color(1.0, 0.55, 0.5), {
		"hair": Color("#2a6a7a"), "skin": Color("#3a8a8a"), "tunic": Color("#3a8a8a"), "tunic2": Color("#2a6a6a"), "coat": Color("#3a8a8a"),
		"pants": Color("#2a6a6a"), "boots": Color("#1e4a4a"), "belt": Color("#6a4a2a"), "gold": Color("#c8a048"), "grip": Color("#6a4a2a"),
		"blade": Color("#c88a3a"), "blade_hi": Color("#f8e0a0"), "band": Color("#e06a3a"), "eye": Color("#0a0a10"), "belly": Color("#d8e8d0"),
		"kelp": Color("#4a7a2a"), "fin": Color("#e06a3a"), "eyewhite": Color("#f0e8c0"), "rope": Color("#d8c8a0"), "shell": Color("#f0c0a8"),
		"horse": Color("#8a94a0"), "horse2": Color("#646c78"), "redbelly": Color("#d83a2a"), "tooth": Color("#f8f4e8"), "iris": Color("#e8c020")})
	glubb.weapon_type = "fang"
	glubb.mounted = true
	glubb.hover = 8.0
	glubb.long_hair = false
	glubb.cape = false
	glubb.reach = 40.0
	glubb.front_pad = 14.0
	glubb.skills = {"leech": 0, "bloodthirst": 0, "again": 15, "cancel": 15}
	glubb.def = 3
	glubb.eva = 6
	var murk := _make("MURK", "HARPOON", 30, 16, 88, 10, x, fc, Color(0.55, 0.9, 1.0), {
		"hair": Color("#2a6a7a"), "skin": Color("#3a7a9a"), "tunic": Color("#3a7a9a"), "tunic2": Color("#2a5a7a"), "coat": Color("#3a7a9a"),
		"pants": Color("#2a5a7a"), "boots": Color("#1e4a5a"), "belt": Color("#6a4a2a"), "gold": Color("#c8a048"), "grip": Color("#6a4a2a"),
		"blade": Color("#c88a3a"), "blade_hi": Color("#f8e0a0"), "band": Color("#3ab0a0"), "eye": Color("#0a0a10"), "belly": Color("#d8e8e0"),
		"kelp": Color("#4a7a2a"), "fin": Color("#3ab0a0"), "eyewhite": Color("#f0e8c0"), "rope": Color("#d8c8a0"), "shell": Color("#f0d0b8")})
	murk.weapon_type = "spear"
	murk.long_hair = false
	murk.cape = false
	murk.size = 0.88
	murk.reach = 44.0
	murk.skills = {"again": 15, "cancel": 12, "surge": 25}
	murk.def = 4
	murk.eva = 8
	var lianhua := _make("LIANHUA", "REPEATER", 32, 16, 88, 10, x, fc, Color(1.0, 0.55, 0.45), {
		"hair": Color("#16101a"), "skin": Color("#f0caa4"), "tunic": Color("#b82a2a"), "tunic2": Color("#8a1e1e"), "coat": Color("#2a2228"),
		"pants": Color("#3a2a30"), "boots": Color("#1e1618"), "belt": Color("#c8a048"), "gold": Color("#d8b050"), "grip": Color("#7a4a26"),
		"blade": Color("#d4dae2"), "blade_hi": Color("#ffffff"), "band": Color("#e03a3a"), "eye": Color("#100808"), "rope": Color("#e8dcc0")})
	lianhua.weapon_type = "bow"
	lianhua.long_hair = false
	lianhua.cape = false
	lianhua.skills = {"again": 25, "triforce": 15}
	lianhua.def = 3
	lianhua.eva = 7
	var severino := _make("SEVERINO", "LEVER RIFLE", 32, 17, 82, 12, x, fc, Color(1.0, 0.8, 0.45), {
		"hair": Color("#1a120c"), "skin": Color("#c08a5a"), "tunic": Color("#d8c8a0"), "tunic2": Color("#b0a078"), "coat": Color("#8a5a32"),
		"pants": Color("#6a4a2a"), "boots": Color("#4a3018"), "belt": Color("#5a3a1a"), "gold": Color("#e0b848"), "grip": Color("#7a4a22"),
		"blade": Color("#b8c0c8"), "blade_hi": Color("#ffffff"), "band": Color("#c03020"), "eye": Color("#100808"), "hat": Color("#9a6a3a")})
	severino.weapon_type = "bow"
	severino.long_hair = false
	severino.cape = false
	severino.skills = {"vantage": 0, "luna": 15, "encore": 12}
	severino.def = 4
	severino.eva = 6
	var fernao := _make("FERNAO", "ARQUEBUS", 35, 17, 76, 10, x, fc, Color(1.0, 0.7, 0.4), {
		"hair": Color("#3a2618"), "skin": Color("#e0b088"), "tunic": Color("#6a5a3a"), "tunic2": Color("#4a3e28"), "coat": Color("#c8b890"),
		"pants": Color("#4a3a2a"), "boots": Color("#3a2618"), "belt": Color("#5a3a1e"), "gold": Color("#b89048"), "grip": Color("#6a4224"),
		"blade": Color("#a8b0b8"), "blade_hi": Color("#ffffff"), "band": Color("#3a2a1a"), "eye": Color("#100808"), "hat": Color("#4a3a28")})
	fernao.weapon_type = "bow"
	fernao.long_hair = false
	fernao.cape = false
	fernao.bulk = 0.3
	fernao.skills = {"pursuit": 0, "grit": 0}
	fernao.def = 6
	fernao.eva = 0
	var vance := _make("VANCE", "SILENT PISTOL", 29, 17, 88, 14, x, fc, Color(0.85, 0.85, 0.95), {
		"hair": Color("#2a2220"), "skin": Color("#e8c4a0"), "tunic": Color("#16141a"), "tunic2": Color("#0e0c10"), "coat": Color("#b8b8bc"),
		"pants": Color("#a0a0a6"), "boots": Color("#121014"), "belt": Color("#121014"), "gold": Color("#c8a048"), "grip": Color("#2a2628"),
		"blade": Color("#7a7a84"), "blade_hi": Color("#ffffff"), "band": Color("#f4f4f0"), "eye": Color("#0a0a0e"), "hat": Color("#f0eee8"),
		"iron": Color("#3a3a42")})
	vance.weapon_type = "bow"
	vance.long_hair = false
	vance.cape = false
	vance.skills = {"silencer": 8, "vantage": 0, "headshot": 8}
	vance.def = 2
	vance.eva = 9
	var salvo := _make("DON SALVO", "DRUM GUN", 34, 15, 78, 12, x, fc, Color(1.0, 0.85, 0.5), {
		"hair": Color("#8a8a8a"), "skin": Color("#d8aa84"), "tunic": Color("#16141a"), "tunic2": Color("#0e0c10"), "coat": Color("#1e1c22"),
		"pants": Color("#1a181e"), "boots": Color("#0e0c0e"), "belt": Color("#0e0c0e"), "gold": Color("#e0c050"), "grip": Color("#6a3e22"),
		"blade": Color("#4a4a52"), "blade_hi": Color("#ffffff"), "band": Color("#f0eee8"), "eye": Color("#100808"), "hat": Color("#f0eee8"),
		"iron": Color("#2e2e34"), "rose": Color("#d42040")})
	salvo.weapon_type = "bow"
	salvo.long_hair = false
	salvo.cape = false
	salvo.bulk = 0.4
	salvo.skills = {"dread": 0, "again": 15, "echo": 0}
	salvo.def = 4
	salvo.eva = 2
	var hollis := _make("HOLLIS", "REVOLVER", 32, 17, 86, 12, x, fc, Color(0.9, 0.8, 0.6), {
		"hair": Color("#5a3a22"), "skin": Color("#f0d0b0"), "tunic": Color("#b8986a"), "tunic2": Color("#8a7048"), "coat": Color("#b8986a"),
		"pants": Color("#5a4a3a"), "boots": Color("#2a1e18"), "belt": Color("#4a3422"), "gold": Color("#d0a840"), "grip": Color("#5a3a22"),
		"blade": Color("#8a8a94"), "blade_hi": Color("#ffffff"), "band": Color("#6a4a2a"), "eye": Color("#100808"), "hat": Color("#8a7a5a"),
		"cape": Color("#a08458")})
	hollis.weapon_type = "bow"
	hollis.long_hair = false
	hollis.cape = false
	hollis.skills = {"alert": 0, "assay": 0, "veteran": 0}
	hollis.def = 4
	hollis.eva = 6
	var vega := _make("VEGA", "RAY GUN", 33, 14, 82, 10, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#2a1e18"), "skin": Color("#f0d0b0"), "tunic": Color("#eceef0"), "tunic2": Color("#c8ccd2"), "coat": Color("#eceef0"),
		"pants": Color("#eceef0"), "boots": Color("#8a909a"), "belt": Color("#e06a20"), "gold": Color("#e0b040"), "grip": Color("#3a3e48"),
		"blade": Color("#c8ccd2"), "blade_hi": Color("#ffffff"), "band": Color("#e06a20"), "eye": Color("#100808"), "visor": Color("#d8a030"),
		"iron": Color("#9aa0aa"), "glow": Color("#50d0ff")})
	vega.weapon_type = "magitek"
	vega.long_hair = false
	vega.cape = false
	vega.bulk = 0.6
	vega.skills = {"meteor": 12, "poise": 0, "focus": 12}
	vega.def = 8
	vega.eva = 1
	var xeeb := _make("XEEB", "RAY PISTOL", 24, 17, 86, 10, x, fc, Color(0.6, 1.0, 0.7), {
		"hair": Color("#9aa4a0"), "skin": Color("#a8b4ae"), "tunic": Color("#c8ccd4"), "tunic2": Color("#a0a6b0"), "coat": Color("#c8ccd4"),
		"pants": Color("#a0a6b0"), "boots": Color("#5a6070"), "belt": Color("#5a6070"), "gold": Color("#c8d0d8"), "grip": Color("#5a6070"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "band": Color("#5a6070"), "eye": Color("#06060a"), "iron": Color("#4a5060"),
		"glow": Color("#60ff90")})
	xeeb.weapon_type = "magitek"
	xeeb.long_hair = false
	xeeb.cape = false
	xeeb.size = 0.82
	xeeb.skills = {"sidestep": 12, "cancel": 15, "endure": 0}
	xeeb.def = 3
	xeeb.eva = 12
	var unit7 := _make("UNIT-7", "BEAM TURRET", 28, 13, 88, 8, x, fc, Color(1.0, 0.45, 0.4), {
		"hair": Color("#3a3e48"), "skin": Color("#8a909a"), "tunic": Color("#7a808c"), "tunic2": Color("#565c68"), "coat": Color("#7a808c"),
		"pants": Color("#565c68"), "boots": Color("#3a3e48"), "belt": Color("#3a3e48"), "gold": Color("#d0a840"), "grip": Color("#3a3e48"),
		"blade": Color("#c8ccd2"), "blade_hi": Color("#ffffff"), "band": Color("#d0a030"), "eye": Color("#ff3a2a"), "iron": Color("#3a3e48"),
		"glow": Color("#ff4a3a")})
	unit7.weapon_type = "magitek"
	unit7.long_hair = false
	unit7.cape = false
	unit7.skills = {"headshot": 8, "detonate": 15, "cancel": 15, "lock-in": 0}
	unit7.def = 5
	unit7.eva = 8
	var rusty := _make("RUSTY", "BOOMERANG", 31, 15, 84, 12, x, fc, Color(1.0, 0.75, 0.45), {
		"hair": Color("#a8582a"), "skin": Color("#e8b088"), "tunic": Color("#b8a478"), "tunic2": Color("#8a7a54"), "coat": Color("#b8a478"),
		"pants": Color("#7a6a48"), "boots": Color("#5a3a20"), "belt": Color("#4a3018"), "gold": Color("#c8a048"), "grip": Color("#8a5a2a"),
		"blade": Color("#d8d0c0"), "blade_hi": Color("#ffffff"), "band": Color("#c83a2a"), "eye": Color("#10140a"), "hat": Color("#7a5a3a"),
		"band2": Color("#3a2a1a"), "wood": Color("#a86a32")})
	rusty.weapon_type = "bow"
	rusty.long_hair = false
	rusty.cape = false
	rusty.skills = {"again": 30, "alert": 0, "encore": 10}
	rusty.def = 3
	rusty.eva = 7
	var panos := _make("PANOS", "SLING", 32, 17, 86, 12, x, fc, Color(0.85, 1.0, 0.55), {
		"hair": Color("#3a2414"), "skin": Color("#e0a878"), "tunic": Color("#e0a878"), "tunic2": Color("#c08a5a"), "coat": Color("#b07a48"),
		"pants": Color("#6a4a30"), "boots": Color("#2a1e16"), "belt": Color("#6a4a2a"), "gold": Color("#c8a048"), "grip": Color("#6a4a2a"),
		"blade": Color("#9a9690"), "blade_hi": Color("#ffffff"), "band": Color("#4a7a2a"), "eye": Color("#100808"), "fur": Color("#6a4a30"),
		"horn": Color("#a89068"), "rope": Color("#c8b890")})
	panos.weapon_type = "bow"
	panos.long_hair = false
	panos.cape = false
	panos.skills = {"sidestep": 12, "bravado": 0, "hype": 12}
	panos.def = 3
	panos.eva = 9
	# batch 8: music, stage and whips
	var kogetsu := _make("KOGETSU", "SHAKUHACHI", 28, 15, 86, 8, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#1a1a1a"), "skin": Color("#d8a878"), "tunic": Color("#6a6e78"), "tunic2": Color("#4a4e58"), "coat": Color("#6a6e78"), "kesa": Color("#2a2a3a"), "straw": Color("#c8a868"),
		"pants": Color("#4a4e58"), "boots": Color("#c8a868"), "belt": Color("#2a2a3a"), "gold": Color("#c8a048"), "grip": Color("#d8c080"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a2a3a"), "eye": Color("#100808"), "glow": Color("#b8d0ff")})
	kogetsu.weapon_type = "tome"
	kogetsu.long_hair = false
	kogetsu.cape = false
	kogetsu.skills = {"echo": 0, "zen": 0, "miracle": 12}
	kogetsu.def = 2
	kogetsu.eva = 8
	var vittorio := _make("VITTORIO", "BATON", 28, 16, 88, 10, x, fc, Color(1.0, 0.88, 0.5), {
		"hair": Color("#f0f0f4"), "skin": Color("#e8b890"), "tunic": Color("#1a1a22"), "tunic2": Color("#0e0e14"), "coat": Color("#1a1a22"), "shirt": Color("#f4f4f8"),
		"arm": Color("#1a1a22"), "arm2": Color("#121218"), "cork": Color("#a87a50"), "baton": Color("#fafaf4"),
		"pants": Color("#1a1a22"), "boots": Color("#0a0a0e"), "belt": Color("#0a0a0e"), "gold": Color("#d8b048"), "grip": Color("#a87a50"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#d8b048"), "eye": Color("#100808"), "glow": Color("#ffd870")})
	vittorio.weapon_type = "tome"
	vittorio.long_hair = false
	vittorio.cape = false
	vittorio.skills = {"echo": 0, "encore": 10, "cancel": 12}
	vittorio.def = 2
	vittorio.eva = 6
	var nereus := _make("NEREUS", "GREAT CONCH", 32, 15, 82, 8, x, fc, Color(0.5, 0.95, 0.85), {
		"hair": Color("#e8ecf0"), "skin": Color("#a8c8b8"), "tunic": Color("#a8c8b8"), "tunic2": Color("#88a898"), "coat": Color("#3a8a78"),
		"arm": Color("#a8c8b8"), "arm2": Color("#88a898"), "scale": Color("#2a8a78"), "scale2": Color("#1a5a50"), "fin": Color("#58c0b0"),
		"shell": Color("#f0d8c0"), "shell2": Color("#e89880"), "coral": Color("#e85848"),
		"pants": Color("#2a8a78"), "boots": Color("#2a8a78"), "belt": Color("#c8a048"), "gold": Color("#c8a048"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#e85848"), "eye": Color("#100808"), "glow": Color("#80f0e0")})
	nereus.weapon_type = "tome"
	nereus.long_hair = false
	nereus.cape = false
	nereus.skills = {"echo": 0, "veteran": 0, "spite": 15}
	nereus.def = 3
	nereus.eva = 2
	var aello := _make("AELLO", "LYRE HARP", 26, 15, 84, 10, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#a86a38"), "skin": Color("#f0c8a0"), "tunic": Color("#78b8e8"), "tunic2": Color("#5890c0"), "coat": Color("#78b8e8"), "lip": Color("#c85868"),
		"wing": Color("#b88858"), "wing2": Color("#f0e0c0"), "talon": Color("#e8c040"), "claw": Color("#1a1a1a"), "harpwood": Color("#8a5a30"), "string": Color("#fff0c0"),
		"pants": Color("#b88858"), "boots": Color("#e8c040"), "belt": Color("#c8a048"), "gold": Color("#e8c050"), "grip": Color("#8a5a30"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#e8c050"), "eye": Color("#2a1810"), "glow": Color("#a8e0ff")})
	aello.weapon_type = "tome"
	aello.long_hair = false
	aello.cape = false
	aello.skills = {"grace": 0, "echo": 0, "deadeye": 15}
	aello.def = 1
	aello.eva = 12
	var vexx := _make("VEXX", "HELL GUITAR", 30, 16, 82, 12, x, fc, Color(1.0, 0.35, 0.3), {
		"hair": Color("#14101a"), "skin": Color("#c83838"), "tunic": Color("#1a1a20"), "tunic2": Color("#0e0e12"), "coat": Color("#1a1a20"), "wing": Color("#3a1a20"),
		"horn": Color("#e8dcc0"), "metal": Color("#c8ccd4"), "claw": Color("#14101a"), "guitar": Color("#e83a20"), "guitar2": Color("#ffb040"), "neck": Color("#2a1a12"),
		"pants": Color("#1a1a20"), "boots": Color("#0e0e12"), "belt": Color("#0e0e12"), "gold": Color("#c8a048"), "grip": Color("#2a1a12"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#e83a20"), "eye": Color("#ffe040"), "glow": Color("#ff5030")})
	vexx.weapon_type = "tome"
	vexx.long_hair = false
	vexx.cape = false
	vexx.skills = {"echo": 0, "bravado": 0, "hype": 12, "cancel": 12}
	vexx.def = 3
	vexx.eva = 6
	var samira := _make("SAMIRA", "DESERT VEIL", 26, 15, 86, 10, x, fc, Color(1.0, 0.8, 0.55), {
		"hair": Color("#1a1210"), "skin": Color("#d8a070"), "tunic": Color("#c83a6a"), "tunic2": Color("#a02a50"), "coat": Color("#c83a6a"), "top": Color("#c83a6a"),
		"veil": Color(1.0, 0.78, 0.88, 0.75), "gem": Color("#40d0c0"), "kohl": Color("#1a1210"), "lip": Color("#a83040"),
		"pants": Color("#e87898"), "boots": Color("#d8a070"), "belt": Color("#e8c050"), "gold": Color("#f0d060"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#f0d060"), "eye": Color("#100808"), "glow": Color("#f0c878")})
	samira.weapon_type = "tome"
	samira.long_hair = false
	samira.cape = false
	samira.skills = {"grace": 0, "pendulum": 0}
	samira.def = 1
	samira.eva = 14
	var leandre := _make("LEANDRE", "TRICK WAND", 28, 15, 86, 12, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#2a1a14"), "skin": Color("#e8c098"), "tunic": Color("#1e1a28"), "tunic2": Color("#121018"), "coat": Color("#1e1a28"), "shirt": Color("#f4f4f8"),
		"arm": Color("#1e1a28"), "arm2": Color("#141220"), "cape": Color("#141220"), "cape2": Color("#7a3ab0"), "hat": Color("#141218"),
		"mask": Color("#f4f0f8"), "plume": Color("#9a5ad0"), "wand": Color("#141218"),
		"pants": Color("#1e1a28"), "boots": Color("#0a0a0e"), "belt": Color("#0a0a0e"), "gold": Color("#d8b048"), "grip": Color("#141218"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#7a3ab0"), "eye": Color("#100808"), "glow": Color("#c890ff")})
	leandre.weapon_type = "tome"
	leandre.long_hair = false
	leandre.cape = false
	leandre.skills = {"sidestep": 15, "cancel": 12, "dread": 0}
	leandre.def = 2
	leandre.eva = 10
	var noira := _make("NOIRA", "BLACK LASH", 28, 15, 86, 14, x, fc, Color(1.0, 0.3, 0.45), {
		"hair": Color("#0e0a10"), "skin": Color("#f0d0c0"), "tunic": Color("#16121a"), "tunic2": Color("#0a080c"), "coat": Color("#16121a"), "lace": Color("#c81838"),
		"arm": Color("#16121a"), "arm2": Color("#0e0a10"), "mask": Color("#0a080c"), "lip": Color("#c81838"), "whip": Color("#1a1418"),
		"pants": Color("#16121a"), "boots": Color("#16121a"), "belt": Color("#0a080c"), "gold": Color("#c8ccd4"), "grip": Color("#0a080c"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#c81838"), "eye": Color("#4a1020")})
	noira.weapon_type = "whip"
	noira.long_hair = false
	noira.cape = false
	noira.skills = {"grace": 0, "cancel": 15, "dominate": 0}
	noira.def = 2
	noira.eva = 10
	var anselmo := _make("ANSELMO", "RAWHIDE WHIP", 34, 17, 82, 10, x, fc, Color(1.0, 0.7, 0.45), {
		"hair": Color("#2a1a12"), "skin": Color("#c89068"), "tunic": Color("#f0ece0"), "tunic2": Color("#c8c4b8"), "coat": Color("#a83020"), "shirt": Color("#f0ece0"),
		"poncho": Color("#a83020"), "poncho2": Color("#4a2a18"), "hat": Color("#1a1614"), "silver": Color("#d0d4dc"), "rope": Color("#a88858"), "stone": Color("#5a5048"), "whip": Color("#8a6038"),
		"pants": Color("#8a8a88"), "boots": Color("#3a2a20"), "belt": Color("#2a1a12"), "gold": Color("#d0d4dc"), "grip": Color("#6a4a30"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "band": Color("#a83020"), "eye": Color("#100808")})
	anselmo.weapon_type = "whip"
	anselmo.long_hair = false
	anselmo.cape = false
	anselmo.skills = {"disarm": 12, "counter": 12, "grit": 0}
	anselmo.def = 3
	anselmo.eva = 6
	# batch 9: casters and elementals
	var ariston := _make("ARISTON", "LOGOS SCROLL", 28, 15, 88, 12, x, fc, Color(1.0, 0.92, 0.6), {
		"hair": Color("#ecebe4"), "skin": Color("#d8a880"), "tunic": Color("#f0ebdc"), "tunic2": Color("#c8c0aa"), "coat": Color("#4a6a9a"),
		"arm": Color("#f0ebdc"), "arm2": Color("#c8c0aa"), "scroll": Color("#e8d8a8"), "scroll2": Color("#a8784a"),
		"pants": Color("#d8a880"), "boots": Color("#8a5a30"), "belt": Color("#8a5a30"), "gold": Color("#d8b048"), "grip": Color("#8a5a30"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#4a6a9a"), "eye": Color("#100808"), "glow": Color("#ffe890")})
	ariston.weapon_type = "tome"
	ariston.long_hair = false
	ariston.cape = false
	ariston.skills = {"cancel": 15, "focus": 12, "zen": 0, "reversal": 12}
	ariston.def = 2
	ariston.eva = 4
	var wolong := _make("WOLONG", "FEATHER FAN", 31, 16, 86, 8, x, fc, Color(0.7, 0.9, 1.0), {
		"hair": Color("#1a1a1e"), "skin": Color("#e0b890"), "tunic": Color("#e8ecf0"), "tunic2": Color("#b8c0cc"), "coat": Color("#f4f4f0"), "trim": Color("#2a3a78"),
		"arm": Color("#f4f4f0"), "arm2": Color("#c8ccd4"), "hat": Color("#141418"), "fan": Color("#fafaf6"), "fan2": Color("#b8b8b0"),
		"pants": Color("#e8ecf0"), "boots": Color("#1a1a1e"), "belt": Color("#2a3a78"), "gold": Color("#d8b048"), "grip": Color("#6a4a2a"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a3a78"), "eye": Color("#100808"), "glow": Color("#c8e8ff")})
	wolong.weapon_type = "tome"
	wolong.long_hair = false
	wolong.cape = false
	wolong.skills = {"veteran": 0, "poise": 0, "perfection": 0}
	wolong.def = 3
	wolong.eva = 6
	var bodhi := _make("BODHI", "LOTUS MUDRA", 30, 14, 84, 6, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#1e2440"), "skin": Color("#e0b078"), "tunic": Color("#e08a20"), "tunic2": Color("#b86a14"), "coat": Color("#e08a20"),
		"robe": Color("#e08a20"), "robe2": Color("#b0620e"),
		"pants": Color("#e08a20"), "boots": Color("#e0b078"), "belt": Color("#b0620e"), "gold": Color("#f0c850"), "grip": Color("#8a5a30"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#f0c850"), "eye": Color("#2a1a10"), "glow": Color("#ffe080")})
	bodhi.weapon_type = "tome"
	bodhi.long_hair = false
	bodhi.cape = false
	bodhi.skills = {"miracle": 15, "dread": 0, "reversal": 10, "awe": 0, "zen": 0, "poise": 0,}
	bodhi.def = 2
	bodhi.eva = 0
	var zezinho := _make("ZEZINHO", "WHIRLWIND", 24, 14, 88, 12, x, fc, Color(1.0, 0.45, 0.35), {
		"hair": Color("#14100e"), "skin": Color("#5a3a26"), "tunic": Color("#c82a20"), "tunic2": Color("#901a14"), "coat": Color("#c82a20"),
		"arm": Color("#5a3a26"), "arm2": Color("#4a2e1e"), "cap": Color("#d82a1e"), "pipe": Color("#a86a40"),
		"pants": Color("#c82a20"), "boots": Color("#5a3a26"), "belt": Color("#901a14"), "gold": Color("#d8b048"), "grip": Color("#a86a40"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#d82a1e"), "eye": Color("#100808"), "glow": Color("#e8d8b0")})
	zezinho.weapon_type = "tome"
	zezinho.long_hair = false
	zezinho.cape = false
	zezinho.size = 0.82
	zezinho.skills = {"sidestep": 25, "disarm": 12, "cancel": 15, "endure": 0}
	zezinho.def = 1
	zezinho.eva = 16
	var oyun := _make("OYUN", "SPIRIT DRUM", 30, 15, 84, 8, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#14121a"), "skin": Color("#d0a078"), "tunic": Color("#8a6a48"), "tunic2": Color("#6a5034"), "coat": Color("#8a6a48"), "fringe": Color("#c8a070"),
		"arm": Color("#8a6a48"), "arm2": Color("#6a5034"), "antler": Color("#e0d0b0"), "bead": Color("#2a2020"), "metal": Color("#c8ccd0"),
		"fur": Color("#e8e0d0"), "rim": Color("#7a5a38"), "hide": Color("#e8d4a8"), "paint": Color("#a82a20"),
		"pants": Color("#5a4030"), "boots": Color("#4a3424"), "belt": Color("#3a2a20"), "gold": Color("#c8a048"), "grip": Color("#6a4a2a"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a6a9a"), "eye": Color("#100808"), "glow": Color("#a8d8ff")})
	oyun.weapon_type = "tome"
	oyun.long_hair = false
	oyun.cape = false
	oyun.skills = {"miracle": 15, "favor": 0, "hex": 12, "terra": 30}
	oyun.def = 2
	oyun.eva = 6
	var zugra := _make("ZUGRA", "SKULL STAFF", 34, 16, 80, 10, x, fc, Color(0.55, 1.0, 0.4), {
		"hair": Color("#14140e"), "skin": Color("#6a9a3a"), "tunic": Color("#7a5a3a"), "tunic2": Color("#5a4028"), "coat": Color("#7a5a3a"),
		"arm": Color("#6a9a3a"), "arm2": Color("#557e2e"), "wrap": Color("#a8906a"), "fur": Color("#6a6460"), "bone": Color("#ece4cc"), "paint": Color("#f0f0e8"),
		"pants": Color("#5a4028"), "boots": Color("#3a2a1e"), "belt": Color("#3a2a1e"), "gold": Color("#b89040"), "grip": Color("#5a3e24"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#a83020"), "eye": Color("#100808"), "glow": Color("#70ff50")})
	zugra.weapon_type = "tome"
	zugra.long_hair = false
	zugra.cape = false
	zugra.size = 1.08
	zugra.skills = {"sap": 15, "grit": 0}
	zugra.def = 3
	zugra.eva = 2
	var zora := _make("ZORA", "CRYSTAL BALL", 27, 15, 86, 10, x, fc, Color(0.6, 1.0, 0.8), {
		"hair": Color("#1a1210"), "skin": Color("#d8a880"), "tunic": Color("#5a2a6a"), "tunic2": Color("#7a3a3a"), "coat": Color("#5a2a6a"),
		"blouse": Color("#e8dcc8"), "shawl": Color("#a83a4a"), "fringe": Color("#e8c050"), "scarf": Color("#7a3aa8"), "kohl": Color("#1a1210"), "lip": Color("#a83040"),
		"crystal": Color(0.75, 0.95, 0.95, 0.8), "arm": Color("#e8dcc8"), "arm2": Color("#c8bca8"),
		"pants": Color("#5a2a6a"), "boots": Color("#2a1a14"), "belt": Color("#e8c050"), "gold": Color("#f0d060"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#7a3aa8"), "eye": Color("#100808"), "glow": Color("#90ffc8")})
	zora.weapon_type = "tome"
	zora.long_hair = false
	zora.cape = false
	zora.skills = {"vantage": 0, "sidestep": 15, "hex": 12}
	zora.def = 1
	zora.eva = 10
	var azar := _make("AZAR", "HELLFIRE", 40, 17, 70, 8, x, fc, Color(1.0, 0.55, 0.2), {
		"hair": Color("#140c0c"), "skin": Color("#c8401e"), "tunic": Color("#c8401e"), "tunic2": Color("#9a2e14"), "coat": Color("#c8401e"),
		"arm": Color("#c8401e"), "arm2": Color("#a03418"), "wing": Color("#3a2224"), "horn": Color("#2a1c18"), "turban": Color("#f0e8d8"), "gem": Color("#30c0e0"),
		"sash": Color("#d8a830"), "flame": Color("#ff8a1e"), "flame2": Color("#ffe070"),
		"pants": Color("#4a1e5a"), "boots": Color("#d8a830"), "belt": Color("#d8a830"), "gold": Color("#f0c040"), "grip": Color("#d8a830"),
		"blade": Color("#ff9a30"), "blade_hi": Color("#fff2a0"), "band": Color("#d8a830"), "eye": Color("#ffe040"), "glow": Color("#ff8a30")})
	azar.weapon_type = "tome"
	azar.long_hair = false
	azar.cape = false
	azar.size = 1.1
	azar.skills = {"ignis": 15}
	azar.def = 5
	azar.eva = 2
	var galene := _make("GALENE", "SEA FOAM", 26, 15, 86, 8, x, fc, Color(0.5, 0.9, 1.0), {
		"hair": Color("#3aa0d8"), "skin": Color("#d8ecec"), "tunic": Color("#2a9a98"), "tunic2": Color("#1e7472"), "coat": Color("#2a9a98"),
		"arm": Color("#d8ecec"), "arm2": Color("#b8d0d0"), "water": Color(0.25, 0.65, 0.95, 0.85), "water2": Color(0.45, 0.82, 1.0, 0.85), "foam": Color("#f0fcff"),
		"shell": Color("#f0c8b8"), "lip": Color("#c86878"),
		"pants": Color("#2a9a98"), "boots": Color("#d8ecec"), "belt": Color("#1e7472"), "gold": Color("#e8d070"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#3aa0d8"), "eye": Color("#10283a"), "glow": Color("#80d8ff")})
	galene.weapon_type = "tome"
	galene.long_hair = false
	galene.cape = false
	galene.skills = {"grace": 0, "regen": 12, "absorb": 10}
	galene.def = 1
	galene.eva = 12
	var cindra := _make("CINDRA", "WILDFIRE", 25, 16, 84, 12, x, fc, Color(1.0, 0.6, 0.25), {
		"hair": Color("#ff7a1a"), "skin": Color("#e0a070"), "tunic": Color("#b8261a"), "tunic2": Color("#8a1a12"), "coat": Color("#b8261a"),
		"arm": Color("#e0a070"), "arm2": Color("#c08860"), "flame": Color("#ff7a1a"), "flame2": Color("#ffc040"), "flame3": Color("#fff4b0"), "char": Color("#2a2020"),
		"lip": Color("#a82a20"),
		"pants": Color("#b8261a"), "boots": Color("#e0a070"), "belt": Color("#2a2020"), "gold": Color("#f0c040"), "grip": Color("#2a2020"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#ff7a1a"), "eye": Color("#ffd040"), "glow": Color("#ff9a30")})
	cindra.weapon_type = "tome"
	cindra.long_hair = false
	cindra.cape = false
	cindra.skills = {"grace": 0, "meteor": 12, "hype": 10}
	cindra.def = 1
	cindra.eva = 12
	var myrtle := _make("MYRTLE", "BLOSSOM", 25, 15, 86, 8, x, fc, Color(0.65, 1.0, 0.55), {
		"hair": Color("#a8481e"), "skin": Color("#f0cca8"), "tunic": Color("#4a9a3a"), "tunic2": Color("#7ac04a"), "coat": Color("#4a9a3a"),
		"arm": Color("#f0cca8"), "arm2": Color("#d8b090"), "wing": Color(0.85, 1.0, 0.9, 0.45), "vine": Color("#3a7a2a"), "antenna": Color("#5a3a20"),
		"bloom": Color("#f088b0"), "lip": Color("#c85868"),
		"pants": Color("#4a9a3a"), "boots": Color("#f0cca8"), "belt": Color("#3a7a2a"), "gold": Color("#f0d060"), "grip": Color("#6a4a2a"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#f088b0"), "eye": Color("#1a3010"), "glow": Color("#b8ff90")})
	myrtle.weapon_type = "tome"
	myrtle.long_hair = false
	myrtle.cape = false
	myrtle.skills = {"grace": 0, "regen": 12, "sap": 12}
	myrtle.def = 1
	myrtle.eva = 13
	var abel := _make("ABEL", "GRAVE CHAINS", 27, 17, 84, 10, x, fc, Color(0.6, 0.95, 1.0), {
		"hair": Color("#d8f0f4"), "skin": Color("#b8dce4"), "tunic": Color("#8ab8c8"), "tunic2": Color("#6a98aa"), "coat": Color("#7aa8ba"),
		"arm": Color("#8ab8c8"), "arm2": Color("#6a98aa"), "chain": Color("#a8b4bc"), "chain2": Color("#6a7880"), "lock": Color("#8a8a70"),
		"wisp": Color(0.72, 0.9, 0.96, 0.75), "cravat": Color("#e8f4f8"),
		"pants": Color("#6a98aa"), "boots": Color("#6a98aa"), "belt": Color("#4a7888"), "gold": Color("#c8d8c0"), "grip": Color("#6a7880"),
		"whip": Color("#a8b4bc"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#4a7888"), "eye": Color("#0a1a24"), "glow": Color("#a8f0ff")})
	abel.weapon_type = "whip"
	abel.long_hair = false
	abel.cape = false
	abel.reach = 44.0
	abel.skills = {"phase": 0, "spite": 30, "hex": 12, "grudge": 30}
	abel.def = 0
	abel.eva = 14
	var clatter := _make("CLATTER", "CROCKERY", 22, 14, 86, 12, x, fc, Color(0.7, 1.0, 0.6), {
		"hair": Color("#c8f0b0"), "skin": Color("#a8e898"), "tunic": Color("#a8e898"), "tunic2": Color("#7ac06a"), "coat": Color("#a8e898"),
		"arm": Color("#a8e898"), "arm2": Color("#86c878"), "wisp": Color(0.66, 0.92, 0.58, 0.7), "mouth": Color("#1a3a14"),
		"plate": Color("#f0ece0"), "plate2": Color("#3a6ab0"), "book": Color("#8a2a2a"), "candle": Color("#e8d8a0"), "flame": Color("#ffd040"),
		"pants": Color("#7ac06a"), "boots": Color("#7ac06a"), "belt": Color("#5a9a4a"), "gold": Color("#d8c060"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#5a9a4a"), "eye": Color("#0e2a0a"), "glow": Color("#b0ff90")})
	clatter.weapon_type = "tome"
	clatter.long_hair = false
	clatter.cape = false
	clatter.size = 0.86
	clatter.skills = {"phase": 0, "disarm": 12, "cancel": 12, "rattle": 0}
	clatter.def = 0
	clatter.eva = 16
	var zafar := _make("ZAFAR", "THREE WISHES", 32, 15, 84, 10, x, fc, Color(0.5, 0.8, 1.0), {
		"hair": Color("#14142a"), "skin": Color("#3a8ad8"), "tunic": Color("#3a8ad8"), "tunic2": Color("#2a6ab0"), "coat": Color("#3a8ad8"),
		"arm": Color("#3a8ad8"), "arm2": Color("#2e74bc"), "smoke": Color(0.42, 0.62, 0.95, 0.9), "smoke2": Color(0.62, 0.8, 1.0, 0.75),
		"vest": Color("#7a2a8a"), "sash": Color("#e04a6a"), "cuff": Color("#e8c040"),
		"pants": Color("#7a2a8a"), "boots": Color("#3a8ad8"), "belt": Color("#e04a6a"), "gold": Color("#f0d050"), "grip": Color("#e8c040"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#e8c040"), "eye": Color("#0a0a1a"), "glow": Color("#ff90f0")})
	zafar.weapon_type = "tome"
	zafar.long_hair = false
	zafar.cape = false
	zafar.size = 1.06
	zafar.skills = {"phase": 0, "roulette": 12, "luck": 5}
	zafar.def = 2
	zafar.eva = 6
	var husk := _make("HUSK", "HUNGER", 24, 16, 84, 12, x, fc, Color(0.75, 0.6, 1.0), {
		"hair": Color("#100c16"), "skin": Color("#16121c"), "shade": Color("#16121c"), "shade2": Color("#2c2438"), "rim": Color("#5a4a78"),
		"mask": Color("#f0ece4"), "mask2": Color("#b8b0a8"), "mark": Color("#a01828"),
		"tunic": Color("#16121c"), "tunic2": Color("#100c16"), "coat": Color("#16121c"), "arm": Color("#16121c"), "arm2": Color("#100c16"),
		"pants": Color("#16121c"), "boots": Color("#16121c"), "belt": Color("#16121c"), "gold": Color("#f0ece4"), "grip": Color("#16121c"),
		"blade": Color("#f0ece4"), "blade_hi": Color("#ffffff"), "band": Color("#a01828"), "eye": Color("#ffd040"), "glow": Color("#e02040")})
	husk.weapon_type = "fang"
	husk.long_hair = false
	husk.cape = false
	husk.reach = 30.0
	husk.skills = {"leech": 0, "phase": 0, "predator": 0}
	husk.def = 0
	husk.eva = 14
	var myriad := _make("MYRIAD", "MANY MAWS", 54, 18, 66, 6, x, fc, Color(0.75, 0.55, 1.0), {
		"hair": Color("#100c16"), "skin": Color("#141018"), "shade": Color("#141018"), "shade2": Color("#2a2234"), "rim": Color("#5a4a78"),
		"mask": Color("#f0ece4"), "mask2": Color("#b8b0a8"), "mark": Color("#a01828"),
		"tunic": Color("#141018"), "tunic2": Color("#100c16"), "coat": Color("#141018"), "arm": Color("#141018"), "arm2": Color("#100c16"),
		"pants": Color("#141018"), "boots": Color("#141018"), "belt": Color("#141018"), "gold": Color("#f0ece4"), "grip": Color("#141018"),
		"blade": Color("#f0ece4"), "blade_hi": Color("#ffffff"), "band": Color("#a01828"), "eye": Color("#ffd040"), "glow": Color("#e02040")})
	myriad.weapon_type = "fang"
	myriad.long_hair = false
	myriad.cape = false
	myriad.bulk = 2.0
	myriad.reach = 46.0
	myriad.front_pad = 12.0
	myriad.skills = {"dread": 0, "leech": 0, "phase": 0}
	myriad.def = 0
	myriad.eva = -13
	var vorax := _make("VORAX", "SHADOW CLAWS", 40, 17, 80, 10, x, fc, Color(0.75, 0.55, 1.0), {
		"hair": Color("#100c16"), "skin": Color("#16121c"), "shade": Color("#16121c"), "shade2": Color("#2c2438"), "rim": Color("#5a4a78"),
		"mask": Color("#f0ece4"), "mask2": Color("#b8b0a8"), "mark": Color("#a01828"), "claw": Color("#e8e4dc"),
		"tunic": Color("#16121c"), "tunic2": Color("#100c16"), "coat": Color("#16121c"), "arm": Color("#16121c"), "arm2": Color("#100c16"),
		"pants": Color("#16121c"), "boots": Color("#16121c"), "belt": Color("#16121c"), "gold": Color("#f0ece4"), "grip": Color("#16121c"),
		"blade": Color("#e8e4dc"), "blade_hi": Color("#ffffff"), "band": Color("#a01828"), "eye": Color("#ffd040"), "glow": Color("#e02040")})
	vorax.weapon_type = "claw"
	vorax.long_hair = false
	vorax.cape = false
	vorax.bulk = 2.0
	vorax.size = 1.2
	vorax.reach = 40.0
	vorax.front_pad = 3.0
	vorax.skills = {"leech": 0, "bloodthirst": 0, "phase": 0}
	vorax.def = 0
	vorax.eva = 2
	var ashmane := _make("ASHMANE", "BLACK FLAME", 32, 16, 84, 12, x, fc, Color(0.7, 0.5, 1.0), {
		"hair": Color("#e8e4ea"), "skin": Color("#16121c"), "shade": Color("#16121c"), "shade2": Color("#2c2438"), "rim": Color("#6a5a8a"),
		"mask": Color("#f0ece4"), "mask2": Color("#b8b0a8"), "mark": Color("#a01828"), "bone": Color("#e8e4dc"), "bone2": Color("#a8a098"),
		"tunic": Color("#16121c"), "tunic2": Color("#100c16"), "coat": Color("#16121c"), "arm": Color("#16121c"), "arm2": Color("#100c16"),
		"pants": Color("#16121c"), "boots": Color("#16121c"), "belt": Color("#16121c"), "gold": Color("#e8e4dc"), "grip": Color("#16121c"),
		"blade": Color("#e8e4dc"), "blade_hi": Color("#ffffff"), "band": Color("#a01828"), "eye": Color("#ffd040"), "glow": Color("#9a60ff")})
	ashmane.weapon_type = "tome"
	ashmane.long_hair = false
	ashmane.cape = false
	ashmane.skills = {"dread": 0, "eclipse": 12, "phase": 0}
	ashmane.def = 0
	ashmane.eva = 3
	var ordrun := _make("ORDRUN", "PHYLACTERY", 25, 16, 84, 10, x, fc, Color(0.55, 1.0, 0.6), {
		"hair": Color("#ddd2b6"), "skin": Color("#ddd2b6"), "bone": Color("#ddd2b6"), "bone2": Color("#a89c80"),
		"tunic": Color("#3a2a4a"), "tunic2": Color("#2a1e36"), "coat": Color("#3a2a4a"), "robe": Color("#3a2a4a"), "robe2": Color("#24182e"), "trim": Color("#7a6a30"),
		"arm": Color("#3a2a4a"), "arm2": Color("#2a1e36"), "crown": Color("#a89040"), "gem": Color("#60ff80"),
		"pants": Color("#2a1e36"), "boots": Color("#2a1e36"), "belt": Color("#7a6a30"), "gold": Color("#c8a848"), "grip": Color("#4a3a2a"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#7a6a30"), "eye": Color("#70ff80"), "glow": Color("#70ff80")})
	ordrun.weapon_type = "tome"
	ordrun.long_hair = false
	ordrun.cape = false
	ordrun.skills = {"leech": 0, "revive": 0, "hex": 12}
	ordrun.def = 1
	ordrun.eva = 10
	var jack := _make("JACK", "HARVEST SCYTHE", 32, 18, 80, 12, x, fc, Color(1.0, 0.75, 0.3), {
		"hair": Color("#e0c060"), "skin": Color("#c8a870"), "sack": Color("#c8a870"), "sack2": Color("#9a7c4c"), "stitch": Color("#3a2a18"),
		"straw": Color("#e8c860"), "straw2": Color("#b8943a"), "hat": Color("#a8884a"), "hat2": Color("#7a6034"), "patch": Color("#a83a2a"),
		"tunic": Color("#5a6a8a"), "tunic2": Color("#46546e"), "coat": Color("#5a6a8a"), "arm": Color("#5a6a8a"), "arm2": Color("#46546e"),
		"pants": Color("#6a5a3a"), "boots": Color("#3a2e20"), "belt": Color("#3a2e20"), "gold": Color("#c8a048"), "grip": Color("#6a4a28"),
		"blade": Color("#9aa0a4"), "blade_hi": Color("#e0e8ec"), "band": Color("#a83a2a"), "eye": Color("#ff9a20"), "glow": Color("#ff9a20")})
	jack.weapon_type = "scythe"
	jack.long_hair = false
	jack.cape = false
	jack.reach = 44.0
	jack.skills = {"dread": 0, "sever": 12, "vantage": 0}
	jack.def = 2
	jack.eva = 6
	var amoretta := _make("AMORETTA", "HEART BOW", 29, 14, 88, 10, x, fc, Color(1.0, 0.6, 0.8), {
		"hair": Color("#f0c858"), "hair2": Color("#c89838"), "skin": Color("#f4d0b8"), "tunic": Color("#f4f0ec"), "tunic2": Color("#d4cccc"), "coat": Color("#f4f0ec"), "sash": Color("#e85890"),
		"blush": Color("#f09098"), "lip": Color("#d06070"), "wing": Color("#f8c0d4"), "wing2": Color("#fff0f4"), "talon": Color("#f0c040"), "claw": Color("#2a1a1a"), "quiver": Color("#b06848"),
		"string": Color("#fff4e0"), "heart": Color("#ff4a7a"), "pants": Color("#f8c0d4"), "boots": Color("#f0c040"), "belt": Color("#e85890"), "gold": Color("#f0c050"), "grip": Color("#c09060"),
		"blade": Color("#ff4a7a"), "blade_hi": Color("#ffffff"), "band": Color("#e85890"), "eye": Color("#3a2018"), "glow": Color("#ff80b0")})
	amoretta.weapon_type = "bow"
	amoretta.long_hair = false
	amoretta.cape = false
	amoretta.skills = {"hex": 25, "disarm": 25, "perfection": 0, "favor": 0}
	amoretta.def = 2
	amoretta.eva = 12
	var halcyon := _make("HALCYON", "SKY SABRE", 32, 17, 82, 8, x, fc, Color(0.6, 0.8, 1.0), {
		"hair": Color("#3a2a20"), "skin": Color("#e0b090"), "tunic": Color("#2a4a8a"), "tunic2": Color("#1c3468"), "coat": Color("#2a4a8a"), "plate": Color("#a8b4c4"), "plate_hi": Color("#e0e8f0"),
		"wing": Color("#5a6a88"), "wing2": Color("#c8d4e8"), "talon": Color("#e0b030"), "claw": Color("#1a1a1a"), "shield": Color("#2a4a8a"), "shield2": Color("#3a62a8"),
		"pants": Color("#5a6a88"), "boots": Color("#e0b030"), "belt": Color("#5a3a22"), "gold": Color("#d8b048"), "grip": Color("#5a3a22"),
		"blade": Color("#d8e0e8"), "blade_hi": Color("#ffffff"), "band": Color("#d8b048"), "eye": Color("#1a1010"), "glow": Color("#a0c8ff")})
	halcyon.weapon_type = "sword"
	halcyon.long_hair = false
	halcyon.cape = false
	halcyon.skills = {"parry": 15, "rattle": 0, "deadeye": 15}
	halcyon.def = 6
	halcyon.eva = 4
	var suparna := _make("SUPARNA", "SUN SPEAR", 33, 18, 84, 12, x, fc, Color(1.0, 0.8, 0.3), {
		"hair": Color("#c83a28"), "skin": Color("#e8b040"), "face": Color("#f4f0e8"), "beak": Color("#f0c030"), "eyecol": Color("#ff8020"), "wing": Color("#c83a28"), "wing2": Color("#f0c040"),
		"talon": Color("#f0c030"), "claw": Color("#2a1a10"), "tunic": Color("#b82a2a"), "tunic2": Color("#8a1c1c"), "coat": Color("#b82a2a"), "gem": Color("#40c0a0"), "tassel": Color("#e02828"),
		"pants": Color("#c83a28"), "boots": Color("#f0c030"), "belt": Color("#f8d040"), "gold": Color("#f8d040"), "grip": Color("#8a2a1a"),
		"blade": Color("#f8d860"), "blade_hi": Color("#ffffff"), "band": Color("#f8d040"), "eye": Color("#1a0a00"), "glow": Color("#ffd060")})
	suparna.weapon_type = "spear"
	suparna.long_hair = false
	suparna.cape = false
	suparna.reach = 46.0
	suparna.skills = {"luna": 15, "pursuit": 0, "favor": 0}
	suparna.def = 4
	suparna.eva = 6
	var bubo := _make("BUBO", "TALONS", 20, 13, 90, 12, x, fc, Color(1.0, 0.85, 0.55), {
		"hair": Color("#a8784a"), "body": Color("#a8784a"), "body2": Color("#7a5434"), "belly": Color("#f0dcb4"), "face": Color("#f4e8d0"), "wing": Color("#8a5e38"),
		"eyecol": Color("#ffb030"), "beak": Color("#e8c060"), "talon": Color("#e8c060"), "claw": Color("#2a1a10"), "scarf": Color("#d83a3a"),
		"skin": Color("#a8784a"), "tunic": Color("#a8784a"), "tunic2": Color("#7a5434"), "coat": Color("#a8784a"), "pants": Color("#7a5434"), "boots": Color("#e8c060"), "belt": Color("#d83a3a"),
		"gold": Color("#e8c060"), "grip": Color("#7a5434"), "blade": Color("#2a1a10"), "blade_hi": Color("#ffffff"), "band": Color("#d83a3a"), "eye": Color("#1a0e06"), "glow": Color("#ffd080")})
	bubo.weapon_type = "claw"
	bubo.long_hair = false
	bubo.cape = false
	bubo.reach = 28.0
	bubo.skills = {"endure": 0, "alert": 0, "sidestep": 15, "shock": 0, "bane": 10}
	bubo.def = 1
	bubo.eva = 22
	var fukumaru := _make("FUKUMARU", "KATANA", 24, 16, 88, 16, x, fc, Color(0.8, 0.9, 1.0), {
		"hair": Color("#7a7a80"), "body": Color("#7a7a80"), "body2": Color("#55555c"), "belly": Color("#d8d8dc"), "face": Color("#f0f0f0"), "wing": Color("#606068"),
		"eyecol": Color("#ffcc30"), "beak": Color("#d8b060"), "talon": Color("#d8b060"), "claw": Color("#1a1a1a"), "sash": Color("#b82a2a"), "hat": Color("#d8b878"), "cord": Color("#7a3a22"),
		"scabbard": Color("#1a1a20"), "skin": Color("#7a7a80"), "tunic": Color("#7a7a80"), "tunic2": Color("#55555c"), "coat": Color("#7a7a80"), "pants": Color("#55555c"), "boots": Color("#d8b060"),
		"belt": Color("#b82a2a"), "gold": Color("#d8b048"), "grip": Color("#2a2a3a"), "blade": Color("#e0e8f0"), "blade_hi": Color("#ffffff"), "band": Color("#b82a2a"), "eye": Color("#100c08"), "glow": Color("#e0f0ff")})
	fukumaru.weapon_type = "katana"
	fukumaru.long_hair = false
	fukumaru.cape = false
	fukumaru.reach = 30.0
	fukumaru.skills = {"endure": 0, "astra": 10, "alert": 0, "riposte": 15, "deathmatch": 35}
	fukumaru.def = 3
	fukumaru.eva = 12
	var melissa := _make("MELISSA", "STINGER", 25, 16, 86, 12, x, fc, Color(1.0, 0.9, 0.3), {
		"hair": Color("#f4e4b8"), "skin": Color("#2e2630"), "tunic": Color("#f0c020"), "tunic2": Color("#1a1418"), "coat": Color("#f0c020"), "stripe": Color("#1a1418"), "fuzz": Color("#f8e070"),
		"bugeye": Color("#a03018"), "eyehi": Color("#ffd8a0"), "hair2": Color("#d0b880"), "lip": Color("#c06070"), "wingglass": Color(0.88, 0.96, 1.0, 0.6), "vein": Color("#7890a8"), "stinger": Color("#1a1418"),
		"arm": Color("#2e2630"), "arm2": Color("#241e26"), "pants": Color("#1a1418"), "boots": Color("#2e2630"), "belt": Color("#1a1418"), "gold": Color("#f0c020"), "grip": Color("#1a1418"),
		"blade": Color("#1a1418"), "blade_hi": Color("#ffffff"), "band": Color("#f0c020"), "eye": Color("#3a1a10"), "glow": Color("#b8ff60")})
	melissa.weapon_type = "claw"
	melissa.long_hair = false
	melissa.cape = false
	melissa.size = 0.9
	melissa.reach = 30.0
	melissa.skills = {"sap": 40, "again": 12, "sidestep": 10, "hurrah": 0, "endure": 0}
	melissa.def = 3
	melissa.eva = 12
	var gorgol := _make("GORGOL", "STONE SPEAR", 34, 16, 80, 8, x, fc, Color(0.75, 0.75, 0.85), {
		"hair": Color("#4a4a50"), "skin": Color("#8a8a92"), "skin_hi": Color("#a8a8b0"), "crack": Color("#4a4a52"), "moss": Color("#5a7a3a"), "membrane": Color("#6a6a74"), "horn": Color("#4a4a50"),
		"claw": Color("#2a2a30"), "iron": Color("#5a5a62"), "tunic": Color("#4a3a2a"), "tunic2": Color("#3a2c20"), "coat": Color("#4a3a2a"), "arm": Color("#8a8a92"), "arm2": Color("#70707a"),
		"pants": Color("#8a8a92"), "boots": Color("#70707a"), "belt": Color("#3a2a1a"), "gold": Color("#a8a8b0"), "grip": Color("#3a3030"),
		"blade": Color("#7a8088"), "blade_hi": Color("#c0c8d0"), "band": Color("#4a3a2a"), "eye": Color("#ff7a20"), "glow": Color("#ff9a40")})
	gorgol.weapon_type = "spear"
	gorgol.long_hair = false
	gorgol.cape = false
	gorgol.size = 1.1
	gorgol.bulk = 0.6
	gorgol.reach = 48.0
	gorgol.skills = {"ward": 0, "grit": 0}
	gorgol.def = 7
	gorgol.eva = 0
	var noctule := _make("NOCTULE", "FANGS", 30, 17, 84, 10, x, fc, Color(0.8, 0.5, 1.0), {
		"hair": Color("#6e4e3c"), "fur": Color("#6e4e3c"), "fur2": Color("#94704e"), "membrane": Color("#3c2a40"), "bone": Color("#a88a90"), "inner": Color("#c87878"), "claw": Color("#e0d8d0"), "nose": Color("#2a1a1a"),
		"mouth": Color("#6a1a20"), "fang": Color("#ffffff"), "skin": Color("#5a4038"), "tunic": Color("#5a4038"), "tunic2": Color("#3a2a2e"), "coat": Color("#5a4038"),
		"pants": Color("#3a2a2e"), "boots": Color("#3a2a2e"), "belt": Color("#3a2a2e"), "gold": Color("#e0d8d0"), "grip": Color("#3a2a2e"),
		"blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#6a1a20"), "eye": Color("#ff3030"), "glow": Color("#ff4060")})
	noctule.weapon_type = "fang"
	noctule.long_hair = false
	noctule.cape = false
	noctule.reach = 30.0
	noctule.skills = {"leech": 0, "deadeye": 15, "sidestep": 10, "nox": 12}
	noctule.def = 1
	noctule.eva = 14
	var aquila := _make("AQUILA", "TALONS", 30, 16, 86, 14, x, fc, Color(1.0, 0.95, 0.75), {
		"hair": Color("#f4f0e8"), "body": Color("#5a3a22"), "body2": Color("#46301c"), "belly": Color("#6e4a2c"), "head": Color("#f4f0e8"), "beak": Color("#f0c030"), "eyecol": Color("#f0c030"),
		"wing": Color("#4e321e"), "wing2": Color("#2e1e12"), "tail": Color("#f4f0e8"), "talon": Color("#f0c030"), "claw": Color("#1a1a1a"),
		"skin": Color("#5a3a22"), "tunic": Color("#5a3a22"), "tunic2": Color("#46301c"), "coat": Color("#5a3a22"), "pants": Color("#46301c"), "boots": Color("#f0c030"), "belt": Color("#46301c"),
		"gold": Color("#f0c030"), "grip": Color("#46301c"), "blade": Color("#1a1a1a"), "blade_hi": Color("#ffffff"), "band": Color("#f4f0e8"), "eye": Color("#1a0a00"), "glow": Color("#fff0c0")})
	aquila.weapon_type = "claw"
	aquila.long_hair = false
	aquila.cape = false
	aquila.reach = 32.0
	aquila.skills = {"assay": 0, "deadeye": 30, "pursuit": 0, "predator": 0}
	aquila.def = 2
	aquila.eva = 12
	var pyralis := _make("PYRALIS", "SUNFIRE", 26, 15, 84, 10, x, fc, Color(1.0, 0.6, 0.2), {
		"hair": Color("#ffb030"), "body": Color("#d83a1e"), "body2": Color("#a82a14"), "belly": Color("#f08a2a"), "head": Color("#e84a20"), "beak": Color("#f8d040"), "eyecol": Color("#fff080"),
		"wing": Color("#e0481e"), "wing2": Color("#f8b030"), "tail": Color("#f06a1e"), "talon": Color("#f8c040"), "claw": Color("#3a1a0a"), "flame": Color("#ffb030"), "flame2": Color("#fff4a0"),
		"skin": Color("#d83a1e"), "tunic": Color("#d83a1e"), "tunic2": Color("#a82a14"), "coat": Color("#d83a1e"), "pants": Color("#a82a14"), "boots": Color("#f8c040"), "belt": Color("#a82a14"),
		"gold": Color("#f8d040"), "grip": Color("#a82a14"), "blade": Color("#3a1a0a"), "blade_hi": Color("#ffffff"), "band": Color("#f8d040"), "eye": Color("#3a0a00"), "glow": Color("#ffa040")})
	pyralis.weapon_type = "claw"
	pyralis.long_hair = false
	pyralis.cape = false
	pyralis.reach = 32.0
	pyralis.skills = {"regen": 12, "miracle": 12, "ignis": 15, "revive": 0}
	pyralis.def = 3
	pyralis.eva = 8
	var skritch := _make("SKRITCH", "INCISORS", 28, 15, 86, 10, x, fc, Color(0.8, 0.75, 0.6), {
		"hair": Color("#6e6258"), "skin": Color("#6e6258"), "tunic": Color("#6e6258"), "tunic2": Color("#4a4038"), "coat": Color("#6e6258"), "pants": Color("#4a4038"), "boots": Color("#4a4038"), "belt": Color("#4a4038"), "gold": Color("#e0c060"), "grip": Color("#4a4038"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#4a4038"), "eye": Color("#ff3a2a"), "glow": Color("#ff6a50"), "fur": Color("#6e6258"), "fur2": Color("#4a4038"), "belly": Color("#a89a88"), "paw": Color("#d89a98"), "tail": Color("#d89a98"), "inner": Color("#e0a0a8"), "nose": Color("#d07080"), "fang": Color("#f0d060"), "whisker": Color("#e8e0d0"), "mouth": Color("#5a1a20")})
	skritch.weapon_type = "fang"
	skritch.long_hair = false
	skritch.cape = false
	skritch.front_pad = 8.0
	skritch.reach = 34.0
	skritch.skills = {"leech": 0, "blight": 0, "sap": 30, "desperado": 0}
	skritch.def = 2
	skritch.eva = 16
	var mako := _make("MAKO", "TEETH", 36, 17, 82, 12, x, fc, Color(0.6, 0.8, 1.0), {
		"hair": Color("#6a7c90"), "skin": Color("#6a7c90"), "tunic": Color("#6a7c90"), "tunic2": Color("#4a5868"), "coat": Color("#6a7c90"), "pants": Color("#4a5868"), "boots": Color("#4a5868"), "belt": Color("#4a5868"), "gold": Color("#e0c060"), "grip": Color("#4a5868"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#4a5868"), "eye": Color("#0a0a10"), "glow": Color("#80c0ff"), "fur": Color("#6a7c90"), "fur2": Color("#4a5868"), "belly": Color("#e8eef0"), "paw": Color("#4a5868"), "mouth": Color("#7a1a28"), "fang": Color("#ffffff")})
	mako.weapon_type = "fang"
	mako.long_hair = false
	mako.cape = false
	mako.reach = 44.0
	mako.front_pad = 16.0
	mako.skills = {"bloodthirst": 0, "thorn": 0}
	mako.def = 3
	mako.eva = 4
	var yurak := _make("YURAK", "IVORY TUSKS", 54, 18, 67, 6, x, fc, Color(1.0, 0.85, 0.6), {
		"hair": Color("#7a4a2a"), "skin": Color("#7a4a2a"), "tunic": Color("#7a4a2a"), "tunic2": Color("#5a3418"), "coat": Color("#7a4a2a"), "pants": Color("#5a3418"), "boots": Color("#5a3418"), "belt": Color("#5a3418"), "gold": Color("#7a4a2a"), "grip": Color("#5a3418"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#5a3418"), "eye": Color("#0a0604"), "glow": Color("#ffd090"), "horse": Color("#7a4a2a"), "horse2": Color("#5a3418"), "mane": Color("#4a2a14"), "ivory": Color("#f0e6c8")})
	yurak.weapon_type = "horn"
	yurak.long_hair = false
	yurak.cape = false
	yurak.reach = 56.0
	yurak.front_pad = 16.0
	yurak.skills = {"grit": 0, "freeze": 9}
	yurak.def = 4
	yurak.eva = -12
	var skarr := _make("SKARR", "VENOM STING", 34, 17, 80, 10, x, fc, Color(0.7, 1.0, 0.4), {
		"hair": Color("#2a2228"), "skin": Color("#2a2228"), "tunic": Color("#2a2228"), "tunic2": Color("#16121a"), "coat": Color("#2a2228"), "pants": Color("#16121a"), "boots": Color("#16121a"), "belt": Color("#16121a"),
		"gold": Color("#e0a030"), "grip": Color("#16121a"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#16121a"), "eye": Color("#ff3a20"), "glow": Color("#ffb040"),
		"body": Color("#3a2e36"), "body2": Color("#221a22"), "leg": Color("#342830"), "leg2": Color("#1e161c"), "mark": Color("#e09a2a"), "claw": Color("#463840"),
		"venom": Color("#e07a20"), "stinger": Color("#f0e0b0"), "eyes": Color("#ff3a20")})
	skarr.weapon_type = "claw"
	skarr.long_hair = false
	skarr.cape = false
	skarr.reach = 46.0
	skarr.front_pad = 12.0
	skarr.skills = {"sap": 50, "counter": 12}
	skarr.def = 7
	skarr.eva = 0
	var mufaro := _make("MUFARO", "CLAWS", 38, 17, 84, 14, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#d8a048"), "skin": Color("#d8a048"), "tunic": Color("#d8a048"), "tunic2": Color("#a87430"), "coat": Color("#d8a048"), "pants": Color("#a87430"), "boots": Color("#a87430"), "belt": Color("#a87430"), "gold": Color("#e0c060"), "grip": Color("#a87430"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#a87430"), "eye": Color("#2a1a08"), "glow": Color("#ffd060"), "fur": Color("#d8a048"), "fur2": Color("#a87430"), "belly": Color("#f0d8a0"), "paw": Color("#c89040"), "mane": Color("#7a4018"), "nose": Color("#4a2a20"), "mouth": Color("#7a2020"), "fang": Color("#ffffff")})
	mufaro.weapon_type = "claw"
	mufaro.long_hair = false
	mufaro.cape = false
	mufaro.reach = 44.0
	mufaro.front_pad = 14.0
	mufaro.skills = {"bloodthirst": 0, "dread": 0}
	mufaro.def = 3
	mufaro.eva = 6
	var nibbles := _make("NIBBLES", "FANGS", 17, 15, 92, 20, x, fc, Color(1.0, 0.4, 0.4), {
		"hair": Color("#f4f0ec"), "skin": Color("#f4f0ec"), "tunic": Color("#f4f0ec"), "tunic2": Color("#c8c0bc"), "coat": Color("#f4f0ec"), "pants": Color("#c8c0bc"), "boots": Color("#c8c0bc"), "belt": Color("#c8c0bc"), "gold": Color("#e0c060"), "grip": Color("#c8c0bc"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#c8c0bc"), "eye": Color("#e01818"), "glow": Color("#ff4040"), "fur": Color("#f4f0ec"), "fur2": Color("#c8c0bc"), "belly": Color("#ffffff"), "paw": Color("#e8e0dc"), "inner": Color("#f0a8b0"), "nose": Color("#f08090"), "mouth": Color("#8a1020"), "fang": Color("#ffffff")})
	nibbles.weapon_type = "fang"
	nibbles.long_hair = false
	nibbles.cape = false
	nibbles.reach = 20.0
	nibbles.skills = {"vantage": 0, "all-out": 0, "bloodthirst": 0}
	nibbles.def = 0
	nibbles.eva = 24
	var gromm := _make("GROMM", "NOSE HORN", 46, 18, 76, 8, x, fc, Color(0.85, 0.85, 0.9), {
		"hair": Color("#8a8a8e"), "skin": Color("#8a8a8e"), "tunic": Color("#8a8a8e"), "tunic2": Color("#626266"), "coat": Color("#8a8a8e"), "pants": Color("#626266"), "boots": Color("#626266"), "belt": Color("#626266"), "gold": Color("#e0c060"), "grip": Color("#626266"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#626266"), "eye": Color("#0a0a0a"), "glow": Color("#d0d0e0"), "fur": Color("#8a8a8e"), "fur2": Color("#626266"), "belly": Color("#9a9a9e"), "paw": Color("#5a5a5e"), "horn": Color("#d8ccb0"), "mouth": Color("#5a3a3a")})
	gromm.weapon_type = "horn"
	gromm.long_hair = false
	gromm.cape = false
	gromm.reach = 60.0
	gromm.front_pad = 18.0
	gromm.skills = {"impact": 0, "momentum": 0}
	gromm.def = 7
	gromm.eva = -8
	var nguvu := _make("NGUVU", "GREAT JAWS", 50, 17, 74, 8, x, fc, Color(0.9, 0.7, 1.0), {
		"hair": Color("#7a6a84"), "skin": Color("#7a6a84"), "tunic": Color("#7a6a84"), "tunic2": Color("#5a4c64"), "coat": Color("#7a6a84"), "pants": Color("#5a4c64"), "boots": Color("#5a4c64"), "belt": Color("#5a4c64"), "gold": Color("#e0c060"), "grip": Color("#5a4c64"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#5a4c64"), "eye": Color("#1a0a10"), "glow": Color("#e0a0ff"), "fur": Color("#7a6a84"), "fur2": Color("#5a4c64"), "belly": Color("#d8a0a8"), "paw": Color("#5a4c64"), "mouth": Color("#c05868"), "fang": Color("#f4ecd8")})
	nguvu.weapon_type = "fang"
	nguvu.long_hair = false
	nguvu.cape = false
	nguvu.reach = 60.0
	nguvu.front_pad = 18.0
	nguvu.skills = {"crush": 0, "grit": 0}
	nguvu.def = 4
	nguvu.eva = -10
	var gruntle := _make("GRUNTLE", "TUSKS", 34, 16, 82, 12, x, fc, Color(1.0, 0.75, 0.5), {
		"hair": Color("#5a4030"), "skin": Color("#5a4030"), "tunic": Color("#5a4030"), "tunic2": Color("#3a281c"), "coat": Color("#5a4030"), "pants": Color("#3a281c"), "boots": Color("#3a281c"), "belt": Color("#3a281c"), "gold": Color("#e0c060"), "grip": Color("#3a281c"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#3a281c"), "eye": Color("#1a0a00"), "glow": Color("#ffb070"), "fur": Color("#5a4030"), "fur2": Color("#2e2018"), "belly": Color("#7a5a44"), "paw": Color("#2a2018"), "snout": Color("#c08a80"), "mouth": Color("#5a1a1a"), "fang": Color("#f4ecd8")})
	gruntle.weapon_type = "horn"
	gruntle.long_hair = false
	gruntle.cape = false
	gruntle.reach = 38.0
	gruntle.front_pad = 10.0
	gruntle.skills = {"momentum": 0, "resolve": 0, "hurrah": 0}
	gruntle.def = 3
	gruntle.eva = 3
	var aurelia := _make("AURELIA", "STINGERS", 34, 15, 84, 10, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#b890e8"), "skin": Color("#b890e8"), "tunic": Color("#b890e8"), "tunic2": Color("#8a64c0"), "coat": Color("#b890e8"), "pants": Color("#8a64c0"), "boots": Color("#8a64c0"), "belt": Color("#8a64c0"), "gold": Color("#e0c060"), "grip": Color("#8a64c0"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#8a64c0"), "eye": Color("#ffffff"), "glow": Color("#f0c0ff"), "bell": Color(0.72, 0.56, 0.95, 0.78), "tentacle": Color(0.85, 0.6, 1.0, 0.85), "arms": Color(0.95, 0.55, 0.85, 0.85)})
	aurelia.weapon_type = "fang"
	aurelia.long_hair = false
	aurelia.cape = false
	aurelia.reach = 36.0
	aurelia.skills = {"sap": 60, "thorn": 0, "regen": 12, "rally": 0}
	aurelia.def = 0
	aurelia.eva = 6
	var xerxa := _make("XERXA", "TAIL SPIKES", 40, 17, 82, 12, x, fc, Color(1.0, 0.5, 0.35), {
		"hair": Color("#b84a2a"), "skin": Color("#b84a2a"), "tunic": Color("#b84a2a"), "tunic2": Color("#7a2a18"), "coat": Color("#b84a2a"), "pants": Color("#7a2a18"), "boots": Color("#7a2a18"), "belt": Color("#7a2a18"), "gold": Color("#e0c060"), "grip": Color("#7a2a18"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#7a2a18"), "eye": Color("#ffd030"), "glow": Color("#ff7040"), "fur": Color("#b84a2a"), "fur2": Color("#5a2014"), "belly": Color("#e08a5a"), "paw": Color("#a84020"), "mane": Color("#4a1a14"), "nose": Color("#2a1010"), "mouth": Color("#5a1010"), "fang": Color("#ffffff"), "membrane": Color("#6a2a3a"), "stinger": Color("#1a1010")})
	xerxa.weapon_type = "claw"
	xerxa.long_hair = false
	xerxa.cape = false
	xerxa.reach = 44.0
	xerxa.front_pad = 14.0
	xerxa.skills = {"sap": 45, "dread": 0}
	xerxa.def = 4
	xerxa.eva = 4
	var boomer := _make("BOOMER", "GLOVES", 32, 16, 86, 12, x, fc, Color(1.0, 0.6, 0.5), {
		"hair": Color("#b87a4a"), "skin": Color("#b87a4a"), "tunic": Color("#b87a4a"), "tunic2": Color("#8a5634"), "coat": Color("#b87a4a"), "pants": Color("#8a5634"), "boots": Color("#8a5634"), "belt": Color("#8a5634"), "gold": Color("#f0f0f0"), "grip": Color("#8a5634"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#8a5634"), "eye": Color("#1a0a04"), "glow": Color("#ff8060"), "fur": Color("#b87a4a"), "fur2": Color("#8a5634"), "belly": Color("#e8c8a0"), "paw": Color("#6a4028"), "inner": Color("#e0a090"), "nose": Color("#2a1a14"), "glove": Color("#d82a2a")})
	boomer.weapon_type = "fist"
	boomer.long_hair = false
	boomer.cape = false
	boomer.reach = 28.0
	boomer.skills = {"counter": 15, "again": 15}
	boomer.def = 3
	boomer.eva = 10
	var tamaki := _make("TAMAKI", "NINE FLAMES", 30, 16, 86, 12, x, fc, Color(0.8, 0.6, 1.0), {
		"hair": Color("#f0dca0"), "skin": Color("#f0dca0"), "tunic": Color("#f0dca0"), "tunic2": Color("#c8a868"),
		"coat": Color("#f0dca0"), "pants": Color("#c8a868"), "boots": Color("#3a2440"), "belt": Color("#c8a868"),
		"blade": Color("#fbf6ee"), "blade_hi": Color("#ffffff"), "gold": Color("#ffd040"), "grip": Color("#c8a868"),
		"band": Color("#f0dca0"), "eye": Color("#c080ff"), "glow": Color("#c070ff"),
		"horse": Color("#f0dca0"), "horse2": Color("#c8a868"), "belly": Color("#fbf6ee"), "mane": Color("#5a2a70"),
		"fire": Color("#c070ff"), "pearl": Color("#f4ecff")})
	tamaki.weapon_type = "tome"
	tamaki.wolf = true
	tamaki.kitsune = true
	tamaki.fox_tails = 9
	tamaki.long_hair = false
	tamaki.cape = false
	tamaki.reach = 44.0
	tamaki.front_pad = 13.0
	tamaki.skills = {"sidestep": 15, "hex": 15, "nox": 10}
	tamaki.def = 2
	tamaki.eva = 12
	var bunbuku := _make("BUNBUKU", "TEETH", 32, 15, 82, 10, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#8a7458"), "skin": Color("#8a7458"), "tunic": Color("#8a7458"), "tunic2": Color("#5e4c38"), "coat": Color("#8a7458"), "pants": Color("#5e4c38"),
		"boots": Color("#2e2620"), "belt": Color("#5e4c38"), "gold": Color("#e0c060"), "grip": Color("#5e4c38"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#5e4c38"), "eye": Color("#1a120c"), "glow": Color("#80e060"), "fur": Color("#8a7458"), "fur2": Color("#5e4c38"), "belly": Color("#d8c8a8"),
		"leg": Color("#3a3028"), "paw": Color("#3a3028"), "mask": Color("#2e2620"), "nose": Color("#1a120c"), "mouth": Color("#6a2a2a"), "leaf": Color("#5aa83a")})
	bunbuku.weapon_type = "fang"
	bunbuku.long_hair = false
	bunbuku.cape = false
	bunbuku.reach = 34.0
	bunbuku.front_pad = 10.0
	bunbuku.skills = {"sidestep": 15, "luck": 6, "cancel": 15}
	bunbuku.def = 3
	bunbuku.eva = 10
	var otama := _make("OTAMA", "CLAWS", 30, 16, 88, 16, x, fc, Color(0.75, 0.5, 1.0), {
		"hair": Color("#26222c"), "skin": Color("#26222c"), "tunic": Color("#26222c"), "tunic2": Color("#16141a"), "coat": Color("#26222c"), "pants": Color("#16141a"),
		"boots": Color("#16141a"), "belt": Color("#16141a"), "gold": Color("#e0c060"), "grip": Color("#16141a"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#16141a"), "eye": Color("#f0c030"), "pupil": Color("#100c08"), "glow": Color("#b070ff"), "fur": Color("#26222c"), "fur2": Color("#16141a"),
		"belly": Color("#d8d0d8"), "paw": Color("#26222c"), "inner": Color("#c88090"), "nose": Color("#c88090"), "mouth": Color("#6a2030"), "fang": Color("#fff8f0"),
		"claw": Color("#e8e0d8"), "whisker": Color("#c8c0c8"), "fire": Color("#b070ff")})
	otama.weapon_type = "claw"
	otama.long_hair = false
	otama.cape = false
	otama.reach = 40.0
	otama.front_pad = 12.0
	otama.skills = {"sidestep": 15, "hex": 15, "again": 12, "spite": 20}
	otama.def = 2
	otama.eva = 14
	var velka := _make("VELKA", "CLAWS", 32, 17, 84, 12, x, fc, Color(0.75, 0.85, 1.0), {
		"hair": Color("#8a8a94"), "skin": Color("#c89870"), "tunic": Color("#c89870"), "tunic2": Color("#a07850"), "coat": Color("#6a4a30"), "pants": Color("#6a4a30"),
		"boots": Color("#6a4a30"), "belt": Color("#4a3020"), "gold": Color("#e0c060"), "grip": Color("#4a3020"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#4a3424"), "eye": Color("#e0a020"), "hide": Color("#7a5a3a"), "inner": Color("#d8a090"), "fang": Color("#fff8f0"), "claw": Color("#f0e8d8"),
		"tailtip": Color("#e8e8ec"), "horse": Color("#8a8a94"), "horse2": Color("#5e5e68"), "belly": Color("#d8d8de"), "mane": Color("#3a3a42")})
	velka.weapon_type = "claw"
	velka.long_hair = false
	velka.cape = false
	velka.reach = 34.0
	velka.front_pad = 6.0
	velka.skills = {"bloodthirst": 0, "vantage": 0, "luna": 15}
	velka.def = 3
	velka.eva = 10
	var snort := _make("SNORT", "CLEAVER", 23, 16, 85, 14, x, fc, Color(1.0, 0.6, 0.7), {
		"hair": Color("#e8a0a0"), "skin": Color("#e8a0a0"), "tunic": Color("#6a4a2e"), "tunic2": Color("#4a321e"), "coat": Color("#6a4a2e"), "pants": Color("#5a4a3a"),
		"boots": Color("#3a2a24"), "belt": Color("#3a2a1a"), "gold": Color("#d0b050"), "grip": Color("#5a3a20"), "blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"),
		"band": Color("#6a4a2e"), "eye": Color("#1a0a0a"), "hoof": Color("#4a3a34"), "snout": Color("#f0b8b8"), "tusk": Color("#f4ecd8"), "inner": Color("#c87878"),
		"patch": Color("#8a6a40"), "bristle": Color("#b87878")})
	snort.weapon_type = "axe"
	snort.long_hair = false
	snort.cape = false
	snort.size = 0.78
	snort.reach = 30.0
	snort.skills = {"endure": 0, "momentum": 0, "leech": 0, "sever": 20, "equality": 10}
	snort.def = 4
	snort.eva = 16
	var digby := _make("DIGBY", "DIGGING CLAWS", 34, 16, 80, 10, x, fc, Color(1.0, 0.9, 0.5), {
		"hair": Color("#2a2630"), "skin": Color("#2a2630"), "tunic": Color("#8a3a2a"), "tunic2": Color("#6a2a1e"), "coat": Color("#8a3a2a"), "pants": Color("#4a5a6a"),
		"boots": Color("#3a2a20"), "belt": Color("#3a2a20"), "gold": Color("#c8a848"), "grip": Color("#3a2a20"), "blade": Color("#f0e8d8"), "blade_hi": Color("#ffffff"),
		"band": Color("#8a3a2a"), "eye": Color("#100c10"), "snout": Color("#e890a0"), "paw": Color("#e8a0a8"), "claw": Color("#f0e8d0"), "whisker": Color("#c0b8c0"),
		"helm": Color("#d0a030"), "brass": Color("#a07a28"), "lamp": Color("#fff4b0"), "brace": Color("#3a2a20")})
	digby.weapon_type = "claw"
	digby.long_hair = false
	digby.cape = false
	digby.size = 0.86
	digby.reach = 30.0
	digby.skills = {"terra": 20, "grit": 0, "vantage": 0}
	digby.def = 5
	digby.eva = 2
	var trokk := _make("TROKK", "BROW HORNS", 40, 17, 76, 9, x, fc, Color(0.75, 1.0, 0.5), {
		"hair": Color("#5a8a3a"), "skin": Color("#5a8a3a"), "tunic": Color("#5a8a3a"), "tunic2": Color("#3e6428"), "coat": Color("#5a8a3a"), "pants": Color("#3e6428"),
		"boots": Color("#3e6428"), "belt": Color("#5a4028"), "gold": Color("#e0c060"), "grip": Color("#5a4028"), "blade": Color("#f0e8d0"), "blade_hi": Color("#ffffff"),
		"band": Color("#5a4028"), "eye": Color("#e0a020"), "belly": Color("#a8c878"), "hide": Color("#b08a50"), "spot": Color("#5a3a20"),
		"frill": Color("#c86a3a"), "horn": Color("#f0e4c8"), "beak": Color("#4a4038"), "bone": Color("#e8dcc0")})
	trokk.weapon_type = "horn"
	trokk.long_hair = false
	trokk.cape = false
	trokk.reach = 34.0
	trokk.front_pad = 4.0
	trokk.skills = {"momentum": 0, "grit": 0}
	trokk.def = 6
	trokk.eva = -4
	var bronta := _make("BRONTA", "FISTS", 42, 16, 85, 10, x, fc, Color(1.0, 0.8, 0.4), {
		"hair": Color("#e0a040"), "skin": Color("#e0a040"), "tunic": Color("#e0a040"), "tunic2": Color("#b07828"), "coat": Color("#e0a040"), "pants": Color("#b07828"),
		"boots": Color("#b07828"), "belt": Color("#5a4028"), "gold": Color("#e0c060"), "grip": Color("#5a4028"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#5a4028"), "eye": Color("#2a1a0a"), "belly": Color("#f4d8a0"), "stripe": Color("#a8601e"), "hide": Color("#8a6a48"),
		"spot": Color("#4a3020"), "bone": Color("#f0e8d4"), "nail": Color("#5a4030")})
	bronta.weapon_type = "fist"
	bronta.long_hair = false
	bronta.cape = false
	bronta.reach = 30.0
	bronta.front_pad = 4.0
	bronta.skills = {"impact": 0, "crush": 0, "counter": 12}
	bronta.def = 4
	bronta.eva = 0
	var kssith := _make("KSSITH", "MIND FORCE", 30, 15, 84, 12, x, fc, Color(0.8, 0.5, 1.0), {
		"hair": Color("#3a8a7a"), "skin": Color("#3a8a7a"), "tunic": Color("#6a4a30"), "tunic2": Color("#4a321e"), "coat": Color("#3a8a7a"), "pants": Color("#3a8a7a"),
		"boots": Color("#3a8a7a"), "belt": Color("#3a2a1a"), "gold": Color("#e0c060"), "grip": Color("#3a2a1a"), "blade": Color("#c890ff"), "blade_hi": Color("#ffffff"),
		"band": Color("#6a4a30"), "eye": Color("#e8d040"), "pupil": Color("#100808"), "glow": Color("#c890ff"), "belly": Color("#c8d8a0"),
		"crest": Color("#c84a3a"), "bone": Color("#ece0c8"), "claw": Color("#e8e0c8")})
	kssith.weapon_type = "tome"
	kssith.long_hair = false
	kssith.cape = false
	kssith.skills = {"cancel": 15, "topple": 15, "dominate": 0}
	kssith.def = 3
	kssith.eva = 6
	var shamus := _make("SHAMUS", "SHILLELAGH", 22, 13, 82, 14, x, fc, Color(0.5, 1.0, 0.5), {
		"hair": Color("#c8501e"), "skin": Color("#f0c098"), "tunic": Color("#2a8a3a"), "tunic2": Color("#1e6a2a"), "coat": Color("#2a8a3a"), "pants": Color("#1e6a2a"),
		"boots": Color("#2a2018"), "belt": Color("#2a2018"), "gold": Color("#f0c838"), "grip": Color("#3a2a1e"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#1a1a14"), "eye": Color("#1a2a10"), "stocking": Color("#f0ece4"), "vest": Color("#d8a830"), "nose": Color("#e07060"),
		"beard": Color("#c8501e"), "pipe": Color("#f0ece4"), "hat": Color("#1e6a2a"), "clover": Color("#40c040"), "cuff": Color("#f0ece4")})
	shamus.weapon_type = "axe"
	shamus.long_hair = false
	shamus.cape = false
	shamus.size = 0.7
	shamus.reach = 28.0
	shamus.skills = {"luck": 25, "endure": 0, "miracle": 15, "roulette": 20}
	shamus.def = 3
	shamus.eva = 18
	var nettle := _make("NETTLE", "HEX WAND", 22, 15, 82, 10, x, fc, Color(0.6, 1.0, 0.4), {
		"hair": Color("#ecebe6"), "skin": Color("#f0c4a0"), "tunic": Color("#5a3a6a"), "tunic2": Color("#40284c"), "coat": Color("#5a3a6a"), "pants": Color("#3a2a3a"),
		"boots": Color("#2a1e24"), "belt": Color("#3a2a1a"), "gold": Color("#d0b050"), "grip": Color("#5a3a20"), "blade": Color("#a0ff70"), "blade_hi": Color("#ffffff"),
		"band": Color("#8a2a3a"), "eye": Color("#1a1010"), "robe": Color("#4a5a3a"), "patch": Color("#8a6a3a"), "shawl": Color("#8a2a3a"),
		"potion": Color("#60c840"), "cheek": Color("#e88a8a"), "hat": Color("#2e2438"), "glow": Color("#a0ff70")})
	nettle.weapon_type = "tome"
	nettle.long_hair = false
	nettle.cape = false
	nettle.size = 0.72
	nettle.skills = {"hex": 15, "grudge": 15, "reflect": 10, "endure": 0, "sap": 15}
	nettle.def = 2
	nettle.eva = 16
	var tekkaron := _make("TEKKARON", "MAGMA JAWS", 64, 21, 63, 6, x, fc, Color(1.0, 0.55, 0.2), {
		"hair": Color("#26272e"), "skin": Color("#3e4048"), "tunic": Color("#3e4048"), "tunic2": Color("#2a2b32"), "coat": Color("#3e4048"), "pants": Color("#2a2b32"),
		"boots": Color("#2a2b32"), "belt": Color("#2a2b32"), "gold": Color("#ffb030"), "grip": Color("#2a2b32"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"),
		"band": Color("#2a2b32"), "eye": Color("#ffc030"), "hide": Color("#3e4048"), "hide2": Color("#2a2b32"), "belly": Color("#6e625a"), "plate": Color("#1e1c24"),
		"magma": Color("#ff6a1a"), "magma2": Color("#ffd040"), "horn": Color("#d8ccb0"), "mouth": Color("#5a1010"), "teeth": Color("#f4ecd8"), "claw": Color("#e8e0cc")})
	tekkaron.weapon_type = "fang"
	tekkaron.long_hair = false
	tekkaron.cape = false
	tekkaron.reach = 58.0
	tekkaron.front_pad = 22.0
	tekkaron.skills = {"meteor": 12}
	tekkaron.def = 6
	tekkaron.eva = -15
	var tarasca := _make("TARASCA", "SPIKED SHELL", 61, 18, 60, 5, x, fc, Color(0.85, 0.95, 0.5), {
		"hair": Color("#8a3a20"), "skin": Color("#6a7a4a"), "tunic": Color("#6a7a4a"), "tunic2": Color("#4a5634"), "coat": Color("#6a7a4a"), "pants": Color("#4a5634"),
		"boots": Color("#3a3a2a"), "belt": Color("#4a5634"), "gold": Color("#e0c060"), "grip": Color("#4a5634"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"),
		"band": Color("#4a5634"), "eye": Color("#ffcc30"), "fur": Color("#6a7a4a"), "fur2": Color("#4a5634"), "belly": Color("#c8b88a"), "paw": Color("#3a3a2a"),
		"shell": Color("#6a4c34"), "shell2": Color("#4a3424"), "spike": Color("#e8dcc0"), "mane": Color("#8a3a20"), "mane2": Color("#5e2414"), "mouth": Color("#6a1a1a"),
		"teeth": Color("#f4ecd8"), "claw": Color("#e8dcc0")})
	tarasca.weapon_type = "fang"
	tarasca.long_hair = false
	tarasca.cape = false
	tarasca.reach = 70.0
	tarasca.front_pad = 24.0
	tarasca.skills = {"thorn": 0}
	tarasca.def = 5
	tarasca.eva = -20
	var sarrakh := _make("SARRAKH", "RING MAW", 70, 18, 67, 6, x, fc, Color(1.0, 0.85, 0.55), {
		"hair": Color("#9a6e54"), "skin": Color("#c89a78"), "tunic": Color("#c89a78"), "tunic2": Color("#9a6e54"), "coat": Color("#c89a78"), "pants": Color("#9a6e54"),
		"boots": Color("#9a6e54"), "belt": Color("#9a6e54"), "gold": Color("#e0c060"), "grip": Color("#9a6e54"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"),
		"band": Color("#7a5440"), "eye": Color("#2a1410"), "worm": Color("#c89a78"), "worm2": Color("#9a6e54"), "ring": Color("#7a5440"), "maw": Color("#8a1c24"),
		"throat": Color("#3a0a10"), "teeth": Color("#f4ecd8"), "sand": Color("#dcbc80"), "sand2": Color("#b0905a")})
	sarrakh.weapon_type = "fang"
	sarrakh.long_hair = false
	sarrakh.cape = false
	sarrakh.reach = 50.0
	sarrakh.front_pad = 14.0
	sarrakh.skills = {"terra": 15, "vantage": 0}
	sarrakh.def = 3
	sarrakh.eva = -14
	var morthrax := _make("MORTHRAX", "GRAVE FANGS", 50, 19, 71, 10, x, fc, Color(0.45, 1.0, 0.6), {
		"hair": Color("#25202a"), "skin": Color("#e8e0c8"), "tunic": Color("#e8e0c8"), "tunic2": Color("#b0a68a"), "coat": Color("#3a3440"), "pants": Color("#b0a68a"),
		"boots": Color("#b0a68a"), "belt": Color("#b0a68a"), "gold": Color("#c0b070"), "grip": Color("#b0a68a"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"),
		"band": Color("#3a3440"), "eye": Color("#70ff9a"), "bone": Color("#e8e0c8"), "bone2": Color("#b0a68a"), "wing": Color("#3a3440"), "wing2": Color("#25202a"),
		"soul": Color("#58f088"), "soul2": Color("#c8ffd8"), "rot": Color("#4a4a3a"), "mouth": Color("#1a1418")})
	morthrax.weapon_type = "fang"
	morthrax.long_hair = false
	morthrax.cape = false
	morthrax.reach = 54.0
	morthrax.front_pad = 18.0
	morthrax.skills = {"leech": 0, "revive": 0}
	morthrax.def = 1
	morthrax.eva = -4
	var gharzul := _make("GHARZUL", "HELL HORNS", 68, 20, 66, 6, x, fc, Color(1.0, 0.4, 0.2), {
		"hair": Color("#1a0e10"), "skin": Color("#4a2026"), "tunic": Color("#4a2026"), "tunic2": Color("#2e1418"), "coat": Color("#4a2026"), "pants": Color("#2e1418"),
		"boots": Color("#1e1214"), "belt": Color("#2e1418"), "gold": Color("#e0a040"), "grip": Color("#2e1418"), "blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"),
		"band": Color("#2e1418"), "eye": Color("#ffd030"), "fur": Color("#4a2026"), "fur2": Color("#2e1418"), "belly": Color("#7a3a2e"), "paw": Color("#1e1214"),
		"mane": Color("#1a0e10"), "horn": Color("#d8c8a8"), "horn2": Color("#8a7a60"), "wing": Color("#5a1a1a"), "wing2": Color("#3a0e10"), "ember": Color("#ff6a20"),
		"mouth": Color("#5a1010"), "teeth": Color("#f4ecd8")})
	gharzul.weapon_type = "horn"
	gharzul.long_hair = false
	gharzul.cape = false
	gharzul.reach = 76.0
	gharzul.front_pad = 22.0
	gharzul.skills = {"topple": 12, "impact": 0}
	gharzul.def = 4
	gharzul.eva = -16
	var malzrakh := _make("MALZRAKH", "HELL CLAWS", 46, 18, 76, 12, x, fc, Color(1.0, 0.45, 0.25), {
		"hair": Color("#2a2020"), "skin": Color("#b8322a"), "skin2": Color("#8a2420"), "tunic": Color("#b8322a"), "tunic2": Color("#8a2420"), "arm": Color("#b8322a"), "arm2": Color("#8a2420"),
		"coat": Color("#4a1a24"), "pants": Color("#2e2428"), "boots": Color("#2a2020"), "belt": Color("#2a2020"), "gold": Color("#d0a040"), "grip": Color("#2a2020"), "blade": Color("#f0e8d8"),
		"blade_hi": Color("#ffffff"), "band": Color("#2e2428"), "eye": Color("#ffe040"), "horn": Color("#2a2020"), "horn2": Color("#5a4a44"), "wing": Color("#4a1a24"), "wing2": Color("#2e1018"),
		"claw": Color("#f0e8d8"), "loin": Color("#2e2428"), "mouth": Color("#3a0808"), "fang": Color("#fff8f0"), "fire": Color("#ff7a20")})
	malzrakh.weapon_type = "claw"
	malzrakh.long_hair = false
	malzrakh.cape = false
	malzrakh.reach = 42.0
	malzrakh.front_pad = 6.0
	malzrakh.skills = {"crush": 0, "spite": 15}
	malzrakh.def = 4
	malzrakh.eva = -4
	var gyges := _make("GYGES", "HUNDRED FISTS", 50, 18, 71, 8, x, fc, Color(1.0, 0.65, 0.3), {
		"hair": Color("#262632"), "skin": Color("#4e5e7c"), "skin2": Color("#36425c"), "tunic": Color("#4e5e7c"), "tunic2": Color("#36425c"), "arm": Color("#4e5e7c"), "arm2": Color("#36425c"),
		"coat": Color("#7a6a4a"), "pants": Color("#5a4c34"), "boots": Color("#36425c"), "belt": Color("#3a3024"), "gold": Color("#c09050"), "grip": Color("#3a3024"), "blade": Color("#c8ccd4"),
		"blade_hi": Color("#ffffff"), "band": Color("#7a6a4a"), "eye": Color("#ff9020"), "loin": Color("#7a6a4a"), "iron": Color("#6a6a74"), "iron2": Color("#44444c")})
	gyges.weapon_type = "fist"
	gyges.long_hair = false
	gyges.cape = false
	gyges.reach = 40.0
	gyges.front_pad = 6.0
	gyges.skills = {"terra": 12, "rally": 0, "regen": 5}
	gyges.def = 5
	gyges.eva = -10
	var rahu := _make("RAHU", "SIX FISTS", 36, 17, 80, 14, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#1a1418"), "skin": Color("#c84a3a"), "skin2": Color("#9a3428"), "tunic": Color("#c84a3a"), "tunic2": Color("#9a3428"), "arm": Color("#c84a3a"), "arm2": Color("#9a3428"),
		"coat": Color("#2a6a5a"), "pants": Color("#e0a030"), "boots": Color("#9a3428"), "belt": Color("#2a6a5a"), "gold": Color("#f0c040"), "grip": Color("#2a6a5a"), "blade": Color("#ffffff"),
		"blade_hi": Color("#ffffff"), "band": Color("#2a6a5a"), "eye": Color("#ffe060"), "sash": Color("#2a6a5a"), "halo": Color("#ff9a30"), "halo2": Color("#ffe080")})
	rahu.weapon_type = "fist"
	rahu.long_hair = false
	rahu.cape = false
	rahu.reach = 30.0
	rahu.skills = {"astra": 15, "grit": 0, "veteran": 0}
	rahu.def = 4
	rahu.eva = 5
	var agonos := _make("AGONOS", "THUNDER SPEAR", 40, 15, 78, 14, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#3a2a20"), "skin": Color("#e0b088"), "skin2": Color("#b88a64"), "tunic": Color("#f0ece0"), "tunic2": Color("#c8c0b0"), "arm": Color("#e0b088"), "arm2": Color("#b88a64"),
		"coat": Color("#e0b040"), "pants": Color("#f0ece0"), "boots": Color("#a07030"), "belt": Color("#e0b040"), "gold": Color("#f0c850"), "grip": Color("#e0b040"), "blade": Color("#bfe8ff"),
		"blade_hi": Color("#ffffff"), "band": Color("#c84a60"), "eye": Color("#2a1a10"), "laurel": Color("#e8c848"), "sash": Color("#d85a70"), "sash2": Color("#f4a0b0"),
		"bolt": Color("#8ad0ff"), "ghost": Color("#ffe8a0")})
	agonos.weapon_type = "magic"
	agonos.long_hair = false
	agonos.cape = false
	agonos.reach = 44.0
	agonos.skills = {"poise": 0, "awe": 0, "veteran": 0, "again": 10}
	agonos.def = 5
	agonos.eva = 6
	var gloam := _make("GLOAM", "LONG FINGERS", 40, 15, 80, 10, x, fc, Color(0.7, 0.4, 1.0), {
		"hair": Color("#0f0618"), "skin": Color("#0f0618"), "tunic": Color("#0f0618"), "tunic2": Color("#0a0410"), "coat": Color("#0f0618"),
		"pants": Color("#0f0618"), "boots": Color("#0a0410"), "belt": Color("#0f0618"), "gold": Color("#b070ff"), "grip": Color("#0f0618"),
		"blade": Color("#b070ff"), "blade_hi": Color("#ffffff"), "band": Color("#0f0618"), "eye": Color("#ff3040")})
	gloam.weapon_type = "fist"
	gloam.shady = true
	gloam.long_hair = false
	gloam.cape = false
	gloam.reach = 32.0
	gloam.skills = {"mimic": 0, "eclipse": 12, "nox": 15}
	gloam.def = 3
	gloam.eva = 6
	var anyone := _make("ANYONE", "PALE CLAWS", 32, 16, 84, 10, x, fc, Color(0.9, 0.9, 1.0), {
		"hair": Color("#e8e8f0"), "skin": Color("#ecebf2"), "skin2": Color("#bdbccb"), "tunic": Color("#ecebf2"), "tunic2": Color("#bdbccb"),
		"coat": Color("#ecebf2"), "pants": Color("#ecebf2"), "boots": Color("#bdbccb"), "belt": Color("#bdbccb"), "gold": Color("#ffffff"),
		"grip": Color("#bdbccb"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#bdbccb"), "eye": Color("#9a98ac"),
		"wing": Color("#f4f3f8"), "wing2": Color("#b4b2c4"), "horn": Color("#8e8ba3"), "claw": Color("#ffffff")})
	anyone.weapon_type = "fist"
	anyone.long_hair = false
	anyone.cape = false
	anyone.reach = 32.0
	anyone.skills = {"mimic": 0, "equality": 50, "sidestep": 10}
	anyone.def = 3
	anyone.eva = 10
	var putty := _make("PUTTY", "SHIFTING GOO", 30, 14, 80, 16, x, fc, Color(0.85, 0.6, 1.0), {
		"hair": Color("#8a5ac0"), "skin": Color("#b98ae6"), "tunic": Color("#b98ae6"), "tunic2": Color("#8a5ac0"),
		"coat": Color("#b98ae6"), "pants": Color("#8a5ac0"), "boots": Color("#8a5ac0"), "belt": Color("#8a5ac0"),
		"blade": Color("#e0c8ff"), "blade_hi": Color("#ffffff"), "gold": Color("#e0c8ff"), "grip": Color("#8a5ac0"),
		"band": Color("#b98ae6"), "eye": Color("#1c0c2a"), "goo": Color("#b98ae6"), "goo2": Color("#8a5ac0"),
		"bone": Color("#e8e0c8"), "mouth": Color("#3a1a54"), "core": Color("#f4e8ff"),
		"horse": Color("#b98ae6"), "horse2": Color("#8a5ac0"), "belly": Color("#e0c8ff"), "mane": Color("#8a5ac0")})
	putty.weapon_type = "fang"
	putty.wolf = true
	putty.slime = true
	putty.reach = 42.0
	putty.front_pad = 9.0
	putty.skills = {"mimic": 0, "regen": 15, "absorb": 15, "rally": 0}
	putty.def = 2
	putty.eva = 6
	var morel := _make("MOREL", "SPORE CAP", 42, 16, 82, 6, x, fc, Color(1.0, 0.55, 0.45), {
		"hair": Color("#c83a30"), "skin": Color("#efe2c4"), "tunic": Color("#efe2c4"), "tunic2": Color("#cbbd9c"),
		"coat": Color("#efe2c4"), "pants": Color("#efe2c4"), "boots": Color("#8a6a48"), "belt": Color("#cbbd9c"),
		"gold": Color("#e8d070"), "grip": Color("#8a6a48"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"),
		"band": Color("#c83a30"), "eye": Color("#1a1008"), "mouth": Color("#5a2a1a"), "stalk": Color("#efe2c4"),
		"root": Color("#8a6a48"), "ring": Color("#f8f0dc"), "cap": Color("#c83a30"), "gill": Color("#e0c8a0"),
		"spot": Color("#fff8ec")})
	morel.weapon_type = "fist"
	morel.long_hair = false
	morel.cape = false
	morel.reach = 30.0
	morel.skills = {"counter": 15, "regen": 12, "sap": 15}
	morel.def = 3
	morel.eva = 0
	# batch 16, soldiers
	var jokan := _make("JOKAN", "TANEGASHIMA", 33, 17, 78, 10, x, fc, Color(1.0, 0.85, 0.6), {
		"hair": Color("#1a1412"), "skin": Color("#d8a880"), "tunic": Color("#ece6d8"), "tunic2": Color("#c4bca8"), "coat": Color("#26222a"),
		"arm": Color("#26222a"), "arm2": Color("#1c1a20"), "pants": Color("#5a6070"), "boots": Color("#c8a868"), "belt": Color("#ece6d8"),
		"wrap": Color("#ece6d8"), "hood": Color("#f2eee4"), "bead": Color("#6a3c20"), "gold": Color("#c8a048"), "grip": Color("#5a3218"),
		"blade": Color("#4a4c54"), "blade_hi": Color("#c0c4cc"), "band": Color("#ece6d8"), "eye": Color("#100808"), "pole": Color("#7a5a34"),
		"flag": Color("#f4f0e6"), "ink": Color("#1a1418")})
	jokan.weapon_type = "bow"
	jokan.long_hair = false
	jokan.cape = false
	jokan.bulk = 0.3
	jokan.skills = {"resolve": 0, "headshot": 8, "deathmatch": 25}
	jokan.def = 4
	jokan.eva = 3
	var kaede := _make("KAEDE", "NAGINATA", 30, 16, 86, 14, x, fc, Color(1.0, 0.6, 0.7), {
		"hair": Color("#14101a"), "skin": Color("#f0d0b4"), "tunic": Color("#f4f0ea"), "tunic2": Color("#ccc4b8"), "coat": Color("#f4f0ea"),
		"pants": Color("#3a2a52"), "boots": Color("#ece8e0"), "belt": Color("#c83a48"), "tasuki": Color("#d0303c"), "band": Color("#ffffff"),
		"lip": Color("#c84050"), "gold": Color("#d8b050"), "grip": Color("#1e141a"), "blade": Color("#d4dae4"), "blade_hi": Color("#ffffff"),
		"eye": Color("#140c10")})
	kaede.weapon_type = "spear"
	kaede.long_hair = false
	kaede.cape = false
	kaede.reach = 50.0
	kaede.skills = {"topple": 15, "parry": 15, "grace": 0}
	kaede.def = 3
	kaede.eva = 10
	var qinbing := _make("QIN BING", "BRONZE GE", 38, 16, 76, 8, x, fc, Color(0.95, 0.7, 0.5), {
		"hair": Color("#3e2a20"), "skin": Color("#d4a888"), "tunic": Color("#a87a5e"), "tunic2": Color("#8a6048"), "coat": Color("#a87a5e"),
		"clay": Color("#9a6e54"), "clay2": Color("#7a5440"), "clay3": Color("#c89c80"), "red": Color("#a8443a"), "green": Color("#6a8a6a"),
		"pants": Color("#946a52"), "boots": Color("#7a5440"), "belt": Color("#7a5440"), "gold": Color("#b8905a"), "grip": Color("#6a4a34"),
		"bronze": Color("#6a9a84"), "bronze2": Color("#4a7464"), "blade": Color("#6a9a84"), "blade_hi": Color("#b8dcc8"),
		"band": Color("#a8443a"), "eye": Color("#1e120c")})
	qinbing.weapon_type = "spear"
	qinbing.long_hair = false
	qinbing.cape = false
	qinbing.bulk = 0.6
	qinbing.reach = 50.0
	qinbing.skills = {"revive": 0, "zen": 0}
	qinbing.def = 7
	qinbing.eva = -6
	var rosalind := _make("ROSALIND", "GREATAXE", 30, 18, 80, 12, x, fc, Color(1.0, 0.7, 0.85), {
		"hair": Color("#f0c848"), "hair2": Color("#c89a28"), "skin": Color("#f6d8c4"), "tunic": Color("#f088b4"), "tunic2": Color("#d85c94"),
		"coat": Color("#f088b4"), "pants": Color("#d85c94"), "boots": Color("#d85c94"), "belt": Color("#d85c94"), "glove": Color("#fbf6f4"),
		"lace": Color("#ffffff"), "rose": Color("#d42a40"), "leaf": Color("#3a8a48"), "gem": Color("#58b0e8"), "blush": Color("#f4a8a8"),
		"lip": Color("#d04a68"), "gold": Color("#f2c844"), "grip": Color("#6a3a28"), "blade": Color("#d4dae4"), "blade_hi": Color("#ffffff"),
		"band": Color("#f2c844"), "eye": Color("#1a2a5a")})
	rosalind.weapon_type = "axe"
	rosalind.long_hair = false
	rosalind.cape = false
	rosalind.reach = 40.0
	rosalind.skills = {"grace": 0, "impact": 0, "favor": 0, "luck": 6}
	rosalind.def = 2
	rosalind.eva = 6
	var leka := _make("LEKA", "LIGHT LANCE", 32, 16, 84, 12, x, fc, Color(0.9, 0.75, 1.0), {
		"hair": Color("#2a1a12"), "skin": Color("#d8a47c"), "tunic": Color("#8c949c"), "tunic2": Color("#6a7078"), "coat": Color("#a82a30"),
		"mail": Color("#8c949c"), "mail2": Color("#c4ccd4"), "cloak": Color("#a82a30"), "hat": Color("#b8302c"), "fur": Color("#3a2a20"),
		"pants": Color("#3a3448"), "boots": Color("#4a2c1c"), "belt": Color("#5a3a22"), "gold": Color("#d8b050"), "grip": Color("#8a6038"),
		"blade": Color("#d8dce4"), "blade_hi": Color("#ffffff"), "flag": Color("#d8343a"), "flag2": Color("#f0d060"), "scab": Color("#2a1c18"),
		"shield": Color("#c8a050"), "band": Color("#d8343a"), "eye": Color("#100808"),
		"horse": Color("#c4c0b8"), "horse2": Color("#9a968e"), "mane": Color("#5a5650")})
	leka.weapon_type = "spear"
	leka.mounted = true
	leka.long_hair = false
	leka.cape = false
	leka.reach = 50.0
	leka.front_pad = 12.0
	leka.skills = {"pursuit": 0, "vantage": 0, "sever": 10}
	leka.def = 4
	leka.eva = 8
	# batch 16, casters and shooters
	var vesperus := _make("VESPERUS", "LANTERN STAFF", 27, 16, 84, 10, x, fc, Color(0.6, 1.0, 0.7), {
		"hair": Color("#d8f0e8"), "skin": Color("#b0d8cc"), "tunic": Color("#4a6a78"), "tunic2": Color("#365462"), "coat": Color("#4a6a78"),
		"trim": Color("#a8c8a0"), "hat": Color("#3a5664"), "wisp": Color(0.7, 0.92, 0.86, 0.75), "lantern": Color("#5a5a48"),
		"chain": Color("#8a9a90"), "pants": Color("#365462"), "boots": Color("#365462"), "belt": Color("#2a4250"), "gold": Color("#b8c8a0"),
		"grip": Color("#5a5040"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a4250"), "eye": Color("#0a1a14"),
		"glow": Color("#80ffa0")})
	vesperus.weapon_type = "tome"
	vesperus.long_hair = false
	vesperus.cape = false
	vesperus.skills = {"phase": 0, "freeze": 10, "abscond": 6}
	vesperus.def = 0
	vesperus.eva = 12
	var abiram := _make("ABIRAM", "SEEING STAFF", 28, 15, 82, 8, x, fc, Color(1.0, 0.9, 0.55), {
		"hair": Color("#eeeae0"), "skin": Color("#d8a882"), "tunic": Color("#f0ece2"), "tunic2": Color("#c8c0b0"), "coat": Color("#f0ece2"),
		"sash": Color("#b8282c"), "pants": Color("#c8c0b0"), "boots": Color("#d8a882"), "belt": Color("#b8282c"), "gold": Color("#e8c050"),
		"grip": Color("#6a4a2c"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#b8282c"), "eye": Color("#1a2a4a"),
		"glow": Color("#fff0a0")})
	abiram.weapon_type = "tome"
	abiram.long_hair = false
	abiram.cape = false
	abiram.skills = {"omen": 0, "dread": 0, "equality": 15}
	abiram.def = 1
	abiram.eva = 6
	var renji := _make("RENJI", "BLUE SENTINEL", 30, 17, 86, 12, x, fc, Color(0.5, 0.7, 1.0), {
		"hair": Color("#14121a"), "skin": Color("#e4b894"), "tunic": Color("#f0f0f0"), "tunic2": Color("#c8c8c8"), "coat": Color("#2a3a34"),
		"pants": Color("#24262e"), "boots": Color("#1a1a1e"), "belt": Color("#4a3a2a"), "gold": Color("#e8c050"), "grip": Color("#2a3a34"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a3a34"), "eye": Color("#102030"),
		"stand": Color("#3a3a9a"), "stand2": Color("#262870"), "glow": Color("#80f0ff"), "scarf": Color("#f4f4f8")})
	renji.weapon_type = "magic"
	renji.long_hair = false
	renji.cape = false
	renji.reach = 40.0
	renji.skills = {"astra": 12, "poise": 0, "again": 10}
	renji.def = 3
	renji.eva = 8
	var laohuo := _make("LAO HUO", "ROCKET RACK", 28, 16, 80, 10, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#1a1412"), "skin": Color("#e0b088"), "tunic": Color("#c0282c"), "tunic2": Color("#8a1a1e"), "coat": Color("#c0282c"),
		"pants": Color("#24222a"), "boots": Color("#3a3a40"), "belt": Color("#8a1a1e"), "gold": Color("#f0c048"), "grip": Color("#a08050"),
		"hat": Color("#a01e22"), "bamboo": Color("#b89a58"), "paper": Color("#d83a30"), "paper2": Color("#e8b030"), "paper3": Color("#3a8a50"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#f0c048"), "eye": Color("#100808")})
	laohuo.weapon_type = "magitek"
	laohuo.long_hair = false
	laohuo.cape = false
	laohuo.skills = {"detonate": 8, "rattle": 0, "roulette": 38}
	laohuo.def = 3
	laohuo.eva = 6
	var veric := _make("VERIC", "AETHER BLADE", 36, 16, 80, 8, x, fc, Color(0.5, 1.0, 0.9), {
		"hair": Color("#2a2420"), "skin": Color("#d8a882"), "tunic": Color("#8a929c"), "tunic2": Color("#5a6270"), "coat": Color("#8a929c"),
		"steel": Color("#9aa2ac"), "steel2": Color("#5e6672"), "brass": Color("#c8962e"), "crystal": Color("#7af0d0"), "glow": Color("#80ffd8"),
		"pants": Color("#5e6672"), "boots": Color("#5e6672"), "belt": Color("#c8962e"), "gold": Color("#c8962e"), "grip": Color("#3a2a1e"),
		"blade": Color("#c4ccd4"), "blade_hi": Color("#ffffff"), "band": Color("#c8962e"), "eye": Color("#80ffd8")})
	veric.weapon_type = "sword"
	veric.armored = true
	veric.long_hair = false
	veric.cape = false
	veric.bulk = 0.8
	veric.reach = 38.0
	veric.skills = {"ward": 0, "ignis": 15, "pendulum": 0}
	veric.def = 7
	veric.eva = -4
	var ormr := _make("ORMR", "WYRM FANGS", 33, 16, 84, 12, x, fc, Color(0.7, 1.0, 0.4), {
		"hair": Color("#4a6a2a"), "skin": Color("#5e8a34"), "tunic": Color("#5e8a34"), "tunic2": Color("#3e6224"), "coat": Color("#5e8a34"),
		"pants": Color("#3e6224"), "boots": Color("#3e6224"), "belt": Color("#3e6224"), "gold": Color("#d0b050"), "grip": Color("#3e6224"), "blade": Color("#e8e8e0"), "blade_hi": Color("#ffffff"), "band": Color("#3e6224"),
		"scale": Color("#5e8a34"), "scale2": Color("#3a5a20"), "belly": Color("#d8c88a"), "mane": Color("#c83a24"), "horn": Color("#e0d4b0"),
		"mouth": Color("#5a1010"), "teeth": Color("#f4ecd8"), "tongue": Color("#d04050"), "eye": Color("#ffd030")})
	ormr.weapon_type = "fang"
	ormr.long_hair = false
	ormr.cape = false
	ormr.reach = 42.0
	ormr.skills = {"predator": 0, "endure": 0}
	ormr.def = 3
	ormr.eva = 8
	var kharos := _make("KHAROS", "HELL CHAINS", 34, 16, 80, 10, x, fc, Color(1.0, 0.5, 0.15), {
		"hair": Color("#ff8a20"), "skin": Color("#2a1c1a"), "tunic": Color("#2a1c1a"), "tunic2": Color("#1a1010"), "coat": Color("#2a1c1a"),
		"pants": Color("#1a1010"), "boots": Color("#1a1010"), "belt": Color("#1a1010"), "gold": Color("#d0b050"), "grip": Color("#1a1010"), "blade": Color("#e8e8e0"), "blade_hi": Color("#ffffff"), "band": Color("#1a1010"),
		"char": Color("#2a1c1a"), "rag": Color("#3a2620"), "ember": Color("#ff7a20"), "ember2": Color("#ffd060"), "fire": Color("#ff7a1a"), "fire2": Color("#ffd050"),
		"eyes": Color("#fff4c0"), "iron": Color("#4a4448"), "chain": Color("#8a7a70"), "chain2": Color("#4a4044"), "whip": Color("#4a4044"),
		"arm": Color("#2a1c1a"), "arm2": Color("#1a1010"), "eye": Color("#fff4c0"), "glow": Color("#ff9a30")})
	kharos.weapon_type = "whip"
	kharos.long_hair = false
	kharos.cape = false
	kharos.reach = 48.0
	kharos.skills = {"thorn": 0, "phase": 0, "blight": 0, "karma": 10}
	kharos.def = 3
	kharos.eva = 2
	var karakasa := _make("KARAKASA", "LONG TONGUE", 30, 15, 86, 14, x, fc, Color(1.0, 0.6, 0.6), {
		"hair": Color("#3a2a1e"), "skin": Color("#c89a70"), "tunic": Color("#c8302c"), "tunic2": Color("#8a2020"), "coat": Color("#c8302c"),
		"pants": Color("#5a3a22"), "boots": Color("#5a3a22"), "belt": Color("#5a3a22"), "gold": Color("#d0b050"), "grip": Color("#5a3a22"), "blade": Color("#e8e8e0"), "blade_hi": Color("#ffffff"), "band": Color("#e8d8a0"),
		"paper": Color("#c8302c"), "paper2": Color("#8a2020"), "rib": Color("#c8a060"), "leg": Color("#b08460"),
		"geta": Color("#8a5a32"), "thong": Color("#c8302c"), "eyew": Color("#f4f0e0"), "iris": Color("#3a2a1a"), "lid": Color("#5a1414"),
		"mouth": Color("#4a0a10"), "teeth": Color("#f4ecd8"), "tongue": Color("#e86a7a"), "eye": Color("#3a2a1a")})
	karakasa.weapon_type = "fang"
	karakasa.long_hair = false
	karakasa.cape = false
	karakasa.reach = 40.0
	karakasa.skills = {"chaos": 20, "sidestep": 12, "reflect": 12}
	karakasa.def = 3
	karakasa.eva = 14
	var ulngoth := _make("UL-NGOTH", "ELDER TENDRILS", 58, 19, 70, 6, x, fc, Color(0.55, 1.0, 0.5), {
		"hair": Color("#3e5a44"), "skin": Color("#4e6e52"), "tunic": Color("#4e6e52"), "tunic2": Color("#344c38"), "coat": Color("#4e6e52"),
		"pants": Color("#344c38"), "boots": Color("#344c38"), "belt": Color("#344c38"), "gold": Color("#d0b050"), "grip": Color("#344c38"), "blade": Color("#e8e8e0"), "blade_hi": Color("#ffffff"), "band": Color("#344c38"),
		"hide": Color("#4e6e52"), "hide2": Color("#344c38"), "belly": Color("#8a9a72"), "head": Color("#7a9e86"), "tent": Color("#86a882"),
		"sucker": Color("#c8d0a8"), "wing": Color("#2e3e36"), "beak": Color("#1e1a1a"), "claw": Color("#d8d4b8"), "eye": Color("#c8ff70")})
	ulngoth.weapon_type = "fang"
	ulngoth.long_hair = false
	ulngoth.cape = false
	ulngoth.reach = 54.0
	ulngoth.front_pad = 16.0
	ulngoth.skills = {"omen": 0, "seal": 15}
	ulngoth.def = 4
	ulngoth.eva = -12
	# batch 17
	var carver := _make("CARVER", "CHAINSAW", 38, 17, 76, 6, x, fc, Color(1.0, 0.35, 0.3), {
		"hair": Color("#3a3226"), "skin": Color("#c8b4a0"), "tunic": Color("#6a6e70"), "tunic2": Color("#4e5254"), "coat": Color("#4e5636"),
		"pants": Color("#6a6e70"), "boots": Color("#2a2420"), "belt": Color("#2a2420"), "gold": Color("#a89060"), "grip": Color("#1e1c1c"),
		"blade": Color("#c0c4c8"), "blade_hi": Color("#ffffff"), "band": Color("#c02a24"), "eye": Color("#0a0808"), "mask": Color("#e8e4d8"),
		"strap": Color("#1e1c1c"), "stain": Color("#5a2a1e"), "glove": Color("#3a2e24"), "saw": Color("#d0a020"), "bar": Color("#9aa0a8"),
		"chain": Color("#4a4c52")})
	carver.weapon_type = "axe"
	carver.long_hair = false
	carver.cape = false
	carver.bulk = 0.6
	carver.reach = 36.0
	carver.skills = {"bloodthirst": 0, "echo": 0, "hurrah": 0}
	carver.def = 4
	carver.eva = -4
	var someone := _make("Y", "HIDDEN CLAWS", 32, 17, 84, 10, x, fc, Color(0.85, 0.8, 0.7), {
		"hair": Color("#2a221c"), "skin": Color("#8a9098"), "tunic": Color("#7a6a52"), "tunic2": Color("#5a4e3c"), "coat": Color("#7a6a52"),
		"pants": Color("#3a3a40"), "boots": Color("#2a2420"), "belt": Color("#4a3a2a"), "gold": Color("#b8a070"), "grip": Color("#2a2420"),
		"blade": Color("#d8d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#2a221c"), "eye": Color("#0a0a0c"), "hat": Color("#4a3e32"),
		"mask": Color("#8a9098"), "mask2": Color("#5a6068"), "glint": Color("#f0f0ff"), "glove": Color("#2a2420")})
	someone.weapon_type = "fist"
	someone.long_hair = false
	someone.cape = false
	someone.reach = 34.0
	someone.skills = {"chaos": 30, "shock": 0, "abscond": 12}
	someone.def = 3
	someone.eva = 10
	var jarrah := _make("JARRAH", "GREAT BOOMERANG", 36, 17, 80, 10, x, fc, Color(1.0, 0.7, 0.4), {
		"hair": Color("#1a1412"), "skin": Color("#5a3a28"), "tunic": Color("#a8482a"), "tunic2": Color("#7a321e"), "coat": Color("#a8482a"),
		"pants": Color("#5a3a28"), "boots": Color("#5a3a28"), "belt": Color("#3a2a1e"), "gold": Color("#c8a048"), "grip": Color("#7a5230"),
		"blade": Color("#d8d0c0"), "blade_hi": Color("#ffffff"), "band": Color("#c0302a"), "eye": Color("#0a0806"), "paint": Color("#f0ece0"),
		"ochre": Color("#d0782a"), "wood": Color("#9a6a3a")})
	jarrah.weapon_type = "axe"
	jarrah.long_hair = false
	jarrah.cape = false
	jarrah.bulk = 0.4
	jarrah.reach = 40.0
	jarrah.skills = {"encore": 12, "topple": 12, "alert": 0}
	jarrah.def = 4
	jarrah.eva = 4
	var gunk := _make("GUNK", "TOXIC OOZE", 42, 16, 78, 6, x, fc, Color(0.7, 1.0, 0.3), {
		"hair": Color("#6a8a2a"), "skin": Color("#6a8a2a"), "tunic": Color("#6a8a2a"), "tunic2": Color("#4a6420"), "coat": Color("#6a8a2a"),
		"pants": Color("#4a6420"), "boots": Color("#4a6420"), "belt": Color("#4a6420"), "gold": Color("#c8f070"), "grip": Color("#4a6420"),
		"blade": Color("#c8f070"), "blade_hi": Color("#ffffff"), "band": Color("#4a6420"), "eye": Color("#ffe040"), "goo": Color("#6a8a2a"),
		"goo2": Color("#4a6420"), "bubble": Color("#c8f070"), "bone": Color("#e8e0c8"), "can": Color("#a8582a"), "mouth": Color("#1e2a0c")})
	gunk.weapon_type = "fist"
	gunk.long_hair = false
	gunk.cape = false
	gunk.reach = 36.0
	gunk.front_pad = 6.0
	gunk.skills = {"blight": 0, "absorb": 12, "sap": 30, "thorn": 0}
	gunk.def = 2
	gunk.eva = -4
	var brix := _make("BRIX", "MAGITEK SAW", 30, 17, 80, 12, x, fc, Color(0.75, 1.0, 0.35), {
		"hair": Color("#d8743a"), "skin": Color("#3f6a8a"), "tunic": Color("#e0c890"), "tunic2": Color("#b8a070"), "coat": Color("#5a6a3a"),
		"pants": Color("#5a6a3a"), "boots": Color("#3c302c"), "belt": Color("#3c302c"), "gold": Color("#dca040"), "grip": Color("#2a2420"),
		"blade": Color("#b8c0c8"), "blade_hi": Color("#ffffff"), "band": Color("#2cb4a4"), "eye": Color("#f4ffb0"), "brass": Color("#dca040"),
		"glow": Color("#b4ff48"), "glove": Color("#c08850"), "patch": Color("#c8a050"), "saw": Color("#c0582a"), "bar": Color("#b8c0c8"),
		"chain": Color("#5c6470")})
	brix.weapon_type = "axe"
	brix.long_hair = false
	brix.cape = false
	brix.size = 0.92
	brix.reach = 34.0
	brix.skills = {"echo": 0, "momentum": 0, "sidestep": 12, "spite": 20}
	brix.def = 2
	brix.eva = 10
	var elwyn := _make("ELWYN", "HERO'S SWORD", 32, 16, 86, 12, x, fc, Color(0.6, 1.0, 0.6), {
		"hair": Color("#e8c860"), "skin": Color("#f0c8a0"), "tunic": Color("#3a8a3a"), "tunic2": Color("#2a6a2a"), "coat": Color("#3a8a3a"),
		"pants": Color("#ece4cc"), "boots": Color("#7a4a28"), "belt": Color("#5a3820"), "gold": Color("#e0b840"), "grip": Color("#5a3820"),
		"blade": Color("#dfe8f0"), "blade_hi": Color("#ffffff"), "band": Color("#3a8a3a"), "eye": Color("#2a4a8a"), "cap": Color("#3a8a3a"),
		"glove": Color("#7a4a28"), "steel": Color("#a8b0bc"), "shield": Color("#2a4a9a")})
	elwyn.long_hair = false
	elwyn.cape = false
	elwyn.skills = {"aegis": 15, "resolve": 0}
	elwyn.def = 5
	elwyn.eva = 8
	# batch 18
	var lenore := _make("LENORE", "COLD TOUCH", 33, 15, 82, 10, x, fc, Color(0.75, 0.92, 1.0), {
		"hair": Color("#14141c"), "skin": Color("#dce8f0"), "tunic": Color("#e4ecf2"), "tunic2": Color("#b8c8d4"), "coat": Color("#e4ecf2"),
		"pants": Color("#b8c8d4"), "boots": Color("#b8c8d4"), "belt": Color("#b8c8d4"), "gold": Color("#c8e8f0"), "grip": Color("#b8c8d4"),
		"blade": Color("#e0f4ff"), "blade_hi": Color("#ffffff"), "band": Color("#b8c8d4"), "eye": Color("#a8f4ff"), "shroud": Color("#e4ecf2"),
		"veil": Color("#c4d2de"), "hollow": Color("#0c1420"), "wisp": Color(0.8, 0.9, 0.96, 0.7), "glow": Color("#a8f4ff")})
	lenore.weapon_type = "fist"
	lenore.long_hair = false
	lenore.cape = false
	lenore.reach = 32.0
	lenore.skills = {"phase": 0, "mimic": 0, "dread": 0}
	lenore.def = 0
	lenore.eva = 12
	var borak := _make("BORAK", "GREATSWORD", 40, 18, 76, 12, x, fc, Color(1.0, 0.6, 0.35), {
		"hair": Color("#1a1412"), "skin": Color("#c8865a"), "tunic": Color("#c8865a"), "tunic2": Color("#a06a44"), "coat": Color("#c8865a"),
		"pants": Color("#c8865a"), "boots": Color("#8a6a4a"), "belt": Color("#4a2e1c"), "gold": Color("#c08a3a"), "grip": Color("#5a3a22"),
		"blade": Color("#c8ccd0"), "blade_hi": Color("#ffffff"), "band": Color("#4a2e1c"), "eye": Color("#1a1010"), "fur": Color("#8a6a4a"),
		"pelt": Color("#7a7470"), "pelt2": Color("#4a4644"), "steel": Color("#8a9098"), "paint": Color("#2a58a8"), "bracer": Color("#5a3a22")})
	borak.long_hair = false
	borak.cape = false
	borak.bulk = 0.6
	borak.reach = 42.0
	borak.skills = {"crush": 0, "wrath": 0, "deathmatch": 25}
	borak.def = 3
	borak.eva = 0
	var colette := _make("COLETTE", "MAGIC BRUSH", 29, 15, 82, 16, x, fc, Color(1.0, 0.75, 0.9), {
		"hair": Color("#c0602a"), "skin": Color("#f0c8a8"), "tunic": Color("#ece2cc"), "tunic2": Color("#c8bca0"), "coat": Color("#ece2cc"),
		"pants": Color("#4a5a7a"), "boots": Color("#5a3a2a"), "belt": Color("#5a3a2a"), "gold": Color("#f0c838"), "grip": Color("#6a4a2a"),
		"blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#3a78e0"), "eye": Color("#2a1a10"), "beret": Color("#2a2630"),
		"wood": Color("#b8864a"), "steel": Color("#b0b4b8"), "bristle": Color("#e8dcc0"), "glow": Color("#f0c838")})
	colette.weapon_type = "tome"
	colette.long_hair = false
	colette.cape = false
	colette.skills = {"chaos": 35, "seal": 12, "perfection": 0}
	colette.def = 4
	colette.eva = 6
	var haskett := _make("HASKETT", "IRON CHAIN", 36, 16, 82, 8, x, fc, Color(0.75, 0.8, 0.9), {
		"hair": Color("#b8b8b0"), "skin": Color("#d8a888"), "tunic": Color("#4a5260"), "tunic2": Color("#363c48"), "coat": Color("#4a5260"),
		"pants": Color("#2e323a"), "boots": Color("#1a1a1e"), "belt": Color("#2a2220"), "gold": Color("#c8a040"), "grip": Color("#2a2220"),
		"blade": Color("#a8acb4"), "blade_hi": Color("#ffffff"), "band": Color("#363c48"), "eye": Color("#1a1010"), "brass": Color("#c8a040"),
		"cap": Color("#3a404c"), "glove": Color("#1a1a1e"), "chain": Color("#a8acb4"), "chain2": Color("#5a5e66"), "iron": Color("#6a6e76"),
		"whip": Color("#5a5e66")})
	haskett.weapon_type = "whip"
	haskett.long_hair = false
	haskett.cape = false
	haskett.bulk = 0.4
	haskett.reach = 44.0
	haskett.skills = {"cancel": 15, "dominate": 0, "disarm": 12}
	haskett.def = 6
	haskett.eva = 0
	var clara := _make("CLARA", "HALO", 27, 14, 84, 6, x, fc, Color(1.0, 0.92, 0.6), {
		"hair": Color("#d8b070"), "skin": Color("#f4d8c0"), "tunic": Color("#f4f0e8"), "tunic2": Color("#d8d0c0"), "coat": Color("#3a68b8"),
		"pants": Color("#f4f0e8"), "boots": Color("#f4d8c0"), "belt": Color("#e8c050"), "gold": Color("#e8c050"), "grip": Color("#e8c050"),
		"blade": Color("#fff4c0"), "blade_hi": Color("#ffffff"), "band": Color("#3a68b8"), "eye": Color("#3a2a1a"), "mantle": Color("#3a68b8"),
		"halo": Color("#f8d860"), "stem": Color("#4a8a3a"), "lily": Color("#ffffff"), "glow": Color("#fff0a0")})
	clara.weapon_type = "tome"
	clara.long_hair = false
	clara.cape = false
	clara.skills = {"miracle": 20, "favor": 0, "revive": 0}
	clara.def = 2
	clara.eva = 6
	var gus := _make("GUS", "FISHING ROD", 33, 15, 82, 10, x, fc, Color(1.0, 0.9, 0.4), {
		"hair": Color("#c8c8c0"), "skin": Color("#d89a78"), "tunic": Color("#3a4a6a"), "tunic2": Color("#2a3650"), "coat": Color("#e8c030"),
		"pants": Color("#3a4458"), "boots": Color("#2a4a3a"), "belt": Color("#2a2420"), "gold": Color("#c8a040"), "grip": Color("#5a3a22"),
		"blade": Color("#a8acb0"), "blade_hi": Color("#ffffff"), "band": Color("#d83030"), "eye": Color("#1a1010"), "rod": Color("#c8a860"),
		"steel": Color("#a8acb0"), "line": Color("#e8e8e8"), "scale": Color("#a8b8c8"), "whip": Color("#e8e8e8")})
	gus.weapon_type = "whip"
	gus.long_hair = false
	gus.cape = false
	gus.reach = 46.0
	gus.skills = {"luck": 6, "finisher": 0, "grit": 0, "roulette": 30}
	gus.def = 3
	gus.eva = 4
	var khekka := _make("KHEKKA", "BONE AXE", 30, 17, 80, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#2a2018"), "skin": Color("#c8a468"), "tunic": Color("#7a5a3a"), "tunic2": Color("#5a4028"), "coat": Color("#7a5a3a"),
		"pants": Color("#c8a468"), "boots": Color("#5a4026"), "belt": Color("#4a3020"), "gold": Color("#c8a040"), "grip": Color("#e8dcc0"),
		"blade": Color("#8e9088"), "blade_hi": Color("#e8e8e0"), "band": Color("#7a5a3a"), "eye": Color("#f0d030"), "fur": Color("#c8a468"),
		"spot": Color("#5a4026"), "mane": Color("#2a2018"), "muzzle": Color("#2e2620"), "mouth": Color("#8a2a2a"), "hide": Color("#7a5a3a"),
		"bone": Color("#e8dcc0")})
	khekka.weapon_type = "axe"
	khekka.long_hair = false
	khekka.cape = false
	khekka.reach = 38.0
	khekka.skills = {"bloodthirst": 0, "predator": 0, "hype": 25}
	khekka.def = 3
	khekka.eva = 8
	var thago := _make("THAGO", "THAGOMIZER", 46, 17, 76, 8, x, fc, Color(0.75, 1.0, 0.6), {
		"hair": Color("#42583e"), "skin": Color("#5e7a5a"), "tunic": Color("#5e7a5a"), "tunic2": Color("#42583e"), "coat": Color("#5e7a5a"),
		"pants": Color("#42583e"), "boots": Color("#42583e"), "belt": Color("#42583e"), "gold": Color("#e0b040"), "grip": Color("#42583e"),
		"blade": Color("#f0e4c4"), "blade_hi": Color("#ffffff"), "band": Color("#5e7a5a"), "eye": Color("#f0b830"), "fur": Color("#5e7a5a"),
		"fur2": Color("#42583e"), "belly": Color("#c8c098"), "paw": Color("#42583e"), "plate": Color("#c87a3a"), "flush": Color("#e83020"),
		"horn": Color("#f0e4c4"), "mouth": Color("#8a3a2a"), "glow": Color("#e8d080")})
	thago.weapon_type = "tail"
	thago.long_hair = false
	thago.cape = false
	thago.reach = 60.0
	thago.front_pad = 22.0
	thago.skills = {"thorn": 0, "counter": 12}
	thago.def = 5
	thago.eva = -10
	# batch 19
	var mhulctl := _make("MH'ULCTL", "TENTACLES", 35, 18, 77, 8, x, fc, Color(0.8, 0.55, 1.0), {
		"hair": Color("#2a2434"), "skin": Color("#e8e4dc"), "tunic": Color("#3a3248"), "tunic2": Color("#2a2434"), "coat": Color("#3a3248"),
		"pants": Color("#2a2434"), "boots": Color("#2a2434"), "belt": Color("#2a2434"), "gold": Color("#c070ff"), "grip": Color("#5a3a6a"),
		"blade": Color("#d8a8c8"), "blade_hi": Color("#ffffff"), "band": Color("#3a3248"), "eye": Color("#c070ff"), "robe": Color("#4a4258"),
		"robe2": Color("#342c40"), "mask": Color("#e8e4dc"), "mask2": Color("#b8b2a8"), "tent": Color("#9a62a8"), "tent2": Color("#704884"),
		"sucker": Color("#e0b8d4"), "maw": Color("#120818"), "teeth": Color("#f0e8e0"), "glow": Color("#c070ff")})
	mhulctl.weapon_type = "whip"
	mhulctl.long_hair = false
	mhulctl.cape = false
	mhulctl.reach = 44.0
	mhulctl.skills = {"mimic": 0, "omen": 0, "chaos": 40}
	mhulctl.def = 2
	mhulctl.eva = 6
	var boulder := _make("BOULDER", "TAIL CLUB", 44, 17, 71, 6, x, fc, Color(0.95, 0.85, 0.55), {
		"hair": Color("#5e5236"), "skin": Color("#8a7a52"), "tunic": Color("#8a7a52"), "tunic2": Color("#5e5236"), "coat": Color("#8a7a52"),
		"pants": Color("#5e5236"), "boots": Color("#5e5236"), "belt": Color("#5e5236"), "gold": Color("#e0b040"), "grip": Color("#5e5236"),
		"blade": Color("#f0e4c4"), "blade_hi": Color("#ffffff"), "band": Color("#8a7a52"), "eye": Color("#e0a020"), "fur": Color("#6e6a4a"),
		"fur2": Color("#4c4832"), "belly": Color("#bcb48c"), "paw": Color("#4c4832"), "plate": Color("#b8925a"), "spike": Color("#f0e4c4"),
		"club": Color("#8c6e44"), "horn": Color("#f0e4c4"), "mouth": Color("#7a3a2a")})
	boulder.weapon_type = "tail"
	boulder.long_hair = false
	boulder.cape = false
	boulder.reach = 64.0
	boulder.front_pad = 28.0
	boulder.skills = {"pendulum": 0}
	boulder.def = 8
	boulder.eva = -13
	var prickles := _make("PRICKLES", "SPINES", 36, 15, 80, 8, x, fc, Color(0.6, 1.0, 0.5), {
		"hair": Color("#346a2a"), "skin": Color("#4a8a3a"), "tunic": Color("#4a8a3a"), "tunic2": Color("#346a2a"), "coat": Color("#4a8a3a"),
		"pants": Color("#346a2a"), "boots": Color("#8a6a3a"), "belt": Color("#346a2a"), "gold": Color("#ffd040"), "grip": Color("#346a2a"),
		"blade": Color("#f4ecc8"), "blade_hi": Color("#ffffff"), "band": Color("#4a8a3a"), "eye": Color("#1a1a10"), "green": Color("#4a8a3a"),
		"green2": Color("#346a2a"), "rib": Color("#62a64c"), "spine": Color("#f4ecc8"), "flower": Color("#f06090"), "flower2": Color("#ffd040"),
		"mouth": Color("#3a1a10"), "root": Color("#8a6a3a")})
	prickles.weapon_type = "fist"
	prickles.long_hair = false
	prickles.cape = false
	prickles.reach = 32.0
	prickles.skills = {"thorn": 0, "counter": 12, "absorb": 12}
	prickles.def = 4
	prickles.eva = 0
	var wailroot := _make("WAILROOT", "SHRIEK", 22, 14, 84, 8, x, fc, Color(0.75, 1.0, 0.55), {
		"hair": Color("#4a9a3a"), "skin": Color("#d8b888"), "tunic": Color("#d8b888"), "tunic2": Color("#a88858"), "coat": Color("#d8b888"),
		"pants": Color("#a88858"), "boots": Color("#a88858"), "belt": Color("#a88858"), "gold": Color("#b8f088"), "grip": Color("#a88858"),
		"blade": Color("#b8f088"), "blade_hi": Color("#ffffff"), "band": Color("#4a9a3a"), "eye": Color("#1a0e08"), "root": Color("#d8b888"),
		"root2": Color("#a88858"), "leaf": Color("#4a9a3a"), "leaf2": Color("#2e6e26"), "mouth": Color("#2a0a08"), "glow": Color("#b8f088")})
	wailroot.weapon_type = "tome"
	wailroot.long_hair = false
	wailroot.cape = false
	wailroot.skills = {"echo": 0, "endure": 0, "cancel": 20, "silencer": 4}
	wailroot.def = 2
	wailroot.eva = 14
	var morgawr := _make("MORGAWR", "FANGS", 67, 17, 73, 8, x, fc, Color(0.55, 0.9, 1.0), {
		"hair": Color("#1e5664"), "skin": Color("#2e7a8a"), "tunic": Color("#2e7a8a"), "tunic2": Color("#1e5664"), "coat": Color("#2e7a8a"),
		"pants": Color("#1e5664"), "boots": Color("#1e5664"), "belt": Color("#1e5664"), "gold": Color("#e0603a"), "grip": Color("#1e5664"),
		"blade": Color("#f4f0e0"), "blade_hi": Color("#ffffff"), "band": Color("#2e7a8a"), "eye": Color("#f0e040"), "scale": Color("#2e7a8a"),
		"scale2": Color("#1e5664"), "belly": Color("#c8e0c0"), "crest": Color("#e0603a"), "mouth": Color("#6a1a2a"), "teeth": Color("#f4f0e0"),
		"water": Color("#3a7ac8"), "water2": Color("#9ad0f0"), "foam": Color("#e8f6ff")})
	morgawr.weapon_type = "fang"
	morgawr.long_hair = false
	morgawr.cape = false
	morgawr.reach = 50.0
	morgawr.front_pad = 14.0
	morgawr.skills = {"surge": 15, "encore": 12, "abscond": 10}
	morgawr.def = 3
	morgawr.eva = -8
	var gulp := _make("GULP", "TONGUE", 40, 15, 84, 8, x, fc, Color(0.7, 1.0, 0.45), {
		"hair": Color("#3e7e26"), "skin": Color("#5aa83a"), "tunic": Color("#5aa83a"), "tunic2": Color("#3e7e26"), "coat": Color("#5aa83a"),
		"pants": Color("#3e7e26"), "boots": Color("#3e7e26"), "belt": Color("#3e7e26"), "gold": Color("#f0c020"), "grip": Color("#3e7e26"),
		"blade": Color("#e86a8a"), "blade_hi": Color("#ffffff"), "band": Color("#5aa83a"), "eye": Color("#f0c020"), "frog": Color("#5aa83a"),
		"frog2": Color("#3e7e26"), "belly": Color("#e8d870"), "spot": Color("#2e5a1e"), "pupil": Color("#101008"), "mouth": Color("#a83a4a"),
		"tongue": Color("#e86a8a"), "whip": Color("#e86a8a")})
	gulp.weapon_type = "whip"
	gulp.long_hair = false
	gulp.cape = false
	gulp.reach = 44.0
	gulp.front_pad = 6.0
	gulp.skills = {"sap": 40, "disarm": 18, "absorb":9}
	gulp.def = 2
	gulp.eva = 8
	var lycia := _make("LYCIA", "THREE HEADS", 42, 17, 80, 10, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#6a3a1a"), "skin": Color("#c8964a"), "tunic": Color("#c8964a"), "tunic2": Color("#9a6e34"), "coat": Color("#c8964a"),
		"pants": Color("#9a6e34"), "boots": Color("#9a6e34"), "belt": Color("#9a6e34"), "gold": Color("#e0a040"), "grip": Color("#9a6e34"),
		"blade": Color("#f4ecd8"), "blade_hi": Color("#ffffff"), "band": Color("#c8964a"), "eye": Color("#f0c020"), "fur": Color("#c8964a"),
		"fur2": Color("#9a6e34"), "belly": Color("#e8d0a0"), "paw": Color("#9a6e34"), "mane": Color("#7a3a1a"), "nose": Color("#3a2018"),
		"fang": Color("#f4ecd8"), "mouth": Color("#7a2a1a"), "goat": Color("#d8d0c0"), "goat2": Color("#a89e8a"), "ghorn": Color("#5a4a3a"),
		"snake": Color("#5a8a2a"), "snake2": Color("#3a621e"), "sneye": Color("#f0d020")})
	lycia.weapon_type = "claw"
	lycia.long_hair = false
	lycia.cape = false
	lycia.reach = 44.0
	lycia.front_pad = 14.0
	lycia.skills = {"triforce": 15, "ignis": 15}
	lycia.def = 5
	lycia.eva = 2
	var grusk := _make("GRUSK", "MORNINGSTAR", 38, 17, 78, 10, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#5a3820"), "skin": Color("#a87a50"), "tunic": Color("#5a4a30"), "tunic2": Color("#43361f"), "coat": Color("#5a4a30"),
		"pants": Color("#4a3a26"), "boots": Color("#3a2a1a"), "belt": Color("#3a2a1a"), "gold": Color("#c8a040"), "grip": Color("#5a3a22"),
		"blade": Color("#b8bcc4"), "blade_hi": Color("#ffffff"), "band": Color("#3a2a1a"), "eye": Color("#f0c030"), "fur": Color("#7a5030"),
		"fur2": Color("#5a3820"), "nose": Color("#2a1a14"), "tusk": Color("#f0e8d0"), "iron": Color("#6a6e76"), "spike": Color("#c8ccd4"),
		"sack": Color("#b89a68"), "sack2": Color("#8a7048")})
	grusk.weapon_type = "axe"
	grusk.long_hair = false
	grusk.cape = false
	grusk.bulk = 0.5
	grusk.reach = 40.0
	grusk.skills = {"vantage": 0, "rattle": 0}
	grusk.def = 3
	grusk.eva = 4
	# batch 20
	var cedric := _make("CEDRIC", "LONGSWORD", 36, 16, 82, 8, x, fc, Color(0.6, 0.8, 1.0), {
		"hair": Color("#5a3a1a"), "skin": Color("#e0b088"), "tunic": Color("#2a4a9a"), "tunic2": Color("#1c3470"), "coat": Color("#2a4a9a"),
		"pants": Color("#8a94a4"), "boots": Color("#5a626e"), "belt": Color("#5a3a22"), "gold": Color("#e0b440"), "grip": Color("#5a3a22"),
		"blade": Color("#d8e0e8"), "blade_hi": Color("#ffffff"), "band": Color("#2a4a9a"), "eye": Color("#0c0c14"), "steel": Color("#a8b2c0"),
		"steel2": Color("#76808e"), "steel_hi": Color("#e8eef4"), "shield": Color("#2a4a9a"), "plume": Color("#3a6ad0")})
	cedric.weapon_type = "sword"
	cedric.long_hair = false
	cedric.cape = false
	cedric.armored = true
	cedric.bulk = 0.4
	cedric.skills = {"aegis": 15, "veteran": 0, "poise": 0}
	cedric.def = 7
	cedric.eva = -2
	var toby := _make("TOBY", "ASH SPEAR", 27, 14, 84, 10, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#c0502a"), "skin": Color("#f0c49c"), "tunic": Color("#2a4a9a"), "tunic2": Color("#1c3470"), "coat": Color("#2a4a9a"),
		"pants": Color("#6a5a44"), "boots": Color("#4a3424"), "belt": Color("#4a3424"), "gold": Color("#e0b440"), "grip": Color("#c8a878"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#2a4a9a"), "eye": Color("#1a1008"), "gambeson": Color("#c8b48a"),
		"steel": Color("#8a929c"), "steel_hi": Color("#d0d8e0"), "freckle": Color("#c07850"), "skin2": Color("#8a5a32")})
	toby.weapon_type = "spear"
	toby.long_hair = false
	toby.cape = false
	toby.reach = 44.0
	toby.skills = {"sol": 10, "spite": 40, "focus": 40, "hype": 40, "miracle": 11}
	toby.def = 5
	toby.eva = 10
	var vesna := _make("VESNA", "SPELLBLADE", 31, 14, 84, 10, x, fc, Color(0.8, 0.65, 1.0), {
		"hair": Color("#e0e0ec"), "skin": Color("#e8c4a8"), "tunic": Color("#5a3a8a"), "tunic2": Color("#40286a"), "coat": Color("#5a3a8a"),
		"pants": Color("#2e2638"), "boots": Color("#3a2a2a"), "belt": Color("#3a2a2a"), "gold": Color("#e0b440"), "grip": Color("#3a2a4a"),
		"blade": Color("#dce4f0"), "blade_hi": Color("#ffffff"), "band": Color("#5a3a8a"), "eye": Color("#2a1a4a"), "steel": Color("#7c8696"),
		"steel_hi": Color("#e8eef4"), "glove": Color("#3a2a2a"), "gem": Color("#b080ff")})
	vesna.weapon_type = "magic"
	vesna.long_hair = false
	vesna.cape = false
	vesna.skills = {"ignis": 15, "surge": 22, "again": 15, "parry": 12}
	vesna.def = 4
	vesna.eva = 6
	var thorvald := _make("THORVALD", "GREATSWORD", 38, 16, 80, 8, x, fc, Color(0.6, 0.9, 1.0), {
		"hair": Color("#e09a40"), "skin": Color("#e4b494"), "tunic": Color("#4a4e56"), "tunic2": Color("#33363c"), "coat": Color("#4a4e56"),
		"pants": Color("#33363c"), "boots": Color("#3a2a1e"), "belt": Color("#3a2a1e"), "gold": Color("#c8a040"), "grip": Color("#3a2a1e"),
		"blade": Color("#c4ccd6"), "blade_hi": Color("#ffffff"), "band": Color("#4a4e56"), "eye": Color("#10141a"), "steel": Color("#50565f"),
		"steel2": Color("#33373e"), "steel_hi": Color("#a8b0bc"), "mail": Color("#6e747e"), "mail2": Color("#4a4e56"), "fur": Color("#7a5a3a"),
		"fur2": Color("#54402a"), "glove": Color("#3a2a1e"), "rune": Color("#5ab8f0")})
	thorvald.weapon_type = "sword"
	thorvald.long_hair = false
	thorvald.cape = false
	thorvald.armored = true
	thorvald.bulk = 0.6
	thorvald.reach = 42.0
	thorvald.skills = {"seal": 22, "ward": 0, "aegis": 10}
	thorvald.def = 7
	thorvald.eva = -2
	var fenn := _make("FENN", "LONGBOW", 29, 16, 88, 15, x, fc, Color(0.6, 1.0, 0.6), {
		"hair": Color("#2a1c14"), "skin": Color("#d8a882"), "tunic": Color("#6a4a2e"), "tunic2": Color("#4e3620"), "coat": Color("#2e5a32"),
		"pants": Color("#4a4a36"), "boots": Color("#3a2a1c"), "belt": Color("#3a2a1c"), "gold": Color("#c8a040"), "grip": Color("#6a4a2e"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#2e5a32"), "eye": Color("#e8e0c8"), "cloak": Color("#2e5a32"),
		"cloak2": Color("#1e4022"), "wood": Color("#9a6a38"), "string": Color("#ece4d0"), "quiver": Color("#5a3c22"), "fletch": Color("#e8e0c8"),
		"glove": Color("#5a3c22")})
	fenn.weapon_type = "bow"
	fenn.long_hair = false
	fenn.cape = false
	fenn.skills = {"deadeye": 45, "sidestep": 22, "terra": 12}
	fenn.def = 3
	fenn.eva = 10
	var bram := _make("BRAM", "HUNTING BOW", 31, 17, 84, 10, x, fc, Color(1.0, 0.75, 0.45), {
		"hair": Color("#6a4424"), "skin": Color("#e0b08a"), "tunic": Color("#9a4a2a"), "tunic2": Color("#74361e"), "coat": Color("#9a4a2a"),
		"pants": Color("#5a5038"), "boots": Color("#4a3220"), "belt": Color("#4a3220"), "gold": Color("#c8a040"), "grip": Color("#5a3a22"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#9a4a2a"), "eye": Color("#1a1008"), "cap": Color("#6a5038"),
		"feather": Color("#c88a3a"), "feather2": Color("#3a2414"), "shirt": Color("#4a6a3a"), "horn": Color("#e8dcc0"), "gauntlet": Color("#a07848"),
		"glove": Color("#7a5a38"), "steel": Color("#8a929c"), "wood": Color("#7a5230"), "string": Color("#ece4d0"), "quiver": Color("#6a4a2a"),
		"fletch": Color("#5a8a3a"), "falcon": Color("#8a6038"), "falcon2": Color("#4a3020"), "breast": Color("#f4ead4"), "talon": Color("#f0c030")})
	bram.weapon_type = "bow"
	bram.long_hair = false
	bram.cape = false
	bram.skills = {"finisher": 0, "headshot": 10, "predator": 0}
	bram.def = 3
	bram.eva = 6
	var corvin := _make("CORVIN", "RECURVE", 32, 15, 82, 8, x, fc, Color(0.95, 0.8, 0.55), {
		"hair": Color("#3a261a"), "skin": Color("#d4a07a"), "tunic": Color("#b0885a"), "tunic2": Color("#8a6640"), "coat": Color("#b0885a"),
		"pants": Color("#5a4632"), "boots": Color("#4a3624"), "belt": Color("#3a2a1c"), "gold": Color("#c8a040"), "grip": Color("#5a3a22"),
		"blade": Color("#b8c0c8"), "blade_hi": Color("#ffffff"), "band": Color("#b0885a"), "eye": Color("#140e08"), "fur": Color("#7a6a58"),
		"fur2": Color("#3a3028"), "pelt": Color("#c8682a"), "steel": Color("#6a7078"), "steel2": Color("#4a5058"), "glove": Color("#8a6640"),
		"wood": Color("#5a3a20"), "string": Color("#d8ccb0"), "quiver": Color("#7a6a58"), "fletch": Color("#3a3028")})
	corvin.weapon_type = "bow"
	corvin.long_hair = false
	corvin.cape = false
	corvin.skills = {"vantage": 0, "sap": 40, "cancel": 29, "assay": 0}
	corvin.def = 4
	corvin.eva = 4
	var kit := _make("KIT", "DIRK", 25, 14, 86, 14, x, fc, Color(0.7, 0.7, 0.85), {
		"hair": Color("#2a2a30"), "skin": Color("#e0b494"), "tunic": Color("#5a4a3a"), "tunic2": Color("#7a6248"), "coat": Color("#3a3a42"),
		"pants": Color("#3a3a42"), "boots": Color("#2a2a2e"), "belt": Color("#2a2420"), "gold": Color("#f0c840"), "grip": Color("#2a2420"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#3a3a42"), "eye": Color("#e8e8d8"), "cloak": Color("#3a3a42"),
		"scarf": Color("#5a2a2a"), "sack": Color("#a8906a"), "purse": Color("#8a3a5a"), "glove": Color("#2a2420"), "steel": Color("#8a929c")})
	kit.weapon_type = "dagger"
	kit.long_hair = false
	kit.cape = false
	kit.skills = {"sidestep": 25, "alert": 0, "luck": 6, "sol": 30, "abscond": 10}
	kit.def = 2
	kit.eva = 16
	# batch 21
	var crescens := _make("CRESCENS", "ARM BLADE", 34, 16, 80, 11, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#3a2a1a"), "skin": Color("#d8a47a"), "tunic": Color("#8a2a24"), "tunic2": Color("#6a1e1a"), "coat": Color("#8a2a24"),
		"pants": Color("#8a2a24"), "boots": Color("#5a3a22"), "belt": Color("#5a3a22"), "gold": Color("#c8a040"), "grip": Color("#5a3a22"),
		"blade": Color("#d8e0e8"), "blade_hi": Color("#ffffff"), "band": Color("#8a2a24"), "eye": Color("#0c0808"), "helm": Color("#b8c0c8"),
		"helm2": Color("#7a828c"), "scale": Color("#b08a3a"), "cloth": Color("#e8dcc0"), "wrap": Color("#d8ccb0"), "steel": Color("#9aa2ac"),
		"crest": Color("#c02a2a")})
	crescens.weapon_type = "sword"
	crescens.long_hair = false
	crescens.cape = false
	crescens.armored = true
	crescens.bulk = 0.6
	crescens.reach = 30.0
	crescens.skills = {"deathmatch": 30, "grit": 0, "meteor": 12}
	crescens.def = 6
	crescens.eva = -2
	var auguste := _make("AUGUSTE", "CLEAVER", 32, 15, 84, 14, x, fc, Color(1.0, 0.6, 0.3), {
		"hair": Color("#2a1c14"), "skin": Color("#e8b898"), "tunic": Color("#f2f0ea"), "tunic2": Color("#9a9690"), "coat": Color("#f2f0ea"),
		"pants": Color("#3a3a40"), "pants2": Color("#d8d8d8"), "boots": Color("#2a2a2a"), "belt": Color("#3a3a40"), "gold": Color("#c8a040"),
		"grip": Color("#5a3a22"), "blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#c02a2a"), "eye": Color("#100808"),
		"hat": Color("#ffffff"), "apron": Color("#e4e2dc"), "iron": Color("#2a2a30")})
	auguste.weapon_type = "axe"
	auguste.long_hair = false
	auguste.cape = false
	auguste.bulk = 0.5
	auguste.skills = {"ignis": 20, "sap": 32, "rally": 0, "sol": 22}
	auguste.def = 5
	auguste.eva = 4
	var odile := _make("ODILE", "SHEARS", 27, 17, 88, 12, x, fc, Color(0.9, 0.7, 1.0), {
		"hair": Color("#8a8088"), "skin": Color("#ecc6a8"), "tunic": Color("#6a2a5a"), "tunic2": Color("#4e1e42"), "coat": Color("#6a2a5a"),
		"pants": Color("#6a2a5a"), "boots": Color("#2a1e1a"), "belt": Color("#4e1e42"), "gold": Color("#e0b440"), "grip": Color("#2a2a30"),
		"blade": Color("#d8e0e8"), "blade_hi": Color("#ffffff"), "band": Color("#c03040"), "eye": Color("#1a1018"), "apron": Color("#f0ece4"),
		"tape": Color("#f0d040"), "steel": Color("#b8c0c8"), "cushion": Color("#d04050")})
	odile.weapon_type = "dagger"
	odile.long_hair = false
	odile.cape = false
	odile.reach = 34.0
	odile.skills = {"sever": 35, "seal": 30, "sidestep": 10, "cancel": 13, "perfection": 0}
	odile.def = 3
	odile.eva = 10
	var kyosuke := _make("KYOSUKE", "WORN KATANA", 30, 17, 86, 14, x, fc, Color(0.75, 0.8, 0.9), {
		"hair": Color("#1a1a1e"), "skin": Color("#dcae88"), "tunic": Color("#7a7c80"), "tunic2": Color("#4a4c50"), "coat": Color("#7a7c80"),
		"pants": Color("#2e3038"), "boots": Color("#c8b070"), "belt": Color("#3a3028"), "gold": Color("#a08840"), "grip": Color("#2a2420"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#4a4c50"), "eye": Color("#0c0c10"), "hat": Color("#c8a860"),
		"straw": Color("#c8b070"), "patch": Color("#5a5040"), "saya": Color("#3a2a24"), "tsuba": Color("#4a4440")})
	kyosuke.weapon_type = "sword"
	kyosuke.long_hair = false
	kyosuke.cape = false
	kyosuke.skills = {"sever": 31, "silencer": 7, "riposte": 12, "again": 15}
	kyosuke.def = 3
	kyosuke.eva = 8
	var obadiah := _make("OBADIAH", "PIKE", 32, 17, 82, 8, x, fc, Color(0.85, 0.85, 0.7), {
		"hair": Color("#5a3a22"), "skin": Color("#e0b08a"), "tunic": Color("#c8a06a"), "tunic2": Color("#a07c4a"), "coat": Color("#c8a06a"),
		"pants": Color("#5a5a60"), "stocking": Color("#8a8a90"), "boots": Color("#2a2420"), "belt": Color("#4a3424"), "gold": Color("#c8a040"),
		"grip": Color("#a07a4a"), "blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#a02a2a"), "eye": Color("#100c08"),
		"steel": Color("#a8b0bc"), "steel2": Color("#6a727e"), "sash": Color("#b02a2a"), "sleeve": Color("#b08a58"), "glove": Color("#8a6a44")})
	obadiah.weapon_type = "spear"
	obadiah.long_hair = false
	obadiah.cape = false
	obadiah.armored = true
	obadiah.reach = 54.0
	obadiah.skills = {"vantage": 0, "impact": 0, "topple": 15}
	obadiah.def = 5
	obadiah.eva = 0
	var teresa := _make("TERESA", "BANNER SPEAR", 31, 16, 84, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#b0402a"), "skin": Color("#f0c8a8"), "tunic": Color("#9a1e2a"), "tunic2": Color("#74161e"), "coat": Color("#9a1e2a"),
		"pants": Color("#3a3440"), "boots": Color("#4a3020"), "belt": Color("#4a3020"), "gold": Color("#e8c040"), "grip": Color("#8a6038"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#9a1e2a"), "eye": Color("#1a0c08"), "steel": Color("#a8b0bc"),
		"shirt": Color("#ece6da"), "glove": Color("#6a4a2a"), "flag": Color("#2a4a9a"), "flag2": Color("#e8c040"), "emblem": Color("#f4f0e0")})
	teresa.weapon_type = "spear"
	teresa.long_hair = false
	teresa.cape = false
	teresa.reach = 44.0
	teresa.skills = {"hype": 30, "rally": 0, "hurrah": 0}
	teresa.def = 4
	teresa.eva = 4
	var taavi := _make("TAAVI", "SCOPED RIFLE", 25, 18, 90, 12, x, fc, Color(0.85, 0.95, 1.0), {
		"hair": Color("#d8c8a0"), "skin": Color("#f0ccb0"), "tunic": Color("#eef2f4"), "tunic2": Color("#c8d0d8"), "coat": Color("#eef2f4"),
		"pants": Color("#b8c2ca"), "boots": Color("#5a5048"), "belt": Color("#8a8a80"), "gold": Color("#b0a070"), "grip": Color("#6a4a2a"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#8a9098"), "eye": Color("#2a3a4a"), "scarf": Color("#8a9098"),
		"glove": Color("#f4f6f8"), "pouch": Color("#b8c0b0"), "stock": Color("#7a5230"), "barrel": Color("#3a3c42"), "lens": Color("#a0e0ff")})
	taavi.weapon_type = "bow"
	taavi.long_hair = false
	taavi.cape = false
	taavi.skills = {"silencer": 10, "headshot": 20, "assay": 0, "vantage": 0}
	taavi.def = 1
	taavi.eva = 8
	var kidvalor := _make("KID VALOR", "PLUCKY FISTS", 24, 14, 86, 12, x, fc, Color(1.0, 0.5, 0.4), {
		"hair": Color("#e0a030"), "hair2": Color("#b07a20"), "skin": Color("#f2c8a4"), "tunic": Color("#c42a2a"), "tunic2": Color("#9a1e1e"),
		"coat": Color("#c42a2a"), "pants": Color("#c42a2a"), "boots": Color("#e8c040"), "belt": Color("#e8c040"), "gold": Color("#e8c040"),
		"grip": Color("#e8c040"), "blade": Color("#ffffff"), "blade_hi": Color("#ffffff"), "band": Color("#2aa84a"), "band2": Color("#2a4aaa"),
		"eye": Color("#0c0c14"), "cape": Color("#2a4aaa"), "cape2": Color("#1c3480"), "arm": Color("#c42a2a"), "arm2": Color("#9a1e1e")})
	kidvalor.weapon_type = "fist"
	kidvalor.long_hair = false
	kidvalor.cape = false
	kidvalor.reach = 27.0
	kidvalor.skills = {"sidestep": 12, "luck": 6, "resolve": 0, "topple": 10, "again": 11}
	kidvalor.def = 2
	kidvalor.eva = 14
	var ned := _make("NED", "LONGBOW", 30, 21, 84, 10, x, fc, Color(1.0, 0.85, 0.75), {
		"hair": Color("#8a5a2a"), "skin": Color("#e4b08a"), "tunic": Color("#e8e0cc"), "tunic2": Color("#c8bea4"), "coat": Color("#e8e0cc"),
		"pants": Color("#5a6a3a"), "boots": Color("#4a3420"), "belt": Color("#4a3420"), "gold": Color("#c8a040"), "grip": Color("#6a4a2a"),
		"blade": Color("#c8d0d8"), "blade_hi": Color("#ffffff"), "band": Color("#b02a2a"), "eye": Color("#140e08"), "steel": Color("#8a929c"),
		"cross": Color("#c02a2a"), "lead": Color("#6a6e78"), "bracer": Color("#7a5434"), "glove": Color("#7a5434"), "wood": Color("#a0703a"),
		"string": Color("#ece4d0"), "quiver": Color("#7a5a38"), "fletch": Color("#f0f0f0")})
	ned.weapon_type = "bow"
	ned.long_hair = false
	ned.cape = false
	ned.skills = {"luna": 35, "focus": 30}
	ned.def = 4
	ned.eva = 4
	var ryuji := _make("RYUJI", "LEAD PIPE", 32, 16, 80, 12, x, fc, Color(0.7, 0.6, 1.0), {
		"hair": Color("#14141a"), "skin": Color("#e0b490"), "tunic": Color("#1c1c26"), "tunic2": Color("#0c0c12"), "coat": Color("#1c1c26"),
		"pants": Color("#22222c"), "boots": Color("#f0f0f0"), "belt": Color("#3a3a44"), "gold": Color("#e8c040"), "grip": Color("#7a7e88"),
		"blade": Color("#9aa0aa"), "blade_hi": Color("#ffffff"), "band": Color("#c02a2a"), "eye": Color("#0c0c10"), "shirt": Color("#e8e8e4"),
		"wrap": Color("#f4f2ec"), "pipe": Color("#7a7e88"), "pick": Color("#d8c090")})
	ryuji.weapon_type = "axe"
	ryuji.long_hair = false
	ryuji.cape = false
	ryuji.skills = {"resolve": 0, "spite": 30, "counter": 12}
	ryuji.def = 3
	ryuji.eva = 4
	# batch 22
	var ignatius := _make("IGNATIUS", "FOOL'S FIRE", 21, 15, 84, 13, x, fc, Color(0.45, 0.8, 1.0), {
		"hair": Color("#3a7ae8"), "skin": Color("#7ad4ff"), "tunic": Color("#3a7ae8"), "tunic2": Color("#2450b0"), "coat": Color("#3a7ae8"),
		"pants": Color("#3a7ae8"), "boots": Color("#2450b0"), "belt": Color("#2450b0"), "gold": Color("#f0ffff"), "grip": Color("#2450b0"),
		"blade": Color("#7ad4ff"), "blade_hi": Color("#f0ffff"), "band": Color("#7ad4ff"), "eye": Color("#101c50"), "glow": Color("#5ac0ff"),
		"flame": Color("#2f6ae0"), "flame2": Color("#6accff"), "flame3": Color("#eaffff")})
	ignatius.weapon_type = "tome"
	ignatius.long_hair = false
	ignatius.cape = false
	ignatius.skills = {"phase": 0, "hex": 20, "grudge": 30}
	ignatius.def = 0
	ignatius.eva = 18
	var grimshaw := _make("GRIMSHAW", "TALONS", 29, 16, 82, 10, x, fc, Color(1.0, 0.25, 0.2), {
		"hair": Color("#2c2836"), "skin": Color("#a8a096"), "tunic": Color("#2c2836"), "tunic2": Color("#1a1822"), "coat": Color("#2c2836"),
		"pants": Color("#2c2836"), "boots": Color("#1a1822"), "belt": Color("#1a1822"), "gold": Color("#a8a096"), "grip": Color("#1a1822"),
		"blade": Color("#c8c0b4"), "blade_hi": Color("#ffffff"), "band": Color("#7a1a1a"), "eye": Color("#ff3a24"), "glow": Color("#ff3a24"),
		"robe": Color("#34303f"), "robe2": Color("#211e2a"), "rag": Color("#4c4658"), "hollow": Color("#08060c"), "bone": Color("#c8c0b4"),
		"bone2": Color("#8a8278")})
	grimshaw.weapon_type = "claw"
	grimshaw.long_hair = false
	grimshaw.cape = false
	grimshaw.reach = 34.0
	grimshaw.skills = {"phase": 0, "wrath": 0, "hurrah": 0}
	grimshaw.def = 0
	grimshaw.eva = 10
	var eidolon := _make("EIDOLON", "FAR HANDS", 26, 15, 84, 10, x, fc, Color(0.85, 0.7, 1.0), {
		"hair": Color("#8a7ab0"), "skin": Color("#dcd4ee"), "tunic": Color("#8a7ab0"), "tunic2": Color("#64568c"), "coat": Color("#8a7ab0"),
		"pants": Color("#64568c"), "boots": Color("#64568c"), "belt": Color("#64568c"), "gold": Color("#dcd4ee"), "grip": Color("#64568c"),
		"blade": Color("#dcd4ee"), "blade_hi": Color("#ffffff"), "band": Color("#64568c"), "eye": Color("#ff8aff"), "glow": Color("#c89aff"),
		"mist": Color("#9a8ac4"), "mist2": Color("#6e6098"), "shade": Color("#a698c4"), "hollow": Color("#1c1230")})
	eidolon.weapon_type = "claw"
	eidolon.long_hair = false
	eidolon.cape = false
	eidolon.reach = 36.0
	eidolon.skills = {"phase": 0, "omen": 0, "dread": 0, "abscond": 6}
	eidolon.def = 0
	eidolon.eva = 18
	var hotaru := _make("HOTARU", "FERRY OAR", 27, 16, 86, 13, x, fc, Color(1.0, 0.7, 0.85), {
		"hair": Color("#8ac4ea"), "skin": Color("#f6ece8"), "tunic": Color("#d8688c"), "tunic2": Color("#a84868"), "coat": Color("#d8688c"),
		"pants": Color("#d8688c"), "boots": Color("#ffffff"), "belt": Color("#3a2a4e"), "gold": Color("#e8c860"), "grip": Color("#8a5c34"),
		"blade": Color("#b8844c"), "blade_hi": Color("#e8c890"), "band": Color("#d03a50"), "eye": Color("#8a2a6a"), "glow": Color("#ffb0d8"),
		"oar": Color("#b8844c"), "trim": Color("#fbf6f2")})
	hotaru.weapon_type = "staff"
	hotaru.long_hair = false
	hotaru.cape = false
	hotaru.reach = 38.0
	hotaru.skills = {"phase": 0, "silencer": 9, "karma": 15, "poise": 0}
	hotaru.def = 0
	hotaru.eva = 15
	var hakuren := _make("HAKUREN", "WHITE BLADE", 29, 14, 82, 12, x, fc, Color(0.7, 0.85, 1.0), {
		"hair": Color("#14141c"), "hair2": Color("#3a3c50"), "skin": Color("#fbfaf8"), "tunic": Color("#f4f6fa"), "tunic2": Color("#b8c4d8"),
		"coat": Color("#f4f6fa"), "arm": Color("#f4f6fa"), "arm2": Color("#ccd4e2"), "pants": Color("#eef1f7"), "boots": Color("#d8dce4"),
		"belt": Color("#3a6ac8"), "gold": Color("#a8b8d0"), "grip": Color("#3a6ac8"), "blade": Color("#d8e4f4"), "blade_hi": Color("#ffffff"),
		"band": Color("#3a6ac8"), "eye": Color("#86b0dc"), "saya": Color("#e4e8f0"), "mask": Color("#ffffff"), "glow": Color("#a0c8ff")})
	hakuren.weapon_type = "magic"
	hakuren.long_hair = false
	hakuren.cape = false
	hakuren.reach = 36.0
	hakuren.skills = {"phase": 0, "ward": 0, "seal": 30, "perfection": 0}
	hakuren.def = 1
	hakuren.eva = 10
	var harlan := _make("HARLAN", "FELLING AXE", 44, 17, 76, 8, x, fc, Color(1.0, 0.75, 0.4), {
		"hair": Color("#2e2620"), "skin": Color("#8fa58a"), "tunic": Color("#a89c80"), "tunic2": Color("#7e745c"), "coat": Color("#7a4a28"),
		"coat2": Color("#54301a"), "pants": Color("#3e4048"), "boots": Color("#2a221c"), "belt": Color("#2a221c"), "gold": Color("#b89448"),
		"grip": Color("#9a7648"), "blade": Color("#aab0b4"), "blade_hi": Color("#f0f4f6"), "band": Color("#54301a"), "eye": Color("#ffb83a"),
		"wound": Color("#5a2020"), "rust": Color("#8a4a24")})
	harlan.weapon_type = "axe"
	harlan.long_hair = false
	harlan.cape = false
	harlan.bulk = 0.6
	harlan.reach = 36.0
	harlan.skills = {"revive": 0, "leech": 0, "grudge": 20}
	harlan.def = 0
	harlan.eva = -3
	var morrow := _make("MORROW", "STRAIGHT RAZOR", 47, 16, 82, 12, x, fc, Color(0.7, 0.95, 1.0), {
		"hair": Color("#e4e8ec"), "skin": Color("#b4c8d4"), "tunic": Color("#2c2c36"), "tunic2": Color("#1c1c24"), "coat": Color("#34343f"),
		"pants": Color("#2c2c36"), "boots": Color("#1e1a1a"), "belt": Color("#1c1c24"), "gold": Color("#b89848"), "grip": Color("#e8dcc0"),
		"blade": Color("#d0d8e0"), "blade_hi": Color("#ffffff"), "band": Color("#8a2438"), "eye": Color("#b0ffff"), "hat": Color("#26262f"),
		"vest": Color("#6e2234"), "shirt": Color("#c8c4b4"), "patch": Color("#5a4a5e"), "bone": Color("#e8dcc0"), "steel": Color("#8a929c")})
	morrow.weapon_type = "dagger"
	morrow.long_hair = false
	morrow.cape = false
	morrow.reach = 32.0
	morrow.skills = {"leech": 0, "endure": 0, "sever": 20, "wrath": 0}
	morrow.def = 0
	morrow.eva = 4
	var gaunt := _make("SIR GAUNT", "OATHBLADE", 33, 16, 80, 8, x, fc, Color(0.55, 1.0, 0.8), {
		"hair": Color("#e6dcc0"), "skin": Color("#e6dcc0"), "bone": Color("#e6dcc0"), "bone2": Color("#b4a888"), "tunic": Color("#7a2430"),
		"tunic2": Color("#541822"), "coat": Color("#5a9a90"), "pants": Color("#e6dcc0"), "boots": Color("#5a6068"), "belt": Color("#3a2a1e"),
		"gold": Color("#8a7440"), "grip": Color("#3a2a1e"), "blade": Color("#b8bab8"), "blade_hi": Color("#eef0ec"), "band": Color("#7a2430"),
		"eye": Color("#70ffb0"), "glow": Color("#70ffc0"), "steel": Color("#8a929a"), "steel2": Color("#5e666e"), "steel_hi": Color("#c4ccd2"),
		"rust": Color("#8a4a24"), "helm": Color("#8a929a"), "shield": Color("#5a1e28"), "emblem": Color("#b8ac90"), "cape": Color("#5a1e28"),
		"plume": Color("#9a2a34"), "hollow": Color("#120e14"), "horse": Color("#9affe0"), "horse2": Color("#5ac8a8"), "mane": Color("#d8fff4"),
		"saddle": Color("#3a7a70"), "hoof": Color("#3a7a70")})
	gaunt.weapon_type = "sword"
	gaunt.long_hair = false
	gaunt.cape = false
	gaunt.armored = true
	gaunt.bulk = 0.2
	gaunt.skills = {"leech": 0, "parry": 20, "dread": 0}
	gaunt.def = 6
	gaunt.eva = 0
	# batch 23: magic and elementals
	var morwenna := _make("MORWENNA", "BLACK TOME", 27, 17, 82, 16, x, fc, Color(0.75, 0.4, 1.0), {
		"hair": Color("#dcd8ec"), "skin": Color("#ecd8d4"), "tunic": Color("#7a1c3c"), "tunic2": Color("#2a1a2e"), "coat": Color("#4a1028"), "trim": Color("#c8a0e0"), "shade": Color("#16081a"),
		"book": Color("#2a1c38"), "page": Color("#e4d8c4"), "glow": Color("#b45cff"), "lip": Color("#8a2040"), "pants": Color("#2a1a2e"), "boots": Color("#1e141e"), "belt": Color("#c8a0e0"),
		"gold": Color("#c8a0e0"), "grip": Color("#2a1c38"), "blade": Color("#e4d8c4"), "blade_hi": Color("#ffffff"), "band": Color("#b45cff"), "eye": Color("#dca0ff")})
	morwenna.weapon_type = "tome"
	morwenna.long_hair = false
	morwenna.cape = false
	morwenna.skills = {"sol": 18, "eclipse": 10, "nox": 14, "dull": 35}
	morwenna.def = 3
	morwenna.eva = 7
	var kazimir := _make("KAZIMIR", "FELFIRE", 31, 18, 78, 10, x, fc, Color(0.5, 1.0, 0.3), {
		"hair": Color("#1c181c"), "skin": Color("#b89c98"), "tunic": Color("#443850"), "tunic2": Color("#282230"), "coat": Color("#3c3444"), "cloth": Color("#4c7a2c"), "bone": Color("#d8ccac"),
		"horn": Color("#a8906c"), "chain": Color("#a0a0a8"), "paper": Color("#e8d8a8"), "seal": Color("#c02c20"), "flame": Color("#2a9a1c"), "flame2": Color("#78f038"), "flame3": Color("#f0ffb0"),
		"glow": Color("#78f038"), "pants": Color("#282230"), "boots": Color("#201a20"), "belt": Color("#6a4a2a"), "gold": Color("#a0a0a8"), "grip": Color("#282230"), "blade": Color("#e0d4b4"),
		"blade_hi": Color("#ffffff"), "band": Color("#78f038"), "eye": Color("#90ff40")})
	kazimir.weapon_type = "tome"
	kazimir.long_hair = false
	kazimir.cape = false
	kazimir.skills = {"grudge": 20, "blight": 0, "omen": 0, "sap": 35}
	kazimir.def = 3
	kazimir.eva = 0
	var caspian := _make("CASPIAN", "WILD MAGIC", 27, 17, 80, 17, x, fc, Color(0.5, 0.95, 1.0), {
		"hair": Color("#d83c9c"), "hair2": Color("#f87cc4"), "skin": Color("#d8a078"), "tunic": Color("#f0ece4"), "tunic2": Color("#c8c4d0"), "coat": Color("#f4f0e8"), "coat2": Color("#bcb8cc"),
		"pants": Color("#2c3468"), "boots": Color("#4a3040"), "belt": Color("#6a3a2a"), "gold": Color("#e8b83c"), "grip": Color("#6a3a2a"), "blade": Color("#80f0ff"), "blade_hi": Color("#ffffff"),
		"band": Color("#d83c9c"), "eye": Color("#80f0ff"), "glow": Color("#60e8ff")})
	caspian.weapon_type = "tome"
	caspian.long_hair = false
	caspian.cape = false
	caspian.skills = {"surge": 50, "chaos": 35, "meteor": 12, "nox": 12}
	caspian.def = 2
	caspian.eva = 8
	var eldred := _make("ELDRED", "GNARLED STAFF", 30, 16, 84, 8, x, fc, Color(0.85, 0.9, 1.0), {
		"hair": Color("#c8c8c4"), "hair2": Color("#eeeeea"), "skin": Color("#dcac88"), "tunic": Color("#7c7c84"), "tunic2": Color("#5c5c66"), "coat": Color("#5a5a50"), "hat": Color("#6a6a74"),
		"patch": Color("#8a6440"), "rope": Color("#c8a468"), "pants": Color("#5c5c66"), "boots": Color("#4a3626"), "belt": Color("#c8a468"), "gold": Color("#d8b048"), "grip": Color("#7a5632"),
		"blade": Color("#e0f0ff"), "blade_hi": Color("#ffffff"), "band": Color("#8a3c2c"), "eye": Color("#203050"), "glow": Color("#e8f4ff")})
	eldred.weapon_type = "tome"
	eldred.long_hair = false
	eldred.cape = false
	eldred.skills = {"triforce": 18, "focus": 30, "veteran": 0, "assay": 0}
	eldred.def = 3
	eldred.eva = 1
	var adaline := _make("ADA", "COMPASSES", 28, 17, 90, 10, x, fc, Color(1.0, 0.85, 0.4), {
		"hair": Color("#c0602c"), "skin": Color("#f0c8a4"), "tunic": Color("#246048"), "tunic2": Color("#184434"), "coat": Color("#246048"), "rule": Color("#5cac84"), "shirt": Color("#f4f0e4"),
		"cap": Color("#2a2636"), "lens": Color("#e4fcff"), "pencil": Color("#f0c040"), "chalk": Color("#ffffff"), "lip": Color("#b85048"), "pants": Color("#184434"), "boots": Color("#3a2820"),
		"belt": Color("#d8a83c"), "gold": Color("#e0ac3c"), "gold_hi": Color("#fff0a8"), "grip": Color("#d8a83c"), "blade": Color("#d8e0e8"), "blade_hi": Color("#ffffff"), "band": Color("#c03c3c"),
		"eye": Color("#203828"), "glow": Color("#ffe878")})
	adaline.weapon_type = "tome"
	adaline.long_hair = false
	adaline.cape = false
	adaline.skills = {"equality": 20, "pendulum": 0, "perfection": 0}
	adaline.def = 2
	adaline.eva = 4
	var zephyrine := _make("ZEPHYRINE", "WHIRLWIND", 23, 15, 86, 12, x, fc, Color(0.7, 1.0, 0.85), {
		"hair": Color("#78b4b4"), "hair2": Color("#c4e8e4"), "skin": Color("#f0ecd4"), "tunic": Color("#58b478"), "tunic2": Color("#ecfcf0"), "coat": Color("#7cc88c"), "arm": Color("#f0ecd4"),
		"arm2": Color("#c8c8ac"), "wing": Color("#c8f4f0"), "wingrim": Color("#4c9c9c"), "leaf": Color("#e8a03c"), "lip": Color("#4c9c7c"), "pants": Color("#7cc88c"), "boots": Color("#f0ecd4"),
		"belt": Color("#ecfcf0"), "gold": Color("#f0d060"), "grip": Color("#7cc88c"), "blade": Color("#dcf8ec"), "blade_hi": Color("#ffffff"), "band": Color("#ecfcf0"), "eye": Color("#185848"),
		"glow": Color("#98f8c8")})
	zephyrine.weapon_type = "tome"
	zephyrine.long_hair = false
	zephyrine.cape = false
	zephyrine.skills = {"grace": 0, "sidestep": 12, "again": 12}
	zephyrine.def = 0
	zephyrine.eva = 14
	var tindra := _make("TINDRA", "MATCHSTICK", 22, 14, 86, 12, x, fc, Color(1.0, 0.5, 0.2), {
		"hair": Color("#e83c1c"), "skin": Color("#ffd0a0"), "skin2": Color("#e8a070"), "arm": Color("#e8a070"), "arm2": Color("#e8a070"), "tunic": Color("#c82818"), "tunic2": Color("#981c14"),
		"coat": Color("#f06a1c"), "petal": Color("#ffc848"), "pants": Color("#c82818"), "boots": Color("#981c14"), "belt": Color("#ffd84c"), "leaf": Color("#c82818"), "leaf2": Color("#ff9440"),
		"glow": Color("#ff5424"), "wing": Color("#ffe8a0"), "bloom": Color("#ffd040"), "blush": Color("#ff6040"), "wood": Color("#e8c890"), "char": Color("#2a2020"), "flame": Color("#ff6a1a"),
		"flame2": Color("#ffc040"), "flame3": Color("#fff8c8"), "gold": Color("#ffd84c"), "grip": Color("#e8c890"), "blade": Color("#ffc040"), "blade_hi": Color("#ffffff"), "band": Color("#f06a1c"),
		"eye": Color("#5c140c")})
	tindra.weapon_type = "tome"
	tindra.long_hair = false
	tindra.cape = false
	tindra.fairy = true
	tindra.bulk = -0.5
	tindra.size = 0.7
	tindra.hover = 9.0
	tindra.skills = {"sidestep": 15, "spite": 30, "bravado": 0}
	tindra.def = 1
	tindra.eva = 20
	var mrflake := _make("MR. FLAKE", "SNOWBALLS", 35, 15, 78, 10, x, fc, Color(0.85, 0.94, 1.0), {
		"hair": Color("#f4f8ff"), "skin": Color("#f4f8ff"), "tunic": Color("#f4f8ff"), "tunic2": Color("#b4c8e8"), "coat": Color("#f4f8ff"), "snow": Color("#f6faff"), "snow2": Color("#b0c8ea"),
		"coal": Color("#1c1a24"), "carrot": Color("#f88424"), "hat": Color("#38323e"), "leaf": Color("#3ca048"), "berry": Color("#ff5040"), "wood": Color("#6e4a2e"), "pants": Color("#f4f8ff"),
		"boots": Color("#b4c8e8"), "belt": Color("#d83438"), "gold": Color("#d8b048"), "grip": Color("#6e4a2e"), "blade": Color("#d8ecff"), "blade_hi": Color("#ffffff"), "band": Color("#d83438"),
		"eye": Color("#1c1a24"), "glow": Color("#d0e8ff")})
	mrflake.weapon_type = "fist"
	mrflake.long_hair = false
	mrflake.cape = false
	mrflake.reach = 32.0
	mrflake.skills = {"freeze": 12, "regen": 10, "revive": 0}
	mrflake.def = 3
	mrflake.eva = -5
	var khione := _make("KHIONE", "ICE SPIRES", 28, 16, 84, 10, x, fc, Color(0.6, 0.85, 1.0), {
		"hair": Color("#e4f4ff"), "hair2": Color("#b0d4f0"), "skin": Color("#6c8ccc"), "tunic": Color("#64ace8"), "tunic2": Color("#3c78cc"), "coat": Color("#8cc8f0"), "ice": Color("#a8dcfc"),
		"ice2": Color("#64ace8"), "ice3": Color("#3c78cc"), "gem": Color("#3c50c0"), "frost": Color("#f0fcff"), "bite": Color("#38487c"), "lip": Color("#28305c"), "pants": Color("#5c9cd8"),
		"boots": Color("#5c9cd8"), "belt": Color("#3c50c0"), "gold": Color("#d0f0ff"), "grip": Color("#94cef4"), "blade": Color("#d0f0ff"), "blade_hi": Color("#ffffff"), "band": Color("#3c50c0"),
		"eye": Color("#f4ffff"), "glow": Color("#90d8ff")})
	khione.weapon_type = "tome"
	khione.long_hair = false
	khione.cape = false
	khione.skills = {"freeze": 15, "thorn": 0, "dread": 0}
	khione.def = 3
	khione.eva = 3
	var spiegel := _make("SPIEGEL", "MIRROR LIGHT", 29, 14, 80, 6, x, fc, Color(0.75, 0.95, 1.0), {
		"hair": Color("#c89030"), "skin": Color("#cfe8d8"), "tunic": Color("#d8a038"), "tunic2": Color("#9a6a1c"), "coat": Color("#26346c"), "pants": Color("#9a6a1c"), "boots": Color("#9a6a1c"), "belt": Color("#9a6a1c"),
		"gold": Color("#e0ac40"), "gold2": Color("#94621c"), "gold_hi": Color("#fff0a8"), "glass_hi": Color("#e4f6ff"), "smoke": Color("#5c8cc0"), "face": Color("#d4ecdc"),
		"face2": Color("#8cb8b0"), "void": Color("#0c0e24"), "glow": Color("#c0f0ff"), "grip": Color("#94621c"), "blade": Color("#e4f6ff"), "blade_hi": Color("#ffffff"), "band": Color("#d82848"), "eye": Color("#b8fff0")})
	spiegel.weapon_type = "tome"
	spiegel.long_hair = false
	spiegel.cape = false
	spiegel.skills = {"reflect": 12, "equality": 12, "emulate": 0, "mirror": 0}
	spiegel.def = 3
	spiegel.eva = -4
	var drych := _make("SIR DRYCH", "MIRROR AXE", 35, 16, 73, 7, x, fc, Color(0.75, 0.9, 1.0), {
		"hair": Color("#1a1c30"), "skin": Color("#8898b8"), "tunic": Color("#a8bcd8"), "tunic2": Color("#48547c"), "coat": Color("#34307c"), "pants": Color("#7c8cb0"), "boots": Color("#5c6c94"), "belt": Color("#2c3064"),
		"plate": Color("#dce8f8"), "plate2": Color("#5c7098"), "sky": Color("#88c4f0"), "rim": Color("#b8c8e0"), "glint": Color("#ffffff"), "gem": Color("#c078ff"),
		"blade": Color("#c4d8f0"), "blade_hi": Color("#ffffff"), "gold": Color("#b8c8e0"), "grip": Color("#2c2848"), "band": Color("#34307c"), "helm": Color("#7084ac"), "eye": Color("#d8c8ff"), "wisp": Color("#58d8ff")})
	drych.weapon_type = "axe"
	drych.armored = true
	drych.bulk = 1.5
	drych.reach = 38.0
	drych.front_pad = 3.0
	drych.long_hair = false
	drych.cape = false
	drych.skills = {"mirror": 0, "emulate": 0, "reflect": 8}
	drych.def = 7
	drych.eva = -7
	var glint := _make("GLINT", "CHROME BODY", 18, 13, 82, 9, x, fc, Color(0.85, 0.95, 1.0), {
		"hair": Color("#6c7c98"), "skin": Color("#d4e0f0"), "tunic": Color("#d4e0f0"), "tunic2": Color("#54648a"), "coat": Color("#9cc0e4"), "pants": Color("#6c7c98"), "boots": Color("#6c7c98"), "belt": Color("#6c7c98"),
		"blade": Color("#e8f2ff"), "blade_hi": Color("#ffffff"), "gold": Color("#e8f2ff"), "grip": Color("#6c7c98"), "band": Color("#d4e0f0"), "eye": Color("#141a2c"), "goo": Color("#dce8f6"),
		"ground": Color("#b4bcd0"), "bone": Color("#e8e0c8"), "mouth": Color("#141a2c"), "horse": Color("#d4e0f0"), "horse2": Color("#6c7c98"), "belly": Color("#e8f2ff"), "mane": Color("#6c7c98")})
	glint.weapon_type = "fang"
	glint.wolf = true
	glint.slime = true
	glint.size = 0.85
	glint.reach = 36.0
	glint.front_pad = 7.0
	glint.skills = {"mirror": 0, "absorb": 15, "regen": 12, "rally": 0}
	glint.def = 10
	glint.eva = 16
	var orsino := _make("ORSINO", "STAGE RAPIER", 31, 16, 85, 14, x, fc, Color(1.0, 0.8, 0.5), {
		"hair": Color("#6a3c1c"), "skin": Color("#ecc098"), "tunic": Color("#8c2c6c"), "tunic2": Color("#a83c80"), "coat": Color("#5c1c48"), "pants": Color("#d8ccb8"), "boots": Color("#3c2430"),
		"belt": Color("#3c2430"), "gold": Color("#f0c048"), "plume": Color("#f4f0e4"), "ruff": Color("#fcfaf0"), "ruff2": Color("#b8b4c0"), "gem": Color("#40c8b0"), "bone": Color("#ece4c8"),
		"grip": Color("#3c2430"), "blade": Color("#d8e0ec"), "blade_hi": Color("#ffffff"), "band": Color("#f0c048"), "eye": Color("#201018")})
	orsino.weapon_type = "rapier"
	orsino.reach = 40.0
	orsino.long_hair = false
	orsino.cape = false
	orsino.skills = {"emulate": 0, "poise": 0, "perfection": 0}
	orsino.def = 3
	orsino.eva = 7
	var cognito := _make("COGNITO", "SLEEVE DAGGER", 30, 14, 86, 13, x, fc, Color(0.6, 1.0, 0.85), {
		"hair": Color("#201814"), "skin": Color("#e4b48c"), "tunic": Color("#1c7474"), "tunic2": Color("#125050"), "coat": Color("#1c7474"), "lining": Color("#e4a838"), "pants": Color("#4c4458"), "boots": Color("#2c2430"),
		"belt": Color("#4c2c1c"), "shirt": Color("#f0ecdc"), "band": Color("#b83048"), "hat": Color("#d09c30"), "wig": Color("#e0682c"), "nose": Color("#f08c80"), "bone": Color("#f0ecdc"), "devil": Color("#d83838"),
		"gold": Color("#e4c060"), "grip": Color("#4c2c1c"), "blade": Color("#d4dce4"), "blade_hi": Color("#ffffff"), "eye": Color("#181018")})
	cognito.weapon_type = "dagger"
	cognito.reach = 30.0
	cognito.long_hair = false
	cognito.cape = false
	cognito.skills = {"mimic": 0, "emulate": 0, "assay": 0, "perfection": 0}
	cognito.def = 3
	cognito.eva = 10
	var r := {"livingmirror": spiegel, "mirrorknight": drych, "mirrorslime": glint, "thespian": orsino, "disguisemaster": cognito, "darkmage": morwenna, "warlock": kazimir, "sorcerer": caspian, "wizard": eldred, "mathemagician": adaline, "sylph": zephyrine, "sprite": tindra, "snowman": mrflake, "icelady": khione, "willowisp": ignatius, "wraith": grimshaw, "specter": eidolon, "shinigami": hotaru, "pureone": hakuren, "revenant": harlan, "wight": morrow, "skelknight": gaunt, "scissor": crescens, "chef": auguste, "seamstress": odile, "ronin": kyosuke, "pikeman": obadiah, "flagbearer": teresa, "sniper": taavi, "sidekick": kidvalor, "longbowman": ned, "delinquent": ryuji, "knight": cedric, "squire": toby, "spellsword": vesna, "runeknight": thorvald, "ranger": fenn, "hunter": bram, "trapper": corvin, "thief": kit, "imposter": mhulctl, "ankylosaur": boulder, "cactus": prickles, "mandrake": wailroot, "seaserpent": morgawr, "giantfrog": gulp, "chimera": lycia, "bugbear": grusk, "apparition": lenore, "barbarian": borak, "painter": colette, "warden": haskett, "saint": clara, "fisherman": gus, "gnoll": khekka, "stegosaur": thago, "serialkiller": carver, "enigma": someone, "giantboomerang": jarrah, "sludge": gunk, "chainsawelf": brix, "hylian": elwyn, "lindworm": ormr, "hellbound": kharos, "kasaobake": karakasa, "eldritch": ulngoth, "ghostmage": vesperus, "prophet": abiram, "standuser": renji, "fireworker": laohuo, "magitekknight": veric, "ikkoikki": jokan, "onnabugeisha": kaede, "terracotta": qinbing, "princess": rosalind, "stratioti": leka, "boogieman": gloam, "doppelganger": anyone, "slimeshifter": putty, "mushroom": morel, "kaiju": tekkaron, "tarrasque": tarasca, "sandworm": sarrakh, "dracolich": morthrax, "behemoth": gharzul, "fiend": malzrakh, "hekatonkheir": gyges, "asura": rahu, "wargod": agonos, "kyubi": tamaki, "tanuki": bunbuku, "nekomata": otama, "wildborn": velka, "pigman": snort, "moleman": digby, "saurian": trokk, "saurianf": bronta, "reptilian": kssith, "leprechaun": shamus, "gnomewitch": nettle, "giantrat": skritch, "shark": mako, "mammoth": yurak, "giantscorpion": skarr, "lion": mufaro, "killerrabbit": nibbles, "rhino": gromm, "hippo": nguvu, "boar": gruntle, "jellyfish": aurelia, "manticore": xerxa, "kangaroo": boomer, "cupid": amoretta, "harpyknight": halcyon, "garuda": suparna, "owly": bubo, "owlysamurai": fukumaru, "apis": melissa, "gargoyle": gorgol, "giantbat": noctule, "eagle": aquila, "phoenix": pyralis, "ghost": abel, "poltergeist": clatter, "genie": zafar, "ghoul": husk, "giantghoul": myriad, "ghoulpoderio": vorax, "ghoullorde": ashmane, "lich": ordrun, "scarecrow": jack, "philosopher": ariston, "strategist": wolong, "enlightened": bodhi, "saci": zezinho, "shaman": oyun, "orcshaman": zugra, "medium": zora, "ifrit": azar, "nereid": galene, "pyriad": cindra, "nymph": myrtle, "komuso": kogetsu, "maestro": vittorio, "conch": nereus, "harpyharpist": aello, "demonguitar": vexx, "bellydancer": samira, "illusionist": leandre, "dominatrix": noira, "gaucho": anselmo, "chukonu": lianhua, "cangaceiro": severino, "bandeirante": fernao, "hitman": vance, "mafiadon": salvo, "detective": hollis, "astronaut": vega, "alien": xeeb, "magidrone": unit7, "boomerang": rusty, "satyr": panos, "tigerrider": haeyeon, "elkrider": aislinn, "sledrider": tinsel, "lizdrake": szaak, "demonrider": malgrath, "tritonrider": glubb, "triton": murk, "fangtian": zhanhu, "tiefutu": dolgon, "slinghorse": tamir, "flailhorse": oswin, "chariot": arkas, "centaurknight": kaelan, "unicorn": elowen, "pegasusmage": celeste, "harrier": falka, "caveelfsentinel": slate, "lowelfthief": rhix, "darkelfrogue": ilzaree, "seaelfwitch": nerissa, "snowelf": eirlys, "snowelfknight": halvard, "fireelf": safira, "starelf": suula, "greenelf": jaci, "yukionna": fubuki, "gambler": faro, "goblinberserker": wugga, "akuso": kurobo, "halberdier": werner, "swissguard": reto, "templar": gerard, "secutor": astyanax, "retiarius": kalendio, "pharaonguard": hapuseneb, "demigod": alkeides, "amazonwarrior": penthea, "toysoldier": tobin, "kensei": tomoe, "hookswords": hujin, "nuxia": lianyu, "persianrogue": dariush, "kopesh": nakht, "gentleman": archibald, "keyblader": elio, "kyoshi": mizuki, "goblinrogue": tesh, "goblinduelist": grizzo, "sumo": raizan, "platokles": platokles, "jeetkunedo": jintao, "drunkenfist": tsai, "kungfu": xiaolan, "nunchaku": kenta, "monkeyking": sunhou, "boxer": sonny, "bodyguard": mrstone, "superhero": valor, "crab": scuttle, "triceratops": trigg, "cerberus": brimstone, "frosttroll": hrimm, "henshin": ryusei, "henshinpink": momoko, "mime": pierrot, "frankenstein": frank, "knuckleduster": alfie, "hussite": prokop, "cataphract": niketas, "inuit": siku, "lumberjack": jacques, "sheriff": amos, "zebrarider": zola, "fairyknight": rowan, "abomination": motley, "orcarcher": skarga, "wyrm": shenlong, "troll": dovre, "caveelf": shale, "holidayelf": holly, "fairylady": mariposa, "orc": urgash, "jiangshi": bai, "gnomemech": toggle, "fairy": lumi, "cyclops": brontes, "ogre": grumgut, "hobgoblin": varg, "woodelf": lothril, "seaelf": merilen, "lowelf": nix, "darkelf": malveth, "capoeirista": janaina, "scribe": ninsun, "varangian": eyvind, "tlingit": keet, "praetorian": quintus, "luchador": cometa, "sharktooth": manu, "falxman": diegis, "hwarang": haerang, "nihang": fateh, "agojie": adono, "shotelai": tekle, "chasqui": kusi, "maasai": lemayian, "taseti": amani, "opera": gudrun, "flower": venus, "paladin": rollo, "trooper": keppler, "spiderrider": nibgrub, "skelpirate": saltbones, "chirurgion": theodoric, "wuxia": yunfeng, "sphinx": neferis, "trex": chompsky, "diver": fathom, "katar": ishani, "draugr": glamr, "drider": xylith, "meteorhammer": shenyue, "nun": agnes, "plainsrider": swiftelk, "spider": silkmaw, "ox": hornsby, "gnomeng": fizzwick, "sasquatch": mossback, "xiaolin": weilong, "dryad": xyris, "cossack": bohdan, "magister": isariel, "elfmage": saelir, "yamabushi": jogen, "jaguar": yaotl, "dogsoldier": ironhawk, "mgolem": mk9, "khan": ulagai, "centurion": varro, "jitte": heisuke, "magitek": zelka, "outlaw": rennick, "spy": nashwick, "gobslinger": skab, "highlander": duncan, "berserker": grimkel, "vandal": gunderic, "telekinetic": ezra, "mimic": lockjaw, "slimey": pudlet, "snailknight": limax, "lizwitch": kooka, "lizbandit": skarz, "golem": korrum, "skeleton": calaver, "skelarcher": ossia, "skelrider": mortis, "matador": esteban, "poledancer": roxy, "prisoner": dutch, "blowdart": raoni, "mamluk": baybars, "muaythai": sombat, "rajput": vikram, "hashashin": hassan, "vamphunter": gideon, "lionman": khamar, "treant": oakheart, "hydra": hyrrax, "zombie": barnaby, "wyvern": vespix, "gobtower": gribgrot, "urumi": nila, "mummy": amenkhet, "onmyoji": haruaki, "koboldshaman": yipzik, "faceless": nobody, "abyssal": scylla, "kraken": krakaur, "maid": maisie, "archmage": meridius, "buccaneer": silas, "skald": einar, "minoknight": damarion, "horseknight": bayard, "demonlord": zorgrath, "saboteur": vesk, "maori": tamati, "miner": durgan, "fallen": noctiel, "eaglewarrior": cuauhtli, "vampire": lucien, "tengu": tarobo, "alchemist": thaddeus, "gravedigger": ebenezer, "hero": corin, "werewolf": fenrik, "reaper": morvain, "psychic": nyssa, "gladiator": cassian, "reindeer": tuva, "flail": baldric, "fishrider": marel, "ninja": hayate, "minotaur": astera, "jester": jinx, "harlequin": colombina, "pirate": brannock, "horsemage": liora, "dragoon": draven, "einherjar": hilde, "janissary": kasim, "musketeer": gaspard, "nightlady": selene, "lizard": sserra, "goblin": snik, "bearrider": bjorn, "crossbow": ulric, "martial": lin, "gunslinger": della, "birdrider": wren, "magigirl": mira, "dmagigirl": rin, "wolfrider": talla, "bard": orla, "inquisitor": severin, "artificer": brixa, "merchant": gilbert, "miko": sayo, "elder": tobias, "gnome": pip, "birdarcher": iona, "zulu": themba, "mistress": cordelia, "kunoichi": ayame, "sohei": genkai, "deepcaller": nhala, "plaguedoc": corvus, "witchhunter": mathilde, "ringmaster": augustus, "yeti": kangri, "occultist": malachai, "monk": anselm, "gazer": vorloth, "landsknecht": jorg, "cowboy": dusty, "adventurer": vera, "kobold": rik, "lord": alaric, "pharaoh": sethepra, "exorcist": ambrose, "horsesamurai": munetaka, "druid": caerwyn, "immortal": kaveh, "deathknight": valdrak, "blacksmith": brom, "farmer": hobb, "tiger": sunstripe, "wtiger": byakko, "judge": aldous, "slime": gloop, "demon": azrath, "imp": fitch, "succubus": velvette, "banshee": moira, "acrobat": anya, "clown": boffo, "slimegirl": gella, "harpy": kestra, "angel": auriel, "fury": nemessa, "valkyrie": brynja, "necromancer": mordecai, "merman": nerios, "lamia": zahira, "bayonet": holt, "camelsword": tariq, "dragon": vaernyx, "brigand": hakon, "corsair": sable, "viking": sigrun, "wolf": ashfang, "direwolf": ulfr, "elephant": kesh, "phantom": roux, "assassin": shae, "bear": ursok, "polarbear": nanuk, "armormage": isolde, "armoraxe": gorm, "armorbow": bastia, "armorsword": odran, "armorstaff": marek, "witch": hesper, "dancer": amara, "priest": osric, "sword": vorn, "axe": brakk, "axeman": rodoy, "spear": halde, "footman": hroar, "bow": wynn, "bowman": quinn, "staff": pell, "bostaff": yra,
		"mage": serin, "horse": brenn, "pegasus": skye, "horsesword": kael, "horseaxe": rusk, "horsebow": nessa, "horsestaff": tamsin, "camel": adeya, "drake": torvik, "gryphon": galen, "armor": thorne, "rogue": vex, "fencer": luce, "samurai": kaito, "balrog": skorgath, "centaur": thessor, "hussar": stanislaw, "hoplite": adamon, "executioner": voss, "slinger": isko, "amazon": kalliste, "centauress": ilyra, "caveman": thag, "oni": akagane, "dullahan": averil, "horseman": absalom, "kitsune": kohaku, "gorgon": euryale, "siren": ligeia, "mermaid": coralie, "basilisk": ophirax, "cockatrice": gallix}
	for k in r:
		r[k].class_title = CLASS_TITLES.get(k, k.to_upper())
		r[k].cls = k
		r[k].load_look()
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
