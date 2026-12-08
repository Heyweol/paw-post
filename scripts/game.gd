extends Node3D

const SAVE_PATH := "user://paw_post.cfg"
const BELT_START := -5.3
const BELT_END := 6.3
const ZONE_HALF := 0.55
const PARCEL_Y := 0.56
const BASE_REWARD := 10
const PENALTY := 15
## Money needed to open the rabbit and bird routes.
const UNLOCK_AT := {2: 80, 3: 220}
const MAX_HEARTS := 5
const START_SPEED := 1.4
const MAX_SPEED := 3.6
const START_SPACING := 2.7
const MIN_SPACING := 1.6

enum State { TITLE, PLAYING, OVER }

@onready var parcels: Node3D = $Parcels
@onready var machine: StampMachine = $StampMachine
@onready var belt_material: ShaderMaterial = ($Belt/SurfaceLeft as MeshInstance3D).material_override
@onready var desk: StampDesk = $Desk
@onready var cat: CatWorker = $Cat
@onready var board: OrderBoard = $OrderBoard
@onready var hud: Hud = $HUD
@onready var camera: Camera3D = $Camera3D

var state := State.TITLE
var money := 0
var streak := 0
var hearts := MAX_HEARTS
var belt_speed := START_SPEED
var spacing := START_SPACING
var correct_count := 0
var spawned := 0
var best := 0

var _spawn_timer := 0.0
var _belt_offset := 0.0
var _last_parcel: Parcel
var _shake := 0.0
var _over_time := 0.0


func _ready() -> void:
	randomize()
	best = _load_best()
	desk.selection_changed.connect(_on_selection_changed)
	_on_selection_changed(desk.selected)
	hud.show_title(best)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_echo():
		return
	if state != State.PLAYING:
		if event.is_action_pressed("stamp") and (state == State.TITLE or _over_time > 0.8):
			_start()
		return
	if event.is_action_pressed("select_left"):
		desk.move_selection(-1)
	elif event.is_action_pressed("select_right"):
		desk.move_selection(1)
	elif event.is_action_pressed("stamp"):
		_stamp()


func _process(delta: float) -> void:
	var belt_rate := 1.0 if state == State.PLAYING else 0.3
	_belt_offset += belt_speed * belt_rate * delta
	belt_material.set_shader_parameter("offset", _belt_offset)
	_update_shake(delta)

	if state == State.OVER:
		_over_time += delta
	if state != State.PLAYING:
		machine.set_zone_active(false)
		return

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn()
		_spawn_timer = spacing / belt_speed

	var in_zone := false
	for p: Parcel in parcels.get_children():
		if not p.moving:
			continue
		p.position.x += belt_speed * p.speed_mult * delta
		if not p.handled:
			if absf(p.position.x) <= ZONE_HALF:
				in_zone = true
			elif p.position.x > ZONE_HALF:
				p.handled = true
				_miss(p)
		if p.position.x > ZONE_HALF:
			p.speed_mult = 1.0
		if p.position.x > BELT_END + 0.6:
			p.queue_free()
	machine.set_zone_active(in_zone)


func _start() -> void:
	for p in parcels.get_children():
		p.queue_free()
	money = 0
	streak = 0
	hearts = MAX_HEARTS
	belt_speed = START_SPEED
	spacing = START_SPACING
	correct_count = 0
	spawned = 0
	_last_parcel = null
	_spawn_timer = 0.4
	desk.reset()
	board.set_unlocked(desk.unlocked)
	hud.hide_overlays()
	hud.set_hearts(hearts)
	hud.set_money(money)
	hud.set_combo(1)
	state = State.PLAYING


func _spawn() -> void:
	var p := Parcel.new()
	var damaged := spawned >= 3 and randf() < 0.16
	var express := not damaged and money >= 120 and randf() < 0.15 and _express_fits()
	p.setup(randi() % desk.unlocked, damaged, express)
	p.position = Vector3(BELT_START, PARCEL_Y, 0)
	parcels.add_child(p)
	_last_parcel = p
	spawned += 1


