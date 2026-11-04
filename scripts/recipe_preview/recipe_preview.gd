extends Control

# Preparação para integração futura (Sprint 2)
var current_block_id: String = ""
var recipe_ingredients: Array = []

@onready var timer_label: Label = $VBoxContainer/TimerLabel
@onready var message_label: Label = $VBoxContainer/MessageLabel
@onready var countdown_timer: Timer = $CountdownTimer

func _ready() -> void:
	message_label.text = "Ema: You have 10 seconds. Memorize the ingredients!"
	countdown_timer.timeout.connect(_on_countdown_timer_timeout)

func _process(_delta: float) -> void:
	if not countdown_timer.is_stopped():
		var time_left: int = ceil(countdown_timer.time_left)
		timer_label.text = "Time: %ds" % time_left

func _on_countdown_timer_timeout() -> void:
	timer_label.text = "Time: 0s"
	print("Time's up! Transition to Collection Stage in the future...")

# Função para receber os dados dinâmicos no futuro
func setup_recipe(block_id: String, ingredients: Array) -> void:
	current_block_id = block_id
	recipe_ingredients = ingredients
	# A lógica de carregar imagens/textos dinamicamente entrará aqui
