class_name LaserBolt
extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 900.0
var damage: float = 0.0
var is_crit: bool = false


func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, is_crit)
	queue_free()
