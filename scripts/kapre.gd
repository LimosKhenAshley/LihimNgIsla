extends StaticBody2D

var appeased := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D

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
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.35, 1.0)
	tween.parallel().tween_property(self, "position:x", position.x + 70.0, 1.0)
