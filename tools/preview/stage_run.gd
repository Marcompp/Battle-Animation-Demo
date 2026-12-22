extends SceneTree
## Runs stage_bench.gd in a window of its own: contact sheets of stages, with no battle.
## See "Testing" in ADDING_CHARACTERS.md, or the top of stage_bench.gd, for the arguments.

func _initialize() -> void:
	var m = load("res://main.tscn").instantiate()
	m.set_script(load(get_script().resource_path.get_base_dir() + "/stage_bench.gd"))
	m.stage_choice = "plains"
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 224)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	vp.add_child(m)
