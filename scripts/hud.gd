extends CanvasLayer

const MAIN_MENU_SCENE := "res://scenes/ui/main_menu.tscn"

@onready var clock_label: Label = $VBoxContainer/ClockLabel
@onready var rescue_label: Label = $RescueLabel
@onready var hunger_bar: ProgressBar = $VBoxContainer/HungerBar
@onready var thirst_bar: ProgressBar = $VBoxContainer/ThirstBar
@onready var health_bar: ProgressBar = $VBoxContainer/HealthBar
@onready var inventory_label: Label = $VBoxContainer/InventoryLabel
@onready var message_label: Label = $MessageLabel
@onready var game_over_screen: Control = $GameOverScreen
@onready var death_label: Label = $GameOverScreen/Box/DeathLabel
@onready var retry_button: Button = $GameOverScreen/Box/RetryButton
@onready var load_button: Button = $GameOverScreen/Box/LoadButton
@onready var journal_panel: Control = $JournalPanel
@onready var entries_text: RichTextLabel = $JournalPanel/Page/VBoxContainer/EntriesText
@onready var win_screen: Control = $WinScreen
@onready var win_label: Label = $WinScreen/Box/WinLabel
@onready var play_again_button: Button = $WinScreen/Box/PlayAgainButton
@onready var pause_menu: Control = $PauseMenu
@onready var resume_button: Button = $PauseMenu/Box/ResumeButton
@onready var save_button: Button = $PauseMenu/Box/SaveButton
@onready var main_menu_button: Button = $PauseMenu/Box/MainMenuButton
@onready var quit_button: Button = $PauseMenu/Box/QuitButton

func _ready():
	var player = get_tree().get_first_node_in_group("player")
	var stats = player.get_node("SurvivalStats")
	stats.stats_changed.connect(_on_stats_changed.bind(stats))
	stats.died.connect(_on_died)
	retry_button.pressed.connect(_on_retry_pressed)
	load_button.pressed.connect(_on_load_pressed)
	play_again_button.pressed.connect(_on_retry_pressed)
	resume_button.pressed.connect(_close_pause_menu)
	save_button.pressed.connect(_on_save_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	SaveManager.game_loaded.connect(_on_game_loaded)
	Inventory.inventory_changed.connect(_refresh_inventory)
	Crafting.craft_result.connect(_show_message)
	Journal.journal_changed.connect(_refresh_journal)

	var cycle = get_tree().get_first_node_in_group("day_night")
	cycle.time_changed.connect(_on_time_changed)
	cycle.night_started.connect(_on_night_started)
	cycle.day_started.connect(_on_day_started)

	var fire = get_tree().get_first_node_in_group("signal_fire")
	if fire:
		fire.countdown_changed.connect(_on_countdown_changed)
		fire.rescue_arrived.connect(_on_rescue_arrived)

	rescue_label.visible = false
	_on_stats_changed(stats)
	_refresh_inventory()
	_refresh_journal()

func _unhandled_input(event):
	var ending_visible: bool = game_over_screen.visible or win_screen.visible

	if event.is_action_pressed("open_journal"):
		if ending_visible or pause_menu.visible:
			return
		journal_panel.visible = not journal_panel.visible
		get_tree().paused = journal_panel.visible

	elif event.is_action_pressed("ui_cancel"):
		if ending_visible:
			return
		if journal_panel.visible:
			journal_panel.visible = false
			get_tree().paused = false
		elif pause_menu.visible:
			_close_pause_menu()
		else:
			_open_pause_menu()

# --- Pause menu ---

func _open_pause_menu():
	pause_menu.visible = true
	get_tree().paused = true
	resume_button.grab_focus()

func _close_pause_menu():
	pause_menu.visible = false
	get_tree().paused = false

func _on_save_pressed():
	SaveManager.save_game()

func _on_main_menu_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func _on_quit_pressed():
	get_tree().quit()

# --- HUD updates ---

func _on_stats_changed(stats):
	hunger_bar.value = stats.hunger
	thirst_bar.value = stats.thirst
	health_bar.value = stats.health

func _on_time_changed(day: int, hour: float):
	var h := int(hour)
	var m := int((hour - h) * 60.0)
	clock_label.text = "Day %d   %02d:%02d" % [day, h, m]

func _on_countdown_changed(seconds_left: float):
	rescue_label.visible = seconds_left > 0.0
	rescue_label.text = "Rescue arrives in %d s" % ceili(seconds_left)

func _on_rescue_arrived():
	journal_panel.visible = false
	pause_menu.visible = false
	win_label.text = "A boat spots your signal fire.\nYou escaped Lihim ng Isla.\n\nThe Survivor's Ending"
	win_screen.visible = true
	get_tree().paused = true

func _on_night_started():
	_show_message("Night falls... find light and stay safe.")

func _on_day_started():
	_show_message("Dawn breaks. You survived the night.")

func _refresh_inventory():
	var text := "Inventory:"
	if Inventory.items.is_empty():
		text += "\n(empty)"
	for item_id in Inventory.items:
		text += "\n%s x%d" % [item_id.capitalize(), Inventory.items[item_id]]
	inventory_label.text = text

func _refresh_journal():
	var text := ""
	for entry_id in Journal.unlocked:
		var entry = Journal.ENTRIES[entry_id]
		text += "[b]%s[/b]\n%s\n\n" % [entry["title"], entry["text"]]
	entries_text.text = text

func _show_message(text: String):
	message_label.text = text
	await get_tree().create_timer(3.0).timeout
	if message_label.text == text:
		message_label.text = ""

# --- Death, retry and load ---

func _on_died(reason):
	var messages = {
		"starvation": "You starved to death.",
		"dehydration": "You died of thirst.",
		"aswang": "The Aswang got you.",
		"tiyanak": "The Tiyanak tore into you."
	}
	journal_panel.visible = false
	pause_menu.visible = false
	death_label.text = messages.get(reason, "You died.")
	load_button.visible = SaveManager.has_save()
	game_over_screen.visible = true
	get_tree().paused = true

func _on_retry_pressed():
	Inventory.clear()
	Journal.reset()
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_load_pressed():
	SaveManager.load_game()

func _on_game_loaded():
	game_over_screen.visible = false
	journal_panel.visible = false
	pause_menu.visible = false
	get_tree().paused = false
