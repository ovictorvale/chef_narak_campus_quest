extends Control

@onready var timer_label = $TimerBackground/HBoxContainer/TimerText
@onready var message_label = $MessageLabel
@onready var countdown_timer: Timer = $CountdownTimer
@onready var ingredients_container = $TableBackground/IngredientsContainer
@onready var main_background = $TextureRect

const BACKGROUNDS = {
	"bloco_m": preload("res://assets/backgrounds/bloco_M_1280x720.png"),
	"bloco_t": preload("res://assets/backgrounds/bloco_t_1280x720.png"),
	"bloco_h": preload("res://assets/backgrounds/bloco_h_1280x720.png"),
	"student_center": preload("res://assets/backgrounds/student_center_1280x720.png")
}


func _ready() -> void:
	AudioManager.play_bgm("relogio")
	message_label.text = "Memorize the ingredients!"
	countdown_timer.timeout.connect(_on_countdown_timer_timeout)

	# Modo padrao mantem 10.0 segundos; modo estendido usa 15.0 segundos.
	var duration: float = GameState.get_memorization_seconds()
	countdown_timer.start(duration)
	_update_timer_text(int(ceili(duration)))

	var level: String = GameState.current_level
	if level == "":
		level = "bloco_m"

	if BACKGROUNDS.has(level):
		main_background.texture = BACKGROUNDS[level]

	var current_recipe: Array = GameState.RECIPES_BY_STAGE[level]
	GameState.start_level(level, current_recipe)
	setup_recipe(level, current_recipe)
	_apply_accessibility_styles()


func _process(_delta: float) -> void:
	if not countdown_timer.is_stopped():
		var time_left: int = int(ceili(countdown_timer.time_left))
		_update_timer_text(time_left)


func _update_timer_text(seconds_left: int) -> void:
	var minutos: int = int(seconds_left / 60.0)
	var segundos: int = seconds_left % 60
	timer_label.text = "%02d:%02d" % [minutos, segundos]


func _on_countdown_timer_timeout() -> void:
	timer_label.text = "00:00"
	get_tree().change_scene_to_file("res://scenes/collection_stage/CollectionLevel.tscn")


func setup_recipe(_block_id: String, recipe_ids: Array) -> void:
	var cards = ingredients_container.get_children()

	for i in range(mini(cards.size(), recipe_ids.size())):
		var card = cards[i]
		var ingredient_id = recipe_ids[i]
		var ingredient_data = GameState.INGREDIENTS_DB[ingredient_id]

		var texture_rect = card.get_node("TextureRect")
		var label = card.get_node("Label")

		label.text = ingredient_data["name"]
		texture_rect.texture = load(ingredient_data["sprite"])


func _apply_accessibility_styles() -> void:
	var card_font_size: int = 56 if GameState.large_text_enabled else 50
	var message_font_size: int = 52 if GameState.large_text_enabled else 46
	var timer_bg: PanelContainer = get_node_or_null("TimerBackground") as PanelContainer
	if GameState.high_contrast_enabled:
		if timer_bg != null:
			var hc_timer := StyleBoxFlat.new()
			hc_timer.bg_color = Color(0.04, 0.08, 0.14, 0.96)
			hc_timer.border_width_left = 3
			hc_timer.border_width_top = 3
			hc_timer.border_width_right = 3
			hc_timer.border_width_bottom = 3
			hc_timer.border_color = Color(1.0, 0.90, 0.45, 1.0)
			hc_timer.corner_radius_top_left = 8
			hc_timer.corner_radius_top_right = 8
			hc_timer.corner_radius_bottom_right = 8
			hc_timer.corner_radius_bottom_left = 8
			timer_bg.add_theme_stylebox_override("panel", hc_timer)
		timer_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.55, 1.0))

	message_label.add_theme_font_size_override("font_size", message_font_size)

	if GameState.high_contrast_enabled:
		var msg_style := StyleBoxFlat.new()
		msg_style.bg_color = Color(0.04, 0.08, 0.14, 0.96)
		msg_style.border_width_left = 3
		msg_style.border_width_top = 3
		msg_style.border_width_right = 3
		msg_style.border_width_bottom = 3
		msg_style.border_color = Color(1.0, 0.90, 0.45, 1.0)
		msg_style.content_margin_left = 14
		msg_style.content_margin_right = 14
		message_label.add_theme_stylebox_override("normal", msg_style)

	var cards = ingredients_container.get_children()
	for card in cards:
		var label: Label = card.get_node_or_null("Label") as Label
		if label == null:
			continue

		label.add_theme_font_size_override("font_size", card_font_size)

		if GameState.high_contrast_enabled:
			label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 1.0))
			label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 1.0))
			label.add_theme_constant_override("outline_size", 8)
