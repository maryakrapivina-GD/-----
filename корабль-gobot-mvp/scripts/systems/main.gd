extends Node
@onready var galley: Control = $Galley

@onready var galley_filter_assembly: Control = $GalleyFilterAssembly
@onready var cabin: Control = $Cabin
@onready var medbay: Control = $Medbay
@onready var lab_01: Control = $Lab01
@onready var lab_02: Control = $Lab02
@onready var engine_room: Control = $EngineRoom
@onready var engine_room_assembly: Control = $EngineRoomAssembly
@onready var medicine_sort: Control = $MedicineSort
@onready var lab_01_log_check: Control = $Lab01LogCheck
@onready var lab_02_tool_case: Control = $Lab02ToolCase
@onready var freezer: Control = $Freezer

func _ready() -> void:
	GameState.location_changed.connect(_on_location_changed)
	show_current_location(GameState.current_location)


func _on_location_changed(location_id: String) -> void:
	show_current_location(location_id)


func show_current_location(location_id: String) -> void:
	freezer.visible = location_id == GameState.LOC_FREEZER
	cabin.visible = location_id == GameState.LOC_MARCUS_CABIN
	medbay.visible = location_id == GameState.LOC_MEDBAY
	lab_01.visible = location_id == GameState.LOC_LAB_01
	lab_02.visible = location_id == GameState.LOC_LAB_02
	engine_room.visible = location_id == GameState.LOC_ENGINE_ROOM
	galley.visible = location_id == GameState.LOC_GALLEY
	engine_room_assembly.visible = false
	galley_filter_assembly.visible = false
	galley_filter_assembly.visible = false
	medicine_sort.visible = false
	lab_01_log_check.visible = false
	lab_02_tool_case.visible = false
	experiment_01.visible = false
	experiment_02.visible = false
	savior_assembly.visible = false


func open_medicine_sort() -> void:
	medbay.visible = false
	medicine_sort.visible = true


func open_lab_01_log_check() -> void:
	lab_01.visible = false
	lab_01_log_check.visible = true


func open_lab_02_tool_case() -> void:
	lab_02.visible = false
	lab_02_tool_case.visible = true
func open_engine_room_assembly() -> void:
	engine_room.visible = false
	engine_room_assembly.visible = true
@onready var experiment_01: Control = $Experiment01
@onready var experiment_02: Control = $Experiment02
@onready var savior_assembly: Control = $SaviorAssembly
func open_savior_assembly() -> void:
	show_current_location(GameState.LOC_MARCUS_CABIN)
	cabin.visible = false
	savior_assembly.visible = true
func open_experiment_01() -> void:
	cabin.visible = false
	experiment_01.visible = true
func open_galley_filter_assembly() -> void:
	galley.visible = false
	galley_filter_assembly.visible = true
func open_experiment_02() -> void:
	show_current_location(GameState.LOC_MARCUS_CABIN)
	cabin.visible = false
	experiment_02.visible = true
