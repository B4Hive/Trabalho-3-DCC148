class_name SequenceNode
extends BehaviourTreeNode

func process(character:CharacterBase)->bool:
	for node in children:
		if not node.process(character):
			return false
	return true
