
extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect

var transitioning := false

func change_scene(scene_path: String, duration := 0.8) -> void:
	if transitioning:
		return

	transitioning = true

	# Fade to black
	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished

	# Change scene while screen is black
	var error = get_tree().change_scene_to_file(scene_path)

	if error != OK:
		push_error("Failed to change scene: " + scene_path)
		transitioning = false
		return

	# Wait until the new scene has entered the tree
	await get_tree().scene_changed

	# Fade back in
	tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween.finished

	transitioning = false
