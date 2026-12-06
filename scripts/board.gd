extends Node2D

signal score_changed(score: int, high_score: int)
signal stock_changed(stock: int)
signal game_over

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
const EMPTY := -1

# Board data
# board[x][y] 
var board: Array = []
var next_lineup_row: Array = []

# Cursor position
var cursor_position := Vector2i(0, 0)

# Neighboring cells
const DIRECTIONS := [
	Vector2i(-1, 1),   # Upper-left
	Vector2i(0, 1),    # Up
	Vector2i(1, 1),    # Upper-right
	Vector2i(-1, 0),   # Left
	Vector2i(1, 0),    # Right
	Vector2i(-1, -1),  # Lower-left
	Vector2i(0, -1),   # Down
	Vector2i(1, -1)    # Lower-right
]

# Stock and score
var stock := 0
var score := 0

# Game status
var is_game_over := false

# High score
const SAVE_PATH := "user://highscore.cfg"
var high_score := 0

# Animation
var fall_animations: Array[Dictionary] = []
var fall_progress := 0.0
var is_animating := false

func _ready() -> void:
	load_high_score()
	print("High score: ", high_score)
	randomize()
	initialize_board()
	queue_redraw()

func restart_game() -> void:
	# Reset game state.
	score = 0
	stock = 0
	cursor_position = Vector2i(0, 0)
	is_game_over = false

	# Generate a new board.
	initialize_board()

	# Notify UI.
	score_changed.emit(score, high_score)
	stock_changed.emit(stock)

	queue_redraw()

# Initialize board
func initialize_board() -> void:
	board.clear()

	for x in range(COLUMNS):
		var column: Array = []

		for y in range(ROWS):
			if y < 4:
				var fruit_type = randi_range(0, FRUIT_TYPES - 1)
				column.append(fruit_type)
			else:
				column.append(EMPTY)

		board.append(column)

	generate_next_lineup()

# Generate next line
func generate_next_lineup() -> void:
	next_lineup_row.clear()

	for x in range(COLUMNS):
		next_lineup_row.append(randi_range(0, FRUIT_TYPES - 1))

# Get board data
func get_fruit(x: int, y: int) -> int:
	return board[x][y]

# Print neighboring fruits
func print_neighbors(position: Vector2i) -> void:
	for direction in DIRECTIONS:
		var neighbor = position + direction

		if neighbor.x < 0 or neighbor.x >= COLUMNS:
			continue

		if neighbor.y < 0 or neighbor.y >= ROWS:
			continue

		var fruit_type = get_fruit(neighbor.x, neighbor.y)
		print(neighbor, ": ", fruit_type)

# Detect and count connection, then clear 
func clear_connected(position: Vector2i, target_type: int) -> int:
	# Check board boundaries
	if position.x < 0 or position.x >= COLUMNS:
		return 0

	if position.y < 0 or position.y >= ROWS:
		return 0

	# Check fruit type
	if get_fruit(position.x, position.y) != target_type:
		return 0

	# Clear the current cell
	board[position.x][position.y] = EMPTY
	# Counter
	var cleared_count := 1

	# Recursively check all 8 directions
	for direction in DIRECTIONS:
		var neighbor = position + direction
		cleared_count += clear_connected(neighbor, target_type)

	return cleared_count

func clear_selected_fruit() -> void:
	if is_animating:
		return

	var fruit_type := get_fruit(cursor_position.x, cursor_position.y)

	if fruit_type == EMPTY:
		return

	var cleared_count := clear_connected(cursor_position, fruit_type)

	prepare_fall_animations()
	compact_board()
	if fall_animations.is_empty():
		fall_animations.clear()
	else:
		start_fall_animation()

	add_score(cleared_count)

	var stock_increment := get_stock_increment(cleared_count)
	stock += stock_increment

	while stock >= 6:
		stock -= 6
		if not lineup():
			is_game_over = true
			update_high_score()
			game_over.emit()
			break

	stock_changed.emit(stock)
	queue_redraw()

func get_stock_increment(cleared_count: int) -> int:
	if cleared_count <= 0:
		return 0

	return floori(float(2 * cleared_count) / 3.0) + 1

func add_score(cleared_count: int) -> void:
	score += cleared_count * cleared_count
	score_changed.emit(score, high_score)

func compact_column(x: int) -> void:
	var write_y := 0

	for y in range(ROWS):
		var fruit_type = board[x][y]

		if fruit_type == EMPTY:
			continue

		board[x][write_y] = fruit_type
		write_y += 1

	for y in range(write_y, ROWS):
		board[x][y] = EMPTY

func compact_board() -> void:
	for x in range(COLUMNS):
		compact_column(x)

func lineup() -> bool:
	# Check whether the top row contains any fruit.
	for x in range(COLUMNS):
		if board[x][ROWS - 1] != EMPTY:
			return false

	prepare_lineup_animations()

	# Shift all rows upward by one.
	for y in range(ROWS - 1, 0, -1):
		for x in range(COLUMNS):
			board[x][y] = board[x][y - 1]

	# Use the prepared next row.
	for x in range(COLUMNS):
		board[x][0] = next_lineup_row[x]

	# Prepare the following row.
	generate_next_lineup()
	print("Next lineup row: ", next_lineup_row)

	start_fall_animation()
	return true

func load_high_score() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	if error == OK:
		high_score = config.get_value("game", "high_score", 0)
	else:
		high_score = 0

func save_high_score() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "high_score", high_score)

	var error := config.save(SAVE_PATH)
	if error != OK:
		print("Failed to save high score: ", error)

