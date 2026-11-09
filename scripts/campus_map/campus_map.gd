
extends Control

# Ordem de progressão dos blocos
const STAGE_ORDER = [
	"bloco_m",
	"bloco_t",
	"bloco_h",
	"student_center"
]

# Imagens dos indicadores
const ICON_AVAILABLE = preload("res://assets/map/marcador_star.png")
const ICON_CURRENT = preload("res://assets/map/marcador_arrow.png")
const ICON_COMPLETED = preload("res://assets/map/marcador_check.png")
const ICON_LOCKED = preload("res://assets/map/marcador_lock.png")

# TESTES TEMPORÁRIOS
# 0 = funcionamento normal
# 1 = simular Block M concluído
# 2 = simular Block T como bloco atual
# Restaurar para 0 antes do commit.
const TEST_SCENARIO := 2

# Referências aos botões da cena
@onready var block_m_button: Button = $MenuContent/Content/BlockMButton
@onready var block_t_button: Button = $MenuContent/Content/BlockTButton
@onready var block_h_button: Button = $MenuContent/Content/BlockHButton
@onready var student_center_button: Button = $MenuContent/Content/StudentCenterButton


func _ready() -> void:
	# Simula o progresso apenas quando um teste está ativado.
	_apply_test_scenario()

	# Configura cada bloco.
	_configure_block(block_m_button, "bloco_m")
	_configure_block(block_t_button, "bloco_t")
	_configure_block(block_h_button, "bloco_h")
	_configure_block(student_center_button, "student_center")


# Simulação temporária para validar os indicadores.
func _apply_test_scenario() -> void:
	match TEST_SCENARIO:
		1:
			# Block M concluído; Block T liberado.
			GameState.unlocked_levels.assign([
				"bloco_m",
				"bloco_t"
			])
			GameState.current_level = "bloco_m"

		2:
			# Block M concluído; Block T selecionado.
			GameState.unlocked_levels.assign([
				"bloco_m",
				"bloco_t"
			])
			GameState.current_level = "bloco_t"


# Configura o botão e o indicador de cada bloco.
func _configure_block(button: Button, stage_id: String) -> void:
	var unlocked: bool = stage_id in GameState.unlocked_levels
	var status_icon: TextureRect = button.get_node("StatusIcon")

	# Bloqueia a interação quando necessário.
	button.disabled = not unlocked

	if not unlocked:
		button.tooltip_text = "Locked"
		status_icon.texture = ICON_LOCKED
		return

	# Verifica se um bloco posterior já está desbloqueado.
	# Neste caso, consideramos o bloco anterior concluído.
	var completed: bool = false
	var stage_index: int = STAGE_ORDER.find(stage_id)

	for i in range(stage_index + 1, STAGE_ORDER.size()):
		if STAGE_ORDER[i] in GameState.unlocked_levels:
			completed = true
			break

	# Completed tem prioridade sobre Current.
	if completed:
		status_icon.texture = ICON_COMPLETED
		button.tooltip_text = "Completed"

	elif stage_id == GameState.current_level:
		status_icon.texture = ICON_CURRENT
		button.tooltip_text = "Current"

	else:
		status_icon.texture = ICON_AVAILABLE
		button.tooltip_text = "Available"

	# Conecta o botão à seleção do bloco.
	button.pressed.connect(_on_stage_selected.bind(stage_id))


# Executada quando o jogador seleciona um bloco.
func _on_stage_selected(stage_id: String) -> void:
	# Proteção contra acesso a blocos bloqueados.
	if stage_id not in GameState.unlocked_levels:
		return

	# Registra o bloco escolhido.
	GameState.current_level = stage_id

	print("Selected block: ", stage_id)

	# Abre a tela de memorização.
	get_tree().change_scene_to_file(
		"res://scenes/recipe_preview/RecipePreview.tscn"
	)


# Retorna ao menu principal.
func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(
		"res://scenes/main_menu/MainMenu.tscn"
	)
