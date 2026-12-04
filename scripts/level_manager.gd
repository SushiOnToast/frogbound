extends Node2D

signal start_cutscene
signal end_cutscene

@export var lizard_scene: PackedScene
@export var lizard_spawn_area := Rect2(100, 100, 500, 300)

@export var bossfrog_scene: PackedScene

@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var player: CharacterBody2D = $Player
@onready var map: Node2D = $map
@onready var cutscene_camera: Camera2D = $CutsceneCamera
@onready var player_camera: Camera2D = $Player/Camera2D
@onready var enemies: Node2D = $Enemies
@onready var wave_manager: Node = $WaveManager


var dialogue_balloon: Node

var cutscene_finished := false
var active_tween: Tween

var player_original_pos
var lizard_original_pos

var player_died_during_fight := false
var tutorial_lizard_died := false

func _ready() -> void:
	player_original_pos = player.global_position
	lizard_original_pos = enemies.enemies[0].global_position
	player.player_died.connect(_on_player_died)
	
	wave_manager.boss_cutscene_start.connect(_on_boss_cutscene_start)
	
	if not Game.tutorial_complete:
		MusicManager.stop_music(0.5)
		start_tutorial()
	else:
		end_cutscene.emit()
	
func start_tutorial():
	cutscene_finished = false
	Game.cutscene_playing = true
	lock_player()
	enemies.visible = false
	
	spotlight_player(true)
	cutscene_camera.limit_enabled = true
	cutscene_camera.zoom = Vector2(4.0, 4.0)
	
	start_cutscene.emit()

	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	dialogue_balloon = DialogueManager.show_dialogue_balloon(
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
		active_tween = create_tween()
		active_tween.tween_property(
			cutscene_camera,
			"global_position",
			target.global_position,
			1.5
		).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

		await active_tween.finished
		
		if obj == "player":
			switch_cutscene_cam()

func pan_to_target(target: Node2D):
	if not is_instance_valid(target):
		return

	enemies.visible = true
	switch_cutscene_cam(false)

	active_tween = create_tween()
	active_tween.tween_property(
		cutscene_camera,
		"global_position",
		target.global_position,
		1.5
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await active_tween.finished

func pan_to_bossfrog() -> void:
	var bossfrog: Node2D

	enemies.enemies = enemies.enemies.filter(
		func(enemy): return is_instance_valid(enemy)
	)

	if enemies.enemies.is_empty():
		var spawn_position = Vector2(
			randf_range(lizard_spawn_area.position.x, lizard_spawn_area.end.x),
			randf_range(lizard_spawn_area.position.y, lizard_spawn_area.end.y)
		)

		bossfrog = bossfrog_scene.instantiate()
		enemies.add_child(bossfrog)
		bossfrog.tree_exiting.connect(
			func(): enemies.enemies.erase(bossfrog),
			CONNECT_ONE_SHOT
		)

		bossfrog.global_position = to_global(spawn_position)
		bossfrog.animated_sprite_2d.play("idle")
		bossfrog.cutscene_freeze = true

		enemies.enemies.append(bossfrog)
	else:
		bossfrog = enemies.enemies[0]

	await pan_to_target(bossfrog)

func spotlight_player(above: bool):
	if above:
		map.modulate = Color.BLACK
	else:
		active_tween = create_tween().set_parallel()
		active_tween.tween_property(map, "modulate", Color.WHITE, 0.2)
		await active_tween.finished
		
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
		lizard.tree_exiting.connect(
			func(): enemies.enemies.erase(lizard),
			CONNECT_ONE_SHOT
		)

		lizard.global_position = to_global(spawn_position + offsets[i])
		lizard.animated_sprite_2d.play("idle_down")
		lizard.cutscene_freeze = true

		enemies.enemies.append(lizard)

		if i == 0:
			anchor = lizard

	return anchor

func _on_tutorial_lizard_died():
	tutorial_lizard_died = true

func reset_fighting_tutorial():
	player.animated_sprite_2d.play("idle_down")
	for enemy in enemies.get_children():
		enemy.queue_free()
	enemies.enemies.clear()
	
	player.global_position = player_original_pos
	player.heal(100)
	
	var lizard = lizard_scene.instantiate()
	enemies.add_child(lizard)
	lizard.tree_exiting.connect(
			func(): enemies.enemies.erase(lizard),
			CONNECT_ONE_SHOT
		)
	lizard.animated_sprite_2d.play("idle_down")
	lizard.cutscene_freeze = true
	lizard.global_position = lizard_original_pos
	lizard.player = player
	enemies.enemies.append(lizard)
	
	map.modulate = Color.WHITE

func fighting_tutorial(part := 1):
	if part == 1:
		enemies.visible = true
		var lizard = enemies.enemies[0]
		lizard.animated_sprite_2d.play("turn")
		await lizard.animated_sprite_2d.animation_finished
		await get_tree().create_timer(0.2).timeout
		Sfx.play_alert()
		emote_character(lizard, "angry")
		await get_tree().create_timer(0.5).timeout
	elif part == 2:
		player.z_index = 0
		var lizard = enemies.enemies[0]
		emote_character(lizard)

		player_died_during_fight = false
		tutorial_lizard_died = false

		lizard.died.connect(_on_tutorial_lizard_died, CONNECT_ONE_SHOT)

		player.cutscene_freeze = false
		player.perm_direction = Vector2.DOWN
		player.show_health()

		lizard.cutscene_freeze = false

		while not player_died_during_fight and not tutorial_lizard_died:
			await get_tree().process_frame

		if player_died_during_fight:
			return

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
	manage_end_cutscene()

func manage_end_cutscene(start := true) -> void:
	if cutscene_finished:
		return

	cutscene_finished = true

	await Transition.close()

	if is_instance_valid(dialogue_balloon):
		dialogue_balloon.dialogue_line = null

	if active_tween and active_tween.is_running():
		active_tween.kill()

	player.cutscene_freeze = false
	player.perm_direction = Vector2.DOWN
	player.animate_sprite("idle", Vector2.DOWN)
	player.show_health()

	for enemy in enemies.get_children():
		enemy.queue_free()
	enemies.enemies.clear()

	get_tree().call_group("emotes", "set_emote")

	switch_cutscene_cam()
	map.modulate = Color.WHITE

	Game.cutscene_playing = false
	
	if start:
		player.heal(100)
		Game.tutorial_complete = true

	end_cutscene.emit(start)


func _on_skip_tutorial_button_pressed() -> void:
	manage_end_cutscene()
	
func _on_player_died() -> void:
	MusicManager.stop_music(0.1)
	for enemy in enemies.get_children():
		enemy.queue_free()
	enemies.enemies.clear()
	
	spotlight_player(true)
	player.show_health(false)
	await player.play_death_animation()
	
	if not Game.cutscene_playing:
		await get_tree().create_timer(0.5).timeout
		await Transition.change_scene(Game.GAME_OVER_SCENE)
	else:
		if is_instance_valid(dialogue_balloon):
			dialogue_balloon.start(null, "dead", [self])

func _on_boss_cutscene_start() -> void:
	cutscene_finished = false
	start_cutscene.emit(false)
	lock_player()
	player.show_health(false)
	
