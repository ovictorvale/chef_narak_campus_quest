extends Control
## Encerramento: aparece depois de concluir o último bloco (student_center).

const CREDITS_SCENE := "res://scenes/credits/Credits.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"
const MAIN_MENU_SCENE := "res://scenes/main_menu/MainMenu.tscn"

@onready var credits_button: Button = $Center/Panel/Margin/Content/Buttons/CreditsButton
@onready var map_button: Button = $Center/Panel/Margin/Content/Buttons/MapButton
@onready var menu_button: Button = $Center/Panel/Margin/Content/Buttons/MainMenuButton


func _ready() -> void:
	credits_button.pressed.connect(_go_to.bind(CREDITS_SCENE))
	map_button.pressed.connect(_go_to.bind(CAMPUS_MAP_SCENE))
	menu_button.pressed.connect(_go_to.bind(MAIN_MENU_SCENE))
	credits_button.grab_focus.call_deferred()


func _go_to(scene_path: String) -> void:
	get_tree().change_scene_to_file(scene_path)
