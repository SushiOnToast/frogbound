class_name Settings
extends RefCounted

const PATH := "user://settings.cfg"

static var music_volume := 1.0
static var sfx_volume := 1.0
static var music_muted := false
static var sfx_muted := false

static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		music_volume = cfg.get_value("audio", "music_volume", 1.0)
		sfx_volume = cfg.get_value("audio", "sfx_volume", 1.0)
		music_muted = cfg.get_value("audio", "music_muted", false)
		sfx_muted = cfg.get_value("audio", "sfx_muted", false)
	apply()

static func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "music_muted", music_muted)
	cfg.set_value("audio", "sfx_muted", sfx_muted)
	cfg.save(PATH)

static func apply() -> void:
	var music_bus := AudioServer.get_bus_index("Music")
	var sfx_bus := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(music_bus, _to_db(music_volume))
	AudioServer.set_bus_volume_db(sfx_bus, _to_db(sfx_volume))
	AudioServer.set_bus_mute(music_bus, music_muted)
	AudioServer.set_bus_mute(sfx_bus, sfx_muted)

static func _to_db(v: float) -> float:
	if v <= 0.001:
		return -80.0
	return linear_to_db(v)

static func set_music_volume(v: float) -> void:
	music_volume = v
	apply()
	save_settings()

static func set_sfx_volume(v: float) -> void:
	sfx_volume = v
	apply()
	save_settings()

static func set_music_muted(m: bool) -> void:
	music_muted = m
	apply()
	save_settings()

static func set_sfx_muted(m: bool) -> void:
	sfx_muted = m
	apply()
	save_settings()
