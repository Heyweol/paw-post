# Converts the white-background icon JPGs in reference/ into white-on-transparent PNGs.
# Run: godot --headless --script res://tools/make_icons.gd
extends SceneTree

const NAMES := ["cat", "dog", "rabbit", "bird", "drop"]
const SIZE := 256


func _init() -> void:
	var root := ProjectSettings.globalize_path("res://")
	for n in NAMES:
		var img := Image.load_from_file(root + "reference/icon_%s.jpg" % n)
		img.convert(Image.FORMAT_RGBA8)
		img.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
		for y in SIZE:
			for x in SIZE:
				var lum := img.get_pixel(x, y).get_luminance()
				var a := clampf((0.92 - lum) / 0.7, 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a))
		img.save_png(root + "assets/icons/%s.png" % n)
	quit()
