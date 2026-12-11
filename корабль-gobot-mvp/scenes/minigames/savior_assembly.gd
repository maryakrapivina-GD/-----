extends Control

@onready var safety_label: Label = $VBoxContainer/SafetyLabel
@onready var equip_mask_button: Button = $VBoxContainer/SafetyRow/EquipMaskButton
@onready var equip_goggles_button: Button = $VBoxContainer/SafetyRow/EquipGogglesButton
@onready var equip_gloves_button: Button = $VBoxContainer/SafetyRow/EquipGlovesButton
@onready var selected_reagent_label: Label = $VBoxContainer/SelectedReagentLabel
@onready var base_button: Button = $VBoxContainer/ReagentsRow/BaseButton
@onready var activator_button: Button = $VBoxContainer/ReagentsRow/ActivatorButton
@onready var oxygen_button: Button = $VBoxContainer/ReagentsRow/OxygenButton
@onready var flask_01_button: Button = $VBoxContainer/FlasksRow/Flask01Button
@onready var flask_02_button: Button = $VBoxContainer/FlasksRow/Flask02Button
@onready var flask_03_button: Button = $VBoxContainer/FlasksRow/Flask03Button
@onready var conduct_experiment_button: Button = $VBoxContainer/ConductExperimentButton
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var close_experiment_button: Button = $VBoxContainer/CloseExperimentButton

var mask_equipped := false
var goggles_equipped := false
var gloves_equipped := false
var selected_reagent := ""
var flask_contents: Array[String] = ["", "", ""]
var assembly_finished := false


func _ready() -> void:
	equip_mask_button.pressed.connect(_on_equip_mask_button_pressed)
	equip_goggles_button.pressed.connect(_on_equip_goggles_button_pressed)
	equip_gloves_button.pressed.connect(_on_equip_gloves_button_pressed)
	base_button.pressed.connect(_on_base_button_pressed)
	activator_button.pressed.connect(_on_activator_button_pressed)
	oxygen_button.pressed.connect(_on_oxygen_button_pressed)
	flask_01_button.pressed.connect(_on_flask_01_button_pressed)
	flask_02_button.pressed.connect(_on_flask_02_button_pressed)
	flask_03_button.pressed.connect(_on_flask_03_button_pressed)
	conduct_experiment_button.pressed.connect(_on_conduct_experiment_button_pressed)
	close_experiment_button.pressed.connect(_on_close_experiment_button_pressed)

	GameState.state_changed.connect(update_ui)
	update_ui()


func _on_equip_mask_button_pressed() -> void:
	mask_equipped = true
	update_ui()


func _on_equip_goggles_button_pressed() -> void:
	goggles_equipped = true
	update_ui()


func _on_equip_gloves_button_pressed() -> void:
	gloves_equipped = true
	update_ui()


func _on_base_button_pressed() -> void:
	select_component("CRAFT_BASE", "База")


func _on_activator_button_pressed() -> void:
	select_component("CRAFT_ACTIVATOR", "Активатор")


func _on_oxygen_button_pressed() -> void:
	select_component("CHEM_OXYGEN", "Кислород")


func select_component(item_id: String, item_name: String) -> void:
	if assembly_finished:
		return

	if not item_id in GameState.inventory:
		result_label.text = "Этого компонента нет в HUD-инвентаре."
		return

	selected_reagent = item_id
	selected_reagent_label.text = "Компонент: " + item_name
	result_label.text = ""


func _on_flask_01_button_pressed() -> void:
	place_in_flask(0)


func _on_flask_02_button_pressed() -> void:
	place_in_flask(1)


func _on_flask_03_button_pressed() -> void:
	place_in_flask(2)


func place_in_flask(flask_index: int) -> void:
	if assembly_finished:
		return

	if selected_reagent == "":
		result_label.text = "Сначала выбери компонент."
		return

	if flask_contents[flask_index] != "":
		result_label.text = "Эта колба уже занята."
		return

	if not GameState.take_item_from_inventory(selected_reagent):
		result_label.text = "Компонент не найден в HUD-инвентаре."
		return

	flask_contents[flask_index] = selected_reagent
	selected_reagent = ""
	result_label.text = ""
	update_ui()


func _on_conduct_experiment_button_pressed() -> void:
	if assembly_finished:
		return

	var missing_gear: String = get_missing_safety_gear()

	if missing_gear != "":
		result_label.text = "Сначала надень: " + missing_gear + "."
		return

	if is_correct_recipe():
		flask_contents = ["", "", ""]

		if GameState.complete_savior():
			assembly_finished = true
			result_label.text = "Спаситель готов. Надо немедленно нести его в морозильную камеру."
			update_ui()

			await get_tree().create_timer(1.2).timeout
			get_parent().show_current_location(GameState.LOC_MARCUS_CABIN)
			return

		result_label.text = "Не удалось создать Спаситель."
		return

	return_flask_contents()
	GameState.spend_time()
	result_label.text = "Нет, не то. Компоненты возвращены, но я потерял время."
	update_ui()


func _on_close_experiment_button_pressed() -> void:
	return_flask_contents()

	mask_equipped = false
	goggles_equipped = false
	gloves_equipped = false
	selected_reagent = ""
	result_label.text = ""

	get_parent().show_current_location(GameState.LOC_MARCUS_CABIN)


func return_flask_contents() -> void:
	for item_id in flask_contents:
		if item_id != "":
			GameState.return_item_to_inventory_or_stash(item_id)

	flask_contents = ["", "", ""]
	selected_reagent = ""


func get_missing_safety_gear() -> String:
	if not mask_equipped:
		return "маску"

	if not goggles_equipped:
		return "защитные очки"

	if not gloves_equipped:
		return "рабочие перчатки"

	return ""


func is_correct_recipe() -> bool:
	return (
		"CRAFT_BASE" in flask_contents
		and "CRAFT_ACTIVATOR" in flask_contents
		and "CHEM_OXYGEN" in flask_contents
	)


func update_ui() -> void:
	var mask_status: String = "надета" if mask_equipped else "не надета"
	var goggles_status: String = "надеты" if goggles_equipped else "не надеты"
	var gloves_status: String = "надеты" if gloves_equipped else "не надеты"

	safety_label.text = "Защита: маска — %s; очки — %s; перчатки — %s." % [
		mask_status,
		goggles_status,
		gloves_status
	]

	if selected_reagent == "":
		selected_reagent_label.text = "Компонент: ничего не выбрано"

	base_button.disabled = assembly_finished or not "CRAFT_BASE" in GameState.inventory
	activator_button.disabled = assembly_finished or not "CRAFT_ACTIVATOR" in GameState.inventory
	oxygen_button.disabled = assembly_finished or not "CHEM_OXYGEN" in GameState.inventory

	flask_01_button.text = "Колба 1: " + get_flask_text(flask_contents[0])
	flask_02_button.text = "Колба 2: " + get_flask_text(flask_contents[1])
	flask_03_button.text = "Колба 3: " + get_flask_text(flask_contents[2])

	flask_01_button.disabled = assembly_finished
	flask_02_button.disabled = assembly_finished
	flask_03_button.disabled = assembly_finished
	conduct_experiment_button.disabled = assembly_finished
	close_experiment_button.disabled = assembly_finished


func get_flask_text(item_id: String) -> String:
	match item_id:
		"":
			return "пусто"
		"CRAFT_BASE":
			return "база"
		"CRAFT_ACTIVATOR":
			return "активатор"
		"CHEM_OXYGEN":
			return "кислород"
		_:
			return item_id
