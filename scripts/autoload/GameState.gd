extends Node
## Estado compartilhado da partida (autoload).
## Contrato completo em docs/GAMESTATE.md.

const SLOTS := 5               # vagas de coleta por fase
const POINTS_PER_HIT := 10     # acerto único
const POINTS_PER_MISS := -5    # erro
const APPROVAL_PERCENT := 70   # Accuracy mínima para concluir a fase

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


## Só para testar a ResultScreen sem jogar uma partida.
## `hits` = quantos ingredientes corretos (0 a 5); o resto são erros.
func load_preview_data(hits: int) -> void:
	var targets: Array[String] = ["onion", "tomato", "egg", "carrot", "cheese"]
	var wrongs: Array[String] = ["bread", "milk", "potato", "rice", "flour"]
	start_level("bloco_m", targets)
	hits = clampi(hits, 0, SLOTS)
	for i in SLOTS:
		register_collection(targets[i] if i < hits else wrongs[i])
