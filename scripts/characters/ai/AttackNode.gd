class_name AttackNode
extends BehaviourTreeNode

func process(character:CharacterBase)->bool:
	return false # if player within attack range, attack
