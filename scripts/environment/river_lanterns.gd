extends Node2D

@export var lantern_scene: PackedScene
@export var spawn_delay_range := Vector2(2.4, 4.1)
@export_range(0, 6) var initial_lanterns_per_current := 2

@onready var timer: Timer = $SpawnTimer
@onready var currents: Array[Node] = $Currents.get_children()


func _ready() -> void:
	for current in currents:
		for index in initial_lanterns_per_current:
			# Place each initial lantern halfway through its section of the river.
			var start := (index + 0.5) / initial_lanterns_per_current
			_launch_lantern(current, start)
	timer.start(randf_range(spawn_delay_range.x, spawn_delay_range.y))


func _on_spawn_timer_timeout() -> void:
	_launch_lantern(currents.pick_random())
	timer.start(randf_range(spawn_delay_range.x, spawn_delay_range.y))


func _launch_lantern(current: Path2D, initial_fraction: float = 0.0) -> void:
	var lantern := lantern_scene.instantiate() as FloatingRiverLantern
	current.add_child(lantern)
	lantern.launch(initial_fraction)
