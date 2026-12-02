extends Control

@onready var title: Label = $Title
@onready var score_label: Label = $ScoreLabel
@onready var high_score_label: Label = $HighScoreLabel
@onready var subtitle: RichTextLabel = $Subtitle

@onready var menu: MenuController = $Menu
@onready var guide: Control = $Guide

var intro_finished := false

var idle_subtitle_lines: Array[String] = [
	"Well, that didn't go very well.",
	"Maybe try not dying next time?",
	"Too much for ya?",
	"That was certainly something...",
	"You can't let those little critters run loose!!",
	"Have faith and try again, little one",
]


func _ready() -> void:
	MusicManager.play_game_over_music()
	menu.option_selected.connect(_on_menu_option_selected)
	menu.set_active(false)
	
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
	print("onto intro")

	# 4. Reveal the high score.
	tween = create_tween()
	tween.tween_property(high_score_label, "modulate:a", 1.0, 0.4)
	await tween.finished
	print("high score reveal")

	if Game.is_new_high_score:
		await flash_high_score()
	
	await get_tree().create_timer(0.5).timeout
	
	# 5. Fade in the menu.
	tween = create_tween().set_parallel()
	tween.tween_property(menu, "modulate:a", 1.0, 0.5)
	tween.tween_property(guide, "modulate:a", 1.0, 0.5)
	await tween.finished

	menu.set_active(true)
	intro_finished = true
	
	idle_subtitle_loop()

func type_subtitle() -> void:
	var total_characters := subtitle.get_total_character_count()

	for i in range(total_characters + 1):
		subtitle.visible_characters = i
		if i < total_characters:
			var character := subtitle.text.substr(i, 1)

			if character != " " and randf() < 0.75:
				Sfx.play_typing()
		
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
	if Game.score <= 0:
		update_score_text(0)
		return
	var duration := 1.5
	var elapsed := 0.0

	var start_delay := 0.04
	var end_delay := 0.2

	var score_tween := create_tween()

	score_tween.tween_method(
		update_score_text,
		0.0,
		float(Game.score),
		duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	while elapsed < duration:
		Sfx.play_score_tick()

		var progress := elapsed / duration
		var delay := lerpf(start_delay, end_delay, progress)

		await get_tree().create_timer(delay).timeout
		elapsed += delay

	update_score_text(float(Game.score))
	print("Score finished")


func update_score_text(value: float) -> void:
	score_label.text = "Score: " + str(roundi(value))


func flash_high_score() -> void:
	Sfx.play_high_score()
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


func _on_menu_option_selected(index: int) -> void:
	match index:
		0:
			Game.start_game()
		1:
			Game.to_menu()
		2:
			Game.quit_game()
