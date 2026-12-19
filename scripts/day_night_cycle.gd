extends CanvasModulate

signal night_started
signal day_started
signal time_changed(day: int, hour: float)

@export var day_length_seconds := 240.0   # real seconds for one full 24-hour day
@export var start_hour := 7.0

const DAY_COLOR := Color(1.0, 1.0, 1.0)
const DUSK_COLOR := Color(0.9, 0.55, 0.4)
const NIGHT_COLOR := Color(0.12, 0.15, 0.3)

var hour := 7.0
var day := 1
var is_night := false

func _ready():
	hour = start_hour
	is_night = _check_night()
	color = _compute_color()
	time_changed.emit(day, hour)

func _process(delta):
	hour += delta * 24.0 / day_length_seconds
	if hour >= 24.0:
		hour -= 24.0
		day += 1
	color = _compute_color()
	var night_now := _check_night()
	if night_now and not is_night:
		is_night = true
		night_started.emit()
	elif not night_now and is_night:
		is_night = false
		day_started.emit()
	time_changed.emit(day, hour)

func _check_night() -> bool:
	return hour >= 20.0 or hour < 5.0

func _compute_color() -> Color:
	if hour < 5.0 or hour >= 21.0:
		return NIGHT_COLOR
	elif hour < 7.0:
		return NIGHT_COLOR.lerp(DUSK_COLOR, (hour - 5.0) / 2.0)
	elif hour < 9.0:
		return DUSK_COLOR.lerp(DAY_COLOR, (hour - 7.0) / 2.0)
	elif hour < 17.0:
		return DAY_COLOR
	elif hour < 19.0:
		return DAY_COLOR.lerp(DUSK_COLOR, (hour - 17.0) / 2.0)
	else:
		return DUSK_COLOR.lerp(NIGHT_COLOR, (hour - 19.0) / 2.0)
