extends Control

@onready var menu: MenuController = $Menu
@onready var settings_menu: MenuController = $SettingsMenu
@onready var music_label: Label = $SettingsMenu/MusicLabel
@onready var sfx_label: Label = $SettingsMenu/SfxLabel
@onready var music_mute_label: Label = $SettingsMenu/MusicMuteLabel
@onready var sfx_mute_label: Label = $SettingsMenu/SfxMuteLabel

var settings_open := false

func _ready() -> void:
	menu.option_selected.connect(_on_menu_option_selected)
	settings_menu.option_selected.connect(_on_settings_option_selected)
	settings_menu.set_active(false)
	_refresh_settings_labels()

func _on_menu_option_selected(index: int) -> void:
	match index:
		0:
			Game.resume_game()
		1:
			Game.start_game()
		2:
			Game.to_menu()
		3:
			Game.quit_game()
		4:
			_open_settings()

func _on_settings_option_selected(index: int) -> void:
	match index:
		2:
			Settings.set_music_muted(not Settings.music_muted)
			_refresh_settings_labels()
		3:
			Settings.set_sfx_muted(not Settings.sfx_muted)
			_refresh_settings_labels()
		4:
			_close_settings()

func _open_settings() -> void:
	settings_open = true
	_refresh_settings_labels()
	menu.hide()
	menu.set_active(false)
	settings_menu.show()
	settings_menu.set_active(true)
	settings_menu.update_selection()

func _close_settings() -> void:
	settings_open = false
	settings_menu.hide()
	settings_menu.set_active(false)
	menu.show()
	menu.set_active(true)
	menu.update_selection()

func _refresh_settings_labels() -> void:
	music_label.text = "Music: %d%%" % int(round(Settings.music_volume * 100.0))
	sfx_label.text = "SFX: %d%%" % int(round(Settings.sfx_volume * 100.0))
	music_mute_label.text = "Mute Music: %s" % ("On" if Settings.music_muted else "Off")
	sfx_mute_label.text = "Mute SFX: %s" % ("On" if Settings.sfx_muted else "Off")

func _input(event: InputEvent) -> void:
	if not settings_open:
		return
	if event.is_action_pressed("pause"):
		_close_settings()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_adjust_setting(-0.1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_adjust_setting(0.1)
		get_viewport().set_input_as_handled()

func _adjust_setting(delta: float) -> void:
	match settings_menu.selected_option:
		0:
			Settings.set_music_volume(clampf(Settings.music_volume + delta, 0.0, 1.0))
		1:
			Settings.set_sfx_volume(clampf(Settings.sfx_volume + delta, 0.0, 1.0))
			Sfx.play_select()
		2:
			if delta != 0.0:
				Settings.set_music_muted(not Settings.music_muted)
		3:
			if delta != 0.0:
				Settings.set_sfx_muted(not Settings.sfx_muted)
	_refresh_settings_labels()
