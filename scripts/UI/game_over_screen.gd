extends Control

@onready var title: Label = $Title
@onready var score_label: Label = $ScoreLabel
@onready var high_score_label: Label = $HighScoreLabel
@onready var subtitle: RichTextLabel = $Subtitle

@onready var option_1: Label = $Menu/Option1
@onready var option_2: Label = $Menu/Option2
@onready var pointer: TextureRect = $Menu/Pointer

var selected_option := 0
var options: Array[Label] = []


func _ready() -> void:
	score_label.text = "Score: " + str(Game.score)

	high_score_label.text = "Best: " + str(Game.high_score)
	if Game.is_new_high_score:
		high_score_label.text += " — NEW BEST!"

	options = [option_1, option_2]

	update_selection()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_up"):
		change_selection(-1)

	elif event.is_action_pressed("ui_down"):
		change_selection(1)

	elif event.is_action_pressed("menu_interact"):
		confirm_selection()


func change_selection(direction: int) -> void:
	selected_option = wrapi(
		selected_option + direction,
		0,
		options.size()
	)

	update_selection()


func update_selection() -> void:
	var selected := options[selected_option]

	var gap := 12.0

	var target_position := Vector2(
		selected.position.x - pointer.size.x - gap,
		selected.position.y + (selected.size.y - pointer.size.y) / 2.0
	)

	var tween := create_tween()
	tween.tween_property(
		pointer,
		"position",
		target_position,
		0.12
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Highlight the selected option.
	for i in range(options.size()):
		if i == selected_option:
			options[i].modulate = Color(1.0, 0.85, 0.5)
		else:
			options[i].modulate = Color.WHITE


func confirm_selection() -> void:
	match selected_option:
		0:
			Game.start_game()
		1:
			Game.to_menu()
