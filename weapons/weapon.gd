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
	pass


func roll_damage() -> Dictionary:
	var amount := base_damage * (1.0 + RunState.get_bonus(UpgradeData.Stat.DAMAGE, tags))
	var is_crit := false
	var total_crit_chance := crit_chance + RunState.get_bonus(UpgradeData.Stat.CRIT_CHANCE)
	if can_crit and randf() < total_crit_chance:
		amount *= crit_multiplier + RunState.get_bonus(UpgradeData.Stat.CRIT_DAMAGE)
		is_crit = true
	return {"amount": amount, "is_crit": is_crit}


func boosted_speed(base_speed: float) -> float:
	return base_speed * (1.0 + RunState.get_bonus(UpgradeData.Stat.PROJECTILE_SPEED))


func has_tag(tag: StringName) -> bool:
	return tag in tags
