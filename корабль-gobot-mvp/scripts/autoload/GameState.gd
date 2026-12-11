extends Node

signal state_changed
signal location_changed(location_id: String)

const START_TIME := 8
const INVENTORY_SIZE := 3

const LOC_MARCUS_CABIN := "LOC_MARCUS_CABIN"
const LOC_MEDBAY := "LOC_MEDBAY"
const LOC_LAB_01 := "LOC_LAB_01"
const LOC_LAB_02 := "LOC_LAB_02"
const LOC_ENGINE_ROOM := "LOC_ENGINE_ROOM"
const LOC_GALLEY := "LOC_GALLEY"
const LOC_FREEZER := "LOC_FREEZER"

var time_segments: int = START_TIME
var current_location: String = LOC_MARCUS_CABIN

var inventory: Array[String] = [
	"ITEM_SAFETY_GOGGLES",
	"ITEM_WORK_GLOVES",
	""
]

var stash: Array[String] = []
var installed_table_items: Array[String] = []
var flags: Dictionary = {}


func reset_game() -> void:
	time_segments = START_TIME
	current_location = LOC_MARCUS_CABIN

	inventory = [
		"ITEM_SAFETY_GOGGLES",
		"ITEM_WORK_GLOVES",
		""
	]

	stash.clear()
	installed_table_items.clear()
	flags.clear()

	state_changed.emit()
	location_changed.emit(current_location)


func add_to_inventory(item_id: String) -> bool:
	var empty_slot := inventory.find("")

	if empty_slot == -1:
		return false

	inventory[empty_slot] = item_id
	state_changed.emit()
	return true
func remove_from_inventory(item_id: String) -> bool:
	var item_index: int = inventory.find(item_id)

	if item_index == -1:
		return false

	inventory[item_index] = ""
	state_changed.emit()
	return true

