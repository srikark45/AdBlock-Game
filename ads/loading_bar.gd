@tool
class_name LoadingBar
extends Node2D
## Loading bar (F003e). A "Loading ad..." placeholder box. It starts filling
## when the player comes within `trigger_radius`, and when full it turns into
## a real ad in the same spot. The level counts that ad from the start, so
## the page can't be cleared until it has loaded and been closed.
##
## How to use: drag ads/loading_bar.tscn into a level and set `size`,
## `ad_text` and `fill_time`. The placeholder is solid, so the player can
## stand on it while waiting. The top-left corner is the node's position.

## Emitted with the new ad once it has spawned.
signal spawned(ad: Node)

## What appears when loading finishes. Defaults to a basic ad.
@export var spawn_scene: PackedScene = preload("res://ads/ad.tscn")
## Size of the placeholder and of the ad that replaces it.
@export var size := Vector2(130, 78):
	set(value):
		size = value
		_update_layout()
## Text of the ad that appears.
@export_multiline var ad_text := "FINALLY LOADED!"
## Seconds from the player arriving to the ad appearing.
@export var fill_time := 3.0
## How close the player must be (from the box centre) to start loading.
@export var trigger_radius := 350.0:
	set(value):
		trigger_radius = value
		_update_layout()

var _started := false


func _ready() -> void:
	_update_layout()
	if not Engine.is_editor_hint():
		$Trigger.body_entered.connect(_on_trigger_body_entered)


func _update_layout() -> void:
	if not is_node_ready():
		return
	$Panel.size = size
	$Body/CollisionShape2D.shape.size = size
	$Body/CollisionShape2D.position = size / 2
	$Trigger/CollisionShape2D.shape.radius = trigger_radius
	$Trigger.position = size / 2


func _on_trigger_body_entered(body: Node2D) -> void:
	if _started or not body.has_method("die"):  # only the player starts it
		return
	_started = true
	var bar: ProgressBar = $Panel/VBox/ProgressBar
	var t := create_tween()
	# Fake "network": fast start, a stall near the end, then done.
	t.tween_property(bar, "value", 70.0, fill_time * 0.35).set_ease(Tween.EASE_OUT)
	t.tween_property(bar, "value", 92.0, fill_time * 0.5)
	t.tween_property(bar, "value", 100.0, fill_time * 0.15)
	t.tween_callback(_spawn)


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var value: float = $Panel/VBox/ProgressBar.value
	$Panel/VBox/Label.text = "Loading ad... %d%%" % int(value) if _started else "Loading ad..."


func _spawn() -> void:
	Sfx.play("loaded")
	var ad := spawn_scene.instantiate()
	if "size" in ad:
		ad.size = size
	if "text" in ad:
		ad.text = ad_text
	ad.position = position
	get_parent().add_child(ad)
	spawned.emit(ad)
	queue_free()
