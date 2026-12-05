class_name IdleNode
extends BehaviourTreeNode

const ARRIVAL_THRESHOLD = 1

func process(character:NPC)->bool:
	if character.nav.distance_to_target() < ARRIVAL_THRESHOLD:
		character.stopMovement()
		if randf() < 0.1:
			character.getRandomTarget()
			return false
		return true
	return false
