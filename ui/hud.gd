extends CanvasLayer

@onready var ads_label: Label = $Margin/VBox/HBox/AdsLabel
@onready var time_label: Label = $Margin/VBox/HBox/TimeLabel
@onready var url_label: Label = $Margin/VBox/HBox/UrlLabel

func _ready() -> void:
	$Margin/VBox/HBox/PauseButton.pressed.connect(_call_menu.bind("pause"))
	$Margin/VBox/HBox/RestartButton.pressed.connect(_call_menu.bind("restart"))

func _call_menu(method: String) -> void:
	var menu := get_tree().get_first_node_in_group("pause_menu")
	if menu:
		menu.call(method)
	elif method == "restart":
		get_tree().reload_current_scene()

func set_ads(remaining: int) -> void:
	ads_label.text = "Ads left: %d" % remaining

func set_time(t: float) -> void:
	var m := floori(t / 60.0)
	time_label.text = "%d:%05.2f" % [m, t - m * 60.0]

func set_url(url: String) -> void:
	url_label.text = url
