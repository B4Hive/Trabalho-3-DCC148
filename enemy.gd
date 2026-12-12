class_name Enemy
extends CharacterBody3D

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var animation:AnimationPlayer = $Body/AnimationPlayer

@onready var navigation:NavigationAgent3D = $NavigationAgent3D
var target:PlayableCharacter = null

func _process(_delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if not target == null:
		navigation.target_position = target.global_position
	var direction := global_position.direction_to(navigation.get_next_path_position())

	# This part isn't mine... sadly
	var flat_direction := Vector3(direction.x, 0.0, direction.z)
	if flat_direction.length_squared() > 0.001:
		look_at(global_position - flat_direction, Vector3.UP)

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		animation.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		animation.play("Idle")
	move_and_slide()

func _on_detection_range_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter: target = body

func _on_detection_range_body_exited(body: Node3D) -> void:
	if body is PlayableCharacter: target = null

func takeDamage()->void:
	queue_free() #TODO: replace when i add HP
