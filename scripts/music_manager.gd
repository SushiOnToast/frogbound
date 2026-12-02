extends Node

@onready var music_player: AudioStreamPlayer = $MusicPlayer

const MENU_MUSIC = preload("res://assets/music/menu.ogg")
const GAMEPLAY_MUSIC = preload("res://assets/music/gameplay.ogg")
const GAME_OVER_MUSIC = preload("res://assets/music/game_over.ogg")
const PAUSE_MUSIC = preload("res://assets/music/pause.ogg")
const CUTSCENE_MUSIC = preload("res://assets/music/cutscene.ogg")

var music_tween: Tween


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

func play_pause_music() -> void:
	play_music(PAUSE_MUSIC)
