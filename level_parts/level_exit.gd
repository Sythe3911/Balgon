extends Area2D

@export var next_level: PackedScene
@export var shop_scene: PackedScene
@export var base_reward: int = 1000
@export var par_time: float = 60.0
@export var bonus_per_second: int = 50

var elapsed: float = 0.0
var triggered: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if not triggered:
		elapsed += delta

func _on_body_entered(body: Node2D) -> void:
	if triggered or not body.has_method("add_money"):
		return
	triggered = true
	
	var seconds_under_par := maxf(par_time - elapsed, 0.0)
	var time_bonus := int(seconds_under_par) * bonus_per_second
	var total := base_reward + time_bonus
	body.add_money(total)
	
	if shop_scene == null:
		_on_shop_closed()
		return
	
	var shop = shop_scene.instantiate()
	get_tree().current_scene.add_child(shop)
	shop.set_title("Level complete!\nLevel reward: $%d      Speed bonus: $%d\nTotal earned: $%d" % [base_reward, time_bonus, total])
	shop.closed.connect(_on_shop_closed)

func _on_shop_closed() -> void:
	if next_level != null:
		get_tree().change_scene_to_packed.call_deferred(next_level)
	else:
		get_tree().reload_current_scene.call_deferred()
