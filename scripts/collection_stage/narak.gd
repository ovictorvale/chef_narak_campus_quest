extends CharacterBody2D
## Movimento do Narak: A/D ou setas para andar, Shift para correr e Espaço/W/↑ para pular.

@export var walk_speed: float = 260.0
@export var run_speed: float = 430.0
@export var jump_velocity: float = -730.0
@export var gravity: float = 1450.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _jump_requested: bool = false
var _controls_enabled: bool = true


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	_jump_requested = false
	if not enabled:
		velocity = Vector2.ZERO
		if animated_sprite != null and animated_sprite.sprite_frames != null and animated_sprite.sprite_frames.has_animation("idle"):
			animated_sprite.play("idle")
			if GameState.reduce_animations_enabled:
				animated_sprite.stop()


func _input(event: InputEvent) -> void:
	if not _controls_enabled:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_W or event.keycode == KEY_UP:
			AudioManager.play_sfx("pulo")
			_jump_requested = true


func _physics_process(delta: float) -> void:
	if not _controls_enabled:
		velocity = Vector2.ZERO
		return
	var direction := Input.get_axis("ui_left", "ui_right")
	if Input.is_key_pressed(KEY_A):
		direction -= 1.0
	if Input.is_key_pressed(KEY_D):
		direction += 1.0
	direction = clampf(direction, -1.0, 1.0)

	var is_running := Input.is_key_pressed(KEY_SHIFT)
	var target_speed := run_speed if is_running else walk_speed
	velocity.x = move_toward(velocity.x, direction * target_speed, 1800.0 * delta)

	if not is_on_floor():
		velocity.y += gravity * delta
	elif velocity.y > 0.0:
		velocity.y = 0.0

	if is_on_floor() and (_jump_requested or Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up")):
		velocity.y = jump_velocity
	_jump_requested = false

	if direction != 0.0:
		animated_sprite.flip_h = direction < 0.0

	move_and_slide()
	_update_animation(direction)


func _update_animation(direction: float) -> void:
	if not is_on_floor():
		if animated_sprite.animation != "jump" or not animated_sprite.is_playing():
			animated_sprite.play("jump")
	elif absf(direction) < 0.01:
		if animated_sprite.animation != "idle":
			animated_sprite.play("idle")
		if GameState.reduce_animations_enabled:
			animated_sprite.stop()
	elif Input.is_key_pressed(KEY_SHIFT):
		if animated_sprite.animation != "run" or not animated_sprite.is_playing():
			animated_sprite.play("run")
	else:
		if animated_sprite.animation != "walk" or not animated_sprite.is_playing():
			animated_sprite.play("walk")
