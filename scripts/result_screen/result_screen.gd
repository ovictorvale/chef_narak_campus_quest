extends Control

## Dados simulados para testar a cena isoladamente com F6.
@export_range(0, 5) var preview_hits: int = 4

const RECIPE_PREVIEW_SCENE := "res://scenes/recipe_preview/RecipePreview.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"

const ICON_APPROVED: Texture2D = preload("res://assets/ui/icons/icone_check_3x.png")
const ICON_REJECTED: Texture2D = preload("res://assets/ui/icons/icone_close_3x.png")

const VICTORY_COLOR := Color(0.08, 0.25, 0.16)
const DEFEAT_COLOR := Color(0.28, 0.10, 0.12)

@onready var background: ColorRect = $Background
@onready var center_container: CenterContainer = $CenterContainer
@onready var content: VBoxContainer = $CenterContainer/Content
@onready var title_label: Label = $CenterContainer/Content/TitleLabel
@onready var hits_label: Label = $CenterContainer/Content/HitsLabel
@onready var accuracy_label: Label = $CenterContainer/Content/AccuracyLabel
@onready var score_label: Label = $CenterContainer/Content/ScoreLabel
@onready var buttons_container: HBoxContainer = $CenterContainer/Content/Buttons
@onready var retry_button: Button = $CenterContainer/Content/Buttons/RetryButton
@onready var map_button: Button = $CenterContainer/Content/Buttons/MapButton

var _card_panel: PanelContainer
var _result_icon: TextureRect
var _status_badge: Label


func _ready() -> void:
	_setup_accessible_layout()

	var is_preview_mode: bool = GameState.recipe_ids.is_empty()
	if is_preview_mode:
		GameState.load_preview_data(preview_hits)

	var approved: bool = GameState.is_approved()

	if approved and not is_preview_mode:
		var saved_successfully: bool = GameState.record_victory()
		if not saved_successfully:
			push_warning("ResultScreen: nao foi possivel salvar o progresso.")

	_show_result(approved)


func _setup_accessible_layout() -> void:
	_card_panel = PanelContainer.new()
	_card_panel.name = "AccessibleResultCard"
	_card_panel.custom_minimum_size = Vector2(560, 380)
	center_container.add_child(_card_panel)

	content.reparent(_card_panel, false)
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons_container.alignment = BoxContainer.ALIGNMENT_CENTER

	_result_icon = TextureRect.new()
	_result_icon.name = "ResultIcon"
	_result_icon.custom_minimum_size = Vector2(72, 72)
	_result_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(_result_icon)
	content.move_child(_result_icon, 0)

	_status_badge = Label.new()
	_status_badge.name = "StatusBadgeLabel"
	_status_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_status_badge)
	content.move_child(_status_badge, 1)

	var title_size: int = 44 if GameState.large_text_enabled else 36
	var body_size: int = 28 if GameState.large_text_enabled else 22
	var badge_size: int = 24 if GameState.large_text_enabled else 20

	title_label.add_theme_font_size_override("font_size", title_size)
	_status_badge.add_theme_font_size_override("font_size", badge_size)
	hits_label.add_theme_font_size_override("font_size", body_size)
	accuracy_label.add_theme_font_size_override("font_size", body_size)
	score_label.add_theme_font_size_override("font_size", body_size)

	retry_button.custom_minimum_size = Vector2(200, 48)
	map_button.custom_minimum_size = Vector2(220, 48)
	retry_button.add_theme_font_size_override("font_size", body_size)
	map_button.add_theme_font_size_override("font_size", body_size)


func _show_result(approved: bool) -> void:
	background.color = VICTORY_COLOR if approved else DEFEAT_COLOR

	var accent_color: Color = Color(0.45, 0.96, 0.62) if approved else Color(1.0, 0.52, 0.52)
	var card_style := StyleBoxFlat.new()
	card_style.bg_color = Color(0.04, 0.08, 0.13, 0.96 if GameState.high_contrast_enabled else 0.90)
	card_style.border_width_left = 4
	card_style.border_width_top = 4
	card_style.border_width_right = 4
	card_style.border_width_bottom = 4
	card_style.border_color = accent_color
	card_style.corner_radius_top_left = 14
	card_style.corner_radius_top_right = 14
	card_style.corner_radius_bottom_right = 14
	card_style.corner_radius_bottom_left = 14
	card_style.content_margin_left = 32
	card_style.content_margin_right = 32
	card_style.content_margin_top = 28
	card_style.content_margin_bottom = 28
	_card_panel.add_theme_stylebox_override("panel", card_style)

	_result_icon.texture = ICON_APPROVED if approved else ICON_REJECTED
	_status_badge.text = "APPROVED (≥ 70%)" if approved else "NOT APPROVED (< 70%)"
	_status_badge.add_theme_color_override("font_color", accent_color)

	title_label.text = "Recipe Complete!" if approved else "Try Again!"
	title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	hits_label.text = "Correct: %d / %d" % [
		GameState.correct_count,
		GameState.recipe_ids.size()
	]
	hits_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	accuracy_label.text = "Accuracy: %d%% (minimum %d%%)" % [
		GameState.get_accuracy_percent(),
		GameState.APPROVAL_PERCENT
	]
	accuracy_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.95))

	score_label.text = "Score: %d" % GameState.score
	score_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.55))

	map_button.visible = approved
	retry_button.visible = not approved

	var main_button: Button = map_button if approved else retry_button
	main_button.grab_focus.call_deferred()


func _on_retry_button_pressed() -> void:
	GameState.restart_current_level()
	get_tree().change_scene_to_file(RECIPE_PREVIEW_SCENE)


func _on_map_button_pressed() -> void:
	get_tree().change_scene_to_file(CAMPUS_MAP_SCENE)
