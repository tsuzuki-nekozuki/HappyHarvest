extends Node2D

@onready var board = $Board
@onready var ui = $UI


func _ready() -> void:
	board.score_changed.connect(ui.update_score_display)
	ui.update_score_display(board.score, board.high_score)
	board.stock_changed.connect(ui.update_stock_display)
	ui.update_stock_display(board.stock)
