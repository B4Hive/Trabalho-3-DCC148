extends Control

func _ready() -> void:
	$Interface.show()
	$Interface2.hide()

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_on_exit_button_pressed()
	if Input.is_action_just_pressed("ui_accept"):
		if $Interface.visible:
			$Interface.hide()
			$Interface2.show()
			await get_tree().create_timer(1).timeout
		else:
			_on_exit_button_pressed()

func _on_exit_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
