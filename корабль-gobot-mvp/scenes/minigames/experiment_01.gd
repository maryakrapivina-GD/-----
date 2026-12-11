extends Control

@onready var safety_label: Label = $VBoxContainer/SafetyLabel
@onready var selected_reagent_label: Label = $VBoxContainer/SelectedReagentLabel

@onready var equip_mask_button: Button = $VBoxContainer/SafetyRow/EquipMaskButton
@onready var equip_goggles_button: Button = $VBoxContainer/SafetyRow/EquipGogglesButton
@onready var equip_gloves_button: Button = $VBoxContainer/SafetyRow/EquipGlovesButton

@onready var acid_button: Button = $VBoxContainer/ReagentsRow/AcidButton
@onready var zinc_button: Button = $VBoxContainer/ReagentsRow/ZincButton

@onready var flask_01_button: Button = $VBoxContainer/FlasksRow/Flask01Button
@onready var flask_02_button: Button = $VBoxContainer/FlasksRow/Flask02Button
@onready var flask_03_button: Button = $VBoxContainer/FlasksRow/Flask03Button

@onready var conduct_experiment_button: Button = $VBoxContainer/ConductExperimentButton
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var store_activator_button: Button = $VBoxContainer/StoreActivatorButton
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

	acid_button.pressed.connect(_on_acid_button_pressed)
	zinc_button.pressed.connect(_on_zinc_button_pressed)

	flask_01_button.pressed.connect(_on_flask_01_button_pressed)
	flask_02_button.pressed.connect(_on_flask_02_button_pressed)
	flask_03_button.pressed.connect(_on_flask_03_button_pressed)

	conduct_experiment_button.pressed.connect(_on_conduct_experiment_button_pressed)
	close_experiment_button.pressed.connect(_on_close_experiment_button_pressed)
	store_activator_button.pressed.connect(_on_store_activator_button_pressed)

	update_ui()


func select_reagent(item_id: String, item_name: String) -> void:
	if experiment_finished:
		return

	if not item_id in GameState.inventory:
		result_label.text = "Этого реагента нет в HUD-инвентаре."
		return

	selected_reagent = item_id
	selected_reagent_label.text = "Реагент: " + item_name
	result_label.text = ""


func place_in_flask(flask_index: int) -> void:
	if experiment_finished:
		return

	if selected_reagent == "":
		result_label.text = "Сначала выбери реагент."
		return

	if flask_contents[flask_index] != "":
		result_label.text = "Эта колба уже заполнена."
		return

	if not GameState.take_item_from_inventory(selected_reagent):
		result_label.text = "Реагент больше недоступен."
		return

	flask_contents[flask_index] = selected_reagent
	selected_reagent = ""
	selected_reagent_label.text = "Реагент: ничего не выбрано"
	result_label.text = ""
	update_ui()


func return_flask_contents() -> void:
	for item_id in flask_contents:
		if item_id != "":
			GameState.return_item_to_inventory_or_stash(item_id)

	flask_contents = ["", "", ""]
	selected_reagent = ""


func has_all_safety_gear() -> bool:
	return mask_equipped and goggles_equipped and gloves_equipped


func get_missing_safety_gear() -> String:
	if not mask_equipped:
		return "маска"

	if not goggles_equipped:
		return "защитные очки"

	if not gloves_equipped:
		return "рабочие перчатки"

	return ""


func is_correct_recipe() -> bool:
	return (
		flask_contents.count("CHEM_HYDROCHLORIC_ACID") == 1
		and flask_contents.count("CHEM_ZINC") == 1
		and flask_contents.count("") == 1
	)


func update_ui() -> void:
	var mask_text := "надета" if mask_equipped else "не надета"
	var goggles_text := "надеты" if goggles_equipped else "не надеты"
	var gloves_text := "надеты" if gloves_equipped else "не надеты"

	safety_label.text = (
		"Защита: маска — %s; очки — %s; перчатки — %s."
		% [mask_text, goggles_text, gloves_text]
	)

	acid_button.disabled = not ("CHEM_HYDROCHLORIC_ACID" in GameState.inventory) or experiment_finished
	zinc_button.disabled = not ("CHEM_ZINC" in GameState.inventory) or experiment_finished

	flask_01_button.text = get_flask_text(0)
	flask_02_button.text = get_flask_text(1)
	flask_03_button.text = get_flask_text(2)

	conduct_experiment_button.disabled = experiment_finished


func get_flask_text(flask_index: int) -> String:
	var item_id := flask_contents[flask_index]
	var flask_number := flask_index + 1

	if item_id == "":
		return "Колба %d: пусто" % flask_number

	if item_id == "CHEM_HYDROCHLORIC_ACID":
		return "Колба %d: кислота" % flask_number

	if item_id == "CHEM_ZINC":
		return "Колба %d: цинк" % flask_number

	return "Колба %d: неизвестно" % flask_number


func _on_equip_mask_button_pressed() -> void:
	if "ITEM_MASK" in GameState.installed_table_items:
		mask_equipped = true
		update_ui()


func _on_equip_goggles_button_pressed() -> void:
	if "ITEM_SAFETY_GOGGLES" in GameState.installed_table_items:
		goggles_equipped = true
		update_ui()


func _on_equip_gloves_button_pressed() -> void:
	if "ITEM_WORK_GLOVES" in GameState.installed_table_items:
		gloves_equipped = true
		update_ui()


func _on_acid_button_pressed() -> void:
	select_reagent("CHEM_HYDROCHLORIC_ACID", "соляная кислота")


func _on_zinc_button_pressed() -> void:
	select_reagent("CHEM_ZINC", "цинк")


func _on_flask_01_button_pressed() -> void:
	place_in_flask(0)


func _on_flask_02_button_pressed() -> void:
	place_in_flask(1)


func _on_flask_03_button_pressed() -> void:
	place_in_flask(2)


func _on_conduct_experiment_button_pressed() -> void:
	if experiment_finished:
		return

	if not has_all_safety_gear():
		result_label.text = "Опыт не начат: не надета " + get_missing_safety_gear() + "."
		return

	if is_correct_recipe():
		if GameState.complete_experiment_01():
			flask_contents = ["", "", ""]
			experiment_finished = true
			store_activator_button.visible = "CRAFT_ACTIVATOR" in GameState.inventory
			close_experiment_button.disabled = "CRAFT_ACTIVATOR" in GameState.inventory
			result_label.text = "Активатор готов. Можно убрать его в тайник и идти к Пабло."
			update_ui()
		else:
			result_label.text = "Не удалось создать активатор."
		return

	return_flask_contents()
	GameState.spend_time()
	result_label.text = "Нет, не то. Реагенты возвращены, но я потерял время."
	update_ui()


func _on_store_activator_button_pressed() -> void:
	var was_stored: bool = GameState.move_item_to_stash("CRAFT_ACTIVATOR")

	if not was_stored:
		result_label.text = "Активатор не найден в инвентаре."
		return

	GameState.set_flag("FLAG_ACTIVATOR_STORED")
	store_activator_button.visible = false
	close_experiment_button.disabled = false
	result_label.text = "Активатор убран в тайник. Теперь можно идти к Пабло."

func _on_close_experiment_button_pressed() -> void:
	return_flask_contents()

	mask_equipped = false
	goggles_equipped = false
	gloves_equipped = false

	GameState.change_location(GameState.LOC_MARCUS_CABIN)
