class_name ShopRoller
extends RefCounted

const RARITY_CHANCES := {
	ShopItem.Rarity.COMMON: 57.0,
	ShopItem.Rarity.UNCOMMON: 30.0,
	ShopItem.Rarity.RARE: 10.0,
	ShopItem.Rarity.LEGENDARY: 3.0,
}


static func roll_rarity() -> ShopItem.Rarity:
	var roll := randf() * 100.0
	var running_total := 0.0
	for rarity in RARITY_CHANCES:
		running_total += RARITY_CHANCES[rarity]
		if roll < running_total:
			return rarity
	return ShopItem.Rarity.COMMON


static func pick_weighted(items: Array) -> ShopItem:
	var total := 0.0
	for item in items:
		total += item.weight
	if total <= 0.0:
		return null
	var roll := randf() * total
	for item in items:
		roll -= item.weight
		if roll < 0.0:
			return item
	return items.back()


static func roll_item(pool: Array, exclude: Array = []) -> ShopItem:
	var available := pool.filter(func(item): return item not in exclude)
	if available.is_empty():
		return null
	var rarity := roll_rarity()
	var of_rarity := available.filter(func(item): return item.rarity == rarity)
	if of_rarity.is_empty():
		of_rarity = available
	return pick_weighted(of_rarity)
