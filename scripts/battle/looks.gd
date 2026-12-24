extends "res://scripts/battle/base.gd"
## Looks: the same stage at another time of day or in other weather.
##
## A look changes three things. _sky() swaps the stage's palette for the look's
## own, a shader on this node recolours everything else the painter draws (the
## fighters, effects and HUD are child nodes, so they keep their colours), and
## the weather falls on two layers, one behind the fighters and one in front.
##
## Anything that gives off light goes through _em(), which marks its colour so
## the shader leaves it alone; _window_pane(), _torch(), _lantern() and _fire()
## already do. Painters can also ask _fair(), _snowy() and `look` itself.
##
## To give a stage looks, list it in STAGE_LOOKS, wrap its painted sun in
## `if look == "day":` and check how each look comes out.

# what each stage can turn into, besides "day" (the stage as first painted);
# "moon" and "dusk" are where the moon and the setting sun stand. Rain splashes
# between the two heights in "wet" (104 to 168 if not given) and leaves puddles
# unless "puddles" is false.
const STAGE_LOOKS := {
	"skyscraper": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(196, 40)},
	"underisle": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(200, 56), "dusk": Vector2(128, 78), "wet": Vector2(104, 168), "puddles": false},
	"giantskeleton": {"looks": ["night", "fog"], "moon": Vector2(60, 50)},
	"plains": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(200, 36), "dusk": Vector2(178, 66)},
	"town": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(206, 36), "dusk": Vector2(100, 44)},
	"beach": {"looks": ["dusk", "night", "rain"], "moon": Vector2(96, 36), "dusk": Vector2(112, 66), "puddles": false},
	"desert": {"looks": ["dusk", "night"], "moon": Vector2(196, 36), "dusk": Vector2(196, 78)},
	"canalcity": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(130, 38), "dusk": Vector2(130, 62)},
	"greatwall": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(176, 32), "dusk": Vector2(58, 46)},
	"favela": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(136, 34), "dusk": Vector2(150, 70)},
	"sakura": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(168, 34), "dusk": Vector2(196, 78)},
	"farmtown": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(232, 36), "dusk": Vector2(62, 68)},
	"stonebridge": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(160, 34), "dusk": Vector2(140, 54)},
	"bullring": {"looks": ["dusk", "night", "rain"], "moon": Vector2(214, 24), "dusk": Vector2(214, 26)},
	"highlands": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(64, 30), "dusk": Vector2(22, 43)},
	"colosseum": {"looks": ["dusk", "night", "rain"], "moon": Vector2(196, 24), "dusk": Vector2(196, 25)},
	"bridge": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(176, 34), "dusk": Vector2(84, 74), "wet": Vector2(145, 152), "puddles": false},
	"ship": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(206, 34), "dusk": Vector2(206, 58)},
	"garden": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(200, 32), "dusk": Vector2(208, 46)},
	"ruins": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(172, 36), "dusk": Vector2(178, 60)},
	"autumn": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(104, 36), "dusk": Vector2(106, 64)},
	"wheat": {"looks": ["night", "rain", "fog"], "moon": Vector2(96, 36)},
	"pyramid": {"looks": ["dusk", "night"], "moon": Vector2(140, 34), "dusk": Vector2(36, 84)},
	"crossroads": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(150, 34), "dusk": Vector2(108, 78)},
	"western": {"looks": ["night", "rain"], "moon": Vector2(206, 34)},
	"ramparts": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(160, 34), "dusk": Vector2(120, 66)},
	"pineforest": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(196, 32), "dusk": Vector2(90, 62)},
	"canyon": {"looks": ["dusk", "night"], "moon": Vector2(150, 34), "dusk": Vector2(128, 54)},
	"shaolin": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(166, 30), "dusk": Vector2(162, 54)},
	"gnometown": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(120, 34), "dusk": Vector2(120, 66)},
	"stream": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(150, 32), "dusk": Vector2(110, 56), "wet": Vector2(130, 168)},
	"cathedralsquare": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(222, 36), "dusk": Vector2(30, 56)},
	"steppe": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(150, 32), "dusk": Vector2(150, 62)},
	"aztectemple": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(168, 30), "dusk": Vector2(172, 62)},
	"legioncamp": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(206, 36), "dusk": Vector2(220, 54)},
	"marae": {"looks": ["dusk", "night", "rain"], "moon": Vector2(132, 36), "dusk": Vector2(130, 66), "wet": Vector2(118, 168), "puddles": false},
	"courtgarden": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(152, 26), "dusk": Vector2(116, 44), "wet": Vector2(112, 168)},
	"clifftop": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(70, 36), "dusk": Vector2(152, 56)},
	"bazaar": {"looks": ["dusk", "night", "rain"], "moon": Vector2(164, 30), "dusk": Vector2(166, 44)},
	"forest": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(150, 42), "dusk": Vector2(106, 50)},
	"jungle": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(118, 32), "dusk": Vector2(118, 36)},
	"bamboo": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(128, 34), "dusk": Vector2(128, 58)},
	"oasis": {"looks": ["dusk", "night"], "moon": Vector2(122, 32), "dusk": Vector2(122, 58)},
	"onsen": {"looks": ["dusk", "night", "fog"], "moon": Vector2(162, 20), "dusk": Vector2(92, 52)},
	"cloister": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(96, 16), "dusk": Vector2(60, 34)},
	"caatinga": {"looks": ["dusk", "night"], "moon": Vector2(198, 30), "dusk": Vector2(198, 72)},
	"pampas": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(238, 24), "dusk": Vector2(72, 80)},
	"manorgarden": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(128, 12), "dusk": Vector2(252, 64)},
	"magicschool": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(40, 22), "dusk": Vector2(40, 60)},
	"worldtree": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(212, 56), "dusk": Vector2(40, 58)},
	"olympus": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(40, 40), "dusk": Vector2(230, 62)},
	"savannah": {"looks": ["night", "rain"], "moon": Vector2(150, 34)},
	"mountainpass": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(152, 24), "dusk": Vector2(152, 42)},
	"mamlukcitadel": {"looks": ["dusk", "night", "rain"], "moon": Vector2(206, 24), "dusk": Vector2(64, 40)},
	"chapelyard": {"looks": ["night", "rain", "snow"], "moon": Vector2(160, 32), "wet": Vector2(118, 168)},
	"piratecove": {"looks": ["night", "rain", "fog"], "moon": Vector2(100, 34), "wet": Vector2(107, 168), "puddles": false},
	"ropebridge": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(176, 28), "wet": Vector2(148, 153), "puddles": false},
	"snow": {"looks": ["dusk", "night", "fog"], "moon": Vector2(123, 28), "dusk": Vector2(124, 48)},
	"swamp": {"looks": ["night", "rain", "fog"], "moon": Vector2(120, 34), "puddles": false},
	"skyisle": {"looks": ["dusk", "night"], "moon": Vector2(112, 30), "dusk": Vector2(88, 62)},
	"airship": {"looks": ["dusk", "night"], "moon": Vector2(176, 56), "dusk": Vector2(72, 58)},
	"battlefield": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(150, 34), "puddles": false},
	"warzone": {"looks": ["night", "rain", "snow"], "moon": Vector2(100, 34)},
	"traintop": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(60, 30), "dusk": Vector2(100, 46), "wet": Vector2(143, 147), "puddles": false},
	"skytemple": {"looks": ["night"], "moon": Vector2(40, 38)},
	"glacier": {"looks": ["dusk", "night", "snow", "fog"], "moon": Vector2(128, 24), "dusk": Vector2(130, 36)},
	"volcanoisland": {"looks": ["dusk", "night", "rain"], "moon": Vector2(60, 30), "dusk": Vector2(62, 50), "wet": Vector2(108, 168), "puddles": false},
	"fairykingdom": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(50, 34), "dusk": Vector2(204, 48)},
	"skycastle": {"looks": ["dusk", "night"], "moon": Vector2(226, 34), "dusk": Vector2(28, 56)},
	"swamptemple": {"looks": ["night", "rain", "fog"], "moon": Vector2(190, 34), "puddles": false},
	"babel": {"looks": ["dusk", "night"], "moon": Vector2(212, 34), "dusk": Vector2(38, 58)},
	"elvencity": {"looks": ["night", "rain", "fog"], "moon": Vector2(150, 26)},
	"tundra": {"looks": ["dusk", "night", "fog"], "moon": Vector2(206, 34), "dusk": Vector2(112, 66)},
	"skyport": {"looks": ["night", "rain", "fog"], "moon": Vector2(30, 34)},
	"taiga": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(128, 34)},
	"candymountain": {"looks": ["dusk", "night", "snow"], "moon": Vector2(42, 32), "dusk": Vector2(206, 46)},
	"foggylake": {"looks": ["night", "rain", "snow"], "moon": Vector2(140, 32)},
	"islandturtle": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(128, 32), "dusk": Vector2(132, 52)},
	"alamut": {"looks": ["night", "snow"], "moon": Vector2(96, 30)},
	"kraal": {"looks": ["night", "rain"], "moon": Vector2(140, 36)},
	"tengupeak": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(120, 30)},
	"caldera": {"looks": ["dusk", "night", "rain"], "moon": Vector2(80, 28), "dusk": Vector2(84, 36), "puddles": false},
	"cloudsea": {"looks": ["night"], "moon": Vector2(72, 36)},
	"searock": {"looks": ["dusk", "night", "fog"], "moon": Vector2(104, 34), "dusk": Vector2(104, 58)},
	"mushroomforest": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(136, 32), "dusk": Vector2(136, 50)},
	"gorgongarden": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(178, 30), "dusk": Vector2(176, 50)},
	"prehistoric": {"looks": ["night", "rain", "fog"], "moon": Vector2(146, 30)},
	"angkor": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(178, 30), "dusk": Vector2(178, 50)},
	"riceterraces": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(172, 25), "dusk": Vector2(172, 34), "puddles": false},
	"saltflats": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(112, 32), "dusk": Vector2(112, 54), "wet": Vector2(122, 168)},
	"tulipfields": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(84, 31), "dusk": Vector2(84, 50), "wet": Vector2(128, 168)},
	"dragonvalley": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(84, 34), "dusk": Vector2(84, 48)},
	"lakepalace": {"looks": ["night", "rain", "fog"], "moon": Vector2(24, 34), "wet": Vector2(130, 168)},
	"hornocal": {"looks": ["dusk", "night", "rain", "snow"], "moon": Vector2(166, 25), "dusk": Vector2(166, 30)},
	"socotra": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(104, 32), "dusk": Vector2(108, 54)},
	"swamptown": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(152, 34), "dusk": Vector2(152, 54), "wet": Vector2(108, 168), "puddles": false},
	"magitekcity": {"looks": ["night", "rain", "snow"], "moon": Vector2(84, 34), "wet": Vector2(108, 168)},
	"skyline": {"looks": ["rain", "snow", "fog"], "wet": Vector2(112, 168)},
	"greenhouse": {"looks": ["dusk", "night"], "moon": Vector2(170, 26), "dusk": Vector2(90, 48)},
	"westtracks": {"looks": ["dusk", "night", "rain"], "moon": Vector2(146, 32), "dusk": Vector2(140, 74)},
	"ufocornfield": {"looks": ["dusk", "rain", "fog"], "moon": Vector2(36, 24), "dusk": Vector2(64, 60), "wet": Vector2(104, 168)},
	"stands": {"looks": ["dusk", "night", "rain", "snow"], "moon": Vector2(44, 2), "dusk": Vector2(200, 4), "wet": Vector2(108, 168)},
	"treehouse": {"looks": ["dusk", "night", "rain", "snow"], "moon": Vector2(110, 26), "dusk": Vector2(110, 62), "puddles": false},
	"playground": {"looks": ["dusk", "night", "rain", "snow"], "moon": Vector2(214, 22), "dusk": Vector2(170, 46)},
	"beachresort": {"looks": ["dusk", "night", "rain"], "moon": Vector2(100, 22), "dusk": Vector2(100, 56), "puddles": false},
	"iceberg": {"looks": ["dusk", "night", "snow", "fog"], "moon": Vector2(60, 30), "dusk": Vector2(128, 58), "puddles": false},
	"giantstatue": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(40, 26), "dusk": Vector2(212, 62)},
	"castlesiege": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(190, 30), "dusk": Vector2(190, 40)},
	"stonehenge": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(200, 24), "dusk": Vector2(128, 60)},
	"easterisland": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(200, 28), "dusk": Vector2(200, 54)},
	"dinolands": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(120, 22), "dusk": Vector2(120, 70), "puddles": false},
	"fishingdocks": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(70, 26), "dusk": Vector2(80, 56)},
	"bladefield": {"looks": ["night", "rain", "snow", "fog"], "moon": Vector2(60, 26)},
	"karstriver": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(196, 22), "dusk": Vector2(150, 62), "puddles": false},
	"lavender": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(60, 24), "dusk": Vector2(96, 70)},
	"fairychimneys": {"looks": ["night", "snow", "fog"], "moon": Vector2(204, 24)},
	"meteorcrater": {"looks": ["dusk", "night", "fog"], "moon": Vector2(210, 24), "dusk": Vector2(60, 50)},
	"junkyard": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(200, 24), "dusk": Vector2(44, 60)},
	"cloudterraces": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(60, 22), "dusk": Vector2(100, 56)},
	"hanggardens": {"looks": ["dusk", "night"], "moon": Vector2(214, 22), "dusk": Vector2(214, 62)},
	"rosefacade": {"looks": ["dusk", "night"], "moon": Vector2(128, 4), "dusk": Vector2(128, 4)},
	"witchhut": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(210, 24), "dusk": Vector2(60, 70)},
	"lilypond": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(200, 22), "dusk": Vector2(128, 56), "puddles": false},
	"geysers": {"looks": ["dusk", "night", "snow", "fog"], "moon": Vector2(200, 30), "dusk": Vector2(120, 58)},
	"waterfall": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(214, 18), "dusk": Vector2(214, 24), "wet": Vector2(106, 168)},
	"windmill": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(196, 26), "dusk": Vector2(180, 58)},
	"dam": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(128, 8), "dusk": Vector2(128, 12), "wet": Vector2(106, 168)},
	"kowloon": {"looks": ["dusk", "night", "rain"], "moon": Vector2(96, 6), "dusk": Vector2(140, 8), "wet": Vector2(106, 168)},
	"avalon": {"looks": ["dusk", "night", "rain", "fog"], "moon": Vector2(196, 30), "dusk": Vector2(196, 60), "wet": Vector2(104, 168)},
	"caravan": {"looks": ["dusk", "night"], "moon": Vector2(54, 22), "dusk": Vector2(54, 60)},
	"rookery": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(70, 26), "dusk": Vector2(120, 70)},
	"menagerie": {"looks": ["dusk", "night", "rain", "snow"], "moon": Vector2(214, 18), "dusk": Vector2(214, 30)},
	"gallows": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(60, 16), "dusk": Vector2(90, 40)},
	"burrows": {"looks": ["dusk", "night", "rain", "snow", "fog"], "moon": Vector2(46, 24), "dusk": Vector2(100, 52)},
}

