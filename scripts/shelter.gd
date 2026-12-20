extends Node2D

@onready var safe_zone: Area2D = $SafeZone

func _ready():
	safe_zone.body_entered.connect(_on_body_entered)
	safe_zone.body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.enter_safe_zone()

func _on_body_exited(body):
	if body.is_in_group("player"):
		body.exit_safe_zone()
