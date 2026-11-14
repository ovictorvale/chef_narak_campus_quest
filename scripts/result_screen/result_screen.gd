extends Control

## Se a cena rodar sozinha (F6) sem partida em andamento, usa dados de teste.
## Mude este valor no Inspetor: 3 = 3/5 (reprova), 4 = 4/5 (aprova).
@export_range(0, 5) var preview_hits: int = 4

const RECIPE_PREVIEW_SCENE := "res://scenes/recipe_preview/RecipePreview.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"

const VICTORY_COLOR := Color(0.12, 0.35, 0.2)
const DEFEAT_COLOR := Color(0.4, 0.15, 0.15)

@onready var background: ColorRect = $Background
@onready var title_label: Label = $CenterContainer/Content/TitleLabel
@onready var hits_label: Label = $CenterContainer/Content/HitsLabel
@onready var accuracy_label: Label = $CenterContainer/Content/AccuracyLabel
@onready var score_label: Label = $CenterContainer/Content/ScoreLabel
@onready var retry_button: Button = $CenterContainer/Content/Buttons/RetryButton
@onready var map_button: Button = $CenterContainer/Content/Buttons/MapButton


func _ready() -> void:
	if GameState.recipe_ids.is_empty():
		GameState.load_preview_data(preview_hits)
	var approved := GameState.is_approved()
	if approved:
		# Vitória: o próximo bloco fica liberado para o CampusMap.
		GameState.unlock_next_level()
	_show_result(approved)


func _show_result(approved: bool) -> void:
	background.color = VICTORY_COLOR if approved else DEFEAT_COLOR
	title_label.text = "Recipe Complete!" if approved else "Try Again!"
	hits_label.text = "Correct: %d / %d" % [GameState.correct_count, GameState.recipe_ids.size()]
	accuracy_label.text = "Accuracy: %d%% (minimum %d%%)" % [
		GameState.get_accuracy_percent(),
		GameState.APPROVAL_PERCENT,
	]
	score_label.text = "Score: %d" % GameState.score

	# Vitória: só Return to Map. Derrota: só Retry (repete a mesma receita).
	map_button.visible = approved
	retry_button.visible = not approved
	var main_button: Button = map_button if approved else retry_button
	main_button.grab_focus.call_deferred()


func _on_retry_button_pressed() -> void:
	# Zera contadores e itens coletados e volta à RecipePreview do mesmo bloco.
	GameState.restart_current_level()
	get_tree().change_scene_to_file(RECIPE_PREVIEW_SCENE)


func _on_map_button_pressed() -> void:
	get_tree().change_scene_to_file(CAMPUS_MAP_SCENE)
