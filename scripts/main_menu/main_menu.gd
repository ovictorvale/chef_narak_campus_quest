
extends Control

const CAMPUS_MAP_SCENE: String = "res://scenes/campus_map/CampusMap.tscn"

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


# --------------------------------------------------
# NEW GAME
# --------------------------------------------------

func _on_new_game_button_pressed() -> void:
	# Reinicia os blocos, os contadores e o save.
	var saved_successfully: bool = GameState.new_game()

	if not saved_successfully:
		_show_info(
			"Save Error",
			"Unable to create a new game. Please try again."
		)
		return

	_open_campus_map()


# --------------------------------------------------
# LOAD GAME
# --------------------------------------------------

func _on_load_game_button_pressed() -> void:
	# Recupera o progresso gravado em user://progress.json.
	var loaded_successfully: bool = GameState.load_progress()

	if not loaded_successfully:
		_show_info(
			"Load Game",
			"No valid saved game was found. Select New Game to start."
		)
		return

	_open_campus_map()


# --------------------------------------------------
# NAVEGACAO
# --------------------------------------------------

func _open_campus_map() -> void:
	var change_error: Error = get_tree().change_scene_to_file(
		CAMPUS_MAP_SCENE
	)

	if change_error != OK:
		_show_info(
			"Navigation Error",
			"Unable to open Campus Map."
		)
		push_error(
			"MainMenu: erro ao abrir CampusMap: " +
			error_string(change_error)
		)


func _show_info(dialog_title: String, message: String) -> void:
	info_dialog.title = dialog_title
	info_dialog.dialog_text = message
	info_dialog.popup_centered()


# --------------------------------------------------
# DEMAIS BOTOES
# --------------------------------------------------

func _on_options_button_pressed() -> void:
	_show_info(
		"Options",
		"This feature will be available soon!"
	)


func _on_credits_button_pressed() -> void:
	_show_info(
		"Credits",
		"This feature will be available soon!"
	)


func _on_exit_button_pressed() -> void:
	get_tree().quit()
