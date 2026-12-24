extends "res://scripts/characters/character.gd"
## Not a character: the shared parts of the batch 7 shooters (no class is called "gunner",
## so nobody is drawn by this file itself). Long guns, pistols and hats, and the poses of
## someone who fights with a gun: "kick" of the recoil is pose key "recoil" (0 to 1).


## The poses of a gunner. A long gun rests on the shoulder and comes level to fire.
func gun_poses(two_handed: bool) -> Dictionary:
	var q := {
		"idle": {"lean": 3, "crouch": 1, "stance": 5, "arm": 62, "sword": -64},
		"ready": {"lean": 6, "crouch": 2, "stance": 7, "arm": 30, "sword": -8},
		"aim": {"lean": -2, "crouch": 2, "stance": 8, "arm": 2, "sword": 0, "ext": 1.0},
		"crit_ready": {"lean": 0, "crouch": 1, "stance": 5, "arm": -42, "sword": -84},
		"jump": {"arm": 10, "sword": 0},
		"run": {"lean": 30, "crouch": 3, "arm": 70, "sword": -40, "hair": 4},
		"run2": {"lean": 28, "crouch": 1, "arm": 66, "sword": -36, "hair": 5},
		"hurt": {"arm": 80, "sword": 110},
		"fallen": {"arm": 96, "sword": 160},
		"dodge": {"arm": 50, "sword": -40},
	}
	if not two_handed:
		q["idle"] = {"lean": 3, "crouch": 1, "stance": 5, "arm": 78, "sword": 30}
		q["ready"] = {"lean": 4, "crouch": 2, "stance": 7, "arm": 40, "sword": -10}
		q["crit_ready"] = {"lean": 0, "crouch": 1, "stance": 5, "arm": -60, "sword": -90}
		q["run"] = {"lean": 30, "crouch": 3, "arm": 80, "sword": 20, "hair": 4}
		q["run2"] = {"lean": 28, "crouch": 1, "arm": 70, "sword": 10, "hair": 5}
	return q


## A long gun in the front hand, the rear hand on the fore-end: "length" from the hand to
## the muzzle. Keys: the stock, the barrel, and an optional third for the furniture. Sets
## the tip at the muzzle and returns it.
func long_gun(length: float, stock: String, barrel: String, w := 1.4) -> Vector2:
	var n := Vector2(sw.y, -sw.x)  # up, when the gun is level
	var kick := float(p.get("recoil", 0.0))
	var at := hand - sw * kick * 1.2
	var mz := at + sw * length
	# the stock, down behind the hand to the shoulder
	poly([at + n * 0.7, at - sw * 5.0 + n * 0.2, at - sw * 5.6 - n * 2.0, at - sw * 1.6 - n * 1.0, at + sw * 1.0 - n * 0.8], stock)
	# the fore-end, and the barrel over it
	ln(at + sw * 0.6, at + sw * length * 0.66, stock, w + 0.4)
	ln(at + sw * 0.8 + n * 0.7, mz + n * 0.5, barrel, w * 0.7)
	dln(at + sw * 2.0 + n * 0.9, mz + n * 0.7, dk(barrel, -0.35), 0.4)
	f._tip = f._tp(mz + n * 0.5)
	return mz + n * 0.5


## A pistol in the front hand, "length" long. Sets the tip at the muzzle and returns it.
func pistol(length: float, key: String, grip_key: String) -> Vector2:
	var n := Vector2(sw.y, -sw.x)
	var kick := float(p.get("recoil", 0.0))
	var r := sw.rotated(-kick * 0.5)
	var rn := Vector2(r.y, -r.x)
	var mz := hand + r * length + rn * 1.1
	ln(hand + rn * 1.1 - r * 0.8, mz, key, 1.5)
	poly([hand + rn * 0.4 - r * 0.6, hand + rn * 0.4 + r * 1.2, hand - rn * 2.2 + r * 0.4, hand - rn * 2.2 - r * 1.2], grip_key)
	dln(hand + rn * 1.5, mz + rn * 0.3, dk(key, -0.4), 0.4)
	f._tip = f._tp(mz)
	return mz


## A flat brimmed hat: crown "tall" high, brim "wide" each way, "dent" pinching the top in.
func brim_hat(k: String, band: String, wide := 4.6, tall := 2.6, dent := 0.6) -> void:
	poly([h(-wide, -2.0), h(wide + 0.6, -2.2), h(wide + 0.2, -1.4), h(-wide - 0.2, -1.2)], k)
	poly([h(-2.6, -1.8), h(2.8, -1.9), h(2.4, -2.0 - tall), h(0.2, -1.6 - tall + dent), h(-2.4, -2.0 - tall)], k)
	dln(h(-2.6, -2.4), h(2.8, -2.5), band, 0.9)


## A muzzle flash at the tip, for poses that are firing (key "flash").
func flash_at(mz: Vector2) -> void:
	if float(p.get("flash", 0.0)) <= 0.0 or mono:
		return
	var d := sw
	poly([mz + Vector2(d.y, -d.x) * 1.6, mz + d * 4.6, mz - Vector2(d.y, -d.x) * 1.6], Color(1.0, 0.85, 0.35))
	dot(mz + d * 1.2, 1.1, Color(1.0, 1.0, 0.8))
