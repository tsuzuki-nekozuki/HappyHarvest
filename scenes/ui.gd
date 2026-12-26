extends CanvasLayer

@onready var score_label: Label = $ScorePanel/ScoreLabel
@onready var high_score_label: Label = $ScorePanel/HighScoreLabel
@onready var growth_label: Label = $GrowthPanel/GrowthLabel
@onready var growth_indicators: Array[Panel] = [
	$GrowthPanel/Indicators/Indicator1,
	$GrowthPanel/Indicators/Indicator2,
	$GrowthPanel/Indicators/Indicator3,
	$GrowthPanel/Indicators/Indicator4,
	$GrowthPanel/Indicators/Indicator5,
]
@onready var game_over_panel: Control = $GameOverPanel
@onready var restart_button: Button = $GameOverPanel/RestartButton
@onready var game_over_score_label: Label = $GameOverPanel/ScoreLabel
@onready var game_over_high_score_label: Label = $GameOverPanel/HighScoreLabel
@onready var score_panel: Control = $ScorePanel
@onready var growth_panel: Control = $GrowthPanel
@onready var name_entry_panel: Control = $GameOverPanel/NameEntryPanel
@onready var ranking_panel: Control = $GameOverPanel/RankingPanel
@onready var name_input: LineEdit = $GameOverPanel/NameEntryPanel/NameInput
@onready var ranking_list: VBoxContainer = $GameOverPanel/RankingPanel/RankingList
@onready var menu_panel: Control = $MenuPanel

signal restart_requested
signal start_requested

var board: Node

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MenuPanel/StartButton.pressed.connect(
		func():
			start_requested.emit()
	)
	restart_button.pressed.connect(_on_restart_button_pressed)
	$GameOverPanel/NameEntryPanel/RegisterButton.pressed.connect(
		_on_register_button_pressed
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func update_score_display(score: int, high_score: int) -> void:
	score_label.text = "SCORE: %d" % score
	high_score_label.text = "HIGH SCORE: %d" % high_score

func update_growth_display(growth: int) -> void:
	growth_label.text = "GROWTH"

	for i in range(growth_indicators.size()):
		var style := StyleBoxFlat.new()

		style.bg_color = Color("#F5D76E") if i < 5 - growth else Color("#806B38")

		style.set_corner_radius_all(12)

		growth_indicators[i].add_theme_stylebox_override("panel", style)

func show_game_over(score: int, high_score: int) -> void:
	game_over_score_label.text = "SCORE: %d" % score
	game_over_high_score_label.text = "HIGH SCORE: %d" % high_score

	score_panel.visible = false
	growth_panel.visible = false

	game_over_panel.visible = true

func show_name_entry(last_player_name: String) -> void:
	name_input.text = last_player_name
	ranking_panel.visible = false
	name_entry_panel.visible = true

func show_ranking() -> void:
	name_entry_panel.visible = false
	ranking_panel.visible = true

	for child in ranking_list.get_children():
		child.queue_free()

	for i in range(board.high_scores.size()):
		var entry: Dictionary = board.high_scores[i]

		var label := Label.new()
		label.text = "%2d. %-16s %6d" % [
			i + 1,
			entry["name"],
			entry["score"]
		]
		ranking_list.add_child(label)

func hide_game_over() -> void:
	game_over_panel.visible = false
	score_panel.visible = true
	growth_panel.visible = true

func _on_restart_button_pressed() -> void:
	restart_requested.emit()

func _on_register_button_pressed() -> void:
	var player_name := name_input.text.strip_edges()

	if player_name.is_empty():
		player_name = board.last_player_name

	board.update_high_score(player_name)
	show_ranking()

func show_menu() -> void:
	menu_panel.show()
	game_over_panel.hide()
	score_panel.hide()
	growth_panel.hide()

func show_game() -> void:
	menu_panel.hide()
	game_over_panel.hide()
	score_panel.show()
	growth_panel.show()
