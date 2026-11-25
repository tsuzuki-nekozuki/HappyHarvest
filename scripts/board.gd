
extends Node2D

# Board size
const COLUMNS := 8
const ROWS := 10

# One cell size
const CELL_SIZE := 72

# Top left position on the board
const BOARD_ORIGIN := Vector2(72, 120)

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
		if event.keycode == KEY_RIGHT:
			cursor_position.x += 1
		elif event.keycode == KEY_LEFT:
			cursor_position.x -= 1
		elif event.keycode == KEY_UP:
			cursor_position.y += 1
		elif event.keycode == KEY_DOWN:
			cursor_position.y -= 1

		print(cursor_position)
