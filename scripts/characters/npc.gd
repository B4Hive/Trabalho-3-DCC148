extends CharacterBase

const SPEED = 5.0
const JUMP_VELOCITY = 5.0
const TURN_SPEED = 2.0
const ARRIVAL_THRESHOLD = 0.25

var goingToPosition: Vector3

func _ready() -> void:
	targetGroup = "PlayableCharacter"
	$HitBox.body_entered.connect(_on_hit_box_body_entered)
	goingToPosition = _pick_next_target()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	#AI
	var to_target := goingToPosition - global_position
	to_target.y = 0.0
	if to_target.length() <= ARRIVAL_THRESHOLD:
		goingToPosition = _pick_next_target()
		to_target = goingToPosition - global_position
		to_target.y = 0.0
	var direction := to_target.normalized() if to_target.length() > 0.001 else Vector3.ZERO
	if direction != Vector3.ZERO:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		var target_yaw := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * delta)
	#AI end
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)
	move_and_slide()

func _pick_next_target() -> Vector3:
	if levelMap == null: return global_position
	var random_tile: Vector3i = levelMap.randomCell()
	return levelMap.to_global(levelMap.map_to_local(random_tile))

func _on_death() -> void:
	#TODO add points to the player
	queue_free()
