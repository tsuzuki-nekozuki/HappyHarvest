extends Node2D

@onready var board = $Board
@onready var ui = $UI

func _ready() -> void:
	board.score_changed.connect(ui.update_score_display)
	board.growth_changed.connect(ui.update_growth_display)

	ui.update_score_display(board.score, board.high_score)
	ui.update_growth_display(board.growth)

	board.game_over.connect(ui.show_game_over)

	ui.restart_requested.connect(board.restart_game)
	ui.restart_requested.connect(ui.hide_game_over)
