extends CharacterBody3D
#TODO: Make it a class Character so that PC and NPC can share behaviours
@onready var camera:Camera3D = $Camera3D
@onready var collisionBox:CollisionShape3D = $CollisionShape3D
@onready var animation:AnimationPlayer = $"3DGodotRobot/AnimationPlayer"

const SPEED = 10
const CAMERA_SPEED = 2
const JUMP_VELOCITY = 5

signal characterGlobalPos(pos:Vector3i)
var pos:Vector3i
var levelMap:GridMap

func setLevelMap(map:GridMap)->void:
	if not map == null: levelMap = map

func _process(_delta: float) -> void:
	_animation_process()
	# Camera adustment
	camera.look_at(collisionBox.global_position)
	# Exit button cuz my F4 is failing
	if Input.is_action_just_pressed("ui_cancel"): get_tree().quit()
	# Attack
	if Input.is_action_just_pressed("attack") and is_on_floor():
		#TODO
		animation.play("Attack1")
	# To be used on enemy tracking
	if levelMap != null:
		if pos != levelMap.local_to_map(position):
			pos = levelMap.local_to_map(position)
			print(pos)
	characterGlobalPos.emit(global_position)

func _animation_process()->void:
	if not is_on_floor():
		if velocity.y > 0: animation.play("Jump")
		else: animation.play("Fall")
	elif not (animation.assigned_animation == "Attack1" and animation.is_playing()):
		if not velocity == Vector3.ZERO: animation.play("Run")
		else : animation.play("Idle")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var forward = transform.basis.z
	if not Input.is_action_pressed("ui_shift"):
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
		camera.position.y = clamp(camera.position.y, 1, 3)
	var dirX = Input.get_axis("right", "left")
	if dirX != 0:
		rotate_y(dirX * CAMERA_SPEED * delta)
	move_and_slide()
