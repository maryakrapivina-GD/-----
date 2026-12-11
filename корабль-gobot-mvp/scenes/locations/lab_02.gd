extends Control

@onready var talk_to_lab_tech_02_button: Button = $VBoxContainer/TalkToLabTech02Button


func _ready() -> void:
	talk_to_lab_tech_02_button.pressed.connect(_on_talk_to_lab_tech_02_button_pressed)


func _on_talk_to_lab_tech_02_button_pressed() -> void:
	get_parent().open_lab_02_tool_case()
