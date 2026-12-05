class_name AttackNode
extends BehaviourTreeNode

func process(character:NPC)->bool:
	print(character)
	return false # if player within attack range, attack
