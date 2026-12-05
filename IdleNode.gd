class_name IdleNode
extends BehaviourTreeNode

func process(character:CharacterBase)->bool:
	return false # rng x% chance to pick a new target tile
