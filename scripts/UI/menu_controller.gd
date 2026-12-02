
class_name MenuController
extends Control

signal option_selected(index: int)

enum PointerSide {
	LEFT,
	RIGHT
}

@export var option_paths: Array[NodePath] = []
@export var pointer_path: NodePath

@export var pointer_side: PointerSide = PointerSide.LEFT
@export var pointer_gap := 12.0
@export var pointer_bob_distance := 2.0
@export var pointer_bob_duration := 0.35

var options: Array[Control] = []
var pointer: Control

var selected_option := 0
var active := true

var pointer_bob_tween: Tween
var pointer_move_tween: Tween


func _ready() -> void:
	# Get the pointer.
	pointer = get_node_or_null(pointer_path) as Control

	# Get all the option nodes.
	for path in option_paths:
		var option := get_node_or_null(path) as Control

		if option:
			options.append(option)

	if options.is_empty():
		push_warning("MenuController has no valid options.")
		return

	if pointer == null:
		push_warning("MenuController could not find its pointer.")
		return

	# Flip the pointer if it is on the right.
	pointer.flip_h = pointer_side == PointerSide.RIGHT

	update_selection()


func _input(event: InputEvent) -> void:
	if not active or options.is_empty():
		return

	if event.is_action_pressed("ui_up"):
		Sfx.play_select()
		change_selection(-1)
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("ui_down"):
		Sfx.play_select()
		change_selection(1)
		get_viewport().set_input_as_handled()

	elif event.is_action_pressed("menu_interact"):
		Sfx.play_accept()
		confirm_selection()
		get_viewport().set_input_as_handled()


func set_active(value: bool) -> void:
	active = value


func change_selection(direction: int) -> void:
	selected_option = wrapi(
		selected_option + direction,
		0,
		options.size()
	)

	update_selection()


func update_selection() -> void:
	var selected := options[selected_option]

	var target_x: float

	if pointer_side == PointerSide.LEFT:
		target_x = selected.global_position.x - pointer.size.x - pointer_gap
	else:
		target_x = selected.global_position.x + selected.size.x + pointer_gap

	var target_y := selected.global_position.y + (
		selected.size.y - pointer.size.y
	) / 2.0

	var target_global_position := Vector2(target_x, target_y)

	var target_position: Vector2 = (
		pointer.get_parent() as CanvasItem
	).get_global_transform().affine_inverse() * target_global_position

	# Stop existing pointer animations.
	if pointer_bob_tween and pointer_bob_tween.is_running():
		pointer_bob_tween.kill()

	if pointer_move_tween and pointer_move_tween.is_running():
		pointer_move_tween.kill()

	# Move the pointer to the newly selected option.
	pointer_move_tween = create_tween()

	pointer_move_tween.tween_property(
		pointer,
		"position",
		target_position,
		0.12
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	pointer_move_tween.tween_callback(animate_pointer)

	# Highlight the selected option.
	for i in range(options.size()):
		if i == selected_option:
			options[i].modulate = Color(1.0, 0.85, 0.5)
		else:
			options[i].modulate = Color.WHITE


func animate_pointer() -> void:
	var resting_x := pointer.position.x

	pointer_bob_tween = create_tween()
	pointer_bob_tween.set_loops()

	pointer_bob_tween.tween_property(
		pointer,
		"position:x",
		resting_x - pointer_bob_distance,
		pointer_bob_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	pointer_bob_tween.tween_property(
		pointer,
		"position:x",
		resting_x + pointer_bob_distance,
		pointer_bob_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func confirm_selection() -> void:
	option_selected.emit(selected_option)
