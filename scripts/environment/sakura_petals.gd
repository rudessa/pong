extends Marker2D

@export var leaf_scene: PackedScene
@export_range(0.0, 300.0, 1.0, "or_greater") var spawn_radius := 100.0
@export var court_landing_zone: ReferenceRect
@export var bank_landing_zone: ReferenceRect
@export_range(0.0, 1.0) var court_chance := 0.65
@export var spawn_delay_range := Vector2(1.35, 2.45)
@export_range(0, 12) var initial_leaves := 3

@onready var timer: Timer = $SpawnTimer


func _ready() -> void:
	if court_landing_zone == null or bank_landing_zone == null:
		push_warning("Assign both petal landing zones in the arena.")
		return
	for _index in initial_leaves:
		_spawn_leaf(randf())
	timer.start(randf_range(spawn_delay_range.x, spawn_delay_range.y))


func _on_spawn_timer_timeout() -> void:
	_spawn_leaf()
	timer.start(randf_range(spawn_delay_range.x, spawn_delay_range.y))


func _spawn_leaf(initial_fraction: float = 0.0) -> void:
	var leaf := leaf_scene.instantiate() as FallingSakuraLeaf
	var angle := randf() * TAU
	# The square root spreads points evenly across the circle.
	var distance := sqrt(randf()) * spawn_radius
	var start := Vector2.from_angle(angle) * distance
	var zone := court_landing_zone if randf() < court_chance else bank_landing_zone
	var point_in_zone := Vector2(randf(), randf()) * zone.size
	var landing := to_local(zone.get_global_transform() * point_in_zone)
	add_child(leaf)
	leaf.launch(start, landing, initial_fraction)
