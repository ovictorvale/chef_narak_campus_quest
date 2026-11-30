extends Node
## Estado compartilhado da partida (autoload).

const SLOTS := 5
const POINTS_PER_HIT := 10
const POINTS_PER_MISS := -5
const APPROVAL_PERCENT := 70

const DEFAULT_MEMORIZATION_SECONDS: float = 10.0
const EXTENDED_MEMORIZATION_SECONDS: float = 15.0

# Sprint 4 - Issue #13: persistencia do progresso.
const SAVE_PATH: String = "user://progress.json"
const SAVE_VERSION: int = 1

# Sprint 5: persistencia das opcoes de foco e acessibilidade.
const SETTINGS_PATH: String = "user://settings.json"

const STAGE_ORDER = [
	"bloco_m",
	"bloco_t",
	"bloco_h",
	"student_center"
]

const INGREDIENTS_DB = {
	# Bloco M
	"onion": {"name": "Onion", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/onion-removebg-preview.png"},
	"tomato": {"name": "Tomato", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/tomato-removebg-preview.png"},
	"egg": {"name": "Egg", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/egg-removebg-preview.png"},
	"carrot": {"name": "Carrot", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/carrot-removebg-preview.png"},
	"cheese": {"name": "Cheese", "sprite": "res://assets/ingredients/icons_without_background/bloco_m/cheese-removebg-preview.png"},

	# Bloco T
	"bread": {"name": "Bread", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/bread-removebg-preview.png"},
	"milk": {"name": "Milk", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/milk-removebg-preview.png"},
	"chicken": {"name": "Chicken", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/chicken-removebg-preview.png"},
	"potato": {"name": "Potato", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/potato-removebg-preview.png"},
	"rice": {"name": "Rice", "sprite": "res://assets/ingredients/icons_without_background/bloco_t/rice-removebg-preview.png"},

	# Bloco H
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

var current_level: String = ""
var recipe_ids: Array[String] = []
var collected_ids: Array[String] = []
var correct_count: int = 0
var wrong_count: int = 0
var score: int = 0

var unlocked_levels: Array[String] = ["bloco_m"]
var completed_levels: Array[String] = []

var pending_map_transition: String = ""

# Opcoes de foco e acessibilidade (Sprint 5)
var extended_memorization_enabled: bool = false
var large_text_enabled: bool = false
var high_contrast_enabled: bool = false
var reduce_animations_enabled: bool = false


func _ready() -> void:
	load_settings()


# --------------------------------------------------
# SPRINT 5 - OPCOES DE FOCO E ACESSIBILIDADE
# --------------------------------------------------

func get_memorization_seconds() -> float:
	return EXTENDED_MEMORIZATION_SECONDS if extended_memorization_enabled else DEFAULT_MEMORIZATION_SECONDS


func reset_accessibility_settings() -> void:
	extended_memorization_enabled = false
	large_text_enabled = false
	high_contrast_enabled = false
	reduce_animations_enabled = false
	save_settings()


func save_settings() -> bool:
	var settings_data: Dictionary = {
		"extended_memorization_enabled": extended_memorization_enabled,
		"large_text_enabled": large_text_enabled,
		"high_contrast_enabled": high_contrast_enabled,
		"reduce_animations_enabled": reduce_animations_enabled
	}

	var file: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("GameState: falha ao salvar opcoes de acessibilidade.")
		return false

	file.store_string(JSON.stringify(settings_data, "\t"))
	file.flush()
	file.close()
	return true


func load_settings() -> bool:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return false

	var file: FileAccess = FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return false

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if not (parsed is Dictionary):
		return false

	extended_memorization_enabled = bool(parsed.get("extended_memorization_enabled", false))
	large_text_enabled = bool(parsed.get("large_text_enabled", false))
	high_contrast_enabled = bool(parsed.get("high_contrast_enabled", false))
	reduce_animations_enabled = bool(parsed.get("reduce_animations_enabled", false))
	return true


# --------------------------------------------------
# PARTIDA E COLETA
# --------------------------------------------------

func start_level(level_id: String, targets: Array) -> void:
	current_level = level_id
	recipe_ids.assign(targets)
	collected_ids.clear()
	correct_count = 0
	wrong_count = 0
	score = 0


func register_collection(ingredient_id: String) -> bool:
	if is_collection_full():
		push_warning(
			"GameState: as %d vagas da fase ja foram usadas." % SLOTS
		)
		return false

	var belongs_to_recipe: bool = ingredient_id in recipe_ids
	var already_collected: bool = ingredient_id in collected_ids
	var is_hit: bool = belongs_to_recipe and not already_collected

	collected_ids.append(ingredient_id)

	if is_hit:
		correct_count += 1
		score += POINTS_PER_HIT
	else:
		wrong_count += 1
		score += POINTS_PER_MISS

	return is_hit


func is_collection_full() -> bool:
	return collected_ids.size() >= SLOTS


func get_accuracy_percent() -> int:
	var targets: int = recipe_ids.size()

	if targets == 0:
		return 0

	return roundi(correct_count * 100.0 / targets)


func is_approved() -> bool:
	return get_accuracy_percent() >= APPROVAL_PERCENT


# --------------------------------------------------
# PROGRESSAO ENTRE BLOCOS
# --------------------------------------------------

func get_next_level_id(level_id: String) -> String:
	var index: int = STAGE_ORDER.find(level_id)

	if index == -1 or index + 1 >= STAGE_ORDER.size():
		return ""

	return STAGE_ORDER[index + 1]


# true se `level_id` (ou o bloco atual) e o ultimo bloco da progressao.
func is_last_level(level_id: String = "") -> bool:
	var id_to_check: String = current_level if level_id.is_empty() else level_id

	return not id_to_check.is_empty() and id_to_check == STAGE_ORDER.back()


func unlock_next_level() -> String:
	var next_id: String = get_next_level_id(current_level)

	if next_id.is_empty() or next_id in unlocked_levels:
		return ""

	unlocked_levels.append(next_id)
	pending_map_transition = next_id

	return next_id


func consume_pending_map_transition() -> String:
	var transition_id: String = pending_map_transition
	pending_map_transition = ""
	return transition_id


func restart_current_level() -> void:
	if not RECIPES_BY_STAGE.has(current_level):
		return

	start_level(current_level, RECIPES_BY_STAGE[current_level])


func record_victory() -> bool:
	if not is_approved():
		return false

	if current_level not in unlocked_levels:
		return false

	if current_level not in completed_levels:
		completed_levels.append(current_level)

	unlock_next_level()

	return save_progress()


# --------------------------------------------------
# SPRINT 4 - SALVAMENTO
# --------------------------------------------------

func reset_progress() -> void:
	current_level = ""
	recipe_ids.clear()
	collected_ids.clear()

	correct_count = 0
	wrong_count = 0
	score = 0

	unlocked_levels.assign(["bloco_m"])
	completed_levels.clear()
	pending_map_transition = ""


func new_game() -> bool:
	reset_progress()
	return save_progress()


func save_progress() -> bool:
	var save_data: Dictionary = {
		"version": SAVE_VERSION,
		"unlocked_levels": unlocked_levels.duplicate(),
		"completed_levels": completed_levels.duplicate()
	}

	var file: FileAccess = FileAccess.open(
		SAVE_PATH,
		FileAccess.WRITE
	)

	if file == null:
		push_error(
			"GameState: falha ao salvar: " +
			error_string(FileAccess.get_open_error())
		)
		return false

	file.store_string(JSON.stringify(save_data, "\t"))
	file.flush()
	file.close()

	return true


func load_progress() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false

	var file: FileAccess = FileAccess.open(
		SAVE_PATH,
		FileAccess.READ
	)

	if file == null:
		push_error(
			"GameState: falha ao abrir save: " +
			error_string(FileAccess.get_open_error())
		)
		return false

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if not (parsed is Dictionary):
		push_warning("GameState: arquivo de save invalido.")
		return false

	var version_value: Variant = parsed.get("version", null)

	if not (version_value is int or version_value is float):
		push_warning("GameState: versao de save invalida.")
		return false

	if version_value != SAVE_VERSION:
		push_warning("GameState: versao de save nao suportada.")
		return false

	var saved_unlocked: Variant = parsed.get("unlocked_levels", null)
	var saved_completed: Variant = parsed.get("completed_levels", null)

	if not (saved_unlocked is Array) or not (saved_completed is Array):
		push_warning("GameState: listas de progresso invalidas.")
		return false

	if not _is_valid_save(saved_unlocked, saved_completed):
		push_warning("GameState: progressao inconsistente no save.")
		return false

	reset_progress()

	unlocked_levels.assign(saved_unlocked)
	completed_levels.assign(saved_completed)
	pending_map_transition = ""
	current_level = unlocked_levels.back()

	return true


func _is_valid_save(
	saved_unlocked: Array,
	saved_completed: Array
) -> bool:
	if saved_unlocked.is_empty():
		return false

	if saved_unlocked.size() > STAGE_ORDER.size():
		return false

	if saved_completed.size() > STAGE_ORDER.size():
		return false

	for i in range(saved_unlocked.size()):
		if not (saved_unlocked[i] is String):
			return false
		if saved_unlocked[i] != STAGE_ORDER[i]:
			return false

	for i in range(saved_completed.size()):
		if not (saved_completed[i] is String):
			return false
		if saved_completed[i] != STAGE_ORDER[i]:
			return false

	var expected_unlocked_count: int = mini(
		saved_completed.size() + 1,
		STAGE_ORDER.size()
	)

	return saved_unlocked.size() == expected_unlocked_count


# --------------------------------------------------
# DADOS DE TESTE DA RESULTSCREEN
# --------------------------------------------------

func load_preview_data(hits: int) -> void:
	var targets: Array = RECIPES_BY_STAGE["bloco_m"]
	var wrongs: Array = RECIPES_BY_STAGE["bloco_t"]

	start_level("bloco_m", targets)
	hits = clampi(hits, 0, SLOTS)

	for i in SLOTS:
		register_collection(
			targets[i] if i < hits else wrongs[i]
		)
