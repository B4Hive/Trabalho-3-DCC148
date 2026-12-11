class_name Projectile
extends Area3D

const SPEED = 16
var direction:Vector3

func _physics_process(delta: float) -> void:
	if direction == null: return
	translate(direction * SPEED * delta)

func setDirection(dir:Vector3)->void:
	direction = dir
	direction.y = 0
	direction = direction.normalized()

func _on_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter: print("Projectile: ERRO: Projétil acertou Player") #TODO: remove this
	print("Projectile: HIT") #TODO: replace with damage dealing if NPC
	queue_free()

func _on_timer_timeout() -> void:
	queue_free()