func update_high_score() -> void:
	if score > high_score:
		high_score = score
		save_high_score()
		score_changed.emit(score, high_score)
		print("New High Score: ", high_score)

func reset_high_score() -> void:
	high_score = 0

	var config := ConfigFile.new()
	config.set_value("game", "high_score", high_score)
	config.save(SAVE_PATH)

	print("High Score Reset")

func get_cell_from_mouse(mouse_position: Vector2) -> Vector2i:
	var local_position := mouse_position - BOARD_ORIGIN

	var x := floori(local_position.x / CELL_SIZE)
	var screen_y := floori(local_position.y / CELL_SIZE)

	var y := ROWS - 1 - screen_y

	return Vector2i(x, y)

func is_valid_cell(position: Vector2i) -> bool:
	return (
		position.x >= 0
		and position.x < COLUMNS
		and position.y >= 0
		and position.y < ROWS
	)

func _unhandled_input(event: InputEvent) -> void:
	if is_game_over:
		return
	
	if not (event is InputEventKey and event.pressed):
		return

	if event.keycode == KEY_SPACE:
		clear_selected_fruit()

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
		
			var fruit_type = get_fruit(cursor_position.x, cursor_position.y)

			print("Cursor: ", cursor_position, " Fruit: ", fruit_type)

func _input(event: InputEvent) -> void:
	if is_game_over:
		return

	if event is InputEventMouseMotion:
		var cell := get_cell_from_mouse(get_global_mouse_position())

		if is_valid_cell(cell):
			cursor_position = cell
			queue_redraw()

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var cell := get_cell_from_mouse(get_global_mouse_position())

			if is_valid_cell(cell):
				cursor_position = cell
				clear_selected_fruit()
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

	# Draw fruits.
	if fall_animations.is_empty():
		# Normal drawing.
		for x in range(COLUMNS):
			for y in range(ROWS):
				var fruit_type = board[x][y]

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
	else:
		# Animated drawing.
		for animation in fall_animations:
			var center: Vector2 = animation["from"].lerp(
				animation["to"],
				fall_progress
			)

			draw_circle(
				center,
				CELL_SIZE * 0.32,
				FRUIT_COLORS[animation["type"]]
			)

	# Draw the cursor.
	var cursor_screen_x = BOARD_ORIGIN.x + cursor_position.x * CELL_SIZE
	var cursor_screen_y = BOARD_ORIGIN.y + (ROWS - 1 - cursor_position.y) * CELL_SIZE

	var cursor_rect = Rect2(
		Vector2(cursor_screen_x, cursor_screen_y),
		Vector2(CELL_SIZE, CELL_SIZE)
	)

	draw_rect(cursor_rect, Color.YELLOW, false, 4.0)

func prepare_fall_animations() -> void:
	fall_animations.clear()

	var has_movement := false

	for x in range(COLUMNS):
		var write_y := 0

		for y in range(ROWS):
			var fruit_type = board[x][y]

			if fruit_type == EMPTY:
				continue

			# Calculate the starting and destination positions.
			var from_position = Vector2(
				BOARD_ORIGIN.x + x * CELL_SIZE + CELL_SIZE / 2.0,
				BOARD_ORIGIN.y + (ROWS - 1 - y) * CELL_SIZE + CELL_SIZE / 2.0
			)

			var to_position = Vector2(
				BOARD_ORIGIN.x + x * CELL_SIZE + CELL_SIZE / 2.0,
				BOARD_ORIGIN.y + (ROWS - 1 - write_y) * CELL_SIZE + CELL_SIZE / 2.0
			)

			fall_animations.append({
				"type": fruit_type,
				"from": from_position,
				"to": to_position
			})

			if y != write_y:
				has_movement = true

			write_y += 1

	# No animation is needed if no fruit moves.
	if not has_movement:
		fall_animations.clear()

func start_fall_animation() -> void:
	is_animating = true
	fall_progress = 0.0

	var tween = create_tween()
	tween.tween_method(
		set_fall_progress,
		0.0,
		1.0,
		0.3
	)

	tween.finished.connect(_on_fall_animation_finished)

func set_fall_progress(progress: float) -> void:
	fall_progress = progress
	queue_redraw()

func _on_fall_animation_finished() -> void:
	fall_animations.clear()
	fall_progress = 0.0
	is_animating = false
	queue_redraw()

func prepare_lineup_animations() -> void:
	fall_animations.clear()

	for x in range(COLUMNS):
		for y in range(ROWS):
			var fruit_type = board[x][y]
			
			if fruit_type == EMPTY:
				continue

			# Calculate the destination position.
			var to_position = Vector2(
				BOARD_ORIGIN.x + x * CELL_SIZE + CELL_SIZE / 2.0,
				BOARD_ORIGIN.y + (ROWS - 1 - (y + 1)) * CELL_SIZE + CELL_SIZE / 2.0
			)

			# Calculate the starting position.
			var from_position = Vector2(
				to_position.x,
				to_position.y + CELL_SIZE
			)

			if y == ROWS - 1:
				continue

			fall_animations.append({
				"type": fruit_type,
				"from": from_position,
				"to": to_position
			})

	# Add the new bottom row.
	for x in range(COLUMNS):
		var to_position = Vector2(
			BOARD_ORIGIN.x + x * CELL_SIZE + CELL_SIZE / 2.0,
			BOARD_ORIGIN.y + (ROWS - 1) * CELL_SIZE + CELL_SIZE / 2.0
		)

		var from_position = to_position + Vector2(0, CELL_SIZE)

		fall_animations.append({
			"type": next_lineup_row[x],
			"from": from_position,
			"to": to_position
		})
