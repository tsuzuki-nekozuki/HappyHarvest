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

signal restart_requested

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

func show_game_over() -> void:
	game_over_panel.visible = true

func hide_game_over() -> void:
	game_over_panel.visible = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	restart_button.pressed.connect(_on_restart_button_pressed)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_restart_button_pressed() -> void:
	restart_requested.emit()
