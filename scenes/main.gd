extends Node2D

@onready var board = $Board
@onready var ui = $UI

func _ready() -> void:
	ui.board = board

	ui.show_menu()
	board.hide()
	ui.start_requested.connect(_on_start_requested)

	board.score_changed.connect(ui.update_score_display)
	board.growth_changed.connect(ui.update_growth_display)

	ui.update_score_display(board.score, board.high_score)
	ui.update_growth_display(board.growth)

	board.game_over.connect(
		func():
			ui.show_game_over(board.score, board.high_score)

			if board.qualifies_for_ranking(board.score):
				ui.show_name_entry(board.last_player_name)
			else:
				ui.show_ranking()
	)

	ui.restart_requested.connect(board.restart_game)
	ui.restart_requested.connect(ui.hide_game_over)

func _on_start_requested() -> void:
	board.show()
	ui.show_game()
