extends Weapon

@export var bolt_scene: PackedScene
@export var projectile_speed: float = 900.0

@onready var muzzle: Marker2D = $Muzzle


func attack(aim_dir: Vector2) -> void:
	var bolt := bolt_scene.instantiate() as LaserBolt
	bolt.direction = aim_dir
	bolt.speed = boosted_speed(projectile_speed)
	bolt.global_position = muzzle.global_position
	var dmg := roll_damage()
	bolt.damage = dmg["amount"]
	bolt.is_crit = dmg["is_crit"]
	get_tree().current_scene.add_child(bolt)
