extends Node

const POOL_SIZE := 8

const SOUNDS := {
	"shoot": "res://assets/sfx/shoot.wav",
	"hit": "res://assets/sfx/hit.wav",
	"enemy_die": "res://assets/sfx/enemy_die.wav",
	"player_hurt": "res://assets/sfx/player_hurt.wav",
	"wave_clear": "res://assets/sfx/wave_clear.wav",
	"select": "res://assets/sfx/UI/select.wav",
	"accept": "res://assets/sfx/UI/accept.wav",
	"high_score": "res://assets/sfx/UI/high_score.wav",
	"score_tick": "res://assets/sfx/UI/score_tick.wav",
	"game_over": "res://assets/sfx/game_over.wav",
	"heal": "res://assets/sfx/heal.wav",
	"fall": "res://assets/sfx/death/fall.wav",
	"float": "res://assets/sfx/death/float.wav",
	"wake_up": "res://assets/sfx/wake_up.wav",
	"turn1": "res://assets/sfx/turn1.wav",
	"turn2": "res://assets/sfx/turn2.wav",
	"alert": "res://assets/sfx/alert.wav",
}

const TYPING_SOUNDS := [
	"res://assets/dialogue/talk_sounds/someone/blip_01.wav",
	"res://assets/dialogue/talk_sounds/someone/blip_02.wav",
	"res://assets/dialogue/talk_sounds/someone/blip_03.wav",
	"res://assets/dialogue/talk_sounds/someone/blip_04.wav",
	"res://assets/dialogue/talk_sounds/someone/blip_05.wav",
	"res://assets/dialogue/talk_sounds/someone/blip_06.wav",
]

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams: Dictionary = {}

var _typing_streams: Array[AudioStream] = []

func _ready() -> void:
	for path in SOUNDS.values():
		_streams[path] = load(path)
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.volume_db = -6.0
		player.bus = "SFX"
		add_child(player)
		_players.append(player)
	for path in TYPING_SOUNDS:
		var stream := load(path) as AudioStream
		if stream:
			_typing_streams.append(stream)

func play(sound_name: String) -> void:
	if not SOUNDS.has(sound_name):
		return
	var player := _players[_next]
	player.volume_db = -6.0
	player.pitch_scale = 1.0
	_next = (_next + 1) % POOL_SIZE
	player.stream = _streams[SOUNDS[sound_name]]
	player.play()

func play_typing() -> void:
	if _typing_streams.is_empty():
		return

	var player := _players[_next]
	player.volume_db = -12.0
	_next = (_next + 1) % POOL_SIZE

	player.stream = _typing_streams.pick_random()
	player.pitch_scale = randf_range(0.92, 1.08)
	player.play()

func play_shoot() -> void:
	play("shoot")


func play_hit() -> void:
	play("hit")


func play_enemy_die() -> void:
	play("enemy_die")


func play_player_hurt() -> void:
	play("player_hurt")


func play_wave_clear() -> void:
	play("wave_clear")


func play_select() -> void:
	play("select")
	
func play_accept() -> void:
	play("accept")
	
func play_high_score() -> void:
	play("high_score")
	
func play_score_tick() -> void:
	play("score_tick")

func play_game_over() -> void:
	play("game_over")

func play_heal() -> void:
	play("heal")
	
func play_fall() -> void:
	play("fall")
	
func play_float() -> void:
	play("float")

func play_wake_up() -> void:
	play("wake_up")
	
func play_turn(option:=1) -> void:
	if option == 1:
		play("turn1")
	else:
		play("turn2")
		
func play_alert() -> void:
	play("alert")
