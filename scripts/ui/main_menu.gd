class_name PongMenu
extends Control

signal play_requested(endless: bool, difficulty: int)
signal music_changed(percent: int)
signal effects_changed(percent: int)
signal audio_closed

@export_group("Text")
@export var endless_help: String
@export var round_help_format: String
@export var volume_format: String

@onready var _home: VBoxContainer = %Home
@onready var _setup: VBoxContainer = %Setup
@onready var _sound: VBoxContainer = %Sound
@onready var _mode: OptionButton = %Mode
@onready var _difficulty: OptionButton = %Difficulty
@onready var _music: HSlider = %Music
@onready var _effects: HSlider = %Effects

var _points_per_round: int


func open() -> void:
	show()
	_show_page(_home, %Play)


func set_audio_values(music: int, effects: int) -> void:
	_music.set_value_no_signal(music)
	_effects.set_value_no_signal(effects)
	%MusicValue.text = volume_format % music
	%EffectsValue.text = volume_format % effects


func set_round_rules(points_per_round: int) -> void:
	_points_per_round = points_per_round
	_update_setup()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("ui_cancel"):
		return
	if _sound.visible:
		_close_audio()
	elif _setup.visible:
		open()
	else:
		return
	get_viewport().set_input_as_handled()


func _show_page(page: VBoxContainer, first_control: Control) -> void:
	_home.visible = page == _home
	_setup.visible = page == _setup
	_sound.visible = page == _sound
	first_control.grab_focus()


func _show_setup() -> void:
	_show_page(_setup, _mode)


func _start() -> void:
	if not _can_start():
		return
	hide()
	play_requested.emit(_mode.selected == 0, _difficulty.selected)


func _can_start() -> bool:
	return _mode.selected >= 0 and _difficulty.selected >= 0


func _update_setup(_index: int = -1) -> void:
	%Start.disabled = not _can_start()
	match _mode.selected:
		-1:
			%ModeHelp.text = ""
		0:
			%ModeHelp.text = endless_help
		_:
			%ModeHelp.text = round_help_format % _points_per_round


func _show_audio() -> void:
	_show_page(_sound, _music)


func _close_audio() -> void:
	audio_closed.emit()
	open()


func _quit_game() -> void:
	get_tree().quit()


func _music_changed(value: float) -> void:
	%MusicValue.text = volume_format % int(value)
	music_changed.emit(int(value))


func _effects_changed(value: float) -> void:
	%EffectsValue.text = volume_format % int(value)
	effects_changed.emit(int(value))
