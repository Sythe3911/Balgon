class_name MissileWeapon
extends Weapon

@export var missile_scene: PackedScene
@export var missile_speed: float = 500.0
@export var homing: bool = true
@export var turn_speed: float = 1.25
@export var explosion_radius: float = 48.0

@onready var muzzle: Marker2D = $Muzzle

func fire_missile(direction: Vector2, offset: Vector2 = Vector2.ZERO) -> void:
	var missile := missile_scene.instantiate() as Missile
	missile.direction = direction
	missile.speed = boosted_speed(missile_speed)
	missile.homing = homing
	missile.turn_speed = turn_speed
	missile.explosion_radius = explosion_radius
	missile.global_position = muzzle.global_position + offset
	var dmg := roll_damage()
	missile.damage = dmg["amount"]
	missile.is_crit = dmg["is_crit"]
	get_tree().current_scene.add_child(missile)
