extends Node

@onready var music_player: AudioStreamPlayer = $MusicPlayer

const MENU_MUSIC = preload("res://assets/music/menu.ogg")
const GAMEPLAY_MUSIC = preload("res://assets/music/gameplay.ogg")
const GAME_OVER_MUSIC = preload("res://assets/music/game_over.ogg")
const PAUSE_MUSIC = preload("res://assets/music/pause.ogg")
const CUTSCENE_MUSIC = preload("res://assets/music/cutscene.ogg")
const FIGHTING_MUSIC = preload("res://assets/music/fighting_tut.ogg")

var music_tween: Tween

var paused_track: AudioStream
var paused_position := 0.0
var paused_volume_db := 0.0

var current_target_volume_db := 0.0
var is_pause_music_playing := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	
func play_music(
	track: AudioStream,
	fade_duration := 1.0,
	target_volume_db := 0.0
) -> void:
	if music_player.stream == track and music_player.playing:
		return

	if music_tween and music_tween.is_running():
		music_tween.kill()

	current_target_volume_db = target_volume_db
	is_pause_music_playing = false

	music_tween = create_tween()

	if music_player.playing:
		music_tween.tween_property(
			music_player,
			"volume_db",
			-60.0,
			fade_duration / 2.0
		)

	music_tween.tween_callback(func():
		music_player.stream = track
		music_player.volume_db = -60.0
		music_player.play()
	)

	music_tween.tween_property(
		music_player,
		"volume_db",
		target_volume_db,
		fade_duration / 2.0
	)


func stop_music(fade_duration := 1.0) -> void:
	if music_tween and music_tween.is_running():
		music_tween.kill()

	music_tween = create_tween()

	music_tween.tween_property(
		music_player,
		"volume_db",
		-60.0,
		fade_duration
	)

	music_tween.tween_callback(music_player.stop)

func play_menu_music() -> void:
	play_music(MENU_MUSIC)

func play_gameplay_music() -> void:
	play_music(GAMEPLAY_MUSIC)

func play_game_over_music() -> void:
	play_music(GAME_OVER_MUSIC, 1.0, -6.0)

func play_cutscene_music() -> void:
	play_music(CUTSCENE_MUSIC, 0.1, -12.0)

func play_fighting_music() -> void:
	play_music(FIGHTING_MUSIC, 0.1, -12.0)

func play_pause_music() -> void:
	if is_pause_music_playing:
		return

	if music_tween and music_tween.is_running():
		music_tween.kill()

	# Remember the current music.
	if music_player.playing:
		paused_track = music_player.stream
		paused_volume_db = current_target_volume_db

	music_tween = create_tween()

	# Fade out the current music.
	if music_player.playing:
		music_tween.tween_property(
			music_player,
			"volume_db",
			-60.0,
			0.3
		)

	# Switch to pause music.
	music_tween.tween_callback(func():
		if paused_track != null:
			paused_position = music_player.get_playback_position()

		music_player.stop()
		music_player.stream = PAUSE_MUSIC
		music_player.volume_db = -60.0
		music_player.play()

		is_pause_music_playing = true
	)

	music_tween.tween_property(
		music_player,
		"volume_db",
		0.0,
		0.3
	)
	
func resume_from_pause() -> void:
	if not is_pause_music_playing:
		return

	if music_tween and music_tween.is_running():
		music_tween.kill()

	music_tween = create_tween()

	# Fade out pause music.
	music_tween.tween_property(
		music_player,
		"volume_db",
		-60.0,
		0.3
	)

	# Restore the previous music.
	music_tween.tween_callback(func():
		music_player.stop()

		if paused_track != null:
			music_player.stream = paused_track
			music_player.volume_db = -60.0
			music_player.play(paused_position)

			is_pause_music_playing = false
		else:
			is_pause_music_playing = false
	)

	if paused_track != null:
		music_tween.tween_property(
			music_player,
			"volume_db",
			paused_volume_db,
			0.3
		)
