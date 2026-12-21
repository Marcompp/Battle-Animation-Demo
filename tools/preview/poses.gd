extends SceneTree
## Draws characters in their main poses, zoomed, one row each. Arguments: out.png, ids (commas).

const POSES := ["idle", "ready", "run", "windup", "slash", "lowwind", "slash_up", "thrust", "crit_ready", "hurt", "fallen"]
## What casters and archers show in place of poses they never use.
const INSTEAD := {"tome": {"lowwind": "cast", "slash_up": "cast_up"}, "bow": {"thrust": "aim"}}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var ids := args[1].split(",")
	var ros = load("res://scripts/battle/roster.gd").new()
	var vp := SubViewport.new()
	vp.size = Vector2i(POSES.size() * 56, ids.size() * 64)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var bg := ColorRect.new()
	bg.color = Color(0.45, 0.55, 0.6)
	bg.size = Vector2(vp.size)
	vp.add_child(bg)
	var figs := []
	for j in POSES.size():
		var r: Dictionary = ros._roster(0.0, 1)
		for i in ids.size():
			var f = r[ids[i]]
			f.get_parent().remove_child(f)
			vp.add_child(f)
			f.position = Vector2(j * 56 + 26, i * 64 + 56)
			f.ground_y = f.position.y
			f.facing = 1
			f.visible = true
			figs.append([f, POSES[j]])
	# _ready() resets the pose, so set it after that has run
	await process_frame
	await process_frame
	for e in figs:
		e[0].set_pose(INSTEAD.get(e[0].weapon_type, {}).get(e[1], e[1]))
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.resize(img.get_width() * 3, img.get_height() * 3, Image.INTERPOLATE_NEAREST)
	DirAccess.make_dir_recursive_absolute(args[0].get_base_dir())
	img.save_png(args[0])
	print("DONE ", args[1])
	quit()
