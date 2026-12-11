extends Control

@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var inventory_label: Label = $VBoxContainer/InventoryLabel


func _ready() -> void:
	GameState.state_changed.connect(refresh)
	refresh()


func refresh() -> void:
	time_label.text = "Время: %d / %d" % [
		GameState.time_segments,
		GameState.START_TIME
	]

	var inventory_text := "Инвентарь:"

	for index in range(GameState.INVENTORY_SIZE):
		var item_id: String = GameState.inventory[index]
		inventory_text += "\n[%d] %s" % [
			index + 1,
			get_item_name(item_id)
		]

	inventory_label.text = inventory_text


func get_item_name(item_id: String) -> String:
	match item_id:
		"":
			return "— пусто —"
		"ITEM_SAFETY_GOGGLES":
			return "Защитные очки"
		"ITEM_WORK_GLOVES":
			return "Рабочие перчатки"
		"ITEM_MASK":
			return "Маска"
		"CHEM_OXYGEN":
			return "Кислород"
		"CHEM_HYDROGEN_PEROXIDE":
			return "Перекись водорода"
		"ITEM_LAB_02_JOURNAL":
			return "Журнал Лаборатории №2"
		"CHEM_ISOPROPANOL":
			return "Изопропанол"
		"ITEM_LAB_02_TOOL_SET":
			return "Набор для опытов"
		"ITEM_HEATPROOF_SET":
			return "Жаростойкий набор"
		"ITEM_ACTIVATOR_REAGENT_PACK":
			return "Пакет реагентов: кислота и цинк"
		"CHEM_HYDROCHLORIC_ACID":
			return "Соляная кислота"
		"CHEM_ZINC":
			return "Цинк"
		"CRAFT_ACTIVATOR":
			return "Активатор"
		"CRAFT_BASE":
			return "База"
		"CRAFT_SAVIOR":
			return "Спаситель"
		"CHEM_ACTIVATED_CHARCOAL":
			return "Активированный уголь"
		
		_:
			return item_id
