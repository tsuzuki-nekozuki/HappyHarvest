class_name BoardRenderer
extends Node2D

@export var settings: GameSettings

# Board objects
var rules := BoardRules.new()

var board_data: Array = []
var cursor_position := Vector2i.ZERO

# Animation
var animated_fruits: Array[Dictionary] = []

func update_board(
		new_board: Array,
		new_cursor_position: Vector2i,
		new_animated_fruits: Array[Dictionary]
	) -> void:
	board_data = new_board
	cursor_position = new_cursor_position
	animated_fruits = new_animated_fruits
	queue_redraw()

# Board
func _draw() -> void:
	# Draw cell backgrounds and boundaries.
	for x in range(BoardRules.COLUMNS):
		for y in range(BoardRules.ROWS):
			# Start from bottom left
			var screen_x = settings.board_origin.x + x * settings.cell_size
			var screen_y = settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size

			var position = Vector2(screen_x, screen_y)
			var size = Vector2(settings.cell_size, settings.cell_size)

			# Fill background
			draw_rect(Rect2(position, size), settings.background_color)
			# Draw boundaries
			draw_rect(Rect2(position, size), settings.border_color, false, 2.0)

	# Draw fruits.
	if animated_fruits.is_empty():
		draw_board_fruits()
	else:
		draw_animated_fruits()

	# Draw the cursor.
	var cursor_screen_x = settings.board_origin.x + cursor_position.x * settings.cell_size
	var cursor_screen_y = settings.board_origin.y + (BoardRules.ROWS - 1 - cursor_position.y) * settings.cell_size

	var cursor_rect = Rect2(
		Vector2(cursor_screen_x, cursor_screen_y),
		Vector2(settings.cell_size, settings.cell_size)
	)

	draw_rect(cursor_rect, settings.cursor_color, false, 4.0)

func draw_board_fruits() -> void:
	for x in range(BoardRules.COLUMNS):
		for y in range(BoardRules.ROWS):
			var fruit_type = board_data[x][y]

			if fruit_type == BoardRules.EMPTY:
				continue

			if 1:
				var texture: Texture2D = settings.fruit_textures[fruit_type]
				var position = Vector2(
					settings.board_origin.x + x * settings.cell_size,
					settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size
				)
				var size = Vector2(settings.cell_size, settings.cell_size)
				draw_texture_rect(
					texture,
					Rect2(position, size),
					false
				)
			else:
				var center = Vector2(
					settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
					settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size + settings.cell_size / 2.0
				)
				draw_circle(
					center,
					settings.cell_size * settings.fruit_radius_ratio,
					settings.fruit_colors[fruit_type]
				)

func draw_animated_fruits() -> void:
	# Animated drawing.
	for fruit in animated_fruits:
		if 1:
			var texture: Texture2D = settings.fruit_textures[fruit["type"]]
			var trans = - Vector2(
					settings.cell_size / 2.0,
					settings.cell_size / 2.0
				)
			var position = fruit["position"] + trans
			var size = Vector2(settings.cell_size, settings.cell_size)
			draw_texture_rect(
				texture,
				Rect2(position, size),
				false
			)
		else:
			draw_circle(
				fruit["position"],
				settings.cell_size * settings.fruit_radius_ratio,
				settings.fruit_colors[fruit["type"]]
			)
