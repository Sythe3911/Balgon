class_name Missile
extends Area2D

var direction: Vector2 = Vector2.RIGHT
var speed: float = 500.0
var damage: float = 0.0
var is_crit: bool = false
var homing: bool = true
var turn_speed: float = 4.0
var seek_range: float = 700.0
var lifetime: float = 4.0
var explosion_radius: float = 48.0

var target: Node2D = null
var retarget_interval: float = 0.1
var retarget_timer: float = 0.0
var exploded: bool = false

func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		_explode(null)
		return
	if homing:
		_steer(delta)
	position += direction * speed * delta
	rotation = direction.angle()

func _steer(delta: float) -> void:
	retarget_timer -= delta
	if retarget_timer <= 0.0 or not is_instance_valid(target):
		retarget_timer = retarget_interval
		target = Targeting.nearest_enemy(get_tree(), global_position, seek_range)
	if target == null:
		return
	var desired := global_position.direction_to(target.global_position)
	var angle_diff := direction.angle_to(desired)
	var max_turn := turn_speed * delta
	direction = direction.rotated(clampf(angle_diff, -max_turn, max_turn))

func _on_body_entered(body: Node2D) -> void:
	_explode(body)

func _explode(direct_hit: Node2D) -> void:
	if exploded:
		return
	exploded = true
	var already_hit: Array[Node2D] = []
	if direct_hit != null and direct_hit.has_method("take_damage"):
		direct_hit.take_damage(damage, is_crit)
		already_hit.append(direct_hit)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy in already_hit:
			continue
		if global_position.distance_to(enemy.global_position) <= explosion_radius:
			enemy.take_damage(damage, is_crit)
	var flash := ExplosionFlash.new()
	flash.radius = explosion_radius
	flash.global_position = global_position
	get_tree().current_scene.add_child(flash)
	queue_free()