# sky: eight 12px bands down to the horizon. tint, sat and lift recolour the
# scenery. cloud: lit and shaded side.
const LOOKS := {
	"dusk": {"sky": ["#3a2a62", "#573068", "#7a3a6a", "#a04a66", "#c4605c", "#e07e54", "#f0a05c", "#f8c070"],
		"tint": Vector3(0.86, 0.68, 0.66), "sat": 0.95, "lift": Vector3(0.05, 0.0, 0.05), "cloud": ["#f0a088", "#a85a72"]},
	"night": {"sky": ["#080a22", "#0c102c", "#101638", "#151d44", "#1b2550", "#222e5c", "#2b3868", "#354474"],
		"tint": Vector3(0.34, 0.42, 0.72), "sat": 0.6, "lift": Vector3(0.01, 0.015, 0.05), "cloud": ["#39466e", "#26305a"]},
	"rain": {"sky": ["#3c4654", "#454f5e", "#4e5968", "#586372", "#626d7b", "#6c7784", "#77828e", "#828d98"],
		"tint": Vector3(0.60, 0.66, 0.74), "sat": 0.6, "lift": Vector3(0.02, 0.03, 0.05), "cloud": ["#5a6470", "#39424f"]},
	"snow": {"sky": ["#78869c", "#8492a6", "#909eb0", "#9ca9ba", "#a8b4c3", "#b4bfcc", "#c0cad5", "#ccd4de"],
		"tint": Vector3(0.82, 0.87, 0.96), "sat": 0.65, "lift": Vector3(0.05, 0.06, 0.08), "cloud": ["#b9c4d2", "#98a5b7"]},
	"fog": {"sky": ["#98a4ac", "#a0abb2", "#a8b2b8", "#b0b9be", "#b8c0c4", "#c0c7ca", "#c6cdcf", "#ccd2d4"],
		"tint": Vector3(0.72, 0.76, 0.78), "sat": 0.55, "lift": Vector3(0.12, 0.14, 0.15), "cloud": ["#c2cacd", "#aeb8bd"]},
}

