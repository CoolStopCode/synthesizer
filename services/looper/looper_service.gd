class_name LooperService
extends Service

signal recording_changed(recording: bool)
signal loops_changed(count: int)

const RECORD_BUS := &"Active"
const PLAYBACK_BUS := &"Backround"

var recording := false
var recorder: AudioEffectRecord
var recordings: Array[AudioStreamWAV] = []
var players: Array[AudioStreamPlayer] = []

var _capture_id := 0

func _ready() -> void:
	var bus_index := AudioServer.get_bus_index(RECORD_BUS)
	
	for i in AudioServer.get_bus_effect_count(bus_index):
		var effect := AudioServer.get_bus_effect(bus_index, i)
		if effect is AudioEffectRecord:
			recorder = effect
			break
	
	if recorder == null:
		recorder = AudioEffectRecord.new()
		AudioServer.add_bus_effect(bus_index, recorder)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Record"):
		toggle_recording()

func toggle_recording() -> void:
	if recording:
		stop_recording()
	else:
		start_recording()

func start_recording() -> void:
	if recording:
		return
	
	recording = true
	recorder.set_recording_active(true)
	recording_changed.emit(true)

func stop_recording() -> void:
	if not recording:
		return
	
	recording = false
	recording_changed.emit(false)
	recorder.set_recording_active(false)
	
	_capture_id += 1
	var capture_id := _capture_id
	
	await get_tree().process_frame
	
	if capture_id != _capture_id or not is_inside_tree() or recording:
		return
	
	var stream := recorder.get_recording()
	if stream == null:
		return
	
	_add_loop(stream)

func clear_loops() -> void:
	_capture_id += 1
	
	if recording:
		recording = false
		recorder.set_recording_active(false)
		recording_changed.emit(false)
	
	for player in players:
		player.stop()
		player.queue_free()
	
	players.clear()
	recordings.clear()
	
	loops_changed.emit(0)

func _add_loop(stream: AudioStreamWAV) -> void:
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	
	recordings.append(stream)
	
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.bus = PLAYBACK_BUS
	add_child(player)
	player.play()
	
	players.append(player)
	loops_changed.emit(recordings.size())
