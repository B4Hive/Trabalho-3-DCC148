class_name AttackNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	if not character.canAttack():
		return false
	var attackShape := character.hitBox.shape as CylinderShape3D
	var targetShape := character.targetting.collisionBox.shape as CapsuleShape3D
	if attackShape == null or targetShape == null:
		return false
	var attackRange:float = attackShape.radius + targetShape.radius
	if character.global_position.distance_to(character.targetting.global_position) >= attackRange:
		return false
	character.nav.target_position = character.targetting.global_position
	character.movement(character.get_process_delta_time())
	character.attackTarget()
	return true