const DIM_COLOR := Color(0.02, 0.0, 0.08)  # what `dim` fades the backdrop toward
const EMIT := 2.0  # added to red by _em() to mark a colour as giving off light

const GRADE_SHADER := """shader_type canvas_item;
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform vec3 lift = vec3(0.0);
void fragment() {
	vec3 c = COLOR.rgb;
	if (c.r > 1.5) {
		c.r -= 2.0;
	} else {
		c = mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, sat) * tint + lift;
	}
	COLOR.rgb = c;
}"""

# Snow lying on whatever stands against the sky: a pixel gets it when the sky
# is just above, and there is solid scenery below (so not on clouds or birds).
# It reads the stage before `dim` darkens it (_dimmer is drawn after _caps), so
# the sky's colours match exactly however dark a critical makes the scene.
const SNOWCAP_SHADER := """shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec3 sky0; uniform vec3 sky1; uniform vec3 sky2; uniform vec3 sky3;
uniform vec3 sky4; uniform vec3 sky5; uniform vec3 sky6; uniform vec3 sky7;
uniform vec3 cloud0; uniform vec3 cloud1;
bool is_sky(vec3 c) {
	float d = min(min(distance(c, sky0), distance(c, sky1)), min(distance(c, sky2), distance(c, sky3)));
	d = min(d, min(min(distance(c, sky4), distance(c, sky5)), min(distance(c, sky6), distance(c, sky7))));
	return d < 0.012;
}
void fragment() {
	vec4 snow = vec4(0.0);
	vec2 px = vec2(0.0, SCREEN_PIXEL_SIZE.y);
	bool solid = true;
	for (int k = 0; k <= 16; k += 4) {
		vec3 c = textureLod(screen, SCREEN_UV + px * float(k), 0.0).rgb;
		if (is_sky(c)) { solid = false; }
		if (k == 0 && min(distance(c, cloud0), distance(c, cloud1)) < 0.012) { solid = false; }
	}
	if (solid) {
		for (int k = 3; k >= 1; k--) {
			vec3 c = textureLod(screen, SCREEN_UV - px * float(k), 0.0).rgb;
			if (is_sky(c)) { snow = vec4(k == 3 ? vec3(0.80, 0.86, 0.95) : vec3(0.95, 0.97, 1.0), 1.0); }
		}
	}
	COLOR = snow;
}"""

