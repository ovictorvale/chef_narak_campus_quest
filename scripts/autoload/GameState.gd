
extends Node
## Estado compartilhado da partida (autoload).
## Contrato completo em docs/GAMESTATE.md.

const SLOTS := 5               # vagas de coleta por fase
const POINTS_PER_HIT := 10     # acerto único
const POINTS_PER_MISS := -5    # erro
const APPROVAL_PERCENT := 70   # Accuracy mínima para concluir a fase

# Ordem oficial dos blocos.
const STAGE_ORDER = [
	"bloco_m",
	"bloco_t",
	"bloco_h",
	"student_center"
]

# --- DADOS ESTRUTURADOS (Sprint 2 - Issue #6) ---
const INGREDIENTS_DB = {
	# Fase M
	"onion": {"name": "Onion", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/onion_without_background.png"},
	"tomato": {"name": "Tomato", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/tomato_without_background.png"},
	"egg": {"name": "Egg", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/egg_without_background.png"},
	"carrot": {"name": "Carrot", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/carrot_without_background.png"},
	"cheese": {"name": "Cheese", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/cheese_without_background.png"},

	# Fase T
	"bread": {"name": "Bread", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/bread-removebg-preview.png"},
	"milk": {"name": "Milk", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/milk-removebg-preview.png"},
	"chicken": {"name": "Chicken", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/chicken-removebg-preview.png"},
	"potato": {"name": "Potato", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/potato-removebg-preview.png"},
	"rice": {"name": "Rice", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/rice-removebg-preview.png"},

	# Fase H
	"lettuce": {"name": "Lettuce", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/lettuce-removebg-preview.png"},
	"cucumber": {"name": "Cucumber", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/cucumber-removebg-preview.png"},
	"corn": {"name": "Corn", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/corn-removebg-preview.png"},
	"beans": {"name": "Beans", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/beans-removebg-preview.png"},
	"apple": {"name": "Apple", "sprite": "res://assets/ingredients/icons_without_background/bloco_h/apple-removebg-preview.png"},

	# Student Center
	"flour": {"name": "Flour", "sprite": "res://assets/ingredients/icons_without_background/student_center/flour-removebg-preview.png"},
	"butter": {"name": "Butter", "sprite": "res://assets/ingredients/icons_without_background/student_center/butter-removebg-preview.png"},
	"sugar": {"name": "Sugar", "sprite": "res://assets/ingredients/icons_without_background/student_center/sugar-removebg-preview.png"},
	"strawberry": {"name": "Strawberry", "sprite": "res://assets/ingredients/icons_without_background/student_center/strawberry-removebg-preview.png"},
	"chocolate": {"name": "Chocolate", "sprite": "res://assets/ingredients/icons_without_background/student_center/chocolate-removebg-preview.png"}
}

const RECIPES_BY_STAGE = {
	"bloco_m": ["onion", "tomato", "egg", "carrot", "cheese"],
	"bloco_t": ["bread", "milk", "chicken", "potato", "rice"],
	"bloco_h": ["lettuce", "cucumber", "corn", "beans", "apple"],
	"student_center": ["flour", "butter", "sugar", "strawberry", "chocolate"]
}
# ------------------------------------------------

var current_level: String = ""
var recipe_ids: Array[String] = []
var collected_ids: Array[String] = []
var correct_count: int = 0
var wrong_count: int = 0
var score: int = 0
var unlocked_levels: Array[String] = ["bloco_m"]

# Sprint 3: animação de desbloqueio pendente no Campus Map.
var pending_map_transition: String = ""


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
## Validação: só é acerto se o ingrediente pertence à receita (recipe_ids)
## e ainda não foi coletado. Repetir um ingrediente correto conta como erro.
func register_collection(ingredient_id: String) -> bool:
	if is_collection_full():
		push_warning("GameState: as %d vagas da fase já foram usadas." % SLOTS)
		return false

	var belongs_to_recipe := ingredient_id in recipe_ids
	var already_collected := ingredient_id in collected_ids
	var is_hit := belongs_to_recipe and not already_collected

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


## Accuracy = acertos únicos / quantidade de alvos × 100 (arredondado).
## Sem receita carregada, devolve 0.
func get_accuracy_percent() -> int:
	var targets := recipe_ids.size()
	if targets == 0:
		return 0
	return roundi(correct_count * 100.0 / targets)


## Aprovação depende SÓ da Accuracy (>= 70%). O score é informativo e
## nunca substitui a Accuracy.
func is_approved() -> bool:
	return get_accuracy_percent() >= APPROVAL_PERCENT


## Id do próximo bloco na ordem oficial.
## Devolve "" se o bloco for o último ou não existir.
func get_next_level_id(level_id: String) -> String:
	var index: int = STAGE_ORDER.find(level_id)

	if index == -1 or index + 1 >= STAGE_ORDER.size():
		return ""

	return STAGE_ORDER[index + 1]


## Sucesso: libera somente o próximo bloco.
## Registra a animação pendente apenas se houver novo desbloqueio.
func unlock_next_level() -> String:
	var next_id: String = get_next_level_id(current_level)

	if next_id.is_empty() or next_id in unlocked_levels:
		return ""

	unlocked_levels.append(next_id)
	pending_map_transition = next_id

	return next_id


## Entrega a transição pendente e impede sua repetição.
func consume_pending_map_transition() -> String:
	var transition_id: String = pending_map_transition
	pending_map_transition = ""
	return transition_id


## Falha: prepara uma nova tentativa do MESMO bloco. Zera acertos, erros,
## score e itens coletados; a receita volta a ser a do bloco.
func restart_current_level() -> void:
	if not RECIPES_BY_STAGE.has(current_level):
		return

	start_level(current_level, RECIPES_BY_STAGE[current_level])


## Só para testar a ResultScreen sem jogar uma partida.
## `hits` = quantos ingredientes corretos (0 a 5); o resto são erros.
func load_preview_data(hits: int) -> void:
	# Pega os alvos do bloco M e usa o bloco T como banco de erros.
	var targets: Array = RECIPES_BY_STAGE["bloco_m"]
	var wrongs: Array = RECIPES_BY_STAGE["bloco_t"]

	start_level("bloco_m", targets)
	hits = clampi(hits, 0, SLOTS)

	for i in SLOTS:
		register_collection(targets[i] if i < hits else wrongs[i])
