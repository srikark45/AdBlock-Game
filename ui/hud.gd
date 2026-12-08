extends CanvasLayer

@onready var ads_label: Label = $Margin/HBox/AdsLabel
@onready var time_label: Label = $Margin/HBox/TimeLabel

func set_ads(remaining: int) -> void:
	ads_label.text = "Ads left: %d" % remaining

func set_time(t: float) -> void:
	var m := floori(t / 60.0)
	time_label.text = "%d:%05.2f" % [m, t - m * 60.0]
