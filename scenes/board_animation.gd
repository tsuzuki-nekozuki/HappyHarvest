
class_name BoardAnimation
extends Node

signal frame_updated(animated_fruits: Array[Dictionary])
signal animation_finished

var fall_animations: Array[Dictionary] = []
var fall_progress := 0.0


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

	frame_updated.emit([])
	animation_finished.emit()
