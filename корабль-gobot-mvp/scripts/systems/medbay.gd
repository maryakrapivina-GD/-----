extends Control

@onready var start_medicine_sort_button: Button = $VBoxContainer/StartMedicineSortButton
@onready var return_to_cabin_button: Button = $VBoxContainer/ReturnToCabinButton


func _ready() -> void:
	start_medicine_sort_button.pressed.connect(_on_start_medicine_sort_button_pressed)
	return_to_cabin_button.pressed.connect(_on_return_to_cabin_button_pressed)


func _on_start_medicine_sort_button_pressed() -> void:
	get_parent().open_medicine_sort()


func _on_return_to_cabin_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MARCUS_CABIN)
