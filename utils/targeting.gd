class_name Targeting
extends RefCounted

static func nearest_enemy(tree: SceneTree, from: Vector2, max_range: float = INF) -> Node2D:
	var nearest: Node2D = null
	var nearest_distance := max_range
	for enemy in tree.get_nodes_in_group("enemies"):
		var distance: float = from.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	return nearest
