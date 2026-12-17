class_name MatchHUD
extends Control

signal pause_requested
signal resume_requested
signal replay_requested
signal menu_requested

@export_group("Score")
@export var points_format: String
@export var rounds_format: String

@export_group("Notices")
@export var serve_text: String
@export var player_point_text: String
@export var bot_point_text: String
@export var player_round_text: String
@export var bot_round_text: String

@export_group("Overlay")
@export var pause_text: String
@export var victory_text: String
@export var defeat_text: String

@onready var _points: Label = %Points
@onready var _rounds: Label = %Rounds
@onready var _banner: Label = %Banner
@onready var _overlay: CenterContainer = %Overlay


func begin(endless: bool) -> void:
	show()
	_rounds.visible = not endless
	close_overlay()
	%Pause.release_focus()


func update_score(points: Vector2i, wins: Vector2i) -> void:
	_points.text = points_format % [points.x, points.y]
	_rounds.text = rounds_format % [wins.x, wins.y]


func show_notice(notice: PongMatch.ServeNotice) -> void:
	match notice:
		PongMatch.ServeNotice.NONE:
			_banner.hide()
			return
		PongMatch.ServeNotice.SERVE:
			_banner.text = serve_text
		PongMatch.ServeNotice.PLAYER_POINT:
			_banner.text = player_point_text
		PongMatch.ServeNotice.BOT_POINT:
			_banner.text = bot_point_text
		PongMatch.ServeNotice.PLAYER_ROUND:
			_banner.text = player_round_text
		PongMatch.ServeNotice.BOT_ROUND:
			_banner.text = bot_round_text
	_banner.show()


func show_pause() -> void:
	%OverlayTitle.text = pause_text
	%Continue.show()
	%Replay.hide()
	_overlay.show()
	%Continue.grab_focus()


func show_result(player_won: bool) -> void:
	%OverlayTitle.text = victory_text if player_won else defeat_text
	%Continue.hide()
	%Replay.show()
	_overlay.show()
	%Replay.grab_focus()


func close_overlay() -> void:
	_overlay.hide()


func _on_pause_pressed() -> void:
	pause_requested.emit()


func _on_continue_pressed() -> void:
	resume_requested.emit()


func _on_replay_pressed() -> void:
	replay_requested.emit()


func _on_menu_pressed() -> void:
	menu_requested.emit()
