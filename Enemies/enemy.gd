class_name Enemy
extends CharacterBody2D

signal died

@export var max_health: float = 50.0
@export var money_reward: int = 10
var health: float
var is_dead: bool = false

func _enter_tree() -> void:
	add_to_group("enemies")

func _ready() -> void:
	health=max_health


func take_damage(amount: float, is_crit: bool) -> void:
	if is_dead:
		return
	health = maxf(health - amount, 0.0)
	if health <= 0.0:
		die()

func die() -> void:
	is_dead = true
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		player.add_money(money_reward)
	died.emit()
	queue_free()
