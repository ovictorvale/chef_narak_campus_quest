extends Node2D
## Fase de coleta: recebe a receita preparada pela RecipePreview e inicia diretamente.

const RECIPE_FILE: String = "res://data/recipes_gdd14.json"
const DEFAULT_STAGE: String = "bloco_m"
const INGREDIENT_SCENE: PackedScene = preload("res://scenes/collection_stage/Ingredient.tscn")
const RESULT_SCREEN_SCENE: String = "res://scenes/result_screen/ResultScreen.tscn"

const ICON_HIT: Texture2D = preload("res://assets/ui/icons/icone_check.png")
const ICON_MISS: Texture2D = preload("res://assets/ui/icons/icone_close.png")
const ICON_NEUTRAL: Texture2D = preload("res://assets/ui/icons/icone_target.png")

const GROUND_ITEM_Y: float = 615.0
const MIN_ITEM_DISTANCE: float = 125.0
const DISTRACTOR_COUNT: int = 5

@onready var narak: CharacterBody2D = get_node_or_null("Narak") as CharacterBody2D
@onready var hud_layer: CanvasLayer = get_node_or_null("HUD") as CanvasLayer
@onready var recipe_panel: PanelContainer = get_node_or_null("HUD/RecipePanel") as PanelContainer
@onready var recipe_label: Label = get_node_or_null("HUD/RecipePanel/RecipeContent/RecipeLabel") as Label
@onready var countdown_label: Label = get_node_or_null("HUD/RecipePanel/RecipeContent/CountdownLabel") as Label
@onready var status_label: Label = get_node_or_null("HUD/StatusLabel") as Label
@onready var slots_label: Label = get_node_or_null("HUD/SlotsLabel") as Label
@onready var help_label: Label = get_node_or_null("HUD/HelpLabel") as Label

var _catalog: Dictionary = {}
var _collecting: bool = false
var _phase_finished: bool = false
var _collectible_nodes: Array[Area2D] = []
var _platforms_root: Node2D

var _status_panel: PanelContainer
var _status_icon: TextureRect


func _ready() -> void:
	_collecting = false
	_phase_finished = false
	_collectible_nodes.clear()
	_platforms_root = null

	if narak == null:
		push_error("CollectionLevel: nó 'Narak' não foi encontrado na cena.")
		return

	_load_stage_data()
	_hide_existing_platform_nodes(self)
	_build_environment()
	_setup_accessible_hud()

	# A lista de receita permanece oculta durante toda a coleta em todos os modos.
	_enforce_hidden_recipe_list()

	AudioManager.play_bgm("fases")
	_start_collection()
	_update_slots()


func _process(_delta: float) -> void:
	_enforce_hidden_recipe_list()


func _enforce_hidden_recipe_list() -> void:
	if recipe_label != null:
		recipe_label.text = ""
	if countdown_label != null:
		countdown_label.text = ""
	if recipe_panel != null and recipe_panel.visible:
		recipe_panel.hide()


func _setup_accessible_hud() -> void:
	if hud_layer == null:
		return

	var base_font: int = 24 if GameState.large_text_enabled else 20
	var help_font: int = 19 if GameState.large_text_enabled else 16
	var bg_alpha: float = 0.96 if GameState.high_contrast_enabled else 0.84

	# Painel de status com icone + texto + cor (feedback acessivel)
	if status_label != null:
		_status_panel = PanelContainer.new()
		_status_panel.name = "AccessibleStatusPanel"
		_status_panel.offset_left = 20.0
		_status_panel.offset_top = 16.0
		_status_panel.add_theme_stylebox_override(
			"panel",
			_create_hud_style(Color(0.55, 0.78, 0.95, 1.0), bg_alpha)
		)
		hud_layer.add_child(_status_panel)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		_status_panel.add_child(row)

		_status_icon = TextureRect.new()
		_status_icon.name = "StatusIcon"
		_status_icon.custom_minimum_size = Vector2(28, 28)
		_status_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_status_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_status_icon.texture = ICON_NEUTRAL
		row.add_child(_status_icon)

		status_label.reparent(row, false)
		status_label.add_theme_font_size_override("font_size", base_font)
		status_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	# Painel de contraste para contagem de vagas
	if slots_label != null:
		var slots_panel := PanelContainer.new()
		slots_panel.name = "AccessibleSlotsPanel"
		slots_panel.anchor_left = 1.0
		slots_panel.anchor_right = 1.0
		slots_panel.offset_left = -330.0
		slots_panel.offset_top = 16.0
		slots_panel.offset_right = -20.0
		slots_panel.add_theme_stylebox_override(
			"panel",
			_create_hud_style(Color(0.90, 0.75, 0.42, 1.0), bg_alpha)
		)
		hud_layer.add_child(slots_panel)

		slots_label.reparent(slots_panel, false)
		slots_label.add_theme_font_size_override("font_size", base_font)
		slots_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))

	# Painel de contraste para controles no rodape
	if help_label != null:
		var help_panel := PanelContainer.new()
		help_panel.name = "AccessibleHelpPanel"
		help_panel.anchor_top = 1.0
		help_panel.anchor_bottom = 1.0
		help_panel.offset_left = 20.0
		help_panel.offset_top = -54.0
		help_panel.offset_bottom = -12.0
		help_panel.add_theme_stylebox_override(
			"panel",
			_create_hud_style(Color(0.55, 0.78, 0.95, 0.85), bg_alpha)
		)
		hud_layer.add_child(help_panel)

		help_label.reparent(help_panel, false)
		help_label.add_theme_font_size_override("font_size", help_font)
		help_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))


