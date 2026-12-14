class_name Projectile
extends Area3D

const SPEED = 32
var direction:Vector3

func _physics_process(delta: float) -> void:
	if direction == Vector3.ZERO: return
	translate(direction * SPEED * delta)

func setDirection(dir:Vector3)->void:
	direction = dir
	direction.y = 0
	direction = direction.normalized()

func _on_body_entered(body: Node3D) -> void:
	if body is Enemy: body.takeDamage()
	direction = Vector3.ZERO
	var particles:CPUParticles3D = $CPUParticles3D
	particles.explosiveness = 0.5
	$MeshInstance3D.hide()
	$CollisionShape3D.disabled = true
	await get_tree().create_timer(0.5).timeout
	queue_free()

func _on_timer_timeout() -> void:
	queue_free()
