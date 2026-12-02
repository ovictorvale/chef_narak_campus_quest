extends Control

## Dados simulados para testar a cena isoladamente com F6.
@export_range(0, 5) var preview_hits: int = 4

## Bloco simulado no F6. Use "student_center" para ver o botao Finish.
@export var preview_level: String = "bloco_m"

const RECIPE_PREVIEW_SCENE := "res://scenes/recipe_preview/RecipePreview.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"
const ENDING_SCENE := "res://scenes/ending/Ending.tscn"

const ICON_APPROVED: Texture2D = preload("res://assets/ui/icons/icone_check.png")
const ICON_REJECTED: Texture2D = preload("res://assets/ui/icons/icone_close.png")

# Cores translucidas por cima da imagem de fundo.
const VICTORY_COLOR := Color(0.10, 0.40, 0.18, 0.45)
const DEFEAT_COLOR := Color(0.55, 0.12, 0.12, 0.50)

@onready var background: ColorRect = $Background
@onready var panel: PanelContainer = $CenterContainer/Panel
@onready var content: VBoxContainer = $CenterContainer/Panel/Margin/Content
@onready var title_label: Label = $CenterContainer/Panel/Margin/Content/TitleLabel
@onready var hits_label: Label = $CenterContainer/Panel/Margin/Content/HitsLabel
@onready var accuracy_label: Label = $CenterContainer/Panel/Margin/Content/AccuracyLabel
@onready var score_label: Label = $CenterContainer/Panel/Margin/Content/ScoreLabel
@onready var retry_button: Button = $CenterContainer/Panel/Margin/Content/Buttons/RetryButton
@onready var map_button: Button = $CenterContainer/Panel/Margin/Content/Buttons/MapButton
@onready var narak_sprite: AnimatedSprite2D = $CenterContainer/Panel/Margin/Content/NarakHolder/NarakSprite

var _result_icon: TextureRect
var _status_badge: Label


func _ready() -> void:
	_setup_accessible_feedback()

	# Identifica execucao isolada da ResultScreen (F6).
	var is_preview_mode: bool = GameState.recipe_ids.is_empty()

	if is_preview_mode:
		GameState.load_preview_data(preview_hits)
		GameState.current_level = preview_level

	var approved: bool = GameState.is_approved()

	if approved and not is_preview_mode:
		# Registra o bloco concluido, desbloqueia o proximo
		# e salva automaticamente em user://progress.json.
		var saved_successfully: bool = GameState.record_victory()

		if not saved_successfully:
			push_warning(
				"ResultScreen: nao foi possivel salvar o progresso."
			)

	_show_result(approved)


func _setup_accessible_feedback() -> void:
	var badge_row := HBoxContainer.new()
	badge_row.name = "AccessibleBadgeRow"
	badge_row.alignment = BoxContainer.ALIGNMENT_CENTER
	badge_row.add_theme_constant_override("separation", 10)
	content.add_child(badge_row)
	content.move_child(badge_row, title_label.get_index())

	_result_icon = TextureRect.new()
	_result_icon.name = "ResultIcon"
	_result_icon.custom_minimum_size = Vector2(28, 28)
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	badge_row.add_child(_result_icon)

	_status_badge = Label.new()
	_status_badge.name = "StatusBadgeLabel"
	_status_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_row.add_child(_status_badge)

	var title_size: int = 38 if GameState.large_text_enabled else 32
	var body_size: int = 24 if GameState.large_text_enabled else 20
	var badge_size: int = 22 if GameState.large_text_enabled else 18

	title_label.add_theme_font_size_override("font_size", title_size)
	_status_badge.add_theme_font_size_override("font_size", badge_size)
	hits_label.add_theme_font_size_override("font_size", body_size)
	accuracy_label.add_theme_font_size_override("font_size", body_size)
	score_label.add_theme_font_size_override("font_size", body_size)
	retry_button.add_theme_font_size_override("font_size", body_size)
	map_button.add_theme_font_size_override("font_size", body_size)


func _show_result(approved: bool) -> void:
	AudioManager.stop_bgm()
	if approved:
		AudioManager.play_sfx("vitoria")
	else:
		AudioManager.play_sfx("derrota")
	var base_bg: Color = VICTORY_COLOR if approved else DEFEAT_COLOR
	if GameState.high_contrast_enabled:
		base_bg.a = 0.78
	background.color = base_bg

	narak_sprite.play("cheer" if approved else "fail")

	var accent_color: Color = (
		Color(0.50, 0.98, 0.65) if approved else Color(1.0, 0.58, 0.58)
	)

	if GameState.high_contrast_enabled:
		var hc_panel := StyleBoxFlat.new()
		hc_panel.bg_color = Color(0.04, 0.08, 0.14, 0.97)
		hc_panel.border_width_left = 4
		hc_panel.border_width_top = 4
		hc_panel.border_width_right = 4
		hc_panel.border_width_bottom = 4
		hc_panel.border_color = accent_color
		hc_panel.corner_radius_top_left = 12
		hc_panel.corner_radius_top_right = 12
		hc_panel.corner_radius_bottom_right = 12
		hc_panel.corner_radius_bottom_left = 12
		panel.add_theme_stylebox_override("panel", hc_panel)
	else:
		panel.remove_theme_stylebox_override("panel")

	_result_icon.texture = ICON_APPROVED if approved else ICON_REJECTED
	_status_badge.text = (
		"APPROVED (≥ %d%%)" % GameState.APPROVAL_PERCENT
		if approved else
		"NOT APPROVED (< %d%%)" % GameState.APPROVAL_PERCENT
	)
	_status_badge.add_theme_color_override("font_color", accent_color)

	title_label.text = (
		"Recipe Complete!" if approved else "Try Again!"
	)

	hits_label.text = "Correct: %d / %d" % [
		GameState.correct_count,
		GameState.recipe_ids.size()
	]

	accuracy_label.text = "Accuracy: %d%% (minimum %d%%)" % [
		GameState.get_accuracy_percent(),
		GameState.APPROVAL_PERCENT
	]

	score_label.text = "Score: %d" % GameState.score

	# Vitoria: Return to Map.
	# Derrota: Retry.
	map_button.visible = approved
	retry_button.visible = not approved

	# Ultimo bloco concluido: o botao leva ao encerramento.
	var is_ending: bool = approved and GameState.is_last_level()
	map_button.text = "Finish" if is_ending else "Return to Map"

	var main_button: Button = (
		map_button if approved else retry_button
	)

	main_button.grab_focus.call_deferred()


func _on_retry_button_pressed() -> void:
	# Reinicia a mesma fase, sem perder o progresso salvo.
	GameState.restart_current_level()

	get_tree().change_scene_to_file(
		RECIPE_PREVIEW_SCENE
	)


func _on_map_button_pressed() -> void:
	var is_ending: bool = GameState.is_approved() and GameState.is_last_level()

	get_tree().change_scene_to_file(
		ENDING_SCENE if is_ending else CAMPUS_MAP_SCENE
	)
