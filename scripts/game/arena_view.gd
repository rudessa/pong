class_name ArenaView
extends Node2D

@export var contact_clearance := 2.0

@onready var projection: CourtProjection = $Art/Court
@onready var _player: Sprite2D = $Art/Props/PlayerPaddle
@onready var _bot: Sprite2D = $Art/Props/OpponentPaddle
@onready var _puck: Node2D = $Art/Props/Puck
@onready var _puck_body: Sprite2D = $Art/Props/Puck/Body
@onready var _puck_texture_width := _puck_body.texture.get_width() * _puck_body.scale.x
@onready var _far_puck_edge: Marker2D = $Art/Props/Puck/Body/FarEdge
@onready var _near_puck_edge: Marker2D = $Art/Props/Puck/Body/NearEdge


func show_puck(active: bool) -> void:
	_puck.visible = active


func draw_match(player_x: float, bot_x: float, puck: Vector2, paddle_width: float, puck_radius: float) -> void:
	_place_paddle(_player, Vector2(player_x, projection.field_size.y), paddle_width)
	_place_paddle(_bot, Vector2(bot_x, 0), paddle_width)
	_puck.position = projection.position + projection.court_point(puck).round()
	var screen_width := puck_radius * 2.0 * projection.scale_at(puck.y)
	_puck.scale = Vector2.ONE * (screen_width / _puck_texture_width)


func paddle_contacts(paddle_width: float, puck_radius: float) -> Vector2:
	var far_face := _paddle_face_y(_bot, 0.0, paddle_width) + contact_clearance
	var near_face := _paddle_face_y(_player, projection.field_size.y, paddle_width) - contact_clearance
	var puck_scale := 2.0 * puck_radius / _puck_texture_width * _puck_body.scale.y
	return Vector2(
		projection.depth_for_edge(far_face, _far_puck_edge.position.y * puck_scale),
		projection.depth_for_edge(near_face, _near_puck_edge.position.y * puck_scale)
	)


func _paddle_face_y(sprite: Sprite2D, depth: float, width: float) -> float:
	var edge: Marker2D = sprite.get_node("ContactEdge")
	var size := width * projection.scale_at(depth) / sprite.texture.get_width()
	return projection.court_point(Vector2(0.0, depth)).y + edge.position.y * size


func _place_paddle(sprite: Sprite2D, point: Vector2, width: float) -> void:
	sprite.position = projection.position + projection.court_point(point).round()
	sprite.scale = Vector2.ONE * (width * projection.scale_at(point.y) / sprite.texture.get_width())
