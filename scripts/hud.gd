extends CanvasLayer

@onready var hunger_bar: ProgressBar = $VBoxContainer/HungerBar
@onready var thirst_bar: ProgressBar = $VBoxContainer/ThirstBar
@onready var inventory_label: Label = $VBoxContainer/InventoryLabel
@onready var message_label: Label = $VBoxContainer2/MessageLabel
@onready var game_over_screen: Control = $GameOverScreen
@onready var death_label: Label = $GameOverScreen/Box/DeathLabel
@onready var retry_button: Button = $GameOverScreen/Box/RetryButton

func _ready():
	var player = get_tree().get_first_node_in_group("player")
	var stats = player.get_node("SurvivalStats")
	stats.stats_changed.connect(_on_stats_changed.bind(stats))
	stats.died.connect(_on_died)
	retry_button.pressed.connect(_on_retry_pressed)
	Inventory.inventory_changed.connect(_refresh_inventory)
	Crafting.craft_result.connect(_show_message)
	_on_stats_changed(stats)
	_refresh_inventory()

func _on_stats_changed(stats):
	hunger_bar.value = stats.hunger
	thirst_bar.value = stats.thirst

func _refresh_inventory():
	var text := "Inventory:"
	if Inventory.items.is_empty():
		text += "\n(empty)"
	for item_id in Inventory.items:
		text += "\n%s x%d" % [item_id.capitalize(), Inventory.items[item_id]]
	inventory_label.text = text

func _show_message(text: String):
	message_label.text = text
	await get_tree().create_timer(2.5).timeout
	if message_label.text == text:
		message_label.text = ""

func _on_died(reason):
	var messages = {
		"starvation": "You starved to death.",
		"dehydration": "You died of thirst."
	}
	death_label.text = messages.get(reason, "You died.")
	game_over_screen.visible = true
	get_tree().paused = true

func _on_retry_pressed():
	Inventory.clear()
	get_tree().paused = false
	get_tree().reload_current_scene()
