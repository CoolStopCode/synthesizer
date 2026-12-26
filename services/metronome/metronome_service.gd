class_name MetronomeService
extends Service

const TOGGLE_KEY := KEY_L

@export var bpm : float = 120.0

@export_group("private")
@export var audio : AudioStreamPlayer

var running := false

var _time_left := 0.0

func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	if not event.pressed or event.echo:
		return
	if event.keycode != TOGGLE_KEY and event.physical_keycode != TOGGLE_KEY:
		return
	
	toggle()

func toggle() -> void:
	if running:
		stop()
	else:
		start()

func start() -> void:
	if running:
		return
	
	running = true
	_time_left = 0.0

func stop() -> void:
	running = false
	audio.stop()

func _process(delta: float) -> void:
	if not running:
		return
	
	_time_left -= delta
	
	while _time_left <= 0.0:
		audio.play()
		_time_left += get_interval()

func get_interval() -> float:
	return 60.0 / maxf(bpm, 1.0)
