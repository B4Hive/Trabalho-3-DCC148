class_name MovingNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	character.movement(character.get_process_delta_time())
	return true
