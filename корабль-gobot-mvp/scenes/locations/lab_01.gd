extends Control

@onready var talk_to_lab_tech_button: Button = $VBoxContainer/TalkToLabTechButton
@onready var take_isopropanol_button: Button = $VBoxContainer/TakeIsopropanolButton
@onready var go_to_lab_02_button: Button = $VBoxContainer/GoToLab02Button
@onready var cabinet_status_label: Label = $VBoxContainer/CabinetStatusLabel


func _ready() -> void:
	talk_to_lab_tech_button.pressed.connect(_on_talk_to_lab_tech_button_pressed)
	take_isopropanol_button.pressed.connect(_on_take_isopropanol_button_pressed)
	go_to_lab_02_button.pressed.connect(_on_go_to_lab_02_button_pressed)

	GameState.state_changed.connect(refresh)
	refresh()


func _on_talk_to_lab_tech_button_pressed() -> void:
	get_parent().open_lab_01_log_check()


func _on_take_isopropanol_button_pressed() -> void:
	var was_added: bool = GameState.add_to_inventory("CHEM_ISOPROPANOL")

	if was_added:
		GameState.set_flag("FLAG_ISOPROPANOL_STOLEN")


func _on_go_to_lab_02_button_pressed() -> void:
	GameState.enter_lab_02()


func refresh() -> void:
	var lab_01_done := GameState.get_flag("FLAG_LAB_01_DONE")
	var isopropanol_taken := GameState.get_flag("FLAG_ISOPROPANOL_STOLEN")

	var has_journal := "ITEM_LAB_02_JOURNAL" in GameState.inventory
	var has_isopropanol := "CHEM_ISOPROPANOL" in GameState.inventory

	talk_to_lab_tech_button.visible = not lab_01_done
	take_isopropanol_button.visible = lab_01_done and not isopropanol_taken

	go_to_lab_02_button.visible = (
		lab_01_done
		and has_journal
		and has_isopropanol
	)

	if isopropanol_taken:
		cabinet_status_label.text = "Изопропанол у Маркуса."
	elif lab_01_done:
		cabinet_status_label.text = "Шкаф открыт. Можно забрать изопропанол."
	else:
		cabinet_status_label.text = ""
