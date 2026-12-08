class_name StampMachine
extends Node3D

## Distance the stamp pad travels to reach the top of a parcel.
@export var press_depth := 0.32
@export var zone_size := Vector2(1.0, 1.15)

@onready var _piston: Node3D = $Piston
@onready var _flap_left: Node3D = $Trapdoor/FlapLeft
@onready var _flap_right: Node3D = $Trapdoor/FlapRight

var _arm: Node3D
var _top: Node3D
var _pad_material: StandardMaterial3D
var _pad_icon: Sprite3D
var _zone_material: StandardMaterial3D
var _zone_active := false
var _press_tween: Tween
var _door_tween: Tween


func _ready() -> void:
	_arm = _piston.find_child("arm", true, false)
	_top = _piston.find_child("top", true, false)
	_build_pad()
	_build_zone()


func _process(_delta: float) -> void:
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.008)
	_zone_material.albedo_color.a = (0.75 + 0.25 * pulse) if _zone_active else 0.3
	_zone_material.emission_energy_multiplier = (1.2 + pulse) if _zone_active else 0.2


## The piston hangs upside down, so +Y in its local space points at the belt.
func press(on_hit: Callable = Callable()) -> void:
	if _press_tween:
		_press_tween.kill()
	var depth := press_depth / _piston.scale.y
	_press_tween = create_tween()
	_press_tween.set_parallel()
	_press_tween.tween_property(_top, "position:y", depth, 0.07).set_ease(Tween.EASE_IN)
	_press_tween.tween_property(_arm, "position:y", depth * 0.6, 0.07).set_ease(Tween.EASE_IN)
	_press_tween.chain().tween_callback(func(): if on_hit.is_valid(): on_hit.call())
	_press_tween.chain().set_parallel()
	_press_tween.tween_property(_top, "position:y", 0.0, 0.18).set_delay(0.05).set_trans(Tween.TRANS_BACK)
	_press_tween.tween_property(_arm, "position:y", 0.0, 0.18).set_delay(0.05).set_trans(Tween.TRANS_BACK)


func open_trapdoor() -> void:
	if _door_tween:
		_door_tween.kill()
	_door_tween = create_tween().set_parallel()
	_door_tween.tween_property(_flap_left, "rotation_degrees:x", 85.0, 0.08)
	_door_tween.tween_property(_flap_right, "rotation_degrees:x", -85.0, 0.08)
	_door_tween.chain().set_parallel()
	_door_tween.tween_property(_flap_left, "rotation_degrees:x", 0.0, 0.25).set_delay(0.45)
	_door_tween.tween_property(_flap_right, "rotation_degrees:x", 0.0, 0.25).set_delay(0.45)


func set_selected(kind: int) -> void:
	_pad_icon.texture = Post.ICONS[kind]
	_pad_material.albedo_color = Post.BUTTON_COLORS[kind]


func set_zone_active(active: bool) -> void:
	_zone_active = active


func _build_pad() -> void:
	var pad := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.1, 0.7, 1.0)
	pad.mesh = box
	_pad_material = StandardMaterial3D.new()
	_pad_material.albedo_color = Post.BUTTON_COLORS[0]
	_pad_material.roughness = 0.6
	pad.material_override = _pad_material
	pad.position = Vector3(0, 1.35, 0)
	_top.add_child(pad)
	_pad_icon = Sprite3D.new()
	_pad_icon.texture = Post.ICONS[0]
	_pad_icon.pixel_size = 0.0022
	_pad_icon.rotation_degrees = Vector3(180, 0, 0)
	_pad_icon.position = Vector3(0, 0, -0.505)
	pad.add_child(_pad_icon)


func _build_zone() -> void:
	_zone_material = StandardMaterial3D.new()
	_zone_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_zone_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_zone_material.albedo_color = Color(1.0, 0.85, 0.2, 0.3)
	_zone_material.emission_enabled = true
	_zone_material.emission = Color(1.0, 0.8, 0.15)
	var t := 0.05
	var bars := [
		[Vector3(zone_size.x, 0.02, t), Vector3(0, 0, -zone_size.y * 0.5)],
		[Vector3(zone_size.x, 0.02, t), Vector3(0, 0, zone_size.y * 0.5)],
		[Vector3(t, 0.02, zone_size.y), Vector3(-zone_size.x * 0.5, 0, 0)],
		[Vector3(t, 0.02, zone_size.y), Vector3(zone_size.x * 0.5, 0, 0)],
	]
	var zone := $Zone as Node3D
	for b in bars:
		var bar := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = b[0]
		bar.mesh = mesh
		bar.material_override = _zone_material
		bar.position = b[1]
		bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		zone.add_child(bar)
