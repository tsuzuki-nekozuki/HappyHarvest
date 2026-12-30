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
@onready var game_over_score_label: Label = $GameOverPanel/ScoreLabel
@onready var score_panel: Control = $ScorePanel
@onready var growth_panel: Control = $GrowthPanel
@onready var name_entry_panel: Control = $NameEntryPanel
@onready var ranking_panel: Control = $RankingPanel
@onready var name_input: LineEdit = $NameEntryPanel/NameInput
@onready var ranking_list: VBoxContainer = $RankingPanel/RankingList
@onready var menu_panel: Control = $MenuPanel
@onready var start_button: Button = $RankingPanel/StartButton
@onready var menu_button: Button = $RankingPanel/MenuButton

signal restart_requested
signal start_requested
signal menu_requested
signal ranking_requested
signal reset_ranking_requested
signal player_name_requested

var board: Node
var is_score_registration := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MenuPanel/StartButton.pressed.connect(
		func():
			start_requested.emit()
	)

	start_button.pressed.connect(
		func():
			start_requested.emit()
	)

	menu_button.pressed.connect(
		func():
			menu_requested.emit()
	)

	$MenuPanel/PlayerNameButton.pressed.connect(
		func():
			player_name_requested.emit()
	)

	$NameEntryPanel/RegisterButton.pressed.connect(
		_on_register_button_pressed
	)

	$MenuPanel/RankingButton.pressed.connect(
		func():
			ranking_requested.emit()
	)

	$MenuPanel/ResetRankingButton.pressed.connect(
		func():
			reset_ranking_requested.emit()
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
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

func show_game_over(score: int) -> void:
	game_over_score_label.text = "SCORE: %d" % score

	score_panel.hide()
	growth_panel.hide()
	menu_panel.hide()
	name_entry_panel.hide()
	ranking_panel.hide()
	game_over_panel.show()

func show_name_entry(
		last_player_name: String,
		register_score: bool = false
	) -> void:
	name_input.text = last_player_name
	is_score_registration = register_score

	menu_panel.hide()
	game_over_panel.hide()
	ranking_panel.hide()
	name_entry_panel.show()

func show_ranking() -> void:
	menu_panel.hide()
	name_entry_panel.hide()
	ranking_panel.show()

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

	if is_score_registration:
		board.update_high_score(player_name)
	else:
		board.update_player_name(player_name)

	if is_score_registration:
		game_over_panel.show()
	show_ranking()

func show_menu() -> void:
	menu_panel.show()
	game_over_panel.hide()
	name_entry_panel.hide()
	ranking_panel.hide()
	score_panel.hide()
	growth_panel.hide()


func show_game() -> void:
	menu_panel.hide()
	game_over_panel.hide()
	name_entry_panel.hide()
	ranking_panel.hide()
	score_panel.show()
	growth_panel.show()
