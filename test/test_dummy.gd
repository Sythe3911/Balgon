extends StaticBody2D

func take_damage(amount: float, is_crit: bool) -> void:
	print("Hit for ", amount, " crit: ", is_crit)
