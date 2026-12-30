class_name BoardRenderer
extends Node2D

@export var settings: GameSettings

# Board objects
var rules := BoardRules.new()

var board_data: Array = []
var cursor_position := Vector2i.ZERO
var animated_fruits: Array[Dictionary] = []
var next_lineup_row: Array = []
var selected_positions: Array[Vector2i] = []
var clear_count := 0
var juice_particles: Array[Dictionary] = []
var hidden_positions: Array[Vector2i] = []
var grayscale_fruit_textures: Array[Texture2D] = []
var grayscale_selected_textures: Array[Texture2D] = []
var is_game_over := false
var clear_count_alpha := 1.0

func update_board(
		new_board: Array,
		new_cursor_position: Vector2i,
		new_animated_fruits: Array[Dictionary],
		new_next_lineup_row: Array
	) -> void:
	board_data = new_board
	cursor_position = new_cursor_position
	animated_fruits = new_animated_fruits
	next_lineup_row = new_next_lineup_row
	queue_redraw()

# Board
func _draw() -> void:
	# Draw cell backgrounds and boundaries.
	for x in range(BoardRules.COLUMNS):
		for y in range(BoardRules.ROWS):
			# Start from bottom left
			var screen_x = settings.board_origin.x + x * settings.cell_size
			var screen_y = settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size

			var draw_position = Vector2(screen_x, screen_y)
			var size = Vector2(settings.cell_size, settings.cell_size)

			# Fill background
			draw_rect(Rect2(draw_position, size), settings.background_color)
			# Draw boundaries
			draw_rect(Rect2(draw_position, size), settings.border_color, false, 2.0)

	# Draw fruits.
	if animated_fruits.is_empty():
		draw_board_fruits()
	else:
		draw_animated_fruits()

	if clear_count > 0:
		var center := Vector2(
			settings.board_origin.x
				+ (cursor_position.x + 0.5) * settings.cell_size,
			settings.board_origin.y
				+ (BoardRules.ROWS - 1 - cursor_position.y + 0.5) * settings.cell_size
		)
		draw_clear_count(clear_count, center)

	draw_next_lineup()
	# Draw the grass foreground.
	draw_grass()

	# Draw the cursor.
	var cursor_screen_x = settings.board_origin.x + cursor_position.x * settings.cell_size
	var cursor_screen_y = settings.board_origin.y + (BoardRules.ROWS - 1 - cursor_position.y) * settings.cell_size

	var cursor_rect = Rect2(
		Vector2(cursor_screen_x, cursor_screen_y),
		Vector2(settings.cell_size, settings.cell_size)
	)

	draw_rect(cursor_rect, settings.cursor_color, false, 4.0)

	draw_juice_particles()

func _ready() -> void:
	for texture in settings.fruit_textures:
		grayscale_fruit_textures.append(
			create_grayscale_texture(texture)
		)

	for texture in settings.fruit_selected_textures:
		grayscale_selected_textures.append(
			create_grayscale_texture(texture)
		)

func draw_next_lineup() -> void:
	if next_lineup_row.size() != BoardRules.COLUMNS:
		return

	for x in range(BoardRules.COLUMNS):
		var fruit_type = next_lineup_row[x]

		var center := Vector2(
			settings.board_origin.x + (x + 0.5) * settings.cell_size,
			settings.board_origin.y + (BoardRules.ROWS + 0.5) * settings.cell_size
		)

		draw_fruit(fruit_type, center)

func draw_grass() -> void:
	var grass_height := settings.cell_size * 0.7
	var grass_width := BoardRules.COLUMNS * settings.cell_size
	var grass_size := Vector2(grass_width, grass_height)

	var grass_position := Vector2(
		settings.board_origin.x,
		settings.board_origin.y
			+ BoardRules.ROWS * settings.cell_size
			+ settings.cell_size
			- grass_height
	)
	var grass_rect := Rect2(
		grass_position,
		Vector2(grass_width, grass_height)
	)

	if not settings.grass_texture == null:
		draw_texture_rect(settings.grass_texture, grass_rect, false)
	else:
		draw_rect(Rect2(grass_position, grass_size), Color("#568B45"))

