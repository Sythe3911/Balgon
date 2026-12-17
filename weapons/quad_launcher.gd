extends MissileWeapon

@export var side_spacing: float = 10.0
@export var back_spacing: float = 18.0

func attack(aim_dir: Vector2) -> void:
	var side := aim_dir.orthogonal()
	for row in 2:
		for column in 2:
			var side_offset := side * side_spacing * (column - 0.5)
			var back_offset := -aim_dir * back_spacing * row
			fire_missile(aim_dir, side_offset + back_offset)
