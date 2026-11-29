extends Control

const CAMPUS_MAP_SCENE: String = "res://scenes/campus_map/CampusMap.tscn"

@onready var new_game_button: TextureButton = $MenuPanel/Buttons/NewGameButton
@onready var options_button: TextureButton = $MenuPanel/Buttons/OptionsButton
@onready var info_dialog: AcceptDialog = $InfoDialog

@onready var menu_buttons: Array[TextureButton] = [
	$MenuPanel/Buttons/NewGameButton,
	$MenuPanel/Buttons/LoadGameButton,
	$MenuPanel/Buttons/OptionsButton,
	$MenuPanel/Buttons/CreditsButton,
	$MenuPanel/Buttons/ExitButton
]

var _options_overlay: ColorRect
var _extended_time_check: CheckButton
var _large_text_check: CheckButton
var _high_contrast_check: CheckButton
var _reduce_anim_check: CheckButton


func _ready() -> void:
	for button in menu_buttons:
		button.focus_entered.connect(_on_button_focus_entered.bind(button))
		button.focus_exited.connect(_on_button_focus_exited.bind(button))

	_build_options_overlay()
	_apply_accessibility_styles()
	new_game_button.grab_focus.call_deferred()


func _on_button_focus_entered(button: TextureButton) -> void:
	var label: Label = button.get_node("Label")
	if not label.text.begins_with("> "):
		label.text = "> " + label.text


func _on_button_focus_exited(button: TextureButton) -> void:
	var label: Label = button.get_node("Label")
	label.text = label.text.trim_prefix("> ")


func _apply_accessibility_styles() -> void:
	var font_size: int = 28 if GameState.large_text_enabled else 24
	var outline_size: int = 6 if GameState.high_contrast_enabled else 2

	for button in menu_buttons:
		var label: Label = button.get_node_or_null("Label") as Label
		if label != null:
			label.add_theme_font_size_override("font_size", font_size)
			label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
			label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
			label.add_theme_constant_override("outline_size", outline_size)


func _build_options_overlay() -> void:
	_options_overlay = ColorRect.new()
	_options_overlay.name = "OptionsOverlay"
	_options_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_options_overlay.color = Color(0.02, 0.04, 0.08, 0.84)
	_options_overlay.visible = false
	add_child(_options_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_options_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 420)

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.07, 0.13, 0.20, 0.98)
	panel_style.border_width_left = 3
	panel_style.border_width_top = 3
	panel_style.border_width_right = 3
	panel_style.border_width_bottom = 3
	panel_style.border_color = Color(0.95, 0.80, 0.42, 1.0)
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.content_margin_left = 28
	panel_style.content_margin_right = 28
	panel_style.content_margin_top = 24
	panel_style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Focus & Accessibility Options"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	vbox.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Standard mode uses 10s memorization, 5 slots, and 70% approval."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.86, 0.91, 0.96))
	vbox.add_child(subtitle)

	_extended_time_check = _create_option_toggle(
		vbox,
		"Extended Memorization (15s instead of 10s)",
		func(pressed: bool) -> void:
			GameState.extended_memorization_enabled = pressed
			GameState.save_settings()
	)

	_large_text_check = _create_option_toggle(
		vbox,
		"Large Text Size",
		func(pressed: bool) -> void:
			GameState.large_text_enabled = pressed
			GameState.save_settings()
			_apply_accessibility_styles()
	)

	_high_contrast_check = _create_option_toggle(
		vbox,
		"High Contrast Panels & Text",
		func(pressed: bool) -> void:
			GameState.high_contrast_enabled = pressed
			GameState.save_settings()
			_apply_accessibility_styles()
	)

	_reduce_anim_check = _create_option_toggle(
		vbox,
		"Reduce Decorative Animations",
		func(pressed: bool) -> void:
			GameState.reduce_animations_enabled = pressed
			GameState.save_settings()
	)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 18)
	vbox.add_child(actions)

	var reset_btn := Button.new()
	reset_btn.text = "Reset Defaults"
	reset_btn.custom_minimum_size = Vector2(180, 44)
	reset_btn.add_theme_font_size_override("font_size", 18)
	reset_btn.pressed.connect(_on_reset_options_pressed)
	actions.add_child(reset_btn)

	var close_btn := Button.new()
	close_btn.text = "Done"
	close_btn.custom_minimum_size = Vector2(180, 44)
	close_btn.add_theme_font_size_override("font_size", 18)
	close_btn.pressed.connect(_close_options_overlay)
	actions.add_child(close_btn)


func _create_option_toggle(parent: Control, label_text: String, callback: Callable) -> CheckButton:
	var toggle := CheckButton.new()
	toggle.text = label_text
	toggle.add_theme_font_size_override("font_size", 20)
	toggle.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	toggle.toggled.connect(callback)
	parent.add_child(toggle)
	return toggle


func _sync_options_toggles() -> void:
	_extended_time_check.set_pressed_no_signal(GameState.extended_memorization_enabled)
	_large_text_check.set_pressed_no_signal(GameState.large_text_enabled)
	_high_contrast_check.set_pressed_no_signal(GameState.high_contrast_enabled)
	_reduce_anim_check.set_pressed_no_signal(GameState.reduce_animations_enabled)


func _on_reset_options_pressed() -> void:
	GameState.reset_accessibility_settings()
	_sync_options_toggles()
	_apply_accessibility_styles()


func _close_options_overlay() -> void:
	_options_overlay.visible = false
	options_button.grab_focus.call_deferred()


# --------------------------------------------------
# NEW GAME
# --------------------------------------------------

func _on_new_game_button_pressed() -> void:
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
	_sync_options_toggles()
	_options_overlay.visible = true
	_extended_time_check.grab_focus.call_deferred()


func _on_credits_button_pressed() -> void:
	_show_info(
		"Credits",
		"Chef Narak: Campus Quest\nEducational English Vocabulary Prototype (GDD 1.4)"
	)


func _on_exit_button_pressed() -> void:
	get_tree().quit()
