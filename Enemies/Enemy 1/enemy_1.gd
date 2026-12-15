extends Enemy

@export var speed: float = 100.0
@export var gravity: float = 980.0

@onready var detection: Area2D = $Detection
var target: Node2D = null

func _ready() -> void:
	super()
	detection.body_entered.connect(_on_detection_body_entered)
	detection.body_exited.connect(_on_detection_body_exited)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
	
	if target != null:
		var direction := signf(target.global_position.x - global_position.x)
		velocity.x = direction * speed
	else:
		velocity.x = 0
	move_and_slide()

func _on_detection_body_entered(body: Node2D) -> void:
	target = body

func _on_detection_body_exited(body: Node2D) -> void:
	target = null
