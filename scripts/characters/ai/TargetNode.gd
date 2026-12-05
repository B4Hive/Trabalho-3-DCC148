class_name TargetNode
extends BehaviourTreeNode

func process(character:CharacterBase)->bool:
	return false # if player within detect range, mark as target
