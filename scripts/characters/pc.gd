extends CharacterBase

@onready var camera:Camera3D = $Camera3D

const SPEED = 10
const CAMERA_SPEED = 2
const JUMP_VELOCITY = 5

func _process(_delta: float) -> void:
	_animation_process()
	# Camera adustment
	camera.look_at(collisionBox.global_position)
	# Exit button cuz my F4 is failing
	if Input.is_action_just_pressed("ui_cancel"): get_tree().quit()
	# Attack
	if Input.is_action_just_pressed("attack") and is_on_floor():
		attacking = true
		hitBox.disabled = false
		await get_tree().create_timer(1.2).timeout
		attacking = false
		hitBox.disabled = true
	# To be used on enemy tracking
	updatePos()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var forward = transform.basis.z
	if not Input.is_action_pressed("cameraShift"):
		var dirZ = Input.get_axis("down", "up")
		if dirZ != 0:
			velocity.x = forward.x * dirZ * SPEED
			velocity.z = forward.z * dirZ * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
	else:
		var dirY = Input.get_axis("down", "up")
		camera.position.y += dirY * CAMERA_SPEED * delta
		camera.position.y = clamp(camera.position.y, 0.5, 5)
	var dirX = Input.get_axis("right", "left")
	if dirX != 0:
		rotate_y(dirX * CAMERA_SPEED * delta)
	move_and_slide()

func _on_hit_box_body_entered(body: Node3D) -> void:
	if body.get_groups().has("NonPlayableCharacter") and body is CharacterBase:
		print("HIT")
		print(body)
