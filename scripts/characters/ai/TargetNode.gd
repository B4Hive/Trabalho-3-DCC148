class_name TargetNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	if character.targetting == null:
		return false
	else:
		character.nav.target_position = character.targetting.global_position
		return true
