extends Weapon

@export var missile_scene: PackedScene
@export var missile_speed: float = 500.0
@export var turn_speed: float = 1.25
@export var explosion_radius: float = 48.0

@onready var muzzle: Marker2D = $Muzzle

func attack(aim_dir: Vector2) -> void:
	var missile := missile_scene.instantiate() as Missle
	missile.explosion_radius = explosion_radius
	missile.direction = aim_dir
	missile.speed = missile_speed
	missile.turn_speed = turn_speed
	missile.homing = true
	missile.global_position = muzzle.global_position
	var dmg := roll_damage()
	missile.damage = dmg["amount"]
	missile.is_crit = dmg["is_crit"]
	get_tree().current_scene.add_child(missile)