func _create_hud_style(border_tint: Color, bg_alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.08, 0.14, bg_alpha)
	style.border_width_left = 3 if GameState.high_contrast_enabled else 2
	style.border_width_top = 3 if GameState.high_contrast_enabled else 2
	style.border_width_right = 3 if GameState.high_contrast_enabled else 2
	style.border_width_bottom = 3 if GameState.high_contrast_enabled else 2
	style.border_color = border_tint
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_right = 8
	style.corner_radius_bottom_left = 8
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _set_status_feedback(message: String, icon_tex: Texture2D, accent_color: Color) -> void:
	if status_label != null:
		status_label.text = message
		status_label.add_theme_color_override("font_color", accent_color)
	if _status_icon != null:
		_status_icon.texture = icon_tex
	if _status_panel != null:
		var bg_alpha: float = 0.96 if GameState.high_contrast_enabled else 0.86
		_status_panel.add_theme_stylebox_override("panel", _create_hud_style(accent_color, bg_alpha))


func _get_ingredient_display_name(ingredient_id: String) -> String:
	var item_data: Variant = _catalog.get(ingredient_id, {})
	if item_data is Dictionary and item_data.has("name_en"):
		return str(item_data["name_en"])
	if GameState.INGREDIENTS_DB.has(ingredient_id):
		return str(GameState.INGREDIENTS_DB[ingredient_id].get("name", ingredient_id.capitalize()))
	return ingredient_id.capitalize()


func _load_stage_data() -> void:
	var file: FileAccess = FileAccess.open(RECIPE_FILE, FileAccess.READ)
	if file == null:
		push_error("CollectionLevel: arquivo não encontrado: " + RECIPE_FILE)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not (parsed is Dictionary):
		push_error("CollectionLevel: JSON de receitas inválido.")
		return

	var catalog_value: Variant = parsed.get("ingredient_catalog", {})
	if catalog_value is Dictionary:
		_catalog = catalog_value

	var stages_value: Variant = parsed.get("stages", [])
	if not (stages_value is Array) or stages_value.is_empty():
		push_error("CollectionLevel: nenhuma fase foi encontrada no JSON.")
		return

	var stage_id: String = DEFAULT_STAGE
	if not str(GameState.current_level).is_empty():
		stage_id = str(GameState.current_level)

	var selected_stage: Dictionary = {}
	for stage_value in stages_value:
		if stage_value is Dictionary and str(stage_value.get("id", "")) == stage_id:
			selected_stage = stage_value
			break

	if selected_stage.is_empty():
		var first_stage: Variant = stages_value[0]
		if first_stage is Dictionary:
			selected_stage = first_stage
			stage_id = str(selected_stage.get("id", DEFAULT_STAGE))

	if selected_stage.is_empty():
		push_error("CollectionLevel: não foi possível selecionar uma fase válida.")
		return

	var targets_value: Variant = selected_stage.get("target_ingredients", [])
	if not (targets_value is Array) or targets_value.size() != GameState.SLOTS:
		push_error("CollectionLevel: a fase precisa ter exatamente 5 ingredientes-alvo.")
		return

	var expected_targets: Array[String] = []
	for target_value in targets_value:
		expected_targets.append(str(target_value))

	var recipe_is_ready: bool = (
		GameState.current_level == stage_id
		and GameState.recipe_ids == expected_targets
		and GameState.collected_ids.is_empty()
		and GameState.correct_count == 0
		and GameState.wrong_count == 0
		and GameState.score == 0
	)
	if not recipe_is_ready:
		GameState.start_level(stage_id, expected_targets)


func _start_collection() -> void:
	if _collecting or _phase_finished:
		return
	_collecting = true
	_enforce_hidden_recipe_list()
	_set_status_feedback(
		"Collect the 5 ingredients you memorized!",
		ICON_NEUTRAL,
		Color(1.0, 1.0, 1.0)
	)
	_build_platforms()
	_set_narak_controls_enabled(true)
	_spawn_collectibles()


