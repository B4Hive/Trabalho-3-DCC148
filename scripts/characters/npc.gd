extends CharacterBase

const SPEED = 5.0
const JUMP_VELOCITY = 5.0
const TURN_SPEED = 2.0
const ARRIVAL_THRESHOLD = 1.0

@onready var nav: NavigationAgent3D = $NavigationAgent3D

func _ready() -> void:
	targetGroup = "PlayableCharacter"
	$HitBox.body_entered.connect(_on_hit_box_body_entered)
	nav.target_position = pickNextTarget()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var dist := nav.target_position - global_position
	dist.y = 0.0
	if dist.length() < ARRIVAL_THRESHOLD or nav.is_navigation_finished():
		nav.target_position = pickNextTarget()
	var movementTarget := nav.get_next_path_position()
	var direction: Vector3 = movementTarget - global_position
	direction.y = 0.0
	if direction.length() <= 0.1:
		direction = nav.target_position - global_position
		direction.y = 0.0
	if direction.length() > 0.1:
		direction = direction.normalized()
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		var target_yaw := atan2(direction.x, direction.z) #No idea what this does...
		rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)
	move_and_slide()

func pickNextTarget() -> Vector3:
	if levelMap == null:
		return global_position
	var randomTile: Vector3i = levelMap.randomCell()
	var targetPos: Vector3 = levelMap.to_global(levelMap.map_to_local(randomTile))
	targetPos.y = global_position.y
	return targetPos

func _on_death() -> void:
	#TODO add points to the player
	queue_free()
