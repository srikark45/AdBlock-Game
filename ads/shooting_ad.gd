@tool
class_name ShootingAd
extends Ad
## Shooting ad (F002c). A normal closable ad that fires spam emails at the
## player while they are within `fire_range`. It flashes red just before
## each shot so the player can react. Closing it stops the shooting.

const SPAM := preload("res://hazards/spam_email.tscn")

## Seconds between shots.
@export var fire_interval := 2.2
## Speed of each spam email, in pixels per second.
@export var shot_speed := 260.0
## Only shoots when the player is this close (from the ad's centre).
@export var fire_range := 600.0

var _is_closed := false
var _cooldown := 1.0


func _ready() -> void:
	super()
	if not Engine.is_editor_hint():
		closed.connect(func(): _is_closed = true)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _is_closed:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or player.get("is_dead"):
		return
	var center := global_position + size / 2
	if center.distance_to(player.global_position) > fire_range:
		_cooldown = minf(_cooldown, 1.0)  # fire soon after the player arrives
		return
	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = fire_interval
		_telegraph_then_fire(player)


func _telegraph_then_fire(player: Node2D) -> void:
	var t := create_tween()
	t.tween_property($Panel, "modulate", Color(1, 0.4, 0.4), 0.2)
	t.tween_property($Panel, "modulate", Color.WHITE, 0.2)
	t.tween_callback(_fire.bind(player))


func _fire(player: Node2D) -> void:
	if _is_closed or not is_instance_valid(player):
		return
	var from := global_position + Vector2(size.x / 2, size.y + 12)  # just below the ad
	var shot := SPAM.instantiate()
	shot.position = from
	shot.source = $Body
	shot.velocity = (player.global_position - from).normalized() * shot_speed
	get_tree().current_scene.add_child(shot)
	Sfx.play("shoot")
