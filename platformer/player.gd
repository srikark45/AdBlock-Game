extends CharacterBody2D

const initial_speed = 250 # initial dash from a standstill
const max_speed = 560
const acceleration = 1400 # when moving foward
const deceleration = 3600 # when moving backward
const friction_per_s = 4000 # when not moving: stop quickly so landings are precise
const air_factor = 0.75 # reduce accleration in midair

const run_anim_px_per_s = 50 * 24 # measured at 35*24, but fudged slightly

const floor_jump_impulse = 700 # initial jump speed
const wall_jump_impulse_vertical = 500 # initial jump speed
const wall_jump_impulse_horizontal = 500 # initial jump speed
const jump_end_impulse = 350 # downward impulse on jump release
const jump_duration_s = 0.6 # maximum floaty time when holding jump

const jump_input_buffer_duration = 0.1 # you can jump just before hitting the ground
const coyote_duration = 0.1 # you can jump just after walking off a ledge

const stomp_speed = 1500 # maximum floaty time when holding jump

var jump_input_held_time = 0 # how long jump button has been held
var jump_time = 0 # how long jump action has occurred
var coyote_time = 0 # how long since leaving the ground
var last_surface_normal = Vector2.UP # last touched a wall vs. a floor

var is_stomping = false
var is_dead = false

## Called by hazards (malware ads, viruses). The level reloads shortly after.
func _ready():
	add_to_group("player")

func die():
	if is_dead:
		return
	is_dead = true
	is_stomping = false
	set_physics_process(false)
	set_process(false)
	$AnimationPlayer.play("fall")
	var t := create_tween().set_parallel()
	t.tween_property(self, "modulate", Color(1, 0.2, 0.2, 0.0), 0.5)
	t.tween_property(self, "position:y", position.y - 60, 0.5).set_ease(Tween.EASE_OUT)
	var level := get_tree().get_first_node_in_group("level")
	if level:
		level.player_died()
	else:
		get_tree().create_timer(0.8).timeout.connect(get_tree().reload_current_scene)

func on_stomp_land(): # called from animation
	Sfx.play("stomp")
	for stompable in $StompArea.get_overlapping_areas():
		stompable.receive_stomp() # Everything in collision layer 4 should implement this!
func on_stomp_end(): # called from animation
	is_stomping = false

func _physics_process(_delta):
	if Input.is_action_just_pressed("Stomp"):
			is_stomping = true
	else:
		var input_r = Input.get_axis("Left", "Right")
		var accel_mult = 1.0 if is_on_floor() or jump_time < coyote_time else air_factor
		
		match [int(sign(velocity.x)), int(sign(input_r))]:
			[_, 0]:
				# when passively sliding to a stop
				velocity.x = move_toward(velocity.x, 0, friction_per_s * _delta * accel_mult)
			[1, -1], [-1, 1]:
				# when actively reversing direction
				velocity.x = move_toward(velocity.x, 0, deceleration * _delta * accel_mult)
			_:
				# accelerating
				if abs(velocity.x) < initial_speed * accel_mult:
					# initial burst of speed from a standstill
					velocity.x = input_r * initial_speed * accel_mult
				else:
					# accelerating forward up to max speed
					velocity.x = move_toward(velocity.x, input_r * max_speed, acceleration * _delta * accel_mult)
	
	if is_on_floor():
		coyote_time = 0
		jump_time = 999
		last_surface_normal = get_floor_normal()
	elif is_on_wall():
		last_surface_normal = get_wall_normal()
		coyote_time = 0
	else:
		coyote_time += _delta
	
	if Input.is_action_pressed("Jump"):
		# check if we are mostly on the ground, with some timing tolerance.
		if not is_stomping and coyote_time <= coyote_duration and jump_input_held_time <= jump_input_buffer_duration:
			if last_surface_normal.y < -.7: # floor jump
				velocity = velocity.slide(up_direction) + floor_jump_impulse * up_direction
			else: # wall jump
				var x_dir = sign(last_surface_normal.x)
				velocity = wall_jump_impulse_horizontal * x_dir * Vector2.RIGHT \
						+ wall_jump_impulse_vertical * up_direction
			jump_time = 0
			Sfx.play("jump")
			coyote_time = 999
			jump_input_held_time = 2 # prevents wall jump from instantly triggering
		jump_input_held_time += _delta
	elif Input.is_action_just_released("Jump"):
		# Apply downward force on jump end, diminishing with jump duration
		velocity += up_direction * -jump_end_impulse * max(0, 1 - jump_time / jump_duration_s)
		jump_input_held_time = 0
		jump_time = 999
	
	if is_stomping:
		velocity = stomp_speed * -up_direction
	elif jump_input_held_time >= jump_time and jump_time < jump_duration_s:
		# We are holding a jump and have been since we left the ground.
		# Gravity is decreased early in the jump.
		var jump_completion = jump_time / jump_duration_s
		velocity += get_gravity() * jump_completion * _delta
		jump_time += _delta
	else:
		velocity += get_gravity() * _delta
	move_and_slide()

func _process(delta: float) -> void:
	var input_r = Input.get_axis("Left", "Right")
	
	if is_stomping:
		if is_on_floor():
			$AnimationPlayer.play("stomp")
		else:
			$AnimationPlayer.play("fall")
	elif 0 < coyote_time and coyote_time < coyote_duration:
		pass # continue previous animation
	elif is_on_floor():
		match [int(sign(velocity.x)), int(sign(input_r))]:
			[_, 0]:
				$AnimationPlayer.play("idle")
			[1, -1], [-1, 1]:
				$AnimationPlayer.play("floor-slide")
				$Sprite2D.flip_h = input_r < 0
			_:
				var anim_speed = abs(velocity.x / $Sprite2D.global_scale.x / run_anim_px_per_s)
				$AnimationPlayer.play("run", -1, anim_speed)
				$Sprite2D.flip_h = input_r < 0
	elif is_on_wall() and velocity.y > 0:
		$AnimationPlayer.play("wall-slide")
		$Sprite2D.flip_h = last_surface_normal.x < 0
	else:
		if not is_stomping and jump_input_held_time >= jump_time and jump_time < jump_duration_s:
			# We are holding a jump and have been since we left the ground.
			$AnimationPlayer.play("jump")
		else:
			$AnimationPlayer.play("fall")
