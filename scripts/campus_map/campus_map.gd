
extends Control

# Ordem oficial de progressão dos blocos.
const STAGE_ORDER = [
	"bloco_m",
	"bloco_t",
	"bloco_h",
	"student_center"
]

# Indicadores visuais dos blocos.
const ICON_AVAILABLE = preload("res://assets/map/marcador_star.png")
const ICON_CURRENT = preload("res://assets/map/marcador_arrow.png")
const ICON_COMPLETED = preload("res://assets/map/marcador_check.png")
const ICON_LOCKED = preload("res://assets/map/marcador_lock.png")

# Velocidade da caminhada no mapa.
@export_range(60.0, 400.0, 10.0)
var narak_speed: float = 160.0

# Referencias aos botoes.
@onready var block_m_button: Button = $MenuContent/Content/BlockMButton
@onready var block_t_button: Button = $MenuContent/Content/BlockTButton
@onready var block_h_button: Button = $MenuContent/Content/BlockHButton
@onready var student_center_button: Button = $MenuContent/Content/StudentCenterButton

# Caminhos da progressao.
@onready var path_m_to_t: Path2D = $MapProgress/PathMToT
@onready var path_t_to_h: Path2D = $MapProgress/PathTToH
@onready var path_h_to_center: Path2D = $MapProgress/PathHToStudentCenter

# Personagem animado.
@onready var original_follow: PathFollow2D = $MapProgress/PathMToT/NarakFollow
@onready var narak_sprite: AnimatedSprite2D = $MapProgress/PathMToT/NarakFollow/NarakSprite

var _is_moving: bool = false
var _previous_x: float = 0.0


func _ready() -> void:
	# Atualiza os indicadores e bloqueios dos quatro blocos.
	_configure_block(block_m_button, "bloco_m")
	_configure_block(block_t_button, "bloco_t")
	_configure_block(block_h_button, "bloco_h")
	_configure_block(student_center_button, "student_center")

	# Prepara o personagem sem executar caminhada.
	original_follow.rotates = false
	original_follow.loop = false
	original_follow.rotation = 0.0

	narak_sprite.rotation = 0.0
	narak_sprite.skew = 0.0
	narak_sprite.visible = false

	# Verifica se alguma vitoria gerou uma nova transicao.
	_check_pending_transition()


func _process(_delta: float) -> void:
	if not _is_moving:
		return

	# Acompanha a direcao horizontal da caminhada.
	var current_x: float = narak_sprite.global_position.x
	var movement_x: float = current_x - _previous_x

	if absf(movement_x) > 0.15:
		narak_sprite.flip_h = movement_x < 0.0

	# Impede que o Narak fique inclinado.
	narak_sprite.rotation = 0.0

	_previous_x = current_x


func _configure_block(button: Button, stage_id: String) -> void:
	var unlocked: bool = stage_id in GameState.unlocked_levels
	var status_icon: TextureRect = button.get_node("StatusIcon")

	button.disabled = not unlocked

	if not unlocked:
		button.tooltip_text = "Locked"
		status_icon.texture = ICON_LOCKED
		return

	# Um bloco anterior e considerado concluido
	# quando o bloco seguinte ja foi desbloqueado.
	var completed: bool = false
	var stage_index: int = STAGE_ORDER.find(stage_id)

	for i in range(stage_index + 1, STAGE_ORDER.size()):
		if STAGE_ORDER[i] in GameState.unlocked_levels:
			completed = true
			break

	if completed:
		status_icon.texture = ICON_COMPLETED
		button.tooltip_text = "Completed"

	elif stage_id == GameState.current_level:
		status_icon.texture = ICON_CURRENT
		button.tooltip_text = "Current"

	else:
		status_icon.texture = ICON_AVAILABLE
		button.tooltip_text = "Available"

	button.pressed.connect(_on_stage_selected.bind(stage_id))


