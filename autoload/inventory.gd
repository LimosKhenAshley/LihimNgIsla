extends Node

signal inventory_changed

var items := {}   # example: {"wood": 3, "stone": 1}

func add_item(item_id: String, amount := 1):
	items[item_id] = items.get(item_id, 0) + amount
	inventory_changed.emit()

func remove_item(item_id: String, amount := 1) -> bool:
	if not has_item(item_id, amount):
		return false
	items[item_id] -= amount
	if items[item_id] <= 0:
		items.erase(item_id)
	inventory_changed.emit()
	return true

func has_item(item_id: String, amount := 1) -> bool:
	return items.get(item_id, 0) >= amount

func clear():
	items.clear()
	inventory_changed.emit()