func move_inventory_to_stash(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= INVENTORY_SIZE:
		return false

	var item_id := inventory[slot_index]

	if item_id == "":
		return false

	stash.append(item_id)
	inventory[slot_index] = ""
	state_changed.emit()
	return true


func move_item_to_stash(item_id: String) -> bool:
	var slot_index := inventory.find(item_id)

	if slot_index == -1:
		return false

	stash.append(item_id)
	inventory[slot_index] = ""
	state_changed.emit()
	return true


func install_item_on_table(item_id: String) -> bool:
	var slot_index := inventory.find(item_id)

	if slot_index == -1:
		return false

	if item_id in installed_table_items:
		return false

	installed_table_items.append(item_id)
	inventory[slot_index] = ""
	state_changed.emit()
	return true


func set_flag(flag_id: String, value: bool = true) -> void:
	flags[flag_id] = value
	state_changed.emit()


func get_flag(flag_id: String) -> bool:
	return flags.get(flag_id, false)


func spend_time(amount: int = 1) -> void:
	time_segments = max(0, time_segments - amount)
	state_changed.emit()


func change_location(location_id: String) -> void:
	current_location = location_id
	location_changed.emit(location_id)


func complete_medbay_task() -> bool:
	if get_flag("FLAG_MEDBAY_DONE"):
		return false

	if inventory.count("") < 3:
		return false

	add_to_inventory("ITEM_MASK")
	add_to_inventory("CHEM_OXYGEN")
	add_to_inventory("CHEM_HYDROGEN_PEROXIDE")

	spend_time()
	set_flag("FLAG_MEDBAY_DONE")
	return true


func update_medbay_loot_stored_flag() -> bool:
	var mask_is_on_table := "ITEM_MASK" in installed_table_items
	var oxygen_is_in_stash := "CHEM_OXYGEN" in stash
	var peroxide_is_in_stash := "CHEM_HYDROGEN_PEROXIDE" in stash

	var loot_is_stored := (
		mask_is_on_table
		and oxygen_is_in_stash
		and peroxide_is_in_stash
	)

	if loot_is_stored and not get_flag("FLAG_MEDBAY_LOOT_STORED"):
		set_flag("FLAG_MEDBAY_LOOT_STORED")

	return loot_is_stored


func complete_lab_01_task() -> bool:
	if get_flag("FLAG_LAB_01_DONE"):
		return false

	if not add_to_inventory("ITEM_LAB_02_JOURNAL"):
		return false

	spend_time()
	set_flag("FLAG_LAB_01_DONE")
	return true
func enter_lab_02() -> bool:
	if get_flag("FLAG_LAB_02_JOURNAL_USED"):
		return false

	if not ("ITEM_LAB_02_JOURNAL" in inventory):
		return false

	if not ("CHEM_ISOPROPANOL" in inventory):
		return false

	var journal_slot := inventory.find("ITEM_LAB_02_JOURNAL")
	inventory[journal_slot] = ""

	set_flag("FLAG_LAB_02_ACCESS")
	change_location(LOC_LAB_02)
	return true
func complete_lab_02_task() -> bool:
	if get_flag("FLAG_LAB_02_DONE"):
		return false

	if not add_to_inventory("ITEM_LAB_02_TOOL_SET"):
		return false

	spend_time()
	set_flag("FLAG_LAB_02_DONE")
	return true
func complete_engine_task() -> bool:
	if get_flag("FLAG_ENGINE_DONE"):
		return false

	if time_segments <= 0:
		return false

	if inventory.count("") < 2:
		return false

	add_to_inventory("ITEM_HEATPROOF_SET")
	add_to_inventory("ITEM_ACTIVATOR_REAGENT_PACK")
	spend_time()
	set_flag("FLAG_ENGINE_DONE")
	return true
func unpack_activator_reagent_pack() -> bool:
	var pack_slot := inventory.find("ITEM_ACTIVATOR_REAGENT_PACK")

	if pack_slot == -1:
		return false

	if inventory.count("") < 2:
		return false

	inventory[pack_slot] = ""
	add_to_inventory("CHEM_HYDROCHLORIC_ACID")
	add_to_inventory("CHEM_ZINC")
	state_changed.emit()
	return true


func update_engine_loot_stored_flag() -> bool:
	var heatproof_set_is_on_table := "ITEM_HEATPROOF_SET" in installed_table_items

	var reagents_are_ready := (
		"CHEM_HYDROCHLORIC_ACID" in inventory
		and "CHEM_ZINC" in inventory
	)

	var experiment_is_ready := heatproof_set_is_on_table and reagents_are_ready

	if experiment_is_ready and not get_flag("FLAG_ENGINE_LOOT_STORED"):
		set_flag("FLAG_ENGINE_LOOT_STORED")

	return experiment_is_ready
func take_item_from_inventory(item_id: String) -> bool:
	var slot_index := inventory.find(item_id)

	if slot_index == -1:
		return false

	inventory[slot_index] = ""
	state_changed.emit()
	return true


func return_item_to_inventory_or_stash(item_id: String) -> void:
	if not add_to_inventory(item_id):
		stash.append(item_id)
		state_changed.emit()


func complete_experiment_01() -> bool:
	if get_flag("FLAG_ACTIVATOR_CREATED"):
		return false

	if time_segments <= 0:
		return false

	var activator_was_stored := false

	if not add_to_inventory("CRAFT_ACTIVATOR"):
		stash.append("CRAFT_ACTIVATOR")
		activator_was_stored = true
		state_changed.emit()

	set_flag("FLAG_ACTIVATOR_CREATED")

	if activator_was_stored:
		set_flag("FLAG_ACTIVATOR_STORED")
	if "CHEM_ACTIVATED_CHARCOAL" in inventory or "CHEM_ACTIVATED_CHARCOAL" in stash:
		return false

	return true
func complete_galley_task() -> bool:
	if get_flag("FLAG_GALLEY_DONE"):
		return false

	if not get_flag("FLAG_ENGINE_DONE"):
		return false

	if not get_flag("FLAG_ENGINE_LOOT_STORED"):
		return false

	if not get_flag("FLAG_ACTIVATOR_STORED"):
		return false

	if time_segments <= 0:
		return false

	if "CHEM_ACTIVATED_CHARCOAL" in inventory or "CHEM_ACTIVATED_CHARCOAL" in stash:
		return false

	if not add_to_inventory("CHEM_ACTIVATED_CHARCOAL"):
		return false

	spend_time()
	set_flag("FLAG_GALLEY_DONE")
	set_flag("FLAG_GALLEY_LOOT_STORED")
	return true

func take_items_from_stash(item_ids: Array[String]) -> bool:
	if inventory.count("") < item_ids.size():
		return false

	for item_id in item_ids:
		if not item_id in stash:
			return false

	for item_id in item_ids:
		stash.erase(item_id)
		add_to_inventory(item_id)

	return true
func complete_experiment_02() -> bool:
	if get_flag("FLAG_BASE_CREATED"):
		return false

	if time_segments <= 0:
		return false

	if not add_to_inventory("CRAFT_BASE"):
		stash.append("CRAFT_BASE")
		state_changed.emit()

	set_flag("FLAG_BASE_CREATED")
	return true
func complete_savior() -> bool:
	if get_flag("FLAG_SAVIOR_CREATED"):
		return false

	if time_segments <= 0:
		return false

	if not add_to_inventory("CRAFT_SAVIOR"):
		return false

	set_flag("FLAG_SAVIOR_CREATED")
	set_flag("FLAG_FINAL_RUSH_ACTIVE")
	return true
