extends Node2D

@onready var player: CharacterBody2D = $"../Player"

var enemies = []

func _ready() -> void:
	enemies = get_children()
	
	for enemy in enemies:
		enemy.cutscene_freeze = true
		enemy.player = player
