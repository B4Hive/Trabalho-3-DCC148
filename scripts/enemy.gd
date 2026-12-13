class_name Enemy
extends CharacterBody3D

const SPEED = 5.0

@onready var animation:AnimationPlayer = $Body/AnimationPlayer

@onready var navigation:NavigationAgent3D = $NavigationAgent3D
var target:PlayableCharacter = null
@onready var hitBox:CollisionShape3D = $HitBox/CollisionShape3D
@onready var cooldown:Timer = $HitBox/CoolDownTimer

signal death

func _process(_delta: float) -> void:
	if target != null and global_position.distance_to(target.global_position) < 1.75 and cooldown.is_stopped():
		attack()

func attack()->void:
	if animation.is_playing() and animation.assigned_animation != "Attack":
		animation.play("Attack")
		await get_tree().create_timer(0.25).timeout
		hitBox.disabled = false
		await animation.animation_finished
		hitBox.disabled = true
		cooldown.start()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if animation.is_playing() and animation.assigned_animation == "Attack": return
	if not target == null:
		navigation.target_position = target.global_position
		#TODO: FIX: if multiple enemies target the player at the same time the performance drops a lot
	elif randf() < 0.001:
		@warning_ignore("narrowing_conversion")
		var rx := randi_range(global_position.x-8, global_position.x+8)
		@warning_ignore("narrowing_conversion")
		var ry := randi_range(global_position.y-8, global_position.y+8)
		var randPos := Vector3i(rx, 1, ry)
		navigation.target_position = randPos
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
	death.emit(self)
	queue_free() #TODO: replace when i add HP

func _on_hit_box_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter: body.takeDamage()
