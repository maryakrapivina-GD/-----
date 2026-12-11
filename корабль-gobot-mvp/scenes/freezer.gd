extends Control

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var status_label: Label = $VBoxContainer/StatusLabel
@onready var open_virus_box_button: Button = $VBoxContainer/OpenVirusBoxButton
@onready var apply_savior_button: Button = $VBoxContainer/ApplySaviorButton


func _ready() -> void:
	open_virus_box_button.pressed.connect(_on_open_virus_box_button_pressed)
	apply_savior_button.pressed.connect(_on_apply_savior_button_pressed)

	GameState.state_changed.connect(refresh)
	refresh()


func refresh() -> void:
	if GameState.get_flag("FLAG_GAME_WON"):
		title_label.text = "Победа"
		status_label.text = "Образец нейтрализован. Маркус успел."
		open_virus_box_button.visible = false
		apply_savior_button.visible = false
		return

	var has_savior: bool = "CRAFT_SAVIOR" in GameState.inventory
	var virus_box_opened: bool = GameState.get_flag("FLAG_VIRUS_BOX_OPENED")

	title_label.text = "Морозильная камера"

	if virus_box_opened:
		status_label.text = "Бокс открыт. Нужно залить образец Спасителем."
	else:
		status_label.text = "Передо мной герметичный бокс с опасным образцом."

	open_virus_box_button.visible = not virus_box_opened
	open_virus_box_button.disabled = not has_savior

	apply_savior_button.visible = virus_box_opened
	apply_savior_button.disabled = not has_savior


func _on_open_virus_box_button_pressed() -> void:
	GameState.set_flag("FLAG_VIRUS_BOX_OPENED")


func _on_apply_savior_button_pressed() -> void:
	if not "CRAFT_SAVIOR" in GameState.inventory:
		return

	GameState.remove_from_inventory("CRAFT_SAVIOR")
	GameState.set_flag("FLAG_VIRUS_NEUTRALIZED")
	GameState.set_flag("FLAG_GAME_WON")
