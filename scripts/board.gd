extends Node2D

@onready var renderer: BoardRenderer = $Renderer
@onready var animation: BoardAnimation = $Animation
@export var settings: GameSettings

@onready var name_entry_panel: Control = $GameOverPanel/NameEntryPanel
@onready var ranking_panel: Control = $GameOverPanel/RankingPanel
@onready var name_input: LineEdit = $GameOverPanel/NameEntryPanel/NameInput

signal score_changed(score: int, high_score: int)
signal growth_changed(growth: int)
signal game_over

# Board objects
var rules := BoardRules.new()

# Board data
var board: Array = []
var next_lineup_row: Array = []

# Cursor position
var cursor_position := Vector2i(0, 0)

# Growth and score
var growth := 0
var score := 0

# Game status
var is_game_over := false

# High score
const SAVE_PATH := "user://highscore.cfg"
const MAX_RANKING_SIZE := 10
const DEFAULT_PLAYER_NAME := "Player"
var high_score := 0
var high_scores: Array[Dictionary] = []
var last_player_name := DEFAULT_PLAYER_NAME

# Animation
var is_animating := false
var is_lineup_animating := false
var selected_positions: Array[Vector2i] = []
var pending_cleared_count := 0
var pending_fruit_type := BoardRules.EMPTY

func _ready() -> void:
	load_high_score()
	randomize()
	initialize_board()
	renderer.update_board(board, cursor_position, [], next_lineup_row)
	animation.frame_updated.connect(_on_animation_frame_updated)
	animation.animation_finished.connect(_on_animation_finished)
	animation.juice_frame_updated.connect(_on_juice_frame_updated)
	animation.juice_animation_finished.connect(_on_juice_animation_finished)
	animation.clear_count_alpha_updated.connect(renderer.update_clear_count_alpha)

func _on_animation_frame_updated(animated_fruits: Array[Dictionary]) -> void:
	var preview_row := next_lineup_row

	if is_lineup_animating:
		preview_row = []

	renderer.update_board(
			board,
			cursor_position,
			animated_fruits,
			preview_row
		)

func _on_animation_finished() -> void:
	if is_lineup_animating:
		is_lineup_animating = false
		# Prepare the next lineup row.
		rules.generate_next_lineup(next_lineup_row)

	# Add another lineup if enough growth remains.
	if growth >= 6:
		growth -= 6

		if lineup():
			return

		# The board is full.
		is_game_over = true
		renderer.set_game_over(is_game_over)
		game_over.emit()

	# Finish the current action.
	is_animating = false

	renderer.update_clear_count_alpha(1.0)
	update_selected_positions()
	update_clear_count()
	renderer.update_board(board, cursor_position, [], next_lineup_row)
	growth_changed.emit(growth)

func restart_game() -> void:
	# Reset game state.
	score = 0
	growth = 0
	cursor_position = Vector2i(0, 0)
	is_game_over = false
	renderer.set_game_over(is_game_over)

	# Generate a new board.
	initialize_board()

	# Notify UI.
	score_changed.emit(score, high_score)
	growth_changed.emit(growth)

	renderer.update_board(board, cursor_position, [], next_lineup_row)

# Initialize board
func initialize_board() -> void:
	board.clear()

	for x in range(BoardRules.COLUMNS):
		var column: Array = []

		for y in range(BoardRules.ROWS):
			if y < 4:
				var fruit_type = randi_range(0, BoardRules.FRUIT_TYPES - 1)
				column.append(fruit_type)
			else:
				column.append(BoardRules.EMPTY)

		board.append(column)

	rules.generate_next_lineup(next_lineup_row)

# Get board data
func get_fruit(x: int, y: int) -> int:
	return board[x][y]

