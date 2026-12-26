extends Control

const WORLD_SCENE := "res://scenes/world/world.tscn"

@onready var new_game_button: Button = $Box/NewGameButton
@onready var continue_button: Button = $Box/ContinueButton
@onready var quit_button: Button = $Box/QuitButton

func _ready():
	get_tree().paused = false
	continue_button.disabled = not SaveManager.has_save()
	new_game_button.pressed.connect(_on_new_game)
	continue_button.pressed.connect(_on_continue)
	quit_button.pressed.connect(_on_quit)
	new_game_button.grab_focus()

func _on_new_game():
	Inventory.clear()
	Journal.reset()
	get_tree().change_scene_to_file(WORLD_SCENE)

func _on_continue():
	SaveManager.continue_game()

func _on_quit():
	get_tree().quit()