## An express parcel moves faster, so it must not catch the previous parcel before that one clears the zone.
func _express_fits() -> bool:
	if _last_parcel == null or not is_instance_valid(_last_parcel) or not _last_parcel.moving:
		return true
	var gap := _last_parcel.position.x - BELT_START
	var clear_distance := ZONE_HALF + 0.8 - _last_parcel.position.x
	return gap * 2.0 > clear_distance


func _parcel_in_zone() -> Parcel:
	var best_parcel: Parcel = null
	for p: Parcel in parcels.get_children():
		if p.handled or not p.moving:
			continue
		if absf(p.position.x) <= ZONE_HALF and (best_parcel == null or absf(p.position.x) < absf(best_parcel.position.x)):
			best_parcel = p
	return best_parcel


func _stamp() -> void:
	var kind := desk.selected
	desk.press_selected()
	cat.press()
	var target := _parcel_in_zone()
	if kind == Post.DROP:
		machine.open_trapdoor()
		if target:
			target.handled = true
			target.drop_through(1.0)
			_judge(target, target.damaged, "That parcel was fine!")
		return
	if target == null:
		machine.press()
		return
	target.handled = true
	machine.press(target.stamp.bind(kind))
	if target.damaged:
		_judge(target, false, "It's broken! Use DROP")
	else:
		_judge(target, target.recipient == kind, "Wrong address!")


func _judge(p: Parcel, ok: bool, fail_text: String) -> void:
	if ok:
		streak += 1
		var gain := BASE_REWARD * combo_multiplier() * (2 if p.express else 1)
		money += gain
		correct_count += 1
		_float_text(p.global_position, "+$%d" % gain, Color(0.45, 1.0, 0.5))
		cat.celebrate()
		_on_correct()
	else:
		streak = 0
		money = maxi(money - PENALTY, 0)
		_float_text(p.global_position, "-$%d" % PENALTY, Color(1.0, 0.4, 0.35))
		hud.toast(fail_text, Color(1.0, 0.55, 0.45))
		cat.frown()
		_shake = 0.25
	hud.set_money(money)
	hud.set_combo(combo_multiplier())


func _on_correct() -> void:
	if correct_count % 4 == 0 and belt_speed < MAX_SPEED:
		belt_speed = minf(belt_speed + 0.12, MAX_SPEED)
		spacing = maxf(spacing - 0.06, MIN_SPACING)
		hud.toast("Speed up!", Color(1.0, 0.86, 0.3))
	if UNLOCK_AT.has(desk.unlocked) and money >= UNLOCK_AT[desk.unlocked]:
		var kind := desk.unlocked
		desk.set_unlocked(kind + 1)
		board.set_unlocked(kind + 1)
		hud.toast("New route: %s!" % Post.NAMES[kind], Post.BUTTON_COLORS[kind].lightened(0.3))


func _miss(p: Parcel) -> void:
	hearts -= 1
	streak = 0
	hud.lose_heart()
	hud.set_combo(1)
	p.flash_missed()
	cat.scare()
	_shake = 0.45
	_float_text(p.global_position, "Missed!", Color(1.0, 0.35, 0.35))
	if hearts <= 0:
		_game_over()


func _game_over() -> void:
	state = State.OVER
	_over_time = 0.0
	var new_best := money > best
	if new_best:
		best = money
		_save_best(best)
	hud.show_game_over(money, best, new_best)


func combo_multiplier() -> int:
	return mini(1 + streak / 4, 5)


func _on_selection_changed(kind: int) -> void:
	machine.set_selected(kind)
	cat.look_target = desk.button_global_position(kind)


func _float_text(at: Vector3, text: String, color: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 64
	l.outline_size = 14
	l.modulate = color
	l.outline_modulate = Color(0.12, 0.1, 0.08)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.pixel_size = 0.005
	add_child(l)
	l.global_position = at + Vector3(0, 1.1, 0)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y + 0.7, 0.8).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	t.chain().tween_callback(l.queue_free)


func _update_shake(delta: float) -> void:
	_shake = maxf(_shake - delta, 0.0)
	camera.h_offset = randf_range(-1, 1) * _shake * 0.12
	camera.v_offset = randf_range(-1, 1) * _shake * 0.12


func _load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return 0
	return int(cfg.get_value("score", "best", 0))


func _save_best(value: int) -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", value)
	cfg.save(SAVE_PATH)
