extends Control

@onready var timer_label = $TimerBackground/HBoxContainer/TimerText
@onready var message_label = $MessageLabel
@onready var countdown_timer: Timer = $CountdownTimer
@onready var ingredients_container = $TableBackground/IngredientsContainer

# 1. Referência ao nó de fundo
@onready var main_background = $TextureRect

# 2. Dicionário com as texturas (verifique se a extensão é .png ou .jpeg no seu projeto)
const BACKGROUNDS = {
	"bloco_m": preload("res://assets/backgrounds/bloco_M_1280x720.png"),
	"bloco_t": preload("res://assets/backgrounds/bloco_t_1280x720.png"),
	"bloco_h": preload("res://assets/backgrounds/bloco_h_1280x720.png"),
	"student_center": preload("res://assets/backgrounds/student_center_1280x720.png")
}

func _ready() -> void:
	message_label.text = "Memorize the ingredients!"
	countdown_timer.timeout.connect(_on_countdown_timer_timeout)
	
	# Inicia o cronômetro com 10 segundos no modo padrão
	countdown_timer.start(10.0)
	
	# Para testes locais, se current_level estiver vazio, forçamos o "bloco_m"
	var level = GameState.current_level
	if level == "":
		level = "bloco_m"
		
	# 3. Troca a textura dinamicamente
	if BACKGROUNDS.has(level):
		main_background.texture = BACKGROUNDS[level]
		
	# Busca a receita correta e monta a interface
	var current_recipe = GameState.RECIPES_BY_STAGE[level]
	GameState.start_level(level, current_recipe)
	setup_recipe(level, current_recipe)

func _process(_delta: float) -> void:
	if not countdown_timer.is_stopped():
		var time_left: int = ceil(countdown_timer.time_left)
		var minutos = time_left / 60
		var segundos = time_left % 60
		timer_label.text = "%02d:%02d" % [minutos, segundos]

func _on_countdown_timer_timeout() -> void:
	timer_label.text = "00:00"
	get_tree().change_scene_to_file("res://scenes/collection_stage/CollectionLevel.tscn")

# Função que recebe os dados dinâmicos e atualiza os Cards
func setup_recipe(block_id: String, recipe_ids: Array) -> void:
	# Pega os 5 nós filhos (Card1 até Card5)
	var cards = ingredients_container.get_children()
	
	for i in range(min(cards.size(), recipe_ids.size())):
		var card = cards[i]
		var ingredient_id = recipe_ids[i]
		
		# Acessa os dados do dicionário criado no GameState
		var ingredient_data = GameState.INGREDIENTS_DB[ingredient_id]
		
		# Atualiza a imagem e o texto de cada Card
		var texture_rect = card.get_node("TextureRect")
		var label = card.get_node("Label")
		
		label.text = ingredient_data["name"]
		texture_rect.texture = load(ingredient_data["sprite"])
