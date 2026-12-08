class_name HeartBar
extends Control

@export var max_hearts := 3
@export var heart_size := 38.0
@export var gap := 10.0

var hearts := 3:
	set(v):
		hearts = v
		queue_redraw()

var _pulse := {}


func _ready() -> void:
	custom_minimum_size = Vector2(max_hearts * (heart_size + gap) - gap, heart_size)


func _process(delta: float) -> void:
	for k in _pulse.keys():
		_pulse[k] = maxf(_pulse[k] - delta * 2.5, 0.0)
	if not _pulse.is_empty():
		queue_redraw()


func lose_one() -> void:
	_pulse[hearts] = 1.0
	hearts -= 1


func _draw() -> void:
	for i in max_hearts:
		var full := i < hearts
		var s: float = heart_size * (1.0 + 0.4 * _pulse.get(i, 0.0))
		var center := Vector2(i * (heart_size + gap) + heart_size * 0.5, heart_size * 0.5)
		var color := Color(0.93, 0.22, 0.25) if full else Color(0.4, 0.38, 0.4, 0.8)
		draw_colored_polygon(_heart_points(center, s), color)


func _heart_points(center: Vector2, s: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 48:
		var t := TAU * i / 48.0
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t)
		pts.append(center + Vector2(x, -y - 2.0) * (s / 34.0))
	return pts
