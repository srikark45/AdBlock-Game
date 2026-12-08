@tool
class_name LethalAd
extends Hazard
## Malware ad (F002b). Looks like an ad but has no X and kills on touch.
## It does not count toward "Ads left". The top-left corner is the node's position.

@export var size := Vector2(200, 78):
	set(value):
		size = value
		_update_layout()

@export_multiline var text := "VIRUS DETECTED!\nCLICK TO CLEAN":
	set(value):
		text = value
		_update_layout()


func _ready() -> void:
	super()
	_update_layout()
	if not Engine.is_editor_hint():
		var t := create_tween().set_loops()
		t.tween_property($Panel, "modulate", Color(1, 0.6, 0.6), 0.35)
		t.tween_property($Panel, "modulate", Color.WHITE, 0.35)


func _update_layout() -> void:
	if not is_node_ready():
		return
	$Panel.size = size
	$Panel/Label.text = text
	# Slightly smaller than the art so grazing an edge feels fair.
	$CollisionShape2D.shape.size = size - Vector2(10, 10)
	$CollisionShape2D.position = size / 2
