extends Control
## Lists every page in Levels.LIST with its best time and rank.
## A page unlocks once the page before it is cleared.

@onready var list: VBoxContainer = $Center/VBox/List


func _ready() -> void:
	get_tree().paused = false
	$Center/VBox/Back.pressed.connect(_back)
	var first_button: Button = null
	for i in Levels.LIST.size():
		var entry: Dictionary = Levels.LIST[i]
		var button := Button.new()
		button.add_theme_font_size_override("font_size", 24)
		button.custom_minimum_size = Vector2(560, 0)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var label := "%d. %s  (%s)" % [i + 1, entry["title"], entry["site"]]
		if not Levels.is_unlocked(i):
			button.text = label + "    LOCKED"
			button.disabled = true
		else:
			var best := SaveData.get_best_time(entry["path"])
			if best >= 0.0:
				label += "    Best %s  Rank %s" % [_fmt(best), SaveData.get_best_rank(entry["path"])]
			button.text = label
			button.pressed.connect(get_tree().change_scene_to_file.bind(entry["path"]))
			if first_button == null:
				first_button = button
		list.add_child(button)
	if first_button:
		first_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("Pause"):
		_back()


func _back() -> void:
	get_tree().change_scene_to_file(Levels.TITLE_SCREEN)


func _fmt(t: float) -> String:
	var m := floori(t / 60.0)
	return "%d:%05.2f" % [m, t - m * 60.0]
