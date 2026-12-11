extends Control

@onready var selected_label: Label = $VBoxContainer/SelectedLabel
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var return_to_cabin_button: Button = $VBoxContainer/ReturnToCabinButton

@onready var tool_flask_button: Button = $VBoxContainer/ToolsRow/ToolFlaskButton
@onready var tool_pipette_button: Button = $VBoxContainer/ToolsRow/ToolPipetteButton
@onready var tool_spatula_button: Button = $VBoxContainer/ToolsRow/ToolSpatulaButton
@onready var tool_tweezers_button: Button = $VBoxContainer/ToolsRow/ToolTweezersButton

@onready var slot_flask_button: Button = $VBoxContainer/SlotsRow/SlotFlaskButton
@onready var slot_pipette_button: Button = $VBoxContainer/SlotsRow/SlotPipetteButton
@onready var slot_spatula_button: Button = $VBoxContainer/SlotsRow/SlotSpatulaButton
@onready var slot_tweezers_button: Button = $VBoxContainer/SlotsRow/SlotTweezersButton

var selected_tool := ""
var completed_tools: Array[String] = []


func _ready() -> void:
	tool_flask_button.pressed.connect(_on_tool_flask_button_pressed)
	tool_pipette_button.pressed.connect(_on_tool_pipette_button_pressed)
	tool_spatula_button.pressed.connect(_on_tool_spatula_button_pressed)
	tool_tweezers_button.pressed.connect(_on_tool_tweezers_button_pressed)

	slot_flask_button.pressed.connect(_on_slot_flask_button_pressed)
	slot_pipette_button.pressed.connect(_on_slot_pipette_button_pressed)
	slot_spatula_button.pressed.connect(_on_slot_spatula_button_pressed)
	slot_tweezers_button.pressed.connect(_on_slot_tweezers_button_pressed)

	return_to_cabin_button.pressed.connect(_on_return_to_cabin_button_pressed)

	reset_minigame()


func reset_minigame() -> void:
	selected_tool = ""
	completed_tools.clear()

	selected_label.text = "Выбрано: ничего"
	result_label.text = ""
	return_to_cabin_button.visible = false

	tool_flask_button.disabled = false
	tool_pipette_button.disabled = false
	tool_spatula_button.disabled = false
	tool_tweezers_button.disabled = false

	slot_flask_button.disabled = false
	slot_pipette_button.disabled = false
	slot_spatula_button.disabled = false
	slot_tweezers_button.disabled = false


func select_tool(tool_id: String, display_name: String) -> void:
	if tool_id in completed_tools:
		return

	selected_tool = tool_id
	selected_label.text = "Выбрано: " + display_name
	result_label.text = "Теперь выберите ячейку кейса."


func try_place(slot_id: String) -> void:
	if selected_tool == "":
		result_label.text = "Сначала выберите инструмент."
		return

	if selected_tool != slot_id:
		result_label.text = "Инструмент не подходит к этой ячейке."
		return

	completed_tools.append(selected_tool)
	get_tool_button(selected_tool).disabled = true
	get_slot_button(slot_id).disabled = true

	selected_tool = ""
	selected_label.text = "Выбрано: ничего"
	result_label.text = "Инструмент уложен."

	if completed_tools.size() == 4:
		finish_minigame()


func finish_minigame() -> void:
	var success: bool = GameState.complete_lab_02_task()

	if success:
		result_label.text = "Набор инструментов собран."
		return_to_cabin_button.visible = true
	else:
		result_label.text = "В инвентаре нет места для набора."


func get_tool_button(tool_id: String) -> Button:
	match tool_id:
		"flask":
			return tool_flask_button
		"pipette":
			return tool_pipette_button
		"spatula":
			return tool_spatula_button
		"tweezers":
			return tool_tweezers_button
		_:
			return tool_flask_button


func get_slot_button(slot_id: String) -> Button:
	match slot_id:
		"flask":
			return slot_flask_button
		"pipette":
			return slot_pipette_button
		"spatula":
			return slot_spatula_button
		"tweezers":
			return slot_tweezers_button
		_:
			return slot_flask_button


func _on_tool_flask_button_pressed() -> void:
	select_tool("flask", "колба")


func _on_tool_pipette_button_pressed() -> void:
	select_tool("pipette", "пипетка")


func _on_tool_spatula_button_pressed() -> void:
	select_tool("spatula", "шпатель")


func _on_tool_tweezers_button_pressed() -> void:
	select_tool("tweezers", "пинцет")


func _on_slot_flask_button_pressed() -> void:
	try_place("flask")


func _on_slot_pipette_button_pressed() -> void:
	try_place("pipette")


func _on_slot_spatula_button_pressed() -> void:
	try_place("spatula")


func _on_slot_tweezers_button_pressed() -> void:
	try_place("tweezers")


func _on_return_to_cabin_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MARCUS_CABIN)