func _spawn_collectibles() -> void:
	var ids: Array[String] = []
	for target_id in GameState.recipe_ids:
		ids.append(str(target_id))

	var distractors: Array[String] = []
	for catalog_key in _catalog.keys():
		var ingredient_id: String = str(catalog_key)
		if ingredient_id not in GameState.recipe_ids:
			var item_data: Variant = _catalog.get(ingredient_id, {})
			if item_data is Dictionary:
				var icon_path: String = str(item_data.get("icon", ""))
				if not icon_path.is_empty() and ResourceLoader.exists(icon_path):
					distractors.append(ingredient_id)

	if distractors.size() < DISTRACTOR_COUNT:
		push_error("CollectionLevel: são necessários pelo menos %d distratores válidos no catálogo." % DISTRACTOR_COUNT)
		return

	distractors.shuffle()
	for index in range(DISTRACTOR_COUNT):
		ids.append(distractors[index])

	# Embaralha os 10 itens (5 corretos + 5 distratores) e suas posições.
	ids.shuffle()
	var spawn_positions: Array[Vector2] = _generate_spawn_positions(ids.size())
	for index in range(mini(ids.size(), spawn_positions.size())):
		_create_collectible(ids[index], spawn_positions[index])

	if _collectible_nodes.is_empty():
		_set_status_feedback(
			"Ingredient icons could not be loaded.",
			ICON_MISS,
			Color(1.0, 0.52, 0.52)
		)
		push_error("CollectionLevel: nenhum ingrediente foi criado; confira os caminhos 'icon' no JSON.")


func _generate_spawn_positions(amount: int) -> Array[Vector2]:
	var candidate_positions: Array[Vector2] = [
		Vector2(280.0, 524.0),
		Vector2(730.0, 499.0),
		Vector2(1180.0, 474.0),
		Vector2(1630.0, 449.0),
		Vector2(2080.0, 424.0),
		Vector2(505.0, GROUND_ITEM_Y),
		Vector2(955.0, GROUND_ITEM_Y),
		Vector2(1405.0, GROUND_ITEM_Y),
		Vector2(1855.0, GROUND_ITEM_Y),
		Vector2(2320.0, GROUND_ITEM_Y)
	]

	candidate_positions.shuffle()
	return candidate_positions.slice(0, mini(amount, candidate_positions.size()))


func _create_collectible(ingredient_id: String, world_position: Vector2) -> void:
	var ingredient_data: Variant = _catalog.get(ingredient_id, {})
	var icon_path: String = ""
	if ingredient_data is Dictionary:
		icon_path = str(ingredient_data.get("icon", ""))

	if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
		if GameState.INGREDIENTS_DB.has(ingredient_id):
			icon_path = str(GameState.INGREDIENTS_DB[ingredient_id].get("sprite", ""))

	if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
		push_error("CollectionLevel: ícone não encontrado para '%s': %s" % [ingredient_id, icon_path])
		return

	var texture: Texture2D = load(icon_path) as Texture2D
	if texture == null:
		push_error("CollectionLevel: falha ao carregar textura de '%s': %s" % [ingredient_id, icon_path])
		return

	var item := INGREDIENT_SCENE.instantiate() as CollectibleIngredient
	if item == null:
		push_error("CollectionLevel: não foi possível instanciar Ingredient.tscn.")
		return

	item.name = "Ingredient_" + ingredient_id
	item.position = world_position
	item.z_index = 2
	item.configure(ingredient_id, texture)
	item.collected.connect(_on_ingredient_collected)
	add_child(item)
	_collectible_nodes.append(item)


func _on_ingredient_collected(ingredient_id: String, item: Area2D) -> void:
	if not _collecting or _phase_finished or GameState.is_collection_full():
		return

	var was_correct: bool = GameState.register_collection(ingredient_id)
	var display_name: String = _get_ingredient_display_name(ingredient_id)

	item.queue_free()
	_collectible_nodes.erase(item)
	_update_slots()

	# Feedback multimodal: icone + texto + cor sem entregar respostas restantes.
	if was_correct:
		AudioManager.play_sfx("ponto")
		_set_status_feedback(
			"Correct: %s (+%d pts)" % [display_name, GameState.POINTS_PER_HIT],
			ICON_HIT,
			Color(0.45, 0.96, 0.62)
		)
	else:
		AudioManager.play_sfx("errado")
		_set_status_feedback(
			"Wrong item: %s (%d pts)" % [display_name, GameState.POINTS_PER_MISS],
			ICON_MISS,
			Color(1.0, 0.52, 0.52)
		)

	if GameState.is_collection_full():
		_finish_collection()


