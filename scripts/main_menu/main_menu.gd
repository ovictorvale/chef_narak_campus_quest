
extends Control

@onready var new_game_button: TextureButton = $MenuPanel/Buttons/NewGameButton
@onready var info_dialog: AcceptDialog = $InfoDialog

@onready var menu_buttons: Array[TextureButton] = [
	$MenuPanel/Buttons/NewGameButton,
	$MenuPanel/Buttons/LoadGameButton,
	$MenuPanel/Buttons/OptionsButton,
	$MenuPanel/Buttons/CreditsButton,
	$MenuPanel/Buttons/ExitButton
]


func _ready() -> void:
	for button in menu_buttons:
		button.focus_entered.connect(
			_on_button_focus_entered.bind(button)
		)
		button.focus_exited.connect(
			_on_button_focus_exited.bind(button)
		)

	new_game_button.grab_focus.call_deferred()


func _on_button_focus_entered(button: TextureButton) -> void:
	var label: Label = button.get_node("Label")
	label.text = "> " + label.text


func _on_button_focus_exited(button: TextureButton) -> void:
	var label: Label = button.get_node("Label")
	label.text = label.text.trim_prefix("> ")


func _on_new_game_button_pressed() -> void:
	get_tree().change_scene_to_file(
        "res://scenes/campus_map/CampusMap.tscn"
	)


func _on_load_game_button_pressed() -> void:
	info_dialog.title = "Load Game"
	info_dialog.dialog_text = "This feature will be available soon!"
	info_dialog.popup_centered()


func _on_options_button_pressed() -> void:
	info_dialog.title = "Options"
	info_dialog.dialog_text = "This feature will be available soon!"
	info_dialog.popup_centered()


func _on_credits_button_pressed() -> void:
	info_dialog.title = "Credits"
	info_dialog.dialog_text = "This feature will be available soon!"
	info_dialog.popup_centered()


func _on_exit_button_pressed() -> void:
	get_tree().quit()
