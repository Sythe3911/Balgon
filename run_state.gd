extends Node

var started: bool = false
var money: int = 0
var vouchers: Array[StringName] = []
var weapon: WeaponData = null

func reset() -> void:
	started = false
	money = 0
	vouchers.clear()
	weapon = null
