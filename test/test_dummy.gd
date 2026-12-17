extends StaticBody2D

func take_damage(amount: float, is_crit: bool) -> void:
	print("Hit for ", amount, " crit: ", is_crit)

func _enter_tree() -> void:
	add_to_group("enemies")
