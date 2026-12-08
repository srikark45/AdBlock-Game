extends CanvasLayer

@export_file("*.tscn") var level_select_scene := "res://ui/level_select.tscn"

@onready var panel: Control = $Panel

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # keeps working while the tree is paused
	add_to_group("pause_menu")  # the HUD's Pause/Restart buttons find it this way
	panel.hide()
	$Panel/VBox/Resume.pressed.connect(_resume)
	$Panel/VBox/Restart.pressed.connect(_restart)
	$Panel/VBox/Quit.pressed.connect(_quit)
	var slider: HSlider = $Panel/VBox/Volume/Slider
	slider.value = SaveData.get_setting("volume", 0.8)
	slider.value_changed.connect(_on_volume_changed)

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().get_first_node_in_group("end_screen") != null:
		return
	if event.is_action_pressed("Restart"):
		get_viewport().set_input_as_handled()
		_restart()
	elif event.is_action_pressed("Pause"):
		get_viewport().set_input_as_handled()
		if get_tree().paused:
			_resume()
		else:
			_pause()

## Called by the HUD buttons.
func pause() -> void:
	if get_tree().get_first_node_in_group("end_screen") == null and not get_tree().paused:
		_pause()

func restart() -> void:
	_restart()

func _on_volume_changed(v: float) -> void:
	Sfx.set_volume(v)
	Sfx.play("click")  # so you can hear the new level
	SaveData.set_setting("volume", v)

func _pause() -> void:
	get_tree().paused = true
	panel.show()
	$Panel/VBox/Resume.grab_focus()

func _resume() -> void:
	get_tree().paused = false
	panel.hide()

func _restart() -> void:
	get_tree().paused = false  # unpause first, or the reloaded scene stays frozen
	get_tree().reload_current_scene()

func _quit() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(level_select_scene)
