extends Node2D

signal start_cutscene
signal end_cutscene

@export var lizard_scene: PackedScene
@export var lizard_spawn_area := Rect2(100, 100, 500, 300)

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var player: CharacterBody2D = $Player
@onready var overlay: CanvasLayer = $Overlay
@onready var map: Node2D = $map
@onready var cutscene_camera: Camera2D = $CutsceneCamera
@onready var player_camera: Camera2D = $Player/Camera2D
@onready var enemies: Node2D = $Enemies

func _ready() -> void:
	Game.cutscene_playing = true
	lock_player()
	spotlight_player(true)
	start_cutscene.emit()
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.show_dialogue_balloon(
		load("res://dialogue/tutorial.dialogue"),
		"start",
		[self]
	)

func emote_character(character: CharacterBody2D, emote:= "none", time=-1):
	if character.has_node("Emote"):
		character.get_node("Emote").set_emote(emote, time)

func switch_cutscene_cam(to_player := true):
	if to_player:
		player_camera.enabled = true
		cutscene_camera.enabled = false
	else:
		cutscene_camera.global_position = player_camera.global_position
		player_camera.enabled = false
		cutscene_camera.enabled = true	

func pan_to(obj: String):
	var target: Node2D
	if obj == "player":
		target = player
	elif obj == "enemy":
		enemies.visible = true
		target = enemies.enemies[0] if len(enemies.enemies) > 0 else null
		
	if target:
		if obj == "enemy":
			switch_cutscene_cam(false)
		var tween = create_tween()
		tween.tween_property(
			cutscene_camera,
			"global_position",
			target.global_position,
			1.5
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		await tween.finished
		
		if obj == "player":
			switch_cutscene_cam()

func pan_to_target(target: Node2D):
	if not target:
		return

	switch_cutscene_cam(false)

	var tween = create_tween()
	tween.tween_property(
		cutscene_camera,
		"global_position",
		target.global_position,
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await tween.finished		

func spotlight_player(above: bool):
	if above:
		map.modulate = Color.BLACK
	else:
		var tween = create_tween()
		tween.tween_property(map, "modulate", Color.WHITE, 0.2)
		await tween.finished
		
		await get_tree().create_timer(0.5).timeout

func lock_player():
	player.cutscene_freeze = true
	player.animate_sprite("idle", Vector2.DOWN)

func movement_tutorial():
	player.cutscene_freeze = false

	var previous_position = player.global_position
	var distance_travelled = 0.0

	while distance_travelled < 350.0:
		await get_tree().process_frame

		var current_position = player.global_position
		distance_travelled += previous_position.distance_to(current_position)
		previous_position = current_position

	lock_player()

func spawn_lizard_gang() -> Node2D:
	var spawn_position = Vector2(
		randf_range(lizard_spawn_area.position.x, lizard_spawn_area.end.x),
		randf_range(lizard_spawn_area.position.y, lizard_spawn_area.end.y)
	)

	var offsets = [
		Vector2.ZERO,
		Vector2(24, 8),
		Vector2(-20, 12)
	]

	offsets.shuffle()

	var anchor: Node2D

	for i in range(3):
		var lizard = lizard_scene.instantiate()

		enemies.add_child(lizard)

		lizard.global_position = to_global(spawn_position + offsets[i])
		lizard.animated_sprite_2d.play("idle_down")
		lizard.cutscene_freeze = true

		enemies.enemies.append(lizard)

		if i == 0:
			anchor = lizard

	return anchor

func fighting_tutorial(part := 1):
	if part == 1:
		var lizard = enemies.enemies[0]
		lizard.animated_sprite_2d.play("turn")
		await lizard.animated_sprite_2d.animation_finished
		await get_tree().create_timer(0.2).timeout
		emote_character(lizard, "angry")
	elif part == 2:
		var lizard = enemies.enemies[0]
		emote_character(lizard)
		
		player.cutscene_freeze = false
		player.show_health()
		
		lizard.cutscene_freeze = false
		
		await lizard.died
		lock_player()
	elif part == 3:
		var anchor = spawn_lizard_gang()

		await get_tree().create_timer(0.5).timeout
		await pan_to_target(anchor)
	elif part == 4:
		for enemy in enemies.get_children():
			enemy.queue_free()

		enemies.enemies.clear()

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	Game.cutscene_playing = false
	end_cutscene.emit()
	player.cutscene_freeze = false
	player.perm_direction = Vector2.DOWN
	player.show_health()
