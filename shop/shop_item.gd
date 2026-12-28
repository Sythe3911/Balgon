class_name ShopItem
extends Resource

enum Rarity {COMMON, UNCOMMON, RARE, LEGENDARY}
@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var price: int = 5
@export var rarity: Rarity = Rarity.COMMON
@export var weight: float = 1.0
