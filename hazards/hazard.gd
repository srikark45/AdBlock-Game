@tool
class_name Hazard
extends Area2D
## Anything that kills the player on touch (F002b, F003b).
## Optionally drifts back and forth: set `patrol` to the offset it moves to.

## Where it moves to and back from, relative to its start. (0, 0) = stays still.
@export var patrol := Vector2.ZERO
## Seconds for one leg of the patrol.
@export var patrol_time := 2.0


func _ready() -> void:
	collision_layer = 4  # "Hazard"
	collision_mask = 1   # "Player"
	if Engine.is_editor_hint():
		return
	body_entered.connect(_on_body_entered)
	if patrol != Vector2.ZERO:
		var start := position
		var t := create_tween().set_loops().set_trans(Tween.TRANS_SINE)
		t.tween_property(self, "position", start + patrol, patrol_time)
		t.tween_property(self, "position", start, patrol_time)


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
