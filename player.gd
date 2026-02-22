extends CharacterBody2D

@onready var right_wall_check: RayCast2D = $RightWallCheck
@onready var left_wall_check: RayCast2D = $LeftWallCheck

@onready var floor_check: RayCast2D = $FloorCheck
@onready var states_label: Label = $StatesLabel

var wall_scale_timer = 1.0

# state machine vars
var idle = false
var walking = false
var running = false
var jumping = false
var in_air = false
var on_right_wall = false
var on_left_wall = false
var scaling = false
var scaled = false
var limit_reached = true

var friction2 = 80.0
var friction = 30.0
var walk_speed = 300.0
var run_speed = 600.0
var speed = 300.0
var kick_off_power = 400.0
var kick_off_power_up = -300.0 
var jump_velocity = -400.0
var vault_velocity = -1000.0


func _physics_process(delta: float) -> void:
	print(velocity.x)
#State machine.
	var direction := Input.get_axis("left", "right")
	if !floor_check.is_colliding():
		in_air = true
		idle = false
		walking = false
		running = false
		scaling = false
	else:
		in_air = false

	if Input.is_action_just_pressed("jump") and !in_air:
		if is_on_wall():
			jumping = true
			scaling = false
		if direction > 0:
			if velocity.x > 0:
				jumping = true
		if direction < 0:
			if velocity.x < 0:
				jumping = true
		if direction == 0:
			jumping = true
	else:
		jumping = false
		scaling = false
	
	if Input.is_action_pressed("run") and !in_air and direction != 0:
		idle = false
		walking = false
		running = true
		scaling = false
	elif !in_air and direction != 0:
		idle = false
		walking = true
		running = false
		scaling = false
	elif !in_air and direction == 0:
		idle = true
		walking = false
		running = false
		scaling = false
	
	if right_wall_check.is_colliding():
		on_right_wall = true
	elif left_wall_check.is_colliding():
		on_left_wall = true
	else:
		on_right_wall = false
		on_left_wall = false
	
	
	if !in_air == true:
		scaled = false
	
	if in_air == true:
		velocity += get_gravity() * delta
		states_label.text = "in air"
	
	if jumping == true:
		velocity.y = jump_velocity
	
	if walking == true:
		speed = walk_speed
		states_label.text = "walking"
	
	if running == true:
		speed = run_speed
		states_label.text = "running"
	
	if idle == true:
		states_label.text = "idle"
	
	if on_right_wall == true:
		if Input.is_action_just_pressed("jump") and in_air:
			velocity.x = -kick_off_power
			velocity.y = kick_off_power_up
			kick_off_power_up += 100
		elif direction > 0:
			scaling = true
		elif direction < 0 and !in_air:
			scaling = false

	
	if on_left_wall == true:
		if Input.is_action_just_pressed("jump") and in_air:
			velocity.x = kick_off_power
			velocity.y = kick_off_power_up
			kick_off_power_up += 100

		elif direction < 0:
			scaling = true
		elif direction > 0 and !in_air:
			scaling = false


	if scaling == true:
		if wall_scale_timer > 0 and scaled == false:
			wall_scale_timer -= 0.1
			velocity.y = move_toward(velocity.y, -speed, friction)
		elif wall_scale_timer <= 0:
			scaling = false
			scaled = true
			wall_scale_timer = 1.0




	if direction and !in_air:
		velocity.x = move_toward(velocity.x, direction * speed, friction)
	elif !in_air:
		velocity.x = move_toward(velocity.x, 0, friction)
	
	
	
	move_and_slide()



func _on_scale_limit_area_body_entered(_body: Node2D) -> void:
	pass

func _on_scale_limit_area_body_exited(_body: Node2D) -> void:
	pass

func _on_scale_area_body_entered(_body: Node2D) -> void:
	pass

func _on_scale_area_body_exited(_body: Node2D) -> void:
	pass
