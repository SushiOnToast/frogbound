
extends Control

@onready var title: Label = $Title
@onready var score_label: Label = $ScoreLabel
@onready var high_score_label: Label = $HighScoreLabel
@onready var subtitle: RichTextLabel = $Subtitle

@onready var menu: Control = $Menu
@onready var guide: Control = $Guide
@onready var option_1: Label = $Menu/Option1
@onready var option_2: Label = $Menu/Option2
@onready var option_3: Label = $Menu/Option3
@onready var pointer: TextureRect = $Menu/Pointer

var selected_option := 0
var options: Array[Label] = []
var intro_finished := false

var idle_subtitle_lines: Array[String] = [
	"Well, that didn't go very well.",
	"Maybe try not dying next time?",
	"Too much for ya?",
	"That was certainly something...",
	"You can't let those little critters run loose!!",
	"Have faith and try again, little one",
]

var pointer_bob_tween: Tween

func _ready() -> void:
	options = [option_1, option_2, option_3]

	# Set up the initial text.
	score_label.text = "Score: 0"

	if Game.is_new_high_score:
		high_score_label.text = "HIGH SCORE!"
	else:
		high_score_label.text = "Best: " + str(Game.high_score)

	# Hide everything that should appear later.
	title.modulate.a = 0.0
	score_label.modulate.a = 0.0
	high_score_label.modulate.a = 0.0
	menu.modulate.a = 0.0
	guide.modulate.a = 0.0
	subtitle.visible_characters = 0

	await play_intro()


func play_intro() -> void:
	# 1. Fade in the title.
	var tween := create_tween()
	tween.tween_property(title, "modulate:a", 1.0, 0.6)
	await tween.finished

	# 2. Type out the subtitle.
	await type_subtitle()

	# 3. Fade in the score.
	tween = create_tween()
	tween.tween_property(score_label, "modulate:a", 1.0, 0.4)
	await tween.finished

	# Count up to the final score.
	await count_score()

	# 4. Reveal the high score.
	tween = create_tween()
	tween.tween_property(high_score_label, "modulate:a", 1.0, 0.4)
	await tween.finished

	if Game.is_new_high_score:
		await flash_high_score()
	
	await get_tree().create_timer(0.5).timeout
	
	# 5. Fade in the menu.
	tween = create_tween().set_parallel()
	tween.tween_property(menu, "modulate:a", 1.0, 0.5)
	tween.tween_property(guide, "modulate:a", 1.0, 0.5)
	await tween.finished

	update_selection()
	intro_finished = true
	
	animate_pointer()
	idle_subtitle_loop()

func type_subtitle() -> void:
	var total_characters := subtitle.get_total_character_count()

	for i in range(total_characters + 1):
		subtitle.visible_characters = i
		await get_tree().create_timer(0.03).timeout

func idle_subtitle_loop() -> void:
	var previous_line := ""

	while true:
		# Wait a random amount of time before changing the line.
		await get_tree().create_timer(randf_range(3.0, 6.0)).timeout

		# Choose a random line, avoiding an immediate repeat.
		var next_line = idle_subtitle_lines.pick_random()

		while idle_subtitle_lines.size() > 1 and next_line == previous_line:
			next_line = idle_subtitle_lines.pick_random()

		previous_line = next_line

		# Backspace the current subtitle.
		var current_length := subtitle.get_total_character_count()

		for i in range(current_length - 1, -1, -1):
			subtitle.visible_characters = i
			await get_tree().create_timer(0.015).timeout

		# Replace the text and type the new line.
		subtitle.text = next_line
		await type_subtitle()

func count_score() -> void:
	var tween := create_tween()

	tween.tween_method(
		update_score_text,
		0.0,
		float(Game.score),
		1.0
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	await tween.finished


func update_score_text(value: float) -> void:
	score_label.text = "Score: " + str(roundi(value))


func flash_high_score() -> void:
	var tween := create_tween()
	tween.set_loops(3)

	tween.tween_property(
		high_score_label,
		"modulate",
		Color(1.0, 0.75, 0.2),
		0.2
	)

	tween.tween_property(
		high_score_label,
		"modulate",
		Color.WHITE,
		0.2
	)

	await tween.finished


func _input(event: InputEvent) -> void:
	if not intro_finished:
		return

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

func animate_pointer() -> void:
	pointer_bob_tween = create_tween()
	pointer_bob_tween.set_loops()

	pointer_bob_tween.tween_property(
		pointer,
		"position:x",
		pointer.position.x - 2.0,
		0.35
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	pointer_bob_tween.tween_property(
		pointer,
		"position:x",
		pointer.position.x + 2.0,
		0.35
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func update_selection() -> void:
	var selected := options[selected_option]

	var gap := 12.0

	var target_position := Vector2(
		selected.position.x - pointer.size.x - gap,
		selected.position.y + (selected.size.y - pointer.size.y) / 2.0
	)
	
	if pointer_bob_tween and pointer_bob_tween.is_running():
		pointer_bob_tween.kill()

	var tween := create_tween()
	tween.tween_property(
		pointer,
		"position",
		target_position,
		0.12
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	tween.tween_callback(animate_pointer)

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
		2:
			get_tree().quit()
