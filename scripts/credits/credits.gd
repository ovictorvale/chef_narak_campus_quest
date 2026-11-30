extends Control
## Tela de créditos. Acessível pelo menu inicial e pelo encerramento.

const MAIN_MENU_SCENE := "res://scenes/main_menu/MainMenu.tscn"

@onready var back_button: Button = $Center/Panel/Margin/Content/BackButton


func _ready() -> void:
	AudioManager.play_bgm("menu")
	back_button.pressed.connect(_on_back_pressed)
	back_button.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back_pressed()


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)
