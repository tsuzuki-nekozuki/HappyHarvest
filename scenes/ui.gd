extends CanvasLayer

@onready var score_label: Label = $ScorePanel/ScoreLabel
@onready var high_score_label: Label = $ScorePanel/HighScoreLabel
@onready var stock_label: Label = $StockPanel/StockLabel
@onready var stock_progress: ProgressBar = $StockPanel/StockProgress
@onready var game_over_panel: Control = $GameOverPanel
@onready var restart_button: Button = $GameOverPanel/RestartButton

signal restart_requested

func update_score_display(score: int, high_score: int) -> void:
	score_label.text = "SCORE: %d" % score
	high_score_label.text = "HIGH SCORE: %d" % high_score

func update_stock_display(stock: int) -> void:
	stock_label.text = "STOCK: %d / 6" % stock
	stock_progress.value = stock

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
