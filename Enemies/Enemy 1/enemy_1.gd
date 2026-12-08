extends CharacterBody2D

const SPEED = 100.0
@export var gravity: float = 980.0


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta
	

	move_and_slide()
