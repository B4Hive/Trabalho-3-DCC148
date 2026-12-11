class_name NPC
extends CharacterBase

const SPEED = 5.0
const JUMP_VELOCITY = 5.0
const TURN_SPEED = 2.0
const PRE_ATTACK_DELAY = 0.5
const ATTACK_COOLDOWN = 1.5

var ai:BehaviourTreeNode

@onready var nav:NavigationAgent3D = $NavigationAgent3D
@onready var detection:CollisionShape3D = $Detection/CollisionShape3D
@onready var attackCooldownTimer:Timer = $AttackCooldownTimer
var targetting:CharacterBase

func _ready() -> void:
	targetGroup = "PlayableCharacter"
	$HitBox.body_entered.connect(_on_hit_box_body_entered)
	nav.target_position = global_position
	setAITree()

func setAITree()->void:
	ai = SelectorNode.new()
	var aggroNode := SelectorNode.new()
	ai.addChild(aggroNode)
	var attackNode := AttackNode.new()
	aggroNode.addChild(attackNode)
	var goToTargetNode := SequenceNode.new()
	aggroNode.addChild(goToTargetNode)
	var targetNode := TargetNode.new()
	goToTargetNode.addChild(targetNode)
	var movingNode := MovingNode.new()
	goToTargetNode.addChild(movingNode)
	var passiveNode := SelectorNode.new()
	ai.addChild(passiveNode)
	var idleNode := IdleNode.new()
	passiveNode.addChild(idleNode)
	passiveNode.addChild(movingNode)

func subProcess()->void:
	ai.process(self)

func getRandomTarget()->void:
	nav.target_position = pickNextTarget()

func canAttack()->bool:
	var isHurt:bool = animation.is_playing() and animation.assigned_animation == "Hurt"
	var hasTarget:bool = targetting != null
	var offCooldown:bool = attackCooldownTimer.is_stopped()
	return hasTarget and not attacking and not isHurt and offCooldown

func attackTarget()->void:
	if not canAttack():
		return
	attackCooldownTimer.wait_time = ATTACK_COOLDOWN
	attackCooldownTimer.start()
	attacking = true
	hitBox.disabled = false
	await get_tree().create_timer(1).timeout
	attacking = false
	hitBox.disabled = true

func movement(delta: float)->void:
	if nav.is_navigation_finished():
		stopMovement()
		return
	var direction:Vector3 = nav.get_next_path_position() - global_position
	direction.y = 0
	direction = direction.normalized()
	if direction.is_zero_approx():
		stopMovement()
		return
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	var target_yaw := atan2(direction.x, direction.z) #TODO No idea what this does...
	rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * delta)

func stopMovement()->void:
	velocity.x = 0
	velocity.z = 0

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()

func pickNextTarget() -> Vector3:
	if levelMap == null:
		return Vector3.ZERO
	var randomTile: Vector3i = levelMap.randomCell()
	var targetPos: Vector3 = levelMap.to_global(levelMap.map_to_local(randomTile))
	targetPos.y = global_position.y
	return targetPos

func _on_death() -> void:
	#TODO add points to the player
	queue_free()

func _on_detection_body_entered(body:CharacterBase) -> void:
	if body.get_groups().has("PlayableCharacter"):
		targetting = body
		if not attacking and (attackCooldownTimer.is_stopped() or attackCooldownTimer.wait_time == PRE_ATTACK_DELAY):
			attackCooldownTimer.wait_time = PRE_ATTACK_DELAY
			attackCooldownTimer.start()

func _on_detection_body_exited(body: Node3D) -> void:
	if body.get_groups().has("PlayableCharacter"):
		targetting = null
		if attackCooldownTimer.wait_time == PRE_ATTACK_DELAY:
			attackCooldownTimer.stop()
