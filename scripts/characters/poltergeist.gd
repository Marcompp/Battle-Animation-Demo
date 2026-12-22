extends "res://scripts/characters/spirit.gd"
## A poltergeist: a small green spirit, all head and grin, with a flame of wild hair, glowing
## eyes and stubby arms. Round it float the things it has picked up: a plate, a book and a
## lit candlestick, which it throws (pose key "bare" puts them down).


func _init() -> void:
	super()
	arm_w = 1.8
	waist = 2.0
	chest = 2.4
	arm_len = 5.0
	arm2_rest = 140
	float_h = 7.0
	tail_len = 8.0


func poses() -> Dictionary:
	return {
		"idle": {"lean": 4, "crouch": 1, "stance": 3, "arm": 40, "sword": 0, "arm2": 140},
		"ready": {"lean": 10, "crouch": 2, "stance": 5, "arm": 10, "sword": 0, "arm2": 150},
		"cast": {"lean": -8, "crouch": 1, "stance": 5, "arm": -70, "sword": 0, "arm2": -110},
		"cast_up": {"lean": 16, "crouch": 2, "stance": 7, "arm": -6, "sword": 0, "arm2": 160, "ext": 1.0},
		"crit_ready": {"lean": -10, "crouch": 0, "stance": 4, "arm": -110, "sword": 0, "arm2": -70},
		"windup": {"lean": -12, "crouch": 1, "stance": 7, "arm": -140, "sword": 0, "arm2": 150},
		"slash": {"lean": 22, "crouch": 3, "stance": 9, "arm": 20, "sword": 0, "arm2": 160},
		"thrust": {"lean": 18, "crouch": 2, "stance": 10, "arm": 0, "sword": 0, "arm2": 160, "ext": 1.2},
		"run": {"lean": 24, "arm": 60, "sword": 0, "arm2": 150, "hair": 5},
		"run2": {"lean": 23, "arm": 64, "sword": 0, "arm2": 145, "hair": 6},
		"jump": {"arm": -60, "sword": 0, "arm2": -100},
		"dodge": {"lean": -22, "arm": 40, "sword": 0, "arm2": 150, "hair": 4},
		"hurt": {"lean": -18, "arm": 70, "sword": 0, "arm2": 150},
		"fallen": {"arm": 90, "sword": 0, "arm2": 160},
	}


func behind() -> void:
	# the wild hair, licking up and back like a flame
	var s := sin(f.t * 7.0) * 0.6
	poly([h(-3.6, 0.0), h(-4.4, -3.0), h(-6.8 - hf * 0.6, -5.6 + s), h(-3.2, -4.6), h(-2.8, -7.6 - s), h(-1.0, -5.0), h(0.6, -7.8 + s), h(1.6, -4.4), h(2.4, -3.0)], "hair")
	_things(true)


func torso() -> void:
	tail("wisp", waist + 0.3)
	poly([b(-chest, 7.0), b(-chest + 0.8, 8.4), b(chest - 0.8, 8.4), b(chest, 7.0), b(waist, 0.0), b(-waist, 0.0)], "tunic")
	dln(b(0.6, 5.4), b(2.0, 5.0), dk("tunic", 0.2), 0.5)


func skull() -> void:
	ln(b(0.2, 8.0), head, "skin", 2.0)
	dot(h(0, 0), 4.0, "skin")


func face() -> void:
	skull()
	# big glowing eyes and an ear-to-ear grin
	ddot(h(1.4, -0.8), 1.1, "glow")
	ddot(h(3.0, -0.9), 0.9, "glow")
	ddot(h(1.6, -0.8), 0.45, "eye")
	ddot(h(3.1, -0.9), 0.4, "eye")
	dpoly([h(-0.4, 1.2), h(3.8, 0.8), h(3.0, 2.6), h(1.2, 3.0)], "mouth")
	for i in 3:
		dln(h(0.4 + i * 1.1, 1.2 - i * 0.12), h(0.6 + i * 1.1, 1.8 - i * 0.12), Color(1, 1, 1), 0.5)
	# a pointed ear
	poly([h(-1.4, -1.4), h(-4.6, -2.8), h(-2.0, 0.6)], "skin")


func weapon() -> void:
	f._tip = f._tp(hand + Vector2.from_angle(deg_to_rad(float(p["arm"]))) * 1.4)
	ddot(hand, 1.4, Color(f.pal["glow"], 0.5 + sin(f.t * 8.0) * 0.2))


func front() -> void:
	_things(false)


## The three floating things, going round it; the far half of the circle is drawn behind
## it ("back"), the near half in front.
func _things(back: bool) -> void:
	if p.get("bare", false):
		return
	for i in 3:
		var ang: float = f.t * 1.6 + i * TAU / 3.0
		if (sin(ang) < 0.0) != back:
			continue
		var c := b(0.0, 6.0) + Vector2(cos(ang) * 9.0, sin(ang) * 2.4 - 1.0 + sin(f.t * 3.0 + i) * 0.6)
		var tilt: float = f.t * 2.0 + i
		match i:
			0:
				thing_plate(c, tilt)
			1:
				thing_book(c, tilt)
			_:
				thing_candle(c, tilt)


## A blue-rimmed dinner plate seen edge-on, at c.
func thing_plate(c: Vector2, tilt: float) -> void:
	var a := Vector2.from_angle(sin(tilt) * 0.5)
	var n := Vector2(-a.y, a.x)
	poly([c - a * 2.6, c - a * 1.8 + n * 1.1, c + a * 1.8 + n * 1.1, c + a * 2.6, c + a * 1.8 - n * 1.1, c - a * 1.8 - n * 1.1], "plate")
	dln(c - a * 2.2, c + a * 2.2, "plate2", 0.5)


## A red book, half open, flapping.
func thing_book(c: Vector2, tilt: float) -> void:
	var flap := sin(tilt * 3.0) * 0.8
	poly([c + Vector2(-2.2, -1.0 - flap), c + Vector2(0, 0), c + Vector2(2.2, -1.0 - flap), c + Vector2(2.2, 1.2 - flap), c + Vector2(0, 2.0), c + Vector2(-2.2, 1.2 - flap)], "book")
	dln(c + Vector2(-1.8, -0.4 - flap), c + Vector2(-0.2, 0.4), "plate", 0.5)
	dln(c + Vector2(1.8, -0.4 - flap), c + Vector2(0.2, 0.4), "plate", 0.5)


## A brass candlestick with a lit candle, tipping as it goes.
func thing_candle(c: Vector2, tilt: float) -> void:
	var u := Vector2(0, -1).rotated(sin(tilt) * 0.4)
	var n := Vector2(-u.y, u.x)
	poly([c - u * 2.0 - n * 1.4, c - u * 2.0 + n * 1.4, c - u * 1.4 + n * 0.4, c - u * 1.4 - n * 0.4], "gold")
	ln(c - u * 1.6, c + u * 0.4, "gold", 0.7)
	ln(c + u * 0.4, c + u * 2.6, "candle", 1.2)
	ddot(c + u * 3.4, 0.7, "flame")
	ddot(c + u * 3.2, 0.35, Color(1, 1, 0.9))
