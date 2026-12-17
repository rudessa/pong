class_name PongBot
extends Node

@export var movement_speed := 640.0
@export var reaction_time := 0.21
@export var aim_error := 105.0
@export_range(0.0, 1.0) var tracking_depth := 0.38
@export_range(0.0, 1.0) var prediction := 1.0

var _reaction_left := 0.0
var _target_x := 0.0
var _tracking := false
var _shot_error := 0.0


func reset(center_x: float) -> void:
	_target_x = center_x
	_reaction_left = reaction_time
	_tracking = false


func move(current_x: float, puck: Vector2, velocity: Vector2, court: CourtProjection,
		radius: float, contact_depth: float, delta: float) -> float:
	_reaction_left -= delta
	if _reaction_left <= 0.0:
		_reaction_left = reaction_time
		_target_x = court.field_size.x * 0.5
		var incoming := velocity.y < 0.0 and puck.y <= court.field_size.y * tracking_depth
		if incoming:
			if not _tracking:
				_shot_error = randf_range(-aim_error, aim_error)
			_target_x = _predict_target(puck, velocity, court, radius, contact_depth)
		_tracking = incoming
	return move_toward(current_x, _target_x, movement_speed * delta)


func _predict_target(puck: Vector2, velocity: Vector2, court: CourtProjection,
		radius: float, contact_depth: float) -> float:
	var time_to_paddle := maxf(0.0, (contact_depth - puck.y) / velocity.y)
	var predicted_x := puck.x + velocity.x * time_to_paddle * prediction
	var reflected_x := radius + pingpong(predicted_x - radius, court.field_size.x - 2.0 * radius)
	var screen_x := court.court_point(Vector2(reflected_x, contact_depth)).x
	return court.x_at_depth(screen_x, 0.0) + _shot_error
