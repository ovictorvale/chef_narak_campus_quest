extends Node2D
## Fase de coleta: recebe a receita preparada pela RecipePreview e inicia diretamente.

const RECIPE_FILE: String = "res://data/recipes_gdd14.json"
const DEFAULT_STAGE: String = "bloco_m"
const INGREDIENT_SCENE: PackedScene = preload("res://scenes/collection_stage/Ingredient.tscn")
const RESULT_SCREEN_SCENE: String = "res://scenes/result_screen/ResultScreen.tscn"

const ICON_HIT: Texture2D = preload("res://assets/ui/icons/icone_check.png")
const ICON_MISS: Texture2D = preload("res://assets/ui/icons/icone_close.png")
const ICON_NEUTRAL: Texture2D = preload("res://assets/ui/icons/icone_target.png")
const DistractorPicker = preload("res://scripts/collection_stage/distractor_picker.gd")
const WORLD_WIDTH: float = 2560.0
## Fundo de cada fase (o mesmo bloco da receita escolhida no CampusMap).
const STAGE_BACKGROUNDS: Dictionary = {
	"bloco_m": "res://assets/backgrounds/bloco_M_1280x720.png",
	"bloco_t": "res://assets/backgrounds/bloco_t_1280x720.png",
	"bloco_h": "res://assets/backgrounds/bloco_h_1280x720.png",
	"student_center": "res://assets/backgrounds/student_center_1280x720.png",
}
const GROUND_TOP_Y: float = 660.0
## Os 10 ingredientes de cada fase são de três tipos:
##  - no chão (STAGE_GROUND_ITEMS): o Narak os alcança andando e passa por cima dos outros pulando;
##  - em plataforma fácil: um pulo a partir do chão;
##  - em plataforma alta: exige parkour, subindo por degraus SEM item (papel "step").
## Os itens de plataforma pairam ITEM_ABOVE_SURFACE px acima do topo da pedra (centro do ícone).
## Com essa folga, quem anda pelo chão (topo da cabeça em y≈538) passa por baixo sem encostar.
const ITEM_ABOVE_SURFACE: float = 68.0
## Ingrediente no chão: centro do ícone encostando no solo (topo do chão em y=660).
const GROUND_ITEM_Y: float = 622.0
## Se o Narak cair por algum motivo, volta ao início (sem vidas nem penalidade).
const FALL_RESET_Y: float = 900.0
const NARAK_START: Vector2 = Vector2(124.0, 649.0)
## Calibração da arte de cada plataforma: largura da imagem (px) e linha (px) em que fica o topo
## da pedra, onde o Narak pisa. Enfeites (placa, poste, caixas) ficam acima dessa linha.
const PLATFORM_ART: Dictionary = {
	"platform_small_garden": {"width": 278, "surface_row": 61},
	"platform_small_plain": {"width": 310, "surface_row": 42},
	"platform_small_bush": {"width": 318, "surface_row": 49},
	"platform_fence": {"width": 278, "surface_row": 49},
	"platform_vine_bridge": {"width": 378, "surface_row": 51},
	"platform_banner": {"width": 265, "surface_row": 165},
	"platform_lamp": {"width": 344, "surface_row": 194},
	"platform_crates": {"width": 386, "surface_row": 152},
}
## Plataformas de cada bloco: [arte, x do centro, y do topo, escala, papel].
## papel "item": a plataforma carrega um ingrediente; "step": degrau SEM item, usado para o parkour.
const STAGE_PLATFORMS: Dictionary = {
	# Bloco M: duas torres de parkour (degraus subindo à direita) e plataformas fáceis entre elas.
	"bloco_m": [
		["platform_small_garden", 430.0, 585.0, 0.50, "step"],
		["platform_small_plain", 620.0, 495.0, 0.50, "step"],
		["platform_fence", 810.0, 405.0, 0.50, "item"],
		["platform_small_bush", 430.0, 405.0, 0.50, "item"],
		["platform_vine_bridge", 1180.0, 535.0, 0.45, "item"],
		["platform_small_plain", 1530.0, 535.0, 0.50, "item"],
		["platform_small_garden", 1760.0, 585.0, 0.50, "step"],
		["platform_small_plain", 1940.0, 495.0, 0.50, "step"],
		["platform_fence", 2120.0, 405.0, 0.50, "item"],
		["platform_small_bush", 1760.0, 405.0, 0.50, "item"],
		["platform_small_bush", 2420.0, 530.0, 0.50, "item"],
	],
	# Bloco T: pirâmide no centro (dois lados sobem até o topo) e plataformas fáceis nas pontas.
	"bloco_t": [
		["platform_fence", 570.0, 535.0, 0.50, "item"],
		["platform_small_garden", 850.0, 590.0, 0.50, "step"],
		["platform_small_plain", 1030.0, 500.0, 0.50, "step"],
		["platform_small_bush", 1390.0, 500.0, 0.50, "step"],
		["platform_small_plain", 1570.0, 590.0, 0.50, "step"],
		["platform_small_bush", 850.0, 410.0, 0.50, "item"],
		["platform_vine_bridge", 1210.0, 400.0, 0.45, "item"],
		["platform_fence", 1570.0, 410.0, 0.50, "item"],
		["platform_vine_bridge", 1800.0, 530.0, 0.45, "item"],
		["platform_small_garden", 2160.0, 535.0, 0.50, "item"],
		["platform_small_plain", 2470.0, 540.0, 0.50, "item"],
	],
	# Bloco H: escadaria alta no meio, com três ingredientes lá em cima.
	"bloco_h": [
		["platform_fence", 580.0, 540.0, 0.50, "item"],
		["platform_small_garden", 850.0, 585.0, 0.50, "step"],
		["platform_small_plain", 1030.0, 500.0, 0.50, "step"],
		["platform_small_bush", 1210.0, 415.0, 0.50, "step"],
		["platform_fence", 850.0, 415.0, 0.50, "item"],
		["platform_small_garden", 1030.0, 330.0, 0.50, "item"],
		["platform_small_plain", 1390.0, 330.0, 0.50, "item"],
		["platform_small_bush", 1650.0, 535.0, 0.50, "item"],
		["platform_vine_bridge", 2020.0, 530.0, 0.45, "item"],
		["platform_small_garden", 2420.0, 535.0, 0.50, "item"],
	],
	# Student Center: ponte alta de degraus, com ingredientes pendurados embaixo dela e no fim.
	"student_center": [
		["platform_fence", 540.0, 535.0, 0.50, "item"],
		["platform_small_garden", 760.0, 585.0, 0.50, "step"],
		["platform_small_plain", 940.0, 495.0, 0.50, "step"],
		["platform_small_bush", 1120.0, 410.0, 0.50, "step"],
		["platform_small_garden", 1320.0, 410.0, 0.50, "step"],
		["platform_small_plain", 1520.0, 410.0, 0.50, "step"],
		["platform_small_plain", 1220.0, 520.0, 0.50, "item"],
		["platform_small_bush", 1420.0, 520.0, 0.50, "item"],
		["platform_fence", 1690.0, 320.0, 0.50, "item"],
		["platform_vine_bridge", 1860.0, 530.0, 0.45, "item"],
		["platform_fence", 2160.0, 535.0, 0.50, "item"],
		["platform_small_bush", 2460.0, 535.0, 0.50, "item"],
	],
}
## Ingredientes no chão de cada bloco (x). O Narak passa por cima deles pulando.
const STAGE_GROUND_ITEMS: Dictionary = {
	"bloco_m": [1010.0, 1360.0, 2270.0],
	"bloco_t": [370.0, 2000.0, 2310.0],
	"bloco_h": [370.0, 1850.0, 2230.0],
	"student_center": [340.0, 2010.0, 2310.0],
}
## Ordem de desenho: plataformas < ingredientes < Narak, para nada cobrir os itens.
const Z_PLATFORMS: int = 1
const Z_ITEMS: int = 2
const Z_NARAK: int = 3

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

	narak.z_index = Z_NARAK
	_load_stage_data()
	_apply_stage_background()
	_hide_existing_platform_nodes(self)
	_build_environment()
	_setup_accessible_hud()
	_enforce_hidden_recipe_list()

	AudioManager.play_bgm("fases")
	# RecipePreview já realizou a memorização; iniciar diretamente a coleta.
	if recipe_label != null:
		recipe_label.text = ""
	if countdown_label != null:
		countdown_label.text = ""
	if recipe_panel != null:
		recipe_panel.hide()
	_start_collection()
	_update_slots()


