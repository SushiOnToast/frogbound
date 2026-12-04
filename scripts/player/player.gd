extends CharacterBody2D

signal player_died

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var hearts_bar = $CanvasLayer/HeartsBar
@onready var health_label = $CanvasLayer/HealthLabel
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var emote: Sprite2D = $Emote

var cutscene_freeze = false

const MAX_HEALTH = 100

const HEART_HP := 10
const HEART_COUNT := MAX_HEALTH / HEART_HP
const HEART_SIZE := Vector2(32, 32)

const HEART_FULL_TEXTURE = preload("res://assets/UI/hearts/heart_full.png")
const HEART_HALF_TEXTURE = preload("res://assets/UI/hearts/heart_half.png")
const HEART_EMPTY_TEXTURE = preload("res://assets/UI/hearts/heart_empty.png")

# Below this health the hearts pulse red so low health is obvious.
const LOW_HEALTH := 30

const SHURIKEN_SCENE = preload("res://scenes/miscellaenous/shuriken.tscn")
const SPEED = 150

var health: int = MAX_HEALTH
var perm_direction: Vector2 = Vector2.DOWN
var animation: String = "idle"
var _displayed_health: float = MAX_HEALTH
var _hearts: Array[TextureRect] = []

func _ready() -> void:
	z_index = 0
	add_to_group("player")
	_build_hearts()
	_update_health_ui()

static func movement_input() -> Vector2:
	var direction: Vector2 = Input.get_vector("left", "right", "up", "down")
		
	return direction

func animate_sprite(anim: String, direction: Vector2) -> void:
	var suffix: String
	if abs(direction.x) > abs(direction.y):
		suffix = "right" if direction.x > 0 else "left"
	else:
		suffix = "down" if direction.y > 0 else "up"
	animated_sprite_2d.play("%s_%s" % [anim, suffix])

func show_health(show:=true):
	if show:
		canvas_layer.show()
	else:
		canvas_layer.hide()

func _physics_process(_delta: float) -> void:
	if cutscene_freeze:
		return
	
	var direction: Vector2 = movement_input()
		
	if direction != Vector2.ZERO:
		perm_direction = direction
		animation = "walk"
	else:
		animation = "idle"
	
	_update_healthbar_pulse()
	animate_sprite(animation, perm_direction)
	
	velocity = direction * SPEED
	move_and_slide()
	if Input.is_action_just_pressed("shoot"):
		throw_shuriken()
	
func throw_shuriken() -> void:
	Sfx.play_shoot()
	var shuriken = SHURIKEN_SCENE.instantiate()
	shuriken.global_position = global_position
	# aims toward the mouse
	shuriken.direction = global_position.direction_to(get_global_mouse_position())
	get_parent().add_child(shuriken)
	
func take_damage(amount: int) -> void:
	health = clampi(health - amount, 0, MAX_HEALTH)
	Sfx.play_player_hurt()

	animated_sprite_2d.modulate = Color(1, 0.5, 0.5)
	create_tween().tween_property(animated_sprite_2d, "modulate", Color.WHITE, 0.15)

	if hearts_bar:
		_animate_hearts_to(health)
		hearts_bar.modulate = Color(1, 0.45, 0.45)
		create_tween().tween_property(hearts_bar, "modulate", Color.WHITE, 0.25)
	_update_health_ui()

	if health <= 0:
		die()

func heal(amount: int) -> void:
	health = clampi(health + amount, 0, MAX_HEALTH)
	Sfx.play_heal()
	if hearts_bar:
		_animate_hearts_to(health)
	_update_health_ui()


func _build_hearts() -> void:
	if hearts_bar == null:
		return

	for i in HEART_COUNT:
		var heart := TextureRect.new()
		heart.texture = HEART_FULL_TEXTURE
		heart.custom_minimum_size = HEART_SIZE
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hearts_bar.add_child(heart)
		_hearts.append(heart)

	_update_hearts()


func _update_hearts() -> void:
	if _hearts.is_empty():
		return

	var hp := int(round(_displayed_health / 5.0)) * 5

	for i in _hearts.size():
		var heart_hp := hp - i * HEART_HP
		var heart := _hearts[i]

		if heart_hp >= HEART_HP:
			heart.texture = HEART_FULL_TEXTURE
		elif heart_hp >= HEART_HP / 2:
			heart.texture = HEART_HALF_TEXTURE
		else:
			heart.texture = HEART_EMPTY_TEXTURE


func _animate_hearts_to(target: int) -> void:
	var tween := create_tween()
	tween.tween_method(_set_displayed_health, _displayed_health, float(target), 0.2)


func _set_displayed_health(value: float) -> void:
	_displayed_health = value
	_update_hearts()


func _update_health_ui() -> void:
	if health_label:
		health_label.text = "%d / %d" % [health, MAX_HEALTH]


func _update_healthbar_pulse() -> void:
	if hearts_bar == null:
		return
	if health > 0 and health <= LOW_HEALTH:
		var pulse := 0.65 + 0.35 * sin(Time.get_ticks_msec() / 150.0)
		hearts_bar.self_modulate = Color(1, pulse, pulse)
	else:
		hearts_bar.self_modulate = Color.WHITE
	

func play_death_animation() -> void:
	cutscene_freeze = true
	velocity = Vector2.ZERO

	var original_position: Vector2 = animated_sprite_2d.position
	var original_scale: Vector2 = animated_sprite_2d.scale
	
	Sfx.play_player_hurt()
	animated_sprite_2d.play("idle_down")
	await get_tree().create_timer(0.35).timeout

	var shake_duration := 0.7
	var elapsed := 0.0
	var direction := 1.0

	while elapsed < shake_duration:
		var progress := elapsed / shake_duration
		var intensity := lerpf(1.0, 1.0, progress)

		animated_sprite_2d.position = original_position + Vector2(
			direction * intensity,
			0.0
		)

		direction *= -1.0

		var frequency := lerpf(0.06, 0.025, progress)
		await get_tree().create_timer(frequency).timeout
		elapsed += frequency

	animated_sprite_2d.position = original_position

	await get_tree().create_timer(0.25).timeout

	Sfx.play_fall()
	animated_sprite_2d.play("dead")

	var squash := create_tween()
	squash.tween_property(
		animated_sprite_2d,
		"scale",
		Vector2(original_scale.x * 1.2, original_scale.y * 0.8),
		0.12
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	squash.tween_property(
		animated_sprite_2d,
		"scale",
		original_scale,
		0.2
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(0.5).timeout
	Sfx.play_float()
	await emote.set_emote("dead")

		

func die() -> void:
	player_died.emit()
	z_index = 1
	if not Game.cutscene_playing:
		Game.game_over()
		
