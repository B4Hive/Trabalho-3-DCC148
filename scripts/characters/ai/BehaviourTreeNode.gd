@abstract
class_name BehaviourTreeNode
extends Object

var children:Array[BehaviourTreeNode] = []

@abstract
func process(character:CharacterBase)->bool

func addChild(node:BehaviourTreeNode)->void:
	children.append(node)
