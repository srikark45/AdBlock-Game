extends Node

var _player := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS 
	var track := preload("res://audio/music.mp3") as AudioStreamMP3
	track.loop = true
	_player.stream = track
	_player.volume_db = -8.0 
	add_child(_player)
	if OS.has_feature("web"):
		set_process_input(true)
	else:
		set_process_input(false)
		_player.play()


func _input(event: InputEvent) -> void:
	if event.is_pressed() and not _player.playing:
		_player.play()
		set_process_input(false)
