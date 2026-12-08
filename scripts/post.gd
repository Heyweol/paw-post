class_name Post
extends RefCounted

enum { CAT, DOG, RABBIT, BIRD, DROP }

const NAMES := ["Cat", "Dog", "Rabbit", "Bird", "Drop"]

const ICONS: Array[Texture2D] = [
	preload("res://assets/icons/cat.png"),
	preload("res://assets/icons/dog.png"),
	preload("res://assets/icons/rabbit.png"),
	preload("res://assets/icons/bird.png"),
	preload("res://assets/icons/drop.png"),
]

const BUTTON_COLORS := [
	Color(0.86, 0.25, 0.22),
	Color(0.2, 0.42, 0.86),
	Color(0.95, 0.6, 0.75),
	Color(0.3, 0.72, 0.42),
	Color(0.35, 0.35, 0.38),
]

const INK := Color(0.75, 0.12, 0.12)
const LABEL_INK := Color(0.12, 0.16, 0.27)
