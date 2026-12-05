@abstract
class_name BehaviourTreeNode
extends Object

var children:Array[BehaviourTreeNode] = []

@abstract
func process(character:NPC)->bool

func addChild(node:BehaviourTreeNode)->void:
	children.append(node)
