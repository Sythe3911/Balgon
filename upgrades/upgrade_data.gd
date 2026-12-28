class_name UpgradeData
extends ShopItem

enum Stat { DAMAGE, CRIT_CHANCE, CRIT_DAMAGE, MAX_HEALTH, MOVE_SPEED, PROJECTILE_SPEED }

@export var stat: Stat = Stat.DAMAGE
@export var amount: float = 0.1
@export var required_tag: StringName = &""


func sell_value() -> int:
	return int(price * 0.5)
