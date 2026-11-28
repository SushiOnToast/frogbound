extends Node2D

func _ready() -> void:
	var enemies = get_children()
	
	for enemy in enemies:
		enemy.cutscene_freeze = true
