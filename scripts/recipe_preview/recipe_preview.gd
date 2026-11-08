extends Control

# Preparação para integração futura (Sprint 2)
var current_block_id: String = ""
var recipe_ingredients: Array = []

@onready var timer_label = $TimerBackground/HBoxContainer/TimerText
@onready var message_label = $MessageLabel
@onready var countdown_timer: Timer = $CountdownTimer

func _ready() -> void:
	message_label.text = "Memorize the ingredients!"
	countdown_timer.timeout.connect(_on_countdown_timer_timeout)

func _process(_delta: float) -> void:
	if not countdown_timer.is_stopped():
		var time_left: int = ceil(countdown_timer.time_left)
		var minutos = time_left / 60
		var segundos = time_left % 60
		timer_label.text = "%02d:%02d" % [minutos, segundos]

func _on_countdown_timer_timeout() -> void:
	timer_label.text = "00:00"
	print("Time's up! Transition to Collection Stage in the future...")

# Função para receber os dados dinâmicos no futuro
func setup_recipe(block_id: String, ingredients: Array) -> void:
	current_block_id = block_id
	recipe_ingredients = ingredients
	# A lógica de carregar imagens/textos dinamicamente entrará aqui
