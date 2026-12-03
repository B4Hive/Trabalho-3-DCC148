extends Control

var testScene:PackedScene = load("res://tests/tests.tscn")

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_on_exit_button_pressed()

func _on_exit_confirmation_dialog_confirmed() -> void:
	get_tree().quit()

func _on_exit_confirmation_dialog_canceled() -> void:
	$ExitConfirmationDialog.hide()

func _on_start_button_pressed() -> void:
	get_tree().change_scene_to_packed(testScene)

func _on_exit_button_pressed() -> void:
	$ExitConfirmationDialog.show()
