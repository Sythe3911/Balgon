extends CanvasLayer

signal closed

@export var voucher_pool: Array[VoucherData] = []
@export var offer_count: int = 3

@onready var money_label: Label = $CenterContainer/VBoxContainer/MoneyLabel
@onready var offers: HBoxContainer = $CenterContainer/VBoxContainer/Offers
@onready var leave_button: Button = $CenterContainer/VBoxContainer/LeaveButton
@onready var title_label: Label = $CenterContainer/VBoxContainer/Title

var player
var offer_buttons: Dictionary[Button, VoucherData] = {}

func _ready() -> void:
	get_tree().paused = true
	leave_button.pressed.connect(_on_leave_pressed)

	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	var options: Array[VoucherData] = []
	for voucher in voucher_pool:
		if not player.has_voucher(voucher.id):
			options.append(voucher)
	options.shuffle()
	options = options.slice(0, offer_count)

	for voucher in options:
		_make_offer(voucher)
	_refresh()

func _make_offer(voucher: VoucherData) -> void:
	var button := Button.new()
	button.text = voucher.display_name + "\n\n" + voucher.description + "\n\n$" + str(voucher.price)
	button.custom_minimum_size = Vector2(220, 160)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.pressed.connect(_on_buy_pressed.bind(button))
	offers.add_child(button)
	offer_buttons[button] = voucher

func _on_buy_pressed(button: Button) -> void:
	var voucher := offer_buttons[button]
	if not player.spend_money(voucher.price):
		return
	player.add_voucher(voucher.id)
	button.text = voucher.display_name + "\n\nSOLD"
	button.disabled = true
	offer_buttons.erase(button)
	_refresh()

func _refresh() -> void:
	money_label.text = "You have $" + str(RunState.money)
	for button in offer_buttons:
		var voucher := offer_buttons[button]
		button.disabled = RunState.money < voucher.price

func _on_leave_pressed() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()

func set_title(text: String) -> void:
	title_label.text = text