func clear_selected_fruit() -> void:
	if is_animating:
		return

	var fruit_type := get_fruit(cursor_position.x, cursor_position.y)

	if fruit_type == BoardRules.EMPTY:
		return

	var cleared_positions := rules.get_connected_positions(
		board,
		cursor_position,
		fruit_type
	)
	var fruit_positions: Array[Vector2] = []
	for cell in cleared_positions:
		var position := Vector2(
			settings.board_origin.x + (cell.x + 0.5) * settings.cell_size,
			settings.board_origin.y
				+ (BoardRules.ROWS - 1 - cell.y + 0.5) * settings.cell_size
		)
		fruit_positions.append(position)

	var particles := animation.create_juice_particles(
		fruit_positions,
		settings.fruit_colors[fruit_type]
	)
	selected_positions.clear()
	renderer.update_selected_positions(selected_positions)

	var cleared_count := cleared_positions.size()

	pending_cleared_count = cleared_positions.size()
	pending_fruit_type = fruit_type

	is_animating = true
	renderer.update_hidden_positions(cleared_positions)
	animation.splash_juice(particles)

func add_score(cleared_count: int) -> void:
	score += cleared_count * cleared_count
	score_changed.emit(score, high_score)

func lineup() -> bool:
	var animations = prepare_lineup_animations()

	# Return if the top row contains a fruit.
	if not rules.lineup(board, next_lineup_row):
		return false
		
	is_animating = true
	is_lineup_animating = true
	animation.move_fruits(animations)

	return true

func load_high_score() -> void:
	var config := ConfigFile.new()
	var error := config.load(SAVE_PATH)

	high_scores.clear()
	last_player_name = config.get_value(
		"game",
		"last_player_name",
		DEFAULT_PLAYER_NAME
	)

	if error == OK:
		if config.has_section_key("ranking", "scores"):
			high_scores = config.get_value("ranking", "scores", [])
		elif config.has_section_key("game", "high_score"):
			var old_high_score: int = config.get_value(
				"game",
				"high_score",
				0
			)
			if old_high_score > 0:
				high_scores.append({
					"name": DEFAULT_PLAYER_NAME,
					"score": old_high_score
				})

	if high_scores.is_empty():
		high_score = 0
	else:
		high_score = int(high_scores[0]["score"])

func save_high_score() -> void:
	var config := ConfigFile.new()

	config.set_value("game", "last_player_name", last_player_name)
	config.set_value("ranking", "scores", high_scores)

	var error := config.save(SAVE_PATH)
	if error != OK:
		print("Failed to save high scores: ", error)

func update_high_score(player_name: String) -> void:
	high_scores.append({
		"name": player_name,
		"score": score
	})

	# Sort scores in descending order.
	high_scores.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return int(a["score"]) > int(b["score"])
	)

	# Keep only the top 10 scores.
	if high_scores.size() > MAX_RANKING_SIZE:
		high_scores.resize(MAX_RANKING_SIZE)

	last_player_name = player_name
	high_score = int(high_scores[0]["score"])

	save_high_score()
	score_changed.emit(score, high_score)

func qualifies_for_ranking(new_score: int) -> bool:
	if high_scores.size() < MAX_RANKING_SIZE:
		return true

	var lowest_score := int(high_scores.back()["score"])
	return new_score > lowest_score

func update_player_name(player_name: String) -> void:
	last_player_name = player_name
	save_high_score()

func show_name_entry(player_name: String) -> void:
	name_input.text = player_name
	ranking_panel.visible = false
	name_entry_panel.visible = true

func show_ranking() -> void:
	name_entry_panel.visible = false
	ranking_panel.visible = true

func reset_high_score() -> void:
	high_scores.clear()
	high_score = 0
	last_player_name = DEFAULT_PLAYER_NAME
	save_high_score()

func get_cell_from_mouse(mouse_position: Vector2) -> Vector2i:
	var local_position := mouse_position - settings.board_origin

	var x := floori(local_position.x / settings.cell_size)
	var screen_y := floori(local_position.y / settings.cell_size)

	var y := BoardRules.ROWS - 1 - screen_y

	return Vector2i(x, y)

func is_valid_cell(position: Vector2i) -> bool:
	return (
		position.x >= 0
		and position.x < BoardRules.COLUMNS
		and position.y >= 0
		and position.y < BoardRules.ROWS
	)

