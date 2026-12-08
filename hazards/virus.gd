@tool
class_name Virus
extends Hazard
## A spiky virus that kills on touch. Drawn in code, so no art is needed.

@export var radius := 26.0:
	set(value):
		radius = value
		_update_shape()


func _ready() -> void:
	super()
	_update_shape()


func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		rotation += delta * 1.5


func _update_shape() -> void:
	if not is_node_ready():
		return
	($CollisionShape2D.shape as CircleShape2D).radius = radius * 0.85
	queue_redraw()


func _draw() -> void:
	var spikes := 10
	var pts := PackedVector2Array()
	for i in spikes * 2:
		var a := TAU * i / (spikes * 2)
		var r := radius * (1.0 if i % 2 == 0 else 0.7)
		pts.append(Vector2.from_angle(a) * r)
	draw_colored_polygon(pts, Color(0.55, 0.1, 0.65))
	draw_circle(Vector2.ZERO, radius * 0.55, Color(0.75, 0.25, 0.85))
	# Angry eyes so it reads as "bad" at a glance.
	draw_circle(Vector2(-radius * 0.2, -radius * 0.08), radius * 0.12, Color.WHITE)
	draw_circle(Vector2(radius * 0.2, -radius * 0.08), radius * 0.12, Color.WHITE)
	draw_line(Vector2(-radius * 0.38, -radius * 0.32), Vector2(-radius * 0.05, -radius * 0.18), Color.BLACK, 3)
	draw_line(Vector2(radius * 0.38, -radius * 0.32), Vector2(radius * 0.05, -radius * 0.18), Color.BLACK, 3)
