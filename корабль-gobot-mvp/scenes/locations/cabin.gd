extends Control

@onready var table_status_label: Label = $VBoxContainer/TableStatusLabel

@onready var goggles_button: Button = $VBoxContainer/InstallGogglesButton
@onready var gloves_button: Button = $VBoxContainer/InstallGlovesButton

@onready var store_mask_button: Button = $VBoxContainer/StoreMaskButton
@onready var store_oxygen_button: Button = $VBoxContainer/StoreOxygenButton
@onready var store_peroxide_button: Button = $VBoxContainer/StorePeroxideButton

@onready var install_lab_02_tool_set_button: Button = $VBoxContainer/InstallLab02ToolSetButton
@onready var store_isopropanol_button: Button = $VBoxContainer/StoreIsopropanolButton

@onready var go_to_medbay_button: Button = $VBoxContainer/GoToMedbayButton
@onready var go_to_lab_01_button: Button = $VBoxContainer/GoToLab01Button
@onready var go_to_engine_button: Button = $VBoxContainer/GoToEngineButton
@onready var go_to_galley_button: Button = $VBoxContainer/GoToGalleyButton
@onready var install_heatproof_set_button: Button = $VBoxContainer/InstallHeatproofSetButton
@onready var unpack_activator_pack_button: Button = $VBoxContainer/UnpackActivatorPackButton
@onready var start_experiment_01_button: Button = $VBoxContainer/StartExperiment01Button
@onready var start_experiment_02_button: Button = $VBoxContainer/StartExperiment02Button
@onready var start_savior_assembly_button: Button = $VBoxContainer/StartSaviorAssemblyButton
@onready var final_rush_label: Label = $VBoxContainer/FinalRushLabel
@onready var go_to_freezer_button: Button = $VBoxContainer/GoToFreezerButton
func _ready() -> void:
	goggles_button.pressed.connect(_on_goggles_button_pressed)
	gloves_button.pressed.connect(_on_gloves_button_pressed)
	store_mask_button.pressed.connect(_on_store_mask_button_pressed)
	store_oxygen_button.pressed.connect(_on_store_oxygen_button_pressed)
	store_peroxide_button.pressed.connect(_on_store_peroxide_button_pressed)
	install_heatproof_set_button.pressed.connect(_on_install_heatproof_set_button_pressed)
	unpack_activator_pack_button.pressed.connect(_on_unpack_activator_pack_button_pressed)
	start_experiment_01_button.pressed.connect(_on_start_experiment_01_button_pressed)
	start_experiment_02_button.pressed.connect(_on_start_experiment_02_button_pressed)
	start_savior_assembly_button.pressed.connect(_on_start_savior_assembly_button_pressed)
	
	install_lab_02_tool_set_button.pressed.connect(_on_install_lab_02_tool_set_button_pressed)
	store_isopropanol_button.pressed.connect(_on_store_isopropanol_button_pressed)
	
	go_to_medbay_button.pressed.connect(_on_go_to_medbay_button_pressed)
	go_to_lab_01_button.pressed.connect(_on_go_to_lab_01_button_pressed)
	go_to_engine_button.pressed.connect(_on_go_to_engine_button_pressed)
	go_to_galley_button.pressed.connect(_on_go_to_galley_button_pressed)
	go_to_freezer_button.pressed.connect(_on_go_to_freezer_button_pressed)
	GameState.state_changed.connect(refresh)
	refresh()
	

func _on_go_to_engine_button_pressed() -> void:
	GameState.change_location(GameState.LOC_ENGINE_ROOM)
func _on_go_to_galley_button_pressed() -> void:
	GameState.change_location(GameState.LOC_GALLEY)
func _on_install_heatproof_set_button_pressed() -> void:
	var was_installed: bool = GameState.install_item_on_table("ITEM_HEATPROOF_SET")

	if was_installed:
		GameState.set_flag("FLAG_HEATPROOF_SET_INSTALLED")

	GameState.update_engine_loot_stored_flag()
	refresh()


