class_name MovingNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	if not character.nav.is_target_reachable():
		character.nav.target_position = character.global_position
		return false
	character.movement(character.get_process_delta_time())
	return true
