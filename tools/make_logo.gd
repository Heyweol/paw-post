# Removes the black background from the logo JPG.
# Run: godot --headless --script res://tools/make_logo.gd
extends SceneTree


func _init() -> void:
	var root := ProjectSettings.globalize_path("res://")
	var img := Image.load_from_file(root + "reference/paw_post_logo.jpg")
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var m := maxf(c.r, maxf(c.g, c.b))
			c.a = clampf((m - 0.04) / 0.12, 0.0, 1.0)
			img.set_pixel(x, y, c)
	var used := img.get_used_rect()
	img = img.get_region(used)
	img.save_png(root + "assets/ui/paw_post_logo.png")
	quit()
