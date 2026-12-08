class_name Hud
extends CanvasLayer

const LOGO := preload("res://assets/ui/paw_post_logo.png")

var _hearts: HeartBar
var _money: Label
var _combo: Label
var _toast: Label
var _title: Control
var _title_best: Label
var _over: Control
var _over_score: Label
var _over_best: Label
var _toast_tween: Tween


func _ready() -> void:
	var hearts_panel := _panel(Vector2(18, 18))
	_hearts = HeartBar.new()
	hearts_panel.add_child(_hearts)
	add_child(hearts_panel)

	var score_panel := _panel(Vector2.ZERO)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", -4)
	_money = _label("$0", 40, Color.WHITE)
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_combo = _label("Combo x1", 26, Color(1, 0.86, 0.25))
	_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vb.add_child(_money)
	vb.add_child(_combo)
	score_panel.add_child(vb)
	add_child(score_panel)
	score_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	score_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 18)

	var hint_panel := _panel(Vector2.ZERO)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	for item in [["A", ""], ["D", "Select"], ["Space", "Stamp"]]:
		hb.add_child(_key_cap(item[0]))
		if item[1] != "":
			var l := _label(item[1] + "   ", 22, Color.WHITE)
			hb.add_child(l)
	hint_panel.add_child(hb)
	add_child(hint_panel)
	hint_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	hint_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 18)

	_toast = _label("", 44, Color.WHITE)
	_toast.add_theme_constant_override("outline_size", 12)
	_toast.add_theme_color_override("font_outline_color", Color(0.15, 0.12, 0.1))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	add_child(_toast)
	_toast.anchor_left = 0.0
	_toast.anchor_right = 1.0
	_toast.offset_top = 100
	_toast.offset_bottom = 160

	_build_title()
	_build_over()


func set_hearts(n: int) -> void:
	_hearts.hearts = n


func lose_heart() -> void:
	_hearts.lose_one()


func set_money(value: int) -> void:
	_money.text = "$%d" % value
	var t := create_tween()
	_money.pivot_offset = _money.size * Vector2(1, 0.5)
	t.tween_property(_money, "scale", Vector2.ONE * 1.15, 0.05)
	t.tween_property(_money, "scale", Vector2.ONE, 0.12)


func set_combo(mult: int) -> void:
	_combo.text = "Combo x%d" % mult
	_combo.modulate = Color.WHITE if mult > 1 else Color(1, 1, 1, 0.5)


func toast(text: String, color: Color = Color.WHITE) -> void:
	_toast.text = text
	_toast.add_theme_color_override("font_color", color)
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast.pivot_offset = _toast.size * 0.5
	_toast.scale = Vector2.ONE * 1.3
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "scale", Vector2.ONE, 0.15)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4).set_delay(0.9)


func show_title(best: int) -> void:
	_title_best.text = "Best: $%d" % best
	_title.visible = true
	_over.visible = false


func show_game_over(score: int, best: int, new_best: bool) -> void:
	_over_score.text = "You earned $%d" % score
	_over_best.text = ("New best!" if new_best else "Best: $%d" % best)
	_over.visible = true
	_over.modulate.a = 0.0
	create_tween().tween_property(_over, "modulate:a", 1.0, 0.4)


func hide_overlays() -> void:
	_title.visible = false
	_over.visible = false


func _build_title() -> void:
	_title = _overlay()
	var vb := _overlay_box(_title)
	var logo := TextureRect.new()
	logo.texture = LOGO
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(460, 215)
	vb.add_child(logo)
	vb.add_child(_label("Jose's first shift at Paw Post", 34, Color(1, 0.9, 0.7)))
	vb.add_child(_label("Stamp every parcel with the right animal postmark", 24, Color.WHITE))
	vb.add_child(_spacer(12))
	for line in [
		"A / D  choose a stamp        Space  press the stamping machine",
		"Read the address label on top of each parcel.",
		"Broken parcels can't be shipped: send them down the DROP hatch.",
		"Wrong stamp costs money. A parcel that slips past costs a heart.",
	]:
		vb.add_child(_label(line, 21, Color(0.92, 0.9, 0.86)))
	vb.add_child(_spacer(18))
	var start := _label("Press Space to start your shift", 32, Color(1, 0.86, 0.25))
	vb.add_child(start)
	var blink := create_tween().set_loops()
	blink.tween_property(start, "modulate:a", 0.35, 0.6)
	blink.tween_property(start, "modulate:a", 1.0, 0.6)
	_title_best = _label("Best: $0", 24, Color.WHITE)
	vb.add_child(_title_best)
	vb.add_child(_spacer(12))
	vb.add_child(_label("Cat model: Meshy  |  Factory & furniture models: Kenney (CC0)  |  Music: \"Banana Track\" by skrjablin (CC0)", 16, Color(1, 1, 1, 0.6)))


func _build_over() -> void:
	_over = _overlay()
	var vb := _overlay_box(_over)
	vb.add_child(_label("Shift Over", 72, Color(1, 0.9, 0.7)))
	_over_score = _label("", 40, Color.WHITE)
	vb.add_child(_over_score)
	_over_best = _label("", 28, Color(1, 0.86, 0.25))
	vb.add_child(_over_best)
	vb.add_child(_spacer(16))
	vb.add_child(_label("Press Space to try again", 30, Color.WHITE))
	_over.visible = false


func _overlay() -> Control:
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.08, 0.07, 0.72)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	return bg


func _overlay_box(parent: Control) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	parent.add_child(center)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6)
	center.add_child(vb)
	return vb


func _panel(pos: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.13, 0.12, 0.12, 0.82)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	p.position = pos
	return p


func _label(text: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _key_cap(text: String) -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0)
	sb.border_color = Color.WHITE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	p.add_theme_stylebox_override("panel", sb)
	p.add_child(_label(text, 20, Color.WHITE))
	return p


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c
