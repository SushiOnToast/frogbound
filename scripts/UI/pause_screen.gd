extends Control

@onready var menu: MenuController = $Menu

func _ready() -> void:
	menu.option_selected.connect(_on_menu_option_selected)

func _on_menu_option_selected(index: int) -> void:
	match index:
		0:
			Game.resume_game()

		1:
			Game.start_game()

		2:
			Game.to_menu()
		
		3:
			get_tree().quit()
