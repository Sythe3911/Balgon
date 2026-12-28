extends CanvasLayer

signal closed

@export var voucher_pool: Array[VoucherData] = []
@export var max_vouchers_seen: int = 2
@export var reveal_price: int = 1000

@onready var title_label: Label = $CenterContainer/VBoxContainer/Title
@onready var money_label: Label = $CenterContainer/VBoxContainer/MoneyLabel
@onready var voucher_card: Button = $CenterContainer/VBoxContainer/VoucherCard
@onready var reveal_button: Button = $CenterContainer/VBoxContainer/RevealButton
@onready var leave_button: Button = $CenterContainer/VBoxContainer/LeaveButton

var player
var current_voucher: VoucherData = null
var voucher_sold: bool = false
var vouchers_seen: Array[VoucherData] = []


func _ready() -> void:
	get_tree().paused = true
	leave_button.pressed.connect(_on_leave_pressed)
	voucher_card.pressed.connect(_on_voucher_card_pressed)
	reveal_button.pressed.connect(_on_reveal_pressed)

	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	_roll_voucher()
	_refresh()


func _voucher_exclude_list() -> Array:
	var exclude: Array = vouchers_seen.duplicate()
	for voucher in voucher_pool:
		if player.has_voucher(voucher.id):
			exclude.append(voucher)
	return exclude


func _roll_voucher() -> void:
	current_voucher = ShopRoller.roll_item(voucher_pool, _voucher_exclude_list()) as VoucherData
	voucher_sold = false
	if current_voucher != null:
		vouchers_seen.append(current_voucher)


func _can_reveal() -> bool:
	if vouchers_seen.size() >= max_vouchers_seen:
		return false
	var exclude := _voucher_exclude_list()
	return voucher_pool.any(func(voucher): return voucher not in exclude)


func _on_voucher_card_pressed() -> void:
	if current_voucher == null or voucher_sold:
		return
	if not player.spend_money(current_voucher.price):
		return
	player.add_voucher(current_voucher.id)
	voucher_sold = true
	_refresh()


func _on_reveal_pressed() -> void:
	if not _can_reveal():
		return
	if not player.spend_money(reveal_price):
		return
	_roll_voucher()
	_refresh()


func _card_text(item: ShopItem) -> String:
	var rarity_name: String = ShopItem.Rarity.keys()[item.rarity].capitalize()
	return "%s\n%s\n\n%s\n\n$%d" % [item.display_name, rarity_name, item.description, item.price]


func _refresh() -> void:
	money_label.text = "You have $" + str(RunState.money)

	if current_voucher == null:
		voucher_card.text = "No vouchers left"
		voucher_card.disabled = true
	elif voucher_sold:
		voucher_card.text = current_voucher.display_name + "\n\nSOLD"
		voucher_card.disabled = true
	else:
		voucher_card.text = _card_text(current_voucher)
		voucher_card.disabled = RunState.money < current_voucher.price

	reveal_button.text = "See next voucher ($%d)" % reveal_price
	reveal_button.visible = _can_reveal()
	reveal_button.disabled = RunState.money < reveal_price


func _on_leave_pressed() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()


func set_title(text: String) -> void:
	title_label.text = text
