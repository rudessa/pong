class_name PongAudio
extends Node

const SETTINGS_PATH := "user://audio.cfg"

@export_range(0, 100) var default_music := 55
@export_range(0, 100) var default_effects := 75

@onready var _music: AudioStreamPlayer = $Music
@onready var _paddle: AudioStreamPlayer = $Paddle
@onready var _wall: AudioStreamPlayer = $Wall

var _settings := ConfigFile.new()
var music_level: int
var effects_level: int


func _ready() -> void:
	_settings.load(SETTINGS_PATH)
	set_music(int(_settings.get_value("audio", "music", default_music)))
	set_effects(int(_settings.get_value("audio", "effects", default_effects)))
	_music.play()


func set_music(percent: int) -> void:
	music_level = clampi(percent, 0, 100)
	_set_bus("Music", music_level)


func set_effects(percent: int) -> void:
	effects_level = clampi(percent, 0, 100)
	_set_bus("Effects", effects_level)


func save() -> void:
	_settings.set_value("audio", "music", music_level)
	_settings.set_value("audio", "effects", effects_level)
	var result := _settings.save(SETTINGS_PATH)
	if result != OK:
		push_warning("Audio settings could not be saved: %s" % error_string(result))


func play_bounce(hit_paddle: bool) -> void:
	if hit_paddle:
		_paddle.play()
	else:
		_wall.play()


func _set_bus(bus: StringName, percent: int) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, percent == 0)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(percent / 100.0, 0.001)))
