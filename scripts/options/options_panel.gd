extends Control
## Painel de opções: volume geral, tela cheia e apoio ao foco/acessibilidade.
## Usado pelo MainMenu e pelo PauseMenu. Emite `closed` ao voltar.

signal closed

const MASTER_BUS: int = 0

@onready var panel: PanelContainer = $Center/Panel
@onready var content: VBoxContainer = $Center/Panel/Margin/Content
@onready var title_label: Label = $Center/Panel/Margin/Content/TitleLabel
@onready var volume_label: Label = $Center/Panel/Margin/Content/VolumeRow/VolumeLabel
@onready var volume_slider: HSlider = $Center/Panel/Margin/Content/VolumeRow/VolumeSlider
@onready var volume_value: Label = $Center/Panel/Margin/Content/VolumeRow/VolumeValue
@onready var fullscreen_check: CheckButton = $Center/Panel/Margin/Content/FullscreenCheck
@onready var back_button: Button = $Center/Panel/Margin/Content/BackButton

var _a11y_header: Label
var _extended_time_check: CheckButton
var _large_text_check: CheckButton
var _high_contrast_check: CheckButton
var _reduce_anim_check: CheckButton
var _reset_a11y_button: Button


func _ready() -> void:
	var linear: float = db_to_linear(AudioServer.get_bus_volume_db(MASTER_BUS))
	if AudioServer.is_bus_mute(MASTER_BUS):
		linear = 0.0
	volume_slider.set_value_no_signal(roundf(linear * 100.0))
	_update_volume_label(volume_slider.value)
	fullscreen_check.set_pressed_no_signal(_is_fullscreen())

	volume_slider.value_changed.connect(_on_volume_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(_on_back_pressed)

	_build_accessibility_controls()
	_sync_accessibility_toggles()
	_apply_panel_accessibility()

	back_button.grab_focus.call_deferred()


func _build_accessibility_controls() -> void:
	content.custom_minimum_size = Vector2(460, 0)
	content.add_theme_constant_override("separation", 12)

	var separator := HSeparator.new()
	_insert_before_back(separator)

	_a11y_header = Label.new()
	_a11y_header.text = "Focus & Accessibility"
	_a11y_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_insert_before_back(_a11y_header)

	_extended_time_check = CheckButton.new()
	_extended_time_check.text = "Extended Memorization (15s)"
	_extended_time_check.toggled.connect(func(pressed: bool) -> void:
		GameState.extended_memorization_enabled = pressed
		GameState.save_settings()
	)
	_insert_before_back(_extended_time_check)

	_large_text_check = CheckButton.new()
	_large_text_check.text = "Large Text Size"
	_large_text_check.toggled.connect(func(pressed: bool) -> void:
		GameState.large_text_enabled = pressed
		GameState.save_settings()
		_apply_panel_accessibility()
	)
	_insert_before_back(_large_text_check)

	_high_contrast_check = CheckButton.new()
	_high_contrast_check.text = "High Contrast Panels & Text"
	_high_contrast_check.toggled.connect(func(pressed: bool) -> void:
		GameState.high_contrast_enabled = pressed
		GameState.save_settings()
		_apply_panel_accessibility()
	)
	_insert_before_back(_high_contrast_check)

	_reduce_anim_check = CheckButton.new()
	_reduce_anim_check.text = "Reduce Decorative Animations"
	_reduce_anim_check.toggled.connect(func(pressed: bool) -> void:
		GameState.reduce_animations_enabled = pressed
		GameState.save_settings()
	)
	_insert_before_back(_reduce_anim_check)

	_reset_a11y_button = Button.new()
	_reset_a11y_button.text = "Reset Accessibility Defaults"
	_reset_a11y_button.custom_minimum_size = Vector2(200, 44)
	_reset_a11y_button.pressed.connect(_on_reset_accessibility_pressed)
	_insert_before_back(_reset_a11y_button)


func _insert_before_back(node: Node) -> void:
	content.add_child(node)
	content.move_child(node, back_button.get_index())


func _sync_accessibility_toggles() -> void:
	_extended_time_check.set_pressed_no_signal(GameState.extended_memorization_enabled)
	_large_text_check.set_pressed_no_signal(GameState.large_text_enabled)
	_high_contrast_check.set_pressed_no_signal(GameState.high_contrast_enabled)
	_reduce_anim_check.set_pressed_no_signal(GameState.reduce_animations_enabled)


func _on_reset_accessibility_pressed() -> void:
	GameState.reset_accessibility_settings()
	_sync_accessibility_toggles()
	_apply_panel_accessibility()


func _apply_panel_accessibility() -> void:
	var body_size: int = 22 if GameState.large_text_enabled else 18
	var header_size: int = 24 if GameState.large_text_enabled else 20

	volume_label.add_theme_font_size_override("font_size", body_size)
	volume_value.add_theme_font_size_override("font_size", body_size)
	fullscreen_check.add_theme_font_size_override("font_size", body_size)
	_a11y_header.add_theme_font_size_override("font_size", header_size)
	_extended_time_check.add_theme_font_size_override("font_size", body_size)
	_large_text_check.add_theme_font_size_override("font_size", body_size)
	_high_contrast_check.add_theme_font_size_override("font_size", body_size)
	_reduce_anim_check.add_theme_font_size_override("font_size", body_size)
	_reset_a11y_button.add_theme_font_size_override("font_size", body_size)
	back_button.add_theme_font_size_override("font_size", body_size)

	if GameState.high_contrast_enabled:
		var hc_style := StyleBoxFlat.new()
		hc_style.bg_color = Color(0.04, 0.08, 0.14, 0.98)
		hc_style.border_width_left = 3
		hc_style.border_width_top = 3
		hc_style.border_width_right = 3
		hc_style.border_width_bottom = 3
		hc_style.border_color = Color(1.0, 0.90, 0.45, 1.0)
		hc_style.corner_radius_top_left = 10
		hc_style.corner_radius_top_right = 10
		hc_style.corner_radius_bottom_right = 10
		hc_style.corner_radius_bottom_left = 10
		panel.add_theme_stylebox_override("panel", hc_style)
	else:
		panel.remove_theme_stylebox_override("panel")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()


func _is_fullscreen() -> bool:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return (
		mode == DisplayServer.WINDOW_MODE_FULLSCREEN
		or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	)


func _update_volume_label(value: float) -> void:
	volume_value.text = "%d%%" % int(value)


func _on_volume_changed(value: float) -> void:
	AudioServer.set_bus_mute(MASTER_BUS, value <= 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_db(MASTER_BUS, linear_to_db(value / 100.0))
	_update_volume_label(value)


func _on_fullscreen_toggled(pressed: bool) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if pressed
		else DisplayServer.WINDOW_MODE_WINDOWED
	)


func _on_back_pressed() -> void:
	closed.emit()