var look := "day"
var _pen: CanvasItem = self  # what the shared painters draw on: the stage, or the foreground layer (stages.gd)
var _look_mat: ShaderMaterial
var _cap_mat: ShaderMaterial
var _caps := Node2D.new()       # snow on the skyline
var _dimmer := Node2D.new()     # `dim` darkening the stage, over the snow caps
var _wx_back := Node2D.new()    # weather behind the fighters
var _wx_front := Node2D.new()   # and in front of them


## Called once the fighters and fx_layer are in the tree.
func _build_looks() -> void:
	var grade := Shader.new()
	grade.code = GRADE_SHADER
	_look_mat = ShaderMaterial.new()
	_look_mat.shader = grade
	var cap := Shader.new()
	cap.code = SNOWCAP_SHADER
	_cap_mat = ShaderMaterial.new()
	_cap_mat.shader = cap
	for i in 8:
		var c := Color(LOOKS["snow"]["sky"][i])
		_cap_mat.set_shader_parameter("sky%d" % i, Vector3(c.r, c.g, c.b))
	for i in 2:
		var c := Color(LOOKS["snow"]["cloud"][i])
		_cap_mat.set_shader_parameter("cloud%d" % i, Vector3(c.r, c.g, c.b))
	_caps.material = _cap_mat
	for n: Node2D in [_caps, _dimmer, _wx_back, _wx_front]:
		add_child(n)
	move_child(_caps, 0)
	move_child(_dimmer, 1)
	move_child(_wx_back, 2)
	move_child(_wx_front, fx_layer.get_index())
	_caps.draw.connect(func() -> void: _caps.draw_rect(Rect2(-8, -8, W + 16, 108), Color.WHITE))
	_dimmer.draw.connect(_draw_dim)
	_wx_back.draw.connect(_draw_weather.bind(_wx_back, false))
	_wx_front.draw.connect(_draw_weather.bind(_wx_front, true))
	_set_look("day")


