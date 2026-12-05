class_name TargetNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	print(character)
	return false # if player within detect range, mark as target