func _unhandled_input(event: InputEvent) -> void:
	if is_game_over or is_animating:
		return

	# Keyboard input
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE:
			clear_selected_fruit()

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
			cursor_position.x = wrapi(cursor_position.x, 0, BoardRules.COLUMNS)
			cursor_position.y = wrapi(cursor_position.y, 0, BoardRules.ROWS)

			update_selected_positions()
			update_clear_count()
			renderer.update_board(board, cursor_position, [], next_lineup_row)

	# Mouse input
	elif event is InputEventMouseMotion:
		var cell := get_cell_from_mouse(get_global_mouse_position())

		if is_valid_cell(cell):
			cursor_position = cell
			update_selected_positions()
			update_clear_count()
			renderer.update_board(board, cursor_position, [], next_lineup_row)

	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var cell := get_cell_from_mouse(get_global_mouse_position())

			if is_valid_cell(cell):
				cursor_position = cell
				renderer.update_board(board, cursor_position, [], next_lineup_row)
				clear_selected_fruit()

func prepare_fall_animations() -> Array[Dictionary]:
	var animations: Array[Dictionary] = []

	for x in range(BoardRules.COLUMNS):
		var write_y := 0

		for y in range(BoardRules.ROWS):
			var fruit_type = board[x][y]

			if fruit_type == BoardRules.EMPTY:
				continue

			# Calculate the starting and destination positions.
			var from_position = Vector2(
				settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
				settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size + settings.cell_size / 2.0
			)

			var to_position = Vector2(
				settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
				settings.board_origin.y + (BoardRules.ROWS - 1 - write_y) * settings.cell_size + settings.cell_size / 2.0
			)

			animations.append({
				"type": fruit_type,
				"from": from_position,
				"to": to_position
			})

			write_y += 1			

	return animations

func prepare_lineup_animations() -> Array[Dictionary]:
	var animations: Array[Dictionary] = []

	for x in range(BoardRules.COLUMNS):
		for y in range(BoardRules.ROWS):
			var fruit_type = board[x][y]
			
			if fruit_type == BoardRules.EMPTY:
				continue

			# Calculate the destination position.
			var to_position = Vector2(
				settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
				settings.board_origin.y + (BoardRules.ROWS - 1 - (y + 1)) * settings.cell_size + settings.cell_size / 2.0
			)

			# Calculate the starting position.
			var from_position = Vector2(
				to_position.x,
				to_position.y + settings.cell_size
			)

			if y == BoardRules.ROWS - 1:
				continue

			animations.append({
				"type": fruit_type,
				"from": from_position,
				"to": to_position
			})

	# Add the new bottom row.
	for x in range(BoardRules.COLUMNS):
		var fruit_type = next_lineup_row[x]

		var to_position := Vector2(
			settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
			settings.board_origin.y
				+ (BoardRules.ROWS - 0.5) * settings.cell_size
		)

		var from_position := Vector2(
			to_position.x,
			settings.board_origin.y
				+ (BoardRules.ROWS + 0.5) * settings.cell_size
		)

		animations.append({
			"type": fruit_type,
			"from": from_position,
			"to": to_position
		})

	return animations

func update_selected_positions() -> void:
	selected_positions.clear()

	var fruit_type := get_fruit(cursor_position.x, cursor_position.y)

	if fruit_type == BoardRules.EMPTY:
		renderer.update_selected_positions(selected_positions)
		return

	selected_positions = rules.get_connected_positions(
		board,
		cursor_position,
		fruit_type
	)

	renderer.update_selected_positions(selected_positions)

func update_clear_count() -> void:
	var fruit_type := get_fruit(cursor_position.x, cursor_position.y)

	if fruit_type == BoardRules.EMPTY:
		renderer.update_clear_count(0)
		return

	var positions := rules.get_connected_positions(
		board,
		cursor_position,
		fruit_type
	)

	renderer.update_clear_count(positions.size())

func _on_juice_frame_updated(particles: Array[Dictionary]) -> void:
	renderer.update_juice_particles(particles)

func _on_juice_animation_finished() -> void:
	var cleared_count := rules.clear_connected(
		board,
		cursor_position,
		pending_fruit_type
	)

	var animations := prepare_fall_animations()
	rules.compact_board(board)

	add_score(cleared_count)

	var growth_increment := rules.get_growth_increment(cleared_count)
	growth += growth_increment
	
	renderer.update_hidden_positions([])
	animation.move_fruits(animations)
