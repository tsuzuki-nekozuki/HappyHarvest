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

	board.game_over.connect(_on_game_over)

	ui.menu_requested.connect(_on_menu_requested)
	ui.ranking_requested.connect(_on_ranking_requested)
	ui.reset_ranking_requested.connect(_on_reset_ranking_requested)
	ui.player_name_requested.connect(_on_player_name_requested)

func _on_start_requested() -> void:
	board.restart_game()
	board.show()
	ui.show_game()

func _on_game_over() -> void:
	ui.show_game_over(board.score)

	if board.qualifies_for_ranking(board.score):
		ui.show_name_entry(board.last_player_name, true)
	else:
		ui.game_over_panel.show()
		ui.show_ranking()

func _on_menu_requested() -> void:
	board.hide()
	ui.show_menu()

func _on_ranking_requested() -> void:
	ui.game_over_panel.hide()
	ui.show_ranking()

func _on_reset_ranking_requested() -> void:
	board.reset_high_score()
	ui.show_ranking()

func _on_player_name_requested() -> void:
	ui.show_name_entry(board.last_player_name)
