extends Control

func _ready() -> void:
	get_tree().paused = false
	$Center/VBox/Start.pressed.connect(_start)
	$Center/VBox/LevelSelect.pressed.connect(_level_select)
	$Center/VBox/Quit.pressed.connect(get_tree().quit)
	# Browsers can't close the tab from a game, so hide Quit on the web build.
	$Center/VBox/Quit.visible = not OS.has_feature("web")
	$Center/VBox/Start.text = "Continue" if SaveData.get_best_time(Levels.LIST[0]["path"]) >= 0.0 else "Start"
	$Center/VBox/Start.grab_focus()

func _start() -> void:
	get_tree().change_scene_to_file(Levels.first_uncleared())

func _level_select() -> void:
	get_tree().change_scene_to_file(Levels.LEVEL_SELECT)
