extends Control

@onready var frog_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var menu_controller: MenuController = $Menu

func _ready() -> void:
	MusicManager.play_menu_music()
	_center_frog()
	get_viewport().size_changed.connect(_center_frog)
	menu_controller.option_selected.connect(_on_menu_option_selected)


func _center_frog() -> void:
	var size := get_viewport_rect().size
	frog_sprite.position = Vector2(size.x * 0.5, size.y * 0.37)

func _on_menu_option_selected(index: int) -> void:
	match index:
		0:
			Game.start_game()
		1:
			Game.quit_game()
