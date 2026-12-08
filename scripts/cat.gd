class_name CatWorker
extends Node3D

## Rotations below are expressed in skeleton space: the cat faces +Z and its left side is +X.
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK

var look_target := Vector3.ZERO
var raise := 0.0
var reach := 0.0
var hop := 0.0
var shake := 0.0
var cheer := 0.0
var startle := 0.0

var _sk: Skeleton3D
var _bones := {}
var _rest_local := {}
var _rest_global := {}
var _base_y := 0.0
var _time := 0.0
var _yaw := 0.0


func _ready() -> void:
	_sk = find_children("*", "Skeleton3D", true, false)[0]
	_base_y = position.y
	for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftArm", "LeftForeArm", "RightArm", "RightForeArm"]:
		var b := _sk.find_bone("mixamorig_" + n)
		_bones[n] = b
		_rest_local[n] = _sk.get_bone_rest(b).basis.get_rotation_quaternion()
		_rest_global[n] = _sk.get_bone_global_rest(b).basis.get_rotation_quaternion()


func _process(delta: float) -> void:
	_time += delta
	var breathe := sin(_time * 2.4)

	var local_target := to_local(look_target)
	var target_yaw := clampf(rad_to_deg(atan2(local_target.x, local_target.z)), -55, 55)
	_yaw = lerpf(_yaw, target_yaw, minf(delta * 10.0, 1.0))

	var arm_down := lerpf(72.0, -40.0, maxf(cheer, startle))
	var press_angle := -40.0 - 75.0 * raise - 35.0 * reach
	var left_forward := -22.0 * (1.0 - cheer)

	_pose("Spine", [[Y, _yaw * 0.25], [X, 6.0 + 1.5 * breathe + 10.0 * reach]])
	_pose("Spine1", [[X, 1.0 * breathe]])
	_pose("Neck", [[Y, _yaw * 0.25]])
	_pose("Head", [[Y, _yaw * 0.5 + sin(_time * 32.0) * 18.0 * shake], [Z, sin(_time * 1.3) * 4.0], [X, 8.0 - 12.0 * startle]])
	_pose("LeftArm", [[Z, -arm_down], [X, left_forward + 3.0 * breathe]])
	_pose("LeftForeArm", [[Y, -20.0]])
	_pose("RightArm", [[Z, arm_down], [X, press_angle * (1.0 - maxf(cheer, startle))]])
	_pose("RightForeArm", [[Y, 25.0 + 35.0 * raise - 25.0 * reach]])

	position.y = _base_y + 0.16 * hop + 0.1 * startle


func press() -> void:
	var t := create_tween()
	t.tween_property(self, "raise", 1.0, 0.05)
	t.set_parallel()
	t.tween_property(self, "raise", 0.0, 0.06).set_delay(0.05)
	t.tween_property(self, "reach", 1.0, 0.06).set_delay(0.05).set_ease(Tween.EASE_IN)
	t.chain().tween_property(self, "reach", 0.0, 0.22).set_delay(0.04)


func celebrate() -> void:
	var t := create_tween().set_parallel()
	t.tween_property(self, "hop", 1.0, 0.12).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "cheer", 1.0, 0.12)
	t.chain().set_parallel()
	t.tween_property(self, "hop", 0.0, 0.18).set_ease(Tween.EASE_IN)
	t.tween_property(self, "cheer", 0.0, 0.3).set_delay(0.1)


func frown() -> void:
	var t := create_tween()
	t.tween_property(self, "shake", 1.0, 0.05)
	t.tween_property(self, "shake", 0.0, 0.45)


func scare() -> void:
	var t := create_tween()
	t.tween_property(self, "startle", 1.0, 0.08).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "startle", 0.0, 0.5).set_delay(0.15)


func _pose(bone_name: String, rotations: Array) -> void:
	var q := Quaternion.IDENTITY
	for r in rotations:
		q = Quaternion(r[0], deg_to_rad(r[1])) * q
	var g: Quaternion = _rest_global[bone_name]
	var delta_q := g.inverse() * q * g
	_sk.set_bone_pose_rotation(_bones[bone_name], _rest_local[bone_name] * delta_q)
