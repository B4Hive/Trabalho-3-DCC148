class_name PlayableCharacter
extends CharacterBody3D

const SPEED = 7.5
const JUMP_VELOCITY = 5

@onready var animation:AnimationPlayer = $"3DGodotRobot/AnimationPlayer"

const CAMERA_SPEED = 0.2
@onready var camera:Camera3D = $Camera3D
var map:Map
var prevPos:Vector3i

@onready var collisionBox:CollisionShape3D = $CollisionShape3D
@onready var projectile:PackedScene = load("res://scenes/projectile.tscn")

const MAX_HP = 10.0
var hp:int
signal death

@onready var deathScreen:PackedScene = load("res://scenes/death_screen.tscn")

@onready var hpBar:ProgressBar = $HUD/Content/HorizontalSeparator/CenterSection/HPBar
var score:int = 0
@onready var scoreLabel:Label = $HUD/Content/HorizontalSeparator/LeftSection/TopLeft/ScoreLabel

var portal:Portal = null
var portalAmount:int = 0
var endless:bool = false

@onready var exitDialog:ConfirmationDialog = $HUD/ConfirmationDialog

func _ready() -> void:
	hp = int(MAX_HP)
	setMap($"..")

func _process(_delta: float) -> void:
	if not endless and score >= 50: death.emit()
	if Input.is_action_just_pressed("ui_cancel"):
		get_tree().paused = true
		exitDialog.show()
	if exitDialog.visible: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	camera.look_at(collisionBox.global_position + Vector3.UP)
	if not map == null and not Vector3i(global_position) == prevPos:
		prevPos = Vector3i(global_position)
		map.genLevel(prevPos)
	hpBar.value = hp * 100 / MAX_HP
	if hp <= 0:
		death.emit()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var dx = event.relative.x
		var dy = event.relative.y
		var angle = -dx * CAMERA_SPEED * get_process_delta_time()
		rotate_y(angle)
		var height = dy * CAMERA_SPEED * get_process_delta_time()
		camera.position.y += height
		camera.position.y = clamp(camera.position.y, 0.1, 5)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		if velocity.y > 0: animation.play("Jump")
		elif velocity.y < 0: animation.play("Fall2")
	if animation.is_playing() and animation.assigned_animation == "Hurt": return
	elif Input.is_action_just_pressed("attack") and not (animation.is_playing() and animation.assigned_animation == "Attack1"):
		animation.play("Attack1")
		var p:Projectile = projectile.instantiate()
		get_tree().current_scene.add_child(p)
		p.global_position = global_position -global_transform.basis.z + Vector3.UP
		p.setDirection(global_position.direction_to(p.global_position) + Vector3.UP)
	if animation.is_playing() and animation.assigned_animation == "Attack1": return
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		if is_on_floor(): animation.play("Run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		if is_on_floor(): animation.play("Idle")
	move_and_slide()

func setMap(newMap:Map)->void:
	var scoreCallback := Callable(self, "addScore")
	if map == newMap:
		return
	if is_instance_valid(map) and map.enemyDeath.is_connected(scoreCallback):
		map.enemyDeath.disconnect(scoreCallback)
	map = newMap
	if not map.enemyDeath.is_connected(scoreCallback):
		map.enemyDeath.connect(scoreCallback)

func takeDamage()->void:
	if not (animation.is_playing() and animation.assigned_animation == "Hurt"):
		animation.play("Hurt")
		await animation.animation_finished
		hp -= 1

func addScore()->void:
	score += 1
	scoreLabel.text = "Score: " + str(score)

func _on_confirmation_dialog_confirmed() -> void:
	get_tree().paused = false
	death.emit()

func _on_confirmation_dialog_canceled() -> void:
	get_tree().paused = false
	exitDialog.hide()

func _on_death() -> void:
	var scene:DeathScreen = deathScreen.instantiate()
	scene.setResults(score, portalAmount)
	get_tree().change_scene_to_node(scene)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	queue_free()