func _finish_collection() -> void:
	if _phase_finished:
		return

	_phase_finished = true
	_collecting = false
	_set_narak_controls_enabled(false)

	for item in _collectible_nodes:
		if is_instance_valid(item):
			item.queue_free()
	_collectible_nodes.clear()

	_enforce_hidden_recipe_list()
	_update_slots()

	await get_tree().create_timer(1.2).timeout

	_set_status_feedback(
		"All 5 choices completed! Loading results...",
		ICON_NEUTRAL,
		Color(1.0, 0.92, 0.65)
	)

	if help_label != null:
		help_label.text = "Check your results."

	await get_tree().create_timer(0.6).timeout

	if is_inside_tree():
		var change_error: Error = get_tree().change_scene_to_file(RESULT_SCREEN_SCENE)
		if change_error != OK:
			push_error("CollectionLevel: não foi possível abrir ResultScreen: " + str(change_error))


func _update_slots() -> void:
	if slots_label != null:
		slots_label.text = "Collection slots: %d / %d" % [GameState.collected_ids.size(), GameState.SLOTS]


func _build_environment() -> void:
	_add_platform(Vector2(1280, 690), Vector2(2560, 60), Color(0.20, 0.34, 0.25))


func _build_platforms() -> void:
	if _platforms_root != null:
		return

	_platforms_root = Node2D.new()
	_platforms_root.name = "Platforms"
	_platforms_root.z_index = 1
	add_child(_platforms_root)

	_add_art_platform("platform_small_garden", Vector2(280, 560), 0.62)
	_add_art_platform("platform_small_plain", Vector2(730, 535), 0.62)
	_add_art_platform("platform_fence", Vector2(1180, 510), 0.62)
	_add_art_platform("platform_small_bush", Vector2(1630, 485), 0.62)
	_add_art_platform("platform_vine_bridge", Vector2(2080, 460), 0.52)


func _set_narak_controls_enabled(enabled: bool) -> void:
	if narak == null:
		return

	if narak.has_method("set_controls_enabled"):
		narak.call("set_controls_enabled", enabled)
	else:
		narak.velocity = Vector2.ZERO
		narak.set_process_input(enabled)
		narak.set_physics_process(enabled)


func _hide_existing_platform_nodes(parent_node: Node) -> void:
	for child in parent_node.get_children():
		var node_name: String = child.name.to_lower()
		var is_platform_node: bool = (
			node_name.contains("platform")
			or node_name.contains("plataforma")
		)

		if is_platform_node:
			if child is CanvasItem:
				(child as CanvasItem).visible = false
			if child is CollisionObject2D:
				(child as CollisionObject2D).collision_layer = 0
				(child as CollisionObject2D).collision_mask = 0
			if child is CollisionShape2D:
				(child as CollisionShape2D).disabled = true
		else:
			_hide_existing_platform_nodes(child)


func _find_platform_texture(asset_name: String) -> Texture2D:
	var possible_paths: Array[String] = [
		"res://assets/platforms/%s.png" % asset_name,
		"res://assets/Plataformas/%s.png" % asset_name,
		"res://assets/Plataformas//%s.png" % asset_name
	]

	for path in possible_paths:
		if ResourceLoader.exists(path):
			var loaded: Texture2D = load(path) as Texture2D
			if loaded != null:
				return loaded

	push_warning("CollectionLevel: arte não encontrada: " + asset_name + ".png")
	return null


func _add_art_platform(asset_name: String, surface_position: Vector2, art_scale: float) -> void:
	var texture: Texture2D = _find_platform_texture(asset_name)
	if texture == null or _platforms_root == null:
		return

	var body := StaticBody2D.new()
	body.name = asset_name
	body.position = Vector2(surface_position.x, surface_position.y + 8.0)
	body.collision_layer = 1
	body.collision_mask = 1
	body.z_index = 1

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * art_scale
	sprite.z_index = 1

	var top_margin: float = 10.0
	sprite.position.y = (float(texture.get_height()) * 0.5 - top_margin) * art_scale
	body.add_child(sprite)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	var platform_width: float = float(texture.get_width()) * art_scale * 0.88
	shape.size = Vector2(maxf(platform_width, 90.0), 16.0)

	collision.position.y = 8.0
	collision.shape = shape
	body.add_child(collision)

	_platforms_root.add_child(body)


func _add_platform(center: Vector2, size: Vector2, tint: Color) -> void:
	var body := StaticBody2D.new()
	body.position = center

	var visual := ColorRect.new()
	visual.position = -size * 0.5
	visual.size = size
	visual.color = tint
	body.add_child(visual)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	add_child(body)
