
class_name BoardAnimation
extends Node

signal frame_updated(animated_fruits: Array[Dictionary])
signal animation_finished
signal juice_frame_updated(particles: Array[Dictionary])
signal juice_animation_finished
signal clear_count_alpha_updated(alpha: float)

var fall_animations: Array[Dictionary] = []
var fall_progress := 0.0

var juice_particles: Array[Dictionary] = []
var juice_progress := 0.0

func move_fruits(
	animations: Array[Dictionary],
	duration: float = 0.3
) -> void:
	fall_animations = animations.duplicate(true)
	fall_progress = 0.0

	if fall_animations.is_empty():
		frame_updated.emit([])
		animation_finished.emit()
		return

	set_fall_progress(0.0)

	var tween := create_tween()
	tween.tween_method(
		set_fall_progress,
		0.0,
		1.0,
		duration
	)
	tween.finished.connect(_on_fall_animation_finished)


func set_fall_progress(progress: float) -> void:
	fall_progress = progress

	var current_fruits: Array[Dictionary] = []

	for item in fall_animations:
		var current_position: Vector2 = item["from"].lerp(
			item["to"],
			fall_progress
		)

		current_fruits.append({
			"type": item["type"],
			"position": current_position
		})

	frame_updated.emit(current_fruits)


func _on_fall_animation_finished() -> void:
	fall_animations.clear()
	fall_progress = 0.0

	frame_updated.emit([] as Array[Dictionary])
	animation_finished.emit()

func create_juice_particles(
	fruit_positions: Array[Vector2],
	juice_color: Color
) -> Array[Dictionary]:
	var particles: Array[Dictionary] = []

	for position in fruit_positions:
		var particle_count := randi_range(4, 6)

		for i in range(particle_count):
			var angle := randf_range(0.0, TAU)
			var distance := randf_range(12.0, 32.0)

			var destination := position + Vector2.from_angle(angle) * distance

			particles.append({
				"from": position,
				"to": destination,
				"color": juice_color,
				"size": randf_range(8.0, 12.0)
			})

	return particles

func splash_juice(
		particles: Array[Dictionary],
		duration: float = 0.35
	) -> void:
	juice_particles = particles.duplicate(true)
	juice_progress = 0.0

	if juice_particles.is_empty():
		juice_frame_updated.emit([])
		juice_animation_finished.emit()
		return

	set_juice_progress(0.0)
	var tween := create_tween()
	tween.tween_method(
		set_juice_progress,
		0.0,
		1.0,
		duration
	)
	tween.finished.connect(_on_juice_animation_finished)

func set_juice_progress(progress: float) -> void:
	juice_progress = progress

	var current_particles: Array[Dictionary] = []

	for item in juice_particles:
		var current_position: Vector2 = item["from"].lerp(
			item["to"],
			juice_progress
		)

		current_particles.append({
			"position": current_position,
			"color": item["color"],
			"size": item["size"] * (1.0 - juice_progress)
		})

	juice_frame_updated.emit(current_particles)
	clear_count_alpha_updated.emit(1.0 - juice_progress)

func _on_juice_animation_finished() -> void:
	juice_particles.clear()
	juice_progress = 0.0

	juice_frame_updated.emit([] as Array[Dictionary])
	juice_animation_finished.emit()
