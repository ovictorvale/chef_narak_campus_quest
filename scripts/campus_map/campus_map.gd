
extends Control

# Ordem oficial de progressao dos blocos.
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
	# Atualiza os indicadores e bloqueios.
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

	# Verifica se alguma vitoria gerou uma transicao.
	_check_pending_transition()


func _process(_delta: float) -> void:
	if not _is_moving:
		return

	var current_x: float = narak_sprite.global_position.x
	var movement_x: float = current_x - _previous_x

	if absf(movement_x) > 0.15:
		narak_sprite.flip_h = movement_x < 0.0

	narak_sprite.rotation = 0.0
	_previous_x = current_x


func _configure_block(button: Button, stage_id: String) -> void:
	var unlocked: bool = stage_id in GameState.unlocked_levels
	var completed: bool = stage_id in GameState.completed_levels
	var status_icon: TextureRect = button.get_node("StatusIcon")

	button.disabled = not unlocked

	if not unlocked:
		button.tooltip_text = "Locked"
		status_icon.texture = ICON_LOCKED

	elif completed:
		# Sprint 4: consulta a conclusao salva no GameState.
		# Funciona inclusive no ultimo bloco.
		button.tooltip_text = "Completed"
		status_icon.texture = ICON_COMPLETED

	elif stage_id == GameState.current_level:
		button.tooltip_text = "Current"
		status_icon.texture = ICON_CURRENT

	else:
		button.tooltip_text = "Available"
		status_icon.texture = ICON_AVAILABLE

	if unlocked:
		button.pressed.connect(
			_on_stage_selected.bind(stage_id)
		)


func _check_pending_transition() -> void:
	var next_level: String = GameState.pending_map_transition

	if next_level.is_empty():
		return

	if next_level not in GameState.unlocked_levels:
		push_warning(
			"CampusMap: transicao pendente para bloco bloqueado."
		)
		return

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

	GameState.consume_pending_map_transition()

	print("New block unlocked: ", next_level)
	print("Starting map transition: ", selected_path.name)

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

	var follow: PathFollow2D = _get_follow_for_path(path)

	follow.rotates = false
	follow.loop = false
	follow.rotation = 0.0
	follow.scale = Vector2.ONE
	follow.progress_ratio = 0.0

	if narak_sprite.get_parent() != follow:
		narak_sprite.reparent(follow, false)

	narak_sprite.position = Vector2(0.0, -15.0)
	narak_sprite.rotation = 0.0
	narak_sprite.skew = 0.0

	narak_sprite.visible = true
	narak_sprite.play("walk")

	_previous_x = narak_sprite.global_position.x

	var duration: float = path_length / maxf(narak_speed, 1.0)

	var tween: Tween = create_tween()

	tween.tween_property(
		follow,
		"progress_ratio",
		1.0,
		duration
	).set_trans(Tween.TRANS_LINEAR)

	await tween.finished

	narak_sprite.rotation = 0.0
	narak_sprite.play("idle")

	_is_moving = false

	print("Map transition completed: ", path.name)


func _get_follow_for_path(path: Path2D) -> PathFollow2D:
	if path == path_m_to_t:
		return original_follow

	var follow: PathFollow2D = path.get_node_or_null(
		"RuntimeNarakFollow"
	) as PathFollow2D

	if follow == null:
		follow = PathFollow2D.new()
		follow.name = "RuntimeNarakFollow"
		path.add_child(follow)

	return follow


func _on_stage_selected(stage_id: String) -> void:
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
