extends Control

## Se a cena rodar sozinha (F6) sem partida em andamento, usa dados de teste.
## Troque esta opção no Inspetor para ver vitória ou derrota.
@export var preview_success: bool = true

const VICTORY_COLOR := Color(0.12, 0.35, 0.2)
const DEFEAT_COLOR := Color(0.4, 0.15, 0.15)

@onready var background: ColorRect = $Background
@onready var title_label: Label = $CenterContainer/Content/TitleLabel
@onready var hits_label: Label = $CenterContainer/Content/HitsLabel
@onready var accuracy_label: Label = $CenterContainer/Content/AccuracyLabel
@onready var score_label: Label = $CenterContainer/Content/ScoreLabel
@onready var map_button: Button = $CenterContainer/Content/Buttons/MapButton


func _ready() -> void:
	if GameState.recipe_ids.is_empty():
		GameState.load_preview_data(preview_success)
	_show_result()
	map_button.grab_focus.call_deferred()


func _show_result() -> void:
	var approved := GameState.is_approved()
	background.color = VICTORY_COLOR if approved else DEFEAT_COLOR
	title_label.text = "Recipe Complete!" if approved else "Try Again!"
	hits_label.text = "Correct: %d / %d" % [GameState.correct_count, GameState.SLOTS]
	accuracy_label.text = "Accuracy: %d%%" % GameState.get_accuracy_percent()
	score_label.text = "Score: %d" % GameState.score


func _on_retry_button_pressed() -> void:
	# Sprint 3 (#12): voltar ao RecipePreview da mesma fase.
	print("Retry will be connected to RecipePreview in Sprint 3.")


func _on_map_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/campus_map/CampusMap.tscn")
