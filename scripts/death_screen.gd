class_name DeathScreen
extends Control

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_on_menu_button_pressed()

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func setResults(score:int, portals:int)->void:
	$Interface/ResultLabel.text = "Enemies killed: " + str(score) + "\nPortals Closed: " + str(portals)

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
