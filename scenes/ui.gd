extends CanvasLayer

@onready var score_label: Label = $ScorePanel/ScoreLabel
@onready var high_score_label: Label = $ScorePanel/HighScoreLabel
@onready var stock_label: Label = $StockPanel/StockLabel
@onready var stock_progress: ProgressBar = $StockPanel/StockProgress

func update_score_display(score: int, high_score: int) -> void:
	score_label.text = "SCORE: %d" % score
	high_score_label.text = "HIGH SCORE: %d" % high_score

func update_stock_display(stock: int) -> void:
	stock_label.text = "STOCK: %d / 6" % stock
	stock_progress.value = stock

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
