extends Node

signal journal_changed

const ENTRIES := {
	"arrival": {
		"title": "The Wreck",
		"text": "The storm tore the boat apart. I woke up on the sand, alone. Where are the others? First I need water, food, and a fire before dark."
	},
	"torn_page": {
		"title": "A Torn Page",
		"text": "Found in an abandoned camp. 'Never follow a voice you know after dark. Something here wears the faces of the dead. Salt on the doorstep, and keep a light close.'"
	},
	"tikbalang_hint": {
		"title": "Lost in the Trees",
		"text": "A carving on a tree trunk: a horse-headed figure, and a shirt turned inside out. Old folk say this breaks the Tikbalang's trick when it leads you in circles."
	},
	"old_charm": {
		"title": "A Weathered Charm",
		"text": "A carved wooden charm, half-buried in the sand. Someone prayed here, long ago. The first people of this island... what were they afraid of?"
	}
}

const START_ENTRIES := ["arrival"]

var unlocked: Array = []

func _ready():
	reset()

func reset():
	unlocked = START_ENTRIES.duplicate()
	journal_changed.emit()

func unlock(entry_id: String) -> bool:
	if not ENTRIES.has(entry_id):
		push_warning("Unknown journal entry: " + entry_id)
		return false
	if unlocked.has(entry_id):
		Crafting.craft_result.emit("You already wrote this in your journal.")
		return false
	unlocked.append(entry_id)
	journal_changed.emit()
	Crafting.craft_result.emit("Journal updated: " + ENTRIES[entry_id]["title"])
	return true

func set_unlocked(ids: Array):
	unlocked = []
	for id in ids:
		if ENTRIES.has(str(id)):
			unlocked.append(str(id))
	journal_changed.emit()
