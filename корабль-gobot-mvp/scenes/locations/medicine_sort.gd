extends Control

@onready var selected_label: Label = $VBoxContainer/SelectedLabel
@onready var result_label: Label = $VBoxContainer/ResultLabel
@onready var return_to_cabin_button: Button = $VBoxContainer/ReturnToCabinButton

@onready var pack_painkiller: Button = $VBoxContainer/PacksRow/PackPainkillerButton
@onready var pack_antibiotic: Button = $VBoxContainer/PacksRow/PackAntibioticButton
@onready var pack_antiseptic: Button = $VBoxContainer/PacksRow/PackAntisepticButton
@onready var pack_expired: Button = $VBoxContainer/PacksRow/PackExpiredButton

@onready var slot_painkiller: Button = $VBoxContainer/TargetsRow/SlotPainkillerButton
@onready var slot_antibiotic: Button = $VBoxContainer/TargetsRow/SlotAntibioticButton
@onready var slot_antiseptic: Button = $VBoxContainer/TargetsRow/SlotAntisepticButton
@onready var disposal_button: Button = $VBoxContainer/TargetsRow/DisposalButton

var selected_pack := ""
var completed_packs: Array[String] = []


func _ready() -> void:
	pack_painkiller.pressed.connect(_on_pack_painkiller_pressed)
	pack_antibiotic.pressed.connect(_on_pack_antibiotic_pressed)
	pack_antiseptic.pressed.connect(_on_pack_antiseptic_pressed)
	pack_expired.pressed.connect(_on_pack_expired_pressed)

	slot_painkiller.pressed.connect(_on_slot_painkiller_pressed)
	slot_antibiotic.pressed.connect(_on_slot_antibiotic_pressed)
	slot_antiseptic.pressed.connect(_on_slot_antiseptic_pressed)
	disposal_button.pressed.connect(_on_disposal_button_pressed)

	return_to_cabin_button.pressed.connect(_on_return_to_cabin_button_pressed)

	reset_minigame()


func reset_minigame() -> void:
	selected_pack = ""
	completed_packs.clear()

	selected_label.text = "Выбрано: ничего"
	result_label.text = ""
	return_to_cabin_button.visible = false

	pack_painkiller.disabled = false
	pack_antibiotic.disabled = false
	pack_antiseptic.disabled = false
	pack_expired.disabled = false

	slot_painkiller.disabled = false
	slot_antibiotic.disabled = false
	slot_antiseptic.disabled = false
	disposal_button.disabled = false


func select_pack(pack_id: String, display_name: String) -> void:
	if pack_id in completed_packs:
		return

	selected_pack = pack_id
	selected_label.text = "Выбрано: " + display_name
	result_label.text = "Теперь выберите ячейку."


func try_place(target_id: String) -> void:
	if selected_pack == "":
		result_label.text = "Сначала выберите упаковку."
		return

	if selected_pack != target_id:
		result_label.text = "Не подходит. Попробуйте другую ячейку."
		return

	completed_packs.append(selected_pack)
	get_pack_button(selected_pack).disabled = true
	get_target_button(target_id).disabled = true

	selected_pack = ""
	selected_label.text = "Выбрано: ничего"
	result_label.text = "Верно."

	if completed_packs.size() == 4:
		finish_minigame()


func finish_minigame() -> void:
	var success: bool = GameState.complete_medbay_task()

	if success:
		result_label.text = "Готово. Доктор выдал награду."
		return_to_cabin_button.visible = true
	else:
		result_label.text = "Недостаточно места в инвентаре."


func get_pack_button(pack_id: String) -> Button:
	match pack_id:
		"painkiller":
			return pack_painkiller
		"antibiotic":
			return pack_antibiotic
		"antiseptic":
			return pack_antiseptic
		"expired":
			return pack_expired
		_:
			return pack_painkiller


func get_target_button(target_id: String) -> Button:
	match target_id:
		"painkiller":
			return slot_painkiller
		"antibiotic":
			return slot_antibiotic
		"antiseptic":
			return slot_antiseptic
		"expired":
			return disposal_button
		_:
			return disposal_button


func _on_pack_painkiller_pressed() -> void:
	select_pack("painkiller", "обезболивающее")


func _on_pack_antibiotic_pressed() -> void:
	select_pack("antibiotic", "антибиотик")


func _on_pack_antiseptic_pressed() -> void:
	select_pack("antiseptic", "антисептик")


func _on_pack_expired_pressed() -> void:
	select_pack("expired", "просроченное")


func _on_slot_painkiller_pressed() -> void:
	try_place("painkiller")


func _on_slot_antibiotic_pressed() -> void:
	try_place("antibiotic")


func _on_slot_antiseptic_pressed() -> void:
	try_place("antiseptic")


func _on_disposal_button_pressed() -> void:
	try_place("expired")


func _on_return_to_cabin_button_pressed() -> void:
	GameState.change_location(GameState.LOC_MARCUS_CABIN)