func _check_pending_transition() -> void:
	# Consulta o bloco que acabou de ser desbloqueado.
	var next_level: String = GameState.pending_map_transition

	# Nenhuma progressao pendente: mapa abre normalmente.
	if next_level.is_empty():
		return

	# Garante que o destino esteja realmente desbloqueado.
	if next_level not in GameState.unlocked_levels:
		push_warning(
			"CampusMap: transicao pendente para bloco bloqueado."
		)
		return

	# Identifica qual caminho corresponde ao novo bloco.
	var selected_path: Path2D = _get_path_for_level(next_level)

	if selected_path == null:
		push_warning(
			"CampusMap: caminho nao encontrado para " + next_level
		)
		return

	if selected_path.curve == null:
		push_warning("CampusMap: caminho sem Curve2D.")
		return

	if selected_path.curve.get_baked_length() <= 0.0:
		push_warning("CampusMap: caminho sem comprimento.")
		return

	# Consome a transicao para evitar repeticoes futuras.
	GameState.consume_pending_map_transition()

	print("New block unlocked: ", next_level)
	print("Starting map transition: ", selected_path.name)

	# Inicia a animacao quando a cena estiver pronta.
	_animate_route.call_deferred(selected_path)


func _get_path_for_level(level_id: String) -> Path2D:
	match level_id:
		"bloco_t":
			return path_m_to_t

		"bloco_h":
			return path_t_to_h

		"student_center":
			return path_h_to_center

	return null


func _animate_route(path: Path2D) -> void:
	if _is_moving:
		return

	if path.curve == null:
		return

	var path_length: float = path.curve.get_baked_length()

	if path_length <= 0.0:
		return

	_is_moving = true

	# Seleciona o seguidor correspondente ao caminho.
	var follow: PathFollow2D = _get_follow_for_path(path)

	follow.rotates = false
	follow.loop = false
	follow.rotation = 0.0
	follow.scale = Vector2.ONE
	follow.progress_ratio = 0.0

	# Reutiliza o mesmo Narak.
	if narak_sprite.get_parent() != follow:
		narak_sprite.reparent(follow, false)

	# Mantem o personagem em pe e alinhado ao caminho.
	narak_sprite.position = Vector2(0.0, -15.0)
	narak_sprite.rotation = 0.0
	narak_sprite.skew = 0.0

	narak_sprite.visible = true
	narak_sprite.play("walk")

	_previous_x = narak_sprite.global_position.x

	# Tempo baseado no comprimento do percurso.
	var duration: float = path_length / maxf(narak_speed, 1.0)

	var tween: Tween = create_tween()

	tween.tween_property(
		follow,
		"progress_ratio",
		1.0,
		duration
	).set_trans(Tween.TRANS_LINEAR)

	await tween.finished

	# O Narak para quando chega ao novo bloco.
	narak_sprite.rotation = 0.0
	narak_sprite.play("idle")

	_is_moving = false

	print("Map transition completed: ", path.name)


func _get_follow_for_path(path: Path2D) -> PathFollow2D:
	# Primeiro caminho utiliza o seguidor ja existente.
	if path == path_m_to_t:
		return original_follow

	# Outros caminhos utilizam um seguidor temporario.
	var follow: PathFollow2D = path.get_node_or_null(
		"RuntimeNarakFollow"
	) as PathFollow2D

	if follow == null:
		follow = PathFollow2D.new()
		follow.name = "RuntimeNarakFollow"
		path.add_child(follow)

	return follow


func _on_stage_selected(stage_id: String) -> void:
	# Bloqueia a selecao durante a animacao.
	if _is_moving:
		return

	if stage_id not in GameState.unlocked_levels:
		return

	GameState.current_level = stage_id

	print("Selected block: ", stage_id)

	get_tree().change_scene_to_file(
		"res://scenes/recipe_preview/RecipePreview.tscn"
	)


func _on_back_button_pressed() -> void:
	if _is_moving:
		return

	get_tree().change_scene_to_file(
		"res://scenes/main_menu/MainMenu.tscn"
	)
