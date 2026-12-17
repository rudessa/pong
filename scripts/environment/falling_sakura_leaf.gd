class_name FallingSakuraLeaf
extends Node2D

@export var variants: Array[Texture2D]
@export var flight_time_range := Vector2(6.2, 9.0)
@export var size_range := Vector2(0.8, 1.45)
@export var flutter_speed_range := Vector2(0.72, 1.30)
@export var settling_speed_range := Vector2(0.8, 1.25)
@export_range(1.0, 2.0) var fall_easing := 1.22

@onready var pivot: Node2D = $Pivot
@onready var silhouette: Sprite2D = $Pivot/Silhouette
@onready var animation: AnimationPlayer = $AnimationPlayer

var _origin: Vector2
var _landing: Vector2
var _duration: float
var _elapsed: float


func _ready() -> void:
	set_process(false)


func launch(origin: Vector2, landing: Vector2, initial_fraction: float = 0.0) -> void:
	_origin = origin
	_landing = landing
	_duration = randf_range(flight_time_range.x, flight_time_range.y)
	_elapsed = initial_fraction * _duration
	scale = Vector2.ONE * randf_range(size_range.x, size_range.y)
	silhouette.texture = variants.pick_random()
	silhouette.rotation = randf_range(-PI, PI)
	animation.play(&"flutter", -1.0, randf_range(flutter_speed_range.x, flutter_speed_range.y))
	animation.seek(randf_range(0.0, animation.current_animation_length), true)
	_update_position(initial_fraction)
	set_process(true)


func _process(delta: float) -> void:
	_elapsed = minf(_elapsed + delta, _duration)
	var fraction := _elapsed / _duration
	_update_position(fraction)
	if fraction >= 1.0:
		_settle()


func _update_position(fraction: float) -> void:
	var descent := ease(fraction, fall_easing)
	position = Vector2(lerpf(_origin.x, _landing.x, fraction),
		lerpf(_origin.y, _landing.y, descent))


func _settle() -> void:
	position = _landing + pivot.position * scale
	set_process(false)
	animation.play(&"settle", 0.0, randf_range(settling_speed_range.x, settling_speed_range.y))
	animation.advance(0.0)


func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"settle":
		queue_free()
