extends Weapon

@export var swing_arc_degrees: float = 120.0
@export var windup_time: float = 0.05
@export var swing_time: float = 0.15
@export var recover_time: float = 0.12

@onready var hitbox: Area2D = $Hitbox

var hit_this_swing: Array[Node2D] = []
var swing_down: bool = true
var swing_tween: Tween

func _ready() -> void:
	hitbox.monitoring = false
	hitbox.body_entered.connect(_on_hitbox_body_entered)


func attack(aim_dir: Vector2) -> void:
	if swing_tween and swing_tween.is_valid():
		swing_tween.kill()
	hit_this_swing.clear()
	lock_aim = true

	# Pick which side to start from, and swing to the opposite side
	var start := -_half_arc() if swing_down else _half_arc()
	var end := -start
	swing_down = not swing_down

	swing_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	# 1. Wind up
	swing_tween.tween_property(self, "rotation", start, windup_time).set_ease(Tween.EASE_OUT)
	# 2. Hitbox on
	swing_tween.tween_callback(_start_hit)
	# 3. Slash
	swing_tween.tween_property(self, "rotation", end, swing_time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 4. Hitbox off, aim unlocked
	swing_tween.tween_callback(_end_hit)
	# 5. Recover back to the mouse
	swing_tween.tween_property(self, "rotation", 0.0, recover_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _start_hit() -> void:
	hitbox.set_deferred("monitoring", true)

func _end_hit() -> void:
	hitbox.set_deferred("monitoring", false)
	lock_aim = false


func _on_hitbox_body_entered(body: Node2D) -> void:
	if body in hit_this_swing:
		return
	if body.has_method("take_damage"):
		var dmg := roll_damage()
		body.take_damage(dmg["amount"], dmg["is_crit"])
		hit_this_swing.append(body)

func _half_arc() -> float:
	return deg_to_rad(swing_arc_degrees / 2.0)
