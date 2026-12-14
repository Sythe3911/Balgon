extends CanvasLayer

@onready var health_bar: ProgressBar = $HealthBar
@onready var money_label: Label = $MoneyLabel

func _ready() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	player.health_changed.connect(_on_health_changed)
	player.money_changed.connect(_on_money_changed)

func _on_health_changed(current: float, maximum: float) -> void:
	health_bar.max_value = maximum
	health_bar.value = current

func _on_money_changed(amount: int) -> void:
	money_label.text = "$" + str(amount)
