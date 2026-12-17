extends Node

@onready var _arena: ArenaView = $Arena
@onready var _match: PongMatch = $Match
@onready var _audio: PongAudio = $Audio
@onready var _menu: PongMenu = $Interface/MainMenu
@onready var _hud: MatchHUD = $Interface/MatchHUD

var _endless := true
var _difficulty := 1
var _paused := false
var _finished := false


func _ready() -> void:
	_menu.set_audio_values(_audio.music_level, _audio.effects_level)
	_menu.set_round_rules(_match.points_per_round)
	_open_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		_audio.save()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel") or not _hud.visible:
		return
	get_viewport().set_input_as_handled()
	if _finished:
		_open_menu()
	elif _paused:
		_resume()
	else:
		_pause()


func _start_match(endless: bool, difficulty: int) -> void:
	_endless = endless
	_difficulty = difficulty
	_paused = false
	_finished = false
	_arena.show_puck(true)
	_hud.begin(endless)
	_match.start(_arena, endless, difficulty)


func _pause() -> void:
	if _finished or _paused:
		return
	_paused = true
	_match.set_paused(true)
	_hud.show_pause()


func _resume() -> void:
	_paused = false
	_hud.close_overlay()
	_match.set_paused(false)


func _show_result(player_won: bool) -> void:
	_finished = true
	_hud.show_result(player_won)


func _replay() -> void:
	_start_match(_endless, _difficulty)


func _open_menu() -> void:
	_match.set_paused(true)
	_arena.show_puck(false)
	_hud.hide()
	_menu.open()
