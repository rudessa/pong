class_name PongMatch
extends Node

enum ServeNotice { NONE, SERVE, PLAYER_POINT, BOT_POINT, PLAYER_ROUND, BOT_ROUND }

signal score_changed(points: Vector2i, wins: Vector2i)
signal notice_changed(notice: ServeNotice)
signal finished(player_won: bool)
signal bounced(hit_paddle: bool)

@export var player_speed := 1050.0
@export var paddle_width := 240.0
@export var puck_radius := 17.0
@export var serve_speed := 900.0
@export_range(0.0, 1.0) var serve_spread := 0.3
@export var speed_gain := 65.0
@export var speed_limit := 1600.0
@export var bounce_angle := 54.0
@export var serve_delay := 1.15
@export var points_per_round := 5
@export var wins_to_finish := 3

@onready var _levels: Array[PongBot] = [$Easy, $Normal, $Hard]

var _arena: ArenaView
var _bot: PongBot
var _field: Vector2
var _paddle_contacts: Vector2
var _endless := true
var _points := Vector2i.ZERO
var _wins := Vector2i.ZERO
var _player_x := 0.0
var _bot_x := 0.0
var _puck := Vector2.ZERO
var _velocity := Vector2.ZERO
var _serve_left := 0.0
var _serve_direction := 1.0
var _done := false
var _paused := false


func _ready() -> void:
	set_physics_process(false)


func start(arena: ArenaView, endless: bool, difficulty: int) -> void:
	_arena = arena
	_field = arena.projection.field_size
	_paddle_contacts = arena.paddle_contacts(paddle_width, puck_radius)
	_endless = endless
	_bot = _levels[difficulty]
	_points = Vector2i.ZERO
	_wins = Vector2i.ZERO
	_done = false
	_paused = false
	_player_x = _field.x * 0.5
	_bot_x = _player_x
	_bot.reset(_bot_x)
	_serve_direction = [-1.0, 1.0].pick_random()
	_reset_serve(ServeNotice.SERVE)
	score_changed.emit(_points, _wins)
	_render()
	set_physics_process(true)


func set_paused(paused: bool) -> void:
	_paused = paused
	set_physics_process(not _paused and not _done and is_instance_valid(_arena))


func _physics_process(delta: float) -> void:
	var half_width := paddle_width * 0.5
	var motion := Input.get_axis("move_left", "move_right")
	_player_x = clampf(_player_x + motion * player_speed * delta, half_width, _field.x - half_width)
	var bot_target := _bot.move(_bot_x, _puck, _velocity, _arena.projection, puck_radius, _paddle_contacts.x, delta)
	_bot_x = clampf(bot_target, half_width, _field.x - half_width)
	if _serve_left > 0.0:
		_serve_left -= delta
		if _serve_left <= 0.0:
			_velocity = Vector2(randf_range(-serve_spread, serve_spread), _serve_direction).normalized() * serve_speed
			notice_changed.emit(ServeNotice.NONE)
	else:
		_move_puck(delta, Vector2(puck_radius, _field.x - puck_radius))
	_render()


func _move_puck(delta: float, walls: Vector2) -> void:
	var next := _puck + _velocity * delta
	if _try_paddle_bounce(next, walls):
		return

	if next.x < walls.x or next.x > walls.y:
		next.x = walls.x + pingpong(next.x - walls.x, walls.y - walls.x)
		_velocity.x = -_velocity.x
		bounced.emit(false)

	_puck = next
	if _puck.y < 0.0 or _puck.y > _field.y:
		_award_point(_puck.y < 0.0)


func _try_paddle_bounce(next: Vector2, walls: Vector2) -> bool:
	var toward_player := _velocity.y > 0.0
	var paddle_y := _paddle_contacts.y if toward_player else _paddle_contacts.x

	var fraction := (paddle_y - _puck.y) / (next.y - _puck.y)
	if fraction < 0.0 or fraction > 1.0:
		return false

	var x := lerpf(_puck.x, next.x, fraction)
	var contact_x := walls.x + pingpong(x - walls.x, walls.y - walls.x)
	var paddle_x := _player_x if toward_player else _bot_x
	var paddle_depth := _field.y if toward_player else 0.0
	var projection := _arena.projection
	var screen_x := projection.court_point(Vector2(contact_x, paddle_y)).x
	var offset := projection.x_at_depth(screen_x, paddle_depth) - paddle_x
	var contact_radius := puck_radius * projection.scale_at(paddle_y) / projection.scale_at(paddle_depth)
	if absf(offset) > paddle_width * 0.5 + contact_radius:
		return false

	_puck = Vector2(contact_x, paddle_y)
	_bounce_from_paddle(offset, -1.0 if toward_player else 1.0)
	return true


func _bounce_from_paddle(offset: float, direction_y: float) -> void:
	var hit_position := clampf(offset / (paddle_width * 0.5), -1.0, 1.0)
	var angle := deg_to_rad(bounce_angle) * hit_position
	var speed := minf(_velocity.length() + speed_gain, speed_limit)
	_velocity = Vector2(sin(angle), cos(angle) * direction_y) * speed
	bounced.emit(true)


func _award_point(player_scored: bool) -> void:
	var notice := ServeNotice.PLAYER_POINT if player_scored else ServeNotice.BOT_POINT
	var side := 0 if player_scored else 1
	_points[side] += 1
	if not _endless and _points[side] >= points_per_round:
		_wins[side] += 1
		if _wins[side] >= wins_to_finish:
			_done = true
			set_physics_process(false)
			score_changed.emit(_points, _wins)
			notice_changed.emit(ServeNotice.NONE)
			finished.emit(player_scored)
			return
		_points = Vector2i.ZERO
		notice = ServeNotice.PLAYER_ROUND if player_scored else ServeNotice.BOT_ROUND

	score_changed.emit(_points, _wins)
	_serve_direction = 1.0 if player_scored else -1.0
	_reset_serve(notice)


func _reset_serve(notice: ServeNotice) -> void:
	_puck = _field * 0.5
	_velocity = Vector2.ZERO
	_serve_left = serve_delay
	notice_changed.emit(notice)


func _render() -> void:
	_arena.draw_match(_player_x, _bot_x, _puck, paddle_width, puck_radius)