## The looks a stage has, "day" first.
func _looks_of(st: String) -> Array:
	var all: Array = ["day"]
	if STAGE_LOOKS.has(st):
		all.append_array(STAGE_LOOKS[st]["looks"])
	return all


func _look_mode() -> String:
	return look_override if look_override != "" else look_choice


## The look for a newly picked stage. "auto" keeps a chosen stage as painted
## and, when the stage is random too, rolls a look: half the time "day".
## A look the stage does not have falls back to "day".
func _pick_look(random_stage: bool) -> void:
	var mode := _look_mode()
	var all := _looks_of(stage)
	if mode == "auto":
		mode = "day"
		if random_stage and all.size() > 1 and battle_rng.randf() < 0.5:
			mode = all[battle_rng.randi_range(1, all.size() - 1)]
	_set_look(mode if mode in all else "day")


func _set_look(l: String) -> void:
	look = l
	var on := look != "day"
	material = _look_mat if on else null
	if on:
		for k in ["tint", "sat", "lift"]:
			_look_mat.set_shader_parameter(k, LOOKS[look][k])
	_caps.visible = look == "snow"
	_wx_back.visible = look in ["rain", "snow", "fog"]
	_wx_front.visible = _wx_back.visible


## Per-frame work (from _process): the weather moves, and dims with the stage.
func _update_look() -> void:
	if _wx_back.visible:
		var m := Color.WHITE.lerp(DIM_COLOR, dim)
		_wx_back.modulate = m
		_wx_front.modulate = m
		_wx_back.queue_redraw()
		_wx_front.queue_redraw()
	_dimmer.queue_redraw()


