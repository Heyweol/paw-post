class_name OrderBoard
extends Node3D

## Wall screen that lists which recipients are currently on the route.

@export var icon_y := 0.5
@export var icon_z := 0.12
@export var icon_spacing := 0.26

var _icons: Array[Sprite3D] = []


func _ready() -> void:
	var title := Label3D.new()
	title.text = "TODAY'S ROUTES"
	title.font_size = 48
	title.outline_size = 0
	title.pixel_size = 0.0022
	title.modulate = Color(0.7, 1.0, 0.8)
	title.position = Vector3(0, icon_y + 0.24, icon_z)
	add_child(title)
	for kind in 4:
		var s := Sprite3D.new()
		s.texture = Post.ICONS[kind]
		s.pixel_size = 0.00085
		s.position = Vector3((kind - 1.5) * icon_spacing, icon_y, icon_z)
		add_child(s)
		_icons.append(s)
	set_unlocked(2)


func set_unlocked(count: int) -> void:
	for kind in 4:
		var on := kind < count
		_icons[kind].modulate = Post.BUTTON_COLORS[kind].lightened(0.35) if on else Color(1, 1, 1, 0.12)
		if on and _icons[kind].get_meta("on", false) == false and is_inside_tree():
			var t := create_tween()
			t.tween_property(_icons[kind], "scale", Vector3.ONE * 1.6, 0.15)
			t.tween_property(_icons[kind], "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BOUNCE)
		_icons[kind].set_meta("on", on)
