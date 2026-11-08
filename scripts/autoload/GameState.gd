extends Node
## Estado compartilhado da partida (autoload).
## Contrato completo em docs/GAMESTATE.md.

const SLOTS := 5               # vagas de coleta por fase
const POINTS_PER_HIT := 10     # acerto único
const POINTS_PER_MISS := -5    # erro
const APPROVAL_PERCENT := 70   # Accuracy mínima para concluir a fase

# --- DADOS ESTRUTURADOS (Sprint 2 - Issue #6) ---
const INGREDIENTS_DB = {
	# Fase M
	"id_onion": {"name": "Onion", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/onion_without_background.png"},
	"id_tomato": {"name": "Tomato", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/tomato_without_background.png"},
	"id_egg": {"name": "Egg", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/egg_without_background.png"},
	"id_carrot": {"name": "Carrot", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/carrot_without_background.png"},
	"id_cheese": {"name": "Cheese", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/cheese_without_background.png"},
	
	# Fase T
	"id_bread": {"name": "Bread", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/bread-removebg-preview.png"},
	"id_milk": {"name": "Milk", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/milk-removebg-preview.png"},
	"id_chicken": {"name": "Chicken", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/chicken-removebg-preview.png"},
	"id_potato": {"name": "Potato", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/potato-removebg-preview.png"},
	"id_rice": {"name": "Rice", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/rice-removebg-preview.png"},
	
	# Fase H
	"id_lettuce": {"name": "Lettuce", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/lettuce-removebg-preview.png"},
	"id_cucumber": {"name": "Cucumber", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/cucumber-removebg-preview.png"},
	"id_corn": {"name": "Corn", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/corn-removebg-preview.png"},
	"id_beans": {"name": "Beans", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/beans-removebg-preview.png"},
	"id_apple": {"name": "Apple", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/apple-removebg-preview.png"},
	
	# Student Center
	"id_flour": {"name": "Flour", "sprite": "res://assets/ingredients/icons_without_background/student_center/flour-removebg-preview.png"},
	"id_butter": {"name": "Butter", "sprite": "res://assets/ingredients/icons_without_background/student_center/butter-removebg-preview.png"},
	"id_sugar": {"name": "Sugar", "sprite": "res://assets/ingredients/icons_without_background/student_center/sugar-removebg-preview.png"},
	"id_strawberry": {"name": "Strawberry", "sprite": "res://assets/ingredients/icons_without_background/student_center/strawberry-removebg-preview.png"},
	"id_chocolate": {"name": "Chocolate", "sprite": "res://assets/ingredients/icons_without_background/student_center/chocolate-removebg-preview.png"}
}

const RECIPES_BY_STAGE = {
	"bloco_m": ["id_onion", "id_tomato", "id_egg", "id_carrot", "id_cheese"],
	"bloco_t": ["id_bread", "id_milk", "id_chicken", "id_potato", "id_rice"],
	"bloco_h": ["id_lettuce", "id_cucumber", "id_corn", "id_beans", "id_apple"],
	"student_center": ["id_flour", "id_butter", "id_sugar", "id_strawberry", "id_chocolate"]
}
# ------------------------------------------------

var current_level: String = ""                 # id da fase, ex.: "bloco_m"
var recipe_ids: Array[String] = []             # ingredientes-alvo da receita
var collected_ids: Array[String] = []          # tudo que foi coletado, na ordem
var correct_count: int = 0                     # acertos únicos
var wrong_count: int = 0                       # erros
var score: int = 0
var unlocked_levels: Array[String] = ["bloco_m"]


## Começa (ou reinicia) uma fase. Zera os contadores da partida.
func start_level(level_id: String, targets: Array) -> void:
	current_level = level_id
	recipe_ids.assign(targets)
	collected_ids.clear()
	correct_count = 0
	wrong_count = 0
	score = 0


## Registra uma coleta. Cada coleta consome uma vaga, acertando ou errando.
## Retorna true se foi acerto único. Com as vagas esgotadas, ignora a coleta.
func register_collection(ingredient_id: String) -> bool:
	if is_collection_full():
		push_warning("GameState: as %d vagas da fase já foram usadas." % SLOTS)
		return false
	var is_hit := ingredient_id in recipe_ids and ingredient_id not in collected_ids
	collected_ids.append(ingredient_id)
	if is_hit:
		correct_count += 1
		score += POINTS_PER_HIT
	else:
		wrong_count += 1
		score += POINTS_PER_MISS
	return is_hit


## true quando as 5 vagas já foram usadas.
func is_collection_full() -> bool:
	return collected_ids.size() >= SLOTS


## PROVISÓRIO: a Sprint 2 (#8) refina o cálculo de Accuracy.
func get_accuracy_percent() -> int:
	return roundi(correct_count * 100.0 / SLOTS)


## PROVISÓRIO: a Sprint 2 (#8) refina a regra de aprovação.
func is_approved() -> bool:
	return get_accuracy_percent() >= APPROVAL_PERCENT


## Só para testar a ResultScreen sem precisar jogar uma partida.
func load_preview_data(success: bool) -> void:
	# Agora utiliza a constante oficial do bloco M
	start_level("bloco_m", RECIPES_BY_STAGE["bloco_m"])
	
	var picks: Array[String] = ["id_onion", "id_tomato", "id_egg", "id_carrot", "id_bread"]
	if not success:
		picks = ["id_onion", "id_tomato", "id_bread", "id_milk", "id_potato"]
		
	for id in picks:
		register_collection(id)
