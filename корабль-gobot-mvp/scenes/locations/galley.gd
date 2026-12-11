extends Control

@onready var pablo_text_label: Label = $VBoxContainer/PabloTextLabel
@onready var talk_to_pablo_button: Button = $VBoxContainer/TalkToPabloButton
@onready var return_to_cabin_button: Button = $VBoxContainer/ReturnToCabinButton


func _ready() -> void:
	talk_to_pablo_button.pressed.connect(_on_talk_to_pablo_button_pressed)
	return_to_cabin_button.pressed.connect(_on_return_to_cabin_button_pressed)

	GameState.state_changed.connect(refresh)
	refresh()


func _on_talk_to_pablo_button_pressed() -> void:
	get_parent().open_galley_filter_assembly()


func _on_return_to_cabin_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MARCUS_CABIN)


func refresh() -> void:
	var task_is_done: bool = GameState.get_flag("FLAG_GALLEY_DONE")

	if task_is_done:
		pablo_text_label.text = "Пабло: «Услуга за услугу. Фильтр собран — активированный уголь твой. Удачи с опытом.»"
		talk_to_pablo_button.visible = false
		return_to_cabin_button.visible = true
	else:
		pablo_text_label.text = "Пабло: «Мне нужен активатор. Помоги собрать фильтр — тогда я отдам тебе активированный уголь»."
		talk_to_pablo_button.visible = true
		return_to_cabin_button.visible = false
