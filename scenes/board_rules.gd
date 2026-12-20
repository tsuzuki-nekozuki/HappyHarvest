class_name BoardRules
extends RefCounted

# Board size
const COLUMNS := 8
const ROWS := 10

# Fruit types
const FRUIT_TYPES := 6
const EMPTY := -1

# Neighboring vectors
const DIRECTIONS := [
	Vector2i(-1, 1),
	Vector2i(0, 1),
	Vector2i(1, 1),
	Vector2i(-1, 0),
	Vector2i(1, 0),
	Vector2i(-1, -1),
	Vector2i(0, -1),
	Vector2i(1, -1)
]

# Detect and count connection, then clear 
func clear_connected(
		board_data: Array,
		position: Vector2i,
		target_type: int
	) -> int:
	# Check board boundaries
	if position.x < 0 or position.x >= COLUMNS:
		return 0

	if position.y < 0 or position.y >= ROWS:
		return 0

	# Check fruit type
	if board_data[position.x][position.y] != target_type:
		return 0

	# Clear the current cell
	board_data[position.x][position.y] = EMPTY
	# Counter
	var cleared_count := 1

	# Recursively check all 8 directions
	for direction in DIRECTIONS:
		var neighbor = position + direction
		cleared_count += clear_connected(
				board_data,
				neighbor,
				target_type
			)

	return cleared_count

# Get all connected fruits without modifying the board.
func get_connected_positions(
		board_data: Array,
		position: Vector2i,
		target_type: int
	) -> Array[Vector2i]:

	var positions: Array[Vector2i] = []
	var visited: Dictionary = {}

	_find_connected_positions(
		board_data,
		position,
		target_type,
		visited,
		positions
	)

	return positions

func _find_connected_positions(
		board_data: Array,
		position: Vector2i,
		target_type: int,
		visited: Dictionary,
		positions: Array[Vector2i]
	) -> void:

	if position.x < 0 or position.x >= COLUMNS:
		return

	if position.y < 0 or position.y >= ROWS:
		return

	if board_data[position.x][position.y] != target_type:
		return

	if visited.has(position):
		return

	visited[position] = true
	positions.append(position)

	for direction in DIRECTIONS:
		_find_connected_positions(
			board_data,
			position + direction,
			target_type,
			visited,
			positions
		)

func get_growth_increment(cleared_count: int) -> int:
	if cleared_count <= 0:
		return 0

	return floori(float(2 * cleared_count) / 3.0) + 1

func compact_column(board_data: Array, x: int) -> void:
	var write_y := 0

	for y in range(ROWS):
		var fruit_type = board_data[x][y]

		if fruit_type == EMPTY:
			continue

		board_data[x][write_y] = fruit_type
		write_y += 1

	for y in range(write_y, ROWS):
		board_data[x][y] = EMPTY

func compact_board(board_data: Array) -> void:
	for x in range(COLUMNS):
		compact_column(board_data, x)

# Generate next line
func generate_next_lineup(next_row: Array) -> void:
	next_row.clear()

	for x in range(COLUMNS):
		next_row.append(randi_range(0, FRUIT_TYPES - 1))

func lineup(board_data: Array, next_row: Array) -> bool:
	# Check whether the top row contains any fruit.
	for x in range(COLUMNS):
		if board_data[x][ROWS - 1] != EMPTY:
			return false

	# Shift all rows upward by one.
	for y in range(ROWS - 1, 0, -1):
		for x in range(COLUMNS):
			board_data[x][y] = board_data[x][y - 1]

	# Use the prepared next row.
	for x in range(COLUMNS):
		board_data[x][0] = next_row[x]

	return true
