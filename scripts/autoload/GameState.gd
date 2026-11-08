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
## Retorna true se foi acerto único.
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
	start_level("bloco_m", ["onion", "tomato", "egg", "carrot", "cheese"])
	var picks: Array[String] = ["onion", "tomato", "egg", "carrot", "bread"]
	if not success:
		picks = ["onion", "tomato", "bread", "milk", "potato"]
	for id in picks:
		register_collection(id)
