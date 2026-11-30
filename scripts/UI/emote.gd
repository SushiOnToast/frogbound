
extends Sprite2D

const EMOTE_MAP = {
	"sleepy": "res://assets/dialogue/emotes/sleepy.png",
	"shocked": "res://assets/dialogue/emotes/shock.png",
	"dreamy": "res://assets/dialogue/emotes/dreamy.png",
	"angry": "res://assets/dialogue/emotes/angry.png",
	"dead": "res://assets/dialogue/emotes/dead.png",
}

var home_position: Vector2
var current_emote := "none"
var elapsed := 0.0

var shake_offsets = [3, -3, 2, -2, 1, -1, 0]
var shake_index := 0
var shake_timer := 0.0
const SHAKE_INTERVAL := 0.05

const DEAD_EMOTE_DURATION := 1.2

func _ready():
	add_to_group("emotes")
	home_position = position
	set_emote()

func _process(delta: float):
	elapsed += delta * 1.25

	match current_emote:
		"sleepy":
			position.y = home_position.y - round((sin(elapsed * 3.0) + 1.0) / 2.0)
		
		"dreamy":
			position.y = home_position.y - round((sin(elapsed * 3.0) + 1.0) / 2.0)
		
		"angry":
			position.x = home_position.x + round(sin(elapsed * 10.0))
			position.y = home_position.y
		
		"dead":
			position.y = home_position.y - elapsed * 12.0
			position.x = home_position.x + sin(elapsed * 5.0) * 2.0
			modulate.a = clampf(1.0 - elapsed / 1.2, 0.0, 1.0)
		
		"shocked":
			if shake_index < shake_offsets.size():
				shake_timer += delta
				
				# cycles through offsets to make a decreasing shake
				if shake_timer >= SHAKE_INTERVAL:
					shake_timer = 0.0
					position.x = home_position.x + shake_offsets[shake_index]
					shake_index += 1

func set_emote(emote = "none", time = -1) -> void:
	current_emote = emote
	elapsed = 0.0
	shake_index = 0
	shake_timer = 0.0
	position = home_position
	modulate.a = 1.0

	texture = null if emote == "none" else load(EMOTE_MAP[emote])

	if emote == "dead":
		await get_tree().create_timer(DEAD_EMOTE_DURATION).timeout

		if current_emote == emote:
			set_emote("none")

	elif time > 0:
		await get_tree().create_timer(time).timeout

		if current_emote == emote:
			set_emote()