func draw_animated_fruits() -> void:
	# Animated drawing.
	for fruit in animated_fruits:
		draw_fruit(
			fruit["type"],
			fruit["position"]
		)

func draw_board_fruits() -> void:
	for x in range(BoardRules.COLUMNS):
		for y in range(BoardRules.ROWS):
			var fruit_type = board_data[x][y]

			if fruit_type == BoardRules.EMPTY:
				continue

			var cell := Vector2i(x, y)
			if hidden_positions.has(cell):
				continue

			var center = Vector2(
				settings.board_origin.x + x * settings.cell_size + settings.cell_size / 2.0,
				settings.board_origin.y + (BoardRules.ROWS - 1 - y) * settings.cell_size + settings.cell_size / 2.0
			)
			var is_selected := Vector2i(x, y) in selected_positions

			draw_fruit(fruit_type, center, is_selected)

func draw_fruit(
		fruit_type: int,
		center: Vector2,
		is_selected: bool = false
	) -> void:
	var size := Vector2(settings.cell_size, settings.cell_size)
	var draw_position := center - size / 2.0
	if 1:
		var texture: Texture2D

		if is_game_over:
			if is_selected:
				texture = grayscale_selected_textures[fruit_type]
			else:
				texture = grayscale_fruit_textures[fruit_type]
		elif is_selected:
			texture = settings.fruit_selected_textures[fruit_type]
		else:
			texture = settings.fruit_textures[fruit_type]

		draw_texture_rect(
			texture,
			Rect2(draw_position, size),
			false
		)
	else:
		draw_circle(
			center,
			settings.cell_size * settings.fruit_radius_ratio,
			settings.fruit_colors[fruit_type]
		)

func update_selected_positions(new_positions: Array[Vector2i]) -> void:
	selected_positions = new_positions
	queue_redraw()

func draw_clear_count(
	count: int,
	selected_position: Vector2
	) -> void:
	if count <= 0:
		return

	var text := str(count)
	var font := settings.count_font
	var font_size := settings.count_font_size

	var text_size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var draw_position := selected_position - text_size / 2.0

	var outline_color := settings.count_outline_color
	outline_color.a *= clear_count_alpha

	var font_color := settings.count_font_color
	font_color.a *= clear_count_alpha

	draw_string_outline(
		font,
		draw_position,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		settings.count_outline_size,
		outline_color
	)

	draw_string(
		font,
		draw_position,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		font_size,
		font_color
	)

func update_clear_count(new_count: int) -> void:
	clear_count = new_count
	queue_redraw()

func update_clear_count_alpha(alpha: float) -> void:
	clear_count_alpha = clampf(alpha, 0.0, 1.0)
	queue_redraw()

func update_juice_particles(particles: Array[Dictionary]) -> void:
	juice_particles = particles
	queue_redraw()

func draw_juice_particles() -> void:
	for particle in juice_particles:
		draw_circle(
			particle["position"],
			particle["size"],
			particle["color"]
		)

func update_hidden_positions(positions: Array[Vector2i]) -> void:
	hidden_positions = positions
	queue_redraw()

func create_grayscale_texture(source: Texture2D) -> Texture2D:
	var image := source.get_image()
	image.convert(Image.FORMAT_RGBA8)

	for y in range(image.get_height()):
		for x in range(image.get_width()):
			var color := image.get_pixel(x, y)

			var gray := (
				color.r * 0.299
				+ color.g * 0.587
				+ color.b * 0.114
			)

			image.set_pixel(x, y, Color(gray, gray, gray, color.a))

	return ImageTexture.create_from_image(image)

func set_game_over(value: bool) -> void:
	is_game_over = value
	queue_redraw()
