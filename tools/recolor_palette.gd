# Shifts the purple/blue greys of the Kenney factory palette to warm greys.
# Run: godot --headless --script res://tools/recolor_palette.gd
extends SceneTree

const SRC := "reference/kenney_colormap_original.png"
const DST := "assets/models/kenney/factory/Textures/colormap.png"


func _init() -> void:
	var root := ProjectSettings.globalize_path("res://")
	var img := Image.load_from_file(root + SRC)
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			var hue := c.h * 360.0
			if hue > 200.0 and hue < 300.0 and c.s < 0.55:
				c = Color.from_hsv(30.0 / 360.0, c.s * 0.3, c.v * 0.82, c.a)
			img.set_pixel(x, y, c)
	img.save_png(root + DST)
	quit()
