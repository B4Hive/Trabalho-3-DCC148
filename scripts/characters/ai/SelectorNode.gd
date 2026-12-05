class_name SelectorNode
extends BehaviourTreeNode

func process(character:CharacterBase)->bool:
	for node in children:
		if node.process(character):
			return true
	return false
