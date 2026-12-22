extends StaticBody2D

const SLIDE := Vector2(70, 0)

var appeased := false
var start_position := Vector2.ZERO
var tween: Tween

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready():
	start_position = position

func on_offering(_player):
	if appeased:
		Crafting.craft_result.emit("The Kapre nods and lets you pass.")
		return
	if Inventory.remove_item("tobacco"):
		appease()
		Crafting.craft_result.emit("You leave the tobacco. The Kapre smiles and steps aside.")
	else:
		Crafting.craft_result.emit("A giant Kapre blocks the path. It wants an offering of tobacco.")

func appease():
	appeased = true
	collision.set_deferred("disabled", true)
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_property(sprite, "modulate:a", 0.35, 1.0)
	tween.parallel().tween_property(self, "position", start_position + SLIDE, 1.0)

# Used by the save system to jump straight to a state, with no animation
func set_appeased(value: bool):
	if tween:
		tween.kill()
	appeased = value
	collision.set_deferred("disabled", value)
	sprite.modulate.a = 0.35 if value else 1.0
	position = start_position + (SLIDE if value else Vector2.ZERO)