func _apply_stage_background() -> void:
	# O mapa é 2560 px: dois sprites lado a lado com a arte 1280x720 do bloco atual.
	var path: String = str(STAGE_BACKGROUNDS.get(GameState.current_level, STAGE_BACKGROUNDS[DEFAULT_STAGE]))
	var texture: Texture2D = load(path) as Texture2D
	if texture == null:
		push_warning("CollectionLevel: fundo não encontrado: " + path)
		return
	for node_name in ["BackgroundLeft", "BackgroundRight"]:
		var sprite: Sprite2D = get_node_or_null(node_name) as Sprite2D
		if sprite != null:
			sprite.texture = texture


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

	# RecipePreview deve preparar o estado antes de trocar para esta cena.
	# Só preservamos os dados quando pertencem à fase que está sendo aberta.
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

	var catalog_ids: Array[String] = []
	for catalog_key in _catalog.keys():
		catalog_ids.append(str(catalog_key))

	# Distratores da mesma família de cor dos alvos: só a memória separa certo de errado.
	var distractors: Array[String] = DistractorPicker.pick(ids, catalog_ids, GameState.SLOTS)
	if distractors.size() < GameState.SLOTS:
		push_error("CollectionLevel: são necessários pelo menos 5 distratores no catálogo.")
		return
	ids.append_array(distractors)

	# A ordem dos ingredientes e suas posições mudam a cada partida.
	ids.shuffle()
	var spawn_positions: Array[Vector2] = _generate_spawn_positions(ids.size())
	for index in range(mini(ids.size(), spawn_positions.size())):
		_create_collectible(ids[index], spawn_positions[index])

	if _collectible_nodes.size() < GameState.SLOTS:
		push_error("CollectionLevel: menos de 5 ingredientes disponíveis; as 5 escolhas não são possíveis.")

	if _collectible_nodes.is_empty():
		if status_label != null:
			status_label.text = "Ingredient icons could not be loaded. Check recipes_gdd14.json."
		push_error("CollectionLevel: nenhum ingrediente foi criado; confira os caminhos 'icon' no JSON.")


