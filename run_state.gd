extends Node

const MAX_UPGRADES := 5

var started: bool = false
var money: int = 0
var vouchers: Array[StringName] = []
var weapon: WeaponData = null
var upgrades: Array[UpgradeData] = []


func reset() -> void:
	started = false
	money = 0
	vouchers.clear()
	weapon = null
	upgrades.clear()


func get_bonus(stat: UpgradeData.Stat, weapon_tags: Array[StringName] = []) -> float:
	var total := 0.0
	for upgrade in upgrades:
		if upgrade.stat != stat:
			continue
		if upgrade.required_tag != &"" and upgrade.required_tag not in weapon_tags:
			continue
		total += upgrade.amount
	return total
