extends Control

@onready var start_engine_minigame_button: Button = $VBoxContainer/StartEngineMinigameButton

func _ready() -> void:
	start_engine_minigame_button.pressed.connect(_on_start_engine_minigame_button_pressed)

func _on_start_engine_minigame_button_pressed() -> void:
	get_parent().open_engine_room_assembly()
