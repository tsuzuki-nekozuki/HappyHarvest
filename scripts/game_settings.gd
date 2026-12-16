class_name GameSettings
extends Resource

@export_group("Board Layout")
@export_range(16, 128, 1) var cell_size: int = 72
@export var board_origin: Vector2 = Vector2(72, 120)

@export_group("Fruit")
@export_range(0.1, 0.5, 0.01) var fruit_radius_ratio: float = 0.32
@export var fruit_colors: Array[Color] = []
@export var fruit_size_ratio: float = 0.95
@export var fruit_textures: Array[Texture2D] = []
@export var fruit_selected_textures: Array[Texture2D] = []
@export var grass_texture: Texture2D

@export_group("Board Colors")
@export var background_color: Color = Color("#31543D")
@export var border_color: Color = Color("#73916E")
@export var cursor_color: Color = Color.YELLOW