func _on_unpack_activator_pack_button_pressed() -> void:
	var was_unpacked: bool = GameState.unpack_activator_reagent_pack()

	if was_unpacked:
		GameState.set_flag("FLAG_ACTIVATOR_REAGENT_PACK_UNPACKED")

	GameState.update_engine_loot_stored_flag()
	refresh()
func _on_goggles_button_pressed() -> void:
	GameState.install_item_on_table("ITEM_SAFETY_GOGGLES")


func _on_gloves_button_pressed() -> void:
	GameState.install_item_on_table("ITEM_WORK_GLOVES")


func _on_store_mask_button_pressed() -> void:
	GameState.install_item_on_table("ITEM_MASK")
	GameState.update_medbay_loot_stored_flag()


func _on_store_oxygen_button_pressed() -> void:
	GameState.move_item_to_stash("CHEM_OXYGEN")
	GameState.update_medbay_loot_stored_flag()


func _on_store_peroxide_button_pressed() -> void:
	GameState.move_item_to_stash("CHEM_HYDROGEN_PEROXIDE")
	GameState.update_medbay_loot_stored_flag()


func _on_install_lab_02_tool_set_button_pressed() -> void:
	var was_installed: bool = GameState.install_item_on_table("ITEM_LAB_02_TOOL_SET")

	if was_installed:
		GameState.set_flag("FLAG_LAB_02_TOOL_SET_INSTALLED")

	update_lab_02_return_state()


func _on_store_isopropanol_button_pressed() -> void:
	var was_stored: bool = GameState.move_item_to_stash("CHEM_ISOPROPANOL")

	if was_stored:
		GameState.set_flag("FLAG_ISOPROPANOL_STORED")

	update_lab_02_return_state()


func update_lab_02_return_state() -> void:
	var tool_set_is_installed := GameState.get_flag("FLAG_LAB_02_TOOL_SET_INSTALLED")
	var isopropanol_is_in_stash := "CHEM_ISOPROPANOL" in GameState.stash

	if tool_set_is_installed and isopropanol_is_in_stash:
		GameState.set_flag("FLAG_LAB_02_LOOT_STORED")


func _on_go_to_medbay_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MEDBAY)
func _on_start_experiment_01_button_pressed() -> void:
	GameState.set_flag("FLAG_EXPERIMENT_01_STARTED")
	get_parent().open_experiment_01()
func _on_start_experiment_02_button_pressed() -> void:
	var components_ready: bool = GameState.take_items_from_stash([
		"CHEM_HYDROGEN_PEROXIDE",
		"CHEM_ISOPROPANOL"
	])

	if not components_ready:
		return

	get_parent().open_experiment_02()
func _on_start_savior_assembly_button_pressed() -> void:
	var components_ready: bool = GameState.take_items_from_stash([
		"CRAFT_ACTIVATOR",
		"CHEM_OXYGEN"
	])

	if not components_ready:
		return

	get_parent().open_savior_assembly()

func _on_go_to_lab_01_button_pressed() -> void:
	GameState.change_location(GameState.LOC_LAB_01)


