class_name Parcel
extends Node3D

const BOX_SCENE := preload("res://assets/models/kenney/factory/box-small.glb")
const BOX_SCALE := 1.3
const SIZE := Vector3(0.59, 0.55, 0.5) * BOX_SCALE

static var _hole_texture: Texture2D

var recipient := Post.CAT
var damaged := false
var express := false
var handled := false
var moving := true
var speed_mult := 1.0

var _model: Node3D
var _stamp_sprite: Sprite3D


func setup(p_recipient: int, p_damaged: bool, p_express: bool) -> void:
	recipient = p_recipient
	damaged = p_damaged
	express = p_express and not p_damaged
	speed_mult = 1.5 if express else 1.0


func _ready() -> void:
	_model = BOX_SCENE.instantiate()
	_model.scale = Vector3.ONE * BOX_SCALE
	add_child(_model)

	if express:
		_tint_box(Color(1.0, 0.82, 0.3))
		_add_express_tag()
	elif damaged:
		_tint_box(Color(0.72, 0.6, 0.5))
		_model.rotation_degrees = Vector3(0, randf_range(-14, 14), randf_range(-6, 6))
		_add_holes()
	_add_label()

	_stamp_sprite = Sprite3D.new()
	_stamp_sprite.pixel_size = 0.0016
	_stamp_sprite.modulate = Post.INK
	_stamp_sprite.position = Vector3(0, SIZE.y * 0.5, SIZE.z * 0.5 + 0.005)
	_stamp_sprite.visible = false
	add_child(_stamp_sprite)


func stamp(kind: int) -> void:
	_stamp_sprite.texture = Post.ICONS[kind]
	_stamp_sprite.rotation_degrees.z = randf_range(-18, 18)
	_stamp_sprite.visible = true
	_stamp_sprite.scale = Vector3.ONE * 1.6
	var t := create_tween()
	t.tween_property(_stamp_sprite, "scale", Vector3.ONE, 0.12)
	var s := create_tween()
	s.tween_property(_model, "scale", Vector3(1.12, 0.82, 1.12) * BOX_SCALE, 0.06)
	s.tween_property(_model, "scale", Vector3.ONE * BOX_SCALE, 0.18).set_trans(Tween.TRANS_BACK)


func drop_through(depth: float) -> void:
	moving = false
	var t := create_tween().set_parallel()
	t.tween_property(self, "position:y", position.y - depth, 0.45).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.tween_property(self, "rotation_degrees:z", randf_range(-35, 35), 0.45)
	t.chain().tween_callback(queue_free)


func flash_missed() -> void:
	var t := create_tween()
	for i in 3:
		t.tween_property(_model, "scale", Vector3.ONE * BOX_SCALE * 1.1, 0.07)
		t.tween_property(_model, "scale", Vector3.ONE * BOX_SCALE, 0.07)


func _add_label() -> void:
	var paper := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.38, 0.32)
	paper.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.97, 0.95, 0.9) if not damaged else Color(0.8, 0.76, 0.7)
	mat.roughness = 1.0
	paper.material_override = mat
	paper.rotation_degrees = Vector3(-90, randf_range(-6, 6), 0)
	paper.position = Vector3(0, SIZE.y + 0.004, 0.02)
	add_child(paper)
	if damaged:
		paper.rotation_degrees.y = randf_range(25, 40)
		paper.scale = Vector3(0.8, 0.6, 1)
		return
	var icon := Sprite3D.new()
	icon.texture = Post.ICONS[recipient]
	icon.modulate = Post.LABEL_INK
	icon.pixel_size = 0.00095
	icon.rotation_degrees = Vector3(-90, 0, 0)
	icon.position = Vector3(0, SIZE.y + 0.008, 0.02)
	add_child(icon)


func _add_express_tag() -> void:
	var tag := Label3D.new()
	tag.text = "EXPRESS"
	tag.font_size = 40
	tag.outline_size = 10
	tag.modulate = Color(0.85, 0.15, 0.1)
	tag.outline_modulate = Color(1, 0.95, 0.75)
	tag.pixel_size = 0.004
	tag.position = Vector3(0, SIZE.y * 0.22, SIZE.z * 0.5 + 0.006)
	add_child(tag)


func _add_holes() -> void:
	if _hole_texture == null:
		_hole_texture = _make_hole_texture()
	for i in 2:
		var hole := Sprite3D.new()
		hole.texture = _hole_texture
		hole.pixel_size = 0.0017 * randf_range(0.8, 1.2)
		hole.rotation_degrees.z = randf_range(0, 360)
		hole.position = Vector3(randf_range(-0.15, 0.15), randf_range(0.14, 0.38), 0.253 + i * 0.001)
		_model.add_child(hole)


func _tint_box(color: Color) -> void:
	for mi in _model.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := mi as MeshInstance3D
		for s in mesh_instance.mesh.get_surface_count():
			var mat := mesh_instance.mesh.surface_get_material(s).duplicate() as StandardMaterial3D
			mat.albedo_color = color
			mesh_instance.set_surface_override_material(s, mat)


static func _make_hole_texture() -> Texture2D:
	var size := 96
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var spikes := PackedFloat32Array()
	for i in 14:
		spikes.append(randf_range(0.55, 1.0))
	var c := size * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x - c, y - c)
			var ang := fposmod(d.angle(), TAU) / TAU * spikes.size()
			var i0 := int(ang) % spikes.size()
			var i1 := (i0 + 1) % spikes.size()
			var r := lerpf(spikes[i0], spikes[i1], ang - floorf(ang)) * c * 0.95
			var dist := d.length()
			if dist < r * 0.72:
				img.set_pixel(x, y, Color(0.16, 0.1, 0.06))
			elif dist < r:
				img.set_pixel(x, y, Color(0.93, 0.85, 0.7))
	return ImageTexture.create_from_image(img)
