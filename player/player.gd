extends CharacterBody2D

signal health_changed(current: float, maximum: float)
signal died
signal money_changed(amount: int)
signal shield_changed(is_ready: bool)

@export_group("Movement")
@export var max_speed: float = 260.0
@export var acceleration: float = 1800.0
@export var friction: float = 2000.0
@export var jump_velocity: float = -420.0
@export var max_fall_speed: float = 900.0
@export var gravity: float = 980.0
@export var max_air_jumps: int = 1

@export_group("Dash")
@export var dash_speed: float = 900.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.5
var dash_dir: float = 1.0

@export_group("Crouch")
@export var crouch_speed_multiplier: float = 0.5
@export var crouch_scale_y: float = 0.6
var default_shape_height: float
var default_shape_pos_y: float
var default_sprite_pos_y: float

@export_group("Weapons")
@export var starting_weapons: Array[PackedScene] = []

@export_group("Debug")
@export var debug_mode: bool = false
@export var debug_vouchers: Array[StringName] = []
@export var debug_money: int = 200000
@export var debug_shop_scene: PackedScene

@export_group("Health")
@export var max_health: float = 100.0
@export var invincibility_time: float = 0.6

@export_group("Shield")
@export var shield_reduction: float = 0.6
@export var shield_regen_time: float = 5.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var ceiling_check: RayCast2D = get_node_or_null("CeilingCheck")
@onready var weapon_holder: Node2D = $WeaponHolder

#states
var is_dashing: bool = false
var is_crouching: bool = false
var health: float
var invincible_timer: float = 0.0
var is_dead: bool = false
var air_jumps_left: int = 0
var shield_ready: bool = false
var time_since_hit: float = 0.0

var weapons: Array[Weapon] = []
var current_weapon_index: int = 0
var weapon: Weapon

var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var facing_dir: float = 1.0

var default_sprite_scale_y: float

func _enter_tree() -> void:
	add_to_group("player")

func _ready() -> void:
	default_sprite_scale_y = sprite.scale.y
	var capsule := collision_shape.shape as CapsuleShape2D
	default_shape_height = capsule.height
	default_shape_pos_y = collision_shape.position.y
	default_sprite_pos_y = sprite.position.y
	if not RunState.started:
		RunState.started = true
		if debug_mode:
			RunState.money = debug_money
			for id in debug_vouchers:
				add_voucher(id)
	if debug_mode:
		for scene in starting_weapons:
			add_weapon(scene)
		equip_weapon(0)
	elif RunState.weapon != null:
		give_weapon(RunState.weapon.scene)
	shield_ready = has_voucher(&"shield")
	health = get_max_health()
	health_changed.emit.call_deferred(health, get_max_health())
	money_changed.emit.call_deferred(RunState.money)
	shield_changed.emit.call_deferred(shield_ready)

