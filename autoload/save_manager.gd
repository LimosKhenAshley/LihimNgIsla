extends Node

signal game_loaded

const SAVE_PATH := "user://savegame.json"
const SHELTER_SCENE := preload("res://scenes/world/shelter.tscn")

func _unhandled_input(event):
	if get_tree().get_first_node_in_group("player") == null:
		return
	if event.is_action_pressed("save_game"):
		save_game()
	elif event.is_action_pressed("load_game"):
		load_game()

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func continue_game():
	get_tree().change_scene_to_file("res://scenes/world/world.tscn")
	await get_tree().process_frame
	await get_tree().process_frame
	load_game()

func _say(text: String):
	Crafting.craft_result.emit(text)

func save_game():
	var tree := get_tree()
	var player = tree.get_first_node_in_group("player")
	var cycle = tree.get_first_node_in_group("day_night")
	var stats = player.get_node("SurvivalStats")
	if stats.is_dead:
		return

	var shelters := []
	for s in tree.get_nodes_in_group("shelter"):
		shelters.append([s.global_position.x, s.global_position.y])

	var gatherables := {}
	for g in tree.get_nodes_in_group("gatherable"):
		gatherables[str(g.name)] = g.uses

	var kapres := {}
	for k in tree.get_nodes_in_group("kapre"):
		kapres[str(k.name)] = k.appeased

	var fire_data := {"lit": false, "time_left": 0.0}
	var fire_node = tree.get_first_node_in_group("signal_fire")
	if fire_node:
		fire_data = {"lit": fire_node.lit, "time_left": fire_node.time_left}

	var data := {
		"player_pos": [player.global_position.x, player.global_position.y],
		"hunger": stats.hunger,
		"thirst": stats.thirst,
		"health": stats.health,
		"torch_on": player.torch_on,
		"items": Inventory.items,
		"journal": Journal.unlocked,
		"day": cycle.day,
		"hour": cycle.hour,
		"shelters": shelters,
		"gatherables": gatherables,
		"kapres": kapres,
		"signal_fire": fire_data
	}

	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		_say("Could not save the game.")
		return
	file.store_string(JSON.stringify(data))
	file.close()
	_say("Game saved.")

func load_game():
	if not has_save():
		_say("No saved game found.")
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var data = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(data) != TYPE_DICTIONARY:
		_say("The save file is damaged.")
		return

	var tree := get_tree()
	tree.paused = false   # in case we are loading from the game over screen
	var player = tree.get_first_node_in_group("player")
	var cycle = tree.get_first_node_in_group("day_night")
	var stats = player.get_node("SurvivalStats")

	# Player and stats
	stats.is_dead = false
	player.global_position = Vector2(data["player_pos"][0], data["player_pos"][1])
	stats.hunger = data["hunger"]
	stats.thirst = data["thirst"]
	stats.health = data["health"]
	stats.stats_changed.emit()
	player.torch_on = data["torch_on"]
	player.torch_light.enabled = player.torch_on

	# Inventory (JSON turns whole numbers into floats, so convert back)
	Inventory.clear()
	for item_id in data["items"]:
		Inventory.add_item(item_id, int(data["items"][item_id]))

	# Journal
	Journal.set_unlocked(data.get("journal", ["arrival"]))

	# Gatherables
	for g in tree.get_nodes_in_group("gatherable"):
		var key := str(g.name)
		if data["gatherables"].has(key):
			g.set_uses(int(data["gatherables"][key]))

	# Kapre
	var saved_kapres: Dictionary = data.get("kapres", {})
	for k in tree.get_nodes_in_group("kapre"):
		var kapre_key := str(k.name)
		if saved_kapres.has(kapre_key):
			k.set_appeased(bool(saved_kapres[kapre_key]))

	# Signal fire
	var saved_fire: Dictionary = data.get("signal_fire", {})
	var fire_node = tree.get_first_node_in_group("signal_fire")
	if fire_node:
		fire_node.set_state(bool(saved_fire.get("lit", false)), float(saved_fire.get("time_left", 0.0)))

	# Shelters: remove the current ones, then place the saved ones
	for s in tree.get_nodes_in_group("shelter"):
		s.queue_free()
	var world = player.get_parent()
	for pos in data["shelters"]:
		var shelter := SHELTER_SCENE.instantiate()
		world.add_child(shelter)
		world.move_child(shelter, player.get_index())
		shelter.global_position = Vector2(pos[0], pos[1])

	# Time of day
	cycle.day = int(data["day"])
	cycle.hour = float(data["hour"])
	var night_now: bool = cycle._check_night()
	if night_now != cycle.is_night:
		cycle.is_night = night_now
		if night_now:
			cycle.night_started.emit()
		else:
			cycle.day_started.emit()

	game_loaded.emit()
	_say("Game loaded.")

	# Work out whether the player is standing inside a shelter
	await tree.physics_frame
	await tree.physics_frame
	var count := 0
	for s in tree.get_nodes_in_group("shelter"):
		if not s.is_queued_for_deletion() and s.safe_zone.overlaps_body(player):
			count += 1
	player.safe_zones = count
