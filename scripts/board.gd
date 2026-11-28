
extends Node2D

# Board size
const COLUMNS := 8
const ROWS := 10

# One cell size
const CELL_SIZE := 72

# Top left position on the board
const BOARD_ORIGIN := Vector2(72, 120)

const FRUIT_COLORS := [
	Color("#E74C3C"), # Apple
	Color("#F39C12"), # Orange
	Color("#8E44AD"), # Grape
	Color("#EC407A"), # Strawberry
	Color("#27AE60"), # Watermelon
	Color("#A8C94A")  # Pear
]

# Fruit types
# 0: Apple
# 1: Orange
# 2: Grape
# 3: Strawberry
# 4: Watermelon
# 5: Pear
const FRUIT_TYPES := 6

# Board data
# board[x][y] 
var board: Array = []

# Cursor position
var cursor_position := Vector2i(0, 0)

func _ready() -> void:
	randomize()
	initialize_board()
	queue_redraw()


# Initialize board
func initialize_board() -> void:
	board.clear()

	for x in range(COLUMNS):
		var column: Array = []

		for y in range(ROWS):
			var fruit_type = randi_range(0, FRUIT_TYPES - 1)
			column.append(fruit_type)

		board.append(column)


# Get board data
func get_fruit(x: int, y: int) -> int:
	return board[x][y]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		var moved := false

		if event.keycode == KEY_Q:
			cursor_position.x -= 1
			cursor_position.y += 1
			moved = true
		elif event.keycode == KEY_W:
			cursor_position.y += 1
			moved = true
		elif event.keycode == KEY_E:
			cursor_position.x += 1
			cursor_position.y += 1
			moved = true
		elif event.keycode == KEY_A:
			cursor_position.x -= 1
			moved = true
		elif event.keycode == KEY_D:
			cursor_position.x += 1
			moved = true
		elif event.keycode == KEY_Z:
			cursor_position.x -= 1
			cursor_position.y -= 1
			moved = true
		elif event.keycode == KEY_X:
			cursor_position.y -= 1
			moved = true
		elif event.keycode == KEY_C:
			cursor_position.x += 1
			cursor_position.y -= 1
			moved = true

		if moved:
			cursor_position.x = wrapi(cursor_position.x, 0, COLUMNS)
			cursor_position.y = wrapi(cursor_position.y, 0, ROWS)
			queue_redraw()
			print(cursor_position)


# Board
func _draw() -> void:
	for x in range(COLUMNS):
		for y in range(ROWS):

			# Start from bottom left
			var screen_x = BOARD_ORIGIN.x + x * CELL_SIZE
			var screen_y = BOARD_ORIGIN.y + (ROWS - 1 - y) * CELL_SIZE

			var position = Vector2(screen_x, screen_y)

			# Fill background
			draw_rect(
				Rect2(position, Vector2(CELL_SIZE, CELL_SIZE)),
				Color("#31543D")
			)

			# Draw boundaries
			draw_rect(
				Rect2(position, Vector2(CELL_SIZE, CELL_SIZE)),
				Color("#73916E"),
				false,
				2.0
			)

			# Get ball color
			var fruit_type = board[x][y]
			var fruit_color = FRUIT_COLORS[fruit_type]

			# Draw balls
			var center = position + Vector2(
				CELL_SIZE / 2.0,
				CELL_SIZE / 2.0
			)
			draw_circle(
				center,
				CELL_SIZE * 0.32,
				fruit_color
			)
			
	# Draw the cursor
	var cursor_screen_x = BOARD_ORIGIN.x + cursor_position.x * CELL_SIZE
	var cursor_screen_y = BOARD_ORIGIN.y + (ROWS - 1 - cursor_position.y) * CELL_SIZE

	var cursor_rect = Rect2(
		Vector2(cursor_screen_x, cursor_screen_y),
		Vector2(CELL_SIZE, CELL_SIZE)
	)

	draw_rect(cursor_rect, Color.YELLOW, false, 4.0)
