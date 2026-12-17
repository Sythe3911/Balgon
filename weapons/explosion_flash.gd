class_name ExplosionFlash
extends Node2D

var radius: float = 40.0
var color: Color = Color(1.0, 0.6, 0.1, 0.6)

func _ready() -> void:
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, color)
