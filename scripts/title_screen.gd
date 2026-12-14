extends Control

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_on_exit_button_pressed()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_help_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/help_screen.tscn")

func _on_endless_button_pressed() -> void:
	var tree := get_tree()
	var main_scene: PackedScene = preload("res://scenes/main.tscn")
	var main := main_scene.instantiate()
	var character := main.get_node("GridMap/Character") as PlayableCharacter
	character.endless = true
	var previous_scene := tree.current_scene
	tree.root.add_child(main)
	tree.current_scene = main
	previous_scene.queue_free()
