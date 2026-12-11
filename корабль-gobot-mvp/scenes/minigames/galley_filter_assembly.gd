extends Control

const FILTER_STEPS := [
	"MG_FILTER_PREFILTER",
	"MG_FILTER_CHARCOAL_LAYER",
	"MG_FILTER_MESH_LAYER"
]

@onready var progress_label: Label = $VBoxContainer/ProgressLabel
@onready var selected_part_label: Label = $VBoxContainer/SelectedPartLabel
@onready var prefilter_button: Button = $VBoxContainer/PartsRow/PrefilterButton
@onready var charcoal_layer_button: Button = $VBoxContainer/PartsRow/CharcoalLayerButton
@onready var mesh_layer_button: Button = $VBoxContainer/PartsRow/MeshLayerButton
@onready var filter_cassette_button: Button = $VBoxContainer/FilterCassetteButton
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var return_to_galley_button: Button = $VBoxContainer/ReturnToGalleyButton

var selected_part := ""
var assembled_steps := 0
var assembly_finished := false


func _ready() -> void:
	prefilter_button.pressed.connect(_on_prefilter_button_pressed)
	charcoal_layer_button.pressed.connect(_on_charcoal_layer_button_pressed)
	mesh_layer_button.pressed.connect(_on_mesh_layer_button_pressed)
	filter_cassette_button.pressed.connect(_on_filter_cassette_button_pressed)
	return_to_galley_button.pressed.connect(_on_return_to_galley_button_pressed)

	update_ui()


func _on_prefilter_button_pressed() -> void:
	select_part("MG_FILTER_PREFILTER", "Предфильтр")


func _on_charcoal_layer_button_pressed() -> void:
	select_part("MG_FILTER_CHARCOAL_LAYER", "Слой активированного угля")


func _on_mesh_layer_button_pressed() -> void:
	select_part("MG_FILTER_MESH_LAYER", "Сетка")


func select_part(part_id: String, part_name: String) -> void:
	if assembly_finished:
		return

	selected_part = part_id
	selected_part_label.text = "Выбрано: " + part_name
	result_label.text = ""
	update_ui()


func _on_filter_cassette_button_pressed() -> void:
	if selected_part == "":
		result_label.text = "Сначала выбери слой фильтра."
		return

	var expected_part: String = FILTER_STEPS[assembled_steps]

	if selected_part != expected_part:
		result_label.text = "Неверный порядок. Сейчас нужен: " + get_part_name(expected_part)
		return

	assembled_steps += 1
	selected_part = ""
	result_label.text = "Слой установлен: " + get_part_name(expected_part)

	if assembled_steps == FILTER_STEPS.size():
		if GameState.complete_galley_task():
			assembly_finished = true
			result_label.text = "Фильтр готов. Пабло передал активированный уголь."
		else:
			result_label.text = "Не удалось завершить задачу. Проверь условия и место в инвентаре."

	update_ui()


func _on_return_to_galley_button_pressed() -> void:
	get_parent().show_current_location(GameState.LOC_GALLEY)


func update_ui() -> void:
	progress_label.text = "Слои в кассете: %d / %d" % [assembled_steps, FILTER_STEPS.size()]

	if selected_part == "":
		selected_part_label.text = "Выбрано: ничего"

	prefilter_button.disabled = assembly_finished or assembled_steps > 0
	charcoal_layer_button.disabled = assembly_finished or assembled_steps > 1
	mesh_layer_button.disabled = assembly_finished or assembled_steps > 2
	filter_cassette_button.disabled = assembly_finished or selected_part == ""
	return_to_galley_button.visible = assembly_finished


func get_part_name(part_id: String) -> String:
	match part_id:
		"MG_FILTER_PREFILTER":
			return "Предфильтр"
		"MG_FILTER_CHARCOAL_LAYER":
			return "Слой активированного угля"
		"MG_FILTER_MESH_LAYER":
			return "Сетка"
		_:
			return part_id
