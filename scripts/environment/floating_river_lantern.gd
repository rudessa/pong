class_name FloatingRiverLantern
extends PathFollow2D

@export var speed_range := Vector2(8.0, 14.0)
@export var size_range := Vector2(1.1, 2.35)
@export_range(0.02, 0.25) var fade_fraction := 0.09
@export var shimmer_speed_range := Vector2(0.75, 1.3)

@onready var artwork: Node2D = $Artwork
@onready var animation: AnimationPlayer = $AnimationPlayer

var _speed: float


func _ready() -> void:
	set_process(false)


func launch(initial_fraction: float = 0.0) -> void:
	_speed = randf_range(speed_range.x, speed_range.y)
	progress_ratio = initial_fraction
	animation.play(&"shimmer", -1.0, randf_range(shimmer_speed_range.x, shimmer_speed_range.y))
	animation.seek(randf_range(0.0, animation.current_animation_length), true)
	_update_artwork()
	set_process(true)


func _process(delta: float) -> void:
	progress += _speed * delta
	if progress_ratio >= 1.0:
		queue_free()
		return
	_update_artwork()


func _update_artwork() -> void:
	var fraction := progress_ratio
	artwork.scale = Vector2.ONE * lerpf(size_range.x, size_range.y, fraction)
	artwork.modulate.a = smoothstep(0.0, fade_fraction, minf(fraction, 1.0 - fraction))
