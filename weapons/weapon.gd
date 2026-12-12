class_name Weapon
extends Node2D

@export var base_damage: float = 10.0
@export var attack_cooldown: float = 0.3
@export var can_crit: bool = true
@export var tags: Array[StringName] = []

var cooldown_timer: float = 0.0
var crit_chance: float = 0.1
var crit_multiplier: float = 1.5
var lock_aim: bool = false


func _process(delta: float) -> void:
	if cooldown_timer > 0.0:
		cooldown_timer -= delta


func try_attack(aim_dir: Vector2) -> void:
	if cooldown_timer > 0.0:
		return
	else:
		cooldown_timer = attack_cooldown
		attack(aim_dir)


func attack(aim_dir: Vector2) -> void:
	# Left empty on purpose. Each weapon writes its own version.
	pass


func roll_damage() -> Dictionary:
	# Start with base damage, not a crit
	# Maybe make it a crit
	# Return both values
	var amount := base_damage
	var is_crit := false
	if can_crit and randf() < crit_chance:
		amount *= crit_multiplier
		is_crit = true
	return {"amount": amount, "is_crit": is_crit}


func has_tag(tag: StringName) -> bool:
	return tag in tags
