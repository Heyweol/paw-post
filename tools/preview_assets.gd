# Renders every model in a folder in a labelled grid.
# Run: godot --path . --script res://tools/preview_assets.gd -- <res://folder> <out.png> [scale]
extends SceneTree


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var dir := args[0]
	var out := args[1]
	var s := float(args[2]) if args.size() > 2 else 1.0
	root.size = Vector2i(1600, 1000)
	var world := Node3D.new()
	root.add_child(world)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.8, 0.8, 0.82)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color.WHITE
	env.environment.ambient_light_energy = 0.7
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	world.add_child(sun)
	var files := Array(DirAccess.get_files_at(dir)).filter(func(f): return f.ends_with(".glb"))
	var cols := 6
	for i in files.size():
		var m: Node3D = load(dir + "/" + files[i]).instantiate()
		m.scale = Vector3.ONE * s
		m.position = Vector3((i % cols) * 2.6, 0, (i / cols) * 2.6)
		world.add_child(m)
		var l := Label3D.new()
		l.text = files[i].get_basename()
		l.font_size = 48
		l.modulate = Color.BLACK
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.position = m.position + Vector3(0, -0.25, 0.9)
		world.add_child(l)
	var rows := ceili(files.size() / float(cols))
	var cam := Camera3D.new()
	world.add_child(cam)
	var center := Vector3((cols - 1) * 1.3, 0, (rows - 1) * 1.3)
	cam.look_at_from_position(center + Vector3(0, 9 + rows, 7 + rows), center)
	cam.current = true
	for i in 10:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out)
	quit()
