class_name StampDesk
extends Node3D

signal selection_changed(kind: int)

const BUTTON_SCENE := preload("res://assets/models/kenney/factory/button-floor-round.glb")

@export var button_spacing := 0.3
@export var button_scale := 0.5
@export var top_height := 0.66
@export var row_offset := -0.22

var selected := Post.CAT
var unlocked := 2

var _buttons: Array[Node3D] = []
var _caps: Array[Node3D] = []
var _cap_materials: Array[StandardMaterial3D] = []
var _icons: Array[Sprite3D] = []
var _ring: MeshInstance3D


func _ready() -> void:
	for kind in 5:
		var b: Node3D = BUTTON_SCENE.instantiate()
		b.scale = Vector3.ONE * button_scale
		b.position = Vector3((kind - 2) * button_spacing, top_height, row_offset)
		add_child(b)
		var cap: MeshInstance3D = b.find_child("button", true, false)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Post.BUTTON_COLORS[kind]
		mat.roughness = 0.45
		cap.material_override = mat
		var icon := Sprite3D.new()
		icon.texture = Post.ICONS[kind]
		icon.pixel_size = 0.0014
		icon.rotation_degrees = Vector3(-90, 0, 0)
		icon.position = Vector3(0, 0.152, 0)
		cap.add_child(icon)
		_buttons.append(b)
		_caps.append(cap)
		_cap_materials.append(mat)
		_icons.append(icon)
	_build_ring()
	_refresh()


func _process(_delta: float) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.01)
	(_ring.material_override as StandardMaterial3D).emission_energy_multiplier = 1.0 + pulse
	_ring.position = _ring.position.lerp(_buttons[selected].position + Vector3(0, 0.005, 0), 0.35)


func is_available(kind: int) -> bool:
	return kind == Post.DROP or kind < unlocked


func move_selection(dir: int) -> void:
	var k := selected
	for i in 5:
		k = wrapi(k + dir, 0, 5)
		if is_available(k):
			break
	if k != selected:
		selected = k
		_refresh()
		selection_changed.emit(selected)


func set_unlocked(count: int) -> void:
	var was := unlocked
	unlocked = count
	if not is_available(selected):
		selected = Post.CAT
	_refresh()
	for kind in range(was, count):
		var t := create_tween()
		t.tween_property(_buttons[kind], "scale", Vector3.ONE * button_scale * 1.5, 0.15)
		t.tween_property(_buttons[kind], "scale", Vector3.ONE * button_scale, 0.3).set_trans(Tween.TRANS_BOUNCE)


func reset() -> void:
	unlocked = 2
	selected = Post.CAT
	_refresh()
	selection_changed.emit(selected)


func press_selected() -> void:
	var cap := _caps[selected]
	var t := create_tween()
	t.tween_property(cap, "position:y", -0.04, 0.05)
	t.tween_property(cap, "position:y", 0.0, 0.12)


func button_global_position(kind: int) -> Vector3:
	return _buttons[kind].global_position


func _refresh() -> void:
	for kind in 5:
		var on := is_available(kind)
		_cap_materials[kind].albedo_color = Post.BUTTON_COLORS[kind] if on else Color(0.55, 0.53, 0.5)
		_icons[kind].modulate = Color.WHITE if on else Color(1, 1, 1, 0.25)


func _build_ring() -> void:
	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.15
	torus.outer_radius = 0.18
	_ring.mesh = torus
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.88, 0.25)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.8, 0.2)
	_ring.material_override = mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.scale = Vector3(1, 0.4, 1)
	_ring.position = Vector3(0, top_height, row_offset)
	add_child(_ring)
