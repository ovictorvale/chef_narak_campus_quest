extends SceneTree
## Teste de movimento, colisões e coleta da CollectionLevel (Sprint 4, #15).
## Roda a cena real com física, sem abrir janela. Como rodar (na raiz do projeto):
##   godot --headless --path . --script res://scripts/tests/collection_physics_test.gd
## Para uma fase só (mais rápido):  ... collection_physics_test.gd -- bloco_h
## A saída deve terminar com "TODOS OS TESTES PASSARAM" (código de saída 0).

const LEVEL_SCENE: String = "res://scenes/collection_stage/CollectionLevel.tscn"
const RESULT_SCENE_NAME: String = "ResultScreen"
const DistractorPicker = preload("res://scripts/collection_stage/distractor_picker.gd")
const GameStateScript = preload("res://scripts/autoload/GameState.gd")

const GROUND_Y: float = 660.0
const FEET_OFFSET: float = 23.0        # a origem do Narak fica 23 px abaixo dos pés
const HEAD_STANDING_Y: float = 538.0   # topo da cabeça do Narak em pé no chão
const JUMP_RISE: float = 169.0         # altura do pulo (700² / 2·1450)
const MAX_EASY_RISE: float = 130.0     # plataforma "fácil": um pulo a partir do chão
const MAX_STEP_UP: float = 125.0       # degrau do parkour: subida máxima
const MAX_STEP_GAP: float = 130.0      # degrau do parkour: vão horizontal máximo entre bordas
const GROUND_ITEM_Y: float = 622.0

var _failures: int = 0
var _level_stage: String = ""
var GS: Node = null  # autoload GameState (em --script não é identificador global)
var _level: Node = null
var _narak: CharacterBody2D = null


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	GS = root.get_node("GameState")
	var stages: Dictionary = GameStateScript.RECIPES_BY_STAGE
	var only: PackedStringArray = OS.get_cmdline_user_args()
	for stage_id in GameStateScript.STAGE_ORDER:
		if not only.is_empty() and stage_id not in only:
			continue
		print("--- ", stage_id, " ---")
		_check_picker(stage_id, stages[stage_id])
		await _check_layout(stage_id, stages[stage_id])
		await _check_platforms(stage_id, stages[stage_id])
		await _check_walk_under(stage_id, stages[stage_id])
		await _check_jump_over_ground_item(stage_id, stages[stage_id])
		await _check_standing_collects_only_own(stage_id, stages[stage_id])
		await _check_five_wrong_choices(stage_id, stages[stage_id])
		await _check_five_right_choices(stage_id, stages[stage_id])

	print("")
	if _failures == 0:
		print("TODOS OS TESTES PASSARAM")
	else:
		print("FALHAS: %d" % _failures)
	quit(0 if _failures == 0 else 1)


# --- seleção de distratores -------------------------------------------------------------

func _check_picker(stage_id: String, targets: Array) -> void:
	var typed_targets: Array[String] = []
	for t in targets:
		typed_targets.append(str(t))
	var catalog: Array[String] = []
	for id in DistractorPicker.COLOR_FAMILY.keys():
		catalog.append(str(id))

	var always_distinct: bool = true
	var always_outside: bool = true
	var min_twins: int = 99
	for _i in range(200):
		var picked: Array[String] = DistractorPicker.pick(typed_targets, catalog, 5)
		var unique: Dictionary = {}
		for id in picked:
			unique[id] = true
			if id in typed_targets:
				always_outside = false
		if unique.size() != 5:
			always_distinct = false
		var twins: int = 0
		for t in typed_targets:
			for d in picked:
				if DistractorPicker.family_of(d) == DistractorPicker.family_of(t):
					twins += 1
					break
		min_twins = mini(min_twins, twins)

	_check("%s: 5 distratores distintos em 200 sorteios" % stage_id, always_distinct)
	_check("%s: nenhum distrator é alvo" % stage_id, always_outside)

	var possible: int = 0
	for family in _families_of(typed_targets):
		var in_targets: int = 0
		for t in typed_targets:
			if DistractorPicker.family_of(t) == family:
				in_targets += 1
		var spare: int = 0
		for id in catalog:
			if id not in typed_targets and DistractorPicker.family_of(id) == family:
				spare += 1
		possible += mini(in_targets, spare)
	_check("%s: cada cor de alvo tem distrator parecido quando o catálogo permite (>= %d alvos com par)" % [stage_id, possible], min_twins >= possible)


func _families_of(ids: Array[String]) -> Array[String]:
	var out: Array[String] = []
	for id in ids:
		var f: String = DistractorPicker.family_of(id)
		if f not in out:
			out.append(f)
	return out


