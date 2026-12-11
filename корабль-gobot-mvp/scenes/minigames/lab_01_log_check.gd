extends Control

@onready var selected_label: Label = $VBoxContainer/SelectedLabel
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var return_to_lab_01_button: Button = $VBoxContainer/ReturnToLab01Button

@onready var sample_a_button: Button = $VBoxContainer/SamplesRow/SampleAButton
@onready var sample_b_button: Button = $VBoxContainer/SamplesRow/SampleBButton
@onready var sample_c_button: Button = $VBoxContainer/SamplesRow/SampleCButton

@onready var log_row_a_button: Button = $VBoxContainer/JournalRowsRow/LogRowAButton
@onready var log_row_b_button: Button = $VBoxContainer/JournalRowsRow/LogRowBButton
@onready var log_row_c_button: Button = $VBoxContainer/JournalRowsRow/LogRowCButton

var selected_sample := ""
var completed_samples: Array[String] = []


func _ready() -> void:
	sample_a_button.pressed.connect(_on_sample_a_button_pressed)
	sample_b_button.pressed.connect(_on_sample_b_button_pressed)
	sample_c_button.pressed.connect(_on_sample_c_button_pressed)

	log_row_a_button.pressed.connect(_on_log_row_a_button_pressed)
	log_row_b_button.pressed.connect(_on_log_row_b_button_pressed)
	log_row_c_button.pressed.connect(_on_log_row_c_button_pressed)

	return_to_lab_01_button.pressed.connect(_on_return_to_lab_01_button_pressed)

	reset_minigame()


func reset_minigame() -> void:
	selected_sample = ""
	completed_samples.clear()

	selected_label.text = "Выбрано: ничего"
	result_label.text = ""
	return_to_lab_01_button.visible = false

	sample_a_button.disabled = false
	sample_b_button.disabled = false
	sample_c_button.disabled = false

	log_row_a_button.disabled = false
	log_row_b_button.disabled = false
	log_row_c_button.disabled = false


func select_sample(sample_id: String, display_name: String) -> void:
	if sample_id in completed_samples:
		return

	selected_sample = sample_id
	selected_label.text = "Выбрано: " + display_name
	result_label.text = "Теперь выберите строку журнала."


func try_place(log_row_id: String) -> void:
	if selected_sample == "":
		result_label.text = "Сначала выберите контейнер."
		return

	if selected_sample != log_row_id:
		result_label.text = "Эта запись не соответствует образцу."
		return

	completed_samples.append(selected_sample)
	get_sample_button(selected_sample).disabled = true
	get_log_row_button(log_row_id).disabled = true

	selected_sample = ""
	selected_label.text = "Выбрано: ничего"
	result_label.text = "Запись подтверждена."

	if completed_samples.size() == 3:
		finish_minigame()


func finish_minigame() -> void:
	var success: bool = GameState.complete_lab_01_task()

	if success:
		result_label.text = "Журнал найден. Теперь нужно забрать изопропанол из шкафа."
		return_to_lab_01_button.visible = true
	else:
		result_label.text = "В инвентаре нет места для журнала."


func get_sample_button(sample_id: String) -> Button:
	match sample_id:
		"A":
			return sample_a_button
		"B":
			return sample_b_button
		"C":
			return sample_c_button
		_:
			return sample_a_button


func get_log_row_button(log_row_id: String) -> Button:
	match log_row_id:
		"A":
			return log_row_a_button
		"B":
			return log_row_b_button
		"C":
			return log_row_c_button
		_:
			return log_row_a_button


func _on_sample_a_button_pressed() -> void:
	select_sample("A", "контейнер A")


func _on_sample_b_button_pressed() -> void:
	select_sample("B", "контейнер B")


func _on_sample_c_button_pressed() -> void:
	select_sample("C", "контейнер C")


func _on_log_row_a_button_pressed() -> void:
	try_place("A")


func _on_log_row_b_button_pressed() -> void:
	try_place("B")


func _on_log_row_c_button_pressed() -> void:
	try_place("C")


func _on_return_to_lab_01_button_pressed() -> void:
	GameState.change_location(GameState.LOC_LAB_01)