func _generate_spawn_positions(amount: int) -> Array[Vector2]:
	## Ingredientes no chão + um por plataforma "item", no centro dela.
	## A ordem é sorteada: qual ingrediente cai em qual lugar muda a cada partida.
	var selected: Array[Vector2] = []
	for ground_x in STAGE_GROUND_ITEMS.get(GameState.current_level, STAGE_GROUND_ITEMS[DEFAULT_STAGE]):
		selected.append(Vector2(float(ground_x), GROUND_ITEM_Y))
	for entry in _current_platform_layout():
		if str(entry[4]) == "item":
			selected.append(Vector2(float(entry[1]), float(entry[2]) - ITEM_ABOVE_SURFACE))
	selected.shuffle()
	if selected.size() > amount:
		selected.resize(amount)
	return selected


func _current_platform_layout() -> Array:
	return STAGE_PLATFORMS.get(GameState.current_level, STAGE_PLATFORMS[DEFAULT_STAGE])


func _create_collectible(ingredient_id: String, world_position: Vector2) -> void:
	var ingredient_data: Variant = _catalog.get(ingredient_id, {})
	if not (ingredient_data is Dictionary):
		return

	var icon_path: String = str(ingredient_data.get("icon", ""))
	if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
		push_warning("CollectionLevel: ícone não encontrado para " + ingredient_id + ": " + icon_path)
		return

	var texture: Texture2D = load(icon_path) as Texture2D
	if texture == null:
		push_warning("CollectionLevel: não foi possível carregar o ícone de " + ingredient_id)
		return

	var item := INGREDIENT_SCENE.instantiate() as CollectibleIngredient
	if item == null:
		push_error("CollectionLevel: não foi possível instanciar Ingredient.tscn.")
		return

	item.name = "Ingredient_" + ingredient_id
	item.position = world_position
	item.z_index = Z_ITEMS
	item.configure(ingredient_id, texture)
	item.collected.connect(_on_ingredient_collected)
	add_child(item)
	_collectible_nodes.append(item)


