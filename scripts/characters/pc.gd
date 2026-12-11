extends CharacterBase

@onready var camera:Camera3D = $Camera3D
@onready var hud := $HUD

const SPEED = 10
const CAMERA_SPEED = 2
const JUMP_VELOCITY = 5

func _ready() -> void:
	maxHP = 10
	hp = maxHP
	targetGroup = "NonPlayableCharacter"
	$HitBox.body_entered.connect(_on_hit_box_body_entered)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var dx = event.relative.x
		var dy = event.relative.y
		camera.position.y += dy * CAMERA_SPEED * get_process_delta_time()
		camera.position.y = clamp(camera.position.y, 0.5, 5)
		camera.position.x += dx * CAMERA_SPEED * get_process_delta_time()
		camera.position.x = clamp(camera.position.x, -5, 5)

func subProcess()->void:
	hud.updateHP(hp, maxHP)
	camera.look_at(collisionBox.global_position)
	if Input.is_action_just_pressed("attack") and is_on_floor() and not attacking:
		attacking = true
		hitBox.disabled = false
		await get_tree().create_timer(1.2).timeout
		attacking = false
		hitBox.disabled = true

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

func _on_death() -> void:
	get_tree().quit() #TODO replace with defeat screen
