extends CharacterBody3D

const SPEED = 7.5
const JUMP_VELOCITY = 5

@onready var animation:AnimationPlayer = $"3DGodotRobot/AnimationPlayer"

const CAMERA_SPEED = 2
@onready var camera:Camera3D = $Camera3D
@onready var map:Map = $"../NavigationRegion3D/GridMap" #TODO treat this better

func _process(_delta: float) -> void:
	camera.look_at(global_position)
	map.setCenter(global_position)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var dx = event.relative.x
		var dy = event.relative.y
		var angle = -dx * CAMERA_SPEED * get_process_delta_time()
		rotate_y(angle)
		var height = dy * CAMERA_SPEED * get_process_delta_time()
		camera.position.y += height
		camera.position.y = clamp(camera.position.y, 1, 5)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		if velocity.y > 0: animation.play("Jump2")
		else: animation.play("Fall2")
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		animation.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		animation.play("Idle")
	move_and_slide()