func _physics_process(delta: float) -> void:
	if dash_cooldown_timer > 0.0:
		dash_cooldown_timer -= delta
	if invincible_timer > 0.0:
		invincible_timer -= delta
		sprite.modulate.a = 0.4 if fmod(invincible_timer, 0.2) < 0.1 else 1.0
	else:
		sprite.modulate.a = 1.0
	time_since_hit += delta
	if has_voucher(&"shield") and not shield_ready and time_since_hit >= shield_regen_time:
		set_shield(true)
	handle_weapon()
	var move_dir := Input.get_axis("move_left", "move_right")
	if move_dir != 0.0:
		facing_dir = sign(move_dir)
		sprite.flip_h = facing_dir < 0.0
	if Input.is_action_just_pressed("dash") and dash_cooldown_timer <= 0.0 and not is_dashing and not is_crouching and has_voucher(&"dash"):
		start_dash()
	if is_dashing:
		dash_timer -= delta
		velocity = Vector2(dash_dir * dash_speed, 0.0)
		if dash_timer <= 0.0:
			is_dashing = false
		move_and_slide()
		return
	var wants_crouch := Input.is_action_pressed("crouch")
	var blocked_above := ceiling_check != null and ceiling_check.is_colliding()
	set_crouch(wants_crouch or (is_crouching and blocked_above))
	if not is_on_floor():
		velocity.y = min(velocity.y + gravity * delta, max_fall_speed)
	if is_on_floor():
		air_jumps_left = max_air_jumps if has_voucher(&"double_jump") else 0
	if Input.is_action_just_pressed("jump") and not blocked_above:
		if is_on_floor():
			velocity.y = jump_velocity
			set_crouch(false)
		elif air_jumps_left > 0:
			velocity.y = jump_velocity
			air_jumps_left -= 1

	# Horizontal movement
	var current_max_speed := max_speed * (crouch_speed_multiplier if is_crouching else 1.0)
	current_max_speed *= 1.0 + RunState.get_bonus(UpgradeData.Stat.MOVE_SPEED)
	if move_dir != 0.0:
		velocity.x = move_toward(velocity.x, move_dir * current_max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
	move_and_slide()

func start_dash() -> void:
	dash_dir = facing_dir
	is_dashing = true
	set_crouch(false)
	dash_timer = dash_duration
	dash_cooldown_timer = dash_cooldown

func set_crouch(active: bool) -> void:
	if is_crouching == active:
		return
	is_crouching = active
	var target_mult := crouch_scale_y if is_crouching else 1.0
	sprite.scale.y = default_sprite_scale_y * target_mult
	var sprite_height := sprite.texture.get_height() * default_sprite_scale_y
	var new_sprite_height := sprite_height * target_mult
	sprite.position.y = default_sprite_pos_y + (sprite_height - new_sprite_height) /2.0
	var capsule := collision_shape.shape as CapsuleShape2D
	var new_height := maxf(default_shape_height * target_mult, capsule.radius * 2.0)
	capsule.height = new_height
	collision_shape.position.y = default_shape_pos_y + (default_shape_height - new_height) / 2.0

func handle_weapon() -> void:
	if weapon == null:
		return
	
	var mouse_pos := get_global_mouse_position()
	var aim_dir := (mouse_pos - global_position).normalized()

	if not weapon.lock_aim:
		weapon_holder.rotation = aim_dir.angle()
		var new_flip := -1.0 if aim_dir.x < 0.0 else 1.0
		if weapon_holder.scale.y != new_flip:
			weapon_holder.scale.y = new_flip
			weapon_holder.reset_physics_interpolation()
	
	if Input.is_action_pressed("attack"):
		weapon.try_attack(aim_dir)

func set_weapon_active(w: Weapon, active: bool) -> void:
	w.visible = active
	w.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


func add_weapon(scene: PackedScene) -> void:
	var new_weapon := scene.instantiate() as Weapon
	weapon_holder.add_child(new_weapon)
	weapons.append(new_weapon)
	set_weapon_active(new_weapon, false)


func equip_weapon(index: int) -> void:
	if weapons.is_empty():
		return
	if weapon != null:
		set_weapon_active(weapon, false)
	current_weapon_index = index
	weapon = weapons[index]
	set_weapon_active(weapon, true)


func _unhandled_input(event: InputEvent) -> void:
	if not debug_mode:
		return
	if event.is_action_pressed("open_shop"):
		open_debug_shop()
		return
	if weapons.size() < 2 or weapon.lock_aim:
		return
	if event.is_action_pressed("next_weapon"):
		equip_weapon((current_weapon_index + 1) % weapons.size())
	elif event.is_action_pressed("prev_weapon"):
		equip_weapon(posmod(current_weapon_index - 1, weapons.size()))

func take_damage(amount: float, _is_crit: bool) -> void:
	if is_dead or invincible_timer > 0.0:
		return
	time_since_hit = 0.0
	if shield_ready:
		amount *= 1.0 - shield_reduction
		set_shield(false)
	health = maxf(health - amount, 0.0)
	health_changed.emit(health, get_max_health())
	if health <= 0.0:
		die()
	else:
		invincible_timer = invincibility_time

func heal(amount: float) -> void:
	if is_dead:
		return
	health = minf(health + amount, get_max_health())
	health_changed.emit(health, get_max_health())

func die() -> void:
	is_dead = true
	died.emit()
	RunState.reset()
	get_tree().reload_current_scene.call_deferred()

func give_weapon(scene: PackedScene) -> void:
	for w in weapons:
		w.queue_free()
	weapons.clear()
	weapon = null
	add_weapon(scene)
	equip_weapon(0)

func add_voucher(id: StringName) -> void:
	if has_voucher(id):
		return
	RunState.vouchers.append(id)
	if id == &"shield":
		set_shield(true)

func has_voucher(id: StringName) -> bool:
	return id in RunState.vouchers

func add_money(amount: int) -> void:
	RunState.money += amount
	money_changed.emit(RunState.money)

func spend_money(amount: int) -> bool:
	if amount > RunState.money:
		return false
	RunState.money -= amount
	money_changed.emit(RunState.money)
	return true

func open_debug_shop() -> void:
	if debug_shop_scene == null:
		return
	var shop = debug_shop_scene.instantiate()
	get_tree().current_scene.add_child(shop)

func set_shield(active: bool) -> void:
	shield_ready = active
	shield_changed.emit(shield_ready)

func get_max_health() -> float:
	return max_health * (1.0 + RunState.get_bonus(UpgradeData.Stat.MAX_HEALTH))


func add_upgrade(upgrade: UpgradeData) -> void:
	RunState.upgrades.append(upgrade)
	health_changed.emit(health, get_max_health())


func sell_upgrade(upgrade: UpgradeData) -> void:
	if upgrade not in RunState.upgrades:
		return
	RunState.upgrades.erase(upgrade)
	add_money(upgrade.sell_value())
	health = minf(health, get_max_health())
	health_changed.emit(health, get_max_health())
