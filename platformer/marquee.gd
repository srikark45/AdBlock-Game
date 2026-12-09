extends AnimatableBody2D
## A ticker platform. Godot carries riders through normal floor contact.
@export var travel := Vector2(320, -100)
@export_range(0.1, 10.0) var travel_time := 2.3
@export_range(0.0, 5.0) var station_wait := 1.2


func _ready() -> void:
	var station := position
	var shuttle := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_loops()
	shuttle.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	shuttle.tween_interval(station_wait)
	shuttle.tween_property(self, "position", station + travel, travel_time)
	shuttle.tween_interval(station_wait)
	shuttle.tween_property(self, "position", station, travel_time)
