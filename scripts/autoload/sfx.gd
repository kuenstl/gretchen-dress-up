extends Node
## Plays short sounds from res://audio/sfx/ by name, and one long sound that runs until it is stopped.
## Missing files are simply silent.

const FOLDER := "res://audio/sfx/"
const EXTENSIONS: PackedStringArray = ["ogg", "wav", "mp3"]
const PLAYERS := 8
const FADE := 0.15

## The sound that runs right now, or "".
var running := ""

var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _streams: Dictionary[String, AudioStream] = {}
var _long: AudioStreamPlayer
var _fade: Tween


func _ready() -> void:
	for i in PLAYERS:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
	_long = AudioStreamPlayer.new()
	_long.finished.connect(_repeat)
	add_child(_long)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		run("")


func play(sound: String, pitch_variation := 0.0) -> void:
	var stream := _stream(sound)
	if stream == null:
		return
	var player := _players[_next]
	_next = (_next + 1) % PLAYERS
	player.stream = stream
	player.pitch_scale = randf_range(1.0 - pitch_variation, 1.0 + pitch_variation)
	player.play()


## Lets a sound run, for example the hair dryer. "" stops it softly.
func run(sound: String) -> void:
	if sound == running or _long == null:
		return
	running = sound
	if _fade != null:
		_fade.kill()
	if sound.is_empty():
		_fade = create_tween()
		_fade.tween_property(_long, "volume_db", -40.0, FADE)
		_fade.tween_callback(_long.stop)
		return
	_long.volume_db = 0.0
	_long.stream = _stream(sound)
	if _long.stream is AudioStreamWAV:
		# Without a gap. Other formats start again as soon as they end.
		var wave := _long.stream as AudioStreamWAV
		wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wave.loop_end = int(wave.get_length() * wave.mix_rate)
	if _long.stream != null:
		_long.play()


func silence() -> void:
	run("")
	_long.stop()
	for player in _players:
		player.stop()


func _repeat() -> void:
	if not running.is_empty():
		_long.play()


func _stream(sound: String) -> AudioStream:
	if not _streams.has(sound):
		_streams[sound] = _find(sound)
	return _streams[sound]


func _find(sound: String) -> AudioStream:
	for extension in EXTENSIONS:
		var path := "%s%s.%s" % [FOLDER, sound, extension]
		if ResourceLoader.exists(path):
			return ResourceLoader.load(path) as AudioStream
	push_warning("Geräusch fehlt: " + FOLDER + sound)
	return null
