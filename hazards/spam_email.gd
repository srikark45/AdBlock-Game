@tool
class_name SpamEmail
extends Hazard
## Projectile fired by a ShootingAd. Kills the player on touch; disappears
## when it hits a platform or after `lifetime` seconds.

var velocity := Vector2.ZERO
var lifetime := 4.0
## The ad's own solid body; the email passes through it instead of vanishing.
var source: Node = null


func _ready() -> void:
	super()
	collision_mask = 1 | 2  # player, and the world so it can hit platforms


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == source:
		return
	if body.has_method("die"):
		body.die()
	queue_free()


func _draw() -> void:
	# A little envelope: white body, red border, flap.
	var r := Rect2(-12, -8, 24, 16)
	draw_rect(r, Color.WHITE)
	draw_rect(r, Color(0.85, 0.1, 0.1), false, 2.0)
	draw_polyline(PackedVector2Array([Vector2(-12, -8), Vector2(0, 2), Vector2(12, -8)]), Color(0.85, 0.1, 0.1), 2.0)
