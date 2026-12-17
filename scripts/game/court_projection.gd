class_name CourtProjection
extends Node2D

@export var field_size := Vector2(1000, 1800)
@onready var _far_left: Marker2D = $FarLeft
@onready var _far_right: Marker2D = $FarRight
@onready var _near_left: Marker2D = $NearLeft
@onready var _near_right: Marker2D = $NearRight


func court_point(point: Vector2) -> Vector2:
	var depth := point.y / field_size.y
	var far_width := _far_right.position.x - _far_left.position.x
	var near_width := _near_right.position.x - _near_left.position.x

	var screen_depth := depth * far_width / lerpf(near_width, far_width, depth)
	var left := _far_left.position.lerp(_near_left.position, screen_depth)
	var right := _far_right.position.lerp(_near_right.position, screen_depth)
	return left.lerp(right, point.x / field_size.x)


func scale_at(depth: float) -> float:
	var left := court_point(Vector2(0, depth))
	var right := court_point(Vector2(field_size.x, depth))
	return (right.x - left.x) / field_size.x


func depth_for_edge(edge_y: float, edge_offset: float) -> float:
	var far_scale := scale_at(0.0)
	var near_scale := scale_at(field_size.y)

	var far_edge := _far_left.position.y + edge_offset * far_scale
	var near_edge := _near_left.position.y + edge_offset * near_scale
	var screen_depth := inverse_lerp(far_edge, near_edge, edge_y)
	return field_size.y * screen_depth * near_scale / lerpf(far_scale, near_scale, screen_depth)


func x_at_depth(screen_x: float, depth: float) -> float:
	return (screen_x - court_point(Vector2(0, depth)).x) / scale_at(depth)
