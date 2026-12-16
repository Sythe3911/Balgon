extends CanvasLayer

@export var weapon_pool: Array[WeaponData] = []
@export var choice_count: int = 3

@onready var choices: HBoxContainer = $CenterContainer/VBoxContainer/Choices

func _ready() -> void:
	if RunState.weapon != null:
		queue_free()
		return
	get_tree().paused = true
	var options := weapon_pool.duplicate()
	options.shuffle()
	options = options.slice(0, choice_count)
	for data in options:
		_make_button(data)

func _make_button(data: WeaponData) -> void:
	var button := Button.new()
	button.text = data.display_name + "\n\n" + data.description
	button.custom_minimum_size = Vector2(220, 140)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(_on_choice_pressed.bind(data))
	choices.add_child(button)

func _on_choice_pressed(data: WeaponData) -> void:
	RunState.weapon = data
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		player.give_weapon(data.scene)
	get_tree().paused = false
	queue_free()
