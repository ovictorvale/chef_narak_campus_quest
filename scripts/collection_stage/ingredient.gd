class_name CollectibleIngredient
extends Area2D

signal collected(ingredient_id: String, ingredient: Area2D)

@export var ingredient_id: String = ""

var _already_collected: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1

	monitoring = true
	monitorable = false

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)


func configure(new_id: String, new_texture: Texture2D) -> void:
	ingredient_id = new_id

	var ingredient_sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

	if ingredient_sprite != null:
		ingredient_sprite.texture = new_texture


func _on_body_entered(body: Node2D) -> void:
	if _already_collected:
		return

	if not body is CharacterBody2D:
		return

	# O Narak é irmão do ingrediente na CollectionLevel (não depende de current_scene).
	var parent_node: Node = get_parent()
	var narak: Node = parent_node.get_node_or_null("Narak") if parent_node != null else null
	if body != narak:
		return

	_already_collected = true

	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	collected.emit(ingredient_id, self)
