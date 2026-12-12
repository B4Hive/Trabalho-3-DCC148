extends Node3D

@onready var exitDialog:ConfirmationDialog = $ConfirmationDialog

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		exitDialog.show()
	if exitDialog.visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_confirmation_dialog_confirmed() -> void:
	get_tree().quit()


func _on_character_death() -> void:
	print("Death")
	get_tree().quit() #TODO: Plyer death
