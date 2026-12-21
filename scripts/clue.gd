extends Area2D

@export var entry_id := "torn_page"

func interact(_player):
	Journal.unlock(entry_id)
