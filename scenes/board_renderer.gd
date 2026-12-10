class_name BoardRenderer
extends Node2D

var board_data: Array = []
var cursor_position := Vector2i.ZERO

# Board size
const COLUMNS := 8
const ROWS := 10

# One cell size
const CELL_SIZE := 72

# Top left position on the board
const BOARD_ORIGIN := Vector2(72, 120)

# Fruit types
const FRUIT_TYPES := 6
const EMPTY := -1
const FRUIT_COLORS := [
	Color("#E74C3C"), # Apple
	Color("#F39C12"), # Orange
	Color("#8E44AD"), # Grape
	Color("#EC407A"), # Strawberry
	Color("#27AE60"), # Watermelon
	Color("#A8C94A")  # Pear
]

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
	for x in range(COLUMNS):
		for y in range(ROWS):
			# Start from bottom left
			var screen_x = BOARD_ORIGIN.x + x * CELL_SIZE
			var screen_y = BOARD_ORIGIN.y + (ROWS - 1 - y) * CELL_SIZE

			var position = Vector2(screen_x, screen_y)
			var size = Vector2(CELL_SIZE, CELL_SIZE)

			# Fill background
			draw_rect(Rect2(position, size), Color("#31543D"))
			# Draw boundaries
			draw_rect(Rect2(position, size), Color("#73916E"), false, 2.0)

	# Draw fruits.
	if animated_fruits.is_empty():
		draw_board_fruits()
	else:
		draw_animated_fruits()

	# Draw the cursor.
	var cursor_screen_x = BOARD_ORIGIN.x + cursor_position.x * CELL_SIZE
	var cursor_screen_y = BOARD_ORIGIN.y + (ROWS - 1 - cursor_position.y) * CELL_SIZE

	var cursor_rect = Rect2(
		Vector2(cursor_screen_x, cursor_screen_y),
		Vector2(CELL_SIZE, CELL_SIZE)
	)

	draw_rect(cursor_rect, Color.YELLOW, false, 4.0)

func draw_board_fruits() -> void:
	for x in range(COLUMNS):
		for y in range(ROWS):
			var fruit_type = board_data[x][y]

			if fruit_type == EMPTY:
				continue

			var center = Vector2(
				BOARD_ORIGIN.x + x * CELL_SIZE + CELL_SIZE / 2.0,
				BOARD_ORIGIN.y + (ROWS - 1 - y) * CELL_SIZE + CELL_SIZE / 2.0
			)

			draw_circle(
				center,
				CELL_SIZE * 0.32,
				FRUIT_COLORS[fruit_type]
			)

func draw_animated_fruits() -> void:
	# Animated drawing.
	for fruit in animated_fruits:
		draw_circle(
			fruit["position"],
			CELL_SIZE * 0.32,
			FRUIT_COLORS[fruit["type"]]
		)
