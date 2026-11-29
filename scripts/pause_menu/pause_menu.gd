extends CanvasLayer
## Menu de pausa (autoload). Esc pausa e retoma nas cenas de jogo
## (RecipePreview e CollectionLevel). Nas outras cenas o Esc não faz nada.

const RECIPE_PREVIEW_SCENE := "res://scenes/recipe_preview/RecipePreview.tscn"
const COLLECTION_SCENE := "res://scenes/collection_stage/CollectionLevel.tscn"
const CAMPUS_MAP_SCENE := "res://scenes/campus_map/CampusMap.tscn"
# Fundo da pausa: translucido no jogo; opaco na memorizacao, para que a
# receita nao fique visivel com o cronometro parado.
const DIM_GAME := Color(0.0, 0.0, 0.0, 0.65)
const DIM_OPAQUE := Color(0.04, 0.09, 0.16, 1.0)
const OPTIONS_SCENE: PackedScene = preload("res://scenes/options/OptionsPanel.tscn")

@onready var dim: ColorRect = $Dim
@onready var center: CenterContainer = $Center
@onready var resume_button: Button = $Center/Panel/Margin/Content/ResumeButton
@onready var restart_button: Button = $Center/Panel/Margin/Content/RestartButton
@onready var map_button: Button = $Center/Panel/Margin/Content/MapButton
@onready var options_button: Button = $Center/Panel/Margin/Content/OptionsButton

var _options_panel: Control = null


func _ready() -> void:
	# Precisa continuar funcionando com o jogo pausado.
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(resume)
	restart_button.pressed.connect(_on_restart_pressed)
	map_button.pressed.connect(_on_map_pressed)
	options_button.pressed.connect(_on_options_pressed)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _options_panel != null:
		return  # o próprio painel de opções trata o Esc
	if visible:
		resume()
	elif _is_pausable_scene():
		pause()
	else:
		return
	get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	# Se a cena mudar com o jogo pausado (ex.: fim da coleta), solta a pausa
	# para não deixar a próxima tela congelada.
	if visible and not _is_pausable_scene():
		resume()


func pause() -> void:
	if not _is_pausable_scene():
		return
	get_tree().paused = true
	dim.color = DIM_OPAQUE if _is_preview_scene() else DIM_GAME
	center.visible = true
	visible = true
	resume_button.grab_focus()


func resume() -> void:
	visible = false
	_close_options()
	get_tree().paused = false


func _is_preview_scene() -> bool:
	var scene: Node = get_tree().current_scene
	return scene != null and scene.scene_file_path == RECIPE_PREVIEW_SCENE


func _is_pausable_scene() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.scene_file_path in [RECIPE_PREVIEW_SCENE, COLLECTION_SCENE]


func _on_restart_pressed() -> void:
	# Reinicia o mesmo bloco desde a RecipePreview, com contadores zerados.
	GameState.restart_current_level()
	resume()
	get_tree().change_scene_to_file(RECIPE_PREVIEW_SCENE)


func _on_map_pressed() -> void:
	resume()
	get_tree().change_scene_to_file(CAMPUS_MAP_SCENE)


func _on_options_pressed() -> void:
	if _options_panel != null:
		return
	_options_panel = OPTIONS_SCENE.instantiate()
	add_child(_options_panel)
	_options_panel.closed.connect(_close_options)
	center.visible = false


func _close_options() -> void:
	if _options_panel == null:
		return
	_options_panel.queue_free()
	_options_panel = null
	center.visible = true
	if visible:
		options_button.grab_focus.call_deferred()
