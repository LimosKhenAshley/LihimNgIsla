extends Node

signal craft_result(message: String)

const RECIPES := {
	"torch": {
		"name": "Torch",
		"cost": {"wood": 3, "stone": 1}
	},
	"shelter": {
		"name": "Shelter",
		"cost": {"wood": 4, "stone": 2}
	}
}

func can_craft(recipe_id: String) -> bool:
	var cost = RECIPES[recipe_id]["cost"]
	for item_id in cost:
		if not Inventory.has_item(item_id, cost[item_id]):
			return false
	return true

func craft(recipe_id: String) -> bool:
	if not RECIPES.has(recipe_id):
		return false
	var recipe_name = RECIPES[recipe_id]["name"]
	if not can_craft(recipe_id):
		craft_result.emit("Not enough materials for %s." % recipe_name)
		return false
	var cost = RECIPES[recipe_id]["cost"]
	for item_id in cost:
		Inventory.remove_item(item_id, cost[item_id])
	Inventory.add_item(recipe_id, 1)
	craft_result.emit("Crafted %s!" % recipe_name)
	return true
