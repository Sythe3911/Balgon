extends CharacterBody2D

@export_group("Movement")
@export var max_speed: float = 260.0
@export var acceleration: float = 1800.0
@export var friction: float = 2000.0
@export var jump_velocity: float = -420.0
@export var max_fall_speed: float = 900.0
@export var gravity: float = 980.0

@export_group("Dash")
@export var dash_speed: float = 900.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.5

@export_group("Crouch")
@export var crouch_speed_multiplier: float = 0.5
@export var crouch_scale_y: float = 0.6

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var ceiling_check: RayCast2D = get_node_or_null("CeilingCheck")

#states
var is_dashing: bool = false
var is_crouching: bool = false

var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var facing_dir: float = 1.0

var default_sprite_scale_y: float
var default_shape_scale_y: float

func _ready() -> void:
	default_sprite_scale_y = sprite.scale.y
	default_shape_scale_y = collision_shape.scale.y

func _physics_process(delta: float) -> void:
	# Update timers
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	var move_dir := Input.get_axis("move_left", "move_right")
	if move_dir != 0.0:
		facing_dir = sign(move_dir)
		sprite.flip_h = facing_dir < 0.0

	# Start dash
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0 and not is_dashing and not is_crouching:
		start_dash()

	# Handle active dash movement
	if is_dashing:
		dash_timer -= delta
		velocity = Vector2(facing_dir * dash_speed, 0.0)
		if dash_timer <= 0.0:
			is_dashing = false
		move_and_slide()
		return

	# Handle crouch state
	var wants_crouch := Input.is_action_pressed("crouch")
	var blocked_above := ceiling_check != null and ceiling_check.is_colliding()
	set_crouch(wants_crouch or (is_crouching and blocked_above))

	# Gravity
	if not is_on_floor():
		velocity.y = min(velocity.y + gravity * delta, max_fall_speed)

	# Jump (prevent jumping while stuck under a low ceiling)
	if Input.is_action_just_pressed("jump") and is_on_floor() and not blocked_above:
		velocity.y = jump_velocity
		set_crouch(false)

	# Horizontal movement
	var current_max_speed := max_speed * (crouch_speed_multiplier if is_crouching else 1.0)
	if move_dir != 0.0:
		velocity.x = move_toward(velocity.x, move_dir * current_max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	move_and_slide()

func start_dash() -> void:
	is_dashing = true
	set_crouch(false)
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown

func set_crouch(active: bool) -> void:
	if is_crouching == active:
		return
	is_crouching = active
	var target_mult := crouch_scale_y if is_crouching else 1.0
	sprite.scale.y = default_sprite_scale_y * target_mult
	collision_shape.scale.y = default_shape_scale_y * target_mult
