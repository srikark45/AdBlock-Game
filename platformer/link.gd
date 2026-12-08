@tool
class_name Link
extends StaticBody2D
## A hyperlink you can stand on (F003a). Its collision box sizes itself to
## the text, so just set `text` in the Inspector. You can jump up through it
## from below (one-way), like most platformer ledges.
## The top-left corner of the text is the node's position.

@export var text := "click here":
	set(value):
		text = value
		_update_layout()

## Invisible extra standing room on each side of the text, so landings
## that are slightly off the end of a word still count.
@export var edge_grace := 18.0:
	set(value):
		edge_grace = value
		_update_layout()


func _ready() -> void:
	collision_layer = 2  # "World"
	collision_mask = 0
	_update_layout()


func _update_layout() -> void:
	if not is_node_ready():
		return
	var label: Label = $Label
	label.text = text
	label.size = Vector2.ZERO  # shrink to fit the new text
	var w := label.get_minimum_size().x
	var h := label.get_minimum_size().y
	$Underline.size = Vector2(w, 3)
	$Underline.position = Vector2(0, h - 6)
	var shape := $CollisionShape2D.shape as RectangleShape2D
	shape.size = Vector2(w + edge_grace * 2, 16)
	$CollisionShape2D.position = Vector2(w / 2, 8 + 6)
