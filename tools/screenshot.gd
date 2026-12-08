# Renders a scene and saves a PNG.
# Run: godot --path . --script res://tools/screenshot.gd -- <scene.tscn> <out.png> [frames] [play]
# With "play", the game is started before capturing so parcels are on the belt.
extends SceneTree


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path := args[0] if args.size() > 0 else "res://scenes/main.tscn"
	var out := args[1] if args.size() > 1 else "/tmp/paw_shot.png"
	var frames := int(args[2]) if args.size() > 2 else 30
	var play := args.size() > 3 and args[3] == "play"
	root.size = Vector2i(1280, 720)
	var scene: Node = load(scene_path).instantiate()
	root.add_child(scene)
	await process_frame
	if play and scene.has_method("_start"):
		scene._start()
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out)
	quit()