func _on_ingredient_collected(ingredient_id: String, item: Area2D) -> void:
	if not _collecting or _phase_finished or GameState.is_collection_full():
		return

	var was_correct: bool = GameState.register_collection(ingredient_id)
	item.queue_free()
	_collectible_nodes.erase(item)
	_update_slots()

	var display_name: String = _get_ingredient_display_name(ingredient_id)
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

	# Mantém o feedback da quinta escolha visível antes da conclusão.
	await get_tree().create_timer(1.2).timeout

	# Mensagem neutra: a aprovação depende do resultado de Accuracy.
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
	# Chão contínuo (topo em y=660) e paredes invisíveis: o Narak nunca sai do mundo.
	_add_platform(Vector2(WORLD_WIDTH * 0.5, GROUND_TOP_Y + 30.0), Vector2(WORLD_WIDTH, 60.0), Color(0.20, 0.34, 0.25))
	_add_invisible_wall(Vector2(-30.0, 360.0))
	_add_invisible_wall(Vector2(WORLD_WIDTH + 30.0, 360.0))


func _add_invisible_wall(center: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(60.0, 1600.0)
	collision.shape = shape
	body.add_child(collision)
	add_child(body)


func _physics_process(_delta: float) -> void:
	# Rede de segurança contra travamento: se cair do mundo, volta ao ponto inicial.
	if narak != null and _collecting and narak.position.y > FALL_RESET_Y:
		narak.position = NARAK_START
		narak.velocity = Vector2.ZERO


func _build_platforms() -> void:
	# As plataformas são criadas ao entrar na CollectionLevel, após a RecipePreview.
	if _platforms_root != null:
		return

	_platforms_root = Node2D.new()
	_platforms_root.name = "Platforms"
	_platforms_root.z_index = Z_PLATFORMS
	add_child(_platforms_root)

	# As plataformas são OPCIONAIS: a fase inteira é percorrida andando pelo chão.
	# Por isso a colisão é "one-way" (só segura por cima): o Narak passa por baixo e
	# pelos lados sem ficar preso e pode subir pulando de baixo para cima.
	# Cada bloco tem o seu próprio layout em STAGE_PLATFORMS (degraus e plataformas com item).
	# Menor valor de Y = mais alto na tela; o pulo do Narak alcança ~137 px.
	for entry in _current_platform_layout():
		_add_art_platform(str(entry[0]), Vector2(float(entry[1]), float(entry[2])), float(entry[3]))


func _set_narak_controls_enabled(enabled: bool) -> void:
	if narak == null:
		return

	# O próprio script do Narak bloqueia a entrada e a física durante a memorização.
	if narak.has_method("set_controls_enabled"):
		narak.call("set_controls_enabled", enabled)
	else:
		narak.velocity = Vector2.ZERO
		narak.set_process_input(enabled)
		narak.set_physics_process(enabled)


func _hide_existing_platform_nodes(parent_node: Node) -> void:
	# Esconde plataformas que já estavam salvas na cena .tscn.
	# As plataformas da coleta são criadas pelo script ao entrar nesta fase.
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

	var art: Dictionary = PLATFORM_ART.get(asset_name, {"width": texture.get_width(), "surface_row": 10})
	var surface_row: float = float(art["surface_row"]) - 2.0  # inclui o contorno escuro da pedra

	# O corpo fica no topo da pedra (surface_position.y = onde o Narak pisa).
	var body := StaticBody2D.new()
	body.name = asset_name
	body.position = surface_position
	body.collision_layer = 1
	body.collision_mask = 1
	body.z_index = 1

	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * art_scale
	# Alinha a linha do topo da pedra da arte com o topo da colisão.
	sprite.position.y = (float(texture.get_height()) * 0.5 - surface_row) * art_scale
	body.add_child(sprite)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(maxf(platform_footprint_width(asset_name, art_scale), 90.0), 16.0)
	collision.one_way_collision = true
	collision.position.y = 8.0  # topo da colisão exatamente em surface_position.y
	collision.shape = shape
	body.add_child(collision)

	_platforms_root.add_child(body)


## Largura útil (onde dá para pisar) de uma plataforma na escala dada.
static func platform_footprint_width(asset_name: String, art_scale: float) -> float:
	var art: Dictionary = PLATFORM_ART.get(asset_name, {"width": 200})
	return float(art["width"]) * art_scale * 0.9


func _add_platform_decoration(asset_name: String, world_position: Vector2, art_scale: float) -> void:
	var texture: Texture2D = _find_platform_texture(asset_name)
	if texture == null or _platforms_root == null:
		return

	var sprite := Sprite2D.new()
	sprite.name = asset_name
	sprite.texture = texture
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = world_position
	sprite.scale = Vector2.ONE * art_scale
	sprite.z_index = 2
	_platforms_root.add_child(sprite)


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
