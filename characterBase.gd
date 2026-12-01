class_name CharacterBase
extends CharacterBody3D

@onready var collisionBox:CollisionShape3D = $CollisionShape3D
@onready var hitBox:CollisionShape3D = $HitBox/CollisionShape3D
@onready var animation:AnimationPlayer = $Body/AnimationPlayer

var levelMap:GridMap
var pos:Vector3i

var hp:int

var attacking:bool = false

func setLevelMap(map:GridMap)->void:
	if not map == null: levelMap = map

func _animation_process()->void:
	if attacking:
		animation.play("Attack1")
	elif not is_on_floor():
		if velocity.y > 0: animation.play("Jump")
		else: animation.play("Fall")
	else:
		if not velocity == Vector3.ZERO: animation.play("Run")
		else : animation.play("Idle")

func updatePos()->void:
	if levelMap != null:
		if pos != levelMap.local_to_map(position):
			pos = levelMap.local_to_map(position)