## The stage darkening toward DIM_COLOR as `dim` rises (criticals and the like).
func _draw_dim() -> void:
	if dim > 0.0:
		_dimmer.draw_rect(Rect2(-8, -8, W + 16, H + 16), Color(DIM_COLOR, dim))


# ---- for the stage painters

## Mark a colour as giving off light: the look's recolouring skips it.
func _em(c: Color) -> Color:
	return c if look == "day" else Color(c.r + EMIT, c.g, c.b, c.a)


## True when birds, butterflies and the like are out.
func _fair() -> bool:
	return look == "day" or look == "dusk"


## The colour of open ground, whitened under snow.
func _snowy(c: Color, k: float = 0.8) -> Color:
	return c.lerp(Color("#eaf0fa"), k) if look == "snow" else c


## Lying snow over the floor from y down. Call it between painting the ground
## and the things standing on it.
func _snowfield(y: float = 100.0) -> void:
	if look != "snow":
		return
	var rows := 10
	for i in rows:
		var c := Color("#eef3fb").lerp(Color("#c3cfe4"), float(i) / (rows - 1))
		draw_rect(Rect2(-8, y + i * 8, W + 16, 8), _em(Color(c, 0.84)))
	for i in 26:
		var dx := roundf(fmod(i * 0.7549, 1.0) * W)
		var dy := y + 5.0 + roundf(fmod(i * 0.5698, 1.0) * 64.0)
		draw_rect(Rect2(dx, dy, 5 + i % 4, 1), _em(Color("#aebcd6")))
		draw_rect(Rect2(dx + 1, dy - 1, 3 + i % 4, 1), _em(Color.WHITE))


## A strip of snow along the top of a ledge, rail or roof.
func _ledge_snow(x: float, y: float, w: float) -> void:
	if look == "snow":
		draw_rect(Rect2(x, y - 1, w, 2), _em(Color("#f2f6fd")))
		draw_rect(Rect2(x, y + 1, w, 1), _em(Color("#ccd8ec")))


## Window glass. In poor light some windows are lit, at night most of them;
## `seed_` decides which.
func _window_pane(r: Rect2, glass: Color, seed_: int) -> void:
	var share: int = {"day": 0, "dusk": 4, "night": 7}.get(look, 3)
	if posmod(seed_ * 7 + 3, 10) >= share:
		draw_rect(r, glass)
		return
	draw_rect(r.grow(3), _em(Color(1, 0.7, 0.3, 0.07)))
	draw_rect(r.grow(1), _em(Color(1, 0.7, 0.3, 0.16)))
	draw_rect(r, _em(Color("#ffd070")))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 1)), _em(Color("#f0a850")))