# --- layout: um item por plataforma ----------------------------------------------------

func _platform_rects(stage_id: String) -> Array[Dictionary]:
	var rects: Array[Dictionary] = []
	for entry in _level.STAGE_PLATFORMS[stage_id]:
		var half: float = _level.platform_footprint_width(str(entry[0]), float(entry[3])) * 0.5
		rects.append({"name": str(entry[0]), "x": float(entry[1]), "y": float(entry[2]), "left": float(entry[1]) - half, "right": float(entry[1]) + half, "role": str(entry[4])})
	return rects


func _ground_items() -> Array[CollectibleIngredient]:
	var out: Array[CollectibleIngredient] = []
	for item in _items():
		if is_equal_approx(item.position.y, GROUND_ITEM_Y):
			out.append(item)
	return out


## Para cada plataforma, quem é o apoio: -1 = chão, ou o índice de um degrau (papel "step").
## Só degraus sem item servem de apoio, assim o parkour nunca obriga a coletar item no caminho.
func _compute_supports(rects: Array[Dictionary]) -> Dictionary:
	var supports: Dictionary = {}
	var changed: bool = true
	while changed:
		changed = false
		for i in range(rects.size()):
			if supports.has(i):
				continue
			var p: Dictionary = rects[i]
			if GROUND_Y - float(p["y"]) <= MAX_EASY_RISE:
				supports[i] = -1
				changed = true
				continue
			for j in supports.keys():
				var s: Dictionary = rects[j]
				if str(s["role"]) != "step" or j == i:
					continue
				var gap: float = maxf(0.0, maxf(float(p["left"]) - float(s["right"]), float(s["left"]) - float(p["right"])))
				if float(s["y"]) - float(p["y"]) <= MAX_STEP_UP and gap <= MAX_STEP_GAP:
					supports[i] = j
					changed = true
					break
	return supports


func _check_layout(stage_id: String, targets: Array) -> void:
	for round_index in range(5):
		await _open_level(stage_id, targets)
		var rects: Array[Dictionary] = _platform_rects(stage_id)
		if round_index == 0:
			var expected_bg: String = str(_level.STAGE_BACKGROUNDS[stage_id])
			var left: Sprite2D = _level.get_node("BackgroundLeft")
			var right: Sprite2D = _level.get_node("BackgroundRight")
			_check("%s: fundo da fase é o do próprio bloco" % stage_id, left.texture.resource_path == expected_bg and right.texture.resource_path == expected_bg)
			var arts: Dictionary = {}
			var item_platforms: int = 0
			for r in rects:
				arts[r["name"]] = true
				if str(r["role"]) == "item":
					item_platforms += 1
			_check("%s: %d plataformas (%d artes) = %d com item + degraus" % [stage_id, rects.size(), arts.size(), item_platforms], arts.size() >= 4 and item_platforms == 7 and rects.size() - item_platforms >= 3)

			var supports: Dictionary = _compute_supports(rects)
			var easy: int = 0
			var parkour: int = 0
			for i in range(rects.size()):
				if str(rects[i]["role"]) != "item" or not supports.has(i):
					continue
				if supports[i] == -1:
					easy += 1
				else:
					parkour += 1
			_check("%s: mistura de ingredientes: %d no chão, %d em plataforma fácil, %d em parkour" % [stage_id, _ground_items().size(), easy, parkour], _ground_items().size() == 3 and easy >= 2 and parkour >= 3)
			_check("%s: toda plataforma é alcançável (%d/%d)" % [stage_id, supports.size(), rects.size()], supports.size() == rects.size())

		var items: Array[CollectibleIngredient] = _items()
		var ids: Array[String] = []
		var placed: int = 0
		var clearance_ok: bool = true
		for item in items:
			ids.append(item.ingredient_id)
			if is_equal_approx(item.position.y, GROUND_ITEM_Y):
				placed += 1
				continue
			for r in rects:
				if str(r["role"]) == "item" and is_equal_approx(item.position.x, float(r["x"])) and is_equal_approx(item.position.y, float(r["y"]) - _level.ITEM_ABOVE_SURFACE):
					placed += 1
			# Quem anda pelo chão não encosta nos itens de plataforma (folga de 15 px).
			if item.position.y + 38.0 > HEAD_STANDING_Y - 15.0:
				clearance_ok = false
		var targets_present: int = 0
		for t in targets:
			if str(t) in ids:
				targets_present += 1
		var distinct: Dictionary = {}
		for id in ids:
			distinct[id] = true

		if round_index == 0 or items.size() != 10 or placed != 10 or targets_present != 5 or distinct.size() != 10 or not clearance_ok:
			_check("%s [#%d]: 10 itens distintos (5 alvos + 5 distratores)" % [stage_id, round_index], items.size() == 10 and targets_present == 5 and distinct.size() == 10)
			_check("%s [#%d]: cada item está no chão ou em cima de uma plataforma (%d/10)" % [stage_id, round_index, placed], placed == 10)
			_check("%s [#%d]: itens de plataforma com folga da cabeça de quem anda no chão" % [stage_id, round_index], clearance_ok)
		await _close_level()


