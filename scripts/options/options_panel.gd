extends Control
## Painel de opções simples: volume geral e tela cheia.
## Usado pelo MainMenu e pelo PauseMenu. Emite `closed` ao voltar.

signal closed

const MASTER_BUS: int = 0

@onready var volume_slider: HSlider = $Center/Panel/Margin/Content/VolumeRow/VolumeSlider
@onready var volume_value: Label = $Center/Panel/Margin/Content/VolumeRow/VolumeValue
@onready var fullscreen_check: CheckButton = $Center/Panel/Margin/Content/FullscreenCheck
@onready var back_button: Button = $Center/Panel/Margin/Content/BackButton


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
	back_button.grab_focus.call_deferred()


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
