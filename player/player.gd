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
var dash_dir: float = 1.0

@export_group("Crouch")
@export var crouch_speed_multiplier: float = 0.5
@export var crouch_scale_y: float = 0.6
var default_shape_height: float
var default_shape_pos_y: float
var default_sprite_pos_y: float

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var ceiling_check: RayCast2D = get_node_or_null("CeilingCheck")
@onready var weapon_holder: Node2D = $WeaponHolder
@onready var weapon: Weapon = $WeaponHolder/LaserPistol

#states
var is_dashing: bool = false
var is_crouching: bool = false

var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var facing_dir: float = 1.0

var default_sprite_scale_y: float

func _ready() -> void:
	default_sprite_scale_y = sprite.scale.y
	var capsule := collision_shape.shape as CapsuleShape2D
	default_shape_height = capsule.height
	default_shape_pos_y = collision_shape.position.y
	default_sprite_pos_y = sprite.position.y

func _physics_process(delta: float) -> void:
	# Update timersi
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta

	handle_weapon()
	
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
		velocity = Vector2(dash_dir * dash_speed, 0.0)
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
	dash_dir = facing_dir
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
	var sprite_height := sprite.texture.get_height() * default_sprite_scale_y
	var new_sprite_height := sprite_height * target_mult
	sprite.position.y = default_sprite_pos_y + (sprite_height - new_sprite_height) /2.0
	var capsule := collision_shape.shape as CapsuleShape2D
	var new_height := maxf(default_shape_height * target_mult, capsule.radius * 2.0)
	capsule.height = new_height
	collision_shape.position.y = default_shape_pos_y + (default_shape_height - new_height) / 2.0

func handle_weapon() -> void:
	var mouse_pos := get_global_mouse_position()
	var aim_dir := (mouse_pos - global_position).normalized()

	weapon_holder.rotation = aim_dir.angle()

	# Flip the gun when aiming left so it isn't upside down
	if aim_dir.x < 0.0:
		weapon_holder.scale.y = -1.0
	else:
		weapon_holder.scale.y = 1.0

	if Input.is_action_pressed("attack"):
		weapon.try_attack(aim_dir)