# --- plataformas alcançáveis (parkour) --------------------------------------------------

func _check_platforms(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	for item in _items():
		item.queue_free()
	await physics_frame

	var rects: Array[Dictionary] = _platform_rects(stage_id)
	var supports: Dictionary = _compute_supports(rects)

	# Física real: o Narak sobe em cada plataforma a partir do apoio calculado
	# (do chão, ou de um degrau, pulando na direção dela).
	var landed: int = 0
	for i in range(rects.size()):
		if not supports.has(i):
			continue
		var p: Dictionary = rects[i]
		var sup: int = supports[i]
		var dir_action: String = ""
		if sup == -1:
			_narak.position = Vector2(float(p["x"]), GROUND_Y + FEET_OFFSET)
		else:
			var s2: Dictionary = rects[sup]
			var from_left: bool = float(p["x"]) > float(s2["x"])
			# Degraus alinhados na vertical (item acima do degrau) saem do lado do vão.
			var start_x: float = float(s2["right"]) - 15.0 if from_left else float(s2["left"]) + 15.0
			if absf(float(p["x"]) - float(s2["x"])) < 30.0:
				start_x = float(s2["x"])
			_narak.position = Vector2(start_x, float(s2["y"]) + FEET_OFFSET)
			if absf(float(p["x"]) - float(s2["x"])) >= 30.0:
				dir_action = "ui_right" if from_left else "ui_left"
		_narak.velocity = Vector2.ZERO
		for _k in range(10):
			await physics_frame
		# Plataforma bem mais baixa que o degrau: basta andar para fora da borda (queda), sem pular.
		var drop: bool = sup != -1 and float(rects[sup]["y"]) < float(p["y"]) - 20.0
		if dir_action != "":
			Input.action_press(dir_action)
		if not drop:
			Input.action_press("ui_up")
		await physics_frame
		Input.action_release("ui_up")
		# Segura a direção só até chegar ao centro da plataforma (controle aéreo), como uma pessoa.
		var airborne: bool = false
		for _k in range(150):
			await physics_frame
			if not _narak.is_on_floor():
				airborne = true
			elif airborne:
				break
			if dir_action == "ui_right" and _narak.position.x >= float(p["x"]):
				Input.action_release(dir_action)
			elif dir_action == "ui_left" and _narak.position.x <= float(p["x"]):
				Input.action_release(dir_action)
		if dir_action != "":
			Input.action_release(dir_action)
		for _k in range(20):
			await physics_frame
		var on_top: bool = absf(_narak.position.y - (float(p["y"]) + FEET_OFFSET)) < 3.0 and _narak.position.x >= float(p["left"]) - 5.0 and _narak.position.x <= float(p["right"]) + 5.0
		if on_top:
			landed += 1
		else:
			print("    não subiu em %s x=%.0f y=%.0f (Narak em x=%.0f y=%.0f)" % [p["name"], p["x"], p["y"], _narak.position.x, _narak.position.y])
	_check("%s: Narak sobe em todas as plataformas, inclusive pelo parkour (%d/%d)" % [stage_id, landed, rects.size()], landed == rects.size())
	await _close_level()


# --- movimento --------------------------------------------------------------------------

func _check_walk_under(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	# Os itens do chão ficam de fora aqui: passar por cima deles pulando é testado à parte.
	for ground_item in _ground_items():
		ground_item.queue_free()
	await physics_frame
	# Atravessar a fase andando (sem Shift, sem pular) não pode prender nem gastar vagas.
	Input.action_press("ui_right")
	var frames: int = 0
	var stuck: int = 0
	var last_x: float = _narak.position.x
	var reached_end: bool = false
	while frames < 60 * 16:
		await physics_frame
		frames += 1
		if absf(_narak.position.x - last_x) < 0.01:
			stuck += 1
		else:
			stuck = 0
		last_x = _narak.position.x
		if _narak.position.x >= 2440.0:
			reached_end = true
			break
		if stuck > 20:
			break
	Input.action_release("ui_right")
	_check("%s: andando chega ao fim da fase sem prender (x=%.0f, %.1fs)" % [stage_id, _narak.position.x, frames / 60.0], reached_end)
	_check("%s: passar por baixo de todas as plataformas não gasta nenhuma vaga" % stage_id, GS.collected_ids.is_empty())
	_check("%s: Narak segue no chão (y=%.0f)" % [stage_id, _narak.position.y], absf(_narak.position.y - 683.0) < 2.0)

	# Parede invisível: continuar andando para a direita não derruba o Narak do mundo.
	Input.action_press("ui_right")
	for _i in range(90):
		await physics_frame
	Input.action_release("ui_right")
	_check("%s: parede direita segura o Narak (x=%.0f, y=%.0f)" % [stage_id, _narak.position.x, _narak.position.y], _narak.position.x <= 2560.0 and _narak.position.y < 700.0)

	Input.action_press("ui_left")
	for _i in range(60 * 14):
		await physics_frame
		if _narak.position.x <= 40.0:
			break
	Input.action_release("ui_left")
	for _i in range(30):
		await physics_frame
	_check("%s: parede esquerda segura o Narak (x=%.0f)" % [stage_id, _narak.position.x], _narak.position.x >= 0.0 and _narak.position.y < 700.0)
	await _close_level()


## Passar por cima de um ingrediente do chão sem coletá-lo: a janela de decolagem tem que ser folgada.
func _check_jump_over_ground_item(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	var ground: Array[CollectibleIngredient] = _ground_items()
	_check("%s: tem 3 ingredientes no chão" % stage_id, ground.size() == 3)
	if ground.is_empty():
		await _close_level()
		return
	var test_x: float = ground[0].position.x
	await _close_level()

	var good_takeoffs: Array[int] = []
	for takeoff in range(60, 241, 10):
		await _open_level(stage_id, targets)
		var item: CollectibleIngredient = null
		for candidate in _ground_items():
			if is_equal_approx(candidate.position.x, test_x):
				item = candidate
		for other in _items():
			if other != item:
				other.queue_free()
		await physics_frame
		_narak.position = Vector2(test_x - 330.0, GROUND_Y + FEET_OFFSET)
		_narak.velocity = Vector2.ZERO
		for _i in range(10):
			await physics_frame
		Input.action_press("ui_right")
		var jumped: bool = false
		var frames: int = 0
		while frames < 400 and is_instance_valid(item) and _narak.position.x < test_x + 200.0:
			await physics_frame
			frames += 1
			if not jumped and test_x - _narak.position.x <= float(takeoff):
				Input.action_press("ui_up")
				jumped = true
			elif jumped:
				Input.action_release("ui_up")
		Input.action_release("ui_right")
		Input.action_release("ui_up")
		if is_instance_valid(item):
			good_takeoffs.append(takeoff)
		await _close_level()

	var window: int = 0
	if not good_takeoffs.is_empty():
		window = good_takeoffs[good_takeoffs.size() - 1] - good_takeoffs[0] + 10
	_check("%s: dá para pular por cima do item do chão sem coletar (janela de decolagem %d px, de %d a %d px antes)" % [stage_id, window, good_takeoffs[0] if not good_takeoffs.is_empty() else 0, good_takeoffs[good_takeoffs.size() - 1] if not good_takeoffs.is_empty() else 0], window >= 60)


## Pisar numa plataforma coleta o item dela e nenhum outro.
func _check_standing_collects_only_own(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	var rects: Array[Dictionary] = _platform_rects(stage_id)

	# Degraus (sem item): em pé em qualquer ponto deles não coleta nada.
	for r in rects:
		if str(r["role"]) != "step":
			continue
		for px in [float(r["left"]) + 8.0, float(r["x"]), float(r["right"]) - 8.0]:
			_narak.position = Vector2(px, float(r["y"]) + FEET_OFFSET)
			_narak.velocity = Vector2.ZERO
			for _i in range(8):
				await physics_frame
	_check("%s: ficar em pé nos degraus do parkour não coleta nada" % stage_id, GS.collected_ids.is_empty())

	# Plataformas com item: pisar coleta exatamente o item dela.
	var all_ok: bool = true
	var tested: int = 0
	for r in rects:
		if str(r["role"]) != "item" or tested >= 4:
			continue
		tested += 1
		var before: int = GS.collected_ids.size()
		_narak.position = Vector2(float(r["x"]), float(r["y"]) + FEET_OFFSET)
		_narak.velocity = Vector2.ZERO
		for _i in range(10):
			await physics_frame
		if GS.collected_ids.size() != before + 1:
			all_ok = false
			print("    plataforma x=%.0f: coletas %d -> %d" % [float(r["x"]), before, GS.collected_ids.size()])
	_check("%s: pisar numa plataforma com item coleta exatamente o item dela" % stage_id, all_ok)
	await _close_level()


# --- cinco escolhas ---------------------------------------------------------------------

func _check_five_wrong_choices(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	var wanted: Array[CollectibleIngredient] = []
	for item in _items():
		if item.ingredient_id not in targets:
			wanted.append(item)
	await _collect_by_jumping(wanted)
	_check("%s: 5 distratores podem ser escolhidos (vagas=%d)" % [stage_id, GS.collected_ids.size()], GS.is_collection_full() and GS.correct_count == 0)
	_check("%s: 0/5 reprova" % stage_id, not GS.is_approved())
	await _close_level()


func _check_five_right_choices(stage_id: String, targets: Array) -> void:
	await _open_level(stage_id, targets)
	var wanted: Array[CollectibleIngredient] = []
	for item in _items():
		if item.ingredient_id in targets:
			wanted.append(item)
	await _collect_by_jumping(wanted)
	_check("%s: os 5 alvos são coletáveis um a um (acertos=%d)" % [stage_id, GS.correct_count], GS.correct_count == 5)
	_check("%s: 5/5 aprova (Accuracy %d%%)" % [stage_id, GS.get_accuracy_percent()], GS.is_approved())
	for _i in range(60 * 3):
		await physics_frame
		if current_scene != null and current_scene.name == RESULT_SCENE_NAME:
			break
	_check("%s: após a 5ª escolha abre a ResultScreen" % stage_id, current_scene != null and current_scene.name == RESULT_SCENE_NAME)
	_level = null
	_narak = null
	if current_scene != null:
		current_scene.queue_free()
		current_scene = null
	await physics_frame


## Vai até cada item e o coleta: no chão, ficando na posição dele; em plataforma, pisando nela
## (o caminho do parkour até lá é testado em _check_platforms).
func _collect_by_jumping(wanted: Array[CollectibleIngredient]) -> void:
	wanted.sort_custom(func(a: CollectibleIngredient, b: CollectibleIngredient) -> bool: return a.position.x < b.position.x)
	for item in wanted:
		if not is_instance_valid(item):
			continue
		var wanted_id: String = item.ingredient_id
		var wanted_pos: Vector2 = item.position
		if is_equal_approx(wanted_pos.y, GROUND_ITEM_Y):
			_place_narak_on_ground_at(wanted_pos.x)
		else:
			_narak.position = Vector2(wanted_pos.x, wanted_pos.y + _level.ITEM_ABOVE_SURFACE + FEET_OFFSET)
			_narak.velocity = Vector2.ZERO
		for _i in range(30):
			await physics_frame
			if not is_instance_valid(item):
				break
		if is_instance_valid(item):
			print("    NÃO coletou %s em (%.0f, %.0f); Narak em (%.0f, %.0f)" % [wanted_id, wanted_pos.x, wanted_pos.y, _narak.position.x, _narak.position.y])
		for _i in range(20):
			await physics_frame


# --- infraestrutura ---------------------------------------------------------------------

func _open_level(stage_id: String, targets: Array) -> void:
	var typed: Array[String] = []
	for t in targets:
		typed.append(str(t))
	GS.start_level(stage_id, typed)
	_level_stage = stage_id
	var packed: PackedScene = load(LEVEL_SCENE)
	_level = packed.instantiate()
	root.add_child(_level)
	current_scene = _level
	_narak = _level.get_node("Narak")
	for _i in range(20):
		await physics_frame


func _close_level() -> void:
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	Input.action_release("ui_up")
	if is_instance_valid(_level):
		_level.queue_free()
	_level = null
	_narak = null
	current_scene = null
	await physics_frame
	await physics_frame


func _items() -> Array[CollectibleIngredient]:
	var out: Array[CollectibleIngredient] = []
	if _level == null:
		return out
	for child in _level.get_children():
		if child is CollectibleIngredient:
			out.append(child)
	return out


func _place_narak_on_ground_at(x: float) -> void:
	_narak.position = Vector2(x, GROUND_Y + FEET_OFFSET)
	_narak.velocity = Vector2.ZERO


func _check(label: String, ok: bool) -> void:
	if ok:
		print("  ok   ", label)
	else:
		print("  FALHA ", label)
		_failures += 1
