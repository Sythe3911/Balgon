extends CharacterBody2D

@export var max_speed: float = 260.0
@export var acceleration: float = 1800.0
@export var friction: float = 2000.0
@export var jump_velocity: float = -420.0
@export var max_fall_speed: float = 900.0
@export var gravity: float = 980.0

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y = min(velocity.y + gravity * delta, max_fall_speed)
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	
	var move_dir := Input.get_axis("move_left", "move_right")
	if move_dir != 0.0:
		velocity.x = move_toward(velocity.x, move_dir * max_speed, acceleration * delta)
		sprite.flip_h = move_dir < 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	move_and_slide()
