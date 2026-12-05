class_name IdleNode
extends BehaviourTreeNode

const ARRIVAL_THRESHOLD = 0.1

func process(character:NPC)->bool:
	var dist := character.nav.target_position - character.global_position
	dist.y = 0
	if dist.length() < ARRIVAL_THRESHOLD:
		character.stopMovement()
		if randf() < 0.01:
			character.getRandomTarget()
			return false
		return true
	return false
