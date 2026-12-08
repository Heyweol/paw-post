# Plays the game automatically to check scoring, unlocks, speed-ups, misses and game over.
# Run: godot --path . --script res://tools/autoplay_test.gd -- [shot_prefix]
extends SceneTree

var game: Node
var frames := 0


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var prefix := args[0] if args.size() > 0 else ""
	root.size = Vector2i(1280, 720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	Engine.time_scale = 4.0
	game._start()

	var wrong_done := false
	var shot_taken := false
	var t := 0.0
	while t < 100.0:
		await process_frame
		t += 1.0 / 60.0 * Engine.time_scale
		var p: Parcel = game._parcel_in_zone()
		if p and absf(p.position.x) < 0.25:
			var kind := Post.DROP if p.damaged else p.recipient
			if not wrong_done and game.money >= 60 and not p.damaged:
				kind = (p.recipient + 1) % game.desk.unlocked
				wrong_done = true
				print("[test] deliberate wrong stamp, money before=", game.money)
			while game.desk.selected != kind:
				game.desk.move_selection(1)
			game._stamp()
			if prefix != "" and not shot_taken and game.money >= 100:
				shot_taken = true
				Engine.time_scale = 1.0
				for i in 4:
					await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(prefix + "_stamp.png")
				Engine.time_scale = 4.0
		if frames % 240 == 0:
			print("[test] t=%.0f money=%d combo=x%d hearts=%d speed=%.2f unlocked=%d" % [t, game.money, game.combo_multiplier(), game.hearts, game.belt_speed, game.desk.unlocked])
		frames += 1
	print("[test] after perfect play: money=%d hearts=%d unlocked=%d speed=%.2f" % [game.money, game.hearts, game.desk.unlocked, game.belt_speed])
	if game.hearts != game.MAX_HEARTS or game.desk.unlocked != 4:
		push_error("[test] FAILED: expected full hearts and 4 routes")

	while game.state == game.State.PLAYING:
		await process_frame
	print("[test] game over reached, hearts=%d best=%d" % [game.hearts, game.best])
	if prefix != "":
		Engine.time_scale = 1.0
		for i in 30:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(prefix + "_over.png")
	quit()