func refresh() -> void:
	goggles_button.visible = "ITEM_SAFETY_GOGGLES" in GameState.inventory
	gloves_button.visible = "ITEM_WORK_GLOVES" in GameState.inventory

	store_mask_button.visible = "ITEM_MASK" in GameState.inventory
	store_oxygen_button.visible = "CHEM_OXYGEN" in GameState.inventory
	store_peroxide_button.visible = "CHEM_HYDROGEN_PEROXIDE" in GameState.inventory

	install_lab_02_tool_set_button.visible = "ITEM_LAB_02_TOOL_SET" in GameState.inventory
	store_isopropanol_button.visible = "CHEM_ISOPROPANOL" in GameState.inventory

	var table_is_ready := (
		"ITEM_SAFETY_GOGGLES" in GameState.installed_table_items
		and "ITEM_WORK_GLOVES" in GameState.installed_table_items
	)
	var final_rush_available: bool = (
		GameState.get_flag("FLAG_FINAL_RUSH_ACTIVE")
		and "CRAFT_SAVIOR" in GameState.inventory
	)

	final_rush_label.visible = (
		final_rush_available
		and not GameState.get_flag("FLAG_FINAL_POPUP_SHOWN")
	)

	go_to_freezer_button.visible = final_rush_available
	go_to_medbay_button.visible = (
		table_is_ready
		and not GameState.get_flag("FLAG_MEDBAY_DONE")
	)

	go_to_lab_01_button.visible = (
		GameState.get_flag("FLAG_MEDBAY_LOOT_STORED")
		and not GameState.get_flag("FLAG_LAB_01_DONE")
	)
	go_to_engine_button.visible = (
	GameState.get_flag("FLAG_LAB_02_LOOT_STORED")
	and not GameState.get_flag("FLAG_ENGINE_DONE")
)
	var table_text := "Лабораторный стол:"

	if GameState.installed_table_items.is_empty():
		table_text += "\n— пока пусто —"
	else:
		for item_id in GameState.installed_table_items:
			table_text += "\n• " + get_table_item_name(item_id)

	if GameState.get_flag("FLAG_MEDBAY_LOOT_STORED") and not GameState.get_flag("FLAG_LAB_01_DONE"):
		table_text += "\n\nНаходки из медпункта убраны."

	if GameState.get_flag("FLAG_LAB_02_LOOT_STORED") and not GameState.get_flag("FLAG_ENGINE_DONE"):
		table_text += "\n\nНабор для опытов установлен. Реагенты убраны в тайник."

	table_status_label.text = table_text
	go_to_engine_button.visible = (
	GameState.get_flag("FLAG_LAB_02_LOOT_STORED")
	and not GameState.get_flag("FLAG_ENGINE_DONE")
)

	install_heatproof_set_button.visible = "ITEM_HEATPROOF_SET" in GameState.inventory

	unpack_activator_pack_button.visible = (
	"ITEM_ACTIVATOR_REAGENT_PACK" in GameState.inventory
	and "ITEM_HEATPROOF_SET" in GameState.installed_table_items
)

	start_experiment_01_button.visible = (
	GameState.get_flag("FLAG_ENGINE_LOOT_STORED")
	and not GameState.get_flag("FLAG_ACTIVATOR_CREATED")
)
	start_experiment_02_button.visible = (
	GameState.get_flag("FLAG_GALLEY_LOOT_STORED")
	and not GameState.get_flag("FLAG_BASE_CREATED")
	and GameState.time_segments > 0
	and "CHEM_ACTIVATED_CHARCOAL" in GameState.inventory
	and "CHEM_HYDROGEN_PEROXIDE" in GameState.stash
	and "CHEM_ISOPROPANOL" in GameState.stash
	and GameState.inventory.count("") >= 2
)
	start_savior_assembly_button.visible = (
	GameState.get_flag("FLAG_BASE_CREATED")
	and not GameState.get_flag("FLAG_SAVIOR_CREATED")
	and GameState.time_segments > 0
	and "CRAFT_BASE" in GameState.inventory
	and "CRAFT_ACTIVATOR" in GameState.stash
	and "CHEM_OXYGEN" in GameState.stash
	and GameState.inventory.count("") >= 2
)
	go_to_galley_button.visible = (
		GameState.get_flag("FLAG_ENGINE_DONE")
		and GameState.get_flag("FLAG_ENGINE_LOOT_STORED")
		and GameState.get_flag("FLAG_ACTIVATOR_STORED")
		and not GameState.get_flag("FLAG_GALLEY_DONE")
		and GameState.time_segments > 0
	)

func get_table_item_name(item_id: String) -> String:
	match item_id:
		"ITEM_SAFETY_GOGGLES":
			return "Защитные очки"
		"ITEM_WORK_GLOVES":
			return "Рабочие перчатки"
		"ITEM_MASK":
			return "Маска"
		"ITEM_LAB_02_TOOL_SET":
			return "Набор для опытов: 3 колбы, пипетка, шпатель, пинцет"
		"ITEM_HEATPROOF_SET":
			return "Жаростойкий набор: накладка и складной штатив"
		_:
			return item_id
func _on_go_to_freezer_button_pressed() -> void:
	GameState.set_flag("FLAG_FINAL_POPUP_SHOWN")
	GameState.change_location(GameState.LOC_FREEZER)
