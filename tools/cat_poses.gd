# Renders close-ups of the cat in each animation state.
# Run: godot --path . --script res://tools/cat_poses.gd -- <out_prefix>
extends SceneTree


func _init() -> void:
	var prefix := OS.get_cmdline_user_args()[0]
	root.size = Vector2i(640, 640)
	var game: Node3D = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.hud.hide_overlays()
	var cat: CatWorker = game.cat
	var cam: Camera3D = game.camera
	cam.fov = 30
	cam.look_at_from_position(cat.global_position + Vector3(-0.6, 2.2, 3.2), cat.global_position + Vector3(0.3, 0.7, 0.4))
	var states := {
		"idle": {},
		"press": {"raise": 1.0},
		"slam": {"reach": 1.0},
		"cheer": {"cheer": 1.0},
		"scare": {"startle": 1.0},
	}
	for kind in [Post.CAT, Post.DROP]:
		while game.desk.selected != kind:
			game.desk.move_selection(1)
		for state_name in states:
			cat.raise = 0.0
			cat.reach = 0.0
			cat.cheer = 0.0
			cat.startle = 0.0
			for prop in states[state_name]:
				cat.set(prop, states[state_name][prop])
			for i in 20:
				await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s_%s_%d.png" % [prefix, state_name, kind])
	quit()
