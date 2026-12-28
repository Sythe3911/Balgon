extends CanvasLayer

signal closed

@export_group("Vouchers")
@export var voucher_pool: Array[VoucherData] = []
@export var max_vouchers_seen: int = 2
@export var reveal_price: int = 1000

@export_group("Upgrades")
@export var upgrade_pool: Array[UpgradeData] = []
@export var upgrade_offer_count: int = 3
@export var reroll_base_price: int = 500
@export var reroll_price_step: int = 250

@onready var title_label: Label = $CenterContainer/VBoxContainer/Title
@onready var money_label: Label = $CenterContainer/VBoxContainer/MoneyLabel
@onready var voucher_card: Button = $CenterContainer/VBoxContainer/MainRow/VoucherColumn/VoucherCard
@onready var reveal_button: Button = $CenterContainer/VBoxContainer/MainRow/VoucherColumn/RevealButton
@onready var offers_row: HBoxContainer = $CenterContainer/VBoxContainer/MainRow/UpgradeColumn/Offers
@onready var reroll_button: Button = $CenterContainer/VBoxContainer/MainRow/UpgradeColumn/RerollButton
@onready var owned_label: Label = $CenterContainer/VBoxContainer/OwnedLabel
@onready var owned_row: HBoxContainer = $CenterContainer/VBoxContainer/Owned
@onready var leave_button: Button = $CenterContainer/VBoxContainer/LeaveButton

var player
var current_voucher: VoucherData = null
var voucher_sold: bool = false
var vouchers_seen: Array[VoucherData] = []

var upgrade_offers: Array[UpgradeData] = []
var upgrades_sold: Array[UpgradeData] = []
var reroll_price: int = 0


func _ready() -> void:
	get_tree().paused = true
	leave_button.pressed.connect(_on_leave_pressed)
	voucher_card.pressed.connect(_on_voucher_card_pressed)
	reveal_button.pressed.connect(_on_reveal_pressed)
	reroll_button.pressed.connect(_on_reroll_pressed)

	player = get_tree().get_first_node_in_group("player")
	if player == null:
		return

	reroll_price = reroll_base_price
	_roll_voucher()
	_roll_upgrades()
	_refresh()


# --- Vouchers ---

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


# --- Upgrades ---

func _roll_upgrades() -> void:
	upgrade_offers.clear()
	upgrades_sold.clear()
	for i in upgrade_offer_count:
		var exclude: Array = RunState.upgrades + upgrade_offers
		var upgrade := ShopRoller.roll_item(upgrade_pool, exclude) as UpgradeData
		if upgrade == null:
			break
		upgrade_offers.append(upgrade)


func _on_reroll_pressed() -> void:
	if not player.spend_money(reroll_price):
		return
	reroll_price += reroll_price_step
	_roll_upgrades()
	_refresh()


func _on_upgrade_pressed(upgrade: UpgradeData) -> void:
	if RunState.upgrades.size() >= RunState.MAX_UPGRADES:
		return
	if not player.spend_money(upgrade.price):
		return
	player.add_upgrade(upgrade)
	upgrades_sold.append(upgrade)
	_refresh()


func _on_sell_pressed(upgrade: UpgradeData) -> void:
	player.sell_upgrade(upgrade)
	_refresh()


# --- Drawing the screen ---

func _card_text(item: ShopItem) -> String:
	var rarity_name: String = ShopItem.Rarity.keys()[item.rarity].capitalize()
	return "%s\n%s\n\n%s\n\n$%d" % [item.display_name, rarity_name, item.description, item.price]


func _add_button(row: HBoxContainer, text: String, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(button)
	return button


func _clear_row(row: HBoxContainer) -> void:
	for child in row.get_children():
		row.remove_child(child)
		child.queue_free()


func _refresh() -> void:
	money_label.text = "You have $" + str(RunState.money)
	_refresh_voucher()
	_refresh_offers()
	_refresh_owned()


func _refresh_voucher() -> void:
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


func _refresh_offers() -> void:
	_clear_row(offers_row)
	var is_full := RunState.upgrades.size() >= RunState.MAX_UPGRADES
	for upgrade in upgrade_offers:
		var button := _add_button(offers_row, _card_text(upgrade), Vector2(220, 160))
		if upgrade in upgrades_sold:
			button.text = upgrade.display_name + "\n\nSOLD"
			button.disabled = true
		else:
			button.disabled = is_full or RunState.money < upgrade.price
			button.pressed.connect(_on_upgrade_pressed.bind(upgrade))

	reroll_button.text = "Reroll ($%d)" % reroll_price
	reroll_button.disabled = RunState.money < reroll_price


func _refresh_owned() -> void:
	_clear_row(owned_row)
	owned_label.text = "Your upgrades (%d/%d) - click one to sell it" % [RunState.upgrades.size(), RunState.MAX_UPGRADES]
	for upgrade in RunState.upgrades:
		var text := "%s\nSell $%d" % [upgrade.display_name, upgrade.sell_value()]
		var button := _add_button(owned_row, text, Vector2(170, 60))
		button.tooltip_text = upgrade.description
		button.pressed.connect(_on_sell_pressed.bind(upgrade))


# --- Leaving ---

func _on_leave_pressed() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()


func set_title(text: String) -> void:
	title_label.text = text
