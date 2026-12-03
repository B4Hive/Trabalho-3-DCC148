class_name CharacterBase
extends CharacterBody3D

@onready var collisionBox:CollisionShape3D = $CollisionShape3D
@onready var hitBox:CollisionShape3D = $HitBox/CollisionShape3D
@onready var animation:AnimationPlayer = $Body/AnimationPlayer

var levelMap:GridMap
var pos:Vector3i

var maxHP:int = 1
var hp:int = 1

var attacking:bool = false
var targetGroup:String
signal death

func _process(_delta: float) -> void:
	if hp == 0:
		death.emit()
	animationProcess()
	subProcess()
	updatePos()

func subProcess()->void: pass #Implemented on SubClasses

func setLevelMap(map:GridMap)->void:
	if not map == null: levelMap = map

func animationProcess()->void:
	if animation.is_playing() and animation.assigned_animation == "Hurt": return
	if attacking:
		animation.play("Attack1")
	elif not is_on_floor():
		if velocity.y > 0: animation.play("Jump")
		else: animation.play("Fall")
	else:
		if not velocity == Vector3.ZERO: animation.play("Run")
		else: animation.play("Idle")

func updatePos()->void:
	if levelMap != null:
		if pos != levelMap.local_to_map(position):
			pos = levelMap.local_to_map(position)

func _on_hit_box_body_entered(body:CharacterBase) -> void:
	if body.get_groups().has(targetGroup):
		body.takeDamage()

func takeDamage()->void:
	if hp > 0:
		animation.play("Hurt")
		await animation.animation_finished
		hp -= 1