## A halo of lamplight around p.
func _glow(p: Vector2, r: float, a: float = 0.16) -> void:
	_pen.draw_circle(p, r, _em(Color(1, 0.74, 0.36, a)))


## The colour of sky seen low down through an arch.
func _sky_hole(day: Color) -> Color:
	return day if look == "day" else _em(Color(LOOKS[look]["sky"][6]))


## The setting sun or the moon broken up on water: n ripples down from y.
func _light_path(y: float, n: int) -> void:
	if look != "dusk" and look != "night":
		return
	var at: Vector2 = STAGE_LOOKS[stage]["dusk" if look == "dusk" else "moon"]
	var gleam := Color("#ffc878") if look == "dusk" else Color("#c4d0ee")
	for i in n:
		var wid := 3.0 + float((i * 5) % 7) + i * 0.4
		var off := sin(t * 1.6 + i * 1.9) * (2.0 + i * 0.3)
		draw_rect(Rect2(roundf(at.x - wid * 0.5 + off), y + i * 1.5, roundf(wid), 1), _em(Color(gleam, 0.75 - i * 0.02)))


## Fireflies from y down, at night only.
func _fireflies(y: float = 92.0) -> void:
	if look != "night":
		return
	for i in 16:
		var glow := maxf(sin(t * (1.1 + (i % 4) * 0.3) + i * 2.1), 0.0)
		var p := Vector2(fmod(i * 47.0 + sin(t * 0.5 + i) * 9.0, float(W)), y + fmod(i * 29.0, 158.0 - y) + sin(t * 0.8 + i * 1.7) * 4.0).round()
		draw_rect(Rect2(p.x - 1, p.y - 1, 3, 3), _em(Color(0.8, 1.0, 0.4, 0.18 * glow)))
		draw_rect(Rect2(p.x, p.y, 1, 1), _em(Color(0.9, 1.0, 0.5, glow)))


## The sky of the current look, in place of the stage's own.
func _look_sky() -> void:
	var cols: Array = LOOKS[look]["sky"]
	for i in cols.size():
		# each band runs on down to the ground, so nothing shows under the last
		var y0 := -8.0 if i == 0 else i * 12.0
		draw_rect(Rect2(-8, y0, W + 16, 104.0 - y0), _em(Color(cols[i])))
		if i > 0:
			for x in range(-8, W + 8, 2):
				draw_rect(Rect2(x + (i % 2), i * 12, 1, 1), _em(Color(cols[i - 1])))
	var at: Dictionary = STAGE_LOOKS[stage]
	if look == "dusk":
		var p: Vector2 = at["dusk"]
		draw_circle(p, 24.0, _em(Color(1, 0.8, 0.5, 0.14)))
		draw_circle(p, 17.0, _em(Color(1, 0.82, 0.5, 0.24)))
		draw_circle(p, 11.0, _em(Color("#ffe6a4")))
	elif look == "night":
		for i in 60:
			var tw := 0.5 + 0.5 * sin(t * (1.5 + (i % 5) * 0.4) + i)
			draw_rect(Rect2((i * 73) % W, (i * 41) % 84, 1, 1), _em(Color(1, 1, 0.9, 0.25 + tw * 0.6)))
		var p: Vector2 = at["moon"]
		draw_circle(p, 18.0, _em(Color(0.8, 0.86, 1.0, 0.08)))
		draw_circle(p, 13.0, _em(Color(0.8, 0.86, 1.0, 0.10)))
		draw_circle(p, 9.0, _em(Color("#eef0e4")))
		draw_circle(p + Vector2(-3, 2), 2.0, _em(Color("#d2d6d0")))
		draw_circle(p + Vector2(3, -3), 1.5, _em(Color("#d2d6d0")))
		draw_circle(p + Vector2(3, 4), 1.0, _em(Color("#d2d6d0")))
	elif look == "rain":
		# a low deck of cloud sliding over
		for row in 2:
			var c := Color("#434d5b") if row == 0 else Color("#373f4c")
			draw_rect(Rect2(-8, -8, W + 16, 36 - row * 8), _em(c))
			for i in 20:
				var x := fmod(i * 17.0 + t * (5.0 - row * 2.0), W + 84.0) - 42.0
				draw_circle(Vector2(x, 27.0 - row * 8.0 + float((i * 5) % 4)), 9.0 + float((i * 7) % 5), _em(c))


