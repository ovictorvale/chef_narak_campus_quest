
extends Control

## Dados simulados para testar a cena isoladamente com F6.
@export_range(0, 5) var preview_hits: int = 4

## Bloco simulado no F6. Use "student_center" para ver o botao Finish.
@export var preview_level: String = "bloco_m"

const RECIPE_PREVIEW_SCENE := "res://scenes/recipe_preview/RecipePreview.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"
const ENDING_SCENE := "res://scenes/ending/Ending.tscn"

# Cores translucidas por cima da imagem de fundo.
const VICTORY_COLOR := Color(0.10, 0.40, 0.18, 0.45)
const DEFEAT_COLOR := Color(0.55, 0.12, 0.12, 0.50)

@onready var background: ColorRect = $Background
@onready var title_label: Label = $CenterContainer/Panel/Margin/Content/TitleLabel
@onready var hits_label: Label = $CenterContainer/Panel/Margin/Content/HitsLabel
@onready var accuracy_label: Label = $CenterContainer/Panel/Margin/Content/AccuracyLabel
@onready var score_label: Label = $CenterContainer/Panel/Margin/Content/ScoreLabel
@onready var retry_button: Button = $CenterContainer/Panel/Margin/Content/Buttons/RetryButton
@onready var map_button: Button = $CenterContainer/Panel/Margin/Content/Buttons/MapButton
@onready var narak_sprite: AnimatedSprite2D = $CenterContainer/Panel/Margin/Content/NarakHolder/NarakSprite


func _ready() -> void:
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


func _show_result(approved: bool) -> void:
	background.color = VICTORY_COLOR if approved else DEFEAT_COLOR
	narak_sprite.play("cheer" if approved else "fail")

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
