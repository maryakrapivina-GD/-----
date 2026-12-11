extends Control

@onready var safety_label: Label = $VBoxContainer/SafetyLabel
@onready var equip_mask_button: Button = $VBoxContainer/SafetyRow/EquipMaskButton
@onready var equip_goggles_button: Button = $VBoxContainer/SafetyRow/EquipGogglesButton
@onready var equip_gloves_button: Button = $VBoxContainer/SafetyRow/EquipGlovesButton
@onready var selected_reagent_label: Label = $VBoxContainer/SelectedReagentLabel
@onready var peroxide_button: Button = $VBoxContainer/ReagentsRow/PeroxideButton
@onready var isopropanol_button: Button = $VBoxContainer/ReagentsRow/IsopropanolButton
@onready var charcoal_button: Button = $VBoxContainer/ReagentsRow/CharcoalButton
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
var experiment_finished := false


func _ready() -> void:
	equip_mask_button.pressed.connect(_on_equip_mask_button_pressed)
	equip_goggles_button.pressed.connect(_on_equip_goggles_button_pressed)
	equip_gloves_button.pressed.connect(_on_equip_gloves_button_pressed)
	peroxide_button.pressed.connect(_on_peroxide_button_pressed)
	isopropanol_button.pressed.connect(_on_isopropanol_button_pressed)
	charcoal_button.pressed.connect(_on_charcoal_button_pressed)
	flask_01_button.pressed.connect(_on_flask_01_button_pressed)
	flask_02_button.pressed.connect(_on_flask_02_button_pressed)
	flask_03_button.pressed.connect(_on_flask_03_button_pressed)
	conduct_experiment_button.pressed.connect(_on_conduct_experiment_button_pressed)
	close_experiment_button.pressed.connect(_on_close_experiment_button_pressed)

	GameState.state_changed.connect(update_ui)
	update_ui()


func _on_equip_mask_button_pressed() -> void:
	mask_equipped = true
	result_label.text = "Маска надета."
	update_ui()


func _on_equip_goggles_button_pressed() -> void:
	goggles_equipped = true
	result_label.text = "Очки надеты."
	update_ui()


func _on_equip_gloves_button_pressed() -> void:
	gloves_equipped = true
	result_label.text = "Перчатки надеты."
	update_ui()


func _on_peroxide_button_pressed() -> void:
	select_reagent("CHEM_HYDROGEN_PEROXIDE", "Перекись водорода")


func _on_isopropanol_button_pressed() -> void:
	select_reagent("CHEM_ISOPROPANOL", "Изопропанол")


func _on_charcoal_button_pressed() -> void:
	select_reagent("CHEM_ACTIVATED_CHARCOAL", "Активированный уголь")


func select_reagent(item_id: String, item_name: String) -> void:
	if experiment_finished:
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
	if experiment_finished:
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
	if experiment_finished:
		return

	var missing_gear: String = get_missing_safety_gear()

	if missing_gear != "":
		result_label.text = "Сначала надень: " + missing_gear + "."
		return

	if is_correct_recipe():
		flask_contents = ["", "", ""]

		if GameState.complete_experiment_02():
			experiment_finished = true
			result_label.text = "База готова. Теперь нужны Активатор и кислород для последней смеси."
		else:
			result_label.text = "Не удалось создать Базу."

		update_ui()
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
		"CHEM_HYDROGEN_PEROXIDE" in flask_contents
		and "CHEM_ISOPROPANOL" in flask_contents
		and "CHEM_ACTIVATED_CHARCOAL" in flask_contents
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

	peroxide_button.disabled = experiment_finished or not "CHEM_HYDROGEN_PEROXIDE" in GameState.inventory
	isopropanol_button.disabled = experiment_finished or not "CHEM_ISOPROPANOL" in GameState.inventory
	charcoal_button.disabled = experiment_finished or not "CHEM_ACTIVATED_CHARCOAL" in GameState.inventory

	flask_01_button.text = "Колба 1: " + get_flask_text(flask_contents[0])
	flask_02_button.text = "Колба 2: " + get_flask_text(flask_contents[1])
	flask_03_button.text = "Колба 3: " + get_flask_text(flask_contents[2])

	flask_01_button.disabled = experiment_finished
	flask_02_button.disabled = experiment_finished
	flask_03_button.disabled = experiment_finished
	conduct_experiment_button.disabled = experiment_finished


func get_flask_text(item_id: String) -> String:
	match item_id:
		"":
			return "пусто"
		"CHEM_HYDROGEN_PEROXIDE":
			return "перекись"
		"CHEM_ISOPROPANOL":
			return "изопропанол"
		"CHEM_ACTIVATED_CHARCOAL":
			return "уголь"
		_:
			return item_id
