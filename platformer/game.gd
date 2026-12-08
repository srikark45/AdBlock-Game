extends Node2D
## Level root. Counts the ads on the page, runs the timer, and handles
## winning (every ad closed) and dying (player touched malware).
##
## Ads still behind a LoadingBar count as "left" too, so you can't clear
## the page before they finish loading.

@export var target_time := 30.0  # seconds for an S rank; tune per level
## Shown in the HUD's fake address bar.
@export var page_url := "https://www.example.page/"

var stomp_targets_remaining = 0
var elapsed := 0.0
var finished := false

@onready var victory_screen = $VictoryScreen
@onready var hud = get_node_or_null("HUD")


func _ready() -> void:
	add_to_group("level")
	for stomp_target in find_children("", "StompTarget", true, false):
		stomp_targets_remaining += 1
		stomp_target.stomped.connect(_target_stomped)
	for bar in find_children("", "LoadingBar", true, false):
		stomp_targets_remaining += 1  # the ad it will spawn
		bar.spawned.connect(_on_ad_spawned)
	if hud:
		hud.set_ads(stomp_targets_remaining)
		hud.set_url(page_url)


func _process(delta: float) -> void:
	if not finished:
		elapsed += delta  # stops while paused, so pause time doesn't count
	if hud:
		hud.set_time(elapsed)


func _on_ad_spawned(ad: Node) -> void:
	# Already counted when the level started, so only hook up the signal.
	for stomp_target in ad.find_children("", "StompTarget", true, false):
		stomp_target.stomped.connect(_target_stomped)


func _target_stomped():
	if finished:
		return
	stomp_targets_remaining -= 1
	if hud:
		hud.set_ads(stomp_targets_remaining)
	if stomp_targets_remaining == 0:
		finished = true
		Sfx.play("victory")
		victory_screen.show_results(elapsed, target_time)


## Called by the player when it touches a hazard.
func player_died() -> void:
	if finished:
		return
	finished = true
	Sfx.play("death")
	var layer := CanvasLayer.new()
	layer.layer = 50
	layer.add_to_group("end_screen")  # stops the pause menu opening
	var rect := ColorRect.new()
	rect.color = Color(0.12, 0.12, 0.16, 0.0)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	var label := Label.new()
	label.text = ":(\nThis page has crashed.\nReloading..."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	label.modulate.a = 0.0
	rect.add_child(label)
	add_child(layer)
	var t := create_tween().set_parallel()
	t.tween_property(rect, "color:a", 0.85, 0.25)
	t.tween_property(label, "modulate:a", 1.0, 0.25)
	t.chain().tween_interval(0.6)
	t.chain().tween_callback(get_tree().reload_current_scene)
