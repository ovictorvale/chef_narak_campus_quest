extends CharacterBody2D
## Movimento do Narak: A/D ou setas para andar, Shift para correr e Espaço/W/↑ para pular.

@export var walk_speed: float = 260.0
@export var run_speed: float = 430.0
## Pulo de ~169 px de altura (v²/2g): alcança com folga as plataformas da CollectionLevel (~110–155 px acima do chão).
@export var jump_velocity: float = -700.0
@export var gravity: float = 1450.0
## Conforto: nenhuma ação exige reflexo rápido ou timing exato.
## Tolerância para pular logo depois de sair de uma borda (coyote time).
@export var coyote_time: float = 0.15
## Tolerância para apertar pulo um pouco antes de tocar o chão (jump buffer).
@export var jump_buffer_time: float = 0.18

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var _jump_requested: bool = false
var _controls_enabled: bool = true
var _coyote_left: float = 0.0
var _jump_buffer_left: float = 0.0


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	_jump_requested = false
	_coyote_left = 0.0
	_jump_buffer_left = 0.0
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

	if is_on_floor():
		_coyote_left = coyote_time
	else:
		_coyote_left = maxf(_coyote_left - delta, 0.0)

	if _jump_requested or Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
		_jump_buffer_left = jump_buffer_time
	else:
		_jump_buffer_left = maxf(_jump_buffer_left - delta, 0.0)
	_jump_requested = false

	if _jump_buffer_left > 0.0 and _coyote_left > 0.0:
		velocity.y = jump_velocity
		_jump_buffer_left = 0.0
		_coyote_left = 0.0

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
