class_name Portal
extends Area3D

func _on_body_entered(body: Node3D) -> void:
	if body is PlayableCharacter: print(body) #TODO: implement teleport to dungeon
