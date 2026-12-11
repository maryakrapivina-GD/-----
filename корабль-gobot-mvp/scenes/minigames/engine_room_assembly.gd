extends Control

@onready var selected_label: Label = $VBoxContainer/SelectedLabel
@onready var heatpad_button: Button = $VBoxContainer/PartsRow/HeatpadButton
@onready var stand_button: Button = $VBoxContainer/PartsRow/StandButton
@onready var acid_button: Button = $VBoxContainer/PartsRow/AcidButton
@onready var zinc_button: Button = $VBoxContainer/PartsRow/ZincButton
@onready var heatproof_set_slot_button: Button = $VBoxContainer/TargetsRow/HeatproofSetSlotButton
@onready var activator_pack_slot_button: Button = $VBoxContainer/TargetsRow/ActivatorPackSlotButton
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var return_to_cabin_button: Button = $VBoxContainer/ReturnToCabinButton

var selected_part := ""
var heatproof_parts: Array[String] = []
var activator_parts: Array[String] = []

func _ready() -> void:
	heatpad_button.pressed.connect(_on_heatpad_button_pressed)
	stand_button.pressed.connect(_on_stand_button_pressed)
	acid_button.pressed.connect(_on_acid_button_pressed)
	zinc_button.pressed.connect(_on_zinc_button_pressed)

	heatproof_set_slot_button.pressed.connect(_on_heatproof_set_slot_button_pressed)
	activator_pack_slot_button.pressed.connect(_on_activator_pack_slot_button_pressed)
	return_to_cabin_button.pressed.connect(_on_return_to_cabin_button_pressed)

func select_part(part_id: String, part_name: String) -> void:
	if part_id in heatproof_parts or part_id in activator_parts:
		return

	selected_part = part_id
	selected_label.text = "Выбрано: " + part_name
	result_label.text = ""

func try_place(target_id: String) -> void:
	if selected_part == "":
		result_label.text = "Сначала выбери деталь."
		return

	var is_correct := (
		(target_id == "heatproof" and selected_part in ["heatpad", "stand"])
		or (target_id == "activator" and selected_part in ["acid", "zinc"])
	)

	if not is_correct:
		result_label.text = "Эта деталь не подходит к выбранному комплекту."
		return

	if target_id == "heatproof":
		heatproof_parts.append(selected_part)
	else:
		activator_parts.append(selected_part)

	selected_part = ""
	selected_label.text = "Выбрано: ничего"
	update_slots()
	check_complete()

func update_slots() -> void:
	heatproof_set_slot_button.text = "Жаростойкий набор (%d/2)" % heatproof_parts.size()
	activator_pack_slot_button.text = "Пакет реагентов (%d/2)" % activator_parts.size()

func check_complete() -> void:
	if heatproof_parts.size() != 2 or activator_parts.size() != 2:
		return

	var success: bool = GameState.complete_engine_task()

	if success:
		result_label.text = "Готово. Получены жаростойкий набор и пакет реагентов."
		return_to_cabin_button.visible = true
	else:
		result_label.text = "Недостаточно места в инвентаре или время закончилось."

func _on_heatpad_button_pressed() -> void:
	select_part("heatpad", "накладка")

func _on_stand_button_pressed() -> void:
	select_part("stand", "штатив")

func _on_acid_button_pressed() -> void:
	select_part("acid", "кислота")

func _on_zinc_button_pressed() -> void:
	select_part("zinc", "цинк")

func _on_heatproof_set_slot_button_pressed() -> void:
	try_place("heatproof")

func _on_activator_pack_slot_button_pressed() -> void:
	try_place("activator")

func _on_return_to_cabin_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MARCUS_CABIN)
