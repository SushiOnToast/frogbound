
extends CanvasLayer

@onready var fade_rect: ColorRect = $FadeRect

var transitioning := false

func _ready() -> void:
	layer = 100

func close(duration := 0.8) -> void:
	if transitioning:
		return

	transitioning = true

	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 1.0, duration)
	await tween.finished


func open(duration := 0.8) -> void:
	if not transitioning:
		return

	var tween = create_tween()
	tween.tween_property(fade_rect, "modulate:a", 0.0, duration)
	await tween.finished

	transitioning = false


func play_transition(duration := 0.8) -> void:
	await close(duration)
	await open(duration)


func change_scene(scene_path: String, duration := 0.8) -> void:
	if transitioning:
		return

	await close(duration)

	var error = get_tree().change_scene_to_file(scene_path)

	if error != OK:
		push_error("Failed to change scene: " + scene_path)
		await open(duration)
		return

	await get_tree().scene_changed
	await open(duration)