# ---- weather

## Flat ellipse in whole-pixel rows (draw_* calls must go to the node drawing).
func _pool(n: Node2D, c: Vector2, rx: float, ry: int, col: Color) -> void:
	for j in range(-ry, ry + 1):
		var half := roundf(rx * sqrt(maxf(1.0 - pow(j / (ry + 0.5), 2.0), 0.0)))
		n.draw_rect(Rect2(c.x - half, c.y + j, half * 2.0, 1), col)


func _draw_weather(n: Node2D, front: bool) -> void:
	match look:
		"rain": _draw_rain(n, front)
		"snow": _draw_snowfall(n, front)
		"fog": _draw_fog(n, front)


func _draw_rain(n: Node2D, front: bool) -> void:
	var at: Dictionary = STAGE_LOOKS[stage]
	var wet: Vector2 = at.get("wet", Vector2(104, 168))
	if not front and at.get("puddles", true):
		# puddles, shivering under the drops
		for p in [[52.0, 161.0, 22.0, 2], [148.0, 113.0, 15.0, 1], [206.0, 139.0, 19.0, 2], [98.0, 129.0, 13.0, 1], [154.0, 163.0, 17.0, 2]]:
			var c := Vector2(p[0], p[1])
			if c.y < wet.x + 4.0:
				continue
			_pool(n, c, p[2], p[3], Color(0.60, 0.68, 0.77, 0.50))
			_pool(n, c + Vector2(2, 0), p[2] * 0.6, maxi(p[3] - 1, 0), Color(0.74, 0.81, 0.88, 0.45))
	if not front:
		for i in 34:
			var f := fmod(i * 0.5698 + t * 2.4, 1.0)
			var p := Vector2((i * 97) % W, 104 + (i * 37) % 64)
			if p.y < wet.x or p.y > wet.y:
				continue
			n.draw_rect(Rect2(roundf(p.x - f * 3.0), p.y, 2.0 + roundf(f * 6.0), 1), Color(0.85, 0.92, 1.0, 0.55 * (1.0 - f)))
			if f < 0.3:
				n.draw_rect(Rect2(p.x, p.y - 2, 1, 2), Color(0.85, 0.92, 1.0, 0.6))
	var count := 18 if front else 64
	var seg := 4 if front else 3
	for i in count:
		var f := fmod(i * 0.7549 + t * (2.1 + (i % 4) * 0.2 + (0.7 if front else 0.0)), 1.0)
		var x0 := float((i * 61 + (29 if front else 0)) % (W + 60))
		var p := Vector2(x0 - f * 46.0, f * 200.0 - 14.0).round()
		for k in 4:
			n.draw_rect(Rect2(p.x - k, p.y + k * seg, 1, seg), Color(0.80, 0.88, 1.0, 0.38))


func _draw_snowfall(n: Node2D, front: bool) -> void:
	for i in (16 if front else 84):
		var big := front or i % 4 == 0
		var fall := 12.0 + (i % 5) * 4.0 + (14.0 if front else 0.0)
		var x := fposmod(i * 61.0 - t * 7.0 + sin(t * 1.2 + i) * 5.0, W + 16.0) - 8.0
		var y := fmod(i * 37.0 + t * fall, 190.0) - 6.0
		n.draw_rect(Rect2(roundf(x), roundf(y), 2 if big else 1, 2 if big else 1), Color(1, 1, 1, 0.9))


func _draw_fog(n: Node2D, front: bool) -> void:
	if not front:
		# thickest at the horizon, thinning toward the viewer
		for y in range(36, 136, 2):
			n.draw_rect(Rect2(-8, y, W + 16, 2), Color(0.80, 0.84, 0.86, 0.60 * sin(PI * (y - 34) / 102.0)))
	for i in (3 if front else 5):
		var x := fmod(i * 97.0 + t * (9.0 if front else 5.0), W + 180.0) - 90.0
		var y := (134.0 + i * 13.0) if front else (94.0 + i * 13.0)
		for k in 3:
			_pool(n, Vector2(roundf(x) + k * 14.0, y + k), 62.0 - k * 15.0, 4 - k, Color(0.90, 0.93, 0.94, 0.08 if front else 0.14))
