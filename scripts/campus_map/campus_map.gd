extends Control

const STAGE_ORDER = [
	"bloco_m",
	"bloco_t",
	"bloco_h",
	"student_center"
]

const ICON_AVAILABLE = preload("res://assets/map/marcador_star.png")
const ICON_CURRENT = preload("res://assets/map/marcador_arrow.png")
const ICON_COMPLETED = preload("res://assets/map/marcador_check.png")
const ICON_LOCKED = preload("res://assets/map/marcador_lock.png")

@export_range(60.0, 400.0, 10.0)
var narak_speed: float = 160.0

@onready var header_panel: Panel = $MenuContent/Content/HeaderPanel
@onready var map_title_label: Label = $"MenuContent/Content/Campus Map"
@onready var subtitle_label: Label = $MenuContent/Content/Subtitle
@onready var back_button: Button = $MenuContent/Content/BackButton

@onready var block_m_button: Button = $MenuContent/Content/BlockMButton
@onready var block_t_button: Button = $MenuContent/Content/BlockTButton
@onready var block_h_button: Button = $MenuContent/Content/BlockHButton
@onready var student_center_button: Button = $MenuContent/Content/StudentCenterButton

@onready var path_m_to_t: Path2D = $MapProgress/PathMToT
@onready var path_t_to_h: Path2D = $MapProgress/PathTToH
@onready var path_h_to_center: Path2D = $MapProgress/PathHToStudentCenter

@onready var original_follow: PathFollow2D = $MapProgress/PathMToT/NarakFollow
@onready var narak_sprite: AnimatedSprite2D = $MapProgress/PathMToT/NarakFollow/NarakSprite

var _is_moving: bool = false
var _previous_x: float = 0.0


func _ready() -> void:
	AudioManager.play_bgm("mapa")
	student_center_button.text = student_center_button.text.strip_edges()

	_configure_block(block_m_button, "bloco_m")
	_configure_block(block_t_button, "bloco_t")
	_configure_block(block_h_button, "bloco_h")
	_configure_block(student_center_button, "student_center")

	_apply_accessibility_styles()

	original_follow.rotates = false
	original_follow.loop = false
	original_follow.rotation = 0.0

	narak_sprite.rotation = 0.0
	narak_sprite.skew = 0.0
	narak_sprite.visible = false

	_check_pending_transition()


func _apply_accessibility_styles() -> void:
	var button_font_size: int = 21 if GameState.large_text_enabled else 17
	var subtitle_font_size: int = 23 if GameState.large_text_enabled else 20

	subtitle_label.add_theme_font_size_override("font_size", subtitle_font_size)
	back_button.add_theme_font_size_override("font_size", 23 if GameState.large_text_enabled else 20)

	var stage_buttons: Array[Button] = [
		block_m_button,
		block_t_button,
		block_h_button,
		student_center_button
	]
	for btn in stage_buttons:
		btn.add_theme_font_size_override("font_size", button_font_size)
		btn.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	if GameState.high_contrast_enabled:
		var hc_header := StyleBoxFlat.new()
		hc_header.bg_color = Color(0.03, 0.06, 0.11, 0.97)
		hc_header.border_width_left = 4
		hc_header.border_width_top = 4
		hc_header.border_width_right = 4
		hc_header.border_width_bottom = 4
		hc_header.border_color = Color(1.0, 0.90, 0.45, 1.0)
		hc_header.corner_radius_top_left = 12
		hc_header.corner_radius_top_right = 12
		hc_header.corner_radius_bottom_right = 12
		hc_header.corner_radius_bottom_left = 12
		header_panel.add_theme_stylebox_override("panel", hc_header)
		map_title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		subtitle_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.72))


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
		button.tooltip_text = "Completed"
		status_icon.texture = ICON_COMPLETED
	elif stage_id == GameState.current_level:
		button.tooltip_text = "Current"
		status_icon.texture = ICON_CURRENT
	else:
		button.tooltip_text = "Available"
		status_icon.texture = ICON_AVAILABLE

	if unlocked and not button.pressed.is_connected(_on_stage_selected.bind(stage_id)):
		button.pressed.connect(_on_stage_selected.bind(stage_id))


func _check_pending_transition() -> void:
	var next_level: String = GameState.pending_map_transition

	if next_level.is_empty():
		return

	if next_level not in GameState.unlocked_levels:
		push_warning("CampusMap: transicao pendente para bloco bloqueado.")
		return

	var selected_path: Path2D = _get_path_for_level(next_level)

	if selected_path == null or selected_path.curve == null or selected_path.curve.get_baked_length() <= 0.0:
		return

	GameState.consume_pending_map_transition()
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
	if _is_moving or path.curve == null:
		return

	var path_length: float = path.curve.get_baked_length()
	if path_length <= 0.0:
		return

	var follow: PathFollow2D = _get_follow_for_path(path)
	follow.rotates = false
	follow.loop = false
	follow.rotation = 0.0
	follow.scale = Vector2.ONE

	if narak_sprite.get_parent() != follow:
		narak_sprite.reparent(follow, false)

	narak_sprite.position = Vector2(0.0, -15.0)
	narak_sprite.rotation = 0.0
	narak_sprite.skew = 0.0
	narak_sprite.visible = true

	# Reducao de animacoes decorativas: posiciona diretamente no destino.
	if GameState.reduce_animations_enabled:
		follow.progress_ratio = 1.0
		narak_sprite.play("idle")
		narak_sprite.stop()
		return

	_is_moving = true
	follow.progress_ratio = 0.0
	narak_sprite.play("walk")

	_previous_x = narak_sprite.global_position.x

	var duration: float = path_length / maxf(narak_speed, 1.0)
	var tween: Tween = create_tween()
	tween.tween_property(follow, "progress_ratio", 1.0, duration).set_trans(Tween.TRANS_LINEAR)

	await tween.finished

	narak_sprite.rotation = 0.0
	narak_sprite.play("idle")
	_is_moving = false


func _get_follow_for_path(path: Path2D) -> PathFollow2D:
	if path == path_m_to_t:
		return original_follow

	var follow: PathFollow2D = path.get_node_or_null("RuntimeNarakFollow") as PathFollow2D
	if follow == null:
		follow = PathFollow2D.new()
		follow.name = "RuntimeNarakFollow"
		path.add_child(follow)

	return follow


func _on_stage_selected(stage_id: String) -> void:
	if _is_moving or stage_id not in GameState.unlocked_levels:
		return

	GameState.current_level = stage_id
	get_tree().change_scene_to_file("res://scenes/recipe_preview/RecipePreview.tscn")


func _on_back_button_pressed() -> void:
	if _is_moving:
		return

	get_tree().change_scene_to_file("res://scenes/main_menu/MainMenu.tscn")
